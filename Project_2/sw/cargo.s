# cargo.s - CARGO FIT 엔진 (cargo_gen.py 가 만든 파일, 직접 고치지 말 것)
# P1 CORE 8개 명령만: add sub and addi lw sw beq jal
start:
    lw x31,4(x0)
    addi x1,x0,608
    addi x2,x0,1220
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
    lw x1,-2048(x0)
    lw x2,816(x0)
    beq x1,x2,wait
    sw x1,816(x0)
    lw x1,-2028(x0)
    sw x1,1028(x0)
    sw x0,1152(x0)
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
    lw x2,-2044(x0)
    addi x3,x0,-1792
blk:
    beq x2,x0,blk_done
    lw x4,0(x3)
    lw x5,4(x3)
    lw x6,8(x3)
    addi x7,x0,-16
    and x7,x4,x7
    beq x7,x0,ne_3
    jal x0,blk_next
ne_3:
    add x7,x4,x4
    add x7,x7,x7
    lw x7,276(x7)
    beq x7,x0,blk_next
    addi x30,x0,0
    addi x12,x0,16
    sub x13,x7,x12
    and x13,x13,x31
    beq x13,x0,ne_5
    jal x0,sec_4
ne_5:
    addi x30,x0,1
    addi x7,x7,-15
sec_4:
    addi x7,x7,-1
    add x29,x7,x7
    add x29,x29,x29
    lw x28,156(x29)
    lw x8,0(x28)
    sub x9,x6,x8
    and x9,x9,x31
    beq x9,x0,ne_6
    jal x0,blk_next
ne_6:
    lw x8,20(x28)
    sub x9,x6,x8
    and x9,x9,x31
    beq x9,x0,blk_next
    addi x9,x0,0
    lw x8,4(x28)
    sub x10,x6,x8
    and x10,x10,x31
    beq x10,x0,ne_8
    jal x0,row_7
ne_8:
    addi x9,x9,1
row_7:
    lw x8,8(x28)
    sub x10,x6,x8
    and x10,x10,x31
    beq x10,x0,ne_10
    jal x0,row_9
ne_10:
    addi x9,x9,1
row_9:
    lw x8,12(x28)
    sub x10,x6,x8
    and x10,x10,x31
    beq x10,x0,ne_12
    jal x0,row_11
ne_12:
    addi x9,x9,1
row_11:
    lw x8,16(x28)
    sub x10,x6,x8
    and x10,x10,x31
    beq x10,x0,ne_14
    jal x0,row_13
ne_14:
    addi x9,x9,1
row_13:
    lw x8,24(x28)
    sub x10,x5,x8
    and x10,x10,x31
    beq x10,x0,ne_15
    jal x0,blk_next
ne_15:
    lw x8,152(x0)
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
    beq x11,x0,ne_17
    jal x0,col_16
ne_17:
    addi x10,x10,1
col_16:
    lw x8,32(x28)
    sub x11,x5,x8
    and x11,x11,x31
    beq x11,x0,ne_19
    jal x0,col_18
ne_19:
    addi x10,x10,1
col_18:
    lw x8,36(x28)
    sub x11,x5,x8
    and x11,x11,x31
    beq x11,x0,ne_21
    jal x0,col_20
ne_21:
    addi x10,x10,1
col_20:
    lw x8,40(x28)
    sub x11,x5,x8
    and x11,x11,x31
    beq x11,x0,ne_23
    jal x0,col_22
ne_23:
    addi x10,x10,1
col_22:
    add x11,x9,x9
    add x11,x11,x11
    add x11,x11,x9
    add x11,x11,x10
    addi x12,x0,1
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
    addi x12,x0,1
    sw x12,608(x29)
blk_next:
    addi x3,x3,16
    addi x2,x2,-1
    jal x0,blk
blk_done:
# 태그 2개 화물: 두 태그의 상대 위치로 회전 판별
    lw x1,612(x0)
    addi x2,x0,1
    beq x1,x2,xd_24
    lw x1,840(x0)
    beq x1,x0,xd_24
    lw x1,920(x0)
    beq x1,x0,xd_24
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
    beq x5,x0,ne_25
    jal x0,xd_24
ne_25:
    sub x5,x1,x4
    and x5,x5,x31
    beq x5,x0,xd_24
    sub x5,x3,x0
    and x5,x5,x31
    beq x5,x0,ne_26
    jal x0,xd_24
ne_26:
    sub x5,x3,x4
    and x5,x5,x31
    beq x5,x0,xd_24
    add x2,x1,x1
    add x2,x2,x2
    add x2,x2,x1
    add x2,x2,x3
    add x2,x2,x2
    add x2,x2,x2
    lw x3,200(x0)
    add x2,x2,x3
    lw x2,0(x2)
    beq x2,x0,xd_24
    addi x2,x2,-1
    lw x3,552(x0)
    add x2,x2,x3
    lw x3,900(x0)
    add x3,x3,x3
    add x3,x3,x3
    add x2,x2,x3
    lw x2,0(x2)
    beq x2,x0,xd_24
    sw x2,612(x0)
xd_24:
    lw x1,616(x0)
    addi x2,x0,1
    beq x1,x2,xd_27
    lw x1,844(x0)
    beq x1,x0,xd_27
    lw x1,924(x0)
    beq x1,x0,xd_27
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
    beq x5,x0,ne_28
    jal x0,xd_27
ne_28:
    sub x5,x1,x4
    and x5,x5,x31
    beq x5,x0,xd_27
    sub x5,x3,x0
    and x5,x5,x31
    beq x5,x0,ne_29
    jal x0,xd_27
ne_29:
    sub x5,x3,x4
    and x5,x5,x31
    beq x5,x0,xd_27
    add x2,x1,x1
    add x2,x2,x2
    add x2,x2,x1
    add x2,x2,x3
    add x2,x2,x2
    add x2,x2,x2
    lw x3,204(x0)
    add x2,x2,x3
    lw x2,0(x2)
    beq x2,x0,xd_27
    addi x2,x2,-1
    lw x3,556(x0)
    add x2,x2,x3
    lw x3,904(x0)
    add x3,x3,x3
    add x3,x3,x3
    add x2,x2,x3
    lw x2,0(x2)
    beq x2,x0,xd_27
    sw x2,616(x0)
xd_27:
    lw x1,620(x0)
    addi x2,x0,1
    beq x1,x2,xd_30
    lw x1,848(x0)
    beq x1,x0,xd_30
    lw x1,928(x0)
    beq x1,x0,xd_30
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
    beq x5,x0,ne_31
    jal x0,xd_30
ne_31:
    sub x5,x1,x4
    and x5,x5,x31
    beq x5,x0,xd_30
    sub x5,x3,x0
    and x5,x5,x31
    beq x5,x0,ne_32
    jal x0,xd_30
ne_32:
    sub x5,x3,x4
    and x5,x5,x31
    beq x5,x0,xd_30
    add x2,x1,x1
    add x2,x2,x2
    add x2,x2,x1
    add x2,x2,x3
    add x2,x2,x2
    add x2,x2,x2
    lw x3,208(x0)
    add x2,x2,x3
    lw x2,0(x2)
    beq x2,x0,xd_30
    addi x2,x2,-1
    lw x3,560(x0)
    add x2,x2,x3
    lw x3,908(x0)
    add x3,x3,x3
    add x3,x3,x3
    add x2,x2,x3
    lw x2,0(x2)
    beq x2,x0,xd_30
    sw x2,620(x0)
xd_30:
# ---- 2) 흔들림 거르기: 같은 관측이 K 프레임 연속이면 확정. 못 봄(0)은 하차가 아님 ----
    lw x1,608(x0)
    lw x2,628(x0)
    lw x3,648(x0)
    beq x1,x2,db_33
    sw x1,628(x0)
    addi x3,x0,1
    jal x0,dbc_34
db_33:
    addi x3,x3,1
dbc_34:
    sw x3,648(x0)
    addi x4,x0,2
    sub x5,x3,x4
    and x5,x5,x31
    beq x5,x0,ne_38
    jal x0,dbn_35
ne_38:
    sw x1,668(x0)
dbn_35:
    lw x1,668(x0)
    beq x1,x0,dbk_37
    addi x2,x0,1
    beq x1,x2,ne_39
    jal x0,dba_36
ne_39:
    sw x0,688(x0)
    jal x0,dbk_37
dba_36:
    sw x1,688(x0)
dbk_37:
    lw x1,612(x0)
    lw x2,632(x0)
    lw x3,652(x0)
    beq x1,x2,db_40
    sw x1,632(x0)
    addi x3,x0,1
    jal x0,dbc_41
db_40:
    addi x3,x3,1
dbc_41:
    sw x3,652(x0)
    addi x4,x0,2
    sub x5,x3,x4
    and x5,x5,x31
    beq x5,x0,ne_45
    jal x0,dbn_42
ne_45:
    sw x1,672(x0)
dbn_42:
    lw x1,672(x0)
    beq x1,x0,dbk_44
    addi x2,x0,1
    beq x1,x2,ne_46
    jal x0,dba_43
ne_46:
    sw x0,692(x0)
    jal x0,dbk_44
dba_43:
    sw x1,692(x0)
dbk_44:
    lw x1,616(x0)
    lw x2,636(x0)
    lw x3,656(x0)
    beq x1,x2,db_47
    sw x1,636(x0)
    addi x3,x0,1
    jal x0,dbc_48
db_47:
    addi x3,x3,1
dbc_48:
    sw x3,656(x0)
    addi x4,x0,2
    sub x5,x3,x4
    and x5,x5,x31
    beq x5,x0,ne_52
    jal x0,dbn_49
ne_52:
    sw x1,676(x0)
dbn_49:
    lw x1,676(x0)
    beq x1,x0,dbk_51
    addi x2,x0,1
    beq x1,x2,ne_53
    jal x0,dba_50
ne_53:
    sw x0,696(x0)
    jal x0,dbk_51
dba_50:
    sw x1,696(x0)
dbk_51:
    lw x1,620(x0)
    lw x2,640(x0)
    lw x3,660(x0)
    beq x1,x2,db_54
    sw x1,640(x0)
    addi x3,x0,1
    jal x0,dbc_55
db_54:
    addi x3,x3,1
dbc_55:
    sw x3,660(x0)
    addi x4,x0,2
    sub x5,x3,x4
    and x5,x5,x31
    beq x5,x0,ne_59
    jal x0,dbn_56
ne_59:
    sw x1,680(x0)
dbn_56:
    lw x1,680(x0)
    beq x1,x0,dbk_58
    addi x2,x0,1
    beq x1,x2,ne_60
    jal x0,dba_57
ne_60:
    sw x0,700(x0)
    jal x0,dbk_58
dba_57:
    sw x1,700(x0)
dbk_58:
    lw x1,624(x0)
    lw x2,644(x0)
    lw x3,664(x0)
    beq x1,x2,db_61
    sw x1,644(x0)
    addi x3,x0,1
    jal x0,dbc_62
db_61:
    addi x3,x3,1
dbc_62:
    sw x3,664(x0)
    addi x4,x0,2
    sub x5,x3,x4
    and x5,x5,x31
    beq x5,x0,ne_66
    jal x0,dbn_63
ne_66:
    sw x1,684(x0)
dbn_63:
    lw x1,684(x0)
    beq x1,x0,dbk_65
    addi x2,x0,1
    beq x1,x2,ne_67
    jal x0,dba_64
ne_67:
    sw x0,704(x0)
    jal x0,dbk_65
dba_64:
    sw x1,704(x0)
dbk_65:
# ---- 3) 배송 대상, 현재 적재 상태 검사, 버튼 ----
    addi x1,x0,-1
    sw x1,976(x0)
    addi x2,x0,0
    lw x3,808(x0)
    add x3,x3,x3
    add x3,x3,x3
ft_68:
    beq x2,x3,ftd_70
    lw x4,788(x2)
    add x4,x4,x4
    add x4,x4,x4
    lw x5,708(x4)
    beq x5,x0,ftf_69
    addi x2,x2,4
    jal x0,ft_68
ftf_69:
    sw x4,976(x0)
    sw x2,980(x0)
ftd_70:
    addi x20,x0,0
    lw x21,688(x0)
    beq x21,x0,occ_71
    lw x22,708(x0)
    beq x22,x0,ne_72
    jal x0,occ_71
ne_72:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_71:
    lw x21,692(x0)
    beq x21,x0,occ_73
    lw x22,712(x0)
    beq x22,x0,ne_74
    jal x0,occ_73
ne_74:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_73:
    lw x21,696(x0)
    beq x21,x0,occ_75
    lw x22,716(x0)
    beq x22,x0,ne_76
    jal x0,occ_75
ne_76:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_75:
    lw x21,700(x0)
    beq x21,x0,occ_77
    lw x22,720(x0)
    beq x22,x0,ne_78
    jal x0,occ_77
ne_78:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_77:
    lw x21,704(x0)
    beq x21,x0,occ_79
    lw x22,724(x0)
    beq x22,x0,ne_80
    jal x0,occ_79
ne_80:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_79:
    addi x27,x0,1
    lw x24,808(x0)
    addi x25,x0,788
ck_81:
    beq x24,x0,ckd_84
    lw x21,0(x25)
    add x21,x21,x21
    add x21,x21,x21
    lw x22,708(x21)
    beq x22,x0,ne_85
    jal x0,ckn_82
ne_85:
    lw x26,688(x21)
    beq x26,x0,ckn_82
    lw x22,0(x26)
    and x23,x20,x22
    sub x20,x20,x23
    lw x22,4(x26)
    and x22,x22,x20
    beq x22,x0,ne_86
    jal x0,ckf_83
ne_86:
ckn_82:
    addi x25,x25,4
    addi x24,x24,-1
    jal x0,ck_81
ckf_83:
    addi x27,x0,0
ckd_84:
    sw x27,984(x0)
    lw x1,-2036(x0)
    lw x2,820(x0)
    beq x1,x2,k1d_87
    sw x1,820(x0)
# 인계 버튼: 배송 중이고 현재 대상이 확인대 위일 때만 완료
    lw x1,812(x0)
    beq x1,x0,k1d_87
    addi x2,x0,3
    beq x1,x2,k1d_87
    lw x4,976(x0)
    sub x5,x4,x0
    and x5,x5,x31
    beq x5,x0,ne_89
    jal x0,k1d_87
ne_89:
    lw x5,668(x4)
    addi x6,x0,1
    beq x5,x6,ne_90
    jal x0,k1d_87
ne_90:
    sw x6,708(x4)
    sw x0,688(x4)
    lw x11,1152(x0)
    addi x12,x0,64
    beq x11,x12,ev_91
    addi x12,x0,68
    sw x12,1156(x11)
    lw x12,216(x4)
    sw x12,1160(x11)
    addi x11,x11,8
    sw x11,1152(x0)
ev_91:
k1d_87:
    lw x1,-2032(x0)
    lw x2,824(x0)
    beq x1,x2,k2d_88
    sw x1,824(x0)
    lw x1,812(x0)
    beq x1,x0,ne_94
    jal x0,m1_92
ne_94:
# 모드 버튼(적재 중): 누락 검사 후 출발
    addi x9,x0,0
    addi x2,x0,0
    lw x3,808(x0)
    add x3,x3,x3
    add x3,x3,x3
ms_95:
    beq x2,x3,msd_97
    lw x4,788(x2)
    add x4,x4,x4
    add x4,x4,x4
    lw x5,688(x4)
    beq x5,x0,ne_98
    jal x0,msn_96
ne_98:
    addi x9,x9,1
    lw x11,1152(x0)
    addi x12,x0,64
    beq x11,x12,ev_99
    addi x12,x0,77
    sw x12,1156(x11)
    lw x12,216(x4)
    sw x12,1160(x11)
    addi x11,x11,8
    sw x11,1152(x0)
ev_99:
msn_96:
    addi x2,x2,4
    jal x0,ms_95
msd_97:
    beq x9,x0,ne_102
    jal x0,miss_100
ne_102:
    lw x1,984(x0)
    beq x1,x0,bad_101
    addi x1,x0,1
    sw x1,812(x0)
    lw x11,1152(x0)
    addi x12,x0,64
    beq x11,x12,ev_103
    addi x12,x0,71
    sw x12,1156(x11)
    addi x12,x0,0
    sw x12,1160(x11)
    addi x11,x11,8
    sw x11,1152(x0)
ev_103:
    jal x0,k2d_88
bad_101:
    lw x11,1152(x0)
    addi x12,x0,64
    beq x11,x12,ev_104
    addi x12,x0,66
    sw x12,1156(x11)
    addi x12,x0,0
    sw x12,1160(x11)
    addi x11,x11,8
    sw x11,1152(x0)
ev_104:
miss_100:
    addi x1,x0,8
    sw x1,828(x0)
    jal x0,k2d_88
m1_92:
    addi x2,x0,1
    beq x1,x2,ne_105
    jal x0,m2_93
ne_105:
# 모드 버튼(배송 중): 픽업 모드. 픽업 화물을 현재 대상 바로 뒤에 끼움
    lw x1,744(x0)
    beq x1,x0,ne_106
    jal x0,k2d_88
ne_106:
    lw x1,724(x0)
    beq x1,x0,ne_107
    jal x0,k2d_88
ne_107:
    lw x1,976(x0)
    sub x5,x1,x0
    and x5,x5,x31
    beq x5,x0,ne_108
    jal x0,k2d_88
ne_108:
    lw x2,808(x0)
    add x2,x2,x2
    add x2,x2,x2
    lw x3,980(x0)
    addi x3,x3,4
sh_109:
    beq x2,x3,shd_110
    lw x4,784(x2)
    sw x4,788(x2)
    addi x2,x2,-4
    jal x0,sh_109
shd_110:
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
    lw x11,1152(x0)
    addi x12,x0,64
    beq x11,x12,ev_111
    addi x12,x0,81
    sw x12,1156(x11)
    lw x12,216(x4)
    sw x12,1160(x11)
    addi x11,x11,8
    sw x11,1152(x0)
ev_111:
    jal x0,k2d_88
m2_93:
    addi x2,x0,2
    beq x1,x2,ne_112
    jal x0,k2d_88
ne_112:
# 모드 버튼(픽업 중, 아직 안 실음): 픽업 취소
    lw x1,704(x0)
    beq x1,x0,ne_113
    jal x0,k2d_88
ne_113:
    addi x2,x0,0
    lw x3,808(x0)
    add x3,x3,x3
    add x3,x3,x3
    addi x6,x0,4
rm_114:
    beq x2,x3,rmd_116
    lw x4,788(x2)
    beq x4,x6,rmf_115
    addi x2,x2,4
    jal x0,rm_114
rmf_115:
    addi x3,x3,-4
sl_117:
    beq x2,x3,sld_118
    lw x4,792(x2)
    sw x4,788(x2)
    addi x2,x2,4
    jal x0,sl_117
sld_118:
    lw x2,808(x0)
    addi x2,x2,-1
    sw x2,808(x0)
rmd_116:
    sw x0,744(x0)
    addi x1,x0,1
    sw x1,812(x0)
    addi x4,x0,16
    lw x11,1152(x0)
    addi x12,x0,64
    beq x11,x12,ev_119
    addi x12,x0,67
    sw x12,1156(x11)
    lw x12,216(x4)
    sw x12,1160(x11)
    addi x11,x11,8
    sw x11,1152(x0)
ev_119:
k2d_88:
# ---- 4) 자동 전환: 픽업 화물 적재 완료 -> 배송, 모두 배송 -> 종료 ----
    addi x1,x0,-1
    sw x1,976(x0)
    addi x2,x0,0
    lw x3,808(x0)
    add x3,x3,x3
    add x3,x3,x3
ft_120:
    beq x2,x3,ftd_122
    lw x4,788(x2)
    add x4,x4,x4
    add x4,x4,x4
    lw x5,708(x4)
    beq x5,x0,ftf_121
    addi x2,x2,4
    jal x0,ft_120
ftf_121:
    sw x4,976(x0)
    sw x2,980(x0)
ftd_122:
    addi x20,x0,0
    lw x21,688(x0)
    beq x21,x0,occ_123
    lw x22,708(x0)
    beq x22,x0,ne_124
    jal x0,occ_123
ne_124:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_123:
    lw x21,692(x0)
    beq x21,x0,occ_125
    lw x22,712(x0)
    beq x22,x0,ne_126
    jal x0,occ_125
ne_126:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_125:
    lw x21,696(x0)
    beq x21,x0,occ_127
    lw x22,716(x0)
    beq x22,x0,ne_128
    jal x0,occ_127
ne_128:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_127:
    lw x21,700(x0)
    beq x21,x0,occ_129
    lw x22,720(x0)
    beq x22,x0,ne_130
    jal x0,occ_129
ne_130:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_129:
    lw x21,704(x0)
    beq x21,x0,occ_131
    lw x22,724(x0)
    beq x22,x0,ne_132
    jal x0,occ_131
ne_132:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_131:
    addi x27,x0,1
    lw x24,808(x0)
    addi x25,x0,788
ck_133:
    beq x24,x0,ckd_136
    lw x21,0(x25)
    add x21,x21,x21
    add x21,x21,x21
    lw x22,708(x21)
    beq x22,x0,ne_137
    jal x0,ckn_134
ne_137:
    lw x26,688(x21)
    beq x26,x0,ckn_134
    lw x22,0(x26)
    and x23,x20,x22
    sub x20,x20,x23
    lw x22,4(x26)
    and x22,x22,x20
    beq x22,x0,ne_138
    jal x0,ckf_135
ne_138:
ckn_134:
    addi x25,x25,4
    addi x24,x24,-1
    jal x0,ck_133
ckf_135:
    addi x27,x0,0
ckd_136:
    sw x27,984(x0)
    lw x1,812(x0)
    addi x2,x0,2
    beq x1,x2,ne_141
    jal x0,a1_139
ne_141:
    lw x3,704(x0)
    beq x3,x0,a2_140
    addi x1,x0,1
    sw x1,812(x0)
    addi x4,x0,16
    lw x11,1152(x0)
    addi x12,x0,64
    beq x11,x12,ev_142
    addi x12,x0,76
    sw x12,1156(x11)
    lw x12,216(x4)
    sw x12,1160(x11)
    addi x11,x11,8
    sw x11,1152(x0)
ev_142:
    jal x0,a2_140
a1_139:
    addi x2,x0,1
    beq x1,x2,ne_143
    jal x0,a2_140
ne_143:
    lw x4,976(x0)
    sub x5,x4,x0
    and x5,x5,x31
    beq x5,x0,a2_140
    addi x1,x0,3
    sw x1,812(x0)
    lw x11,1152(x0)
    addi x12,x0,64
    beq x11,x12,ev_144
    addi x12,x0,70
    sw x12,1156(x11)
    addi x12,x0,0
    sw x12,1160(x11)
    addi x11,x11,8
    sw x11,1152(x0)
ev_144:
a2_140:
# ---- 5) 화물별 상태 글자, 추천할 화물(NPEND) 고르기 ----
    addi x1,x0,-1
    sw x1,988(x0)
    sw x0,1024(x0)
    lw x8,812(x0)
    lw x9,976(x0)
    lw x1,708(x0)
    beq x1,x0,std_150
    lw x2,1024(x0)
    addi x2,x2,1
    sw x2,1024(x0)
    addi x3,x0,68
    jal x0,st_145
std_150:
    lw x1,668(x0)
    addi x2,x0,1
    beq x1,x2,ne_151
    jal x0,stnp_146
ne_151:
    beq x8,x0,ne_153
    jal x0,stm_152
ne_153:
    lw x1,728(x0)
    beq x1,x0,stw_149
    jal x0,stk_148
stm_152:
    addi x2,x0,0
    beq x9,x2,ne_155
    jal x0,stt_154
ne_155:
    addi x3,x0,72
    jal x0,st_145
stt_154:
    jal x0,stw_149
stk_148:
    addi x3,x0,75
    lw x1,988(x0)
    sub x2,x1,x0
    and x2,x2,x31
    beq x2,x0,st_145
    addi x1,x0,0
    sw x1,988(x0)
    jal x0,st_145
stw_149:
    addi x3,x0,87
    jal x0,st_145
stnp_146:
    lw x1,688(x0)
    beq x1,x0,stnb_147
    lw x1,668(x0)
    addi x3,x0,79
    beq x1,x0,ne_156
    jal x0,st_145
ne_156:
    addi x3,x0,85
    jal x0,st_145
stnb_147:
    addi x3,x0,78
st_145:
    sw x3,748(x0)
    lw x1,712(x0)
    beq x1,x0,std_162
    lw x2,1024(x0)
    addi x2,x2,1
    sw x2,1024(x0)
    addi x3,x0,68
    jal x0,st_157
std_162:
    lw x1,672(x0)
    addi x2,x0,1
    beq x1,x2,ne_163
    jal x0,stnp_158
ne_163:
    beq x8,x0,ne_165
    jal x0,stm_164
ne_165:
    lw x1,732(x0)
    beq x1,x0,stw_161
    jal x0,stk_160
stm_164:
    addi x2,x0,4
    beq x9,x2,ne_167
    jal x0,stt_166
ne_167:
    addi x3,x0,72
    jal x0,st_157
stt_166:
    jal x0,stw_161
stk_160:
    addi x3,x0,75
    lw x1,988(x0)
    sub x2,x1,x0
    and x2,x2,x31
    beq x2,x0,st_157
    addi x1,x0,4
    sw x1,988(x0)
    jal x0,st_157
stw_161:
    addi x3,x0,87
    jal x0,st_157
stnp_158:
    lw x1,692(x0)
    beq x1,x0,stnb_159
    lw x1,672(x0)
    addi x3,x0,79
    beq x1,x0,ne_168
    jal x0,st_157
ne_168:
    addi x3,x0,85
    jal x0,st_157
stnb_159:
    addi x3,x0,78
st_157:
    sw x3,752(x0)
    lw x1,716(x0)
    beq x1,x0,std_174
    lw x2,1024(x0)
    addi x2,x2,1
    sw x2,1024(x0)
    addi x3,x0,68
    jal x0,st_169
std_174:
    lw x1,676(x0)
    addi x2,x0,1
    beq x1,x2,ne_175
    jal x0,stnp_170
ne_175:
    beq x8,x0,ne_177
    jal x0,stm_176
ne_177:
    lw x1,736(x0)
    beq x1,x0,stw_173
    jal x0,stk_172
stm_176:
    addi x2,x0,8
    beq x9,x2,ne_179
    jal x0,stt_178
ne_179:
    addi x3,x0,72
    jal x0,st_169
stt_178:
    jal x0,stw_173
stk_172:
    addi x3,x0,75
    lw x1,988(x0)
    sub x2,x1,x0
    and x2,x2,x31
    beq x2,x0,st_169
    addi x1,x0,8
    sw x1,988(x0)
    jal x0,st_169
stw_173:
    addi x3,x0,87
    jal x0,st_169
stnp_170:
    lw x1,696(x0)
    beq x1,x0,stnb_171
    lw x1,676(x0)
    addi x3,x0,79
    beq x1,x0,ne_180
    jal x0,st_169
ne_180:
    addi x3,x0,85
    jal x0,st_169
stnb_171:
    addi x3,x0,78
st_169:
    sw x3,756(x0)
    lw x1,720(x0)
    beq x1,x0,std_186
    lw x2,1024(x0)
    addi x2,x2,1
    sw x2,1024(x0)
    addi x3,x0,68
    jal x0,st_181
std_186:
    lw x1,680(x0)
    addi x2,x0,1
    beq x1,x2,ne_187
    jal x0,stnp_182
ne_187:
    beq x8,x0,ne_189
    jal x0,stm_188
ne_189:
    lw x1,740(x0)
    beq x1,x0,stw_185
    jal x0,stk_184
stm_188:
    addi x2,x0,12
    beq x9,x2,ne_191
    jal x0,stt_190
ne_191:
    addi x3,x0,72
    jal x0,st_181
stt_190:
    jal x0,stw_185
stk_184:
    addi x3,x0,75
    lw x1,988(x0)
    sub x2,x1,x0
    and x2,x2,x31
    beq x2,x0,st_181
    addi x1,x0,12
    sw x1,988(x0)
    jal x0,st_181
stw_185:
    addi x3,x0,87
    jal x0,st_181
stnp_182:
    lw x1,700(x0)
    beq x1,x0,stnb_183
    lw x1,680(x0)
    addi x3,x0,79
    beq x1,x0,ne_192
    jal x0,st_181
ne_192:
    addi x3,x0,85
    jal x0,st_181
stnb_183:
    addi x3,x0,78
st_181:
    sw x3,760(x0)
    lw x1,724(x0)
    beq x1,x0,std_198
    lw x2,1024(x0)
    addi x2,x2,1
    sw x2,1024(x0)
    addi x3,x0,68
    jal x0,st_193
std_198:
    lw x1,684(x0)
    addi x2,x0,1
    beq x1,x2,ne_199
    jal x0,stnp_194
ne_199:
    beq x8,x0,ne_201
    jal x0,stm_200
ne_201:
    lw x1,744(x0)
    beq x1,x0,stw_197
    jal x0,stk_196
stm_200:
    addi x2,x0,16
    beq x9,x2,ne_203
    jal x0,stt_202
ne_203:
    addi x3,x0,72
    jal x0,st_193
stt_202:
    addi x2,x0,2
    beq x8,x2,ne_204
    jal x0,stw_197
ne_204:
    lw x1,704(x0)
    beq x1,x0,ne_205
    jal x0,stw_197
ne_205:
    jal x0,stk_196
    jal x0,stw_197
stk_196:
    addi x3,x0,75
    lw x1,988(x0)
    sub x2,x1,x0
    and x2,x2,x31
    beq x2,x0,st_193
    addi x1,x0,16
    sw x1,988(x0)
    jal x0,st_193
stw_197:
    addi x3,x0,87
    jal x0,st_193
stnp_194:
    lw x1,704(x0)
    beq x1,x0,stnb_195
    lw x1,684(x0)
    addi x3,x0,79
    beq x1,x0,ne_206
    jal x0,st_193
ne_206:
    addi x3,x0,85
    jal x0,st_193
stnb_195:
    addi x3,x0,45
    addi x2,x0,2
    beq x8,x2,ne_207
    jal x0,st_193
ne_207:
    addi x3,x0,81
st_193:
    sw x3,764(x0)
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
    lw x1,988(x0)
    sub x2,x1,x0
    and x2,x2,x31
    beq x2,x0,ne_208
    jal x0,search_done
ne_208:
    sw x0,1016(x0)
    addi x2,x0,2
    sw x2,1004(x0)
    addi x16,x0,0
    lw x21,688(x0)
    beq x21,x0,occ_209
    lw x22,708(x0)
    beq x22,x0,ne_210
    jal x0,occ_209
ne_210:
    lw x22,0(x21)
    and x23,x16,x22
    add x16,x16,x22
    sub x16,x16,x23
occ_209:
    lw x21,692(x0)
    beq x21,x0,occ_211
    lw x22,712(x0)
    beq x22,x0,ne_212
    jal x0,occ_211
ne_212:
    lw x22,0(x21)
    and x23,x16,x22
    add x16,x16,x22
    sub x16,x16,x23
occ_211:
    lw x21,696(x0)
    beq x21,x0,occ_213
    lw x22,716(x0)
    beq x22,x0,ne_214
    jal x0,occ_213
ne_214:
    lw x22,0(x21)
    and x23,x16,x22
    add x16,x16,x22
    sub x16,x16,x23
occ_213:
    lw x21,700(x0)
    beq x21,x0,occ_215
    lw x22,720(x0)
    beq x22,x0,ne_216
    jal x0,occ_215
ne_216:
    lw x22,0(x21)
    and x23,x16,x22
    add x16,x16,x22
    sub x16,x16,x23
occ_215:
    lw x21,704(x0)
    beq x21,x0,occ_217
    lw x22,724(x0)
    beq x22,x0,ne_218
    jal x0,occ_217
ne_218:
    lw x22,0(x21)
    and x23,x16,x22
    add x16,x16,x22
    sub x16,x16,x23
occ_217:
# 공간만 보는 배치(비교용): 선호 순서 첫 빈자리
    lw x6,568(x1)
    lw x7,588(x1)
sp_219:
    beq x7,x0,spd_221
    lw x8,0(x6)
    and x8,x8,x16
    beq x8,x0,ne_222
    jal x0,spn_220
ne_222:
    sw x6,1016(x0)
    jal x0,spd_221
spn_220:
    addi x6,x6,16
    addi x7,x7,-1
    jal x0,sp_219
spd_221:
# 0개 이동: 빈자리 + 순차 하차 가능한 첫 배치 (선호 순서)
    lw x6,568(x1)
    lw x7,588(x1)
p0_223:
    beq x7,x0,p0d_225
    lw x8,1008(x0)
    addi x8,x8,1
    sw x8,1008(x0)
    lw x8,0(x6)
    and x8,x8,x16
    beq x8,x0,ne_226
    jal x0,p0n_224
ne_226:
    sw x6,688(x1)
    addi x20,x0,0
    lw x21,688(x0)
    beq x21,x0,occ_227
    lw x22,708(x0)
    beq x22,x0,ne_228
    jal x0,occ_227
ne_228:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_227:
    lw x21,692(x0)
    beq x21,x0,occ_229
    lw x22,712(x0)
    beq x22,x0,ne_230
    jal x0,occ_229
ne_230:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_229:
    lw x21,696(x0)
    beq x21,x0,occ_231
    lw x22,716(x0)
    beq x22,x0,ne_232
    jal x0,occ_231
ne_232:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_231:
    lw x21,700(x0)
    beq x21,x0,occ_233
    lw x22,720(x0)
    beq x22,x0,ne_234
    jal x0,occ_233
ne_234:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_233:
    lw x21,704(x0)
    beq x21,x0,occ_235
    lw x22,724(x0)
    beq x22,x0,ne_236
    jal x0,occ_235
ne_236:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_235:
    addi x27,x0,1
    lw x24,808(x0)
    addi x25,x0,788
ck_237:
    beq x24,x0,ckd_240
    lw x21,0(x25)
    add x21,x21,x21
    add x21,x21,x21
    lw x22,708(x21)
    beq x22,x0,ne_241
    jal x0,ckn_238
ne_241:
    lw x26,688(x21)
    beq x26,x0,ckn_238
    lw x22,0(x26)
    and x23,x20,x22
    sub x20,x20,x23
    lw x22,4(x26)
    and x22,x22,x20
    beq x22,x0,ne_242
    jal x0,ckf_239
ne_242:
ckn_238:
    addi x25,x25,4
    addi x24,x24,-1
    jal x0,ck_237
ckf_239:
    addi x27,x0,0
ckd_240:
    sw x0,688(x1)
    beq x27,x0,p0n_224
    sw x6,992(x0)
    sw x0,1004(x0)
    jal x0,blockers
p0n_224:
    addi x6,x6,16
    addi x7,x7,-1
    jal x0,p0_223
p0d_225:
# 1개 이동: 실린 화물 Q 하나를 옮겨서 되는 조합 중 Q 이동 거리 최소
    addi x12,x0,1000
    sw x12,1012(x0)
    addi x2,x0,0
ql_243:
    addi x12,x0,20
    beq x2,x12,blockers_or_fail
    beq x2,x1,qn_244
    lw x3,688(x2)
    beq x3,x0,qn_244
    lw x12,708(x2)
    beq x12,x0,ne_245
    jal x0,qn_244
ne_245:
    lw x12,0(x3)
    and x13,x16,x12
    sub x9,x16,x13
    sw x9,1044(x0)
    lw x4,568(x2)
    lw x5,588(x2)
qq_246:
    beq x5,x0,qqd_248
    beq x4,x3,qqn_247
    lw x12,0(x4)
    lw x9,1044(x0)
    and x13,x12,x9
    beq x13,x0,ne_249
    jal x0,qqn_247
ne_249:
    and x13,x9,x12
    add x10,x9,x12
    sub x10,x10,x13
    sw x10,1048(x0)
    lw x11,8(x4)
    lw x12,8(x3)
    sub x11,x11,x12
    and x13,x11,x31
    beq x13,x0,abs_250
    sub x11,x0,x11
abs_250:
    lw x12,12(x4)
    lw x13,12(x3)
    sub x12,x12,x13
    and x13,x12,x31
    beq x13,x0,abs_251
    sub x12,x0,x12
abs_251:
    add x11,x11,x12
    lw x12,1012(x0)
    sub x13,x11,x12
    and x13,x13,x31
    beq x13,x0,qqn_247
    sw x4,688(x2)
    lw x6,568(x1)
    lw x7,588(x1)
nl_252:
    beq x7,x0,nd_254
    lw x8,1008(x0)
    addi x8,x8,1
    sw x8,1008(x0)
    lw x8,0(x6)
    lw x10,1048(x0)
    and x8,x8,x10
    beq x8,x0,ne_255
    jal x0,nn_253
ne_255:
    sw x6,688(x1)
    addi x20,x0,0
    lw x21,688(x0)
    beq x21,x0,occ_256
    lw x22,708(x0)
    beq x22,x0,ne_257
    jal x0,occ_256
ne_257:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_256:
    lw x21,692(x0)
    beq x21,x0,occ_258
    lw x22,712(x0)
    beq x22,x0,ne_259
    jal x0,occ_258
ne_259:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_258:
    lw x21,696(x0)
    beq x21,x0,occ_260
    lw x22,716(x0)
    beq x22,x0,ne_261
    jal x0,occ_260
ne_261:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_260:
    lw x21,700(x0)
    beq x21,x0,occ_262
    lw x22,720(x0)
    beq x22,x0,ne_263
    jal x0,occ_262
ne_263:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_262:
    lw x21,704(x0)
    beq x21,x0,occ_264
    lw x22,724(x0)
    beq x22,x0,ne_265
    jal x0,occ_264
ne_265:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_264:
    addi x27,x0,1
    lw x24,808(x0)
    addi x25,x0,788
ck_266:
    beq x24,x0,ckd_269
    lw x21,0(x25)
    add x21,x21,x21
    add x21,x21,x21
    lw x22,708(x21)
    beq x22,x0,ne_270
    jal x0,ckn_267
ne_270:
    lw x26,688(x21)
    beq x26,x0,ckn_267
    lw x22,0(x26)
    and x23,x20,x22
    sub x20,x20,x23
    lw x22,4(x26)
    and x22,x22,x20
    beq x22,x0,ne_271
    jal x0,ckf_268
ne_271:
ckn_267:
    addi x25,x25,4
    addi x24,x24,-1
    jal x0,ck_266
ckf_268:
    addi x27,x0,0
ckd_269:
    sw x0,688(x1)
    beq x27,x0,nn_253
    sw x11,1012(x0)
    sw x6,992(x0)
    sw x2,996(x0)
    sw x4,1000(x0)
    addi x8,x0,1
    sw x8,1004(x0)
    jal x0,nd_254
nn_253:
    addi x6,x6,16
    addi x7,x7,-1
    jal x0,nl_252
nd_254:
    sw x3,688(x2)
qqn_247:
    addi x4,x4,16
    addi x5,x5,-1
    jal x0,qq_246
qqd_248:
qn_244:
    addi x2,x2,4
    jal x0,ql_243
blockers_or_fail:
    lw x8,1004(x0)
    addi x9,x0,2
    beq x8,x9,search_fail
blockers:
# 비교: 공간만 본 배치 vs 최적 배치에서 순차 하차 때 막히는 화물 수
    lw x1,988(x0)
    addi x27,x0,-1
    lw x6,1016(x0)
    beq x6,x0,bk_272
    sw x6,688(x1)
    addi x20,x0,0
    lw x21,688(x0)
    beq x21,x0,occ_273
    lw x22,708(x0)
    beq x22,x0,ne_274
    jal x0,occ_273
ne_274:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_273:
    lw x21,692(x0)
    beq x21,x0,occ_275
    lw x22,712(x0)
    beq x22,x0,ne_276
    jal x0,occ_275
ne_276:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_275:
    lw x21,696(x0)
    beq x21,x0,occ_277
    lw x22,716(x0)
    beq x22,x0,ne_278
    jal x0,occ_277
ne_278:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_277:
    lw x21,700(x0)
    beq x21,x0,occ_279
    lw x22,720(x0)
    beq x22,x0,ne_280
    jal x0,occ_279
ne_280:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_279:
    lw x21,704(x0)
    beq x21,x0,occ_281
    lw x22,724(x0)
    beq x22,x0,ne_282
    jal x0,occ_281
ne_282:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_281:
    addi x27,x0,0
    lw x24,808(x0)
    addi x25,x0,788
ck_283:
    beq x24,x0,ckd_286
    lw x21,0(x25)
    add x21,x21,x21
    add x21,x21,x21
    lw x22,708(x21)
    beq x22,x0,ne_287
    jal x0,ckn_284
ne_287:
    lw x26,688(x21)
    beq x26,x0,ckn_284
    lw x22,0(x26)
    and x23,x20,x22
    sub x20,x20,x23
    lw x22,4(x26)
    and x22,x22,x20
    beq x22,x0,ckn_284
    addi x27,x27,1
ckn_284:
    addi x25,x25,4
    addi x24,x24,-1
    jal x0,ck_283
ckf_285:
    addi x27,x0,0
ckd_286:
    sw x0,688(x1)
bk_272:
    sw x27,1016(x0)
    addi x27,x0,-1
    lw x6,992(x0)
    beq x6,x0,bk_288
    lw x7,996(x0)
    sub x8,x7,x0
    and x8,x8,x31
    beq x8,x0,ne_290
    jal x0,bkq_289
ne_290:
    lw x8,1000(x0)
    lw x5,688(x7)
    sw x8,688(x7)
bkq_289:
    sw x6,688(x1)
    addi x20,x0,0
    lw x21,688(x0)
    beq x21,x0,occ_291
    lw x22,708(x0)
    beq x22,x0,ne_292
    jal x0,occ_291
ne_292:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_291:
    lw x21,692(x0)
    beq x21,x0,occ_293
    lw x22,712(x0)
    beq x22,x0,ne_294
    jal x0,occ_293
ne_294:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_293:
    lw x21,696(x0)
    beq x21,x0,occ_295
    lw x22,716(x0)
    beq x22,x0,ne_296
    jal x0,occ_295
ne_296:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_295:
    lw x21,700(x0)
    beq x21,x0,occ_297
    lw x22,720(x0)
    beq x22,x0,ne_298
    jal x0,occ_297
ne_298:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_297:
    lw x21,704(x0)
    beq x21,x0,occ_299
    lw x22,724(x0)
    beq x22,x0,ne_300
    jal x0,occ_299
ne_300:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_299:
    addi x27,x0,0
    lw x24,808(x0)
    addi x25,x0,788
ck_301:
    beq x24,x0,ckd_304
    lw x21,0(x25)
    add x21,x21,x21
    add x21,x21,x21
    lw x22,708(x21)
    beq x22,x0,ne_305
    jal x0,ckn_302
ne_305:
    lw x26,688(x21)
    beq x26,x0,ckn_302
    lw x22,0(x26)
    and x23,x20,x22
    sub x20,x20,x23
    lw x22,4(x26)
    and x22,x22,x20
    beq x22,x0,ckn_302
    addi x27,x27,1
ckn_302:
    addi x25,x25,4
    addi x24,x24,-1
    jal x0,ck_301
ckf_303:
    addi x27,x0,0
ckd_304:
    sw x0,688(x1)
    lw x7,996(x0)
    sub x8,x7,x0
    and x8,x8,x31
    beq x8,x0,ne_307
    jal x0,bkr_306
ne_307:
    sw x5,688(x7)
bkr_306:
bk_288:
    sw x27,1020(x0)
    jal x0,search_done
search_fail:
    lw x1,988(x0)
    addi x27,x0,-1
    lw x6,1016(x0)
    beq x6,x0,bk_308
    sw x6,688(x1)
    addi x20,x0,0
    lw x21,688(x0)
    beq x21,x0,occ_309
    lw x22,708(x0)
    beq x22,x0,ne_310
    jal x0,occ_309
ne_310:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_309:
    lw x21,692(x0)
    beq x21,x0,occ_311
    lw x22,712(x0)
    beq x22,x0,ne_312
    jal x0,occ_311
ne_312:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_311:
    lw x21,696(x0)
    beq x21,x0,occ_313
    lw x22,716(x0)
    beq x22,x0,ne_314
    jal x0,occ_313
ne_314:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_313:
    lw x21,700(x0)
    beq x21,x0,occ_315
    lw x22,720(x0)
    beq x22,x0,ne_316
    jal x0,occ_315
ne_316:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_315:
    lw x21,704(x0)
    beq x21,x0,occ_317
    lw x22,724(x0)
    beq x22,x0,ne_318
    jal x0,occ_317
ne_318:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_317:
    addi x27,x0,0
    lw x24,808(x0)
    addi x25,x0,788
ck_319:
    beq x24,x0,ckd_322
    lw x21,0(x25)
    add x21,x21,x21
    add x21,x21,x21
    lw x22,708(x21)
    beq x22,x0,ne_323
    jal x0,ckn_320
ne_323:
    lw x26,688(x21)
    beq x26,x0,ckn_320
    lw x22,0(x26)
    and x23,x20,x22
    sub x20,x20,x23
    lw x22,4(x26)
    and x22,x22,x20
    beq x22,x0,ckn_320
    addi x27,x27,1
ckn_320:
    addi x25,x25,4
    addi x24,x24,-1
    jal x0,ck_319
ckf_321:
    addi x27,x0,0
ckd_322:
    sw x0,688(x1)
bk_308:
    sw x27,1016(x0)
    addi x2,x0,90
    sw x2,748(x1)
search_done:
# ---- 7) 상태 바뀜 이벤트(오하차, 보류), 오류/대기 표시 ----
    addi x9,x0,0
    addi x10,x0,0
    lw x1,748(x0)
    lw x2,768(x0)
    sw x1,768(x0)
    addi x3,x0,87
    beq x1,x3,ne_328
    jal x0,tw_324
ne_328:
    addi x9,x0,1
    beq x1,x2,tn_327
    addi x4,x0,0
    lw x11,1152(x0)
    addi x12,x0,64
    beq x11,x12,ev_329
    addi x12,x0,87
    sw x12,1156(x11)
    lw x12,216(x4)
    sw x12,1160(x11)
    addi x11,x11,8
    sw x11,1152(x0)
ev_329:
    jal x0,tn_327
tw_324:
    addi x3,x0,90
    beq x1,x3,ne_330
    jal x0,tz_325
ne_330:
    addi x9,x0,1
    beq x1,x2,tn_327
    addi x4,x0,0
    lw x11,1152(x0)
    addi x12,x0,64
    beq x11,x12,ev_331
    addi x12,x0,90
    sw x12,1156(x11)
    lw x12,216(x4)
    sw x12,1160(x11)
    addi x11,x11,8
    sw x11,1152(x0)
ev_331:
    jal x0,tn_327
tz_325:
    addi x3,x0,75
    beq x1,x3,ne_333
    jal x0,wt_332
ne_333:
    addi x10,x0,1
wt_332:
    addi x3,x0,72
    beq x1,x3,ne_335
    jal x0,wt_334
ne_335:
    addi x10,x0,1
wt_334:
    addi x3,x0,81
    beq x1,x3,ne_337
    jal x0,wt_336
ne_337:
    addi x10,x0,1
wt_336:
tn_327:
    lw x1,752(x0)
    lw x2,772(x0)
    sw x1,772(x0)
    addi x3,x0,87
    beq x1,x3,ne_342
    jal x0,tw_338
ne_342:
    addi x9,x0,1
    beq x1,x2,tn_341
    addi x4,x0,4
    lw x11,1152(x0)
    addi x12,x0,64
    beq x11,x12,ev_343
    addi x12,x0,87
    sw x12,1156(x11)
    lw x12,216(x4)
    sw x12,1160(x11)
    addi x11,x11,8
    sw x11,1152(x0)
ev_343:
    jal x0,tn_341
tw_338:
    addi x3,x0,90
    beq x1,x3,ne_344
    jal x0,tz_339
ne_344:
    addi x9,x0,1
    beq x1,x2,tn_341
    addi x4,x0,4
    lw x11,1152(x0)
    addi x12,x0,64
    beq x11,x12,ev_345
    addi x12,x0,90
    sw x12,1156(x11)
    lw x12,216(x4)
    sw x12,1160(x11)
    addi x11,x11,8
    sw x11,1152(x0)
ev_345:
    jal x0,tn_341
tz_339:
    addi x3,x0,75
    beq x1,x3,ne_347
    jal x0,wt_346
ne_347:
    addi x10,x0,1
wt_346:
    addi x3,x0,72
    beq x1,x3,ne_349
    jal x0,wt_348
ne_349:
    addi x10,x0,1
wt_348:
    addi x3,x0,81
    beq x1,x3,ne_351
    jal x0,wt_350
ne_351:
    addi x10,x0,1
wt_350:
tn_341:
    lw x1,756(x0)
    lw x2,776(x0)
    sw x1,776(x0)
    addi x3,x0,87
    beq x1,x3,ne_356
    jal x0,tw_352
ne_356:
    addi x9,x0,1
    beq x1,x2,tn_355
    addi x4,x0,8
    lw x11,1152(x0)
    addi x12,x0,64
    beq x11,x12,ev_357
    addi x12,x0,87
    sw x12,1156(x11)
    lw x12,216(x4)
    sw x12,1160(x11)
    addi x11,x11,8
    sw x11,1152(x0)
ev_357:
    jal x0,tn_355
tw_352:
    addi x3,x0,90
    beq x1,x3,ne_358
    jal x0,tz_353
ne_358:
    addi x9,x0,1
    beq x1,x2,tn_355
    addi x4,x0,8
    lw x11,1152(x0)
    addi x12,x0,64
    beq x11,x12,ev_359
    addi x12,x0,90
    sw x12,1156(x11)
    lw x12,216(x4)
    sw x12,1160(x11)
    addi x11,x11,8
    sw x11,1152(x0)
ev_359:
    jal x0,tn_355
tz_353:
    addi x3,x0,75
    beq x1,x3,ne_361
    jal x0,wt_360
ne_361:
    addi x10,x0,1
wt_360:
    addi x3,x0,72
    beq x1,x3,ne_363
    jal x0,wt_362
ne_363:
    addi x10,x0,1
wt_362:
    addi x3,x0,81
    beq x1,x3,ne_365
    jal x0,wt_364
ne_365:
    addi x10,x0,1
wt_364:
tn_355:
    lw x1,760(x0)
    lw x2,780(x0)
    sw x1,780(x0)
    addi x3,x0,87
    beq x1,x3,ne_370
    jal x0,tw_366
ne_370:
    addi x9,x0,1
    beq x1,x2,tn_369
    addi x4,x0,12
    lw x11,1152(x0)
    addi x12,x0,64
    beq x11,x12,ev_371
    addi x12,x0,87
    sw x12,1156(x11)
    lw x12,216(x4)
    sw x12,1160(x11)
    addi x11,x11,8
    sw x11,1152(x0)
ev_371:
    jal x0,tn_369
tw_366:
    addi x3,x0,90
    beq x1,x3,ne_372
    jal x0,tz_367
ne_372:
    addi x9,x0,1
    beq x1,x2,tn_369
    addi x4,x0,12
    lw x11,1152(x0)
    addi x12,x0,64
    beq x11,x12,ev_373
    addi x12,x0,90
    sw x12,1156(x11)
    lw x12,216(x4)
    sw x12,1160(x11)
    addi x11,x11,8
    sw x11,1152(x0)
ev_373:
    jal x0,tn_369
tz_367:
    addi x3,x0,75
    beq x1,x3,ne_375
    jal x0,wt_374
ne_375:
    addi x10,x0,1
wt_374:
    addi x3,x0,72
    beq x1,x3,ne_377
    jal x0,wt_376
ne_377:
    addi x10,x0,1
wt_376:
    addi x3,x0,81
    beq x1,x3,ne_379
    jal x0,wt_378
ne_379:
    addi x10,x0,1
wt_378:
tn_369:
    lw x1,764(x0)
    lw x2,784(x0)
    sw x1,784(x0)
    addi x3,x0,87
    beq x1,x3,ne_384
    jal x0,tw_380
ne_384:
    addi x9,x0,1
    beq x1,x2,tn_383
    addi x4,x0,16
    lw x11,1152(x0)
    addi x12,x0,64
    beq x11,x12,ev_385
    addi x12,x0,87
    sw x12,1156(x11)
    lw x12,216(x4)
    sw x12,1160(x11)
    addi x11,x11,8
    sw x11,1152(x0)
ev_385:
    jal x0,tn_383
tw_380:
    addi x3,x0,90
    beq x1,x3,ne_386
    jal x0,tz_381
ne_386:
    addi x9,x0,1
    beq x1,x2,tn_383
    addi x4,x0,16
    lw x11,1152(x0)
    addi x12,x0,64
    beq x11,x12,ev_387
    addi x12,x0,90
    sw x12,1156(x11)
    lw x12,216(x4)
    sw x12,1160(x11)
    addi x11,x11,8
    sw x11,1152(x0)
ev_387:
    jal x0,tn_383
tz_381:
    addi x3,x0,75
    beq x1,x3,ne_389
    jal x0,wt_388
ne_389:
    addi x10,x0,1
wt_388:
    addi x3,x0,72
    beq x1,x3,ne_391
    jal x0,wt_390
ne_391:
    addi x10,x0,1
wt_390:
    addi x3,x0,81
    beq x1,x3,ne_393
    jal x0,wt_392
ne_393:
    addi x10,x0,1
wt_392:
tn_383:
    lw x1,984(x0)
    beq x1,x0,ne_395
    jal x0,bok_394
ne_395:
    addi x9,x0,1
bok_394:
    lw x1,828(x0)
    beq x1,x0,efl_396
    addi x9,x0,1
    addi x1,x1,-1
    sw x1,828(x0)
efl_396:
    sw x9,1036(x0)
    sw x10,1040(x0)
    lw x1,-2028(x0)
    sw x1,1032(x0)
# ---- 8) LED / HEX ----
    addi x1,x0,0
    beq x9,x0,le_397
    lw x1,8(x0)
le_397:
    sw x1,-960(x0)
    addi x1,x0,256
    beq x9,x0,le2_398
    addi x1,x0,0
le2_398:
    lw x2,832(x0)
    addi x3,x0,1
    sub x2,x3,x2
    sw x2,832(x0)
    beq x10,x0,le3_399
    beq x2,x0,le3_399
    addi x1,x1,254
le3_399:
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
    beq x2,x0,ne_402
    jal x0,ht_400
ne_402:
    lw x2,256(x1)
    sw x2,-1016(x0)
ht_400:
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
pc_403:
    sub x5,x1,x4
    and x5,x5,x31
    beq x5,x0,ne_406
    jal x0,pcd_404
ne_406:
    addi x1,x1,-100
    addi x3,x3,1
    jal x0,pc_403
pcd_404:
    sw x3,-1004(x0)
    add x6,x3,x0
    beq x3,x0,ne_407
    jal x0,pcb_405
ne_407:
    sw x16,-1004(x0)
pcb_405:
    addi x3,x0,0
    addi x4,x0,10
pc_408:
    sub x5,x1,x4
    and x5,x5,x31
    beq x5,x0,ne_411
    jal x0,pcd_409
ne_411:
    addi x1,x1,-10
    addi x3,x3,1
    jal x0,pc_408
pcd_409:
    sw x3,-1000(x0)
    add x7,x3,x6
    beq x7,x0,ne_412
    jal x0,pcb_410
ne_412:
    sw x16,-1000(x0)
pcb_410:
    sw x1,-996(x0)
# ---- 9) PC 시리얼 한 프레임 (대시보드 규격은 host/PROTOCOL.md) ----
txw_413:
    lw x1,-2024(x0)
    beq x1,x0,ne_414
    jal x0,txw_413
ne_414:
# M: 실제 적재 지도 25칸
    addi x13,x0,77
    sw x13,-948(x0)
    addi x12,x0,0
    addi x11,x0,46
    addi x14,x0,100
mc_415:
    sw x11,1052(x12)
    addi x12,x12,4
    beq x12,x14,ne_416
    jal x0,mc_415
ne_416:
    lw x1,688(x0)
    beq x1,x0,mm_417
    lw x2,708(x0)
    beq x2,x0,ne_418
    jal x0,mm_417
ne_418:
    lw x3,216(x0)
    lw x10,0(x1)
    addi x11,x0,1
    addi x12,x0,0
pt_419:
    and x14,x10,x11
    beq x14,x0,pts_420
    sw x3,1052(x12)
pts_420:
    add x11,x11,x11
    addi x12,x12,4
    addi x14,x0,100
    beq x12,x14,ne_421
    jal x0,pt_419
ne_421:
mm_417:
    lw x1,692(x0)
    beq x1,x0,mm_422
    lw x2,712(x0)
    beq x2,x0,ne_423
    jal x0,mm_422
ne_423:
    lw x3,220(x0)
    lw x10,0(x1)
    addi x11,x0,1
    addi x12,x0,0
pt_424:
    and x14,x10,x11
    beq x14,x0,pts_425
    sw x3,1052(x12)
pts_425:
    add x11,x11,x11
    addi x12,x12,4
    addi x14,x0,100
    beq x12,x14,ne_426
    jal x0,pt_424
ne_426:
mm_422:
    lw x1,696(x0)
    beq x1,x0,mm_427
    lw x2,716(x0)
    beq x2,x0,ne_428
    jal x0,mm_427
ne_428:
    lw x3,224(x0)
    lw x10,0(x1)
    addi x11,x0,1
    addi x12,x0,0
pt_429:
    and x14,x10,x11
    beq x14,x0,pts_430
    sw x3,1052(x12)
pts_430:
    add x11,x11,x11
    addi x12,x12,4
    addi x14,x0,100
    beq x12,x14,ne_431
    jal x0,pt_429
ne_431:
mm_427:
    lw x1,700(x0)
    beq x1,x0,mm_432
    lw x2,720(x0)
    beq x2,x0,ne_433
    jal x0,mm_432
ne_433:
    lw x3,228(x0)
    lw x10,0(x1)
    addi x11,x0,1
    addi x12,x0,0
pt_434:
    and x14,x10,x11
    beq x14,x0,pts_435
    sw x3,1052(x12)
pts_435:
    add x11,x11,x11
    addi x12,x12,4
    addi x14,x0,100
    beq x12,x14,ne_436
    jal x0,pt_434
ne_436:
mm_432:
    lw x1,704(x0)
    beq x1,x0,mm_437
    lw x2,724(x0)
    beq x2,x0,ne_438
    jal x0,mm_437
ne_438:
    lw x3,232(x0)
    lw x10,0(x1)
    addi x11,x0,1
    addi x12,x0,0
pt_439:
    and x14,x10,x11
    beq x14,x0,pts_440
    sw x3,1052(x12)
pts_440:
    add x11,x11,x11
    addi x12,x12,4
    addi x14,x0,100
    beq x12,x14,ne_441
    jal x0,pt_439
ne_441:
mm_437:
    addi x12,x0,0
    addi x14,x0,100
mp_442:
    lw x11,1052(x12)
    sw x11,-948(x0)
    addi x12,x12,4
    beq x12,x14,ne_443
    jal x0,mp_442
ne_443:
    addi x13,x0,10
    sw x13,-948(x0)
# R: 추천 배치 25칸 + 이동 수(0/1, - 없음, Z 불가). 옮길 화물은 소문자
    addi x13,x0,82
    sw x13,-948(x0)
    addi x12,x0,0
    addi x11,x0,46
    addi x14,x0,100
mc_444:
    sw x11,1052(x12)
    addi x12,x12,4
    beq x12,x14,ne_445
    jal x0,mc_444
ne_445:
    lw x1,992(x0)
    beq x1,x0,rr_446
    lw x2,988(x0)
    lw x3,216(x2)
    lw x10,0(x1)
    addi x11,x0,1
    addi x12,x0,0
pt_448:
    and x14,x10,x11
    beq x14,x0,pts_449
    sw x3,1052(x12)
pts_449:
    add x11,x11,x11
    addi x12,x12,4
    addi x14,x0,100
    beq x12,x14,ne_450
    jal x0,pt_448
ne_450:
    lw x2,996(x0)
    sub x4,x2,x0
    and x4,x4,x31
    beq x4,x0,ne_451
    jal x0,rr_446
ne_451:
    lw x1,1000(x0)
    lw x3,236(x2)
    lw x10,0(x1)
    addi x11,x0,1
    addi x12,x0,0
pt_452:
    and x14,x10,x11
    beq x14,x0,pts_453
    sw x3,1052(x12)
pts_453:
    add x11,x11,x11
    addi x12,x12,4
    addi x14,x0,100
    beq x12,x14,ne_454
    jal x0,pt_452
ne_454:
rr_446:
    lw x1,1052(x0)
    addi x12,x0,0
    addi x14,x0,100
rp_455:
    lw x11,1052(x12)
    sw x11,-948(x0)
    addi x12,x12,4
    beq x12,x14,ne_456
    jal x0,rp_455
ne_456:
    lw x1,1004(x0)
    addi x2,x0,45
    sub x3,x1,x0
    and x3,x3,x31
    beq x3,x0,ne_459
    jal x0,rmv_457
ne_459:
    addi x2,x0,90
    addi x3,x0,2
    beq x1,x3,rmv_457
    addi x2,x1,48
rmv_457:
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
    beq x3,x0,ne_461
    jal x0,st_460
ne_461:
    lw x2,216(x1)
st_460:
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
op_462:
    beq x3,x2,opd_463
    lw x4,788(x3)
    add x4,x4,x4
    add x4,x4,x4
    lw x4,216(x4)
    sw x4,-948(x0)
    addi x3,x3,4
    jal x0,op_462
opd_463:
    addi x13,x0,10
    sw x13,-948(x0)
# V: 탐색 후보 수, 걸린 사이클, 막히는 화물 수(공간만), 막히는 화물 수(최적)
    addi x13,x0,86
    sw x13,-948(x0)
    lw x1,1008(x0)
    addi x17,x0,12
    addi x18,x0,0
pd_464:
    lw x16,0(x17)
    beq x16,x0,pdd_466
    addi x15,x0,0
pds_468:
    sub x14,x1,x16
    and x14,x14,x31
    beq x14,x0,ne_469
    jal x0,pdo_465
ne_469:
    sub x1,x1,x16
    addi x15,x15,1
    jal x0,pds_468
pdo_465:
    beq x15,x0,pd1_470
    addi x18,x0,1
pd1_470:
    addi x14,x0,1
    beq x16,x14,pd2_471
    beq x18,x0,pdn_467
pd2_471:
    addi x15,x15,48
    sw x15,-948(x0)
pdn_467:
    addi x17,x17,4
    jal x0,pd_464
pdd_466:
    addi x13,x0,32
    sw x13,-948(x0)
    lw x1,1032(x0)
    lw x2,1028(x0)
    sub x1,x1,x2
    addi x17,x0,12
    addi x18,x0,0
pd_472:
    lw x16,0(x17)
    beq x16,x0,pdd_474
    addi x15,x0,0
pds_476:
    sub x14,x1,x16
    and x14,x14,x31
    beq x14,x0,ne_477
    jal x0,pdo_473
ne_477:
    sub x1,x1,x16
    addi x15,x15,1
    jal x0,pds_476
pdo_473:
    beq x15,x0,pd1_478
    addi x18,x0,1
pd1_478:
    addi x14,x0,1
    beq x16,x14,pd2_479
    beq x18,x0,pdn_475
pd2_479:
    addi x15,x15,48
    sw x15,-948(x0)
pdn_475:
    addi x17,x17,4
    jal x0,pd_472
pdd_474:
    addi x13,x0,32
    sw x13,-948(x0)
    lw x1,1016(x0)
    sub x2,x1,x0
    and x2,x2,x31
    beq x2,x0,ne_482
    jal x0,vb_480
ne_482:
    addi x17,x0,12
    addi x18,x0,0
pd_483:
    lw x16,0(x17)
    beq x16,x0,pdd_485
    addi x15,x0,0
pds_487:
    sub x14,x1,x16
    and x14,x14,x31
    beq x14,x0,ne_488
    jal x0,pdo_484
ne_488:
    sub x1,x1,x16
    addi x15,x15,1
    jal x0,pds_487
pdo_484:
    beq x15,x0,pd1_489
    addi x18,x0,1
pd1_489:
    addi x14,x0,1
    beq x16,x14,pd2_490
    beq x18,x0,pdn_486
pd2_490:
    addi x15,x15,48
    sw x15,-948(x0)
pdn_486:
    addi x17,x17,4
    jal x0,pd_483
pdd_485:
    jal x0,vb2_481
vb_480:
    addi x13,x0,45
    sw x13,-948(x0)
vb2_481:
    addi x13,x0,32
    sw x13,-948(x0)
    lw x1,1020(x0)
    sub x2,x1,x0
    and x2,x2,x31
    beq x2,x0,ne_493
    jal x0,vb_491
ne_493:
    addi x17,x0,12
    addi x18,x0,0
pd_494:
    lw x16,0(x17)
    beq x16,x0,pdd_496
    addi x15,x0,0
pds_498:
    sub x14,x1,x16
    and x14,x14,x31
    beq x14,x0,ne_499
    jal x0,pdo_495
ne_499:
    sub x1,x1,x16
    addi x15,x15,1
    jal x0,pds_498
pdo_495:
    beq x15,x0,pd1_500
    addi x18,x0,1
pd1_500:
    addi x14,x0,1
    beq x16,x14,pd2_501
    beq x18,x0,pdn_497
pd2_501:
    addi x15,x15,48
    sw x15,-948(x0)
pdn_497:
    addi x17,x17,4
    jal x0,pd_494
pdd_496:
    jal x0,vb2_492
vb_491:
    addi x13,x0,45
    sw x13,-948(x0)
vb2_492:
    addi x13,x0,10
    sw x13,-948(x0)
# T: 태그 원좌표 id,x,y; (보정용)
    addi x13,x0,84
    sw x13,-948(x0)
    lw x2,-2044(x0)
    addi x3,x0,-1792
tp_502:
    beq x2,x0,tpd_503
    lw x4,0(x3)
    addi x17,x0,12
    addi x18,x0,0
pd_504:
    lw x16,0(x17)
    beq x16,x0,pdd_506
    addi x15,x0,0
pds_508:
    sub x14,x4,x16
    and x14,x14,x31
    beq x14,x0,ne_509
    jal x0,pdo_505
ne_509:
    sub x4,x4,x16
    addi x15,x15,1
    jal x0,pds_508
pdo_505:
    beq x15,x0,pd1_510
    addi x18,x0,1
pd1_510:
    addi x14,x0,1
    beq x16,x14,pd2_511
    beq x18,x0,pdn_507
pd2_511:
    addi x15,x15,48
    sw x15,-948(x0)
pdn_507:
    addi x17,x17,4
    jal x0,pd_504
pdd_506:
    addi x13,x0,44
    sw x13,-948(x0)
    lw x4,4(x3)
    addi x17,x0,12
    addi x18,x0,0
pd_512:
    lw x16,0(x17)
    beq x16,x0,pdd_514
    addi x15,x0,0
pds_516:
    sub x14,x4,x16
    and x14,x14,x31
    beq x14,x0,ne_517
    jal x0,pdo_513
ne_517:
    sub x4,x4,x16
    addi x15,x15,1
    jal x0,pds_516
pdo_513:
    beq x15,x0,pd1_518
    addi x18,x0,1
pd1_518:
    addi x14,x0,1
    beq x16,x14,pd2_519
    beq x18,x0,pdn_515
pd2_519:
    addi x15,x15,48
    sw x15,-948(x0)
pdn_515:
    addi x17,x17,4
    jal x0,pd_512
pdd_514:
    addi x13,x0,44
    sw x13,-948(x0)
    lw x4,8(x3)
    addi x17,x0,12
    addi x18,x0,0
pd_520:
    lw x16,0(x17)
    beq x16,x0,pdd_522
    addi x15,x0,0
pds_524:
    sub x14,x4,x16
    and x14,x14,x31
    beq x14,x0,ne_525
    jal x0,pdo_521
ne_525:
    sub x4,x4,x16
    addi x15,x15,1
    jal x0,pds_524
pdo_521:
    beq x15,x0,pd1_526
    addi x18,x0,1
pd1_526:
    addi x14,x0,1
    beq x16,x14,pd2_527
    beq x18,x0,pdn_523
pd2_527:
    addi x15,x15,48
    sw x15,-948(x0)
pdn_523:
    addi x17,x17,4
    jal x0,pd_520
pdd_522:
    addi x13,x0,59
    sw x13,-948(x0)
    addi x3,x3,16
    addi x2,x2,-1
    jal x0,tp_502
tpd_503:
    addi x13,x0,10
    sw x13,-948(x0)
# E: 이번 프레임 이벤트 (코드 + 화물 글자)
    addi x2,x0,0
    lw x3,1152(x0)
ep_528:
    beq x2,x3,epd_529
    addi x13,x0,69
    sw x13,-948(x0)
    lw x4,1156(x2)
    sw x4,-948(x0)
    lw x4,1160(x2)
    beq x4,x0,epn_530
    sw x4,-948(x0)
epn_530:
    addi x13,x0,10
    sw x13,-948(x0)
    addi x2,x2,8
    jal x0,ep_528
epd_529:
    jal x0,wait
