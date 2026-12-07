# Paint "Alreef" over the 3X-UI brand in the full-page README screenshots.
import sys, glob, os
from PIL import Image, ImageDraw, ImageFont
root = sys.argv[1]
F = "/usr/share/fonts/truetype/google-fonts/Poppins-SemiBold.ttf"
if not os.path.exists(F):
    F = "/usr/share/fonts/truetype/google-fonts/Poppins-Bold.ttf"
font = ImageFont.truetype(F, 19)
for f in sorted(glob.glob(os.path.join(root, "media/0*.png"))):
    im = Image.open(f)
    if im.size != (1440, 880):
        continue
    mode = im.mode
    im = im.convert("RGBA")
    bg = im.getpixel((10, 10))
    dark = sum(bg[:3]) < 300
    d = ImageDraw.Draw(im)
    d.rectangle([20, 14, 98, 44], fill=bg)
    fg = (218, 218, 219, 255) if dark else (20, 20, 20, 255)
    b = d.textbbox((0, 0), "Alreef", font=font)
    d.text((25 - b[0], 22 - b[1]), "Alreef", font=font, fill=fg)
    im.convert(mode).save(f)
