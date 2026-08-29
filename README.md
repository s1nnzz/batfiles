# batfiles

A collection of Windows batch file utilities for personal use.

> **Note:** These scripts were made with the assistance of AI for personal tooling.

## Installation

Add the `scripts` folder to your system PATH to use these commands from anywhere.

## Testing

`test.bat` smoke-tests the scripts that contain real logic (argument parsing, branching):

```cmd
test
```

---

## Files and terminal

### `touch`

Create files or update timestamps. Supports wildcards and brace expansion.

```cmd
touch file.txt
touch file{1,4}.txt        # Creates file1.txt, file2.txt, file3.txt, file4.txt
touch file{a,b,c}.txt      # Creates filea.txt, fileb.txt, filec.txt
touch -c existing.txt      # Only update timestamp, don't create
```

### `x`

Delete files or folders with a confirmation prompt. Supports wildcards.

```cmd
x file.txt
x *.tmp
x -f folder1 folder2       # -f skips the prompt
```

### `mkcd`

Create a directory and change into it.

```cmd
mkcd newfolder
```

### `aliases`

Create, list and remove one-line alias scripts in this folder.

```cmd
aliases create ll dir /w
aliases show
aliases remove ll
```

### `e`, `nt`, `split`, `xt`

```cmd
e               # Open the current directory in Explorer
nt [dir]        # New Windows Terminal tab (current or given directory)
split           # Split the current Windows Terminal pane
xt              # Exit the terminal
```

---

## Linux parity

| Command | Does | Notes |
| --- | --- | --- |
| `cat FILE...` | `type` | |
| `less FILE` | `more` | |
| `head [-n N \| -N] FILE` | First N lines | Default 10 |
| `tail [-f] [-n N \| -N] FILE` | Last N lines | `-f` follows |
| `wc [-l\|-w\|-c] FILE` | Line / word / char count | No flag prints all three |
| `grep [-i -r -v -w -E -l] PAT [FILE...]` | Wraps `findstr` | No file given reads stdin; `-E` = regex |
| `ff FRAGMENT` | Recursive `*fragment*` search | |
| `which NAME` | `where` | |
| `ll` / `la` | `dir` / `dir /a` | |
| `pwd` | Print working directory | |
| `cp [-r] SRC DST` | `copy`, or `xcopy` for folders | |
| `mv SRC DST` | `move /y` | |
| `rm [-f] TARGET...` | Same as `x` | `-f` skips the prompt |
| `ln -s TARGET LINK` | `mklink` | Needs Developer Mode or `sudo` |
| `du [PATH]` | Total size in MB | |
| `df` | Free space per drive | |
| `ps [args]` | `tasklist` | |
| `kill PID\|NAME...` | `taskkill /f` | Numeric args are treated as PIDs |
| `env` | `set` | |
| `open TARGET` | `start` | |
| `clear` | `cls` | |
| `sudo [command]` | Re-launch elevated in this directory | No command opens an elevated prompt |

---

## Git

All of these forward any extra arguments to git.

| Command | Runs |
| --- | --- |
| `gs` | `git status -sb` |
| `ga` / `gaa` | `git add` / `git add -A` |
| `gc` / `gcm` / `gca` | `git commit` / `git commit -m` / `git commit --amend` |
| `psh` / `pll` / `gf` | `git push` / `git pull` / `git fetch --all --prune` |
| `gcl` | `git clone` |
| `gco` / `gsw` / `gbr` | `git checkout` / `git switch` / `git branch` |
| `gd` / `gds` | `git diff` / `git diff --staged` |
| `gl` / `glg` | `git log` / `git log --oneline --graph --decorate -n 20` |
| `gmg` / `grb` / `gcp` | `git merge` / `git rebase` / `git cherry-pick` |
| `gsh` / `grs` / `grt` | `git stash` / `git restore` / `git reset` |
| `gtag` / `grv` / `gbl` | `git tag` / `git remote` / `git blame` |
| `gundo` | `git reset --soft HEAD~1`, then show status |
| `groot` | `cd` to the repository root |

---

## GitHub CLI

Requires [`gh`](https://cli.github.com/). Extra arguments are forwarded.

| Command | Runs |
| --- | --- |
| `prc` / `prl` / `prv` | `gh pr create` / `list` / `view` |
| `prd` / `prm` / `prco` / `prs` | `gh pr diff` / `merge` / `checkout` / `status` |
| `isl` / `isc` / `isv` | `gh issue list` / `create` / `view` |
| `ghv` / `ghcl` / `ghf` | `gh repo view --web` / `clone` / `fork` |
| `ghrl` / `ghrw` | `gh run list` / `gh run watch` |
| `ghrel` / `ghapi` | `gh release` / `gh api` |
