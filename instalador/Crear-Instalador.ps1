#requires -Version 5.1
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$PayloadDir,
    [Parameter(Mandatory)][string]$OutputPath,
    [Parameter(Mandatory)][Collections.IDictionary]$Files
)
$ErrorActionPreference = 'Stop'
$product = 'Panel Admin CodiObertIT'
$upgradeCode = '{8F7305AD-1FA8-4C3D-AB0D-3D94574B0C7E}'
$payload = (Get-Item -LiteralPath $PayloadDir).FullName
$output = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutputPath)
if ([IO.Path]::GetExtension($output) -ine '.msi') { throw 'El destino debe tener extensión .msi. / The output file must have an .msi extension.' }
$meta = [Diagnostics.FileVersionInfo]::GetVersionInfo((Join-Path $payload "$product.exe"))
$Version = "$($meta.ProductMajorPart).$($meta.ProductMinorPart).$($meta.ProductBuildPart)"
$v = [Version]::Parse($Version)
if ($meta.ProductName -ne $product -or $v -le [Version]'0.0.0' -or
    $v.Major -gt 255 -or $v.Minor -gt 255 -or $v.Build -gt 65535) {
    throw 'La versión del lanzador no es válida para Windows Installer. / The launcher version is invalid for Windows Installer.'
}

# Import Windows Installer tables using its documented IDT format.
# Las tablas del MSI se importan en formato IDT documentado por Windows Installer.
function Fila { [string]::Join([char]9, [string[]]$args) }
function Import-Table([string]$Name,[string]$Columns,[string]$Types,[string]$Keys,[string[]]$Rows) {
    $headers = @($Columns.Replace(' ',[char]9),$Types.Replace(' ',[char]9),($Name+' '+$Keys).Replace(' ',[char]9))
    $idt = "$Name.idt"
    $text = ($headers + @($Rows) -join [Environment]::NewLine) + [Environment]::NewLine
    [IO.File]::WriteAllText((Join-Path $stage $idt),$text,$ansi)
    $db.Import($stage,$idt)
}
function Add-Stream([string]$Table,[string]$Name,[string]$Path) {
    $sql = 'INSERT INTO %%TABLE%% (%%Name%%, %%Data%%) VALUES (?, ?)'.Replace('TABLE',$Table).Replace('%%',([string][char]96))
    $view = $db.OpenView($sql)
    $record = $installer.CreateRecord(2)
    try { $record.StringData(1)=$Name; $record.SetStream(2,$Path); $view.Execute($record) }
    finally { $view.Close(); [void][Runtime.InteropServices.Marshal]::FinalReleaseComObject($view); [void][Runtime.InteropServices.Marshal]::FinalReleaseComObject($record) }
}
function Get-StableId([string]$Name) {
    # Stable component IDs follow destinations; product codes follow versions.
    # GUID determinista con espacio de nombres propio. ProductCode varía por versión, ComponentId por destino.
    $sha = [Security.Cryptography.SHA256]::Create()
    try { $bytes=$sha.ComputeHash([Text.Encoding]::UTF8.GetBytes("$upgradeCode/$Name")) }
    finally { $sha.Dispose() }
    $guidBytes = [byte[]]$bytes[0..15]
    $guidBytes[7] = ($guidBytes[7] -band 15) -bor 128
    $guidBytes[8] = ($guidBytes[8] -band 63) -bor 128
    return [Guid]::new($guidBytes).ToString('B').ToUpperInvariant()
}

$ansi = [Text.Encoding]::GetEncoding(1252)
$work = [IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($output)).FullName
$stage = Join-Path $work ('msi-' + [Guid]::NewGuid().ToString('N'))
[void][IO.Directory]::CreateDirectory($stage)
$system = [Environment]::SystemDirectory
$candidate = Join-Path $stage 'candidate.msi'
$cabinet = Join-Path $stage 'panel.cab'
$installer = $null
$db = $null
$pending = $null
try {
    $installer = New-Object -ComObject WindowsInstaller.Installer
    $hashes = @{}
    $components = @()
    $features = @()
    $markers = @()
    $records = @()
    $fileHashes = @()
    $ddf = @('.OPTION EXPLICIT','.Set CabinetNameTemplate=panel.cab','.Set DiskDirectoryTemplate=.','.Set CompressionType=MSZIP','.Set Cabinet=ON','.Set Compress=ON','.Set MaxDiskSize=0')
    $seq = 0
    foreach ($id in $files.Keys) {
        $seq++
        $source = Join-Path $payload $files[$id]
        $stageFile = Join-Path $stage $id
        [IO.File]::Copy($source,$stageFile)
        $hashes[$id] = (Get-FileHash -LiteralPath $stageFile -Algorithm SHA256).Hash
        $ddf += """$id"" ""$id"""
        $name = $files[$id]
        $short = ('P{0:d5}' -f $seq)+[IO.Path]::GetExtension($name).Substring(0,[Math]::Min(4,[IO.Path]::GetExtension($name).Length))
        $components += Fila $id (Get-StableId "app/$name") INSTALLDIR 260 '' "reg$id"
        $features += Fila Panel $id
        $markers += Fila "reg$id" 1 'Software\CodiObertIT\Panel Admin\Components' $id $Version $id
        $file = Get-Item -LiteralPath $stageFile
        $fileVersion = if ($id -eq 'PanelExe') { [Diagnostics.FileVersionInfo]::GetVersionInfo($source).FileVersion } else { '' }
        $records += Fila $id $id "$short|$name" $file.Length $fileVersion '' 512 $seq
        if (!$fileVersion) {
            $hash = $installer.FileHash($stageFile,0)
            try { $fileHashes += Fila $id 0 $hash.IntegerData(1) $hash.IntegerData(2) $hash.IntegerData(3) $hash.IntegerData(4) }
            finally { [void][Runtime.InteropServices.Marshal]::FinalReleaseComObject($hash) }
        }
    }
    Push-Location -LiteralPath $stage
    try {
        [IO.File]::WriteAllLines((Join-Path $stage 'payload.ddf'),$ddf,[Text.Encoding]::ASCII)
        $log = & (Join-Path $system 'makecab.exe') /F payload.ddf 2>&1
        if ($LASTEXITCODE -ne 0 -or ![IO.File]::Exists($cabinet)) { throw "MakeCab: $log" }
    } finally { Pop-Location }

    $db=$installer.OpenDatabase($candidate,3)
    $force = [Environment]::NewLine+[Environment]::NewLine+"1252$([char]9)_ForceCodepage"+[Environment]::NewLine
    [IO.File]::WriteAllText((Join-Path $stage 'codepage.idt'),$force,[Text.Encoding]::ASCII)
    $db.Import($stage,'codepage.idt')
    $productCode=Get-StableId "product/x64/$Version"
    $setupText = Import-PowerShellDataFile -LiteralPath (Join-Path $PSScriptRoot 'Textos.psd1')
    $defaultText = @(foreach ($key in ($setupText.Keys | Sort-Object)) {
        Fila ('Ui' + $key) $setupText[$key][1]
    })
    Import-Table Property 'Property Value' 's72 l0' Property ($defaultText + @(
        Fila ProductCode $productCode
        Fila UpgradeCode $upgradeCode
        Fila ProductName $product
        Fila ProductVersion $Version
        Fila Manufacturer 'CodiObertIT'
        Fila ProductLanguage 1033
        Fila ARPPRODUCTICON 'Panel.ico'
        Fila SecureCustomProperties 'PANEL_OLDER;PANEL_NEWER'
        Fila INSTALLLEVEL 1
        Fila DefaultUIFont Normal
        Fila ErrorDialog ErrorDlg
    ))
    Import-Table Directory 'Directory Directory_Parent DefaultDir' 's72 S72 l255' Directory @(
        Fila TARGETDIR '' SourceDir
        Fila LocalAppDataFolder TARGETDIR '.'
        Fila UserPrograms LocalAppDataFolder Programs
        Fila VendorFolder UserPrograms 'CODIOB~1|CodiObertIT'
        Fila INSTALLDIR VendorFolder 'PANEL~1|Panel Admin'
        Fila ProgramMenuFolder TARGETDIR '.'
    )
    Import-Table Feature 'Feature Feature_Parent Title Description Display Level Directory_ Attributes' 's38 S38 L64 L255 I2 i2 S72 i2' Feature @(
        Fila Panel '' $product 'Herramientas de Windows / Windows admin tools.' 1 1 INSTALLDIR 0
    )
    Import-Table Component 'Component ComponentId Directory_ Attributes Condition KeyPath' 's72 S38 s72 i2 S255 S72' Component $components
    Import-Table FeatureComponents 'Feature_ Component_' 's38 s72' 'Feature_ Component_' $features
    Import-Table Registry 'Registry Root Key Name Value Component_' 's72 i2 l255 L255 L0 s72' Registry $markers
    Import-Table File 'File Component_ FileName FileSize Version Language Attributes Sequence' 's72 s72 l255 i4 S72 S20 I2 i2' File $records
    Import-Table MsiFileHash 'File_ Options HashPart1 HashPart2 HashPart3 HashPart4' 's72 i2 i4 i4 i4 i4' File_ $fileHashes
    Import-Table RemoveFile 'FileKey Component_ FileName DirProperty InstallMode' 's72 s72 L255 s72 i2' FileKey @(
        Fila RemoveAppDir PanelExe '' INSTALLDIR 2
        Fila RemoveVendorDir PanelExe '' VendorFolder 2
    )
    Import-Table Media 'DiskId LastSequence DiskPrompt Cabinet VolumeLabel Source' 'i2 i2 L64 S255 S32 S72' DiskId @(
        Fila 1 $files.Count '' '#panel.cab' '' ''
    )
    Import-Table Icon 'Name Data' 's72 v0' Name @()
    Add-Stream Icon 'Panel.ico' (Join-Path $stage 'Icon')
    Add-Stream _Streams 'panel.cab' $cabinet
    Import-Table Shortcut 'Shortcut Directory_ Name Component_ Target Arguments Description Hotkey Icon_ IconIndex ShowCmd WkDir' 's72 s72 l128 s72 s72 S255 L255 I2 S72 I2 I2 S72' Shortcut @(
        Fila OpenPanel ProgramMenuFolder "PANEL~1|$product" PanelExe '[#PanelExe]' '' 'Herramientas de Windows / Windows admin tools' '' '' '' 1 INSTALLDIR
    )
    Import-Table Upgrade 'UpgradeCode VersionMin VersionMax Language Attributes Remove ActionProperty' 's38 S20 S20 S255 i4 S255 s72' 'UpgradeCode VersionMin VersionMax Language Attributes' @(
        Fila $upgradeCode '' $Version '' 0 '' PANEL_OLDER
        Fila $upgradeCode $Version '' '' 2 '' PANEL_NEWER
    )
    Import-Table LaunchCondition 'Condition Description' 's255 l255' Condition @(
        Fila 'Installed OR VersionNT64' 'Esta edición requiere Windows de 64 bits. / This edition requires 64-bit Windows.'
        Fila 'NOT ALLUSERS' 'Instala este paquete para el usuario actual. / Install this package for the current user.'
        Fila 'Installed OR NOT PANEL_NEWER' 'Ya tienes una versión más reciente. / A newer version is already installed.'
    )
    Import-Table InstallExecuteSequence 'Action Condition Sequence' 's72 S255 I2' Action @(
        Fila FindRelatedProducts '' 25
        Fila LaunchConditions '' 100
        Fila CostInitialize '' 800
        Fila FileCost '' 900
        Fila CostFinalize '' 1000
        Fila InstallValidate '' 1400
        Fila InstallInitialize '' 1500
        Fila RemoveExistingProducts PANEL_OLDER 1510
        Fila ProcessComponents '' 1600
        Fila UnpublishFeatures '' 1800
        Fila RemoveRegistryValues '' 2600
        Fila RemoveShortcuts '' 3200
        Fila RemoveFiles '' 3500
        Fila InstallFiles '' 4000
        Fila CreateShortcuts '' 4500
        Fila WriteRegistryValues '' 5000
        Fila RegisterUser '' 6000
        Fila RegisterProduct '' 6100
        Fila PublishFeatures '' 6300
        Fila PublishProduct '' 6400
        Fila InstallFinalize '' 6600
    )
    # Administrative installations can extract the payload with msiexec /a.
    # La imagen administrativa estándar permite extraer los archivos con msiexec /a.
    Import-Table AdminExecuteSequence 'Action Condition Sequence' 's72 S255 I2' Action @(
        Fila CostInitialize '' 800
        Fila FileCost '' 900
        Fila CostFinalize '' 1000
        Fila InstallValidate '' 1400
        Fila InstallInitialize '' 1500
        Fila InstallAdminPackage '' 3900
        Fila InstallFiles '' 4000
        Fila InstallFinalize '' 6600
    )
    . (Join-Path $PSScriptRoot 'Asistente.ps1')

    $summary=$db.SummaryInformation(20)
    try {
        $summary.Property(1)=[int16]1252
        $summary.Property(2)='Installation Database'
        $summary.Property(3)=$product
        $summary.Property(4)='CodiObertIT'
        $summary.Property(6)="$product $Version · Instalación por usuario / Per-user installation"
        $summary.Property(7)='x64;1033'
        $summary.Property(9)=[Guid]::NewGuid().ToString('B').ToUpperInvariant()
        $summary.Property(14)=500
        $summary.Property(15)=10
        $summary.Property(18)='CodiObertIT · Windows Installer'
        $summary.Persist()
    } finally { [void][Runtime.InteropServices.Marshal]::FinalReleaseComObject($summary) }
    $db.Commit()
    [void][Runtime.InteropServices.Marshal]::FinalReleaseComObject($db)
    $db=$null
    . (Join-Path $PSScriptRoot 'Verificar-Paquete.ps1')
    [void][IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($output))
    $pending = Join-Path ([IO.Path]::GetDirectoryName($output)) ([Guid]::NewGuid().ToString('N')+'.tmp')
    [IO.File]::Copy($candidate,$pending)
    if ([IO.File]::Exists($output)) { [IO.File]::Replace($pending,$output,[NullString]::Value) }
    else { [IO.File]::Move($pending,$output) }
    Write-Output "MSI $Version, $($files.Count) archivos verificados. $output"
} finally {
    if ($db) { [void][Runtime.InteropServices.Marshal]::FinalReleaseComObject($db) }
    if ($installer) { [void][Runtime.InteropServices.Marshal]::FinalReleaseComObject($installer) }
    if ($pending -and [IO.File]::Exists($pending)) { [IO.File]::Delete($pending) }
    $resolved = (Get-Item -LiteralPath $stage).FullName
    if ([IO.Path]::GetDirectoryName($resolved) -eq $work -and [IO.Path]::GetFileName($resolved) -match '^msi-[0-9a-f]{32}$') {
        Remove-Item -LiteralPath $resolved -Force -Recurse
    }
}
