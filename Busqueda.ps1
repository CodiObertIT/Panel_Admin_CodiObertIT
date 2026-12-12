. (Join-Path $PSScriptRoot 'Catalogo-idiomas.ps1')

function ConvertTo-SearchText([string]$text) {
    if (-not $text) { return '' }
    # ES: La normalización requiere UTF-16 válido, incluso para texto pegado o importado.
    # EN: TextBox and JSON can contain a lone surrogate. Normalization requires valid UTF-16.
    try { $normalized = $text.ToLowerInvariant().Normalize([Text.NormalizationForm]::FormD) }
    catch [ArgumentException] {
        $normalized = [Text.Encoding]::UTF8.GetString([Text.Encoding]::UTF8.GetBytes($text)).ToLowerInvariant().Normalize([Text.NormalizationForm]::FormD)
    }
    $withoutAccents = [regex]::Replace($normalized, '\p{Mn}', '')
    return [regex]::Replace($withoutAccents, '[^\p{L}\p{Nd}]+', ' ').Trim()
}
$searchAliases = @{
    'Direcciones IP' = 'ip ipv4 ipv6 direccion adaptador red address adapter network'
    'Conexiones de red' = 'ip wifi wi fi ethernet adaptador internet conexion adapter connection'
    'Administrador de tareas' = 'tareas procesos rendimiento processes performance'
    'Administrador de dispositivos' = 'driver drivers hardware dispositivos controladores'
    'Servicios' = 'services servicio'
    'Visor de eventos' = 'logs log errores registros errors event viewer'
    'Conexión a escritorio remoto' = 'rdp remote desktop remoto'
    'Firewall avanzado' = 'cortafuegos firewall reglas puertos rules ports'
    'Firewall de Windows' = 'cortafuegos firewall'
    'Programas y características' = 'desinstalar uninstall programas aplicaciones remove programs'
    'Aplicaciones instaladas' = 'desinstalar uninstall programas aplicaciones remove programs'
    'Administración de discos' = 'particiones volumen disco partitions volume disk'
    'Liberador de espacio' = 'limpiar limpieza espacio temporales clean cleanup space temporary files'
    'Editor del Registro' = 'registro registry regedit'
    'Windows Update' = 'actualizaciones actualizar updates upgrade'
    'Windows PowerShell' = 'terminal consola console shell'
    'Símbolo del sistema' = 'terminal consola console cmd comandos commands'
    'Información del sistema' = 'equipo hardware informacion system info'
    'Certificados del usuario' = 'certificados certificates ssl tls usuario user'
    'Certificados del equipo' = 'certificados certificates ssl tls equipo machine computer'
    'Interfaces Wi-Fi' = 'wifi wi fi wlan inalambrica wireless'
    'Wi-Fi: configuración' = 'wifi wi fi wlan inalambrica wireless'
    'Perfiles Wi-Fi guardados' = 'wifi wi fi wlan perfiles profiles'
    'Controladores Wi-Fi' = 'wifi wi fi wlan drivers controladores'
    'Impresoras y escáneres' = 'impresora printer escaner scanner'
    'Sonido' = 'audio altavoces microfono volumen speakers microphone volume'
    'Seguridad de Windows' = 'antivirus defender virus proteccion protection'
    'Programador de tareas' = 'programar tareas scheduled scheduler schedule'
    'Monitor de recursos' = 'cpu ram memoria consumo rendimiento memory usage performance'
    'Diagnóstico de memoria' = 'ram memoria memory test prueba'
    'Estado de BitLocker en consola' = 'cifrado encriptacion encryption bitlocker'
    'Estado de recuperación' = 'recuperacion recovery windows re winre'
}
function New-SearchIndex($entries) {
    foreach ($entry in $entries) {
        # ES: Las entradas sin marca también pueden venir de -CatalogOnly. Esta decisión solo afecta a la búsqueda.
        # EN: Untagged entries can come from -CatalogOnly. This decision affects search metadata only.
        $builtIn = if ($entry.PSObject.Properties['BuiltIn']) { $entry.BuiltIn } else {
            $script:catalogNamesEn.ContainsKey($entry.Name) -and $script:catalogDescriptionsEn.ContainsKey($entry.Description)
        }
        $english = Get-CatalogText $entry $builtIn 'en'
        $name = ConvertTo-SearchText $entry.Name
        $enName = if ($entry.Name -ceq $english.Name) { $name } else { ConvertTo-SearchText $english.Name }
        $aliases = if ($builtIn) { $searchAliases[$entry.Name] }
        # ES: Los espacios delimitan palabras en ambos idiomas sin reconstruir el índice por consulta.
        # EN: Spaces mark word boundaries in both languages without rebuilding the index per query.
        [pscustomobject]@{
            Entry = $entry
            Name = $name
            EnglishName = $enName
            NameText = ' ' + $name + ' ' + $enName + ' '
            CommandText = ' ' + (ConvertTo-SearchText "$($entry.File) $($entry.Arguments)") + ' '
            AliasText = ' ' + (ConvertTo-SearchText $aliases) + ' '
            OtherText = ' ' + (ConvertTo-SearchText "$($entry.Category) $($entry.Description) $($english.Category) $($english.Description)") + ' '
        }
    }
}

function Find-Tools($index, [string]$query) {
    $normalized = ConvertTo-SearchText $query
    if (-not $normalized) {
        foreach ($record in $index) { $record.Entry }
        return
    }
    $terms = @(foreach ($word in ($normalized.Split(' ') | Select-Object -Unique)) {
        if ($word.Length -lt 3) { ' ' + $word + ' ' } else { ' ' + $word }
    })
    $ranked = foreach ($record in $index) {
        $score = 0
        foreach ($term in $terms) {
            if ($record.NameText.Contains($term)) { $score += 40 }
            elseif ($record.CommandText.Contains($term)) { $score += 30 }
            elseif ($record.AliasText.Contains($term)) { $score += 25 }
            elseif ($record.OtherText.Contains($term)) { $score += 8 }
            else { $score = -1; break }
        }
        if ($score -lt 0) { continue }
        if ($record.Name -eq $normalized -or $record.EnglishName -eq $normalized) { $score += 300 }
        elseif ($record.Name.StartsWith($normalized, [StringComparison]::Ordinal) -or
                $record.EnglishName.StartsWith($normalized, [StringComparison]::Ordinal)) { $score += 100 }
        [pscustomobject]@{Entry=$record.Entry; Score=$score; Name=$record.Entry.DisplayName; StableName=$record.Entry.Name}
    }
    $ranked | Sort-Object @{Expression='Score';Descending=$true},Name,StableName | ForEach-Object { $_.Entry }
}
