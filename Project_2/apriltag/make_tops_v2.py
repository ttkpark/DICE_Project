"""CARGO FIT 택배 윗면 v2 (회전 인식용): cargo_block_tops_v2.pdf

  C(ID1), P(ID8) : 2x2, 태그를 정중앙에 (태그 조각 왼쪽 위가 택배 왼쪽 위에서 0.5칸, 0.5칸)
  X(ID2,3), A(ID4,6), B(ID5,7) : 양 끝 칸에 태그 하나씩 -> 두 태그의 상대 위치로 회전 인식
sw/cargo_gen.py 의 PKGS 와 같게 유지한다. 실행: python make_tops_v2.py (100% 크기로 인쇄)
"""
import fitz
import make_tags as T

MM, CELL, SIZE = T.MM, 30, 25
OUT = T.OUT / "cargo_block_tops_v2.pdf"
BLOCKS = [   # 이름, 태그 ID, 모양('c' 없는 2x2 는 중앙 태그), 색, 위치(mm)
    ("X", [2, 3], ["1##", "..#", "..2"], "2f6fde", (20, 35)),
    ("B", [5, 7], ["1#", ".#", ".2"],    "945ecf", (130, 35)),
    ("C", [1],    ["##", "##"],          "e8743b", (20, 150)),
    ("P", [8],    ["##", "##"],          "d6457b", (120, 150)),
    ("A", [4, 6], ["1#2"],               "19a979", (20, 235)),
]

doc = fitz.open()
page = doc.new_page(width=T.A4[0], height=T.A4[1])
T.centered(page, 105, 14, "CARGO FIT 택배 윗면 v2 · 한 칸 30 mm · 태그 25 mm (AprilTag 36h11) · 100% 크기로 인쇄", 11)
T.centered(page, 105, 21, "검은 바깥 선대로 자른다 · C, P 는 태그가 정중앙 · X, A, B 는 양 끝 태그 2개로 회전 인식", 9, 0.35)
for name, ids, shape, color, (x, y) in BLOCKS:
    if any("1" in row for row in shape):
        T.draw_block(page, name, ids, shape, color, x, y, SIZE, CELL)
        continue
    rgb = tuple(int(color[i:i + 2], 16) / 255 for i in (0, 2, 4))
    side = 2 * CELL
    page.draw_rect(fitz.Rect(x * MM, y * MM, (x + side) * MM, (y + side) * MM), color=(0, 0, 0), fill=rgb, width=1.2 * MM / 2.83)
    q = CELL / 2   # 태그 조각(30 x 30 흰 바탕) 왼쪽 위 = (0.5칸, 0.5칸)
    page.draw_rect(fitz.Rect((x + q) * MM, (y + q) * MM, (x + q + CELL) * MM, (y + q + CELL) * MM),
                   color=None, fill=(1, 1, 1), width=0)
    m = (CELL - SIZE) / 2
    T.draw_tag(page, ids[0], x + q + m, y + q + m, SIZE)
    page.insert_text(((x + 2.5) * MM, (y + 10.5) * MM), name, fontsize=24, fontname="malgun", fontfile=T.FONT, color=(1, 1, 1))
    T.text(page, x, y - 2.5, f"{name}  (ID {ids[0]}, 중앙)", 10, 0.2)
T.line(page, 20, 285, 120, 285, 0, 0.8)
T.text(page, 123, 286, "100 mm (인쇄 후 자로 확인)", 8, 0.35)
doc.subset_fonts()
doc.save(OUT, garbage=4, deflate=True)
print(OUT.name)
