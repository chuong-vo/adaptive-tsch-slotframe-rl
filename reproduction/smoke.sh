#!/bin/bash
set -euxo pipefail
out=/out
export PYTHONPATH="$PWD:$PYTHONPATH"
dpkg-query -W > /out/packages.tsv
pip freeze --all > /out/freeze.txt
python -V
java -version
pip check
pytest -q SDWSN-controller/tests/test_env_slotframe_controls.py SDWSN-controller/tests/test_trend_sweep_completion.py
(cd contiki-ng/tools/cooja && ./gradlew test)
python run_trend_sweep.py --seeds 1 --output-base "$out/trend/output" --log-base "$out/trend/logs" --explore-prob 0.35 --hold-prob 0.15 --max-wait-retries 3 --max-cycles 40 --min-valid-rows 20 --min-slotframes 15
for f in example.csv coverage_summary.json trend_vectors.json; do
  test -s "$out/trend/output/cycle_r500_s1/$f"
done
cat "$out/trend/output/cycle_r500_s1/coverage_summary.json"
mosquitto > /out/mosquitto.log 2>&1 &
sleep 1
ss -ltn | grep ':1883'
ELISE_MAX_CYCLES=320 ELISE_OUTPUT_BASE=/out/long_run/output ELISE_LOG_BASE=/out/long_run/logs \
    ./run_long_run_with_seed.sh 43 "$PWD/results/training/trained_model/best_model.zip"
python reproduction/check_profile_switch.py /out/long_run/output/seed_43/example.csv
