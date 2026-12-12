#requires -Version 5.1
[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
if ($PSVersionTable.PSEdition -ne 'Desktop' -or ![Environment]::Is64BitProcess -or
    [Threading.Thread]::CurrentThread.ApartmentState -ne 'STA') {
    throw 'Utiliza Windows PowerShell 5.1 de 64 bits con -STA. / Use 64-bit Windows PowerShell 5.1 with -STA.'
}

$product = 'Panel Admin CodiObertIT'
$root = $PSScriptRoot
$destination = [IO.Directory]::CreateDirectory((Join-Path $root 'salida')).FullName
# MSI identifiers must stay stable across upgrades.
# Las claves forman parte del MSI. Conserva los identificadores al publicar nuevas versiones.
$files = [ordered]@{
    PanelExe="$product.exe"; MainScript="$product.ps1"; Search='Busqueda.ps1'
    Catalog='Catalogo-extra.ps1'; Detection='Detectar-aplicaciones.ps1'; SaveDialog='Guardar-acceso.xaml'
    Tools='Herramientas.ps1'; Start='Iniciar.cmd'; Interface='Interfaz.ps1'; Window='Interfaz.xaml'
    Icon="$product.ico"; Preferences='Preferencias.ps1'; License='LICENSE'
    Language='Idiomas.ps1'; CatalogLanguage='Catalogo-idiomas.ps1'; GuideEs='Manual.es.pdf'; GuideEn='Manual.en.pdf'
}

function Test-Syntax([string]$Path) {
    $tokens = $null
    $errors = $null
    [void][Management.Automation.Language.Parser]::ParseFile($Path, [ref]$tokens, [ref]$errors)
    if ($errors.Count) { throw "$Path ($($errors[0].Extent.StartLineNumber)): $($errors[0].Message)" }
    $bytes = [IO.File]::ReadAllBytes($Path)
    if ($bytes.Length -lt 3 -or $bytes[0] -ne 239 -or $bytes[1] -ne 187 -or $bytes[2] -ne 191) {
        throw "$Path debe utilizar UTF-8 con BOM para Windows PowerShell 5.1. / Windows PowerShell 5.1 requires UTF-8 with BOM."
    }
}

function New-PortableZip([string]$Archive, [string]$Payload, [Collections.IDictionary]$Manifest) {
    Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
    $expected = @{}
    $zip = [IO.Compression.ZipFile]::Open($Archive, [IO.Compression.ZipArchiveMode]::Create)
    try {
        foreach ($name in $Manifest.Values) {
            $source = Join-Path $Payload $name
            $member = "$product/$name"
            $expected[$member] = (Get-FileHash -LiteralPath $source -Algorithm SHA256).Hash
            [void][IO.Compression.ZipFileExtensions]::CreateEntryFromFile(
                $zip, $source, $member, [IO.Compression.CompressionLevel]::Optimal)
        }
    } finally { $zip.Dispose() }

    $zip = [IO.Compression.ZipFile]::OpenRead($Archive)
    try {
        foreach ($entry in $zip.Entries) {
            $key = $entry.FullName
            if (!$expected.ContainsKey($key)) { throw "Entrada de ZIP inesperada / Unexpected ZIP entry: $key" }
            $stream = $entry.Open()
            try { $hash = (Get-FileHash -InputStream $stream -Algorithm SHA256).Hash }
            finally { $stream.Dispose() }
            if ($hash -ne $expected[$key]) { throw "SHA-256 del ZIP incorrecto / ZIP SHA-256 mismatch: $key" }
            $expected.Remove($key)
        }
        if ($expected.Count) { throw 'Faltan archivos en el ZIP portable. / Files are missing from the portable ZIP.' }
    } finally { $zip.Dispose() }
}

# Stage on the destination volume so publication can replace files atomically.
# El staging se crea al lado de las salidas para que el reemplazo se haga en el mismo volumen.
$stage = Join-Path $destination ('b-' + [Guid]::NewGuid().ToString('N').Substring(0,12))
$lock = $null
$previousModulePath = $env:PSModulePath
$keepStage = $false
try {
    $lock = [IO.FileStream]::new((Join-Path $destination '.compilar.lock'), [IO.FileMode]::OpenOrCreate, [IO.FileAccess]::ReadWrite,
        [IO.FileShare]::None, 4096, [IO.FileOptions]::DeleteOnClose)
    $env:PSModulePath = Join-Path $PSHOME 'Modules'
    $payload = [IO.Directory]::CreateDirectory((Join-Path $stage 'app')).FullName
    foreach ($id in $files.Keys) {
        if ($id -ne 'PanelExe') {
            $name = $files[$id]
            [IO.File]::Copy((Join-Path $root $name), (Join-Path $payload $name))
        }
    }

    Test-Syntax $PSCommandPath
    $installerDir = Join-Path $root 'instalador'
    foreach ($dir in $payload, $installerDir) {
        foreach ($script in [IO.Directory]::GetFiles($dir, '*.ps1')) { Test-Syntax $script }
    }
    Add-Type -AssemblyName PresentationFramework
    foreach ($path in [IO.Directory]::GetFiles($payload, '*.xaml')) {
        $reader = [Xml.XmlReader]::Create($path)
        try { $window = [Windows.Markup.XamlReader]::Load($reader) }
        finally { $reader.Dispose() }
        if ($window -isnot [Windows.Window]) { throw "XAML de ventana incorrecto / Invalid window XAML: $path" }
        $window.Close()
    }

    $exe = Join-Path $payload $files.PanelExe
    $icon = Join-Path $payload $files.Icon
    $compiler = Join-Path ([Runtime.InteropServices.RuntimeEnvironment]::GetRuntimeDirectory()) 'csc.exe'
    & $compiler /nologo /noconfig /target:winexe /platform:anycpu /optimize+ /warnaserror+ /codepage:65001 "/out:$exe" "/win32icon:$icon" /reference:System.dll /reference:System.Windows.Forms.dll (Join-Path $root 'Lanzador.cs')
    if ($LASTEXITCODE -ne 0) { throw "Falló la compilación del lanzador / Launcher compilation failed: $LASTEXITCODE." }

    $info = [Diagnostics.FileVersionInfo]::GetVersionInfo($exe)
    $version = "$($info.ProductMajorPart).$($info.ProductMinorPart).$($info.ProductBuildPart)"
    if ($info.ProductName -ne $product -or $version -eq '0.0.0') { throw 'Identidad o versión de producto incorrectas. / Invalid product name or version.' }
    $process = Start-Process -FilePath $exe -ArgumentList '-Check' -WorkingDirectory $payload -PassThru
    try {
        if (!$process.WaitForExit(60000)) { $process.Kill(); throw 'Se agotó el tiempo de comprobación del catálogo. / Catalog validation timed out.' }
        if ($process.ExitCode -ne 0) { throw "El autocontrol del panel devolvió / Panel self-check returned $($process.ExitCode)." }
    } finally { $process.Dispose() }

    $stem = "Panel-Admin-CodiObertIT-$version"
    $names = @("$stem-x64.msi", "$stem-portable.zip")
    & (Join-Path $installerDir 'Crear-Instalador.ps1') -PayloadDir $payload -OutputPath (Join-Path $stage $names[0]) -Files $files
    New-PortableZip (Join-Path $stage $names[1]) $payload $files

    $updated = [Collections.Generic.Stack[string]]::new()
    try {
        foreach ($name in $names) {
            $source = Join-Path $stage $name
            $target = Join-Path $destination $name
            if ([IO.File]::Exists($target)) { [IO.File]::Replace($source, $target, (Join-Path $stage "$name.bak")) }
            else { [IO.File]::Move($source, $target) }
            $updated.Push($name)
        }
    } catch {
        $failure = $_
        while ($updated.Count) {
            $name = $updated.Pop()
            $backup = Join-Path $stage "$name.bak"
            $target = Join-Path $destination $name
            try {
                if ([IO.File]::Exists($backup)) { [IO.File]::Replace($backup, $target, [NullString]::Value) }
                else { [IO.File]::Delete($target) }
            } catch {
                $keepStage = $true
                Write-Warning "Error al restaurar $name. Revisa las copias en $stage. / Could not restore $name. Check the backups in $stage."
            }
        }
        throw $failure
    }
    foreach ($name in $names) {
        $target = Join-Path $destination $name
        Write-Output ("{0}  {1}" -f (Get-FileHash -LiteralPath $target -Algorithm SHA256).Hash,$name)
    }
} finally {
    $env:PSModulePath = $previousModulePath
    try {
        if (!$keepStage -and [IO.Directory]::Exists($stage)) {
            $resolved = (Get-Item -LiteralPath $stage).FullName
            if ([IO.Path]::GetDirectoryName($resolved) -ne $destination -or
                [IO.Path]::GetFileName($resolved) -notmatch '^b-[0-9a-f]{12}$') { throw 'Carpeta temporal inesperada. / Unexpected staging directory.' }
            [IO.Directory]::Delete($resolved, $true)
        }
    } finally { if ($lock) { $lock.Dispose() } }
}
