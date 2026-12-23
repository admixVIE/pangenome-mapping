#!/bin/bash
# Smoke test: runs map_to_pangenome.sh on a tiny toy pangenome (mapping/test/data/), takes seconds.
# Usage: bash mapping/test/test_run.sh [work_dir]     (THREADS=8 to change the thread count)
set -euo pipefail

TEST_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DATA="$TEST_DIR/data"
WORK="${1:-$TEST_DIR/work}"
THREADS="${THREADS:-4}"

mkdir -p "$WORK"; cd "$WORK"

printf 'sample\trun\tfq1\tfq2\ntoy_reads\trun1\t%s\t\n' "$DATA/toy_reads.fq.gz" > runs.tsv

# toy contigs are plain "chr1" (no prefix to strip), so -pre is set to a no-op
bash "$TEST_DIR/../map_to_pangenome.sh" \
    -S toy_reads --runs runs.tsv -t "$THREADS" \
    -r "$DATA" -g toy.giraffe.gbz -h toy.hapl -p toy.paths_list.txt \
    -ref "$DATA/chr1.fa" -pre "none#" -k 15 -w 5

BAM="$WORK/results/toy_reads/toy_reads.k15_w5.bam"
ROW="$WORK/results/toy_reads/row_k15_w5.tsv"

if [ -s "$BAM" ]; then
    echo "TEST PASSED: mapped $(awk 'NR==2{print $4}' "$ROW") / $(awk 'NR==2{print $3}' "$ROW") reads -> $BAM"
else
    echo "TEST FAILED: no BAM at $BAM"; exit 1
fi
