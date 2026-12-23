# pangenome-mapping

Map short reads to the **HPRC v1.1 pangenome** with `vg giraffe`.

For each sample, the pipeline builds a sample-specific graph from the sample's
k-mers (haplotype sampling, Sirén et al. 2024) and maps the reads to it.

## Steps

1. `kmc`: count k-mers across all runs of the sample
2. `vg haplotypes`: build one sample-specific graph
3. `vg index` / `vg minimizer`: index that graph
4. `vg giraffe`: map each run, write a BAM on GRCh38 coordinates
5. `samtools`: sort, merge the runs of the sample, compute stats

## Requirements and setup

`vg` (≥ 1.71), `kmc`, `samtools` and `python3` must be on your `PATH`.

```bash
git clone https://github.com/admixVIE/pangenome-mapping.git
cd pangenome-mapping

cp config.example.sh config.sh           # your local settings (git-ignored)
$EDITOR config.sh
```

In `config.sh`, set:

- `load_environment()`: how to load the tools (module or conda)
- `PANGENOME_ROOT`: folder with the pangenome graph and its indexes
- `REF_FA`: path to the reference genome (hg38 FASTA)
- `MAP_KMER` / `MAP_WINDOW` (optional): mapping minimizer k and w
  (default k=29, w=11)

Check that the tools work with a small test (needs no downloads):

```bash
bash mapping/test/test_run.sh
```

Then download the reference files (hg38 + HPRC graph, ~26 GB, once):

```bash
bash references/download_references.sh
```

## Input

A tab-separated table (`runs.tsv`) lists the FASTQ files of your sample, one row per
library or lane:

| sample | run | fq1 | fq2 |
|--------|-----|-----|-----|
| Bon002 | library1 | /data/Bon002_lib1.fq.gz | |
| Bon002 | library2 | /data/Bon002_lib2_R1.fq.gz | /data/Bon002_lib2_R2.fq.gz |

- Single-end reads: only `fq1`, leave `fq2` empty.
- Paired-end reads: `fq1` and `fq2`.
- `run` is any unique label (lane, library, ...).
- The table can list many samples. Only the rows of the sample given with `-S`
  are used.

All listed runs are used to build the sample-specific graph, then mapped one by
one and merged into **one BAM per sample**.

## Run

```bash
bash mapping/map_to_pangenome.sh -S Bon002 --runs runs.tsv -t 8
```

## Output

In `results/<sample>/`:

- `<sample>.k<k>_w<w>.bam` (+ `.bai`): final alignments
- `row_k<k>_w<w>.tsv`: one-line summary (total / mapped / unmapped / MAPQ≥30)
- `*_mapq_distribution.tsv`, `*_samtools.stats`, `*_flagstat.txt`: detailed stats

## References

- Graph: [HPRC v1.1 Minigraph-Cactus, GRCh38](https://s3-us-west-2.amazonaws.com/human-pangenomics/index.html?prefix=pangenomes%2Ffreeze%2Ffreeze1%2Fminigraph-cactus%2Fhprc-v1.1-mc-grch38%2F)
- Haplotype sampling: Sirén et al., [bioRxiv 2023.12.13.571553](https://www.biorxiv.org/content/10.1101/2023.12.13.571553)
- [vgteam/vg](https://github.com/vgteam/vg)
