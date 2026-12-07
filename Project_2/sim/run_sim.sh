#!/usr/bin/env bash
# 저장된 HEX를 읽어 ISS 기능 검증, 무작위 배치 검사와 RTL 대조를 실행한다.
set -euo pipefail

sim_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
project="$(cd "$sim_dir/.." && pwd)"
core="$project/../Project_1/Project1_R1p7_Update_20261112/rtl"
build_dir="${BUILD_DIR:-$sim_dir/build}"
python="${PYTHON:-python3}"
mode="${1:---demo}"
export PYTHONIOENCODING=utf-8

if [[ $# -gt 1 ]] || ! [[ "$mode" == --iss-only || "$mode" == --demo || "$mode" =~ ^[1-9][0-9]*$ ]]; then
    printf '사용법: bash sim/run_sim.sh [--demo | --iss-only | RTL 프레임 수]\n' >&2
    exit 2
fi

mkdir -p "$build_dir"
build_dir="$(cd "$build_dir" && pwd)"
iss_args=(--build-dir "$build_dir")
compare_args=(--build-dir "$build_dir" --compare-rtl)
if [[ "$mode" =~ ^[1-9][0-9]*$ ]]; then
    iss_args+=(--rtl "$mode")
    compare_args+=(--partial)
fi
printf '[1/3] ISS 기능 검증\n'
"$python" -u -B "$sim_dir/cargo_test.py" "${iss_args[@]}" | tee "$build_dir/iss.log"
printf '[2/3] 무작위 초기 배치 24건 검증\n'
"$python" -u -B "$sim_dir/random_layout_audit.py" | tee "$build_dir/random.log"
if [[ "$mode" == --iss-only ]]; then
    printf 'ISS 검증 완료. 결과 폴더: %s\n' "$build_dir"
    exit 0
fi

printf '[3/3] RTL 실행 및 ISS 출력 비교\n'
cp "$project/fpga/cargo.hex" "$project/fpga/cargo_data.hex" "$build_dir/"
sources=("$project/rtl/"*.v "$core/CORE.v" "$core/CONTROLLER.v" "$sim_dir/tb_cargo.v")
cd "$build_dir"
rm -f rtl_out.txt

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
    "$vlog" -quiet -sv +incdir+. "${sources[@]}"
    "$vsim" -c -quiet -onfinish stop tb_cargo \
        -do 'onerror {quit -f -code 1}; run -all; quit -f' 2>&1 | tee rtl_sim.log
fi

"$python" -u -B "$sim_dir/cargo_test.py" "${compare_args[@]}" | tee compare.log
printf '전체 검증 PASS. 결과 폴더: %s\n' "$build_dir"
