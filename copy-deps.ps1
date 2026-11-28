#!/usr/bin/pwsh
$ErrorActionPreference = 'Stop'
$bin   = 'C:\msys64\clang64\bin'          # where MSYS2's runtime DLLs live
$dest  = 'E:\Work\git\mpv\build'          # where mpv.exe lives
$objdump = Join-Path $bin 'objdump.exe'

$queue = @(Join-Path $dest 'mpv.exe')
$done  = @{}
while ($queue.Count) {
    $f = $queue[0]; $queue = $queue[1..($queue.Count-1)]
    foreach ($line in & $objdump -p $f) {
        if ($line -match '^\s*DLL Name:\s*(\S+\.dll)') {
            $name = $Matches[1]
            if ($done.ContainsKey($name)) { continue }
            $src = Join-Path $bin $name
            if (-not (Test-Path $src)) { continue }  # system DLL, skip
            $done[$name] = $true
            Copy-Item $src $dest -Force
            $queue += $src
            "copied $name"
        }
    }
}
"$($done.Count) DLLs localized to $dest"
