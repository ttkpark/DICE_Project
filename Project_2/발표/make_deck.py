"""CARGO FIT 발표 자료 생성 (Project 1 발표 형식과 같은 틀).

    python 발표/make_deck.py   ->  Project_2/Project2_CARGO_FIT_1팀.pptx

숫자는 README_역할분담.md, 시연_시나리오.md 에서 옮겼다. 실물 값이 나오면 아래 FACTS 를 고친다.
"""
from pathlib import Path

from pptx import Presentation
from pptx.dml.color import RGBColor
from pptx.enum.shapes import MSO_SHAPE
from pptx.enum.text import MSO_ANCHOR, PP_ALIGN
from pptx.oxml.ns import qn
from pptx.util import Inches, Pt

OUT = Path(__file__).resolve().parent.parent / "Project2_CARGO_FIT_1팀.pptx"

FACTS = dict(                      # 실물·재빌드 뒤 고칠 값
    team="디지털집적회로모델링실험 · 1팀",
    names="박기호 · 김대현",
    le="5,262 LE", le_note="EP2C35의 16%",
    slack="+3.68 ns", slack_note="50 MHz setup 여유",
    lists="50 / 52", lists_note="배송 리스트 완주 · ISS",
    time="≈ 0.1 ms", time_note="재배치 판단 1회 · ISS",
)

# Project 1 발표와 같은 색·글꼴
FONT = "Apple SD Gothic Neo"
TEAL, DARK, GREY = "12666D", "20292D", "4D5C61"
RULE, CARD, TINT, MID = "CBD6D5", "F0F2F1", "EAF3F2", "82999A"
BG, COVER, COVER_TXT, COVER_ACC = "FCFCFB", "192B35", "C5D5D8", "7BC0BA"
WARN = "B5483A"
CARGO = {"C": (TEAL, "FFFFFF"), "X": ("E0A23A", DARK), "A": (GREY, "FFFFFF"),
         "B": ("A9BDBC", DARK), "P": (WARN, "FFFFFF")}
L, W = 0.85, 11.62                 # 왼쪽 여백, 본문 폭 (인치)

prs = Presentation()
prs.slide_width, prs.slide_height = Inches(13.333), Inches(7.5)
BLANK = prs.slide_layouts[6]
ALIGN = {"l": PP_ALIGN.LEFT, "c": PP_ALIGN.CENTER, "r": PP_ALIGN.RIGHT}


def rgb(h):
    return RGBColor.from_string(h)


def slide(bg=BG, notes=""):
    s = prs.slides.add_slide(BLANK)
    s.background.fill.solid()
    s.background.fill.fore_color.rgb = rgb(bg)
    if notes:
        s.notes_slide.notes_text_frame.text = notes
    return s


def box(s, x, y, w, h, fill=None, line=None, shape=MSO_SHAPE.RECTANGLE, lw=1.0):
    b = s.shapes.add_shape(shape, Inches(x), Inches(y), Inches(w), Inches(h))
    b.shadow.inherit = False
    if fill:
        b.fill.solid()
        b.fill.fore_color.rgb = rgb(fill)
    else:
        b.fill.background()
    if line:
        b.line.color.rgb = rgb(line)
        b.line.width = Pt(lw)
    else:
        b.line.fill.background()
    return b


def text(s, t, x, y, w, h, size, bold=False, color=DARK, align="l", anchor="m"):
    tb = s.shapes.add_textbox(Inches(x), Inches(y), Inches(w), Inches(h))
    tf = tb.text_frame
    tf.word_wrap = True
    tf.margin_left = tf.margin_right = tf.margin_top = tf.margin_bottom = 0
    tf.vertical_anchor = {"t": MSO_ANCHOR.TOP, "m": MSO_ANCHOR.MIDDLE, "b": MSO_ANCHOR.BOTTOM}[anchor]
    for i, line in enumerate(t.split("\n")):
        p = tf.paragraphs[0] if i == 0 else tf.add_paragraph()
        p.alignment = ALIGN[align]
        r = p.add_run()
        r.text = line
        f = r.font
        f.size, f.bold, f.name = Pt(size), bold, FONT
        f.color.rgb = rgb(color)
        rpr = r._r.get_or_add_rPr()
        for tag in ("a:ea", "a:cs"):
            rpr.append(rpr.makeelement(qn(tag), {"typeface": FONT}))
    return tb


def rule(s, y, x=L, w=W):
    box(s, x, y, w, 0.012, fill=RULE)


def title(s, t, sub=None, right=None):
    text(s, t, L, 0.43, W, 0.76, 45, True)
    box(s, L, 1.29, 0.77, 0.04, fill=TEAL)
    if sub:
        text(s, sub, L, 1.49, W, 0.5, 24, True, GREY)
    if right:                      # 부제가 없으면 제목 줄 오른쪽에 둔다 (아래 내용과 겹치지 않게)
        text(s, right, 7.3, 1.55 if sub else 0.72, 5.17, 0.4, 17, True, TEAL, "r")


def divider(no, t, sub, notes=""):
    s = slide(TINT, notes)
    text(s, no, L, 2.05, W, 0.5, 24, True, TEAL, "c")
    box(s, 3.96, 2.70, 5.42, 0.05, fill=TEAL)
    text(s, t, L, 3.02, W, 1.06, 62, True, DARK, "c")
    text(s, sub, L, 4.24, W, 0.44, 22, False, GREY, "c")


def grid(s, rows, x, y, cell, mark=()):
    """5x5 화물칸. rows: 5글자 5줄 ('.' = 빈칸). mark: 빨간 테두리로 표시할 (행, 열)."""
    for r, row in enumerate(rows):
        for c, ch in enumerate(row):
            fill, fg = CARGO.get(ch, ("E4EAE9", MID))
            g = 0.04
            b = box(s, x + c * cell + g / 2, y + r * cell + g / 2, cell - g, cell - g, fill=fill,
                    line=WARN if (r, c) in mark else None, lw=3)
            if ch != ".":
                tf = b.text_frame
                tf.margin_left = tf.margin_right = tf.margin_top = tf.margin_bottom = 0
                p = tf.paragraphs[0]
                p.alignment = PP_ALIGN.CENTER
                run = p.add_run()
                run.text = ch
                run.font.size, run.font.bold, run.font.name = Pt(cell * 34), True, FONT
                run.font.color.rgb = rgb(fg)


def door(s, x, y, cell):
    """화물칸 오른쪽 변 = 하차 문."""
    box(s, x + 5 * cell + 0.06, y, 0.07, 5 * cell, fill=TEAL)


# ---------------------------------------------------------------- 1. 표지
s = slide(COVER, "CARGO FIT은 카메라가 실제 적재 위치를 보고, FPGA 안의 RISC-V가 어디에 실을지 판단하는 시스템입니다.")
box(s, 0.92, 2.30, 0.97, 0.05, fill=COVER_ACC)
text(s, "Project 2 CARGO FIT", 0.89, 2.59, 11.56, 1.16, 65, True, "FFFFFF")
text(s, "택배 적재 순서를 판단하는 HuskyLens + RISC-V 시스템", 0.93, 4.10, 11.46, 0.5, 22.5, False, COVER_TXT)
text(s, FACTS["team"] + " · " + FACTS["names"], 0.94, 4.67, 11.46, 0.41, 18.75, False, COVER_TXT)

# ---------------------------------------------------------------- 2. 목차
s = slide()
title(s, "목차")
toc = [("01", "문제와 아이디어", "왜 순서를 봐야 하는가 · 하는 일", "3–4"),
       ("02", "시스템 구성", "블록도 · 화물칸과 화물", "5–7"),
       ("03", "RISC-V 판단", "비트마스크 · 재배치 한 장면", "8–10"),
       ("04", "시연과 검증", "시연 순서 · 기여도 · 검증 · 한계", "11–15")]
for i, (no, name, desc, pages) in enumerate(toc):
    y = 1.91 + i * 1.093
    rule(s, y)
    text(s, no, L, y + 0.16, 0.98, 0.65, 27.75, True, TEAL)
    text(s, name, 1.98, y + 0.16, 4.28, 0.65, 31.5, True)
    text(s, desc, 6.35, y + 0.19, 5.0, 0.59, 20, False, GREY)
    text(s, pages, 11.51, y + 0.2, 0.97, 0.55, 18.75, False, GREY, "r")
rule(s, 6.28)

# ---------------------------------------------------------------- 3. 문제
s = slide(notes="택배 기사는 배송 순서를 머리로 기억하며 싣습니다. 공간만 보고 실으면 세 가지 문제가 생깁니다.")
title(s, "빈자리에 실으면 생기는 일", "공간은 맞아도 배송 순서가 맞지 않으면 다시 내려야 한다")
cards = [("길 막힘", "먼저 내릴 택배의 하차 길을\n나중 택배가 막는다", "다시 꺼내고 싣는 시간"),
         ("누락", "실어야 할 택배가 빠진 채\n출발한다", "되돌아가는 배송"),
         ("오하차", "배송지와 다른 택배를\n내린다", "잘못 전달된 택배")]
for i, (h, body, cost) in enumerate(cards):
    x = L + i * 3.96
    box(s, x, 2.35, 3.7, 3.0, fill=CARD)
    text(s, "0%d" % (i + 1), x + 0.28, 2.5, 3.1, 0.4, 18, True, TEAL)
    text(s, h, x + 0.28, 2.95, 3.1, 0.75, 38, True)
    text(s, body, x + 0.28, 3.85, 3.2, 0.85, 17, False, GREY, anchor="t")
    text(s, cost, x + 0.28, 4.78, 3.2, 0.4, 16, True, TEAL)
rule(s, 5.74)
text(s, "배송 순서 + 실제 위치", L, 5.95, 6.6, 0.65, 34.5, True, TEAL)
text(s, "둘을 함께 봐야 풀리는 문제", 6.91, 6.02, 5.57, 0.53, 23.25, True, DARK, "r")

# ---------------------------------------------------------------- 4. 아이디어
s = slide(notes="카메라는 위치만 알려 줍니다. 어디에 실을지, 순서대로 내릴 수 있는지는 전부 RISC-V가 판단합니다.")
title(s, "CARGO FIT이 하는 일")
for i, (who, big, lab, l1, l2) in enumerate([
        ("HuskyLens", "본다", "실제 위치", "택배 윗면 AprilTag의 ID와 좌표", "화물칸과 확인대를 한 화면으로"),
        ("RISC-V", "판단한다", "실을 자리와 순서", "어디에 실을지 · 순서대로 내릴 수 있는지", "무엇을 옮길지 · 빠졌는지 · 잘못 내렸는지")]):
    x = L + i * 6.09
    box(s, x, 1.69, 5.54, 2.67, fill=CARD)
    text(s, who, x + 0.24, 1.8, 5.06, 0.38, 18, True, TEAL)
    text(s, big, x + 0.23, 2.24, 3.65, 0.73, 44, True)
    text(s, lab, x + 3.34, 2.51, 1.96, 0.38, 15.75, False, GREY, "r")
    text(s, l1, x + 0.24, 3.18, 5.09, 0.4, 16.5, False, GREY)
    text(s, l2, x + 0.24, 3.60, 5.09, 0.4, 16.5, False, GREY)
rule(s, 4.74)
funcs = [("적재 추천", "모양·회전을 고려한 자리"), ("하차 순서 검증", "배송 순서대로 나갈 수 있는가"),
         ("최소 이동 재배치", "기존 택배 1개만 옮기는 답"), ("누락·오하차 방지", "출발 전 검사 · 인계 확인")]
for i, (h, d) in enumerate(funcs):
    x = L + i * 2.96
    text(s, h, x, 5.1, 2.8, 0.5, 23, True, TEAL if i == 2 else DARK)
    text(s, d, x, 5.65, 2.8, 0.4, 13.5, False, GREY)

# ---------------------------------------------------------------- 5. 구분: 시스템 구성
divider("02", "시스템 구성", "HuskyLens · DE2 안의 RISC-V · 노트북 대시보드")

# ---------------------------------------------------------------- 6. 블록도
s = slide(notes="FPGA 주변회로는 받은 값을 옮기기만 합니다. 좌표를 칸으로 바꾸는 것부터 LED, 시리얼 문자열까지 RISC-V 프로그램이 만듭니다. "
                "CORE와 CONTROLLER는 Project 1 RTL을 그대로 씁니다.")
title(s, "시스템 구성", "카메라가 보고, RISC-V가 판단하고, 노트북은 보여 준다", "판단하는 곳 · RISC-V 하나")
box(s, L, 3.15, 2.48, 1.54, fill=TINT, line=RULE)
text(s, "HuskyLens", L, 3.24, 2.48, 0.49, 25, True, TEAL, "c")
text(s, "AprilTag 8개", L, 3.79, 2.48, 0.32, 14.25, True, DARK, "c")
text(s, "태그 ID · 화면 좌표", L, 4.20, 2.48, 0.31, 14.25, False, GREY, "c")
text(s, "UART 9600", 3.3, 3.5, 0.96, 0.3, 11, True, TEAL, "c")
box(s, 3.51, 3.85, 0.53, 0.12, fill=TEAL, shape=MSO_SHAPE.RIGHT_ARROW)
box(s, 4.22, 2.33, 4.90, 2.93, fill="FFFFFF", line=TEAL)
text(s, "DE2 FPGA", 4.40, 2.40, 4.52, 0.41, 18.75, True, TEAL)
box(s, 4.40, 2.84, 4.54, 2.25, fill=TINT, line=RULE)
text(s, "RISC-V CORE", 4.40, 2.97, 4.54, 0.51, 30, True, TEAL, "c")
text(s, "좌표→칸 · 배치 탐색 · 하차 검증", 4.40, 3.58, 4.54, 0.44, 18, True, DARK, "c")
for i, t in enumerate(["태그 표 · 판단 없음", "시리얼 · 판단 없음"]):
    box(s, 4.55 + i * 2.2, 4.30, 2.04, 0.49, fill="FFFFFF", line=RULE)
    text(s, t, 4.55 + i * 2.2, 4.30, 2.04, 0.49, 13.5, True, DARK, "c")
text(s, "UART 115200", 9.12, 3.5, 0.88, 0.3, 10, True, GREY, "c")
box(s, 9.29, 3.85, 0.53, 0.12, fill=MID, shape=MSO_SHAPE.RIGHT_ARROW)
box(s, 10.0, 3.15, 2.48, 1.54, fill=CARD, line=RULE)
text(s, "노트북", 10.0, 3.24, 2.48, 0.49, 25, True, DARK, "c")
text(s, "대시보드 · 안내음", 10.0, 3.79, 2.48, 0.32, 14.25, True, DARK, "c")
text(s, "표시만 · 판단 없음", 10.0, 4.20, 2.48, 0.31, 14.25, False, GREY, "c")
rule(s, 5.74)
text(s, "Project 1 CORE 그대로", L, 5.95, 6.4, 0.65, 34.5, True, TEAL)
text(s, "5단 파이프라인 · 명령 8종 · 50 MHz", 6.91, 6.02, 5.57, 0.53, 23.25, True, DARK, "r")

# ---------------------------------------------------------------- 7. 실물
s = slide(notes="X, A, B는 양 끝에 태그를 두 개 붙여 방향을 알아냅니다. C와 P는 정사각형이라 가운데 태그 하나입니다.")
title(s, "화물칸과 화물", "5×5 격자와 확인대를 카메라 한 대로 본다")
gx, gy, gc = L, 2.45, 0.6
grid(s, [".A.CC", "BAXCC", "BAX..", "BBXXX", "....."], gx, gy, gc)
door(s, gx, gy, gc)
box(s, gx + 3.3, gy, 1.75, 3.0, fill=TINT, line=RULE)
text(s, "확인대", gx + 3.3, gy + 1.05, 1.75, 0.45, 20, True, TEAL, "c")
text(s, "픽업 · 인계", gx + 3.3, gy + 1.5, 1.75, 0.35, 13.5, False, GREY, "c")
text(s, "화물칸 150 × 150 mm · 한 칸 30 mm", gx, gy + 3.12, 3.2, 0.3, 12, False, GREY)
text(s, "90 × 150 mm", gx + 3.3, gy + 3.12, 1.75, 0.3, 12, False, GREY, "c")
text(s, "오른쪽 변 = 하차 문", gx, gy + 3.45, 3.2, 0.3, 12, True, TEAL)
tx = 6.55
for cx, h in ((tx, "화물"), (tx + 1.7, "태그 ID"), (tx + 3.0, "모양"), (tx + 4.45, "방향 인식")):
    text(s, h, cx, 2.1, 1.5, 0.35, 13, True, GREY)
pk = [("C", ["##", "##"], "1", "2×2 · 4칸", "필요 없음"),
      ("X", ["###", "..#", "..#"], "2, 3", "ㄱ자 · 5칸", "4방향"),
      ("A", ["###"], "4, 6", "막대 · 3칸", "4방향"),
      ("B", ["##", ".#", ".#"], "5, 7", "ㄱ자 · 4칸", "4방향"),
      ("P", ["##", "##"], "8", "2×2 · 4칸", "필요 없음")]
for i, (ch, shape, tag, desc, rot) in enumerate(pk):
    y = 2.5 + i * 0.72
    rule(s, y, tx, 5.92)
    text(s, ch, tx, y + 0.1, 0.4, 0.52, 24, True, TEAL)
    m = 0.15
    oy = y + 0.36 - len(shape) * m / 2
    for r, row in enumerate(shape):
        for c, v in enumerate(row):
            if v == "#":
                box(s, tx + 0.55 + c * m, oy + r * m, m - 0.02, m - 0.02, fill=CARGO[ch][0])
    text(s, tag, tx + 1.7, y + 0.1, 1.2, 0.52, 19, True)
    text(s, desc, tx + 3.0, y + 0.1, 1.4, 0.52, 16, False, GREY)
    text(s, rot, tx + 4.45, y + 0.1, 1.47, 0.52, 16, False, GREY)
rule(s, 2.5 + 5 * 0.72, tx, 5.92)
text(s, "배송 순서 C → X → A → B · P는 배송 중에 새로 싣는 픽업 화물", tx, 6.25, 5.92, 0.35, 14, True, DARK)

# ---------------------------------------------------------------- 8. 구분: RISC-V 판단
divider("03", "RISC-V 판단", "25비트 마스크 · AND 한 번으로 충돌과 하차 길 검사")

# ---------------------------------------------------------------- 9. 알고리즘
s = slide(notes="미리 계산해 두는 것은 모양·위치·회전별 마스크 표뿐입니다. 어디에 놓을지는 표에 없고, RISC-V가 실행 중에 후보를 하나씩 검사해 고릅니다.")
title(s, "비트마스크로 판단", "5×5 = 25칸을 32비트 워드 하나에 담는다")
steps = [("01", "점유 마스크", "후보 자리 AND 실린 화물 = 0", "겹치지 않는다"),
         ("02", "하차 경로 마스크", "문까지 지나갈 칸 AND 다른 화물 = 0", "막히지 않고 나간다"),
         ("03", "순차 하차 검증", "배송 순서대로 검사 → 통과하면 빼고 다음", "끝까지 나가면 통과")]
for i, (no, h, f, d) in enumerate(steps):
    y = 2.3 + i * 1.12
    rule(s, y, L, 6.6)
    text(s, no, L, y + 0.14, 0.8, 0.5, 24, True, TEAL)
    text(s, h, L + 0.85, y + 0.12, 5.7, 0.5, 24, True)
    text(s, f, L + 0.85, y + 0.6, 5.7, 0.38, 15.5, False, GREY)
    text(s, d, L + 4.1, y + 0.17, 2.5, 0.4, 15.5, True, TEAL, "r")
rule(s, 2.3 + 3 * 1.12, L, 6.6)
gx, gy, gc = 8.45, 2.3, 0.62
text(s, "02의 예 · X가 나갈 길", gx, 1.9, 3.3, 0.32, 13, True, GREY)
grid(s, [".A.PP", "BAXPP", "BAX..", "BBXXX", "....."], gx, gy, gc, mark=((1, 3), (1, 4)))
door(s, gx, gy, gc)
text(s, "하차 문", gx + 3.3, gy + 1.3, 0.7, 0.5, 12, True, TEAL)
text(s, "X의 경로에 P · AND ≠ 0 · 막힘", gx, gy + 3.2, 3.9, 0.35, 15, True, WARN)
rule(s, 5.98)
text(s, "표는 마스크만 · 답은 RISC-V가 찾는다", L, 6.12, 7.2, 0.6, 28, True, TEAL)
text(s, "LW · AND · ADD · SUB · BEQ", 8.0, 6.17, 4.47, 0.5, 21, True, DARK, "r")

# ---------------------------------------------------------------- 10. 핵심 장면
s = slide(notes="C를 내린 자리에 P가 딱 들어가지만, 다음 배송인 X가 문으로 나가는 길을 막습니다. "
                "RISC-V는 P는 그대로 두고 X 하나만 옮기는 답을 계산합니다. 사람이 X를 옮기면 카메라로 확인해 픽업을 완료합니다.")
title(s, "재배치 한 장면", "배송 중에 새 택배 P가 생겼다 · 남은 순서 X → P → A → B")
gc = 0.5
scenes = [("① 출발 전", [".A.CC", "BAXCC", "BAX..", "BBXXX", "....."], "C → X → A → B 순서로 나간다", DARK, ()),
          ("② P를 빈자리에", [".A.PP", "BAXPP", "BAX..", "BBXXX", "....."], "X가 P에 막힌다 · 픽업 보류", WARN, ((1, 3), (1, 4))),
          ("③ X 하나만 이동", [".A.PP", "BA.PP", "BA..X", "BB..X", "..XXX"], "X → P → A → B 모두 나간다", TEAL, ())]
for i, (h, rows, cap, col, mark) in enumerate(scenes):
    x = L + i * 4.2
    text(s, h, x, 2.1, 3.4, 0.42, 20, True, col)
    grid(s, rows, x, 2.58, gc, mark)
    door(s, x, 2.58, gc)
    text(s, cap, x, 5.17, 3.6, 0.35, 14.5, True, col)
    if i < 2:
        box(s, x + 3.15, 3.7, 0.6, 0.2, fill=MID, shape=MSO_SHAPE.RIGHT_ARROW)
rule(s, 5.68)
text(s, "1 → 0", L, 5.8, 3.4, 0.95, 58, True, TEAL)
text(s, "순서대로 내릴 때 막히는 택배", 3.45, 6.02, 4.0, 0.5, 21, True, GREY)
text(s, "채운 칸은 16칸으로 같다 · 옮긴 택배 1개", 7.9, 6.05, 4.57, 0.45, 17, True, DARK, "r")

# ---------------------------------------------------------------- 11. 구분: 시연과 검증
divider("04", "시연과 검증", "실물 시연 · 기여도 · 시뮬레이션과 보드")

# ---------------------------------------------------------------- 12. 시연
s = slide(notes="6번과 7번이 핵심입니다. 실물이 막히면 로그 재생으로 같은 흐름을 보여 주고, 재생임을 말합니다.")
title(s, "시연 순서", right="배송 리스트를 노트북에서 보드로 주입")
for cx, h in ((L, "#"), (L + 0.7, "조작"), (6.75, "보드 반응")):
    text(s, h, cx, 1.62, 4.0, 0.32, 13, True, GREY)
demo = [("C를 빼고 출발 (KEY2)", "누락 경고 · 빨간 LED", 0),
        ("C 대신 A를 확인대에", "오하차 경고 · 인계되지 않음", 0),
        ("C를 확인대에 · 인계 (KEY1)", "1/4건 · 25%", 0),
        ("새 택배 P를 확인대에", "픽업 모드 · X를 옮길 자리 추천", 0),
        ("P만 빈자리에 실음", "픽업 보류 · X 이동 추천 유지", 1),
        ("X 하나만 옮김", "픽업 완료 · 막히는 택배 1 → 0", 1),
        ("X · P · A · B 인계", "5/5건 · 100% · 종료", 0),
        ("SW0 올림 · RISC-V 정지", "카메라는 살아 있고 판단만 멈춤", 0)]
for i, (act, out, key) in enumerate(demo):
    y = 1.98 + i * 0.56
    if key:
        box(s, L, y + 0.01, W, 0.55, fill=TINT)
    else:
        rule(s, y)
    col = TEAL if key else DARK
    text(s, str(i + 1), L + 0.12, y, 0.5, 0.56, 19, True, TEAL)
    text(s, act, L + 0.7, y, 5.0, 0.56, 18, True, col)
    text(s, out, 6.75, y, 5.6, 0.56, 17, False, col if key else GREY)
rule(s, 1.98 + 8 * 0.56)
text(s, "5 · 6번이 핵심 장면 · 8번이 기여도 증명", L, 6.6, W, 0.35, 14, True, GREY)

# ---------------------------------------------------------------- 13. 기여도
s = slide(notes="같은 기능을 두 장치에 중복으로 세지 않았습니다. SW0으로 RISC-V만 멈추면 카메라 응답 LED는 계속 깜빡이지만 지도, LED, HEX, 시리얼 판단이 모두 멈춥니다. "
                "HuskyLens 케이블을 뽑으면 위치 입력이 사라져 판단할 대상이 없어집니다.")
title(s, "두 장치의 기여도", right="같은 기능을 중복으로 세지 않음")
for i, (who, big, lab, l1, l2) in enumerate([
        ("HuskyLens", "25%", "위치 입력", "AprilTag 8개의 ID와 화면 좌표", "화물 위치를 아는 유일한 입력"),
        ("RISC-V", "55%", "판단 전체", "좌표→칸 · 배치 탐색 · 하차 검증 · 재배치", "배송 상태 · LED/HEX · 시리얼 출력")]):
    x = L + i * 6.09
    box(s, x, 1.69, 5.54, 2.67, fill=CARD)
    text(s, who, x + 0.24, 1.8, 5.06, 0.38, 18, True, TEAL)
    text(s, big, x + 0.23, 2.24, 3.65, 0.73, 44, True)
    text(s, lab, x + 3.34, 2.51, 1.96, 0.38, 15.75, False, GREY, "r")
    text(s, l1, x + 0.24, 3.18, 5.09, 0.4, 16.5, False, GREY)
    text(s, l2, x + 0.24, 3.60, 5.09, 0.4, 16.5, False, GREY)
rule(s, 4.74)
text(s, "80%", L, 5.05, 5.73, 1.04, 64.5, True, TEAL)
text(s, "두 장치 합산 · 기준 40% 이상", L, 6.17, 5.7, 0.39, 21, True, GREY)
text(s, "FPGA 주변회로", 6.95, 5.12, 2.6, 0.6, 18, False, GREY)
text(s, "10%", 8.58, 5.10, 3.9, 0.6, 30, True, DARK, "r")
text(s, "노트북 표시", 6.95, 5.89, 2.6, 0.6, 18, False, GREY)
text(s, "10%", 8.58, 5.86, 3.9, 0.6, 30, True, DARK, "r")

# ---------------------------------------------------------------- 14. 검증
s = slide(notes="ISS는 생성된 기계어를 그대로 실행하는 명령어 시뮬레이터이고, 독립 파이썬 탐색(oracle)과 추천 위치를 비교합니다. "
                "52개 중 2개는 1개 이동으로도 P 자리가 없는 경우로, 보드도 '놓을 곳 없음'을 내고 oracle도 해가 없습니다. "
                "판단 시간과 완주 수는 시뮬레이션 값입니다.")
title(s, "검증", "같은 프로그램을 ISS · RTL · 보드에서 확인")
stats = [(FACTS["lists"], FACTS["lists_note"], "순서 24가지 × 픽업 조건 + 부분 적재"),
         (FACTS["time"], FACTS["time_note"], "후보 46개 · 약 5,100사이클"),
         (FACTS["le"], FACTS["le_note"], "Quartus 13.0 SP1 · DE2"),
         (FACTS["slack"], FACTS["slack_note"], "TimeQuest 최악 조건")]
for i, (big, lab, det) in enumerate(stats):
    x, y = L + (i % 2) * 6.09, 2.2 + (i // 2) * 1.75
    box(s, x, y, 5.54, 1.5, fill=CARD)
    text(s, big, x + 0.24, y + 0.18, 3.2, 0.7, 38, True, TEAL if i < 2 else DARK)
    text(s, lab, x + 2.9, y + 0.33, 2.4, 0.4, 15.5, True, GREY, "r")
    text(s, det, x + 0.24, y + 0.98, 5.06, 0.35, 14.5, False, GREY)
rule(s, 5.98)
text(s, "RTL = ISS", L, 6.12, 4.5, 0.6, 30, True, TEAL)
text(s, "같은 프레임을 넣고 시리얼 출력을 비교", 5.6, 6.17, 6.87, 0.5, 21, True, DARK, "r")

# ---------------------------------------------------------------- 15. 한계
s = slide(notes="화물은 사람이 옮기고 보드가 카메라로 확인합니다. 음성 명령은 노트북이 판단하게 되어 뺐습니다.")
title(s, "범위와 확장")
cols = [("지금 범위", DARK, ["2차원 단일층 · 직선 하차", "기존 택배는 최대 1개 이동",
                          "픽업은 등록된 P 한 개", "택배는 사람이 옮기고 보드가 확인"]),
        ("다음 단계", TEAL, ["여러 개 이동까지 탐색", "여러 층 적재 · 꺾이는 하차 길",
                          "픽업 화물 여러 개", "보드 부저와 음성 안내"])]
for i, (h, col, items) in enumerate(cols):
    x = L + i * 6.09
    box(s, x, 1.69, 5.54, 3.9, fill=CARD if i == 0 else TINT)
    text(s, h, x + 0.3, 1.9, 4.9, 0.55, 26, True, col)
    for k, it in enumerate(items):
        text(s, it, x + 0.3, 2.7 + k * 0.66, 4.95, 0.5, 19, False, DARK if i == 0 else GREY)
text(s, "눈은 HuskyLens · 판단은 RISC-V", L, 5.95, W, 0.65, 34.5, True, TEAL)

# ---------------------------------------------------------------- 16. 끝
s = slide(COVER)
box(s, 0.92, 2.30, 0.97, 0.05, fill=COVER_ACC)
text(s, "Pack Smart. Deliver Right.", 0.89, 2.59, 11.56, 1.16, 58, True, "FFFFFF")
text(s, "CARGO FIT · 질문 받겠습니다", 0.93, 4.10, 11.46, 0.5, 22.5, False, COVER_TXT)
text(s, FACTS["team"] + " · " + FACTS["names"], 0.94, 4.67, 11.46, 0.41, 18.75, False, COVER_TXT)

prs.save(OUT)
print("saved", OUT, len(prs.slides), "slides")
