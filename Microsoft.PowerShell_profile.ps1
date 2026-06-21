# ==============================================================================
# 1. Environment & Global Definitions (Runs in all shells: interactive & script)
# ==============================================================================
$env:PYTHONIOENCODING="utf-8"

# ==============================================================================
# 1.5 Local / Private Profile Loader (Dot-source private functions/secrets)
# ==============================================================================
$localProfile = "$PSScriptRoot\Microsoft.PowerShell_profile.local.ps1"
if (Test-Path $localProfile) {
    . $localProfile
}

# ==============================================================================
# 2. Interactive Shell Only Configurations (Skipped for scripts/sub-shells)
# ==============================================================================
if (-not [System.Console]::IsOutputRedirected -and [Environment]::UserInteractive) {

    # Set console output encoding to UTF-8 for proper emoji/Unicode rendering
    [Console]::OutputEncoding = [System.Text.Encoding]::UTF8

    # --- System info ---
    # fastfetch # Uncomment this line if you want to display system info on shell startup

    # --- Motivational Quotes ---
    $quotesFile = "$Home\Documents\ps_quotes.txt"
    if (Test-Path $quotesFile) {
        $quotes = Get-Content $quotesFile
    } else {
        # Default fallback quotes if the file doesn't exist yet
        $quotes = @(
            "First, solve the problem. Then, write the code. - John Johnson",
            "Clean code always looks like it was written by someone who cares. - Michael Feathers",
            "Talk is cheap. Show me the code. - Linus Torvalds",
            "Software is a great combination between artistry and engineering. - Bill Gates",
            "Make it work, make it right, make it fast. - Kent Beck",
            "Simplicity is the soul of efficiency. - Austin Freeman",
            "Code is like humor. When you have to explain it, it's bad. - Cory House",
            "Any fool can write code that a computer can understand. Good programmers write code that humans can understand. - Martin Fowler",
            "Fix the cause, not the symptom. - Steve Maguire",
            "Before software can be reusable it first has to be usable. - Ralph Johnson"
        )
        # Automatically create the quotes file for the user
        try {
            $quotes | Out-File -FilePath $quotesFile -Encoding utf8 -ErrorAction SilentlyContinue
        } catch {}
    }

    # --- Trending Topics ---
    $trendsFile = "$Home\Documents\ps_trends.txt"
    $trends = @()
    if (Test-Path $trendsFile) {
        $trends = Get-Content $trendsFile
    }

    # Background-update quotes & trends if they are more than 24 hours old or missing
    $needsUpdate = $false
    if (-not (Test-Path $quotesFile) -or -not (Test-Path $trendsFile)) {
        $needsUpdate = $true
    } else {
        $lastWriteQ = (Get-Item $quotesFile).LastWriteTime
        $lastWriteT = (Get-Item $trendsFile).LastWriteTime
        if ($lastWriteQ -lt (Get-Date).AddDays(-1) -or $lastWriteT -lt (Get-Date).AddDays(-1)) {
            $needsUpdate = $true
        }
    }
    if ($needsUpdate) {
        Start-Process pwsh -ArgumentList "-NoProfile -WindowStyle Hidden -File `"$Home\Documents\PowerShell\Update-ProfileData.ps1`"" -ErrorAction SilentlyContinue
    }

    # --- PowerShell Reminders (only where useful) ---
    $commands = @(
        "ls → list files/directories",
        "dir → list files/directories ",
        "cat → view file content ",
        "pwd → show current directory ",
        "echo → print text ",
        "kill → stop a process ",
        "rm → delete a file ",
        "cp → copy a file ",
        "mv → move/rename a file",
        "cls → clear the screen "
    )

    # Pick random quote + random commands safely
    if ($quotes -and $quotes.Count -gt 0) {
        $quote = $quotes | Get-Random
    } else {
        $quote = "Keep coding and stay awesome!"
    }
    $reminds = Get-Random $commands -Count 3

    # --- Show nicely formatted output ---
    Write-Host ""
    Write-Host "🌟 Quote of the Moment 🌟" -ForegroundColor Cyan
    Write-Host "$quote" -ForegroundColor Yellow
    Write-Host ""

    if ($trends -and $trends.Count -gt 0) {
        Write-Host "🔥 Twitter Trends (India):" -ForegroundColor Red
        foreach ($t in $trends) {
            Write-Host "  • $t" -ForegroundColor White
        }
        Write-Host ""
    }

    Write-Host "💡 PowerShell Reminders:" -ForegroundColor Green
    foreach ($cmd in $reminds) {
        Write-Host "  → $cmd" -ForegroundColor White
    }
    Write-Host ""

    # --- Shell Prompt Theme (oh-my-posh) ---
    $PSStyle.FileInfo.Directory = "`e[4;1m"
    oh-my-posh init pwsh --config "C:\Users\shiva\AppData\Local\Programs\oh-my-posh\themes\montys.omp.json" | Invoke-Expression
}
