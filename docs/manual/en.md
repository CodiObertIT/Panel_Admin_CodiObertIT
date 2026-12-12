# User guide

Panel Admin CodiObertIT brings together 241 Windows tools, the applications detected on your computer and your own shortcuts. This guide takes you from your first launch through everyday tasks. A directory of all built-in tools appears at the end of the PDF.

## Install and choose a language

### Install for your account
1. Download the x64 MSI installer for version 1.3.1. Close Panel Admin if it is already running.
2. Open the MSI, select **Español** or **English** for the installation wizard and follow the prompts. Setup adds a Start menu entry and registers the program in Windows' list of installed apps.
3. Open **Start**, search for **Panel Admin CodiObertIT** and launch it from your usual account.

### Use the portable edition
Extract the entire ZIP into a folder, then open `Panel Admin CodiObertIT.exe`. Keep the scripts, language resources and both PDFs together with the other files in the package. To update the portable edition, close the panel and extract the entire new version into its own folder.

### Switch languages and open the guide
At first launch, the panel uses Spanish if Windows has a Spanish display language. It uses English for other display languages. Choose **Español** or **English** in the header to switch immediately. The panel remembers your choice the next time it starts. The MSI wizard has its own language selection.
Select **User guide** to open the guide for the current language in your Windows PDF reader. You can also open `Manual.en.pdf` or `Manual.es.pdf` directly from the application folder. Both work offline.

### Try your first tool
Press **Ctrl+F**, type `msinfo32`, select the system information result and review its command on the right. Press **Enter** to open it. The Windows window that opens uses its own language and controls.

## Use and share the panel

### Personal and professional use
You can install and use the panel free of charge at home or at work. A company can install it on the computers it manages. A technician can use it as a tool while carrying out paid professional work.

### Distributing a copy or a modification
You can share the original panel or a version you have modified. Distribute the copy free of charge, keep the copyright notice and include the `LICENSE` file with the same terms. This also applies to forks and derivative works.
The license prohibits selling the panel, charging for access or including it in a paid product, service or bundle. For example, if you share an edition you have adapted for your team, recipients must be able to obtain and use it free of charge.

### Independent services and third-party components
You can charge for an independent professional service such as a technical consultation. Access to the panel must remain free of charge, and recipients must be able to use it without purchasing that service.
Read the `LICENSE` file supplied with the application for the full terms. Third-party components retain their own licenses. The last page of this guide contains the notice for its embedded Bitstream Vera fonts.

## Get around the window

### Navigation and results
Use the left sidebar to switch between all tools, favorites, installed apps, your shortcuts and the built-in categories. Selecting a section updates the center list. Use the category selector to narrow it down.
Switch between cards and the compact list. Scroll down using the mouse wheel or vertical scrollbar. The details area on the right shows the description, target file and arguments for your selection. From there you can open a tool, mark it as a favorite or load it into the launcher.

### Work in a small window
When the window becomes narrow, the sidebar switches to icons and the computer information moves to the header. In a short window, the counters disappear and the launcher may collapse. Select **Command launcher** to show the target and arguments fields again.

### Identify the computer and its addresses
The panel shows the Windows computer name and up to three IPv4 addresses from active interfaces. Interfaces with a gateway have priority. Hover over the addresses to see adapter names and the full list, including active virtual interfaces. The panel refreshes this information every 30 seconds and whenever it detects applications again.
The address shown in the panel is local. For IPv6, DNS, the gateway and other details, search for `ipconfig` and open the IP addresses entry.

### Read the indicators
The counters show built-in Windows tools, detected entries and favorites. The results count reflects the current view. The status line at the bottom reports operations such as saving, copying, exporting and canceling a launch.

## Find and open tools

### Search by task or command
Press **Ctrl+F** to focus the search box. Try `task manager`, `administrador de tareas` or `taskmgr.exe` in either language. Search matches words against names, aliases, commands, categories and descriptions. You can reorder the words, change their case or omit accents.
When the search box contains text, **Search all sections** includes every section in the panel. Clear the checkbox to search only the current section and category. Reset the filters to clear the query and return to all categories. The cross in the search box or **Esc** while typing clears only the text.

### Open the right result
Select a row and read the command in the details area. Use the open button, double-click the result or press **Enter**. In the search box, **Down Arrow** moves focus to the list and **Enter** opens the current selection. Right-click a result to copy its command or choose the permissions for this launch.

### Decide when to request administrator rights
The administrator checkbox requests elevation on subsequent launches that support it. The panel remembers this setting between sessions. For a single launch, use the tool's context menu. Windows displays a User Account Control (UAC) prompt when appropriate. You can cancel and continue using the panel.
Some built-in consoles can make changes to the computer. Review the target and the effect before confirming. Store apps, File Explorer and Settings pages follow Windows' own elevation rules. To elevate a custom target, select an accessible local EXE file on a path without redirection.

## Save favorites and shortcuts

### Keep a tool close at hand
Select a tool and use the favorite button in the details area. A star appears on the tool and you can find it under **Favorites**. Select the same button to remove the star. Built-in favorites remain linked to the same tools when you switch languages.

### Create a shortcut with arguments
1. Expand **Command launcher**. Enter `notepad.exe` as the target or browse for a file. In the arguments box you can supply the path to an existing text file, in quotation marks if it contains spaces.
2. Use **Run** to try the combination with normal permissions. To keep it, select **Save**, enter a recognizable name and confirm.
3. Open **My shortcuts** to find the entry. Names you supply and paths you enter retain their spelling when you change languages.

### Adapt or remove a shortcut
To start from an existing tool, select it and load it into the launcher. Change the target or arguments and save it under a name of your choice. Reusing the name of an existing custom shortcut updates that shortcut. A different name creates another entry.
To remove a saved or imported entry, open its context menu and choose the removal option. The target file stays in its folder.

### Enter paths
Keep the program and arguments in their separate fields. Enter the program path without surrounding quotation marks in the target box. In the arguments box, use the quotation marks that the target program requires. You can use Windows variables such as `%TEMP%`. File names, command-line options and protocols retain their original syntax.

## Detect, import and export

### Refresh the computer's application list
On startup, the panel checks Start menu shortcuts, executables registered in App Paths and applications exposed by Windows through Start. Use **Detect apps** after installing or removing software. Results depend on the user profile and the Windows components available.
Enable the option to include executables from **PATH** to add EXE files found in its local directories. Changing that option starts a new scan. The extra scan can take time and some executables require arguments. Detection lists targets without opening them.

### Add a folder of portable applications
Select **Add app folder** and choose the folder that contains your programs. The panel searches its subfolders and adds accessible EXE files to **My shortcuts**. It skips paths already saved and hidden, system or redirected folders.
The shortcuts still point to the original files. If you move an app or its drive letter changes, import the new folder and remove the old entry from the panel. The program opens the next time you choose that shortcut.

### Export a readable inventory
Use the export catalog CSV button and choose a destination. The export includes the entire catalog for the current session, including detected apps and saved shortcuts. On-screen searches and filters only affect the view.
The CSV contains names, categories, files, arguments and descriptions. Open it in a spreadsheet or a UTF-8 text editor. Review paths and arguments before sharing the inventory because they may contain information about your computer.

## Maintain and troubleshoot

### Update, repair or uninstall
To update an earlier MSI installation, close the panel and open the new MSI from the same user account. To repair an installation, open the MSI for the installed version again. To uninstall, open **Apps** in Windows Settings. To remove the portable edition, close the panel and delete its folder.

### Back up or recover preferences
The MSI and ZIP share the same user profile. To make a backup, close all panel windows and copy `preferences.json` from the folder below. To restore it, back up the current profile first, then place the recovered file in that folder with the panel closed.
`%LOCALAPPDATA%\Panel Admin CodiObertIT`
The profile holds your language, elevation setting, favorites and shortcuts. Uninstalling the application preserves the profile. If the panel reports it cannot save changes, check the folder permissions and JSON file. Keep a copy of an unreadable file for recovery.

### Common problems
- **A tool is missing.** Reset the filters, try searching by command and refresh detected apps. Some consoles require a particular Windows edition or an optional feature such as RSAT.
- **A target fails to open as administrator.** Try normal permissions for shortcuts or Store apps. For a custom EXE, select its local path and check the Windows prompt.
- **The guide is missing or the panel fails to start.** Repair the MSI or extract the entire ZIP again. Check that PDF files have an associated reader. The panel uses Windows desktop components and Windows PowerShell 5.1.
- **A shortcut points to the wrong program.** Load it into the launcher and correct the target, or reimport its folder. Check the arguments as well.

The directory that follows covers the tools supplied in version 1.3.1. To see the additional apps detected on your computer, use the panel or export a CSV inventory.
