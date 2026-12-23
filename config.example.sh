
# Required paths (files come from references/download_references.sh)
export PANGENOME_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/references"   # change only if your reference files are elsewhere
export REF_FA="$PANGENOME_ROOT/hg38.fa"   # change only if your genome has another name; .fai and .dict must be in the same dir

# Graph files (change only if you use another graph)
export GRAPH_NAME="hprc-v1.1-mc-grch38"                      # .gbz graph
export HAPL_NAME="hprc-v1.1-mc-grch38.hapl"                  # haplotype index
export PATHS_NAME="hprc-v1.1-mc-grch38.paths_list.txt"       # reference paths
export SEQ_PREFIX="GRCh38#0#"                                # contig prefix to strip

# Optional settings (change based on your data; command-line flags override these)
# export MAP_KMER=29          # mapping minimizer k (-k)
# export MAP_WINDOW=11        # mapping minimizer w (-w)
# export NUM_HAPLOTYPES=4     # haplotypes sampled (--num-haplotypes)

# Tools: vg, kmc, samtools and python3 must be on PATH
load_environment() {
    ml load KMC vg SAMtools                         # CHANGE: modules of your cluster (or use the line below)
    # export PATH="/opt/vg/bin:/opt/kmc/bin:$PATH"  # CHANGE: or paths of your manual install (or conda activate <env>)
    :
}
