# New laptop setup, part 2 of 2: GitHub sign-in, Git identity, repositories, shortcuts.
# Run in a NORMAL (not administrator) PowerShell, after part 1:
#   powershell -ExecutionPolicy Bypass -File .\tools\setup-2-account.ps1
# Safe to run again: finished steps are skipped.

param(
  [string]$Org = 'rainpends-dev',
  [string]$Name = 'Rainier Pendon',
  [string]$Email = '125429209+rainpends@users.noreply.github.com',
  [string[]]$Repos = @('.github', 'donations-api', 'clojure-practice'),
  [string]$CodeDir = "$HOME\code"
)

$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
  [Security.Principal.WindowsBuiltInRole]::Administrator)
if ($isAdmin) {
  Write-Warning 'Run this in a NORMAL PowerShell window, not as administrator, so the files belong to you.'
  exit 1
}
foreach ($cmd in 'git', 'gh', 'clojure') {
  if (-not (Get-Command $cmd -ErrorAction SilentlyContinue)) {
    Write-Warning "$cmd not found. Run part 1 first, then open a new PowerShell window."
    exit 1
  }
}

# 1. GitHub sign-in
gh auth status *> $null
if ($LASTEXITCODE -ne 0) {
  Write-Host 'Signing in to GitHub (a browser window will open)...' -ForegroundColor Cyan
  gh auth login --hostname github.com --git-protocol https --web
}
gh auth setup-git
if (-not (gh extension list | Select-String 'gh-stack' -Quiet)) { gh extension install github/gh-stack }

# 2. Git identity (private no-reply email)
git config --global user.name $Name
git config --global user.email $Email
git config --global init.defaultBranch main

# 3. Repositories
New-Item -ItemType Directory -Force -Path $CodeDir | Out-Null
foreach ($repo in $Repos) {
  $folder = if ($repo -eq '.github') { 'dot-github' } else { $repo }
  $dest = Join-Path $CodeDir $folder
  if (Test-Path $dest) { Write-Host "$folder already here, skipping."; continue }
  gh repo view "$Org/$repo" *> $null
  if ($LASTEXITCODE -eq 0) { gh repo clone "$Org/$repo" $dest }
  else { Write-Host "$Org/$repo not found, skipping." }
}

# 4. Shortcuts in every PowerShell window
Set-ExecutionPolicy -Scope CurrentUser RemoteSigned -Force
if (-not (Test-Path $PROFILE)) { New-Item -ItemType File -Force -Path $PROFILE | Out-Null }
$line = '. "$HOME\code\dot-github\tools\arc.ps1"'
if (-not (Select-String -Path $PROFILE -Pattern $line -SimpleMatch -Quiet)) { Add-Content $PROFILE $line }

# 5. Check
Write-Host "`n== Checks" -ForegroundColor Cyan
java -version
clojure -M -e '(println "Clojure OK:" (+ 1 2))'
node --version
gh --version | Select-Object -First 1
Write-Host "`nPart 2 done. Open a new PowerShell window and run ahelp." -ForegroundColor Green
