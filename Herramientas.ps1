# Resolución del catálogo distribuido. Los destinos escritos por el usuario se tratan por separado.
# Resolve built-ins separately from user-entered targets.
. (Join-Path $PSScriptRoot 'Idiomas.ps1')
function Resolve-PanelProgram([string]$Name, [bool]$Elevate) {
    $system = [Environment]::SystemDirectory
    $windows = [Environment]::GetFolderPath('Windows')
    switch ($Name) {
        'explorer.exe' { return [IO.Path]::Combine($windows, $Name) }
        'regedit.exe' { return [IO.Path]::Combine($windows, $Name) }
        'powershell.exe' { return [IO.Path]::Combine($system, 'WindowsPowerShell\v1.0', $Name) }
        'powershell_ise.exe' { return [IO.Path]::Combine($system, 'WindowsPowerShell\v1.0', $Name) }
        'wbemtest.exe' { return [IO.Path]::Combine($system, 'wbem', $Name) }
        'inetmgr.exe' { return [IO.Path]::Combine($system, 'inetsrv', $Name) }
        'wmplayer.exe' {
            foreach ($folder in 'ProgramFiles','ProgramFilesX86') {
                $base = [Environment]::GetFolderPath($folder)
                if (!$base) { continue }
                $player = [IO.Path]::Combine($base, 'Windows Media Player', $Name)
                if ([IO.File]::Exists($player)) { return $player }
            }
            throw (Get-PanelText 'NoMediaPlayer')
        }
        'pwsh.exe' {
            $standard = [IO.Path]::Combine([Environment]::GetFolderPath('ProgramFiles'), 'PowerShell\7', $Name)
            if ([IO.File]::Exists($standard)) { return $standard }
        }
    }
    $program = [IO.Path]::Combine($system, $Name)
    if (![IO.File]::Exists($program) -and $Name -in 'pwsh.exe','wt.exe','winget.exe','SnippingTool.exe','mspaint.exe') {
        if (!$Elevate) {
            # LocalApplicationData puede estar redirigida para el proceso anfitrión.
            # The host process may redirect LocalApplicationData.
            $roots = @([Environment]::GetFolderPath('LocalApplicationData'),
                [IO.Path]::Combine([Environment]::GetFolderPath('UserProfile'), 'AppData\Local'))
            foreach ($root in $roots) {
                $aliasPath = [IO.Path]::Combine($root, 'Microsoft\WindowsApps', $Name)
                if ([IO.File]::Exists($aliasPath)) { return $aliasPath }
            }
        }
        throw (Get-PanelText 'ProgramNotFound')
    }
    return $program
}

function Test-PanelProcessElevated {
    $identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    try {
        $principal = [Security.Principal.WindowsPrincipal]::new($identity)
        return $principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    } finally { $identity.Dispose() }
}

function New-PanelLaunchInfo {
    param([string]$File, [string]$Arguments, [bool]$Elevate = $false, [bool]$BuiltIn = $false)
    if ($File -match '[\x00-\x1f]' -or $Arguments.IndexOf([char]0) -ge 0 -or $File.Length -gt 32767 -or $Arguments.Length -gt 32767) {
        throw (Get-PanelText 'InvalidTarget')
    }
    $target = [Environment]::ExpandEnvironmentVariables($File.Trim())
    $argsText = [Environment]::ExpandEnvironmentVariables($Arguments)
    if ($target.Length -gt 32767 -or $argsText.Length -gt 32767) { throw (Get-PanelText 'ExpandedLimit') }
    if (!$target -or $target -match '[\x00-\x1f"]' -or $argsText.Contains([char]0)) {
        throw (Get-PanelText 'InvalidQuotes')
    }

    $system = [Environment]::SystemDirectory
    $privileged = $Elevate -or (Test-PanelProcessElevated)
    if ($BuiltIn) {
        if ($target -match '^[\w.-]+\.exe$') {
            $target = Resolve-PanelProgram $target $privileged
        }
        $programName = [IO.Path]::GetFileName($target)
        if ($programName -eq 'powershell.exe' -or ($programName -eq 'cmd.exe' -and $argsText -like '/k powershell *')) {
            # La autocarga de los cmdlets del catálogo debe usar los módulos de Windows.
            # Catalog cmdlets should autoload only Windows modules.
            $argsText = $argsText.Replace('-Command "', '-Command "$env:PSModulePath = [IO.Path]::Combine($PSHOME, ''Modules''); ')
        }
        if ($programName -eq 'cmd.exe' -and $argsText -match '^/k ([\w-]+)( .*)?$') {
            $toolName = $Matches[1] + '.exe'
            $tail = $Matches[2]
            $command = Resolve-PanelProgram $toolName $privileged
            # CMD /k retira el primer y último delimitador. El par interior protege la ruta.
            # CMD /k removes the outer quotes. The inner pair protects the path.
            $argsText = '/d /k ""' + $command + '"' + $tail + '"'
        } elseif ($programName -eq 'cmd.exe' -and !$argsText) {
            $argsText = '/d'
        } elseif ($programName -in 'mmc.exe','control.exe' -and $argsText -match '^[\w.-]+\.(msc|cpl)$') {
            $argsText = '"' + [IO.Path]::Combine($system, $argsText) + '"'
        } elseif ($programName -eq 'rundll32.exe' -and $argsText -eq 'sysdm.cpl,EditEnvironmentVariables') {
            $argsText = '"' + [IO.Path]::Combine($system, 'sysdm.cpl') + '",EditEnvironmentVariables'
        }
    } elseif ($privileged) {
        if ($target -match '^[\w.-]+\.exe$') {
            $target = Resolve-PanelProgram $target $true
        }
        $resolved = Resolve-InventoryLocalPath $target
        if (!$resolved -or [IO.Path]::GetExtension($resolved) -ine '.exe' -or ![IO.File]::Exists($resolved)) {
            throw (Get-PanelText 'AdminExe')
        }
        $target = $resolved
    }

    $info = New-Object Diagnostics.ProcessStartInfo
    $info.FileName = $target
    $info.Arguments = $argsText
    $info.UseShellExecute = $true
    if ($BuiltIn -or $privileged) { $info.WorkingDirectory = $system }
    $explorer = [IO.Path]::Combine([Environment]::GetFolderPath('Windows'), 'explorer.exe')
    if ($Elevate -and $target -ine $explorer) { $info.Verb = 'runas' }
    return $info
}

function Export-PanelCatalog {
    param([Parameter(Mandatory)]$Entries, [Parameter(Mandatory)][string]$Path)
    $destination = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Path)
    $folder = [IO.Path]::GetDirectoryName($destination)
    $temp = [IO.Path]::Combine($folder, [IO.Path]::GetRandomFileName())
    try {
        $Entries | ForEach-Object {
            $row = [ordered]@{}
            foreach ($field in 'Name','Category','File','Arguments','Description') {
                $value = [string]$_.$field
                if ($value -match '^\s*[=+@\-\uFF1D\uFF0B\uFF0D\uFF20]' -or $value -match '^[\t\r\n]') { $value = "'" + $value }
                $row[$field] = $value
            }
            [pscustomobject]$row
        } | Export-Csv -LiteralPath $temp -NoTypeInformation -Encoding UTF8 -ErrorAction Stop
        if ([IO.File]::Exists($destination)) { [IO.File]::Replace($temp, $destination, [NullString]::Value) }
        else { [IO.File]::Move($temp, $destination) }
    } finally {
        if ([IO.File]::Exists($temp)) { [IO.File]::Delete($temp) }
    }
}
