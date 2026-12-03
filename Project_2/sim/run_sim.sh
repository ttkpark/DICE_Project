#!/usr/bin/env bash
# 생성 -> ISS 검사 -> RTL 시리얼 출력 비교 (V 줄 사이클 수는 제외)
#   bash sim/run_sim.sh [RTL 프레임 수, 기본 12]
#   bash sim/run_sim.sh --demo
#   bash sim/run_sim.sh --iss-only
# PYTHON으로 Python 경로, MODELSIM으로 ModelSim 실행 파일 디렉터리 지정 가능
set -euo pipefail
cd "$(dirname "$0")"
P1="$(pwd)/../../Project_1/Project1_R1p7_Update_20261112"
if [[ -z ${PYTHON:-} ]]; then
    if command -v python3 >/dev/null; then PYTHON=python3; else PYTHON=python; fi
fi
mode=${1:-12}
if [[ $# -gt 1 ]] || ! [[ "$mode" == --iss-only || "$mode" == --demo || "$mode" =~ ^[1-9][0-9]*$ ]]; then
    printf '사용법: bash sim/run_sim.sh [RTL 프레임 수 | --demo | --iss-only]\n' >&2
    exit 2
fi
if [[ ! -f "$P1/tools/rv32i_assembler.py" ]]; then
    printf 'Project_1 소스가 필요합니다. Project_1과 Project_2를 같은 저장소에 두세요.\n' >&2
    exit 1
fi

export PYTHONIOENCODING=utf-8
"$PYTHON" ../sw/cargo_gen.py
case "$mode" in
    --iss-only) "$PYTHON" cargo_test.py; exit ;;
    --demo) "$PYTHON" cargo_test.py --rtl-demo ;;
    *) "$PYTHON" cargo_test.py --rtl "$mode" ;;
esac
cd build
cp ../../fpga/cargo.hex ../../fpga/cargo_data.hex .
rm -f rtl_out.txt
sources=(../../rtl/uart_rx.v ../../rtl/uart_tx.v ../../rtl/husky_poll.v ../../rtl/tx_fifo.v ../../rtl/cal_rx.v
    ../../rtl/P2_TOP.v "$P1/rtl/CORE.v" "$P1/rtl/CONTROLLER.v" ../tb_cargo.v)

modelsim_tool() {
    local name=$1
    if [[ -n ${MODELSIM:-} ]]; then
        local path="$MODELSIM/$name"
        if [[ -x "$path" && -f "$path" ]]; then
            printf '%s\n' "$path"
        elif [[ -x "$path.exe" && -f "$path.exe" ]]; then
            printf '%s\n' "$path.exe"
        else
            return 1
        fi
    else
        command -v "$name"
    fi
}

if [[ -z ${MODELSIM:-} ]] && command -v iverilog >/dev/null && command -v vvp >/dev/null; then
    iverilog -g2012 -I. -s tb_cargo -o rtl_sim.vvp "${sources[@]}"
    vvp rtl_sim.vvp 2>&1 | tee rtl_sim.log
else
    windows_modelsim=/c/altera/13.0sp1/modelsim_ase/win32aloem
    if [[ -z ${MODELSIM:-} && -x "$windows_modelsim/vsim.exe" ]]; then
        MODELSIM=$windows_modelsim
    fi
    if ! vlib=$(modelsim_tool vlib) || ! vlog=$(modelsim_tool vlog) || ! vsim=$(modelsim_tool vsim); then
        printf 'RTL 시뮬레이터가 필요합니다. Icarus Verilog를 PATH에 두거나 MODELSIM 디렉터리를 지정하세요. ISS만 검사하려면 --iss-only를 사용하세요.\n' >&2
        exit 1
    fi
    if [[ ! -d work ]]; then
        "$vlib" work
    fi
    "$vlog" -quiet +incdir+. "${sources[@]}"
    "$vsim" -c -quiet -onfinish stop tb_cargo \
        -do 'onerror {quit -f -code 1}; run -all; quit -f' 2>&1 | tee rtl_sim.log
fi

if [[ ! -s rtl_out.txt ]]; then
    printf 'RTL 시뮬레이션에서 시리얼 출력이 생성되지 않았습니다.\n' >&2
    exit 1
fi
"$PYTHON" - <<'PY'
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
