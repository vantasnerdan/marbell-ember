#!/usr/bin/env bash
# Marbell Ember for Tern: the CSS theme, the glass plate plugin, the xonsh launcher and
# the settings in tern/settings.json. Keeps a numbered backup of every file it replaces
# and changes only the settings it sets. Safe to run again after a pull.
set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
root="$(dirname "$here")"
tern="${TERN_EXE:-$(command -v tern || true)}"
if [ -z "$tern" ]; then
  echo "Tern is not installed: there is no tern command on PATH." >&2
  exit 1
fi
cfg="${TERN_CONFIG_DIR:-${XDG_CONFIG_HOME:-$HOME/.config}/tern}"

put() {  # put <src> <dest> [mode]: copy only when it differs, keeping a numbered backup
  if [ -f "$2" ] && cmp -s "$1" "$2"; then return 0; fi
  mkdir -p "$(dirname "$2")"
  cp --backup=numbered "$1" "$2"
  chmod "${3:-644}" "$2"
  echo "  $2"
}

echo "tern: $cfg"

# The theme. It builds on omp's Ember theme (@import "marbell-ember"), which Tern reads
# from omp's themes folder. Without omp, a copy goes in Tern's own themes folder.
put "$here/marbell-ember-glass.css" "$cfg/themes/marbell-ember-glass.css"
omp_themes=""
if command -v omp >/dev/null 2>&1; then
  ompcfg="$(omp config path)"
  [ -f "$ompcfg" ] || ompcfg="$ompcfg/config.yml"
  omp_themes="$(dirname "$ompcfg")/themes"
fi
if [ -z "$omp_themes" ] || [ ! -f "$omp_themes/marbell-ember.json" ]; then
  put "$root/omp/themes/marbell-ember.json" "$cfg/themes/marbell-ember.json"
fi

# The glass plate. A theme can load a picture only from a plugin, so the plate ships as one.
plugins="$(TERN_CONFIG_DIR="$cfg" "$tern" plugin dir)"
installed="$plugins/marbell-ember-plate"
same=1
for f in plugin.toml plate.css window.luau; do
  cmp -s "$here/plate-plugin/$f" "$installed/$f" || same=0
done
cmp -s "$root/ember/plate.png" "$installed/plate.png" || same=0
if [ "$same" = 0 ]; then
  stage="$(mktemp -d)"
  trap 'rm -rf "$stage"' EXIT
  cp "$here"/plate-plugin/* "$root/ember/plate.png" "$stage/"
  TERN_CONFIG_DIR="$cfg" "$tern" plugin install "$stage" --force >/dev/null
  echo "  $installed"
fi

# The shell. New panes run the shared Ember xonsh prompt when xonsh is installed.
xonsh="${EMBER_XONSH:-$HOME/.local/bin/xonsh}"
shell=""
if [ -x "$xonsh" ]; then
  put "$here/xonsh-launch" "$cfg/ember/xonsh-launch" 755
  shell="$cfg/ember/xonsh-launch"
else
  echo "xonsh: not found at $xonsh, so Tern keeps its own shell (run ./install.sh first)"
fi

# Settings: merge tern/settings.json into Tern's settings.json. Keys it does not name are
# kept, and so are other keys inside "cursor" and "agents".
python3 - "$here/settings.json" "$cfg/settings.json" "$shell" <<'PY'
import json, os, shutil, sys, tempfile
from pathlib import Path

ours = json.loads(Path(sys.argv[1]).read_text())
path = Path(sys.argv[2])
if sys.argv[3]:
    ours.update(shell=sys.argv[3], native_prompt=False)

current = json.loads(path.read_text()) if path.exists() else {}

def merge(into, patch):
    for key, value in patch.items():
        if isinstance(value, dict) and isinstance(into.get(key), dict):
            merge(into[key], value)
        else:
            into[key] = value
    return into

merged = merge(json.loads(json.dumps(current)), ours)
if merged == current:
    sys.exit(0)
path.parent.mkdir(parents=True, exist_ok=True)
if path.exists():
    n = 1
    while path.with_name(f"{path.name}.~{n}~").exists():
        n += 1
    shutil.copy2(path, path.with_name(f"{path.name}.~{n}~"))
with tempfile.NamedTemporaryFile("w", dir=path.parent, delete=False) as out:
    out.write(json.dumps(merged, indent=2) + "\n")
os.replace(out.name, path)
print(f"  {path}")
PY

if ! grep -qi "Space Mono" <<<"$(fc-list 2>/dev/null)"; then
  echo "font: Space Mono is missing (./install.sh downloads it)"
fi
echo "done. Themes reload by themselves. For the settings, run Reload settings"
echo "from the palette (Ctrl+Shift+F5) or open a new Tern window."
