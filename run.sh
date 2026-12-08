#!/bin/bash
# Runs the load generator against the SUT assigned to this client.
# SUT IP and isolation label come from the instance metadata (set by terraform).
# usage: ./run.sh <run_id> [extra loadgen flags, e.g. --workers 128 --duration 120s]
set -e
cd "$(dirname "$0")"

RUN=${1:?usage: ./run.sh <run_id> [loadgen flags]}
shift || true

md() { curl -fs -H "Metadata-Flavor: Google" \
  "http://metadata.google.internal/computeMetadata/v1/instance/attributes/$1"; }

SUT_IP=$(md sut_ip)
ISO=$(md isolation)
OUT="results/${ISO}-r${RUN}"
mkdir -p "$OUT"

./bin/loadgen --addr "${SUT_IP}:6379" --label "$ISO" --run-id "$RUN" --out "$OUT" "$@" 2>&1 | tee "$OUT/stdout.log"
