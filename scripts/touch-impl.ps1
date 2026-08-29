# touch-impl.ps1 - GNU touch semantics for cmd.exe. Invoked by touch.bat.
#
# The logic lives here because cmd splits arguments on commas (so "a,b.txt" and
# "f{1,4}.txt" never arrive intact) and has no brace expansion of its own.

$script:Failed = 0

function Fail([string]$msg) {
    [Console]::Error.WriteLine("touch: $msg")
    $script:Failed = 1
}

# --- bash-compatible brace expansion -----------------------------------------

function Split-Alternatives([string]$s) {
    $parts = New-Object System.Collections.Generic.List[string]
    $depth = 0
    $start = 0
    for ($i = 0; $i -lt $s.Length; $i++) {
        $c = $s[$i]
        if ($c -eq '{') { $depth++ }
        elseif ($c -eq '}') { $depth-- }
        elseif ($c -eq ',' -and $depth -eq 0) {
            $parts.Add($s.Substring($start, $i - $start))
            $start = $i + 1
        }
    }
    $parts.Add($s.Substring($start))
    return $parts.ToArray()
}

function Expand-Range([string]$body) {
    if ($body -match '^(-?\d+)\.\.(-?\d+)(?:\.\.(-?\d+))?$') {
        $from = [int]$Matches[1]
        $to = [int]$Matches[2]
        $step = 1
        if ($Matches[3]) { $step = [Math]::Abs([int]$Matches[3]) }
        if ($step -eq 0) { $step = 1 }
        # bash zero-pads the whole range when an endpoint is written zero-padded
        $width = 0
        foreach ($t in @($Matches[1], $Matches[2])) {
            if ($t -match '^-?0\d') { $width = [Math]::Max($width, $t.Length) }
        }
        $out = @()
        if ($from -le $to) {
            for ($i = $from; $i -le $to; $i += $step) { $out += $i.ToString().PadLeft($width, '0') }
        } else {
            for ($i = $from; $i -ge $to; $i -= $step) { $out += $i.ToString().PadLeft($width, '0') }
        }
        return $out
    }
    if ($body -match '^([a-zA-Z])\.\.([a-zA-Z])(?:\.\.(-?\d+))?$') {
        $from = [int][char]$Matches[1]
        $to = [int][char]$Matches[2]
        $step = 1
        if ($Matches[3]) { $step = [Math]::Abs([int]$Matches[3]) }
        if ($step -eq 0) { $step = 1 }
        $out = @()
        if ($from -le $to) { for ($i = $from; $i -le $to; $i += $step) { $out += [char]$i } }
        else { for ($i = $from; $i -ge $to; $i -= $step) { $out += [char]$i } }
        return $out
    }
    return $null
}

function Expand-Braces([string]$s) {
    $open = $s.IndexOf('{')
    if ($open -lt 0) { return @($s) }

    $depth = 0
    $close = -1
    for ($i = $open; $i -lt $s.Length; $i++) {
        if ($s[$i] -eq '{') { $depth++ }
        elseif ($s[$i] -eq '}') {
            $depth--
            if ($depth -eq 0) { $close = $i; break }
        }
    }
    if ($close -lt 0) { return @($s) }   # unmatched brace is literal, as in bash

    $pre = $s.Substring(0, $open)
    $body = $s.Substring($open + 1, $close - $open - 1)
    $post = $s.Substring($close + 1)

    $alts = Split-Alternatives $body
    if ($alts.Count -eq 1) {
        $alts = Expand-Range $body
        if ($null -eq $alts) {
            # no comma and no range: braces are literal
            return @(Expand-Braces $post | ForEach-Object { "$pre{$body}$_" })
        }
    }

    $tails = Expand-Braces $post
    $out = @()
    foreach ($alt in $alts) {
        foreach ($a in (Expand-Braces $alt)) {
            foreach ($t in $tails) { $out += "$pre$a$t" }
        }
    }
    return $out
}

# --- -t [[CC]YY]MMDDhhmm[.ss] ------------------------------------------------

function Parse-Stamp([string]$s) {
    $sec = 0
    if ($s -match '^(\d+)\.(\d{2})$') { $sec = [int]$Matches[2]; $s = $Matches[1] }
    if ($s -notmatch '^\d+$') { return $null }
    if ($s.Length -eq 8) { $year = (Get-Date).Year; $rest = $s }
    elseif ($s.Length -eq 10) {
        $yy = [int]$s.Substring(0, 2)
        $year = $(if ($yy -le 68) { 2000 + $yy } else { 1900 + $yy })
        $rest = $s.Substring(2)
    }
    elseif ($s.Length -eq 12) { $year = [int]$s.Substring(0, 4); $rest = $s.Substring(4) }
    else { return $null }
    try {
        return [datetime]::new($year, [int]$rest.Substring(0, 2), [int]$rest.Substring(2, 2),
            [int]$rest.Substring(4, 2), [int]$rest.Substring(6, 2), $sec)
    } catch { return $null }
}

function Show-Usage {
    @'
Usage: touch [OPTION]... FILE...
Update the access and modification times of each FILE to the current time.
A FILE that does not exist is created empty, unless -c is given.

  -a                     change only the access time
  -m                     change only the modification time
  -c, --no-create        do not create any files
  -d, --date=STRING      use the given date instead of the current time
  -t STAMP               use [[CC]YY]MMDDhhmm[.ss] instead of the current time
  -r, --reference=FILE   use this file's times instead of the current time
  -h, --no-dereference   affect a symbolic link instead of its target
      --time=WORD        access/atime/use is -a, modify/mtime is -m
  -f                     accepted and ignored (BSD compatibility)
      --help             display this help and exit
  --                     end of options; everything after is a file name

Brace expansion is performed here, exactly as bash does it, because cmd has none:
  touch f{1,4}.txt       creates f1.txt and f4.txt
  touch f{1..4}.txt      creates f1.txt f2.txt f3.txt f4.txt
  touch f{01..10..2}.txt creates f01.txt f03.txt f05.txt f07.txt f09.txt
  touch {a..c}{1,2}.log  creates a1 a2 b1 b2 c1 c2 .log
Wildcards are expanded too: touch *.txt
'@ | Write-Host
}

# --- argument parsing --------------------------------------------------------

$files = @()
$noCreate = $false
$doAccess = $false
$doModify = $false
$noDeref = $false
$stamp = $null
$refFile = $null
$endOfOpts = $false

for ($i = 0; $i -lt $args.Count; $i++) {
    $a = [string]$args[$i]
    if ($endOfOpts -or $a -eq '' -or $a[0] -ne '-' -or $a -eq '-') { $files += $a; continue }

    switch -regex ($a) {
        '^--$'                    { $endOfOpts = $true; continue }
        '^--help$'                { Show-Usage; exit 0 }
        '^--no-create$'           { $noCreate = $true; continue }
        '^--no-dereference$'      { $noDeref = $true; continue }
        '^--(date|reference)=(.*)$' {
            if ($Matches[1] -eq 'date') { $stamp = $Matches[2] } else { $refFile = $Matches[2] }
            continue
        }
        '^--(date|reference)$' {
            $i++
            if ($i -ge $args.Count) { Fail "option '$a' requires an argument"; exit 1 }
            if ($Matches[1] -eq 'date') { $stamp = [string]$args[$i] } else { $refFile = [string]$args[$i] }
            continue
        }
        '^--time=(.*)$' {
            switch ($Matches[1]) {
                { $_ -in 'access', 'atime', 'use' } { $doAccess = $true }
                { $_ -in 'modify', 'mtime' } { $doModify = $true }
                default { Fail "invalid argument '$($Matches[1])' for '--time'"; exit 1 }
            }
            continue
        }
        '^-[amcfh]+$' {
            foreach ($c in $a.Substring(1).ToCharArray()) {
                switch ($c) {
                    'a' { $doAccess = $true }
                    'm' { $doModify = $true }
                    'c' { $noCreate = $true }
                    'h' { $noDeref = $true }
                    'f' { }
                }
            }
            continue
        }
        '^-([dtr])(.*)$' {
            $flag = $Matches[1]
            $val = $Matches[2]
            if ($val -eq '') {
                $i++
                if ($i -ge $args.Count) { Fail "option requires an argument -- '$flag'"; exit 1 }
                $val = [string]$args[$i]
            }
            if ($flag -eq 'r') { $refFile = $val } else { $stamp = $val }
            continue
        }
        default { Fail "invalid option -- '$a'"; exit 1 }
    }
}

if ($files.Count -eq 0) {
    Fail "missing file operand"
    exit 1
}
if (-not $doAccess -and -not $doModify) { $doAccess = $true; $doModify = $true }

# --- what time to write ------------------------------------------------------

$atime = Get-Date
$mtime = $atime
if ($refFile) {
    try {
        $ref = Get-Item -LiteralPath $refFile -Force -ErrorAction Stop
        $atime = $ref.LastAccessTime
        $mtime = $ref.LastWriteTime
    } catch {
        Fail "failed to get attributes of '$refFile': No such file or directory"
        exit 1
    }
}
if ($stamp) {
    $t = Parse-Stamp $stamp
    if ($null -eq $t) {
        try { $t = [datetime]::Parse($stamp, [Globalization.CultureInfo]::CurrentCulture) }
        catch { Fail "invalid date format '$stamp'"; exit 1 }
    }
    $atime = $t
    $mtime = $t
}

# --- do the work -------------------------------------------------------------

# -h: the .NET timestamp setters follow reparse points, so the link itself needs
# a handle opened with FILE_FLAG_OPEN_REPARSE_POINT. Only compiled if -h is used.
$script:NoDerefLoaded = $false

function Set-TimesOnLink([string]$path) {
    if (-not $script:NoDerefLoaded) {
        Add-Type -TypeDefinition @'
using System;
using System.ComponentModel;
using System.Runtime.InteropServices;

public static class TouchNoDeref
{
    [DllImport("kernel32.dll", SetLastError = true, CharSet = CharSet.Unicode)]
    private static extern IntPtr CreateFileW(string path, uint access, uint share, IntPtr sec,
                                             uint disposition, uint flags, IntPtr template);

    [DllImport("kernel32.dll", SetLastError = true)]
    private static extern bool SetFileTime(IntPtr handle, IntPtr creation, ref long access, ref long write);

    [DllImport("kernel32.dll", SetLastError = true)]
    private static extern bool CloseHandle(IntPtr handle);

    // 0 leaves that timestamp alone.
    public static void Set(string path, long accessTime, long writeTime)
    {
        const uint FILE_WRITE_ATTRIBUTES = 0x100;
        const uint SHARE_ALL = 7;
        const uint OPEN_EXISTING = 3;
        const uint BACKUP_AND_NO_FOLLOW = 0x02000000 | 0x00200000;

        IntPtr h = CreateFileW(path, FILE_WRITE_ATTRIBUTES, SHARE_ALL, IntPtr.Zero,
                               OPEN_EXISTING, BACKUP_AND_NO_FOLLOW, IntPtr.Zero);
        if (h == new IntPtr(-1)) throw new Win32Exception(Marshal.GetLastWin32Error());
        try
        {
            if (!SetFileTime(h, IntPtr.Zero, ref accessTime, ref writeTime))
                throw new Win32Exception(Marshal.GetLastWin32Error());
        }
        finally { CloseHandle(h); }
    }
}
'@
        $script:NoDerefLoaded = $true
    }
    $a = 0L
    $m = 0L
    if ($doAccess) { $a = $atime.ToFileTime() }
    if ($doModify) { $m = $mtime.ToFileTime() }
    [TouchNoDeref]::Set($path, $a, $m)
}

function Set-Times($item) {
    try {
        if ($noDeref -and ($item.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
            Set-TimesOnLink $item.FullName
            return
        }
        if ($doAccess) { $item.LastAccessTime = $atime }
        if ($doModify) { $item.LastWriteTime = $mtime }
    } catch {
        Fail "setting times of '$($item.FullName)': Permission denied"
    }
}

foreach ($arg in $files) {
    foreach ($name in (Expand-Braces $arg)) {
        if ($name -match '[*?]') {
            $matched = @(Get-Item -Path $name -Force -ErrorAction SilentlyContinue)
            if ($matched.Count -eq 0) {
                if (-not $noCreate) { Fail "cannot touch '$name': Invalid argument" }
                continue
            }
            foreach ($m in $matched) { Set-Times $m }
            continue
        }

        $item = Get-Item -LiteralPath $name -Force -ErrorAction SilentlyContinue
        if ($null -eq $item) {
            if ($noCreate) { continue }
            try {
                $item = New-Item -ItemType File -Path $name -ErrorAction Stop
            } catch {
                Fail "cannot touch '$name': No such file or directory"
                continue
            }
        }
        # -h is accepted; on Windows the timestamp write follows a link to its target
        Set-Times $item
    }
}

exit $script:Failed
