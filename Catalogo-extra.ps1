# ES: Los accesos ampliados se importan como datos. Sus nombres estables enlazan con Catalogo-idiomas.ps1.
# EN: Extended shortcuts are imported as data. Their stable names link to Catalogo-idiomas.ps1.
$extra = @(
    @('Administración','Administrador ODBC de 64 bits','odbcad32.exe','','Orígenes de datos ODBC'),
    @('Administración','Administrador ODBC de 32 bits',([IO.Path]::Combine([Environment]::GetFolderPath('Windows'), 'SysWOW64\odbcad32.exe')),'','Orígenes de datos para aplicaciones de 32 bits'),
    @('Administración','Servicios de componentes','mmc.exe','comexp.msc','COM+, DCOM y servicios de componentes'),
    @('Administración','Administrador de servidores','ServerManager.exe','','Requiere Windows Server o herramientas instaladas'),
    @('Administración','Usuarios y equipos de Active Directory','mmc.exe','dsa.msc','Requiere RSAT de Active Directory'),
    @('Administración','Dominios y confianzas de AD','mmc.exe','domain.msc','Requiere RSAT'),
    @('Administración','Sitios y servicios de AD','mmc.exe','dssite.msc','Requiere RSAT'),
    @('Administración','Editor ADSI','mmc.exe','adsiedit.msc','Requiere RSAT; edición avanzada de directorio'),
    @('Administración','Administración de directivas de grupo','mmc.exe','gpmc.msc','Requiere RSAT'),
    @('Administración','Conjunto resultante de directivas','mmc.exe','rsop.msc','Consultar directivas aplicadas'),
    @('Administración','Administrador DNS','mmc.exe','dnsmgmt.msc','Requiere RSAT DNS'),
    @('Administración','Administrador DHCP','mmc.exe','dhcpmgmt.msc','Requiere RSAT DHCP'),
    @('Administración','Administrador de IIS','inetmgr.exe','','Requiere consola de administración IIS'),
    @('Administración','Administración de Hyper-V','mmc.exe','virtmgmt.msc','Requiere herramientas Hyper-V'),
    @('Administración','Autoridad de certificación','mmc.exe','certsrv.msc','Requiere herramientas AD CS'),
    @('Administración','Plantillas de certificados','mmc.exe','certtmpl.msc','Requiere herramientas AD CS'),
    @('Administración','Control WMI','mmc.exe','wmimgmt.msc','Propiedades del servicio WMI'),
    @('Administración','Probador de WMI','wbemtest.exe','','Consultar clases e instancias WMI'),
    @('Administración','Política de auditoría','cmd.exe','/k auditpol /get /category:*','Consultar auditoría; puede requerir administrador'),
    @('Administración','Directivas efectivas del usuario','cmd.exe','/k gpresult /r','Resumen de directivas aplicadas'),
    @('Administración','Actualizar directivas','cmd.exe','/k gpupdate','Aplicar cambios de directivas'),
    @('Administración','Tareas programadas en consola','cmd.exe','/k schtasks /query /fo LIST','Consultar tareas'),
    @('Administración','Servicios en consola','cmd.exe','/k sc query','Consultar servicios'),
    @('Administración','Procesos en consola','cmd.exe','/k tasklist /v','Consultar procesos detallados'),
    @('Administración','Usuarios locales en consola','cmd.exe','/k net user','Consultar cuentas locales'),
    @('Administración','Grupos locales en consola','cmd.exe','/k net localgroup','Consultar grupos locales'),
    @('Administración','Identidad y privilegios','cmd.exe','/k whoami /all','Usuario, grupos y privilegios actuales'),
    @('Administración','Sesiones de usuario','cmd.exe','/k query user','Consultar sesiones'),
    @('Red','Estadísticas de interfaces','cmd.exe','/k netstat -e -s','Estadísticas de red por protocolo'),
    @('Red','Tabla ARP','cmd.exe','/k arp -a','Vecinos IPv4 conocidos'),
    @('Red','Adaptadores y estado','cmd.exe','/k netsh interface show interface','Estado de interfaces de red'),
    @('Red','Interfaces Wi-Fi','cmd.exe','/k netsh wlan show interfaces','Estado de interfaces inalámbricas'),
    @('Red','Perfiles Wi-Fi guardados','cmd.exe','/k netsh wlan show profiles','Nombres de perfiles; no revela claves'),
    @('Red','Controladores Wi-Fi','cmd.exe','/k netsh wlan show drivers','Capacidades y controladores inalámbricos'),
    @('Red','Proxy WinHTTP','cmd.exe','/k netsh winhttp show proxy','Consultar proxy usado por servicios'),
    @('Red','Resolución DNS interactiva','cmd.exe','/k nslookup','Escribe un nombre de host para consultar DNS'),
    @('Red','Ayuda de Ping','cmd.exe','/k ping /?','Sintaxis para probar conectividad'),
    @('Red','Ayuda de Tracert','cmd.exe','/k tracert /?','Sintaxis para rastrear rutas'),
    @('Red','Ayuda de Pathping','cmd.exe','/k pathping /?','Sintaxis para estudiar pérdida de paquetes'),
    @('Red','Recursos compartidos en consola','cmd.exe','/k net share','Consultar recursos compartidos'),
    @('Red','Conexiones a recursos','cmd.exe','/k net use','Consultar unidades y conexiones de red'),
    @('Red','Prueba de puerto TCP','powershell.exe','-NoProfile -NoExit -Command "Write-Host ''Ejemplo / Example: Test-NetConnection <host> -Port 443''"','Consola preparada con instrucciones de prueba'),
    @('Discos','Estado de BitLocker en consola','cmd.exe','/k manage-bde -status','Consultar cifrado; puede requerir administrador'),
    @('Discos','Volúmenes y puntos de montaje','cmd.exe','/k mountvol','Consultar volúmenes y sus rutas'),
    @('Discos','Tipos de unidad','cmd.exe','/k fsutil fsinfo drives','Consultar unidades disponibles'),
    @('Discos','Estado de recuperación','cmd.exe','/k reagentc /info','Consultar Windows RE; requiere administrador'),
    @('Discos','Configuración de arranque BCD','cmd.exe','/k bcdedit /enum','Consultar BCD; requiere administrador'),
    @('Discos','Ayuda de Robocopy','cmd.exe','/k robocopy /?','Opciones de copia robusta; no realiza copias'),
    @('Discos','Ayuda de comprobación de disco','cmd.exe','/k chkdsk /?','Opciones de CHKDSK; no inicia reparaciones'),
    @('Diagnóstico','Informe de sistema en consola','cmd.exe','/k systeminfo','Inventario del sistema operativo'),
    @('Diagnóstico','Controladores instalados','cmd.exe','/k driverquery /v','Consultar controladores'),
    @('Diagnóstico','Paquetes de controladores','cmd.exe','/k pnputil /enum-drivers','Enumerar paquetes de terceros'),
    @('Diagnóstico','Estados de suspensión','cmd.exe','/k powercfg /a','Consultar modos de suspensión disponibles'),
    @('Diagnóstico','Solicitudes de energía','cmd.exe','/k powercfg /requests','Consultar bloqueos de suspensión; requiere administrador'),
    @('Diagnóstico','Último evento de activación','cmd.exe','/k powercfg /lastwake','Consultar qué reactivó el equipo'),
    @('Diagnóstico','Dispositivos que pueden activar el equipo','cmd.exe','/k powercfg /devicequery wake_armed','Consultar dispositivos autorizados'),
    @('Diagnóstico','Registros de eventos disponibles','cmd.exe','/k wevtutil el','Enumerar canales de eventos'),
    @('Diagnóstico','Rendimiento de Windows','cmd.exe','/k winsat /?','Consultar opciones de evaluación'),
    @('Seguridad','Control de cuentas de usuario','UserAccountControlSettings.exe','','Ajustar notificaciones UAC'),
    @('Seguridad','Copia de certificados','credwiz.exe','','Asistente de copia de credenciales'),
    @('Seguridad','Directivas de contraseñas','cmd.exe','/k net accounts','Consultar política de cuentas'),
    @('Seguridad','Estado de Defender','powershell.exe','-NoProfile -NoExit -Command "Get-MpComputerStatus | Format-List"','Consultar estado de Microsoft Defender'),
    @('Seguridad','Estado del TPM en consola','powershell.exe','-NoProfile -NoExit -Command "Get-Tpm | Format-List"','Consultar TPM; puede requerir administrador'),
    @('Seguridad','Estado de Secure Boot','powershell.exe','-NoProfile -NoExit -Command "Confirm-SecureBootUEFI"','Consultar arranque seguro; requiere UEFI y administrador'),
    @('Aplicaciones','Microsoft Store','explorer.exe','ms-windows-store:','Abrir tienda de aplicaciones'),
    @('Aplicaciones','Mapa de caracteres','charmap.exe','','Símbolos y caracteres'),
    @('Aplicaciones','Paint','mspaint.exe','','Editor de imágenes'),
    @('Aplicaciones','Teclado en pantalla','osk.exe','','Teclado virtual'),
    @('Aplicaciones','Lupa','magnify.exe','','Ampliación de pantalla'),
    @('Aplicaciones','Narrador','narrator.exe','','Lector de pantalla'),
    @('Aplicaciones','Asistencia rápida','explorer.exe','ms-quick-assist:','Requiere Asistencia rápida instalada'),
    @('Aplicaciones','Asistencia remota clásica','msra.exe','','Asistente de asistencia remota'),
    @('Aplicaciones','Fax y Escáner de Windows','wfs.exe','','Requiere componente instalado'),
    @('Aplicaciones','Windows Media Player clásico','wmplayer.exe','','Requiere componente instalado'),
    @('Aplicaciones','Aplicaciones de la carpeta AppsFolder','explorer.exe','shell:AppsFolder','Ver todas las aplicaciones registradas en Windows'),
    @('Aplicaciones','Paquetes instalados con Winget','cmd.exe','/k winget list','Requiere Winget; puede pedir aceptar términos de sus fuentes'),
    @('Terminales','PowerShell 7','pwsh.exe','-NoProfile -NoExit','Requiere PowerShell 7 instalado'),
    @('Terminales','PowerShell ISE','powershell_ise.exe','','Entorno de scripts Windows PowerShell'),
    @('Terminales','Distribuciones WSL','cmd.exe','/k wsl --list --verbose','Requiere Windows Subsystem for Linux'),
    @('Terminales','Sesión WSL','wsl.exe','','Abrir distribución Linux predeterminada'),
    @('Periféricos','Bluetooth: transferencia de archivos','fsquirt.exe','','Enviar o recibir archivos por Bluetooth'),
    @('Periféricos','Controladores de juegos','control.exe','joy.cpl','Mandos y calibración'),
    @('Periféricos','Propiedades del teclado','control.exe','keyboard','Opciones del teclado'),
    @('Periféricos','Cola de impresión en consola','cmd.exe','/k powershell -NoProfile -Command "Get-Printer | Format-Table -AutoSize"','Consultar impresoras instaladas'),
    @('Periféricos','Mezclador de volumen clásico','sndvol.exe','','Volumen por aplicación')
)
foreach ($entry in $extra) { $catalog += ,$entry }

$settings = @'
Pantalla|display
Sonido y dispositivos de audio|sound
Notificaciones|notifications
Energía y batería|powersleep
Almacenamiento|storagesense
Sensor de almacenamiento|storagepolicies
Multitarea|multitasking
Proyección en este equipo|project
Escritorio remoto: configuración|remotedesktop
Información del dispositivo|about
Portapapeles|clipboard
Bluetooth y dispositivos|bluetooth
Ratón: configuración|mousetouchpad
Panel táctil|devices-touchpad
Teclado: escritura|typing
USB|usb
Reproducción automática|autoplay
Red e Internet|network-status
Wi-Fi: configuración|network-wifi
Ethernet|network-ethernet
VPN|network-vpn
Proxy: configuración|network-proxy
Modo avión|network-airplanemode
Zona con cobertura inalámbrica|network-mobilehotspot
Fondo de escritorio|personalization-background
Colores de Windows|personalization-colors
Pantalla de bloqueo|lockscreen
Temas|themes
Barra de tareas|taskbar
Menú Inicio|personalization-start
Fuentes|fonts
Aplicaciones predeterminadas|defaultapps
Características opcionales: configuración|optionalfeatures
Aplicaciones de inicio|startupapps
Tu información de cuenta|yourinfo
Correo y cuentas|emailandaccounts
Opciones de inicio de sesión|signinoptions
Acceso al trabajo o escuela|workplace
Otros usuarios|otherusers
Sincronizar configuración|sync
Idioma y región|regionlanguage
Fecha y hora: configuración|dateandtime
Voz|speech
Accesibilidad: pantalla|easeofaccess-display
Accesibilidad: lupa|easeofaccess-magnifier
Accesibilidad: narrador|easeofaccess-narrator
Accesibilidad: teclado|easeofaccess-keyboard
Accesibilidad: ratón|easeofaccess-mouse
Accesibilidad: audio|easeofaccess-audio
Accesibilidad: subtítulos|easeofaccess-closedcaptioning
Privacidad: configuración general|privacy
Privacidad: ubicación|privacy-location
Privacidad: cámara|privacy-webcam
Privacidad: micrófono|privacy-microphone
Privacidad: diagnósticos y comentarios|privacy-feedback
Privacidad: aplicaciones en segundo plano|privacy-backgroundapps
Historial de actualizaciones|windowsupdate-history
Opciones avanzadas de Windows Update|windowsupdate-options
Optimización de distribución|delivery-optimization
Recuperación de Windows|recovery
Activación de Windows|activation
Solución de problemas|troubleshoot
Seguridad de Windows: configuración|windowsdefender
Buscar en Windows|search
Permisos de búsqueda|search-permissions
Para desarrolladores|developers
'@
foreach ($line in ($settings -split '\r?\n')) {
    $parts = $line.Split('|')
    $catalog += ,@('Configuración',$parts[0],'explorer.exe',"ms-settings:$($parts[1])",'Página de Configuración; disponibilidad según versión y hardware')
}
$folders = @'
Escritorio|Desktop
Documentos|Personal
Descargas|Downloads
Imágenes|My Pictures
Música|My Music
Vídeos|My Video
Papelera de reciclaje|RecycleBinFolder
Este equipo|MyComputerFolder
Red: explorador|NetworkPlacesFolder
Herramientas administrativas|Administrative Tools
Menú Inicio del usuario|Start Menu
Menú Inicio común|Common Start Menu
Programas del usuario|Programs
Programas comunes|Common Programs
Datos locales de aplicaciones|Local AppData
Datos itinerantes de aplicaciones|AppData
Datos de aplicaciones comunes|Common AppData
Archivos de programa|ProgramFiles
Windows: carpeta del sistema|Windows
System32|System
Enviar a|SendTo
Elementos recientes|Recent
Conexiones de red: carpeta|ConnectionsFolder
Impresoras: carpeta clásica|PrintersFolder
'@
foreach ($line in ($folders -split '\r?\n')) {
    $parts = $line.Split('|')
    $catalog += ,@('Carpetas',$parts[0],'explorer.exe',"shell:$($parts[1])",'Abrir ubicación especial de Windows')
}
