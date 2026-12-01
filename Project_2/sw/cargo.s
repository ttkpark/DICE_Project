# cargo.s - CARGO FIT 엔진 (cargo_gen.py 가 만든 파일, 직접 고치지 말 것)
# P1 CORE 8개 명령만: add sub and addi lw sw beq jal
start:
    lw x31,4(x0)
    addi x1,x0,608
    addi x2,x0,1244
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
    sw x0,1176(x0)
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
    lw x11,1176(x0)
    addi x12,x0,64
    beq x11,x12,ev_91
    addi x12,x0,68
    sw x12,1180(x11)
    lw x12,216(x4)
    sw x12,1184(x11)
    addi x11,x11,8
    sw x11,1176(x0)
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
    lw x11,1176(x0)
    addi x12,x0,64
    beq x11,x12,ev_99
    addi x12,x0,77
    sw x12,1180(x11)
    lw x12,216(x4)
    sw x12,1184(x11)
    addi x11,x11,8
    sw x11,1176(x0)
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
    lw x11,1176(x0)
    addi x12,x0,64
    beq x11,x12,ev_103
    addi x12,x0,71
    sw x12,1180(x11)
    addi x12,x0,0
    sw x12,1184(x11)
    addi x11,x11,8
    sw x11,1176(x0)
ev_103:
    jal x0,k2d_88
bad_101:
    lw x11,1176(x0)
    addi x12,x0,64
    beq x11,x12,ev_104
    addi x12,x0,66
    sw x12,1180(x11)
    addi x12,x0,0
    sw x12,1184(x11)
    addi x11,x11,8
    sw x11,1176(x0)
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
    lw x11,1176(x0)
    addi x12,x0,64
    beq x11,x12,ev_111
    addi x12,x0,81
    sw x12,1180(x11)
    lw x12,216(x4)
    sw x12,1184(x11)
    addi x11,x11,8
    sw x11,1176(x0)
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
    lw x11,1176(x0)
    addi x12,x0,64
    beq x11,x12,ev_119
    addi x12,x0,67
    sw x12,1180(x11)
    lw x12,216(x4)
    sw x12,1184(x11)
    addi x11,x11,8
    sw x11,1176(x0)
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
    lw x11,1176(x0)
    addi x12,x0,64
    beq x11,x12,ev_142
    addi x12,x0,76
    sw x12,1180(x11)
    lw x12,216(x4)
    sw x12,1184(x11)
    addi x11,x11,8
    sw x11,1176(x0)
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
    lw x11,1176(x0)
    addi x12,x0,64
    beq x11,x12,ev_144
    addi x12,x0,70
    sw x12,1180(x11)
    addi x12,x0,0
    sw x12,1184(x11)
    addi x11,x11,8
    sw x11,1176(x0)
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
    beq x1,x0,stmi_156
    sw x0,1052(x0)
    jal x0,st_145
stmi_156:
    lw x2,1052(x0)
    addi x4,x0,25
    sub x5,x2,x4
    and x5,x5,x31
    beq x5,x0,stu_157
    addi x2,x2,1
    sw x2,1052(x0)
    jal x0,st_145
stu_157:
    addi x3,x0,85
    jal x0,st_145
stnb_147:
    addi x3,x0,78
st_145:
    sw x3,748(x0)
    lw x1,712(x0)
    beq x1,x0,std_163
    lw x2,1024(x0)
    addi x2,x2,1
    sw x2,1024(x0)
    addi x3,x0,68
    jal x0,st_158
std_163:
    lw x1,672(x0)
    addi x2,x0,1
    beq x1,x2,ne_164
    jal x0,stnp_159
ne_164:
    beq x8,x0,ne_166
    jal x0,stm_165
ne_166:
    lw x1,732(x0)
    beq x1,x0,stw_162
    jal x0,stk_161
stm_165:
    addi x2,x0,4
    beq x9,x2,ne_168
    jal x0,stt_167
ne_168:
    addi x3,x0,72
    jal x0,st_158
stt_167:
    jal x0,stw_162
stk_161:
    addi x3,x0,75
    lw x1,988(x0)
    sub x2,x1,x0
    and x2,x2,x31
    beq x2,x0,st_158
    addi x1,x0,4
    sw x1,988(x0)
    jal x0,st_158
stw_162:
    addi x3,x0,87
    jal x0,st_158
stnp_159:
    lw x1,692(x0)
    beq x1,x0,stnb_160
    lw x1,672(x0)
    addi x3,x0,79
    beq x1,x0,stmi_169
    sw x0,1056(x0)
    jal x0,st_158
stmi_169:
    lw x2,1056(x0)
    addi x4,x0,25
    sub x5,x2,x4
    and x5,x5,x31
    beq x5,x0,stu_170
    addi x2,x2,1
    sw x2,1056(x0)
    jal x0,st_158
stu_170:
    addi x3,x0,85
    jal x0,st_158
stnb_160:
    addi x3,x0,78
st_158:
    sw x3,752(x0)
    lw x1,716(x0)
    beq x1,x0,std_176
    lw x2,1024(x0)
    addi x2,x2,1
    sw x2,1024(x0)
    addi x3,x0,68
    jal x0,st_171
std_176:
    lw x1,676(x0)
    addi x2,x0,1
    beq x1,x2,ne_177
    jal x0,stnp_172
ne_177:
    beq x8,x0,ne_179
    jal x0,stm_178
ne_179:
    lw x1,736(x0)
    beq x1,x0,stw_175
    jal x0,stk_174
stm_178:
    addi x2,x0,8
    beq x9,x2,ne_181
    jal x0,stt_180
ne_181:
    addi x3,x0,72
    jal x0,st_171
stt_180:
    jal x0,stw_175
stk_174:
    addi x3,x0,75
    lw x1,988(x0)
    sub x2,x1,x0
    and x2,x2,x31
    beq x2,x0,st_171
    addi x1,x0,8
    sw x1,988(x0)
    jal x0,st_171
stw_175:
    addi x3,x0,87
    jal x0,st_171
stnp_172:
    lw x1,696(x0)
    beq x1,x0,stnb_173
    lw x1,676(x0)
    addi x3,x0,79
    beq x1,x0,stmi_182
    sw x0,1060(x0)
    jal x0,st_171
stmi_182:
    lw x2,1060(x0)
    addi x4,x0,25
    sub x5,x2,x4
    and x5,x5,x31
    beq x5,x0,stu_183
    addi x2,x2,1
    sw x2,1060(x0)
    jal x0,st_171
stu_183:
    addi x3,x0,85
    jal x0,st_171
stnb_173:
    addi x3,x0,78
st_171:
    sw x3,756(x0)
    lw x1,720(x0)
    beq x1,x0,std_189
    lw x2,1024(x0)
    addi x2,x2,1
    sw x2,1024(x0)
    addi x3,x0,68
    jal x0,st_184
std_189:
    lw x1,680(x0)
    addi x2,x0,1
    beq x1,x2,ne_190
    jal x0,stnp_185
ne_190:
    beq x8,x0,ne_192
    jal x0,stm_191
ne_192:
    lw x1,740(x0)
    beq x1,x0,stw_188
    jal x0,stk_187
stm_191:
    addi x2,x0,12
    beq x9,x2,ne_194
    jal x0,stt_193
ne_194:
    addi x3,x0,72
    jal x0,st_184
stt_193:
    jal x0,stw_188
stk_187:
    addi x3,x0,75
    lw x1,988(x0)
    sub x2,x1,x0
    and x2,x2,x31
    beq x2,x0,st_184
    addi x1,x0,12
    sw x1,988(x0)
    jal x0,st_184
stw_188:
    addi x3,x0,87
    jal x0,st_184
stnp_185:
    lw x1,700(x0)
    beq x1,x0,stnb_186
    lw x1,680(x0)
    addi x3,x0,79
    beq x1,x0,stmi_195
    sw x0,1064(x0)
    jal x0,st_184
stmi_195:
    lw x2,1064(x0)
    addi x4,x0,25
    sub x5,x2,x4
    and x5,x5,x31
    beq x5,x0,stu_196
    addi x2,x2,1
    sw x2,1064(x0)
    jal x0,st_184
stu_196:
    addi x3,x0,85
    jal x0,st_184
stnb_186:
    addi x3,x0,78
st_184:
    sw x3,760(x0)
    lw x1,724(x0)
    beq x1,x0,std_202
    lw x2,1024(x0)
    addi x2,x2,1
    sw x2,1024(x0)
    addi x3,x0,68
    jal x0,st_197
std_202:
    lw x1,684(x0)
    addi x2,x0,1
    beq x1,x2,ne_203
    jal x0,stnp_198
ne_203:
    beq x8,x0,ne_205
    jal x0,stm_204
ne_205:
    lw x1,744(x0)
    beq x1,x0,stw_201
    jal x0,stk_200
stm_204:
    addi x2,x0,16
    beq x9,x2,ne_207
    jal x0,stt_206
ne_207:
    addi x3,x0,72
    jal x0,st_197
stt_206:
    addi x2,x0,2
    beq x8,x2,ne_208
    jal x0,stw_201
ne_208:
    lw x1,704(x0)
    beq x1,x0,ne_209
    jal x0,stw_201
ne_209:
    jal x0,stk_200
    jal x0,stw_201
stk_200:
    addi x3,x0,75
    lw x1,988(x0)
    sub x2,x1,x0
    and x2,x2,x31
    beq x2,x0,st_197
    addi x1,x0,16
    sw x1,988(x0)
    jal x0,st_197
stw_201:
    addi x3,x0,87
    jal x0,st_197
stnp_198:
    lw x1,704(x0)
    beq x1,x0,stnb_199
    lw x1,684(x0)
    addi x3,x0,79
    beq x1,x0,stmi_210
    sw x0,1068(x0)
    jal x0,st_197
stmi_210:
    lw x2,1068(x0)
    addi x4,x0,25
    sub x5,x2,x4
    and x5,x5,x31
    beq x5,x0,stu_211
    addi x2,x2,1
    sw x2,1068(x0)
    jal x0,st_197
stu_211:
    addi x3,x0,85
    jal x0,st_197
stnb_199:
    addi x3,x0,45
    addi x2,x0,2
    beq x8,x2,ne_212
    jal x0,st_197
ne_212:
    addi x3,x0,81
st_197:
    sw x3,764(x0)
# 추천 유지: 확인대에서 집어 든 화물(T)은 칸에 놓을 때까지 계속 추천 대상
    lw x1,988(x0)
    sub x2,x1,x0
    and x2,x2,x31
    beq x2,x0,ne_216
    jal x0,hno_214
ne_216:
    addi x2,x1,1
    sw x2,1072(x0)
    jal x0,hd_213
hno_214:
    lw x2,1072(x0)
    beq x2,x0,hd_213
    addi x2,x2,-1
    lw x3,748(x2)
    addi x4,x0,78
    beq x3,x4,hk_215
    addi x4,x0,81
    beq x3,x4,hk_215
    sw x0,1072(x0)
    jal x0,hd_213
hk_215:
    sw x2,988(x0)
    addi x4,x0,84
    sw x4,748(x2)
hd_213:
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
    beq x2,x0,ne_217
    jal x0,search_done
ne_217:
    sw x0,1016(x0)
    addi x2,x0,2
    sw x2,1004(x0)
    addi x16,x0,0
    lw x21,688(x0)
    beq x21,x0,occ_218
    lw x22,708(x0)
    beq x22,x0,ne_219
    jal x0,occ_218
ne_219:
    lw x22,0(x21)
    and x23,x16,x22
    add x16,x16,x22
    sub x16,x16,x23
occ_218:
    lw x21,692(x0)
    beq x21,x0,occ_220
    lw x22,712(x0)
    beq x22,x0,ne_221
    jal x0,occ_220
ne_221:
    lw x22,0(x21)
    and x23,x16,x22
    add x16,x16,x22
    sub x16,x16,x23
occ_220:
    lw x21,696(x0)
    beq x21,x0,occ_222
    lw x22,716(x0)
    beq x22,x0,ne_223
    jal x0,occ_222
ne_223:
    lw x22,0(x21)
    and x23,x16,x22
    add x16,x16,x22
    sub x16,x16,x23
occ_222:
    lw x21,700(x0)
    beq x21,x0,occ_224
    lw x22,720(x0)
    beq x22,x0,ne_225
    jal x0,occ_224
ne_225:
    lw x22,0(x21)
    and x23,x16,x22
    add x16,x16,x22
    sub x16,x16,x23
occ_224:
    lw x21,704(x0)
    beq x21,x0,occ_226
    lw x22,724(x0)
    beq x22,x0,ne_227
    jal x0,occ_226
ne_227:
    lw x22,0(x21)
    and x23,x16,x22
    add x16,x16,x22
    sub x16,x16,x23
occ_226:
# 공간만 보는 배치(비교용): 선호 순서 첫 빈자리
    lw x6,568(x1)
    lw x7,588(x1)
sp_228:
    beq x7,x0,spd_230
    lw x8,0(x6)
    and x8,x8,x16
    beq x8,x0,ne_231
    jal x0,spn_229
ne_231:
    sw x6,1016(x0)
    jal x0,spd_230
spn_229:
    addi x6,x6,16
    addi x7,x7,-1
    jal x0,sp_228
spd_230:
# 0개 이동: 빈자리 + 순차 하차 가능한 첫 배치 (선호 순서)
    lw x6,568(x1)
    lw x7,588(x1)
p0_232:
    beq x7,x0,p0d_234
    lw x8,1008(x0)
    addi x8,x8,1
    sw x8,1008(x0)
    lw x8,0(x6)
    and x8,x8,x16
    beq x8,x0,ne_235
    jal x0,p0n_233
ne_235:
    sw x6,688(x1)
    addi x20,x0,0
    lw x21,688(x0)
    beq x21,x0,occ_236
    lw x22,708(x0)
    beq x22,x0,ne_237
    jal x0,occ_236
ne_237:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_236:
    lw x21,692(x0)
    beq x21,x0,occ_238
    lw x22,712(x0)
    beq x22,x0,ne_239
    jal x0,occ_238
ne_239:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_238:
    lw x21,696(x0)
    beq x21,x0,occ_240
    lw x22,716(x0)
    beq x22,x0,ne_241
    jal x0,occ_240
ne_241:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_240:
    lw x21,700(x0)
    beq x21,x0,occ_242
    lw x22,720(x0)
    beq x22,x0,ne_243
    jal x0,occ_242
ne_243:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_242:
    lw x21,704(x0)
    beq x21,x0,occ_244
    lw x22,724(x0)
    beq x22,x0,ne_245
    jal x0,occ_244
ne_245:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_244:
    addi x27,x0,1
    lw x24,808(x0)
    addi x25,x0,788
ck_246:
    beq x24,x0,ckd_249
    lw x21,0(x25)
    add x21,x21,x21
    add x21,x21,x21
    lw x22,708(x21)
    beq x22,x0,ne_250
    jal x0,ckn_247
ne_250:
    lw x26,688(x21)
    beq x26,x0,ckn_247
    lw x22,0(x26)
    and x23,x20,x22
    sub x20,x20,x23
    lw x22,4(x26)
    and x22,x22,x20
    beq x22,x0,ne_251
    jal x0,ckf_248
ne_251:
ckn_247:
    addi x25,x25,4
    addi x24,x24,-1
    jal x0,ck_246
ckf_248:
    addi x27,x0,0
ckd_249:
    sw x0,688(x1)
    beq x27,x0,p0n_233
    sw x6,992(x0)
    sw x0,1004(x0)
    jal x0,blockers
p0n_233:
    addi x6,x6,16
    addi x7,x7,-1
    jal x0,p0_232
p0d_234:
# 1개 이동: 실린 화물 Q 하나를 옮겨서 되는 조합 중 Q 이동 거리 최소
    addi x12,x0,1000
    sw x12,1012(x0)
    addi x2,x0,0
ql_252:
    addi x12,x0,20
    beq x2,x12,blockers_or_fail
    beq x2,x1,qn_253
    lw x3,688(x2)
    beq x3,x0,qn_253
    lw x12,708(x2)
    beq x12,x0,ne_254
    jal x0,qn_253
ne_254:
    lw x12,0(x3)
    and x13,x16,x12
    sub x9,x16,x13
    sw x9,1044(x0)
    lw x4,568(x2)
    lw x5,588(x2)
qq_255:
    beq x5,x0,qqd_257
    beq x4,x3,qqn_256
    lw x12,0(x4)
    lw x9,1044(x0)
    and x13,x12,x9
    beq x13,x0,ne_258
    jal x0,qqn_256
ne_258:
    and x13,x9,x12
    add x10,x9,x12
    sub x10,x10,x13
    sw x10,1048(x0)
    lw x11,8(x4)
    lw x12,8(x3)
    sub x11,x11,x12
    and x13,x11,x31
    beq x13,x0,abs_259
    sub x11,x0,x11
abs_259:
    lw x12,12(x4)
    lw x13,12(x3)
    sub x12,x12,x13
    and x13,x12,x31
    beq x13,x0,abs_260
    sub x12,x0,x12
abs_260:
    add x11,x11,x12
    lw x12,1012(x0)
    sub x13,x11,x12
    and x13,x13,x31
    beq x13,x0,qqn_256
    sw x4,688(x2)
    lw x6,568(x1)
    lw x7,588(x1)
nl_261:
    beq x7,x0,nd_263
    lw x8,1008(x0)
    addi x8,x8,1
    sw x8,1008(x0)
    lw x8,0(x6)
    lw x10,1048(x0)
    and x8,x8,x10
    beq x8,x0,ne_264
    jal x0,nn_262
ne_264:
    sw x6,688(x1)
    addi x20,x0,0
    lw x21,688(x0)
    beq x21,x0,occ_265
    lw x22,708(x0)
    beq x22,x0,ne_266
    jal x0,occ_265
ne_266:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_265:
    lw x21,692(x0)
    beq x21,x0,occ_267
    lw x22,712(x0)
    beq x22,x0,ne_268
    jal x0,occ_267
ne_268:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_267:
    lw x21,696(x0)
    beq x21,x0,occ_269
    lw x22,716(x0)
    beq x22,x0,ne_270
    jal x0,occ_269
ne_270:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_269:
    lw x21,700(x0)
    beq x21,x0,occ_271
    lw x22,720(x0)
    beq x22,x0,ne_272
    jal x0,occ_271
ne_272:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_271:
    lw x21,704(x0)
    beq x21,x0,occ_273
    lw x22,724(x0)
    beq x22,x0,ne_274
    jal x0,occ_273
ne_274:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_273:
    addi x27,x0,1
    lw x24,808(x0)
    addi x25,x0,788
ck_275:
    beq x24,x0,ckd_278
    lw x21,0(x25)
    add x21,x21,x21
    add x21,x21,x21
    lw x22,708(x21)
    beq x22,x0,ne_279
    jal x0,ckn_276
ne_279:
    lw x26,688(x21)
    beq x26,x0,ckn_276
    lw x22,0(x26)
    and x23,x20,x22
    sub x20,x20,x23
    lw x22,4(x26)
    and x22,x22,x20
    beq x22,x0,ne_280
    jal x0,ckf_277
ne_280:
ckn_276:
    addi x25,x25,4
    addi x24,x24,-1
    jal x0,ck_275
ckf_277:
    addi x27,x0,0
ckd_278:
    sw x0,688(x1)
    beq x27,x0,nn_262
    sw x11,1012(x0)
    sw x6,992(x0)
    sw x2,996(x0)
    sw x4,1000(x0)
    addi x8,x0,1
    sw x8,1004(x0)
    jal x0,nd_263
nn_262:
    addi x6,x6,16
    addi x7,x7,-1
    jal x0,nl_261
nd_263:
    sw x3,688(x2)
qqn_256:
    addi x4,x4,16
    addi x5,x5,-1
    jal x0,qq_255
qqd_257:
qn_253:
    addi x2,x2,4
    jal x0,ql_252
blockers_or_fail:
    lw x8,1004(x0)
    addi x9,x0,2
    beq x8,x9,search_fail
blockers:
# 비교: 공간만 본 배치 vs 최적 배치에서 순차 하차 때 막히는 화물 수
    lw x1,988(x0)
    addi x27,x0,-1
    lw x6,1016(x0)
    beq x6,x0,bk_281
    sw x6,688(x1)
    addi x20,x0,0
    lw x21,688(x0)
    beq x21,x0,occ_282
    lw x22,708(x0)
    beq x22,x0,ne_283
    jal x0,occ_282
ne_283:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_282:
    lw x21,692(x0)
    beq x21,x0,occ_284
    lw x22,712(x0)
    beq x22,x0,ne_285
    jal x0,occ_284
ne_285:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_284:
    lw x21,696(x0)
    beq x21,x0,occ_286
    lw x22,716(x0)
    beq x22,x0,ne_287
    jal x0,occ_286
ne_287:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_286:
    lw x21,700(x0)
    beq x21,x0,occ_288
    lw x22,720(x0)
    beq x22,x0,ne_289
    jal x0,occ_288
ne_289:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_288:
    lw x21,704(x0)
    beq x21,x0,occ_290
    lw x22,724(x0)
    beq x22,x0,ne_291
    jal x0,occ_290
ne_291:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_290:
    addi x27,x0,0
    lw x24,808(x0)
    addi x25,x0,788
ck_292:
    beq x24,x0,ckd_295
    lw x21,0(x25)
    add x21,x21,x21
    add x21,x21,x21
    lw x22,708(x21)
    beq x22,x0,ne_296
    jal x0,ckn_293
ne_296:
    lw x26,688(x21)
    beq x26,x0,ckn_293
    lw x22,0(x26)
    and x23,x20,x22
    sub x20,x20,x23
    lw x22,4(x26)
    and x22,x22,x20
    beq x22,x0,ckn_293
    addi x27,x27,1
ckn_293:
    addi x25,x25,4
    addi x24,x24,-1
    jal x0,ck_292
ckf_294:
    addi x27,x0,0
ckd_295:
    sw x0,688(x1)
bk_281:
    sw x27,1016(x0)
    addi x27,x0,-1
    lw x6,992(x0)
    beq x6,x0,bk_297
    lw x7,996(x0)
    sub x8,x7,x0
    and x8,x8,x31
    beq x8,x0,ne_299
    jal x0,bkq_298
ne_299:
    lw x8,1000(x0)
    lw x5,688(x7)
    sw x8,688(x7)
bkq_298:
    sw x6,688(x1)
    addi x20,x0,0
    lw x21,688(x0)
    beq x21,x0,occ_300
    lw x22,708(x0)
    beq x22,x0,ne_301
    jal x0,occ_300
ne_301:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_300:
    lw x21,692(x0)
    beq x21,x0,occ_302
    lw x22,712(x0)
    beq x22,x0,ne_303
    jal x0,occ_302
ne_303:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_302:
    lw x21,696(x0)
    beq x21,x0,occ_304
    lw x22,716(x0)
    beq x22,x0,ne_305
    jal x0,occ_304
ne_305:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_304:
    lw x21,700(x0)
    beq x21,x0,occ_306
    lw x22,720(x0)
    beq x22,x0,ne_307
    jal x0,occ_306
ne_307:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_306:
    lw x21,704(x0)
    beq x21,x0,occ_308
    lw x22,724(x0)
    beq x22,x0,ne_309
    jal x0,occ_308
ne_309:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_308:
    addi x27,x0,0
    lw x24,808(x0)
    addi x25,x0,788
ck_310:
    beq x24,x0,ckd_313
    lw x21,0(x25)
    add x21,x21,x21
    add x21,x21,x21
    lw x22,708(x21)
    beq x22,x0,ne_314
    jal x0,ckn_311
ne_314:
    lw x26,688(x21)
    beq x26,x0,ckn_311
    lw x22,0(x26)
    and x23,x20,x22
    sub x20,x20,x23
    lw x22,4(x26)
    and x22,x22,x20
    beq x22,x0,ckn_311
    addi x27,x27,1
ckn_311:
    addi x25,x25,4
    addi x24,x24,-1
    jal x0,ck_310
ckf_312:
    addi x27,x0,0
ckd_313:
    sw x0,688(x1)
    lw x7,996(x0)
    sub x8,x7,x0
    and x8,x8,x31
    beq x8,x0,ne_316
    jal x0,bkr_315
ne_316:
    sw x5,688(x7)
bkr_315:
bk_297:
    sw x27,1020(x0)
    jal x0,search_done
search_fail:
    lw x1,988(x0)
    addi x27,x0,-1
    lw x6,1016(x0)
    beq x6,x0,bk_317
    sw x6,688(x1)
    addi x20,x0,0
    lw x21,688(x0)
    beq x21,x0,occ_318
    lw x22,708(x0)
    beq x22,x0,ne_319
    jal x0,occ_318
ne_319:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_318:
    lw x21,692(x0)
    beq x21,x0,occ_320
    lw x22,712(x0)
    beq x22,x0,ne_321
    jal x0,occ_320
ne_321:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_320:
    lw x21,696(x0)
    beq x21,x0,occ_322
    lw x22,716(x0)
    beq x22,x0,ne_323
    jal x0,occ_322
ne_323:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_322:
    lw x21,700(x0)
    beq x21,x0,occ_324
    lw x22,720(x0)
    beq x22,x0,ne_325
    jal x0,occ_324
ne_325:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_324:
    lw x21,704(x0)
    beq x21,x0,occ_326
    lw x22,724(x0)
    beq x22,x0,ne_327
    jal x0,occ_326
ne_327:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_326:
    addi x27,x0,0
    lw x24,808(x0)
    addi x25,x0,788
ck_328:
    beq x24,x0,ckd_331
    lw x21,0(x25)
    add x21,x21,x21
    add x21,x21,x21
    lw x22,708(x21)
    beq x22,x0,ne_332
    jal x0,ckn_329
ne_332:
    lw x26,688(x21)
    beq x26,x0,ckn_329
    lw x22,0(x26)
    and x23,x20,x22
    sub x20,x20,x23
    lw x22,4(x26)
    and x22,x22,x20
    beq x22,x0,ckn_329
    addi x27,x27,1
ckn_329:
    addi x25,x25,4
    addi x24,x24,-1
    jal x0,ck_328
ckf_330:
    addi x27,x0,0
ckd_331:
    sw x0,688(x1)
bk_317:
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
    beq x1,x3,ne_337
    jal x0,tw_333
ne_337:
    addi x9,x0,1
    beq x1,x2,tn_336
    addi x4,x0,0
    lw x11,1176(x0)
    addi x12,x0,64
    beq x11,x12,ev_338
    addi x12,x0,87
    sw x12,1180(x11)
    lw x12,216(x4)
    sw x12,1184(x11)
    addi x11,x11,8
    sw x11,1176(x0)
ev_338:
    jal x0,tn_336
tw_333:
    addi x3,x0,90
    beq x1,x3,ne_339
    jal x0,tz_334
ne_339:
    addi x9,x0,1
    beq x1,x2,tn_336
    addi x4,x0,0
    lw x11,1176(x0)
    addi x12,x0,64
    beq x11,x12,ev_340
    addi x12,x0,90
    sw x12,1180(x11)
    lw x12,216(x4)
    sw x12,1184(x11)
    addi x11,x11,8
    sw x11,1176(x0)
ev_340:
    jal x0,tn_336
tz_334:
    addi x3,x0,75
    beq x1,x3,ne_342
    jal x0,wt_341
ne_342:
    addi x10,x0,1
wt_341:
    addi x3,x0,72
    beq x1,x3,ne_344
    jal x0,wt_343
ne_344:
    addi x10,x0,1
wt_343:
    addi x3,x0,81
    beq x1,x3,ne_346
    jal x0,wt_345
ne_346:
    addi x10,x0,1
wt_345:
    addi x3,x0,84
    beq x1,x3,ne_348
    jal x0,wt_347
ne_348:
    addi x10,x0,1
wt_347:
tn_336:
    lw x1,752(x0)
    lw x2,772(x0)
    sw x1,772(x0)
    addi x3,x0,87
    beq x1,x3,ne_353
    jal x0,tw_349
ne_353:
    addi x9,x0,1
    beq x1,x2,tn_352
    addi x4,x0,4
    lw x11,1176(x0)
    addi x12,x0,64
    beq x11,x12,ev_354
    addi x12,x0,87
    sw x12,1180(x11)
    lw x12,216(x4)
    sw x12,1184(x11)
    addi x11,x11,8
    sw x11,1176(x0)
ev_354:
    jal x0,tn_352
tw_349:
    addi x3,x0,90
    beq x1,x3,ne_355
    jal x0,tz_350
ne_355:
    addi x9,x0,1
    beq x1,x2,tn_352
    addi x4,x0,4
    lw x11,1176(x0)
    addi x12,x0,64
    beq x11,x12,ev_356
    addi x12,x0,90
    sw x12,1180(x11)
    lw x12,216(x4)
    sw x12,1184(x11)
    addi x11,x11,8
    sw x11,1176(x0)
ev_356:
    jal x0,tn_352
tz_350:
    addi x3,x0,75
    beq x1,x3,ne_358
    jal x0,wt_357
ne_358:
    addi x10,x0,1
wt_357:
    addi x3,x0,72
    beq x1,x3,ne_360
    jal x0,wt_359
ne_360:
    addi x10,x0,1
wt_359:
    addi x3,x0,81
    beq x1,x3,ne_362
    jal x0,wt_361
ne_362:
    addi x10,x0,1
wt_361:
    addi x3,x0,84
    beq x1,x3,ne_364
    jal x0,wt_363
ne_364:
    addi x10,x0,1
wt_363:
tn_352:
    lw x1,756(x0)
    lw x2,776(x0)
    sw x1,776(x0)
    addi x3,x0,87
    beq x1,x3,ne_369
    jal x0,tw_365
ne_369:
    addi x9,x0,1
    beq x1,x2,tn_368
    addi x4,x0,8
    lw x11,1176(x0)
    addi x12,x0,64
    beq x11,x12,ev_370
    addi x12,x0,87
    sw x12,1180(x11)
    lw x12,216(x4)
    sw x12,1184(x11)
    addi x11,x11,8
    sw x11,1176(x0)
ev_370:
    jal x0,tn_368
tw_365:
    addi x3,x0,90
    beq x1,x3,ne_371
    jal x0,tz_366
ne_371:
    addi x9,x0,1
    beq x1,x2,tn_368
    addi x4,x0,8
    lw x11,1176(x0)
    addi x12,x0,64
    beq x11,x12,ev_372
    addi x12,x0,90
    sw x12,1180(x11)
    lw x12,216(x4)
    sw x12,1184(x11)
    addi x11,x11,8
    sw x11,1176(x0)
ev_372:
    jal x0,tn_368
tz_366:
    addi x3,x0,75
    beq x1,x3,ne_374
    jal x0,wt_373
ne_374:
    addi x10,x0,1
wt_373:
    addi x3,x0,72
    beq x1,x3,ne_376
    jal x0,wt_375
ne_376:
    addi x10,x0,1
wt_375:
    addi x3,x0,81
    beq x1,x3,ne_378
    jal x0,wt_377
ne_378:
    addi x10,x0,1
wt_377:
    addi x3,x0,84
    beq x1,x3,ne_380
    jal x0,wt_379
ne_380:
    addi x10,x0,1
wt_379:
tn_368:
    lw x1,760(x0)
    lw x2,780(x0)
    sw x1,780(x0)
    addi x3,x0,87
    beq x1,x3,ne_385
    jal x0,tw_381
ne_385:
    addi x9,x0,1
    beq x1,x2,tn_384
    addi x4,x0,12
    lw x11,1176(x0)
    addi x12,x0,64
    beq x11,x12,ev_386
    addi x12,x0,87
    sw x12,1180(x11)
    lw x12,216(x4)
    sw x12,1184(x11)
    addi x11,x11,8
    sw x11,1176(x0)
ev_386:
    jal x0,tn_384
tw_381:
    addi x3,x0,90
    beq x1,x3,ne_387
    jal x0,tz_382
ne_387:
    addi x9,x0,1
    beq x1,x2,tn_384
    addi x4,x0,12
    lw x11,1176(x0)
    addi x12,x0,64
    beq x11,x12,ev_388
    addi x12,x0,90
    sw x12,1180(x11)
    lw x12,216(x4)
    sw x12,1184(x11)
    addi x11,x11,8
    sw x11,1176(x0)
ev_388:
    jal x0,tn_384
tz_382:
    addi x3,x0,75
    beq x1,x3,ne_390
    jal x0,wt_389
ne_390:
    addi x10,x0,1
wt_389:
    addi x3,x0,72
    beq x1,x3,ne_392
    jal x0,wt_391
ne_392:
    addi x10,x0,1
wt_391:
    addi x3,x0,81
    beq x1,x3,ne_394
    jal x0,wt_393
ne_394:
    addi x10,x0,1
wt_393:
    addi x3,x0,84
    beq x1,x3,ne_396
    jal x0,wt_395
ne_396:
    addi x10,x0,1
wt_395:
tn_384:
    lw x1,764(x0)
    lw x2,784(x0)
    sw x1,784(x0)
    addi x3,x0,87
    beq x1,x3,ne_401
    jal x0,tw_397
ne_401:
    addi x9,x0,1
    beq x1,x2,tn_400
    addi x4,x0,16
    lw x11,1176(x0)
    addi x12,x0,64
    beq x11,x12,ev_402
    addi x12,x0,87
    sw x12,1180(x11)
    lw x12,216(x4)
    sw x12,1184(x11)
    addi x11,x11,8
    sw x11,1176(x0)
ev_402:
    jal x0,tn_400
tw_397:
    addi x3,x0,90
    beq x1,x3,ne_403
    jal x0,tz_398
ne_403:
    addi x9,x0,1
    beq x1,x2,tn_400
    addi x4,x0,16
    lw x11,1176(x0)
    addi x12,x0,64
    beq x11,x12,ev_404
    addi x12,x0,90
    sw x12,1180(x11)
    lw x12,216(x4)
    sw x12,1184(x11)
    addi x11,x11,8
    sw x11,1176(x0)
ev_404:
    jal x0,tn_400
tz_398:
    addi x3,x0,75
    beq x1,x3,ne_406
    jal x0,wt_405
ne_406:
    addi x10,x0,1
wt_405:
    addi x3,x0,72
    beq x1,x3,ne_408
    jal x0,wt_407
ne_408:
    addi x10,x0,1
wt_407:
    addi x3,x0,81
    beq x1,x3,ne_410
    jal x0,wt_409
ne_410:
    addi x10,x0,1
wt_409:
    addi x3,x0,84
    beq x1,x3,ne_412
    jal x0,wt_411
ne_412:
    addi x10,x0,1
wt_411:
tn_400:
    lw x1,984(x0)
    beq x1,x0,ne_414
    jal x0,bok_413
ne_414:
    addi x9,x0,1
bok_413:
    lw x1,828(x0)
    beq x1,x0,efl_415
    addi x9,x0,1
    addi x1,x1,-1
    sw x1,828(x0)
efl_415:
    sw x9,1036(x0)
    sw x10,1040(x0)
    lw x1,-2028(x0)
    sw x1,1032(x0)
# ---- 8) LED / HEX ----
    addi x1,x0,0
    beq x9,x0,le_416
    lw x1,8(x0)
le_416:
    sw x1,-960(x0)
    addi x1,x0,256
    beq x9,x0,le2_417
    addi x1,x0,0
le2_417:
    lw x2,832(x0)
    addi x3,x0,1
    sub x2,x3,x2
    sw x2,832(x0)
    beq x10,x0,le3_418
    beq x2,x0,le3_418
    addi x1,x1,254
le3_418:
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
    beq x2,x0,ne_421
    jal x0,ht_419
ne_421:
    lw x2,256(x1)
    sw x2,-1016(x0)
ht_419:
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
pc_422:
    sub x5,x1,x4
    and x5,x5,x31
    beq x5,x0,ne_425
    jal x0,pcd_423
ne_425:
    addi x1,x1,-100
    addi x3,x3,1
    jal x0,pc_422
pcd_423:
    sw x3,-1004(x0)
    add x6,x3,x0
    beq x3,x0,ne_426
    jal x0,pcb_424
ne_426:
    sw x16,-1004(x0)
pcb_424:
    addi x3,x0,0
    addi x4,x0,10
pc_427:
    sub x5,x1,x4
    and x5,x5,x31
    beq x5,x0,ne_430
    jal x0,pcd_428
ne_430:
    addi x1,x1,-10
    addi x3,x3,1
    jal x0,pc_427
pcd_428:
    sw x3,-1000(x0)
    add x7,x3,x6
    beq x7,x0,ne_431
    jal x0,pcb_429
ne_431:
    sw x16,-1000(x0)
pcb_429:
    sw x1,-996(x0)
# ---- 9) PC 시리얼 한 프레임 (대시보드 규격은 host/PROTOCOL.md) ----
txw_432:
    lw x1,-2024(x0)
    beq x1,x0,ne_433
    jal x0,txw_432
ne_433:
# M: 실제 적재 지도 25칸
    addi x13,x0,77
    sw x13,-948(x0)
    addi x12,x0,0
    addi x11,x0,46
    addi x14,x0,100
mc_434:
    sw x11,1076(x12)
    addi x12,x12,4
    beq x12,x14,ne_435
    jal x0,mc_434
ne_435:
    lw x1,688(x0)
    beq x1,x0,mm_436
    lw x2,708(x0)
    beq x2,x0,ne_437
    jal x0,mm_436
ne_437:
    lw x3,216(x0)
    lw x10,0(x1)
    addi x11,x0,1
    addi x12,x0,0
pt_438:
    and x14,x10,x11
    beq x14,x0,pts_439
    sw x3,1076(x12)
pts_439:
    add x11,x11,x11
    addi x12,x12,4
    addi x14,x0,100
    beq x12,x14,ne_440
    jal x0,pt_438
ne_440:
mm_436:
    lw x1,692(x0)
    beq x1,x0,mm_441
    lw x2,712(x0)
    beq x2,x0,ne_442
    jal x0,mm_441
ne_442:
    lw x3,220(x0)
    lw x10,0(x1)
    addi x11,x0,1
    addi x12,x0,0
pt_443:
    and x14,x10,x11
    beq x14,x0,pts_444
    sw x3,1076(x12)
pts_444:
    add x11,x11,x11
    addi x12,x12,4
    addi x14,x0,100
    beq x12,x14,ne_445
    jal x0,pt_443
ne_445:
mm_441:
    lw x1,696(x0)
    beq x1,x0,mm_446
    lw x2,716(x0)
    beq x2,x0,ne_447
    jal x0,mm_446
ne_447:
    lw x3,224(x0)
    lw x10,0(x1)
    addi x11,x0,1
    addi x12,x0,0
pt_448:
    and x14,x10,x11
    beq x14,x0,pts_449
    sw x3,1076(x12)
pts_449:
    add x11,x11,x11
    addi x12,x12,4
    addi x14,x0,100
    beq x12,x14,ne_450
    jal x0,pt_448
ne_450:
mm_446:
    lw x1,700(x0)
    beq x1,x0,mm_451
    lw x2,720(x0)
    beq x2,x0,ne_452
    jal x0,mm_451
ne_452:
    lw x3,228(x0)
    lw x10,0(x1)
    addi x11,x0,1
    addi x12,x0,0
pt_453:
    and x14,x10,x11
    beq x14,x0,pts_454
    sw x3,1076(x12)
pts_454:
    add x11,x11,x11
    addi x12,x12,4
    addi x14,x0,100
    beq x12,x14,ne_455
    jal x0,pt_453
ne_455:
mm_451:
    lw x1,704(x0)
    beq x1,x0,mm_456
    lw x2,724(x0)
    beq x2,x0,ne_457
    jal x0,mm_456
ne_457:
    lw x3,232(x0)
    lw x10,0(x1)
    addi x11,x0,1
    addi x12,x0,0
pt_458:
    and x14,x10,x11
    beq x14,x0,pts_459
    sw x3,1076(x12)
pts_459:
    add x11,x11,x11
    addi x12,x12,4
    addi x14,x0,100
    beq x12,x14,ne_460
    jal x0,pt_458
ne_460:
mm_456:
    addi x12,x0,0
    addi x14,x0,100
mp_461:
    lw x11,1076(x12)
    sw x11,-948(x0)
    addi x12,x12,4
    beq x12,x14,ne_462
    jal x0,mp_461
ne_462:
    addi x13,x0,10
    sw x13,-948(x0)
# R: 추천 배치 25칸 + 이동 수(0/1, - 없음, Z 불가). 옮길 화물은 소문자
    addi x13,x0,82
    sw x13,-948(x0)
    addi x12,x0,0
    addi x11,x0,46
    addi x14,x0,100
mc_463:
    sw x11,1076(x12)
    addi x12,x12,4
    beq x12,x14,ne_464
    jal x0,mc_463
ne_464:
    lw x1,992(x0)
    beq x1,x0,rr_465
    lw x2,988(x0)
    lw x3,216(x2)
    lw x10,0(x1)
    addi x11,x0,1
    addi x12,x0,0
pt_467:
    and x14,x10,x11
    beq x14,x0,pts_468
    sw x3,1076(x12)
pts_468:
    add x11,x11,x11
    addi x12,x12,4
    addi x14,x0,100
    beq x12,x14,ne_469
    jal x0,pt_467
ne_469:
    lw x2,996(x0)
    sub x4,x2,x0
    and x4,x4,x31
    beq x4,x0,ne_470
    jal x0,rr_465
ne_470:
    lw x1,1000(x0)
    lw x3,236(x2)
    lw x10,0(x1)
    addi x11,x0,1
    addi x12,x0,0
pt_471:
    and x14,x10,x11
    beq x14,x0,pts_472
    sw x3,1076(x12)
pts_472:
    add x11,x11,x11
    addi x12,x12,4
    addi x14,x0,100
    beq x12,x14,ne_473
    jal x0,pt_471
ne_473:
rr_465:
    lw x1,1076(x0)
    addi x12,x0,0
    addi x14,x0,100
rp_474:
    lw x11,1076(x12)
    sw x11,-948(x0)
    addi x12,x12,4
    beq x12,x14,ne_475
    jal x0,rp_474
ne_475:
    lw x1,1004(x0)
    addi x2,x0,45
    sub x3,x1,x0
    and x3,x3,x31
    beq x3,x0,ne_478
    jal x0,rmv_476
ne_478:
    addi x2,x0,90
    addi x3,x0,2
    beq x1,x3,rmv_476
    addi x2,x1,48
rmv_476:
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
    beq x3,x0,ne_480
    jal x0,st_479
ne_480:
    lw x2,216(x1)
st_479:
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
op_481:
    beq x3,x2,opd_482
    lw x4,788(x3)
    add x4,x4,x4
    add x4,x4,x4
    lw x4,216(x4)
    sw x4,-948(x0)
    addi x3,x3,4
    jal x0,op_481
opd_482:
    addi x13,x0,10
    sw x13,-948(x0)
# V: 탐색 후보 수, 걸린 사이클, 막히는 화물 수(공간만), 막히는 화물 수(최적)
    addi x13,x0,86
    sw x13,-948(x0)
    lw x1,1008(x0)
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
    addi x13,x0,32
    sw x13,-948(x0)
    lw x1,1032(x0)
    lw x2,1028(x0)
    sub x1,x1,x2
    addi x17,x0,12
    addi x18,x0,0
pd_491:
    lw x16,0(x17)
    beq x16,x0,pdd_493
    addi x15,x0,0
pds_495:
    sub x14,x1,x16
    and x14,x14,x31
    beq x14,x0,ne_496
    jal x0,pdo_492
ne_496:
    sub x1,x1,x16
    addi x15,x15,1
    jal x0,pds_495
pdo_492:
    beq x15,x0,pd1_497
    addi x18,x0,1
pd1_497:
    addi x14,x0,1
    beq x16,x14,pd2_498
    beq x18,x0,pdn_494
pd2_498:
    addi x15,x15,48
    sw x15,-948(x0)
pdn_494:
    addi x17,x17,4
    jal x0,pd_491
pdd_493:
    addi x13,x0,32
    sw x13,-948(x0)
    lw x1,1016(x0)
    sub x2,x1,x0
    and x2,x2,x31
    beq x2,x0,ne_501
    jal x0,vb_499
ne_501:
    addi x17,x0,12
    addi x18,x0,0
pd_502:
    lw x16,0(x17)
    beq x16,x0,pdd_504
    addi x15,x0,0
pds_506:
    sub x14,x1,x16
    and x14,x14,x31
    beq x14,x0,ne_507
    jal x0,pdo_503
ne_507:
    sub x1,x1,x16
    addi x15,x15,1
    jal x0,pds_506
pdo_503:
    beq x15,x0,pd1_508
    addi x18,x0,1
pd1_508:
    addi x14,x0,1
    beq x16,x14,pd2_509
    beq x18,x0,pdn_505
pd2_509:
    addi x15,x15,48
    sw x15,-948(x0)
pdn_505:
    addi x17,x17,4
    jal x0,pd_502
pdd_504:
    jal x0,vb2_500
vb_499:
    addi x13,x0,45
    sw x13,-948(x0)
vb2_500:
    addi x13,x0,32
    sw x13,-948(x0)
    lw x1,1020(x0)
    sub x2,x1,x0
    and x2,x2,x31
    beq x2,x0,ne_512
    jal x0,vb_510
ne_512:
    addi x17,x0,12
    addi x18,x0,0
pd_513:
    lw x16,0(x17)
    beq x16,x0,pdd_515
    addi x15,x0,0
pds_517:
    sub x14,x1,x16
    and x14,x14,x31
    beq x14,x0,ne_518
    jal x0,pdo_514
ne_518:
    sub x1,x1,x16
    addi x15,x15,1
    jal x0,pds_517
pdo_514:
    beq x15,x0,pd1_519
    addi x18,x0,1
pd1_519:
    addi x14,x0,1
    beq x16,x14,pd2_520
    beq x18,x0,pdn_516
pd2_520:
    addi x15,x15,48
    sw x15,-948(x0)
pdn_516:
    addi x17,x17,4
    jal x0,pd_513
pdd_515:
    jal x0,vb2_511
vb_510:
    addi x13,x0,45
    sw x13,-948(x0)
vb2_511:
    addi x13,x0,10
    sw x13,-948(x0)
# T: 태그 원좌표 id,x,y; (보정용)
    addi x13,x0,84
    sw x13,-948(x0)
    lw x2,-2044(x0)
    addi x3,x0,-1792
tp_521:
    beq x2,x0,tpd_522
    lw x4,0(x3)
    addi x17,x0,12
    addi x18,x0,0
pd_523:
    lw x16,0(x17)
    beq x16,x0,pdd_525
    addi x15,x0,0
pds_527:
    sub x14,x4,x16
    and x14,x14,x31
    beq x14,x0,ne_528
    jal x0,pdo_524
ne_528:
    sub x4,x4,x16
    addi x15,x15,1
    jal x0,pds_527
pdo_524:
    beq x15,x0,pd1_529
    addi x18,x0,1
pd1_529:
    addi x14,x0,1
    beq x16,x14,pd2_530
    beq x18,x0,pdn_526
pd2_530:
    addi x15,x15,48
    sw x15,-948(x0)
pdn_526:
    addi x17,x17,4
    jal x0,pd_523
pdd_525:
    addi x13,x0,44
    sw x13,-948(x0)
    lw x4,4(x3)
    addi x17,x0,12
    addi x18,x0,0
pd_531:
    lw x16,0(x17)
    beq x16,x0,pdd_533
    addi x15,x0,0
pds_535:
    sub x14,x4,x16
    and x14,x14,x31
    beq x14,x0,ne_536
    jal x0,pdo_532
ne_536:
    sub x4,x4,x16
    addi x15,x15,1
    jal x0,pds_535
pdo_532:
    beq x15,x0,pd1_537
    addi x18,x0,1
pd1_537:
    addi x14,x0,1
    beq x16,x14,pd2_538
    beq x18,x0,pdn_534
pd2_538:
    addi x15,x15,48
    sw x15,-948(x0)
pdn_534:
    addi x17,x17,4
    jal x0,pd_531
pdd_533:
    addi x13,x0,44
    sw x13,-948(x0)
    lw x4,8(x3)
    addi x17,x0,12
    addi x18,x0,0
pd_539:
    lw x16,0(x17)
    beq x16,x0,pdd_541
    addi x15,x0,0
pds_543:
    sub x14,x4,x16
    and x14,x14,x31
    beq x14,x0,ne_544
    jal x0,pdo_540
ne_544:
    sub x4,x4,x16
    addi x15,x15,1
    jal x0,pds_543
pdo_540:
    beq x15,x0,pd1_545
    addi x18,x0,1
pd1_545:
    addi x14,x0,1
    beq x16,x14,pd2_546
    beq x18,x0,pdn_542
pd2_546:
    addi x15,x15,48
    sw x15,-948(x0)
pdn_542:
    addi x17,x17,4
    jal x0,pd_539
pdd_541:
    addi x13,x0,59
    sw x13,-948(x0)
    addi x3,x3,16
    addi x2,x2,-1
    jal x0,tp_521
tpd_522:
    addi x13,x0,10
    sw x13,-948(x0)
# E: 이번 프레임 이벤트 (코드 + 화물 글자)
    addi x2,x0,0
    lw x3,1176(x0)
ep_547:
    beq x2,x3,epd_548
    addi x13,x0,69
    sw x13,-948(x0)
    lw x4,1180(x2)
    sw x4,-948(x0)
    lw x4,1184(x2)
    beq x4,x0,epn_549
    sw x4,-948(x0)
epn_549:
    addi x13,x0,10
    sw x13,-948(x0)
    addi x2,x2,8
    jal x0,ep_547
epd_548:
    jal x0,wait
