#!/usr/bin/env bash
# =============================================================================
#  GitWrapper - bash/register.sh
#
#  Adds a small block to ~/.bashrc that loads bash/git-aliases.sh, or removes
#  it again. Safe to run more than once; re-run it after moving the folder.
#  Called by the one-line installers (install.sh / install.ps1 in the
#  repository root), but can also be run on its own.
#
#  Usage:
#      bash register.sh               install
#      bash register.sh --uninstall   remove
#
#  Set GITWRAPPER_BASHRC to use a different startup file than ~/.bashrc.
# =============================================================================
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
aliases="$here/git-aliases.sh"
rc="${GITWRAPPER_BASHRC:-$HOME/.bashrc}"
begin='# >>> GitWrapper >>>'
end='# <<< GitWrapper <<<'

# Delete the GitWrapper block (begin..end lines) from the startup file.
remove_block() {
  [ -f "$rc" ] || return 0
  grep -qxF "$begin" "$rc" || return 0
  local tmp
  tmp="$(mktemp)"
  awk -v b="$begin" -v e="$end" '
    $0 == b { skip = 1; next }
    skip && $0 == e { skip = 0; next }
    !skip
  ' "$rc" > "$tmp"
  cat "$tmp" > "$rc"   # overwrite in place: keeps permissions and symlinks
  rm -f "$tmp"
}

case "${1:-}" in
  --uninstall|-u)
    remove_block
    echo "GitWrapper removed from $rc"
    echo "Open a new terminal (or run: exec bash) to finish."
    exit 0
    ;;
  ''|--install)
    ;;
  *)
    echo "Usage: bash $0 [--uninstall]" >&2
    exit 2
    ;;
esac

if [ ! -f "$aliases" ]; then
  echo "Cannot find $aliases" >&2
  exit 1
fi

remove_block
touch "$rc"
# Make sure the file ends with a newline before appending to it.
if [ -s "$rc" ] && [ -n "$(tail -c 1 "$rc")" ]; then
  echo >> "$rc"
fi
{
  echo "$begin"
  printf '[ -f %q ] && . %q\n' "$aliases" "$aliases"
  echo "$end"
} >> "$rc"
echo "GitWrapper added to $rc"

# Git Bash (and macOS Terminal) start a *login* shell, which reads
# ~/.bash_profile instead of ~/.bashrc. Make sure ~/.bashrc gets loaded.
if [ "$rc" = "$HOME/.bashrc" ]; then
  if [ ! -e "$HOME/.bash_profile" ] && [ ! -e "$HOME/.bash_login" ] && [ ! -e "$HOME/.profile" ]; then
    cat > "$HOME/.bash_profile" <<'EOF'
# Created by GitWrapper: login shells (Git Bash, macOS Terminal) read this
# file, so load ~/.profile and ~/.bashrc from here.
test -f ~/.profile && . ~/.profile
test -f ~/.bashrc && . ~/.bashrc
EOF
    echo "Created ~/.bash_profile so that ~/.bashrc is loaded by login shells."
  elif [ -f "$HOME/.bash_profile" ] && ! grep -q 'bashrc' "$HOME/.bash_profile"; then
    echo
    echo "Note: ~/.bash_profile does not load ~/.bashrc. If the shorthands are"
    echo "missing in new terminals, add this line to ~/.bash_profile:"
    echo "    test -f ~/.bashrc && . ~/.bashrc"
  fi
fi

echo
echo "Open a new terminal, or run:  source $rc"
