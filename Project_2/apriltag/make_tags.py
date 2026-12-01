"""HuskyLens 태그 인식용 AprilTag 36h11 #1~#8 을 A4 PDF 두 개로 만든다.

  apriltag_36h11_ID1-8_large.pdf : 한 장에 하나, 검은 테두리 160 mm (사람 등 / 멀리서 인식)
  apriltag_36h11_ID1-8_small.pdf : 한 장에 여덟 개, 검은 테두리 48 mm (박스 윗면)
  apriltag_36h11_ID1-8_x2_25mm_20mm.pdf : CARGO FIT 택배 모형용. 1쪽 25 mm, 2쪽 20 mm, ID 마다 2개씩
  (택배 윗면 종이 cargo_block_tops_v2.pdf 는 make_tops_v2.py 가 만든다. 이 파일의 draw_block 을 쓴다)
  cargo_print.pdf : 위 CARGO FIT 인쇄물을 한 파일로 묶은 것 (윗면 1쪽 + 낱장 태그 25 mm 1쪽 + 바닥 1쪽)
  cargo_floor_240x150.pdf : CARGO FIT 바닥 (A4 가로). 화물칸 5x5(30 mm 칸) + 확인대 90x150 mm

비트 배치는 AprilRobotics/apriltag-imgs 의 tag36h11 공식 PNG(tag36_11_0000N.png)에서 옮겼다.
벡터 사각형으로 그려서 인쇄 크기와 상관없이 선명하다. 인쇄할 때 '실제 크기(100%)' 로 뽑는다.

실행: python make_tags.py   (PyMuPDF 필요, 맑은 고딕 폰트 사용)
확인: python make_tags.py --check  (PDF 를 그림으로 그려 OpenCV 로 ID 를 다시 읽는다)
"""
import sys
from pathlib import Path

import fitz  # PyMuPDF

# '#' 검정, '.' 흰색. 8x8 = 검은 테두리 1칸 + 데이터 6x6
TAGS = {
    1: "########/#..#..##/##.#...#/#....###/##..####/#.#..#.#/###.##.#/########",
    2: "########/#..#...#/##.##.##/#.######/###.##.#/####.###/###...##/########",
    3: "########/#...##.#/####...#/#.##...#/#.#.##.#/#..##.##/##..####/########",
    4: "########/#...#.##/#....###/#.#....#/###.#.##/#.######/#.###.##/########",
    5: "########/#....###/#..###.#/#..#..##/#.#.#..#/###...##/#.#..###/########",
    6: "########/######.#/##.#..##/#.#.##.#/##...#.#/#####.##/####.#.#/########",
    7: "########/####.###/####..##/##.#.###/#.#...##/####...#/##.#.###/########",
    8: "########/###.####/#.#.#..#/####...#/##.....#/#...#.##/#.#..#.#/########",
}
MM = 72 / 25.4
A4 = (210 * MM, 297 * MM)
FONT = "C:/Windows/Fonts/malgun.ttf"
OUT = Path(__file__).resolve().parent
LARGE = OUT / "apriltag_36h11_ID1-8_large.pdf"
SMALL = OUT / "apriltag_36h11_ID1-8_small.pdf"
MINI = OUT / "apriltag_36h11_ID1-8_x2_25mm_20mm.pdf"
FLOOR = OUT / "cargo_floor_240x150.pdf"
TOPS = OUT / "cargo_block_tops_v2.pdf"   # make_tops_v2.py 가 만든다
PRINT = OUT / "cargo_print.pdf"


def draw_tag(page, tid, x, y, size_mm):
    """(x, y) mm 위치에 검은 테두리 한 변 size_mm 인 태그. 바깥 흰 여백은 페이지가 준다."""
    cell = size_mm / 8
    e = 0.1  # 칸끼리 살짝 겹치고 한 도형으로 한 번에 채워 칸 사이 흰 틈을 없앤다
    shape = page.new_shape()
    for r, row in enumerate(TAGS[tid].split("/")):
        for c, v in enumerate(row):
            if v == "#":
                shape.draw_rect(fitz.Rect((x + c * cell - e) * MM, (y + r * cell - e) * MM,
                                          (x + (c + 1) * cell + e) * MM, (y + (r + 1) * cell + e) * MM))
    shape.finish(color=None, fill=(0, 0, 0), width=0)
    shape.commit()


def text(page, x, y, s, size, gray=0.0):
    page.insert_text((x * MM, y * MM), s, fontsize=size, fontname="malgun", fontfile=FONT,
                     color=(gray, gray, gray))


def centered(page, cx, y, s, size, gray=0.0):
    w = fitz.Font(fontfile=FONT).text_length(s, fontsize=size) / MM
    text(page, cx - w / 2, y, s, size, gray)


def dashed(page, x0, y0, x1, y1):
    page.draw_line((x0 * MM, y0 * MM), (x1 * MM, y1 * MM), color=(0.6, 0.6, 0.6),
                   width=0.5, dashes="[3 3] 0")


def make_large():
    doc = fitz.open()
    size = 160
    for tid in TAGS:
        page = doc.new_page(width=A4[0], height=A4[1])
        x, y = (210 - size) / 2, 50
        draw_tag(page, tid, x, y, size)
        centered(page, 105, 25, f"ID {tid}", 40)
        centered(page, 105, 236, f"AprilTag 36h11 #{tid}  ·  검은 테두리 {size} mm  ·  100% 크기로 인쇄", 11, 0.35)
        centered(page, 105, 246, "태그 바깥 흰 여백(20 mm 이상)을 자르지 마세요", 11, 0.35)
        centered(page, 105, 266, "HuskyLens ID 는 학습 순서로 정해짐 → Tag Recognition, Learn Multiple 켜고 ID1 → ID8 순서로 학습", 9, 0.5)
    doc.subset_fonts()  # 쓰인 글자만 넣어 13 MB -> 수십 KB
    doc.save(LARGE, garbage=4, deflate=True)


def make_small():
    doc = fitz.open()
    page = doc.new_page(width=A4[0], height=A4[1])
    size, col_w, row_h, top = 48, 105, 68, 18
    centered(page, 105, 11, "HuskyLens 태그 ID1~ID8 (AprilTag 36h11, 검은 테두리 48 mm, 100% 크기로 인쇄) · ID1 → ID8 순서로 학습", 9, 0.35)
    for i, tid in enumerate(TAGS):
        col, row = i % 2, i // 2
        cx = col * col_w + col_w / 2
        y = top + row * row_h + 7   # 태그 둘레 흰 여백 >= 1칸(6 mm)
        draw_tag(page, tid, cx - size / 2, y, size)
        centered(page, cx, y + size + 11, f"ID {tid}", 14)
    for row in range(1, 4):
        dashed(page, 5, top + row * row_h, 205, top + row * row_h)
    dashed(page, 105, top, 105, top + 4 * row_h)
    doc.subset_fonts()  # 쓰인 글자만 넣어 13 MB -> 수십 KB
    doc.save(SMALL, garbage=4, deflate=True)


def line(page, x0, y0, x1, y1, gray, width):
    page.draw_line((x0 * MM, y0 * MM), (x1 * MM, y1 * MM), color=(gray, gray, gray), width=width)


def make_mini():
    """쪽마다 한 크기. 4열 x 4행, 한 행에 ID 두 종류를 2개씩. 점선이 자르는 선(흰 여백 4 mm 포함)."""
    doc = fitz.open()
    label_h = 4   # 아래 ID 글자 띠 4 mm (붙일 때 잘라내도 됨)
    for size in (25, 20):
        page = doc.new_page(width=A4[0], height=A4[1])
        pad = (30 - size) / 2   # 자른 조각이 바닥 한 칸(30 mm)과 같게. 25 mm 태그는 여백 2.5 mm 로 1칸(3.1 mm)보다 좁다
        cw, ch = 30, 30 + label_h
        left, top = (210 - 4 * cw) / 2, 30
        centered(page, 105, 14, f"CARGO FIT 태그 ID1~ID8 x 2개 · AprilTag 36h11 · 검은 테두리 {size} mm", 12)
        centered(page, 105, 21, "100% 크기로 인쇄 · 점선대로 자르면 30 x 30 mm (바닥 한 칸) + 아래 ID 띠 · 흰 여백을 더 깎지 마세요", 9, 0.35)
        for row in range(4):
            for col in range(4):
                tid = 2 * row + 1 + col // 2
                x, y = left + col * cw, top + row * ch
                draw_tag(page, tid, x + pad, y + pad, size)
                centered(page, x + cw / 2, y + ch - 1.0, f"ID {tid}", 7, 0.3)
        for i in range(5):
            dashed(page, left + i * cw, top, left + i * cw, top + 4 * ch)
            dashed(page, left, top + i * ch, left + 4 * cw, top + i * ch)
        for i in range(4):   # 글자 띠 위쪽 선: 여기까지 자르면 30 x 30 mm
            dashed(page, left, top + i * ch + 30, left + 4 * cw, top + i * ch + 30)
        line(page, 55, 280, 155, 280, 0, 0.8)
        centered(page, 105, 286, "100 mm (인쇄 후 자로 확인)", 8, 0.35)
    doc.subset_fonts()
    doc.save(MINI, garbage=4, deflate=True)


def make_floor():
    """A4 가로. 왼쪽 화물칸 150x150 mm (5x5, 30 mm 칸), 오른쪽 확인대 90x150 mm (3칸 폭). 칸 번호 = 열 + 5 x 행."""
    doc = fitz.open()
    page = doc.new_page(width=A4[1], height=A4[0])
    cell, n, pad_w = 30, 5, 90
    ox, oy = (297 - n * cell - pad_w) / 2, (210 - n * cell) / 2
    side = n * cell
    centered(page, 148.5, 10, f"CARGO FIT 바닥 · 화물칸 {side} x {side} mm (5 x 5, 한 칸 {cell} mm) + 픽업·하차 확인대 {pad_w} x {side} mm · 100% 크기로 인쇄", 9, 0.35)
    for i in range(1, n):   # 안쪽 격자선은 옅게: 태그 검출에 걸리지 않게
        line(page, ox + i * cell, oy, ox + i * cell, oy + side, 0.6, 0.6)
        line(page, ox, oy + i * cell, ox + side, oy + i * cell, 0.6, 0.6)
    for r in range(n):
        for c in range(n):
            text(page, ox + c * cell + 1.5, oy + r * cell + 4, str(c + n * r), 7, 0.6)
    page.draw_rect(fitz.Rect(ox * MM, oy * MM, (ox + side + pad_w) * MM, (oy + side) * MM), color=(0, 0, 0), width=1.5)
    line(page, ox + side, oy, ox + side, oy + side, 0, 1.5)
    centered(page, ox + side + pad_w / 2, oy + side / 2, "픽업·하차 확인대", 16, 0.75)
    centered(page, ox + side / 2, oy + side + 6, "화물칸", 9, 0.35)
    centered(page, ox + side + pad_w / 2, oy + side + 6, "확인대", 9, 0.35)
    line(page, ox, 203, ox + 100, 203, 0, 0.8)
    text(page, ox + 103, 204, "100 mm (인쇄 후 자로 확인)", 8, 0.35)
    doc.subset_fonts()
    doc.save(FLOOR, garbage=4, deflate=True)


def draw_block(page, name, ids, shape, color, x, y, size, cell=30):
    """(x, y) mm 에 택배 윗면. 바깥 선이 자르는 선, 몸 칸은 색, 태그 칸은 흰 여백을 위해 희게 둔다."""
    rgb = tuple(int(color[i:i + 2], 16) / 255 for i in (0, 2, 4))
    cells = {(r, c): ch for r, row in enumerate(shape) for c, ch in enumerate(row) if ch != "."}
    for (r, c), ch in cells.items():
        cx, cy = x + c * cell, y + r * cell
        if ch in "12":
            draw_tag(page, ids[int(ch) - 1], cx + (cell - size) / 2, cy + (cell - size) / 2, size)
        else:   # 0.2 mm 겹쳐 칸 사이 흰 틈을 없앤다
            page.draw_rect(fitz.Rect((cx - 0.2) * MM, (cy - 0.2) * MM, (cx + cell + 0.2) * MM, (cy + cell + 0.2) * MM),
                           color=None, fill=rgb, width=0)
        for (dr, dc), (x0, y0, x1, y1) in {(-1, 0): (0, 0, 1, 0), (1, 0): (0, 1, 1, 1),
                                           (0, -1): (0, 0, 0, 1), (0, 1): (1, 0, 1, 1)}.items():
            if (r + dr, c + dc) not in cells:
                line(page, cx + x0 * cell, cy + y0 * cell, cx + x1 * cell, cy + y1 * cell, 0, 1.2)
    for (r, c), ch in cells.items():   # 이름은 첫 몸 칸에 흰 글자 (선·색 위에 그린다)
        if ch == "#":
            page.insert_text(((x + c * cell + cell / 2 - 4) * MM, (y + r * cell + cell / 2 + 4) * MM), name,
                             fontsize=30, fontname="malgun", fontfile=FONT, color=(1, 1, 1))
            break
    text(page, x, y - 2.5, f"{name}  (ID {', '.join(map(str, ids))})", 10, 0.2)


def make_print():
    """make_tops_v2.py 를 먼저 돌려 윗면 PDF 가 있어야 한다."""
    doc = fitz.open(TOPS)
    doc.insert_pdf(fitz.open(MINI), to_page=0)   # 낱장 태그는 25 mm 쪽만
    doc.insert_pdf(fitz.open(FLOOR))
    doc.save(PRINT, garbage=4, deflate=True)


def check():
    """PDF 를 150 dpi 로 그려 OpenCV AprilTag 36h11 검출기로 ID 를 읽어 1..8 이 나오는지 본다."""
    import cv2
    import numpy as np
    det = cv2.aruco.ArucoDetector(cv2.aruco.getPredefinedDictionary(cv2.aruco.DICT_APRILTAG_36h11))

    def ids(pdf):
        found = []
        for page in fitz.open(pdf):
            pix = page.get_pixmap(dpi=150, colorspace=fitz.csGRAY)
            img = np.frombuffer(pix.samples, np.uint8).reshape(pix.h, pix.w)
            _, got, _ = det.detectMarkers(img)
            found.append(sorted(int(v) for v in got.ravel()) if got is not None else [])
        return found

    large, small = ids(LARGE), ids(SMALL)
    print("large:", large)
    print("small:", small)
    assert large == [[i] for i in range(1, 9)], large
    assert small == [list(range(1, 9))], small
    mini, floor = ids(MINI), ids(FLOOR)
    print("mini:", mini)
    print("floor:", floor)
    twice = sorted(list(range(1, 9)) * 2)
    assert mini == [twice, twice], mini   # 25 mm 쪽, 20 mm 쪽 모두 ID 마다 2개
    assert floor == [[]], floor           # 바닥 그림은 태그로 잘못 읽히지 않아야 한다
    tops = ids(TOPS)
    print("tops:", tops)
    assert tops == [list(range(1, 9))], tops   # 윗면 종이: 택배 5개에 태그 8개
    print("PASS")


if __name__ == "__main__":
    if "--check" in sys.argv:
        check()
    else:
        make_large()
        make_small()
        make_mini()
        make_floor()
        make_print()
        print(LARGE.name, SMALL.name, MINI.name, FLOOR.name, TOPS.name, PRINT.name)
