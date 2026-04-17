# Nextflow Genomics Workflow

A minimal Nextflow DSL2 pipeline demonstrating **sequential + parallel** module
execution on bacterial short-read data:

1. **`FASTP`** — adapter/quality trim of paired-end reads *(sequential upstream)*
2. **`SPADES`** — de novo assembly from trimmed reads *(runs in parallel with Module 3)*
3. **`SEQKIT_STATS`** — read-metrics summary from the same trimmed reads *(runs in parallel with Module 2)*

## Workflow Diagram

![DAG](assets/dag.png)

`FASTP.out.trimmed` is consumed independently by both `SPADES` and `SEQKIT_STATS`,
so Nextflow schedules them concurrently (trace proof below).

## Requirements

| Component | Version used for testing |
|---|---|
| Nextflow | **25.10.4** (build 11173) |
| Docker | **29.2.1** (build a5c7197) |
| OS | macOS (Darwin 24.6.0) |
| Architecture | arm64 (Apple Silicon); `linux/amd64` containers run via Rosetta emulation |

Any Nextflow ≥ 24.04 should work. Docker Desktop (macOS/Windows) or Docker Engine (Linux) must be running before launch.

## Test Data

- **Sample:** *Escherichia coli* K-12 MG1655 — SRA accession [`SRR2093871`](https://www.ncbi.nlm.nih.gov/sra/SRR2093871) (Illumina paired-end).
- **Location:** `assets/data/test/SRR2093871_{1,2}.mini.fastq.gz` (~150 KB × 2, 2000 reads per mate).
- **Provenance:** Fetched once from EBI ENA and truncated via `scripts/fetch_test_data.sh`. Regenerate with `bash scripts/fetch_test_data.sh`.

Not reused from any prior BIOL7210 homework.

## How to Run

```bash
# 1. Create / activate the Nextflow runtime env (one-time)
conda create -n nf -c bioconda -c conda-forge nextflow -y && conda activate nf

# 2. Make sure Docker Desktop / Docker Engine is running

# 3. Run the workflow with the bundled test data
nextflow run main.nf -profile docker,test
```

Three copy-paste lines. First run pulls BioContainers (~700 MB) and takes a few minutes; subsequent runs hit the cache. Typical end-to-end runtime on an M-series Mac: **< 1 minute** after images are cached.

Add `-resume` to any subsequent invocation to skip previously successful steps.

## Outputs

```
results/
├── fastp/        SRR2093871.fastp.{json,html}, *.trim.fastq.gz
├── spades/       SRR2093871/{scaffolds.fasta, contigs.fasta, spades.log}
├── seqkit/       SRR2093871.seqkit.stats.tsv
└── pipeline_info/{dag.png, report.html, timeline.html, trace.txt}
```

## Proof of Parallel Execution

From `results/pipeline_info/trace.txt` after a clean run:

| task | submit (HH:MM:SS.ms) | duration |
|---|---|---|
| FASTP | 22:41:31.970 | 845 ms |
| SPADES | 22:41:32.839 | 4.8 s |
| SEQKIT_STATS | 22:41:32.843 | 617 ms |

`SPADES` and `SEQKIT_STATS` were submitted 4 ms apart, both immediately after `FASTP` completed — they ran concurrently on the local executor.

## Repo Layout

```
.
├── main.nf                  # workflow entry; wires channels
├── nextflow.config          # params, docker profile, test profile
├── modules/local/
│   ├── fastp.nf
│   ├── spades.nf
│   └── seqkit.nf
├── assets/
│   ├── dag.png              # rendered workflow diagram (shown above)
│   └── data/test/           # committed mini FASTQ test set
├── scripts/
│   └── fetch_test_data.sh   # regenerate test data from ENA
└── docs/import.md           # assignment brief
```

## Container Images (pinned)

- `quay.io/biocontainers/fastp:0.23.4--h5f740d0_0`
- `quay.io/biocontainers/spades:3.15.5--h95f258a_1`
- `quay.io/biocontainers/seqkit:2.8.2--h9ee0642_0`
