# install.ps1
# 1-Click Installation Script for Shiva's PowerShell 7 Configuration
# Run via: irm "https://raw.githubusercontent.com/theskylighter/powershell-profile-config/main/install.ps1" | iex

$ErrorActionPreference = "Stop"

Write-Host "`n⚡ Installing Shiva's Turbocharged PowerShell Config..." -ForegroundColor Cyan

# 1. Create target directories if they don't exist
$profileDir = "$Home\Documents\PowerShell"
if (-not (Test-Path $profileDir)) {
    New-Item -ItemType Directory -Path $profileDir | Out-Null
    Write-Host "  → Created PowerShell profile folder: $profileDir" -ForegroundColor Green
}

# Base GitHub URL
$githubUser = "theskylighter" 
$githubRepo = "powershell-profile-config"
$rawUrl = "https://raw.githubusercontent.com/$githubUser/$githubRepo/main"

# Download files helper
function Download-ProfileFile {
    param(
        [string]$FileName,
        [string]$DestinationPath
    )
    Write-Host "  → Downloading $FileName..." -ForegroundColor Yellow
    try {
        Invoke-WebRequest -Uri "$rawUrl/$FileName" -OutFile $DestinationPath -UseBasicParsing
        Write-Host "    ✔ Installed $FileName successfully!" -ForegroundColor Green
    } catch {
        Write-Error "Failed to download $FileName. Check the raw repository URL."
    }
}

try {
    # 2. Download profile script & background updater
    Download-ProfileFile -FileName "Microsoft.PowerShell_profile.ps1" -DestinationPath "$profileDir\Microsoft.PowerShell_profile.ps1"
    Download-ProfileFile -FileName "Update-ProfileData.ps1" -DestinationPath "$profileDir\Update-ProfileData.ps1"

    # 3. Populate caches (quotes & trends) immediately
    Write-Host "  → Generating quotes & trends cache files..." -ForegroundColor Yellow
    & pwsh -NoProfile -File "$profileDir\Update-ProfileData.ps1"
    Write-Host "    ✔ Generated ps_quotes.txt & ps_trends.txt!" -ForegroundColor Green

    # 4. Check dependencies and prompt instructions
    Write-Host "`n🎨 Checking theme dependencies..." -ForegroundColor Cyan
    $hasOhMyPosh = Get-Command oh-my-posh -ErrorAction SilentlyContinue

    if (-not $hasOhMyPosh) {
        Write-Host "  💡 Tip: Install Oh My Posh to get the prompt theme: 'winget install JanDeDobbeleer.OhMyPosh -s winget'" -ForegroundColor Magenta
    }

    Write-Host "`n🎉 Installation Complete! Please restart your terminal or open a new tab." -ForegroundColor Green
} catch {
    Write-Host "`n❌ Installation failed: $($_.Exception.Message)" -ForegroundColor Red
}
