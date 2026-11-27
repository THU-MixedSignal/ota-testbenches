#!/bin/bash
# Run every deck against the bundled Verilog-A FD OTA model (no PDK needed),
# then every analyzer on its results (needs python3 with NumPy).
# usage: examples/va_smoke/run_all.sh [out_dir]      (needs `spectre` on PATH)
set -u
ROOT=$(cd "$(dirname "$0")/../.." && pwd)
OUT=${1:-$ROOT/examples/va_smoke/out}
mkdir -p "$OUT"
fail=0
for deck in "$ROOT"/fully_diff/tb_*.scs; do
    name=$(basename "$deck" .scs)
    d="$OUT/$name"; rm -rf "$d"; mkdir -p "$d"
    cp "$deck" "$d/"; cp "$ROOT/examples/va_smoke/models_corner.scs" "$d/"
    cp "$ROOT/examples/va_smoke/dut_fd.scs" "$d/dut_subckt.scs"; cp "$ROOT/va/va_ota_fd_cmfb.va" "$d/"
    (cd "$d" && spectre -64 +preset=cx -format psfascii -raw raw "$name.scs" > sim.log 2>&1)
    rc=$?; [ $rc -ne 0 ] && fail=$((fail+1))
    echo "sim     $name rc=$rc  $(tail -1 "$d/sim.log")"
done

if python3 -c "import numpy" 2>/dev/null; then
    for d in "$OUT"/tb_fd_ota_*; do
        name=$(basename "$d"); mode=${name#tb_fd_ota_}
        case $mode in
            mc_offset) cmd=(python3 "$ROOT/common/tb/analyze_mc.py" "$d/raw" --noise-gain 2) ;;
            pvt_mc)    cmd=(python3 "$ROOT/common/tb/analyze_op_region.py" "$d/raw" --prefix I0.) ;;
            *)         cmd=(python3 "$ROOT/fully_diff/analyze_fd_ota.py" "$mode" "$d/raw") ;;
        esac
        if "${cmd[@]}" > "$d/result.json" 2> "$d/analyze.err"; then
            echo "analyze $name ok -> $d/result.json"
        else
            fail=$((fail+1)); echo "analyze $name FAILED: $(tail -1 "$d/analyze.err")"
        fi
    done
else
    echo "python3 with NumPy not found: analyzers skipped"
fi
echo "failures: $fail"
exit $fail
