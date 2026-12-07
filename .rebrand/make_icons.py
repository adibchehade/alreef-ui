import sys, os
from PIL import Image, ImageDraw, ImageFont
root = sys.argv[1]
F = "/usr/share/fonts/truetype/google-fonts/Poppins-Bold.ttf"
GREEN = (196, 232, 120)  # matches the original lime accent
def icon(size):
    s = size * 4
    im = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    d.rounded_rectangle([0, 0, s - 1, s - 1], radius=int(s * 0.22), fill=(0, 0, 0, 255))
    f = ImageFont.truetype(F, int(s * 0.42))
    t = "AR"
    b = d.textbbox((0, 0), t, font=f)
    d.text(((s - (b[2]-b[0]))/2 - b[0], (s - (b[3]-b[1]))/2 - b[1]), t, font=f, fill=GREEN)
    return im.resize((size, size), Image.LANCZOS)
for n in (16, 24, 32, 64, 192, 512):
    icon(n).save(os.path.join(root, f"frontend/public/icons/alreef-ui-{n}.png"))
for mode, bg, fg in (("dark", (0,0,0,0), (255,255,255)), ("light", (0,0,0,0), (20,20,20))):
    im = Image.new("RGBA", (400, 200), bg); d = ImageDraw.Draw(im)
    im.paste(icon(120), (30, 40), icon(120))
    f = ImageFont.truetype(F, 64)
    d.text((170, 52), "Alreef", font=f, fill=fg)
    im.save(os.path.join(root, f"media/alreef-ui-{mode}.png"))
# docs site logos
import shutil
docs = os.path.join(root, "docs/public")
if os.path.isdir(docs):
    icon(256).save(os.path.join(docs, "favicon.png"))
    icon(512).save(os.path.join(docs, "icon.png"))
    for mode in ("dark", "light"):
        shutil.copy(os.path.join(root, f"media/alreef-ui-{mode}.png"), os.path.join(docs, f"logo-{mode}.png"))
