# Política de seguridad · Security policy

[Español](#español) · [English](#english)

## Español

## Comunicar una vulnerabilidad

En GitHub, abre la pestaña **Security** de este repositorio y selecciona **Report a vulnerability** si está disponible. Este formulario permite compartir los detalles en privado con los mantenedores. Si el botón no aparece, solicita un canal privado en una incidencia pública con el título «Contacto de seguridad». Reserva la descripción técnica para ese canal. [Guía de notificación privada de GitHub](https://docs.github.com/es/code-security/how-tos/report-and-fix-vulnerabilities/report-a-vulnerability/privately-reporting-a-security-vulnerability)

En el informe privado indica la versión del panel y de Windows, si usabas el MSI o el ZIP, con qué permisos abriste el panel y qué acción produjo el resultado inesperado. Describe el impacto y lo que esperabas que ocurriera. Utiliza nombres y rutas de ejemplo. Omite contraseñas, tokens, direcciones internas y archivos de configuración personales.

## Qué revisar

- **Lanzamiento de herramientas.** El destino abierto y los permisos solicitados deben corresponder a la acción elegida. Indica si el panel ya se ejecutaba como administrador, porque un proceso hijo puede heredar sus permisos.
- **Datos del usuario.** Son relevantes la lectura o modificación imprevistas de preferencias, la exposición de datos durante la detección local y los campos exportados que una hoja de cálculo pueda interpretar como fórmulas.
- **Distribución.** Informa de diferencias inesperadas entre el código de la versión y los archivos entregados en el MSI o el ZIP. Si el comportamiento proviene de una herramienta externa, indica cómo interviene el panel.

## English

### Report a vulnerability

Open the repository’s **Security** tab and use **Report a vulnerability** if available. The form sends the report privately to the maintainers. If that option is unavailable, open a public issue titled “Security contact” to request a private channel. Share technical details in that channel. [GitHub private reporting guide](https://docs.github.com/en/code-security/how-tos/report-and-fix-vulnerabilities/report-a-vulnerability/privately-reporting-a-security-vulnerability)

Include the panel and Windows versions, the package type, the privileges used and the action that led to the issue. Describe the impact and expected behavior. Use example names and paths, and remove credentials, tokens, internal addresses and personal configuration files.

### Scope

- **Tool launches.** Report a target or requested privilege that differs from the selected action. State whether the panel was already elevated, as a child process can inherit its privileges.
- **User data.** Report unexpected reads or changes to preferences, data exposure during local discovery, or exported fields that spreadsheet software might execute as formulas.
- **Distribution.** Report unexpected differences between a version’s source and the files in its MSI or ZIP. For an issue involving an external tool, explain the panel’s role.
