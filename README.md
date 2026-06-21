# ⚡ Shiva's Turbocharged PowerShell 7 Profile

[![PowerShell Version](https://img.shields.io/badge/PowerShell-7.6+-blue.svg?style=for-the-badge&logo=powershell)](https://github.com/PowerShell/PowerShell)
[![Startup Time](https://img.shields.io/badge/Startup_Time-~130ms-green.svg?style=for-the-badge&logo=speedtest)](https://github.com/shiva/powershell-config)
[![License](https://img.shields.io/badge/License-MIT-yellow.svg?style=for-the-badge)](https://opensource.org/licenses/MIT)

A lightweight, optimized, and dynamic PowerShell 7 profile designed for high-performance developer workflows. Featuring real-time **Twitter (X) Trends** and daily **Programming Quotes/Jokes** loaded asynchronously in the background.

![Terminal Preview](./screenshot.png)

---

## ✨ Features

* **🏎️ Zero-Lag Startup**: Structured to avoid launching slow runtime interpreters (like Python, Node, or Ruby) during shell initialization.
* **🔄 Asynchronous Revalidation**: Skips expensive network requests during startup. Updates quotes and trends asynchronously in a hidden, detached background window once every 24 hours.
* **🔥 Real-time Twitter Trends**: Dynamically scrapes and caches the top 10 trending topics on X (Twitter) in India.
* **🌟 Dev Wisdom & Humor**: Displays a daily programming quote or tech joke fetched directly from JokeAPI & GitHub databases.
* **💡 Cheat Sheet Reminders**: Rotates useful terminal keyboard shortcuts and alias cheatsheets.
* **🎨 Prompt Theme Ready**: Configured to work natively with the Oh My Posh `montys` theme using UTF-8 character encodings.
* **⚙️ Fast-Exit Guard**: Detects sub-shells or non-interactive tasks and exits the profile immediately in ~36ms to optimize script execution speeds.

---

## 📦 Quick Start (1-Click Installation)

Open **PowerShell 7** and run the following command to download and install this configuration automatically:

```powershell
irm "https://raw.githubusercontent.com/theskylighter/powershell-profile-config/main/install.ps1" | iex
```

---

## 🔧 Prerequisites

This profile is designed to load quickly even if dependencies are missing. However, to get the complete visual experience, install **Oh My Posh** for terminal theme styling:

```powershell
winget install JanDeDobbeleer.OhMyPosh -s winget
```

---

## 🪟 Windows Terminal Transparency & Acrylic Blur (Optional)

The transparent acrylic background blur shown in the screenshot is a **Windows Terminal** setting (not native to PowerShell). To copy this look:

1. Open **Windows Terminal** and press `Ctrl + ,` to open Settings.
2. Click **Open JSON file** at the bottom-left corner of the Settings UI.
3. Paste the following properties inside your default profile block (`profiles` -> `defaults`):

```json
{
    "useAcrylic": true,
    "opacity": 64
}
```

4. Save the file (`Ctrl + S`), and the transparency effect will apply instantly.

---

## 📂 File Structure

The project files are mapped inside your user profile as follows:

* [Microsoft.PowerShell_profile.ps1](./Microsoft.PowerShell_profile.ps1) — **Main Profile Script**: Sets up the UTF-8 console environment, handles the layout display, and manages prompt initialization (`oh-my-posh`).
* [Microsoft.PowerShell_profile.local.ps1](./Microsoft.PowerShell_profile.local.ps1) — **Private Local Settings**: *[Git-ignored]* Store your machine-specific configurations, environment variables, and personal utility functions (e.g., `hadoop`, `shivam`, `log`).
* [Update-ProfileData.ps1](./Update-ProfileData.ps1) — **Background Updater**: Runs asynchronously to scrape Twitter trends and fetch fresh programming quotes without blocking your console startup.
* [install.ps1](./install.ps1) — **Installer**: Handles directory creation, file downloads, initial cache generation, and theme dependency checks.
* [screenshot.png](./screenshot.png) — **Preview Screenshot**: Terminal UI rendering showcase used in the README.
* `~/Documents/ps_quotes.txt` — **Quotes Cache**: Local text cache of programming quotes and jokes.
* `~/Documents/ps_trends.txt` — **Trends Cache**: Local text cache of trending Twitter topics.

---

## 🤝 Customizing Emojis & Formats
If your terminal font doesn't render certain emojis, or you want to customize your trends location:
* **Change Region**: Edit the `$trendsUrl` inside `Update-ProfileData.ps1` to change your Google/Twitter trends region (e.g. `geo=US` for United States).
* **Customize Reminders**: Modify the `$commands` array inside `Microsoft.PowerShell_profile.ps1` to add your own keyboard shortcut tips or alias cheat sheets.
