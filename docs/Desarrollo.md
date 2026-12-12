# Desarrollo · Development

[Español](#español) · [English](#english)

## Español

### Arquitectura

`Lanzador.cs` es el punto de entrada nativo. Arranca Windows PowerShell 5.1 en STA y mantiene las directivas de ejecución del equipo. `Panel Admin CodiObertIT.ps1` ensambla el catálogo y los servicios. `Interfaz.ps1` conecta los eventos con las ventanas de `Interfaz.xaml` y `Guardar-acceso.xaml`. `Herramientas.ps1` comprueba los destinos y permisos y prepara los procesos y el CSV. `Detectar-aplicaciones.ps1` lee el inventario local y `Preferencias.ps1` guarda las elecciones por usuario. El panel no necesita servicios externos para traducir, buscar ni abrir los manuales.

### Traducir sin romper los accesos

1. Edita `Idiomas.ps1` para las etiquetas, mensajes y ayudas de WPF. Añade ambas traducciones a la misma clave y conserva los índices de formato, por ejemplo `{0}`. Las ventanas enlazan a recursos `Ui.*` que se actualizan al cambiar el idioma.
2. Define una herramienta en el catálogo principal o en `Catalogo-extra.ps1` y completa su nombre, categoría y descripción en `Catalogo-idiomas.ps1`. Los nombres originales identifican los favoritos antiguos. Los textos visibles se calculan aparte. Los ejecutables, los argumentos, los protocolos y los nombres introducidos por el usuario conservan su valor. Añade sinónimos de búsqueda a `Busqueda.ps1` si procede.
3. Edita las cadenas del asistente MSI en `instalador/Textos.psd1`. Cada clave contiene el texto en español y en inglés, en ese orden. Conserva los identificadores de componentes y el UpgradeCode para permitir actualizaciones desde versiones anteriores.
4. Actualiza el manual en ambos idiomas y los PDFs del directorio raíz. Los archivos `.ps1` y `.psd1` usan UTF-8 con BOM para Windows PowerShell 5.1.

### Compilar y comprobar

Trabaja desde una consola Windows PowerShell 5.1 x64 en modo STA. `Compilar.ps1` compila el lanzador con el compilador de .NET Framework, valida la sintaxis y los XAML, crea el MSI con el servicio de automatización de Windows Installer y MakeCab, y comprueba el contenido del CAB y el ZIP por SHA-256. Para regenerar los PDF, consulta las [instrucciones del manual](manual/README.md). Los dos artefactos quedan en `salida`. `pruebas/Verificar.ps1` prueba el contenido extraído con un perfil temporal. Para comparar las entradas sin lanzar las herramientas, ejecuta el script principal con `-CatalogOnly -Language es` o `-CatalogOnly -Language en`.

~~~powershell
.\Compilar.ps1
.\pruebas\Verificar.ps1
~~~

El número de producto procede de los atributos de ensamblado en `Lanzador.cs`. Para una versión nueva, actualiza esos atributos, el historial y los manuales, compila desde una copia limpia y prueba los dos paquetes. El flujo de Windows en `.github/workflows/windows.yml` automatiza la compilación, las pruebas y la publicación a partir de una etiqueta coincidente.

## English

### Architecture

`Lanzador.cs` is the native entry point. It starts Windows PowerShell 5.1 in an STA thread and respects the machine’s execution policies. `Panel Admin CodiObertIT.ps1` assembles the catalog and services. `Interfaz.ps1` connects events to the windows in `Interfaz.xaml` and `Guardar-acceso.xaml`. `Herramientas.ps1` validates launch targets and privilege requests and builds process and CSV output. `Detectar-aplicaciones.ps1` reads the local application inventory. `Preferencias.ps1` persists each user’s choices. Translation, search and the offline manuals run locally.

### Maintaining both languages

1. Edit `Idiomas.ps1` for WPF labels, messages and tooltips. Supply both translations under the same key and preserve any format placeholders such as `{0}`. Windows bind to `Ui.*` resources which update when the user changes languages.
2. Add a tool to the main catalog or `Catalogo-extra.ps1` and supply its name, category and description in `Catalogo-idiomas.ps1`. Original names identify existing favorites. Display text is calculated separately. Executables, arguments, protocols and user-defined names retain their original values. Add search aliases to `Busqueda.ps1` where appropriate.
3. Edit the MSI wizard strings in `instalador/Textos.psd1`. Each key holds a Spanish string followed by an English string. Preserve component identifiers and the UpgradeCode so existing installations can upgrade.
4. Update both manuals and the PDFs in the repository root. Save `.ps1` and `.psd1` files as UTF-8 with BOM for Windows PowerShell 5.1.

### Build and verify

Use a 64-bit Windows PowerShell 5.1 STA console. `Compilar.ps1` builds the launcher with the .NET Framework compiler, validates syntax and XAML, creates the MSI with Windows Installer automation and MakeCab, and compares the embedded cabinet and ZIP contents to the payload using SHA-256. To regenerate the PDFs, follow the [manual build instructions](manual/README.md#english). Both packages are written to `salida`. `pruebas/Verificar.ps1` tests the extracted application using a temporary profile. To compare catalog entries without opening the tools, run the main script with `-CatalogOnly -Language en` or `-CatalogOnly -Language es`.

~~~powershell
.\Compilar.ps1
.\pruebas\Verificar.ps1
~~~

The assembly attributes in `Lanzador.cs` determine the product version. For a new release, update those attributes, the change history and both manuals, then build a clean checkout and test both packages. The Windows workflow in `.github/workflows/windows.yml` automates builds, tests and release publication for matching tags.
