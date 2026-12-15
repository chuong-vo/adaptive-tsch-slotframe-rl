"""Validate the seed 43 integration run using recorded controller observations."""

import csv
import sys
from statistics import median


def validate(rows):
    if len(rows) != 320:
        raise ValueError(f"Expected 320 cycles, got {len(rows)}")

    lengths = []
    for cycle, row in enumerate(rows, 1):
        if row["seed"] != "43" or int(row["cycle_idx"]) != cycle:
            raise ValueError(f"Unexpected seed or cycle at row {cycle}")
        if row["valid_cycle"] != "True" or row["wait_timeout"] != "False":
            raise ValueError(f"Invalid cycle or timeout at {cycle}")

        expected = ("balanced", (0.4, 0.3, 0.3)) if cycle <= 300 else (
            "delay", (0.1, 0.8, 0.1)
        )
        weights = tuple(float(row[key]) for key in ("alpha", "beta", "delta"))
        if (row["profile"], weights) != expected:
            raise ValueError(f"Cycle {cycle}: expected {expected}, got {row['profile']} {weights}")

        length = int(row["current_sf_len"])
        if length <= 0 or length != int(row["applied_sf_len"]):
            raise ValueError(f"Inconsistent slotframe at cycle {cycle}")
        lengths.append(length)

    # Reject ordinary oscillations within the pre-switch range.
    before, after = lengths[280:300], lengths[300:]
    if median(after) >= min(before) or after[-1] >= after[0]:
        raise ValueError(f"No sustained slotframe decrease: {before} -> {after}")
    print("PASS: seed 43, 320/320 valid, 0 timeouts, Balanced -> Delay at cycle 301")
    print(f"Slotframes 281-300: {before}\nSlotframes 301-320: {after}")


if __name__ == "__main__":
    with open(sys.argv[1], newline="", encoding="utf-8") as source:
        validate(list(csv.DictReader(source)))
