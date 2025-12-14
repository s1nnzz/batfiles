# batfiles

A collection of Windows batch file utilities for personal use.

> **Note:** These scripts were made with the assistance of AI for personal tooling.

## Installation

Add the `scripts` folder to your system PATH to use these commands from anywhere.

## Commands

### `touch`

Create files or update timestamps. Supports wildcards and brace expansion.

```cmd
touch file.txt
touch file{1,4}.txt        # Creates file1.txt, file2.txt, file3.txt, file4.txt
touch file{a,b,c}.txt      # Creates filea.txt, fileb.txt, filec.txt
touch -c existing.txt      # Only update timestamp, don't create
```

### `rdq`

Delete files or folders with confirmation prompt. Supports wildcards.

```cmd
rdq file.txt
rdq *.tmp
rdq folder1 folder2 *.log
```

### `mkcd`

Create a directory and change into it.

```cmd
mkcd newfolder
```

### `e`

Open the current directory in Windows Explorer.

```cmd
e
```

### `nt`

Open a new tab in Windows Terminal at the current (or specified) directory.

```cmd
nt              # New tab in current directory
nt C:\Projects  # New tab in specified directory
```

### `split`

Split the current Windows Terminal pane.

```cmd
split
```

### `xt`

Exit the current terminal.

```cmd
xt
```
