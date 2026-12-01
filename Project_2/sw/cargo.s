# cargo.s - CARGO FIT 엔진 (cargo_gen.py 가 만든 파일, 직접 고치지 말 것)
# P1 CORE 8개 명령만: add sub and addi lw sw beq jal
start:
    lw x31,4(x0)
    addi x1,x0,608
    addi x2,x0,1248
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
    sw x0,1180(x0)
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
    lw x11,1180(x0)
    addi x12,x0,64
    beq x11,x12,ev_91
    addi x12,x0,68
    sw x12,1184(x11)
    lw x12,216(x4)
    sw x12,1188(x11)
    addi x11,x11,8
    sw x11,1180(x0)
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
    lw x11,1180(x0)
    addi x12,x0,64
    beq x11,x12,ev_99
    addi x12,x0,77
    sw x12,1184(x11)
    lw x12,216(x4)
    sw x12,1188(x11)
    addi x11,x11,8
    sw x11,1180(x0)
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
    lw x11,1180(x0)
    addi x12,x0,64
    beq x11,x12,ev_103
    addi x12,x0,71
    sw x12,1184(x11)
    addi x12,x0,0
    sw x12,1188(x11)
    addi x11,x11,8
    sw x11,1180(x0)
ev_103:
    jal x0,k2d_88
bad_101:
    lw x11,1180(x0)
    addi x12,x0,64
    beq x11,x12,ev_104
    addi x12,x0,66
    sw x12,1184(x11)
    addi x12,x0,0
    sw x12,1188(x11)
    addi x11,x11,8
    sw x11,1180(x0)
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
# 모드 버튼(배송 중): 픽업 모드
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
    lw x11,1180(x0)
    addi x12,x0,64
    beq x11,x12,ev_111
    addi x12,x0,81
    sw x12,1184(x11)
    lw x12,216(x4)
    sw x12,1188(x11)
    addi x11,x11,8
    sw x11,1180(x0)
ev_111:
    sw x0,1076(x0)
    jal x0,k2d_88
m2_93:
    addi x2,x0,2
    beq x1,x2,ne_112
    jal x0,k2d_88
ne_112:
# 모드 버튼(픽업 중, 아직 안 실음): 픽업 취소. 진입 직후 3초(15프레임)는 무시 -> 두 번 눌림으로 취소되지 않게
    lw x1,1076(x0)
    addi x2,x0,15
    sub x3,x1,x2
    and x3,x3,x31
    beq x3,x0,ne_113
    jal x0,k2d_88
ne_113:
    lw x1,704(x0)
    beq x1,x0,ne_114
    jal x0,k2d_88
ne_114:
    addi x2,x0,0
    lw x3,808(x0)
    add x3,x3,x3
    add x3,x3,x3
    addi x6,x0,4
rm_115:
    beq x2,x3,rmd_117
    lw x4,788(x2)
    beq x4,x6,rmf_116
    addi x2,x2,4
    jal x0,rm_115
rmf_116:
    addi x3,x3,-4
sl_118:
    beq x2,x3,sld_119
    lw x4,792(x2)
    sw x4,788(x2)
    addi x2,x2,4
    jal x0,sl_118
sld_119:
    lw x2,808(x0)
    addi x2,x2,-1
    sw x2,808(x0)
rmd_117:
    sw x0,744(x0)
    addi x1,x0,1
    sw x1,812(x0)
    addi x4,x0,16
    lw x11,1180(x0)
    addi x12,x0,64
    beq x11,x12,ev_120
    addi x12,x0,67
    sw x12,1184(x11)
    lw x12,216(x4)
    sw x12,1188(x11)
    addi x11,x11,8
    sw x11,1180(x0)
ev_120:
k2d_88:
# 배송 중 픽업 화물이 확인대에 올라오면 버튼 없이도 픽업 모드
    lw x1,812(x0)
    addi x2,x0,1
    beq x1,x2,ne_122
    jal x0,ap_121
ne_122:
    lw x1,684(x0)
    beq x1,x2,ne_123
    jal x0,ap_121
ne_123:
    lw x1,744(x0)
    beq x1,x0,ne_124
    jal x0,ap_121
ne_124:
    lw x1,724(x0)
    beq x1,x0,ne_125
    jal x0,ap_121
ne_125:
    lw x1,976(x0)
    sub x5,x1,x0
    and x5,x5,x31
    beq x5,x0,ne_126
    jal x0,ap_121
ne_126:
    lw x2,808(x0)
    add x2,x2,x2
    add x2,x2,x2
    lw x3,980(x0)
    addi x3,x3,4
sh_127:
    beq x2,x3,shd_128
    lw x4,784(x2)
    sw x4,788(x2)
    addi x2,x2,-4
    jal x0,sh_127
shd_128:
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
    lw x11,1180(x0)
    addi x12,x0,64
    beq x11,x12,ev_129
    addi x12,x0,81
    sw x12,1184(x11)
    lw x12,216(x4)
    sw x12,1188(x11)
    addi x11,x11,8
    sw x11,1180(x0)
ev_129:
    sw x0,1076(x0)
ap_121:
# ---- 4) 자동 전환: 픽업 화물 적재 완료 -> 배송, 모두 배송 -> 종료 ----
    addi x1,x0,-1
    sw x1,976(x0)
    addi x2,x0,0
    lw x3,808(x0)
    add x3,x3,x3
    add x3,x3,x3
ft_130:
    beq x2,x3,ftd_132
    lw x4,788(x2)
    add x4,x4,x4
    add x4,x4,x4
    lw x5,708(x4)
    beq x5,x0,ftf_131
    addi x2,x2,4
    jal x0,ft_130
ftf_131:
    sw x4,976(x0)
    sw x2,980(x0)
ftd_132:
    addi x20,x0,0
    lw x21,688(x0)
    beq x21,x0,occ_133
    lw x22,708(x0)
    beq x22,x0,ne_134
    jal x0,occ_133
ne_134:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_133:
    lw x21,692(x0)
    beq x21,x0,occ_135
    lw x22,712(x0)
    beq x22,x0,ne_136
    jal x0,occ_135
ne_136:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_135:
    lw x21,696(x0)
    beq x21,x0,occ_137
    lw x22,716(x0)
    beq x22,x0,ne_138
    jal x0,occ_137
ne_138:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_137:
    lw x21,700(x0)
    beq x21,x0,occ_139
    lw x22,720(x0)
    beq x22,x0,ne_140
    jal x0,occ_139
ne_140:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_139:
    lw x21,704(x0)
    beq x21,x0,occ_141
    lw x22,724(x0)
    beq x22,x0,ne_142
    jal x0,occ_141
ne_142:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_141:
    addi x27,x0,1
    lw x24,808(x0)
    addi x25,x0,788
ck_143:
    beq x24,x0,ckd_146
    lw x21,0(x25)
    add x21,x21,x21
    add x21,x21,x21
    lw x22,708(x21)
    beq x22,x0,ne_147
    jal x0,ckn_144
ne_147:
    lw x26,688(x21)
    beq x26,x0,ckn_144
    lw x22,0(x26)
    and x23,x20,x22
    sub x20,x20,x23
    lw x22,4(x26)
    and x22,x22,x20
    beq x22,x0,ne_148
    jal x0,ckf_145
ne_148:
ckn_144:
    addi x25,x25,4
    addi x24,x24,-1
    jal x0,ck_143
ckf_145:
    addi x27,x0,0
ckd_146:
    sw x27,984(x0)
    lw x1,812(x0)
    addi x2,x0,2
    beq x1,x2,ne_151
    jal x0,a1_149
ne_151:
    lw x3,1076(x0)
    addi x3,x3,1
    sw x3,1076(x0)
    lw x3,704(x0)
    beq x3,x0,a2_150
    addi x1,x0,1
    sw x1,812(x0)
    addi x4,x0,16
    lw x11,1180(x0)
    addi x12,x0,64
    beq x11,x12,ev_152
    addi x12,x0,76
    sw x12,1184(x11)
    lw x12,216(x4)
    sw x12,1188(x11)
    addi x11,x11,8
    sw x11,1180(x0)
ev_152:
    jal x0,a2_150
a1_149:
    addi x2,x0,1
    beq x1,x2,ne_153
    jal x0,a2_150
ne_153:
    lw x4,976(x0)
    sub x5,x4,x0
    and x5,x5,x31
    beq x5,x0,a2_150
    addi x1,x0,3
    sw x1,812(x0)
    lw x11,1180(x0)
    addi x12,x0,64
    beq x11,x12,ev_154
    addi x12,x0,70
    sw x12,1184(x11)
    addi x12,x0,0
    sw x12,1188(x11)
    addi x11,x11,8
    sw x11,1180(x0)
ev_154:
a2_150:
# ---- 5) 화물별 상태 글자, 추천할 화물(NPEND) 고르기 ----
    addi x1,x0,-1
    sw x1,988(x0)
    sw x0,1024(x0)
    lw x8,812(x0)
    lw x9,976(x0)
    lw x1,708(x0)
    beq x1,x0,std_160
    lw x2,1024(x0)
    addi x2,x2,1
    sw x2,1024(x0)
    addi x3,x0,68
    jal x0,st_155
std_160:
    lw x1,668(x0)
    addi x2,x0,1
    beq x1,x2,ne_161
    jal x0,stnp_156
ne_161:
    beq x8,x0,ne_163
    jal x0,stm_162
ne_163:
    lw x1,728(x0)
    beq x1,x0,stw_159
    jal x0,stk_158
stm_162:
    addi x2,x0,0
    beq x9,x2,ne_165
    jal x0,stt_164
ne_165:
    addi x3,x0,72
    jal x0,st_155
stt_164:
    jal x0,stw_159
stk_158:
    addi x3,x0,75
    lw x1,988(x0)
    sub x2,x1,x0
    and x2,x2,x31
    beq x2,x0,st_155
    addi x1,x0,0
    sw x1,988(x0)
    jal x0,st_155
stw_159:
    addi x3,x0,87
    jal x0,st_155
stnp_156:
    lw x1,688(x0)
    beq x1,x0,stnb_157
    lw x1,668(x0)
    addi x3,x0,79
    beq x1,x0,stmi_166
    sw x0,1052(x0)
    jal x0,st_155
stmi_166:
    lw x2,1052(x0)
    addi x4,x0,25
    sub x5,x2,x4
    and x5,x5,x31
    beq x5,x0,stu_167
    addi x2,x2,1
    sw x2,1052(x0)
    jal x0,st_155
stu_167:
    addi x3,x0,85
    jal x0,st_155
stnb_157:
    addi x3,x0,78
st_155:
    sw x3,748(x0)
    lw x1,712(x0)
    beq x1,x0,std_173
    lw x2,1024(x0)
    addi x2,x2,1
    sw x2,1024(x0)
    addi x3,x0,68
    jal x0,st_168
std_173:
    lw x1,672(x0)
    addi x2,x0,1
    beq x1,x2,ne_174
    jal x0,stnp_169
ne_174:
    beq x8,x0,ne_176
    jal x0,stm_175
ne_176:
    lw x1,732(x0)
    beq x1,x0,stw_172
    jal x0,stk_171
stm_175:
    addi x2,x0,4
    beq x9,x2,ne_178
    jal x0,stt_177
ne_178:
    addi x3,x0,72
    jal x0,st_168
stt_177:
    jal x0,stw_172
stk_171:
    addi x3,x0,75
    lw x1,988(x0)
    sub x2,x1,x0
    and x2,x2,x31
    beq x2,x0,st_168
    addi x1,x0,4
    sw x1,988(x0)
    jal x0,st_168
stw_172:
    addi x3,x0,87
    jal x0,st_168
stnp_169:
    lw x1,692(x0)
    beq x1,x0,stnb_170
    lw x1,672(x0)
    addi x3,x0,79
    beq x1,x0,stmi_179
    sw x0,1056(x0)
    jal x0,st_168
stmi_179:
    lw x2,1056(x0)
    addi x4,x0,25
    sub x5,x2,x4
    and x5,x5,x31
    beq x5,x0,stu_180
    addi x2,x2,1
    sw x2,1056(x0)
    jal x0,st_168
stu_180:
    addi x3,x0,85
    jal x0,st_168
stnb_170:
    addi x3,x0,78
st_168:
    sw x3,752(x0)
    lw x1,716(x0)
    beq x1,x0,std_186
    lw x2,1024(x0)
    addi x2,x2,1
    sw x2,1024(x0)
    addi x3,x0,68
    jal x0,st_181
std_186:
    lw x1,676(x0)
    addi x2,x0,1
    beq x1,x2,ne_187
    jal x0,stnp_182
ne_187:
    beq x8,x0,ne_189
    jal x0,stm_188
ne_189:
    lw x1,736(x0)
    beq x1,x0,stw_185
    jal x0,stk_184
stm_188:
    addi x2,x0,8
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
    addi x1,x0,8
    sw x1,988(x0)
    jal x0,st_181
stw_185:
    addi x3,x0,87
    jal x0,st_181
stnp_182:
    lw x1,696(x0)
    beq x1,x0,stnb_183
    lw x1,676(x0)
    addi x3,x0,79
    beq x1,x0,stmi_192
    sw x0,1060(x0)
    jal x0,st_181
stmi_192:
    lw x2,1060(x0)
    addi x4,x0,25
    sub x5,x2,x4
    and x5,x5,x31
    beq x5,x0,stu_193
    addi x2,x2,1
    sw x2,1060(x0)
    jal x0,st_181
stu_193:
    addi x3,x0,85
    jal x0,st_181
stnb_183:
    addi x3,x0,78
st_181:
    sw x3,756(x0)
    lw x1,720(x0)
    beq x1,x0,std_199
    lw x2,1024(x0)
    addi x2,x2,1
    sw x2,1024(x0)
    addi x3,x0,68
    jal x0,st_194
std_199:
    lw x1,680(x0)
    addi x2,x0,1
    beq x1,x2,ne_200
    jal x0,stnp_195
ne_200:
    beq x8,x0,ne_202
    jal x0,stm_201
ne_202:
    lw x1,740(x0)
    beq x1,x0,stw_198
    jal x0,stk_197
stm_201:
    addi x2,x0,12
    beq x9,x2,ne_204
    jal x0,stt_203
ne_204:
    addi x3,x0,72
    jal x0,st_194
stt_203:
    jal x0,stw_198
stk_197:
    addi x3,x0,75
    lw x1,988(x0)
    sub x2,x1,x0
    and x2,x2,x31
    beq x2,x0,st_194
    addi x1,x0,12
    sw x1,988(x0)
    jal x0,st_194
stw_198:
    addi x3,x0,87
    jal x0,st_194
stnp_195:
    lw x1,700(x0)
    beq x1,x0,stnb_196
    lw x1,680(x0)
    addi x3,x0,79
    beq x1,x0,stmi_205
    sw x0,1064(x0)
    jal x0,st_194
stmi_205:
    lw x2,1064(x0)
    addi x4,x0,25
    sub x5,x2,x4
    and x5,x5,x31
    beq x5,x0,stu_206
    addi x2,x2,1
    sw x2,1064(x0)
    jal x0,st_194
stu_206:
    addi x3,x0,85
    jal x0,st_194
stnb_196:
    addi x3,x0,78
st_194:
    sw x3,760(x0)
    lw x1,724(x0)
    beq x1,x0,std_212
    lw x2,1024(x0)
    addi x2,x2,1
    sw x2,1024(x0)
    addi x3,x0,68
    jal x0,st_207
std_212:
    lw x1,684(x0)
    addi x2,x0,1
    beq x1,x2,ne_213
    jal x0,stnp_208
ne_213:
    beq x8,x0,ne_215
    jal x0,stm_214
ne_215:
    lw x1,744(x0)
    beq x1,x0,stw_211
    jal x0,stk_210
stm_214:
    addi x2,x0,16
    beq x9,x2,ne_217
    jal x0,stt_216
ne_217:
    addi x3,x0,72
    jal x0,st_207
stt_216:
    addi x2,x0,2
    beq x8,x2,ne_218
    jal x0,stw_211
ne_218:
    lw x1,704(x0)
    beq x1,x0,ne_219
    jal x0,stw_211
ne_219:
    jal x0,stk_210
    jal x0,stw_211
stk_210:
    addi x3,x0,75
    lw x1,988(x0)
    sub x2,x1,x0
    and x2,x2,x31
    beq x2,x0,st_207
    addi x1,x0,16
    sw x1,988(x0)
    jal x0,st_207
stw_211:
    addi x3,x0,87
    jal x0,st_207
stnp_208:
    lw x1,704(x0)
    beq x1,x0,stnb_209
    lw x1,684(x0)
    addi x3,x0,79
    beq x1,x0,stmi_220
    sw x0,1068(x0)
    jal x0,st_207
stmi_220:
    lw x2,1068(x0)
    addi x4,x0,25
    sub x5,x2,x4
    and x5,x5,x31
    beq x5,x0,stu_221
    addi x2,x2,1
    sw x2,1068(x0)
    jal x0,st_207
stu_221:
    addi x3,x0,85
    jal x0,st_207
stnb_209:
    addi x3,x0,45
    addi x2,x0,2
    beq x8,x2,ne_222
    jal x0,st_207
ne_222:
    addi x3,x0,81
st_207:
    sw x3,764(x0)
# 추천 유지: 확인대에서 집어 든 화물(T)은 칸에 놓을 때까지 계속 추천 대상
    lw x1,988(x0)
    sub x2,x1,x0
    and x2,x2,x31
    beq x2,x0,ne_226
    jal x0,hno_224
ne_226:
    addi x2,x1,1
    sw x2,1072(x0)
    jal x0,hd_223
hno_224:
    lw x2,1072(x0)
    beq x2,x0,hd_223
    addi x2,x2,-1
    lw x3,748(x2)
    addi x4,x0,78
    beq x3,x4,hk_225
    addi x4,x0,81
    beq x3,x4,hk_225
    sw x0,1072(x0)
    jal x0,hd_223
hk_225:
    sw x2,988(x0)
    addi x4,x0,84
    sw x4,748(x2)
hd_223:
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
    beq x2,x0,ne_227
    jal x0,search_done
ne_227:
    sw x0,1016(x0)
    addi x2,x0,2
    sw x2,1004(x0)
    addi x16,x0,0
    lw x21,688(x0)
    beq x21,x0,occ_228
    lw x22,708(x0)
    beq x22,x0,ne_229
    jal x0,occ_228
ne_229:
    lw x22,0(x21)
    and x23,x16,x22
    add x16,x16,x22
    sub x16,x16,x23
occ_228:
    lw x21,692(x0)
    beq x21,x0,occ_230
    lw x22,712(x0)
    beq x22,x0,ne_231
    jal x0,occ_230
ne_231:
    lw x22,0(x21)
    and x23,x16,x22
    add x16,x16,x22
    sub x16,x16,x23
occ_230:
    lw x21,696(x0)
    beq x21,x0,occ_232
    lw x22,716(x0)
    beq x22,x0,ne_233
    jal x0,occ_232
ne_233:
    lw x22,0(x21)
    and x23,x16,x22
    add x16,x16,x22
    sub x16,x16,x23
occ_232:
    lw x21,700(x0)
    beq x21,x0,occ_234
    lw x22,720(x0)
    beq x22,x0,ne_235
    jal x0,occ_234
ne_235:
    lw x22,0(x21)
    and x23,x16,x22
    add x16,x16,x22
    sub x16,x16,x23
occ_234:
    lw x21,704(x0)
    beq x21,x0,occ_236
    lw x22,724(x0)
    beq x22,x0,ne_237
    jal x0,occ_236
ne_237:
    lw x22,0(x21)
    and x23,x16,x22
    add x16,x16,x22
    sub x16,x16,x23
occ_236:
# 공간만 보는 배치(비교용): 선호 순서 첫 빈자리
    lw x6,568(x1)
    lw x7,588(x1)
sp_238:
    beq x7,x0,spd_240
    lw x8,0(x6)
    and x8,x8,x16
    beq x8,x0,ne_241
    jal x0,spn_239
ne_241:
    sw x6,1016(x0)
    jal x0,spd_240
spn_239:
    addi x6,x6,16
    addi x7,x7,-1
    jal x0,sp_238
spd_240:
# 0개 이동: 빈자리 + 순차 하차 가능한 첫 배치 (선호 순서)
    lw x6,568(x1)
    lw x7,588(x1)
p0_242:
    beq x7,x0,p0d_244
    lw x8,1008(x0)
    addi x8,x8,1
    sw x8,1008(x0)
    lw x8,0(x6)
    and x8,x8,x16
    beq x8,x0,ne_245
    jal x0,p0n_243
ne_245:
    sw x6,688(x1)
    addi x20,x0,0
    lw x21,688(x0)
    beq x21,x0,occ_246
    lw x22,708(x0)
    beq x22,x0,ne_247
    jal x0,occ_246
ne_247:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_246:
    lw x21,692(x0)
    beq x21,x0,occ_248
    lw x22,712(x0)
    beq x22,x0,ne_249
    jal x0,occ_248
ne_249:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_248:
    lw x21,696(x0)
    beq x21,x0,occ_250
    lw x22,716(x0)
    beq x22,x0,ne_251
    jal x0,occ_250
ne_251:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_250:
    lw x21,700(x0)
    beq x21,x0,occ_252
    lw x22,720(x0)
    beq x22,x0,ne_253
    jal x0,occ_252
ne_253:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_252:
    lw x21,704(x0)
    beq x21,x0,occ_254
    lw x22,724(x0)
    beq x22,x0,ne_255
    jal x0,occ_254
ne_255:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_254:
    addi x27,x0,1
    lw x24,808(x0)
    addi x25,x0,788
ck_256:
    beq x24,x0,ckd_259
    lw x21,0(x25)
    add x21,x21,x21
    add x21,x21,x21
    lw x22,708(x21)
    beq x22,x0,ne_260
    jal x0,ckn_257
ne_260:
    lw x26,688(x21)
    beq x26,x0,ckn_257
    lw x22,0(x26)
    and x23,x20,x22
    sub x20,x20,x23
    lw x22,4(x26)
    and x22,x22,x20
    beq x22,x0,ne_261
    jal x0,ckf_258
ne_261:
ckn_257:
    addi x25,x25,4
    addi x24,x24,-1
    jal x0,ck_256
ckf_258:
    addi x27,x0,0
ckd_259:
    sw x0,688(x1)
    beq x27,x0,p0n_243
    sw x6,992(x0)
    sw x0,1004(x0)
    jal x0,blockers
p0n_243:
    addi x6,x6,16
    addi x7,x7,-1
    jal x0,p0_242
p0d_244:
# 1개 이동: 실린 화물 Q 하나를 옮겨서 되는 조합 중 Q 이동 거리 최소
    addi x12,x0,1000
    sw x12,1012(x0)
    addi x2,x0,0
ql_262:
    addi x12,x0,20
    beq x2,x12,blockers_or_fail
    beq x2,x1,qn_263
    lw x3,688(x2)
    beq x3,x0,qn_263
    lw x12,708(x2)
    beq x12,x0,ne_264
    jal x0,qn_263
ne_264:
    lw x12,0(x3)
    and x13,x16,x12
    sub x9,x16,x13
    sw x9,1044(x0)
    lw x4,568(x2)
    lw x5,588(x2)
qq_265:
    beq x5,x0,qqd_267
    beq x4,x3,qqn_266
    lw x12,0(x4)
    lw x9,1044(x0)
    and x13,x12,x9
    beq x13,x0,ne_268
    jal x0,qqn_266
ne_268:
    and x13,x9,x12
    add x10,x9,x12
    sub x10,x10,x13
    sw x10,1048(x0)
    lw x11,8(x4)
    lw x12,8(x3)
    sub x11,x11,x12
    and x13,x11,x31
    beq x13,x0,abs_269
    sub x11,x0,x11
abs_269:
    lw x12,12(x4)
    lw x13,12(x3)
    sub x12,x12,x13
    and x13,x12,x31
    beq x13,x0,abs_270
    sub x12,x0,x12
abs_270:
    add x11,x11,x12
    lw x12,1012(x0)
    sub x13,x11,x12
    and x13,x13,x31
    beq x13,x0,qqn_266
    sw x4,688(x2)
    lw x6,568(x1)
    lw x7,588(x1)
nl_271:
    beq x7,x0,nd_273
    lw x8,1008(x0)
    addi x8,x8,1
    sw x8,1008(x0)
    lw x8,0(x6)
    lw x10,1048(x0)
    and x8,x8,x10
    beq x8,x0,ne_274
    jal x0,nn_272
ne_274:
    sw x6,688(x1)
    addi x20,x0,0
    lw x21,688(x0)
    beq x21,x0,occ_275
    lw x22,708(x0)
    beq x22,x0,ne_276
    jal x0,occ_275
ne_276:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_275:
    lw x21,692(x0)
    beq x21,x0,occ_277
    lw x22,712(x0)
    beq x22,x0,ne_278
    jal x0,occ_277
ne_278:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_277:
    lw x21,696(x0)
    beq x21,x0,occ_279
    lw x22,716(x0)
    beq x22,x0,ne_280
    jal x0,occ_279
ne_280:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_279:
    lw x21,700(x0)
    beq x21,x0,occ_281
    lw x22,720(x0)
    beq x22,x0,ne_282
    jal x0,occ_281
ne_282:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_281:
    lw x21,704(x0)
    beq x21,x0,occ_283
    lw x22,724(x0)
    beq x22,x0,ne_284
    jal x0,occ_283
ne_284:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_283:
    addi x27,x0,1
    lw x24,808(x0)
    addi x25,x0,788
ck_285:
    beq x24,x0,ckd_288
    lw x21,0(x25)
    add x21,x21,x21
    add x21,x21,x21
    lw x22,708(x21)
    beq x22,x0,ne_289
    jal x0,ckn_286
ne_289:
    lw x26,688(x21)
    beq x26,x0,ckn_286
    lw x22,0(x26)
    and x23,x20,x22
    sub x20,x20,x23
    lw x22,4(x26)
    and x22,x22,x20
    beq x22,x0,ne_290
    jal x0,ckf_287
ne_290:
ckn_286:
    addi x25,x25,4
    addi x24,x24,-1
    jal x0,ck_285
ckf_287:
    addi x27,x0,0
ckd_288:
    sw x0,688(x1)
    beq x27,x0,nn_272
    sw x11,1012(x0)
    sw x6,992(x0)
    sw x2,996(x0)
    sw x4,1000(x0)
    addi x8,x0,1
    sw x8,1004(x0)
    jal x0,nd_273
nn_272:
    addi x6,x6,16
    addi x7,x7,-1
    jal x0,nl_271
nd_273:
    sw x3,688(x2)
qqn_266:
    addi x4,x4,16
    addi x5,x5,-1
    jal x0,qq_265
qqd_267:
qn_263:
    addi x2,x2,4
    jal x0,ql_262
blockers_or_fail:
    lw x8,1004(x0)
    addi x9,x0,2
    beq x8,x9,search_fail
blockers:
# 비교: 공간만 본 배치 vs 최적 배치에서 순차 하차 때 막히는 화물 수
    lw x1,988(x0)
    addi x27,x0,-1
    lw x6,1016(x0)
    beq x6,x0,bk_291
    sw x6,688(x1)
    addi x20,x0,0
    lw x21,688(x0)
    beq x21,x0,occ_292
    lw x22,708(x0)
    beq x22,x0,ne_293
    jal x0,occ_292
ne_293:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_292:
    lw x21,692(x0)
    beq x21,x0,occ_294
    lw x22,712(x0)
    beq x22,x0,ne_295
    jal x0,occ_294
ne_295:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_294:
    lw x21,696(x0)
    beq x21,x0,occ_296
    lw x22,716(x0)
    beq x22,x0,ne_297
    jal x0,occ_296
ne_297:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_296:
    lw x21,700(x0)
    beq x21,x0,occ_298
    lw x22,720(x0)
    beq x22,x0,ne_299
    jal x0,occ_298
ne_299:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_298:
    lw x21,704(x0)
    beq x21,x0,occ_300
    lw x22,724(x0)
    beq x22,x0,ne_301
    jal x0,occ_300
ne_301:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_300:
    addi x27,x0,0
    lw x24,808(x0)
    addi x25,x0,788
ck_302:
    beq x24,x0,ckd_305
    lw x21,0(x25)
    add x21,x21,x21
    add x21,x21,x21
    lw x22,708(x21)
    beq x22,x0,ne_306
    jal x0,ckn_303
ne_306:
    lw x26,688(x21)
    beq x26,x0,ckn_303
    lw x22,0(x26)
    and x23,x20,x22
    sub x20,x20,x23
    lw x22,4(x26)
    and x22,x22,x20
    beq x22,x0,ckn_303
    addi x27,x27,1
ckn_303:
    addi x25,x25,4
    addi x24,x24,-1
    jal x0,ck_302
ckf_304:
    addi x27,x0,0
ckd_305:
    sw x0,688(x1)
bk_291:
    sw x27,1016(x0)
    addi x27,x0,-1
    lw x6,992(x0)
    beq x6,x0,bk_307
    lw x7,996(x0)
    sub x8,x7,x0
    and x8,x8,x31
    beq x8,x0,ne_309
    jal x0,bkq_308
ne_309:
    lw x8,1000(x0)
    lw x5,688(x7)
    sw x8,688(x7)
bkq_308:
    sw x6,688(x1)
    addi x20,x0,0
    lw x21,688(x0)
    beq x21,x0,occ_310
    lw x22,708(x0)
    beq x22,x0,ne_311
    jal x0,occ_310
ne_311:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_310:
    lw x21,692(x0)
    beq x21,x0,occ_312
    lw x22,712(x0)
    beq x22,x0,ne_313
    jal x0,occ_312
ne_313:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_312:
    lw x21,696(x0)
    beq x21,x0,occ_314
    lw x22,716(x0)
    beq x22,x0,ne_315
    jal x0,occ_314
ne_315:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_314:
    lw x21,700(x0)
    beq x21,x0,occ_316
    lw x22,720(x0)
    beq x22,x0,ne_317
    jal x0,occ_316
ne_317:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_316:
    lw x21,704(x0)
    beq x21,x0,occ_318
    lw x22,724(x0)
    beq x22,x0,ne_319
    jal x0,occ_318
ne_319:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_318:
    addi x27,x0,0
    lw x24,808(x0)
    addi x25,x0,788
ck_320:
    beq x24,x0,ckd_323
    lw x21,0(x25)
    add x21,x21,x21
    add x21,x21,x21
    lw x22,708(x21)
    beq x22,x0,ne_324
    jal x0,ckn_321
ne_324:
    lw x26,688(x21)
    beq x26,x0,ckn_321
    lw x22,0(x26)
    and x23,x20,x22
    sub x20,x20,x23
    lw x22,4(x26)
    and x22,x22,x20
    beq x22,x0,ckn_321
    addi x27,x27,1
ckn_321:
    addi x25,x25,4
    addi x24,x24,-1
    jal x0,ck_320
ckf_322:
    addi x27,x0,0
ckd_323:
    sw x0,688(x1)
    lw x7,996(x0)
    sub x8,x7,x0
    and x8,x8,x31
    beq x8,x0,ne_326
    jal x0,bkr_325
ne_326:
    sw x5,688(x7)
bkr_325:
bk_307:
    sw x27,1020(x0)
    jal x0,search_done
search_fail:
    lw x1,988(x0)
    addi x27,x0,-1
    lw x6,1016(x0)
    beq x6,x0,bk_327
    sw x6,688(x1)
    addi x20,x0,0
    lw x21,688(x0)
    beq x21,x0,occ_328
    lw x22,708(x0)
    beq x22,x0,ne_329
    jal x0,occ_328
ne_329:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_328:
    lw x21,692(x0)
    beq x21,x0,occ_330
    lw x22,712(x0)
    beq x22,x0,ne_331
    jal x0,occ_330
ne_331:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_330:
    lw x21,696(x0)
    beq x21,x0,occ_332
    lw x22,716(x0)
    beq x22,x0,ne_333
    jal x0,occ_332
ne_333:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_332:
    lw x21,700(x0)
    beq x21,x0,occ_334
    lw x22,720(x0)
    beq x22,x0,ne_335
    jal x0,occ_334
ne_335:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_334:
    lw x21,704(x0)
    beq x21,x0,occ_336
    lw x22,724(x0)
    beq x22,x0,ne_337
    jal x0,occ_336
ne_337:
    lw x22,0(x21)
    and x23,x20,x22
    add x20,x20,x22
    sub x20,x20,x23
occ_336:
    addi x27,x0,0
    lw x24,808(x0)
    addi x25,x0,788
ck_338:
    beq x24,x0,ckd_341
    lw x21,0(x25)
    add x21,x21,x21
    add x21,x21,x21
    lw x22,708(x21)
    beq x22,x0,ne_342
    jal x0,ckn_339
ne_342:
    lw x26,688(x21)
    beq x26,x0,ckn_339
    lw x22,0(x26)
    and x23,x20,x22
    sub x20,x20,x23
    lw x22,4(x26)
    and x22,x22,x20
    beq x22,x0,ckn_339
    addi x27,x27,1
ckn_339:
    addi x25,x25,4
    addi x24,x24,-1
    jal x0,ck_338
ckf_340:
    addi x27,x0,0
ckd_341:
    sw x0,688(x1)
bk_327:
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
    beq x1,x3,ne_347
    jal x0,tw_343
ne_347:
    addi x9,x0,1
    beq x1,x2,tn_346
    addi x4,x0,0
    lw x11,1180(x0)
    addi x12,x0,64
    beq x11,x12,ev_348
    addi x12,x0,87
    sw x12,1184(x11)
    lw x12,216(x4)
    sw x12,1188(x11)
    addi x11,x11,8
    sw x11,1180(x0)
ev_348:
    jal x0,tn_346
tw_343:
    addi x3,x0,90
    beq x1,x3,ne_349
    jal x0,tz_344
ne_349:
    addi x9,x0,1
    beq x1,x2,tn_346
    addi x4,x0,0
    lw x11,1180(x0)
    addi x12,x0,64
    beq x11,x12,ev_350
    addi x12,x0,90
    sw x12,1184(x11)
    lw x12,216(x4)
    sw x12,1188(x11)
    addi x11,x11,8
    sw x11,1180(x0)
ev_350:
    jal x0,tn_346
tz_344:
    addi x3,x0,75
    beq x1,x3,ne_352
    jal x0,wt_351
ne_352:
    addi x10,x0,1
wt_351:
    addi x3,x0,72
    beq x1,x3,ne_354
    jal x0,wt_353
ne_354:
    addi x10,x0,1
wt_353:
    addi x3,x0,81
    beq x1,x3,ne_356
    jal x0,wt_355
ne_356:
    addi x10,x0,1
wt_355:
    addi x3,x0,84
    beq x1,x3,ne_358
    jal x0,wt_357
ne_358:
    addi x10,x0,1
wt_357:
tn_346:
    lw x1,752(x0)
    lw x2,772(x0)
    sw x1,772(x0)
    addi x3,x0,87
    beq x1,x3,ne_363
    jal x0,tw_359
ne_363:
    addi x9,x0,1
    beq x1,x2,tn_362
    addi x4,x0,4
    lw x11,1180(x0)
    addi x12,x0,64
    beq x11,x12,ev_364
    addi x12,x0,87
    sw x12,1184(x11)
    lw x12,216(x4)
    sw x12,1188(x11)
    addi x11,x11,8
    sw x11,1180(x0)
ev_364:
    jal x0,tn_362
tw_359:
    addi x3,x0,90
    beq x1,x3,ne_365
    jal x0,tz_360
ne_365:
    addi x9,x0,1
    beq x1,x2,tn_362
    addi x4,x0,4
    lw x11,1180(x0)
    addi x12,x0,64
    beq x11,x12,ev_366
    addi x12,x0,90
    sw x12,1184(x11)
    lw x12,216(x4)
    sw x12,1188(x11)
    addi x11,x11,8
    sw x11,1180(x0)
ev_366:
    jal x0,tn_362
tz_360:
    addi x3,x0,75
    beq x1,x3,ne_368
    jal x0,wt_367
ne_368:
    addi x10,x0,1
wt_367:
    addi x3,x0,72
    beq x1,x3,ne_370
    jal x0,wt_369
ne_370:
    addi x10,x0,1
wt_369:
    addi x3,x0,81
    beq x1,x3,ne_372
    jal x0,wt_371
ne_372:
    addi x10,x0,1
wt_371:
    addi x3,x0,84
    beq x1,x3,ne_374
    jal x0,wt_373
ne_374:
    addi x10,x0,1
wt_373:
tn_362:
    lw x1,756(x0)
    lw x2,776(x0)
    sw x1,776(x0)
    addi x3,x0,87
    beq x1,x3,ne_379
    jal x0,tw_375
ne_379:
    addi x9,x0,1
    beq x1,x2,tn_378
    addi x4,x0,8
    lw x11,1180(x0)
    addi x12,x0,64
    beq x11,x12,ev_380
    addi x12,x0,87
    sw x12,1184(x11)
    lw x12,216(x4)
    sw x12,1188(x11)
    addi x11,x11,8
    sw x11,1180(x0)
ev_380:
    jal x0,tn_378
tw_375:
    addi x3,x0,90
    beq x1,x3,ne_381
    jal x0,tz_376
ne_381:
    addi x9,x0,1
    beq x1,x2,tn_378
    addi x4,x0,8
    lw x11,1180(x0)
    addi x12,x0,64
    beq x11,x12,ev_382
    addi x12,x0,90
    sw x12,1184(x11)
    lw x12,216(x4)
    sw x12,1188(x11)
    addi x11,x11,8
    sw x11,1180(x0)
ev_382:
    jal x0,tn_378
tz_376:
    addi x3,x0,75
    beq x1,x3,ne_384
    jal x0,wt_383
ne_384:
    addi x10,x0,1
wt_383:
    addi x3,x0,72
    beq x1,x3,ne_386
    jal x0,wt_385
ne_386:
    addi x10,x0,1
wt_385:
    addi x3,x0,81
    beq x1,x3,ne_388
    jal x0,wt_387
ne_388:
    addi x10,x0,1
wt_387:
    addi x3,x0,84
    beq x1,x3,ne_390
    jal x0,wt_389
ne_390:
    addi x10,x0,1
wt_389:
tn_378:
    lw x1,760(x0)
    lw x2,780(x0)
    sw x1,780(x0)
    addi x3,x0,87
    beq x1,x3,ne_395
    jal x0,tw_391
ne_395:
    addi x9,x0,1
    beq x1,x2,tn_394
    addi x4,x0,12
    lw x11,1180(x0)
    addi x12,x0,64
    beq x11,x12,ev_396
    addi x12,x0,87
    sw x12,1184(x11)
    lw x12,216(x4)
    sw x12,1188(x11)
    addi x11,x11,8
    sw x11,1180(x0)
ev_396:
    jal x0,tn_394
tw_391:
    addi x3,x0,90
    beq x1,x3,ne_397
    jal x0,tz_392
ne_397:
    addi x9,x0,1
    beq x1,x2,tn_394
    addi x4,x0,12
    lw x11,1180(x0)
    addi x12,x0,64
    beq x11,x12,ev_398
    addi x12,x0,90
    sw x12,1184(x11)
    lw x12,216(x4)
    sw x12,1188(x11)
    addi x11,x11,8
    sw x11,1180(x0)
ev_398:
    jal x0,tn_394
tz_392:
    addi x3,x0,75
    beq x1,x3,ne_400
    jal x0,wt_399
ne_400:
    addi x10,x0,1
wt_399:
    addi x3,x0,72
    beq x1,x3,ne_402
    jal x0,wt_401
ne_402:
    addi x10,x0,1
wt_401:
    addi x3,x0,81
    beq x1,x3,ne_404
    jal x0,wt_403
ne_404:
    addi x10,x0,1
wt_403:
    addi x3,x0,84
    beq x1,x3,ne_406
    jal x0,wt_405
ne_406:
    addi x10,x0,1
wt_405:
tn_394:
    lw x1,764(x0)
    lw x2,784(x0)
    sw x1,784(x0)
    addi x3,x0,87
    beq x1,x3,ne_411
    jal x0,tw_407
ne_411:
    addi x9,x0,1
    beq x1,x2,tn_410
    addi x4,x0,16
    lw x11,1180(x0)
    addi x12,x0,64
    beq x11,x12,ev_412
    addi x12,x0,87
    sw x12,1184(x11)
    lw x12,216(x4)
    sw x12,1188(x11)
    addi x11,x11,8
    sw x11,1180(x0)
ev_412:
    jal x0,tn_410
tw_407:
    addi x3,x0,90
    beq x1,x3,ne_413
    jal x0,tz_408
ne_413:
    addi x9,x0,1
    beq x1,x2,tn_410
    addi x4,x0,16
    lw x11,1180(x0)
    addi x12,x0,64
    beq x11,x12,ev_414
    addi x12,x0,90
    sw x12,1184(x11)
    lw x12,216(x4)
    sw x12,1188(x11)
    addi x11,x11,8
    sw x11,1180(x0)
ev_414:
    jal x0,tn_410
tz_408:
    addi x3,x0,75
    beq x1,x3,ne_416
    jal x0,wt_415
ne_416:
    addi x10,x0,1
wt_415:
    addi x3,x0,72
    beq x1,x3,ne_418
    jal x0,wt_417
ne_418:
    addi x10,x0,1
wt_417:
    addi x3,x0,81
    beq x1,x3,ne_420
    jal x0,wt_419
ne_420:
    addi x10,x0,1
wt_419:
    addi x3,x0,84
    beq x1,x3,ne_422
    jal x0,wt_421
ne_422:
    addi x10,x0,1
wt_421:
tn_410:
    lw x1,984(x0)
    beq x1,x0,ne_424
    jal x0,bok_423
ne_424:
    addi x9,x0,1
bok_423:
    lw x1,828(x0)
    beq x1,x0,efl_425
    addi x9,x0,1
    addi x1,x1,-1
    sw x1,828(x0)
efl_425:
    sw x9,1036(x0)
    sw x10,1040(x0)
    lw x1,-2028(x0)
    sw x1,1032(x0)
# ---- 8) LED / HEX ----
    addi x1,x0,0
    beq x9,x0,le_426
    lw x1,8(x0)
le_426:
    sw x1,-960(x0)
    addi x1,x0,256
    beq x9,x0,le2_427
    addi x1,x0,0
le2_427:
    lw x2,832(x0)
    addi x3,x0,1
    sub x2,x3,x2
    sw x2,832(x0)
    beq x10,x0,le3_428
    beq x2,x0,le3_428
    addi x1,x1,254
le3_428:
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
    beq x2,x0,ne_431
    jal x0,ht_429
ne_431:
    lw x2,256(x1)
    sw x2,-1016(x0)
ht_429:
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
pc_432:
    sub x5,x1,x4
    and x5,x5,x31
    beq x5,x0,ne_435
    jal x0,pcd_433
ne_435:
    addi x1,x1,-100
    addi x3,x3,1
    jal x0,pc_432
pcd_433:
    sw x3,-1004(x0)
    add x6,x3,x0
    beq x3,x0,ne_436
    jal x0,pcb_434
ne_436:
    sw x16,-1004(x0)
pcb_434:
    addi x3,x0,0
    addi x4,x0,10
pc_437:
    sub x5,x1,x4
    and x5,x5,x31
    beq x5,x0,ne_440
    jal x0,pcd_438
ne_440:
    addi x1,x1,-10
    addi x3,x3,1
    jal x0,pc_437
pcd_438:
    sw x3,-1000(x0)
    add x7,x3,x6
    beq x7,x0,ne_441
    jal x0,pcb_439
ne_441:
    sw x16,-1000(x0)
pcb_439:
    sw x1,-996(x0)
# ---- 9) PC 시리얼 한 프레임 (대시보드 규격은 host/PROTOCOL.md) ----
txw_442:
    lw x1,-2024(x0)
    beq x1,x0,ne_443
    jal x0,txw_442
ne_443:
# M: 실제 적재 지도 25칸
    addi x13,x0,77
    sw x13,-948(x0)
    addi x12,x0,0
    addi x11,x0,46
    addi x14,x0,100
mc_444:
    sw x11,1080(x12)
    addi x12,x12,4
    beq x12,x14,ne_445
    jal x0,mc_444
ne_445:
    lw x1,688(x0)
    beq x1,x0,mm_446
    lw x2,708(x0)
    beq x2,x0,ne_447
    jal x0,mm_446
ne_447:
    lw x3,216(x0)
    lw x10,0(x1)
    addi x11,x0,1
    addi x12,x0,0
pt_448:
    and x14,x10,x11
    beq x14,x0,pts_449
    sw x3,1080(x12)
pts_449:
    add x11,x11,x11
    addi x12,x12,4
    addi x14,x0,100
    beq x12,x14,ne_450
    jal x0,pt_448
ne_450:
mm_446:
    lw x1,692(x0)
    beq x1,x0,mm_451
    lw x2,712(x0)
    beq x2,x0,ne_452
    jal x0,mm_451
ne_452:
    lw x3,220(x0)
    lw x10,0(x1)
    addi x11,x0,1
    addi x12,x0,0
pt_453:
    and x14,x10,x11
    beq x14,x0,pts_454
    sw x3,1080(x12)
pts_454:
    add x11,x11,x11
    addi x12,x12,4
    addi x14,x0,100
    beq x12,x14,ne_455
    jal x0,pt_453
ne_455:
mm_451:
    lw x1,696(x0)
    beq x1,x0,mm_456
    lw x2,716(x0)
    beq x2,x0,ne_457
    jal x0,mm_456
ne_457:
    lw x3,224(x0)
    lw x10,0(x1)
    addi x11,x0,1
    addi x12,x0,0
pt_458:
    and x14,x10,x11
    beq x14,x0,pts_459
    sw x3,1080(x12)
pts_459:
    add x11,x11,x11
    addi x12,x12,4
    addi x14,x0,100
    beq x12,x14,ne_460
    jal x0,pt_458
ne_460:
mm_456:
    lw x1,700(x0)
    beq x1,x0,mm_461
    lw x2,720(x0)
    beq x2,x0,ne_462
    jal x0,mm_461
ne_462:
    lw x3,228(x0)
    lw x10,0(x1)
    addi x11,x0,1
    addi x12,x0,0
pt_463:
    and x14,x10,x11
    beq x14,x0,pts_464
    sw x3,1080(x12)
pts_464:
    add x11,x11,x11
    addi x12,x12,4
    addi x14,x0,100
    beq x12,x14,ne_465
    jal x0,pt_463
ne_465:
mm_461:
    lw x1,704(x0)
    beq x1,x0,mm_466
    lw x2,724(x0)
    beq x2,x0,ne_467
    jal x0,mm_466
ne_467:
    lw x3,232(x0)
    lw x10,0(x1)
    addi x11,x0,1
    addi x12,x0,0
pt_468:
    and x14,x10,x11
    beq x14,x0,pts_469
    sw x3,1080(x12)
pts_469:
    add x11,x11,x11
    addi x12,x12,4
    addi x14,x0,100
    beq x12,x14,ne_470
    jal x0,pt_468
ne_470:
mm_466:
    addi x12,x0,0
    addi x14,x0,100
mp_471:
    lw x11,1080(x12)
    sw x11,-948(x0)
    addi x12,x12,4
    beq x12,x14,ne_472
    jal x0,mp_471
ne_472:
    addi x13,x0,10
    sw x13,-948(x0)
# R: 추천 배치 25칸 + 이동 수(0/1, - 없음, Z 불가). 옮길 화물은 소문자
    addi x13,x0,82
    sw x13,-948(x0)
    addi x12,x0,0
    addi x11,x0,46
    addi x14,x0,100
mc_473:
    sw x11,1080(x12)
    addi x12,x12,4
    beq x12,x14,ne_474
    jal x0,mc_473
ne_474:
    lw x1,992(x0)
    beq x1,x0,rr_475
    lw x2,988(x0)
    lw x3,216(x2)
    lw x10,0(x1)
    addi x11,x0,1
    addi x12,x0,0
pt_477:
    and x14,x10,x11
    beq x14,x0,pts_478
    sw x3,1080(x12)
pts_478:
    add x11,x11,x11
    addi x12,x12,4
    addi x14,x0,100
    beq x12,x14,ne_479
    jal x0,pt_477
ne_479:
    lw x2,996(x0)
    sub x4,x2,x0
    and x4,x4,x31
    beq x4,x0,ne_480
    jal x0,rr_475
ne_480:
    lw x1,1000(x0)
    lw x3,236(x2)
    lw x10,0(x1)
    addi x11,x0,1
    addi x12,x0,0
pt_481:
    and x14,x10,x11
    beq x14,x0,pts_482
    sw x3,1080(x12)
pts_482:
    add x11,x11,x11
    addi x12,x12,4
    addi x14,x0,100
    beq x12,x14,ne_483
    jal x0,pt_481
ne_483:
rr_475:
    lw x1,1080(x0)
    addi x12,x0,0
    addi x14,x0,100
rp_484:
    lw x11,1080(x12)
    sw x11,-948(x0)
    addi x12,x12,4
    beq x12,x14,ne_485
    jal x0,rp_484
ne_485:
    lw x1,1004(x0)
    addi x2,x0,45
    sub x3,x1,x0
    and x3,x3,x31
    beq x3,x0,ne_488
    jal x0,rmv_486
ne_488:
    addi x2,x0,90
    addi x3,x0,2
    beq x1,x3,rmv_486
    addi x2,x1,48
rmv_486:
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
    beq x3,x0,ne_490
    jal x0,st_489
ne_490:
    lw x2,216(x1)
st_489:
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
op_491:
    beq x3,x2,opd_492
    lw x4,788(x3)
    add x4,x4,x4
    add x4,x4,x4
    lw x4,216(x4)
    sw x4,-948(x0)
    addi x3,x3,4
    jal x0,op_491
opd_492:
    addi x13,x0,10
    sw x13,-948(x0)
# V: 탐색 후보 수, 걸린 사이클, 막히는 화물 수(공간만), 막히는 화물 수(최적)
    addi x13,x0,86
    sw x13,-948(x0)
    lw x1,1008(x0)
    addi x17,x0,12
    addi x18,x0,0
pd_493:
    lw x16,0(x17)
    beq x16,x0,pdd_495
    addi x15,x0,0
pds_497:
    sub x14,x1,x16
    and x14,x14,x31
    beq x14,x0,ne_498
    jal x0,pdo_494
ne_498:
    sub x1,x1,x16
    addi x15,x15,1
    jal x0,pds_497
pdo_494:
    beq x15,x0,pd1_499
    addi x18,x0,1
pd1_499:
    addi x14,x0,1
    beq x16,x14,pd2_500
    beq x18,x0,pdn_496
pd2_500:
    addi x15,x15,48
    sw x15,-948(x0)
pdn_496:
    addi x17,x17,4
    jal x0,pd_493
pdd_495:
    addi x13,x0,32
    sw x13,-948(x0)
    lw x1,1032(x0)
    lw x2,1028(x0)
    sub x1,x1,x2
    addi x17,x0,12
    addi x18,x0,0
pd_501:
    lw x16,0(x17)
    beq x16,x0,pdd_503
    addi x15,x0,0
pds_505:
    sub x14,x1,x16
    and x14,x14,x31
    beq x14,x0,ne_506
    jal x0,pdo_502
ne_506:
    sub x1,x1,x16
    addi x15,x15,1
    jal x0,pds_505
pdo_502:
    beq x15,x0,pd1_507
    addi x18,x0,1
pd1_507:
    addi x14,x0,1
    beq x16,x14,pd2_508
    beq x18,x0,pdn_504
pd2_508:
    addi x15,x15,48
    sw x15,-948(x0)
pdn_504:
    addi x17,x17,4
    jal x0,pd_501
pdd_503:
    addi x13,x0,32
    sw x13,-948(x0)
    lw x1,1016(x0)
    sub x2,x1,x0
    and x2,x2,x31
    beq x2,x0,ne_511
    jal x0,vb_509
ne_511:
    addi x17,x0,12
    addi x18,x0,0
pd_512:
    lw x16,0(x17)
    beq x16,x0,pdd_514
    addi x15,x0,0
pds_516:
    sub x14,x1,x16
    and x14,x14,x31
    beq x14,x0,ne_517
    jal x0,pdo_513
ne_517:
    sub x1,x1,x16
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
    jal x0,vb2_510
vb_509:
    addi x13,x0,45
    sw x13,-948(x0)
vb2_510:
    addi x13,x0,32
    sw x13,-948(x0)
    lw x1,1020(x0)
    sub x2,x1,x0
    and x2,x2,x31
    beq x2,x0,ne_522
    jal x0,vb_520
ne_522:
    addi x17,x0,12
    addi x18,x0,0
pd_523:
    lw x16,0(x17)
    beq x16,x0,pdd_525
    addi x15,x0,0
pds_527:
    sub x14,x1,x16
    and x14,x14,x31
    beq x14,x0,ne_528
    jal x0,pdo_524
ne_528:
    sub x1,x1,x16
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
    jal x0,vb2_521
vb_520:
    addi x13,x0,45
    sw x13,-948(x0)
vb2_521:
    addi x13,x0,10
    sw x13,-948(x0)
# T: 태그 원좌표 id,x,y; (보정용)
    addi x13,x0,84
    sw x13,-948(x0)
    lw x2,-2044(x0)
    addi x3,x0,-1792
tp_531:
    beq x2,x0,tpd_532
    lw x4,0(x3)
    addi x17,x0,12
    addi x18,x0,0
pd_533:
    lw x16,0(x17)
    beq x16,x0,pdd_535
    addi x15,x0,0
pds_537:
    sub x14,x4,x16
    and x14,x14,x31
    beq x14,x0,ne_538
    jal x0,pdo_534
ne_538:
    sub x4,x4,x16
    addi x15,x15,1
    jal x0,pds_537
pdo_534:
    beq x15,x0,pd1_539
    addi x18,x0,1
pd1_539:
    addi x14,x0,1
    beq x16,x14,pd2_540
    beq x18,x0,pdn_536
pd2_540:
    addi x15,x15,48
    sw x15,-948(x0)
pdn_536:
    addi x17,x17,4
    jal x0,pd_533
pdd_535:
    addi x13,x0,44
    sw x13,-948(x0)
    lw x4,4(x3)
    addi x17,x0,12
    addi x18,x0,0
pd_541:
    lw x16,0(x17)
    beq x16,x0,pdd_543
    addi x15,x0,0
pds_545:
    sub x14,x4,x16
    and x14,x14,x31
    beq x14,x0,ne_546
    jal x0,pdo_542
ne_546:
    sub x4,x4,x16
    addi x15,x15,1
    jal x0,pds_545
pdo_542:
    beq x15,x0,pd1_547
    addi x18,x0,1
pd1_547:
    addi x14,x0,1
    beq x16,x14,pd2_548
    beq x18,x0,pdn_544
pd2_548:
    addi x15,x15,48
    sw x15,-948(x0)
pdn_544:
    addi x17,x17,4
    jal x0,pd_541
pdd_543:
    addi x13,x0,44
    sw x13,-948(x0)
    lw x4,8(x3)
    addi x17,x0,12
    addi x18,x0,0
pd_549:
    lw x16,0(x17)
    beq x16,x0,pdd_551
    addi x15,x0,0
pds_553:
    sub x14,x4,x16
    and x14,x14,x31
    beq x14,x0,ne_554
    jal x0,pdo_550
ne_554:
    sub x4,x4,x16
    addi x15,x15,1
    jal x0,pds_553
pdo_550:
    beq x15,x0,pd1_555
    addi x18,x0,1
pd1_555:
    addi x14,x0,1
    beq x16,x14,pd2_556
    beq x18,x0,pdn_552
pd2_556:
    addi x15,x15,48
    sw x15,-948(x0)
pdn_552:
    addi x17,x17,4
    jal x0,pd_549
pdd_551:
    addi x13,x0,59
    sw x13,-948(x0)
    addi x3,x3,16
    addi x2,x2,-1
    jal x0,tp_531
tpd_532:
    addi x13,x0,10
    sw x13,-948(x0)
# E: 이번 프레임 이벤트 (코드 + 화물 글자)
    addi x2,x0,0
    lw x3,1180(x0)
ep_557:
    beq x2,x3,epd_558
    addi x13,x0,69
    sw x13,-948(x0)
    lw x4,1184(x2)
    sw x4,-948(x0)
    lw x4,1188(x2)
    beq x4,x0,epn_559
    sw x4,-948(x0)
epn_559:
    addi x13,x0,10
    sw x13,-948(x0)
    addi x2,x2,8
    jal x0,ep_557
epd_558:
    jal x0,wait
