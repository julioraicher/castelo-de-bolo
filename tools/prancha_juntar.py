#!/usr/bin/env python3
"""Junta duas rodadas de uma prancha (q_N.png + legendas.txt) em antes/depois.
Uso: tools/prancha_juntar.py ANTES_DIR DEPOIS_DIR SAIDA.jpg "Título"
Cada efeito vira uma coluna com o ANTES em cima e o DEPOIS embaixo; 4 por bloco.
"""
import sys
from PIL import Image, ImageDraw, ImageFont

antes, depois, saida, titulo = sys.argv[1:5]
legendas = open(f"{depois}/legendas.txt", encoding="utf-8").read().splitlines()
W, H, COLS, TOPO, LEG = 320, 200, 4, 44, 26
fonte = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
try:
    f_tit, f_leg, f_tag = ImageFont.truetype(fonte, 24), ImageFont.truetype(fonte, 15), ImageFont.truetype(fonte, 13)
except OSError:
    f_tit = f_leg = f_tag = ImageFont.load_default()
blocos = (len(legendas) + COLS - 1) // COLS
bloco_h = LEG + 2 * H + 10
img = Image.new("RGB", (W * COLS, TOPO + blocos * bloco_h), (23, 20, 31))
d = ImageDraw.Draw(img)
d.text((14, 10), titulo, font=f_tit, fill=(242, 191, 77))


def quadro(pasta, i):
    q = Image.open(f"{pasta}/q_{i + 1}.png").convert("RGB")
    w, h = q.size
    alvo = W / H
    cw = min(w, int(h * alvo))
    ch = int(cw / alvo)
    x0, y0 = (w - cw) // 2, (h - ch) // 2
    return q.crop((x0, y0, x0 + cw, y0 + ch)).resize((W, H), Image.LANCZOS)


for i, leg in enumerate(legendas):
    x = (i % COLS) * W
    y = TOPO + (i // COLS) * bloco_h
    d.text((x + 8, y + 4), leg, font=f_leg, fill=(255, 255, 255))
    for k, (pasta, tag, cor) in enumerate(((antes, "ANTES", (200, 80, 80)), (depois, "DEPOIS", (80, 180, 110)))):
        yy = y + LEG + k * H
        img.paste(quadro(pasta, i), (x + 1, yy))
        d.rectangle((x + 1, yy, x + 62, yy + 18), fill=cor)
        d.text((x + 5, yy + 2), tag, font=f_tag, fill=(255, 255, 255))
img.save(saida, quality=85)
print(saida, img.size)
