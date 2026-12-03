"""CJ대한통운 스타일 택배 화물칸 (300 x 210 x 150 mm, 바닥 없음) 우드락용 단면 인쇄: cargo_truck_A4.pdf

  바퀴·운전석은 따로 만든다. 지붕 인쇄물은 상하좌우 10 mm 씩 더 그려 320 x 230.
  옆면(300)은 A4(297)보다 길어서 반으로 나누고 판 위에서 맞대어 붙인다.
실행: python make_truck.py  ->  100% 실제 크기로 인쇄 (페이지 맞춤 끄기)
"""
import math
from pathlib import Path

import fitz  # PyMuPDF

MM = 72 / 25.4
OUT = Path(__file__).resolve().parent / "cargo_truck_A4.pdf"
FONT, FONTB = "C:/Windows/Fonts/malgun.ttf", "C:/Windows/Fonts/malgunbd.ttf"
FR, FB = fitz.Font(fontfile=FONT), fitz.Font(fontfile=FONTB)
PW, PH = 297, 210                 # A4 가로
L, W, H = 300, 210, 150           # 화물칸 길이, 폭, 높이


def rgb(h):
    return tuple(int(h[i:i + 2], 16) / 255 for i in (0, 2, 4))


BLUE, NAVY, CHAR = rgb("2453c6"), rgb("172f78"), rgb("2e3138")
STRIPE_RED, STRIPE_OR = rgb("e3262f"), rgb("f39a1e")
PETAL = {"blue": rgb("1f5bb8"), "orange": rgb("f6a01a"), "red": rgb("e60012")}
CJ_TEXT, INK, WHITE = rgb("1c3d8f"), rgb("222222"), (1, 1, 1)
DARK, GRAY, LGRAY, AMBER, RED = rgb("2b2f36"), rgb("9aa3ad"), rgb("c9d0d8"), rgb("ffb000"), rgb("d83a3a")


class Art:
    """mm 좌표로 그린다. mirror=True 면 도형 좌우를 뒤집는다 (글자는 뒤집지 않고 기준만 옮김)."""

    def __init__(self, page, w, mirror=False, ox=0, oy=0):
        self.p, self.w, self.m, self.ox, self.oy = page, w, mirror, ox, oy

    def X(self, x):
        return self.w - x if self.m else x

    def pt(self, x, y):
        return fitz.Point((self.ox + self.X(x)) * MM, (self.oy + y) * MM)

    def poly(self, pts, fill, color=None, width=0.3):
        self.p.draw_polyline([self.pt(*q) for q in pts], color=color, fill=fill, width=width * MM, closePath=True)

    def rect(self, x0, y0, x1, y1, fill, color=None, width=0.3):
        self.poly([(x0, y0), (x1, y0), (x1, y1), (x0, y1)], fill, color, width)

    def line(self, x0, y0, x1, y1, color, width=0.4):
        self.p.draw_line(self.pt(x0, y0), self.pt(x1, y1), color=color, width=width * MM)

    def text(self, x, y, s, size, color, bold=False, align="left", rotate=0):
        w = (FB if bold else FR).text_length(s, fontsize=size) / MM
        if align == "center":
            x0 = self.X(x) - w / 2
        else:
            x0 = self.X(x) - w if (align == "right") != self.m else self.X(x)
        self.p.insert_text(fitz.Point((self.ox + x0) * MM, (self.oy + y) * MM), s, fontsize=size, fontname="mgb" if bold else "mg",
                           fontfile=FONTB if bold else FONT, color=color, rotate=rotate)


def logo(page, x, y, h, draw=True, light=False):
    """'CJ (꽃잎 3장) 대한통운' 로고. (x, y) = 왼쪽 위 mm, h = 꽃잎 지름. 폭(mm)을 돌려준다."""
    s1 = 0.55 * h / 0.72 * MM          # CJ 대문자 높이 ≈ 0.55h
    s2 = 0.40 * h / 0.80 * MM          # 한글 높이 ≈ 0.40h
    w1 = FB.text_length("CJ", fontsize=s1) / MM
    w2 = FB.text_length("대한통운", fontsize=s2) / MM
    g = 0.12 * h
    if not draw:
        return w1 + g + h + g + w2
    yc = y + h / 2
    page.insert_text(fitz.Point(x * MM, (yc + 0.275 * h) * MM), "CJ", fontsize=s1, fontname="mgb",
                     fontfile=FONTB, color=WHITE if light else CJ_TEXT)
    cx, R = x + w1 + g + h / 2, h / 2
    r, d, tip = 0.42 * R, 0.58 * R, 0.07 * R
    if light:                                     # 파란 바탕 위: 꽃잎 뒤에 흰 원 (파란 꽃잎이 묻히지 않게)
        page.draw_circle(fitz.Point(cx * MM, yc * MM), R * 1.08 * MM, color=None, fill=WHITE)
    for ang, col in ((-115, "blue"), (5, "orange"), (125, "red")):
        t = math.radians(ang)
        ux, uy = math.cos(t), math.sin(t)
        c = (cx + d * ux, yc + d * uy)                       # 꽃잎 둥근 쪽 중심
        tp = (cx + tip * ux, yc + tip * uy)                  # 가운데를 향한 뾰족한 끝
        dist = d - tip
        al = math.acos(r / dist)
        back = t + math.pi
        pts = [tp] + [(c[0] + r * math.cos(back + al + k * (2 * math.pi - 2 * al) / 40),
                       c[1] + r * math.sin(back + al + k * (2 * math.pi - 2 * al) / 40)) for k in range(41)]
        page.draw_polyline([fitz.Point(px * MM, py * MM) for px, py in pts], color=None, fill=PETAL[col],
                           closePath=True)
    page.insert_text(fitz.Point((x + w1 + g + h + g) * MM, (yc + 0.16 * h) * MM), "대한통운", fontsize=s2,
                     fontname="mgb", fontfile=FONTB, color=WHITE if light else INK)
    return w1 + g + h + g + w2


# ---------------------------------------------------------------- 그림 (실제 크기, 한 면 = 한 쪽)
art = fitz.open()
ART = {}


def art_page(name, w, h):
    ART[name] = len(art)
    return art.new_page(width=w * MM, height=h * MM)


def draw_side(name, mirror):        # 오른쪽 옆면: 앞(운전석 쪽)이 오른쪽. 왼쪽 옆면은 좌우 반전
    p = art_page(name, L, H)
    a = Art(p, L, mirror)
    a.poly([(65, 0), (L, 0), (L, H), (258, H)], BLUE)
    a.poly([(65, 0), (80, 0), (273, H), (258, H)], NAVY)
    a.poly([(150, 8), (196, 8), (196, 66)], CHAR)
    a.poly([(147.3, 64), (258, H), (215, H)], STRIPE_RED)
    a.poly([(166, 94), (170.9, 94), (215, H), (197, H)], STRIPE_OR)
    a.rect(0, H - 2.5, L, H, LGRAY)                                 # 아래 레일
    a.text(292, 17, "WE DESIGN LOGISTICS", 9, WHITE, bold=True, align="right")
    a.text(292, 23, "DELIVERING TRUST", 6.5, WHITE, align="right")
    h = 30
    w = logo(p, 0, 0, h, draw=False)
    logo(p, L - 12 - w if mirror else 12, 96, h)


def draw_rear():
    p = art_page("rear", W, H)
    a = Art(p, W)
    a.rect(0, 0, W, 4, LGRAY)
    for x in (95, 105, 115):
        a.rect(x - 2, 0.8, x + 2, 3.2, AMBER)
    a.rect(3, 6, 104, 146, None, GRAY, 0.5)
    a.rect(106, 6, 207, 146, None, GRAY, 0.5)
    for i in range(21):
        a.rect(i * 10, 136, min(W, i * 10 + 10), 142, RED if i % 2 == 0 else WHITE)
    for x in (30, 75, 135, 180):                                    # 잠금 막대·손잡이
        a.rect(x - 1, 8, x + 1, 144, GRAY)
        a.rect(x - 3, 88, x + 3, 97, DARK)
    for y in (20, 70, 118):                                         # 경첩
        a.rect(0.5, y, 5, y + 6, DARK)
        a.rect(W - 5, y, W - 0.5, y + 6, DARK)
    h = 24
    w = logo(p, 0, 0, h, draw=False)
    a.rect(105 - w / 2 - 4, 30, 105 + w / 2 + 4, 30 + h + 8, WHITE)
    logo(p, 105 - w / 2, 34, h)


def draw_front():
    p = art_page("front", W, H)
    a = Art(p, W)
    a.rect(0, 0, W, 4, LGRAY)
    for x in (95, 105, 115):
        a.rect(x - 2, 0.8, x + 2, 3.2, AMBER)
    h = 32
    w = logo(p, 0, 0, h, draw=False)
    logo(p, 105 - w / 2, 55, h)
    a.rect(0, H - 2.5, W, H, LGRAY)


CD, GR, WSL, RFL, B = 100, 70, 85, 105, 5   # 운전석 깊이, 그릴 높이, 앞유리 길이, 지붕(여유 포함), 여백
CAB_PROFILE = [(0, 0), (72, 0), (CD, H - GR), (CD, H), (0, H)]    # 스케치 기준 옆모습 (참고선)
GLASS, HEAD = rgb("cfe6f5"), rgb("fff6d0")


def draw_cab_side(name, mirror):    # 오른쪽: 앞이 오른쪽. 사방 B mm 여백까지 칠해 판 모양대로 자르게 한다
    p = art_page(name, CD + 2 * B, H + 2 * B)
    a = Art(p, CD, mirror, B, B)
    a.rect(-B, -B, CD + B, H + B, BLUE)
    a.p.draw_polyline([a.pt(*q) for q in CAB_PROFILE], color=rgb("8fb0ff"), width=0.3 * MM,
                      dashes="[2 2] 0", closePath=True)
    a.poly([(10, 14), (60, 14), (76, 62), (10, 62)], GLASS, DARK, 0.8)        # 옆 창문
    a.line(6, 8, 6, 124, NAVY, 0.5)                                           # 문 틈
    a.line(6, 124, 84, 124, NAVY, 0.5)
    a.rect(14, 70, 26, 74, LGRAY)                                             # 손잡이
    a.rect(90, 96, 96, 103, AMBER)                                            # 옆 표시등
    a.rect(-B, 128, CD + B, H + B, DARK)                                      # 아래 몰딩
    for y in (134, 142):
        a.rect(10, y, 38, y + 3, GRAY)                                        # 발판
    h = 9
    w = logo(p, 0, 0, h, draw=False)
    logo(p, B + (CD - 12 - w if mirror else 12), 84, h, light=True)


def draw_cab_front():               # 210 x (앞유리 + 그릴), 위 = 지붕과 만나는 변, 아래 = 바닥
    p = art_page("cab_front", W, WSL + GR)
    a = Art(p, W)
    g = WSL
    a.rect(0, 0, W, g + GR, BLUE)
    a.rect(14, 5, W - 14, g - 7, GLASS, DARK, 0.8)
    a.line(62, g - 10, 104, g - 22, DARK, 1)
    a.line(140, g - 10, 182, g - 22, DARK, 1)
    a.rect(50, g + 7, 160, g + 42, DARK)
    for i in range(6):
        y = g + 10 + 5.5 * i
        a.rect(54, y, 156, y + 1.4, rgb("5a606a"))
    h = 10
    w = logo(p, 0, 0, h, draw=False)
    a.rect(105 - w / 2 - 3, g + 19, 105 + w / 2 + 3, g + 31, DARK)
    logo(p, 105 - w / 2, g + 20, h, light=True)
    for x0 in (14, 160):
        a.rect(x0, g + 13, x0 + 36, g + 27, HEAD, GRAY, 0.5)
    a.rect(14, g + 29, 26, g + 33, AMBER)
    a.rect(184, g + 29, 196, g + 33, AMBER)
    a.rect(0, g + 48, W, g + GR, DARK)                                        # 범퍼
    a.rect(20, g + 55, 30, g + 60, HEAD)
    a.rect(180, g + 55, 190, g + 60, HEAD)
    a.rect(85, g + 53, 125, g + 63, WHITE, GRAY, 0.4)
    a.text(105, g + 60.3, "80배 1234", 7.5, DARK, bold=True, align="center")


def draw_cab_roof():                # 210 x 105, 위(y=0) = 앞유리와 만나는 변. 남는 뒤쪽은 잘라냄
    p = art_page("cab_roof", W, RFL)
    a = Art(p, W)
    a.rect(0, 0, W, RFL, BLUE)
    a.rect(0, 0, W, 8, DARK)                                                  # 햇빛 가리개
    for x in (75, 90, 105, 120, 135):
        a.rect(x - 3, 2, x + 3, 5.5, AMBER)
    a.rect(14, 16, W - 14, RFL - 8, rgb("2d5fd6"))


draw_side("side_R", False)
draw_side("side_L", True)
draw_rear()
draw_front()
draw_cab_side("cab_R", False)
draw_cab_side("cab_L", True)
draw_cab_front()
draw_cab_roof()
TOPX = 10                           # 지붕 인쇄물 여유 (상하좌우)


def draw_top():                     # 가로 = 길이 방향 (L + 2*TOPX), 세로 = 폭 방향 (W + 2*TOPX)
    p = art_page("top", L + 2 * TOPX, W + 2 * TOPX)
    h = 40
    w = logo(p, 0, 0, h, draw=False)
    logo(p, (L + 2 * TOPX - w) / 2, (W + 2 * TOPX - h) / 2, h)


def draw_cab_rear():                # 210 x 150 + 사방 B 여백
    p = art_page("cab_rear", W + 2 * B, H + 2 * B)
    a = Art(p, W, False, B, B)
    a.rect(-B, -B, W + B, H + B, BLUE)
    a.rect(-B, 128, W + B, H + B, DARK)
    for y in (12, 18, 24):                                                    # 환기구
        a.rect(85, y, 125, y + 2.5, NAVY)
    h = 16
    w = logo(p, 0, 0, h, draw=False)
    logo(p, B + (W - w) / 2, B + 60, h, light=True)


draw_top()
draw_cab_rear()

# ---------------------------------------------------------------- A4 배치
out = fitz.open()
SHEETS = []


CARGO_KW = dict(doc=out, head="CJ대한통운 화물칸", start=1, foot="바깥 실선대로 잘라 우드락에 붙인다")


def new_sheet(title, note="", doc=out, head="", start=1, foot=""):
    page = doc.new_page(width=PW * MM, height=PH * MM)
    if doc is out:
        SHEETS.append(title)
    a = Art(page, PW)
    a.text(10, 10, f"{head} · {len(doc) + start}쪽 · {title}", 10, DARK, bold=True)
    a.text(287, 10, "100% 실제 크기로 인쇄 (페이지 맞춤 끄기)", 7.5, GRAY, align="right")
    if note:
        a.text(10, 15, note, 7.5, rgb("4a5059"))
    a.text(10, 203, foot, 7.5, GRAY)
    a.line(232, 201, 282, 201, DARK, 0.4)
    for x in range(232, 283, 10):
        a.line(x, 199.5 if x % 50 == 32 else 200.2, x, 201, DARK, 0.3)
    a.text(284, 202, "50 mm", 7, DARK)
    return page


def put(title, note, name, clip, join=None, kw=CARGO_KW):
    """clip(mm) 부분을 쪽 가운데에 실제 크기로. join='left'/'right' 면 그 변에 맞대기 표시."""
    page = new_sheet(title, note, **kw)
    x0, y0, x1, y1 = clip
    w, h = x1 - x0, y1 - y0
    ox, oy = (PW - w) / 2, 18 + (178 - h) / 2
    r = fitz.Rect(ox * MM, oy * MM, (ox + w) * MM, (oy + h) * MM)
    page.show_pdf_page(r, art, ART[name], clip=fitz.Rect(x0 * MM, y0 * MM, x1 * MM, y1 * MM))
    page.draw_rect(r, color=(0, 0, 0), width=0.25 * MM)
    if join:
        a = Art(page, PW)
        s = "이 변을 다른 반쪽과 맞대어 붙임"
        tl = FR.text_length(s, fontsize=8) / MM
        ex = ox - 3 if join == "left" else ox + w + 6
        a.text(ex, oy + h / 2 + tl / 2, s, 8, rgb("d83a3a"), rotate=90)
        a.line(ex - 1.5 if join == "left" else ex - 4.5, oy, ex - 1.5 if join == "left" else ex - 4.5, oy + h,
               rgb("d83a3a"), 0.6)
    return page, ox, oy, w, h


put("오른쪽 옆면 ① 뒤쪽 절반", "오른쪽 옆면 = 300 × 150 판 한 장에 ①(왼쪽) ②(오른쪽)를 맞대어 붙임",
    "side_R", (0, 0, 150, H), join="right")
put("오른쪽 옆면 ② 앞쪽 절반", "①의 오른쪽 변에 이어 붙임", "side_R", (150, 0, L, H), join="left")
put("왼쪽 옆면 ① 앞쪽 절반", "왼쪽 옆면 = 300 × 150 판 한 장에 ①(왼쪽) ②(오른쪽)를 맞대어 붙임",
    "side_L", (0, 0, 150, H), join="right")
put("왼쪽 옆면 ② 뒤쪽 절반", "①의 오른쪽 변에 이어 붙임", "side_L", (150, 0, L, H), join="left")
put("뒷면 (문)", "옆면 판 사이에 끼울 때는 판 폭(210 - 2 × 두께)에 맞춰 양 끝을 같은 만큼 잘라냄", "rear", (0, 0, W, H))
put("앞면 (운전석 쪽)", "옆면 판 사이에 끼울 때는 판 폭(210 - 2 × 두께)에 맞춰 양 끝을 같은 만큼 잘라냄", "front", (0, 0, W, H))


def put_top(title, note, x0, x1, join_top):
    """지붕 그림 x0..x1 (길이 방향) 을 90° 돌려 가로 230 x 세로 160 으로. 맞대는 변에 빨간 표시."""
    page = new_sheet(title, note, **CARGO_KW)
    tw, th = W + 2 * TOPX, x1 - x0
    ox, oy = (PW - tw) / 2, 18 + (178 - th) / 2
    r = fitz.Rect(ox * MM, oy * MM, (ox + tw) * MM, (oy + th) * MM)
    page.show_pdf_page(r, art, ART["top"], clip=fitz.Rect(x0 * MM, 0, x1 * MM, (W + 2 * TOPX) * MM), rotate=90)
    page.draw_rect(r, color=(0, 0, 0), width=0.25 * MM)
    a = Art(page, PW)
    ey = oy - 1.5 if join_top else oy + th + 1.5
    a.line(ox, ey, ox + tw, ey, rgb("d83a3a"), 0.6)
    a.text(PW / 2, oy - 3 if join_top else oy + th + 6, "이 변을 다른 반쪽과 맞대어 붙임", 8, rgb("d83a3a"),
           align="center")


TOP_NOTE = "지붕 = 320 × 230 (화물칸 300 × 210 에 상하좌우 10 mm 여유) · 판에 붙인 뒤 지붕 판 크기에 맞춰 다듬음"
put_top("지붕 ①", TOP_NOTE, 0, 160, join_top=True)
put_top("지붕 ②", TOP_NOTE, 160, L + 2 * TOPX, join_top=False)

# ---------------------------------------------------------------- 1쪽 안내
page = out.new_page(pno=0, width=PW * MM, height=PH * MM)
a = Art(page, PW)
a.text(12, 18, "CJ대한통운 택배 화물칸 (우드락용 단면 인쇄)", 18, NAVY, bold=True)
a.text(12, 26, f"겉치수 {L} × {W} × {H} mm · 바닥 없음 (세트장 위에 덮음) · 바퀴·운전석은 따로 · A4 {len(out)}장", 9, DARK)
s = 0.5
for name, x, w in (("side_R", 14, L), ("rear", 172, W)):
    rr = fitz.Rect(x * MM, 36 * MM, (x + w * s) * MM, (36 + H * s) * MM)
    page.show_pdf_page(rr, art, ART[name])
    page.draw_rect(rr, color=LGRAY, width=0.5)
a.text(14, 36 + H * s + 5, "오른쪽 옆면 (1/2 크기)", 7.5, GRAY)
a.text(172, 36 + H * s + 5, "뒷면", 7.5, GRAY)
steps = [
    "1. 100% 실제 크기로 인쇄한다 (프린터의 '페이지에 맞춤' 끄기). 각 쪽 오른쪽 아래 50 mm 눈금을 자로 확인.",
    "2. 우드락 자르기: 옆면 300 × 150 두 장, 뒷면·앞면 (210 - 2t) × 150 두 장, 지붕 한 장 (t = 우드락 두께).",
    "3. 인쇄물을 바깥 실선대로 잘라 판에 붙인다 (스프레이 접착제·딱풀). 옆면은 ①②의 빨간 표시 변을 틈 없이 맞대어 붙인다.",
    "    뒷면·앞면은 판 폭에 맞춰 인쇄물 양 끝을 같은 만큼 잘라낸다.",
    "4. 옆면 두 장 사이에 앞면·뒷면을 끼워 글루건으로 붙이고, 위에 지붕을 얹는다 (지붕 인쇄물은 상하좌우 10 mm 여유). 바닥은 비워 둔다.",
    f"※ 안쪽 크기 약 ({L} - 2t) × ({W} - 2t) mm 라 세트장(240 × 150 mm)을 넉넉히 덮는다.",
]
y = 132
for line in steps:
    a.text(14, y, line, 8.2, DARK)
    y += 7
a.text(14, y + 4, "쪽 목록", 9, NAVY, bold=True)
for i, t in enumerate(SHEETS):
    col, row = divmod(i, 3)
    a.text(14 + col * 92, y + 10 + row * 5.5, f"{i + 2}쪽  {t}", 7.8, rgb("4a5059"))

out.subset_fonts()
out.save(OUT, garbage=4, deflate=True)
print(OUT, len(out), "pages")

# ---------------------------------------------------------------- 운전석: cab_A4.pdf (3쪽)
cab = fitz.open()
CAB_KW = dict(doc=cab, head="CJ대한통운 운전석", start=0,
              foot="판을 인쇄물 위에 대고 판 모양대로 자른 뒤 붙인다 (남는 여백은 잘라냄)")
page = new_sheet("옆면 (오른쪽 · 왼쪽)", "사방 5 mm 여백까지 칠해 둠 · 연한 점선 = 스케치 기준 옆모습(높이 150, 깊이 100) 참고선", **CAB_KW)
cw, ch, gap = CD + 2 * B, H + 2 * B, 25
x = (PW - 2 * cw - gap) / 2
for name, label in (("cab_R", "오른쪽 옆면 (앞이 오른쪽)"), ("cab_L", "왼쪽 옆면 (앞이 왼쪽)")):
    r = fitz.Rect(x * MM, (18 + (178 - ch) / 2) * MM, (x + cw) * MM, (18 + (178 + ch) / 2) * MM)
    page.show_pdf_page(r, art, ART[name])
    page.draw_rect(r, color=GRAY, width=0.2 * MM)
    Art(page, PW).text(x + cw / 2, 18 + (178 + ch) / 2 + 5, label, 8, DARK, bold=True, align="center")
    x += cw + gap
put("앞면 아래 (앞유리 + 그릴)", "곡면에 감아 붙임 · 아래 변 = 바닥, 위 변 = 지붕 조각과 맞대는 변 · 폭이 판보다 넓으면 양 끝을 같은 만큼 잘라냄",
    "cab_front", (0, 0, W, WSL + GR), kw=CAB_KW)
put("앞면 위 (지붕)", "위 변을 앞유리 조각 위 변에 맞대어 이어 붙이고, 뒤쪽 남는 부분은 잘라냄",
    "cab_roof", (0, 0, W, RFL), kw=CAB_KW)
page, *_ = put("뒷면", "사방 5 mm 여백 · 판 모양대로 자름 · 화물칸 앞면과 마주 보는 면", "cab_rear",
                (0, 0, W + 2 * B, H + 2 * B), kw=CAB_KW)
CAB_OUT = OUT.with_name("cab_A4.pdf")
cab.subset_fonts()
cab.save(CAB_OUT, garbage=4, deflate=True)
print(CAB_OUT, len(cab), "pages")

# ---------------------------------------------------------------- 따로 인쇄: 지붕 2쪽 + 운전석 뒷면 (특수 A4 용지용)
extra = fitz.open()
extra.insert_pdf(out, from_page=len(out) - 2, to_page=len(out) - 1)
extra.insert_pdf(cab, from_page=len(cab) - 1, to_page=len(cab) - 1)
EXTRA_OUT = OUT.with_name("roof_cabrear_A4.pdf")
extra.save(EXTRA_OUT, garbage=4, deflate=True)
print(EXTRA_OUT, len(extra), "pages")
