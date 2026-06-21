# install.ps1
# 1-Click Installation Script for Shiva's PowerShell 7 Configuration
# Run via: irm "https://raw.githubusercontent.com/theskylighter/powershell-profile-config/main/install.ps1" | iex

$ErrorActionPreference = "Stop"

Write-Host "`n⚡ Installing Shiva's Turbocharged PowerShell Config..." -ForegroundColor Cyan

# --- 1. Version Check ---
if ($PSVersionTable.PSVersion.Major -lt 7) {
    Write-Host "⚠️ Warning: You are running PowerShell version $($PSVersionTable.PSVersion.Major)." -ForegroundColor Yellow
    Write-Host "This configuration is optimized for PowerShell 7+. Proceeding anyway..." -ForegroundColor Yellow
}

# --- 2. Create target directory ---
$profileDir = "$Home\Documents\PowerShell"
if (-not (Test-Path $profileDir)) {
    New-Item -ItemType Directory -Path $profileDir | Out-Null
    Write-Host "  → Created PowerShell profile folder: $profileDir" -ForegroundColor Green
}

# --- 3. Backup pre-existing profiles ---
$targetProfile = "$profileDir\Microsoft.PowerShell_profile.ps1"
if (Test-Path $targetProfile) {
    $timestamp = (Get-Date).ToString("yyyyMMdd_HHmmss")
    $backupPath = "$targetProfile.bak.$timestamp"
    Copy-Item -Path $targetProfile -Destination $backupPath -Force
    Write-Host "  → Created backup of existing profile: $backupPath" -ForegroundColor Green
}

# Base GitHub URL
$githubUser = "theskylighter" 
$githubRepo = "powershell-profile-config"
$rawUrl = "https://raw.githubusercontent.com/$githubUser/$githubRepo/main"

# Download files helper with transactional temp downloads
function Download-ProfileFile {
    param(
        [string]$FileName,
        [string]$DestinationPath
    )
    $tempPath = "$DestinationPath.tmp"
    Write-Host "  → Downloading $FileName..." -ForegroundColor Yellow
    try {
        # Fetch file with a 10-second timeout
        Invoke-WebRequest -Uri "$rawUrl/$FileName" -OutFile $tempPath -UseBasicParsing -TimeoutSec 10
        if ((Test-Path $tempPath) -and (Get-Item $tempPath).Length -gt 0) {
            Move-Item -Path $tempPath -Destination $DestinationPath -Force
            Write-Host "    ✔ Installed $FileName successfully!" -ForegroundColor Green
        } else {
            throw "Downloaded file is empty."
        }
    } catch {
        if (Test-Path $tempPath) { Remove-Item $tempPath -Force }
        throw "Failed to download $FileName. Details: $($_.Exception.Message)"
    }
}

try {
    # --- 4. Download profile script & background updater ---
    Download-ProfileFile -FileName "Microsoft.PowerShell_profile.ps1" -DestinationPath $targetProfile
    Download-ProfileFile -FileName "Update-ProfileData.ps1" -DestinationPath "$profileDir\Update-ProfileData.ps1"

    # --- 5. Populate caches (quotes & trends) ---
    Write-Host "  → Generating quotes & trends cache files..." -ForegroundColor Yellow
    try {
        # Run with ExecutionPolicy Bypass to avoid permission blocks
        & pwsh -NoProfile -ExecutionPolicy Bypass -File "$profileDir\Update-ProfileData.ps1"
        Write-Host "    ✔ Generated ps_quotes.txt & ps_trends.txt!" -ForegroundColor Green
    } catch {
        Write-Host "  ⚠️ Warning: Could not pre-generate cache files (offline?). Fallback quotes will be used." -ForegroundColor Yellow
    }

    # --- 6. Dependency Checks ---
    Write-Host "`n🎨 Checking theme dependencies..." -ForegroundColor Cyan
    $hasOhMyPosh = Get-Command oh-my-posh -ErrorAction SilentlyContinue
    if (-not $hasOhMyPosh) {
        Write-Host "  💡 Tip: Install Oh My Posh to get the prompt theme: 'winget install JanDeDobbeleer.OhMyPosh -s winget'" -ForegroundColor Magenta
    }

    Write-Host "`n🎉 Installation Complete! Please restart your terminal or open a new tab." -ForegroundColor Green
} catch {
    Write-Host "`n❌ Installation failed: $_" -ForegroundColor Red
}
