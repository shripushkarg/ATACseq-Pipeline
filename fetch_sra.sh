#!/usr/bin/env bash
# Download the example runs listed in config/samples.csv into samples/.
# Needs sra-tools and pigz: conda install -c conda-forge -c bioconda sra-tools pigz
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p samples
for run in "${@:-SRR16859779 SRR16859780}"; do
  for r in $run; do
    fasterq-dump --split-files --outdir samples "$r"
    pigz "samples/${r}_1.fastq" "samples/${r}_2.fastq"
  done
done
