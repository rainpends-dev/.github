# New laptop setup, part 1 of 2: install the tools. Run as ADMINISTRATOR.
#   powershell -ExecutionPolicy Bypass -File .\tools\setup-1-tools.ps1
# Safe to run again: anything already installed is skipped or updated.

$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
  [Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
  Write-Warning 'Run this in PowerShell opened with "Run as administrator".'
  exit 1
}

[Net.ServicePointManager]::SecurityProtocol = 'Tls12'
$ProgressPreference = 'SilentlyContinue'
function Update-SessionPath {
  $env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' +
              [Environment]::GetEnvironmentVariable('Path', 'User')
}

# 1. Tools via winget
$packages = @(
  'EclipseAdoptium.Temurin.25.JDK',   # Java, needed by Clojure
  'Git.Git',
  'GitHub.cli',
  'Microsoft.VisualStudioCode',
  'OpenJS.NodeJS.LTS'                 # for TypeScript projects
)
foreach ($id in $packages) {
  Write-Host "`n== $id" -ForegroundColor Cyan
  winget install --id $id -e --silent --accept-package-agreements --accept-source-agreements
}
Update-SessionPath

# 2. JAVA_HOME for the whole machine (the Clojure installer looks for it)
$java = Get-Command java -ErrorAction SilentlyContinue
if (-not $java) {
  Write-Warning 'java is not on PATH yet. Close this window, open a new admin PowerShell and run this script again.'
  exit 1
}
$javaHome = Split-Path (Split-Path $java.Source)
[Environment]::SetEnvironmentVariable('JAVA_HOME', $javaHome, 'Machine')
$env:JAVA_HOME = $javaHome
Write-Host "`nJAVA_HOME = $javaHome" -ForegroundColor Green

# 3. Clojure CLI (latest clj-msi release)
if (Get-Command clojure -ErrorAction SilentlyContinue) {
  Write-Host 'Clojure CLI already installed.' -ForegroundColor Green
} else {
  Write-Host "`n== Clojure CLI" -ForegroundColor Cyan
  $release = Invoke-RestMethod 'https://api.github.com/repos/casselc/clj-msi/releases/latest'
  $asset = $release.assets | Where-Object name -like '*.msi' | Select-Object -First 1
  if (-not $asset) {
    Write-Warning 'No .msi in the latest clj-msi release. Install it by hand from https://github.com/casselc/clj-msi/releases'
  } else {
    $msi = Join-Path $env:TEMP $asset.name
    Invoke-WebRequest $asset.browser_download_url -OutFile $msi
    Write-Host 'Click through the installer. Press OK on any "Java" or "active terminals" warnings.'
    Start-Process msiexec.exe -ArgumentList '/i', "`"$msi`"" -Wait
    Update-SessionPath
  }
}

# 4. VS Code extension for Clojure
if (Get-Command code -ErrorAction SilentlyContinue) {
  code --install-extension betterthantomorrow.calva
} else {
  Write-Warning 'VS Code command "code" not found yet. After restarting, run: code --install-extension betterthantomorrow.calva'
}

Write-Host "`nPart 1 done. Close ALL PowerShell windows, open a NORMAL one, and run tools\setup-2-account.ps1." -ForegroundColor Green
