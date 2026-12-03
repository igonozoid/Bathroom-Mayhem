"""Gera a arte da página do itch.io e o ícone do jogo a partir dos quadros
capturados pelo próprio Godot (tools/itch/captura.tscn): capa 630x500,
banner 960x300, fundo repetível 512, emblema 512, ícones, logo, telas em
720x1280 e os GIFs. Fonte: Noto Serif Display Black (licença OFL).
Uso, na raiz do repositório:
  godot --path . --fixed-fps 60 res://tools/itch/captura.tscn
  python3 docs/itch/make_itch_art.py"""
from PIL import Image, ImageDraw, ImageFont, ImageFilter
import glob
import os

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
Q = os.path.join(ROOT, "docs/itch/quadros")
OUT = os.path.join(ROOT, "docs/itch/imagens")
FONT = os.path.join(ROOT, "fontes/NotoSerifDisplay-Black.ttf")
SMALL = "/usr/share/fonts/truetype/noto/NotoSerif-Bold.ttf"

SOL = [(0.0, (255, 243, 200)), (0.5, (252, 158, 70)), (1.0, (214, 64, 82))]
AQUA = (111, 224, 210)
CREME = (255, 233, 200)
TINTA = (26, 13, 30)


def q(nome):
    return Image.open(os.path.join(Q, nome)).convert("RGBA")


def cover_crop(img, w, h, fx=0.5, fy=0.5):
    sw, sh = img.size
    s = max(w / sw, h / sh)
    img = img.resize((int(sw * s) + 1, int(sh * s) + 1), Image.NEAREST)
    x = int((img.width - w) * fx)
    y = int((img.height - h) * fy)
    return img.crop((x, y, x + w, y + h))


def sombra(img, topo=0.5, base=0.5, cor=(10, 4, 16)):
    w, h = img.size
    g = Image.new("L", (1, h))
    for y in range(h):
        k = y / (h - 1)
        g.putpixel((0, y), int(255 * min(1.0, topo * (1 - k) ** 2 + base * k ** 3)))
    escuro = Image.new("RGBA", (w, h), cor + (255,))
    return Image.composite(escuro, img, g.resize((w, h)))


def degrade(mask, paradas):
    caixa = mask.getbbox()
    g = Image.new("RGB", mask.size)
    d = ImageDraw.Draw(g)
    topo, base = caixa[1], caixa[3]
    for y in range(topo, base + 1):
        k = (y - topo) / max(1, base - topo)
        for i in range(len(paradas) - 1):
            a, ca = paradas[i]
            b, cb = paradas[i + 1]
            if a <= k <= b:
                t = (k - a) / max(1e-6, b - a)
                cor = tuple(int(ca[j] + (cb[j] - ca[j]) * t) for j in range(3))
                if 0.46 < k < 0.52:
                    cor = tuple(min(255, v + 34) for v in cor)
                d.line([(0, y), (g.width, y)], fill=cor)
                break
    return g


def titulo(canvas, texto, cx, y, tam, espaco, paradas=SOL, contorno=9, largura=None):
    while True:
        fonte = ImageFont.truetype(FONT, tam)
        larg = [fonte.getbbox(c)[2] - fonte.getbbox(c)[0] if c != " " else tam // 3 for c in texto]
        total = sum(larg) + espaco * (len(texto) - 1)
        if largura is None or total <= largura or tam < 20:
            break
        tam -= 2
    mask = Image.new("L", canvas.size, 0)
    md = ImageDraw.Draw(mask)
    x = cx - total // 2
    for c, w in zip(texto, larg):
        if c != " ":
            md.text((x - fonte.getbbox(c)[0], y), c, font=fonte, fill=255)
        x += w + espaco
    borda = mask.filter(ImageFilter.MaxFilter(contorno))
    canvas.paste(TINTA, (0, 4), borda.filter(ImageFilter.GaussianBlur(3)))
    canvas.paste(TINTA, (0, 0), borda)
    canvas.paste(degrade(mask, paradas), (0, 0), mask)


def texto_centro(canvas, s, cx, y, tam, cor, fonte=SMALL, espaco=0):
    f = ImageFont.truetype(fonte, tam)
    d = ImageDraw.Draw(canvas)
    if espaco:
        larg = [d.textlength(c, font=f) for c in s]
        x = cx - (sum(larg) + espaco * (len(s) - 1)) / 2
        for c, w in zip(s, larg):
            d.text((x, y), c, font=f, fill=cor, stroke_width=2, stroke_fill=TINTA)
            x += w + espaco
    else:
        w = d.textlength(s, font=f)
        d.text((cx - w / 2, y), s, font=f, fill=cor, stroke_width=2, stroke_fill=TINTA)


def brilho(canvas, c, raio, cor):
    g = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    ImageDraw.Draw(g).ellipse((c[0] - raio, c[1] - raio, c[0] + raio, c[1] + raio), fill=cor)
    canvas.alpha_composite(g.filter(ImageFilter.GaussianBlur(raio * 0.35)))


def emblema(tam):
    return q("emblema_1024.png").resize((tam, tam), Image.LANCZOS)


def capa():
    img = q("fundo_capa.png").resize((630, 500), Image.NEAREST)
    img = sombra(img, 0.55, 0.95)
    brilho(img, (315, 128), 150, (255, 150, 80, 90))
    e = emblema(250)
    img.alpha_composite(e, (315 - 125, 6))
    titulo(img, "BATHROOM", 315, 232, 66, 4)
    titulo(img, "MAYHEM", 315, 304, 66, 6)
    texto_centro(img, "FULL PRESSURE", 315, 392, 22, AQUA, FONT, 7)
    ImageDraw.Draw(img).line([(150, 430), (480, 430)], fill=(176, 112, 60), width=2)
    texto_centro(img, "Areia · Gaivotas · Café · Banheiro", 315, 442, 17, CREME)
    img.convert("RGB").save(os.path.join(OUT, "capa_630x500.png"))


def banner():
    img = sombra(q("fundo_banner.png").resize((960, 300), Image.NEAREST), 0.35, 0.6)
    faixa = Image.new("RGBA", (960, 300), (0, 0, 0, 0))
    fd = ImageDraw.Draw(faixa)
    for x in range(960):
        a = int(165 * max(0.0, 1 - abs(x - 540) / 560))
        fd.line([(x, 0), (x, 300)], fill=(10, 4, 16, a))
    img.alpha_composite(faixa)
    brilho(img, (170, 150), 120, (255, 150, 80, 80))
    img.alpha_composite(emblema(210), (65, 45))
    titulo(img, "BATHROOM MAYHEM", 600, 84, 62, 3, largura=600)
    texto_centro(img, "FULL PRESSURE", 600, 180, 24, AQUA, FONT, 8)
    img.convert("RGB").save(os.path.join(OUT, "banner_960x300.png"))


def fundo():
    """Ladrilho 512 que repete: céu noturno com estrelas e faixas de nuvem."""
    S = 512
    img = Image.new("RGB", (S, S), (20, 12, 30))
    d = ImageDraw.Draw(img)
    for y in range(S):
        k = 0.5 - 0.5 * __import__("math").cos(y / S * 6.2832)
        d.line([(0, y), (S, y)], fill=(int(20 + 10 * k), int(12 + 4 * k), int(30 + 14 * k)))
    import random
    r = random.Random(7)
    for _ in range(70):
        x, y = r.randrange(S), r.randrange(S)
        v = r.randint(80, 200)
        d.rectangle((x, y, x + (1 if v < 160 else 2) - 1, y + (1 if v < 160 else 2) - 1), fill=(v, int(v * 0.9), int(v * 0.8)))
    for _ in range(9):
        x, y, w = r.randrange(S), r.randrange(S), r.randint(60, 170)
        for dx in (-S, 0, S):
            d.rectangle((x + dx, y, x + dx + w, y + 3), fill=(46, 24, 52))
            d.rectangle((x + dx + w // 5, y - 4, x + dx + w * 3 // 4, y), fill=(40, 21, 47))
    img.save(os.path.join(OUT, "fundo_512.png"))


def logo():
    img = Image.new("RGBA", (900, 300), (0, 0, 0, 0))
    titulo(img, "BATHROOM", 450, 10, 96, 6)
    titulo(img, "MAYHEM", 450, 112, 96, 8)
    texto_centro(img, "FULL PRESSURE", 450, 236, 32, AQUA, FONT, 10)
    img = img.crop(img.getbbox())
    img.save(os.path.join(OUT, "logo.png"))


def icones():
    e = q("emblema_1024.png")
    caixa = e.getbbox()
    e = e.crop(caixa).resize((1024, 1024), Image.LANCZOS)
    fundo = Image.new("RGBA", (1024, 1024), (20, 12, 30, 255))
    fundo.alpha_composite(e)
    fundo.convert("RGB").save(os.path.join(OUT, "icone_1024.png"))
    emblema(512).save(os.path.join(OUT, "emblema_512.png"))
    os.makedirs(os.path.join(ROOT, "icones"), exist_ok=True)
    for t in (1024, 256, 192, 64):
        fundo.resize((t, t), Image.LANCZOS).convert("RGB").save(os.path.join(ROOT, "icones", f"icone_{t}.png"))


def telas():
    for f in sorted(glob.glob(os.path.join(Q, "tela_*.png"))):
        img = Image.open(f).convert("RGB")
        img.resize((img.width * 2, img.height * 2), Image.NEAREST).save(os.path.join(OUT, os.path.basename(f)))


def gifs():
    # O desastre para antes do cartão de fim (que aparece 1,6 s depois da queda).
    for nome, limite in (("gif_corrida", 50), ("gif_desastre", 31)):
        quadros = sorted(glob.glob(os.path.join(Q, nome + "_*.png")))[:limite]
        if not quadros:
            continue
        imgs = [Image.open(f).convert("RGB").quantize(colors=64, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE) for f in quadros]
        imgs[0].save(os.path.join(OUT, nome + ".gif"), save_all=True, append_images=imgs[1:], duration=50, loop=0, optimize=True)


def paisagens():
    """Telas largas para o README, na escala do jogo (2x, pixel visível)."""
    for nome, saida in (("fundo_paisagem_1", "paisagem_corrida"), ("fundo_paisagem_wc", "paisagem_banheiro")):
        img = Image.open(os.path.join(Q, nome + ".png")).convert("RGB")
        img.resize((img.width * 2, img.height * 2), Image.NEAREST).save(os.path.join(OUT, saida + ".png"))


os.makedirs(OUT, exist_ok=True)
paisagens()
capa()
banner()
fundo()
logo()
icones()
telas()
gifs()
print("ok")
