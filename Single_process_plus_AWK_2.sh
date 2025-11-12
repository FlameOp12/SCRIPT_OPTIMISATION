#!/usr/bin/env bash
set -euo pipefail

start_time=$(date +%s)
output_file="myfile2.txt"
target_mb=2048
target_bytes=$((target_mb * 1024 * 1024))
line_bytes=4
lines=$((target_bytes / line_bytes))

echo "Generating $target_mb MB using awk..."
awk -v lines="$lines" 'BEGIN { srand(); for(i=0;i<lines;i++) printf "%03d\n", int(100 + rand() * 900) }' > "$output_file"

end_time=$(date +%s)
elapsed=$((end_time - start_time))
echo "DONE"
echo "Execution time: ${elapsed}s"
