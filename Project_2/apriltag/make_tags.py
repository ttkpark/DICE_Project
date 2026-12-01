"""HuskyLens 태그 인식용 AprilTag 36h11 #1~#8 을 A4 PDF 두 개로 만든다.

  apriltag_36h11_ID1-8_large.pdf : 한 장에 하나, 검은 테두리 160 mm (사람 등 / 멀리서 인식)
  apriltag_36h11_ID1-8_small.pdf : 한 장에 여덟 개, 검은 테두리 48 mm (박스 윗면)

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
    print("PASS")


if __name__ == "__main__":
    if "--check" in sys.argv:
        check()
    else:
        make_large()
        make_small()
        print(LARGE.name, SMALL.name)
