#!/usr/bin/env bash
set -euo pipefail

dest=${1:-/e/Work/git/mpv/build}
export PATH=/clang64/bin:/usr/bin:/bin:$PATH

cd "$dest"
declare -A seen
queue=(mpv.exe)

while ((${#queue[@]})); do
    f=${queue[0]}
    queue=("${queue[@]:1}")
    while read -r dll; do
        b=$(basename "$dll")
        [[ ${seen[$b]:-} ]] && continue
        seen[$b]=1
        cp -f "$dll" .
        queue+=("$b")
        echo "copied $b"
    done < <(ldd "$f" | awk '$3 ~ /\/clang64\/bin\// {print $3}')
done

echo "done: $(ls ./*.dll | wc -l) DLLs in $(pwd)"
