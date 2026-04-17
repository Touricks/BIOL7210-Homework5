#!/usr/bin/env bash
# Fetch SRR2093871 (E. coli K-12 MG1655, Illumina paired-end) from EBI ENA,
# truncate to ~2000 reads per mate, and commit under assets/data/test/.
# Run ONCE; outputs are committed to the repo.
set -euo pipefail

cd "$(dirname "$0")/.."
DEST="assets/data/test"
mkdir -p "$DEST"

BASE_URL="https://ftp.sra.ebi.ac.uk/vol1/fastq/SRR209/001/SRR2093871"

for mate in 1 2; do
    OUT="${DEST}/SRR2093871_${mate}.mini.fastq.gz"
    if [[ -s "$OUT" ]]; then
        echo "[skip] $OUT already exists"
        continue
    fi
    echo "[fetch] ${BASE_URL}/SRR2093871_${mate}.fastq.gz -> $OUT"
    # Disable pipefail: curl + gunzip get SIGPIPE when head closes early — expected.
    set +o pipefail
    curl -sSL "${BASE_URL}/SRR2093871_${mate}.fastq.gz" \
        | gunzip \
        | head -n 8000 \
        | gzip > "$OUT"
    set -o pipefail
done

echo "[done] Test data:"
ls -lh "$DEST"
