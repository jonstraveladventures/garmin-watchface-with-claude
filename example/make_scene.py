"""Draw the example face's landscape: layered mountains at dusk with a low sun and pines.

Usage: python make_scene.py <out.png>
Few, flat colours on purpose, so the compiler can store it with a small palette.
"""
import sys
import random
from PIL import Image, ImageDraw

W, H = 416, 150
out = sys.argv[1]
random.seed(4)

im = Image.new("RGB", (W, H), (0, 0, 0))
d = ImageDraw.Draw(im)

SUN = (255, 170, 0)
FAR = (85, 0, 85)
MID = (170, 0, 85)
NEAR = (85, 0, 0)
TREE = (0, 0, 0)


def ridge(base, amp, step, jitter):
    pts = [(0, H)]
    x = 0
    y = base
    while x <= W:
        pts.append((x, y))
        x += step
        y = max(base - amp, min(base + amp // 2, y + random.randint(-jitter, jitter)))
    pts.append((W, y))
    pts.append((W, H))
    return pts


# Low sun, half behind the far range
d.ellipse((250, 18, 318, 86), fill=SUN)
d.polygon(ridge(70, 34, 26, 22), fill=FAR)
d.polygon(ridge(98, 26, 20, 16), fill=MID)
d.polygon(ridge(122, 14, 14, 8), fill=NEAR)

# A few pines along the near ridge
for cx, h in [(60, 34), (78, 26), (330, 30), (348, 40), (366, 24)]:
    base = 140
    for i in range(3):
        top = base - h + i * h // 4
        half = h // 3 - i * 2
        d.polygon([(cx, top), (cx - half, base - i * h // 5), (cx + half, base - i * h // 5)], fill=TREE)
    d.rectangle((cx - 1, base - 4, cx + 1, H), fill=TREE)

im.save(out)
print(out, im.size, len(im.getcolors()), "colours")
