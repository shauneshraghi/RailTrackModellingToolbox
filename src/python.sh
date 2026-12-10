#!/bin/bash
# Run the toolbox's Python scripts with a Python 3 that has their dependencies.
# Tries, in order: $PYTHON, the repository .venv, python3.12, python3, python;
# uses the first one that imports PyQt5, pyperclip, numpy, scipy and matplotlib.
# See requirements.txt at the repository root for the tested versions.

here=$(dirname "$(realpath "$0")")

# Qt: prefer Wayland when a Wayland session exists (WSLg, most desktops). The pip
# PyQt5 xcb plugin needs X libraries that are often missing (xcb-icccm, xcb-keysyms,
# xkbcommon-x11), so xcb is only the fallback.
if [ -z "$QT_QPA_PLATFORM" ] && [ -n "$WAYLAND_DISPLAY" ]; then
  export QT_QPA_PLATFORM="wayland;xcb"
fi
for py in "$PYTHON" "$here/../.venv/bin/python" python3.12 python3 python; do
  [ -n "$py" ] || continue
  command -v "$py" >/dev/null 2>&1 || continue
  if "$py" -c "import sys; assert sys.version_info >= (3, 8); import PyQt5, pyperclip, numpy, scipy, matplotlib" >/dev/null 2>&1; then
    exec "$py" "$@"
  fi
done
echo "python.sh: no Python 3.8+ with PyQt5, pyperclip, numpy, scipy and matplotlib found." >&2
echo "Create one with:  python3.12 -m venv .venv && .venv/bin/pip install -r requirements.txt" >&2
exit 1
