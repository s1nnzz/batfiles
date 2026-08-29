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

GNU `touch` semantics, including the flags, the silence, and the exit codes.
The work is done by `touch-impl.ps1` — cmd splits arguments on commas, so
`f{1,4}.txt` and `a,b.txt` never survive as far as a batch script.

```cmd
touch file.txt                 # Create, or update mtime and atime
touch -c existing.txt          # Only update; never create
touch -a f.txt                 # Access time only (-m for modification only)
touch -r ref.txt f.txt         # Copy ref.txt's times
touch -d "2015-06-07 08:09" f.txt
touch -t 202001020304.05 f.txt # [[CC]YY]MMDDhhmm[.ss]
touch -h link.txt              # The link itself, not its target
touch -- -weird.txt            # Everything after -- is a file name
touch *.log                    # Wildcards
```

Brace expansion is done here exactly as bash does it:

```cmd
touch f{1,4}.txt        # f1.txt and f4.txt          (a list, two files)
touch f{1..4}.txt       # f1 f2 f3 f4 .txt           (a range)
touch f{01..10..3}.txt  # f01 f04 f07 f10 .txt       (step, zero-padded)
touch {a..c}{1,2}.log   # a1 a2 b1 b2 c1 c2 .log     (nested, cross product)
```

> Older versions of this script read `{1,4}` as the range 1–4. Bash reads it as
> the two-item list `1, 4`; `{1..4}` is the range. The bash reading now wins.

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
