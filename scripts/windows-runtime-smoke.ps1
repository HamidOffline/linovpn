$ErrorActionPreference = "Stop"

$packagedNative = Join-Path (Get-Location) "client/build/windows/x64/runner/Release/native"
if (-not (Test-Path (Join-Path $packagedNative "v2rayN.WebAPI.exe"))) {
    throw "The upstream WebAPI executable was not packaged."
}
if (-not (Test-Path (Join-Path $packagedNative "LinoRuntimeSupervisor.exe"))) {
    throw "The LinoVPN runtime supervisor was not packaged."
}
if (-not (Test-Path (Join-Path $packagedNative "v2rayN.exe"))) {
    throw "The upstream Windows UI was not packaged."
}

$smokeRoot = Join-Path $env:RUNNER_TEMP "LinoVPN-native-runtime-smoke"
if (Test-Path $smokeRoot) {
    Remove-Item $smokeRoot -Recurse -Force
}
New-Item -ItemType Directory -Force -Path $smokeRoot | Out-Null
Copy-Item (Join-Path $packagedNative "*") $smokeRoot -Recurse -Force

$listener = [System.Net.Sockets.TcpListener]::new([System.Net.IPAddress]::Loopback, 0)
$listener.Start()
$port = ([System.Net.IPEndPoint]$listener.LocalEndpoint).Port
$listener.Stop()
$baseUrl = "http://127.0.0.1:$port"
$keyBytes = [byte[]]::new(32)
[System.Security.Cryptography.RandomNumberGenerator]::Fill($keyBytes)
$key = [Convert]::ToBase64String($keyBytes).TrimEnd("=").Replace("+", "-").Replace("/", "_")

$env:V2RAYN_WEB_API_KEY = $key
$env:V2RAYN_WEB_AUTOSTART = "false"
$env:V2RAYN_DATA_HOME = ""

$start = [System.Diagnostics.ProcessStartInfo]::new()
$start.FileName = Join-Path $smokeRoot "LinoRuntimeSupervisor.exe"
$start.WorkingDirectory = $smokeRoot
$start.UseShellExecute = $false
$start.CreateNoWindow = $true
$start.RedirectStandardInput = $true
$start.RedirectStandardOutput = $true
$start.RedirectStandardError = $true
$start.ArgumentList.Add($PID.ToString())
$start.ArgumentList.Add((Join-Path $smokeRoot "v2rayN.WebAPI.exe"))
$start.ArgumentList.Add("--urls")
$start.ArgumentList.Add($baseUrl)
$start.Environment["V2RAYN_WEB_API_KEY"] = $key
$start.Environment["V2RAYN_WEB_AUTOSTART"] = "false"
$start.Environment["V2RAYN_DATA_HOME"] = ""

$process = [System.Diagnostics.Process]::Start($start)
$stdoutTask = $process.StandardOutput.ReadToEndAsync()
$stderrTask = $process.StandardError.ReadToEndAsync()

try {
    $healthy = $false
    $deadline = [DateTime]::UtcNow.AddSeconds(60)
    while ([DateTime]::UtcNow -lt $deadline) {
        try {
            $null = Invoke-RestMethod -Uri "$baseUrl/api/health" -Method Get -TimeoutSec 3
            $healthy = $true
            break
        } catch {
            if ($process.HasExited) {
                throw "The supervised upstream WebAPI exited during startup."
            }
            Start-Sleep -Milliseconds 400
        }
    }
    if (-not $healthy) {
        throw "The upstream WebAPI health endpoint did not become ready."
    }

    $loginBody = @{ key = $key } | ConvertTo-Json -Compress
    $login = Invoke-RestMethod -Uri "$baseUrl/api/auth/login" -Method Post -ContentType "application/json" -Body $loginBody -TimeoutSec 10
    if ($login.success -ne $true -or [string]::IsNullOrWhiteSpace($login.data.token)) {
        throw "The upstream WebAPI management-key login failed."
    }

    $headers = @{ Authorization = "Bearer $($login.data.token)" }
    $status = Invoke-RestMethod -Uri "$baseUrl/api/status" -Method Get -Headers $headers -TimeoutSec 10
    if ($status.success -ne $true) {
        throw "The authenticated upstream runtime status request failed."
    }

    $sampleVless = "vless://11111111-1111-4111-8111-111111111111@127.0.0.1:443?encryption=none&security=none&type=tcp#LinoVPN-Smoke"
    $importBody = @{ content = $sampleVless; isSubscription = $false } | ConvertTo-Json -Compress
    $import = Invoke-RestMethod -Uri "$baseUrl/api/profiles/import" -Method Post -Headers $headers -ContentType "application/json" -Body $importBody -TimeoutSec 10
    if ($import.success -ne $true -or $import.data.imported -lt 1) {
        throw "The upstream native API did not import the VLESS smoke profile."
    }

    $profiles = Invoke-RestMethod -Uri "$baseUrl/api/profiles?subscriptionId=" -Method Get -Headers $headers -TimeoutSec 10
    $smokeProfile = @($profiles.data) | Where-Object { $_.remarks -eq "LinoVPN-Smoke" } | Select-Object -First 1
    if ($profiles.success -ne $true -or $null -eq $smokeProfile) {
        throw "The imported VLESS profile was not returned by the native profile API."
    }

    $selection = Invoke-RestMethod -Uri "$baseUrl/api/profiles/$($smokeProfile.indexId)/select" -Method Post -Headers $headers -TimeoutSec 10
    if ($selection.success -ne $true) {
        throw "The upstream native API could not select the imported smoke profile."
    }

    $process.StandardInput.WriteLine("stop")
    $process.StandardInput.Flush()
    if (-not $process.WaitForExit(15000)) {
        throw "The runtime supervisor did not stop its child process on request."
    }

    Write-Host "PASS: supervised v2rayN WebAPI startup, authenticated status, VLESS import, profile listing, profile selection, and shutdown."
}
catch {
    if ($process -and -not $process.HasExited) {
        & taskkill.exe /PID $process.Id /T /F | Out-Null
    }
    $stdout = $stdoutTask.GetAwaiter().GetResult()
    $stderr = $stderrTask.GetAwaiter().GetResult()
    Write-Host $stdout
    Write-Host $stderr
    throw
}
finally {
    if ($process -and -not $process.HasExited) {
        & taskkill.exe /PID $process.Id /T /F | Out-Null
    }
    Remove-Item Env:V2RAYN_WEB_API_KEY -ErrorAction SilentlyContinue
    Remove-Item Env:V2RAYN_WEB_AUTOSTART -ErrorAction SilentlyContinue
    Remove-Item Env:V2RAYN_DATA_HOME -ErrorAction SilentlyContinue
}
