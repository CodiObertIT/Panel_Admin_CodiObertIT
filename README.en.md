# Panel Admin CodiObertIT

[Español](README.md) · **English**

## [Download the Windows x64 installer (MSI)](https://github.com/CodiObertIT/Panel_Admin_CodiObertIT/releases/download/v1.3.1/Panel-Admin-CodiObertIT-1.3.1-x64.msi)

Version 1.3.1. Open the MSI to install or update the panel.

[Download the portable edition (ZIP)](https://github.com/CodiObertIT/Panel_Admin_CodiObertIT/releases/download/v1.3.1/Panel-Admin-CodiObertIT-1.3.1-portable.zip) to use the panel without installing it.

A Windows desktop panel for IT technicians. Search 241 built-in tools, discover installed applications and save shortcuts and favorites. Inspect the command before launch or request administrator privileges for an individual tool.

**Free to use, including at work.** Technicians and companies may use the panel and charge for their independent professional services. The panel and its derivatives must remain free of charge to recipients.

## Getting started

1. Open **Panel-Admin-CodiObertIT-1.3.1-x64.msi**, choose a setup language and follow the wizard. Launch the panel from Start. For portable use, extract **Panel-Admin-CodiObertIT-1.3.1-portable.zip** in full and open **Panel Admin CodiObertIT.exe**.
2. On first launch the panel uses Spanish if Windows has a Spanish display language, and English otherwise. Select **Español** or **English** in the header to change the language. The panel saves your choice in your profile.
3. Press **Ctrl+F**. Search for *Task Manager* or *Administrador de tareas*, then select the result. Search understands both languages in either interface.

Get public builds on [GitHub Releases](https://github.com/CodiObertIT/Panel_Admin_CodiObertIT/releases). You can also build both packages from this source tree.

## Manuals and requirements

The help button opens the offline PDF for the selected language. Both editions of the guide are included in the MSI and portable ZIP. [English user guide](Manual.en.pdf) · [Manual en español](Manual.es.pdf)

The application uses Windows PowerShell 5.1 and Windows desktop components. The installer targets 64-bit Windows. Available tools depend on your Windows edition, installed components and permissions. These packages are distributed without a publisher signature.

To upgrade, close the panel and open the newer MSI using the same account. To remove the installation, open **Settings → Apps**. Installed and portable copies share `%LOCALAPPDATA%\Panel Admin CodiObertIT\preferences.json`. Upgrading and uninstalling preserve saved shortcuts and favorites.

## Build and test

In a **64-bit Windows PowerShell 5.1** STA session, run these commands from the repository root.

~~~powershell
.\Compilar.ps1
.\pruebas\Verificar.ps1
~~~

The build creates the MSI and portable ZIP in `salida` using Windows components. The local execution policy must permit these scripts. GitHub Actions builds and tests changes to `main` and pull requests on Windows. To publish, push `main` and a matching `vX.Y.Z` tag. [Technical guide](docs/Desarrollo.md#english) · [Change history](CHANGELOG.md#english)

## Security and dependencies

Report security issues privately using the [security policy](SECURITY.md#english). Dependabot checks the GitHub Actions dependencies weekly. Windows services PowerShell, WPF and .NET Framework. Maintainers can manage dependency alerts, security updates and private vulnerability reporting in the repository security settings.

## License

Version 1.3.1 is distributed under the **CodiObertIT Free Distribution License 1.0**.

- You may use and modify the panel for personal or professional purposes. For example, a technician may use it on a support call and bill the client for their time.
- You may share copies, forks and modified versions free of charge. When redistributing them, retain the copyright notice and the same license.
- Selling the panel or its derivatives, charging for access, downloads or redistribution, or including them in a paid product, service, subscription or bundle is prohibited.

Versions **1.2.1** and **1.3.0** released under MIT retain that license. [License for this version](LICENSE) · [MIT license text](https://opensource.org/license/mit)
