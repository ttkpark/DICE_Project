#!/usr/bin/env python3
"""제출된 RISC-V 기계어를 실행하고, 시연의 동일 입력을 RTL 검증에 내보낸다."""

import argparse
import random
import re
from pathlib import Path

HERE = Path(__file__).resolve().parent
import test_layout as G

MASK = 0xFFFFFFFF
NP, N = G.NP, G.N
NAMES = G.NAMES


def s32(v):
    v &= MASK
    return v - (1 << 32) if v & 0x80000000 else v


# ---------------- ISS: P1 CORE 의 8개 명령 + P2_TOP MMIO ----------------
class Board:
    def __init__(self):
        self.dmem = G.DMEM[:]
        self.r = [0] * 32
        self.pc = 0
        self.seq = 0
        self.blocks = []
        self.sensor_error = False
        self.k = [0, 0]
        self.tx = bytearray()
        self.ledr = self.ledg = 0
        self.hex = [16] * 8
        self.steps = 0
        self.wait = G.WAIT_PC
        self.cycle = 0
        self.calseq = 0                 # cal_rx: PC 값 공개 횟수, 머리글자(K 보정 / J 배송 리스트), 값 27개
        self.calhdr = ord("K")
        self.cal = [0] * G.NCAL
        self.run()
        self.boot = self.tx.decode()

    def load(self, a):
        a &= MASK
        if a & 0x80000000:
            io = (a >> 2) & 0x1FF
            if io == 0: return self.seq
            if io == 1: return len(self.blocks)
            if io == 2: return int(self.sensor_error)
            if io in (3, 4): return self.k[io - 3] & 0xFF
            if io == 5: return self.cycle & MASK
            if io == 6: return 0
            if io == 7: return self.calseq & 0xFF
            if io == 8: return self.calhdr
            if 96 <= io < 96 + G.NCAL: return self.cal[io - 96] & 0xFFF
            if 64 <= io < 96:
                b, f = (io >> 2) & 7, io & 3
                return self.blocks[b][f] if b < len(self.blocks) else 0
            return 0
        return self.dmem[(a >> 2) & 0x7FF]

    def store(self, a, v):
        a &= MASK
        v &= MASK
        if a & 0x80000000:
            io = (a >> 2) & 0x1FF
            if 256 <= io < 264: self.hex[io - 256] = v & 31
            elif io == 272: self.ledr = v & 0x3FFFF
            elif io == 273: self.ledg = v & 0x1FE
            elif io == 275: self.tx.append(v & 0xFF)
            return
        self.dmem[(a >> 2) & 0x7FF] = v

    def step(self):
        ins = G.CODE[self.pc >> 2]
        op, rd, f3 = ins & 0x7F, (ins >> 7) & 31, (ins >> 12) & 7
        rs1, rs2, f7 = (ins >> 15) & 31, (ins >> 20) & 31, ins >> 25
        a, b = self.r[rs1], self.r[rs2]
        nxt = self.pc + 4
        val = None
        if op == 0x33:
            val = {(0, 0): a + b, (0x20, 0): a - b, (0, 7): a & b}[(f7, f3)]
        elif op == 0x13 and f3 == 0:
            val = a + s32(ins >> 20 << 20) // (1 << 20)
        elif op == 0x03 and f3 == 2:
            val = self.load(a + (s32(ins) >> 20))
        elif op == 0x23 and f3 == 2:
            imm = (s32(ins) >> 25 << 5) | ((ins >> 7) & 31)
            self.store(a + imm, b)
        elif op == 0x63 and f3 == 0:
            imm = (s32(ins) >> 31 << 12) | ((ins >> 7) & 1) << 11 | ((ins >> 25) & 63) << 5 | ((ins >> 8) & 15) << 1
            if (a & MASK) == (b & MASK):
                nxt = self.pc + imm
        elif op == 0x6F:
            imm = (s32(ins) >> 31 << 20) | ((ins >> 12) & 255) << 12 | ((ins >> 20) & 1) << 11 | ((ins >> 21) & 1023) << 1
            val = self.pc + 4
            nxt = self.pc + imm
        else:
            raise RuntimeError(f"CORE 에 없는 명령 {ins:08x} @ {self.pc:x}")
        if val is not None and rd:
            self.r[rd] = val & MASK
        self.pc = nxt & MASK
        self.steps += 1
        self.cycle += 1

    def run(self):
        """다음 프레임을 기다리는 wait 에 올 때까지 실행."""
        self.step()
        while self.pc != self.wait:
            self.step()
            if self.steps > 50_000_000:
                raise RuntimeError("무한 루프")

    def frame(self, tags, key1=False, key2=False):
        """HuskyLens 한 프레임. tags = [(id, x, y)]. 반환: 이번 프레임 시리얼 줄들(dict)."""
        self.sensor_error = False
        self.blocks = [(i, x, y, 30) for i, x, y in tags]
        self.k[0] += key1
        self.k[1] += key2
        self.seq += 1
        n0, s0 = len(self.tx), self.steps
        self.run()
        out = self.tx[n0:].decode()
        self.last_steps = self.steps - s0
        d = {"E": []}
        for line in out.splitlines():
            if line[0] == "E":
                d["E"].append(line[1:])
            else:
                d[line[0]] = line[1:]
        d["raw"] = out
        return d


# ---------------- oracle: 독립 파이썬 탐색 ----------------
def recs(p):
    return G.PL[p][0]


def check(place, order, deliv):
    occ = 0
    for p, r in place.items():
        if r and not deliv[p]:
            occ |= r["mask"]
    for p in order:
        r = place.get(p)
        if deliv[p] or not r:
            continue
        occ &= ~r["mask"]
        if r["path"] & occ:
            return False
    return True


def search(place, order, deliv, n):
    occ = 0
    for p, r in place.items():
        if r and not deliv[p] and p != n:
            occ |= r["mask"]
    base = {p: r for p, r in place.items() if p != n}
    # 넘어가기 금지: 실을 자리, 꺼낼 Q, Q 의 새 자리 모두 문 쪽 직선 길이 비어 있어야 한다
    for r in recs(n):
        if not (r["mask"] | r["path"]) & occ and check({**base, n: r}, order, deliv):
            return 0, r, None, None
    best = None
    for q in range(NP):
        old = base.get(q)
        if q == n or not old or deliv[q]:
            continue
        occwo = occ & ~old["mask"]
        if old["path"] & occwo:
            continue
        for qr in recs(q):
            if qr is old or (qr["mask"] | qr["path"]) & occwo:
                continue
            d = abs(qr["r"] - old["r"]) + abs(qr["c"] - old["c"])
            if best and d >= best[0]:
                continue
            for r in recs(n):
                if (r["mask"] | r["path"]) & (occwo | qr["mask"]):
                    continue
                if check({**base, q: qr, n: r}, order, deliv):
                    best = (d, r, q, qr)
                    break
    if best:
        return 1, best[1], best[2], best[3]
    return None


def blocked(place, order, deliv):
    occ, n = 0, 0
    for p, r in place.items():
        if r and not deliv[p]:
            occ |= r["mask"]
    for p in order:
        r = place.get(p)
        if deliv[p] or not r:
            continue
        occ &= ~r["mask"]
        n += bool(r["path"] & occ)
    return n


def space_only(place, deliv, n):
    occ = 0
    for p, r in place.items():
        if r and not deliv[p] and p != n:
            occ |= r["mask"]
    return next((r for r in recs(n) if not r["mask"] & occ), None)


def valid_layout(place, order, deliv):
    occ = 0
    for p, r in place.items():
        if not r or deliv[p]:
            continue
        if occ & r["mask"]:
            return False
        occ |= r["mask"]
    return check(place, order, deliv)


# ---------------- 태그 좌표 ----------------
def cell_xy(r, c):
    return (G.XB[c] + G.XB[c + 1]) // 2, (G.YB[r] + G.YB[r + 1]) // 2


def tags_on_board(p, rec):
    name, ids, shape, _ = G.PKGS[p]
    _, second, centered = G.parse(shape)
    if centered:                                   # 태그가 2x2 의 정중앙 = 격자 교차점
        return [(ids[0], G.XB[rec["c"] + 1], G.YB[rec["r"] + 1])]
    out = [(ids[0], *cell_xy(rec["r"], rec["c"]))]
    if second:
        v = second
        for _ in range(rec["rot"]):
            v = G.rot90(v)
        out.append((ids[1], *cell_xy(rec["r"] + v[0], rec["c"] + v[1])))
    return out


def tags_on_pad(p, k=0):
    _, ids, shape, _ = G.PKGS[p]
    cells, second, centered = G.parse(shape)
    if centered:
        return [(ids[0], (G.PB[1] + G.PB[2]) // 2, G.YB[2 + k // 2 % 2])]
    height = 1 + max(r for r, _ in cells)
    row = k // 2 % (G.N - height + 1)
    return [(tid, (G.PB[c] + G.PB[c + 1]) // 2,
             (G.YB[row + dr] + G.YB[row + dr + 1]) // 2)
            for tid, (dr, c) in zip(ids, [(0, 0), second])]


def grid(rec_by_letter):
    g = ["."] * (N * N)
    for letter, rec in rec_by_letter:
        for r, c in rec["cells"]:
            g[r * N + c] = letter
    return "".join(g)


# ---------------- 시나리오 ----------------
fails = []
log = []


def expect(cond, msg):
    if not cond:
        fails.append(msg)
        print("FAIL", msg)


C, X, A, B, P = (NAMES.index(c) for c in "CXABP")
ORDER0 = [NAMES.index(c) for c in G.ORDER]


class World:
    """보드 위 실제 태그 상태를 들고 프레임을 만든다."""

    def __init__(self):
        self.b = Board()
        self.on = {}        # p -> rec
        self.pad = []       # p 목록
        self.hidden = set()
        self.frames = []

    def tags(self):
        t = []
        for p, r in self.on.items():
            if p not in self.hidden:
                t += tags_on_board(p, r)
        for k, p in enumerate(self.pad):
            t += tags_on_pad(p, 2 * k)
        return t

    def tick(self, n=G.K_DEBOUNCE, key1=False, key2=False):
        d = None
        events = []
        for i in range(n):
            t = self.tags()
            d = self.b.frame(t, key1=key1 and i == 0, key2=key2 and i == 0)
            self.frames.append((t, key1 and i == 0, key2 and i == 0, d["raw"]))
            log.append(d["raw"])
            events.extend(d["E"])
        d["E"] = events
        return d


def place_pkg(w, p, rec):
    if p in w.pad:
        w.pad.remove(p)
    w.on[p] = rec


def move_then_place(w, p, rec, q=None, qrec=None):
    """추천 이행: 기존 화물 q 를 먼저 옮겨 확정(넘어가기 검사는 한 번에 한 화물씩)한 뒤 p 를 놓는다."""
    if q is not None:
        w.on[q] = qrec
        w.tick()
    place_pkg(w, p, rec)


def run_scenario():
    w = World()
    expect(w.b.boot == "ICARGO FIT\nJCXAB,011\n", f"부팅 줄 {w.b.boot!r}")
    d = w.tick(1)
    expect(d["S"][0] == "L" and d["P"] == "NNNN-" and d["M"] == "." * 25 and d["R"].endswith("-"),
           f"시작 상태 {d}")
    deliv = [0] * NP

    # 1) 추천대로 B A X C 적재 (배송 역순, 확인대 식별 -> 추천 -> 그 자리에 놓기)
    for p in reversed(ORDER0):
        w.pad.append(p)
        d = w.tick()
        expect(d["P"][p] == "K", f"{NAMES[p]} 확인대 식별 P={d['P']}")
        res = search(dict(w.on), ORDER0, deliv, p)
        expect(res is not None, f"{NAMES[p]} oracle 해 없음")
        mv, r, q, qr = res
        exp_r = grid([(NAMES[p], r)] + ([(NAMES[q].lower(), qr)] if q is not None else [])) + str(mv)
        expect(d["R"] == exp_r, f"{NAMES[p]} 추천 {d['R']} != oracle {exp_r}")
        w.pad.remove(p)                       # 집어 든 동안에도 추천이 유지되어야 함
        d = w.tick(3)
        expect(d["P"][p] == "T" and d["R"] == exp_r, f"{NAMES[p]} 옮기는 중 P={d['P']} R={d['R']}")
        move_then_place(w, p, r, q, qr)
        d = w.tick()
        expect(d["P"][p] == "O" and d["S"][4] == "1", f"{NAMES[p]} 적재 후 {d['P']} S={d['S']}")
        expect(d["R"].endswith("-"), f"{NAMES[p]} 놓은 뒤 추천이 남음 {d['R']}")
    expect(valid_layout(w.on, ORDER0, deliv), "추천만 따른 적재가 규칙 위반")
    log.append("---- 추천대로 4개 적재 완료 ----\n")

    # 2) 1개 이동이 필요한 배치: C A B 를 사람이 임의로 놓고 X 를 올림
    rnd = random.Random(7)
    for _ in range(200000):
        lay = {C: rnd.choice(recs(C)), A: rnd.choice(recs(A)), B: rnd.choice(recs(B))}
        if not valid_layout(lay, ORDER0, deliv):
            continue
        res = search(lay, ORDER0, deliv, X)
        if res and res[0] == 1:
            break
    else:
        raise RuntimeError("1개 이동 배치를 못 찾음")
    w = World()
    w.on = dict(lay)
    d = w.tick()
    expect(d["M"] == grid([(NAMES[p], r) for p, r in lay.items()]), f"수동 배치 M={d['M']}")
    d = w.tick(1, key2=True)
    expect(any(e == "MX" for e in d["E"]), f"누락 검사(X 없음) E={d['E']}")
    expect(w.b.ledr == 0x3FFFF, "누락 시 빨간 LED")
    w.pad.append(X)
    d = w.tick()
    mv, r, q, qr = res
    exp_r = grid([("X", r), (NAMES[q].lower(), qr)]) + "1"
    expect(d["R"] == exp_r, f"1개 이동 추천 {d['R']} != oracle {exp_r}")
    steps_move = w.b.last_steps
    v = d["V"].split()
    so = space_only(w.on, deliv, X)
    exp_bs = str(blocked({**w.on, X: so}, ORDER0, deliv)) if so else "-"
    expect(int(v[0]) > 0 and v[2] == exp_bs and v[3] == "0", f"V 줄 {d['V']} (공간만 기대 {exp_bs})")
    move_then_place(w, X, r, q, qr)
    d = w.tick()
    expect(d["S"][4] == "1" and d["P"][:4] == "OOOO", f"이동 후 적재 {d['S']} {d['P']}")

    # 3) 실시간 재계획: 태그 가림 -> U, 하차로 보지 않음
    w.hidden.add(B)
    d = w.tick(3)
    expect(d["P"][B] == "O" and "B" in d["M"], f"잠깐 가림은 그대로 P={d['P']} M={d['M']}")
    d = w.tick(G.U_FRAMES)
    expect(d["P"][B] == "U" and "B" in d["M"], f"오래 가림 P={d['P']} M={d['M']}")
    w.hidden.clear()
    d = w.tick()
    expect(d["P"][B] == "O", "가림 해제")

    # 4) 출발
    d = w.tick(1, key2=True)
    expect("G" in d["E"] and d["S"][0] == "D" and d["S"][1] == "C", f"출발 {d['S']} {d['E']}")
    # 5) 오하차: C 대신 길이 열린(꺼낼 수 있는) 다른 화물을 확인대에
    def free(p):
        occ = sum(r["mask"] for q, r in w.on.items() if q != p)
        return not w.on[p]["path"] & occ
    wr = next(p for p in ORDER0[1:] if free(p))
    wn = NAMES[wr]
    w_rec = w.on.pop(wr)
    w.pad.append(wr)
    d = w.tick()
    expect(d["P"][wr] == "W" and f"W{wn}" in d["E"] and w.b.ledr == 0x3FFFF, f"오하차 {d['P']} {d['E']}")
    d = w.tick(1, key1=True)
    expect(d["P"][wr] == "W" and not any(e.startswith("D") for e in d["E"]), "오하차는 인계 버튼으로 완료 안 됨")
    w.pad.remove(wr)
    w.on[wr] = w_rec
    d = w.tick()
    expect(d["P"][wr] == "O", f"{wn} 제자리 {d['P']}")
    # 5b) 안쪽 화물을 먼저 꺼내려 함 -> 넘어감(R), 되돌리면 풀림
    inner = next((p for p in ORDER0[1:] if not free(p)), None)
    if inner is not None:
        i_rec = w.on.pop(inner)
        w.pad.append(inner)
        d = w.tick()
        expect(d["P"][inner] == "R" and f"J{NAMES[inner]}" in d["E"], f"안쪽 화물 꺼냄 {d['P']} {d['E']}")
        w.pad.remove(inner)
        w.on[inner] = i_rec
        d = w.tick()
        expect(d["P"][inner] == "O" and d["S"][4] == "1", f"안쪽 화물 되돌림 {d['P']} {d['S']}")
    # 6) C 정상 하차 + 인계
    w.on.pop(C)
    w.pad.append(C)
    d = w.tick()
    expect(d["P"][C] == "H", f"인계 대기 {d['P']}")
    d = w.tick(1, key1=True)
    w.pad.remove(C)
    deliv[C] = 1
    # 7) 경유지 적재: 기본 리스트(PSTOP 1)라 C 인계와 같은 프레임에 보드가 스스로 픽업 대기 (P 는 아직 없음)
    expect("DC" in d["E"] and "QP" in d["E"] and d["P"][C] == "D" and d["S"][0] == "Q" and d["S"][2:4] == "15"
           and d["O"] == "CXPAB" and d["P"][P] == "Q", f"인계 완료 + 경유지 픽업 대기 {d['S']} {d['O']} {d['P']} {d['E']}")
    expect(w.b.hex[4] == 1 and w.b.hex[5:] == [16, 2, 0], f"HEX 진행률 20% {w.b.hex}")
    order = [NAMES.index(c) for c in d["O"]]
    w.pad.append(P)
    d = w.tick()
    res = search(dict(w.on), order, deliv, P)
    if res is None:
        expect(d["P"][P] == "Z" and d["R"].endswith("Z"), f"픽업 보류 {d['P']} {d['R']}")
        return w, steps_move
    mv, r, q, qr = res
    exp_r = grid([("P", r)] + ([(NAMES[q].lower(), qr)] if q is not None else [])) + str(mv)
    expect(d["P"][P] == "K" and d["R"] == exp_r, f"픽업 추천 {d['R']} != {exp_r}")
    move_then_place(w, P, r, q, qr)
    d = w.tick()
    expect("LP" in d["E"] and d["S"][0] == "D" and d["S"][1] == "X", f"픽업 적재 {d['S']} {d['E']}")
    expect(d["S"][3] == "5", "전체 5건")
    # 8) 나머지 배송 X P A B
    for name in "XPAB":
        p = NAMES.index(name)
        w.on.pop(p)
        w.pad.append(p)
        d = w.tick()
        expect(d["P"][p] == "H" and d["S"][4] == "1", f"{name} 하차 {d['P']} {d['S']}")
        d = w.tick(1, key1=True)
        w.pad.remove(p)
        deliv[p] = 1
        expect(f"D{name}" in d["E"], f"{name} 인계 {d['E']}")
    expect("F" in d["E"] and d["S"][0] == "F" and d["S"][2:4] == "55", f"종료 {d['S']} {d['E']}")
    expect(w.b.hex[5:] == [1, 0, 0], f"HEX 100% {w.b.hex}")
    return w, steps_move


def run_pickup_late():
    """배송 도중 픽업: C, X 를 내린 뒤 P 를 싣고 나머지(A -> P -> B)를 배송."""
    w = no_stop(World())
    deliv = [0] * NP
    for p in reversed(ORDER0):                    # 추천대로 4개 적재 (배송 역순)
        w.pad.append(p)
        w.tick()
        mv, r, q, qr = search(dict(w.on), ORDER0, deliv, p)
        move_then_place(w, p, r, q, qr)
        w.tick()
    d = w.tick(1, key2=True)
    expect("G" in d["E"], f"[늦은 픽업] 출발 {d['E']}")
    for name in "CX":                             # 1차 목적지: C, X 인계
        p = NAMES.index(name)
        w.on.pop(p)
        w.pad.append(p)
        w.tick()
        d = w.tick(1, key1=True)
        w.pad.remove(p)
        deliv[p] = 1
        expect(f"D{name}" in d["E"], f"[늦은 픽업] {name} 인계 {d['E']}")
    d = w.tick()
    expect(d["S"][:4] == "DA24", f"[늦은 픽업] 2건 인계 뒤 {d['S']}")
    d = w.tick(1, key2=True)                      # 픽업 모드
    expect("QP" in d["E"] and d["S"][0] == "Q" and d["O"] == "CXAPB" and d["S"][3] == "5",
           f"[늦은 픽업] 픽업 모드 {d['S']} {d['O']} {d['E']}")
    order = [NAMES.index(c) for c in d["O"]]
    w.pad.append(P)
    d = w.tick()
    res = search(dict(w.on), order, deliv, P)
    expect(res is not None, "[늦은 픽업] oracle 해 없음")
    mv, r, q, qr = res
    exp_r = grid([("P", r)] + ([(NAMES[q].lower(), qr)] if q is not None else [])) + str(mv)
    expect(d["P"][P] == "K" and d["R"] == exp_r, f"[늦은 픽업] 추천 {d['R']} != {exp_r}")
    w.pad.remove(P)                               # 집어 든 동안 추천 유지
    d = w.tick(3)
    expect(d["P"][P] == "T" and d["R"] == exp_r, f"[늦은 픽업] 옮기는 중 {d['P']} {d['R']}")
    move_then_place(w, P, r, q, qr)
    d = w.tick()
    expect("LP" in d["E"] and d["S"][:2] == "DA" and d["S"][4] == "1", f"[늦은 픽업] 적재 후 {d['S']} {d['E']}")
    expect(w.b.hex[5:] == [16, 4, 0], f"[늦은 픽업] 진행률 2/5 = 40% {w.b.hex}")
    for name in "APB":                            # 2차 목적지 이후: A -> P -> B
        p = NAMES.index(name)
        w.on.pop(p)
        w.pad.append(p)
        d = w.tick()
        expect(d["P"][p] == "H" and d["S"][4] == "1", f"[늦은 픽업] {name} 하차 {d['P']} {d['S']}")
        d = w.tick(1, key1=True)
        w.pad.remove(p)
        deliv[p] = 1
        expect(f"D{name}" in d["E"], f"[늦은 픽업] {name} 인계 {d['E']}")
    expect("F" in d["E"] and d["S"][2:4] == "55", f"[늦은 픽업] 종료 {d['S']} {d['E']}")
    print(f"늦은 픽업 시나리오: P 추천 {exp_r[:25]} 이동 {mv}개")
    return w


def rec_from(p, rows):
    """그림(5줄)에서 화물 p 글자가 차지한 칸과 같은 배치 기록."""
    m = sum(1 << i for i, ch in enumerate("".join(rows)) if ch == NAMES[p])
    return next(r for r in recs(p) if r["mask"] == m)


DEMO_LAYOUT = [".A.CC",
               "BAXCC",
               "BAX..",
               "BBXXX",
               "....."]

FINAL_DEMO_LAYOUT = ["AAACC",
                     "B.XCC",
                     "B.X..",
                     "BBXXX",
                     "....."]


def job_words(order, pins, pallow, pstop=0):
    """J 줄 값 27개: 화물 수, 배송 순서 화물 번호 5, P 끼울 위치, 픽업 허용, 경유지 적재(인계 n건 뒤 P)."""
    idx = [NAMES.index(c) for c in order]
    return ([len(idx)] + idx + [0] * (NP - len(idx)) + [pins, pallow, pstop] + [0] * G.NCAL)[:G.NCAL]


def inject(w, order, pins, pallow=1, pstop=0):
    """PC 가 J 줄을 보냄 -> 다음 프레임에 보드가 새 배송을 시작하고 부팅 줄 + J 확인 줄만 보냄."""
    w.b.cal, w.b.calhdr = job_words(order, pins, pallow, pstop), ord("J")
    w.b.calseq += 1
    d = w.tick(1)
    exp = f"ICARGO FIT\nJ{order},{pins}{pallow}{pstop}\n"
    expect(d["raw"] == exp, f"[배송 리스트] 주입 확인 {d['raw']!r} != {exp!r}")
    w.b.calhdr = ord("K")
    return d


def run_demo_smart_pickup(job=None):
    """시연: 빈 화물칸에 B, X를 차례로 놓고 A를 추천대로 실은 뒤 C 누락을 확인한다.
    C 자리에 P를 먼저 실으면 다음 배송인 X의 길이 막힌다.
    P를 확인대로 빼고 X를 90° 회전해 옮긴 뒤 P를 다시 싣는다.
    P 오하차를 차단한 뒤 X, P, A, B를 순서대로 인계한다.
    job = (순서, PINS[, PALLOW, PSTOP]) 이면 배송 리스트(J 줄)를 먼저 주입한다.
    PSTOP=1이면 C 인계 뒤 P 없이도 스스로 경유지 적재로 멈춘다."""
    forced = bool(job[3] if job and len(job) > 3 else not job)   # 기본 리스트는 PSTOP 1
    w = World()
    if job:
        inject(w, *job)
    deliv = [0] * NP
    d = w.tick()
    expect(d["M"] == "." * (N * N) and d["P"] == "NNNN-", f"[시연] 빈 화물칸 {d['M']} {d['P']}")
    for p in (B, X):
        w.on[p] = rec_from(p, FINAL_DEMO_LAYOUT)
        d = w.tick()
        actual_map = grid([(NAMES[q], rec) for q, rec in w.on.items()])
        expect(d["P"][p] == "O" and d["M"] == actual_map and d["S"][4:] == "10",
               f"[시연] {NAMES[p]} 시작 배치 {d['M']} {d['P']} {d['S']}")

    a_rec = rec_from(A, FINAL_DEMO_LAYOUT)
    w.pad.append(A)
    d = w.tick()
    expect(d["P"][A] == "K" and d["R"] == grid([("A", a_rec)]) + "0", f"[시연] A 점선 {d['P']} {d['R']}")
    place_pkg(w, A, a_rec)
    d = w.tick()
    loading_map = "".join(FINAL_DEMO_LAYOUT).replace("C", ".")
    expect(d["P"][A] == "O" and d["M"] == loading_map, f"[시연] A 추천대로 적재 {d['P']} {d['M']}")

    d = w.tick(1, key2=True)
    expect(d["S"][0] == "L" and "MC" in d["E"], f"[시연] C 누락 {d['S']} {d['E']}")

    c_rec = rec_from(C, FINAL_DEMO_LAYOUT)
    w.pad.append(C)
    d = w.tick()
    expect(d["P"][C] == "K" and d["R"] == grid([("C", c_rec)]) + "0", f"[시연] C 점선 {d['P']} {d['R']}")
    place_pkg(w, C, c_rec)
    d = w.tick()
    expect(d["M"] == "".join(FINAL_DEMO_LAYOUT) and d["S"][4] == "1", f"[시연] 적재 {d['M']} {d['S']}")
    d = w.tick(1, key2=True)
    expect("G" in d["E"], f"[시연] 출발 {d['E']}")

    w.on.pop(C)
    w.pad.append(C)
    d = w.tick()
    expect(d["P"][C] == "H", f"[시연] C 인계 대기 {d['P']}")
    d = w.tick(1, key1=True)
    w.pad.remove(C)
    deliv[C] = 1
    expect("DC" in d["E"], f"[시연] C 인계 {d['E']}")
    expect(("QP" in d["E"]) == forced, f"[시연] 경유지 자동 멈춤 {d['E']} (PSTOP {forced})")
    d = w.tick()
    if forced:
        expect(d["S"][:4] == "QX15" and d["P"][P] == "Q" and d["O"] == "CXPAB",
               f"[시연] P가 오기 전 1/5건·픽업 대기 {d['S']} {d['P']} {d['O']}")

    w.pad.append(P)
    d = w.tick()
    expect(("QP" in d["E"]) != forced and d["O"] == "CXPAB", f"[시연] 자동 픽업 {d['E']} {d['O']}")
    order = [NAMES.index(c) for c in d["O"]]
    mv, p_rec, q, x_rec = search(w.on, order, deliv, P)
    exp_r = grid([("P", p_rec), (NAMES[q].lower(), x_rec)]) + "1"
    expect(mv == 1 and q == X, f"[시연] oracle 이 X 1개 이동이 아님: {mv} {q}")
    expect(d["P"][P] == "K" and d["R"] == exp_r, f"[시연] 추천 {d['R']} != {exp_r}")
    expect(d["V"].split()[2:] == ["1", "0"], f"[시연] 공간만 1개 막힘 -> 추천 0개 여야 함: {d['V']}")
    expect(p_rec["mask"] == c_rec["mask"], "[시연] P를 C가 빠진 자리에 놓아야 함")
    expect((x_rec["rot"] - w.on[X]["rot"]) % 4 in (1, 3), "[시연] X를 90° 돌리는 배치여야 함")

    place_pkg(w, P, p_rec)
    d = w.tick()
    expect(d["S"][0] == "Q" and d["S"][4] == "0" and d["P"][P] == "Y" and "LP" not in d["E"],
           f"[시연] P가 X 길을 막으면 P 먼저 빼기(Y) {d['S']} {d['P']} {d['E']}")
    expect(d["R"] == exp_r, f"[시연] P를 놓은 뒤에도 X 이동 추천 유지 {d['R']}")
    before_map = d["M"]
    before_blocked = blocked(w.on, order, deliv)

    w.on.pop(P)
    w.pad.append(P)
    d = w.tick()
    expect(d["P"][P] == "K" and d["R"] == exp_r, f"[시연] P를 뺀 뒤 추천 {d['P']} {d['R']}")
    w.on[X] = x_rec
    d = w.tick()
    expect(d["P"][X] == "O" and not d["E"], f"[시연] X 이동은 정상 {d['P']} {d['E']}")
    expect(d["R"] == grid([("P", p_rec)]) + "0", f"[시연] X 이동 뒤 P 자리 {d['R']}")
    place_pkg(w, P, p_rec)
    d = w.tick()
    expect("LP" in d["E"] and d["S"][:2] == "DX" and d["S"][4] == "1", f"[시연] P 적재 {d['S']} {d['E']}")
    expect(before_map.count(".") == d["M"].count(".") == N * N - 16,
           f"[시연] 재배치 전후 점유 16칸 유지 {before_map} → {d['M']}")
    after_blocked = blocked(w.on, order, deliv)
    expect((before_blocked, after_blocked) == (1, 0),
           f"[시연] 실제 배치의 막힌 경로 수 {before_blocked} → {after_blocked}")

    w.on.pop(P)
    w.pad.append(P)
    d = w.tick()
    expect(d["P"][P] == "W" and "WP" in d["E"] and w.b.ledr == 0x3FFFF,
           f"[시연] 다음 배송 X 대신 P를 내리면 오하차 {d['P']} {d['E']}")
    d = w.tick(1, key1=True)
    expect(d["S"][:4] == "DX15" and d["P"][P] == "W" and not any(e.startswith("D") for e in d["E"]),
           f"[시연] P 오하차 인계 거부 {d['S']} {d['P']} {d['E']}")
    place_pkg(w, P, p_rec)
    d = w.tick()
    expect(d["P"][P] == "O", f"[시연] P 원위치 {d['P']}")

    for name in "XPAB":
        p = NAMES.index(name)
        w.on.pop(p)
        w.pad.append(p)
        d = w.tick()
        expect(d["P"][p] == "H", f"[시연] {name} 하차 {d['P']}")
        d = w.tick(1, key1=True)
        w.pad.remove(p)
        expect(f"D{name}" in d["E"], f"[시연] {name} 인계 {d['E']}")
    expect("F" in d["E"] and d["S"][:4] == "F-55" and w.b.hex[5:] == [1, 0, 0],
           f"[시연] 종료 5/5건·100% {d['S']} {d['E']} {w.b.hex}")
    g = exp_r[:25]
    print("시연 시나리오(재배치 픽업) 추천:\n" + "\n".join("    " + g[i:i + 5] for i in range(0, 25, 5)))
    return w


def run_job(stops, pickup_stop=None):
    """배송 리스트 하나를 끝까지. stops = 배송지별 하차 화물 (예 ["C", "XP", "AB"]),
    pickup_stop = P 를 싣는 배송지 번호(그 배송지 하차 뒤, 1부터). 반환: 끝까지 갔으면 True."""
    final = "".join(stops)
    init = final.replace("P", "") if pickup_stop else final
    pins = final.index("P") if pickup_stop else 0
    tag = f"[배송 리스트 {'/'.join(stops)} 픽업@{pickup_stop}]"
    pstop = len("".join(stops[:pickup_stop])) if pickup_stop else 0   # 경유지 = 인계 pstop 건 뒤
    w = World()
    inject(w, init, pins, int(bool(pickup_stop)), pstop)
    deliv = [0] * NP
    order = [NAMES.index(c) for c in init]

    def follow(p, order):
        """확인대의 p 에 대한 보드 추천 == oracle 이면 그대로 따라 놓음. 해가 없으면 Z 확인 후 False."""
        d = w.tick()
        res = search(dict(w.on), order, deliv, p)
        if res is None:
            expect(d["R"].endswith("Z"), f"{tag} {NAMES[p]} 해 없음인데 {d['R']}")
            return False
        mv, r, q, qr = res
        exp_r = grid([(NAMES[p], r)] + ([(NAMES[q].lower(), qr)] if q is not None else [])) + str(mv)
        expect(d["R"] == exp_r, f"{tag} {NAMES[p]} 추천 {d['R']} != {exp_r}")
        move_then_place(w, p, r, q, qr)
        return True

    for p in reversed(order):                     # 늦게 내릴 화물부터 싣는다 (문으로만 드나듦)
        w.pad.append(p)
        if not follow(p, order):
            return False
        w.tick()
    d = w.tick(1, key2=True)
    expect("G" in d["E"], f"{tag} 출발 {d['E']} {d['S']}")
    for si, stop in enumerate(stops, 1):
        for name in stop:
            p = NAMES.index(name)
            w.on.pop(p)
            w.pad.append(p)
            d = w.tick()
            expect(d["P"][p] == "H", f"{tag} {name} 하차 {d['P']} {d['S']}")
            d = w.tick(1, key1=True)
            w.pad.remove(p)
            deliv[p] = 1
            expect(f"D{name}" in d["E"], f"{tag} {name} 인계 {d['E']}")
        if si == pickup_stop:
            evs = d["E"] + w.tick()["E"]              # P 를 올리기 전에 보드가 스스로 경유지 적재로 멈춤
            expect("QP" in evs, f"{tag} 경유지 자동 픽업 {evs} {d['S']}")
            other = NAMES.index(stops[si][0]) if si < len(stops) and stops[si][0] != "P" else None
            if other is not None:                     # 경유지 적재 중에는 다음 화물을 확인대에 올려 KEY1 눌러도 인계 금지
                rec = w.on.pop(other)
                w.pad.append(other)
                w.tick()
                d = w.tick(1, key1=True)
                expect(f"D{NAMES[other]}" not in d["E"], f"{tag} 경유지 적재 중 인계 {d['E']}")
                w.pad.remove(other)
                w.on[other] = rec
                w.tick()
            w.pad.append(P)
            d = w.tick()
            expect(d["O"] == final, f"{tag} 픽업 순서 {d['O']} != {final} {d['E']}")
            if not follow(P, [NAMES.index(c) for c in final]):
                return False
            d = w.tick()
            expect("LP" in d["E"], f"{tag} 픽업 적재 {d['E']} {d['S']} {d['P']}")
    n = len(final)
    expect("F" in d["E"] and d["S"][2:4] == f"{n}{n}", f"{tag} 종료 {d['S']} {d['E']}")
    return True


def run_demo_list():
    """대시보드 「시연 리스트」(적재 C X A B / 1: A, 픽업 P / 2: B / 3: X / 4: P / 5: C) 를 주입하고
    전부 보드 추천대로 실어 끝까지. 적재 때 X·C 를, 경유지 P 때 C 를 한 칸씩 옮기는 추천이 나온다."""
    tag = "[시연 리스트]"
    w = World()
    inject(w, "ABXC", 3, 1, 1)
    order = [NAMES.index(c) for c in "ABXC"]
    final = [NAMES.index(c) for c in "ABXPC"]
    deliv = [0] * NP
    moved = {}

    def load(p, o):
        w.pad.append(p)
        d = w.tick()
        mv, r, q, qr = search(dict(w.on), o, deliv, p)
        exp_r = grid([(NAMES[p], r)] + ([(NAMES[q].lower(), qr)] if q is not None else [])) + str(mv)
        expect(d["R"] == exp_r, f"{tag} {NAMES[p]} 추천 {d['R']} != {exp_r}")
        moved[NAMES[p]] = NAMES[q] if q is not None else "-"
        move_then_place(w, p, r, q, qr)
        return w.tick()

    for p in reversed(order):
        if p == A:
            d = w.tick(1, key2=True)
            expect("MA" in d["E"] and "G" not in d["E"] and d["S"][0] == "L",
                   f"{tag} A 누락 차단 {d['S']} {d['E']}")
        d = load(p, order)
    expect(d["M"] == "..CCA..CCA..XBA..XB.XXXBB", f"{tag} 출발 전 배치 {d['M']}")
    w.pad.append(P)
    d = w.tick()
    expect("WP" in d["E"] and d["P"][P] == "W", f"{tag} 출발 전 P 경고 {d['P']} {d['E']}")
    w.pad.remove(P)
    w.tick()
    d = w.tick(1, key2=True)
    expect("G" in d["E"], f"{tag} 출발 {d['E']}")

    def drop(name):
        q = NAMES.index(name)
        w.on.pop(q)
        w.pad.append(q)
        d = w.tick()
        expect(d["P"][q] == "H", f"{tag} {name} 하차 {d['P']}")
        d = w.tick(1, key1=True)
        w.pad.remove(q)
        deliv[q] = 1
        expect(f"D{name}" in d["E"], f"{tag} {name} 인계 {d['E']}")
        return d

    d = drop("A")
    expect("QP" in d["E"] and d["S"][:4] == "QB15" and d["O"] == "ABXPC", f"{tag} 경유지 멈춤 {d['S']} {d['O']} {d['E']}")
    w.tick()
    d = load(P, final)
    expect("LP" in d["E"] and d["M"] == ".CCPP.CCPP..XB...XB.XXXBB", f"{tag} P 적재 {d['E']} {d['M']}")
    expect(moved == {"C": "-", "X": "-", "B": "X", "A": "C", "P": "C"}, f"{tag} 옮긴 화물 {moved}")
    for name in "BXPC":
        d = drop(name)
    expect("F" in d["E"] and d["S"][2:4] == "55", f"{tag} 종료 {d['S']} {d['E']}")
    print("시연 리스트 검사: A→B→X→P→C, 적재 B(X 이동)·A(C 이동), 경유지 P(C 이동), 5/5 종료")
    return w


def run_jobs():
    """배송 리스트 주입: 시연과 같은 리스트는 기본 동작과 출력이 같고, 다른 순서·부분 적재·픽업 위치도 처리."""
    import itertools
    done = skipped = 0
    for i, perm in enumerate(itertools.permutations("CXAB")):
        perm = "".join(perm)
        k = 1 + i % 3                              # P 를 싣는 배송지
        drop = k + i % 2                           # P 를 내리는 자리 (k 바로 다음 배송지 또는 그다음)
        stops = list(perm[:drop]) + ["P"] + list(perm[drop:])
        for st, ps in ((list(perm), None), (stops, k)):
            if run_job(st, ps):
                done += 1
            else:
                skipped += 1
    for st, ps in ((["X", "A"], None), (["C", "X", "P", "A", "B"], 1), (["B", "PC"], 1), (["A", "PC"], 1), (["XA", "B", "PC"], 2)):
        expect(run_job(st, ps), f"[배송 리스트] {st} 끝까지 못 감")
        done += 1
    w = World()                                    # 픽업 없는 리스트: 배송 중 P 를 올려도 오하차
    inject(w, "XA", 0, 0)
    w.on = {p: rec_from(p, DEMO_LAYOUT) for p in (X, A)}
    w.tick()
    expect("G" in w.tick(1, key2=True)["E"], "[배송 리스트] XA 출발")
    w.pad.append(P)
    d = w.tick()
    expect(d["S"][0] == "D" and d["P"][P] == "W" and "QP" not in d["E"], f"[배송 리스트] 픽업 금지 {d['S']} {d['P']} {d['E']}")
    for bad in ([5] + [0] * 7, [2, 1, 1, 0, 0, 0, 0, 1], [1, 5, 0, 0, 0, 0, 0, 1], [1, 0, 0, 0, 0, 0, 6, 1], [1, 0, 0, 0, 0, 0, 0, 2]):
        b = Board()                                # 틀린 리스트는 무시 (재시작 없이 프레임 계속)
        b.cal, b.calhdr, b.calseq = bad + [0] * (G.NCAL - 8), ord("J"), 1
        d = b.frame([])
        expect("I" not in d and d.get("O") == "CXAB", f"[배송 리스트] 틀린 값 {bad} 무시 안 됨 {d['raw'][:40]!r}")
    expect(done == 53 and skipped == 0, f"배송 리스트 완주 {done}/53")
    print(f"배송 리스트 검사: {done}/53 완료, 건너뜀 {skipped}개, 픽업 금지·잘못된 값 무시 확인")


def run_pad_conservative():
    """확인대는 넓게: 화물칸 오른쪽 끝보다 오른쪽이면 높이·끝 상관없이, 태그 하나만 보여도 확인대."""
    xb5, xm4 = G.XB[5], (G.XB[4] + G.XB[5]) // 2
    p_tag = G.PKGS[P][1][0]
    n = 0
    for x, y in ((2 * xb5 - xm4 + 2, 120), (G.XPAD + 20, 120), (319, 0), (300, 239), (230, 5), (260, 200)):
        w = start_layout()                         # 시연 배치에서 출발 -> C 인계 -> 이상한 자리에 P
        w.tick(1, key2=True)
        w.on.pop(C)
        w.pad.append(C)
        w.tick()
        w.tick(1, key1=True)
        w.pad.clear()
        w.tick()
        d = None
        evs = []
        for _ in range(G.K_DEBOUNCE):
            d = w.b.frame(w.tags() + [(p_tag, x, y)])
            evs += d["E"]
        expect("QP" in evs and d["P"][P] == "K", f"[확인대] P 태그 ({x},{y}) 를 확인대로 못 봄 {d['P']} {evs}")
        n += 1
    w = start_layout()                             # X 가 현재 대상: 확인대에서 태그 하나가 가려져도 인계 대기
    w.tick(1, key2=True)
    w.on.pop(C)
    w.pad.append(C)
    w.tick()
    w.tick(1, key1=True)
    w.pad.clear()
    w.on.pop(X)
    for _ in range(G.K_DEBOUNCE):
        d = w.b.frame(w.tags() + [(G.PKGS[X][1][1], 300, 230)])
    expect(d["P"][X] == "H", f"[확인대] X 태그 하나만 보여도 인계 대기여야 함 {d['P']}")
    b = Board()                                    # 적재 중: A 를 확인대 맨 위(화물칸 높이 밖)에 눕힘
    for _ in range(G.K_DEBOUNCE):
        d = b.frame([(G.PKGS[A][1][0], 215, 3), (G.PKGS[A][1][1], 290, 3)])
    expect(d["P"][A] == "K", f"[확인대] A 를 확인대 위쪽 끝에서 못 봄 {d['P']}")
    print(f"확인대 넓게 보기 검사: P 자리 {n}곳, X 태그 하나, A 위쪽 끝")


def run_recognition():
    """모든 화물을 모든 위치·회전에 하나씩 놓고(좌표 +-8 px 흔들림) 지도가 그 칸과 같은지."""
    rnd = random.Random(3)
    b = Board()
    n = 0
    for p in range(NP):
        for rec in recs(p):
            d = None
            for _ in range(G.K_DEBOUNCE):
                tags = [(i, x + rnd.randint(-8, 8), y + rnd.randint(-8, 8)) for i, x, y in tags_on_board(p, rec)]
                d = b.frame(tags)
            exp = grid([(NAMES[p], rec)])   # 가려진 다른 화물은 자리를 유지하므로 이 화물 칸만 비교
            d["M"] = "".join(ch if ch == NAMES[p] else "." for ch in d["M"])
            expect(d["M"] == exp, f"인식 {NAMES[p]} rot{rec['rot']} ({rec['r']},{rec['c']}): {d['M']} != {exp}")
            n += 1
    expect(n == 176, f"태그 좌표 검사 사례 {n}/176")
    print(f"태그 좌표 처리: {n}/176 판정 (위치·회전, 최대 ±8 px)")


def cal_words(dx, dy):
    """cal_rx 로 보낼 27개: QB(YB, XB), QC(행·열 가운데 + 끝), CALX(XPAD, PB1, PB2). 화면을 dx, dy 만큼 민 값."""
    xb, yb = [x + dx for x in G.XB], [y + dy for y in G.YB]
    mid = lambda b: [(b[k] + b[k + 1]) // 2 for k in range(5)] + [b[5]]
    xpad = G.XPAD + dx
    pb = [xb[5] + (xpad - xb[5]) * k // 3 for k in range(3)]
    return yb + xb + mid(yb) + mid(xb) + [xpad, pb[1], pb[2]]


def run_calibration():
    """PC 보정값(cal_rx): 부팅 K 줄, 새 값 복사와 K 확인, 민 좌표로 화물칸·확인대 인식."""
    b = Board()
    d = b.frame([])
    expect(d.get("K") == ",".join(map(str, cal_words(0, 0))) + ";000", f"부팅 K 줄 {d.get('K')}")
    expect("K" not in b.frame([]), "K 줄은 바뀔 때만")
    dx, dy = 20, -10
    b.cal, b.calseq = cal_words(dx, dy), 1
    d = b.frame([])
    expect(d.get("K") == ",".join(map(str, cal_words(dx, dy))) + ";000", f"보정 K 줄 {d.get('K')}")
    n = 0
    for p in range(NP):
        for rec in recs(p):
            for _ in range(G.K_DEBOUNCE):
                d = b.frame([(i, x + dx, y + dy) for i, x, y in tags_on_board(p, rec)])
            exp = grid([(NAMES[p], rec)])
            got = "".join(ch if ch == NAMES[p] else "." for ch in d["M"])
            expect(got == exp, f"보정 인식 {NAMES[p]} rot{rec['rot']} ({rec['r']},{rec['c']}): {got} != {exp}")
            n += 1
    for p in (C, X):                               # 새 보드마다 적재 전 상태에서 확인대 인식
        b = Board()
        b.cal, b.calseq = cal_words(dx, dy), 7
        for _ in range(G.K_DEBOUNCE):
            d = b.frame([(i, x + dx, y + dy) for i, x, y in tags_on_pad(p)])
        expect(d["P"][p] == "K", f"보정 뒤 확인대 {NAMES[p]}: {d['P']}")
    print(f"보정 검사: K 줄, 민 좌표 배치 {n}개, 확인대")


def no_stop(w):
    """기본 리스트에서 경유지 자동 멈춤만 끈 J 줄(CXAB, P 현재 대상 뒤, 픽업 허용, PSTOP 0)."""
    inject(w, "CXAB", 0, 1, 0)
    return w


def start_layout(rows=DEMO_LAYOUT):
    w = no_stop(World())
    w.on = {p: rec_from(p, rows) for p in ORDER0}
    w.tick()
    return w


def run_reload():
    """1개 이동으로도 P 자리가 없으면 재적재: 적재 모드로 돌아가 남은 화물을 꺼냈다가
    늦게 내릴 것부터 보드 추천대로 다시 싣고 KEY2 출발 -> 끝까지 배송."""
    hold = [".....", ".XXX.", "BXCC.", "BXCC.", "BBAAA"]
    w = start_layout(hold)
    expect("G" in w.tick(1, key2=True)["E"], "[재적재] HOLD 배치는 처음에는 순차 하차 가능")
    w.pad.append(P)
    d = w.tick()
    expect(d["S"][0] == "L" and d["O"] == "CPXAB" and "ZP" in d["E"] and "AP" in d["E"],
           f"[재적재] 1개 이동으로도 안 되면 적재 모드로 {d['S']} {d['O']} {d['E']}")
    out = reload_all(w, d, [0] * NP, "[재적재]")
    print(f"재적재 검사: P 자리 없음 -> 적재 모드, {out}개 꺼내 다시 실음 -> {d['O']} 끝까지", end="")
    rnd = random.Random(3)
    n = 0
    while n < 12:                                 # 무작위 순서·배치, 앞 k 건 인계 뒤 경유지 P 가 1개 이동으로 안 되는 경우
        order = rnd.sample(range(4), 4)
        lay, occ = {}, 0
        for q in reversed(order):                 # 문으로만 실은 배치
            opts = [r for r in recs(q) if not (r["mask"] | r["path"]) & occ]
            if not opts:
                break
            lay[q] = rnd.choice(opts)
            occ |= lay[q]["mask"]
        if len(lay) < 4 or not check(lay, order, [0] * NP):
            continue
        k = rnd.randint(1, 3)
        pins = rnd.randint(k, 4)
        final = order[:pins] + [P] + order[pins:]
        deliv = [1 if q in order[:k] else 0 for q in range(NP)]
        rest = {q: r for q, r in lay.items() if not deliv[q]}
        if search(dict(rest), final, deliv, P) is not None:
            continue
        w = World()
        inject(w, "".join(NAMES[q] for q in order), pins, 1, k)
        w.on = dict(lay)
        w.tick()
        tag = f"[재적재 {''.join(NAMES[q] for q in final)} 인계 {k}]"
        d = w.tick(1, key2=True)
        expect("G" in d["E"], f"{tag} 출발 {d['E']}")
        for q in order[:k]:
            w.on.pop(q)
            w.pad.append(q)
            w.tick()
            d = w.tick(1, key1=True)
            w.pad.remove(q)
        expect(d["S"][0] == "Q", f"{tag} 경유지 멈춤 {d['S']} {d['E']}")
        w.pad.append(P)
        d = w.tick()
        expect(d["S"][0] == "L" and "AP" in d["E"], f"{tag} 재적재 진입 {d['S']} {d['E']}")
        reload_all(w, d, deliv, tag)
        n += 1
    print(f", 무작위 {n}개 (인계 뒤 재적재) 끝까지")


def reload_all(w, d, deliv, tag):
    """재적재 모드에서: 남은 화물을 문 쪽부터 확인대로 꺼내고, 늦게 내릴 것부터 보드 추천대로 다시 싣고,
    KEY2 출발 뒤 끝까지 인계. 꺼낸 개수 반환."""
    final = [NAMES.index(c) for c in d["O"]]
    deliv = list(deliv)
    out = 0
    while w.on:                                   # 문 쪽부터 확인대를 거쳐 꺼냄 (넘어가기 금지 지킴)
        occ = lambda q: sum(r["mask"] for k, r in w.on.items() if k != q)
        q = next(k for k, r in w.on.items() if not r["path"] & occ(k))
        w.on.pop(q)
        w.pad.append(q)
        d = w.tick()
        expect(d["P"][q] == "K", f"{tag} {NAMES[q]} 꺼내 확인대 {d['P']}")
        w.pad.remove(q)
        w.tick()
        out += 1
    for q in reversed(final):                     # 늦게 내릴 것부터 다시 실음
        if deliv[q]:
            continue
        if q not in w.pad:
            w.pad.append(q)
        d = w.tick()
        res = search(dict(w.on), final, deliv, q)
        expect(res is not None, f"{tag} {NAMES[q]} oracle 해 없음")
        if res is None:
            return out
        mv, r, q2, qr = res
        exp_r = grid([(NAMES[q], r)] + ([(NAMES[q2].lower(), qr)] if q2 is not None else [])) + str(mv)
        expect(d["R"] == exp_r, f"{tag} {NAMES[q]} 추천 {d['R']} != {exp_r}")
        move_then_place(w, q, r, q2, qr)
        w.tick()
    d = w.tick(1, key2=True)
    nd = sum(deliv)
    expect("G" in d["E"] and d["S"][0] == "D" and d["S"][2:4] == f"{nd}{len(final)}", f"{tag} 다시 출발 {d['S']} {d['E']}")
    for q in final:
        if deliv[q]:
            continue
        w.on.pop(q)
        w.pad.append(q)
        d = w.tick()
        expect(d["P"][q] == "H", f"{tag} {NAMES[q]} 하차 {d['P']} {d['S']}")
        d = w.tick(1, key1=True)
        w.pad.remove(q)
        expect(f"D{NAMES[q]}" in d["E"], f"{tag} {NAMES[q]} 인계 {d['E']}")
    expect("F" in d["E"], f"{tag} 종료 {d['S']} {d['E']}")
    return out


def run_motion_regressions(job=None):
    """메인 시연에서는 생략한 경로 위반과 픽업 버튼 오입력을 확인한다."""
    w = World()
    if job:
        inject(w, *job)
    w.on = {p: rec_from(p, DEMO_LAYOUT) for p in ORDER0}
    w.tick()
    expect("G" in w.tick(1, key2=True)["E"], "경로 위반 검사 시작: 정상 출발")

    a_rec = w.on.pop(A)
    w.pad.append(A)
    d = w.tick()
    expect(d["P"][A] == "R" and "JA" in d["E"] and w.b.ledr == 0x3FFFF, f"A 경로 위반 {d['P']} {d['E']}")
    expect(w.tick(1, key1=True)["S"][:4] == "DC04", "경로를 위반한 화물이 있으면 인계 금지")
    place_pkg(w, A, a_rec)
    d = w.tick()
    expect(d["P"][A] == "O", f"A 원위치 {d['P']}")

    w.on.pop(C)
    w.pad.append(C)
    w.tick()
    expect("DC" in w.tick(1, key1=True)["E"], "정상 C 인계")
    w.pad.remove(C)
    w.tick()
    w.pad.append(P)
    d = w.tick()
    exp_r = d["R"]
    d = w.tick(1, key2=True)
    expect(d["S"][0] == "Q" and "CP" not in d["E"], f"픽업 직후 KEY2로 취소 금지 {d['S']} {d['E']}")
    w.pad.remove(P)
    d = w.tick(3)
    expect(d["P"][P] == "T" and d["R"] == exp_r, f"P가 이동 중이어도 추천 유지 {d['P']} {d['R']}")

    _, p_rec, _, x_rec = search(w.on, [C, X, P, A, B], [1, 0, 0, 0, 0], P)
    place_pkg(w, P, p_rec)
    w.tick()
    old_x = w.on[X]
    w.on[X] = x_rec
    d = w.tick()
    expect(d["P"][X] == "R" and "JX" in d["E"], f"P를 넘은 X 이동 금지 {d['P']} {d['E']}")
    w.on[X] = old_x
    d = w.tick()
    expect(d["P"][X] == "O" and d["P"][P] == "Y", f"X 원위치 후 P를 빼기 전까지 픽업 보류 {d['P']}")


def run_guard_regressions():
    w = start_layout()
    w.hidden.add(B)
    d = w.tick(G.U_FRAMES + G.K_DEBOUNCE)
    expect(d["P"][B] == "U" and "B" in d["M"], "미확인 상태에서도 마지막 위치 보존")
    d = w.tick(1, key2=True)
    expect(d["S"][0] == "L" and "MB" in d["E"], "미확인 화물이 있으면 출발 금지")
    w.hidden.clear()
    d = w.tick(1, key2=True)
    expect(d["S"][0] == "L" and "MB" in d["E"], "복귀 위치가 아직 확정되지 않았으면 출발 금지")
    w.tick()
    expect("G" in w.tick(1, key2=True)["E"], "모두 다시 확인되면 출발 가능")

    old_c = w.on.pop(C)
    w.pad.append(C)
    expect(w.tick()["P"][C] == "H", "C가 확인대에 있으면 인계 대기")
    place_pkg(w, C, old_c)
    d = w.tick(1, key1=True)
    expect(d["S"][:4] == "DC04" and "DC" not in d["E"], "C를 돌려놓은 첫 프레임에서 인계 금지")
    w.on.pop(C)
    near_edge = (G.PB[0] + 1, G.YB[2])
    for _ in range(G.K_DEBOUNCE):
        d = w.b.frame(w.tags() + [(G.PKGS[C][1][0], *near_edge)])
    expect(d["P"][C] == "H", "확인대에서는 칸이 안 맞아도 태그만 보이면 확인대")
    w.pad.append(C)
    w.tick()
    expect("DC" in w.tick(1, key1=True)["E"], "정상 확인대 인계 가능")
    w.pad.clear()
    w.on.pop(X)
    x_ids = G.PKGS[X][1]
    one = [(x_ids[0], G.PB[0] + 7, G.YB[1] + 5)]     # 비스듬히 놓여 태그 하나만, 칸과 무관한 자리
    for _ in range(G.K_DEBOUNCE):
        d = w.b.frame(w.tags() + one)
    expect(d["P"][X] == "H", f"확인대에 X 태그 하나만 보여도 확인대 {d['P']}")
    d = w.b.frame(w.tags() + one, key1=True)
    expect("DX" in d["E"], f"확인대 태그 하나로 X 인계 {d['E']}")

    w = start_layout()
    w.on[C] = rec_from(C, [".CC..", ".CC..", ".....", ".....", "....."])
    d = w.tick()
    expect(d["S"][4] == "0", "관측 점유가 겹치면 적재 배치 실패")
    d = w.tick(1, key2=True)
    expect(d["S"][0] == "L" and "B" in d["E"], "중첩된 배치에서 출발 금지")

    w = start_layout(["B.XXX", "B.XCC", "BBXCC", ".AAA.", "....."])   # P 자리가 있는 배치 (없으면 재적재로 감)
    w.tick(1, key2=True)
    w.pad.append(P)
    w.tick(20)
    d = w.tick(1, key2=True)
    expect(d["S"][0] == "D" and d["E"] == ["CP"], "P를 놓은 채 취소해도 자동 재진입 금지")
    expect(w.tick()["S"][0] == "D", "확인대에 취소한 P가 남아도 배송 유지")
    w.pad.clear()
    w.tick()
    w.pad.append(P)
    expect("QP" in w.tick()["E"], "취소한 P를 뺐다 놓으면 자동 픽업")
    w.on.pop(C)
    w.pad.append(C)
    w.tick()
    expect("DC" not in w.tick(1, key1=True)["E"], "픽업 중에 KEY1을 눌러도 인계 금지")

    w = start_layout()
    w.tick(1, key2=True)
    w.on.pop(C)
    w.pad.append(C)
    w.tick()
    start = len(w.b.tx)
    w.b.sensor_error = True
    w.b.run()
    w.b.k[0] += 1
    w.b.run()
    expect(w.b.tx[start:] == b"X\n" and w.b.ledr == 0x3FFFF and w.b.ledg == 0,
           "센서 오류는 한 번만 보고하고 LED를 오류로 표시")
    d = w.tick()
    expect(d["S"][:4] == "DC04" and d["P"][C] == "H" and "DC" not in d["E"],
           "센서 복구 시 오류 중의 KEY1 입력 폐기")
    expect("DC" in w.tick(1, key1=True)["E"], "센서 복구 후에는 정상 인계")

    run_reload()

    w = start_layout(["B.XXX", "B.XCC", "BBXCC", ".AAA.", "....."])
    w.tick(1, key2=True)
    old_c = w.on.pop(C)
    w.pad.append(C)
    w.tick()
    w.tick(1, key1=True)
    w.pad[:] = [P]
    w.tick()
    _, r, q, qr = search(w.on, [C, X, P, A, B], [1, 0, 0, 0, 0], P)
    original = next(pos for pos in recs(P) if pos["mask"] == old_c["mask"])
    place_pkg(w, P, original)
    d = w.tick()
    expect(d["P"][P] in "JY" and d["R"] == grid([("P", r), (NAMES[q].lower(), qr)]) + "1",
           f"다른 픽업 위치가 필요해도 추천을 계속 표시 {d['P']} {d['R']}")
    w.on.pop(P)
    w.pad.append(P)
    w.tick()
    w.on[q] = qr
    d = w.tick()
    expect(d["R"] == grid([("P", r)]) + "0", "추천 이행 후 필요한 기존 화물 이동은 0개")
    place_pkg(w, P, r)
    expect("LP" in w.tick()["E"], "P를 확인대로 옮겨 수정하는 배치도 픽업 완료")

    # 넘어가기 금지(적재): 이미 실린 B 뒤(문 반대쪽)로 A 를 넣으면 R, 출발 금지, 확인대로 되돌리면 풀림
    w = World()
    rb = next(r for r in recs(B) if min(c for _, c in r["cells"]) >= 2)   # 사람이 미리 가운데쯤 놓은 B
    w.on[B] = rb
    w.tick()
    w.pad.append(A)
    w.tick()
    behind = next(r for r in recs(A) if not r["mask"] & rb["mask"] and r["path"] & rb["mask"])
    place_pkg(w, A, behind)
    d = w.tick()
    expect(d["P"][A] == "R" and "JA" in d["E"] and d["S"][4] == "0", f"B 를 넘어 A 적재 {d['P']} {d['E']} {d['S']}")
    expect("G" not in w.tick(1, key2=True)["E"], "넘어간 화물이 있으면 출발 금지")
    w.on.pop(A)
    w.pad.append(A)
    d = w.tick()
    expect(d["P"][A] == "K" and d["S"][4] == "1", f"A 를 확인대로 되돌리면 풀림 {d['P']} {d['S']}")
    print("상태 판정 회귀 검사: 출발, 인계, 점유 중첩, 픽업 취소, 센서 복구, HOLD, 넘어가기 금지")


def normalize_output(raw):
    """ISS와 RTL의 UART 출력에서 실행 사이클 수만 비교 대상에서 제외."""
    return re.sub(r"^(V\d+) \d+", r"\1 #", raw, flags=re.M)


def compare_rtl(out, require_finish=True):
    expected = normalize_output((out / "expect.txt").read_text(encoding="ascii")).splitlines()
    actual = normalize_output((out / "rtl_out.txt").read_text(encoding="ascii")).splitlines()
    if not actual:
        raise SystemExit("RTL UART 출력이 비어 있습니다.")
    if actual != expected:
        for index in range(max(len(expected), len(actual))):
            a = expected[index] if index < len(expected) else "<줄 없음>"
            b = actual[index] if index < len(actual) else "<줄 없음>"
            if a != b:
                raise SystemExit(f"RTL/ISS 불일치 {index + 1}번째 줄: 기대 {a} / 실제 {b}")
    if require_finish and (not any(line.startswith("SF-55") for line in actual) or "EF" not in actual):
        raise SystemExit("RTL에서 5건 배송 완료 이벤트를 확인하지 못했습니다.")
    tail = ", A→B→X→P→C 5/5 완료" if require_finish else ""
    print(f"RTL == ISS: UART {len(actual)}줄 일치{tail}")


def export_rtl(w, out, *, latest=True, nframes=None):
    """정상 시연의 센서/버튼 입력과 UART 기대 출력을 함께 기록."""
    lines = []
    if latest:
        payload = "J" + "".join(f"{word:03X}" for word in job_words("ABXC", 3, 1, 1)) + "\n"
        lines = [f"send_pc_byte(8'h{ord(c):02x});" for c in payload]
        lines.append("#2000;")
    frames = w.frames[:nframes]
    exp = [w.b.boot]
    for tags, k1, k2, raw in frames:
        frame = "wait_req;"
        if k1:
            frame += " press1;"
        if k2:
            frame += " press2;"
        frame += f" n = {len(tags)};"
        for i, (tid, x, y) in enumerate(tags):
            frame += f" ids[{i}] = {tid}; xs[{i}] = {x}; ys[{i}] = {y};"
        lines.append(frame + " send_tags;")
        exp.append(raw)
    (out / "frames.vh").write_text("\n".join(lines) + "\n", encoding="ascii")
    (out / "expect.txt").write_text("".join(exp), encoding="ascii")
    source = ", 배송 리스트 UART 주입 포함" if latest else ""
    print(f"RTL 비교 입력: 모의 센서 {len(frames)}프레임{source}")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--build-dir", type=Path, default=HERE / "build")
    parser.add_argument("--compare-rtl", action="store_true")
    parser.add_argument("--partial", action="store_true", help="일부 프레임 비교에서 배송 종료 검사 생략")
    rtl = parser.add_mutually_exclusive_group()
    rtl.add_argument("--rtl", type=int, metavar="FRAMES", help="기본 회귀 시나리오의 첫 N개 프레임")
    rtl.add_argument("--rtl-demo", action="store_true", help="최신 대표 시연 전체 (기본값)")
    args = parser.parse_args()
    if args.rtl is not None and args.rtl < 1:
        parser.error("--rtl은 양의 프레임 수가 필요합니다.")
    out = args.build_dir.resolve()
    if args.compare_rtl:
        compare_rtl(out, require_finish=not args.partial)
        return
    out.mkdir(parents=True, exist_ok=True)
    run_recognition()
    run_calibration()
    run_jobs()
    run_pickup_late()
    base, _ = run_scenario()
    run_guard_regressions()
    for job in (None, ("CXAB", 2, 1, 1), ("CXAB", 2)):
        run_motion_regressions(job)
    run_pad_conservative()
    live = run_demo_list()
    if fails:
        raise SystemExit(f"ISS FAILED {len(fails)}")
    if args.rtl is None:
        export_rtl(live, out)
    else:
        export_rtl(base, out, latest=False, nframes=args.rtl)
    (out / "iss_uart.txt").write_text("".join(log), encoding="utf-8")
    print("ISS 기능 검사 PASS")


if __name__ == "__main__":
    main()
