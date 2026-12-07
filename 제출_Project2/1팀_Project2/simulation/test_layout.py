"""ISS에 사용할 제출 HEX와 테스트용 화물 형상·좌표 정보."""

from pathlib import Path

BOARD = Path(__file__).resolve().parent.parent / "board"
# 이 주소는 제출된 기계어에서 다음 센서 프레임을 기다리는 wait 레이블이다.
WAIT_PC = 0x168
NCAL = 27


def read_hex(name, limit):
    words = [int(line, 16) for line in (BOARD / name).read_text(encoding="ascii").splitlines()]
    if not words or len(words) > limit or any(not 0 <= word <= 0xFFFFFFFF for word in words):
        raise ValueError(f"잘못된 메모리 이미지: {BOARD / name}")
    return words


CODE = read_hex("cargo.hex", 4096)
DMEM = read_hex("cargo_data.hex", 2048)
if len(DMEM) != 2048 or WAIT_PC // 4 >= len(CODE):
    raise ValueError("제출 HEX의 데이터 메모리 크기 또는 대기 루틴 주소가 맞지 않습니다.")


N = 5                     # 화물칸 5x5, 칸 번호 = 열 + 5*행 (행 0 = 화면 위)
DOOR = "right"            # 하차 문 방향: "right" = 확인대 쪽(바닥 PDF), "left" = 반대쪽
K_DEBOUNCE = 2            # 같은 위치가 K 프레임 연속일 때 확정
U_FRAMES = 25             # 실린 화물의 태그가 이만큼(약 5초) 연속으로 안 보여야 "미확인" 표시
# 제출한 펌웨어의 HuskyLens 화면 좌표(320×240) 보정값.
XB = [52, 80, 109, 138, 167, 196]   # 화물칸 열 경계 x (12-01 실측: 칸0 (63,52) 칸4 (175,41) 칸20 (69,168) 칸24 (188,156), 한 칸 약 29 px)
XPAD = 285                        # 확인대 오른쪽 끝 x (196 + 3칸, 계산값)
YB = [32, 61, 90, 119, 148, 177]    # 행 경계 y
PB = [XB[-1] + (XPAD - XB[-1]) * k // 3 for k in range(4)]  # 확인대 열 경계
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
