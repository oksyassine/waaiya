"""Android TV launcher banner (320x180, drawable-xhdpi/tv_banner.png): the English lockup on the app's light background.
uv run --with cairosvg python docs/brand/make_tv_banner.py"""
import os, re
import cairosvg

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
OUT = os.path.join(ROOT, "android/app/src/main/res/drawable-xhdpi/tv_banner.png")
W, H, BG = 320, 180, "#F6F7F5"

lockup = open(os.path.join(HERE, "lockup-en.svg")).read()
vb = [float(v) for v in re.search(r'viewBox="([^"]+)"', lockup).group(1).split()]
inner = re.sub(r"^<svg[^>]*>|</svg>\s*$", "", lockup.strip())
inner = re.sub(r"<title>.*?</title>", "", inner)
scale = min((W - 48) / vb[2], (H - 48) / vb[3])
x, y = (W - vb[2] * scale) / 2 - vb[0] * scale, (H - vb[3] * scale) / 2 - vb[1] * scale
svg = (f'<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}">'
       f'<rect width="{W}" height="{H}" fill="{BG}"/>'
       f'<g transform="translate({x:.2f} {y:.2f}) scale({scale:.4f})">{inner}</g></svg>')
os.makedirs(os.path.dirname(OUT), exist_ok=True)
cairosvg.svg2png(bytestring=svg.encode(), write_to=OUT, output_width=W, output_height=H)
print("wrote", OUT)
