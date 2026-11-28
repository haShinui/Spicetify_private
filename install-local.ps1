# Installs Comfy from THIS local copy of the repository instead of downloading upstream.
#
# The regular Comfy user.css / theme.js only contain a loader that pulls the theme from
# comfy-themes.github.io, so changes made in this fork would never reach Spotify. This script
# copies the compiled files from the fork straight into the Spicetify Themes folder.
#
# Usage (from the repository root):
#   powershell -ExecutionPolicy Bypass -File .\install-local.ps1               # keeps your current color scheme
#   powershell -ExecutionPolicy Bypass -File .\install-local.ps1 -Scheme Nord  # pick a scheme from Comfy\color.ini

param (
	[string] $Scheme = ""
)

$ErrorActionPreference = "Stop"
$src = Join-Path $PSScriptRoot "Comfy"

if (-not (Get-Command spicetify -ErrorAction SilentlyContinue)) {
	Write-Host "spicetify was not found on your PATH. Install Spicetify first, then run this again." -ForegroundColor Red
	exit 1
}

$themeDir = Join-Path (Split-Path (spicetify -c)) "Themes\Comfy"
New-Item -ItemType Directory -Force -Path $themeDir | Out-Null

Copy-Item (Join-Path $src "app.css") (Join-Path $themeDir "user.css") -Force
Copy-Item (Join-Path $src "theme.script.js") (Join-Path $themeDir "theme.js") -Force
Copy-Item (Join-Path $src "color.ini") (Join-Path $themeDir "color.ini") -Force
Write-Host "Copied Comfy from $src to $themeDir" -ForegroundColor Green

if (-not $Scheme) {
	$current = (spicetify config color_scheme | Out-String).Trim()
	if ($current -and $current -ne "marketplace") { $Scheme = $current } else { $Scheme = "Comfy" }
}

spicetify config current_theme Comfy color_scheme $Scheme
spicetify config inject_css 1 replace_colors 1 overwrite_assets 1 inject_theme_js 1
spicetify apply

Write-Host "Done. Comfy ($Scheme) is applied from your local copy." -ForegroundColor Green
