# GitWrapper

Short **git shorthands** (`gs`, `gco`, `gp`, ...) for **Windows Command Prompt (cmd.exe)**
and **Git Bash / Bash**, plus a **Git Bash style prompt for cmd** that shows the current branch.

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

## Table of contents

- [Features](#features)
- [How it works in short](#how-it-works-in-short)
- [What's in this repository](#whats-in-this-repository)
- [Requirements](#requirements)
- [1. Get GitWrapper](#1-get-gitwrapper)
- [2. Set up Windows Command Prompt (cmd.exe)](#2-set-up-windows-command-prompt-cmdexe)
- [3. Set up Git Bash (and Bash on Linux or macOS)](#3-set-up-git-bash-and-bash-on-linux-or-macos)
- [Shorthand reference](#shorthand-reference)
- [The cmd prompt in detail](#the-cmd-prompt-in-detail)
- [Adding your own shorthands](#adding-your-own-shorthands)
- [Updating](#updating)
- [Uninstalling](#uninstalling)
- [Troubleshooting](#troubleshooting)
- [How it works under the hood](#how-it-works-under-the-hood)

---

## Features

- **47 shorthands** with the **same names in cmd and bash**, so your muscle memory works in both.
- **Git Bash style prompt for cmd**: green `user@HOST`, purple `CMD`, yellow path, cyan `(branch)`.
  It also shows what Git Bash shows during special states: `|MERGING`, `|REBASE 2/5`,
  `|CHERRY-PICKING`, `|REVERTING`, `|BISECTING`, and `((v1.0))` / `((a1b2c3d...))` on a detached HEAD.
- **Tab completion** for the shorthands in bash (`gco fe<Tab>` completes to `gco feature/login`).
- **Installers and uninstallers.** Run them as often as you like. The cmd installer keeps any
  AutoRun command another tool (Anaconda, Clink, ...) already put in the registry.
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
├── cmd/
│   ├── aliases.doskey        the cmd shorthands (doskey macros)
│   ├── gitwrapper-init.cmd   runs every time cmd.exe starts (via AutoRun)
│   ├── git-prompt.cmd        builds the Git Bash style prompt with the branch
│   ├── install.cmd           double-click to install for cmd
│   ├── uninstall.cmd         double-click to uninstall for cmd
│   └── install.ps1           the registry work behind install.cmd / uninstall.cmd
├── bash/
│   ├── git-aliases.sh        the bash shorthands + tab completion
│   └── install.sh            adds / removes one block in ~/.bashrc
├── .gitattributes            keeps CRLF for Windows scripts and LF for bash scripts
└── README.md
```

## Requirements

- **Windows 10 or 11** (the coloured prompt needs Windows 10 or newer).
- **Git for Windows**: <https://git-scm.com/download/win>.
  During setup choose **"Git from the command line and also from 3rd-party software"** so that
  `git` works in cmd. Check it: open cmd and run `git --version`.
- For the bash part: **Git Bash** (comes with Git for Windows), or bash on Linux / macOS.

---

## 1. Get GitWrapper

The installers link to the folder GitWrapper lives in (so `git pull` updates it later). **Put it in its
permanent place first.** These instructions use `C:\Users\<you>\GitWrapper`, i.e. `%USERPROFILE%\GitWrapper`.

**Option A: clone with git (recommended)**

Open **Command Prompt** (press <kbd>Win</kbd>, type `cmd`, press <kbd>Enter</kbd>) and run:

```bat
cd /d %USERPROFILE%
git clone https://github.com/humafyre/GitWrapper.git
```

**Option B: download a ZIP**

1. On the GitHub page click **Code → Download ZIP**.
2. Extract it into `C:\Users\<you>\`.
3. Rename the extracted folder from `GitWrapper-main` to `GitWrapper`.
   You should now have `C:\Users\<you>\GitWrapper\cmd\install.cmd`.

---

## 2. Set up Windows Command Prompt (cmd.exe)

### 2.1 Try it first, without installing (optional)

In any cmd window run:

```bat
%USERPROFILE%\GitWrapper\cmd\gitwrapper-init.cmd
```

The prompt changes and all shorthands work, **in this window only**. Close the window and everything is gone.

### 2.2 Install with the installer (recommended)

1. Open File Explorer and go to `C:\Users\<you>\GitWrapper\cmd`.
2. **Double-click `install.cmd`.**
   (Or run it from cmd: `%USERPROFILE%\GitWrapper\cmd\install.cmd`.)
3. If Windows shows a security warning for a downloaded file, click **More info → Run anyway** (or **Run**).
4. You should see something like:

   ```text
   GitWrapper registered in cmd.exe AutoRun.

   Registry key : HKEY_CURRENT_USER\Software\Microsoft\Command Processor
   AutoRun      : (if exist "C:\Users\you\GitWrapper\cmd\gitwrapper-init.cmd" call "C:\Users\you\GitWrapper\cmd\gitwrapper-init.cmd")

   Done. Open a NEW Command Prompt window to start using GitWrapper.
   ```

5. Press any key to close the window, then **open a new Command Prompt**. Done!

The installer only writes that one registry value for your user account. If AutoRun already had a
command (e.g. from Anaconda or Clink), it is kept and still runs after GitWrapper.

### 2.3 Install manually with Registry Editor (regedit)

Use this if you prefer to do it by hand, or if PowerShell scripts are blocked on your PC.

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
   Windows user name, or the whole path with wherever you put GitWrapper. Run `echo %USERPROFILE%`
   in cmd if you are unsure.

   ```text
   (if exist "C:\Users\you\GitWrapper\cmd\gitwrapper-init.cmd" call "C:\Users\you\GitWrapper\cmd\gitwrapper-init.cmd")
   ```

   If `AutoRun` **already had a value**, put GitWrapper first, then ` & `, then the old value:

   ```text
   (if exist "C:\Users\you\GitWrapper\cmd\gitwrapper-init.cmd" call "C:\Users\you\GitWrapper\cmd\gitwrapper-init.cmd") & <the old value>
   ```

5. Click **OK**, close Registry Editor and **open a new Command Prompt**.

> **Why this exact text?** `if exist` prevents errors if you ever move or delete the folder.
> The parentheses make sure a following `& ...` command still runs (otherwise the `if` would swallow it).

### 2.4 Install manually with one command (`reg add`)

> **Warning:** this **overwrites** an existing AutoRun value. Check first:
>
> ```bat
> reg query "HKCU\Software\Microsoft\Command Processor" /v AutoRun
> ```
>
> If it prints `ERROR: The system was unable to find the specified registry key or value.`, it is safe
> to continue. If it prints a value, use the installer (2.2) or regedit (2.3) instead.

Run this in **cmd** (not PowerShell). `%USERPROFILE%` is replaced with your real path automatically:

```bat
reg add "HKCU\Software\Microsoft\Command Processor" /v AutoRun /t REG_SZ /f /d "(if exist \"%USERPROFILE%\GitWrapper\cmd\gitwrapper-init.cmd\" call \"%USERPROFILE%\GitWrapper\cmd\gitwrapper-init.cmd\")"
```

Then open a new Command Prompt.

### 2.5 Check that it works

Open a **new** Command Prompt and run:

| Step | Command | Expected result |
| ---- | ------- | --------------- |
| 1 | `reg query "HKCU\Software\Microsoft\Command Processor" /v AutoRun` | shows the `(if exist ... gitwrapper-init.cmd")` value |
| 2 | `doskey /macros` | lists `gs=git status ...`, `gco=git checkout ...`, ... |
| 3 | `cd /d C:\path\to\any\repo` (e.g. `%USERPROFILE%\GitWrapper` if you cloned it) | prompt now ends with the branch, e.g. `(main)` |
| 4 | `gs` | prints `git status` output |
| 5 | `gsw -c test`, then `gsw -`, then `gbd test` | prompt shows `(test)`, then the original branch again |

It works in the classic console, **Windows Terminal** and the **VS Code** terminal
(*Command Prompt* profile). It does **not** apply to PowerShell, see [Troubleshooting](#troubleshooting).

---

## 3. Set up Git Bash (and Bash on Linux or macOS)

Git Bash already shows the current branch in its prompt, so only the shorthands are added here.

### 3.1 Install with the installer (recommended)

1. Open **Git Bash**.
2. Run:

   ```bash
   bash ~/GitWrapper/bash/install.sh
   source ~/.bashrc
   ```

3. You should see `GitWrapper added to /c/Users/you/.bashrc`.

The installer appends this block to `~/.bashrc` (re-running it replaces the block, it never duplicates it):

```bash
# >>> GitWrapper >>>
[ -f /c/Users/you/GitWrapper/bash/git-aliases.sh ] && . /c/Users/you/GitWrapper/bash/git-aliases.sh
# <<< GitWrapper <<<
```

Git Bash starts a *login* shell, which reads `~/.bash_profile` instead of `~/.bashrc`. If you have
neither `~/.bash_profile`, `~/.bash_login` nor `~/.profile`, the installer creates a `~/.bash_profile` that
loads `~/.bashrc`. That also prevents Git Bash's *"WARNING: Found ~/.bashrc but no ~/.bash_profile"* message.

### 3.2 Install manually

Add one line to the end of `~/.bashrc`:

```bash
echo 'source ~/GitWrapper/bash/git-aliases.sh' >> ~/.bashrc
source ~/.bashrc
```

(If you edit `~/.bashrc` in an editor instead, make sure it saves with **LF** line endings, not CRLF.)

### 3.3 Check that it works

```bash
type gs          # gs is aliased to `git status'
gco <Tab><Tab>   # lists your branches
```

---

## Shorthand reference

Everything you type after a shorthand is passed on to git:
`gcm "Fix login bug"` runs `git commit -m "Fix login bug"`.

**General**

| Shorthand | Runs  |
| --------- | ----- |
| `g`       | `git` |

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

Edit the `set "PROMPT=..."` line near the end of `cmd\git-prompt.cmd`. Useful codes:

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

### cmd

1. Open `cmd\aliases.doskey` in Notepad.
2. Add a line at the end, for example:

   ```text
   gundo=git reset --soft HEAD~1 $* & call "%GITWRAPPER_HOME%\cmd\git-prompt.cmd"
   ```

3. Save, then open a new Command Prompt. To reload in the current window instead, run
   `doskey /macrofile="%GITWRAPPER_HOME%\cmd\aliases.doskey"`.

Rules for the doskey file:

- Format is `name=command`, with **no spaces around `=`**.
- `$*` means "everything typed after the name"; `$1` ... `$9` are single arguments.
- Keep `& call "%GITWRAPPER_HOME%\cmd\git-prompt.cmd"` on git commands so the prompt stays correct.
- **No blank lines.** Comment lines start with `;=`.
- Names are **case-insensitive** (`gbD` and `gbd` are the same macro).
- Write `$$` for a literal `$`, and avoid `%` (cmd would treat it as a variable).
- Non-git shortcuts work too, e.g. `ll=dir $*`.

### Bash

1. Open `bash/git-aliases.sh` and add a line in the "Add your own shorthands" section:

   ```bash
   alias gundo='git reset --soft HEAD~1'
   ```

2. Run `source ~/.bashrc` (or open a new terminal).

> If you use both shells, add new shorthands to both files so they stay the same.

---

## Updating

```bat
cd /d %USERPROFILE%\GitWrapper
git pull
```

Open new windows to pick up the changes. **If you moved the GitWrapper folder,** run `cmd\install.cmd`
and `bash bash/install.sh` again from the new location. They replace the old path.

---

## Uninstalling

### cmd

- **Easiest:** double-click `cmd\uninstall.cmd`. Other AutoRun commands are kept.
- **Manually with regedit:** open `HKEY_CURRENT_USER\Software\Microsoft\Command Processor`, double-click
  `AutoRun` and remove the `(if exist "...gitwrapper-init.cmd" call "...gitwrapper-init.cmd")` part
  (and the ` & ` after it). If nothing else is left, delete the `AutoRun` value.
- **With one command** (deletes the whole AutoRun value, including other tools' entries):

  ```bat
  reg delete "HKCU\Software\Microsoft\Command Processor" /v AutoRun /f
  ```

New Command Prompt windows now start without GitWrapper.

### Bash

```bash
bash ~/GitWrapper/bash/install.sh --uninstall
```

Then open a new terminal. (If the installer created `~/.bash_profile`, it is left in place. It is harmless.)

Finally, delete the `GitWrapper` folder if you no longer need it.

---

## Troubleshooting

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

**`install.cmd` fails with "running scripts is disabled" or a policy error.**
PowerShell scripts are blocked on your PC (often by company policy). Use
[2.3 Install manually with Registry Editor](#23-install-manually-with-registry-editor-regedit).

**I also use Anaconda / Clink / another tool that uses AutoRun.**
The installer keeps the existing command and runs GitWrapper first. Check the combined value with
`reg query "HKCU\Software\Microsoft\Command Processor" /v AutoRun`. Clink can draw its own prompt
on top of ours; set `GITWRAPPER_NO_PROMPT=1` if you prefer Clink's prompt.

**Git Bash says `$'\r': command not found` or `syntax error near unexpected token`.**
The `.sh` file got Windows (CRLF) line endings, e.g. after editing it in an editor that converted them.
Fix it in Git Bash with `dos2unix ~/GitWrapper/bash/*.sh`.

**cmd prints "The system cannot find the batch label specified".**
The `.cmd` files lost their Windows (CRLF) line endings, e.g. because they were copied one by one from
a Linux machine. Clone the repository or download the ZIP again; `.gitattributes` gives them the right endings.

**On Linux, `gs` now runs `git status` instead of Ghostscript (or `gm` instead of GraphicsMagick).**
Aliases only exist in interactive shells, so scripts are not affected. To run the real program, type
`\gs` or `command gs`, or delete that alias line from `bash/git-aliases.sh`.

**Does this slow cmd down?**
Barely. Opening a window and each prompt refresh run one or two quick git commands (tens of milliseconds).
The hidden `cmd /c` processes started by build tools and editors skip GitWrapper entirely.

---

## How it works under the hood

1. **AutoRun.** cmd.exe runs the command in
   `HKCU\Software\Microsoft\Command Processor\AutoRun` every time it starts. GitWrapper puts
   `(if exist "...\gitwrapper-init.cmd" call "...\gitwrapper-init.cmd")` there.
2. **Skipping non-interactive shells.** AutoRun also fires for every hidden `cmd /c ...` that programs
   start (build tools, editors, `FOR /F` loops). `gitwrapper-init.cmd` looks at `%CMDCMDLINE%` and exits
   right away when it contains `/c`, so those keep working as before and stay fast.
3. **Shorthands.** `gitwrapper-init.cmd` sets `GITWRAPPER_HOME` and loads `aliases.doskey` with
   `doskey /macrofile=...`. Each macro looks like
   `gs=git status $* & call "%GITWRAPPER_HOME%\cmd\git-prompt.cmd"`, so after git runs the prompt is rebuilt.
4. **Prompt.** `git-prompt.cmd` asks git for the branch (`git symbolic-ref --short -q HEAD`). On a detached
   HEAD it falls back to `git describe --tags --exact-match HEAD`, then `git rev-parse --short HEAD`.
   It checks the `.git` folder for `MERGE_HEAD`, `rebase-merge`, `CHERRY_PICK_HEAD`, ... just like Git
   Bash's `__git_ps1`. Then it writes everything into the `PROMPT` variable with ANSI colours. It keeps
   git's exit code, so `echo %ERRORLEVEL%` after a shorthand still shows git's result.
5. **Bash.** `bash/git-aliases.sh` defines plain `alias`es and registers git's own completion functions
   for them with `__git_complete`. Nothing else in your shell is changed.
