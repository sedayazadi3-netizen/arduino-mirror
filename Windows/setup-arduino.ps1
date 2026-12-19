# ============================================================
#  Arduino IDE 2.x - Mirror & Board URLs Setup (Windows)
# ============================================================
$ErrorActionPreference = "Stop"

# --- Mirror URLs (boards + libraries) ---
$mirrorBoardUrl = "https://raw.githubusercontent.com/sedayazadi3-netizen/arduino-mirror/main/package_index.json"
$mirrorLibUrl   = "https://raw.githubusercontent.com/sedayazadi3-netizen/arduino-libraries-mirror/main/library_index.json"

# --- Third-party board URLs (popular) ---
$thirdPartyUrls = @(
    "https://raw.githubusercontent.com/espressif/arduino-esp32/gh-pages/package_esp32_index.json",
    "https://raw.githubusercontent.com/esp8266/esp8266.github.io/master/stable/package_esp8266com_index.json",
    "https://raw.githubusercontent.com/stm32duino/BoardManagerFiles/main/package_stmicroelectronics_index.json",
    "https://github.com/earlephilhower/arduino-pico/releases/download/global/package_rp2040_index.json"
)

# --- 1) Arduino IDE must be closed ---
if (Get-Process -Name "Arduino IDE" -ErrorAction SilentlyContinue) {
    Write-Host "Please close Arduino IDE first, then run again." -ForegroundColor Yellow
    Read-Host "Press Enter to exit"
    exit 1
}

# --- 2) Locate arduino-cli.yaml ---
$candidates = @(
    (Join-Path $env:LOCALAPPDATA "Arduino15\arduino-cli.yaml"),
    (Join-Path $env:APPDATA       "Arduino15\arduino-cli.yaml"),
    (Join-Path $env:USERPROFILE   ".arduinoIDE\arduino-cli.yaml")
)
$file = $candidates | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $file) {
    # fall back to legacy location used by older scripts
    $file = Join-Path $env:USERPROFILE ".arduinoIDE\arduino-cli.yaml"
}
$dir = Split-Path $file -Parent
if (-not (Test-Path $dir)) {
    New-Item -ItemType Directory -Path $dir | Out-Null
}

# --- 3) Read existing config (or start empty) ---
$lines = @()
if (Test-Path $file) {
    Copy-Item $file "$file.bak-$(Get-Date -Format yyyyMMdd-HHmmss)"
    $lines = [System.IO.File]::ReadAllLines($file)
}

# --- 4) Merge board_manager.additional_urls ---
$existing = New-Object System.Collections.Generic.List[string]
$out      = New-Object System.Collections.Generic.List[string]
$inBM = $false; $skipList = $false; $done = $false

foreach ($l in $lines) {
    if ($skipList) {
        if ($l -match '^\s+-\s*(.+?)\s*$') {
            $existing.Add($Matches[1].Trim("'`""))
            continue
        } else {
            $skipList = $false
        }
    }
    if ($l -match '^board_manager:\s*$') {
        $inBM = $true
        $out.Add($l)
        continue
    }
    if ($inBM -and $l -match '^\S') { $inBM = $false }

    if ($inBM -and $l -match '^\s+additional_urls:\s*(.*)$') {
        $inline = $Matches[1].Trim()
        if ($inline -match '^\[(.*)\]$') {
            foreach ($u in $Matches[1].Split(',')) {
                $u = $u.Trim().Trim("'`"")
                if ($u) { $existing.Add($u) }
            }
        } else {
            $skipList = $true
        }
        $out.Add("  __URLS__")
        $done = $true
        continue
    }
    $out.Add($l)
}

$allBoardUrls = @($existing) + @($mirrorBoardUrl) + $thirdPartyUrls |
    Where-Object { $_ } | Select-Object -Unique

$boardBlock = "  additional_urls:`r`n" + (($allBoardUrls | ForEach-Object { "    - $_" }) -join "`r`n")

if ($done) {
    $text = ($out -join "`r`n") -replace '  __URLS__', $boardBlock
} elseif ($lines | Where-Object { $_ -match '^board_manager:\s*$' }) {
    $text = ($out -join "`r`n") -replace '(?m)^board_manager:\s*$', "board_manager:`r`n$boardBlock"
} else {
    $text = ($out -join "`r`n").TrimEnd() + "`r`nboard_manager:`r`n$boardBlock`r`n"
}

# --- 5) Set library.index_url ---
# Remove any existing library: block lines, then append fresh block
$cleanLines = @()
$inLib = $false
foreach ($l in $text -split "`r?`n") {
    if ($l -match '^library:\s*$') { $inLib = $true; continue }
    if ($inLib -and $l -match '^\S') { $inLib = $false }
    if (-not $inLib) { $cleanLines += $l }
}
$text = ($cleanLines -join "`r`n").TrimEnd()
$text += "`r`nlibrary:`r`n  index_url: $mirrorLibUrl`r`n"

# --- 6) Write back ---
[System.IO.File]::WriteAllText(
    $file,
    $text.TrimEnd() + "`r`n",
    (New-Object System.Text.UTF8Encoding $false)
)

# --- 7) Report ---
Write-Host "`nDone. Configuration updated at:" -ForegroundColor Green
Write-Host "  $file"
Write-Host "`nBoard Manager URLs:" -ForegroundColor Green
$allBoardUrls | ForEach-Object { Write-Host "  $_" }
Write-Host "`nLibrary index URL:" -ForegroundColor Green
Write-Host "  $mirrorLibUrl"
Write-Host "`nOpen Arduino IDE > Tools > Board > Boards Manager and install your board." -ForegroundColor Cyan
Write-Host "Then open Sketch > Include Library > Manage Libraries for libraries." -ForegroundColor Cyan
Read-Host "Press Enter to exit"
