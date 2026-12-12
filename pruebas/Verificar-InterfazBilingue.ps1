#requires -Version 5.1
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$DirectorioProyecto,
    [ValidateSet('Suite','Switch','Reopen')][string]$Phase='Suite'
)

$ErrorActionPreference='Stop'
$project=(Get-Item -LiteralPath $DirectorioProyecto).FullName
if ($Phase -eq 'Suite') {
    # Cada arranque usa un proceso STA nuevo y el mismo perfil desechable.
    # Each launch gets its own STA process and shares only the disposable profile.
    $temp=[IO.Path]::GetFullPath([IO.Path]::GetTempPath()).TrimEnd('\')
    $profileDir=[IO.Directory]::CreateDirectory((Join-Path $temp ('PanelAdmin-ui-'+[Guid]::NewGuid().ToString('N')))).FullName
    try {
        foreach ($step in 'Switch','Reopen') {
            $info=New-Object Diagnostics.ProcessStartInfo
            $info.FileName=[IO.Path]::Combine([Environment]::SystemDirectory,'WindowsPowerShell\v1.0\powershell.exe')
            $info.Arguments='-NoLogo -NoProfile -NonInteractive -STA -ExecutionPolicy RemoteSigned -File "'+$PSCommandPath+'" -DirectorioProyecto "'+$project+'" -Phase '+$step
            $info.UseShellExecute=$false; $info.CreateNoWindow=$true
            $info.RedirectStandardOutput=$true; $info.RedirectStandardError=$true
            $info.EnvironmentVariables['LOCALAPPDATA']=$profileDir
            $info.EnvironmentVariables['PSModulePath']=[IO.Path]::Combine([Environment]::SystemDirectory,'WindowsPowerShell\v1.0\Modules')
            $worker=[Diagnostics.Process]::Start($info)
            try {
                $stdout=$worker.StandardOutput.ReadToEndAsync()
                $stderr=$worker.StandardError.ReadToEndAsync()
                if (!$worker.WaitForExit(60000)) {
                    $worker.Kill()
                    [void]$worker.WaitForExit(5000)
                    throw "WPF $step superó 60 segundos / exceeded 60 seconds."
                }
                $outText=$stdout.GetAwaiter().GetResult()
                $errText=$stderr.GetAwaiter().GetResult()
                if ($worker.ExitCode -ne 0) { throw "WPF $step ($($worker.ExitCode)): $errText$outText" }
                Write-Output $outText.Trim()
            } finally { $worker.Dispose() }
        }
    } finally {
        $resolved=(Get-Item -LiteralPath $profileDir -Force).FullName
        if ([IO.Path]::GetDirectoryName($resolved) -ne $temp -or [IO.Path]::GetFileName($resolved) -notmatch '^PanelAdmin-ui-[a-f0-9]{32}$') {
            throw 'Ruta temporal inesperada / unexpected temporary path.'
        }
        Remove-Item -LiteralPath $resolved -Recurse -Force
    }
    return
}

if ([IO.Path]::GetFileName($env:LOCALAPPDATA) -notmatch '^PanelAdmin-ui-[a-f0-9]{32}$') {
    throw 'La fase interna requiere el perfil temporal de la suite. / The worker requires the disposable test profile.'
}
Add-Type -AssemblyName PresentationFramework
$suiteState=@{Seen=$false; Completed=$false; Failure=''; Count=0}

function Assert-PanelUI([bool]$Passed,[string]$Description) {
    if (!$Passed) { throw $Description }
    $suiteState.Count++
}

function Test-GuideTarget($Button,[string]$Language,[string]$Label) {
    $expected=Join-Path $project ("Manual.{0}.pdf" -f $Language)
    Assert-PanelUI ($Button.Content -ceq $Label -and $Button.Tag -ceq $expected -and [IO.File]::Exists($expected)) "Manual / User guide ($Language)"
}

function Test-PanelWindow($Panel) {
    $picker=$Panel.FindName('languagePicker'); $guide=$Panel.FindName('manualButton')
    $searchBox=$Panel.FindName('search'); $resultList=$Panel.FindName('list')
    $favoritesButton=$Panel.FindName('favorite'); $details=$Panel.FindName('detailName')
    $globalBox=$Panel.FindName('globalSearch'); $nav=$Panel.FindName('navigation')
    $categoryBox=$Panel.FindName('category'); $viewBox=$Panel.FindName('viewMode')
    if ($Phase -eq 'Reopen') {
        Assert-PanelUI ($Panel.Title -ceq 'Panel Admin CodiObertIT — Tool center' -and $picker.SelectedItem -ceq 'English') 'Idioma restaurado al reabrir / language restored at startup'
        Test-GuideTarget $guide en 'User guide'
        $nav.SelectedValue='favorites'
        Assert-PanelUI ($resultList.Items.Count -eq 1 -and $resultList.SelectedItem.DisplayName -ceq 'Task Manager') 'Favorito restaurado / favorite restored'
        return
    }

    Assert-PanelUI ($Panel.Title -ceq 'Panel Admin CodiObertIT — Centro de herramientas' -and $picker.SelectedItem -ceq 'Español') 'Ventana inicial / initial window'
    Assert-PanelUI ($globalBox.Content -ceq 'Buscar en todo') 'Búsqueda en español / Spanish search'
    Test-GuideTarget $guide es 'Manual'
    $searchBox.Text='Task Manager'
    $builtin=@($resultList.Items | Where-Object { $_.BuiltIn -and $_.Name -ceq 'Administrador de tareas' })
    Assert-PanelUI ($builtin.Count -eq 1) 'Consulta cruzada / cross-language search'
    $resultList.SelectedItem=$builtin[0]
    Assert-PanelUI ($details.Text -ceq 'Administrador de tareas') 'Detalle en español / Spanish detail'
    $favoritesButton.RaiseEvent([Windows.RoutedEventArgs]::new([Windows.Controls.Primitives.ButtonBase]::ClickEvent))
    $viewBox.SelectedIndex=1
    $picker.SelectedIndex=1
    Assert-PanelUI ($Panel.Title -ceq 'Panel Admin CodiObertIT — Tool center' -and $globalBox.Content -ceq 'Search all sections') 'Ventana en inglés / English window'
    Test-GuideTarget $guide en 'User guide'
    Assert-PanelUI ($resultList.ContextMenu.Items[0].Header -ceq 'Open with standard permissions') 'Menú contextual / context menu'
    Assert-PanelUI ($searchBox.Text -ceq 'Task Manager' -and $viewBox.SelectedItem -ceq 'Compact list') 'Consulta y vista / query and layout'
    Assert-PanelUI ($resultList.SelectedItem.Name -ceq 'Administrador de tareas' -and $details.Text -ceq 'Task Manager') 'Clave estable y etiqueta / stable key and label'
    Assert-PanelUI ($favoritesButton.Content -like '*Remove*') 'Favorito seleccionado / selected favorite'
    $searchBox.Clear()
    $nav.SelectedValue='favorites'
    Assert-PanelUI ($resultList.Items.Count -eq 1) 'Sección favoritos / favorites section'
    $categoryBox.SelectedItem='System'
    $picker.SelectedIndex=0
    Assert-PanelUI ($categoryBox.SelectedItem -ceq 'Sistema' -and $nav.SelectedValue -ceq 'favorites') 'Conservación de filtros / filters preserved'
    $picker.SelectedIndex=1
    $dialog=New-AccessDialog 'Nombre de prueba'
    try {
        $dialog.Opacity=0; $dialog.ShowInTaskbar=$false; $dialog.Show()
        Assert-PanelUI ($dialog.Title -ceq 'Save shortcut' -and $dialog.FindName('cancelSave').Content -ceq 'Cancel') 'Diálogo de guardado / save dialog'
    } finally { $dialog.Close() }
    $saved=Get-Content -Raw -Encoding UTF8 -LiteralPath (Join-Path $env:LOCALAPPDATA 'Panel Admin CodiObertIT\preferences.json') | ConvertFrom-Json
    Assert-PanelUI ($saved.Language -ceq 'en' -and $saved.Favorites -contains 'Administrador de tareas') 'Preferencias en disco / persisted preferences'
}

# Ejercitar la ventana real sin activar herramientas ni abrir lectores externos.
# Exercise the real window without launching tools or an external PDF reader.
[Windows.EventManager]::RegisterClassHandler([Windows.Window], [Windows.FrameworkElement]::LoadedEvent, [Windows.RoutedEventHandler]{
    param($panel,$eventArgs)
    if ($suiteState.Seen -or $panel -ne $eventArgs.OriginalSource -or !$panel.FindName('languagePicker')) { return }
    $suiteState.Seen=$true
    $panel.Opacity=0; $panel.ShowInTaskbar=$false
    $panel.Add_ContentRendered({
        param($sender,$eventArgs)
        try { Test-PanelWindow $sender; $suiteState.Completed=$true }
        catch { $suiteState.Failure=$_.ToString()+" / "+$_.ScriptStackTrace }
        finally { $sender.Close() }
    })
})
$entry=Join-Path $project 'Panel Admin CodiObertIT.ps1'
if ($Phase -eq 'Switch') { & $entry -Language es } else { & $entry }
if ($suiteState.Failure) { throw $suiteState.Failure }
if (!$suiteState.Completed) { throw 'La ventana WPF no completó la prueba. / WPF did not complete the test.' }
Write-Output ("OK WPF {0}: {1}" -f $Phase,$suiteState.Count)
