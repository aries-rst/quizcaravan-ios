"""Store pictures: a caption over a screenshot. store_pics.py <folder with shots>"""
import sys, os
from PIL import Image, ImageDraw, ImageFont, ImageOps
W, H = 1320, 2868; D = sys.argv[1]; F = "QuizCaravan/Res/fonts/Rubik-Bold.ttf"
P = [("map", "#C8372D", "1,354 questions\nin 11 cities", "1354 вопроса\nв 11 городах"), ("flags", "#0B7A70", "Find the\nright flag", "Найдите\nнужный флаг"), ("sea_2", "#14598C", "Who is hiding\nin the deep?", "Кто прячется\nв глубине?"), ("dino_0_a", "#7A4A12", "A fact after\nevery answer", "Факт после\nкаждого ответа"),
     ("capitals", "#2F6B2C", "Capitals by\nthe outline", "Столицы\nпо силуэту"), ("movies_1", "#5B3A8C", "Guess the actor\nby the roles", "Угадайте актёра\nпо ролям"), ("truelie_4", "#A12C5C", "Fact\nor myth?", "Правда\nили миф?"), ("shelf", "#4A4F1E", "Collect\nyour finds", "Собирайте\nнаходки")]
for l, loc, k in (("en", "en-US", 2), ("ru", "ru", 3)):
    os.makedirs(f"store/{loc}", exist_ok=True)
    for n, p in enumerate(P):
        a = p[0].split("_"); s = Image.open(f"{D}/{'_'.join([a[0], l] + a[1:])}.png").convert("RGB")
        im = Image.new("RGB", (W, H), p[1]); d = ImageDraw.Draw(im); f = ImageFont.truetype(F, 136)
        d.multiline_text((W / 2, 300), p[k], font=f, fill="white", anchor="mm", align="center", spacing=22)
        w = 1080; h = round(w * s.height / s.width); s = s.resize((w, h), Image.LANCZOS)
        m = Image.new("L", (w * 2, h * 2), 0); ImageDraw.Draw(m).rounded_rectangle((0, 0, w * 2, h * 2), 220, fill=255); m = m.resize((w, h), Image.LANCZOS)
        x, y = (W - w) // 2, 580; d.rounded_rectangle((x - 16, y - 16, x + w + 16, y + h + 16), 126, fill="#0A1A22"); im.paste(s, (x, y), m)
        im.save(f"store/{loc}/{n + 1:02d}_{a[0]}.jpg", quality=90)
Image.open(f"{D}/settings_en.png").convert("RGB").save("store/iap_review.png")
