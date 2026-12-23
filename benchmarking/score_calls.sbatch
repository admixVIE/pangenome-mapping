#!/bin/bash
#SBATCH --cpus-per-task=8
#SBATCH --mem=100G
#SBATCH --time=08:00:00


# SLURM array: each line of LIST is "<arm> <set>"; the set name ends in cov<N>.
#   sbatch --array=0-N --export=ALL,LIST=list.txt score_calls.sbatch
#   add MIN_DP=1 to --export to change the depth cutoff (default 5)

set -uo pipefail


# paths from config.sh
source "${BENCH_CONFIG:-${SLURM_SUBMIT_DIR:?submit from benchmarking/}/config.sh}"

MIN_DP=${MIN_DP:-5}
TAG=confidence_DP${MIN_DP}

TRUTH_VCF=$TRUTH/GRCh38_HG2-T2TQ100-V1.1_smvar.vcf.gz
TRUTH_BED=$TRUTH/GRCh38_HG2-T2TQ100-V1.1_smvar.benchmark.bed
STRAT=$TRUTH/stratifications/GRCh38@all/GRCh38-all-stratifications.abspath.tsv


read ARM SET < <(sed -n "$((SLURM_ARRAY_TASK_ID+1))p" ${LIST:?LIST not set})
COV=${SET##*cov}
SET_DIR=$BENCH/postproc/results/$ARM/$SET
OUT=$SET_DIR/happy/$TAG
SUMMARY=$BENCH/postproc/results/summary_happy.tsv

[ -e $SET_DIR/.done_sets ] && [ -s $SET_DIR/raw.vcf.gz ] || { echo "not finished: $ARM $SET"; exit 1; }
[ -e $OUT/.done ] && { echo "already scored $ARM $SET ($TAG)"; exit 0; }

ml load BCFtools SAMtools >/dev/null 2>&1
mkdir -p $OUT; rm -f $OUT/happy.*
echo "== hap.py $ARM $SET DP>=$MIN_DP $(date)"

#filter raw vcf for DP and AD
bcftools view -f PASS,. -i "FORMAT/DP>=$MIN_DP" $SET_DIR/raw.vcf.gz -Ov \
  | awk -f $LIB/hetfilt_0.3_0.7.awk \
  | bcftools view -Oz -o $SET_DIR/$TAG.vcf.gz \
  && bcftools index -tf $SET_DIR/$TAG.vcf.gz || exit 1
echo "records: $(bcftools view -H $SET_DIR/$TAG.vcf.gz | wc -l)"

RTGMEM=64g apptainer exec --bind "$BIND_PATHS" --env RTG_TALKBACK=false $HAPPY_SIF \
  hap.py $TRUTH_VCF $SET_DIR/$TAG.vcf.gz \
    --engine vcfeval \
    --engine-vcfeval-path $LIB/rtg-wrapped-mem \
    --engine-vcfeval-template $TRUTH/hg38.sdf \
    --gender male \
    -r $REF_FA \
    -f $TRUTH_BED \
    --stratification $STRAT \
    --threads $SLURM_CPUS_PER_TASK \
    -o $OUT/happy > $OUT/happy.log 2>&1

if [ ! -s $OUT/happy.summary.csv ]; then
  echo "hap.py FAILED, see $OUT/happy.log"; exit 1
fi
touch $OUT/.done

# summary table
(
  flock 9
  python3 - $ARM $SET $COV $TAG $OUT/happy.summary.csv >> $SUMMARY <<'PY'
import csv, sys
arm, set_name, cov, tag, summary_csv = sys.argv[1:6]
cols = ["Type", "Filter", "TRUTH.TOTAL", "TRUTH.TP", "TRUTH.FN", "QUERY.TOTAL", "QUERY.FP", "QUERY.UNK",
        "FP.gt", "FP.al", "METRIC.Recall", "METRIC.Precision", "METRIC.Frac_NA", "METRIC.F1_Score"]
for row in csv.DictReader(open(summary_csv)):
    if row["Filter"] == "PASS":
        print("\t".join([arm, set_name, cov, tag] + [row.get(c, "") for c in cols]))
PY
) 9>$BENCH/postproc/results/summary_happy.lock

