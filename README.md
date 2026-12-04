# GitWrapper

Short **git shorthands** (`gs`, `gco`, `gp`, ...) for **Windows Command Prompt (cmd.exe)**
and **Git Bash / Bash / zsh**, plus a **Git Bash style prompt for cmd** that shows the current branch.

```text
you@MY-PC CMD C:\code\my-app (main)
$ gcb feature/login
Switched to a new branch 'feature/login'

you@MY-PC CMD C:\code\my-app (feature/login)
$ gs
On branch feature/login
nothing to commit, working tree clean
```

---

## Quick install

### Windows: Command Prompt + Git Bash

1. Open **PowerShell**: press <kbd>Win</kbd>, type `powershell`, press <kbd>Enter</kbd>.
   A normal window is fine; **no administrator rights needed**.
2. Paste this line and press <kbd>Enter</kbd>:

   ```powershell
   irm https://raw.githubusercontent.com/humafyre/GitWrapper/main/install.ps1 | iex
   ```

3. Open a **new** Command Prompt (or Git Bash) window, go into a git repository and type `gs`.
   Type **`ghelp`** to see all shorthands.

You should see something like:

```text
==> Installing GitWrapper
==> Downloading GitWrapper to C:\Users\you\.gitwrapper
    Downloaded
==> Setting up Command Prompt (cmd.exe)
GitWrapper registered in cmd.exe AutoRun.
...
==> Setting up Git Bash (C:\Program Files\Git\bin\bash.exe)
GitWrapper added to /c/Users/you/.bashrc
...
GitWrapper is installed!
  Folder : C:\Users\you\.gitwrapper
  Next   : open a NEW Command Prompt or Git Bash window and try: gs
```

### Git Bash, Linux and macOS (bash and zsh)

```bash
curl -fsSL https://raw.githubusercontent.com/humafyre/GitWrapper/main/install.sh | bash
```

Run it from bash or zsh, it does not matter: it sets up **bash**, and **zsh** too if zsh is installed
(it is the default shell on macOS). Then open a new terminal and type **`ghelp`** to see all shorthands.
No `curl`? Use `wget -qO- https://raw.githubusercontent.com/humafyre/GitWrapper/main/install.sh | bash`.

> **Tip:** when you run this inside **Git Bash on Windows**, it sets up **Command Prompt too**,
> so either one-liner gives you both shells.

### What the installer changes

| What                 | Where                                                                                             |
| -------------------- | ------------------------------------------------------------------------------------------------- |
| GitWrapper's files   | `~/.gitwrapper` (on Windows `C:\Users\you\.gitwrapper`): a `git clone`, or a `.zip` / `.tar.gz` download if git is missing |
| Command Prompt       | registry value `HKEY_CURRENT_USER\Software\Microsoft\Command Processor\AutoRun` (your user only). An existing AutoRun command (Anaconda, Clink, ...) is kept |
| Git Bash / Bash      | a 3-line block in `~/.bashrc`. Also a `~/.bash_profile`, but only if you have no login profile yet |
| zsh (if installed)   | the same 3-line block in `~/.zshrc` (or `$ZDOTDIR/.zshrc` if you set `ZDOTDIR`)                    |

That is all. No administrator rights, nothing outside your user profile.
The installer can be run again at any time; it **updates** GitWrapper instead of installing it twice.

### Update and uninstall

|               | Windows (PowerShell)                                                                   | Git Bash / Linux / macOS                                                                     |
| ------------- | -------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------- |
| **Update**    | run the install command again                                                          | run the install command again                                                                |
| **Uninstall** | `irm https://raw.githubusercontent.com/humafyre/GitWrapper/main/uninstall.ps1 \| iex` | `curl -fsSL https://raw.githubusercontent.com/humafyre/GitWrapper/main/uninstall.sh \| bash` |

Uninstalling removes the registry entry, the `~/.bashrc` and `~/.zshrc` blocks and the `.gitwrapper` folder.
Your personal shorthand files (see [Adding your own shorthands](#adding-your-own-shorthands)) are kept.

### Installer options

Set these environment variables before running an installer:

| Variable               | Default          | Meaning                                                      |
| ---------------------- | ---------------- | ------------------------------------------------------------ |
| `GITWRAPPER_DIR`       | `~/.gitwrapper`  | Install folder. Use the same value for the uninstaller.       |
| `GITWRAPPER_SKIP_CMD`  | (not set)        | `1` = do not set up Command Prompt                           |
| `GITWRAPPER_SKIP_BASH` | (not set)        | `1` = do not set up Git Bash / Bash                          |
| `GITWRAPPER_SKIP_ZSH`  | (not set)        | `1` = do not set up zsh                                      |
| `GITWRAPPER_REF`       | `main`           | Branch or tag to install                                     |
| `GITWRAPPER_REPO`      | this repository  | Install from a fork, e.g. `https://github.com/you/GitWrapper.git` |

```powershell
# PowerShell: only Command Prompt, not Git Bash
$env:GITWRAPPER_SKIP_BASH = '1'; irm https://raw.githubusercontent.com/humafyre/GitWrapper/main/install.ps1 | iex
```

```bash
# Bash: install to another folder
curl -fsSL https://raw.githubusercontent.com/humafyre/GitWrapper/main/install.sh | GITWRAPPER_DIR=~/tools/gitwrapper bash
```

(In PowerShell the variable stays set for that window. `Remove-Item Env:GITWRAPPER_SKIP_BASH` clears it.)

### Prefer to read the script before running it?

Piping a script from the internet into a shell runs it straight away. To look at it first:

```powershell
# PowerShell
irm https://raw.githubusercontent.com/humafyre/GitWrapper/main/install.ps1 -OutFile gitwrapper-install.ps1
notepad gitwrapper-install.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .\gitwrapper-install.ps1
```

```bash
# Bash
curl -fsSLo gitwrapper-install.sh https://raw.githubusercontent.com/humafyre/GitWrapper/main/install.sh
less gitwrapper-install.sh
bash gitwrapper-install.sh
```

---

## Table of contents

- [Quick install](#quick-install)
- [Features](#features)
- [How it works in short](#how-it-works-in-short)
- [What's in this repository](#whats-in-this-repository)
- [Requirements](#requirements)
- [Manual installation](#manual-installation)
- [Shorthand reference](#shorthand-reference)
- [The cmd prompt in detail](#the-cmd-prompt-in-detail)
- [Adding your own shorthands](#adding-your-own-shorthands)
- [Updating](#updating)
- [Uninstalling](#uninstalling)
- [Troubleshooting](#troubleshooting)
- [How it works under the hood](#how-it-works-under-the-hood)

---

## Features

- **47 shorthands** with the **same names in cmd, bash and zsh**, so your muscle memory works everywhere.
- **`ghelp`** lists them all in the terminal; `ghelp push` shows only the ones about pushing.
- **Git Bash style prompt for cmd**: green `user@HOST`, purple `CMD`, yellow path, cyan `(branch)`.
  It also shows what Git Bash shows during special states: `|MERGING`, `|REBASE 2/5`,
  `|CHERRY-PICKING`, `|REVERTING`, `|BISECTING`, and `((v1.0))` / `((a1b2c3d...))` on a detached HEAD.
- **Tab completion** for the shorthands in bash and zsh (`gco fe<Tab>` completes to `gco feature/login`).
- **One-line install** with `irm | iex` or `curl | bash`. Running it again updates GitWrapper.
- **Your own shorthands** go in a personal file that updates never touch.
- **Plays nice with others.** Existing AutoRun commands (Anaconda, Clink, ...) and the rest of your
  `~/.bashrc` / `~/.zshrc` are left alone.
- **Per user, no admin rights needed.**

## How it works in short

Bash has `~/.bashrc` for aliases. cmd.exe has no such file, but two built-in Windows features do the same job:

| What you need       | Bash                         | cmd.exe                                                                                   |
| ------------------- | ---------------------------- | ----------------------------------------------------------------------------------------- |
| Aliases             | `alias gs='git status'`      | **doskey macros**: `gs=git status $*`                                                     |
| Run on startup      | `~/.bashrc`                  | **AutoRun registry value**: `HKEY_CURRENT_USER\Software\Microsoft\Command Processor\AutoRun` |
| Branch in prompt    | `PS1` with `$(__git_ps1)`    | `PROMPT` is static, so GitWrapper rewrites it after every `cd` and git command            |

## What's in this repository

```text
GitWrapper/
├── install.ps1               one-line installer for Windows      (irm ... | iex)
├── uninstall.ps1             one-line uninstaller for Windows    (irm ... | iex)
├── install.sh                one-line installer for bash         (curl ... | bash)
├── uninstall.sh              one-line uninstaller for bash       (curl ... | bash)
├── cmd/
│   ├── aliases.doskey        the cmd shorthands (doskey macros)
│   ├── gitwrapper-init.cmd   runs every time cmd.exe starts (via AutoRun)
│   ├── git-prompt.cmd        builds the Git Bash style prompt with the branch
│   ├── ghelp.cmd             the "ghelp" command: lists all shorthands
│   ├── register.ps1          adds / removes the AutoRun registry entry
│   ├── install.cmd           double-click: run register.ps1
│   └── uninstall.cmd         double-click: run register.ps1 -Uninstall
├── bash/
│   ├── git-aliases.sh        the bash / zsh shorthands + tab completion
│   └── register.sh           adds / removes the block in ~/.bashrc and ~/.zshrc
├── .gitattributes            keeps CRLF for Windows scripts and LF for shell scripts
└── README.md
```

## Requirements

- **Windows 10 or 11** (the coloured prompt needs Windows 10 or newer).
- **Git for Windows**: <https://git-scm.com/download/win>.
  During setup choose **"Git from the command line and also from 3rd-party software"** so that
  `git` works in cmd. Check it: open cmd and run `git --version`.
- For the bash / zsh part: **Git Bash** (comes with Git for Windows), or bash or zsh on Linux / macOS.

---

## Manual installation

The [one-line installers](#quick-install) do all of this for you. Use the manual steps if you
prefer to see and control every change, or if PowerShell is locked down on your PC.

### 1. Get the files

Open **Command Prompt** and clone GitWrapper to its permanent place (the examples below use
`%USERPROFILE%\.gitwrapper`, i.e. `C:\Users\you\.gitwrapper`):

```bat
git clone https://github.com/humafyre/GitWrapper.git "%USERPROFILE%\.gitwrapper"
```

### 2. Command Prompt (cmd.exe)

#### Try it first, without installing (optional)

```bat
"%USERPROFILE%\.gitwrapper\cmd\gitwrapper-init.cmd"
```

The prompt changes and all shorthands work, **in this window only**. Close the window and everything is gone.

#### Option A: double-click installer

1. Open File Explorer and go to `C:\Users\you\.gitwrapper\cmd`.
2. **Double-click `install.cmd`.** If Windows shows a security warning, click **More info → Run anyway**.
3. You should see `GitWrapper registered in cmd.exe AutoRun.`. Press any key and **open a new Command Prompt**.

#### Option B: Manual install with Registry Editor

1. Press <kbd>Win</kbd> + <kbd>R</kbd>, type `regedit`, press <kbd>Enter</kbd> and click **Yes**.
2. Click into the address bar at the top, paste the following and press <kbd>Enter</kbd>:

   ```text
   HKEY_CURRENT_USER\Software\Microsoft\Command Processor
   ```

   If the `Command Processor` key does not exist, go to `HKEY_CURRENT_USER\Software\Microsoft`,
   right-click **Microsoft → New → Key** and name it `Command Processor`.
3. Look in the right-hand pane for a value called **`AutoRun`**:
   - **Not there:** right-click an empty spot → **New → String Value** → name it `AutoRun` (exact spelling).
   - **Already there:** do not delete it. Another tool (e.g. Anaconda) uses it; you will add GitWrapper in front of it.
4. Double-click **`AutoRun`** and set **Value data** to the line below. Replace `you` with your
   Windows user name (run `echo %USERPROFILE%` in cmd if you are unsure):

   ```text
   (if exist "C:\Users\you\.gitwrapper\cmd\gitwrapper-init.cmd" call "C:\Users\you\.gitwrapper\cmd\gitwrapper-init.cmd")
   ```

   If `AutoRun` **already had a value**, put GitWrapper first, then ` & `, then the old value:

   ```text
   (if exist "C:\Users\you\.gitwrapper\cmd\gitwrapper-init.cmd" call "C:\Users\you\.gitwrapper\cmd\gitwrapper-init.cmd") & <the old value>
   ```

5. Click **OK**, close Registry Editor and **open a new Command Prompt**.

> **Why this exact text?** `if exist` prevents errors if you ever move or delete the folder.
> The parentheses make sure a following `& ...` command still runs (otherwise the `if` would swallow it).

#### Option C: one `reg add` command

> **Warning:** this **overwrites** an existing AutoRun value. Check first:
>
> ```bat
> reg query "HKCU\Software\Microsoft\Command Processor" /v AutoRun
> ```
>
> If it prints `ERROR: The system was unable to find the specified registry key or value.`, it is safe
> to continue. If it prints a value, use option A or B instead.

Run this in **cmd** (not PowerShell). `%USERPROFILE%` is replaced with your real path automatically:

```bat
reg add "HKCU\Software\Microsoft\Command Processor" /v AutoRun /t REG_SZ /f /d "(if exist \"%USERPROFILE%\.gitwrapper\cmd\gitwrapper-init.cmd\" call \"%USERPROFILE%\.gitwrapper\cmd\gitwrapper-init.cmd\")"
```

Then open a new Command Prompt.

### 3. Git Bash / Bash / zsh

Open a terminal (Git Bash on Windows) and run **either** the register script, which sets up bash and,
if zsh is installed, zsh too:

```bash
bash ~/.gitwrapper/bash/register.sh
```

**or** add the line yourself to `~/.bashrc` and/or `~/.zshrc`:

```bash
echo 'source ~/.gitwrapper/bash/git-aliases.sh' >> ~/.bashrc
echo 'source ~/.gitwrapper/bash/git-aliases.sh' >> ~/.zshrc
```

Then open a new terminal. (If you edit these files in an editor instead, make sure it saves with **LF**
line endings, not CRLF.)

Installed zsh later? Run `bash ~/.gitwrapper/bash/register.sh zsh` (or the installer) again.

### 4. Check that it works

Open a **new** Command Prompt and run:

| Step | Command | Expected result |
| ---- | ------- | --------------- |
| 1 | `reg query "HKCU\Software\Microsoft\Command Processor" /v AutoRun` | shows the `(if exist ... gitwrapper-init.cmd")` value |
| 2 | `doskey /macros` | lists `gs=git status ...`, `gco=git checkout ...`, ... |
| 3 | `cd /d C:\path\to\any\repo` | prompt now ends with the branch, e.g. `(main)` |
| 4 | `gs` | prints `git status` output |
| 5 | `gsw -c test`, then `gsw -`, then `gbd test` | prompt shows `(test)`, then the original branch again |
| 6 | `ghelp` | lists all shorthands, grouped |

In Git Bash / bash: `type gs` prints ``gs is aliased to `git status'``, `gco <Tab><Tab>` lists your branches,
and `ghelp` lists all shorthands. In zsh `type gs` prints `gs is an alias for git status` and
`gco <Tab>` lists your branches.

The cmd part works in the classic console, **Windows Terminal** and the **VS Code** terminal
(*Command Prompt* profile). It does **not** apply to PowerShell, see [Troubleshooting](#troubleshooting).

---

## Shorthand reference

**In the terminal, type `ghelp` to see this list** (in cmd, bash and zsh). Add a word to show only matching
shorthands, e.g. `ghelp push`, `ghelp stash` or `ghelp rebase`. Your own shorthands are listed at the end.

```text
$ ghelp push

GitWrapper shorthands matching "push"

Remote / sync
  gp      git push
  gpu     git push -u origin HEAD
  gpf     git push --force-with-lease

Stash
  gsta    git stash push
```

Everything you type after a shorthand is passed on to git:
`gcm "Fix login bug"` runs `git commit -m "Fix login bug"`.

**General**

| Shorthand      | Runs                                                       |
| -------------- | ---------------------------------------------------------- |
| `g`            | `git`                                                      |
| `ghelp`        | lists all shorthands (this table) in the terminal          |
| `ghelp TEXT`   | lists only shorthands matching `TEXT`, e.g. `ghelp push`   |

**Status, staging and committing**

| Shorthand | Runs                            |
| --------- | ------------------------------- |
| `gs`      | `git status`                    |
| `gss`     | `git status -sb` (short)        |
| `ga`      | `git add`                       |
| `gaa`     | `git add --all`                 |
| `gap`     | `git add --patch`               |
| `gc`      | `git commit`                    |
| `gcm`     | `git commit -m`                 |
| `gca`     | `git commit --amend`            |
| `gcan`    | `git commit --amend --no-edit`  |

**Branches**

| Shorthand | Runs                |
| --------- | ------------------- |
| `gb`      | `git branch`        |
| `gba`     | `git branch -a`     |
| `gbd`     | `git branch -d`     |
| `gco`     | `git checkout`      |
| `gcb`     | `git checkout -b`   |
| `gsw`     | `git switch`        |
| `gswc`    | `git switch -c`     |

**Remote and sync**

| Shorthand | Runs                            |
| --------- | ------------------------------- |
| `gcl`     | `git clone`                     |
| `gr`      | `git remote -v`                 |
| `gf`      | `git fetch`                     |
| `gfa`     | `git fetch --all --prune`       |
| `gl`      | `git pull`                      |
| `glr`     | `git pull --rebase`             |
| `gp`      | `git push`                      |
| `gpu`     | `git push -u origin HEAD` (push a new branch and track it) |
| `gpf`     | `git push --force-with-lease` (safer force push) |

**Inspecting**

| Shorthand | Runs                                          |
| --------- | --------------------------------------------- |
| `gd`      | `git diff`                                    |
| `gds`     | `git diff --staged`                           |
| `glog`    | `git log --oneline --decorate --graph`        |
| `gloga`   | `git log --oneline --decorate --graph --all`  |
| `gsh`     | `git show`                                    |
| `gbl`     | `git blame`                                   |

**Merge, rebase and cherry-pick**

| Shorthand | Runs                    |
| --------- | ----------------------- |
| `gm`      | `git merge`             |
| `gma`     | `git merge --abort`     |
| `grb`     | `git rebase`            |
| `grbi`    | `git rebase -i`         |
| `grbc`    | `git rebase --continue` |
| `grba`    | `git rebase --abort`    |
| `gcp`     | `git cherry-pick`       |

**Undo**

| Shorthand | Runs                                   |
| --------- | -------------------------------------- |
| `grs`     | `git restore`                          |
| `grss`    | `git restore --staged`                 |
| `grh`     | `git reset`                            |
| `grhh`    | `git reset --hard` (**discards changes**) |

**Stash and tags**

| Shorthand | Runs             |
| --------- | ---------------- |
| `gsta`    | `git stash push` |
| `gstp`    | `git stash pop`  |
| `gstl`    | `git stash list` |
| `gt`      | `git tag`        |

In cmd, `cd`, `chdir`, `pushd`, `popd` and `git` are also wrapped so the prompt's branch stays up to date.
They behave exactly like before.

---

## The cmd prompt in detail

### What it shows

| Situation                     | Prompt (first line)                              |
| ----------------------------- | ------------------------------------------------ |
| Outside a repository          | `you@MY-PC CMD C:\Users\you`                     |
| On a branch                   | `you@MY-PC CMD C:\code\app (main)`               |
| Merge in progress             | `you@MY-PC CMD C:\code\app (main\|MERGING)`      |
| Rebase, step 2 of 5           | `you@MY-PC CMD C:\code\app (feature\|REBASE 2/5)` |
| Cherry-pick / revert / bisect | `(main\|CHERRY-PICKING)`, `(main\|REVERTING)`, `(main\|BISECTING)` |
| Detached HEAD on a tag        | `you@MY-PC CMD C:\code\app ((v1.2.0))`           |
| Detached HEAD on a commit     | `you@MY-PC CMD C:\code\app ((a1b2c3d...))`       |

The second line is `$ `, just like Git Bash.

### When it updates

cmd.exe cannot run a command each time it draws the prompt, so GitWrapper rewrites the prompt:

- when a Command Prompt window opens,
- after `cd`, `chdir`, `pushd` and `popd`,
- after `git ...` and after every shorthand.

It does **not** update when:

- you switch drives by typing just `D:`. Use `cd /d D:\path` instead.
- the branch is changed outside this window (in your IDE or another terminal).

In both cases, **type `cd` (with nothing after it) to refresh.**

### Options

| Environment variable     | Effect |
| ------------------------ | ------ |
| `GITWRAPPER_NO_COLOR=1`  | Prompt without colours (for consoles that show `←[32m` garbage). |
| `GITWRAPPER_NO_PROMPT=1` | Keep your own prompt and use only the shorthands. Handy with Clink, Oh My Posh or Starship. |

Set one permanently (takes effect in new windows):

```bat
setx GITWRAPPER_NO_COLOR 1
```

Remove it again:

```bat
reg delete HKCU\Environment /v GITWRAPPER_NO_COLOR /f
```

### Change the look

Edit the `set "PROMPT=..."` line near the end of `cmd\git-prompt.cmd`. (Edits inside `.gitwrapper` can
block or be lost on the next update, so keep a copy, or use `GITWRAPPER_NO_PROMPT=1` and set your own `PROMPT`.)
Useful codes:

| Code       | Meaning              | Code       | Meaning              |
| ---------- | -------------------- | ---------- | -------------------- |
| `$P`       | current folder       | `$G`       | `>`                  |
| `$_`       | new line             | `$$`       | `$`                  |
| `$E[32m`   | green                | `$E[33m`   | yellow               |
| `$E[36m`   | cyan                 | `$E[35m`   | magenta              |
| `$E[31m`   | red                  | `$E[34m`   | blue                 |
| `$E[1;32m` | bold green           | `$E[0m`    | reset colour         |
| `%_gw_git%`| ` (branch)` part     |            |                      |

Example: classic one-line cmd prompt with the branch, `C:\code\app (main)>`:

```bat
set "PROMPT=$P$E[36m%_gw_git%$E[0m$G"
```

---

## Adding your own shorthands

Put your own shorthands in a **personal file in your home folder**, not in `.gitwrapper`. Updates
replace the `.gitwrapper` folder but never touch these files, and uninstalling keeps them.
A personal shorthand with the same name as a built-in one replaces it.
`ghelp` lists them under **"Your own shorthands"**.

### cmd: `%USERPROFILE%\.gitwrapper_aliases.doskey`

1. Create / open the file:

   ```bat
   notepad "%USERPROFILE%\.gitwrapper_aliases.doskey"
   ```

2. Add your shorthands, for example:

   ```text
   ;= My own shorthands
   gundo=git reset --soft HEAD~1 $* & call "%GITWRAPPER_HOME%\cmd\git-prompt.cmd"
   ll=dir $*
   ```

3. Save, then open a new Command Prompt.

Rules for doskey files:

- Format is `name=command`, with **no spaces around `=`**.
- `$*` means "everything typed after the name"; `$1` ... `$9` are single arguments.
- Add `& call "%GITWRAPPER_HOME%\cmd\git-prompt.cmd"` to git commands so the prompt stays correct.
- **No blank lines.** Comment lines start with `;=`. Starting the file with a comment line (as above) also
  protects your first shorthand if your editor adds an invisible "BOM" marker at the start of the file.
- Names are **case-insensitive** (`gbD` and `gbd` are the same macro).
- Write `$$` for a literal `$`, and avoid `%` (cmd would treat it as a variable).

### Bash and zsh: `~/.gitwrapper_aliases.sh`

In Git Bash, bash or zsh (so the file gets Unix line endings):

```bash
echo "alias gundo='git reset --soft HEAD~1'" >> ~/.gitwrapper_aliases.sh
```

Then open a new terminal. bash and zsh share this file, so write it in syntax both understand
(plain `alias name='command'` lines are fine).

> If you use cmd as well, add new shorthands to both files so they stay the same.

---

## Updating

Run the install command again:

```powershell
irm https://raw.githubusercontent.com/humafyre/GitWrapper/main/install.ps1 | iex
```

```bash
curl -fsSL https://raw.githubusercontent.com/humafyre/GitWrapper/main/install.sh | bash
```

It runs `git pull` in `.gitwrapper` (or downloads a fresh copy if git is not installed). If you installed
manually, `git -C "%USERPROFILE%\.gitwrapper" pull` does the same. Open new windows to pick up the changes.

---

## Uninstalling

**One-liners** (remove the registry entry, the `~/.bashrc` / `~/.zshrc` blocks and the `.gitwrapper` folder):

```powershell
irm https://raw.githubusercontent.com/humafyre/GitWrapper/main/uninstall.ps1 | iex
```

```bash
curl -fsSL https://raw.githubusercontent.com/humafyre/GitWrapper/main/uninstall.sh | bash
```

**Manually:**

1. **cmd:** double-click `cmd\uninstall.cmd`, **or** in regedit open
   `HKEY_CURRENT_USER\Software\Microsoft\Command Processor`, double-click `AutoRun` and remove the
   `(if exist "...gitwrapper-init.cmd" call "...gitwrapper-init.cmd")` part (and the ` & ` after it).
   If nothing else is left, delete the `AutoRun` value.
2. **Bash / zsh:** `bash ~/.gitwrapper/bash/register.sh --uninstall`
   (or delete the `# >>> GitWrapper >>>` ... `# <<< GitWrapper <<<` block from `~/.bashrc` and `~/.zshrc`).
3. Delete the `.gitwrapper` folder.

Your personal files `.gitwrapper_aliases.doskey` / `.gitwrapper_aliases.sh` are not deleted; remove them
yourself if you no longer need them. Close open Command Prompt / Git Bash / terminal windows to finish.

---

## Troubleshooting

### Installing

**`irm : The request was aborted: Could not create SSL/TLS secure channel.`**
Older Windows PowerShell versions do not enable TLS 1.2 by default. Run this first, in the same window:
`[Net.ServicePointManager]::SecurityProtocol = 'Tls12'`

**"... already exists and is not a GitWrapper folder."**
The installer never deletes a folder it did not create. Move that folder away, or pick another install
folder with `GITWRAPPER_DIR` (see [Installer options](#installer-options)).

**"Could not update (local changes in ...?)."**
Files inside `.gitwrapper` were edited, so `git pull` refused to overwrite them. Move your changes to the
[personal files](#adding-your-own-shorthands), then put them aside with
`git -C "%USERPROFILE%\.gitwrapper" stash` and run the installer again.

**"Could not set up cmd.exe" / scripts are blocked / company-managed PC.**
Your PC restricts PowerShell. Use [Option B: Manual install with Registry Editor](#option-b-manual-install-with-registry-editor).

**"Git Bash not found - skipping it".**
Git Bash is not in a standard location. Set it up from Git Bash with
`bash ~/.gitwrapper/bash/register.sh`, or run the `curl ... | bash` one-liner inside Git Bash.

### Using

**The prompt shows `←[32m`-style garbage instead of colours.**
Your console does not understand colour codes (Windows 7/8, or the legacy console is switched on).
Either right-click the cmd title bar → **Properties** → untick **Use legacy console**, or run
`setx GITWRAPPER_NO_COLOR 1` and open a new window.

**`'git' is not recognized as an internal or external command`.**
Git is not on cmd's `PATH`. Re-run the Git for Windows installer and choose
*"Git from the command line and also from 3rd-party software"*.

**Shorthands do not work in `.bat` / `.cmd` files, PowerShell, the Run dialog, or after `&`.**
That is how doskey works: macros only expand when you **type them at the start of a line in an
interactive cmd window**. In scripts, write the full `git ...` command.

**The branch in the prompt is out of date.**
Type `cd` and press <kbd>Enter</kbd>. See [When it updates](#when-it-updates).

**I also use Anaconda / Clink / another tool that uses AutoRun.**
GitWrapper keeps the existing command and runs first. Check the combined value with
`reg query "HKCU\Software\Microsoft\Command Processor" /v AutoRun`. Clink can draw its own prompt
on top of ours; set `GITWRAPPER_NO_PROMPT=1` if you prefer Clink's prompt.

**Git Bash says `$'\r': command not found` or `syntax error near unexpected token`.**
A `.sh` file got Windows (CRLF) line endings, e.g. after editing it in an editor that converted them.
Fix it in Git Bash with `dos2unix ~/.gitwrapper/bash/*.sh ~/.gitwrapper_aliases.sh`.

**cmd prints "The system cannot find the batch label specified".**
The `.cmd` files lost their Windows (CRLF) line endings, e.g. because they were copied one by one from
a Linux machine. Run the installer again; `.gitattributes` gives them the right endings.

**On Linux, `gs` now runs `git status` instead of Ghostscript (or `gm` instead of GraphicsMagick).**
Aliases only exist in interactive shells, so scripts are not affected. To run the real program, type
`\gs` or `command gs`, or override it in `~/.gitwrapper_aliases.sh` with `unalias gs`.

**zsh with Oh My Zsh: `gcm` (or another shorthand) does something different than before.**
Oh My Zsh's `git` plugin uses some of the same names, e.g. its `gcm` checks out the main branch. GitWrapper is
loaded at the end of `~/.zshrc`, so its shorthands win. To keep the plugin's version of one, define it again
in `~/.gitwrapper_aliases.sh`, e.g. `alias gcm='git checkout $(git_main_branch)'`.
If you move the GitWrapper block in `~/.zshrc`, keep it **below** the `source $ZSH/oh-my-zsh.sh` line.

**zsh: Tab does not complete branches after `gco`.**
zsh completes a shorthand like the git command it stands for, using zsh's completion system. GitWrapper turns
that system on (`compinit`) if nothing in `~/.zshrc` has done it yet. If you set `setopt complete_aliases`,
zsh treats each alias as its own command instead and this no longer works; remove that option.

**Does this slow cmd down?**
Barely. Opening a window and each prompt refresh run one or two quick git commands (tens of milliseconds).
The hidden `cmd /c` processes started by build tools and editors skip GitWrapper entirely.

---

## How it works under the hood

1. **Installers.** `install.ps1` / `install.sh` download GitWrapper into `.gitwrapper` (a `git clone`, or the
   GitHub `.zip` / `.tar.gz` when git is missing) and then run the two register scripts below. They are
   written for piping:
   - The PowerShell one runs inside its own script block, so nothing leaks into your session. It never
     calls `exit`, which would close your window. It runs `register.ps1` as a script block, which works
     even where `.ps1` files are blocked.
   - The bash one does nothing until its last line, so a download that is cut off half-way cannot run half
     a script.
   - Both refuse to replace a folder that is not GitWrapper's.
2. **AutoRun.** cmd.exe runs the command in `HKCU\Software\Microsoft\Command Processor\AutoRun` every time
   it starts. `cmd\register.ps1` puts
   `(if exist "...\gitwrapper-init.cmd" call "...\gitwrapper-init.cmd")` in front of whatever is already there.
3. **Skipping non-interactive shells.** AutoRun also fires for every hidden `cmd /c ...` that programs
   start (build tools, editors, `FOR /F` loops). `gitwrapper-init.cmd` looks at `%CMDCMDLINE%` and exits
   right away when it contains `/c`, so those keep working as before and stay fast.
4. **Shorthands.** `gitwrapper-init.cmd` sets `GITWRAPPER_HOME`, loads `aliases.doskey` and then your
   personal `.gitwrapper_aliases.doskey` with `doskey /macrofile=...`. Each macro looks like
   `gs=git status $* & call "%GITWRAPPER_HOME%\cmd\git-prompt.cmd"`, so after git runs the prompt is rebuilt.
   The `ghelp` macro runs `ghelp.cmd`, which reads `aliases.doskey` (and your personal file) and prints
   every shorthand under its `;= --- Section ---` header. The bash `ghelp` does the same with `git-aliases.sh`.
5. **Prompt.** `git-prompt.cmd` asks git for the branch (`git symbolic-ref --short -q HEAD`). On a detached
   HEAD it falls back to `git describe --tags --exact-match HEAD`, then `git rev-parse --short HEAD`.
   It checks the `.git` folder for `MERGE_HEAD`, `rebase-merge`, `CHERRY_PICK_HEAD`, ... just like Git
   Bash's `__git_ps1`. Then it writes everything into the `PROMPT` variable with ANSI colours. It keeps
   git's exit code, so `echo %ERRORLEVEL%` after a shorthand still shows git's result.
6. **Bash and zsh.** `bash/register.sh` adds one block to `~/.bashrc`, and to `~/.zshrc` when zsh is
   installed, that loads `bash/git-aliases.sh`. That file defines plain `alias`es, which both shells
   understand. For tab completion, bash gets git's own completion functions registered for each alias with
   `__git_complete`; zsh already completes an alias like the command behind it, so GitWrapper only makes sure
   zsh's completion system (`compinit`) is switched on. Finally it loads your personal `~/.gitwrapper_aliases.sh`.
