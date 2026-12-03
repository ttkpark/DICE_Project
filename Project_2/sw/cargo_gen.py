#!/usr/bin/env python3
"""cargo_gen.py - CARGO FIT RISC-V 프로그램(sw/cargo.s)과 DMEM 표(cargo_data.hex) 생성기.

RISC-V(P1 CORE)는 add sub and addi lw sw beq jal 8개 명령만 안다. jalr 이 없어 서브루틴 대신
파이썬 함수로 같은 코드를 펼쳐 쓴다(매크로). 판단은 전부 생성된 RISC-V 코드가 실행 중에 한다.
이 스크립트가 미리 만드는 것은 "형태·위치·회전별 점유 마스크와 하차 경로 마스크" 표뿐이다
(설계안의 'ROM 테이블 사전 계산'). 정답(어디에 놓을지)은 표에 없다.

    python sw/cargo_gen.py          # sw/cargo.s, fpga/cargo.hex, fpga/cargo_data.hex 생성
"""
import re
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent.parent / "Project_1/Project1_R1p7_Update_20261112/tools"))
import rv32i_assembler as asm  # noqa: E402

# ============ 설정: 실물에 맞춰 여기만 고친다 ============
N = 5                     # 화물칸 5x5, 칸 번호 = 열 + 5*행 (행 0 = 화면 위)
DOOR = "right"            # 하차 문 방향: "right" = 확인대 쪽(바닥 PDF), "left" = 반대쪽
K_DEBOUNCE = 2            # 같은 위치가 K 프레임 연속일 때 확정
U_FRAMES = 25             # 실린 화물의 태그가 이만큼(약 5초) 연속으로 안 보여야 "미확인" 표시
# HuskyLens 화면 좌표(320x240) 보정값. 카메라 설치 후 대시보드 T 줄(태그 원좌표)을 보고 고친다.
XB = [52, 80, 109, 138, 167, 196]   # 화물칸 열 경계 x (12-01 실측: 칸0 (63,52) 칸4 (175,41) 칸20 (69,168) 칸24 (188,156), 한 칸 약 29 px)
XPAD = 285                        # 확인대 오른쪽 끝 x (196 + 3칸, 계산값)
YB = [32, 61, 90, 119, 148, 177]    # 행 경계 y
PB = [XB[-1] + (XPAD - XB[-1]) * k // 3 for k in range(4)]  # 확인대 열 경계
# 카메라 방향: 화면 x 가 열(왼쪽 화물칸 -> 오른쪽 확인대), y 가 행이 되도록 맞춘다
SWAP_XY = False           # True 면 화면 x, y 를 바꿔 읽음 (카메라가 90도 돌아감)
FLIP_X = False            # True 면 열 방향 좌표를 뒤집음
FLIP_Y = False            # True 면 행 방향 좌표를 뒤집음
# 이름, 태그 ID, 모양, 놓는 선호.  모양: '1' = 첫 태그 칸, '2' = 둘째 태그 칸, '#' = 몸
#   태그 2개 화물은 두 태그의 상대 위치로 4방향 회전을 인식한다.
#   '1' 이 없는 2x2 는 태그가 정중앙(격자 교차점)에 있다 -> 돌려 놓아도 같은 자리.
#   선호 "door" = 문 가까이(먼저 내릴 화물), "deep" = 안쪽(나중에 내릴 화물)
PKGS = [
    ("C", [1],    ["##", "##"],                "door"),
    ("X", [2, 3], ["1##", "..#", "..2"],       "door"),
    ("A", [4, 6], ["1#2"],                     "deep"),
    ("B", [5, 7], ["1#", ".#", ".2"],          "deep"),
    ("P", [8],    ["##", "##"],                "door"),
]
ORDER = "CXAB"            # 기본 배송 순서 (PC 가 J 줄로 배송 리스트를 보내면 실행 중에 바뀜)
PICKUP = "P"              # 배송 중 픽업 화물 (기본: 현재 배송 대상 바로 뒤에 끼움, J 줄의 PINS 로 위치 지정)
# ========================================================

NAMES = "".join(p[0] for p in PKGS)
NP = len(PKGS)
PI = NAMES.index(PICKUP)
ROT2 = [i for i, p in enumerate(PKGS) if len(p[1]) == 2]
assert sum(len(p[1]) for p in PKGS) <= 8, "HuskyLens 표는 태그 8개까지"


# ---------------- 배치 표 ----------------
def parse(shape):
    cells, tags = [], {}
    for r, row in enumerate(shape):
        for c, ch in enumerate(row):
            if ch in "#12":
                cells.append((r, c))
            if ch in "12":
                tags[ch] = (r, c)
    centered = "1" not in tags
    if centered:
        assert shape == ["##", "##"], "중앙 태그는 2x2 만"
    ar, ac = (0, 0) if centered else tags["1"]
    offs = [(r - ar, c - ac) for r, c in cells]
    second = (tags["2"][0] - ar, tags["2"][1] - ac) if "2" in tags else None
    return offs, second, centered


def rot90(v):            # 화면 좌표(행 아래, 열 오른쪽)에서 시계 방향 90도
    return (v[1], -v[0])


def path_cells(cells):
    out = set()
    for r, c in cells:
        rng = range(c + 1, N) if DOOR == "right" else range(0, c)
        out |= {(r, c2) for c2 in rng}
    return out - set(cells)


def mask(cells):
    return sum(1 << (r * N + c) for r, c in cells)


def placements(pi):
    """화물 pi 의 모든 (회전, 태그 칸) 배치. 선호 순서로 정렬. 각 항목 dict."""
    name, ids, shape, pref = PKGS[pi]
    offs, second, _ = parse(shape)
    nrot = 4 if second else 1
    out = []
    for rot in range(nrot):
        o = offs
        for _ in range(rot):
            o = [rot90(v) for v in o]
        for ar in range(N):
            for ac in range(N):
                cells = [(ar + dr, ac + dc) for dr, dc in o]
                if all(0 <= r < N and 0 <= c < N for r, c in cells):
                    out.append(dict(rot=rot, r=ar, c=ac, cells=cells,
                                    mask=mask(cells), path=mask(path_cells(cells))))
    door_col = N - 1 if DOOR == "right" else 0

    def dist_door(p):
        return [abs(door_col - c) for _, c in p["cells"]]

    if pref == "door":
        out.sort(key=lambda p: (min(dist_door(p)), sum(dist_door(p)), min(r for r, _ in p["cells"]), p["rot"]))
    else:
        out.sort(key=lambda p: (-min(dist_door(p)), -sum(dist_door(p)), min(r for r, _ in p["cells"]), p["rot"]))
    return out, second, nrot


PL = [placements(i) for i in range(NP)]


# ---------------- DMEM 배치 ----------------
class Mem:
    def __init__(self):
        self.words = [0] * 2048
        self.sym = {}
        self.top = 0

    def alloc(self, name, n=1, init=None):
        self.sym[name] = self.top
        if init is not None:
            for i, v in enumerate(init):
                self.words[self.top // 4 + i] = v & 0xFFFFFFFF
        self.top += 4 * n
        return self.sym[name]


M = Mem()
S = M.sym
M.alloc("NULL")                                  # 주소 0 은 '없음'으로 쓰므로 비워 둠
M.alloc("C_SIGN", 1, [0x80000000])
M.alloc("C_LEDALL", 1, [0x3FFFF])
M.alloc("POW10", 11, [10 ** k for k in range(9, -1, -1)] + [0])
# 경계 표: [y 0..5, x 0..5]. QB = 칸 경계(태그가 칸 가운데), QC = 칸 가운데 경계(태그가 교차점: 중앙 태그)
XM = [(XB[k] + XB[k + 1]) // 2 for k in range(5)]
YM = [(YB[k] + YB[k + 1]) // 2 for k in range(5)]
M.alloc("QB", 12, YB + XB)
M.alloc("QC", 12, YM + [YB[5]] + XM + [XB[5]])
M.alloc("CALX", 3, [XPAD, PB[1], PB[2]])        # 확인대 오른쪽 끝, 열 경계 2개 (K 줄로 주고받기만, 판정은 XB5 기준)
NCAL = 27                                       # QB + QC + CALX: PC 보정값(cal_rx)이 통째로 덮어씀
assert M.sym["CALX"] + 12 - M.sym["QB"] == 4 * NCAL
M.alloc("QSEL", NP, [M.sym["QC"] if parse(p[2])[2] else M.sym["QB"] for p in PKGS])
M.alloc("TWO", NP, [int(len(p[1]) == 2) for p in PKGS])
assert all(parse(p[2])[2] for p in PKGS if len(p[1]) == 1), "태그 1개 화물은 2x2 가운데 태그(확인대 문턱 계산이 QC 표를 씀)"
M.alloc("ROTBASE", NP)
M.alloc("LETTER", NP, [ord(p[0]) for p in PKGS])
M.alloc("LOWER", NP, [ord(p[0].lower()) for p in PKGS])
M.alloc("TAGID", NP, [p[1][0] for p in PKGS])
idpkg = [0] * 16
for i, p in enumerate(PKGS):
    idpkg[p[1][0]] = i + 1
    if len(p[1]) == 2:
        idpkg[p[1][1]] = 16 + i
M.alloc("IDPKG", 16, idpkg)
M.alloc("MODECH", 4, [ord(c) for c in "LDQF"])
M.alloc("PCT", 48, [(d * 100 // n if n else 0) if d <= n else 0 for n in range(6) for d in range(8)])
M.alloc("ANCHBASE", NP)
M.alloc("PLBASE", NP)
M.alloc("PLCNT", NP, [len(pl[0]) for pl in PL])
# 배송 리스트 (J 줄로 덮어씀, 지우지 않으므로 KEY0·SW0 리셋 뒤에도 유지). host/PROTOCOL.md 「J」
M.alloc("JOBN", 1, [len(ORDER)])                 # 출발 때 실린 화물 수 = ORDER 앞부분 길이
M.alloc("JOBO", NP, [NAMES.index(c) for c in ORDER])
M.alloc("PINS", 1, [0])                          # 픽업 P 를 끼울 ORDER 위치, 0 = 현재 배송 대상 바로 뒤
M.alloc("PALLOW", 1, [1])                        # 1 = 배송 중 P 픽업 받음, 0 = 이번 배송에 픽업 없음
M.alloc("PSTOP", 1, [1])                         # 경유지 픽업: 인계 수가 이 값이 되면 보드가 스스로 픽업 대기, 0 = 안 함. 기본 1 = 시연(C 인계 뒤 경유지에서 P)
NJOB = 9                                         # J 줄에서 쓰는 값 수: n, 순서 5, PINS, PALLOW, PSTOP
# ---- 실행 중 상태 (프로그램 시작 때 0 으로 지움) ----
STATE0 = M.top
for name, n in [("OBS", NP), ("CAND", NP), ("CNT", NP), ("CONF", NP), ("PLACE", NP), ("DELIV", NP),
                ("INJOB", NP), ("STATE", NP), ("PREV", NP), ("ORDER", NP), ("ORDN", 1), ("MODE", 1),
                ("LASTSEQ", 1), ("LASTK1", 1), ("LASTK2", 1), ("ERRFLASH", 1), ("BLINK", 1),
                ("T1F", NP), ("T1R", NP), ("T1C", NP), ("T1CELL", NP), ("T2F", NP), ("T2R", NP), ("T2C", NP),
                ("TP", 1), ("TI", 1), ("BOARDOK", 1), ("NPEND", 1), ("RREC", 1), ("RQ", 1), ("RQREC", 1),
                ("RMV", 1), ("CANDS", 1), ("BEST", 1), ("BS", 1), ("BO", 1), ("DCOUNT", 1),
                ("CYC0", 1), ("CYC1", 1), ("ERR", 1), ("WAITF", 1), ("OCCWO", 1), ("OCC2", 1),
                ("MISS", NP), ("LASTNZ", NP), ("BADO", NP), ("HOLD", 1), ("QAGE", 1), ("QCANCELED", 1), ("PFORCED", 1), ("POLD", 1),
                ("LASTCAL", 1), ("CALACK", 1), ("CAMFAULT", 1), ("TAGCOUNT", 1), ("TAGBUF", 32), ("MAPBUF", 25), ("EVN", 1), ("EVBUF", 16)]:
    M.alloc(name, n)
STATE1 = M.top
assert M.top < 0x600, hex(M.top)
M.top = 0x600
for i in range(NP):                              # 배치 기록: mask, path, 태그 행, 태그 열 (16 B)
    recs, second, nrot = PL[i]
    M.words[S["PLBASE"] // 4 + i] = M.top
    for p in recs:
        p["addr"] = M.top
        M.alloc(f"REC{i}_{p['addr']}", 4, [p["mask"], p["path"], p["r"], p["c"]])
for i in range(NP):                              # 인식 표: (회전*25 + 태그 칸) -> 기록 주소, 0 = 칸 밖
    recs, second, nrot = PL[i]
    base = M.alloc(f"ANCH{i}", 25 * nrot)
    M.words[S["ANCHBASE"] // 4 + i] = base
    for p in recs:
        M.words[base // 4 + p["rot"] * 25 + p["r"] * N + p["c"]] = p["addr"]
for i in ROT2:                                   # 회전 표: (dr+2)*5 + (dc+2) -> 회전*100 + 1, 0 = 모양과 안 맞음
    _, v, _ = parse(PKGS[i][2])
    base = M.alloc(f"ROT{i}", 25)
    M.words[S["ROTBASE"] // 4 + i] = base
    for rot in range(4):
        dr, dc = v
        assert abs(dr) <= 2 and abs(dc) <= 2, "둘째 태그는 첫 태그에서 2칸 이내"
        M.words[base // 4 + (dr + 2) * 5 + (dc + 2)] = rot * 100 + 1
        v = rot90(v)
assert M.top <= 8192, hex(M.top)

MMIO = dict(SEQ=-2048, COUNT=-2044, ERRH=-2040, KEY1=-2036, KEY2=-2032, CYCLE=-2028, TXCNT=-2024, CALSEQ=-2020, CALHDR=-2016, CAL=-1664,
            BLK=-1792, HEX=-1024, LEDR=-960, LEDG=-956, TXD=-948)


# ---------------- 어셈블리 매크로 ----------------
A = []          # (kind, text): kind 'i' 명령, 'l' 라벨, 'c' 주석
_n = [0]


def L(tag="L"):
    _n[0] += 1
    return f"{tag}_{_n[0]}"


def e(s):
    A.append(("i", s))


def lab(name):
    A.append(("l", name))


def com(s):
    A.append(("c", s))


def j(l):
    e(f"jal x0,{l}")


def beq(a, b, l):
    e(f"beq {a},{b},{l}")


def bne(a, b, l):
    s = L("ne")
    beq(a, b, s)
    j(l)
    lab(s)


def li(rd, v):
    assert -2048 <= v < 2048, v
    e(f"addi {rd},x0,{v}")


def lw(rd, sym, base="x0", off=0):
    a = (S[sym] if isinstance(sym, str) and sym in S else MMIO[sym] if isinstance(sym, str) else sym) + off
    e(f"lw {rd},{a}({base})")


def sw(rs, sym, base="x0", off=0):
    a = (S[sym] if isinstance(sym, str) and sym in S else MMIO[sym] if isinstance(sym, str) else sym) + off
    e(f"sw {rs},{a}({base})")


def blt(a, b, l, t):       # 부호 있는 a < b (x31 = 0x80000000)
    e(f"sub {t},{a},{b}")
    e(f"and {t},{t},x31")
    bne(t, "x0", l)


def bge(a, b, l, t):
    e(f"sub {t},{a},{b}")
    e(f"and {t},{t},x31")
    beq(t, "x0", l)


def or_(rd, a, b, t):      # a | b = a + b - (a & b)
    e(f"and {t},{a},{b}")
    e(f"add {rd},{a},{b}")
    e(f"sub {rd},{rd},{t}")


def andn(rd, a, b, t):     # a & ~b = a - (a & b)
    e(f"and {t},{a},{b}")
    e(f"sub {rd},{a},{t}")


def mul4(rd, r):
    e(f"add {rd},{r},{r}")
    e(f"add {rd},{rd},{rd}")


def putc_imm(ch, t="x13"):
    li(t, ord(ch))
    sw(t, "TXD")


def putc(r):
    sw(r, "TXD")


def puts(s, t="x13"):
    for ch in s:
        putc_imm(ch, t)


def abs_into(rd, t):       # rd = |rd|
    s = L("abs")
    e(f"and {t},{rd},x31")
    beq(t, "x0", s)
    e(f"sub {rd},x0,{rd}")
    lab(s)


def event(code, preg4=None):
    """이벤트 하나를 EVBUF 에 쌓음 (최대 8). preg4 = 화물 번호*4 가 든 레지스터. x11, x12 사용."""
    s = L("ev")
    lw("x11", "EVN")
    li("x12", 64)
    beq("x11", "x12", s)
    li("x12", ord(code))
    sw("x12", "EVBUF", "x11")
    if preg4:
        lw("x12", "LETTER", preg4)
    else:
        li("x12", 0)
    sw("x12", "EVBUF", "x11", 4)
    e("addi x11,x11,8")
    sw("x11", "EVN")
    lab(s)


def occ_into(rd="x16", overlap=None):
    """배송 안 끝난 화물의 점유 마스크. overlap이 있으면 첫 중첩에서 분기."""
    li(rd, 0)
    for p in range(NP):
        s = L("occ")
        lw("x21", "PLACE", off=4 * p)
        beq("x21", "x0", s)
        lw("x22", "DELIV", off=4 * p)
        bne("x22", "x0", s)
        lw("x22", "NULL", "x21")
        if overlap is not None:
            e(f"and x23,{rd},x22")
            bne("x23", "x0", overlap)
        or_(rd, rd, "x22", "x23")
        lab(s)


def check(count=False):
    """순차 하차 검증: PLACE/ORDER 대로 배송 순서마다 하차 경로 AND 나머지 점유 == 0 이면 가상 제거.
    결과 x27 = 1 통과 / 0 실패. count=True 이면 x27 = 막힌 화물 수(막혀도 계속). x20..x27 사용."""
    loop, nxt, fail, done = L("ck"), L("ckn"), L("ckf"), L("ckd")
    li("x27", 0 if count else 1)
    occ_into("x20", overlap=None if count else fail)
    lw("x24", "ORDN")
    li("x25", S["ORDER"])
    lab(loop)
    beq("x24", "x0", done)
    lw("x21", "NULL", "x25")
    mul4("x21", "x21")
    lw("x22", "DELIV", "x21")
    bne("x22", "x0", nxt)
    lw("x26", "PLACE", "x21")
    beq("x26", "x0", nxt)
    lw("x22", "NULL", "x26")
    andn("x20", "x20", "x22", "x23")
    lw("x22", "NULL", "x26", 4)
    e("and x22,x22,x20")
    if count:
        beq("x22", "x0", nxt)
        e("addi x27,x27,1")
    else:
        bne("x22", "x0", fail)
    lab(nxt)
    e("addi x25,x25,4")
    e("addi x24,x24,-1")
    j(loop)
    lab(fail)
    li("x27", 0)
    lab(done)


def printdec(v):
    """레지스터 v 의 값(0..2^31-1)을 10진으로 출력. v, x14..x18 사용."""
    loop, out, done, nopr, sub_ = L("pd"), L("pdo"), L("pdd"), L("pdn"), L("pds")
    li("x17", S["POW10"])
    li("x18", 0)
    lab(loop)
    lw("x16", "NULL", "x17")
    beq("x16", "x0", done)
    li("x15", 0)
    lab(sub_)
    blt(v, "x16", out, "x14")
    e(f"sub {v},{v},x16")
    e("addi x15,x15,1")
    j(sub_)
    lab(out)
    s1 = L("pd1")
    beq("x15", "x0", s1)
    li("x18", 1)
    lab(s1)
    li("x14", 1)
    s2 = L("pd2")
    beq("x16", "x14", s2)
    beq("x18", "x0", nopr)
    lab(s2)
    e("addi x15,x15,48")
    putc("x15")
    lab(nopr)
    e("addi x17,x17,4")
    j(loop)
    lab(done)


def paint(rec, letter):
    """MAPBUF 의 rec 마스크 칸에 letter 글자. x10..x12, x14 사용."""
    loop, skip = L("pt"), L("pts")
    lw("x10", "NULL", rec)
    li("x11", 1)
    li("x12", 0)
    lab(loop)
    e("and x14,x10,x11")
    beq("x14", "x0", skip)
    sw(letter, "MAPBUF", "x12")
    lab(skip)
    e("add x11,x11,x11")
    e("addi x12,x12,4")
    li("x14", 4 * N * N)
    bne("x12", "x14", loop)


def map_clear():
    loop = L("mc")
    li("x12", 0)
    li("x11", ord("."))
    li("x14", 4 * N * N)
    lab(loop)
    sw("x11", "MAPBUF", "x12")
    e("addi x12,x12,4")
    bne("x12", "x14", loop)


def map_print():
    loop = L("mp")
    li("x12", 0)
    li("x14", 4 * N * N)
    lab(loop)
    lw("x11", "MAPBUF", "x12")
    putc("x11")
    e("addi x12,x12,4")
    bne("x12", "x14", loop)
    putc_imm("\n")


def find_target():
    """TP = 순서상 첫 미배송 화물 번호*4 (-1 없음), TI = ORDER 안 위치(바이트)."""
    loop, found, done = L("ft"), L("ftf"), L("ftd")
    li("x1", -1)
    sw("x1", "TP")
    li("x2", 0)
    lw("x3", "ORDN")
    mul4("x3", "x3")
    lab(loop)
    beq("x2", "x3", done)
    lw("x4", "ORDER", "x2")
    mul4("x4", "x4")
    lw("x5", "DELIV", "x4")
    beq("x5", "x0", found)
    e("addi x2,x2,4")
    j(loop)
    lab(found)
    sw("x4", "TP")
    sw("x2", "TI")
    lab(done)


def board_check():
    """BOARDOK = 순차 하차 가능 그리고 넘어간 화물(BADO) 없음 -> 출발·픽업 완료 조건."""
    s = L("bc")
    check()
    for p in range(NP):
        lw("x20", "BADO", off=4 * p)
        bne("x20", "x0", s)
    j(s + "k")
    lab(s)
    li("x27", 0)
    lab(s + "k")
    sw("x27", "BOARDOK")


def check_loaded(report=False):
    """아직 배송할 화물 전체가 최신 관측과 확정 위치에서 일치하는지 검사. x9=미확인 건수."""
    loop, missing, next_, done = L("cl"), L("clm"), L("cln"), L("cld")
    li("x9", 0)
    li("x2", 0)
    lw("x3", "ORDN")
    mul4("x3", "x3")
    lab(loop)
    beq("x2", "x3", done)
    lw("x4", "ORDER", "x2")
    mul4("x4", "x4")
    lw("x5", "DELIV", "x4")
    bne("x5", "x0", next_)
    lw("x5", "PLACE", "x4")
    beq("x5", "x0", missing)
    lw("x6", "CONF", "x4")
    bne("x6", "x5", missing)
    lw("x6", "OBS", "x4")
    beq("x6", "x5", next_)
    lab(missing)
    e("addi x9,x9,1")
    if report:
        event("M", "x4")
    else:
        j(done)
    lab(next_)
    e("addi x2,x2,4")
    j(loop)
    lab(done)


# ================= 프로그램 =================
com("cargo.s - CARGO FIT 엔진 (cargo_gen.py 가 만든 파일, 직접 고치지 말 것)")
com("P1 CORE 8개 명령만: add sub and addi lw sw beq jal")
lab("start")
lw("x31", "C_SIGN")
loop = L("clr")
li("x1", STATE0)
li("x2", STATE1)
lab(loop)
sw("x0", "NULL", "x1")
e("addi x1,x1,4")
bne("x1", "x2", loop)
com("배송 리스트(JOBN, JOBO) -> 배송 순서 ORDER, 이번 배송 화물 INJOB")
for i in range(NP):
    lw("x1", "JOBO", off=4 * i)
    sw("x1", "ORDER", off=4 * i)
_lp, _ld = L("job"), L("jobd")
li("x2", 0)
lw("x3", "JOBN")
mul4("x3", "x3")
li("x6", 1)
lab(_lp)
beq("x2", "x3", _ld)
lw("x4", "ORDER", "x2")
mul4("x4", "x4")
sw("x6", "INJOB", "x4")
e("addi x2,x2,4")
j(_lp)
lab(_ld)
lw("x1", "JOBN")
sw("x1", "ORDN")
lw("x1", "CALSEQ")                # 이미 받은 PC 값은 다시 적용하지 않음 (J 로 다시 시작했을 때 반복 방지)
sw("x1", "LASTCAL")
lw("x1", "SEQ")
sw("x1", "LASTSEQ")
lw("x1", "KEY1")
sw("x1", "LASTK1")
lw("x1", "KEY2")
sw("x1", "LASTK2")
_tw = L("btw")
lab(_tw)
lw("x1", "TXCNT")
bne("x1", "x0", _tw)
puts("ICARGO FIT\n")              # 부팅 줄: RISC-V 가 돌기 시작했다는 표시
com("J: 지금 배송 리스트 (순서 글자, P 끼울 위치, 픽업 허용)")
putc_imm("J")
_lp, _ld = L("jp"), L("jpd")
li("x2", 0)
lab(_lp)
beq("x2", "x3", _ld)
lw("x4", "ORDER", "x2")
mul4("x4", "x4")
lw("x5", "LETTER", "x4")
putc("x5")
e("addi x2,x2,4")
j(_lp)
lab(_ld)
putc_imm(",")
lw("x4", "PINS")
e("addi x4,x4,48")
putc("x4")
lw("x4", "PALLOW")
e("addi x4,x4,48")
putc("x4")
lw("x4", "PSTOP")
e("addi x4,x4,48")
putc("x4")
putc_imm("\n")
li("x1", 1)
sw("x1", "CALACK")                # 첫 프레임에 지금 보정값(K 줄)을 한 번 알림

lab("wait")
lw("x1", "ERRH")
com("카메라 오류 때 배치는 보존하고 관측 확정과 버튼 입력을 다시 시작")
beq("x1", "x0", "wait_frame")
lw("x2", "CAMFAULT")
bne("x2", "x0", "wait")
sw("x1", "CAMFAULT")
for p in range(NP):
    sw("x0", "CAND", off=4 * p)
    sw("x0", "CONF", off=4 * p)
    sw("x0", "CNT", off=4 * p)
lw("x1", "C_LEDALL")
sw("x1", "LEDR")
sw("x0", "LEDG")
puts("X\n")
j("wait")

lab("wait_frame")
lw("x1", "SEQ")
lw("x2", "LASTSEQ")
beq("x1", "x2", "wait")
com("시퀀스가 일정한 스냅샷만 사용. 판정과 원좌표 출력이 같은 프레임을 읽음.")
lw("x4", "COUNT")
sw("x4", "TAGCOUNT")
li("x5", S["TAGBUF"])
li("x6", MMIO["BLK"])
lab("snapshot")
beq("x4", "x0", "snapshot_done")
for off in (0, 4, 8):
    lw("x7", "NULL", "x6", off)
    sw("x7", "NULL", "x5", off)
e("addi x5,x5,16")
e("addi x6,x6,16")
e("addi x4,x4,-1")
j("snapshot")
lab("snapshot_done")
lw("x2", "SEQ")
bne("x1", "x2", "wait")
lw("x2", "ERRH")
bne("x2", "x0", "wait")
sw("x1", "LASTSEQ")
lw("x2", "CAMFAULT")
beq("x2", "x0", "frame_ready")
lw("x2", "KEY1")
sw("x2", "LASTK1")
lw("x2", "KEY2")
sw("x2", "LASTK2")
sw("x0", "CAMFAULT")
lab("frame_ready")
com("PC 값(cal_rx)이 새로 오면: K = 경계 표 QB, QC, CALX 로 복사 / J = 배송 리스트 검사 후 새 배송 시작")
_s, _job = L("cal"), L("jobin")
lw("x1", "CALSEQ")
lw("x2", "LASTCAL")
beq("x1", "x2", _s)
sw("x1", "LASTCAL")
lw("x1", "CALHDR")
li("x2", ord("J"))
beq("x1", "x2", _job)
for _k in range(NCAL):
    lw("x2", "CAL", off=4 * _k)
    sw("x2", "QB", off=4 * _k)
li("x1", 1)
sw("x1", "CALACK")
j(_s)
lab(_job)
com("J 검사: 화물 수 1..NP, 화물 번호 0..NP-1 중복 없음, PINS 0..NP, PALLOW 0/1, PSTOP 0..NP. 틀리면 무시(지금 배송 유지)")
lw("x1", "CAL")                   # n
beq("x1", "x0", _s)
li("x2", NP)
blt("x2", "x1", _s, "x3")
for p in range(NP):               # EVBUF 를 중복 검사표로 잠깐 씀 (이벤트는 아래에서 EVN=0 부터 다시 씀)
    sw("x0", "EVBUF", off=4 * p)
_lp, _ld = L("jv"), L("jvd")
li("x2", 0)
mul4("x3", "x1")
li("x6", 1)
li("x7", NP - 1)
lab(_lp)
beq("x2", "x3", _ld)
lw("x4", "CAL", "x2", 4)
blt("x7", "x4", _s, "x5")
mul4("x4", "x4")
lw("x5", "EVBUF", "x4")
bne("x5", "x0", _s)
sw("x6", "EVBUF", "x4")
e("addi x2,x2,4")
j(_lp)
lab(_ld)
lw("x4", "CAL", off=4 * 6)
li("x5", NP)
blt("x5", "x4", _s, "x2")
lw("x4", "CAL", off=4 * 7)
blt("x6", "x4", _s, "x2")
lw("x4", "CAL", off=4 * 8)
li("x5", NP)
blt("x5", "x4", _s, "x2")
sw("x1", "JOBN")
for _k in range(NP):
    lw("x2", "CAL", off=4 * (1 + _k))
    sw("x2", "JOBO", off=4 * _k)
lw("x2", "CAL", off=4 * 6)
sw("x2", "PINS")
lw("x2", "CAL", off=4 * 7)
sw("x2", "PALLOW")
lw("x2", "CAL", off=4 * 8)
sw("x2", "PSTOP")
j("start")                        # 작업 상태만 처음부터 (보정값·배송 리스트는 DMEM 에 남음)
lab(_s)
lw("x1", "CYCLE")
sw("x1", "CYC0")
sw("x0", "EVN")

com("---- 1) 인식: 태그 -> 화물, 화면 좌표 -> 격자 칸 / 확인대 ----")
for p in range(NP):
    sw("x0", "OBS", off=4 * p)
    sw("x0", "T1F", off=4 * p)
    sw("x0", "T2F", off=4 * p)
lw("x2", "TAGCOUNT")
li("x3", S["TAGBUF"])
blk, nxt, bdone, pad, prim, single = "blk", "blk_next", "blk_done", "blk_pad", "blk_prim", "blk_single"
lab(blk)
beq("x2", "x0", bdone)
lw("x4", "NULL", "x3")                          # ID
lw("x5", "NULL", "x3", 8 if SWAP_XY else 4)     # 열 방향 좌표
lw("x6", "NULL", "x3", 4 if SWAP_XY else 8)     # 행 방향 좌표
if FLIP_X:
    li("x8", 239 if SWAP_XY else 319)
    e("sub x5,x8,x5")
if FLIP_Y:
    li("x8", 319 if SWAP_XY else 239)
    e("sub x6,x8,x6")
li("x7", -16)
e("and x7,x4,x7")
bne("x7", "x0", nxt)              # ID >= 16 무시
mul4("x7", "x4")
lw("x7", "IDPKG", "x7")           # 1..NP = 첫 태그(화물+1), 16+p = 둘째 태그
beq("x7", "x0", nxt)
li("x30", 0)                      # x30 = 1 이면 둘째 태그, x29 = 화물 번호*4
li("x12", 16)
s_ = L("sec")
blt("x7", "x12", s_, "x13")
li("x30", 1)
e("addi x7,x7,-15")
lab(s_)
e("addi x7,x7,-1")
mul4("x29", "x7")
lw("x28", "QSEL", "x29")          # 이 화물의 경계 표 (칸 가운데 태그 / 교차점 태그)
com("확인대: 태그가 화물칸 오른쪽 끝(XB5)보다 오른쪽에서 보이면 칸·높이와 상관없이 확인대 (태그 하나만 보여도)")
lw("x8", "QB", off=44)            # XB5
bge("x5", "x8", pad, "x10")
lw("x8", 0, "x28")
blt("x6", "x8", nxt, "x9")
lw("x8", 20, "x28")
bge("x6", "x8", nxt, "x9")
li("x9", 0)                       # 행
for k in range(1, 5):
    s_ = L("row")
    lw("x8", 4 * k, "x28")
    blt("x6", "x8", s_, "x10")
    e("addi x9,x9,1")
    lab(s_)
lw("x8", 24, "x28")
blt("x5", "x8", nxt, "x10")
li("x10", 0)                      # 열
for k in range(1, 5):
    s_ = L("col")
    lw("x8", 24 + 4 * k, "x28")
    blt("x5", "x8", s_, "x11")
    e("addi x10,x10,1")
    lab(s_)
li("x12", 1)                      # 태그 위치: 화물칸
e("add x11,x9,x9")                # 칸 = 행*5 + 열
e("add x11,x11,x11")
e("add x11,x11,x9")
e("add x11,x11,x10")
beq("x30", "x0", prim)
sw("x9", "T2R", "x29")            # 둘째 태그
sw("x10", "T2C", "x29")
sw("x12", "T2F", "x29")
j(nxt)
lab(prim)
lw("x13", "TWO", "x29")
beq("x13", "x0", single)
sw("x9", "T1R", "x29")            # 태그 2개 화물의 첫 태그: 회전은 아래에서 판별
sw("x10", "T1C", "x29")
sw("x11", "T1CELL", "x29")
sw("x12", "T1F", "x29")
j(nxt)
lab(single)
lw("x12", "ANCHBASE", "x29")
mul4("x11", "x11")
e("add x12,x12,x11")
lw("x12", "NULL", "x12")          # 기록 주소, 0 = 칸 밖으로 삐져나감 -> 못 본 것으로
beq("x12", "x0", nxt)
sw("x12", "OBS", "x29")
j(nxt)
lab(pad)                          # 확인대 위 (다른 태그가 화물칸에 있으면 아래 회전 판별이 덮어쓰지 않으므로 확인대로 남음)
li("x12", 1)
sw("x12", "OBS", "x29")
lab(nxt)
e("addi x3,x3,16")
e("addi x2,x2,-1")
j(blk)
lab(bdone)
com("태그 2개 화물: 두 태그가 모두 화물칸이면 상대 위치로 회전 판별 (확인대 태그가 있으면 위에서 이미 확인대)")
for p in ROT2:
    o = 4 * p
    xdone = L("xd")
    lw("x1", "T1F", off=o)
    beq("x1", "x0", xdone)
    lw("x6", "T2F", off=o)
    bne("x1", "x6", xdone)         # 한 태그 가림 또는 화물칸과 확인대에 걸친 상태
    lw("x1", "T2R", off=o)
    lw("x2", "T1R", off=o)
    e("sub x1,x1,x2")
    e("addi x1,x1,2")             # dr + 2
    lw("x3", "T2C", off=o)
    lw("x2", "T1C", off=o)
    e("sub x3,x3,x2")
    e("addi x3,x3,2")             # dc + 2
    li("x4", 5)
    blt("x1", "x0", xdone, "x5")
    bge("x1", "x4", xdone, "x5")
    blt("x3", "x0", xdone, "x5")
    bge("x3", "x4", xdone, "x5")
    e("add x2,x1,x1")
    e("add x2,x2,x2")
    e("add x2,x2,x1")
    e("add x2,x2,x3")
    mul4("x2", "x2")
    lw("x3", "ROTBASE", off=o)
    e("add x2,x2,x3")
    lw("x2", "NULL", "x2")        # 회전*100 + 1, 0 = 모양과 안 맞음
    beq("x2", "x0", xdone)
    e("addi x2,x2,-1")
    lw("x3", "ANCHBASE", off=o)
    e("add x2,x2,x3")
    lw("x3", "T1CELL", off=o)
    mul4("x3", "x3")
    e("add x2,x2,x3")
    lw("x2", "NULL", "x2")
    beq("x2", "x0", xdone)
    sw("x2", "OBS", off=o)
    lab(xdone)

com("---- 2) 흔들림 거르기: 같은 관측이 K 프레임 연속이면 확정. 못 봄(0)은 하차가 아님 ----")
for p in range(NP):
    o = 4 * p
    same, chk, nok, ap, keep = L("db"), L("dbc"), L("dbn"), L("dba"), L("dbk")
    lw("x1", "OBS", off=o)
    lw("x2", "CAND", off=o)
    lw("x3", "CNT", off=o)
    beq("x1", "x2", same)
    sw("x1", "CAND", off=o)
    li("x3", 1)
    j(chk)
    lab(same)
    e("addi x3,x3,1")
    lab(chk)
    sw("x3", "CNT", off=o)
    li("x4", K_DEBOUNCE)
    blt("x3", "x4", nok, "x5")
    sw("x1", "CONF", off=o)
    lab(nok)
    lw("x1", "CONF", off=o)
    beq("x1", "x0", keep)          # 못 봄: 마지막 칸 위치 유지 (UNVERIFIED)
    li("x2", 1)
    bne("x1", "x2", ap)
    sw("x0", "PLACE", off=o)       # 확인대 위: 칸에서 빠짐
    j(keep)
    lab(ap)
    sw("x1", "PLACE", off=o)       # 칸 위 배치
    lab(keep)

com("---- 2b) 넘어가기 금지: 화물은 문 쪽으로 직선으로만 드나든다 ----")
com("칸에서 빠지는 화물은 원래 자리의 하차 경로, 칸에 들어가는 화물은 새 자리의 하차 경로가 다른 화물과 겹치면 안 된다.")
com("어기면 BADO = 이동 전 위치(1 = 확인대, 그 밖 = 배치 기록)와 J 이벤트. 그 위치로 되돌리면 풀린다.")
com("LASTNZ = 마지막으로 확정된 위치. 0(부팅 뒤 처음 보임)에서 들어온 것은 검사하지 않는다(출발 전 세팅).")
jm, jmn, jmd, jmo = L("jm"), L("jmn"), L("jmd"), L("jmo")
li("x2", 0)
lab(jm)
li("x1", 4 * NP)
beq("x2", "x1", jmd)
lw("x3", "DELIV", "x2")
bne("x3", "x0", jmn)
lw("x3", "CONF", "x2")            # x3 = 지금 위치
beq("x3", "x0", jmn)
lw("x4", "LASTNZ", "x2")          # x4 = 이전 위치
sw("x3", "LASTNZ", "x2")
lw("x5", "BADO", "x2")
beq("x5", "x0", jmo)
bne("x3", "x5", jmn)              # 아직 되돌리지 않음
sw("x0", "BADO", "x2")            # 원래 자리로 돌아옴
j(jmn)
lab(jmo)
beq("x4", "x0", jmn)
beq("x4", "x3", jmn)
li("x6", 0)                       # x6 = 다른 화물 점유
li("x7", 0)
jq, jqn = L("jmq"), L("jmqn")
lab(jq)
beq("x7", "x2", jqn)
lw("x8", "DELIV", "x7")
bne("x8", "x0", jqn)
lw("x8", "PLACE", "x7")
beq("x8", "x0", jqn)
lw("x8", "NULL", "x8")
or_("x6", "x6", "x8", "x9")
lab(jqn)
e("addi x7,x7,4")
li("x8", 4 * NP)
bne("x7", "x8", jq)
li("x9", 1)
li("x10", 0)
s_out, s_in = L("jmx"), L("jmi")
beq("x4", "x9", s_out)            # 칸에서 빠짐: 원래 자리 경로
lw("x8", "NULL", "x4", 4)
e("and x8,x8,x6")
e("add x10,x10,x8")
lab(s_out)
beq("x3", "x9", s_in)             # 칸에 들어감: 새 자리 경로
lw("x8", "NULL", "x3", 4)
e("and x8,x8,x6")
e("add x10,x10,x8")
lab(s_in)
beq("x10", "x0", jmn)
sw("x4", "BADO", "x2")
event("J", "x2")
lab(jmn)
e("addi x2,x2,4")
j(jm)
lab(jmd)

com("---- 3) 배송 대상, 현재 적재 상태 검사, 버튼 ----")
find_target()
board_check()
k1done, k2done = L("k1d"), L("k2d")
lw("x1", "KEY1")
lw("x2", "LASTK1")
beq("x1", "x2", k1done)
sw("x1", "LASTK1")
com("인계 버튼: 배송 중, 최신 관측과 확정 위치가 모두 확인대일 때만 완료")
lw("x1", "MODE")
li("x2", 1)
bne("x1", "x2", k1done)
lw("x4", "TP")
blt("x4", "x0", k1done, "x5")
lw("x5", "CONF", "x4")
li("x6", 1)
bne("x5", "x6", k1done)
lw("x5", "OBS", "x4")
bne("x5", "x6", k1done)
lw("x5", "BADO", "x4")             # 다른 화물을 넘어 꺼낸 화물은 인계 불가
bne("x5", "x0", k1done)
sw("x6", "DELIV", "x4")
sw("x0", "PLACE", "x4")
event("D", "x4")
lab(k1done)
lw("x1", "KEY2")
lw("x2", "LASTK2")
beq("x1", "x2", k2done)
sw("x1", "LASTK2")
lw("x1", "MODE")
m1, m2 = L("m1"), L("m2")
bne("x1", "x0", m1)
com("모드 버튼(적재 중): 누락 검사 후 출발")
check_loaded(report=True)
s_miss, s_bad = L("miss"), L("bad")
bne("x9", "x0", s_miss)
lw("x1", "BOARDOK")
beq("x1", "x0", s_bad)
li("x1", 1)
sw("x1", "MODE")
event("G")
j(k2done)
lab(s_bad)
event("B")
lab(s_miss)
li("x1", 8)
sw("x1", "ERRFLASH")
j(k2done)
lab(m1)
li("x2", 1)
bne("x1", "x2", m2)
def enter_pickup(done):
    """픽업 화물을 배송 순서에 끼우고 픽업 모드로. 조건이 안 맞으면 done 으로.
    끼울 위치: PINS = 0 이면 현재 배송 대상 바로 뒤(TI+1), 아니면 max(TI, PINS) (배송 리스트가 정한 자리,
    이미 지나간 자리면 현재 대상 앞), 최대 ORDN."""
    lw("x1", "PALLOW")
    beq("x1", "x0", done)
    lw("x1", "INJOB", off=4 * PI)
    bne("x1", "x0", done)
    lw("x1", "DELIV", off=4 * PI)
    bne("x1", "x0", done)
    lw("x1", "TP")
    blt("x1", "x0", done, "x5")
    lw("x2", "ORDN")                  # ORDER[ORDN] ... ORDER[끼울 위치] 를 한 칸씩 뒤로
    li("x3", NP)
    beq("x2", "x3", done)
    mul4("x2", "x2")
    lw("x3", "TI")
    lw("x5", "PINS")
    pd, pk, pc = L("pd"), L("pk"), L("pc")
    bne("x5", "x0", pd)
    e("addi x3,x3,4")
    j(pk)
    lab(pd)
    mul4("x5", "x5")
    bge("x3", "x5", pk, "x6")
    e("add x3,x5,x0")
    lab(pk)
    bge("x2", "x3", pc, "x6")
    e("add x3,x2,x0")
    lab(pc)
    sh, shd = L("sh"), L("shd")
    lab(sh)
    beq("x2", "x3", shd)
    lw("x4", "ORDER", "x2", -4)
    sw("x4", "ORDER", "x2")
    e("addi x2,x2,-4")
    j(sh)
    lab(shd)
    li("x4", PI)
    sw("x4", "ORDER", "x3")
    lw("x2", "ORDN")
    e("addi x2,x2,1")
    sw("x2", "ORDN")
    li("x1", 1)
    sw("x1", "INJOB", off=4 * PI)
    li("x1", 2)
    sw("x1", "MODE")
    li("x4", 4 * PI)
    event("Q", "x4")
    sw("x0", "QAGE")


com("모드 버튼(배송 중): 픽업 모드")
enter_pickup(k2done)
j(k2done)
lab(m2)
li("x2", 2)
bne("x1", "x2", k2done)
com("모드 버튼(픽업 중, 아직 안 실음): 픽업 취소. 진입 직후 3초(15프레임)는 무시 -> 두 번 눌림으로 취소되지 않게")
lw("x1", "QAGE")
li("x2", 15)
blt("x1", "x2", k2done, "x3")
lw("x1", "PLACE", off=4 * PI)
bne("x1", "x0", k2done)
li("x2", 0)                       # ORDER 에서 픽업 화물 찾아 앞으로 당김
lw("x3", "ORDN")
mul4("x3", "x3")
li("x6", PI)
rl, rf, rd_ = L("rm"), L("rmf"), L("rmd")
lab(rl)
beq("x2", "x3", rd_)
lw("x4", "ORDER", "x2")
beq("x4", "x6", rf)
e("addi x2,x2,4")
j(rl)
lab(rf)
e("addi x3,x3,-4")
sl, sld = L("sl"), L("sld")
lab(sl)
beq("x2", "x3", sld)
lw("x4", "ORDER", "x2", 4)
sw("x4", "ORDER", "x2")
e("addi x2,x2,4")
j(sl)
lab(sld)
lw("x2", "ORDN")
e("addi x2,x2,-1")
sw("x2", "ORDN")
lab(rd_)
sw("x0", "INJOB", off=4 * PI)
li("x1", 1)
sw("x1", "QCANCELED")
sw("x1", "MODE")
li("x4", 4 * PI)
event("C", "x4")
lab(k2done)
com("픽업 취소 뒤 확인대에서 P가 빠진 것을 확인하면 자동 진입을 다시 허용")
ap, allow = L("ap"), L("apal")
li("x2", 1)
lw("x1", "QCANCELED")
beq("x1", "x0", allow)
lw("x1", "CONF", off=4 * PI)
beq("x1", "x2", ap)
lw("x1", "OBS", off=4 * PI)
beq("x1", "x2", ap)
sw("x0", "QCANCELED")
lab(allow)
com("배송 중 픽업 화물이 확인대에서 확인되면 자동 픽업 모드")
lw("x1", "MODE")
bne("x1", "x2", ap)
lw("x1", "CONF", off=4 * PI)
bne("x1", "x2", ap)
lw("x1", "OBS", off=4 * PI)
bne("x1", "x2", ap)
enter_pickup(ap)
lab(ap)
com("경유지 픽업: 배송 리스트가 정한 인계 수(PSTOP)에 닿으면 P 가 확인대에 없어도 보드가 스스로 픽업 대기 (한 번만,")
com("취소하면 다시 걸지 않음). 픽업 모드에서는 인계가 막히므로 P 를 싣기 전에는 다음 배송으로 못 넘어감")
fp = L("fp")
lw("x1", "PSTOP")
beq("x1", "x0", fp)
lw("x2", "PFORCED")
bne("x2", "x0", fp)
lw("x2", "MODE")
li("x3", 1)
bne("x2", "x3", fp)
li("x4", 0)
for p in range(NP):
    lw("x5", "DELIV", off=4 * p)
    e("add x4,x4,x5")
bne("x4", "x1", fp)
li("x2", 1)
sw("x2", "PFORCED")
find_target()
enter_pickup(fp)
lab(fp)

com("---- 4) 자동 전환: 픽업 화물 적재 완료 -> 배송, 모두 배송 -> 종료 ----")
find_target()
board_check()
a1, a2 = L("a1"), L("a2")
lw("x1", "MODE")
li("x2", 2)
bne("x1", "x2", a1)
lw("x3", "QAGE")
e("addi x3,x3,1")
sw("x3", "QAGE")
lw("x3", "PLACE", off=4 * PI)
beq("x3", "x0", a2)
lw("x3", "BOARDOK")
beq("x3", "x0", a2)
check_loaded()
bne("x9", "x0", a2)
li("x1", 1)
sw("x1", "MODE")
li("x4", 4 * PI)
event("L", "x4")
j(a2)
lab(a1)
li("x2", 1)
bne("x1", "x2", a2)
lw("x4", "TP")
bge("x4", "x0", a2, "x5")
li("x1", 3)
sw("x1", "MODE")
event("F")
lab(a2)

com("---- 5) 화물별 상태 글자, 추천할 화물(NPEND) 고르기 ----")
li("x1", -1)
sw("x1", "NPEND")
sw("x0", "DCOUNT")
lw("x8", "MODE")
lw("x9", "TP")
for p in range(NP):
    o = 4 * p
    done = L("st")
    nopad, noboard, setk, setw = L("stnp"), L("stnb"), L("stk"), L("stw")
    lw("x1", "DELIV", off=o)
    s = L("std")
    beq("x1", "x0", s)
    lw("x2", "DCOUNT")
    e("addi x2,x2,1")
    sw("x2", "DCOUNT")
    li("x3", ord("D"))
    j(done)
    lab(s)
    sb = L("stb")
    lw("x1", "BADO", off=o)
    beq("x1", "x0", sb)
    li("x3", ord("R"))             # 다른 화물을 넘어 움직임 -> 원래 자리로
    j(done)
    lab(sb)
    lw("x1", "CONF", off=o)
    li("x2", 1)
    bne("x1", "x2", nopad)
    # 확인대 위
    s2 = L("stm")
    bne("x8", "x0", s2)
    lw("x1", "INJOB", off=o)       # 적재 중: 이번 배송 화물이면 식별 -> 추천
    beq("x1", "x0", setw)
    j(setk)
    lab(s2)
    li("x2", o)
    s3 = L("stt")
    bne("x9", "x2", s3)
    li("x2", 1)
    bne("x8", "x2", s3)
    li("x3", ord("H"))             # 현재 대상이 확인대 위 -> 인계 대기
    j(done)
    lab(s3)
    if p == PI:
        pickup_pad = L("stpp")
        li("x2", 2)
        beq("x8", "x2", pickup_pad)
        lw("x1", "QCANCELED")
        beq("x1", "x0", setw)
        li("x3", ord("-"))         # 취소한 P가 확인대에 남아 있음
        j(done)
        lab(pickup_pad)
        j(setk)
    j(setw)
    lab(setk)
    li("x3", ord("K"))
    lw("x1", "NPEND")
    bge("x1", "x0", done, "x2")
    li("x1", o)
    sw("x1", "NPEND")
    j(done)
    lab(setw)
    li("x3", ord("W"))
    j(done)
    lab(nopad)
    lw("x1", "PLACE", off=o)
    beq("x1", "x0", noboard)
    if p == PI:
        regular = L("stpr")
        li("x2", 2)
        bne("x8", "x2", regular)
        lw("x2", "BOARDOK")
        bne("x2", "x0", regular)
        li("x3", ord("J"))         # P를 실었지만 배치를 고쳐야 픽업 완료
        li("x2", o)
        sw("x2", "NPEND")
        j(done)
        lab(regular)
    lw("x1", "CONF", off=o)
    li("x3", ord("O"))
    miss, setu = L("stmi"), L("stu")
    beq("x1", "x0", miss)
    sw("x0", "MISS", off=o)
    j(done)
    lab(miss)                      # 태그가 안 보임: 잠깐 가린 것은 그대로 O, 오래 안 보이면 U
    lw("x2", "MISS", off=o)
    li("x4", U_FRAMES)
    bge("x2", "x4", setu, "x5")
    e("addi x2,x2,1")
    sw("x2", "MISS", off=o)
    j(done)
    lab(setu)
    li("x3", ord("U"))
    j(done)
    lab(noboard)
    if p == PI:
        li("x3", ord("Q"))
        li("x2", 2)
        beq("x8", "x2", done)
        li("x3", ord("-"))         # 이번 배송에 없음 (픽업 전)
        lw("x1", "INJOB", off=o)
        beq("x1", "x0", done)
        li("x3", ord("N"))         # 배송 리스트에서 처음부터 실을 화물
    else:
        li("x3", ord("N"))
    lab(done)
    sw("x3", "STATE", off=o)

com("추천 유지: 확인대에서 집어 든 화물(T)은 칸에 놓을 때까지 계속 추천 대상")
hd, hno, hkeep = L("hd"), L("hno"), L("hk")
lw("x1", "NPEND")
blt("x1", "x0", hno, "x2")
e("addi x2,x1,1")
sw("x2", "HOLD")                  # 화물 번호*4 + 1, 0 = 없음
j(hd)
lab(hno)
lw("x2", "HOLD")
beq("x2", "x0", hd)
e("addi x2,x2,-1")
lw("x3", "STATE", "x2")
li("x4", ord("N"))
beq("x3", "x4", hkeep)
li("x4", ord("Q"))
beq("x3", "x4", hkeep)
sw("x0", "HOLD")                  # 놓였거나 대상이 아니게 됨
j(hd)
lab(hkeep)
sw("x2", "NPEND")
li("x4", ord("T"))
sw("x4", "STATE", "x2")
lab(hd)

com("---- 6) 적재 위치 탐색 (테트리스 + 하차 순서 + 최소 이동) ----")
for k, v in [("RREC", 0), ("RQ", -1), ("RQREC", 0), ("RMV", -1), ("CANDS", 0), ("BS", -1), ("BO", -1)]:
    li("x1", v)
    sw("x1", k)
sdone = "search_done"
sw("x0", "POLD")
lw("x1", "NPEND")
blt("x1", "x0", sdone, "x2")
lw("x2", "PLACE", "x1")
sw("x2", "POLD")
sw("x0", "PLACE", "x1")          # 잘못 놓은 P도 새 적재 후보로 탐색
sw("x0", "BS")                    # 0 = 빈자리 없음 (아래에서 -1 로 바뀜)
li("x2", 2)
sw("x2", "RMV")                   # 일단 실패로 두고 찾으면 고침
occ_into("x16")
com("공간만 보는 배치(비교용): 선호 순서 첫 빈자리")
lw("x6", "PLBASE", "x1")
lw("x7", "PLCNT", "x1")
sp, spn, spd = L("sp"), L("spn"), L("spd")
lab(sp)
beq("x7", "x0", spd)
lw("x8", "NULL", "x6")
e("and x8,x8,x16")
bne("x8", "x0", spn)
sw("x6", "BS")                    # 임시로 기록 주소 저장, 아래에서 방해물 수로 바꿈
j(spd)
lab(spn)
e("addi x6,x6,16")
e("addi x7,x7,-1")
j(sp)
lab(spd)
com("0개 이동: 빈자리 + 순차 하차 가능한 첫 배치 (선호 순서)")
lw("x6", "PLBASE", "x1")
lw("x7", "PLCNT", "x1")
p0, p0n, p0d = L("p0"), L("p0n"), L("p0d")
lab(p0)
beq("x7", "x0", p0d)
lw("x8", "CANDS")
e("addi x8,x8,1")
sw("x8", "CANDS")
lw("x8", "NULL", "x6")
e("and x8,x8,x16")
bne("x8", "x0", p0n)
lw("x8", "NULL", "x6", 4)         # 문에서 그 자리까지 길이 비어 있어야 실을 수 있음
e("and x8,x8,x16")
bne("x8", "x0", p0n)
sw("x6", "PLACE", "x1")
check()
sw("x0", "PLACE", "x1")
beq("x27", "x0", p0n)
sw("x6", "RREC")
sw("x0", "RMV")
j("blockers")
lab(p0n)
e("addi x6,x6,16")
e("addi x7,x7,-1")
j(p0)
lab(p0d)
com("1개 이동: 실린 화물 Q 하나를 옮겨서 되는 조합 중 Q 이동 거리 최소")
li("x12", 1000)
sw("x12", "BEST")
li("x2", 0)                       # Q 번호*4
ql, qn = L("ql"), L("qn")
lab(ql)
li("x12", 4 * NP)
beq("x2", "x12", "blockers_or_fail")
beq("x2", "x1", qn)
lw("x3", "PLACE", "x2")           # Q 원래 자리
beq("x3", "x0", qn)
lw("x12", "DELIV", "x2")
bne("x12", "x0", qn)
lw("x12", "NULL", "x3")
andn("x9", "x16", "x12", "x13")
lw("x12", "NULL", "x3", 4)        # Q 를 문 쪽으로 꺼낼 수 있어야 함
e("and x12,x12,x9")
bne("x12", "x0", qn)
sw("x9", "OCCWO")
lw("x4", "PLBASE", "x2")
lw("x5", "PLCNT", "x2")
qq, qqn, qqd = L("qq"), L("qqn"), L("qqd")
lab(qq)
beq("x5", "x0", qqd)
beq("x4", "x3", qqn)
lw("x12", "NULL", "x4")
lw("x9", "OCCWO")
e("and x13,x12,x9")
bne("x13", "x0", qqn)
lw("x13", "NULL", "x4", 4)        # Q 의 새 자리까지 길이 비어 있어야 함
e("and x13,x13,x9")
bne("x13", "x0", qqn)
or_("x10", "x9", "x12", "x13")
sw("x10", "OCC2")
lw("x11", "NULL", "x4", 8)        # 거리 = |행 차| + |열 차| (태그 칸 기준)
lw("x12", "NULL", "x3", 8)
e("sub x11,x11,x12")
abs_into("x11", "x13")
lw("x12", "NULL", "x4", 12)
lw("x13", "NULL", "x3", 12)
e("sub x12,x12,x13")
abs_into("x12", "x13")
e("add x11,x11,x12")
lw("x12", "BEST")
bge("x11", "x12", qqn, "x13")
sw("x4", "PLACE", "x2")
lw("x6", "PLBASE", "x1")
lw("x7", "PLCNT", "x1")
nl, nn, nd = L("nl"), L("nn"), L("nd")
lab(nl)
beq("x7", "x0", nd)
lw("x8", "CANDS")
e("addi x8,x8,1")
sw("x8", "CANDS")
lw("x8", "NULL", "x6")
lw("x10", "OCC2")
e("and x8,x8,x10")
bne("x8", "x0", nn)
lw("x8", "NULL", "x6", 4)         # Q 를 옮긴 뒤 N 자리까지 길이 비어 있어야 함
e("and x8,x8,x10")
bne("x8", "x0", nn)
sw("x6", "PLACE", "x1")
check()
sw("x0", "PLACE", "x1")
beq("x27", "x0", nn)
sw("x11", "BEST")
sw("x6", "RREC")
sw("x2", "RQ")
sw("x4", "RQREC")
li("x8", 1)
sw("x8", "RMV")
j(nd)
lab(nn)
e("addi x6,x6,16")
e("addi x7,x7,-1")
j(nl)
lab(nd)
sw("x3", "PLACE", "x2")           # Q 제자리로
lab(qqn)
e("addi x4,x4,16")
e("addi x5,x5,-1")
j(qq)
lab(qqd)
lab(qn)
e("addi x2,x2,4")
j(ql)

lab("blockers_or_fail")
lw("x8", "RMV")
li("x9", 2)
beq("x8", "x9", "search_fail")
lab("blockers")
com("비교: 공간만 본 배치 vs 최적 배치에서 순차 하차 때 막히는 화물 수")


def blockers(recsym, outsym, with_move):
    """outsym = N 을 recsym 배치에 (with_move 면 Q 도 옮겨) 놓았을 때 순차 하차에서 막히는 화물 수.
    recsym 이 0 이면 -1. x1 = N*4. x5..x8, x20..x27 사용."""
    done = L("bk")
    li("x27", -1)
    lw("x6", recsym)
    beq("x6", "x0", done)
    if with_move:
        lw("x7", "RQ")
        s = L("bkq")
        blt("x7", "x0", s, "x8")
        lw("x8", "RQREC")
        lw("x5", "PLACE", "x7")
        sw("x8", "PLACE", "x7")
        lab(s)
    sw("x6", "PLACE", "x1")
    check(count=True)
    sw("x0", "PLACE", "x1")
    if with_move:
        lw("x7", "RQ")
        s = L("bkr")
        blt("x7", "x0", s, "x8")
        sw("x5", "PLACE", "x7")
        lab(s)
    lab(done)
    sw("x27", outsym)


lw("x1", "NPEND")
blockers("BS", "BS", False)
blockers("RREC", "BO", True)
j(sdone)
lab("search_fail")
lw("x1", "NPEND")
blockers("BS", "BS", False)
li("x2", ord("Z"))                # 놓을 곳 없음: 픽업이면 PICKUP HOLD
sw("x2", "STATE", "x1")
lab(sdone)
lw("x2", "POLD")
restore_done = L("srestore")
beq("x2", "x0", restore_done)
lw("x1", "NPEND")
sw("x2", "PLACE", "x1")
com("칸에 있는 N 이 옮길 화물 Q 의 길을 막으면 N 을 먼저 확인대로 빼야 함 (상태 Y)")
lw("x3", "RMV")
li("x4", 1)
bne("x3", "x4", restore_done)
lw("x4", "RQ")
lw("x5", "PLACE", "x4")
lw("x6", "RQREC")
lw("x7", "NULL", "x2")
lw("x8", "NULL", "x5", 4)
e("and x8,x8,x7")
lw("x9", "NULL", "x6", 4)
e("and x9,x9,x7")
e("add x8,x8,x9")
beq("x8", "x0", restore_done)
li("x3", ord("Y"))
sw("x3", "STATE", "x1")
lab(restore_done)

com("---- 7) 상태 바뀜 이벤트(오하차, 보류), 오류/대기 표시 ----")
li("x9", 0)                       # 오류
li("x10", 0)                      # 대기
for p in range(NP):
    o = 4 * p
    s1, s2, s3, nw = L("tw"), L("tz"), L("tk"), L("tn")
    lw("x1", "STATE", off=o)
    lw("x2", "PREV", off=o)
    sw("x1", "PREV", off=o)
    li("x3", ord("W"))
    bne("x1", "x3", s1)
    li("x9", 1)
    beq("x1", "x2", nw)
    li("x4", o)
    event("W", "x4")
    j(nw)
    lab(s1)
    li("x3", ord("Z"))
    bne("x1", "x3", s2)
    li("x9", 1)
    beq("x1", "x2", nw)
    li("x4", o)
    event("Z", "x4")
    if p == PI:
        com("재적재: 픽업 P 자리가 1개 이동으로도 없으면 적재 모드로 돌아감 (순서·인계 기록 유지, P 도 이번 배송 화물).")
        com("남은 화물을 확인대로 꺼내 늦게 내릴 것부터 다시 올리면 적재 추천(0/1 이동)대로 실림 -> KEY2 출발")
        lw("x5", "MODE")
        li("x6", 2)
        bne("x5", "x6", nw)
        sw("x0", "MODE")
        event("A", "x4")
    j(nw)
    lab(s2)
    s4 = L("tr")
    li("x3", ord("R"))
    bne("x1", "x3", s4)
    li("x9", 1)
    lab(s4)
    for ch in "KHQT":
        s = L("wt")
        li("x3", ord(ch))
        bne("x1", "x3", s)
        li("x10", 1)
        lab(s)
    lab(nw)
lw("x1", "BOARDOK")
s = L("bok")
bne("x1", "x0", s)
li("x9", 1)
lab(s)
lw("x1", "ERRFLASH")
s = L("efl")
beq("x1", "x0", s)
li("x9", 1)
e("addi x1,x1,-1")
sw("x1", "ERRFLASH")
lab(s)
sw("x9", "ERR")
sw("x10", "WAITF")
lw("x1", "CYCLE")
sw("x1", "CYC1")

com("---- 8) LED / HEX ----")
s, s2 = L("le"), L("le2")
li("x1", 0)
beq("x9", "x0", s)
lw("x1", "C_LEDALL")
lab(s)
sw("x1", "LEDR")
li("x1", 256)                     # LEDG8 = 정상
beq("x9", "x0", s2)
li("x1", 0)
lab(s2)
lw("x2", "BLINK")
li("x3", 1)
e("sub x2,x3,x2")
sw("x2", "BLINK")
s3 = L("le3")
beq("x10", "x0", s3)
beq("x2", "x0", s3)
e("addi x1,x1,254")               # LEDG7..1 깜빡임 = 사람 조작 대기
lab(s3)
sw("x1", "LEDG")
li("x16", 16)                     # 꺼짐
lw("x1", "MODE")
e("addi x1,x1,1")
sw("x1", "HEX", off=0)            # HEX7 = 모드 1 적재 2 배송 3 픽업 4 종료
sw("x16", "HEX", off=4)
lw("x1", "TP")
s = L("ht")
add_ok = L("hto")
sw("x16", "HEX", off=8)
blt("x1", "x0", s, "x2")
lw("x2", "TAGID", "x1")
sw("x2", "HEX", off=8)            # HEX5 = 현재 배송 대상 태그 ID
lab(s)
sw("x16", "HEX", off=12)
lw("x1", "DCOUNT")
sw("x1", "HEX", off=16)           # HEX3 = 배송 완료 수
lw("x2", "ORDN")                  # HEX2..0 = 진행률 %
e("add x2,x2,x2")
e("add x2,x2,x2")
e("add x2,x2,x2")
e("add x2,x2,x1")
mul4("x2", "x2")
lw("x1", "PCT", "x2")
for off, unit in [(20, 100), (24, 10)]:
    lp, dn, bl = L("pc"), L("pcd"), L("pcb")
    li("x3", 0)
    li("x4", unit)
    lab(lp)
    blt("x1", "x4", dn, "x5")
    e(f"addi x1,x1,{-unit}")
    e("addi x3,x3,1")
    j(lp)
    lab(dn)
    sw("x3", "HEX", off=off)
    if off == 20:
        e("add x6,x3,x0")
        bne("x3", "x0", bl)
        sw("x16", "HEX", off=off)
        lab(bl)
    else:
        e("add x7,x3,x6")
        bne("x7", "x0", bl)
        sw("x16", "HEX", off=off)
        lab(bl)
sw("x1", "HEX", off=28)

com("---- 9) PC 시리얼 한 프레임 (대시보드 규격은 host/PROTOCOL.md) ----")
tw = L("txw")
lab(tw)
lw("x1", "TXCNT")
bne("x1", "x0", tw)
com("K: 보정값 27개 + ; + SWAP/FLIP_X/FLIP_Y (부팅 뒤 첫 프레임, PC 보정값을 받았을 때)")
_s, _lp, _ld = L("kk"), L("kp"), L("kd")
lw("x1", "CALACK")
beq("x1", "x0", _s)
sw("x0", "CALACK")
putc_imm("K")
li("x2", NCAL)
li("x3", S["QB"])
lab(_lp)
lw("x4", "NULL", "x3")
printdec("x4")
e("addi x3,x3,4")
e("addi x2,x2,-1")
beq("x2", "x0", _ld)
putc_imm(",")
j(_lp)
lab(_ld)
puts(";" + "".join("1" if f else "0" for f in (SWAP_XY, FLIP_X, FLIP_Y)) + "\n")
lab(_s)
com("M: 실제 적재 지도 25칸")
putc_imm("M")
map_clear()
for p in range(NP):
    s = L("mm")
    lw("x1", "PLACE", off=4 * p)
    beq("x1", "x0", s)
    lw("x2", "DELIV", off=4 * p)
    bne("x2", "x0", s)
    lw("x3", "LETTER", off=4 * p)
    paint("x1", "x3")
    lab(s)
map_print()
com("R: 추천 배치 25칸 + 이동 수(0/1, - 없음, Z 불가). 옮길 화물은 소문자")
putc_imm("R")
map_clear()
s, s2 = L("rr"), L("rr2")
lw("x1", "RREC")
beq("x1", "x0", s)
lw("x2", "NPEND")
lw("x3", "LETTER", "x2")
paint("x1", "x3")
lw("x2", "RQ")
blt("x2", "x0", s, "x4")
lw("x1", "RQREC")
lw("x3", "LOWER", "x2")
paint("x1", "x3")
lab(s)
lw("x1", "MAPBUF")
li("x12", 0)
li("x14", 4 * N * N)
lp = L("rp")
lab(lp)
lw("x11", "MAPBUF", "x12")
putc("x11")
e("addi x12,x12,4")
bne("x12", "x14", lp)
lw("x1", "RMV")
li("x2", ord("-"))
s = L("rmv")
s3 = L("rmz")
blt("x1", "x0", s, "x3")
li("x2", ord("Z"))
li("x3", 2)
beq("x1", "x3", s)
e("addi x2,x1,48")
lab(s)
putc("x2")
putc_imm("\n")
com("S: 모드, 대상, 배송 완료 수, 전체 수, 적재 검사(1/0), 오류(1/0)")
putc_imm("S")
lw("x1", "MODE")
mul4("x1", "x1")
lw("x2", "MODECH", "x1")
putc("x2")
lw("x1", "TP")
li("x2", ord("-"))
s = L("st")
blt("x1", "x0", s, "x3")
lw("x2", "LETTER", "x1")
lab(s)
putc("x2")
for sym in ["DCOUNT", "ORDN", "BOARDOK", "ERR"]:
    lw("x1", sym)
    e("addi x1,x1,48")
    putc("x1")
putc_imm("\n")
com("P: 화물별 상태 글자 (C X A B P 순)")
putc_imm("P")
for p in range(NP):
    lw("x1", "STATE", off=4 * p)
    putc("x1")
putc_imm("\n")
com("O: 배송 순서")
putc_imm("O")
lw("x2", "ORDN")
li("x3", 0)
mul4("x2", "x2")
lp, dn = L("op"), L("opd")
lab(lp)
beq("x3", "x2", dn)
lw("x4", "ORDER", "x3")
mul4("x4", "x4")
lw("x4", "LETTER", "x4")
putc("x4")
e("addi x3,x3,4")
j(lp)
lab(dn)
putc_imm("\n")
com("V: 탐색 후보 수, 걸린 사이클, 막히는 화물 수(공간만), 막히는 화물 수(최적)")
putc_imm("V")
lw("x1", "CANDS")
printdec("x1")
putc_imm(" ")
lw("x1", "CYC1")
lw("x2", "CYC0")
e("sub x1,x1,x2")
printdec("x1")
for sym in ["BS", "BO"]:
    putc_imm(" ")
    s, s2 = L("vb"), L("vb2")
    lw("x1", sym)
    blt("x1", "x0", s, "x2")
    printdec("x1")
    j(s2)
    lab(s)
    putc_imm("-")
    lab(s2)
putc_imm("\n")
com("T: 태그 원좌표 id,x,y; (보정용)")
putc_imm("T")
lw("x2", "TAGCOUNT")
li("x3", S["TAGBUF"])
lp, dn = L("tp"), L("tpd")
lab(lp)
beq("x2", "x0", dn)
for k, sep in [(0, ","), (4, ","), (8, ";")]:
    lw("x4", "NULL", "x3", k)
    printdec("x4")
    putc_imm(sep)
e("addi x3,x3,16")
e("addi x2,x2,-1")
j(lp)
lab(dn)
putc_imm("\n")
com("E: 이번 프레임 이벤트 (코드 + 화물 글자)")
li("x2", 0)
lw("x3", "EVN")
lp, dn = L("ep"), L("epd")
lab(lp)
beq("x2", "x3", dn)
putc_imm("E")
lw("x4", "EVBUF", "x2")
putc("x4")
lw("x4", "EVBUF", "x2", 4)
s = L("epn")
beq("x4", "x0", s)
putc("x4")
lab(s)
putc_imm("\n")
e("addi x2,x2,8")
j(lp)
lab(dn)
j("wait")


# ---------------- 먼 분기 펼치기 + 출력 ----------------
def relax(items):
    """beq 범위(+-4 KB) 밖이면 'beq 이동; jal 건너뜀; 이동: jal 목표' 3명령으로 바꿈."""
    while True:
        pos, pc = {}, 0
        for kind, t in items:
            if kind == "l":
                pos[t] = pc
            elif kind == "i":
                pc += 4
        changed, out, pc = False, [], 0
        for kind, t in items:
            if kind == "i":
                m = re.fullmatch(r"beq (\w+),(\w+),(\w+)", t)
                if m and abs(pos[m.group(3)] - pc) > 4000:
                    a, b, tgt = m.groups()
                    take, skip = L("far"), L("farS")
                    out += [("i", f"beq {a},{b},{take}"), ("i", f"jal x0,{skip}"), ("l", take),
                            ("i", f"jal x0,{tgt}"), ("l", skip)]
                    changed = True
                    pc += 12
                    continue
                pc += 4
            out.append((kind, t))
        items = out
        if not changed:
            return items


def build():
    items = relax(A)
    lines = []
    for kind, t in items:
        lines.append(f"{t}:" if kind == "l" else f"# {t}" if kind == "c" else f"    {t}")
    src = "\n".join(lines) + "\n"
    recs = asm.assemble(src)
    used = {r["assembly"].split()[0].lower() for r in recs}
    assert used <= {"add", "sub", "and", "addi", "lw", "sw", "beq", "jal"}, used
    assert len(recs) <= 4096, len(recs)
    labels = {}
    pc = 0
    for kind, t in items:
        if kind == "l":
            labels[t] = pc
        elif kind == "i":
            pc += 4
    return src, [r["word"] for r in recs], labels


SRC, CODE, LABELS = build()

if __name__ == "__main__":
    root = HERE.parent
    (root / "sw/cargo.s").write_text(SRC, encoding="utf-8")
    (root / "fpga").mkdir(exist_ok=True)
    (root / "fpga/cargo.hex").write_text("".join(f"{w:08x}\n" for w in CODE), encoding="ascii")
    (root / "fpga/cargo_data.hex").write_text("".join(f"{w:08x}\n" for w in M.words), encoding="ascii")
    print(f"cargo.s {len(CODE)} 명령, DMEM {M.top} B, 배치 수 "
          + " ".join(f"{PKGS[i][0]}={len(PL[i][0])}" for i in range(NP)))
