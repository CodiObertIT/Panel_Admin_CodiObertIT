# Native Windows Installer dialogs; coordinates are in dialog units.
# Tablas de la interfaz nativa de Windows Installer. Las coordenadas usan unidades de diálogo.
$dialogs = [Collections.Generic.List[string]]::new()
$controls = [Collections.Generic.List[string]]::new()
$events = [Collections.Generic.List[string]]::new()

function Dialogo($Id,$Title,$First,$Default,$Cancel,[int]$Flags=3) {
    $dialogs.Add((Fila $Id 50 50 384 226 $Flags $Title $First $Default $Cancel))
}
function Control($Dialog,$Id,$Type,$X,$Y,$Width,$Height,$Text,$Next='',$Property='',[int]$Flags=3) {
    $controls.Add((Fila $Dialog $Id $Type $X $Y $Width $Height $Flags $Property $Text $Next ''))
}
function Evento($Dialog,$Control,$Event,$Argument,[int]$Order=1,$Condition='1') {
    $events.Add((Fila $Dialog $Control $Event $Argument $Condition $Order))
}
function Cabecera($Dialog,$Title,$Explanation) {
    Control $Dialog Brand Text 20 15 341 15 '{\Marca}CodiObertIT  /  Panel Admin'
    Control $Dialog Title Text 20 43 344 30 ('{\Titulo}'+$Title)
    Control $Dialog Text Text 20 86 344 62 $Explanation
    Control $Dialog Divider Line 20 185 344 1 ''
}
function Confirmacion($Id,$Title,$Description,$Primary) {
    Dialogo $Id '[ProductName]' Confirm Confirm Cancel
    Cabecera $Id $Title $Description
    Control $Id Confirm PushButton 211 195 76 20 $Primary Cancel
    Control $Id Cancel PushButton 293 195 71 20 '[UiCancel]' Confirm
    Evento $Id Confirm EndDialog Return 2
    Evento $Id Cancel EndDialog Exit
}
function Resultado($Id,$Title,$Description) {
    Dialogo $Id '[ProductName]' Finish Finish Finish
    Cabecera $Id $Title $Description
    Control $Id Finish PushButton 288 195 76 20 '[UiClose]' Finish
    Evento $Id Finish EndDialog Return
}

# La selección solo modifica propiedades de la interfaz MSI.
# The selection sets native MSI control text for this setup session.
Dialogo Language '[ProductName]' Spanish Spanish Cancel
Cabecera Language 'Idioma / Language' 'Selecciona el idioma del asistente. Choose your setup language.'
Control Language Spanish PushButton 20 195 92 20 'Español' English
Control Language English PushButton 120 195 92 20 'English' Cancel
Control Language Cancel PushButton 248 195 116 20 'Cancelar / Cancel' Spanish
$sequence = 1
foreach ($key in ($setupText.Keys | Sort-Object)) {
    Evento Language Spanish ('[Ui' + $key + ']') $setupText[$key][0] $sequence
    $sequence++
}
Evento Language Spanish EndDialog Return $sequence
Evento Language English EndDialog Return
Evento Language Cancel EndDialog Exit

Confirmacion Welcome '[UiInstallTitle]' '[UiInstallBody]' '[UiInstall]'
Control Welcome Version Text 20 153 344 19 '[UiVersion] [ProductVersion]  ·  Windows x64'
Confirmacion Update '[UiUpdateTitle]' '[UiUpdateBody]' '[UiUpdate]'
Confirmacion Remove '[UiRemoveTitle]' '[UiRemoveBody]' '[UiRemove]'
Dialogo Maintenance '[ProductName]' Repair Repair Cancel
Cabecera Maintenance '[UiManageTitle]' '[UiManageBody]'
Control Maintenance Repair PushButton 121 195 76 20 '[UiRepair]' Uninstall
Control Maintenance Uninstall PushButton 203 195 84 20 '[UiRemove]' Cancel
Control Maintenance Cancel PushButton 293 195 71 20 '[UiCancel]' Repair
Evento Maintenance Repair ReinstallMode amus 1
Evento Maintenance Repair Reinstall ALL 2
Evento Maintenance Repair EndDialog Return 3
Evento Maintenance Uninstall NewDialog Remove
Evento Maintenance Cancel EndDialog Exit
# Remove se puede mostrar tanto desde Mantenimiento como desde msiexec /x.
Evento Remove Confirm Remove ALL 1

Dialogo Progress '[ProductName]' Current '' '' 1
Cabecera Progress '[UiProgressTitle]' '[UiProgressBody]'
Control Progress Current Text 20 136 344 22 ''
Control Progress Meter ProgressBar 20 163 344 8 ''
Resultado Success '[UiSuccessTitle]' '[UiSuccessBody]'
Resultado Cancelled '[UiCancelledTitle]' '[UiCancelledBody]'
Resultado Failure '[UiFailureTitle]' '[UiFailureBody]'

Dialogo FilesInUse '[ProductName]' Retry Retry Cancel
Cabecera FilesInUse '[UiInUseTitle]' '[UiInUseBody]'
Control FilesInUse Apps ListBox 20 117 344 57 '' '' FileInUseProcess 7
Control FilesInUse Retry PushButton 121 195 76 20 '[UiRetry]' Ignore
Control FilesInUse Ignore PushButton 203 195 84 20 '[UiContinue]' Cancel
Control FilesInUse Cancel PushButton 293 195 71 20 '[UiCancel]' Retry
Evento FilesInUse Retry EndDialog Retry
Evento FilesInUse Ignore EndDialog Ignore
Evento FilesInUse Cancel EndDialog Exit

Dialogo ErrorDlg '[ProductName]' ErrorText '' '' 65539
Control ErrorDlg ErrorText Text 20 26 344 144 ''
foreach ($button in @('A,[UiAbort],ErrorAbort','C,[UiCancel],ErrorCancel','I,[UiIgnore],ErrorIgnore','N,[UiNo],ErrorNo','O,[UiOk],ErrorOk','R,[UiRetry],ErrorRetry','Y,[UiYes],ErrorYes')) {
    $id,$caption,$result = $button.Split(',')
    Control ErrorDlg $id PushButton 152 195 80 20 $caption
    Evento ErrorDlg $id EndDialog $result
}
Import-Table Dialog 'Dialog HCentering VCentering Width Height Attributes Title Control_First Control_Default Control_Cancel' 's72 i2 i2 i2 i2 I4 L128 s50 S50 S50' Dialog $dialogs
Import-Table Control 'Dialog_ Control Type X Y Width Height Attributes Property Text Control_Next Help' 's72 s50 s20 i2 i2 i2 i2 I4 S50 L0 S50 L50' 'Dialog_ Control' $controls
Import-Table ControlEvent 'Dialog_ Control_ Event Argument Condition Ordering' 's72 s50 s50 l255 S255 I2' 'Dialog_ Control_ Event Argument Condition' $events
Import-Table ListBox 'Property Order Value Text' 's72 i2 l64 L64' 'Property Order' @()
Import-Table TextStyle 'TextStyle FaceName Size Color StyleBits' 's72 l32 i2 I4 I2' TextStyle @(
    Fila Normal 'Segoe UI' 10 '' 0
    Fila Titulo 'Segoe UI' 19 3614484 1
    Fila Marca 'Segoe UI' 10 6515463 1
)
Import-Table EventMapping 'Dialog_ Control_ Event Attribute' 's72 s50 s50 s50' 'Dialog_ Control_ Event' @(
    Fila Progress Meter SetProgress Progress
    Fila Progress Current ActionText Text
)
Import-Table ActionText 'Action Description Template' 's72 L64 L128' Action @(
    Fila InstallFiles 'Copiando archivos / Copying files' ''
    Fila RemoveFiles 'Quitando archivos / Removing files' ''
    Fila CreateShortcuts 'Creando acceso de Inicio / Creating Start shortcut' ''
    Fila RegisterProduct 'Registrando el programa / Registering application' ''
    Fila RemoveShortcuts 'Quitando accesos de Inicio / Removing Start shortcuts' ''
    Fila RemoveExistingProducts 'Actualizando el programa / Upgrading application' ''
)
$endings = @(
    Fila Success '' -1
    Fila Cancelled '' -2
    Fila Failure '' -3
)
$standardUI = @(
    Fila Language '' 50
    Fila CostInitialize '' 800
    Fila FileCost '' 900
    Fila CostFinalize '' 1000
    Fila Progress '' 1250
    Fila ExecuteAction '' 1300
)
Import-Table InstallUISequence 'Action Condition Sequence' 's72 S255 I2' Action ($standardUI+$endings+@(
    Fila FindRelatedProducts '' 25
    Fila LaunchConditions '' 100
    Fila Welcome 'NOT Installed AND NOT PANEL_OLDER' 1100
    Fila Update 'NOT Installed AND PANEL_OLDER' 1110
    Fila Maintenance 'Installed AND NOT REMOVE AND NOT REINSTALL' 1120
    Fila Remove 'Installed AND REMOVE="ALL"' 1115
))
Import-Table AdminUISequence 'Action Condition Sequence' 's72 S255 I2' Action ($standardUI+$endings)
