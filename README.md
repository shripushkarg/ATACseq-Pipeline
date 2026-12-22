# ATAC-seq pipeline

A Snakemake workflow that takes paired ATAC-seq FASTQ files to reproducible open-chromatin regions.

```
FASTQ -> fastp -> bowtie2 -> filter (mitochondria, duplicates, MAPQ 30) -> MACS3 -> blacklist filter -> reproducible regions -> annotation
                                 -> bigWig, nucleosome-free signal, TSS profile, fragment sizes, FRiP, MultiQC
```

The example samples are SRR16859779 and SRR16859780, aligned to hg19. Run `./fetch_sra.sh` to download them.

## Run it

1. Install Snakemake 8 or later: `conda create -n snakemake -c conda-forge -c bioconda "snakemake>=8" pandas`
2. List your samples in `config/samples.csv`.
3. Check the genome, blacklist and cutoffs in `config/config.yaml`.
4. Preview, then run:

```bash
./run_pipeline.sh --cores 16 --dry-run
./run_pipeline.sh --cores 16
```

For an SGE cluster, install `snakemake-executor-plugin-cluster-generic` and use the command at the top of `run_pipeline.sh`. Tool versions are pinned in `workflow/envs/`, and Snakemake installs them on first run.

## Output

| Path | What it is |
|---|---|
| `results/peaks/reproducible.bed` | Regions called in at least `min_replicates` samples. Column 5 is how many |
| `results/annotation/reproducible.txt` | Nearest gene and genomic feature for each region (HOMER) |
| `results/bigwig/{sample}.nucleosome_free.bw` | Tn5-shifted signal from fragments under 100 bp |
| `results/plots/fragment_sizes.png` | Good libraries show a peak under 100 bp and another near 200 bp |
| `results/plots/tss_profile.png` | Good libraries show sharp enrichment at the TSS |
| `results/qc/frip.tsv` | Fraction of reads in peaks |

## Choices worth knowing

- **Reproducible regions are merged, not intersected.** Peaks from all samples are merged, then kept if enough samples support them. Results no longer depend on which replicate is listed first.
- **`min_replicates` assumes all samples are replicates of one condition.** For several conditions, run each separately or lower it.

## Test it

This simulates a small genome with 38 known sites, runs everything, and checks the peaks:

```bash
python tests/make_toy_data.py toy
snakemake -s workflow/Snakefile --configfile toy/config.yaml --cores 2 --software-deployment-method conda
python tests/make_toy_data.py toy --check
```
