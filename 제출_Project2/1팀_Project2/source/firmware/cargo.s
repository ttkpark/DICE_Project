# cargo.s - 스마트 화물 적재·인계 펌웨어 (cargo_gen.py 가 만든 파일, 직접 고치지 말 것)
# P1 CORE 8개 명령만: add sub and addi lw sw beq jal
start:
    lw x31,4(x0)
    addi x1,x0,652
    addi x2,x0,1488
clr_1:
    sw x0,0(x1)
    addi x1,x1,4
    beq x1,x2,ne_2
    jal x0,clr_1
ne_2:
# 배송 리스트(JOBN, JOBO) -> 배송 순서 ORDER, 이번 배송 화물 INJOB
    lw x1,620(x0)
    sw x1,832(x0)
    lw x1,624(x0)
    sw x1,836(x0)
    lw x1,628(x0)
    sw x1,840(x0)
    lw x1,632(x0)
    sw x1,844(x0)
    lw x1,636(x0)
    sw x1,848(x0)
    addi x2,x0,0
    lw x3,616(x0)
    add x3,x3,x3
    add x3,x3,x3
    addi x6,x0,1
job_3:
    beq x2,x3,jobd_4
    lw x4,832(x2)
    add x4,x4,x4
    add x4,x4,x4
    sw x6,772(x4)
    addi x2,x2,4
    jal x0,job_3
jobd_4:
    lw x1,616(x0)
    sw x1,852(x0)
    lw x1,-2020(x0)
    sw x1,1176(x0)
    lw x1,-2048(x0)
    sw x1,860(x0)
    lw x1,-2036(x0)
    sw x1,864(x0)
    lw x1,-2032(x0)
    sw x1,868(x0)
btw_5:
    lw x1,-2024(x0)
    beq x1,x0,ne_6
    jal x0,btw_5
ne_6:
    addi x13,x0,73
    sw x13,-948(x0)
    addi x13,x0,67
    sw x13,-948(x0)
    addi x13,x0,65
    sw x13,-948(x0)
    addi x13,x0,82
    sw x13,-948(x0)
    addi x13,x0,71
    sw x13,-948(x0)
    addi x13,x0,79
    sw x13,-948(x0)
    addi x13,x0,32
    sw x13,-948(x0)
    addi x13,x0,70
    sw x13,-948(x0)
    addi x13,x0,73
    sw x13,-948(x0)
    addi x13,x0,84
    sw x13,-948(x0)
    addi x13,x0,10
    sw x13,-948(x0)
# J: 지금 배송 리스트 (순서 글자, P 끼울 위치, 픽업 허용)
    addi x13,x0,74
    sw x13,-948(x0)
    addi x2,x0,0
jp_7:
    beq x2,x3,jpd_8
    lw x4,832(x2)
    add x4,x4,x4
    add x4,x4,x4
    lw x5,224(x4)
    sw x5,-948(x0)
    addi x2,x2,4
    jal x0,jp_7
jpd_8:
    addi x13,x0,44
    sw x13,-948(x0)
    lw x4,640(x0)
    addi x4,x4,48
    sw x4,-948(x0)
    lw x4,644(x0)
    addi x4,x4,48
    sw x4,-948(x0)
    lw x4,648(x0)
    addi x4,x4,48
    sw x4,-948(x0)
    addi x13,x0,10
    sw x13,-948(x0)
    addi x1,x0,1
    sw x1,1180(x0)
wait:
    lw x1,-2040(x0)
# 카메라 오류 때 배치는 보존하고 관측 확정과 버튼 입력을 다시 시작
    beq x1,x0,wait_frame
    lw x2,1184(x0)
    beq x2,x0,ne_9
    jal x0,wait
ne_9:
    sw x1,1184(x0)
    sw x0,672(x0)
    sw x0,712(x0)
    sw x0,692(x0)
    sw x0,676(x0)
    sw x0,716(x0)
    sw x0,696(x0)
    sw x0,680(x0)
    sw x0,720(x0)
    sw x0,700(x0)
    sw x0,684(x0)
    sw x0,724(x0)
    sw x0,704(x0)
    sw x0,688(x0)
    sw x0,728(x0)
    sw x0,708(x0)
    lw x1,8(x0)
    sw x1,-960(x0)
    sw x0,-956(x0)
    addi x13,x0,88
    sw x13,-948(x0)
    addi x13,x0,10
    sw x13,-948(x0)
    jal x0,wait
wait_frame:
    lw x1,-2048(x0)
    lw x2,860(x0)
    beq x1,x2,wait
# 시퀀스가 일정한 스냅샷만 사용. 판정과 원좌표 출력이 같은 프레임을 읽음.
    lw x4,-2044(x0)
    sw x4,1188(x0)
    addi x5,x0,1192
    addi x6,x0,-1792
snapshot:
    beq x4,x0,snapshot_done
    lw x7,0(x6)
    sw x7,0(x5)
    lw x7,4(x6)
    sw x7,4(x5)
    lw x7,8(x6)
    sw x7,8(x5)
    addi x5,x5,16
    addi x6,x6,16
    addi x4,x4,-1
    jal x0,snapshot
snapshot_done:
    lw x2,-2048(x0)
    beq x1,x2,ne_10
    jal x0,wait
ne_10:
    lw x2,-2040(x0)
    beq x2,x0,ne_11
    jal x0,wait
ne_11:
    sw x1,860(x0)
    lw x2,1184(x0)
    beq x2,x0,frame_ready
    lw x2,-2036(x0)
    sw x2,864(x0)
    lw x2,-2032(x0)
    sw x2,868(x0)
    sw x0,1184(x0)
frame_ready:
# PC 값(cal_rx)이 새로 오면: K = 경계 표 QB, QC, CALX 로 복사 / J = 배송 리스트 검사 후 새 배송 시작
    lw x1,-2020(x0)
    lw x2,1176(x0)
    beq x1,x2,cal_12
    sw x1,1176(x0)
    lw x1,-2016(x0)
    addi x2,x0,74
    beq x1,x2,jobin_13
    lw x2,-1664(x0)
    sw x2,56(x0)
    lw x2,-1660(x0)
    sw x2,60(x0)
    lw x2,-1656(x0)
    sw x2,64(x0)
    lw x2,-1652(x0)
    sw x2,68(x0)
    lw x2,-1648(x0)
    sw x2,72(x0)
    lw x2,-1644(x0)
    sw x2,76(x0)
    lw x2,-1640(x0)
    sw x2,80(x0)
    lw x2,-1636(x0)
    sw x2,84(x0)
    lw x2,-1632(x0)
    sw x2,88(x0)
    lw x2,-1628(x0)
    sw x2,92(x0)
    lw x2,-1624(x0)
    sw x2,96(x0)
    lw x2,-1620(x0)
    sw x2,100(x0)
    lw x2,-1616(x0)
    sw x2,104(x0)
    lw x2,-1612(x0)
    sw x2,108(x0)
    lw x2,-1608(x0)
    sw x2,112(x0)
    lw x2,-1604(x0)
    sw x2,116(x0)
    lw x2,-1600(x0)
    sw x2,120(x0)
    lw x2,-1596(x0)
    sw x2,124(x0)
    lw x2,-1592(x0)
    sw x2,128(x0)
    lw x2,-1588(x0)
    sw x2,132(x0)
    lw x2,-1584(x0)
    sw x2,136(x0)
    lw x2,-1580(x0)
    sw x2,140(x0)
    lw x2,-1576(x0)
    sw x2,144(x0)
    lw x2,-1572(x0)
    sw x2,148(x0)
    lw x2,-1568(x0)
    sw x2,152(x0)
    lw x2,-1564(x0)
    sw x2,156(x0)
    lw x2,-1560(x0)
    sw x2,160(x0)
    addi x1,x0,1
    sw x1,1180(x0)
    jal x0,cal_12
jobin_13:
# J 검사: 화물 수 1..NP, 화물 번호 0..NP-1 중복 없음, PINS 0..NP, PALLOW 0/1, PSTOP 0..NP. 틀리면 무시(지금 배송 유지)
    lw x1,-1664(x0)
    beq x1,x0,cal_12
    addi x2,x0,5
    sub x3,x2,x1
    and x3,x3,x31
    beq x3,x0,ne_14
    jal x0,cal_12
ne_14:
    sw x0,1424(x0)
    sw x0,1428(x0)
    sw x0,1432(x0)
    sw x0,1436(x0)
    sw x0,1440(x0)
    addi x2,x0,0
    add x3,x1,x1
    add x3,x3,x3
    addi x6,x0,1
    addi x7,x0,4
jv_15:
    beq x2,x3,jvd_16
    lw x4,-1660(x2)
    sub x5,x7,x4
    and x5,x5,x31
    beq x5,x0,ne_17
    jal x0,cal_12
ne_17:
    add x4,x4,x4
    add x4,x4,x4
    lw x5,1424(x4)
    beq x5,x0,ne_18
    jal x0,cal_12
ne_18:
    sw x6,1424(x4)
    addi x2,x2,4
    jal x0,jv_15
jvd_16:
    lw x4,-1640(x0)
    addi x5,x0,5
    sub x2,x5,x4
    and x2,x2,x31
    beq x2,x0,ne_19
    jal x0,cal_12
ne_19:
    lw x4,-1636(x0)
    sub x2,x6,x4
    and x2,x2,x31
    beq x2,x0,ne_20
    jal x0,cal_12
ne_20:
    lw x4,-1632(x0)
    addi x5,x0,5
    sub x2,x5,x4
    and x2,x2,x31
    beq x2,x0,ne_21
    jal x0,cal_12
ne_21:
    sw x1,616(x0)
    lw x2,-1660(x0)
    sw x2,620(x0)
    lw x2,-1656(x0)
    sw x2,624(x0)
    lw x2,-1652(x0)
    sw x2,628(x0)
    lw x2,-1648(x0)
    sw x2,632(x0)
    lw x2,-1644(x0)
    sw x2,636(x0)
    lw x2,-1640(x0)
    sw x2,640(x0)
    lw x2,-1636(x0)
    sw x2,644(x0)
    lw x2,-1632(x0)
    sw x2,648(x0)
    jal x0,start
cal_12:
    lw x1,-2028(x0)
    sw x1,1072(x0)
    sw x0,1420(x0)
# ---- 1) 인식: 태그 -> 화물, 화면 좌표 -> 격자 칸 / 확인대 ----
    sw x0,652(x0)
    sw x0,880(x0)
    sw x0,960(x0)
    sw x0,656(x0)
    sw x0,884(x0)
    sw x0,964(x0)
    sw x0,660(x0)
    sw x0,888(x0)
    sw x0,968(x0)
    sw x0,664(x0)
    sw x0,892(x0)
    sw x0,972(x0)
    sw x0,668(x0)
    sw x0,896(x0)
    sw x0,976(x0)
    lw x2,1188(x0)
    addi x3,x0,1192
blk:
    beq x2,x0,blk_done
    lw x4,0(x3)
    lw x5,4(x3)
    lw x6,8(x3)
    addi x7,x0,-16
    and x7,x4,x7
    beq x7,x0,ne_22
    jal x0,blk_next
ne_22:
    add x7,x4,x4
    add x7,x7,x7
    lw x7,284(x7)
    beq x7,x0,blk_next
    addi x30,x0,0
    addi x12,x0,16
    sub x13,x7,x12
    and x13,x13,x31
    beq x13,x0,ne_24
    jal x0,sec_23
ne_24:
    addi x30,x0,1
    addi x7,x7,-15
sec_23:
    addi x7,x7,-1
    add x29,x7,x7
    add x29,x29,x29
    lw x28,164(x29)
# 확인대: 태그가 화물칸 오른쪽 끝(XB5)보다 오른쪽에서 보이면 칸·높이와 상관없이 확인대 (태그 하나만 보여도)
    lw x8,100(x0)
    sub x10,x5,x8
    and x10,x10,x31
    beq x10,x0,blk_pad
    lw x8,0(x28)
    sub x9,x6,x8
    and x9,x9,x31
    beq x9,x0,ne_25
    jal x0,blk_next
ne_25:
    lw x8,20(x28)
    sub x9,x6,x8
    and x9,x9,x31
    beq x9,x0,blk_next
    addi x9,x0,0
    lw x8,4(x28)
    sub x10,x6,x8
    and x10,x10,x31
    beq x10,x0,ne_27
    jal x0,row_26
ne_27:
    addi x9,x9,1
row_26:
    lw x8,8(x28)
    sub x10,x6,x8
    and x10,x10,x31
    beq x10,x0,ne_29
    jal x0,row_28
ne_29:
    addi x9,x9,1
row_28:
    lw x8,12(x28)
    sub x10,x6,x8
    and x10,x10,x31
    beq x10,x0,ne_31
    jal x0,row_30
ne_31:
    addi x9,x9,1
row_30:
    lw x8,16(x28)
    sub x10,x6,x8
    and x10,x10,x31
    beq x10,x0,ne_33
    jal x0,row_32
ne_33:
    addi x9,x9,1
row_32:
    lw x8,24(x28)
    sub x10,x5,x8
    and x10,x10,x31
    beq x10,x0,ne_34
    jal x0,blk_next
ne_34:
    addi x10,x0,0
    lw x8,28(x28)
    sub x11,x5,x8
    and x11,x11,x31
    beq x11,x0,ne_36
    jal x0,col_35
ne_36:
    addi x10,x10,1
col_35:
    lw x8,32(x28)
    sub x11,x5,x8
    and x11,x11,x31
    beq x11,x0,ne_38
    jal x0,col_37
ne_38:
    addi x10,x10,1
col_37:
    lw x8,36(x28)
    sub x11,x5,x8
    and x11,x11,x31
    beq x11,x0,ne_40
    jal x0,col_39
ne_40:
    addi x10,x10,1
col_39:
    lw x8,40(x28)
    sub x11,x5,x8
    and x11,x11,x31
    beq x11,x0,ne_42
    jal x0,col_41
ne_42:
    addi x10,x10,1
col_41:
    addi x12,x0,1
    add x11,x9,x9
    add x11,x11,x11
    add x11,x11,x9
    add x11,x11,x10
    beq x30,x0,blk_prim
    sw x9,980(x29)
    sw x10,1000(x29)
    sw x12,960(x29)
    jal x0,blk_next
blk_prim:
    lw x13,184(x29)
    beq x13,x0,blk_single
    sw x9,900(x29)
    sw x10,920(x29)
    sw x11,940(x29)
    sw x12,880(x29)
    jal x0,blk_next
blk_single:
    lw x12,556(x29)
    add x11,x11,x11
    add x11,x11,x11
    add x12,x12,x11
    lw x12,0(x12)
    beq x12,x0,blk_next
    sw x12,652(x29)
    jal x0,blk_next
blk_pad:
    addi x12,x0,1
    sw x12,652(x29)
blk_next:
    addi x3,x3,16
    addi x2,x2,-1
    jal x0,blk
blk_done:
# 태그 2개 화물: 두 태그가 모두 화물칸이면 상대 위치로 회전 판별 (확인대 태그가 있으면 위에서 이미 확인대)
    lw x1,884(x0)
    beq x1,x0,xd_43
    lw x6,964(x0)
    beq x1,x6,ne_44
    jal x0,xd_43
ne_44:
    lw x1,984(x0)
    lw x2,904(x0)
    sub x1,x1,x2
    addi x1,x1,2
    lw x3,1004(x0)
    lw x2,924(x0)
    sub x3,x3,x2
    addi x3,x3,2
    addi x4,x0,5
    sub x5,x1,x0
    and x5,x5,x31
    beq x5,x0,ne_45
    jal x0,xd_43
ne_45:
    sub x5,x1,x4
    and x5,x5,x31
    beq x5,x0,xd_43
    sub x5,x3,x0
    and x5,x5,x31
    beq x5,x0,ne_46
    jal x0,xd_43
ne_46:
    sub x5,x3,x4
    and x5,x5,x31
    beq x5,x0,xd_43
    add x2,x1,x1
    add x2,x2,x2
    add x2,x2,x1
    add x2,x2,x3
    add x2,x2,x2
    add x2,x2,x2
    lw x3,208(x0)
    add x2,x2,x3
    lw x2,0(x2)
    beq x2,x0,xd_43
    addi x2,x2,-1
    lw x3,560(x0)
    add x2,x2,x3
    lw x3,944(x0)
    add x3,x3,x3
    add x3,x3,x3
    add x2,x2,x3
    lw x2,0(x2)
    beq x2,x0,xd_43
    sw x2,656(x0)
xd_43:
    lw x1,888(x0)
    beq x1,x0,xd_47
    lw x6,968(x0)
    beq x1,x6,ne_48
    jal x0,xd_47
ne_48:
    lw x1,988(x0)
    lw x2,908(x0)
    sub x1,x1,x2
    addi x1,x1,2
    lw x3,1008(x0)
    lw x2,928(x0)
    sub x3,x3,x2
    addi x3,x3,2
    addi x4,x0,5
    sub x5,x1,x0
    and x5,x5,x31
    beq x5,x0,ne_49
    jal x0,xd_47
ne_49:
    sub x5,x1,x4
    and x5,x5,x31
    beq x5,x0,xd_47
    sub x5,x3,x0
    and x5,x5,x31
    beq x5,x0,ne_50
    jal x0,xd_47
ne_50:
    sub x5,x3,x4
    and x5,x5,x31
    beq x5,x0,xd_47
    add x2,x1,x1
    add x2,x2,x2
    add x2,x2,x1
    add x2,x2,x3
    add x2,x2,x2
    add x2,x2,x2
    lw x3,212(x0)
    add x2,x2,x3
    lw x2,0(x2)
    beq x2,x0,xd_47
    addi x2,x2,-1
    lw x3,564(x0)
    add x2,x2,x3
    lw x3,948(x0)
    add x3,x3,x3
    add x3,x3,x3
    add x2,x2,x3
    lw x2,0(x2)
    beq x2,x0,xd_47
    sw x2,660(x0)
xd_47:
    lw x1,892(x0)
    beq x1,x0,xd_51
    lw x6,972(x0)
    beq x1,x6,ne_52
    jal x0,xd_51
ne_52:
    lw x1,992(x0)
    lw x2,912(x0)
    sub x1,x1,x2
    addi x1,x1,2
    lw x3,1012(x0)
    lw x2,932(x0)
    sub x3,x3,x2
    addi x3,x3,2
    addi x4,x0,5
    sub x5,x1,x0
    and x5,x5,x31
    beq x5,x0,ne_53
    jal x0,xd_51
ne_53:
    sub x5,x1,x4
    and x5,x5,x31
    beq x5,x0,xd_51
    sub x5,x3,x0
    and x5,x5,x31
    beq x5,x0,ne_54
    jal x0,xd_51
ne_54:
    sub x5,x3,x4
    and x5,x5,x31
    beq x5,x0,xd_51
    add x2,x1,x1
    add x2,x2,x2
    add x2,x2,x1
    add x2,x2,x3
    add x2,x2,x2
    add x2,x2,x2
    lw x3,216(x0)
    add x2,x2,x3
    lw x2,0(x2)
    beq x2,x0,xd_51
    addi x2,x2,-1
    lw x3,568(x0)
    add x2,x2,x3
    lw x3,952(x0)
    add x3,x3,x3
    add x3,x3,x3
    add x2,x2,x3
    lw x2,0(x2)
    beq x2,x0,xd_51
    sw x2,664(x0)
xd_51:
# ---- 2) 흔들림 거르기: 같은 관측이 K 프레임 연속이면 확정. 못 봄(0)은 하차가 아님 ----
    lw x1,652(x0)
    lw x2,672(x0)
    lw x3,692(x0)
    beq x1,x2,db_55
    sw x1,672(x0)
    addi x3,x0,1
    jal x0,dbc_56
db_55:
    addi x3,x3,1
dbc_56:
    sw x3,692(x0)
    addi x4,x0,2
    sub x5,x3,x4
    and x5,x5,x31
    beq x5,x0,ne_60
    jal x0,dbn_57
ne_60:
    sw x1,712(x0)
dbn_57:
    lw x1,712(x0)
    beq x1,x0,dbk_59
    addi x2,x0,1
    beq x1,x2,ne_61
    jal x0,dba_58
ne_61:
    sw x0,732(x0)
    jal x0,dbk_59
dba_58:
    sw x1,732(x0)
dbk_59:
    lw x1,656(x0)
    lw x2,676(x0)
    lw x3,696(x0)
    beq x1,x2,db_62
    sw x1,676(x0)
    addi x3,x0,1
    jal x0,dbc_63
db_62:
    addi x3,x3,1
dbc_63:
    sw x3,696(x0)
    addi x4,x0,2
    sub x5,x3,x4
    and x5,x5,x31
    beq x5,x0,ne_67
    jal x0,dbn_64
ne_67:
    sw x1,716(x0)
dbn_64:
    lw x1,716(x0)
    beq x1,x0,dbk_66
    addi x2,x0,1
    beq x1,x2,ne_68
    jal x0,dba_65
ne_68:
    sw x0,736(x0)
    jal x0,dbk_66
dba_65:
    sw x1,736(x0)
dbk_66:
    lw x1,660(x0)
    lw x2,680(x0)
    lw x3,700(x0)
    beq x1,x2,db_69
    sw x1,680(x0)
    addi x3,x0,1
    jal x0,dbc_70
db_69:
    addi x3,x3,1
dbc_70:
    sw x3,700(x0)
    addi x4,x0,2
    sub x5,x3,x4
    and x5,x5,x31
    beq x5,x0,ne_74
    jal x0,dbn_71
ne_74:
    sw x1,720(x0)
dbn_71:
    lw x1,720(x0)
    beq x1,x0,dbk_73
    addi x2,x0,1
    beq x1,x2,ne_75
    jal x0,dba_72
ne_75:
    sw x0,740(x0)
    jal x0,dbk_73
dba_72:
    sw x1,740(x0)
dbk_73:
    lw x1,664(x0)
    lw x2,684(x0)
    lw x3,704(x0)
    beq x1,x2,db_76
    sw x1,684(x0)
    addi x3,x0,1
    jal x0,dbc_77
db_76:
    addi x3,x3,1
dbc_77:
    sw x3,704(x0)
    addi x4,x0,2
    sub x5,x3,x4
    and x5,x5,x31
    beq x5,x0,ne_81
    jal x0,dbn_78
ne_81:
    sw x1,724(x0)
dbn_78:
    lw x1,724(x0)
    beq x1,x0,dbk_80
    addi x2,x0,1
    beq x1,x2,ne_82
    jal x0,dba_79
ne_82:
    sw x0,744(x0)
    jal x0,dbk_80
dba_79:
    sw x1,744(x0)
dbk_80:
    lw x1,668(x0)
    lw x2,688(x0)
    lw x3,708(x0)
    beq x1,x2,db_83
    sw x1,688(x0)
    addi x3,x0,1
    jal x0,dbc_84
db_83:
    addi x3,x3,1
dbc_84:
    sw x3,708(x0)
    addi x4,x0,2
    sub x5,x3,x4
    and x5,x5,x31
    beq x5,x0,ne_88
    jal x0,dbn_85
ne_88:
    sw x1,728(x0)
dbn_85:
    lw x1,728(x0)
    beq x1,x0,dbk_87
    addi x2,x0,1
    beq x1,x2,ne_89
    jal x0,dba_86
ne_89:
    sw x0,748(x0)
    jal x0,dbk_87
dba_86:
    sw x1,748(x0)
dbk_87:
# ---- 2b) 넘어가기 금지: 화물은 문 쪽으로 직선으로만 드나든다 ----
# 칸에서 빠지는 화물은 원래 자리의 하차 경로, 칸에 들어가는 화물은 새 자리의 하차 경로가 다른 화물과 겹치면 안 된다.
# 어기면 BADO = 이동 전 위치(1 = 확인대, 그 밖 = 배치 기록)와 J 이벤트. 그 위치로 되돌리면 풀린다.
# LASTNZ = 마지막으로 확정된 위치. 0(부팅 뒤 처음 보임)에서 들어온 것은 검사하지 않는다(출발 전 세팅).
    addi x2,x0,0
jm_90:
    addi x1,x0,20
    beq x2,x1,jmd_92
    lw x3,752(x2)
    beq x3,x0,ne_94
    jal x0,jmn_91
ne_94:
    lw x3,712(x2)
    beq x3,x0,jmn_91
    lw x4,1116(x2)
    sw x3,1116(x2)
    lw x5,1136(x2)
    beq x5,x0,jmo_93
    beq x3,x5,ne_95
    jal x0,jmn_91
ne_95:
    sw x0,1136(x2)
    jal x0,jmn_91
jmo_93:
    beq x4,x0,jmn_91
    beq x4,x3,jmn_91
    addi x6,x0,0
    addi x7,x0,0
jmq_96:
    beq x7,x2,jmqn_97
    lw x8,752(x7)
    beq x8,x0,ne_98
    jal x0,jmqn_97
ne_98:
    lw x8,732(x7)
    beq x8,x0,jmqn_97
    lw x8,0(x8)
    and x9,x6,x8
    add x6,x6,x8
    sub x6,x6,x9
jmqn_97:
    addi x7,x7,4
    addi x8,x0,20
    beq x7,x8,ne_99
    jal x0,jmq_96
ne_99:
    addi x9,x0,1
    addi x10,x0,0
    beq x4,x9,jmx_100
    lw x8,4(x4)
    and x8,x8,x6
    add x10,x10,x8
jmx_100:
    beq x3,x9,jmi_101
    lw x8,4(x3)
    and x8,x8,x6
    add x10,x10,x8
jmi_101:
    beq x10,x0,jmn_91
    sw x4,1136(x2)
    lw x11,1420(x0)
    addi x12,x0,64
    beq x11,x12,ev_102
    addi x12,x0,74
    sw x12,1424(x11)
    lw x12,224(x2)
    sw x12,1428(x11)
    addi x11,x11,8
    sw x11,1420(x0)
ev_102:
jmn_91:
    addi x2,x2,4
    jal x0,jm_90
jmd_92:
# ---- 3) 배송 대상, 현재 적재 상태 검사, 버튼 ----
    addi x1,x0,-1
    sw x1,1020(x0)
    addi x2,x0,0
    lw x3,852(x0)
    add x3,x3,x3
    add x3,x3,x3
ft_103:
    beq x2,x3,ftd_105
    lw x4,832(x2)
    add x4,x4,x4
    add x4,x4,x4
    lw x5,752(x4)
    beq x5,x0,ftf_104
    addi x2,x2,4
    jal x0,ft_103
ftf_104:
    sw x4,1020(x0)
    sw x2,1024(x0)
ftd_105:
    addi x27,x0,1
    addi x20,x0,0
    lw x21,732(x0)
    beq x21,x0,occ_111
    lw x22,752(x0)
    beq x22,x0,ne_112
    jal x0,occ_111
ne_112:
    lw x22,0(x21)
    and x23,x20,x22
    beq x23,x0,ne_113
    jal x0,ckf_109
ne_113:
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_111:
    lw x21,736(x0)
    beq x21,x0,occ_114
    lw x22,756(x0)
    beq x22,x0,ne_115
    jal x0,occ_114
ne_115:
    lw x22,0(x21)
    and x23,x20,x22
    beq x23,x0,ne_116
    jal x0,ckf_109
ne_116:
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_114:
    lw x21,740(x0)
    beq x21,x0,occ_117
    lw x22,760(x0)
    beq x22,x0,ne_118
    jal x0,occ_117
ne_118:
    lw x22,0(x21)
    and x23,x20,x22
    beq x23,x0,ne_119
    jal x0,ckf_109
ne_119:
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_117:
    lw x21,744(x0)
    beq x21,x0,occ_120
    lw x22,764(x0)
    beq x22,x0,ne_121
    jal x0,occ_120
ne_121:
    lw x22,0(x21)
    and x23,x20,x22
    beq x23,x0,ne_122
    jal x0,ckf_109
ne_122:
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_120:
    lw x21,748(x0)
    beq x21,x0,occ_123
    lw x22,768(x0)
    beq x22,x0,ne_124
    jal x0,occ_123
ne_124:
    lw x22,0(x21)
    and x23,x20,x22
    beq x23,x0,ne_125
    jal x0,ckf_109
ne_125:
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_123:
    lw x24,852(x0)
    addi x25,x0,832
ck_107:
    beq x24,x0,ckd_110
    lw x21,0(x25)
    add x21,x21,x21
    add x21,x21,x21
    lw x22,752(x21)
    beq x22,x0,ne_126
    jal x0,ckn_108
ne_126:
    lw x26,732(x21)
    beq x26,x0,ckn_108
    lw x22,0(x26)
    and x23,x20,x22
    sub x20,x20,x23
    lw x22,4(x26)
    and x22,x22,x20
    beq x22,x0,ne_127
    jal x0,ckf_109
ne_127:
ckn_108:
    addi x25,x25,4
    addi x24,x24,-1
    jal x0,ck_107
ckf_109:
    addi x27,x0,0
ckd_110:
    lw x20,1136(x0)
    beq x20,x0,ne_128
    jal x0,bc_106
ne_128:
    lw x20,1140(x0)
    beq x20,x0,ne_129
    jal x0,bc_106
ne_129:
    lw x20,1144(x0)
    beq x20,x0,ne_130
    jal x0,bc_106
ne_130:
    lw x20,1148(x0)
    beq x20,x0,ne_131
    jal x0,bc_106
ne_131:
    lw x20,1152(x0)
    beq x20,x0,ne_132
    jal x0,bc_106
ne_132:
    jal x0,bc_106k
bc_106:
    addi x27,x0,0
bc_106k:
    sw x27,1028(x0)
    lw x1,-2036(x0)
    lw x2,864(x0)
    beq x1,x2,k1d_133
    sw x1,864(x0)
# 인계 버튼: 배송 중, 최신 관측과 확정 위치가 모두 확인대일 때만 완료
    lw x1,856(x0)
    addi x2,x0,1
    beq x1,x2,ne_135
    jal x0,k1d_133
ne_135:
    lw x4,1020(x0)
    sub x5,x4,x0
    and x5,x5,x31
    beq x5,x0,ne_136
    jal x0,k1d_133
ne_136:
    lw x5,712(x4)
    addi x6,x0,1
    beq x5,x6,ne_137
    jal x0,k1d_133
ne_137:
    lw x5,652(x4)
    beq x5,x6,ne_138
    jal x0,k1d_133
ne_138:
    lw x5,1136(x4)
    beq x5,x0,ne_139
    jal x0,k1d_133
ne_139:
    sw x6,752(x4)
    sw x0,732(x4)
    lw x11,1420(x0)
    addi x12,x0,64
    beq x11,x12,ev_140
    addi x12,x0,68
    sw x12,1424(x11)
    lw x12,224(x4)
    sw x12,1428(x11)
    addi x11,x11,8
    sw x11,1420(x0)
ev_140:
k1d_133:
    lw x1,-2032(x0)
    lw x2,868(x0)
    beq x1,x2,k2d_134
    sw x1,868(x0)
    lw x1,856(x0)
    beq x1,x0,ne_143
    jal x0,m1_141
ne_143:
# 모드 버튼(적재 중): 누락 검사 후 출발
    addi x9,x0,0
    addi x2,x0,0
    lw x3,852(x0)
    add x3,x3,x3
    add x3,x3,x3
cl_144:
    beq x2,x3,cld_147
    lw x4,832(x2)
    add x4,x4,x4
    add x4,x4,x4
    lw x5,752(x4)
    beq x5,x0,ne_148
    jal x0,cln_146
ne_148:
    lw x5,732(x4)
    beq x5,x0,clm_145
    lw x6,712(x4)
    beq x6,x5,ne_149
    jal x0,clm_145
ne_149:
    lw x6,652(x4)
    beq x6,x5,cln_146
clm_145:
    addi x9,x9,1
    lw x11,1420(x0)
    addi x12,x0,64
    beq x11,x12,ev_150
    addi x12,x0,77
    sw x12,1424(x11)
    lw x12,224(x4)
    sw x12,1428(x11)
    addi x11,x11,8
    sw x11,1420(x0)
ev_150:
cln_146:
    addi x2,x2,4
    jal x0,cl_144
cld_147:
    beq x9,x0,ne_153
    jal x0,miss_151
ne_153:
    lw x1,1028(x0)
    beq x1,x0,bad_152
    addi x1,x0,1
    sw x1,856(x0)
    lw x11,1420(x0)
    addi x12,x0,64
    beq x11,x12,ev_154
    addi x12,x0,71
    sw x12,1424(x11)
    addi x12,x0,0
    sw x12,1428(x11)
    addi x11,x11,8
    sw x11,1420(x0)
ev_154:
    jal x0,k2d_134
bad_152:
    lw x11,1420(x0)
    addi x12,x0,64
    beq x11,x12,ev_155
    addi x12,x0,66
    sw x12,1424(x11)
    addi x12,x0,0
    sw x12,1428(x11)
    addi x11,x11,8
    sw x11,1420(x0)
ev_155:
miss_151:
    addi x1,x0,8
    sw x1,872(x0)
    jal x0,k2d_134
m1_141:
    addi x2,x0,1
    beq x1,x2,ne_156
    jal x0,m2_142
ne_156:
# 모드 버튼(배송 중): 픽업 모드
    lw x1,644(x0)
    beq x1,x0,k2d_134
    lw x1,788(x0)
    beq x1,x0,ne_157
    jal x0,k2d_134
ne_157:
    lw x1,768(x0)
    beq x1,x0,ne_158
    jal x0,k2d_134
ne_158:
    lw x1,1020(x0)
    sub x5,x1,x0
    and x5,x5,x31
    beq x5,x0,ne_159
    jal x0,k2d_134
ne_159:
    lw x2,852(x0)
    addi x3,x0,5
    beq x2,x3,k2d_134
    add x2,x2,x2
    add x2,x2,x2
    lw x3,1024(x0)
    lw x5,640(x0)
    beq x5,x0,ne_163
    jal x0,pd_160
ne_163:
    addi x3,x3,4
    jal x0,pk_161
pd_160:
    add x5,x5,x5
    add x5,x5,x5
    sub x6,x3,x5
    and x6,x6,x31
    beq x6,x0,pk_161
    add x3,x5,x0
pk_161:
    sub x6,x2,x3
    and x6,x6,x31
    beq x6,x0,pc_162
    add x3,x2,x0
pc_162:
sh_164:
    beq x2,x3,shd_165
    lw x4,828(x2)
    sw x4,832(x2)
    addi x2,x2,-4
    jal x0,sh_164
shd_165:
    addi x4,x0,4
    sw x4,832(x3)
    lw x2,852(x0)
    addi x2,x2,1
    sw x2,852(x0)
    addi x1,x0,1
    sw x1,788(x0)
    addi x1,x0,2
    sw x1,856(x0)
    addi x4,x0,16
    lw x11,1420(x0)
    addi x12,x0,64
    beq x11,x12,ev_166
    addi x12,x0,81
    sw x12,1424(x11)
    lw x12,224(x4)
    sw x12,1428(x11)
    addi x11,x11,8
    sw x11,1420(x0)
ev_166:
    sw x0,1160(x0)
    jal x0,k2d_134
m2_142:
    addi x2,x0,2
    beq x1,x2,ne_167
    jal x0,k2d_134
ne_167:
# 모드 버튼(픽업 중, 아직 안 실음): 픽업 취소. 진입 직후 3초(15프레임)는 무시 -> 두 번 눌림으로 취소되지 않게
    lw x1,1160(x0)
    addi x2,x0,15
    sub x3,x1,x2
    and x3,x3,x31
    beq x3,x0,ne_168
    jal x0,k2d_134
ne_168:
    lw x1,748(x0)
    beq x1,x0,ne_169
    jal x0,k2d_134
ne_169:
    addi x2,x0,0
    lw x3,852(x0)
    add x3,x3,x3
    add x3,x3,x3
    addi x6,x0,4
rm_170:
    beq x2,x3,rmd_172
    lw x4,832(x2)
    beq x4,x6,rmf_171
    addi x2,x2,4
    jal x0,rm_170
rmf_171:
    addi x3,x3,-4
sl_173:
    beq x2,x3,sld_174
    lw x4,836(x2)
    sw x4,832(x2)
    addi x2,x2,4
    jal x0,sl_173
sld_174:
    lw x2,852(x0)
    addi x2,x2,-1
    sw x2,852(x0)
rmd_172:
    sw x0,788(x0)
    addi x1,x0,1
    sw x1,1164(x0)
    sw x1,856(x0)
    addi x4,x0,16
    lw x11,1420(x0)
    addi x12,x0,64
    beq x11,x12,ev_175
    addi x12,x0,67
    sw x12,1424(x11)
    lw x12,224(x4)
    sw x12,1428(x11)
    addi x11,x11,8
    sw x11,1420(x0)
ev_175:
k2d_134:
# 픽업 취소 뒤 확인대에서 P가 빠진 것을 확인하면 자동 진입을 다시 허용
    addi x2,x0,1
    lw x1,1164(x0)
    beq x1,x0,apal_177
    lw x1,728(x0)
    beq x1,x2,ap_176
    lw x1,668(x0)
    beq x1,x2,ap_176
    sw x0,1164(x0)
apal_177:
# 배송 중 픽업 화물이 확인대에서 확인되면 자동 픽업 모드
    lw x1,856(x0)
    beq x1,x2,ne_178
    jal x0,ap_176
ne_178:
    lw x1,728(x0)
    beq x1,x2,ne_179
    jal x0,ap_176
ne_179:
    lw x1,668(x0)
    beq x1,x2,ne_180
    jal x0,ap_176
ne_180:
    lw x1,644(x0)
    beq x1,x0,ap_176
    lw x1,788(x0)
    beq x1,x0,ne_181
    jal x0,ap_176
ne_181:
    lw x1,768(x0)
    beq x1,x0,ne_182
    jal x0,ap_176
ne_182:
    lw x1,1020(x0)
    sub x5,x1,x0
    and x5,x5,x31
    beq x5,x0,ne_183
    jal x0,ap_176
ne_183:
    lw x2,852(x0)
    addi x3,x0,5
    beq x2,x3,ap_176
    add x2,x2,x2
    add x2,x2,x2
    lw x3,1024(x0)
    lw x5,640(x0)
    beq x5,x0,ne_187
    jal x0,pd_184
ne_187:
    addi x3,x3,4
    jal x0,pk_185
pd_184:
    add x5,x5,x5
    add x5,x5,x5
    sub x6,x3,x5
    and x6,x6,x31
    beq x6,x0,pk_185
    add x3,x5,x0
pk_185:
    sub x6,x2,x3
    and x6,x6,x31
    beq x6,x0,pc_186
    add x3,x2,x0
pc_186:
sh_188:
    beq x2,x3,shd_189
    lw x4,828(x2)
    sw x4,832(x2)
    addi x2,x2,-4
    jal x0,sh_188
shd_189:
    addi x4,x0,4
    sw x4,832(x3)
    lw x2,852(x0)
    addi x2,x2,1
    sw x2,852(x0)
    addi x1,x0,1
    sw x1,788(x0)
    addi x1,x0,2
    sw x1,856(x0)
    addi x4,x0,16
    lw x11,1420(x0)
    addi x12,x0,64
    beq x11,x12,ev_190
    addi x12,x0,81
    sw x12,1424(x11)
    lw x12,224(x4)
    sw x12,1428(x11)
    addi x11,x11,8
    sw x11,1420(x0)
ev_190:
    sw x0,1160(x0)
ap_176:
# 경유지 픽업: 배송 리스트가 정한 인계 수(PSTOP)에 닿으면 P 가 확인대에 없어도 보드가 스스로 픽업 대기 (한 번만,
# 취소하면 다시 걸지 않음). 픽업 모드에서는 인계가 막히므로 P 를 싣기 전에는 다음 배송으로 못 넘어감
    lw x1,648(x0)
    beq x1,x0,fp_191
    lw x2,1168(x0)
    beq x2,x0,ne_192
    jal x0,fp_191
ne_192:
    lw x2,856(x0)
    addi x3,x0,1
    beq x2,x3,ne_193
    jal x0,fp_191
ne_193:
    addi x4,x0,0
    lw x5,752(x0)
    add x4,x4,x5
    lw x5,756(x0)
    add x4,x4,x5
    lw x5,760(x0)
    add x4,x4,x5
    lw x5,764(x0)
    add x4,x4,x5
    lw x5,768(x0)
    add x4,x4,x5
    beq x4,x1,ne_194
    jal x0,fp_191
ne_194:
    addi x2,x0,1
    sw x2,1168(x0)
    addi x1,x0,-1
    sw x1,1020(x0)
    addi x2,x0,0
    lw x3,852(x0)
    add x3,x3,x3
    add x3,x3,x3
ft_195:
    beq x2,x3,ftd_197
    lw x4,832(x2)
    add x4,x4,x4
    add x4,x4,x4
    lw x5,752(x4)
    beq x5,x0,ftf_196
    addi x2,x2,4
    jal x0,ft_195
ftf_196:
    sw x4,1020(x0)
    sw x2,1024(x0)
ftd_197:
    lw x1,644(x0)
    beq x1,x0,fp_191
    lw x1,788(x0)
    beq x1,x0,ne_198
    jal x0,fp_191
ne_198:
    lw x1,768(x0)
    beq x1,x0,ne_199
    jal x0,fp_191
ne_199:
    lw x1,1020(x0)
    sub x5,x1,x0
    and x5,x5,x31
    beq x5,x0,ne_200
    jal x0,fp_191
ne_200:
    lw x2,852(x0)
    addi x3,x0,5
    beq x2,x3,fp_191
    add x2,x2,x2
    add x2,x2,x2
    lw x3,1024(x0)
    lw x5,640(x0)
    beq x5,x0,ne_204
    jal x0,pd_201
ne_204:
    addi x3,x3,4
    jal x0,pk_202
pd_201:
    add x5,x5,x5
    add x5,x5,x5
    sub x6,x3,x5
    and x6,x6,x31
    beq x6,x0,pk_202
    add x3,x5,x0
pk_202:
    sub x6,x2,x3
    and x6,x6,x31
    beq x6,x0,pc_203
    add x3,x2,x0
pc_203:
sh_205:
    beq x2,x3,shd_206
    lw x4,828(x2)
    sw x4,832(x2)
    addi x2,x2,-4
    jal x0,sh_205
shd_206:
    addi x4,x0,4
    sw x4,832(x3)
    lw x2,852(x0)
    addi x2,x2,1
    sw x2,852(x0)
    addi x1,x0,1
    sw x1,788(x0)
    addi x1,x0,2
    sw x1,856(x0)
    addi x4,x0,16
    lw x11,1420(x0)
    addi x12,x0,64
    beq x11,x12,ev_207
    addi x12,x0,81
    sw x12,1424(x11)
    lw x12,224(x4)
    sw x12,1428(x11)
    addi x11,x11,8
    sw x11,1420(x0)
ev_207:
    sw x0,1160(x0)
fp_191:
# ---- 4) 자동 전환: 픽업 화물 적재 완료 -> 배송, 모두 배송 -> 종료 ----
    addi x1,x0,-1
    sw x1,1020(x0)
    addi x2,x0,0
    lw x3,852(x0)
    add x3,x3,x3
    add x3,x3,x3
ft_208:
    beq x2,x3,ftd_210
    lw x4,832(x2)
    add x4,x4,x4
    add x4,x4,x4
    lw x5,752(x4)
    beq x5,x0,ftf_209
    addi x2,x2,4
    jal x0,ft_208
ftf_209:
    sw x4,1020(x0)
    sw x2,1024(x0)
ftd_210:
    addi x27,x0,1
    addi x20,x0,0
    lw x21,732(x0)
    beq x21,x0,occ_216
    lw x22,752(x0)
    beq x22,x0,ne_217
    jal x0,occ_216
ne_217:
    lw x22,0(x21)
    and x23,x20,x22
    beq x23,x0,ne_218
    jal x0,ckf_214
ne_218:
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_216:
    lw x21,736(x0)
    beq x21,x0,occ_219
    lw x22,756(x0)
    beq x22,x0,ne_220
    jal x0,occ_219
ne_220:
    lw x22,0(x21)
    and x23,x20,x22
    beq x23,x0,ne_221
    jal x0,ckf_214
ne_221:
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_219:
    lw x21,740(x0)
    beq x21,x0,occ_222
    lw x22,760(x0)
    beq x22,x0,ne_223
    jal x0,occ_222
ne_223:
    lw x22,0(x21)
    and x23,x20,x22
    beq x23,x0,ne_224
    jal x0,ckf_214
ne_224:
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_222:
    lw x21,744(x0)
    beq x21,x0,occ_225
    lw x22,764(x0)
    beq x22,x0,ne_226
    jal x0,occ_225
ne_226:
    lw x22,0(x21)
    and x23,x20,x22
    beq x23,x0,ne_227
    jal x0,ckf_214
ne_227:
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_225:
    lw x21,748(x0)
    beq x21,x0,occ_228
    lw x22,768(x0)
    beq x22,x0,ne_229
    jal x0,occ_228
ne_229:
    lw x22,0(x21)
    and x23,x20,x22
    beq x23,x0,ne_230
    jal x0,ckf_214
ne_230:
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_228:
    lw x24,852(x0)
    addi x25,x0,832
ck_212:
    beq x24,x0,ckd_215
    lw x21,0(x25)
    add x21,x21,x21
    add x21,x21,x21
    lw x22,752(x21)
    beq x22,x0,ne_231
    jal x0,ckn_213
ne_231:
    lw x26,732(x21)
    beq x26,x0,ckn_213
    lw x22,0(x26)
    and x23,x20,x22
    sub x20,x20,x23
    lw x22,4(x26)
    and x22,x22,x20
    beq x22,x0,ne_232
    jal x0,ckf_214
ne_232:
ckn_213:
    addi x25,x25,4
    addi x24,x24,-1
    jal x0,ck_212
ckf_214:
    addi x27,x0,0
ckd_215:
    lw x20,1136(x0)
    beq x20,x0,ne_233
    jal x0,bc_211
ne_233:
    lw x20,1140(x0)
    beq x20,x0,ne_234
    jal x0,bc_211
ne_234:
    lw x20,1144(x0)
    beq x20,x0,ne_235
    jal x0,bc_211
ne_235:
    lw x20,1148(x0)
    beq x20,x0,ne_236
    jal x0,bc_211
ne_236:
    lw x20,1152(x0)
    beq x20,x0,ne_237
    jal x0,bc_211
ne_237:
    jal x0,bc_211k
bc_211:
    addi x27,x0,0
bc_211k:
    sw x27,1028(x0)
    lw x1,856(x0)
    addi x2,x0,2
    beq x1,x2,ne_240
    jal x0,a1_238
ne_240:
    lw x3,1160(x0)
    addi x3,x3,1
    sw x3,1160(x0)
    lw x3,748(x0)
    beq x3,x0,a2_239
    lw x3,1028(x0)
    beq x3,x0,a2_239
    addi x9,x0,0
    addi x2,x0,0
    lw x3,852(x0)
    add x3,x3,x3
    add x3,x3,x3
cl_241:
    beq x2,x3,cld_244
    lw x4,832(x2)
    add x4,x4,x4
    add x4,x4,x4
    lw x5,752(x4)
    beq x5,x0,ne_245
    jal x0,cln_243
ne_245:
    lw x5,732(x4)
    beq x5,x0,clm_242
    lw x6,712(x4)
    beq x6,x5,ne_246
    jal x0,clm_242
ne_246:
    lw x6,652(x4)
    beq x6,x5,cln_243
clm_242:
    addi x9,x9,1
    jal x0,cld_244
cln_243:
    addi x2,x2,4
    jal x0,cl_241
cld_244:
    beq x9,x0,ne_247
    jal x0,a2_239
ne_247:
    addi x1,x0,1
    sw x1,856(x0)
    addi x4,x0,16
    lw x11,1420(x0)
    addi x12,x0,64
    beq x11,x12,ev_248
    addi x12,x0,76
    sw x12,1424(x11)
    lw x12,224(x4)
    sw x12,1428(x11)
    addi x11,x11,8
    sw x11,1420(x0)
ev_248:
    jal x0,a2_239
a1_238:
    addi x2,x0,1
    beq x1,x2,ne_249
    jal x0,a2_239
ne_249:
    lw x4,1020(x0)
    sub x5,x4,x0
    and x5,x5,x31
    beq x5,x0,a2_239
    addi x1,x0,3
    sw x1,856(x0)
    lw x11,1420(x0)
    addi x12,x0,64
    beq x11,x12,ev_250
    addi x12,x0,70
    sw x12,1424(x11)
    addi x12,x0,0
    sw x12,1428(x11)
    addi x11,x11,8
    sw x11,1420(x0)
ev_250:
a2_239:
# ---- 5) 화물별 상태 글자, 추천할 화물(NPEND) 고르기 ----
    addi x1,x0,-1
    sw x1,1032(x0)
    sw x0,1068(x0)
    lw x8,856(x0)
    lw x9,1020(x0)
    lw x1,752(x0)
    beq x1,x0,std_256
    lw x2,1068(x0)
    addi x2,x2,1
    sw x2,1068(x0)
    addi x3,x0,68
    jal x0,st_251
std_256:
    lw x1,1136(x0)
    beq x1,x0,stb_257
    addi x3,x0,82
    jal x0,st_251
stb_257:
    lw x1,712(x0)
    addi x2,x0,1
    beq x1,x2,ne_258
    jal x0,stnp_252
ne_258:
    beq x8,x0,ne_260
    jal x0,stm_259
ne_260:
    lw x1,772(x0)
    beq x1,x0,stw_255
    jal x0,stk_254
stm_259:
    addi x2,x0,0
    beq x9,x2,ne_262
    jal x0,stt_261
ne_262:
    addi x2,x0,1
    beq x8,x2,ne_263
    jal x0,stt_261
ne_263:
    addi x3,x0,72
    jal x0,st_251
stt_261:
    jal x0,stw_255
stk_254:
    addi x3,x0,75
    lw x1,1032(x0)
    sub x2,x1,x0
    and x2,x2,x31
    beq x2,x0,st_251
    addi x1,x0,0
    sw x1,1032(x0)
    jal x0,st_251
stw_255:
    addi x3,x0,87
    jal x0,st_251
stnp_252:
    lw x1,732(x0)
    beq x1,x0,stnb_253
    lw x1,712(x0)
    addi x3,x0,79
    beq x1,x0,stmi_264
    sw x0,1096(x0)
    jal x0,st_251
stmi_264:
    lw x2,1096(x0)
    addi x4,x0,25
    sub x5,x2,x4
    and x5,x5,x31
    beq x5,x0,stu_265
    addi x2,x2,1
    sw x2,1096(x0)
    jal x0,st_251
stu_265:
    addi x3,x0,85
    jal x0,st_251
stnb_253:
    addi x3,x0,78
st_251:
    sw x3,792(x0)
    lw x1,756(x0)
    beq x1,x0,std_271
    lw x2,1068(x0)
    addi x2,x2,1
    sw x2,1068(x0)
    addi x3,x0,68
    jal x0,st_266
std_271:
    lw x1,1140(x0)
    beq x1,x0,stb_272
    addi x3,x0,82
    jal x0,st_266
stb_272:
    lw x1,716(x0)
    addi x2,x0,1
    beq x1,x2,ne_273
    jal x0,stnp_267
ne_273:
    beq x8,x0,ne_275
    jal x0,stm_274
ne_275:
    lw x1,776(x0)
    beq x1,x0,stw_270
    jal x0,stk_269
stm_274:
    addi x2,x0,4
    beq x9,x2,ne_277
    jal x0,stt_276
ne_277:
    addi x2,x0,1
    beq x8,x2,ne_278
    jal x0,stt_276
ne_278:
    addi x3,x0,72
    jal x0,st_266
stt_276:
    jal x0,stw_270
stk_269:
    addi x3,x0,75
    lw x1,1032(x0)
    sub x2,x1,x0
    and x2,x2,x31
    beq x2,x0,st_266
    addi x1,x0,4
    sw x1,1032(x0)
    jal x0,st_266
stw_270:
    addi x3,x0,87
    jal x0,st_266
stnp_267:
    lw x1,736(x0)
    beq x1,x0,stnb_268
    lw x1,716(x0)
    addi x3,x0,79
    beq x1,x0,stmi_279
    sw x0,1100(x0)
    jal x0,st_266
stmi_279:
    lw x2,1100(x0)
    addi x4,x0,25
    sub x5,x2,x4
    and x5,x5,x31
    beq x5,x0,stu_280
    addi x2,x2,1
    sw x2,1100(x0)
    jal x0,st_266
stu_280:
    addi x3,x0,85
    jal x0,st_266
stnb_268:
    addi x3,x0,78
st_266:
    sw x3,796(x0)
    lw x1,760(x0)
    beq x1,x0,std_286
    lw x2,1068(x0)
    addi x2,x2,1
    sw x2,1068(x0)
    addi x3,x0,68
    jal x0,st_281
std_286:
    lw x1,1144(x0)
    beq x1,x0,stb_287
    addi x3,x0,82
    jal x0,st_281
stb_287:
    lw x1,720(x0)
    addi x2,x0,1
    beq x1,x2,ne_288
    jal x0,stnp_282
ne_288:
    beq x8,x0,ne_290
    jal x0,stm_289
ne_290:
    lw x1,780(x0)
    beq x1,x0,stw_285
    jal x0,stk_284
stm_289:
    addi x2,x0,8
    beq x9,x2,ne_292
    jal x0,stt_291
ne_292:
    addi x2,x0,1
    beq x8,x2,ne_293
    jal x0,stt_291
ne_293:
    addi x3,x0,72
    jal x0,st_281
stt_291:
    jal x0,stw_285
stk_284:
    addi x3,x0,75
    lw x1,1032(x0)
    sub x2,x1,x0
    and x2,x2,x31
    beq x2,x0,st_281
    addi x1,x0,8
    sw x1,1032(x0)
    jal x0,st_281
stw_285:
    addi x3,x0,87
    jal x0,st_281
stnp_282:
    lw x1,740(x0)
    beq x1,x0,stnb_283
    lw x1,720(x0)
    addi x3,x0,79
    beq x1,x0,stmi_294
    sw x0,1104(x0)
    jal x0,st_281
stmi_294:
    lw x2,1104(x0)
    addi x4,x0,25
    sub x5,x2,x4
    and x5,x5,x31
    beq x5,x0,stu_295
    addi x2,x2,1
    sw x2,1104(x0)
    jal x0,st_281
stu_295:
    addi x3,x0,85
    jal x0,st_281
stnb_283:
    addi x3,x0,78
st_281:
    sw x3,800(x0)
    lw x1,764(x0)
    beq x1,x0,std_301
    lw x2,1068(x0)
    addi x2,x2,1
    sw x2,1068(x0)
    addi x3,x0,68
    jal x0,st_296
std_301:
    lw x1,1148(x0)
    beq x1,x0,stb_302
    addi x3,x0,82
    jal x0,st_296
stb_302:
    lw x1,724(x0)
    addi x2,x0,1
    beq x1,x2,ne_303
    jal x0,stnp_297
ne_303:
    beq x8,x0,ne_305
    jal x0,stm_304
ne_305:
    lw x1,784(x0)
    beq x1,x0,stw_300
    jal x0,stk_299
stm_304:
    addi x2,x0,12
    beq x9,x2,ne_307
    jal x0,stt_306
ne_307:
    addi x2,x0,1
    beq x8,x2,ne_308
    jal x0,stt_306
ne_308:
    addi x3,x0,72
    jal x0,st_296
stt_306:
    jal x0,stw_300
stk_299:
    addi x3,x0,75
    lw x1,1032(x0)
    sub x2,x1,x0
    and x2,x2,x31
    beq x2,x0,st_296
    addi x1,x0,12
    sw x1,1032(x0)
    jal x0,st_296
stw_300:
    addi x3,x0,87
    jal x0,st_296
stnp_297:
    lw x1,744(x0)
    beq x1,x0,stnb_298
    lw x1,724(x0)
    addi x3,x0,79
    beq x1,x0,stmi_309
    sw x0,1108(x0)
    jal x0,st_296
stmi_309:
    lw x2,1108(x0)
    addi x4,x0,25
    sub x5,x2,x4
    and x5,x5,x31
    beq x5,x0,stu_310
    addi x2,x2,1
    sw x2,1108(x0)
    jal x0,st_296
stu_310:
    addi x3,x0,85
    jal x0,st_296
stnb_298:
    addi x3,x0,78
st_296:
    sw x3,804(x0)
    lw x1,768(x0)
    beq x1,x0,std_316
    lw x2,1068(x0)
    addi x2,x2,1
    sw x2,1068(x0)
    addi x3,x0,68
    jal x0,st_311
std_316:
    lw x1,1152(x0)
    beq x1,x0,stb_317
    addi x3,x0,82
    jal x0,st_311
stb_317:
    lw x1,728(x0)
    addi x2,x0,1
    beq x1,x2,ne_318
    jal x0,stnp_312
ne_318:
    beq x8,x0,ne_320
    jal x0,stm_319
ne_320:
    lw x1,788(x0)
    beq x1,x0,stw_315
    jal x0,stk_314
stm_319:
    addi x2,x0,16
    beq x9,x2,ne_322
    jal x0,stt_321
ne_322:
    addi x2,x0,1
    beq x8,x2,ne_323
    jal x0,stt_321
ne_323:
    addi x3,x0,72
    jal x0,st_311
stt_321:
    addi x2,x0,2
    beq x8,x2,stpp_324
    lw x1,1164(x0)
    beq x1,x0,stw_315
    addi x3,x0,45
    jal x0,st_311
stpp_324:
    jal x0,stk_314
    jal x0,stw_315
stk_314:
    addi x3,x0,75
    lw x1,1032(x0)
    sub x2,x1,x0
    and x2,x2,x31
    beq x2,x0,st_311
    addi x1,x0,16
    sw x1,1032(x0)
    jal x0,st_311
stw_315:
    addi x3,x0,87
    jal x0,st_311
stnp_312:
    lw x1,748(x0)
    beq x1,x0,stnb_313
    addi x2,x0,2
    beq x8,x2,ne_326
    jal x0,stpr_325
ne_326:
    lw x2,1028(x0)
    beq x2,x0,ne_327
    jal x0,stpr_325
ne_327:
    addi x3,x0,74
    addi x2,x0,16
    sw x2,1032(x0)
    jal x0,st_311
stpr_325:
    lw x1,728(x0)
    addi x3,x0,79
    beq x1,x0,stmi_328
    sw x0,1112(x0)
    jal x0,st_311
stmi_328:
    lw x2,1112(x0)
    addi x4,x0,25
    sub x5,x2,x4
    and x5,x5,x31
    beq x5,x0,stu_329
    addi x2,x2,1
    sw x2,1112(x0)
    jal x0,st_311
stu_329:
    addi x3,x0,85
    jal x0,st_311
stnb_313:
    addi x3,x0,81
    addi x2,x0,2
    beq x8,x2,st_311
    addi x3,x0,45
    lw x1,788(x0)
    beq x1,x0,st_311
    addi x3,x0,78
st_311:
    sw x3,808(x0)
# 추천 유지: 확인대에서 집어 든 화물(T)은 칸에 놓을 때까지 계속 추천 대상
    lw x1,1032(x0)
    sub x2,x1,x0
    and x2,x2,x31
    beq x2,x0,ne_333
    jal x0,hno_331
ne_333:
    addi x2,x1,1
    sw x2,1156(x0)
    jal x0,hd_330
hno_331:
    lw x2,1156(x0)
    beq x2,x0,hd_330
    addi x2,x2,-1
    lw x3,792(x2)
    addi x4,x0,78
    beq x3,x4,hk_332
    addi x4,x0,81
    beq x3,x4,hk_332
    sw x0,1156(x0)
    jal x0,hd_330
hk_332:
    sw x2,1032(x0)
    addi x4,x0,84
    sw x4,792(x2)
hd_330:
# ---- 6) 적재 위치 탐색 (테트리스 + 하차 순서 + 최소 이동) ----
    addi x1,x0,0
    sw x1,1036(x0)
    addi x1,x0,-1
    sw x1,1040(x0)
    addi x1,x0,0
    sw x1,1044(x0)
    addi x1,x0,-1
    sw x1,1048(x0)
    addi x1,x0,0
    sw x1,1052(x0)
    addi x1,x0,-1
    sw x1,1060(x0)
    addi x1,x0,-1
    sw x1,1064(x0)
    sw x0,1172(x0)
    lw x1,1032(x0)
    sub x2,x1,x0
    and x2,x2,x31
    beq x2,x0,ne_334
    jal x0,search_done
ne_334:
    lw x2,732(x1)
    sw x2,1172(x0)
    sw x0,732(x1)
    sw x0,1060(x0)
    addi x2,x0,2
    sw x2,1048(x0)
    addi x16,x0,0
    lw x21,732(x0)
    beq x21,x0,occ_335
    lw x22,752(x0)
    beq x22,x0,ne_336
    jal x0,occ_335
ne_336:
    lw x22,0(x21)
    and x23,x16,x22
    add x16,x16,x22
    sub x16,x16,x23
occ_335:
    lw x21,736(x0)
    beq x21,x0,occ_337
    lw x22,756(x0)
    beq x22,x0,ne_338
    jal x0,occ_337
ne_338:
    lw x22,0(x21)
    and x23,x16,x22
    add x16,x16,x22
    sub x16,x16,x23
occ_337:
    lw x21,740(x0)
    beq x21,x0,occ_339
    lw x22,760(x0)
    beq x22,x0,ne_340
    jal x0,occ_339
ne_340:
    lw x22,0(x21)
    and x23,x16,x22
    add x16,x16,x22
    sub x16,x16,x23
occ_339:
    lw x21,744(x0)
    beq x21,x0,occ_341
    lw x22,764(x0)
    beq x22,x0,ne_342
    jal x0,occ_341
ne_342:
    lw x22,0(x21)
    and x23,x16,x22
    add x16,x16,x22
    sub x16,x16,x23
occ_341:
    lw x21,748(x0)
    beq x21,x0,occ_343
    lw x22,768(x0)
    beq x22,x0,ne_344
    jal x0,occ_343
ne_344:
    lw x22,0(x21)
    and x23,x16,x22
    add x16,x16,x22
    sub x16,x16,x23
occ_343:
# 공간만 보는 배치(비교용): 선호 순서 첫 빈자리
    lw x6,576(x1)
    lw x7,596(x1)
sp_345:
    beq x7,x0,spd_347
    lw x8,0(x6)
    and x8,x8,x16
    beq x8,x0,ne_348
    jal x0,spn_346
ne_348:
    sw x6,1060(x0)
    jal x0,spd_347
spn_346:
    addi x6,x6,16
    addi x7,x7,-1
    jal x0,sp_345
spd_347:
# 0개 이동: 빈자리 + 순차 하차 가능한 첫 배치 (선호 순서)
    lw x6,576(x1)
    lw x7,596(x1)
p0_349:
    beq x7,x0,p0d_351
    lw x8,1052(x0)
    addi x8,x8,1
    sw x8,1052(x0)
    lw x8,0(x6)
    and x8,x8,x16
    beq x8,x0,ne_352
    jal x0,p0n_350
ne_352:
    lw x8,4(x6)
    and x8,x8,x16
    beq x8,x0,ne_353
    jal x0,p0n_350
ne_353:
    sw x6,732(x1)
    addi x27,x0,1
    addi x20,x0,0
    lw x21,732(x0)
    beq x21,x0,occ_358
    lw x22,752(x0)
    beq x22,x0,ne_359
    jal x0,occ_358
ne_359:
    lw x22,0(x21)
    and x23,x20,x22
    beq x23,x0,ne_360
    jal x0,ckf_356
ne_360:
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_358:
    lw x21,736(x0)
    beq x21,x0,occ_361
    lw x22,756(x0)
    beq x22,x0,ne_362
    jal x0,occ_361
ne_362:
    lw x22,0(x21)
    and x23,x20,x22
    beq x23,x0,ne_363
    jal x0,ckf_356
ne_363:
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_361:
    lw x21,740(x0)
    beq x21,x0,occ_364
    lw x22,760(x0)
    beq x22,x0,ne_365
    jal x0,occ_364
ne_365:
    lw x22,0(x21)
    and x23,x20,x22
    beq x23,x0,ne_366
    jal x0,ckf_356
ne_366:
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_364:
    lw x21,744(x0)
    beq x21,x0,occ_367
    lw x22,764(x0)
    beq x22,x0,ne_368
    jal x0,occ_367
ne_368:
    lw x22,0(x21)
    and x23,x20,x22
    beq x23,x0,ne_369
    jal x0,ckf_356
ne_369:
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_367:
    lw x21,748(x0)
    beq x21,x0,occ_370
    lw x22,768(x0)
    beq x22,x0,ne_371
    jal x0,occ_370
ne_371:
    lw x22,0(x21)
    and x23,x20,x22
    beq x23,x0,ne_372
    jal x0,ckf_356
ne_372:
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_370:
    lw x24,852(x0)
    addi x25,x0,832
ck_354:
    beq x24,x0,ckd_357
    lw x21,0(x25)
    add x21,x21,x21
    add x21,x21,x21
    lw x22,752(x21)
    beq x22,x0,ne_373
    jal x0,ckn_355
ne_373:
    lw x26,732(x21)
    beq x26,x0,ckn_355
    lw x22,0(x26)
    and x23,x20,x22
    sub x20,x20,x23
    lw x22,4(x26)
    and x22,x22,x20
    beq x22,x0,ne_374
    jal x0,ckf_356
ne_374:
ckn_355:
    addi x25,x25,4
    addi x24,x24,-1
    jal x0,ck_354
ckf_356:
    addi x27,x0,0
ckd_357:
    sw x0,732(x1)
    beq x27,x0,p0n_350
    sw x6,1036(x0)
    sw x0,1048(x0)
    jal x0,blockers
p0n_350:
    addi x6,x6,16
    addi x7,x7,-1
    jal x0,p0_349
p0d_351:
# 1개 이동: 실린 화물 Q 하나를 옮겨서 되는 조합 중 Q 이동 거리 최소
    addi x12,x0,1000
    sw x12,1056(x0)
    addi x2,x0,0
ql_375:
    addi x12,x0,20
    beq x2,x12,blockers_or_fail
    beq x2,x1,qn_376
    lw x3,732(x2)
    beq x3,x0,qn_376
    lw x12,752(x2)
    beq x12,x0,ne_377
    jal x0,qn_376
ne_377:
    lw x12,0(x3)
    and x13,x16,x12
    sub x9,x16,x13
    lw x12,4(x3)
    and x12,x12,x9
    beq x12,x0,ne_378
    jal x0,qn_376
ne_378:
    sw x9,1088(x0)
    lw x4,576(x2)
    lw x5,596(x2)
qq_379:
    beq x5,x0,qqd_381
    beq x4,x3,qqn_380
    lw x12,0(x4)
    lw x9,1088(x0)
    and x13,x12,x9
    beq x13,x0,ne_382
    jal x0,qqn_380
ne_382:
    lw x13,4(x4)
    and x13,x13,x9
    beq x13,x0,ne_383
    jal x0,qqn_380
ne_383:
    and x13,x9,x12
    add x10,x9,x12
    sub x10,x10,x13
    sw x10,1092(x0)
    lw x11,8(x4)
    lw x12,8(x3)
    sub x11,x11,x12
    and x13,x11,x31
    beq x13,x0,abs_384
    sub x11,x0,x11
abs_384:
    lw x12,12(x4)
    lw x13,12(x3)
    sub x12,x12,x13
    and x13,x12,x31
    beq x13,x0,abs_385
    sub x12,x0,x12
abs_385:
    add x11,x11,x12
    lw x12,1056(x0)
    sub x13,x11,x12
    and x13,x13,x31
    beq x13,x0,qqn_380
    sw x4,732(x2)
    lw x6,576(x1)
    lw x7,596(x1)
nl_386:
    beq x7,x0,nd_388
    lw x8,1052(x0)
    addi x8,x8,1
    sw x8,1052(x0)
    lw x8,0(x6)
    lw x10,1092(x0)
    and x8,x8,x10
    beq x8,x0,ne_389
    jal x0,nn_387
ne_389:
    lw x8,4(x6)
    and x8,x8,x10
    beq x8,x0,ne_390
    jal x0,nn_387
ne_390:
    sw x6,732(x1)
    addi x27,x0,1
    addi x20,x0,0
    lw x21,732(x0)
    beq x21,x0,occ_395
    lw x22,752(x0)
    beq x22,x0,ne_396
    jal x0,occ_395
ne_396:
    lw x22,0(x21)
    and x23,x20,x22
    beq x23,x0,ne_397
    jal x0,ckf_393
ne_397:
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_395:
    lw x21,736(x0)
    beq x21,x0,occ_398
    lw x22,756(x0)
    beq x22,x0,ne_399
    jal x0,occ_398
ne_399:
    lw x22,0(x21)
    and x23,x20,x22
    beq x23,x0,ne_400
    jal x0,ckf_393
ne_400:
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_398:
    lw x21,740(x0)
    beq x21,x0,occ_401
    lw x22,760(x0)
    beq x22,x0,ne_402
    jal x0,occ_401
ne_402:
    lw x22,0(x21)
    and x23,x20,x22
    beq x23,x0,ne_403
    jal x0,ckf_393
ne_403:
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_401:
    lw x21,744(x0)
    beq x21,x0,occ_404
    lw x22,764(x0)
    beq x22,x0,ne_405
    jal x0,occ_404
ne_405:
    lw x22,0(x21)
    and x23,x20,x22
    beq x23,x0,ne_406
    jal x0,ckf_393
ne_406:
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_404:
    lw x21,748(x0)
    beq x21,x0,occ_407
    lw x22,768(x0)
    beq x22,x0,ne_408
    jal x0,occ_407
ne_408:
    lw x22,0(x21)
    and x23,x20,x22
    beq x23,x0,ne_409
    jal x0,ckf_393
ne_409:
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_407:
    lw x24,852(x0)
    addi x25,x0,832
ck_391:
    beq x24,x0,ckd_394
    lw x21,0(x25)
    add x21,x21,x21
    add x21,x21,x21
    lw x22,752(x21)
    beq x22,x0,ne_410
    jal x0,ckn_392
ne_410:
    lw x26,732(x21)
    beq x26,x0,ckn_392
    lw x22,0(x26)
    and x23,x20,x22
    sub x20,x20,x23
    lw x22,4(x26)
    and x22,x22,x20
    beq x22,x0,ne_411
    jal x0,ckf_393
ne_411:
ckn_392:
    addi x25,x25,4
    addi x24,x24,-1
    jal x0,ck_391
ckf_393:
    addi x27,x0,0
ckd_394:
    sw x0,732(x1)
    beq x27,x0,nn_387
    sw x11,1056(x0)
    sw x6,1036(x0)
    sw x2,1040(x0)
    sw x4,1044(x0)
    addi x8,x0,1
    sw x8,1048(x0)
    jal x0,nd_388
nn_387:
    addi x6,x6,16
    addi x7,x7,-1
    jal x0,nl_386
nd_388:
    sw x3,732(x2)
qqn_380:
    addi x4,x4,16
    addi x5,x5,-1
    jal x0,qq_379
qqd_381:
qn_376:
    addi x2,x2,4
    jal x0,ql_375
blockers_or_fail:
    lw x8,1048(x0)
    addi x9,x0,2
    beq x8,x9,search_fail
blockers:
# 비교: 공간만 본 배치 vs 최적 배치에서 순차 하차 때 막히는 화물 수
    lw x1,1032(x0)
    addi x27,x0,-1
    lw x6,1060(x0)
    beq x6,x0,bk_412
    sw x6,732(x1)
    addi x27,x0,0
    addi x20,x0,0
    lw x21,732(x0)
    beq x21,x0,occ_417
    lw x22,752(x0)
    beq x22,x0,ne_418
    jal x0,occ_417
ne_418:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_417:
    lw x21,736(x0)
    beq x21,x0,occ_419
    lw x22,756(x0)
    beq x22,x0,ne_420
    jal x0,occ_419
ne_420:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_419:
    lw x21,740(x0)
    beq x21,x0,occ_421
    lw x22,760(x0)
    beq x22,x0,ne_422
    jal x0,occ_421
ne_422:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_421:
    lw x21,744(x0)
    beq x21,x0,occ_423
    lw x22,764(x0)
    beq x22,x0,ne_424
    jal x0,occ_423
ne_424:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_423:
    lw x21,748(x0)
    beq x21,x0,occ_425
    lw x22,768(x0)
    beq x22,x0,ne_426
    jal x0,occ_425
ne_426:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_425:
    lw x24,852(x0)
    addi x25,x0,832
ck_413:
    beq x24,x0,ckd_416
    lw x21,0(x25)
    add x21,x21,x21
    add x21,x21,x21
    lw x22,752(x21)
    beq x22,x0,ne_427
    jal x0,ckn_414
ne_427:
    lw x26,732(x21)
    beq x26,x0,ckn_414
    lw x22,0(x26)
    and x23,x20,x22
    sub x20,x20,x23
    lw x22,4(x26)
    and x22,x22,x20
    beq x22,x0,ckn_414
    addi x27,x27,1
ckn_414:
    addi x25,x25,4
    addi x24,x24,-1
    jal x0,ck_413
ckf_415:
    addi x27,x0,0
ckd_416:
    sw x0,732(x1)
bk_412:
    sw x27,1060(x0)
    addi x27,x0,-1
    lw x6,1036(x0)
    beq x6,x0,bk_428
    lw x7,1040(x0)
    sub x8,x7,x0
    and x8,x8,x31
    beq x8,x0,ne_430
    jal x0,bkq_429
ne_430:
    lw x8,1044(x0)
    lw x5,732(x7)
    sw x8,732(x7)
bkq_429:
    sw x6,732(x1)
    addi x27,x0,0
    addi x20,x0,0
    lw x21,732(x0)
    beq x21,x0,occ_435
    lw x22,752(x0)
    beq x22,x0,ne_436
    jal x0,occ_435
ne_436:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_435:
    lw x21,736(x0)
    beq x21,x0,occ_437
    lw x22,756(x0)
    beq x22,x0,ne_438
    jal x0,occ_437
ne_438:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_437:
    lw x21,740(x0)
    beq x21,x0,occ_439
    lw x22,760(x0)
    beq x22,x0,ne_440
    jal x0,occ_439
ne_440:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_439:
    lw x21,744(x0)
    beq x21,x0,occ_441
    lw x22,764(x0)
    beq x22,x0,ne_442
    jal x0,occ_441
ne_442:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_441:
    lw x21,748(x0)
    beq x21,x0,occ_443
    lw x22,768(x0)
    beq x22,x0,ne_444
    jal x0,occ_443
ne_444:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_443:
    lw x24,852(x0)
    addi x25,x0,832
ck_431:
    beq x24,x0,ckd_434
    lw x21,0(x25)
    add x21,x21,x21
    add x21,x21,x21
    lw x22,752(x21)
    beq x22,x0,ne_445
    jal x0,ckn_432
ne_445:
    lw x26,732(x21)
    beq x26,x0,ckn_432
    lw x22,0(x26)
    and x23,x20,x22
    sub x20,x20,x23
    lw x22,4(x26)
    and x22,x22,x20
    beq x22,x0,ckn_432
    addi x27,x27,1
ckn_432:
    addi x25,x25,4
    addi x24,x24,-1
    jal x0,ck_431
ckf_433:
    addi x27,x0,0
ckd_434:
    sw x0,732(x1)
    lw x7,1040(x0)
    sub x8,x7,x0
    and x8,x8,x31
    beq x8,x0,ne_447
    jal x0,bkr_446
ne_447:
    sw x5,732(x7)
bkr_446:
bk_428:
    sw x27,1064(x0)
    jal x0,search_done
search_fail:
    lw x1,1032(x0)
    addi x27,x0,-1
    lw x6,1060(x0)
    beq x6,x0,bk_448
    sw x6,732(x1)
    addi x27,x0,0
    addi x20,x0,0
    lw x21,732(x0)
    beq x21,x0,occ_453
    lw x22,752(x0)
    beq x22,x0,ne_454
    jal x0,occ_453
ne_454:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_453:
    lw x21,736(x0)
    beq x21,x0,occ_455
    lw x22,756(x0)
    beq x22,x0,ne_456
    jal x0,occ_455
ne_456:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_455:
    lw x21,740(x0)
    beq x21,x0,occ_457
    lw x22,760(x0)
    beq x22,x0,ne_458
    jal x0,occ_457
ne_458:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_457:
    lw x21,744(x0)
    beq x21,x0,occ_459
    lw x22,764(x0)
    beq x22,x0,ne_460
    jal x0,occ_459
ne_460:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_459:
    lw x21,748(x0)
    beq x21,x0,occ_461
    lw x22,768(x0)
    beq x22,x0,ne_462
    jal x0,occ_461
ne_462:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_461:
    lw x24,852(x0)
    addi x25,x0,832
ck_449:
    beq x24,x0,ckd_452
    lw x21,0(x25)
    add x21,x21,x21
    add x21,x21,x21
    lw x22,752(x21)
    beq x22,x0,ne_463
    jal x0,ckn_450
ne_463:
    lw x26,732(x21)
    beq x26,x0,ckn_450
    lw x22,0(x26)
    and x23,x20,x22
    sub x20,x20,x23
    lw x22,4(x26)
    and x22,x22,x20
    beq x22,x0,ckn_450
    addi x27,x27,1
ckn_450:
    addi x25,x25,4
    addi x24,x24,-1
    jal x0,ck_449
ckf_451:
    addi x27,x0,0
ckd_452:
    sw x0,732(x1)
bk_448:
    sw x27,1060(x0)
    addi x2,x0,90
    sw x2,792(x1)
search_done:
    lw x2,1172(x0)
    beq x2,x0,srestore_464
    lw x1,1032(x0)
    sw x2,732(x1)
# 칸에 있는 N 이 옮길 화물 Q 의 길을 막으면 N 을 먼저 확인대로 빼야 함 (상태 Y)
    lw x3,1048(x0)
    addi x4,x0,1
    beq x3,x4,ne_465
    jal x0,srestore_464
ne_465:
    lw x4,1040(x0)
    lw x5,732(x4)
    lw x6,1044(x0)
    lw x7,0(x2)
    lw x8,4(x5)
    and x8,x8,x7
    lw x9,4(x6)
    and x9,x9,x7
    add x8,x8,x9
    beq x8,x0,srestore_464
    addi x3,x0,89
    sw x3,792(x1)
srestore_464:
# ---- 7) 상태 바뀜 이벤트(오하차, 보류), 오류/대기 표시 ----
    addi x9,x0,0
    addi x10,x0,0
    lw x1,792(x0)
    lw x2,812(x0)
    sw x1,812(x0)
    addi x3,x0,87
    beq x1,x3,ne_470
    jal x0,tw_466
ne_470:
    addi x9,x0,1
    beq x1,x2,tn_469
    addi x4,x0,0
    lw x11,1420(x0)
    addi x12,x0,64
    beq x11,x12,ev_471
    addi x12,x0,87
    sw x12,1424(x11)
    lw x12,224(x4)
    sw x12,1428(x11)
    addi x11,x11,8
    sw x11,1420(x0)
ev_471:
    jal x0,tn_469
tw_466:
    addi x3,x0,90
    beq x1,x3,ne_472
    jal x0,tz_467
ne_472:
    addi x9,x0,1
    beq x1,x2,tn_469
    addi x4,x0,0
    lw x11,1420(x0)
    addi x12,x0,64
    beq x11,x12,ev_473
    addi x12,x0,90
    sw x12,1424(x11)
    lw x12,224(x4)
    sw x12,1428(x11)
    addi x11,x11,8
    sw x11,1420(x0)
ev_473:
    jal x0,tn_469
tz_467:
    addi x3,x0,82
    beq x1,x3,ne_475
    jal x0,tr_474
ne_475:
    addi x9,x0,1
tr_474:
    addi x3,x0,75
    beq x1,x3,ne_477
    jal x0,wt_476
ne_477:
    addi x10,x0,1
wt_476:
    addi x3,x0,72
    beq x1,x3,ne_479
    jal x0,wt_478
ne_479:
    addi x10,x0,1
wt_478:
    addi x3,x0,81
    beq x1,x3,ne_481
    jal x0,wt_480
ne_481:
    addi x10,x0,1
wt_480:
    addi x3,x0,84
    beq x1,x3,ne_483
    jal x0,wt_482
ne_483:
    addi x10,x0,1
wt_482:
tn_469:
    lw x1,796(x0)
    lw x2,816(x0)
    sw x1,816(x0)
    addi x3,x0,87
    beq x1,x3,ne_488
    jal x0,tw_484
ne_488:
    addi x9,x0,1
    beq x1,x2,tn_487
    addi x4,x0,4
    lw x11,1420(x0)
    addi x12,x0,64
    beq x11,x12,ev_489
    addi x12,x0,87
    sw x12,1424(x11)
    lw x12,224(x4)
    sw x12,1428(x11)
    addi x11,x11,8
    sw x11,1420(x0)
ev_489:
    jal x0,tn_487
tw_484:
    addi x3,x0,90
    beq x1,x3,ne_490
    jal x0,tz_485
ne_490:
    addi x9,x0,1
    beq x1,x2,tn_487
    addi x4,x0,4
    lw x11,1420(x0)
    addi x12,x0,64
    beq x11,x12,ev_491
    addi x12,x0,90
    sw x12,1424(x11)
    lw x12,224(x4)
    sw x12,1428(x11)
    addi x11,x11,8
    sw x11,1420(x0)
ev_491:
    jal x0,tn_487
tz_485:
    addi x3,x0,82
    beq x1,x3,ne_493
    jal x0,tr_492
ne_493:
    addi x9,x0,1
tr_492:
    addi x3,x0,75
    beq x1,x3,ne_495
    jal x0,wt_494
ne_495:
    addi x10,x0,1
wt_494:
    addi x3,x0,72
    beq x1,x3,ne_497
    jal x0,wt_496
ne_497:
    addi x10,x0,1
wt_496:
    addi x3,x0,81
    beq x1,x3,ne_499
    jal x0,wt_498
ne_499:
    addi x10,x0,1
wt_498:
    addi x3,x0,84
    beq x1,x3,ne_501
    jal x0,wt_500
ne_501:
    addi x10,x0,1
wt_500:
tn_487:
    lw x1,800(x0)
    lw x2,820(x0)
    sw x1,820(x0)
    addi x3,x0,87
    beq x1,x3,ne_506
    jal x0,tw_502
ne_506:
    addi x9,x0,1
    beq x1,x2,tn_505
    addi x4,x0,8
    lw x11,1420(x0)
    addi x12,x0,64
    beq x11,x12,ev_507
    addi x12,x0,87
    sw x12,1424(x11)
    lw x12,224(x4)
    sw x12,1428(x11)
    addi x11,x11,8
    sw x11,1420(x0)
ev_507:
    jal x0,tn_505
tw_502:
    addi x3,x0,90
    beq x1,x3,ne_508
    jal x0,tz_503
ne_508:
    addi x9,x0,1
    beq x1,x2,tn_505
    addi x4,x0,8
    lw x11,1420(x0)
    addi x12,x0,64
    beq x11,x12,ev_509
    addi x12,x0,90
    sw x12,1424(x11)
    lw x12,224(x4)
    sw x12,1428(x11)
    addi x11,x11,8
    sw x11,1420(x0)
ev_509:
    jal x0,tn_505
tz_503:
    addi x3,x0,82
    beq x1,x3,ne_511
    jal x0,tr_510
ne_511:
    addi x9,x0,1
tr_510:
    addi x3,x0,75
    beq x1,x3,ne_513
    jal x0,wt_512
ne_513:
    addi x10,x0,1
wt_512:
    addi x3,x0,72
    beq x1,x3,ne_515
    jal x0,wt_514
ne_515:
    addi x10,x0,1
wt_514:
    addi x3,x0,81
    beq x1,x3,ne_517
    jal x0,wt_516
ne_517:
    addi x10,x0,1
wt_516:
    addi x3,x0,84
    beq x1,x3,ne_519
    jal x0,wt_518
ne_519:
    addi x10,x0,1
wt_518:
tn_505:
    lw x1,804(x0)
    lw x2,824(x0)
    sw x1,824(x0)
    addi x3,x0,87
    beq x1,x3,ne_524
    jal x0,tw_520
ne_524:
    addi x9,x0,1
    beq x1,x2,tn_523
    addi x4,x0,12
    lw x11,1420(x0)
    addi x12,x0,64
    beq x11,x12,ev_525
    addi x12,x0,87
    sw x12,1424(x11)
    lw x12,224(x4)
    sw x12,1428(x11)
    addi x11,x11,8
    sw x11,1420(x0)
ev_525:
    jal x0,tn_523
tw_520:
    addi x3,x0,90
    beq x1,x3,ne_526
    jal x0,tz_521
ne_526:
    addi x9,x0,1
    beq x1,x2,tn_523
    addi x4,x0,12
    lw x11,1420(x0)
    addi x12,x0,64
    beq x11,x12,ev_527
    addi x12,x0,90
    sw x12,1424(x11)
    lw x12,224(x4)
    sw x12,1428(x11)
    addi x11,x11,8
    sw x11,1420(x0)
ev_527:
    jal x0,tn_523
tz_521:
    addi x3,x0,82
    beq x1,x3,ne_529
    jal x0,tr_528
ne_529:
    addi x9,x0,1
tr_528:
    addi x3,x0,75
    beq x1,x3,ne_531
    jal x0,wt_530
ne_531:
    addi x10,x0,1
wt_530:
    addi x3,x0,72
    beq x1,x3,ne_533
    jal x0,wt_532
ne_533:
    addi x10,x0,1
wt_532:
    addi x3,x0,81
    beq x1,x3,ne_535
    jal x0,wt_534
ne_535:
    addi x10,x0,1
wt_534:
    addi x3,x0,84
    beq x1,x3,ne_537
    jal x0,wt_536
ne_537:
    addi x10,x0,1
wt_536:
tn_523:
    lw x1,808(x0)
    lw x2,828(x0)
    sw x1,828(x0)
    addi x3,x0,87
    beq x1,x3,ne_542
    jal x0,tw_538
ne_542:
    addi x9,x0,1
    beq x1,x2,tn_541
    addi x4,x0,16
    lw x11,1420(x0)
    addi x12,x0,64
    beq x11,x12,ev_543
    addi x12,x0,87
    sw x12,1424(x11)
    lw x12,224(x4)
    sw x12,1428(x11)
    addi x11,x11,8
    sw x11,1420(x0)
ev_543:
    jal x0,tn_541
tw_538:
    addi x3,x0,90
    beq x1,x3,ne_544
    jal x0,tz_539
ne_544:
    addi x9,x0,1
    beq x1,x2,tn_541
    addi x4,x0,16
    lw x11,1420(x0)
    addi x12,x0,64
    beq x11,x12,ev_545
    addi x12,x0,90
    sw x12,1424(x11)
    lw x12,224(x4)
    sw x12,1428(x11)
    addi x11,x11,8
    sw x11,1420(x0)
ev_545:
# 재적재: 픽업 P 자리가 1개 이동으로도 없으면 적재 모드로 돌아감 (순서·인계 기록 유지, P 도 이번 배송 화물).
# 남은 화물을 확인대로 꺼내 늦게 내릴 것부터 다시 올리면 적재 추천(0/1 이동)대로 실림 -> KEY2 출발
    lw x5,856(x0)
    addi x6,x0,2
    beq x5,x6,ne_546
    jal x0,tn_541
ne_546:
    sw x0,856(x0)
    lw x11,1420(x0)
    addi x12,x0,64
    beq x11,x12,ev_547
    addi x12,x0,65
    sw x12,1424(x11)
    lw x12,224(x4)
    sw x12,1428(x11)
    addi x11,x11,8
    sw x11,1420(x0)
ev_547:
    jal x0,tn_541
tz_539:
    addi x3,x0,82
    beq x1,x3,ne_549
    jal x0,tr_548
ne_549:
    addi x9,x0,1
tr_548:
    addi x3,x0,75
    beq x1,x3,ne_551
    jal x0,wt_550
ne_551:
    addi x10,x0,1
wt_550:
    addi x3,x0,72
    beq x1,x3,ne_553
    jal x0,wt_552
ne_553:
    addi x10,x0,1
wt_552:
    addi x3,x0,81
    beq x1,x3,ne_555
    jal x0,wt_554
ne_555:
    addi x10,x0,1
wt_554:
    addi x3,x0,84
    beq x1,x3,ne_557
    jal x0,wt_556
ne_557:
    addi x10,x0,1
wt_556:
tn_541:
    lw x1,1028(x0)
    beq x1,x0,ne_559
    jal x0,bok_558
ne_559:
    addi x9,x0,1
bok_558:
    lw x1,872(x0)
    beq x1,x0,efl_560
    addi x9,x0,1
    addi x1,x1,-1
    sw x1,872(x0)
efl_560:
    sw x9,1080(x0)
    sw x10,1084(x0)
    lw x1,-2028(x0)
    sw x1,1076(x0)
# ---- 8) LED / HEX ----
    addi x1,x0,0
    beq x9,x0,le_561
    lw x1,8(x0)
le_561:
    sw x1,-960(x0)
    addi x1,x0,256
    beq x9,x0,le2_562
    addi x1,x0,0
le2_562:
    lw x2,876(x0)
    addi x3,x0,1
    sub x2,x3,x2
    sw x2,876(x0)
    beq x10,x0,le3_563
    beq x2,x0,le3_563
    addi x1,x1,254
le3_563:
    sw x1,-956(x0)
    addi x16,x0,16
    lw x1,856(x0)
    addi x1,x1,1
    sw x1,-1024(x0)
    sw x16,-1020(x0)
    lw x1,1020(x0)
    sw x16,-1016(x0)
    sub x2,x1,x0
    and x2,x2,x31
    beq x2,x0,ne_566
    jal x0,ht_564
ne_566:
    lw x2,264(x1)
    sw x2,-1016(x0)
ht_564:
    sw x16,-1012(x0)
    lw x1,1068(x0)
    sw x1,-1008(x0)
    lw x2,852(x0)
    add x2,x2,x2
    add x2,x2,x2
    add x2,x2,x2
    add x2,x2,x1
    add x2,x2,x2
    add x2,x2,x2
    lw x1,364(x2)
    addi x3,x0,0
    addi x4,x0,100
pc_567:
    sub x5,x1,x4
    and x5,x5,x31
    beq x5,x0,ne_570
    jal x0,pcd_568
ne_570:
    addi x1,x1,-100
    addi x3,x3,1
    jal x0,pc_567
pcd_568:
    sw x3,-1004(x0)
    add x6,x3,x0
    beq x3,x0,ne_571
    jal x0,pcb_569
ne_571:
    sw x16,-1004(x0)
pcb_569:
    addi x3,x0,0
    addi x4,x0,10
pc_572:
    sub x5,x1,x4
    and x5,x5,x31
    beq x5,x0,ne_575
    jal x0,pcd_573
ne_575:
    addi x1,x1,-10
    addi x3,x3,1
    jal x0,pc_572
pcd_573:
    sw x3,-1000(x0)
    add x7,x3,x6
    beq x7,x0,ne_576
    jal x0,pcb_574
ne_576:
    sw x16,-1000(x0)
pcb_574:
    sw x1,-996(x0)
# ---- 9) PC 시리얼 한 프레임 (대시보드 규격은 host/PROTOCOL.md) ----
txw_577:
    lw x1,-2024(x0)
    beq x1,x0,ne_578
    jal x0,txw_577
ne_578:
# K: 보정값 27개 + ; + SWAP/FLIP_X/FLIP_Y (부팅 뒤 첫 프레임, PC 보정값을 받았을 때)
    lw x1,1180(x0)
    beq x1,x0,kk_579
    sw x0,1180(x0)
    addi x13,x0,75
    sw x13,-948(x0)
    addi x2,x0,27
    addi x3,x0,56
kp_580:
    lw x4,0(x3)
    addi x17,x0,12
    addi x18,x0,0
pd_582:
    lw x16,0(x17)
    beq x16,x0,pdd_584
    addi x15,x0,0
pds_586:
    sub x14,x4,x16
    and x14,x14,x31
    beq x14,x0,ne_587
    jal x0,pdo_583
ne_587:
    sub x4,x4,x16
    addi x15,x15,1
    jal x0,pds_586
pdo_583:
    beq x15,x0,pd1_588
    addi x18,x0,1
pd1_588:
    addi x14,x0,1
    beq x16,x14,pd2_589
    beq x18,x0,pdn_585
pd2_589:
    addi x15,x15,48
    sw x15,-948(x0)
pdn_585:
    addi x17,x17,4
    jal x0,pd_582
pdd_584:
    addi x3,x3,4
    addi x2,x2,-1
    beq x2,x0,kd_581
    addi x13,x0,44
    sw x13,-948(x0)
    jal x0,kp_580
kd_581:
    addi x13,x0,59
    sw x13,-948(x0)
    addi x13,x0,48
    sw x13,-948(x0)
    addi x13,x0,48
    sw x13,-948(x0)
    addi x13,x0,48
    sw x13,-948(x0)
    addi x13,x0,10
    sw x13,-948(x0)
kk_579:
# M: 실제 적재 지도 25칸
    addi x13,x0,77
    sw x13,-948(x0)
    addi x12,x0,0
    addi x11,x0,46
    addi x14,x0,100
mc_590:
    sw x11,1320(x12)
    addi x12,x12,4
    beq x12,x14,ne_591
    jal x0,mc_590
ne_591:
    lw x1,732(x0)
    beq x1,x0,mm_592
    lw x2,752(x0)
    beq x2,x0,ne_593
    jal x0,mm_592
ne_593:
    lw x3,224(x0)
    lw x10,0(x1)
    addi x11,x0,1
    addi x12,x0,0
pt_594:
    and x14,x10,x11
    beq x14,x0,pts_595
    sw x3,1320(x12)
pts_595:
    add x11,x11,x11
    addi x12,x12,4
    addi x14,x0,100
    beq x12,x14,ne_596
    jal x0,pt_594
ne_596:
mm_592:
    lw x1,736(x0)
    beq x1,x0,mm_597
    lw x2,756(x0)
    beq x2,x0,ne_598
    jal x0,mm_597
ne_598:
    lw x3,228(x0)
    lw x10,0(x1)
    addi x11,x0,1
    addi x12,x0,0
pt_599:
    and x14,x10,x11
    beq x14,x0,pts_600
    sw x3,1320(x12)
pts_600:
    add x11,x11,x11
    addi x12,x12,4
    addi x14,x0,100
    beq x12,x14,ne_601
    jal x0,pt_599
ne_601:
mm_597:
    lw x1,740(x0)
    beq x1,x0,mm_602
    lw x2,760(x0)
    beq x2,x0,ne_603
    jal x0,mm_602
ne_603:
    lw x3,232(x0)
    lw x10,0(x1)
    addi x11,x0,1
    addi x12,x0,0
pt_604:
    and x14,x10,x11
    beq x14,x0,pts_605
    sw x3,1320(x12)
pts_605:
    add x11,x11,x11
    addi x12,x12,4
    addi x14,x0,100
    beq x12,x14,ne_606
    jal x0,pt_604
ne_606:
mm_602:
    lw x1,744(x0)
    beq x1,x0,mm_607
    lw x2,764(x0)
    beq x2,x0,ne_608
    jal x0,mm_607
ne_608:
    lw x3,236(x0)
    lw x10,0(x1)
    addi x11,x0,1
    addi x12,x0,0
pt_609:
    and x14,x10,x11
    beq x14,x0,pts_610
    sw x3,1320(x12)
pts_610:
    add x11,x11,x11
    addi x12,x12,4
    addi x14,x0,100
    beq x12,x14,ne_611
    jal x0,pt_609
ne_611:
mm_607:
    lw x1,748(x0)
    beq x1,x0,mm_612
    lw x2,768(x0)
    beq x2,x0,ne_613
    jal x0,mm_612
ne_613:
    lw x3,240(x0)
    lw x10,0(x1)
    addi x11,x0,1
    addi x12,x0,0
pt_614:
    and x14,x10,x11
    beq x14,x0,pts_615
    sw x3,1320(x12)
pts_615:
    add x11,x11,x11
    addi x12,x12,4
    addi x14,x0,100
    beq x12,x14,ne_616
    jal x0,pt_614
ne_616:
mm_612:
    addi x12,x0,0
    addi x14,x0,100
mp_617:
    lw x11,1320(x12)
    sw x11,-948(x0)
    addi x12,x12,4
    beq x12,x14,ne_618
    jal x0,mp_617
ne_618:
    addi x13,x0,10
    sw x13,-948(x0)
# R: 추천 배치 25칸 + 이동 수(0/1, - 없음, Z 불가). 옮길 화물은 소문자
    addi x13,x0,82
    sw x13,-948(x0)
    addi x12,x0,0
    addi x11,x0,46
    addi x14,x0,100
mc_619:
    sw x11,1320(x12)
    addi x12,x12,4
    beq x12,x14,ne_620
    jal x0,mc_619
ne_620:
    lw x1,1036(x0)
    beq x1,x0,rr_621
    lw x2,1032(x0)
    lw x3,224(x2)
    lw x10,0(x1)
    addi x11,x0,1
    addi x12,x0,0
pt_623:
    and x14,x10,x11
    beq x14,x0,pts_624
    sw x3,1320(x12)
pts_624:
    add x11,x11,x11
    addi x12,x12,4
    addi x14,x0,100
    beq x12,x14,ne_625
    jal x0,pt_623
ne_625:
    lw x2,1040(x0)
    sub x4,x2,x0
    and x4,x4,x31
    beq x4,x0,ne_626
    jal x0,rr_621
ne_626:
    lw x1,1044(x0)
    lw x3,244(x2)
    lw x10,0(x1)
    addi x11,x0,1
    addi x12,x0,0
pt_627:
    and x14,x10,x11
    beq x14,x0,pts_628
    sw x3,1320(x12)
pts_628:
    add x11,x11,x11
    addi x12,x12,4
    addi x14,x0,100
    beq x12,x14,ne_629
    jal x0,pt_627
ne_629:
rr_621:
    lw x1,1320(x0)
    addi x12,x0,0
    addi x14,x0,100
rp_630:
    lw x11,1320(x12)
    sw x11,-948(x0)
    addi x12,x12,4
    beq x12,x14,ne_631
    jal x0,rp_630
ne_631:
    lw x1,1048(x0)
    addi x2,x0,45
    sub x3,x1,x0
    and x3,x3,x31
    beq x3,x0,ne_634
    jal x0,rmv_632
ne_634:
    addi x2,x0,90
    addi x3,x0,2
    beq x1,x3,rmv_632
    addi x2,x1,48
rmv_632:
    sw x2,-948(x0)
    addi x13,x0,10
    sw x13,-948(x0)
# S: 모드, 대상, 배송 완료 수, 전체 수, 적재 검사(1/0), 오류(1/0)
    addi x13,x0,83
    sw x13,-948(x0)
    lw x1,856(x0)
    add x1,x1,x1
    add x1,x1,x1
    lw x2,348(x1)
    sw x2,-948(x0)
    lw x1,1020(x0)
    addi x2,x0,45
    sub x3,x1,x0
    and x3,x3,x31
    beq x3,x0,ne_636
    jal x0,st_635
ne_636:
    lw x2,224(x1)
st_635:
    sw x2,-948(x0)
    lw x1,1068(x0)
    addi x1,x1,48
    sw x1,-948(x0)
    lw x1,852(x0)
    addi x1,x1,48
    sw x1,-948(x0)
    lw x1,1028(x0)
    addi x1,x1,48
    sw x1,-948(x0)
    lw x1,1080(x0)
    addi x1,x1,48
    sw x1,-948(x0)
    addi x13,x0,10
    sw x13,-948(x0)
# P: 화물별 상태 글자 (C X A B P 순)
    addi x13,x0,80
    sw x13,-948(x0)
    lw x1,792(x0)
    sw x1,-948(x0)
    lw x1,796(x0)
    sw x1,-948(x0)
    lw x1,800(x0)
    sw x1,-948(x0)
    lw x1,804(x0)
    sw x1,-948(x0)
    lw x1,808(x0)
    sw x1,-948(x0)
    addi x13,x0,10
    sw x13,-948(x0)
# O: 배송 순서
    addi x13,x0,79
    sw x13,-948(x0)
    lw x2,852(x0)
    addi x3,x0,0
    add x2,x2,x2
    add x2,x2,x2
op_637:
    beq x3,x2,opd_638
    lw x4,832(x3)
    add x4,x4,x4
    add x4,x4,x4
    lw x4,224(x4)
    sw x4,-948(x0)
    addi x3,x3,4
    jal x0,op_637
opd_638:
    addi x13,x0,10
    sw x13,-948(x0)
# V: 탐색 후보 수, 걸린 사이클, 막히는 화물 수(공간만), 막히는 화물 수(최적)
    addi x13,x0,86
    sw x13,-948(x0)
    lw x1,1052(x0)
    addi x17,x0,12
    addi x18,x0,0
pd_639:
    lw x16,0(x17)
    beq x16,x0,pdd_641
    addi x15,x0,0
pds_643:
    sub x14,x1,x16
    and x14,x14,x31
    beq x14,x0,ne_644
    jal x0,pdo_640
ne_644:
    sub x1,x1,x16
    addi x15,x15,1
    jal x0,pds_643
pdo_640:
    beq x15,x0,pd1_645
    addi x18,x0,1
pd1_645:
    addi x14,x0,1
    beq x16,x14,pd2_646
    beq x18,x0,pdn_642
pd2_646:
    addi x15,x15,48
    sw x15,-948(x0)
pdn_642:
    addi x17,x17,4
    jal x0,pd_639
pdd_641:
    addi x13,x0,32
    sw x13,-948(x0)
    lw x1,1076(x0)
    lw x2,1072(x0)
    sub x1,x1,x2
    addi x17,x0,12
    addi x18,x0,0
pd_647:
    lw x16,0(x17)
    beq x16,x0,pdd_649
    addi x15,x0,0
pds_651:
    sub x14,x1,x16
    and x14,x14,x31
    beq x14,x0,ne_652
    jal x0,pdo_648
ne_652:
    sub x1,x1,x16
    addi x15,x15,1
    jal x0,pds_651
pdo_648:
    beq x15,x0,pd1_653
    addi x18,x0,1
pd1_653:
    addi x14,x0,1
    beq x16,x14,pd2_654
    beq x18,x0,pdn_650
pd2_654:
    addi x15,x15,48
    sw x15,-948(x0)
pdn_650:
    addi x17,x17,4
    jal x0,pd_647
pdd_649:
    addi x13,x0,32
    sw x13,-948(x0)
    lw x1,1060(x0)
    sub x2,x1,x0
    and x2,x2,x31
    beq x2,x0,ne_657
    jal x0,vb_655
ne_657:
    addi x17,x0,12
    addi x18,x0,0
pd_658:
    lw x16,0(x17)
    beq x16,x0,pdd_660
    addi x15,x0,0
pds_662:
    sub x14,x1,x16
    and x14,x14,x31
    beq x14,x0,ne_663
    jal x0,pdo_659
ne_663:
    sub x1,x1,x16
    addi x15,x15,1
    jal x0,pds_662
pdo_659:
    beq x15,x0,pd1_664
    addi x18,x0,1
pd1_664:
    addi x14,x0,1
    beq x16,x14,pd2_665
    beq x18,x0,pdn_661
pd2_665:
    addi x15,x15,48
    sw x15,-948(x0)
pdn_661:
    addi x17,x17,4
    jal x0,pd_658
pdd_660:
    jal x0,vb2_656
vb_655:
    addi x13,x0,45
    sw x13,-948(x0)
vb2_656:
    addi x13,x0,32
    sw x13,-948(x0)
    lw x1,1064(x0)
    sub x2,x1,x0
    and x2,x2,x31
    beq x2,x0,ne_668
    jal x0,vb_666
ne_668:
    addi x17,x0,12
    addi x18,x0,0
pd_669:
    lw x16,0(x17)
    beq x16,x0,pdd_671
    addi x15,x0,0
pds_673:
    sub x14,x1,x16
    and x14,x14,x31
    beq x14,x0,ne_674
    jal x0,pdo_670
ne_674:
    sub x1,x1,x16
    addi x15,x15,1
    jal x0,pds_673
pdo_670:
    beq x15,x0,pd1_675
    addi x18,x0,1
pd1_675:
    addi x14,x0,1
    beq x16,x14,pd2_676
    beq x18,x0,pdn_672
pd2_676:
    addi x15,x15,48
    sw x15,-948(x0)
pdn_672:
    addi x17,x17,4
    jal x0,pd_669
pdd_671:
    jal x0,vb2_667
vb_666:
    addi x13,x0,45
    sw x13,-948(x0)
vb2_667:
    addi x13,x0,10
    sw x13,-948(x0)
# T: 태그 원좌표 id,x,y; (보정용)
    addi x13,x0,84
    sw x13,-948(x0)
    lw x2,1188(x0)
    addi x3,x0,1192
tp_677:
    beq x2,x0,tpd_678
    lw x4,0(x3)
    addi x17,x0,12
    addi x18,x0,0
pd_679:
    lw x16,0(x17)
    beq x16,x0,pdd_681
    addi x15,x0,0
pds_683:
    sub x14,x4,x16
    and x14,x14,x31
    beq x14,x0,ne_684
    jal x0,pdo_680
ne_684:
    sub x4,x4,x16
    addi x15,x15,1
    jal x0,pds_683
pdo_680:
    beq x15,x0,pd1_685
    addi x18,x0,1
pd1_685:
    addi x14,x0,1
    beq x16,x14,pd2_686
    beq x18,x0,pdn_682
pd2_686:
    addi x15,x15,48
    sw x15,-948(x0)
pdn_682:
    addi x17,x17,4
    jal x0,pd_679
pdd_681:
    addi x13,x0,44
    sw x13,-948(x0)
    lw x4,4(x3)
    addi x17,x0,12
    addi x18,x0,0
pd_687:
    lw x16,0(x17)
    beq x16,x0,pdd_689
    addi x15,x0,0
pds_691:
    sub x14,x4,x16
    and x14,x14,x31
    beq x14,x0,ne_692
    jal x0,pdo_688
ne_692:
    sub x4,x4,x16
    addi x15,x15,1
    jal x0,pds_691
pdo_688:
    beq x15,x0,pd1_693
    addi x18,x0,1
pd1_693:
    addi x14,x0,1
    beq x16,x14,pd2_694
    beq x18,x0,pdn_690
pd2_694:
    addi x15,x15,48
    sw x15,-948(x0)
pdn_690:
    addi x17,x17,4
    jal x0,pd_687
pdd_689:
    addi x13,x0,44
    sw x13,-948(x0)
    lw x4,8(x3)
    addi x17,x0,12
    addi x18,x0,0
pd_695:
    lw x16,0(x17)
    beq x16,x0,pdd_697
    addi x15,x0,0
pds_699:
    sub x14,x4,x16
    and x14,x14,x31
    beq x14,x0,ne_700
    jal x0,pdo_696
ne_700:
    sub x4,x4,x16
    addi x15,x15,1
    jal x0,pds_699
pdo_696:
    beq x15,x0,pd1_701
    addi x18,x0,1
pd1_701:
    addi x14,x0,1
    beq x16,x14,pd2_702
    beq x18,x0,pdn_698
pd2_702:
    addi x15,x15,48
    sw x15,-948(x0)
pdn_698:
    addi x17,x17,4
    jal x0,pd_695
pdd_697:
    addi x13,x0,59
    sw x13,-948(x0)
    addi x3,x3,16
    addi x2,x2,-1
    jal x0,tp_677
tpd_678:
    addi x13,x0,10
    sw x13,-948(x0)
# E: 이번 프레임 이벤트 (코드 + 화물 글자)
    addi x2,x0,0
    lw x3,1420(x0)
ep_703:
    beq x2,x3,epd_704
    addi x13,x0,69
    sw x13,-948(x0)
    lw x4,1424(x2)
    sw x4,-948(x0)
    lw x4,1428(x2)
    beq x4,x0,epn_705
    sw x4,-948(x0)
epn_705:
    addi x13,x0,10
    sw x13,-948(x0)
    addi x2,x2,8
    jal x0,ep_703
epd_704:
    jal x0,wait
