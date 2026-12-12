using System;
using System.Diagnostics;
using System.IO;
using System.Reflection;
using System.Windows.Forms;
using Microsoft.Win32;

[assembly: AssemblyTitle("Panel Admin CodiObertIT")]
[assembly: AssemblyProduct("Panel Admin CodiObertIT")]
[assembly: AssemblyCompany("CodiObertIT")]
[assembly: AssemblyVersion("1.3.1.0")]
[assembly: AssemblyFileVersion("1.3.1.0")]
[assembly: AssemblyInformationalVersion("1.3.1")]
internal static class Launcher
{
    private const string Product = "Panel Admin CodiObertIT";

    private static bool IsConfigured(string value)
    {
        return !String.IsNullOrEmpty(value) &&
            !String.Equals(value, "Undefined", StringComparison.OrdinalIgnoreCase);
    }

    private static bool HasExecutionPolicy()
    {
        if (IsConfigured(Environment.GetEnvironmentVariable("PSExecutionPolicyPreference"))) return true;
        foreach (RegistryKey hive in new[] { Registry.CurrentUser, Registry.LocalMachine })
        {
            using (RegistryKey key = hive.OpenSubKey(@"SOFTWARE\Microsoft\PowerShell\1\ShellIds\Microsoft.PowerShell"))
            {
                if (key != null && IsConfigured(key.GetValue("ExecutionPolicy") as string)) return true;
            }
        }
        return false;
    }

    [STAThread]
    private static int Main(string[] args)
    {
        bool check = args.Length == 1 && String.Equals(args[0], "-Check", StringComparison.OrdinalIgnoreCase);
        if (args.Length != 0 && !check) return 64;
        string folder = Path.GetDirectoryName(Assembly.GetExecutingAssembly().Location);
        string script = Path.Combine(folder, Product + ".ps1");
        if (!File.Exists(script))
        {
            if (!check) MessageBox.Show("Faltan archivos del panel. Repara la instalación o vuelve a extraer el ZIP completo.\n\nPanel files are missing. Repair the installation or extract the entire ZIP again.", Product);
            return 2;
        }
        try
        {
            string system = Environment.GetFolderPath(Environment.SpecialFolder.System);
            // Group Policy still takes precedence over process-level settings.
            // Las directivas de grupo prevalecen también sobre la opción de proceso.
            string policy = HasExecutionPolicy() ? "" : " -ExecutionPolicy RemoteSigned";
            ProcessStartInfo start = new ProcessStartInfo
            {
                FileName = Path.Combine(system, @"WindowsPowerShell\v1.0\powershell.exe"),
                Arguments = "-NoLogo -NoProfile -STA" + policy + " -File \"" + script + "\"" + (check ? " -Check" : ""),
                WorkingDirectory = folder,
                UseShellExecute = false,
                CreateNoWindow = true
            };
            // PowerShell 7 can pass a module path incompatible with Windows PowerShell 5.1.
            // Un proceso iniciado desde PowerShell 7 puede heredar módulos incompatibles con 5.1.
            start.EnvironmentVariables["PSModulePath"] = Path.Combine(system, @"WindowsPowerShell\v1.0\Modules");
            using (Process child = Process.Start(start))
            {
                child.WaitForExit();
                if (child.ExitCode != 0 && !check)
                    MessageBox.Show("No se pudo iniciar el panel. Comprueba la directiva de scripts y los archivos del panel.\n\nThe panel could not start. Check the Windows script policy and the application files.", Product);
                return child.ExitCode;
            }
        }
        catch (Exception error)
        {
            if (!check) MessageBox.Show(error.Message, Product, MessageBoxButtons.OK, MessageBoxIcon.Error);
            return 1;
        }
    }
}
