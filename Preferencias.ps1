# Windows PowerShell 5.1. Almacenamiento independiente de WPF. / Storage is independent of WPF.
function New-PreferenceState {
    [pscustomobject]@{Favorites=@(); Admin=$false; CustomItems=@(); Language=''}
}

function Get-PreferenceText($Value, [int]$Limit, [switch]$Optional) {
    if ($null -eq $Value -and $Optional) { return '' }
    if ($Value -isnot [string] -or $Value.Length -gt $Limit -or $Value -match '[\x00-\x1F\x7F]' -or
        (-not $Optional -and [string]::IsNullOrWhiteSpace($Value))) {
        throw [IO.InvalidDataException]::new('Un campo de las preferencias no es válido.')
    }
    return $Value
}

function Get-CustomPreferenceKey($Item) {
    if ($Item.Category -eq 'Apps portables') { return 'portable|' + $Item.File }
    return 'user|' + $Item.Name
}

function ConvertTo-PreferenceState($Value) {
    if ($null -eq $Value -or -not ($Value.PSObject.Properties['Favorites'] -or
        $Value.PSObject.Properties['Admin'] -or $Value.PSObject.Properties['CustomItems'] -or $Value.PSObject.Properties['Language'])) {
        throw [IO.InvalidDataException]::new('Formato de preferencias desconocido.')
    }
    $state = New-PreferenceState
    # Los perfiles antiguos siguen el idioma de Windows. / Legacy profiles follow the Windows display language.
    if ($Value.Language -is [string] -and $Value.Language -in 'es','en') { $state.Language = $Value.Language.ToLowerInvariant() }
    if ($Value.PSObject.Properties['Admin']) {
        $mode = $Value.Admin
        if ($mode -is [string]) {
            $parsed = $false
            if (-not [bool]::TryParse($mode, [ref]$parsed)) { throw [IO.InvalidDataException]::new('Valor de administrador no válido.') }
            $mode = $parsed
        }
        if ($mode -isnot [bool]) { throw [IO.InvalidDataException]::new('Valor de administrador no válido.') }
        $state.Admin = $mode
    }
    $names = [ordered]@{}
    foreach ($name in $Value.Favorites) {
        $normalized = Get-PreferenceText $name 1024
        $names[$normalized] = $true
    }
    $state.Favorites = @($names.Keys)
    $keys = @{}
    $state.CustomItems = @(foreach ($item in $Value.CustomItems) {
        $category = $item.Category
        if ($null -eq $category) { $category = 'Personalizados' }
        if ($category -isnot [string] -or $category -notin @('Personalizados','Apps portables')) {
            throw [IO.InvalidDataException]::new('Categoría de acceso guardado no válida.')
        }
        $entry = [pscustomobject][ordered]@{
            Name=(Get-PreferenceText $item.Name 1024); Category=$category
            File=(Get-PreferenceText $item.File 32767); Arguments=(Get-PreferenceText $item.Arguments 32767 -Optional)
            Description=(Get-PreferenceText $item.Description 32767 -Optional)
        }
        $key = Get-CustomPreferenceKey $entry
        if ($keys.ContainsKey($key)) { throw [IO.InvalidDataException]::new('Acceso guardado duplicado.') }
        $keys[$key] = $true
        $entry
    })
    return $state
}

function Read-PreferenceFile([string]$Path) {
    # File.Exists también devuelve false ante algunos errores de acceso. Solo la ausencia es un perfil vacío.
    # File.Exists can hide access errors. Only a missing file is an empty profile.
    try {
        $stream = [IO.File]::Open($Path, 'Open', 'Read', ([IO.FileShare]::ReadWrite -bor [IO.FileShare]::Delete))
    } catch [IO.FileNotFoundException] { return $null }
      catch [IO.DirectoryNotFoundException] { return $null }
    try {
        if ($stream.Length -gt 8388608) { throw [IO.InvalidDataException]::new('Preferencias superiores a 8 MiB.') }
        $reader = [IO.StreamReader]::new($stream, [Text.UTF8Encoding]::new($false,$true), $true)
        try { $json = $reader.ReadToEnd() } finally { $reader.Dispose() }
    } finally { $stream.Dispose() }
    if (-not $json.TrimStart().StartsWith('{')) { throw [IO.InvalidDataException]::new('Se esperaba un objeto JSON.') }
    $value = ConvertFrom-Json -InputObject $json -ErrorAction Stop
    return ConvertTo-PreferenceState $value
}

function Open-PreferenceStore([string]$Directory, [string]$LegacyPath) {
    $store = [pscustomobject]@{
        Directory=$Directory; Path=(Join-Path $Directory 'preferences.json'); LegacyPath=$LegacyPath
        Baseline=(New-PreferenceState); ReadOnly=$false
    }
    try {
        $loaded = Read-PreferenceFile $store.Path
        if ($null -eq $loaded -and $LegacyPath) { $loaded = Read-PreferenceFile $LegacyPath }
        if ($null -ne $loaded) { $store.Baseline = $loaded }
    } catch { $store.ReadOnly = $true }
    return $store
}

function Merge-PreferenceState($Disk, $Local, $Baseline) {
    # Las diferencias respecto a lo que la ventana mostró permiten combinar ediciones de ventanas distintas.
    # Compare against what each window showed to merge independent edits.
    $favorites = [ordered]@{}
    $before = @{}
    foreach ($name in $Disk.Favorites) { $favorites[$name] = $true }
    foreach ($name in $Baseline.Favorites) { $before[$name] = $true }
    foreach ($name in $Local.Favorites) {
        if (-not $before.ContainsKey($name)) { $favorites[$name] = $true }
        $before.Remove($name)
    }
    foreach ($removed in $before.Keys) { $favorites.Remove($removed) }
    $custom = [ordered]@{}
    $previous = @{}
    foreach ($entry in $Disk.CustomItems) { $custom[(Get-CustomPreferenceKey $entry)] = $entry }
    foreach ($entry in $Baseline.CustomItems) { $previous[(Get-CustomPreferenceKey $entry)] = $entry }
    foreach ($entry in $Local.CustomItems) {
        $key = Get-CustomPreferenceKey $entry
        $old = $previous[$key]
        if (-not $old -or $old.Name -cne $entry.Name -or $old.File -cne $entry.File -or
            $old.Arguments -cne $entry.Arguments -or $old.Description -cne $entry.Description) { $custom[$key] = $entry }
        $previous.Remove($key)
    }
    foreach ($removed in $previous.Keys) { $custom.Remove($removed) }
    $mode = if ($Local.Admin -ne $Baseline.Admin) { $Local.Admin } else { $Disk.Admin }
    $language = if ($Local.Language -ne $Baseline.Language) { $Local.Language } else { $Disk.Language }
    return [pscustomobject]@{ Favorites=@($favorites.Keys); Admin=$mode; CustomItems=@($custom.Values); Language=$language }
}

function Write-PreferenceState($Store, $Desired) {
    if ($Store.ReadOnly) { throw [IO.InvalidDataException]::new('El perfil no se pudo leer. Se conserva el archivo original.') }
    $local = ConvertTo-PreferenceState $Desired
    [void][IO.Directory]::CreateDirectory($Store.Directory)
    $lock = $null
    $staging = $null
    try {
        $lockPath = Join-Path $Store.Directory 'preferences.lock'
        for ($attempt=0; $attempt -lt 24; $attempt++) {
            try {
                $lock = [IO.File]::Open($lockPath, 'OpenOrCreate', 'ReadWrite', 'None')
                break
            } catch [IO.IOException] {
                if ($attempt -eq 23) { throw }
                [Threading.Thread]::Sleep(50)
            }
        }
        $disk = Read-PreferenceFile $Store.Path
        $replacing = $null -ne $disk
        if (-not $disk -and $Store.LegacyPath) { $disk = Read-PreferenceFile $Store.LegacyPath }
        if (-not $disk) { $disk = New-PreferenceState }
        $merged = Merge-PreferenceState $disk $local $Store.Baseline
        $json = ConvertTo-Json -InputObject $merged -Depth 4 -Compress
        $bytes = [Text.Encoding]::UTF8.GetBytes($json)
        if ($bytes.Length + 3 -gt 8388608) { throw [IO.InvalidDataException]::new('Preferencias superiores a 8 MiB.') }
        $staging = Join-Path $Store.Directory ([Guid]::NewGuid().ToString('N') + '.tmp')
        $stream = [IO.File]::Open($staging,'CreateNew','Write','None')
        try { $stream.Write([Text.Encoding]::UTF8.GetPreamble(),0,3); $stream.Write($bytes,0,$bytes.Length); $stream.Flush($true) }
        finally { $stream.Dispose() }
        if ($replacing) { [IO.File]::Replace($staging, $Store.Path, [NullString]::Value) }
        else { [IO.File]::Move($staging, $Store.Path) }
        # Casillas e idioma siguen la elección local. / Keep local UI choices as the next merge baseline.
        $Store.Baseline = ConvertTo-PreferenceState $merged
        $Store.Baseline.Admin = $local.Admin
        $Store.Baseline.Language = $local.Language
        return $merged
    } finally {
        if ($null -ne $lock) { $lock.Dispose() }
        if ($staging -and [IO.File]::Exists($staging)) { [IO.File]::Delete($staging) }
    }
}
