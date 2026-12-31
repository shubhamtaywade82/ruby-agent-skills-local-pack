#!/usr/bin/env bash
# Copies the kit into a Rails repository. It never overwrites a file: where one exists, it says what to add by hand.
#
#   ./install.sh path/to/app path/to/guides
set -euo pipefail

app=${1:?usage: ./install.sh path/to/app path/to/guides}
guides=${2:?usage: ./install.sh path/to/app path/to/guides}
kit=$(cd "$(dirname "$0")" && pwd)

[ -f "$app/config/application.rb" ] || { echo "$app is not a Rails app" >&2; exit 1; }
ls "$guides"/ruby-rails-*.md >/dev/null

mkdir -p "$app/docs/guides"
cp "$guides"/ruby-rails-*.md "$app/docs/guides/"

(cd "$kit" && find AGENTS.md CLAUDE.md bin config spec .github -type f | sort) | while read -r file; do
  if [ -e "$app/$file" ]; then
    echo "exists, merge by hand: $file"
  else
    mkdir -p "$app/$(dirname "$file")"
    cp -p "$kit/$file" "$app/$file"
    echo "added: $file"
  fi
done

echo "Now follow \"After copying\" in the kit's README."
