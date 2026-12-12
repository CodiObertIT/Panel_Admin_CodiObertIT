# Manuales PDF / PDF guides

## Español

Edita `es.md` y `en.md` para actualizar las instrucciones. El generador extrae las herramientas de las fuentes de la aplicación e incluye sus nombres, categorías, descripciones y comandos en cada idioma. Los PDF incorporan sus fuentes tipográficas y el aviso original de licencia de Bitstream Vera que acompaña a ReportLab.

En Windows x64, con Python 3, instala ReportLab y ejecuta los comandos de abajo desde la raíz del proyecto. La opción de PowerShell se limita al proceso actual y se puede omitir si tu equipo ya permite los scripts locales. Respeta las directivas de tu organización. Los dos PDF se escriben en la raíz y se incluyen en el MSI y en el ZIP portable.

## English

Edit `es.md` and `en.md` to update the instructions. The generator reads the application’s built-in tools and includes their names, categories, descriptions and commands in each language. The PDFs embed their typefaces and the original Bitstream Vera font license supplied with ReportLab.

On Windows x64 with Python 3, install ReportLab and run the commands below from the project root. The PowerShell setting applies only to the current process. You can omit it when local scripts are already permitted. Follow your organization’s policies. Both PDFs are written to the project root and included in the MSI and portable ZIP.

~~~powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy RemoteSigned
python -m pip install reportlab==4.4.9
python docs/manual/build.py
~~~
