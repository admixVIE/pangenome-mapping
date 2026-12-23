#!/bin/bash
# Download the public reference files into this folder (run once, ~26 GB):
#   hg38.fa (+ .fai, .dict built here)   linear reference genome, UCSC   ~3 GB
#   hprc-v1.1-mc-grch38.gbz              HPRC pangenome graph             ~3 GB
#   hprc-v1.1-mc-grch38.hapl             haplotype-sampling index        ~20 GB
# (hprc-v1.1-mc-grch38.paths_list.txt is small and already in the repo.)

# for re-run, existing files are skipped

set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"   # download next to this script

HPRC_BASE="https://s3-us-west-2.amazonaws.com/human-pangenomics/pangenomes/freeze/freeze1/minigraph-cactus/hprc-v1.1-mc-grch38"
HG38_URL="https://hgdownload.soe.ucsc.edu/goldenPath/hg38/bigZips/hg38.fa.gz"

fetch() {  # fetch <url> <output>
    [ -f "$2" ] && { echo "[SKIP] $2 exists"; return; }
    echo "[GET ] $2"
    if command -v wget >/dev/null 2>&1; then wget -c -O "$2" "$1"; else curl -L -C - -o "$2" "$1"; fi
}

echo "==> hg38 reference"
fetch "$HG38_URL" hg38.fa.gz
[ -f hg38.fa ]     || gunzip -k hg38.fa.gz
[ -f hg38.fa.fai ] || samtools faidx hg38.fa
[ -f hg38.dict ]   || samtools dict hg38.fa -o hg38.dict

echo "==> HPRC graph"
fetch "$HPRC_BASE/hprc-v1.1-mc-grch38.gbz"  hprc-v1.1-mc-grch38.gbz
fetch "$HPRC_BASE/hprc-v1.1-mc-grch38.hapl" hprc-v1.1-mc-grch38.hapl

echo "Done. Files are in: $PWD"
echo "In config.sh, set PANGENOME_ROOT to this folder."
