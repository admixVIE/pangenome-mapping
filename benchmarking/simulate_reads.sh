#!/bin/bash
# This script can be split per step (and per condition) to run in parallel, e.g. as SLURM array jobs.
# All read lengths and damage levels are simulated at 10x, then nested sub-sampled to 7x, 5x and 1x.

set -euo pipefail

# ---------- inputs ----------
Path_dir=/path/to/dir  
GENOME=$Path_dir/hg002v1.1.fasta
GARG=$Path_dir/gargammel
GENOME_BP=2999712359
COV_MAX=10
MINSIZE=30; MAXSIZE=291
READLEN=125; PLATFORM=HS25
SEED_BASE=1000
ADAPTF=AGATCGGAAGAGCACACGTCTGAACTCCAGTCACCGATTCGATCTCGTATGCCGTCTTCTGCTTG
ADAPTR=AGATCGGAAGAGCGTCGTGTAGGGAAAGAGTGTAGATCTCGGTGGTCGCCGTATCATTT

#read len
declare -A LENARGS=( [short]="-f length/short.freq" [mid]="-f length/mid.freq" [long]="--loc 4.6 --scale 0.4" )
declare -A MEANLEN=( [short]=54.98 [mid]=84.22 [long]=107.06 )
#damage levels
declare -A DAMAGE=( [low]="0.024,0.36,0.0031,0.206" [mid]="0.024,0.36,0.0066,0.447" [high]="0.024,0.36,0.0108,0.76" )

for COND in short mid long; do
  N=$(python3 -c "print(round($COV_MAX*$GENOME_BP/${MEANLEN[$COND]}))")

  $GARG/src/fragSim --seed $((SEED_BASE+1)) -tag e -n $N -m $MINSIZE -M $MAXSIZE ${LENARGS[$COND]} $GENOME | gzip > $COND.frags.fa.gz

  for DAM in low mid high; do
    $GARG/src/deamSim --seed $((SEED_BASE+2)) -damage ${DAMAGE[$DAM]} $COND.frags.fa.gz | gzip > $COND.$DAM.damaged.fa.gz

    $GARG/src/adptSim --seed $((SEED_BASE+3)) -f $ADAPTF -s $ADAPTR -l $READLEN -artp $COND.$DAM.adapt.fa.gz $COND.$DAM.damaged.fa.gz

    $GARG/art_src_MountRainier/art_illumina -rs $((SEED_BASE+5)) -ss $PLATFORM -amp -na -p -i $COND.$DAM.adapt.fa.gz -l $READLEN -c 1 -qs 0 -qs2 0 -gzl 4 -o $COND.$DAM.art

    leeHom --ancientdna -fq1 $COND.$DAM.art1.fq.gz -fq2 $COND.$DAM.art2.fq.gz -fqo $COND.$DAM.leehom -t 4 --seed $((SEED_BASE)) --log $COND.$DAM.leehom.log

    mkdir -p final/$COND/$DAM/cov10; cp $COND.$DAM.leehom.fq.gz final/$COND/$DAM/cov10/merged.fq.gz
    for COV in 7 5 1; do
      mkdir -p final/$COND/$DAM/cov$COV
      seqtk sample -s 321 final/$COND/$DAM/cov10/merged.fq.gz $(python3 -c "print($COV/$COV_MAX)") | gzip > final/$COND/$DAM/cov$COV/merged.fq.gz
    done
  done
done
