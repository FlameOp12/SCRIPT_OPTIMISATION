#!/usr/bin/env bash
set -euo pipefail

########################################
# Configuration
########################################
output_file="myfile4.txt"     # Final output
target_mb=2048              # Total size (e.g., 2000 = 2 GB)
num_jobs=22                  # Number of parallel processes (≈ cores)
line_bytes=4                 # "NNN\n" = 4 bytes per line
tmp_dir="/dev/shm/rand_$RANDOM"  # RAM-based temporary directory

########################################
# Derived values
########################################
target_bytes=$((target_mb * 1024 * 1024))
total_lines=$((target_bytes / line_bytes))
lines_per_job=$((total_lines / num_jobs))

########################################
# Step 1: Create & compile C generator
########################################
cat > /tmp/randgen.c <<'EOF'
#include <stdio.h>
#include <stdlib.h>
#include <time.h>
#include <unistd.h>

int main(int argc, char **argv) {
    if (argc != 2) return 1;
    long lines = atol(argv[1]);
    unsigned int seed = (unsigned int)(time(NULL) ^ getpid());
    srand(seed);
    for (long i = 0; i < lines; i++) {
        printf("%03d\n", rand() % 900 + 100);
    }
    return 0;
}
EOF

gcc -O3 -march=native -o /tmp/randgen /tmp/randgen.c

########################################
# Step 2: Generate in parallel
########################################
mkdir -p "$tmp_dir"
echo "Generating ${target_mb}MB (~${total_lines} lines) using ${num_jobs} cores..."
start_time=$(date +%s)

for ((j = 0; j < num_jobs; j++)); do
    /tmp/randgen "$lines_per_job" > "${tmp_dir}/part_${j}.txt" &
done

wait  # wait for all to complete

########################################
# Step 3: Merge efficiently
########################################
cat "${tmp_dir}"/part_*.txt > "$output_file"

########################################
# Step 4: Cleanup & report
########################################
rm -rf "$tmp_dir" /tmp/randgen /tmp/randgen.c

end_time=$(date +%s)
elapsed=$((end_time - start_time))

echo "✅ DONE: Generated $output_file (${target_mb}MB) in ${elapsed}s"
