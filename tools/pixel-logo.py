# 도트 로고 만들기: 아래 그림(24x24)을 고치고 `python3 tools/pixel-logo.py` 실행 → assets/logo.svg
# 글자 하나 = 한 칸.
ART = """
.....G...G....G...G.....
.....G...G....G...G.....
..KKKKKKKKKKKKKKKKKKKK..
..KDDDDDDDDDDDDDDDDDDK..
..KDdDDDDDDDDDDDDDDDDK..
GGKDDDDDDDDDDDDDDDDDDKGG
..KDDBBBBBBBBBBBBBDDDK..
..KDBFFFFFFFFFFFFFBDSK..
..KBFFFBBFFBFFBFBFFBSK..
GGKBFFBFFBFBFBFFBFFBSKGG
..KBFFBFFBFBBFFFBFFBSK..
..KBFFBFFBFBFBFFFFFBSK..
..KBFFFBBFFBFFBFBFFBSK..
..KDBFFFFFFFFFFFFFBDSK..
GGKDDBBBFFBBBBBBBBDDSKGG
..KDSSSBFBSSSSSSSSSSSK..
..KDDDBFBSSDDDDDDDDDDK..
..KDDBBBSSDDDDDDDDDDDK..
GGKDDDSSSDDDDDDDDDDDDKGG
..KDDDDDDDDDDDDDDDDDDK..
..KDDDDDDDDDDDDDDDDDDK..
..KKKKKKKKKKKKKKKKKKKK..
.....G...G....G...G.....
.....G...G....G...G.....
"""
COLORS = {
    "G": "#9da3ab",  # 칩 핀
    "K": "#1b1d22",  # 칩 테두리
    "D": "#3a3e47",  # 칩 몸통
    "d": "#70767f",  # 1번 핀 표시 점
    "B": "#111111",  # 말풍선 선 / 글자
    "F": "#ffffff",  # 말풍선 안
    "S": "#8a8f98",  # 말풍선 그림자
}
rows = ART.strip().splitlines()
rects = []
for y, row in enumerate(rows):
    for x, ch in enumerate(row):
        if ch in COLORS:
            rects.append(f'<rect x="{x}" y="{y}" width="1" height="1" fill="{COLORS[ch]}"/>')
w, h = len(rows[0]), len(rows)
svg = (f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {w} {h}" shape-rendering="crispEdges" '
       'role="img" aria-label="JinjuWiki logo">\n' + "\n".join(rects) + "\n</svg>\n")
open("assets/logo.svg", "w").write(svg)
print("wrote assets/logo.svg")

# 브라우저 탭 아이콘(favicon)용 PNG — 같은 그림을 4배로 키워서 assets/favicon.png
import struct, zlib
S = 4
def rgba(ch):
    if ch not in COLORS: return b"\x00\x00\x00\x00"
    c = COLORS[ch].lstrip("#")
    return bytes(int(c[i:i+2], 16) for i in (0, 2, 4)) + b"\xff"
raw = b""
for row in rows:
    line = b"".join(rgba(ch) * S for ch in row)
    raw += (b"\x00" + line) * S
def chunk(t, d): return struct.pack(">I", len(d)) + t + d + struct.pack(">I", zlib.crc32(t + d))
png = (b"\x89PNG\r\n\x1a\n" + chunk(b"IHDR", struct.pack(">IIBBBBB", w * S, h * S, 8, 6, 0, 0, 0))
       + chunk(b"IDAT", zlib.compress(raw)) + chunk(b"IEND", b""))
open("assets/favicon.png", "wb").write(png)
print("wrote assets/favicon.png")
