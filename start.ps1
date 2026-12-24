# Finds Java and Maven, checks port 8080, then compiles and starts the server.
$port = 8080

# --- Java: Maven needs a JDK 17 or newer, not the old Java 8 runtime ---
function Test-Jdk($folder) {
    if (-not $folder) { return $false }
    $release = Join-Path $folder 'release'
    $javac = @('javac.exe', 'javac') | Where-Object { Test-Path (Join-Path (Join-Path $folder 'bin') $_) }
    if (-not $javac -or -not (Test-Path $release)) { return $false }
    $line = Get-Content $release | Where-Object { $_ -match '^JAVA_VERSION="(\d+)' } | Select-Object -First 1
    return ($line -match '"(\d+)' -and [int]$Matches[1] -ge 17)
}
$jdks = @($env:JAVA_HOME)
$onPath = Get-Command javac -ErrorAction SilentlyContinue | Select-Object -First 1
if ($onPath) { $jdks += Split-Path (Split-Path $onPath.Source) }
foreach ($root in 'C:\Program Files\Eclipse Adoptium', 'C:\Program Files\Java') {
    if (Test-Path $root) { $jdks += (Get-ChildItem $root -Directory).FullName }
}
$jdk = $jdks | Where-Object { Test-Jdk $_ } | Select-Object -First 1
if (-not $jdk) {
    Write-Host 'JDK 17 or newer was not found. Set JAVA_HOME to your JDK 17 folder.' -ForegroundColor Red
    exit 1
}
$env:JAVA_HOME = $jdk
Write-Host "Java : $jdk"

# --- Maven: from the PATH, otherwise from C:\tools ---
$mvn = (Get-Command mvn -ErrorAction SilentlyContinue | Select-Object -First 1).Source
if (-not $mvn) {
    $mvn = Get-ChildItem 'C:\tools\apache-maven-*\bin\mvn.cmd' -ErrorAction SilentlyContinue |
        Select-Object -Last 1 -ExpandProperty FullName
}
if (-not $mvn) {
    Write-Host 'Maven was not found on the PATH or in C:\tools.' -ForegroundColor Red
    exit 1
}
Write-Host "Maven: $mvn"

# --- Port: stop an old copy of this TP, never another application ---
if (Get-Command Get-NetTCPConnection -ErrorAction SilentlyContinue) {
    $owners = Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue |
        Select-Object -ExpandProperty OwningProcess -Unique
    foreach ($id in $owners) {
        $process = Get-CimInstance Win32_Process -Filter "ProcessId=$id"
        if ($process.Name -eq 'java.exe' -and $process.CommandLine -match 'TP2_CRUD' -and
            $process.CommandLine -match 'exec:java') {
            Write-Host "Stopping the old TP server (process $id)."
            Stop-Process -Id $id -Force
            Start-Sleep -Seconds 1
        } else {
            Write-Host "Port $port is used by $($process.Name) (process $id), which is not this TP." -ForegroundColor Red
            Write-Host "Close it, or if you are sure run: Stop-Process -Id $id -Force"
            exit 1
        }
    }
}

# --- Compile and start (Ctrl+C to stop) ---
Push-Location $PSScriptRoot
try { & $mvn clean compile exec:java } finally { Pop-Location }
