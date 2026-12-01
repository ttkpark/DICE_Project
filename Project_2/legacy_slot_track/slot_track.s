# slot_track.s - 택배박스 위치 추적 (RISC-V 가 맡는 판단 전부)
# P1 CORE 의 8개 명령만 사용: add sub and addi lw sw beq jal  (jalr 없음 -> 서브루틴 없이 펼쳐 씀)
#
# 매 HuskyLens 프레임마다
#   1) 태그마다 화면 좌표 (x, y) -> 칸 번호 slot = 열(0..3) + 4*행(0..1)
#   2) 이번 프레임 지도 NEW[slot] = 태그 ID
#   3) 확정 지도 MAP 과 다르면 CNT[slot]++, 같으면 CNT=0.  CNT 가 K 가 되면 확정
#      (태그가 한 프레임 놓쳐도 빠짐으로 보지 않음)
#   4) 확정될 때 OUT(옛 ID) / IN(새 ID) 이벤트를 EVENT 포트로 보냄
#   5) HEX 숫자 s = MAP[s], LEDR = 점유 비트맵
#
# 비교 x >= T 는  ((x - T) & 0xFFFFF800) == 0  로 판정 (|x - T| < 2048 이면 정확, 좌표는 0..319)
#
# DMEM: MAP 0..28, NEW 32..60, CNT 64..92 (byte 주소)
# MMIO: SEQ -2048, COUNT -2044, BLOCK -1792+16i (ID, X, Y, W), HEX -1024+4s, LEDR -960, EVENT -952

# ---------------- 보정값: 카메라 설치 후 여기만 고치면 됨 ----------------
start:
addi x21,x0,80      # 열 경계 1 (x 픽셀)
addi x22,x0,160     # 열 경계 2
addi x23,x0,240     # 열 경계 3
addi x24,x0,120     # 행 경계   (y 픽셀)
addi x25,x0,3       # K: 같은 변화가 K 프레임 연속이어야 확정
# ------------------------------------------------------------------------
addi x20,x0,-2048   # 부호 마스크 0xFFFFF800
addi x10,x0,0       # MAP, NEW, CNT 비우기 (RISC-V 만 리셋했다 풀어도 처음부터 다시 셈)
addi x11,x0,32
clr:
sw x0,0(x10)
sw x0,32(x10)
sw x0,64(x10)
addi x10,x10,4
beq x10,x11,clr_done
jal x0,clr
clr_done:
lw x26,-2048(x0)    # 마지막으로 처리한 SEQ

wait:
lw x1,-2048(x0)
beq x1,x26,wait
add x26,x1,x0

# ---------------- 1) 2) 이번 프레임 지도 NEW ----------------
sw x0,32(x0)
sw x0,36(x0)
sw x0,40(x0)
sw x0,44(x0)
sw x0,48(x0)
sw x0,52(x0)
sw x0,56(x0)
sw x0,60(x0)
lw x2,-2044(x0)     # 블록 수
addi x3,x0,-1792    # 블록 0 주소
blk:
beq x2,x0,cmp
lw x4,0(x3)         # ID
lw x5,4(x3)         # X
lw x6,8(x3)         # Y
addi x7,x0,0        # 열
sub x8,x5,x21
and x8,x8,x20
beq x8,x0,col1
jal x0,col_done
col1:
addi x7,x0,1
sub x8,x5,x22
and x8,x8,x20
beq x8,x0,col2
jal x0,col_done
col2:
addi x7,x0,2
sub x8,x5,x23
and x8,x8,x20
beq x8,x0,col3
jal x0,col_done
col3:
addi x7,x0,3
col_done:
sub x8,x6,x24
and x8,x8,x20
beq x8,x0,row1
jal x0,row_done
row1:
addi x7,x7,4
row_done:
add x7,x7,x7        # slot * 4 = byte 오프셋
add x7,x7,x7
addi x9,x0,15       # ID 는 4비트(1..15)만 씀
and x4,x4,x9
sw x4,32(x7)        # NEW[slot] = ID (같은 칸에 둘이면 나중 것)
addi x3,x3,16
addi x2,x2,-1
jal x0,blk

# ---------------- 3) 4) 5) 확정 지도 MAP 갱신과 출력 ----------------
cmp:
addi x10,x0,0       # slot * 4
addi x11,x0,32
addi x12,x0,1       # LEDR 비트
addi x13,x0,0       # LEDR 누적
addi x19,x0,0       # slot 번호
slot:
lw x14,0(x10)       # MAP[slot]
lw x15,32(x10)      # NEW[slot]
beq x14,x15,same
lw x16,64(x10)
addi x16,x16,1
beq x16,x25,commit
sw x16,64(x10)
jal x0,show
same:
sw x0,64(x10)
jal x0,show
commit:
sw x0,64(x10)
sw x15,0(x10)
beq x14,x0,ev_in    # 옛 ID 가 있었으면 OUT
add x17,x14,x14     # EVENT = 0x200 + ID*16 + slot
add x17,x17,x17
add x17,x17,x17
add x17,x17,x17
add x17,x17,x19
addi x17,x17,512
sw x17,-952(x0)
ev_in:
beq x15,x0,ev_done  # 새 ID 가 있으면 IN
add x17,x15,x15     # EVENT = 0x100 + ID*16 + slot
add x17,x17,x17
add x17,x17,x17
add x17,x17,x17
add x17,x17,x19
addi x17,x17,256
sw x17,-952(x0)
ev_done:
add x14,x15,x0
show:
sw x14,-1024(x10)   # HEX[slot] = 확정 ID
beq x14,x0,no_led
add x13,x13,x12
no_led:
add x12,x12,x12
addi x19,x19,1
addi x10,x10,4
beq x10,x11,frame_done
jal x0,slot
frame_done:
sw x13,-960(x0)     # LEDR
jal x0,wait
