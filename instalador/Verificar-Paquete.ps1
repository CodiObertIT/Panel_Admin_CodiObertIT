# Reopen the MSI and compare its embedded cabinet against the source payload.
# Reabre el MSI terminado y extrae su CAB. Ninguna comprobación registra el producto en Windows.
$readDb = $installer.OpenDatabase($candidate,0)
function Get-MsiValues([string]$Query,[int]$Fields=1) {
    $queryView = $readDb.OpenView($Query)
    try {
        [void]$queryView.Execute()
        while ($row = $queryView.Fetch()) {
            try { [string]::Join([char]9,[string[]]@(for ($i=1;$i -le $Fields;$i++) { $row.StringData($i) })) }
            finally { [void][Runtime.InteropServices.Marshal]::FinalReleaseComObject($row) }
        }
    } finally { [void]$queryView.Close(); [void][Runtime.InteropServices.Marshal]::FinalReleaseComObject($queryView) }
}
try {
    $meta=$readDb.SummaryInformation(0)
    try {
        if ($meta.Property(7) -ne 'x64;1033' -or $meta.Property(15) -ne 10) { throw 'Arquitectura, idioma o privilegios incorrectos. / Unexpected architecture, language or privileges.' }
    } finally { [void][Runtime.InteropServices.Marshal]::FinalReleaseComObject($meta) }
    $props=@(Get-MsiValues 'SELECT Property, Value FROM Property' 2)
    foreach ($pair in @((Fila ProductCode $productCode),(Fila ProductVersion $Version),(Fila UpgradeCode $upgradeCode))) {
        if ($pair -notin $props) { throw "Propiedad MSI incorrecta / Unexpected MSI property: $pair" }
    }
    $listed=@(Get-MsiValues 'SELECT File, FileName FROM File' 2)
    if ($listed.Count -ne $files.Count) { throw "La tabla File contiene $($listed.Count) filas, se esperaban $($files.Count). / Unexpected File table row count." }
    foreach ($entry in $listed) {
        $id,$name = $entry.Split([char]9)
        if ($files[$id] -cne $name.Split('|')[-1]) { throw "Nombre de archivo MSI inesperado / Unexpected MSI file name: $entry" }
    }
    $upgrades=@(Get-MsiValues 'SELECT ActionProperty FROM Upgrade')
    if ($upgrades.Count -ne 2 -or 'PANEL_OLDER' -notin $upgrades -or 'PANEL_NEWER' -notin $upgrades) { throw 'Faltan reglas de actualización. / Missing upgrade rules.' }
    if ((Get-MsiValues 'SELECT Target FROM Shortcut') -ne '[#PanelExe]') { throw 'Acceso de Inicio incorrecto. / Incorrect Start menu shortcut.' }
    $buttons=@(Get-MsiValues 'SELECT Dialog_, Control_, Event, Argument, Ordering FROM ControlEvent' 5)
    foreach ($event in @(
        Fila Language English EndDialog Return 1
        Fila Language Spanish EndDialog Return ($setupText.Count + 1)
        Fila Maintenance Repair ReinstallMode amus 1
        Fila Maintenance Repair Reinstall ALL 2
        Fila Maintenance Repair EndDialog Return 3
        Fila Remove Confirm Remove ALL 1
        Fila Remove Confirm EndDialog Return 2
    )) {
        if ($event -cnotin $buttons) { throw "Evento de mantenimiento incorrecto / Incorrect maintenance event: $event" }
    }
    foreach ($key in $setupText.Keys) {
        if ((Fila ('Ui'+$key) $setupText[$key][1]) -cnotin $props) { throw "Missing English setup text / Falta el texto inglés del instalador: $key" }
        $eventPrefix = (Fila Language Spanish ('[Ui'+$key+']') $setupText[$key][0]) + [char]9
        if (!@($buttons | Where-Object { $_.StartsWith($eventPrefix, [StringComparison]::Ordinal) }).Count) {
            throw "Falta el texto español del instalador / Missing Spanish setup text: $key"
        }
    }
    $view = $readDb.OpenView("SELECT Data FROM _Streams WHERE Name='panel.cab'")
    try {
        $view.Execute()
        $row=$view.Fetch()
        if (!$row) { throw 'Falta el CAB integrado. / Embedded CAB is missing.' }
        try {
            $data=$row.ReadStream(1,$row.DataSize(1),1)
            $verifiedCab=Join-Path $stage 'verificado.cab'
            [IO.File]::WriteAllBytes($verifiedCab,[Text.Encoding]::GetEncoding(28591).GetBytes($data))
        } finally { [void][Runtime.InteropServices.Marshal]::FinalReleaseComObject($row) }
    } finally { $view.Close(); [void][Runtime.InteropServices.Marshal]::FinalReleaseComObject($view) }
} finally { [void][Runtime.InteropServices.Marshal]::FinalReleaseComObject($readDb) }
$extracted=[IO.Directory]::CreateDirectory((Join-Path $stage 'extraido')).FullName
$log = & (Join-Path $system 'expand.exe') '-F:*' $verifiedCab $extracted 2>&1
if ($LASTEXITCODE -ne 0 -or [IO.Directory]::GetFiles($extracted).Count -ne $files.Count) { throw "Error de extracción del CAB / CAB extraction failed: $log" }
foreach ($id in $files.Keys) {
    $extractedHash=(Get-FileHash -LiteralPath (Join-Path $extracted $id) -Algorithm SHA256).Hash
    $sourceHash=(Get-FileHash -LiteralPath (Join-Path $payload $files[$id]) -Algorithm SHA256).Hash
    if ($hashes[$id] -ne $extractedHash -or $hashes[$id] -ne $sourceHash) { throw "No coincide el SHA-256 de / SHA-256 mismatch for $($files[$id])." }
}
