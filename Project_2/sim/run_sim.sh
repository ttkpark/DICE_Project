#!/usr/bin/env bash
# 생성 -> ISS 시나리오 검사 -> 같은 프레임을 ModelSim RTL 에 넣고 시리얼 출력 비교 (V 줄 사이클 수는 제외)
#   bash sim/run_sim.sh [RTL 프레임 수, 기본 12]
set -euo pipefail
cd "$(dirname "$0")"
P1=../../Project_1/Project1_R1p7_Update_20261112
MS=${MODELSIM:-/c/altera/13.0sp1/modelsim_ase/win32aloem}
export PYTHONIOENCODING=utf-8
python ../sw/cargo_gen.py
python cargo_test.py --rtl "${1:-12}"
cd build
cp ../../fpga/cargo.hex ../../fpga/cargo_data.hex .
"$MS/vlib.exe" work >/dev/null 2>&1 || true
"$MS/vlog.exe" -quiet +incdir+. ../../rtl/uart_rx.v ../../rtl/uart_tx.v ../../rtl/husky_poll.v ../../rtl/tx_fifo.v \
    ../../rtl/P2_TOP.v "../$P1/rtl/CORE.v" "../$P1/rtl/CONTROLLER.v" ../tb_cargo.v
"$MS/vsim.exe" -c -quiet tb_cargo -do "run -all; quit -f" | grep -E "LEDR|Error|Fatal" || true
python - <<'PY'
import re
strip = lambda t: re.sub(r"^(V\d+) \d+", r"\1 #", t, flags=re.M)
exp, got = open("expect.txt").read(), open("rtl_out.txt", newline="").read()
if strip(exp) == strip(got):
    print(f"RTL == ISS ({len(got)} bytes) PASS")
else:
    e, g = strip(exp).splitlines(), strip(got).splitlines()
    k = next((i for i, (a, b) in enumerate(zip(e, g)) if a != b), min(len(e), len(g)))
    print(f"RTL 출력 불일치 {k}번째 줄: 기대 {e[k:k+1]} / RTL {g[k:k+1]} (기대 {len(e)}줄, RTL {len(g)}줄)")
    raise SystemExit(1)
PY
