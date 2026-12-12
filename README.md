# Panel Admin CodiObertIT

**Español** · [English](README.en.md)

## [Descargar el instalador para Windows x64 (MSI)](https://github.com/CodiObertIT/Panel_Admin_CodiObertIT/releases/download/v1.3.1/Panel-Admin-CodiObertIT-1.3.1-x64.msi)

Versión 1.3.1. Abre el MSI para instalar o actualizar el panel.

[Descargar la edición portable (ZIP)](https://github.com/CodiObertIT/Panel_Admin_CodiObertIT/releases/download/v1.3.1/Panel-Admin-CodiObertIT-1.3.1-portable.zip) para usar el panel sin instalación.

Panel de escritorio para técnicos de Windows. Busca entre 241 herramientas del sistema, detecta aplicaciones instaladas y guarda accesos y favoritos. Puedes inspeccionar el comando antes de abrirlo y solicitar permisos de administrador para una herramienta concreta.

**Uso gratuito, también en el trabajo.** Los técnicos y las empresas pueden utilizar el panel y cobrar por su trabajo profesional independiente. El panel y sus derivados deben seguir siendo gratuitos para quien los recibe.

## Empezar

1. Para instalar la edición 1.3.1, abre **Panel-Admin-CodiObertIT-1.3.1-x64.msi**, elige el idioma del asistente y sigue los pasos. Abre el panel desde Inicio. Para usarlo como portable, extrae **Panel-Admin-CodiObertIT-1.3.1-portable.zip** completo y abre **Panel Admin CodiObertIT.exe**.
2. En la primera apertura, el panel elige español si el idioma de la interfaz de Windows es español e inglés en los demás casos. Puedes cambiar entre **Español** y **English** en la cabecera. La preferencia queda guardada en tu perfil.
3. Pulsa **Ctrl+F**, escribe, por ejemplo, *Administrador de tareas* o *Task Manager* y selecciona el resultado. Puedes buscar en ambos idiomas independientemente del que utilice la ventana.

Consulta las [versiones publicadas en GitHub](https://github.com/CodiObertIT/Panel_Admin_CodiObertIT/releases). También puedes generar ambos paquetes desde esta copia.

## Manuales y requisitos

El botón de ayuda del panel abre el PDF del idioma elegido. Ambos manuales están incluidos en el MSI y el ZIP y se pueden consultar sin conexión. [Manual en español](Manual.es.pdf) · [User guide in English](Manual.en.pdf)

El panel utiliza Windows PowerShell 5.1 y los componentes de escritorio de Windows. El instalador es para Windows x64. La disponibilidad de cada herramienta depende de la edición de Windows, los componentes instalados y los permisos del usuario. Estos paquetes se distribuyen sin firma digital de editor.

Para actualizar una instalación anterior, cierra el panel y abre el MSI más reciente desde la misma cuenta. Para quitar la instalación, usa **Configuración → Aplicaciones**. Las ediciones instalada y portable usan el mismo archivo de preferencias, `%LOCALAPPDATA%\Panel Admin CodiObertIT\preferences.json`. La actualización y la desinstalación conservan los favoritos y accesos guardados.

## Compilar desde el código

Desde la raíz del repositorio, abre **Windows PowerShell 5.1 de 64 bits** y ejecuta el siguiente comando.

~~~powershell
.\Compilar.ps1
~~~

El script genera el MSI y el ZIP portable en `salida` con las herramientas de Windows. La compilación requiere que la directiva del equipo permita ejecutar los scripts locales.

## Pruebas y publicación

Después de compilar, ejecuta `.\pruebas\Verificar.ps1` desde la raíz con Windows PowerShell 5.1 de 64 bits. GitHub Actions compila y ejecuta las pruebas en Windows en los cambios de `main` y en las solicitudes de incorporación.

Para publicar una versión, sube `main` y la etiqueta `vX.Y.Z` del mismo número que el ejecutable. El flujo prepara el MSI y el ZIP para GitHub Releases. [Historial de versiones](CHANGELOG.md)

La estructura del código, los recursos de idioma y el proceso de verificación están en la [guía técnica bilingüe](docs/Desarrollo.md).

## Seguridad y dependencias

Comunica los problemas de seguridad por el canal privado que se describe en la [política de seguridad](SECURITY.md).

Dependabot revisa semanalmente las acciones usadas por este repositorio. Windows proporciona PowerShell, WPF y .NET Framework y gestiona sus actualizaciones. Al configurar el repositorio en GitHub, el mantenedor debe revisar **Dependency graph**, **Dependabot alerts** y **Dependabot security updates**, y activar **Private vulnerability reporting** para recibir informes privados. [Ajustes de seguridad de GitHub](https://docs.github.com/en/repositories/managing-your-repositorys-settings-and-features/enabling-features-for-your-repository/managing-security-and-analysis-settings-for-your-repository)

## Licencia

La versión 1.3.1 se distribuye bajo la **Licencia de distribución gratuita de CodiObertIT 1.0**.

- Puedes usar y modificar el panel para fines personales o profesionales. Por ejemplo, un técnico puede usarlo en una intervención y facturar al cliente las horas de asistencia.
- Puedes compartir copias, bifurcaciones (*forks*) y versiones modificadas de forma gratuita. Al redistribuirlas, conserva el aviso de autoría y la misma licencia.
- Se prohíbe vender el panel o sus derivados, cobrar por acceder a ellos, descargarlos o redistribuirlos, e incluirlos en un producto, servicio, suscripción o paquete de pago.

Las versiones **1.2.1** y **1.3.0** publicadas bajo MIT conservan esa licencia. [Licencia de esta versión](LICENSE) · [Texto de la licencia MIT](https://opensource.org/license/mit)
