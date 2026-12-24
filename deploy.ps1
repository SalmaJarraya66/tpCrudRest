# Builds the WAR, starts GlassFish 5 and deploys the REST service.
#   .\deploy.cmd                                     finds GlassFish in your Downloads folder
#   .\deploy.cmd -GlassFish "C:\path\to\glassfish5"   uses this copy
#   .\deploy.cmd -Stop                               stops GlassFish
param([string]$GlassFish, [switch]$Stop)
$port = 8080
$name = 'BookTrainWebServiceRest'
$url = "http://localhost:$port/$name/resources/trains"

# --- GlassFish 5 with a Java 8 ---
function Get-ServerJava($asadmin) {
    # Java folder written in config\asenv.bat, if it exists
    $asenv = Join-Path (Split-Path (Split-Path $asadmin)) 'config/asenv.bat'
    $line = Get-Content $asenv -ErrorAction SilentlyContinue | Where-Object { $_ -match '^\s*set\s+AS_JAVA=(.+)$' } | Select-Object -Last 1
    if ($line -match '^\s*set\s+AS_JAVA=(.+)$') {
        $folder = $Matches[1].Trim().Trim('"')
        if (Test-Path (Join-Path $folder 'bin/java.exe')) { return $folder }
    }
}
function Test-Version5($asadmin) {
    $file = Join-Path (Split-Path (Split-Path $asadmin)) 'config/branding/glassfish-version.properties'
    return [bool](Get-Content $file -ErrorAction SilentlyContinue | Where-Object { $_ -match '^major_version=5' })
}
$root = $GlassFish
if (-not $root) { $root = Join-Path $HOME 'Downloads' }
$found = @(Get-ChildItem $root -Filter asadmin.bat -Recurse -ErrorAction SilentlyContinue |
    Select-Object -ExpandProperty FullName | Where-Object { Test-Version5 $_ })
if (-not $found) {
    Write-Host "GlassFish 5 was not found in $root. Use: .\deploy.cmd -GlassFish `"C:\path\to\glassfish5`"" -ForegroundColor Red
    exit 1
}
$asadmin = $found | Where-Object { Get-ServerJava $_ } | Select-Object -First 1
if ($asadmin) {
    $java8 = Get-ServerJava $asadmin
} else {
    $asadmin = $found[0]
    $java8 = Get-ChildItem 'C:\Program Files\Java\jdk1.8*' -Directory -ErrorAction SilentlyContinue |
        Select-Object -Last 1 -ExpandProperty FullName
    if (-not $java8) {
        Write-Host 'GlassFish 5 needs a JDK 8, which was not found.' -ForegroundColor Red
        exit 1
    }
    $env:AS_JAVA = $java8
}
Write-Host "GlassFish: $asadmin"
Write-Host "Its Java : $java8"

if ($Stop) {
    & $asadmin stop-domain domain1
    exit $LASTEXITCODE
}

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

# --- Build the WAR ---
Push-Location $PSScriptRoot
try { & $mvn clean package } finally { Pop-Location }
if ($LASTEXITCODE -ne 0) { exit 1 }

# --- Port: stop the Grizzly version of this TP, never another application ---
$running = $false
if (Get-Command Get-NetTCPConnection -ErrorAction SilentlyContinue) {
    $owners = Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue |
        Select-Object -ExpandProperty OwningProcess -Unique
    foreach ($id in $owners) {
        $process = Get-CimInstance Win32_Process -Filter "ProcessId=$id"
        if ($process.Name -eq 'java.exe' -and $process.CommandLine -match 'TP2_CRUD' -and
            $process.CommandLine -match 'exec:java') {
            Write-Host "Stopping the Grizzly version of the TP (process $id)."
            Stop-Process -Id $id -Force
            Start-Sleep -Seconds 1
        } elseif ($process.Name -eq 'java.exe' -and $process.CommandLine -match 'glassfish') {
            Write-Host 'GlassFish is already running.'
            $running = $true
        } else {
            Write-Host "Port $port is used by $($process.Name) (process $id), which is not this TP." -ForegroundColor Red
            exit 1
        }
    }
}

# --- Start GlassFish and deploy ---
if (-not $running) {
    & $asadmin start-domain domain1
    if ($LASTEXITCODE -ne 0) { Write-Host 'GlassFish did not start.' -ForegroundColor Red; exit 1 }
}
$war = Join-Path (Join-Path $PSScriptRoot 'target') "$name.war"
& $asadmin deploy --force=true --contextroot $name --name $name $war
if ($LASTEXITCODE -ne 0) { Write-Host 'The deployment failed.' -ForegroundColor Red; exit 1 }

# --- Check that the service answers ---
try {
    $answer = Invoke-WebRequest -UseBasicParsing -Uri $url
    Write-Host "`nBOOKTRAIN REST API IS RUNNING ON GLASSFISH (HTTP $([int]$answer.StatusCode))" -ForegroundColor Green
    Write-Host $url
    Write-Host 'To stop it: .\deploy.cmd -Stop'
} catch {
    Write-Host "Deployed, but $url does not answer: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}
