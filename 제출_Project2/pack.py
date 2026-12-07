"""제출 zip 다시 묶기: Project_2 의 발표 PPT 를 제출 폴더에 복사하고 zip 을 새로 만든다.
  python 제출_Project2/pack.py"""
import shutil
import zipfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
D = HERE / "Project2_CARGO_FIT_1팀"
PPT = HERE.parent / "Project_2" / "Project2_CARGO_FIT_1팀_발표.pptx"
if PPT.exists():
    shutil.copy2(PPT, D / PPT.name)
    print("PPT 넣음:", PPT.name, PPT.stat().st_size // 1024, "KB")
else:
    print("PPT 없음:", PPT)
out = HERE / "Project2_CARGO_FIT_1팀.zip"
files = sorted(f for f in D.rglob("*") if f.is_file() and not f.name.startswith("~$"))
with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
    for f in files:
        z.write(f, f.relative_to(HERE))
print(len(files), "개 파일 ->", out, out.stat().st_size // 1024, "KB")
