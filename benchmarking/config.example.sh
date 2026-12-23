# Template: cp config.example.sh config.sh, then edit config.sh (git-ignored).
# Loaded by score_calls.sbatch.

BENCH=/path/to/benchmark_workdir        # results: $BENCH/postproc/results/<arm>/<set>/
TRUTH=/path/to/truth                    # GIAB truth: *_smvar.vcf.gz, *_smvar.benchmark.bed, hg38.sdf, stratifications/
REF_FA=/path/to/hg38.fa                 # reference genome
HAPPY_SIF=/path/to/happy.sif            # hap.py apptainer image
BIND_PATHS=/path/to:/path/to            # apptainer --bind (host:container)
export RTG_DIR=/path/to/rtg-tools       # rtg-tools (vcfeval engine)

LIB="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/lib"   # no change needed
