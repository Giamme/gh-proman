#!/bin/sh
# Starts the gh-proman hook with the first working Python 3, so the hook runs where `python3` doesn't exist:
# python.org's installer on Windows provides only `python` and `py`. Called as `sh run-hook.sh` (no exec bit
# needed). The hook payload stays on stdin for the script; it prints nothing and exits 0 when no Python works.
case "$0" in
  */*) here="${0%/*}" ;;
  *) here=. ;;
esac
script="$here/../skills/gh-proman/scripts/hook.py"

# First pass: interpreters on PATH, skipping the Microsoft Store alias in WindowsApps, which may be a stub that
# only opens the Store.
for py in python3 python py; do
  found=$(command -v "$py" 2>/dev/null) || continue
  case "$found" in
    *[Ww]indows[Aa]pps*) continue ;;
  esac
  exec "$py" "$script"
done

# Second pass: a WindowsApps alias is a real Python when the Store version is installed; try it before using it.
for py in python3 python py; do
  command -v "$py" >/dev/null 2>&1 || continue
  if "$py" -c "import sys; sys.exit(sys.version_info[0] != 3)" </dev/null >/dev/null 2>&1; then
    exec "$py" "$script"
  fi
done
exit 0
