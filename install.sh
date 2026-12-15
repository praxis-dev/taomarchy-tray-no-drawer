#!/bin/bash
# Installs the post-update hook, builds the widget and switches the bar to it.
set -euo pipefail
here="$(dirname "$(readlink -f "$0")")"
hook="$HOME/.config/omarchy/hooks/post-update.d/tray-no-drawer"
mkdir -p "$(dirname "$hook")"
printf '#!/bin/bash\nexec %q\n' "$here/rebuild" >"$hook"
chmod +x "$hook"
"$here/rebuild"
prefix="${USER:-$(id -un)}"
cfg="$HOME/.config/omarchy/shell.json"
if grep -q '"omarchy\.tray"' "$cfg"; then
  cp "$cfg" "$cfg.bak.$(date +%s)"
  sed -i "s/\"omarchy\.tray\"/\"$prefix.tray\"/" "$cfg"
fi
