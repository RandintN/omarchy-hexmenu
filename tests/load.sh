#!/bin/bash
# Opens the whole plugin in a Quickshell of its own, off screen and with no
# way to reach the running Hyprland. Off screen there are no layer surfaces, so
# a copy is opened with a plain window in place of the panel.
plugin=$(realpath "$(dirname "$0")/..")
shell="${OMARCHY_PATH:-/usr/share/omarchy}/shell"
[[ -d $shell/Commons ]] && command -v quickshell >/dev/null || { echo "needs quickshell and Omarchy"; exit 1; }

dir=$(mktemp -d)
trap 'rm -rf "$dir"' EXIT
mkdir -p "$dir/config" "$dir/home/omarchy"
for entry in "$shell"/*; do
  [[ $(basename "$entry") == shell.qml ]] || ln -s "$entry" "$dir/config/"
done
mkdir "$dir/plugin"
cp -r "$plugin"/*.qml "$plugin"/*.js "$plugin/i18n" "$dir/plugin/"
sed -i -e 's/^  PanelWindow {/  FloatingWindow {/' \
  -e '/^    \(WlrLayershell\.\|exclusionMode:\|anchors {\)/d' "$dir/plugin/HexMenu.qml"
cp "$plugin/tests/load.qml" "$dir/config/shell.qml"
echo '{"menu":{"root":{"J":{"label":"Mine","run":["true"]}},"__proto__":{"K":{"label":"x","run":["y"]}}},"grid":{"nudge":7}}' \
  >"$dir/home/omarchy/hexmenu.json"

env -u HYPRLAND_INSTANCE_SIGNATURE PLUGIN="$dir/plugin" XDG_CONFIG_HOME="$dir/home" QT_QPA_PLATFORM=offscreen \
  QT_QUICK_BACKEND=software QT_QPA_PLATFORMTHEME= QT_STYLE_OVERRIDE= \
  timeout 10 quickshell -p "$dir/config" --no-color >"$dir/log" 2>&1 </dev/null
if grep -q "RESULT ok" "$dir/log" && ! grep -qE "FAIL|(HexMenu|HexView|PointerGrid)\.qml.*(Error|non-existent)" "$dir/log"; then
  echo ok
else
  grep -vE "INFO|qmlscanner" "$dir/log"
  exit 1
fi
