# shellcheck shell=bash
# =============================================================================
#  GitWrapper - git shorthands for Bash / Git Bash and zsh
#
#  Sourced from ~/.bashrc and ~/.zshrc (the lines are added by
#  bash/register.sh). Defines short aliases for common git commands - the same
#  names as the Windows cmd.exe version - and hooks git's tab-completion up to
#  them.
#
#  The prompt is left untouched: Git Bash already shows the current branch,
#  and zsh users usually have a prompt theme of their own.
#
#  Type "ghelp" to list all shorthands ("ghelp push" lists only matching ones).
# =============================================================================

# Interactive shells only.
case $- in *i*) ;; *) return 0 ;; esac

# Full path of this file; ghelp reads the shorthands from it.
if [ -n "${ZSH_VERSION:-}" ]; then
  _GITWRAPPER_ALIASES="${(%):-%x}"
else
  _GITWRAPPER_ALIASES="${BASH_SOURCE[0]:-$0}"
fi
case "$_GITWRAPPER_ALIASES" in /*) ;; *) _GITWRAPPER_ALIASES="$PWD/$_GITWRAPPER_ALIASES" ;; esac

# --- General -----------------------------------------------------------------
alias g='git'

# --- Status / staging / committing -------------------------------------------
alias gs='git status'
alias gss='git status -sb'
alias ga='git add'
alias gaa='git add --all'
alias gap='git add --patch'
alias gc='git commit'
alias gcm='git commit -m'
alias gca='git commit --amend'
alias gcan='git commit --amend --no-edit'

# --- Branches ----------------------------------------------------------------
alias gb='git branch'
alias gba='git branch -a'
alias gbd='git branch -d'
alias gco='git checkout'
alias gcb='git checkout -b'
alias gsw='git switch'
alias gswc='git switch -c'

# --- Remote / sync -----------------------------------------------------------
alias gcl='git clone'
alias gr='git remote -v'
alias gf='git fetch'
alias gfa='git fetch --all --prune'
alias gl='git pull'
alias glr='git pull --rebase'
alias gp='git push'
alias gpu='git push -u origin HEAD'
alias gpf='git push --force-with-lease'

# --- Inspecting --------------------------------------------------------------
alias gd='git diff'
alias gds='git diff --staged'
alias glog='git log --oneline --decorate --graph'
alias gloga='git log --oneline --decorate --graph --all'
alias gsh='git show'
alias gbl='git blame'

# --- Merge / rebase / cherry-pick --------------------------------------------
alias gm='git merge'
alias gma='git merge --abort'
alias grb='git rebase'
alias grbi='git rebase -i'
alias grbc='git rebase --continue'
alias grba='git rebase --abort'
alias gcp='git cherry-pick'

# --- Undo --------------------------------------------------------------------
alias grs='git restore'
alias grss='git restore --staged'
alias grh='git reset'
alias grhh='git reset --hard'

# --- Stash -------------------------------------------------------------------
alias gsta='git stash push'
alias gstp='git stash pop'
alias gstl='git stash list'

# --- Tags --------------------------------------------------------------------
alias gt='git tag'

# --- Your own shorthands -----------------------------------------------------
# Put them in ~/.gitwrapper_aliases.sh (loaded at the end of this file). It
# survives updates and can override any shorthand defined here.

# =============================================================================
#  Tab completion for the shorthands (e.g. "gco fe<TAB>" -> "gco feature")
# =============================================================================
# zsh: an alias is completed like the command it stands for, so nothing has
# to be registered - but zsh's completion system must be switched on. Oh My
# Zsh, Prezto and most zshrc templates do that; a bare ~/.zshrc does not, so
# switch it on here in that case (-i: skip insecure completion dirs quietly).
if [ -n "${ZSH_VERSION:-}" ] && ! typeset -f compdef >/dev/null 2>&1; then
  autoload -Uz compinit && compinit -i
fi

# Bash: Git Bash loads git's completion script before ~/.bashrc. On Linux /
# macOS it is usually loaded lazily, so load it now if it is not there yet.
if [ -n "${BASH_VERSION:-}" ] && ! declare -F __git_complete >/dev/null 2>&1; then
  for _gw_file in \
    /usr/share/bash-completion/completions/git \
    /etc/bash_completion.d/git \
    /opt/homebrew/etc/bash_completion.d/git-completion.bash \
    /usr/local/etc/bash_completion.d/git-completion.bash \
    /mingw64/share/git/completion/git-completion.bash \
    /clangarm64/share/git/completion/git-completion.bash
  do
    if [ -f "$_gw_file" ]; then
      # shellcheck disable=SC1090
      . "$_gw_file"
      break
    fi
  done
  unset _gw_file
fi

if [ -n "${BASH_VERSION:-}" ] && declare -F __git_complete >/dev/null 2>&1; then
  # Register completion only if this git version has the function.
  _gw_complete() { declare -F "$2" >/dev/null 2>&1 && __git_complete "$1" "$2"; }

  _gw_complete g     __git_main
  _gw_complete gs    _git_status
  _gw_complete gss   _git_status
  _gw_complete ga    _git_add
  _gw_complete gaa   _git_add
  _gw_complete gap   _git_add
  _gw_complete gc    _git_commit
  _gw_complete gcm   _git_commit
  _gw_complete gca   _git_commit
  _gw_complete gcan  _git_commit
  _gw_complete gb    _git_branch
  _gw_complete gba   _git_branch
  _gw_complete gbd   _git_branch
  _gw_complete gco   _git_checkout
  _gw_complete gcb   _git_checkout
  _gw_complete gsw   _git_switch
  _gw_complete gswc  _git_switch
  _gw_complete gcl   _git_clone
  _gw_complete gf    _git_fetch
  _gw_complete gfa   _git_fetch
  _gw_complete gl    _git_pull
  _gw_complete glr   _git_pull
  _gw_complete gp    _git_push
  _gw_complete gpu   _git_push
  _gw_complete gpf   _git_push
  _gw_complete gd    _git_diff
  _gw_complete gds   _git_diff
  _gw_complete glog  _git_log
  _gw_complete gloga _git_log
  _gw_complete gsh   _git_show
  _gw_complete gm    _git_merge
  _gw_complete grb   _git_rebase
  _gw_complete grbi  _git_rebase
  _gw_complete gcp   _git_cherry_pick
  _gw_complete grs   _git_restore
  _gw_complete grss  _git_restore
  _gw_complete grh   _git_reset
  _gw_complete gt    _git_tag

  unset -f _gw_complete
fi

# =============================================================================
#  ghelp - list all shorthands, grouped by the "# --- Section ---" headers above
#      ghelp           show everything (plus ~/.gitwrapper_aliases.sh)
#      ghelp push      only shorthands whose name or command contains "push"
# =============================================================================
ghelp() {
  local c_head='' c_name='' c_off=''
  if [ -t 1 ] && [ -z "${GITWRAPPER_NO_COLOR:-}" ]; then
    c_head=$'\033[1;36m' c_name=$'\033[32m' c_off=$'\033[0m'
  fi
  local -a files
  files=("$_GITWRAPPER_ALIASES")
  if [ -f "$HOME/.gitwrapper_aliases.sh" ]; then files+=("$HOME/.gitwrapper_aliases.sh"); fi

  echo
  if [ -n "${1:-}" ]; then
    printf '%sGitWrapper shorthands matching "%s"%s\n' "$c_head" "$1" "$c_off"
  else
    printf '%sGitWrapper shorthands%s   - type "ghelp TEXT" to show only matching ones\n' "$c_head" "$c_off"
  fi
  awk -v filter="${1:-}" -v q="'" -v h="$c_head" -v n="$c_name" -v o="$c_off" \
      -v own="Your own shorthands - ~/.gitwrapper_aliases.sh" '
    FNR == 1 { header = (NR == 1) ? "" : own }
    /^# --- / {
      header = $0; sub(/^# --- /, "", header); sub(/ -+$/, "", header); next
    }
    /^[ \t]*alias [^=]+=/ {
      line = $0; sub(/^[ \t]*alias /, "", line)
      name = line; sub(/=.*/, "", name)
      cmd  = line; sub(/^[^=]*=/, "", cmd)
      if (substr(cmd, 1, 1) == q) gsub("^" q "|" q "$", "", cmd)
      else if (substr(cmd, 1, 1) == "\"") gsub(/^"|"$/, "", cmd)
      if (filter != "" && index(tolower(name " " cmd), tolower(filter)) == 0) next
      if (header != "") { printf "\n%s%s%s\n", h, header, o; header = "" }
      printf "  %s%-7s%s %s\n", n, name, o, cmd
      found = 1
    }
    END { if (!found) printf "\nNo shorthand matches \"%s\".\n", filter; print "" }
  ' "${files[@]}"
}

# --- Personal shorthands (optional) ------------------------------------------
if [ -f "$HOME/.gitwrapper_aliases.sh" ]; then
  # shellcheck disable=SC1091
  . "$HOME/.gitwrapper_aliases.sh"
fi
