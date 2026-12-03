# cargo.s - CARGO FIT 엔진 (cargo_gen.py 가 만든 파일, 직접 고치지 말 것)
# P1 CORE 8개 명령만: add sub and addi lw sw beq jal
start:
    lw x31,4(x0)
    addi x1,x0,608
    addi x2,x0,1392
clr_1:
    sw x0,0(x1)
    addi x1,x1,4
    beq x1,x2,ne_2
    jal x0,clr_1
ne_2:
    addi x1,x0,0
    sw x1,788(x0)
    addi x1,x0,1
    sw x1,728(x0)
    addi x1,x0,1
    sw x1,792(x0)
    addi x1,x0,1
    sw x1,732(x0)
    addi x1,x0,2
    sw x1,796(x0)
    addi x1,x0,1
    sw x1,736(x0)
    addi x1,x0,3
    sw x1,800(x0)
    addi x1,x0,1
    sw x1,740(x0)
    addi x1,x0,4
    sw x1,808(x0)
    lw x1,-2048(x0)
    sw x1,816(x0)
    lw x1,-2036(x0)
    sw x1,820(x0)
    lw x1,-2032(x0)
    sw x1,824(x0)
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
wait:
    lw x1,-2040(x0)
# 카메라 오류 때 배치는 보존하고 관측 확정과 버튼 입력을 다시 시작
    beq x1,x0,wait_frame
    lw x2,1088(x0)
    beq x2,x0,ne_3
    jal x0,wait
ne_3:
    sw x1,1088(x0)
    sw x0,628(x0)
    sw x0,668(x0)
    sw x0,648(x0)
    sw x0,632(x0)
    sw x0,672(x0)
    sw x0,652(x0)
    sw x0,636(x0)
    sw x0,676(x0)
    sw x0,656(x0)
    sw x0,640(x0)
    sw x0,680(x0)
    sw x0,660(x0)
    sw x0,644(x0)
    sw x0,684(x0)
    sw x0,664(x0)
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
    lw x2,816(x0)
    beq x1,x2,wait
# 시퀀스가 일정한 스냅샷만 사용. 판정과 원좌표 출력이 같은 프레임을 읽음.
    lw x4,-2044(x0)
    sw x4,1092(x0)
    addi x5,x0,1096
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
    beq x1,x2,ne_4
    jal x0,wait
ne_4:
    lw x2,-2040(x0)
    beq x2,x0,ne_5
    jal x0,wait
ne_5:
    sw x1,816(x0)
    lw x2,1088(x0)
    beq x2,x0,frame_ready
    lw x2,-2036(x0)
    sw x2,820(x0)
    lw x2,-2032(x0)
    sw x2,824(x0)
    sw x0,1088(x0)
frame_ready:
    lw x1,-2028(x0)
    sw x1,1028(x0)
    sw x0,1324(x0)
# ---- 1) 인식: 태그 -> 화물, 화면 좌표 -> 격자 칸 / 확인대 ----
    sw x0,608(x0)
    sw x0,836(x0)
    sw x0,916(x0)
    sw x0,612(x0)
    sw x0,840(x0)
    sw x0,920(x0)
    sw x0,616(x0)
    sw x0,844(x0)
    sw x0,924(x0)
    sw x0,620(x0)
    sw x0,848(x0)
    sw x0,928(x0)
    sw x0,624(x0)
    sw x0,852(x0)
    sw x0,932(x0)
    lw x2,1092(x0)
    addi x3,x0,1096
blk:
    beq x2,x0,blk_done
    lw x4,0(x3)
    lw x5,4(x3)
    lw x6,8(x3)
    addi x7,x0,-16
    and x7,x4,x7
    beq x7,x0,ne_6
    jal x0,blk_next
ne_6:
    add x7,x4,x4
    add x7,x7,x7
    lw x7,276(x7)
    beq x7,x0,blk_next
    addi x30,x0,0
    addi x12,x0,16
    sub x13,x7,x12
    and x13,x13,x31
    beq x13,x0,ne_8
    jal x0,sec_7
ne_8:
    addi x30,x0,1
    addi x7,x7,-15
sec_7:
    addi x7,x7,-1
    add x29,x7,x7
    add x29,x29,x29
    lw x28,156(x29)
    lw x8,0(x28)
    sub x9,x6,x8
    and x9,x9,x31
    beq x9,x0,ne_9
    jal x0,blk_next
ne_9:
    lw x8,20(x28)
    sub x9,x6,x8
    and x9,x9,x31
    beq x9,x0,blk_next
    addi x9,x0,0
    lw x8,4(x28)
    sub x10,x6,x8
    and x10,x10,x31
    beq x10,x0,ne_11
    jal x0,row_10
ne_11:
    addi x9,x9,1
row_10:
    lw x8,8(x28)
    sub x10,x6,x8
    and x10,x10,x31
    beq x10,x0,ne_13
    jal x0,row_12
ne_13:
    addi x9,x9,1
row_12:
    lw x8,12(x28)
    sub x10,x6,x8
    and x10,x10,x31
    beq x10,x0,ne_15
    jal x0,row_14
ne_15:
    addi x9,x9,1
row_14:
    lw x8,16(x28)
    sub x10,x6,x8
    and x10,x10,x31
    beq x10,x0,ne_17
    jal x0,row_16
ne_17:
    addi x9,x9,1
row_16:
    lw x8,24(x28)
    sub x10,x5,x8
    and x10,x10,x31
    beq x10,x0,ne_18
    jal x0,blk_next
ne_18:
    addi x8,x0,285
    sub x10,x5,x8
    and x10,x10,x31
    beq x10,x0,blk_next
    lw x8,44(x28)
    sub x10,x5,x8
    and x10,x10,x31
    beq x10,x0,blk_pad
    addi x10,x0,0
    lw x8,28(x28)
    sub x11,x5,x8
    and x11,x11,x31
    beq x11,x0,ne_20
    jal x0,col_19
ne_20:
    addi x10,x10,1
col_19:
    lw x8,32(x28)
    sub x11,x5,x8
    and x11,x11,x31
    beq x11,x0,ne_22
    jal x0,col_21
ne_22:
    addi x10,x10,1
col_21:
    lw x8,36(x28)
    sub x11,x5,x8
    and x11,x11,x31
    beq x11,x0,ne_24
    jal x0,col_23
ne_24:
    addi x10,x10,1
col_23:
    lw x8,40(x28)
    sub x11,x5,x8
    and x11,x11,x31
    beq x11,x0,ne_26
    jal x0,col_25
ne_26:
    addi x10,x10,1
col_25:
    addi x12,x0,1
tag_cell:
    add x11,x9,x9
    add x11,x11,x11
    add x11,x11,x9
    add x11,x11,x10
    beq x30,x0,blk_prim
    sw x9,936(x29)
    sw x10,956(x29)
    sw x12,916(x29)
    jal x0,blk_next
blk_prim:
    lw x13,176(x29)
    beq x13,x0,blk_single
    sw x9,856(x29)
    sw x10,876(x29)
    sw x11,896(x29)
    sw x12,836(x29)
    jal x0,blk_next
blk_single:
    lw x12,548(x29)
    add x11,x11,x11
    add x11,x11,x11
    add x12,x12,x11
    lw x12,0(x12)
    beq x12,x0,blk_next
    sw x12,608(x29)
    jal x0,blk_next
blk_pad:
    lw x13,176(x29)
    beq x13,x0,pad_center
    addi x10,x0,0
    addi x8,x0,225
    sub x11,x5,x8
    and x11,x11,x31
    beq x11,x0,ne_28
    jal x0,padcol_27
ne_28:
    addi x10,x10,1
padcol_27:
    addi x8,x0,255
    sub x11,x5,x8
    and x11,x11,x31
    beq x11,x0,ne_30
    jal x0,padcol_29
ne_30:
    addi x10,x10,1
padcol_29:
    addi x12,x0,2
    jal x0,tag_cell
pad_center:
    addi x8,x0,225
    sub x11,x5,x8
    and x11,x11,x31
    beq x11,x0,ne_31
    jal x0,blk_next
ne_31:
    addi x8,x0,255
    sub x11,x8,x5
    and x11,x11,x31
    beq x11,x0,ne_32
    jal x0,blk_next
ne_32:
    addi x8,x0,61
    sub x11,x6,x8
    and x11,x11,x31
    beq x11,x0,ne_33
    jal x0,blk_next
ne_33:
    addi x8,x0,148
    sub x11,x8,x6
    and x11,x11,x31
    beq x11,x0,ne_34
    jal x0,blk_next
ne_34:
    addi x12,x0,1
    sw x12,608(x29)
blk_next:
    addi x3,x3,16
    addi x2,x2,-1
    jal x0,blk
blk_done:
# 태그 2개 화물: 두 태그의 상대 위치로 회전 판별
    lw x1,840(x0)
    beq x1,x0,xd_35
    lw x6,920(x0)
    beq x1,x6,ne_36
    jal x0,xd_35
ne_36:
    lw x1,940(x0)
    lw x2,860(x0)
    sub x1,x1,x2
    addi x1,x1,2
    lw x3,960(x0)
    lw x2,880(x0)
    sub x3,x3,x2
    addi x3,x3,2
    addi x4,x0,5
    sub x5,x1,x0
    and x5,x5,x31
    beq x5,x0,ne_37
    jal x0,xd_35
ne_37:
    sub x5,x1,x4
    and x5,x5,x31
    beq x5,x0,xd_35
    sub x5,x3,x0
    and x5,x5,x31
    beq x5,x0,ne_38
    jal x0,xd_35
ne_38:
    sub x5,x3,x4
    and x5,x5,x31
    beq x5,x0,xd_35
    add x2,x1,x1
    add x2,x2,x2
    add x2,x2,x1
    add x2,x2,x3
    add x2,x2,x2
    add x2,x2,x2
    lw x3,200(x0)
    add x2,x2,x3
    lw x2,0(x2)
    beq x2,x0,xd_35
    addi x2,x2,-1
    lw x3,552(x0)
    add x2,x2,x3
    lw x3,900(x0)
    add x3,x3,x3
    add x3,x3,x3
    add x2,x2,x3
    lw x2,0(x2)
    beq x2,x0,xd_35
    addi x1,x0,1
    beq x6,x1,xo_39
    lw x3,0(x2)
    lw x4,152(x0)
    and x3,x3,x4
    beq x3,x0,ne_40
    jal x0,xd_35
ne_40:
    addi x2,x0,1
xo_39:
    sw x2,612(x0)
xd_35:
    lw x1,844(x0)
    beq x1,x0,xd_41
    lw x6,924(x0)
    beq x1,x6,ne_42
    jal x0,xd_41
ne_42:
    lw x1,944(x0)
    lw x2,864(x0)
    sub x1,x1,x2
    addi x1,x1,2
    lw x3,964(x0)
    lw x2,884(x0)
    sub x3,x3,x2
    addi x3,x3,2
    addi x4,x0,5
    sub x5,x1,x0
    and x5,x5,x31
    beq x5,x0,ne_43
    jal x0,xd_41
ne_43:
    sub x5,x1,x4
    and x5,x5,x31
    beq x5,x0,xd_41
    sub x5,x3,x0
    and x5,x5,x31
    beq x5,x0,ne_44
    jal x0,xd_41
ne_44:
    sub x5,x3,x4
    and x5,x5,x31
    beq x5,x0,xd_41
    add x2,x1,x1
    add x2,x2,x2
    add x2,x2,x1
    add x2,x2,x3
    add x2,x2,x2
    add x2,x2,x2
    lw x3,204(x0)
    add x2,x2,x3
    lw x2,0(x2)
    beq x2,x0,xd_41
    addi x2,x2,-1
    lw x3,556(x0)
    add x2,x2,x3
    lw x3,904(x0)
    add x3,x3,x3
    add x3,x3,x3
    add x2,x2,x3
    lw x2,0(x2)
    beq x2,x0,xd_41
    addi x1,x0,1
    beq x6,x1,xo_45
    lw x3,0(x2)
    lw x4,152(x0)
    and x3,x3,x4
    beq x3,x0,ne_46
    jal x0,xd_41
ne_46:
    addi x2,x0,1
xo_45:
    sw x2,616(x0)
xd_41:
    lw x1,848(x0)
    beq x1,x0,xd_47
    lw x6,928(x0)
    beq x1,x6,ne_48
    jal x0,xd_47
ne_48:
    lw x1,948(x0)
    lw x2,868(x0)
    sub x1,x1,x2
    addi x1,x1,2
    lw x3,968(x0)
    lw x2,888(x0)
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
    lw x3,208(x0)
    add x2,x2,x3
    lw x2,0(x2)
    beq x2,x0,xd_47
    addi x2,x2,-1
    lw x3,560(x0)
    add x2,x2,x3
    lw x3,908(x0)
    add x3,x3,x3
    add x3,x3,x3
    add x2,x2,x3
    lw x2,0(x2)
    beq x2,x0,xd_47
    addi x1,x0,1
    beq x6,x1,xo_51
    lw x3,0(x2)
    lw x4,152(x0)
    and x3,x3,x4
    beq x3,x0,ne_52
    jal x0,xd_47
ne_52:
    addi x2,x0,1
xo_51:
    sw x2,620(x0)
xd_47:
# ---- 2) 흔들림 거르기: 같은 관측이 K 프레임 연속이면 확정. 못 봄(0)은 하차가 아님 ----
    lw x1,608(x0)
    lw x2,628(x0)
    lw x3,648(x0)
    beq x1,x2,db_53
    sw x1,628(x0)
    addi x3,x0,1
    jal x0,dbc_54
db_53:
    addi x3,x3,1
dbc_54:
    sw x3,648(x0)
    addi x4,x0,2
    sub x5,x3,x4
    and x5,x5,x31
    beq x5,x0,ne_58
    jal x0,dbn_55
ne_58:
    sw x1,668(x0)
dbn_55:
    lw x1,668(x0)
    beq x1,x0,dbk_57
    addi x2,x0,1
    beq x1,x2,ne_59
    jal x0,dba_56
ne_59:
    sw x0,688(x0)
    jal x0,dbk_57
dba_56:
    sw x1,688(x0)
dbk_57:
    lw x1,612(x0)
    lw x2,632(x0)
    lw x3,652(x0)
    beq x1,x2,db_60
    sw x1,632(x0)
    addi x3,x0,1
    jal x0,dbc_61
db_60:
    addi x3,x3,1
dbc_61:
    sw x3,652(x0)
    addi x4,x0,2
    sub x5,x3,x4
    and x5,x5,x31
    beq x5,x0,ne_65
    jal x0,dbn_62
ne_65:
    sw x1,672(x0)
dbn_62:
    lw x1,672(x0)
    beq x1,x0,dbk_64
    addi x2,x0,1
    beq x1,x2,ne_66
    jal x0,dba_63
ne_66:
    sw x0,692(x0)
    jal x0,dbk_64
dba_63:
    sw x1,692(x0)
dbk_64:
    lw x1,616(x0)
    lw x2,636(x0)
    lw x3,656(x0)
    beq x1,x2,db_67
    sw x1,636(x0)
    addi x3,x0,1
    jal x0,dbc_68
db_67:
    addi x3,x3,1
dbc_68:
    sw x3,656(x0)
    addi x4,x0,2
    sub x5,x3,x4
    and x5,x5,x31
    beq x5,x0,ne_72
    jal x0,dbn_69
ne_72:
    sw x1,676(x0)
dbn_69:
    lw x1,676(x0)
    beq x1,x0,dbk_71
    addi x2,x0,1
    beq x1,x2,ne_73
    jal x0,dba_70
ne_73:
    sw x0,696(x0)
    jal x0,dbk_71
dba_70:
    sw x1,696(x0)
dbk_71:
    lw x1,620(x0)
    lw x2,640(x0)
    lw x3,660(x0)
    beq x1,x2,db_74
    sw x1,640(x0)
    addi x3,x0,1
    jal x0,dbc_75
db_74:
    addi x3,x3,1
dbc_75:
    sw x3,660(x0)
    addi x4,x0,2
    sub x5,x3,x4
    and x5,x5,x31
    beq x5,x0,ne_79
    jal x0,dbn_76
ne_79:
    sw x1,680(x0)
dbn_76:
    lw x1,680(x0)
    beq x1,x0,dbk_78
    addi x2,x0,1
    beq x1,x2,ne_80
    jal x0,dba_77
ne_80:
    sw x0,700(x0)
    jal x0,dbk_78
dba_77:
    sw x1,700(x0)
dbk_78:
    lw x1,624(x0)
    lw x2,644(x0)
    lw x3,664(x0)
    beq x1,x2,db_81
    sw x1,644(x0)
    addi x3,x0,1
    jal x0,dbc_82
db_81:
    addi x3,x3,1
dbc_82:
    sw x3,664(x0)
    addi x4,x0,2
    sub x5,x3,x4
    and x5,x5,x31
    beq x5,x0,ne_86
    jal x0,dbn_83
ne_86:
    sw x1,684(x0)
dbn_83:
    lw x1,684(x0)
    beq x1,x0,dbk_85
    addi x2,x0,1
    beq x1,x2,ne_87
    jal x0,dba_84
ne_87:
    sw x0,704(x0)
    jal x0,dbk_85
dba_84:
    sw x1,704(x0)
dbk_85:
# ---- 3) 배송 대상, 현재 적재 상태 검사, 버튼 ----
    addi x1,x0,-1
    sw x1,976(x0)
    addi x2,x0,0
    lw x3,808(x0)
    add x3,x3,x3
    add x3,x3,x3
ft_88:
    beq x2,x3,ftd_90
    lw x4,788(x2)
    add x4,x4,x4
    add x4,x4,x4
    lw x5,708(x4)
    beq x5,x0,ftf_89
    addi x2,x2,4
    jal x0,ft_88
ftf_89:
    sw x4,976(x0)
    sw x2,980(x0)
ftd_90:
    addi x27,x0,1
    addi x20,x0,0
    lw x21,688(x0)
    beq x21,x0,occ_95
    lw x22,708(x0)
    beq x22,x0,ne_96
    jal x0,occ_95
ne_96:
    lw x22,0(x21)
    and x23,x20,x22
    beq x23,x0,ne_97
    jal x0,ckf_93
ne_97:
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_95:
    lw x21,692(x0)
    beq x21,x0,occ_98
    lw x22,712(x0)
    beq x22,x0,ne_99
    jal x0,occ_98
ne_99:
    lw x22,0(x21)
    and x23,x20,x22
    beq x23,x0,ne_100
    jal x0,ckf_93
ne_100:
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_98:
    lw x21,696(x0)
    beq x21,x0,occ_101
    lw x22,716(x0)
    beq x22,x0,ne_102
    jal x0,occ_101
ne_102:
    lw x22,0(x21)
    and x23,x20,x22
    beq x23,x0,ne_103
    jal x0,ckf_93
ne_103:
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_101:
    lw x21,700(x0)
    beq x21,x0,occ_104
    lw x22,720(x0)
    beq x22,x0,ne_105
    jal x0,occ_104
ne_105:
    lw x22,0(x21)
    and x23,x20,x22
    beq x23,x0,ne_106
    jal x0,ckf_93
ne_106:
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_104:
    lw x21,704(x0)
    beq x21,x0,occ_107
    lw x22,724(x0)
    beq x22,x0,ne_108
    jal x0,occ_107
ne_108:
    lw x22,0(x21)
    and x23,x20,x22
    beq x23,x0,ne_109
    jal x0,ckf_93
ne_109:
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_107:
    lw x24,808(x0)
    addi x25,x0,788
ck_91:
    beq x24,x0,ckd_94
    lw x21,0(x25)
    add x21,x21,x21
    add x21,x21,x21
    lw x22,708(x21)
    beq x22,x0,ne_110
    jal x0,ckn_92
ne_110:
    lw x26,688(x21)
    beq x26,x0,ckn_92
    lw x22,0(x26)
    and x23,x20,x22
    sub x20,x20,x23
    lw x22,4(x26)
    and x22,x22,x20
    beq x22,x0,ne_111
    jal x0,ckf_93
ne_111:
ckn_92:
    addi x25,x25,4
    addi x24,x24,-1
    jal x0,ck_91
ckf_93:
    addi x27,x0,0
ckd_94:
    sw x27,984(x0)
    lw x1,-2036(x0)
    lw x2,820(x0)
    beq x1,x2,k1d_112
    sw x1,820(x0)
# 인계 버튼: 배송 중, 최신 관측과 확정 위치가 모두 확인대일 때만 완료
    lw x1,812(x0)
    addi x2,x0,1
    beq x1,x2,ne_114
    jal x0,k1d_112
ne_114:
    lw x4,976(x0)
    sub x5,x4,x0
    and x5,x5,x31
    beq x5,x0,ne_115
    jal x0,k1d_112
ne_115:
    lw x5,668(x4)
    addi x6,x0,1
    beq x5,x6,ne_116
    jal x0,k1d_112
ne_116:
    lw x5,608(x4)
    beq x5,x6,ne_117
    jal x0,k1d_112
ne_117:
    sw x6,708(x4)
    sw x0,688(x4)
    lw x11,1324(x0)
    addi x12,x0,64
    beq x11,x12,ev_118
    addi x12,x0,68
    sw x12,1328(x11)
    lw x12,216(x4)
    sw x12,1332(x11)
    addi x11,x11,8
    sw x11,1324(x0)
ev_118:
k1d_112:
    lw x1,-2032(x0)
    lw x2,824(x0)
    beq x1,x2,k2d_113
    sw x1,824(x0)
    lw x1,812(x0)
    beq x1,x0,ne_121
    jal x0,m1_119
ne_121:
# 모드 버튼(적재 중): 누락 검사 후 출발
    addi x9,x0,0
    addi x2,x0,0
    lw x3,808(x0)
    add x3,x3,x3
    add x3,x3,x3
cl_122:
    beq x2,x3,cld_125
    lw x4,788(x2)
    add x4,x4,x4
    add x4,x4,x4
    lw x5,708(x4)
    beq x5,x0,ne_126
    jal x0,cln_124
ne_126:
    lw x5,688(x4)
    beq x5,x0,clm_123
    lw x6,668(x4)
    beq x6,x5,ne_127
    jal x0,clm_123
ne_127:
    lw x6,608(x4)
    beq x6,x5,cln_124
clm_123:
    addi x9,x9,1
    lw x11,1324(x0)
    addi x12,x0,64
    beq x11,x12,ev_128
    addi x12,x0,77
    sw x12,1328(x11)
    lw x12,216(x4)
    sw x12,1332(x11)
    addi x11,x11,8
    sw x11,1324(x0)
ev_128:
cln_124:
    addi x2,x2,4
    jal x0,cl_122
cld_125:
    beq x9,x0,ne_131
    jal x0,miss_129
ne_131:
    lw x1,984(x0)
    beq x1,x0,bad_130
    addi x1,x0,1
    sw x1,812(x0)
    lw x11,1324(x0)
    addi x12,x0,64
    beq x11,x12,ev_132
    addi x12,x0,71
    sw x12,1328(x11)
    addi x12,x0,0
    sw x12,1332(x11)
    addi x11,x11,8
    sw x11,1324(x0)
ev_132:
    jal x0,k2d_113
bad_130:
    lw x11,1324(x0)
    addi x12,x0,64
    beq x11,x12,ev_133
    addi x12,x0,66
    sw x12,1328(x11)
    addi x12,x0,0
    sw x12,1332(x11)
    addi x11,x11,8
    sw x11,1324(x0)
ev_133:
miss_129:
    addi x1,x0,8
    sw x1,828(x0)
    jal x0,k2d_113
m1_119:
    addi x2,x0,1
    beq x1,x2,ne_134
    jal x0,m2_120
ne_134:
# 모드 버튼(배송 중): 픽업 모드
    lw x1,744(x0)
    beq x1,x0,ne_135
    jal x0,k2d_113
ne_135:
    lw x1,724(x0)
    beq x1,x0,ne_136
    jal x0,k2d_113
ne_136:
    lw x1,976(x0)
    sub x5,x1,x0
    and x5,x5,x31
    beq x5,x0,ne_137
    jal x0,k2d_113
ne_137:
    lw x2,808(x0)
    add x2,x2,x2
    add x2,x2,x2
    lw x3,980(x0)
    addi x3,x3,4
sh_138:
    beq x2,x3,shd_139
    lw x4,784(x2)
    sw x4,788(x2)
    addi x2,x2,-4
    jal x0,sh_138
shd_139:
    addi x4,x0,4
    sw x4,788(x3)
    lw x2,808(x0)
    addi x2,x2,1
    sw x2,808(x0)
    addi x1,x0,1
    sw x1,744(x0)
    addi x1,x0,2
    sw x1,812(x0)
    addi x4,x0,16
    lw x11,1324(x0)
    addi x12,x0,64
    beq x11,x12,ev_140
    addi x12,x0,81
    sw x12,1328(x11)
    lw x12,216(x4)
    sw x12,1332(x11)
    addi x11,x11,8
    sw x11,1324(x0)
ev_140:
    sw x0,1076(x0)
    jal x0,k2d_113
m2_120:
    addi x2,x0,2
    beq x1,x2,ne_141
    jal x0,k2d_113
ne_141:
# 모드 버튼(픽업 중, 아직 안 실음): 픽업 취소. 진입 직후 3초(15프레임)는 무시 -> 두 번 눌림으로 취소되지 않게
    lw x1,1076(x0)
    addi x2,x0,15
    sub x3,x1,x2
    and x3,x3,x31
    beq x3,x0,ne_142
    jal x0,k2d_113
ne_142:
    lw x1,704(x0)
    beq x1,x0,ne_143
    jal x0,k2d_113
ne_143:
    addi x2,x0,0
    lw x3,808(x0)
    add x3,x3,x3
    add x3,x3,x3
    addi x6,x0,4
rm_144:
    beq x2,x3,rmd_146
    lw x4,788(x2)
    beq x4,x6,rmf_145
    addi x2,x2,4
    jal x0,rm_144
rmf_145:
    addi x3,x3,-4
sl_147:
    beq x2,x3,sld_148
    lw x4,792(x2)
    sw x4,788(x2)
    addi x2,x2,4
    jal x0,sl_147
sld_148:
    lw x2,808(x0)
    addi x2,x2,-1
    sw x2,808(x0)
rmd_146:
    sw x0,744(x0)
    addi x1,x0,1
    sw x1,1080(x0)
    sw x1,812(x0)
    addi x4,x0,16
    lw x11,1324(x0)
    addi x12,x0,64
    beq x11,x12,ev_149
    addi x12,x0,67
    sw x12,1328(x11)
    lw x12,216(x4)
    sw x12,1332(x11)
    addi x11,x11,8
    sw x11,1324(x0)
ev_149:
k2d_113:
# 픽업 취소 뒤 확인대에서 P가 빠진 것을 확인하면 자동 진입을 다시 허용
    addi x2,x0,1
    lw x1,1080(x0)
    beq x1,x0,apal_151
    lw x1,684(x0)
    beq x1,x2,ap_150
    lw x1,624(x0)
    beq x1,x2,ap_150
    sw x0,1080(x0)
apal_151:
# 배송 중 픽업 화물이 확인대에서 확인되면 자동 픽업 모드
    lw x1,812(x0)
    beq x1,x2,ne_152
    jal x0,ap_150
ne_152:
    lw x1,684(x0)
    beq x1,x2,ne_153
    jal x0,ap_150
ne_153:
    lw x1,624(x0)
    beq x1,x2,ne_154
    jal x0,ap_150
ne_154:
    lw x1,744(x0)
    beq x1,x0,ne_155
    jal x0,ap_150
ne_155:
    lw x1,724(x0)
    beq x1,x0,ne_156
    jal x0,ap_150
ne_156:
    lw x1,976(x0)
    sub x5,x1,x0
    and x5,x5,x31
    beq x5,x0,ne_157
    jal x0,ap_150
ne_157:
    lw x2,808(x0)
    add x2,x2,x2
    add x2,x2,x2
    lw x3,980(x0)
    addi x3,x3,4
sh_158:
    beq x2,x3,shd_159
    lw x4,784(x2)
    sw x4,788(x2)
    addi x2,x2,-4
    jal x0,sh_158
shd_159:
    addi x4,x0,4
    sw x4,788(x3)
    lw x2,808(x0)
    addi x2,x2,1
    sw x2,808(x0)
    addi x1,x0,1
    sw x1,744(x0)
    addi x1,x0,2
    sw x1,812(x0)
    addi x4,x0,16
    lw x11,1324(x0)
    addi x12,x0,64
    beq x11,x12,ev_160
    addi x12,x0,81
    sw x12,1328(x11)
    lw x12,216(x4)
    sw x12,1332(x11)
    addi x11,x11,8
    sw x11,1324(x0)
ev_160:
    sw x0,1076(x0)
ap_150:
# ---- 4) 자동 전환: 픽업 화물 적재 완료 -> 배송, 모두 배송 -> 종료 ----
    addi x1,x0,-1
    sw x1,976(x0)
    addi x2,x0,0
    lw x3,808(x0)
    add x3,x3,x3
    add x3,x3,x3
ft_161:
    beq x2,x3,ftd_163
    lw x4,788(x2)
    add x4,x4,x4
    add x4,x4,x4
    lw x5,708(x4)
    beq x5,x0,ftf_162
    addi x2,x2,4
    jal x0,ft_161
ftf_162:
    sw x4,976(x0)
    sw x2,980(x0)
ftd_163:
    addi x27,x0,1
    addi x20,x0,0
    lw x21,688(x0)
    beq x21,x0,occ_168
    lw x22,708(x0)
    beq x22,x0,ne_169
    jal x0,occ_168
ne_169:
    lw x22,0(x21)
    and x23,x20,x22
    beq x23,x0,ne_170
    jal x0,ckf_166
ne_170:
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_168:
    lw x21,692(x0)
    beq x21,x0,occ_171
    lw x22,712(x0)
    beq x22,x0,ne_172
    jal x0,occ_171
ne_172:
    lw x22,0(x21)
    and x23,x20,x22
    beq x23,x0,ne_173
    jal x0,ckf_166
ne_173:
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_171:
    lw x21,696(x0)
    beq x21,x0,occ_174
    lw x22,716(x0)
    beq x22,x0,ne_175
    jal x0,occ_174
ne_175:
    lw x22,0(x21)
    and x23,x20,x22
    beq x23,x0,ne_176
    jal x0,ckf_166
ne_176:
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_174:
    lw x21,700(x0)
    beq x21,x0,occ_177
    lw x22,720(x0)
    beq x22,x0,ne_178
    jal x0,occ_177
ne_178:
    lw x22,0(x21)
    and x23,x20,x22
    beq x23,x0,ne_179
    jal x0,ckf_166
ne_179:
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_177:
    lw x21,704(x0)
    beq x21,x0,occ_180
    lw x22,724(x0)
    beq x22,x0,ne_181
    jal x0,occ_180
ne_181:
    lw x22,0(x21)
    and x23,x20,x22
    beq x23,x0,ne_182
    jal x0,ckf_166
ne_182:
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_180:
    lw x24,808(x0)
    addi x25,x0,788
ck_164:
    beq x24,x0,ckd_167
    lw x21,0(x25)
    add x21,x21,x21
    add x21,x21,x21
    lw x22,708(x21)
    beq x22,x0,ne_183
    jal x0,ckn_165
ne_183:
    lw x26,688(x21)
    beq x26,x0,ckn_165
    lw x22,0(x26)
    and x23,x20,x22
    sub x20,x20,x23
    lw x22,4(x26)
    and x22,x22,x20
    beq x22,x0,ne_184
    jal x0,ckf_166
ne_184:
ckn_165:
    addi x25,x25,4
    addi x24,x24,-1
    jal x0,ck_164
ckf_166:
    addi x27,x0,0
ckd_167:
    sw x27,984(x0)
    lw x1,812(x0)
    addi x2,x0,2
    beq x1,x2,ne_187
    jal x0,a1_185
ne_187:
    lw x3,1076(x0)
    addi x3,x3,1
    sw x3,1076(x0)
    lw x3,704(x0)
    beq x3,x0,a2_186
    lw x3,984(x0)
    beq x3,x0,a2_186
    addi x9,x0,0
    addi x2,x0,0
    lw x3,808(x0)
    add x3,x3,x3
    add x3,x3,x3
cl_188:
    beq x2,x3,cld_191
    lw x4,788(x2)
    add x4,x4,x4
    add x4,x4,x4
    lw x5,708(x4)
    beq x5,x0,ne_192
    jal x0,cln_190
ne_192:
    lw x5,688(x4)
    beq x5,x0,clm_189
    lw x6,668(x4)
    beq x6,x5,ne_193
    jal x0,clm_189
ne_193:
    lw x6,608(x4)
    beq x6,x5,cln_190
clm_189:
    addi x9,x9,1
    jal x0,cld_191
cln_190:
    addi x2,x2,4
    jal x0,cl_188
cld_191:
    beq x9,x0,ne_194
    jal x0,a2_186
ne_194:
    addi x1,x0,1
    sw x1,812(x0)
    addi x4,x0,16
    lw x11,1324(x0)
    addi x12,x0,64
    beq x11,x12,ev_195
    addi x12,x0,76
    sw x12,1328(x11)
    lw x12,216(x4)
    sw x12,1332(x11)
    addi x11,x11,8
    sw x11,1324(x0)
ev_195:
    jal x0,a2_186
a1_185:
    addi x2,x0,1
    beq x1,x2,ne_196
    jal x0,a2_186
ne_196:
    lw x4,976(x0)
    sub x5,x4,x0
    and x5,x5,x31
    beq x5,x0,a2_186
    addi x1,x0,3
    sw x1,812(x0)
    lw x11,1324(x0)
    addi x12,x0,64
    beq x11,x12,ev_197
    addi x12,x0,70
    sw x12,1328(x11)
    addi x12,x0,0
    sw x12,1332(x11)
    addi x11,x11,8
    sw x11,1324(x0)
ev_197:
a2_186:
# ---- 5) 화물별 상태 글자, 추천할 화물(NPEND) 고르기 ----
    addi x1,x0,-1
    sw x1,988(x0)
    sw x0,1024(x0)
    lw x8,812(x0)
    lw x9,976(x0)
    lw x1,708(x0)
    beq x1,x0,std_203
    lw x2,1024(x0)
    addi x2,x2,1
    sw x2,1024(x0)
    addi x3,x0,68
    jal x0,st_198
std_203:
    lw x1,668(x0)
    addi x2,x0,1
    beq x1,x2,ne_204
    jal x0,stnp_199
ne_204:
    beq x8,x0,ne_206
    jal x0,stm_205
ne_206:
    lw x1,728(x0)
    beq x1,x0,stw_202
    jal x0,stk_201
stm_205:
    addi x2,x0,0
    beq x9,x2,ne_208
    jal x0,stt_207
ne_208:
    addi x2,x0,1
    beq x8,x2,ne_209
    jal x0,stt_207
ne_209:
    addi x3,x0,72
    jal x0,st_198
stt_207:
    jal x0,stw_202
stk_201:
    addi x3,x0,75
    lw x1,988(x0)
    sub x2,x1,x0
    and x2,x2,x31
    beq x2,x0,st_198
    addi x1,x0,0
    sw x1,988(x0)
    jal x0,st_198
stw_202:
    addi x3,x0,87
    jal x0,st_198
stnp_199:
    lw x1,688(x0)
    beq x1,x0,stnb_200
    lw x1,668(x0)
    addi x3,x0,79
    beq x1,x0,stmi_210
    sw x0,1052(x0)
    jal x0,st_198
stmi_210:
    lw x2,1052(x0)
    addi x4,x0,25
    sub x5,x2,x4
    and x5,x5,x31
    beq x5,x0,stu_211
    addi x2,x2,1
    sw x2,1052(x0)
    jal x0,st_198
stu_211:
    addi x3,x0,85
    jal x0,st_198
stnb_200:
    addi x3,x0,78
st_198:
    sw x3,748(x0)
    lw x1,712(x0)
    beq x1,x0,std_217
    lw x2,1024(x0)
    addi x2,x2,1
    sw x2,1024(x0)
    addi x3,x0,68
    jal x0,st_212
std_217:
    lw x1,672(x0)
    addi x2,x0,1
    beq x1,x2,ne_218
    jal x0,stnp_213
ne_218:
    beq x8,x0,ne_220
    jal x0,stm_219
ne_220:
    lw x1,732(x0)
    beq x1,x0,stw_216
    jal x0,stk_215
stm_219:
    addi x2,x0,4
    beq x9,x2,ne_222
    jal x0,stt_221
ne_222:
    addi x2,x0,1
    beq x8,x2,ne_223
    jal x0,stt_221
ne_223:
    addi x3,x0,72
    jal x0,st_212
stt_221:
    jal x0,stw_216
stk_215:
    addi x3,x0,75
    lw x1,988(x0)
    sub x2,x1,x0
    and x2,x2,x31
    beq x2,x0,st_212
    addi x1,x0,4
    sw x1,988(x0)
    jal x0,st_212
stw_216:
    addi x3,x0,87
    jal x0,st_212
stnp_213:
    lw x1,692(x0)
    beq x1,x0,stnb_214
    lw x1,672(x0)
    addi x3,x0,79
    beq x1,x0,stmi_224
    sw x0,1056(x0)
    jal x0,st_212
stmi_224:
    lw x2,1056(x0)
    addi x4,x0,25
    sub x5,x2,x4
    and x5,x5,x31
    beq x5,x0,stu_225
    addi x2,x2,1
    sw x2,1056(x0)
    jal x0,st_212
stu_225:
    addi x3,x0,85
    jal x0,st_212
stnb_214:
    addi x3,x0,78
st_212:
    sw x3,752(x0)
    lw x1,716(x0)
    beq x1,x0,std_231
    lw x2,1024(x0)
    addi x2,x2,1
    sw x2,1024(x0)
    addi x3,x0,68
    jal x0,st_226
std_231:
    lw x1,676(x0)
    addi x2,x0,1
    beq x1,x2,ne_232
    jal x0,stnp_227
ne_232:
    beq x8,x0,ne_234
    jal x0,stm_233
ne_234:
    lw x1,736(x0)
    beq x1,x0,stw_230
    jal x0,stk_229
stm_233:
    addi x2,x0,8
    beq x9,x2,ne_236
    jal x0,stt_235
ne_236:
    addi x2,x0,1
    beq x8,x2,ne_237
    jal x0,stt_235
ne_237:
    addi x3,x0,72
    jal x0,st_226
stt_235:
    jal x0,stw_230
stk_229:
    addi x3,x0,75
    lw x1,988(x0)
    sub x2,x1,x0
    and x2,x2,x31
    beq x2,x0,st_226
    addi x1,x0,8
    sw x1,988(x0)
    jal x0,st_226
stw_230:
    addi x3,x0,87
    jal x0,st_226
stnp_227:
    lw x1,696(x0)
    beq x1,x0,stnb_228
    lw x1,676(x0)
    addi x3,x0,79
    beq x1,x0,stmi_238
    sw x0,1060(x0)
    jal x0,st_226
stmi_238:
    lw x2,1060(x0)
    addi x4,x0,25
    sub x5,x2,x4
    and x5,x5,x31
    beq x5,x0,stu_239
    addi x2,x2,1
    sw x2,1060(x0)
    jal x0,st_226
stu_239:
    addi x3,x0,85
    jal x0,st_226
stnb_228:
    addi x3,x0,78
st_226:
    sw x3,756(x0)
    lw x1,720(x0)
    beq x1,x0,std_245
    lw x2,1024(x0)
    addi x2,x2,1
    sw x2,1024(x0)
    addi x3,x0,68
    jal x0,st_240
std_245:
    lw x1,680(x0)
    addi x2,x0,1
    beq x1,x2,ne_246
    jal x0,stnp_241
ne_246:
    beq x8,x0,ne_248
    jal x0,stm_247
ne_248:
    lw x1,740(x0)
    beq x1,x0,stw_244
    jal x0,stk_243
stm_247:
    addi x2,x0,12
    beq x9,x2,ne_250
    jal x0,stt_249
ne_250:
    addi x2,x0,1
    beq x8,x2,ne_251
    jal x0,stt_249
ne_251:
    addi x3,x0,72
    jal x0,st_240
stt_249:
    jal x0,stw_244
stk_243:
    addi x3,x0,75
    lw x1,988(x0)
    sub x2,x1,x0
    and x2,x2,x31
    beq x2,x0,st_240
    addi x1,x0,12
    sw x1,988(x0)
    jal x0,st_240
stw_244:
    addi x3,x0,87
    jal x0,st_240
stnp_241:
    lw x1,700(x0)
    beq x1,x0,stnb_242
    lw x1,680(x0)
    addi x3,x0,79
    beq x1,x0,stmi_252
    sw x0,1064(x0)
    jal x0,st_240
stmi_252:
    lw x2,1064(x0)
    addi x4,x0,25
    sub x5,x2,x4
    and x5,x5,x31
    beq x5,x0,stu_253
    addi x2,x2,1
    sw x2,1064(x0)
    jal x0,st_240
stu_253:
    addi x3,x0,85
    jal x0,st_240
stnb_242:
    addi x3,x0,78
st_240:
    sw x3,760(x0)
    lw x1,724(x0)
    beq x1,x0,std_259
    lw x2,1024(x0)
    addi x2,x2,1
    sw x2,1024(x0)
    addi x3,x0,68
    jal x0,st_254
std_259:
    lw x1,684(x0)
    addi x2,x0,1
    beq x1,x2,ne_260
    jal x0,stnp_255
ne_260:
    beq x8,x0,ne_262
    jal x0,stm_261
ne_262:
    lw x1,744(x0)
    beq x1,x0,stw_258
    jal x0,stk_257
stm_261:
    addi x2,x0,16
    beq x9,x2,ne_264
    jal x0,stt_263
ne_264:
    addi x2,x0,1
    beq x8,x2,ne_265
    jal x0,stt_263
ne_265:
    addi x3,x0,72
    jal x0,st_254
stt_263:
    addi x2,x0,2
    beq x8,x2,stpp_266
    lw x1,1080(x0)
    beq x1,x0,stw_258
    addi x3,x0,45
    jal x0,st_254
stpp_266:
    jal x0,stk_257
    jal x0,stw_258
stk_257:
    addi x3,x0,75
    lw x1,988(x0)
    sub x2,x1,x0
    and x2,x2,x31
    beq x2,x0,st_254
    addi x1,x0,16
    sw x1,988(x0)
    jal x0,st_254
stw_258:
    addi x3,x0,87
    jal x0,st_254
stnp_255:
    lw x1,704(x0)
    beq x1,x0,stnb_256
    addi x2,x0,2
    beq x8,x2,ne_268
    jal x0,stpr_267
ne_268:
    lw x2,984(x0)
    beq x2,x0,ne_269
    jal x0,stpr_267
ne_269:
    addi x3,x0,74
    addi x2,x0,16
    sw x2,988(x0)
    jal x0,st_254
stpr_267:
    lw x1,684(x0)
    addi x3,x0,79
    beq x1,x0,stmi_270
    sw x0,1068(x0)
    jal x0,st_254
stmi_270:
    lw x2,1068(x0)
    addi x4,x0,25
    sub x5,x2,x4
    and x5,x5,x31
    beq x5,x0,stu_271
    addi x2,x2,1
    sw x2,1068(x0)
    jal x0,st_254
stu_271:
    addi x3,x0,85
    jal x0,st_254
stnb_256:
    addi x3,x0,45
    addi x2,x0,2
    beq x8,x2,ne_272
    jal x0,st_254
ne_272:
    addi x3,x0,81
st_254:
    sw x3,764(x0)
# 추천 유지: 확인대에서 집어 든 화물(T)은 칸에 놓을 때까지 계속 추천 대상
    lw x1,988(x0)
    sub x2,x1,x0
    and x2,x2,x31
    beq x2,x0,ne_276
    jal x0,hno_274
ne_276:
    addi x2,x1,1
    sw x2,1072(x0)
    jal x0,hd_273
hno_274:
    lw x2,1072(x0)
    beq x2,x0,hd_273
    addi x2,x2,-1
    lw x3,748(x2)
    addi x4,x0,78
    beq x3,x4,hk_275
    addi x4,x0,81
    beq x3,x4,hk_275
    sw x0,1072(x0)
    jal x0,hd_273
hk_275:
    sw x2,988(x0)
    addi x4,x0,84
    sw x4,748(x2)
hd_273:
# ---- 6) 적재 위치 탐색 (테트리스 + 하차 순서 + 최소 이동) ----
    addi x1,x0,0
    sw x1,992(x0)
    addi x1,x0,-1
    sw x1,996(x0)
    addi x1,x0,0
    sw x1,1000(x0)
    addi x1,x0,-1
    sw x1,1004(x0)
    addi x1,x0,0
    sw x1,1008(x0)
    addi x1,x0,-1
    sw x1,1016(x0)
    addi x1,x0,-1
    sw x1,1020(x0)
    sw x0,1084(x0)
    lw x1,988(x0)
    sub x2,x1,x0
    and x2,x2,x31
    beq x2,x0,ne_277
    jal x0,search_done
ne_277:
    lw x2,688(x1)
    sw x2,1084(x0)
    sw x0,688(x1)
    sw x0,1016(x0)
    addi x2,x0,2
    sw x2,1004(x0)
    addi x16,x0,0
    lw x21,688(x0)
    beq x21,x0,occ_278
    lw x22,708(x0)
    beq x22,x0,ne_279
    jal x0,occ_278
ne_279:
    lw x22,0(x21)
    and x23,x16,x22
    add x16,x16,x22
    sub x16,x16,x23
occ_278:
    lw x21,692(x0)
    beq x21,x0,occ_280
    lw x22,712(x0)
    beq x22,x0,ne_281
    jal x0,occ_280
ne_281:
    lw x22,0(x21)
    and x23,x16,x22
    add x16,x16,x22
    sub x16,x16,x23
occ_280:
    lw x21,696(x0)
    beq x21,x0,occ_282
    lw x22,716(x0)
    beq x22,x0,ne_283
    jal x0,occ_282
ne_283:
    lw x22,0(x21)
    and x23,x16,x22
    add x16,x16,x22
    sub x16,x16,x23
occ_282:
    lw x21,700(x0)
    beq x21,x0,occ_284
    lw x22,720(x0)
    beq x22,x0,ne_285
    jal x0,occ_284
ne_285:
    lw x22,0(x21)
    and x23,x16,x22
    add x16,x16,x22
    sub x16,x16,x23
occ_284:
    lw x21,704(x0)
    beq x21,x0,occ_286
    lw x22,724(x0)
    beq x22,x0,ne_287
    jal x0,occ_286
ne_287:
    lw x22,0(x21)
    and x23,x16,x22
    add x16,x16,x22
    sub x16,x16,x23
occ_286:
# 공간만 보는 배치(비교용): 선호 순서 첫 빈자리
    lw x6,568(x1)
    lw x7,588(x1)
sp_288:
    beq x7,x0,spd_290
    lw x8,0(x6)
    and x8,x8,x16
    beq x8,x0,ne_291
    jal x0,spn_289
ne_291:
    sw x6,1016(x0)
    jal x0,spd_290
spn_289:
    addi x6,x6,16
    addi x7,x7,-1
    jal x0,sp_288
spd_290:
# 0개 이동: 빈자리 + 순차 하차 가능한 첫 배치 (선호 순서)
    lw x6,568(x1)
    lw x7,588(x1)
p0_292:
    beq x7,x0,p0d_294
    lw x8,1008(x0)
    addi x8,x8,1
    sw x8,1008(x0)
    lw x8,0(x6)
    and x8,x8,x16
    beq x8,x0,ne_295
    jal x0,p0n_293
ne_295:
    sw x6,688(x1)
    addi x27,x0,1
    addi x20,x0,0
    lw x21,688(x0)
    beq x21,x0,occ_300
    lw x22,708(x0)
    beq x22,x0,ne_301
    jal x0,occ_300
ne_301:
    lw x22,0(x21)
    and x23,x20,x22
    beq x23,x0,ne_302
    jal x0,ckf_298
ne_302:
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_300:
    lw x21,692(x0)
    beq x21,x0,occ_303
    lw x22,712(x0)
    beq x22,x0,ne_304
    jal x0,occ_303
ne_304:
    lw x22,0(x21)
    and x23,x20,x22
    beq x23,x0,ne_305
    jal x0,ckf_298
ne_305:
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_303:
    lw x21,696(x0)
    beq x21,x0,occ_306
    lw x22,716(x0)
    beq x22,x0,ne_307
    jal x0,occ_306
ne_307:
    lw x22,0(x21)
    and x23,x20,x22
    beq x23,x0,ne_308
    jal x0,ckf_298
ne_308:
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_306:
    lw x21,700(x0)
    beq x21,x0,occ_309
    lw x22,720(x0)
    beq x22,x0,ne_310
    jal x0,occ_309
ne_310:
    lw x22,0(x21)
    and x23,x20,x22
    beq x23,x0,ne_311
    jal x0,ckf_298
ne_311:
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_309:
    lw x21,704(x0)
    beq x21,x0,occ_312
    lw x22,724(x0)
    beq x22,x0,ne_313
    jal x0,occ_312
ne_313:
    lw x22,0(x21)
    and x23,x20,x22
    beq x23,x0,ne_314
    jal x0,ckf_298
ne_314:
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_312:
    lw x24,808(x0)
    addi x25,x0,788
ck_296:
    beq x24,x0,ckd_299
    lw x21,0(x25)
    add x21,x21,x21
    add x21,x21,x21
    lw x22,708(x21)
    beq x22,x0,ne_315
    jal x0,ckn_297
ne_315:
    lw x26,688(x21)
    beq x26,x0,ckn_297
    lw x22,0(x26)
    and x23,x20,x22
    sub x20,x20,x23
    lw x22,4(x26)
    and x22,x22,x20
    beq x22,x0,ne_316
    jal x0,ckf_298
ne_316:
ckn_297:
    addi x25,x25,4
    addi x24,x24,-1
    jal x0,ck_296
ckf_298:
    addi x27,x0,0
ckd_299:
    sw x0,688(x1)
    beq x27,x0,p0n_293
    sw x6,992(x0)
    sw x0,1004(x0)
    jal x0,blockers
p0n_293:
    addi x6,x6,16
    addi x7,x7,-1
    jal x0,p0_292
p0d_294:
# 1개 이동: 실린 화물 Q 하나를 옮겨서 되는 조합 중 Q 이동 거리 최소
    addi x12,x0,1000
    sw x12,1012(x0)
    addi x2,x0,0
ql_317:
    addi x12,x0,20
    beq x2,x12,blockers_or_fail
    beq x2,x1,qn_318
    lw x3,688(x2)
    beq x3,x0,qn_318
    lw x12,708(x2)
    beq x12,x0,ne_319
    jal x0,qn_318
ne_319:
    lw x12,0(x3)
    and x13,x16,x12
    sub x9,x16,x13
    sw x9,1044(x0)
    lw x4,568(x2)
    lw x5,588(x2)
qq_320:
    beq x5,x0,qqd_322
    beq x4,x3,qqn_321
    lw x12,0(x4)
    lw x9,1044(x0)
    and x13,x12,x9
    beq x13,x0,ne_323
    jal x0,qqn_321
ne_323:
    and x13,x9,x12
    add x10,x9,x12
    sub x10,x10,x13
    sw x10,1048(x0)
    lw x11,8(x4)
    lw x12,8(x3)
    sub x11,x11,x12
    and x13,x11,x31
    beq x13,x0,abs_324
    sub x11,x0,x11
abs_324:
    lw x12,12(x4)
    lw x13,12(x3)
    sub x12,x12,x13
    and x13,x12,x31
    beq x13,x0,abs_325
    sub x12,x0,x12
abs_325:
    add x11,x11,x12
    lw x12,1012(x0)
    sub x13,x11,x12
    and x13,x13,x31
    beq x13,x0,qqn_321
    sw x4,688(x2)
    lw x6,568(x1)
    lw x7,588(x1)
nl_326:
    beq x7,x0,nd_328
    lw x8,1008(x0)
    addi x8,x8,1
    sw x8,1008(x0)
    lw x8,0(x6)
    lw x10,1048(x0)
    and x8,x8,x10
    beq x8,x0,ne_329
    jal x0,nn_327
ne_329:
    sw x6,688(x1)
    addi x27,x0,1
    addi x20,x0,0
    lw x21,688(x0)
    beq x21,x0,occ_334
    lw x22,708(x0)
    beq x22,x0,ne_335
    jal x0,occ_334
ne_335:
    lw x22,0(x21)
    and x23,x20,x22
    beq x23,x0,ne_336
    jal x0,ckf_332
ne_336:
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_334:
    lw x21,692(x0)
    beq x21,x0,occ_337
    lw x22,712(x0)
    beq x22,x0,ne_338
    jal x0,occ_337
ne_338:
    lw x22,0(x21)
    and x23,x20,x22
    beq x23,x0,ne_339
    jal x0,ckf_332
ne_339:
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_337:
    lw x21,696(x0)
    beq x21,x0,occ_340
    lw x22,716(x0)
    beq x22,x0,ne_341
    jal x0,occ_340
ne_341:
    lw x22,0(x21)
    and x23,x20,x22
    beq x23,x0,ne_342
    jal x0,ckf_332
ne_342:
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_340:
    lw x21,700(x0)
    beq x21,x0,occ_343
    lw x22,720(x0)
    beq x22,x0,ne_344
    jal x0,occ_343
ne_344:
    lw x22,0(x21)
    and x23,x20,x22
    beq x23,x0,ne_345
    jal x0,ckf_332
ne_345:
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_343:
    lw x21,704(x0)
    beq x21,x0,occ_346
    lw x22,724(x0)
    beq x22,x0,ne_347
    jal x0,occ_346
ne_347:
    lw x22,0(x21)
    and x23,x20,x22
    beq x23,x0,ne_348
    jal x0,ckf_332
ne_348:
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_346:
    lw x24,808(x0)
    addi x25,x0,788
ck_330:
    beq x24,x0,ckd_333
    lw x21,0(x25)
    add x21,x21,x21
    add x21,x21,x21
    lw x22,708(x21)
    beq x22,x0,ne_349
    jal x0,ckn_331
ne_349:
    lw x26,688(x21)
    beq x26,x0,ckn_331
    lw x22,0(x26)
    and x23,x20,x22
    sub x20,x20,x23
    lw x22,4(x26)
    and x22,x22,x20
    beq x22,x0,ne_350
    jal x0,ckf_332
ne_350:
ckn_331:
    addi x25,x25,4
    addi x24,x24,-1
    jal x0,ck_330
ckf_332:
    addi x27,x0,0
ckd_333:
    sw x0,688(x1)
    beq x27,x0,nn_327
    sw x11,1012(x0)
    sw x6,992(x0)
    sw x2,996(x0)
    sw x4,1000(x0)
    addi x8,x0,1
    sw x8,1004(x0)
    jal x0,nd_328
nn_327:
    addi x6,x6,16
    addi x7,x7,-1
    jal x0,nl_326
nd_328:
    sw x3,688(x2)
qqn_321:
    addi x4,x4,16
    addi x5,x5,-1
    jal x0,qq_320
qqd_322:
qn_318:
    addi x2,x2,4
    jal x0,ql_317
blockers_or_fail:
    lw x8,1004(x0)
    addi x9,x0,2
    beq x8,x9,search_fail
blockers:
# 비교: 공간만 본 배치 vs 최적 배치에서 순차 하차 때 막히는 화물 수
    lw x1,988(x0)
    addi x27,x0,-1
    lw x6,1016(x0)
    beq x6,x0,bk_351
    sw x6,688(x1)
    addi x27,x0,0
    addi x20,x0,0
    lw x21,688(x0)
    beq x21,x0,occ_356
    lw x22,708(x0)
    beq x22,x0,ne_357
    jal x0,occ_356
ne_357:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_356:
    lw x21,692(x0)
    beq x21,x0,occ_358
    lw x22,712(x0)
    beq x22,x0,ne_359
    jal x0,occ_358
ne_359:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_358:
    lw x21,696(x0)
    beq x21,x0,occ_360
    lw x22,716(x0)
    beq x22,x0,ne_361
    jal x0,occ_360
ne_361:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_360:
    lw x21,700(x0)
    beq x21,x0,occ_362
    lw x22,720(x0)
    beq x22,x0,ne_363
    jal x0,occ_362
ne_363:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_362:
    lw x21,704(x0)
    beq x21,x0,occ_364
    lw x22,724(x0)
    beq x22,x0,ne_365
    jal x0,occ_364
ne_365:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_364:
    lw x24,808(x0)
    addi x25,x0,788
ck_352:
    beq x24,x0,ckd_355
    lw x21,0(x25)
    add x21,x21,x21
    add x21,x21,x21
    lw x22,708(x21)
    beq x22,x0,ne_366
    jal x0,ckn_353
ne_366:
    lw x26,688(x21)
    beq x26,x0,ckn_353
    lw x22,0(x26)
    and x23,x20,x22
    sub x20,x20,x23
    lw x22,4(x26)
    and x22,x22,x20
    beq x22,x0,ckn_353
    addi x27,x27,1
ckn_353:
    addi x25,x25,4
    addi x24,x24,-1
    jal x0,ck_352
ckf_354:
    addi x27,x0,0
ckd_355:
    sw x0,688(x1)
bk_351:
    sw x27,1016(x0)
    addi x27,x0,-1
    lw x6,992(x0)
    beq x6,x0,bk_367
    lw x7,996(x0)
    sub x8,x7,x0
    and x8,x8,x31
    beq x8,x0,ne_369
    jal x0,bkq_368
ne_369:
    lw x8,1000(x0)
    lw x5,688(x7)
    sw x8,688(x7)
bkq_368:
    sw x6,688(x1)
    addi x27,x0,0
    addi x20,x0,0
    lw x21,688(x0)
    beq x21,x0,occ_374
    lw x22,708(x0)
    beq x22,x0,ne_375
    jal x0,occ_374
ne_375:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_374:
    lw x21,692(x0)
    beq x21,x0,occ_376
    lw x22,712(x0)
    beq x22,x0,ne_377
    jal x0,occ_376
ne_377:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_376:
    lw x21,696(x0)
    beq x21,x0,occ_378
    lw x22,716(x0)
    beq x22,x0,ne_379
    jal x0,occ_378
ne_379:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_378:
    lw x21,700(x0)
    beq x21,x0,occ_380
    lw x22,720(x0)
    beq x22,x0,ne_381
    jal x0,occ_380
ne_381:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_380:
    lw x21,704(x0)
    beq x21,x0,occ_382
    lw x22,724(x0)
    beq x22,x0,ne_383
    jal x0,occ_382
ne_383:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_382:
    lw x24,808(x0)
    addi x25,x0,788
ck_370:
    beq x24,x0,ckd_373
    lw x21,0(x25)
    add x21,x21,x21
    add x21,x21,x21
    lw x22,708(x21)
    beq x22,x0,ne_384
    jal x0,ckn_371
ne_384:
    lw x26,688(x21)
    beq x26,x0,ckn_371
    lw x22,0(x26)
    and x23,x20,x22
    sub x20,x20,x23
    lw x22,4(x26)
    and x22,x22,x20
    beq x22,x0,ckn_371
    addi x27,x27,1
ckn_371:
    addi x25,x25,4
    addi x24,x24,-1
    jal x0,ck_370
ckf_372:
    addi x27,x0,0
ckd_373:
    sw x0,688(x1)
    lw x7,996(x0)
    sub x8,x7,x0
    and x8,x8,x31
    beq x8,x0,ne_386
    jal x0,bkr_385
ne_386:
    sw x5,688(x7)
bkr_385:
bk_367:
    sw x27,1020(x0)
    jal x0,search_done
search_fail:
    lw x1,988(x0)
    addi x27,x0,-1
    lw x6,1016(x0)
    beq x6,x0,bk_387
    sw x6,688(x1)
    addi x27,x0,0
    addi x20,x0,0
    lw x21,688(x0)
    beq x21,x0,occ_392
    lw x22,708(x0)
    beq x22,x0,ne_393
    jal x0,occ_392
ne_393:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_392:
    lw x21,692(x0)
    beq x21,x0,occ_394
    lw x22,712(x0)
    beq x22,x0,ne_395
    jal x0,occ_394
ne_395:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_394:
    lw x21,696(x0)
    beq x21,x0,occ_396
    lw x22,716(x0)
    beq x22,x0,ne_397
    jal x0,occ_396
ne_397:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_396:
    lw x21,700(x0)
    beq x21,x0,occ_398
    lw x22,720(x0)
    beq x22,x0,ne_399
    jal x0,occ_398
ne_399:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_398:
    lw x21,704(x0)
    beq x21,x0,occ_400
    lw x22,724(x0)
    beq x22,x0,ne_401
    jal x0,occ_400
ne_401:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_400:
    lw x24,808(x0)
    addi x25,x0,788
ck_388:
    beq x24,x0,ckd_391
    lw x21,0(x25)
    add x21,x21,x21
    add x21,x21,x21
    lw x22,708(x21)
    beq x22,x0,ne_402
    jal x0,ckn_389
ne_402:
    lw x26,688(x21)
    beq x26,x0,ckn_389
    lw x22,0(x26)
    and x23,x20,x22
    sub x20,x20,x23
    lw x22,4(x26)
    and x22,x22,x20
    beq x22,x0,ckn_389
    addi x27,x27,1
ckn_389:
    addi x25,x25,4
    addi x24,x24,-1
    jal x0,ck_388
ckf_390:
    addi x27,x0,0
ckd_391:
    sw x0,688(x1)
bk_387:
    sw x27,1016(x0)
    addi x2,x0,90
    sw x2,748(x1)
search_done:
    lw x2,1084(x0)
    beq x2,x0,srestore_403
    lw x1,988(x0)
    sw x2,688(x1)
srestore_403:
# ---- 7) 상태 바뀜 이벤트(오하차, 보류), 오류/대기 표시 ----
    addi x9,x0,0
    addi x10,x0,0
    lw x1,748(x0)
    lw x2,768(x0)
    sw x1,768(x0)
    addi x3,x0,87
    beq x1,x3,ne_408
    jal x0,tw_404
ne_408:
    addi x9,x0,1
    beq x1,x2,tn_407
    addi x4,x0,0
    lw x11,1324(x0)
    addi x12,x0,64
    beq x11,x12,ev_409
    addi x12,x0,87
    sw x12,1328(x11)
    lw x12,216(x4)
    sw x12,1332(x11)
    addi x11,x11,8
    sw x11,1324(x0)
ev_409:
    jal x0,tn_407
tw_404:
    addi x3,x0,90
    beq x1,x3,ne_410
    jal x0,tz_405
ne_410:
    addi x9,x0,1
    beq x1,x2,tn_407
    addi x4,x0,0
    lw x11,1324(x0)
    addi x12,x0,64
    beq x11,x12,ev_411
    addi x12,x0,90
    sw x12,1328(x11)
    lw x12,216(x4)
    sw x12,1332(x11)
    addi x11,x11,8
    sw x11,1324(x0)
ev_411:
    jal x0,tn_407
tz_405:
    addi x3,x0,75
    beq x1,x3,ne_413
    jal x0,wt_412
ne_413:
    addi x10,x0,1
wt_412:
    addi x3,x0,72
    beq x1,x3,ne_415
    jal x0,wt_414
ne_415:
    addi x10,x0,1
wt_414:
    addi x3,x0,81
    beq x1,x3,ne_417
    jal x0,wt_416
ne_417:
    addi x10,x0,1
wt_416:
    addi x3,x0,84
    beq x1,x3,ne_419
    jal x0,wt_418
ne_419:
    addi x10,x0,1
wt_418:
tn_407:
    lw x1,752(x0)
    lw x2,772(x0)
    sw x1,772(x0)
    addi x3,x0,87
    beq x1,x3,ne_424
    jal x0,tw_420
ne_424:
    addi x9,x0,1
    beq x1,x2,tn_423
    addi x4,x0,4
    lw x11,1324(x0)
    addi x12,x0,64
    beq x11,x12,ev_425
    addi x12,x0,87
    sw x12,1328(x11)
    lw x12,216(x4)
    sw x12,1332(x11)
    addi x11,x11,8
    sw x11,1324(x0)
ev_425:
    jal x0,tn_423
tw_420:
    addi x3,x0,90
    beq x1,x3,ne_426
    jal x0,tz_421
ne_426:
    addi x9,x0,1
    beq x1,x2,tn_423
    addi x4,x0,4
    lw x11,1324(x0)
    addi x12,x0,64
    beq x11,x12,ev_427
    addi x12,x0,90
    sw x12,1328(x11)
    lw x12,216(x4)
    sw x12,1332(x11)
    addi x11,x11,8
    sw x11,1324(x0)
ev_427:
    jal x0,tn_423
tz_421:
    addi x3,x0,75
    beq x1,x3,ne_429
    jal x0,wt_428
ne_429:
    addi x10,x0,1
wt_428:
    addi x3,x0,72
    beq x1,x3,ne_431
    jal x0,wt_430
ne_431:
    addi x10,x0,1
wt_430:
    addi x3,x0,81
    beq x1,x3,ne_433
    jal x0,wt_432
ne_433:
    addi x10,x0,1
wt_432:
    addi x3,x0,84
    beq x1,x3,ne_435
    jal x0,wt_434
ne_435:
    addi x10,x0,1
wt_434:
tn_423:
    lw x1,756(x0)
    lw x2,776(x0)
    sw x1,776(x0)
    addi x3,x0,87
    beq x1,x3,ne_440
    jal x0,tw_436
ne_440:
    addi x9,x0,1
    beq x1,x2,tn_439
    addi x4,x0,8
    lw x11,1324(x0)
    addi x12,x0,64
    beq x11,x12,ev_441
    addi x12,x0,87
    sw x12,1328(x11)
    lw x12,216(x4)
    sw x12,1332(x11)
    addi x11,x11,8
    sw x11,1324(x0)
ev_441:
    jal x0,tn_439
tw_436:
    addi x3,x0,90
    beq x1,x3,ne_442
    jal x0,tz_437
ne_442:
    addi x9,x0,1
    beq x1,x2,tn_439
    addi x4,x0,8
    lw x11,1324(x0)
    addi x12,x0,64
    beq x11,x12,ev_443
    addi x12,x0,90
    sw x12,1328(x11)
    lw x12,216(x4)
    sw x12,1332(x11)
    addi x11,x11,8
    sw x11,1324(x0)
ev_443:
    jal x0,tn_439
tz_437:
    addi x3,x0,75
    beq x1,x3,ne_445
    jal x0,wt_444
ne_445:
    addi x10,x0,1
wt_444:
    addi x3,x0,72
    beq x1,x3,ne_447
    jal x0,wt_446
ne_447:
    addi x10,x0,1
wt_446:
    addi x3,x0,81
    beq x1,x3,ne_449
    jal x0,wt_448
ne_449:
    addi x10,x0,1
wt_448:
    addi x3,x0,84
    beq x1,x3,ne_451
    jal x0,wt_450
ne_451:
    addi x10,x0,1
wt_450:
tn_439:
    lw x1,760(x0)
    lw x2,780(x0)
    sw x1,780(x0)
    addi x3,x0,87
    beq x1,x3,ne_456
    jal x0,tw_452
ne_456:
    addi x9,x0,1
    beq x1,x2,tn_455
    addi x4,x0,12
    lw x11,1324(x0)
    addi x12,x0,64
    beq x11,x12,ev_457
    addi x12,x0,87
    sw x12,1328(x11)
    lw x12,216(x4)
    sw x12,1332(x11)
    addi x11,x11,8
    sw x11,1324(x0)
ev_457:
    jal x0,tn_455
tw_452:
    addi x3,x0,90
    beq x1,x3,ne_458
    jal x0,tz_453
ne_458:
    addi x9,x0,1
    beq x1,x2,tn_455
    addi x4,x0,12
    lw x11,1324(x0)
    addi x12,x0,64
    beq x11,x12,ev_459
    addi x12,x0,90
    sw x12,1328(x11)
    lw x12,216(x4)
    sw x12,1332(x11)
    addi x11,x11,8
    sw x11,1324(x0)
ev_459:
    jal x0,tn_455
tz_453:
    addi x3,x0,75
    beq x1,x3,ne_461
    jal x0,wt_460
ne_461:
    addi x10,x0,1
wt_460:
    addi x3,x0,72
    beq x1,x3,ne_463
    jal x0,wt_462
ne_463:
    addi x10,x0,1
wt_462:
    addi x3,x0,81
    beq x1,x3,ne_465
    jal x0,wt_464
ne_465:
    addi x10,x0,1
wt_464:
    addi x3,x0,84
    beq x1,x3,ne_467
    jal x0,wt_466
ne_467:
    addi x10,x0,1
wt_466:
tn_455:
    lw x1,764(x0)
    lw x2,784(x0)
    sw x1,784(x0)
    addi x3,x0,87
    beq x1,x3,ne_472
    jal x0,tw_468
ne_472:
    addi x9,x0,1
    beq x1,x2,tn_471
    addi x4,x0,16
    lw x11,1324(x0)
    addi x12,x0,64
    beq x11,x12,ev_473
    addi x12,x0,87
    sw x12,1328(x11)
    lw x12,216(x4)
    sw x12,1332(x11)
    addi x11,x11,8
    sw x11,1324(x0)
ev_473:
    jal x0,tn_471
tw_468:
    addi x3,x0,90
    beq x1,x3,ne_474
    jal x0,tz_469
ne_474:
    addi x9,x0,1
    beq x1,x2,tn_471
    addi x4,x0,16
    lw x11,1324(x0)
    addi x12,x0,64
    beq x11,x12,ev_475
    addi x12,x0,90
    sw x12,1328(x11)
    lw x12,216(x4)
    sw x12,1332(x11)
    addi x11,x11,8
    sw x11,1324(x0)
ev_475:
    jal x0,tn_471
tz_469:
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
tn_471:
    lw x1,984(x0)
    beq x1,x0,ne_485
    jal x0,bok_484
ne_485:
    addi x9,x0,1
bok_484:
    lw x1,828(x0)
    beq x1,x0,efl_486
    addi x9,x0,1
    addi x1,x1,-1
    sw x1,828(x0)
efl_486:
    sw x9,1036(x0)
    sw x10,1040(x0)
    lw x1,-2028(x0)
    sw x1,1032(x0)
# ---- 8) LED / HEX ----
    addi x1,x0,0
    beq x9,x0,le_487
    lw x1,8(x0)
le_487:
    sw x1,-960(x0)
    addi x1,x0,256
    beq x9,x0,le2_488
    addi x1,x0,0
le2_488:
    lw x2,832(x0)
    addi x3,x0,1
    sub x2,x3,x2
    sw x2,832(x0)
    beq x10,x0,le3_489
    beq x2,x0,le3_489
    addi x1,x1,254
le3_489:
    sw x1,-956(x0)
    addi x16,x0,16
    lw x1,812(x0)
    addi x1,x1,1
    sw x1,-1024(x0)
    sw x16,-1020(x0)
    lw x1,976(x0)
    sw x16,-1016(x0)
    sub x2,x1,x0
    and x2,x2,x31
    beq x2,x0,ne_492
    jal x0,ht_490
ne_492:
    lw x2,256(x1)
    sw x2,-1016(x0)
ht_490:
    sw x16,-1012(x0)
    lw x1,1024(x0)
    sw x1,-1008(x0)
    lw x2,808(x0)
    add x2,x2,x2
    add x2,x2,x2
    add x2,x2,x2
    add x2,x2,x1
    add x2,x2,x2
    add x2,x2,x2
    lw x1,356(x2)
    addi x3,x0,0
    addi x4,x0,100
pc_493:
    sub x5,x1,x4
    and x5,x5,x31
    beq x5,x0,ne_496
    jal x0,pcd_494
ne_496:
    addi x1,x1,-100
    addi x3,x3,1
    jal x0,pc_493
pcd_494:
    sw x3,-1004(x0)
    add x6,x3,x0
    beq x3,x0,ne_497
    jal x0,pcb_495
ne_497:
    sw x16,-1004(x0)
pcb_495:
    addi x3,x0,0
    addi x4,x0,10
pc_498:
    sub x5,x1,x4
    and x5,x5,x31
    beq x5,x0,ne_501
    jal x0,pcd_499
ne_501:
    addi x1,x1,-10
    addi x3,x3,1
    jal x0,pc_498
pcd_499:
    sw x3,-1000(x0)
    add x7,x3,x6
    beq x7,x0,ne_502
    jal x0,pcb_500
ne_502:
    sw x16,-1000(x0)
pcb_500:
    sw x1,-996(x0)
# ---- 9) PC 시리얼 한 프레임 (대시보드 규격은 host/PROTOCOL.md) ----
txw_503:
    lw x1,-2024(x0)
    beq x1,x0,ne_504
    jal x0,txw_503
ne_504:
# M: 실제 적재 지도 25칸
    addi x13,x0,77
    sw x13,-948(x0)
    addi x12,x0,0
    addi x11,x0,46
    addi x14,x0,100
mc_505:
    sw x11,1224(x12)
    addi x12,x12,4
    beq x12,x14,ne_506
    jal x0,mc_505
ne_506:
    lw x1,688(x0)
    beq x1,x0,mm_507
    lw x2,708(x0)
    beq x2,x0,ne_508
    jal x0,mm_507
ne_508:
    lw x3,216(x0)
    lw x10,0(x1)
    addi x11,x0,1
    addi x12,x0,0
pt_509:
    and x14,x10,x11
    beq x14,x0,pts_510
    sw x3,1224(x12)
pts_510:
    add x11,x11,x11
    addi x12,x12,4
    addi x14,x0,100
    beq x12,x14,ne_511
    jal x0,pt_509
ne_511:
mm_507:
    lw x1,692(x0)
    beq x1,x0,mm_512
    lw x2,712(x0)
    beq x2,x0,ne_513
    jal x0,mm_512
ne_513:
    lw x3,220(x0)
    lw x10,0(x1)
    addi x11,x0,1
    addi x12,x0,0
pt_514:
    and x14,x10,x11
    beq x14,x0,pts_515
    sw x3,1224(x12)
pts_515:
    add x11,x11,x11
    addi x12,x12,4
    addi x14,x0,100
    beq x12,x14,ne_516
    jal x0,pt_514
ne_516:
mm_512:
    lw x1,696(x0)
    beq x1,x0,mm_517
    lw x2,716(x0)
    beq x2,x0,ne_518
    jal x0,mm_517
ne_518:
    lw x3,224(x0)
    lw x10,0(x1)
    addi x11,x0,1
    addi x12,x0,0
pt_519:
    and x14,x10,x11
    beq x14,x0,pts_520
    sw x3,1224(x12)
pts_520:
    add x11,x11,x11
    addi x12,x12,4
    addi x14,x0,100
    beq x12,x14,ne_521
    jal x0,pt_519
ne_521:
mm_517:
    lw x1,700(x0)
    beq x1,x0,mm_522
    lw x2,720(x0)
    beq x2,x0,ne_523
    jal x0,mm_522
ne_523:
    lw x3,228(x0)
    lw x10,0(x1)
    addi x11,x0,1
    addi x12,x0,0
pt_524:
    and x14,x10,x11
    beq x14,x0,pts_525
    sw x3,1224(x12)
pts_525:
    add x11,x11,x11
    addi x12,x12,4
    addi x14,x0,100
    beq x12,x14,ne_526
    jal x0,pt_524
ne_526:
mm_522:
    lw x1,704(x0)
    beq x1,x0,mm_527
    lw x2,724(x0)
    beq x2,x0,ne_528
    jal x0,mm_527
ne_528:
    lw x3,232(x0)
    lw x10,0(x1)
    addi x11,x0,1
    addi x12,x0,0
pt_529:
    and x14,x10,x11
    beq x14,x0,pts_530
    sw x3,1224(x12)
pts_530:
    add x11,x11,x11
    addi x12,x12,4
    addi x14,x0,100
    beq x12,x14,ne_531
    jal x0,pt_529
ne_531:
mm_527:
    addi x12,x0,0
    addi x14,x0,100
mp_532:
    lw x11,1224(x12)
    sw x11,-948(x0)
    addi x12,x12,4
    beq x12,x14,ne_533
    jal x0,mp_532
ne_533:
    addi x13,x0,10
    sw x13,-948(x0)
# R: 추천 배치 25칸 + 이동 수(0/1, - 없음, Z 불가). 옮길 화물은 소문자
    addi x13,x0,82
    sw x13,-948(x0)
    addi x12,x0,0
    addi x11,x0,46
    addi x14,x0,100
mc_534:
    sw x11,1224(x12)
    addi x12,x12,4
    beq x12,x14,ne_535
    jal x0,mc_534
ne_535:
    lw x1,992(x0)
    beq x1,x0,rr_536
    lw x2,988(x0)
    lw x3,216(x2)
    lw x10,0(x1)
    addi x11,x0,1
    addi x12,x0,0
pt_538:
    and x14,x10,x11
    beq x14,x0,pts_539
    sw x3,1224(x12)
pts_539:
    add x11,x11,x11
    addi x12,x12,4
    addi x14,x0,100
    beq x12,x14,ne_540
    jal x0,pt_538
ne_540:
    lw x2,996(x0)
    sub x4,x2,x0
    and x4,x4,x31
    beq x4,x0,ne_541
    jal x0,rr_536
ne_541:
    lw x1,1000(x0)
    lw x3,236(x2)
    lw x10,0(x1)
    addi x11,x0,1
    addi x12,x0,0
pt_542:
    and x14,x10,x11
    beq x14,x0,pts_543
    sw x3,1224(x12)
pts_543:
    add x11,x11,x11
    addi x12,x12,4
    addi x14,x0,100
    beq x12,x14,ne_544
    jal x0,pt_542
ne_544:
rr_536:
    lw x1,1224(x0)
    addi x12,x0,0
    addi x14,x0,100
rp_545:
    lw x11,1224(x12)
    sw x11,-948(x0)
    addi x12,x12,4
    beq x12,x14,ne_546
    jal x0,rp_545
ne_546:
    lw x1,1004(x0)
    addi x2,x0,45
    sub x3,x1,x0
    and x3,x3,x31
    beq x3,x0,ne_549
    jal x0,rmv_547
ne_549:
    addi x2,x0,90
    addi x3,x0,2
    beq x1,x3,rmv_547
    addi x2,x1,48
rmv_547:
    sw x2,-948(x0)
    addi x13,x0,10
    sw x13,-948(x0)
# S: 모드, 대상, 배송 완료 수, 전체 수, 적재 검사(1/0), 오류(1/0)
    addi x13,x0,83
    sw x13,-948(x0)
    lw x1,812(x0)
    add x1,x1,x1
    add x1,x1,x1
    lw x2,340(x1)
    sw x2,-948(x0)
    lw x1,976(x0)
    addi x2,x0,45
    sub x3,x1,x0
    and x3,x3,x31
    beq x3,x0,ne_551
    jal x0,st_550
ne_551:
    lw x2,216(x1)
st_550:
    sw x2,-948(x0)
    lw x1,1024(x0)
    addi x1,x1,48
    sw x1,-948(x0)
    lw x1,808(x0)
    addi x1,x1,48
    sw x1,-948(x0)
    lw x1,984(x0)
    addi x1,x1,48
    sw x1,-948(x0)
    lw x1,1036(x0)
    addi x1,x1,48
    sw x1,-948(x0)
    addi x13,x0,10
    sw x13,-948(x0)
# P: 화물별 상태 글자 (C X A B P 순)
    addi x13,x0,80
    sw x13,-948(x0)
    lw x1,748(x0)
    sw x1,-948(x0)
    lw x1,752(x0)
    sw x1,-948(x0)
    lw x1,756(x0)
    sw x1,-948(x0)
    lw x1,760(x0)
    sw x1,-948(x0)
    lw x1,764(x0)
    sw x1,-948(x0)
    addi x13,x0,10
    sw x13,-948(x0)
# O: 배송 순서
    addi x13,x0,79
    sw x13,-948(x0)
    lw x2,808(x0)
    addi x3,x0,0
    add x2,x2,x2
    add x2,x2,x2
op_552:
    beq x3,x2,opd_553
    lw x4,788(x3)
    add x4,x4,x4
    add x4,x4,x4
    lw x4,216(x4)
    sw x4,-948(x0)
    addi x3,x3,4
    jal x0,op_552
opd_553:
    addi x13,x0,10
    sw x13,-948(x0)
# V: 탐색 후보 수, 걸린 사이클, 막히는 화물 수(공간만), 막히는 화물 수(최적)
    addi x13,x0,86
    sw x13,-948(x0)
    lw x1,1008(x0)
    addi x17,x0,12
    addi x18,x0,0
pd_554:
    lw x16,0(x17)
    beq x16,x0,pdd_556
    addi x15,x0,0
pds_558:
    sub x14,x1,x16
    and x14,x14,x31
    beq x14,x0,ne_559
    jal x0,pdo_555
ne_559:
    sub x1,x1,x16
    addi x15,x15,1
    jal x0,pds_558
pdo_555:
    beq x15,x0,pd1_560
    addi x18,x0,1
pd1_560:
    addi x14,x0,1
    beq x16,x14,pd2_561
    beq x18,x0,pdn_557
pd2_561:
    addi x15,x15,48
    sw x15,-948(x0)
pdn_557:
    addi x17,x17,4
    jal x0,pd_554
pdd_556:
    addi x13,x0,32
    sw x13,-948(x0)
    lw x1,1032(x0)
    lw x2,1028(x0)
    sub x1,x1,x2
    addi x17,x0,12
    addi x18,x0,0
pd_562:
    lw x16,0(x17)
    beq x16,x0,pdd_564
    addi x15,x0,0
pds_566:
    sub x14,x1,x16
    and x14,x14,x31
    beq x14,x0,ne_567
    jal x0,pdo_563
ne_567:
    sub x1,x1,x16
    addi x15,x15,1
    jal x0,pds_566
pdo_563:
    beq x15,x0,pd1_568
    addi x18,x0,1
pd1_568:
    addi x14,x0,1
    beq x16,x14,pd2_569
    beq x18,x0,pdn_565
pd2_569:
    addi x15,x15,48
    sw x15,-948(x0)
pdn_565:
    addi x17,x17,4
    jal x0,pd_562
pdd_564:
    addi x13,x0,32
    sw x13,-948(x0)
    lw x1,1016(x0)
    sub x2,x1,x0
    and x2,x2,x31
    beq x2,x0,ne_572
    jal x0,vb_570
ne_572:
    addi x17,x0,12
    addi x18,x0,0
pd_573:
    lw x16,0(x17)
    beq x16,x0,pdd_575
    addi x15,x0,0
pds_577:
    sub x14,x1,x16
    and x14,x14,x31
    beq x14,x0,ne_578
    jal x0,pdo_574
ne_578:
    sub x1,x1,x16
    addi x15,x15,1
    jal x0,pds_577
pdo_574:
    beq x15,x0,pd1_579
    addi x18,x0,1
pd1_579:
    addi x14,x0,1
    beq x16,x14,pd2_580
    beq x18,x0,pdn_576
pd2_580:
    addi x15,x15,48
    sw x15,-948(x0)
pdn_576:
    addi x17,x17,4
    jal x0,pd_573
pdd_575:
    jal x0,vb2_571
vb_570:
    addi x13,x0,45
    sw x13,-948(x0)
vb2_571:
    addi x13,x0,32
    sw x13,-948(x0)
    lw x1,1020(x0)
    sub x2,x1,x0
    and x2,x2,x31
    beq x2,x0,ne_583
    jal x0,vb_581
ne_583:
    addi x17,x0,12
    addi x18,x0,0
pd_584:
    lw x16,0(x17)
    beq x16,x0,pdd_586
    addi x15,x0,0
pds_588:
    sub x14,x1,x16
    and x14,x14,x31
    beq x14,x0,ne_589
    jal x0,pdo_585
ne_589:
    sub x1,x1,x16
    addi x15,x15,1
    jal x0,pds_588
pdo_585:
    beq x15,x0,pd1_590
    addi x18,x0,1
pd1_590:
    addi x14,x0,1
    beq x16,x14,pd2_591
    beq x18,x0,pdn_587
pd2_591:
    addi x15,x15,48
    sw x15,-948(x0)
pdn_587:
    addi x17,x17,4
    jal x0,pd_584
pdd_586:
    jal x0,vb2_582
vb_581:
    addi x13,x0,45
    sw x13,-948(x0)
vb2_582:
    addi x13,x0,10
    sw x13,-948(x0)
# T: 태그 원좌표 id,x,y; (보정용)
    addi x13,x0,84
    sw x13,-948(x0)
    lw x2,1092(x0)
    addi x3,x0,1096
tp_592:
    beq x2,x0,tpd_593
    lw x4,0(x3)
    addi x17,x0,12
    addi x18,x0,0
pd_594:
    lw x16,0(x17)
    beq x16,x0,pdd_596
    addi x15,x0,0
pds_598:
    sub x14,x4,x16
    and x14,x14,x31
    beq x14,x0,ne_599
    jal x0,pdo_595
ne_599:
    sub x4,x4,x16
    addi x15,x15,1
    jal x0,pds_598
pdo_595:
    beq x15,x0,pd1_600
    addi x18,x0,1
pd1_600:
    addi x14,x0,1
    beq x16,x14,pd2_601
    beq x18,x0,pdn_597
pd2_601:
    addi x15,x15,48
    sw x15,-948(x0)
pdn_597:
    addi x17,x17,4
    jal x0,pd_594
pdd_596:
    addi x13,x0,44
    sw x13,-948(x0)
    lw x4,4(x3)
    addi x17,x0,12
    addi x18,x0,0
pd_602:
    lw x16,0(x17)
    beq x16,x0,pdd_604
    addi x15,x0,0
pds_606:
    sub x14,x4,x16
    and x14,x14,x31
    beq x14,x0,ne_607
    jal x0,pdo_603
ne_607:
    sub x4,x4,x16
    addi x15,x15,1
    jal x0,pds_606
pdo_603:
    beq x15,x0,pd1_608
    addi x18,x0,1
pd1_608:
    addi x14,x0,1
    beq x16,x14,pd2_609
    beq x18,x0,pdn_605
pd2_609:
    addi x15,x15,48
    sw x15,-948(x0)
pdn_605:
    addi x17,x17,4
    jal x0,pd_602
pdd_604:
    addi x13,x0,44
    sw x13,-948(x0)
    lw x4,8(x3)
    addi x17,x0,12
    addi x18,x0,0
pd_610:
    lw x16,0(x17)
    beq x16,x0,pdd_612
    addi x15,x0,0
pds_614:
    sub x14,x4,x16
    and x14,x14,x31
    beq x14,x0,ne_615
    jal x0,pdo_611
ne_615:
    sub x4,x4,x16
    addi x15,x15,1
    jal x0,pds_614
pdo_611:
    beq x15,x0,pd1_616
    addi x18,x0,1
pd1_616:
    addi x14,x0,1
    beq x16,x14,pd2_617
    beq x18,x0,pdn_613
pd2_617:
    addi x15,x15,48
    sw x15,-948(x0)
pdn_613:
    addi x17,x17,4
    jal x0,pd_610
pdd_612:
    addi x13,x0,59
    sw x13,-948(x0)
    addi x3,x3,16
    addi x2,x2,-1
    jal x0,tp_592
tpd_593:
    addi x13,x0,10
    sw x13,-948(x0)
# E: 이번 프레임 이벤트 (코드 + 화물 글자)
    addi x2,x0,0
    lw x3,1324(x0)
ep_618:
    beq x2,x3,epd_619
    addi x13,x0,69
    sw x13,-948(x0)
    lw x4,1328(x2)
    sw x4,-948(x0)
    lw x4,1332(x2)
    beq x4,x0,epn_620
    sw x4,-948(x0)
epn_620:
    addi x13,x0,10
    sw x13,-948(x0)
    addi x2,x2,8
    jal x0,ep_618
epd_619:
    jal x0,wait
