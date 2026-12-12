# Solo se consultan rutas locales durante la detección automática. Comprueba los
# ancestros desde la raíz para no entrar en un enlace de directorio o volumen.
# Check each ancestor from the drive root. Automatic inventory only traverses local, unlinked paths.
function Resolve-InventoryLocalPath([string]$Path) {
    if ([string]::IsNullOrWhiteSpace($Path)) { return }
    $candidate = [Environment]::ExpandEnvironmentVariables($Path.Trim().Trim('"'))
    if ($candidate -notmatch '^[a-zA-Z]:[\\/][^:*?"<>|\x00-\x1f]*\z') { return }
    try {
        $full = [IO.Path]::GetFullPath($candidate)
        $root = [IO.Path]::GetPathRoot($full)
        $drive = [IO.DriveInfo]::new($root)
        if ($drive.DriveType -notin 'Fixed','Removable','CDRom','Ram') { return }
        $current = $root
        foreach ($part in $full.Substring($root.Length).Split([char[]]'\', [StringSplitOptions]::RemoveEmptyEntries)) {
            $current = [IO.Path]::Combine($current, $part)
            if ([IO.File]::GetAttributes($current) -band [IO.FileAttributes]::ReparsePoint) { return }
        }
        return $full
    } catch {
        # Una entrada de PATH o del registro puede faltar o no permitir lectura.
        # A PATH or registry entry may be missing or unreadable.
        return
    }
}

# Las raíces automáticas ya están validadas. Una carpeta portable puede elegirse explícitamente en red.
# Automatic roots are already validated. A user may explicitly select a network folder for portable apps.
function Get-PanelFolderFiles([string]$Root, [ValidateSet('.lnk','.exe')][string]$Extension) {
    $pending = New-Object 'System.Collections.Generic.Stack[System.IO.DirectoryInfo]'
    $pending.Push([IO.DirectoryInfo]::new($root))
    $skip = [IO.FileAttributes]'ReparsePoint,Hidden,System'
    while ($pending.Count) {
        try { $entries = $pending.Pop().GetFileSystemInfos() } catch { continue }
        foreach ($entry in $entries) {
            if ($entry.Attributes -band $skip) { continue }
            if ($entry -is [IO.DirectoryInfo]) { $pending.Push($entry) }
            elseif ($entry.Extension -eq $Extension) { $entry }
        }
    }
}

function Get-InventoryStartShortcuts([string]$Path) {
    $root = Resolve-InventoryLocalPath $Path
    if ($root) { Get-PanelFolderFiles $root '.lnk' }
}

# Solo enumera accesos y ejecutables. La interfaz decide cuándo abrir el destino.
# Only list shortcuts and executables. The UI decides when to open a target.
# Los nombres proceden del equipo. Las descripciones se traducen en Get-CatalogText.
# Names come from the machine. Get-CatalogText localizes source descriptions.
function Get-DetectedApplications([switch]$IncludePath) {
    $seen = @{}
    $found = New-Object 'System.Collections.Generic.List[object]'
    function Add-Detected([string]$name,[string]$file,[string]$arguments,[string]$description,[string]$category) {
        if (-not $name -or -not $file) { return }
        $key = "$file|$arguments"
        if ($seen.ContainsKey($key)) { return }
        $seen[$key] = $true
        $found.Add([pscustomobject]@{Name=$name; File=$file; Arguments=$arguments; Description=$description; Category=$category})
    }
    $roots = @([Environment]::GetFolderPath('Programs','DoNotVerify'),[Environment]::GetFolderPath('CommonPrograms','DoNotVerify')) | Select-Object -Unique
    foreach ($dir in $roots) {
        foreach ($link in (Get-InventoryStartShortcuts $dir)) {
            Add-Detected ([IO.Path]::GetFileNameWithoutExtension($link.Name)) $link.FullName '' 'Acceso directo del menú Inicio' 'Apps instaladas'
        }
    }
    foreach ($root in @('HKCU:\Software\Microsoft\Windows\CurrentVersion\App Paths','HKLM:\Software\Microsoft\Windows\CurrentVersion\App Paths','HKLM:\Software\WOW6432Node\Microsoft\Windows\CurrentVersion\App Paths')) {
        foreach ($key in (Get-ChildItem -LiteralPath $root -ErrorAction SilentlyContinue)) {
            try { $raw = $key.GetValue('', $null, [Microsoft.Win32.RegistryValueOptions]::DoNotExpandEnvironmentNames) }
            catch { continue }
            finally { $key.Close() }
            if ($raw -isnot [string]) { continue }
            $file = Resolve-InventoryLocalPath $raw
            if ($file -and [IO.File]::Exists($file)) {
                Add-Detected ([IO.Path]::GetFileNameWithoutExtension($file)) $file '' 'Aplicación registrada en App Paths' 'Apps registradas'
            }
        }
    }
    $manifest = [IO.Path]::Combine([Environment]::SystemDirectory,'WindowsPowerShell\v1.0\Modules\StartLayout\StartLayout.psd1')
    if ([IO.File]::Exists($manifest)) {
        try {
            $module = Microsoft.PowerShell.Core\Import-Module -Name $manifest -Scope Local -PassThru -ErrorAction Stop
            $getStartApps = $module.ExportedCommands['Get-StartApps']
            $explorer = [IO.Path]::Combine([Environment]::GetFolderPath('Windows'),'explorer.exe')
            foreach ($app in (& $getStartApps -ErrorAction Stop)) {
                if ([string]::IsNullOrWhiteSpace($app.AppID) -or $app.AppID -match '["\x00-\x1f]') { continue }
                $argument = 'shell:AppsFolder\' + $app.AppID
                if ($argument -match '\s') { $argument = '"' + $argument + '"' }
                Add-Detected $app.Name $explorer $argument 'Aplicación registrada en Inicio; la elevación no se aplica a apps Store' 'Apps de Inicio / Store'
            }
        } catch {
            # La fuente de Inicio es opcional, las otras siguen disponibles.
            # Start is optional. Other inventory sources remain available.
        }
    }
    if ($IncludePath) {
        $directories = @{}
        # GetFiles enumera nombres y atributos del directorio local. También puede
        # mostrar alias de ejecución de Windows sin resolver su destino.
        # Enumerating local files can list Windows execution aliases without resolving their targets.
        $skip = [IO.FileAttributes]'Hidden,System'
        foreach ($dir in ($env:PATH -split ';' | Select-Object -Unique)) {
            $expanded = Resolve-InventoryLocalPath $dir
            if (!$expanded -or $directories.ContainsKey($expanded)) { continue }
            $directories[$expanded] = $true
            try { $files = [IO.DirectoryInfo]::new($expanded).GetFiles('*.exe') } catch { continue }
            foreach ($exe in $files) {
                if ($exe.Attributes -band $skip -or $exe.Extension -ne '.exe') { continue }
                Add-Detected $exe.Name $exe.FullName '' 'Ejecutable disponible en PATH; puede requerir argumentos' 'Ejecutables PATH'
            }
        }
    }
    return @($found.ToArray() | Sort-Object Category,Name)
}
