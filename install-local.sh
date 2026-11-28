#!/bin/sh
# Installs Comfy from THIS local copy of the repository instead of downloading upstream.
#
# The regular Comfy user.css / theme.js only contain a loader that pulls the theme from
# comfy-themes.github.io, so changes made in this fork would never reach Spotify. This script
# copies the compiled files from the fork straight into the Spicetify Themes folder.
#
# Usage (from the repository root):
#   sh install-local.sh          # keeps your current color scheme
#   sh install-local.sh Nord     # pick a scheme from Comfy/color.ini

set -e

src="$(cd "$(dirname "$0")" && pwd)/Comfy"

if ! command -v spicetify >/dev/null 2>&1; then
	echo "spicetify was not found on your PATH. Install Spicetify first, then run this again."
	exit 1
fi

theme_dir="$(dirname "$(spicetify -c)")/Themes/Comfy"
mkdir -p "$theme_dir"

cp "$src/app.css" "$theme_dir/user.css"
cp "$src/theme.script.js" "$theme_dir/theme.js"
cp "$src/color.ini" "$theme_dir/color.ini"
echo "Copied Comfy from $src to $theme_dir"

scheme="$1"
if [ -z "$scheme" ]; then
	current="$(spicetify config color_scheme | tr -d '[:space:]')"
	if [ -n "$current" ] && [ "$current" != "marketplace" ]; then scheme="$current"; else scheme="Comfy"; fi
fi

spicetify config current_theme Comfy color_scheme "$scheme"
spicetify config inject_css 1 replace_colors 1 overwrite_assets 1 inject_theme_js 1
spicetify apply

echo "Done. Comfy ($scheme) is applied from your local copy."
