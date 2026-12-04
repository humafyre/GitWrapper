#!/usr/bin/env bash
# =============================================================================
#  GitWrapper uninstaller - Git Bash (Windows), Linux, macOS
#
#      curl -fsSL https://raw.githubusercontent.com/humafyre/GitWrapper/main/uninstall.sh | bash
#
#  Removes the ~/.bashrc and ~/.zshrc blocks, the cmd.exe AutoRun entry (Git
#  Bash on Windows) and the ~/.gitwrapper folder. Your personal shorthand
#  files (~/.gitwrapper_aliases.sh, ~/.gitwrapper_aliases.doskey) are kept.
#
#  If you installed to another folder, set GITWRAPPER_DIR first.
# =============================================================================

# Nothing runs until main() is called on the very last line.

setup_colors() {
  if [ -t 1 ]; then
    C_BLUE=$'\033[1;34m' C_GREEN=$'\033[32m' C_YELLOW=$'\033[33m' C_RESET=$'\033[0m'
  else
    C_BLUE='' C_GREEN='' C_YELLOW='' C_RESET=''
  fi
}
step() { printf '%s==>%s %s\n' "$C_BLUE" "$C_RESET" "$*"; }
warn() { printf '    %swarning:%s %s\n' "$C_YELLOW" "$C_RESET" "$*" >&2; }

is_windows()    { case "$(uname -s)" in MINGW*|MSYS*|CYGWIN*) return 0 ;; *) return 1 ;; esac; }
is_gitwrapper() { [ -f "$1/cmd/gitwrapper-init.cmd" ] && [ -f "$1/bash/git-aliases.sh" ]; }

main() {
  set -euo pipefail
  setup_colors

  local dir="${GITWRAPPER_DIR:-$HOME/.gitwrapper}"
  while [ "${dir%/}" != "$dir" ] && [ "$dir" != "/" ]; do dir="${dir%/}"; done

  echo
  if ! is_gitwrapper "$dir"; then
    echo "GitWrapper is not installed in $dir - nothing to do."
    echo "If you installed it somewhere else, run this again with GITWRAPPER_DIR=/that/folder."
    exit 0
  fi

  step "Removing GitWrapper from bash and zsh"
  bash "$dir/bash/register.sh" --uninstall | sed 's/^/    /'

  if is_windows; then
    step "Removing GitWrapper from Command Prompt (cmd.exe)"
    if ! powershell.exe -NoProfile -ExecutionPolicy Bypass \
           -File "$(cygpath -w "$dir/cmd/register.ps1")" -Uninstall | sed 's/^/    /'; then
      warn "Could not update the registry, so $dir was kept."
      warn "Double-click $(cygpath -w "$dir/cmd/uninstall.cmd"), then run this uninstaller again."
      exit 1
    fi
  fi

  step "Deleting $dir"
  cd "$HOME"
  rm -rf "$dir"

  echo
  printf '%sGitWrapper has been uninstalled.%s\n' "$C_GREEN" "$C_RESET"
  echo "  Open a new terminal (and new Command Prompt windows) to finish."
  for f in "$HOME/.gitwrapper_aliases.sh" "$HOME/.gitwrapper_aliases.doskey"; do
    if [ -f "$f" ]; then echo "  Your personal shorthands were kept: $f"; fi
  done
  echo
}

main "$@"
