# Benchmarking

Compares linear and pangenome mapping on simulated ancient-DNA-like reads.

## Read simulation

Reads are simulated from the HG002 T2T-Q100 v1.1 assembly
([doi:10.1101/2025.09.21.677443](https://doi.org/10.1101/2025.09.21.677443))
with [gargammel](https://github.com/grenaud/gargammel), then adapter-trimmed and
merged with [leeHom](https://github.com/grenaud/leeHom).

36 sets: 3 read lengths x 3 damage levels x 4 coverages

## Scoring

**Ground truth:** the GIAB HG002 assembly-based small-variant benchmark, built
from the same T2T-Q100 v1.1 assembly. Calls are scored with hap.py (vcfeval
engine), following the
[GIAB recommendation for benchmarking small variants](https://ftp-trace.ncbi.nlm.nih.gov/ReferenceSamples/giab/release/AshkenazimTrio/HG002_NA24385_son/v5.0q/NIST_HG002_v5.0q_variant-benchmarksets_README.md).
