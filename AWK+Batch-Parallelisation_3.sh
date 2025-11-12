#!/usr/bin/env bash
set -euo pipefail

# ---- Configuration ----
output_file="myfile3.txt"
target_mb=2048         # total file size (e.g. 2 GB)
num_jobs=28           # parallel jobs (tune to number of CPU cores)
line_bytes=4            # 3 digits + newline
target_bytes=$((target_mb * 1024 * 1024))
lines_total=$((target_bytes / line_bytes))
lines_per_job=$((lines_total / num_jobs))

echo "Generating ${target_mb}MB (~$lines_total lines) using $num_jobs parallel jobs..."

start_time=$(date +%s)

# Temporary files for each job
tmp_dir=$(mktemp -d)
echo "Temp directory: $tmp_dir"

# Run multiple awk jobs in parallel
for ((j=0; j<num_jobs; j++)); do
  awk -v lines="$lines_per_job" -v seed="$j" '
    BEGIN {
      srand(seed + systime());
      for (i = 0; i < lines; i++)
        printf "%03d\n", int(100 + rand() * 900);
    }' > "$tmp_dir/part_${j}.txt" &
done

# Wait for all jobs to finish
wait

# Merge efficiently
cat "$tmp_dir"/part_*.txt > "$output_file"

# Clean up
rm -r "$tmp_dir"

end_time=$(date +%s)
elapsed=$((end_time - start_time))

echo "DONE. Time taken: ${elapsed}s"
