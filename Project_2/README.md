# 스마트 화물 적재·인계 시스템

경희대학교 EE362 Project 2 · 1팀

HuskyLens가 AprilTag ID와 화면 좌표를 읽고, DE2 FPGA에서 구동되는 RISC-V가 5×5 화물칸의 배치와 배송 순서를 바탕으로 적재, 재배치, 하차와 인계를 판단한다. 노트북 대시보드는 배송 리스트를 전송하고 보드의 판단을 화면과 음성으로 안내한다.

## 서버에서 검증하기

Python 3, Bash, Icarus Verilog(`iverilog`, `vvp`)가 필요하다. `Project_2/`에서 다음 한 줄을 실행한다.

```bash
bash sim/run_sim.sh
```

스크립트는 저장소의 프로그램·데이터 HEX를 사용해 ISS 기능 검증을 실행한다. 이어서 같은 대표 시연 입력을 Verilog 테스트벤치에 넣고, UART 출력에서 판단 사이클 수를 제외한 결과를 ISS와 비교한다. 성공하면 배송 리스트, 태그 좌표, 무작위 배치 검사 결과에 이어 `RTL == ISS`와 `전체 검증 PASS`가 출력된다. `sim/build/`에 기대 출력(`expect.txt`), RTL 출력(`rtl_out.txt`), 비교 결과(`compare.log`)가 생성된다. 서버 검증에는 DE2, HuskyLens, Chrome, Quartus가 필요하지 않다. 검증에서 배송 리스트 53/53, 태그 좌표 176/176, 무작위 배치 24/24를 통과했고, 대표 시연의 UART 출력 359줄이 일치했다.

## 실물 실행

1. Quartus Programmer에서 [P2.sof](fpga/P2.sof)를 DE2에 올린다. 보드의 `SW0`은 내린다. HuskyLens를 **Tag Recognition**과 **UART 9600 bps**로 설정하고 태그 ID 1~8을 등록한다. 센서 TX → DE2 D25, 센서 RX ← DE2 J22, GND 공통이다.
2. DE2의 RS-232와 노트북을 USB 시리얼 어댑터로 연결한다. Chrome 또는 Edge에서 [dashboard.html](host/dashboard.html)을 열고 **보드 연결**로 포트를 고른다. 보드 연결 속도는 115200 bps다.
3. **시연 리스트 → 보드에 주입**을 누르고 **배송 리스트 적용 확인**을 본다. 보드 응답 `JABXC,311`은 A를 인계한 뒤 P를 픽업하고 **A → B → X → P → C** 순서로 인계하는 설정이다. 적재·재배치의 세부 조작은 [발표자료 마지막 장](presentation/1팀_발표자료.pptx)을 참고한다.
4. **KEY2**는 출발 신호, **KEY1**은 확인대에 놓은 현재 배송 화물의 인계 확인이다. **KEY0**은 보드 리셋이다. **SW0**은 올리면 RISC-V를 리셋 상태에 두고 내리면 프로그램을 처음부터 실행한다.

[실물 시연 로그](host/live_log_20261207.txt)는 DE2에서 수집한 원문이다. 로그 재생으로 볼 수 있으며, `JABXC,311` 뒤에 이번 배송이 시작된다. `OABXPC`는 배송 순서, `SF-5510`과 `EF`는 5/5건 완료를 나타낸다.

## 폴더 구성

| 위치 | 내용 |
|---|---|
| `presentation/` | 1팀 발표자료와 발표자 노트 |
| `fpga/` | 보드에 올리는 최종 SOF, Quartus 프로젝트·핀·타이밍 설정, 프로그램/데이터 HEX |
| `rtl/` | DE2 최상위 RTL과 UART·카메라 인터페이스. CORE와 CONTROLLER는 같은 저장소의 Project 1에서 가져온다. |
| `sw/` | RISC-V 어셈블리와 프로그램·초기 메모리 생성기 |
| `sim/` | ISS 검사, 모의 태그와 버튼 입력, RTL 테스트벤치, 통합 실행 스크립트 |
| `host/` | 대시보드, [시리얼 규격](host/PROTOCOL.md), 실물·모의 시연 로그 |
| `apriltag/`, `truck/` | 모형 재제작용 인쇄 자료 |

FPGA를 다시 합성할 때는 Cyclone II `EP2C35F672C6`을 지원하는 Quartus II 13.0 SP1에서 `fpga/P2.qpf`를 열거나, `fpga/`에서 `quartus_sh --flow compile P2`를 실행한다. 두 HEX는 Quartus와 시뮬레이션이 공통으로 읽는 초기 메모리 이미지다. 검증은 이 파일들을 직접 실행한다.

펌웨어 설정이나 초기 메모리를 변경한 경우 `python3 sw/cargo_gen.py`로 어셈블리와 HEX를 생성한다. 검증용 화물 형상과 보정값은 `sim/test_layout.py`에서 확인할 수 있다.

[설계안](설계안.md) · [장치별 역할과 기여도](README_역할분담.md) · [현장 시연 조작표](시연_시나리오.md)
