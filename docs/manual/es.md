# Manual de usuario

Panel Admin CodiObertIT reúne 241 herramientas de Windows, las aplicaciones detectadas en tu equipo y tus propios accesos. Esta guía te acompaña desde la primera apertura hasta el uso diario. Encontrarás el catálogo completo al final del PDF.

## Instalar y elegir el idioma

### Instalar para tu cuenta
1. Descarga el instalador MSI x64 de la versión 1.3.1. Cierra el panel si ya está abierto.
2. Abre el MSI, elige **Español** o **English** para el asistente y sigue los pasos. La instalación crea una entrada en Inicio y otra en las aplicaciones instaladas de Windows.
3. En **Inicio**, busca **Panel Admin CodiObertIT** y ábrelo con tu cuenta habitual.

### Usar la edición portable
Extrae todo el ZIP en una carpeta y abre `Panel Admin CodiObertIT.exe`. Deja los scripts, los recursos de idioma y los dos PDF junto a los demás archivos del paquete. Para actualizar la edición portable, cierra el panel y extrae la nueva versión completa en una carpeta propia.

### Cambiar de idioma y abrir el manual
En el primer inicio, el panel usa español si Windows tiene un idioma de visualización español. En los demás casos usa inglés. Selecciona **Español** o **English** en la cabecera para cambiar al instante. Tu elección queda guardada para la próxima sesión. El idioma del asistente MSI se elige por separado.
Pulsa **Manual** para abrir la guía del idioma activo con el lector de PDF de Windows. También puedes abrir directamente `Manual.es.pdf` o `Manual.en.pdf` en la carpeta de la aplicación. Ambos funcionan sin conexión.

### Probar el panel
Pulsa **Ctrl+F**, escribe `msinfo32`, selecciona el resultado de información del sistema y revisa el comando a la derecha. Ábrelo con **Intro**. La ventana de Windows que se abre tiene su propio idioma y sus propios controles.

## Usar y compartir el panel

### Uso personal y profesional
Puedes instalar y utilizar el panel gratis en casa o en el trabajo. Una empresa puede instalarlo en los equipos que administra. Un técnico puede utilizarlo como herramienta durante una intervención profesional remunerada.

### Distribuir una copia o una modificación
Puedes compartir el panel original o una versión que hayas modificado. Entrega la copia de forma gratuita, conserva el aviso de autoría e incluye el archivo `LICENSE` con las mismas condiciones. Esto también se aplica a las bifurcaciones del proyecto y a las obras derivadas.
La licencia prohíbe vender el panel, cobrar por acceder a él o incluirlo en un producto, servicio o paquete de pago. Por ejemplo, si compartes una edición adaptada para tu equipo, quienes la reciban deben poder obtenerla y utilizarla gratis.

### Servicios independientes y componentes de terceros
Puedes cobrar por un servicio profesional independiente, como una consulta técnica. El acceso al panel debe seguir siendo gratuito y quienes lo reciban podrán utilizarlo sin contratar ese servicio.
Consulta el archivo `LICENSE` que acompaña al programa para leer las condiciones completas. Los componentes de terceros conservan sus propias licencias. El aviso de las fuentes Bitstream Vera utilizadas en este manual figura en la última página.

## Orientarse en la ventana

### Navegación y resultados
La barra izquierda agrupa todas las herramientas, los favoritos, las aplicaciones instaladas, tus accesos y las categorías del catálogo. Al elegir una sección se actualiza la lista central. El selector de categoría permite acotarla.
Alterna entre tarjetas y lista compacta. Recorre los resultados hacia abajo con la rueda o la barra vertical. La ficha de la derecha muestra la descripción, el archivo de destino y los argumentos de la selección. Desde allí puedes abrirla, marcarla como favorita o cargarla en el lanzador.

### Ventanas pequeñas
Al estrechar la ventana, la navegación se reduce a iconos y la información del equipo pasa a la cabecera. Al reducir la altura, los contadores se ocultan y el lanzador puede quedar plegado. Pulsa **Lanzador de comandos** para volver a ver los campos de destino y argumentos.

### Identificar el equipo y sus direcciones
El panel muestra el nombre de Windows y hasta tres direcciones IPv4 de interfaces activas. Da prioridad a las interfaces con puerta de enlace. Pasa el puntero por las direcciones para ver el nombre del adaptador y la lista completa, incluidas las interfaces virtuales activas. La lectura se actualiza cada 30 segundos y al volver a detectar aplicaciones.
La dirección que muestra el panel es local. Para ver también IPv6, DNS, puerta de enlace y otros detalles, busca `ipconfig` y abre la entrada **Direcciones IP**.

### Leer los indicadores
Los contadores recogen las herramientas predefinidas, las entradas detectadas y los favoritos. El número de resultados corresponde a la vista actual. La línea de estado al pie informa de operaciones como guardar, copiar, exportar o cancelar una apertura.

## Encontrar y abrir herramientas

### Buscar por tarea o por comando
Enfoca el buscador con **Ctrl+F**. Prueba `administrador de tareas`, `task manager` o `taskmgr.exe` en cualquiera de los dos idiomas. La búsqueda compara palabras con nombres, alias, comandos, categorías y descripciones. Admite cambios de orden, mayúsculas y palabras sin tilde.
Con texto en el buscador, **Buscar en todo** incluye todas las secciones del panel. Desmárcalo para buscar solo dentro de la sección y categoría actuales. **Limpiar filtros** recupera todas las categorías y borra la consulta. La cruz del buscador o **Esc** dentro del campo borra únicamente el texto.

### Abrir el resultado correcto
Selecciona una fila y lee el comando en la ficha. Pulsa el botón de apertura, haz doble clic en el resultado o pulsa **Intro**. Desde el buscador, la flecha abajo lleva el foco a la lista e **Intro** abre la selección actual. Con el botón derecho puedes copiar el comando o elegir los permisos solo para esa apertura.

### Cuándo solicitar permisos
La casilla de administrador solicita elevación para las aperturas compatibles posteriores y se recuerda entre sesiones. Para una única herramienta, usa el menú contextual. Windows muestra el aviso de Control de cuentas de usuario (UAC) cuando corresponde. Puedes cancelarlo y seguir utilizando el panel.
Las herramientas integradas pueden abrir consolas donde se aplican cambios al equipo. Comprueba el destino y el efecto antes de confirmar. Las aplicaciones de Store, el Explorador y las páginas de Configuración siguen las reglas de Windows. Para elevar un destino personalizado, selecciona un archivo EXE local accesible sin redirecciones.

## Guardar favoritos y accesos

### Tener a mano una herramienta
Selecciona una herramienta y pulsa el botón de favoritos en la ficha. Aparecerá con una estrella y en **Favoritos**. Vuelve a pulsarlo para quitar la marca. Al cambiar de idioma, las herramientas integradas mantienen su relación con los favoritos.

### Crear un acceso con argumentos
1. Despliega **Lanzador de comandos**. En el destino, escribe `notepad.exe` o usa el botón de examinar para elegir un archivo. En el campo de argumentos puedes indicar un archivo de texto existente, entre comillas si su ruta tiene espacios.
2. Pulsa **Ejecutar** para probar la combinación con tus permisos normales. Para conservarla, pulsa **Guardar**, escribe un nombre reconocible y confirma.
3. Abre **Mis accesos** para encontrarla. El nombre que le des y las rutas que introduzcas conservan su escritura al cambiar de idioma.

### Adaptar o eliminar un acceso
Para partir de una herramienta existente, selecciónala y cárgala en el lanzador. Modifica destino o argumentos y guarda con un nombre propio. Si usas el mismo nombre que un acceso personalizado existente, se actualiza ese acceso. Un nombre distinto crea otra entrada.
Para eliminar una entrada guardada o importada, abre su menú contextual y elige la opción de eliminación. El archivo de destino permanece en su carpeta.

### Introducir las rutas
Separa el programa de sus argumentos. En el campo destino usa la ruta del programa sin comillas exteriores. En los argumentos respeta las comillas que necesita el programa de destino. Puedes utilizar variables de Windows como `%TEMP%`. Los nombres de archivo, opciones de línea de comandos y protocolos conservan su sintaxis original.

## Detectar, importar y exportar

### Actualizar las aplicaciones del equipo
La primera apertura revisa los accesos del menú Inicio, los ejecutables registrados en App Paths y las aplicaciones que expone Windows a través de Inicio. Pulsa **Detectar aplicaciones** después de instalar o quitar programas. El resultado depende del perfil y de los componentes disponibles.
Activa la opción de incluir ejecutables de **PATH** para añadir los EXE de los directorios locales indicados en esa variable. El panel vuelve a detectar al cambiarla. El análisis adicional puede tardar y algunos ejecutables necesitan argumentos. La detección enumera los destinos sin abrirlos.

### Incorporar una carpeta de aplicaciones portables
Pulsa **Añadir carpeta de apps** y selecciona la carpeta que contiene tus programas. El panel recorre sus subcarpetas y añade los archivos EXE accesibles a **Mis accesos**. Omite las rutas que ya están guardadas y las carpetas ocultas, de sistema o redirigidas.
Los accesos apuntan a su ubicación original. Si mueves una aplicación o cambia la letra de una unidad, importa la nueva carpeta y quita del panel la entrada antigua. El programa se abre la próxima vez que elijas ese acceso.

### Exportar un inventario legible
Pulsa el botón de exportar el catálogo CSV y elige dónde guardar el archivo. La exportación recoge el catálogo completo de la sesión, incluidas las aplicaciones detectadas y los accesos guardados. Las búsquedas y filtros de la pantalla solo afectan a la vista.
El CSV contiene nombre, categoría, archivo, argumentos y descripción. Puedes abrirlo en una hoja de cálculo o en un editor de texto compatible con UTF-8. Revisa las rutas y argumentos antes de compartir el inventario porque pueden contener información de tu equipo.

## Mantener y resolver incidencias

### Actualizar, reparar o desinstalar
Para actualizar una instalación MSI anterior, cierra el panel y abre el MSI nuevo desde la misma cuenta. Para reparar una instalación, vuelve a abrir el MSI de la misma versión. Para quitar la aplicación abre **Aplicaciones** en la configuración de Windows. Puedes retirar la edición portable eliminando su carpeta tras cerrarla.

### Copiar o recuperar las preferencias
El MSI y el ZIP utilizan el mismo perfil de usuario. Para guardar una copia, cierra todas las ventanas del panel y copia `preferences.json` de la carpeta siguiente. Para restaurarla, guarda primero una copia del perfil actual y, con el panel cerrado, coloca allí el archivo recuperado.
`%LOCALAPPDATA%\Panel Admin CodiObertIT`
El perfil conserva idioma, modo de permisos, favoritos y accesos. La desinstalación conserva el perfil. Si el panel indica que no puede guardarlo, revisa los permisos de la carpeta y la validez del JSON. Ante un archivo ilegible, conserva una copia para recuperación.

### Problemas habituales
- **No aparece una herramienta.** Limpia los filtros, busca también por comando y actualiza la detección. Algunas consolas requieren una edición de Windows o un componente opcional como RSAT.
- **No abre con administrador.** Prueba los permisos normales para accesos directos o aplicaciones Store. Para un EXE personalizado, selecciona su ruta local y revisa el aviso de Windows.
- **Falta el manual o el panel no inicia.** Repara el MSI o vuelve a extraer todo el ZIP. Comprueba que tienes un lector asociado a PDF. El panel utiliza los componentes de escritorio de Windows y Windows PowerShell 5.1.
- **Un acceso ya no apunta al programa.** Carga el acceso en el lanzador y corrige el destino o vuelve a importar su carpeta. Revisa también los argumentos.

El directorio que sigue recoge las herramientas incluidas en la versión 1.3.1. Las aplicaciones que detecte tu equipo se pueden consultar en el propio panel o en tu exportación CSV.
