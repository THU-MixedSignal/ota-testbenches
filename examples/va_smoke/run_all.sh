#!/bin/bash
# Run every amplifier deck against the bundled Verilog-A models (no PDK needed).
# usage: examples/va_smoke/run_all.sh [out_dir]      (needs `spectre` on PATH)
set -u
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
OUT=${1:-$ROOT/examples/va_smoke/out}
mkdir -p "$OUT"
fail=0
for deck in "$ROOT"/single_ended/tb_*.scs "$ROOT"/fully_diff/tb_*.scs; do
    name=$(basename "$deck" .scs)
    case "$deck" in */single_ended/*) dut=dut_se.scs; va=va_ota_2stage.va ;;
                    *)                dut=dut_fd.scs; va=va_ota_fd_cmfb.va ;; esac
    d="$OUT/$name"; rm -rf "$d"; mkdir -p "$d"
    cp "$deck" "$d/"; cp "$ROOT/examples/va_smoke/models_corner.scs" "$d/"
    cp "$ROOT/examples/va_smoke/$dut" "$d/dut_subckt.scs"; cp "$ROOT/va/$va" "$d/"
    (cd "$d" && spectre -64 +preset=cx -format psfascii -raw raw "$name.scs" > sim.log 2>&1)
    rc=$?; [ $rc -ne 0 ] && fail=$((fail+1))
    echo "$name rc=$rc  $(tail -1 "$d/sim.log")"
done
echo "failed decks: $fail"
exit $fail
