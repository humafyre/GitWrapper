#!/usr/bin/env bash
# =============================================================================
#  GitWrapper - bash/register.sh
#
#  Adds a small block to ~/.bashrc - and to ~/.zshrc when zsh is installed -
#  that loads bash/git-aliases.sh, or removes it again. Safe to run more than
#  once; re-run it after moving the folder or installing zsh. Called by the
#  one-line installers (install.sh / install.ps1 in the repository root), but
#  can also be run on its own.
#
#  Usage:
#      bash register.sh                    install: bash, plus zsh if installed
#      bash register.sh zsh                install for the named shell(s) only
#      bash register.sh --uninstall        remove from bash and zsh
#      bash register.sh --uninstall zsh    remove from the named shell(s) only
#
#  Environment variables:
#      GITWRAPPER_BASHRC     bash startup file (default: ~/.bashrc)
#      GITWRAPPER_ZSHRC      zsh startup file  (default: ~/.zshrc, or
#                            $ZDOTDIR/.zshrc if you set ZDOTDIR)
#      GITWRAPPER_SKIP_BASH  1 = leave bash out when no shell is named
#      GITWRAPPER_SKIP_ZSH   1 = leave zsh out when no shell is named
# =============================================================================
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
aliases="$here/git-aliases.sh"
begin='# >>> GitWrapper >>>'
end='# <<< GitWrapper <<<'

have() { command -v "$1" >/dev/null 2>&1; }

usage() {
  echo "Usage: bash $0 [--uninstall] [bash] [zsh]" >&2
  exit 2
}

# Print the startup file of shell $1.
rc_file() {
  if [ "$1" = bash ]; then
    printf '%s\n' "${GITWRAPPER_BASHRC:-$HOME/.bashrc}"
    return
  fi
  if [ -n "${GITWRAPPER_ZSHRC:-}" ]; then
    printf '%s\n' "$GITWRAPPER_ZSHRC"
    return
  fi
  # zsh reads .zshrc from $ZDOTDIR if that is set (usually in ~/.zshenv, which
  # this bash script does not see), so ask zsh itself where it looks.
  local dir=''
  if have zsh; then
    dir="$(zsh -c 'printf %s "${ZDOTDIR:-$HOME}"' </dev/null 2>/dev/null)" || dir=''
    [ -d "$dir" ] || dir=''
  fi
  printf '%s/.zshrc\n' "${dir:-${ZDOTDIR:-$HOME}}"
}

# Delete the GitWrapper block (begin..end lines) from file $1.
# Returns 1 if the file has no such block.
remove_block() {
  local rc="$1" tmp
  [ -f "$rc" ] && grep -qxF "$begin" "$rc" || return 1
  tmp="$(mktemp)"
  awk -v b="$begin" -v e="$end" '
    $0 == b { skip = 1; next }
    skip && $0 == e { skip = 0; next }
    !skip
  ' "$rc" > "$tmp"
  cat "$tmp" > "$rc"   # overwrite in place: keeps permissions and symlinks
  rm -f "$tmp"
}

# Append the GitWrapper block to file $1 (replacing an existing one).
add_block() {
  local rc="$1"
  remove_block "$rc" || true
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
}

# Git Bash (and macOS Terminal with bash) start a *login* shell, which reads
# ~/.bash_profile instead of ~/.bashrc. Make sure ~/.bashrc gets loaded.
check_bash_profile() {
  [ "$1" = "$HOME/.bashrc" ] || return 0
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
    echo "missing in new bash terminals, add this line to ~/.bash_profile:"
    echo "    test -f ~/.bashrc && . ~/.bashrc"
  fi
}

# --- Arguments ---------------------------------------------------------------
mode=install
shells=''
for arg in "$@"; do
  case "$arg" in
    --uninstall|-u) mode=uninstall ;;
    --install)      mode=install ;;
    bash|zsh)       shells="$shells $arg" ;;
    *)              usage ;;
  esac
done

if [ -z "$shells" ]; then
  if [ "$mode" = uninstall ]; then
    shells='bash zsh'   # clean up both, whether zsh is still installed or not
  else
    [ "${GITWRAPPER_SKIP_BASH:-}" = 1 ] || shells='bash'
    if have zsh && [ "${GITWRAPPER_SKIP_ZSH:-}" != 1 ]; then shells="$shells zsh"; fi
  fi
fi

# --- Uninstall ---------------------------------------------------------------
if [ "$mode" = uninstall ]; then
  for sh in $shells; do
    rc="$(rc_file "$sh")"
    if remove_block "$rc"; then
      echo "GitWrapper removed from $rc"
    elif [ -f "$rc" ]; then
      echo "Nothing to remove in $rc"
    fi
  done
  echo "Open a new terminal to finish."
  exit 0
fi

# --- Install -----------------------------------------------------------------
if [ -z "$shells" ]; then
  echo "Nothing to set up (bash skipped, zsh skipped or not installed)."
  exit 0
fi

if [ ! -f "$aliases" ]; then
  echo "Cannot find $aliases" >&2
  exit 1
fi

reload=''
for sh in $shells; do
  rc="$(rc_file "$sh")"
  add_block "$rc"
  if [ "$sh" = bash ]; then check_bash_profile "$rc"; fi
  reload="$reload    source $rc    (in $sh)
"
done

echo
echo "Open a new terminal, or load the shorthands into this one with:"
printf '%s' "$reload"
