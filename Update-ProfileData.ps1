# Update-ProfileData.ps1
# This script runs asynchronously in the background to refresh local profile caches (quotes & trends).

$quotesFile = "$Home\Documents\ps_quotes.txt"
$trendsFile = "$Home\Documents\ps_trends.txt"

# ==============================================================================
# 1. Update Quotes & Jokes (GitHub + JokeAPI)
# ==============================================================================
$newQuotes = [System.Collections.Generic.List[string]]::new()

# Fetch Programming Jokes from JokeAPI
try {
    $jokeUrl = "https://v2.jokeapi.dev/joke/Programming?blacklistFlags=nsfw,religious,political,racist,sexist,explicit&amount=10"
    $jokeResponse = Invoke-RestMethod -Uri $jokeUrl -TimeoutSec 5 -ErrorAction SilentlyContinue
    if ($jokeResponse -and $jokeResponse.jokes) {
        foreach ($j in $jokeResponse.jokes) {
            if ($j.type -eq "single") {
                $jokeText = $j.joke.Replace("`n", " ").Replace("`r", " ").Trim()
                $newQuotes.Add($jokeText)
            } elseif ($j.type -eq "twopart") {
                $setupText = $j.setup.Replace("`n", " ").Replace("`r", " ").Trim()
                $deliveryText = $j.delivery.Replace("`n", " ").Replace("`r", " ").Trim()
                $newQuotes.Add(("{0} - {1}" -f $setupText, $deliveryText))
            }
        }
    }
} catch {}

# Fetch Programming Quotes from GitHub
try {
    $quotesUrl = "https://raw.githubusercontent.com/skolakoda/programming-quotes/master/src/data/quotes.json"
    $githubResponse = Invoke-RestMethod -Uri $quotesUrl -TimeoutSec 5 -ErrorAction SilentlyContinue
    if ($githubResponse -and $githubResponse.Count -gt 0) {
        # Select 20 random quotes from the GitHub database
        $selected = Get-Random $githubResponse -Count 20
        foreach ($q in $selected) {
            if ($q.en -and $q.author) {
                $quoteText = $q.en.Replace("`n", " ").Replace("`r", " ").Trim()
                $authorText = $q.author.Trim()
                $newQuotes.Add(("{0} - {1}" -f $quoteText, $authorText))
            }
        }
    }
} catch {}

# Fallback base list (classic quotes)
$fallbackQuotes = @(
    "First, solve the problem. Then, write the code. - John Johnson",
    "Clean code always looks like it was written by someone who cares. - Michael Feathers",
    "Talk is cheap. Show me the code. - Linus Torvalds",
    "Software is a great combination between artistry and engineering. - Bill Gates",
    "Make it work, make it right, make it fast. - Kent Beck",
    "Simplicity is the soul of efficiency. - Austin Freeman",
    "Code is like humor. When you have to explain it, it's bad. - Cory House",
    "Any fool can write code that a computer can understand. Good programmers write code that humans can understand. - Martin Fowler",
    "Fix the cause, not the symptom. - Steve Maguire",
    "Before software can be reusable it first has to be usable. - Ralph Johnson",
    "Computers are good at following instructions, but not at reading your mind. - Donald Knuth",
    "There are only two hard things in Computer Science: cache invalidation and naming things. - Phil Karlton"
)

# Merge and shuffle quotes
$finalQuotes = @()
if ($newQuotes.Count -gt 0) {
    $finalQuotes = ($newQuotes + $fallbackQuotes) | Get-Random -Count 30
} else {
    $finalQuotes = $fallbackQuotes | Get-Random -Count 12
}

if ($finalQuotes.Count -gt 0) {
    try {
        $finalQuotes | Out-File -FilePath $quotesFile -Encoding utf8 -Force
    } catch {}
}

# ==============================================================================
# 2. Update Twitter/X Trends (India via trends24.in/india/)
# ==============================================================================
try {
    $trendsUrl = "https://trends24.in/india/"
    $h = Invoke-WebRequest -Uri $trendsUrl -UseBasicParsing -TimeoutSec 10 -ErrorAction SilentlyContinue
    if ($h -and $h.Content) {
        # Extract Twitter search links representing trending topics
        $pattern = '<a\s+href="https://twitter\.com/search\?q=[^"]+"\s+class=trend-link>([^<]+)</a>'
        $matches = [regex]::Matches($h.Content, $pattern)
        if ($matches.Count -gt 0) {
            $formattedTrends = [System.Collections.Generic.List[string]]::new()
            # Select the top 10 trends for the current hour
            $uniqueTrends = $matches | Select-Object -First 10 | ForEach-Object { $_.Groups[1].Value.Trim() }
            foreach ($trend in $uniqueTrends) {
                # Decode HTML entities (e.g. &amp; or &#39;) to plain text
                $decodedTrend = [System.Net.WebUtility]::HtmlDecode($trend)
                if ($decodedTrend) {
                    $formattedTrends.Add($decodedTrend)
                } else {
                    $formattedTrends.Add($trend)
                }
            }
            if ($formattedTrends.Count -gt 0) {
                $formattedTrends | Out-File -FilePath $trendsFile -Encoding utf8 -Force
            }
        }
    }
} catch {}
