#requires -Version 5.1
[CmdletBinding()]
param([string]$DirectorioProyecto)

$ErrorActionPreference = 'Stop'
if ($PSVersionTable.PSEdition -ne 'Desktop' -or ![Environment]::Is64BitProcess) {
    throw 'Ejecuta estas pruebas con Windows PowerShell 5.1 de 64 bits.'
}
if (!$DirectorioProyecto) { $DirectorioProyecto = Split-Path $PSScriptRoot -Parent }
$project = (Get-Item -LiteralPath $DirectorioProyecto).FullName
$output = Join-Path $project 'salida'
# Test the archive just produced by the Windows build.
# Tras Compilar.ps1, el ZIP más reciente es el que acaba de superar la verificación de empaquetado.
$zip = Get-ChildItem -LiteralPath $output -File -Filter 'Panel-Admin-CodiObertIT-*-portable.zip' |
    Sort-Object LastWriteTimeUtc -Descending | Select-Object -First 1
if (!$zip) { throw 'Falta el ZIP portable. Ejecuta Compilar.ps1 antes de las pruebas.' }

function Confirmar([bool]$Resultado, [string]$Mensaje) {
    if (!$Resultado) { throw "Fallo en las pruebas: $Mensaje" }
}

$product = 'Panel Admin CodiObertIT'
$testDir = [IO.Directory]::CreateDirectory((Join-Path $output ('test-' + [Guid]::NewGuid().ToString('N').Substring(0,12)))).FullName
try {
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    [IO.Compression.ZipFile]::ExtractToDirectory($zip.FullName, $testDir)
    $app = Join-Path $testDir $product
    $exe = Join-Path $app "$product.exe"
    $info = [Diagnostics.FileVersionInfo]::GetVersionInfo($exe)
    $version = "$($info.ProductMajorPart).$($info.ProductMinorPart).$($info.ProductBuildPart)"
    $stem = "Panel-Admin-CodiObertIT-$version"
    Confirmar ($info.ProductName -ceq $product -and $zip.Name -ceq "$stem-portable.zip") 'identidad o versión del ZIP'
    Confirmar ([IO.File]::Exists((Join-Path $output "$stem-x64.msi"))) 'falta el MSI de la misma versión'
    $license = (Get-FileHash -LiteralPath (Join-Path $project 'LICENSE')).Hash
    Confirmar ($license -eq (Get-FileHash -LiteralPath (Join-Path $app 'LICENSE')).Hash) 'licencia del paquete'
    $process = Start-Process -FilePath $exe -ArgumentList '-Check' -WorkingDirectory $app -PassThru
    try {
        if (!$process.WaitForExit(60000)) {
            $process.Kill()
            throw 'El autocontrol del EXE extraído no terminó en 60 segundos.'
        }
        Confirmar ($process.ExitCode -eq 0) 'autocontrol del EXE extraído'
    } finally { $process.Dispose() }
    Write-Output "OK Paquete portable $version, licencia y autocontrol"

    . (Join-Path $app 'Busqueda.ps1')
    $catalog = @(& (Join-Path $app "$product.ps1") -CatalogOnly)
    Confirmar ($catalog.Count -ge 241) 'faltan herramientas en el catálogo'
    $index = @(New-SearchIndex $catalog)
    Confirmar (@(Find-Tools $index '').Count -eq $catalog.Count) 'consulta vacía'
    $matches = @(Find-Tools $index 'informacion del sistema')
    Confirmar ($matches[0].Name -ceq 'Información del sistema') 'prioridad de coincidencia exacta y búsqueda sin tildes'
    $matches = @(Find-Tools $index 'manager task')
    Confirmar ($matches.Name -contains 'Administrador de tareas') 'alias con términos en orden inverso'
    $matches = @(Find-Tools $index 'IP')
    Confirmar ($matches.Name -contains 'Direcciones IP') 'término corto de red'
    Confirmar (@(Find-Tools $index 'sincoincidencias12345').Count -eq 0) 'consulta sin coincidencias'
    Write-Output "OK Búsqueda sobre $($catalog.Count) herramientas"

    # Los tags anteriores siguen siendo verificables por el flujo manual.
    # Older release tags can still use the manual workflow.
    $bilingual = [Version]$version -ge [Version]'1.3.0'
    if ($bilingual) {
        & (Join-Path $PSScriptRoot 'Verificar-CatalogoBilingue.ps1') -DirectorioProyecto $app
        & (Join-Path $PSScriptRoot 'Verificar-InterfazBilingue.ps1') -DirectorioProyecto $app
        . (Join-Path $app 'Idiomas.ps1')
        foreach ($lang in 'es','en') {
            $guide = "Manual.$lang.pdf"
            $pdf = [IO.File]::ReadAllBytes((Join-Path $app $guide))
            Confirmar ([Text.Encoding]::ASCII.GetString($pdf,0,5) -ceq '%PDF-') $guide
            Confirmar ((Get-FileHash (Join-Path $project $guide)).Hash -ceq (Get-FileHash (Join-Path $app $guide)).Hash) "PDF SHA-256 ($lang)"
            $script:panelLanguage = $lang
            foreach ($key in $script:panelStrings.Keys) {
                Confirmar (![string]::IsNullOrWhiteSpace((Get-PanelText $key))) "$lang / $key"
                $esArgs = [regex]::Matches($script:panelStrings[$key]['es'],'\{\d+\}').Value | Sort-Object
                $enArgs = [regex]::Matches($script:panelStrings[$key]['en'],'\{\d+\}').Value | Sort-Object
                Confirmar (($esArgs -join ',') -ceq ($enArgs -join ',')) "String format / formato ($key)"
            }
            foreach ($xaml in 'Interfaz.xaml','Guardar-acceso.xaml') {
                $markup = [IO.File]::ReadAllText((Join-Path $app $xaml))
                foreach ($match in [regex]::Matches($markup,'\{DynamicResource Ui\.([A-Za-z0-9]+)\}')) {
                    Confirmar ($script:panelStrings.ContainsKey($match.Groups[1].Value)) "XAML / $xaml / $($match.Value)"
                }
            }
        }
        Write-Output 'OK Recursos de interfaz y manuales ES/EN / ES/EN interface resources and manuals'
    }
    . (Join-Path $app 'Preferencias.ps1')
    $profileDir = Join-Path $testDir 'perfil'
    $first = Open-PreferenceStore $profileDir ''
    $second = Open-PreferenceStore $profileDir ''
    Confirmar (!$first.Baseline.Admin -and !$first.ReadOnly) 'permisos predeterminados del perfil'
    $local = ConvertTo-PreferenceState $first.Baseline
    $local.Favorites = @('Servicios')
    $null = Write-PreferenceState $first $local
    $local = ConvertTo-PreferenceState $second.Baseline
    $local.Favorites = @('Conexiones de red')
    $null = Write-PreferenceState $second $local
    $loaded = Open-PreferenceStore $profileDir ''
    Confirmar ($loaded.Baseline.Favorites.Count -eq 2 -and 'Servicios' -in $loaded.Baseline.Favorites -and 'Conexiones de red' -in $loaded.Baseline.Favorites) 'combinación de cambios entre dos sesiones'
    if ($bilingual) {
        $legacy = '{"Admin":false,"Favorites":["Servicios"],"CustomItems":[]}'
        [IO.File]::WriteAllText($loaded.Path, $legacy)
        $a = Open-PreferenceStore $profileDir ''
        $b = Open-PreferenceStore $profileDir ''
        Confirmar (!$a.ReadOnly -and !$a.Baseline.Language) 'Lectura del perfil 1.2.1 / legacy profile'
        $choice = ConvertTo-PreferenceState $a.Baseline
        $choice.Language = 'en'
        $null = Write-PreferenceState $a $choice
        $other = ConvertTo-PreferenceState $b.Baseline
        $other.Favorites += 'Conexiones de red'
        $null = Write-PreferenceState $b $other
        $loaded = Open-PreferenceStore $profileDir ''
        Confirmar ($loaded.Baseline.Language -ceq 'en' -and $loaded.Baseline.Favorites.Count -eq 2) 'Idioma y favoritos entre sesiones / saved language and favorites'
        $originalCulture = [Threading.Thread]::CurrentThread.CurrentUICulture
        try {
            foreach ($sample in @(@('es-MX','es'),@('en-GB','en'),@('de-DE','en'))) {
                [Threading.Thread]::CurrentThread.CurrentUICulture = [Globalization.CultureInfo]::GetCultureInfo($sample[0])
                Confirmar ((Resolve-PanelLanguage '') -ceq $sample[1]) "Idioma inicial / first launch ($($sample[0]))"
            }
        } finally { [Threading.Thread]::CurrentThread.CurrentUICulture = $originalCulture }
        Write-Output 'OK Migración de idioma y favoritos / language and favorites migration'
    }
    [IO.File]::WriteAllText($loaded.Path, '{')
    $damaged = Open-PreferenceStore $profileDir ''
    $rejected = $false
    try { $null = Write-PreferenceState $damaged (New-PreferenceState) } catch { $rejected = $true }
    Confirmar ($damaged.ReadOnly -and $rejected -and [IO.File]::ReadAllText($damaged.Path) -ceq '{') 'preservación del perfil ilegible'
    Write-Output 'OK Preferencias aisladas, cambios entre sesiones y recuperación'

    . (Join-Path $app 'Herramientas.ps1')
    $csv = Join-Path $testDir 'catalogo.csv'
    $row = [pscustomobject]@{Name='=ejemplo'; Category='Prueba'; File='programa.exe'; Arguments=''; Description='Acción, "local"'}
    Export-PanelCatalog -Entries @($row) -Path $csv
    $exported = @(Import-Csv -Encoding UTF8 -LiteralPath $csv)
    Confirmar ($exported.Count -eq 1 -and $exported[0].Name -ceq "'=ejemplo" -and $exported[0].Description -ceq $row.Description) 'CSV con Unicode, comillas y protección de fórmulas'
    Write-Output 'OK Exportación CSV'
} finally {
    $resolved = (Get-Item -LiteralPath $testDir).FullName
    if ([IO.Path]::GetDirectoryName($resolved) -ne $output -or [IO.Path]::GetFileName($resolved) -notmatch '^test-[0-9a-f]{12}$') {
        throw 'Ruta temporal inesperada.'
    }
    Remove-Item -LiteralPath $resolved -Recurse -Force
}
