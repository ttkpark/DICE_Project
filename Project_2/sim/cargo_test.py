#!/usr/bin/env python3
"""cargo_test.py - 생성된 RISC-V 기계어를 8명령 ISS 로 돌려 CARGO FIT 시연 시나리오 전체를 확인.

  python sim/cargo_test.py            # 시나리오 확인 (PASS / 실패 줄)
  python sim/cargo_test.py --rtl 1000 # + RTL 비교용 프레임/기대 출력 생성 (sim/build/)
  python sim/cargo_test.py --rtl-demo # 메인 픽업 시연 프레임/기대 출력 생성

검사 기준은 독립적으로 짠 파이썬 탐색(oracle)과 규칙 검사(경계·충돌·순차 하차)다.
"""
import random
import sys
from pathlib import Path

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / "sw"))
import cargo_gen as G  # noqa: E402

MASK = 0xFFFFFFFF
NP, N = G.NP, G.N
NAMES = G.NAMES


def s32(v):
    v &= MASK
    return v - (1 << 32) if v & 0x80000000 else v


# ---------------- ISS: P1 CORE 의 8개 명령 + P2_TOP MMIO ----------------
class Board:
    def __init__(self):
        self.dmem = G.M.words[:]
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
        self.wait = G.LABELS["wait"]
        self.cycle = 0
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
    for r in recs(n):
        if not r["mask"] & occ and check({**base, n: r}, order, deliv):
            return 0, r, None, None
    best = None
    for q in range(NP):
        old = base.get(q)
        if q == n or not old or deliv[q]:
            continue
        occwo = occ & ~old["mask"]
        for qr in recs(q):
            if qr is old or qr["mask"] & occwo:
                continue
            d = abs(qr["r"] - old["r"]) + abs(qr["c"] - old["c"])
            if best and d >= best[0]:
                continue
            for r in recs(n):
                if r["mask"] & (occwo | qr["mask"]):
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


def run_scenario():
    w = World()
    expect(w.b.boot == "ICARGO FIT\n", f"부팅 줄 {w.b.boot!r}")
    d = w.tick(1)
    expect(d["S"][0] == "L" and d["P"] == "NNNN-" and d["M"] == "." * 25 and d["R"].endswith("-"),
           f"시작 상태 {d}")
    deliv = [0] * NP

    # 1) 추천대로 C X A B 적재 (확인대 식별 -> 추천 -> 그 자리에 놓기)
    for p in ORDER0:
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
        if q is not None:
            w.on[q] = qr
        place_pkg(w, p, r)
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
    w.on[q] = qr
    place_pkg(w, X, r)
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
    # 5) 오하차: C 대신 A 를 확인대에
    a_rec = w.on.pop(A)
    w.pad.append(A)
    d = w.tick()
    expect(d["P"][A] == "W" and "WA" in d["E"] and w.b.ledr == 0x3FFFF, f"오하차 {d['P']} {d['E']}")
    d = w.tick(1, key1=True)
    expect(d["P"][A] == "W" and not any(e.startswith("D") for e in d["E"]), "오하차는 인계 버튼으로 완료 안 됨")
    w.pad.remove(A)
    w.on[A] = a_rec
    d = w.tick()
    expect(d["P"][A] == "O", f"A 제자리 {d['P']}")
    # 6) C 정상 하차 + 인계
    w.on.pop(C)
    w.pad.append(C)
    d = w.tick()
    expect(d["P"][C] == "H", f"인계 대기 {d['P']}")
    d = w.tick(1, key1=True)
    w.pad.remove(C)
    deliv[C] = 1
    expect("DC" in d["E"] and d["P"][C] == "D" and d["S"][2:4] == "14", f"인계 완료 {d['S']} {d['E']}")
    expect(w.b.hex[4] == 1 and w.b.hex[5:] == [16, 2, 5], f"HEX 진행률 25% {w.b.hex}")
    # 7) 픽업
    d = w.tick(1, key2=True)
    expect("QP" in d["E"] and d["S"][0] == "Q" and d["O"] == "CXPAB" and d["P"][P] == "Q",
           f"픽업 모드 {d['S']} {d['O']} {d['P']}")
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
    if q is not None:
        w.on[q] = qr
    place_pkg(w, P, r)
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
    w = World()
    deliv = [0] * NP
    for p in ORDER0:                              # 추천대로 4개 적재
        w.pad.append(p)
        w.tick()
        mv, r, q, qr = search(dict(w.on), ORDER0, deliv, p)
        if q is not None:
            w.on[q] = qr
        place_pkg(w, p, r)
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
    if q is not None:
        w.on[q] = qr
    place_pkg(w, P, r)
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


def run_demo_smart_pickup():
    """시연: C 를 내린 자리에 P 가 딱 들어가지만 그러면 다음 배송 X 를 못 꺼낸다.
    RISC-V가 X를 옮기는 재배치를 찾고, P를 잠정 적재한 뒤 X만 옮겨 픽업을 완료한다."""
    w = World()
    deliv = [0] * NP
    w.on = {p: rec_from(p, DEMO_LAYOUT) for p in ORDER0 if p != C}
    w.tick()
    d = w.tick(1, key2=True)
    expect(d["S"][0] == "L" and "MC" in d["E"], f"[시연] C 누락 {d['S']} {d['E']}")
    w.on[C] = rec_from(C, DEMO_LAYOUT)
    d = w.tick()
    expect(d["M"] == "".join(DEMO_LAYOUT) and d["S"][4] == "1", f"[시연] 적재 {d['M']} {d['S']}")
    d = w.tick(1, key2=True)
    expect("G" in d["E"], f"[시연] 출발 {d['E']}")
    old_a = w.on.pop(A)
    w.pad.append(A)
    d = w.tick()
    expect(d["P"][A] == "W" and "WA" in d["E"], f"[시연] A 오하차 {d['P']} {d['E']}")
    expect(w.tick(1, key1=True)["S"][:4] == "DC04", "[시연] 오하차 중 인계 금지")
    place_pkg(w, A, old_a)
    w.tick()
    w.on.pop(C)
    w.pad.append(C)
    w.tick()
    d = w.tick(1, key1=True)
    w.pad.remove(C)
    deliv[C] = 1
    expect("DC" in d["E"], f"[시연] C 인계 {d['E']}")
    w.tick()
    w.pad.append(P)                               # KEY2 없이 P 를 올림 -> 자동 픽업
    d = w.tick()
    expect("QP" in d["E"] and d["O"] == "CXPAB", f"[시연] 자동 픽업 {d['E']} {d['O']}")
    order = [NAMES.index(c) for c in d["O"]]
    mv, r, q, qr = search(dict(w.on), order, deliv, P)
    exp_r = grid([("P", r), (NAMES[q].lower(), qr)]) + "1"
    expect(mv == 1 and q == X, f"[시연] oracle 이 X 1개 이동이 아님: {mv} {q}")
    expect(d["P"][P] == "K" and d["R"] == exp_r, f"[시연] 추천 {d['R']} != {exp_r}")
    v = d["V"].split()
    expect(v[2] == "1" and v[3] == "0", f"[시연] 공간만 1개 막힘 -> 추천 0개 여야 함: {d['V']}")
    d = w.tick(1, key2=True)                      # 바로 한 번 더 눌러도 취소되지 않음
    expect(d["S"][0] == "Q" and not any(e_.startswith("C") for e_ in d["E"]), f"[시연] 두 번 눌림 {d['S']} {d['E']}")
    w.pad.remove(P)
    d = w.tick(3)
    expect(d["P"][P] == "T" and d["R"] == exp_r, f"[시연] 옮기는 중 {d['P']} {d['R']}")
    old_c = rec_from(C, DEMO_LAYOUT)
    expect(r["mask"] == old_c["mask"], "[시연] P를 C가 빠진 자리에 놓고 X만 이동해야 함")
    place_pkg(w, P, r)
    d = w.tick()
    expect(d["S"][0] == "Q" and d["S"][4] == "0" and d["P"][P] == "J" and "LP" not in d["E"],
           f"[시연] P가 길을 막으면 픽업 보류 {d['S']} {d['P']} {d['E']}")
    expect(d["R"] == exp_r, f"[시연] P를 놓은 뒤에도 X 이동 추천 유지 {d['R']}")
    w.on[X] = qr
    d = w.tick()
    expect("LP" in d["E"] and d["S"][:2] == "DX" and d["S"][4] == "1", f"[시연] P 적재 {d['S']} {d['E']}")
    for name in "XPAB":
        p = NAMES.index(name)
        w.on.pop(p)
        w.pad.append(p)
        d = w.tick()
        expect(d["P"][p] == "H", f"[시연] {name} 하차 {d['P']}")
        d = w.tick(1, key1=True)
        w.pad.remove(p)
        deliv[p] = 1
    expect("F" in d["E"] and d["S"][2:4] == "55", f"[시연] 종료 {d['S']} {d['E']}")
    g = exp_r[:25]
    print("시연 시나리오(재배치 픽업) 추천:\n" + "\n".join("    " + g[i:i + 5] for i in range(0, 25, 5)))
    return w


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
    print(f"인식 검사: 배치 {n}개 (회전 포함)")


def start_layout(rows=DEMO_LAYOUT):
    w = World()
    w.on = {p: rec_from(p, rows) for p in ORDER0}
    w.tick()
    return w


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
    expect(d["P"][C] != "H", "2x2 화물이 확인대에 걸치면 인계 금지")
    w.pad.append(C)
    w.tick()
    expect("DC" in w.tick(1, key1=True)["E"], "정상 확인대 인계 가능")
    w.pad.clear()
    w.on.pop(X)
    x_ids = G.PKGS[X][1]
    straddled = [tags_on_pad(X)[0], (x_ids[1], *cell_xy(2, 4))]
    for _ in range(G.K_DEBOUNCE):
        d = w.b.frame(w.tags() + straddled)
    d = w.b.frame(w.tags() + straddled, key1=True)
    expect(d["P"][X] != "H" and "DX" not in d["E"], "X 태그가 화물칸과 확인대에 걸치면 인계 금지")
    d = w.b.frame(w.tags() + tags_on_pad(X)[:1], key1=True)
    expect("DX" not in d["E"], "X 태그 한 개만 보여도 인계 금지")

    w = start_layout()
    w.on[C] = rec_from(C, [".CC..", ".CC..", ".....", ".....", "....."])
    d = w.tick()
    expect(d["S"][4] == "0", "관측 점유가 겹치면 적재 배치 실패")
    d = w.tick(1, key2=True)
    expect(d["S"][0] == "L" and "B" in d["E"], "중첩된 배치에서 출발 금지")

    w = start_layout()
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

    hold = [".....", ".XXX.", "BXCC.", "BXCC.", "BBAAA"]
    w = start_layout(hold)
    expect("G" in w.tick(1, key2=True)["E"], "HOLD 배치는 처음에는 순차 하차 가능")
    w.pad.append(P)
    d = w.tick()
    expect(d["S"][0] == "Q" and d["O"] == "CPXAB" and d["P"][P] == "Z" and "ZP" in d["E"],
           "기존 한 개까지 옮겨도 불가능하면 픽업 보류")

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
    expect(d["P"][P] == "J" and d["R"] == grid([("P", r), (NAMES[q].lower(), qr)]) + "1",
           "다른 픽업 위치가 필요해도 추천을 계속 표시")
    w.on.pop(P)
    w.pad.append(P)
    w.tick()
    w.on[q] = qr
    d = w.tick()
    expect(d["R"] == grid([("P", r)]) + "0", "추천 이행 후 필요한 기존 화물 이동은 0개")
    place_pkg(w, P, r)
    expect("LP" in w.tick()["E"], "P를 확인대로 옮겨 수정하는 배치도 픽업 완료")
    print("상태 판정 회귀 검사: 출발, 인계, 점유 중첩, 픽업 취소, 센서 복구, HOLD")


if __name__ == "__main__":
    run_recognition()
    w3 = run_demo_smart_pickup()
    (HERE.parent / "host" / "demo_smart_pickup_log.txt").write_text("".join(f[3] for f in w3.frames), encoding="utf-8")
    w2 = run_pickup_late()
    (HERE / "build").mkdir(exist_ok=True)
    (HERE.parent / "host" / "demo_pickup_log.txt").write_text("".join(f[3] for f in w2.frames), encoding="utf-8")
    w, steps_move = run_scenario()
    out = HERE / "build"
    out.mkdir(exist_ok=True)
    (out / "cargo_iss_log.txt").write_text("".join(log), encoding="utf-8")
    (HERE.parent / "host" / "demo_log.txt").write_text("".join(log), encoding="utf-8")
    run_guard_regressions()
    print(f"1개 이동 탐색 프레임: {steps_move} 명령 (50 MHz, CPI~1.2 이면 약 {steps_move * 1.2 / 50e3:.1f} ms)")
    if fails:
        print(f"FAILED {len(fails)}")
        sys.exit(1)
    print("PASS")


def export_rtl(w, nframes):
    """ModelSim 용 프레임 스크립트(frames.vh)와 기대 출력(expect.txt)."""
    out = HERE / "build"
    lines, exp = [], [w.b.boot]
    for tags, k1, k2, raw in w.frames[:nframes]:
        s = "wait_req;"
        if k1: s += " press1;"
        if k2: s += " press2;"
        s += f" n = {len(tags)};"
        for i, (tid, x, y) in enumerate(tags):
            s += f" ids[{i}] = {tid}; xs[{i}] = {x}; ys[{i}] = {y};"
        lines.append(s + " send_tags;")
        exp.append(raw)
    (out / "frames.vh").write_text("\n".join(lines) + "\n", encoding="ascii")
    (out / "expect.txt").write_bytes("".join(exp).encode("ascii"))
    print(f"RTL 프레임 {min(nframes, len(w.frames))}개 내보냄")


if __name__ == "__main__":
    if "--rtl" in sys.argv:
        export_rtl(w, int(sys.argv[sys.argv.index("--rtl") + 1]))
    elif "--rtl-demo" in sys.argv:
        export_rtl(w3, len(w3.frames))
