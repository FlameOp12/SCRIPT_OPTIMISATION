#!/usr/bin/env bash
set -euo pipefail

# Start timer
start_time=$(date +%s)

# Output file name
output_file="myfile.txt"

# Target file size (10 MB)
target_mb=200
target_bytes=$((target_mb * 1024 * 1024))

# Each line: 3 digits + '\n' = 4 bytes
line_bytes=4
lines=$((target_bytes / line_bytes))

echo "Generating approximately $target_mb MB of random 3-digit numbers..."
echo "Target lines: $lines"

# Generate random numbers and write to file
{
  for ((i = 0; i < lines; i++)); do
    printf "%03d\n" $((RANDOM % 900 + 100))
  done
} > "$output_file"

# End timer
end_time=$(date +%s)
elapsed=$((end_time - start_time))

echo "DONE"
echo "Execution time: ${elapsed}s"