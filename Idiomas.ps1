# Recursos compartidos por WPF y los servicios. / Shared WPF and service resources.
$script:panelStrings = @{
    WindowTitle = @{ es = 'Panel Admin CodiObertIT — Centro de herramientas'; en = 'Panel Admin CodiObertIT — Tool center' }
    NavSections = @{ es = 'Secciones del panel'; en = 'Panel sections' }
    Device = @{ es = 'Equipo local'; en = 'Local computer' }
    Dashboard = @{ es = 'Centro de herramientas'; en = 'Tool center' }
    ScanHelp = @{ es = 'Actualizar el inventario de aplicaciones del equipo'; en = 'Refresh this computer''s application inventory' }
    Scan = @{ es = 'Detectar aplicaciones'; en = 'Detect apps' }
    SearchHelp = @{ es = 'Buscar por nombre, categoría, descripción o comando (Ctrl+F)'; en = 'Search by name, category, description or command (Ctrl+F)' }
    Search = @{ es = 'Buscar herramientas'; en = 'Search tools' }
    SearchHint = @{ es = 'Buscar herramientas o comandos…'; en = 'Search tools or commands…' }
    ClearSearchHelp = @{ es = 'Borrar búsqueda (Esc)'; en = 'Clear search (Esc)' }
    ClearSearch = @{ es = 'Borrar búsqueda'; en = 'Clear search' }
    Admin = @{ es = 'Ejecutar como administrador'; en = 'Run as administrator' }
    AdminHelp = @{ es = 'Solicitar elevación al abrir una herramienta compatible'; en = 'Request elevation when opening a supported tool' }
    WindowsTools = @{ es = 'herramientas de Windows'; en = 'Windows tools' }
    DetectedApps = @{ es = 'aplicaciones detectadas'; en = 'detected apps' }
    FavoriteCount = @{ es = 'favoritos'; en = 'favorites' }
    ResultsView = @{ es = 'Vista de resultados'; en = 'Results view' }
    ChangeView = @{ es = 'Cambiar la presentación'; en = 'Change the results layout' }
    FilterCategory = @{ es = 'Filtrar por categoría'; en = 'Filter by category' }
    SearchAll = @{ es = 'Buscar en todo'; en = 'Search all sections' }
    SearchAllHelp = @{ es = 'Incluir todas las secciones cuando haya texto de búsqueda'; en = 'Include all sections when a search term is entered' }
    ResetFilters = @{ es = 'Limpiar filtros'; en = 'Clear filters' }
    Tools = @{ es = 'Herramientas'; en = 'Tools' }
    Empty = @{ es = 'Sin coincidencias. Prueba otro término o limpia los filtros.'; en = 'No matches. Try another term or clear the filters.' }
    ToolDetail = @{ es = 'Detalle de herramienta'; en = 'Tool details' }
    Command = @{ es = 'Comando'; en = 'Command' }
    ToolCommand = @{ es = 'Comando de la herramienta'; en = 'Tool command' }
    NormalPermissions = @{ es = 'Permisos normales · UAC si la herramienta lo requiere'; en = 'Standard permissions · UAC if the tool requires it' }
    AdminPermissions = @{ es = 'Solicitar administrador · Windows mostrará UAC cuando corresponda'; en = 'Request administrator access · Windows will show UAC when needed' }
    OpenTool = @{ es = 'Abrir herramienta'; en = 'Open tool' }
    AddFavorite = @{ es = 'Añadir a favoritos'; en = 'Add to favorites' }
    LoadLauncher = @{ es = 'Cargar en el lanzador'; en = 'Load in launcher' }
    LauncherHelp = @{ es = 'Mostrar u ocultar el lanzador de comandos'; en = 'Show or hide the command launcher' }
    Launcher = @{ es = 'Lanzador de comandos'; en = 'Command launcher' }
    Target = @{ es = 'Destino'; en = 'Target' }
    Arguments = @{ es = 'Argumentos'; en = 'Arguments' }
    TargetHelp = @{ es = 'Programa, archivo, carpeta o URL'; en = 'Program, file, folder or URL' }
    LauncherTarget = @{ es = 'Destino del lanzador'; en = 'Launcher target' }
    TargetHint = @{ es = 'Programa, archivo o carpeta'; en = 'Program, file or folder' }
    Browse = @{ es = 'Examinar'; en = 'Browse' }
    BrowseHelp = @{ es = 'Seleccionar un archivo'; en = 'Select a file' }
    LauncherArgs = @{ es = 'Argumentos del lanzador'; en = 'Launcher arguments' }
    ArgsHint = @{ es = 'Opcionales'; en = 'Optional' }
    Run = @{ es = 'Ejecutar'; en = 'Run' }
    Save = @{ es = 'Guardar'; en = 'Save' }
    SaveHelp = @{ es = 'Guardar un acceso con este destino y argumentos'; en = 'Save a shortcut with this target and arguments' }
    IncludePath = @{ es = 'Incluir ejecutables de PATH'; en = 'Include PATH executables' }
    PathHelp = @{ es = 'Incluir los ejecutables de directorios locales del PATH'; en = 'Include executables from local PATH directories' }
    AddFolder = @{ es = 'Añadir carpeta de apps'; en = 'Add app folder' }
    ExportCsv = @{ es = 'Exportar catálogo CSV'; en = 'Export catalog to CSV' }
    SaveShortcut = @{ es = 'Guardar acceso'; en = 'Save shortcut' }
    ShortcutIntro = @{ es = 'Podrás abrirlo desde Mis accesos.'; en = 'You can open it from My shortcuts.' }
    ShortcutName = @{ es = 'Nombre del acceso'; en = 'Shortcut name' }
    EnterName = @{ es = 'Escribe un nombre antes de guardar.'; en = 'Enter a name before saving.' }
    Cancel = @{ es = 'Cancelar'; en = 'Cancel' }
    Language = @{ es = 'Idioma / Language'; en = 'Language / Idioma' }
    Manual = @{ es = 'Manual'; en = 'User guide' }
    ManualHelp = @{ es = 'Abrir el manual en español'; en = 'Open the English user guide' }
    ManualError = @{ es = 'No se pudo abrir el manual. Comprueba que el PDF esté junto al programa y que Windows tenga un lector de PDF.'; en = 'Could not open the user guide. Check that the PDF is beside the program and that a PDF reader is available.' }
    Cards = @{ es = 'Tarjetas'; en = 'Cards' }
    CompactList = @{ es = 'Lista compacta'; en = 'Compact list' }
    MoreAddresses = @{ es = '+{0} direcciones más'; en = '+{0} more addresses' }
    NoIPv4 = @{ es = 'Sin IPv4 activa'; en = 'No active IPv4 address' }
    NoIPv4Hint = @{ es = 'No hay direcciones IPv4 en interfaces activas.'; en = 'Active network interfaces have no IPv4 addresses.' }
    IpUnavailable = @{ es = 'IP no disponible'; en = 'IP unavailable' }
    NetworkUnavailable = @{ es = 'No se pudo consultar la configuración de red.'; en = 'Could not read the network configuration.' }
    AllTools = @{ es = 'Todas las herramientas'; en = 'All tools' }
    Favorites = @{ es = 'Favoritos'; en = 'Favorites' }
    Installed = @{ es = 'Aplicaciones instaladas'; en = 'Installed apps' }
    MyShortcuts = @{ es = 'Mis accesos'; en = 'My shortcuts' }
    SelectTool = @{ es = 'Selecciona una herramienta'; en = 'Select a tool' }
    SelectDetail = @{ es = 'Consulta su descripción y el comando antes de abrirla.'; en = 'Review its description and command before opening it.' }
    RemoveStar = @{ es = '★  Quitar de favoritos'; en = '★  Remove from favorites' }
    AddStar = @{ es = '☆  Añadir a favoritos'; en = '☆  Add to favorites' }
    ResultSingle = @{ es = '1 resultado'; en = '1 result' }
    ResultMany = @{ es = '{0} resultados'; en = '{0} results' }
    ListHint = @{ es = 'Doble clic o Intro para abrir · Clic derecho para más opciones'; en = 'Double-click or press Enter to open · Right-click for more options' }
    GlobalResults = @{ es = 'Resultados en todo el equipo'; en = 'Results across this computer' }
    AllCategories = @{ es = 'Todas las categorías'; en = 'All categories' }
    Scanning = @{ es = 'Detectando aplicaciones del equipo…'; en = 'Looking for apps on this computer…' }
    ReadOnlyProfile = @{ es = 'No se pudieron leer las preferencias. Se conservan en disco para su recuperación.'; en = 'Could not read your preferences. The file has been kept for recovery.' }
    ScanError = @{ es = 'No se pudo completar la detección: {0}'; en = 'Could not finish detecting apps: {0}' }
    ProgramsFilter = @{ es = 'Programas y accesos|*.exe;*.lnk;*.msc;*.cpl;*.bat;*.cmd|Todos los archivos|*.*'; en = 'Programs and shortcuts|*.exe;*.lnk;*.msc;*.cpl;*.bat;*.cmd|All files|*.*' }
    CsvFilter = @{ es = 'Catálogo CSV (*.csv)|*.csv'; en = 'CSV catalog (*.csv)|*.csv' }
    CsvFile = @{ es = 'Panel Admin CodiObertIT-catalogo.csv'; en = 'Panel Admin CodiObertIT-catalog.csv' }
    Exported = @{ es = 'Catálogo exportado.'; en = 'Catalog exported.' }
    ExportError = @{ es = 'Error al exportar: {0}'; en = 'Could not export: {0}' }
    EnterTarget = @{ es = 'Introduce un destino antes de guardar.'; en = 'Enter a target before saving.' }
    MyShortcut = @{ es = 'Mi acceso'; en = 'My shortcut' }
    ShortcutSaved = @{ es = 'Acceso guardado en Mis accesos.'; en = 'Shortcut saved in My shortcuts.' }
    SelectFolder = @{ es = 'Selecciona la carpeta de apps portables. Se añadirán sus EXE y subcarpetas sin ejecutarlos.'; en = 'Choose a portable apps folder. Executables in this folder and its subfolders will be added without running them.' }
    Imported = @{ es = 'Se han añadido {0} ejecutables de la carpeta.'; en = 'Added {0} executables from the folder.' }
    ImportError = @{ es = 'No se pudo importar: {0}'; en = 'Could not import: {0}' }
    OpenStandard = @{ es = 'Abrir con permisos normales'; en = 'Open with standard permissions' }
    OpenAdmin = @{ es = 'Abrir como administrador'; en = 'Open as administrator' }
    CopyCommand = @{ es = 'Copiar comando'; en = 'Copy command' }
    ToggleFavorite = @{ es = 'Añadir / quitar favorito'; en = 'Toggle favorite' }
    RemoveShortcut = @{ es = 'Eliminar acceso guardado'; en = 'Delete saved shortcut' }
    Copied = @{ es = 'Comando copiado.'; en = 'Command copied.' }
    SaveFailed = @{ es = 'No se han guardado los cambios. Revisa las preferencias y los permisos de la carpeta.'; en = 'Changes could not be saved. Check your preferences and folder permissions.' }
    Opened = @{ es = 'Abierto: {0}'; en = 'Opened: {0}' }
    UacCancelled = @{ es = 'Se canceló la solicitud de administrador.'; en = 'The administrator request was canceled.' }
    LaunchFailed = @{ es = 'No se ha abierto la herramienta.'; en = 'Could not open the tool.' }
    NoMediaPlayer = @{ es = 'Windows Media Player clásico no está instalado.'; en = 'Classic Windows Media Player is not installed.' }
    ProgramNotFound = @{ es = 'No se encontró el programa en una ubicación compatible con este modo. Comprueba su instalación o elige su ejecutable desde el lanzador.'; en = 'The program was not found in a location supported by this mode. Check its installation or select its executable in the launcher.' }
    InvalidTarget = @{ es = 'El destino o los argumentos contienen caracteres no válidos o exceden el límite de Windows.'; en = 'The target or arguments contain invalid characters or exceed the Windows length limit.' }
    ExpandedLimit = @{ es = 'El destino o los argumentos expandidos exceden el límite de Windows.'; en = 'The expanded target or arguments exceed the Windows length limit.' }
    InvalidQuotes = @{ es = 'Introduce un destino válido sin comillas externas ni caracteres de control.'; en = 'Enter a valid target without outer quotes or control characters.' }
    AdminExe = @{ es = 'Para solicitar administrador, selecciona un archivo EXE local sin redirecciones. Los accesos directos, documentos y protocolos se abren en modo normal.'; en = 'To request administrator access, select a local EXE without redirects. Open shortcuts, documents and protocols with standard permissions.' }
    CatalogIncomplete = @{ es = 'Catálogo incompleto.'; en = 'The catalog is incomplete.' }
    ToolIncomplete = @{ es = 'Herramienta sin datos obligatorios.'; en = 'A tool is missing required data.' }
    DuplicateNames = @{ es = 'Nombres de herramienta duplicados.'; en = 'Duplicate tool names.' }
    CatalogValidated = @{ es = 'Catálogo validado: {0} herramientas.'; en = 'Catalog validated: {0} tools.' }
}

function Resolve-PanelLanguage([string]$Choice) {
    if ($Choice -in 'es','en') { return $Choice.ToLowerInvariant() }
    if ([Globalization.CultureInfo]::CurrentUICulture.TwoLetterISOLanguageName -eq 'es') { return 'es' }
    return 'en'
}

# Sin preferencias, usar el idioma de Windows. / Use the Windows display language on first launch.
$script:panelLanguage = Resolve-PanelLanguage ''

function Get-PanelText([string]$Key, [object[]]$Values = @()) {
    $message = $script:panelStrings[$Key][$script:panelLanguage]
    if ($Values.Count) { return $message -f $Values }
    return $message
}

function Set-PanelWindowLanguage($Window, [string]$Language) {
    $script:panelLanguage = Resolve-PanelLanguage $Language
    $culture = if ($script:panelLanguage -eq 'es') { 'es-ES' } else { 'en-US' }
    $Window.Language = [Windows.Markup.XmlLanguage]::GetLanguage($culture)
    # DynamicResource actualiza también lectores de pantalla y ayudas.
    # DynamicResource updates screen reader names and tooltips as well.
    foreach ($key in $script:panelStrings.Keys) {
        $Window.Resources["Ui.$key"] = $script:panelStrings[$key][$script:panelLanguage]
    }
}
