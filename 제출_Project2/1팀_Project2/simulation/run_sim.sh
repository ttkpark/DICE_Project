#!/usr/bin/env bash
# 제출 HEX로 기능 검증, 대표 시연 RTL 재생, UART 결과 비교를 연속으로 실행한다.
set -euo pipefail

sim_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
root="$(cd "$sim_dir/.." && pwd)"
build_dir="${BUILD_DIR:-$sim_dir/build}"
python="${PYTHON:-python3}"
iverilog_cmd="${IVERILOG:-iverilog}"
vvp_cmd="${VVP:-vvp}"
mode="${1:-all}"

if [ "$#" -gt 1 ] || { [ "$mode" != all ] && [ "$mode" != --iss-only ]; }; then
    printf '사용법: bash simulation/run_sim.sh [--iss-only]\n' >&2
    exit 2
fi
if ! command -v "$python" >/dev/null; then
    printf 'Python 3 실행 파일(%s)이 필요합니다.\n' "$python" >&2
    exit 1
fi
if [ "$mode" != --iss-only ] && { ! command -v "$iverilog_cmd" >/dev/null || ! command -v "$vvp_cmd" >/dev/null; }; then
    printf 'RTL 비교에는 Icarus Verilog(iverilog, vvp)가 필요합니다.\n' >&2
    exit 1
fi

mkdir -p "$build_dir"
build_dir="$(cd "$build_dir" && pwd)"
printf '[1/3] ISS 기능 검증\n'
"$python" -u -B "$sim_dir/cargo_test.py" --build-dir "$build_dir" | tee "$build_dir/iss.log"
printf '[2/3] 무작위 초기 배치 24건 검증\n'
"$python" -u -B "$sim_dir/random_layout_audit.py" | tee "$build_dir/random.log"
if [ "$mode" = --iss-only ]; then
    printf 'ISS 검증 완료. 결과 폴더: %s\n' "$build_dir"
    exit 0
fi

printf '[3/3] RTL 실행 및 ISS 출력 비교\n'
cp "$root/board/cargo.hex" "$root/board/cargo_data.hex" "$build_dir/"
rtl="$root/source/rtl"
cd "$build_dir"
"$iverilog_cmd" -g2012 -I "$build_dir" -s tb_cargo -o rtl_sim.vvp "$rtl/"*.v "$sim_dir/tb_cargo.v"
"$vvp_cmd" rtl_sim.vvp | tee rtl_sim.log
"$python" -u -B "$sim_dir/cargo_test.py" --build-dir "$build_dir" --compare-rtl | tee compare.log
printf '전체 검증 PASS. 결과 폴더: %s\n' "$build_dir"
