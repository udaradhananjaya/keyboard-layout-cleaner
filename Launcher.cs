using System;
using System.IO;
using System.Reflection;
using System.Diagnostics;
class KeyboardCleanup {
    static int Main() {
        int result = 1;
        try {
            string script;
            using (var reader = new StreamReader(Assembly.GetExecutingAssembly().GetManifestResourceStream("cleanup")))
                script = reader.ReadToEnd();
            string shell = Path.Combine(Environment.SystemDirectory, @"WindowsPowerShell\v1.0\powershell.exe");
            var info = new ProcessStartInfo(shell, "-NoLogo -NoProfile -Command \""+script.Replace("\"", "\\\"")+"\"");
            info.UseShellExecute = false;
            using (var child = Process.Start(info)) {
                child.WaitForExit();
                result = child.ExitCode;
            }
        } catch (Exception error) { Console.Error.WriteLine(error.Message); }
        if (!Console.IsInputRedirected) {
            Console.WriteLine("Press Enter to close.");
            Console.ReadLine();
        }
        return result;
    }
}
