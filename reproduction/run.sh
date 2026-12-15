#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
mkdir -p runs
out=$(mktemp -d "$PWD/runs/reproduction-smoke.XXXXXXXX")
echo "Output: $out"
sha256sum -c results/MANIFEST.sha256 > "$out/manifest-before.log"

# Build only from the Git index, including staged changes during development.
git archive "$(git write-tree)" contiki-ng SDWSN-controller reproduction \
    setup_rl_env.sh requirements-rl.txt run_trend_sweep.py run_long_run_with_seed.sh |
    docker build -f reproduction/Dockerfile --iidfile "$out/image.txt" - > "$out/build.log" 2>&1

docker run --rm --init -v "$PWD/results:/home/user/results:ro" -v "$out:/out" \
    "$(cat "$out/image.txt")" bash reproduction/smoke.sh 2>&1 | tee "$out/test.log"
sha256sum -c results/MANIFEST.sha256 > "$out/manifest-after.log"
cmp "$out"/manifest-{before,after}.log
