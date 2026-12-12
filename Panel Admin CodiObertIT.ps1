#requires -Version 5.1
param([switch]$Check, [switch]$CatalogOnly, [ValidateSet('es','en')][string]$Language)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'Herramientas.ps1')

# Archivo, argumentos y categoría se mantienen separados para evitar interpretar texto como código.
# Keep executable, arguments and category separate so text is never evaluated as code.
$catalog = @(
    @('Sistema','Información del sistema','msinfo32.exe','','Hardware, versión de Windows y diagnóstico'),
    @('Sistema','Propiedades del sistema','SystemPropertiesAdvanced.exe','','Rendimiento, perfiles y variables de entorno'),
    @('Sistema','Configuración de Windows','explorer.exe','ms-settings:','Abrir la configuración de Windows'),
    @('Sistema','Panel de control','control.exe','','Opciones clásicas de Windows'),
    @('Sistema','Administrador de tareas','taskmgr.exe','','Procesos, inicio y rendimiento'),
    @('Sistema','Configuración de arranque','msconfig.exe','','Servicios y opciones de arranque'),
    @('Sistema','Versión de Windows','winver.exe','','Edición y compilación instalada'),
    @('Sistema','Diagnóstico DirectX','dxdiag.exe','','Pantalla, sonido y controladores'),
    @('Sistema','Variables de entorno','rundll32.exe','sysdm.cpl,EditEnvironmentVariables','Editar variables del usuario'),
    @('Sistema','Opciones de energía','control.exe','powercfg.cpl','Planes y suspensión'),
    @('Sistema','Fecha y hora','control.exe','timedate.cpl','Reloj y zona horaria'),
    @('Sistema','Escritorio remoto','SystemPropertiesRemote.exe','','Configurar acceso remoto'),
    @('Administración','Administración de equipos','mmc.exe','compmgmt.msc','Consola general de administración'),
    @('Administración','Servicios','mmc.exe','services.msc','Estado y configuración de servicios'),
    @('Administración','Visor de eventos','mmc.exe','eventvwr.msc','Registros de Windows y aplicaciones'),
    @('Administración','Programador de tareas','mmc.exe','taskschd.msc','Tareas programadas'),
    @('Administración','Administrador de dispositivos','mmc.exe','devmgmt.msc','Dispositivos y controladores'),
    @('Administración','Usuarios y grupos locales','mmc.exe','lusrmgr.msc','Disponible según la edición de Windows'),
    @('Administración','Directivas de grupo','mmc.exe','gpedit.msc','Disponible según la edición de Windows'),
    @('Administración','Seguridad local','mmc.exe','secpol.msc','Disponible según la edición de Windows'),
    @('Administración','Consola MMC vacía','mmc.exe','','Agregar complementos de administración'),
    @('Red','Conexiones de red','control.exe','ncpa.cpl','Adaptadores, direcciones y propiedades'),
    @('Red','Firewall avanzado','mmc.exe','wf.msc','Reglas de entrada y salida'),
    @('Red','Firewall de Windows','control.exe','firewall.cpl','Estado y opciones de firewall'),
    @('Red','Opciones de Internet','control.exe','inetcpl.cpl','Proxy y opciones de Internet'),
    @('Red','Conexión a escritorio remoto','mstsc.exe','','Cliente RDP'),
    @('Red','Carpetas compartidas','mmc.exe','fsmgmt.msc','Recursos, sesiones y archivos abiertos'),
    @('Red','Direcciones IP','cmd.exe','/k ipconfig /all','Ver configuración completa de red'),
    @('Red','Conexiones activas','cmd.exe','/k netstat -ano','Puertos, conexiones y PID'),
    @('Red','Tabla de rutas','cmd.exe','/k route print','Rutas IPv4 e IPv6'),
    @('Red','Caché DNS','cmd.exe','/k ipconfig /displaydns','Consultar registros DNS en caché'),
    @('Red','Limpiar caché DNS','cmd.exe','/k ipconfig /flushdns','Vaciar la caché DNS local'),
    @('Discos','Administración de discos','mmc.exe','diskmgmt.msc','Volúmenes, particiones y unidades'),
    @('Discos','Optimizar unidades','dfrgui.exe','','Desfragmentación y optimización'),
    @('Discos','Liberador de espacio','cleanmgr.exe','','Revisar archivos que pueden eliminarse'),
    @('Discos','Explorador de archivos','explorer.exe','','Archivos y unidades'),
    @('Discos','Carpeta temporal','explorer.exe',$env:TEMP,'Abrir archivos temporales del usuario'),
    @('Discos','Carpeta de inicio','explorer.exe','shell:startup','Programas que se inician con el usuario'),
    @('Discos','Inicio de todos los usuarios','explorer.exe','shell:Common Startup','Carpeta de inicio de todos los usuarios'),
    @('Diagnóstico','Monitor de recursos','resmon.exe','','CPU, memoria, disco y red'),
    @('Diagnóstico','Monitor de rendimiento','perfmon.exe','','Contadores y recopilación de datos'),
    @('Diagnóstico','Historial de confiabilidad','perfmon.exe','/rel','Errores y estabilidad del sistema'),
    @('Diagnóstico','Diagnóstico de memoria','mdsched.exe','','Abrir opciones de prueba y reinicio'),
    @('Diagnóstico','Comprobar archivos del sistema','cmd.exe','/k sfc /verifyonly','Verificación SFC sin reparación; requiere administrador'),
    @('Diagnóstico','Comprobar imagen de Windows','cmd.exe','/k DISM /Online /Cleanup-Image /CheckHealth','Consultar estado de la imagen; requiere administrador'),
    @('Aplicaciones','Programas y características','control.exe','appwiz.cpl','Desinstalación de programas'),
    @('Aplicaciones','Características de Windows','optionalfeatures.exe','','Activar o desactivar componentes'),
    @('Aplicaciones','Aplicaciones instaladas','explorer.exe','ms-settings:appsfeatures','Administrar aplicaciones desde Configuración'),
    @('Aplicaciones','Windows Update','explorer.exe','ms-settings:windowsupdate','Actualizaciones y opciones'),
    @('Aplicaciones','Bloc de notas','notepad.exe','','Editor de texto'),
    @('Aplicaciones','Calculadora','calc.exe','','Calculadora de Windows'),
    @('Aplicaciones','Herramienta Recortes','SnippingTool.exe','','Capturas de pantalla'),
    @('Seguridad','Seguridad de Windows','explorer.exe','windowsdefender:','Protección y estado de seguridad'),
    @('Seguridad','Administrador de credenciales','control.exe','/name Microsoft.CredentialManager','Credenciales de Windows y web'),
    @('Seguridad','Certificados del usuario','mmc.exe','certmgr.msc','Almacenes de certificados del usuario'),
    @('Seguridad','Certificados del equipo','mmc.exe','certlm.msc','Almacenes de certificados del equipo'),
    @('Seguridad','Administración de TPM','mmc.exe','tpm.msc','Estado y administración del TPM'),
    @('Seguridad','Cifrado BitLocker','control.exe','/name Microsoft.BitLockerDriveEncryption','Disponible según la edición de Windows'),
    @('Terminales','Símbolo del sistema','cmd.exe','','Consola CMD'),
    @('Terminales','Windows PowerShell','powershell.exe','-NoProfile -NoExit','Consola PowerShell'),
    @('Terminales','Windows Terminal','wt.exe','','Requiere Windows Terminal instalado'),
    @('Terminales','Editor del Registro','regedit.exe','','Editar el Registro de Windows'),
    @('Periféricos','Sonido','control.exe','mmsys.cpl','Dispositivos de reproducción y grabación'),
    @('Periféricos','Propiedades del ratón','control.exe','main.cpl','Botones, puntero y opciones'),
    @('Periféricos','Impresoras y escáneres','explorer.exe','ms-settings:printers','Administrar impresoras'),
    @('Periféricos','Administración de impresión','mmc.exe','printmanagement.msc','Disponible según la edición de Windows')
)
. (Join-Path $PSScriptRoot 'Catalogo-extra.ps1')
. (Join-Path $PSScriptRoot 'Detectar-aplicaciones.ps1')
$items = @($catalog | ForEach-Object {
    [pscustomobject]@{ Category=$_[0]; Name=$_[1]; File=$_[2]; Arguments=$_[3]; Description=$_[4] }
})
if ($Language) { $script:panelLanguage = $Language }
if ($CatalogOnly) {
    # Mantener el contrato de automatización anterior. / Preserve existing automation by default.
    if (!$Language) { return $items }
    . (Join-Path $PSScriptRoot 'Catalogo-idiomas.ps1')
    foreach ($item in $items) {
        $text = Get-CatalogText $item $true $Language
        [pscustomobject]@{ Category=$text.Category; Name=$text.Name; File=$item.File; Arguments=$item.Arguments; Description=$text.Description }
    }
    return
}
if ($Check) {
    if ($items.Count -lt 230) { throw (Get-PanelText 'CatalogIncomplete') }
    foreach ($item in $items) {
        if (!$item.Name -or !$item.File -or !$item.Category -or !$item.Description) { throw (Get-PanelText 'ToolIncomplete') }
    }
    if (@($items | Group-Object Name | Where-Object Count -gt 1).Count) { throw (Get-PanelText 'DuplicateNames') }
    Write-Output (Get-PanelText 'CatalogValidated' $items.Count)
    exit
}
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()
$baseItems = @($items)
. (Join-Path $PSScriptRoot 'Preferencias.ps1')
$settingsDir = Join-Path $env:LOCALAPPDATA 'Panel Admin CodiObertIT'
$legacySettingsPath = Join-Path $env:LOCALAPPDATA 'IT-Panel\preferences.json'
$script:preferenceStore = Open-PreferenceStore $settingsDir $legacySettingsPath
$settingsPath = $script:preferenceStore.Path
$script:preferencesReadOnly = $script:preferenceStore.ReadOnly
$initialPreferences = ConvertTo-PreferenceState $script:preferenceStore.Baseline
$script:favorites = @($initialPreferences.Favorites)
$script:customItems = @($initialPreferences.CustomItems)
$savedAdmin = $initialPreferences.Admin
$script:languageChoice = $initialPreferences.Language
$script:panelLanguage = if ($Language) { $Language } else { Resolve-PanelLanguage $script:languageChoice }

function Save-Preferences {
    $desired = [pscustomobject]@{Favorites=$script:favorites; CustomItems=$script:customItems; Admin=($true -eq $admin.IsChecked); Language=$script:languageChoice}
    try {
        $saved = Write-PreferenceState $script:preferenceStore $desired
        $script:favorites = @($saved.Favorites)
        $script:customItems = @($saved.CustomItems)
        return $true
    } catch {
        $restored = ConvertTo-PreferenceState $script:preferenceStore.Baseline
        $script:favorites = @($restored.Favorites)
        $script:customItems = @($restored.CustomItems)
        $status.Text = Get-PanelText 'SaveFailed'
        return $false
    }
}
function Launch-Tool([string]$File, [string]$Arguments, [bool]$Elevate = [bool]$admin.IsChecked, [bool]$BuiltIn = $false) {
    if ([string]::IsNullOrWhiteSpace($File)) { return }
    try {
        $info = New-PanelLaunchInfo -File $File -Arguments $Arguments -Elevate $Elevate -BuiltIn $BuiltIn
        $child = [Diagnostics.Process]::Start($info)
        if ($null -ne $child) { $child.Dispose() }
        $status.Text = Get-PanelText 'Opened' $File
    } catch {
        $errorDetail = $_.Exception.GetBaseException()
        if ($errorDetail -is [ComponentModel.Win32Exception] -and $errorDetail.NativeErrorCode -eq 1223) {
            $status.Text = Get-PanelText 'UacCancelled'
            return
        }
        $status.Text = Get-PanelText 'LaunchFailed'
        [void][Windows.Forms.MessageBox]::Show($errorDetail.Message, 'Panel Admin CodiObertIT', 'OK', 'Warning')
    }
}
. (Join-Path $PSScriptRoot 'Interfaz.ps1')
