#!/bin/bash
#SBATCH --job-name=pangenome_map
#SBATCH --cpus-per-task=8
#SBATCH --mem=120G
#SBATCH --time=24:00:00
#SBATCH --output=map_%j.out
#SBATCH --error=map_%j.err

# Edit the inputs, then submit with: sbatch mapping/run_mapping.slurm
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

SAMPLE="sample_name"
RUNS_TSV="/path/to/runs.tsv"
THREADS="${SLURM_CPUS_PER_TASK:-8}"
KMER=""       # optional mapping minimizer k (empty = default)
WINDOW=""     # optional mapping minimizer w (empty = default)

args=(-S "$SAMPLE" --runs "$RUNS_TSV" -t "$THREADS")
[ -n "$KMER" ]   && args+=(-k "$KMER")
[ -n "$WINDOW" ] && args+=(-w "$WINDOW")

bash "$SCRIPT_DIR/map_to_pangenome.sh" "${args[@]}"
