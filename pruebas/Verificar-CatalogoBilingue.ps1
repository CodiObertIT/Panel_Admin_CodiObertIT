#requires -Version 5.1
[CmdletBinding()]
param([string]$DirectorioProyecto = (Split-Path $PSScriptRoot -Parent))

$ErrorActionPreference = 'Stop'
. (Join-Path $DirectorioProyecto 'Busqueda.ps1')
$main = Join-Path $DirectorioProyecto 'Panel Admin CodiObertIT.ps1'

# ES: Probar las mismas entradas y el mismo índice que utiliza el panel. Nunca se ejecutan los destinos.
# EN: Exercise the same entries and search index used by the panel. Never execute tool targets.
$canonical = @(& $main -CatalogOnly)
$spanish = @(& $main -CatalogOnly -Language 'es')
$english = @(& $main -CatalogOnly -Language 'en')
if ($canonical.Count -lt 241 -or $english.Count -ne $canonical.Count -or $spanish.Count -ne $canonical.Count) {
    throw 'Catálogo bilingüe incompleto / Incomplete bilingual catalog.'
}
if (@($english | Group-Object Name | Where-Object Count -ne 1).Count) {
    throw 'Nombres ingleses duplicados / Duplicate English names.'
}
$index = @(New-SearchIndex $canonical)
for ($i = 0; $i -lt $canonical.Count; $i++) {
    $original = $canonical[$i]
    if ($spanish[$i].Name -cne $original.Name -or $spanish[$i].Description -cne $original.Description -or
        $spanish[$i].Category -cne $original.Category) {
        throw "Identidad original modificada / Original identity changed: $($original.Name)"
    }
    if ($english[$i].Category -ceq $spanish[$i].Category -or $english[$i].Description -ceq $spanish[$i].Description) {
        throw "Traducción incompleta / Incomplete translation: $($original.Name)"
    }
    foreach ($display in @($spanish[$i], $english[$i])) {
        if (!$display.Name -or !$display.Description -or !$display.Category -or
            $display.File -cne $original.File -or $display.Arguments -cne $original.Arguments) {
            throw "Datos o comando incorrectos / Invalid display data or command: $($original.Name)"
        }
        $results = @(Find-Tools $index $display.Name)
        if (!$results.Count -or $results[0].Name -cne $original.Name) {
            throw "Coincidencia exacta incorrecta / Incorrect exact match: $($display.Name)"
        }
    }
}

# ES: Las consultas pueden combinar idiomas, abreviaturas y términos fuera de orden.
# EN: Queries may mix languages, abbreviations and terms in any order.
foreach ($query in @(
    @('tareas manager', 'Administrador de tareas'),
    @('driver dispositivos', 'Administrador de dispositivos'),
    @('wi fi wireless', 'Interfaces Wi-Fi'),
    @('uninstall programas', 'Aplicaciones instaladas'),
    @('ip', 'Direcciones IP')
)) {
    if (@(Find-Tools $index $query[0]).Name -notcontains $query[1]) {
        throw "Búsqueda sin el resultado esperado / Missing expected search result: $($query[0])"
    }
}

# ES: Un acceso puede llamarse igual que una herramienta integrada o incluir una ruta Unicode.
# EN: A shortcut can share a built-in tool name or contain a Unicode path.
$userItem = [pscustomobject]@{
    Name = 'Servicios'; Category = 'Personalizados'; BuiltIn = $false
    Description = 'Mi herramienta / My tool'; File = 'D:\Mis aplicaciones\工具.exe'; Arguments = '"café"'
}
$display = Get-CatalogText $userItem $false 'en'
if ($display.Name -cne $userItem.Name -or $display.Description -cne $userItem.Description -or
    $display.Category -cne 'Custom shortcuts') { throw 'Acceso de usuario alterado / User shortcut altered.' }
$userIndex = @(New-SearchIndex @($userItem))
if (@(Find-Tools $userIndex 'services').Count -or
    @(Find-Tools $userIndex '工具').Count -ne 1 -or
    @(Find-Tools $userIndex 'cafe').Count -ne 1) {
    throw 'Búsqueda personalizada incorrecta / Incorrect user shortcut search.'
}

$directory = 'D:\Aplicaciones\Herramientas de red'
$portable = [pscustomobject]@{Name='Mi portátil'; Category='Apps portables'; Description="Aplicación de carpeta: $directory"}
$display = Get-CatalogText $portable $false 'en'
if ($display.Name -cne $portable.Name -or $display.Description -cne "Application from folder: $directory" -or
    $display.Category -cne 'Portable apps') { throw 'Ruta portable alterada / Portable path altered.' }

Write-Output ("OK Catálogo bilingüe / Bilingual catalog: {0} tools, {1} exact searches, aliases, shortcuts and paths." -f $canonical.Count, (2 * $canonical.Count))
