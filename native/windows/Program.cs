using System.Diagnostics;

if (args.Length < 2 || !int.TryParse(args[0], out var parentProcessId))
{
    Console.Error.WriteLine("Usage: LinoRuntimeSupervisor <parent-pid> <webapi-exe> [webapi-arguments...]");
    return 2;
}

var webApiPath = Path.GetFullPath(args[1]);
if (!File.Exists(webApiPath))
{
    Console.Error.WriteLine("The upstream WebAPI executable does not exist: " + webApiPath);
    return 3;
}

var startInfo = new ProcessStartInfo(webApiPath)
{
    WorkingDirectory = Path.GetDirectoryName(webApiPath)!,
    UseShellExecute = false,
    RedirectStandardInput = true,
    RedirectStandardOutput = true,
    RedirectStandardError = true,
    CreateNoWindow = true,
};

foreach (var argument in args.Skip(2))
{
    startInfo.ArgumentList.Add(argument);
}

using var child = Process.Start(startInfo);
if (child is null)
{
    Console.Error.WriteLine("Could not start the upstream WebAPI process.");
    return 4;
}

var stdoutPump = PumpAsync(child.StandardOutput, Console.Out);
var stderrPump = PumpAsync(child.StandardError, Console.Error);
var parentMonitor = MonitorParentAsync(parentProcessId, child);
var stopCommand = ReadStopCommandAsync(child);

await child.WaitForExitAsync();
await Task.WhenAll(stdoutPump, stderrPump);
return child.ExitCode;

static async Task PumpAsync(StreamReader reader, TextWriter writer)
{
    while (await reader.ReadLineAsync() is { } line)
    {
        await writer.WriteLineAsync(line);
        await writer.FlushAsync();
    }
}

static async Task ReadStopCommandAsync(Process child)
{
    while (await Console.In.ReadLineAsync() is { } line)
    {
        if (!string.Equals(line.Trim(), "stop", StringComparison.OrdinalIgnoreCase))
        {
            continue;
        }

        try
        {
            if (!child.HasExited)
            {
                child.Kill(entireProcessTree: true);
            }
        }
        catch (InvalidOperationException)
        {
            // The upstream process exited between the check and Kill.
        }
        return;
    }
}

static async Task MonitorParentAsync(int parentProcessId, Process child)
{
    while (!child.HasExited)
    {
        var parentAlive = false;
        try
        {
            using var parent = Process.GetProcessById(parentProcessId);
            parent.Refresh();
            parentAlive = !parent.HasExited;
        }
        catch (ArgumentException)
        {
            parentAlive = false;
        }
        catch (InvalidOperationException)
        {
            parentAlive = false;
        }

        if (!parentAlive)
        {
            try
            {
                if (!child.HasExited)
                {
                    child.Kill(entireProcessTree: true);
                }
            }
            catch (InvalidOperationException)
            {
                // The upstream process exited between the check and Kill.
            }
            return;
        }

        await Task.Delay(500);
    }
}
