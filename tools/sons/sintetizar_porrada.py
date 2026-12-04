#!/usr/bin/env python3
"""Sons do pacote "Ritmo e porrada no ouvido" (2026-12-04) sintetizados com numpy,
sem fonte externa (domínio público):
- estalo_1..4: o "crack" do golpe forte (transiente de banda larga + ressonância
  curta de madeira/osso + cauda de ar).
- arqueiro_super, construtor_super, kitsune_luz_super, kitsune_sombria_super,
  samurai_super: abertura do R dos 5 personagens que ainda usavam um som repetido.
Saída: assets/audio/biblioteca/sintese/*.wav; aplicar com tools/sons/trocar_som.sh.
Uso: python3 tools/sons/sintetizar_porrada.py"""
import os, wave
import numpy as np

SR = 44100
OUT = os.path.join(os.path.dirname(__file__), "..", "..", "assets", "audio", "biblioteca", "sintese")
os.makedirs(OUT, exist_ok=True)


def salvar(nome, x):
    x = x / (np.max(np.abs(x)) + 1e-9) * 0.9
    with wave.open(os.path.join(OUT, nome + ".wav"), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes((x * 32767).astype(np.int16).tobytes())


def t_(dur):
    return np.arange(int(dur * SR)) / SR


def passa_baixa(x, fc):
    a = 1 - np.exp(-2 * np.pi * fc / SR)
    y = np.empty_like(x); acc = 0.0
    for i in range(len(x)):
        acc += a * (x[i] - acc); y[i] = acc
    return y


def passa_alta(x, fc):
    return x - passa_baixa(x, fc)


def ressoa(f, dur, tau, fase=0.0):
    t = t_(dur)
    return np.sin(2 * np.pi * f * t + fase) * np.exp(-t / tau)


def pad(x, n):
    return np.pad(x, (0, max(0, n - len(x))))


def mix(*xs):
    n = max(len(x) for x in xs)
    return sum(pad(x, n) for x in xs)


def atrasa(x, seg):
    return np.concatenate([np.zeros(int(seg * SR)), x])


def estalo(seed):
    r = np.random.default_rng(seed)
    dur = 0.22
    t = t_(dur)
    clique = passa_alta(r.standard_normal(len(t)), 2500) * np.exp(-t / 0.004)
    f0 = r.uniform(900, 1400)
    corpo = sum(ressoa(f0 * k, dur, 0.018 / k, r.uniform(0, 6)) * g for k, g in ((1, 1.0), (2.3, 0.6), (3.9, 0.35)))
    ar = passa_baixa(r.standard_normal(len(t)), 3000) * np.exp(-t / 0.05) * 0.25
    return clique * 1.4 + corpo * 0.8 + ar


def varredura(f0, f1, dur, forma=np.sin):
    t = t_(dur)
    f = f0 + (f1 - f0) * (t / dur)
    return forma(2 * np.pi * np.cumsum(f) / SR)


def sino(f0, dur, parciais=((1, 1, 1.2), (2.76, 0.5, 0.6), (5.4, 0.25, 0.3), (8.9, 0.12, 0.15))):
    return sum(ressoa(f0 * k, dur, tau, 0) * g for k, g, tau in parciais)


def arqueiro_super():
    # Ninja de Shuriken: redemoinho de lâminas subindo + tinido final.
    r = np.random.default_rng(41)
    dur = 1.1
    t = t_(dur)
    vento = passa_alta(r.standard_normal(len(t)), 600) * (t / dur) ** 1.5
    giro = (0.5 + 0.5 * np.sin(2 * np.pi * (6 + 18 * t / dur) * t)) * vento
    tinido = atrasa(mix(sino(3100, 0.7) * 0.6, sino(4650, 0.6) * 0.4), 0.85)
    return mix(giro * 0.8, tinido)


def construtor_super():
    # Construtor: três marteladas na bigorna acelerando + "pronto" grave.
    r = np.random.default_rng(42)
    out = []
    for i, ini in enumerate((0.0, 0.26, 0.44)):
        bate = sino(620 + 40 * i, 0.5, ((1, 1, 0.25), (2.41, 0.6, 0.12), (3.86, 0.4, 0.08), (5.2, 0.2, 0.05)))
        clique = passa_alta(r.standard_normal(int(0.02 * SR)), 2000) * np.exp(-t_(0.02) / 0.003)
        out.append(atrasa(mix(bate, clique * 0.8), ini))
    t = t_(0.7)
    grave = (np.sin(2 * np.pi * 70 * t) + 0.5 * np.sin(2 * np.pi * 140 * t)) * np.exp(-t / 0.25) * np.minimum(1, t / 0.01)
    out.append(atrasa(grave, 0.6))
    return mix(*out)


def kitsune_luz_super():
    # Kitsune da Luz: acorde de sinos subindo (serena) + brilho de guizos.
    r = np.random.default_rng(43)
    notas = (523.25, 659.25, 783.99, 1046.5)
    partes = [atrasa(sino(f, 1.3) * 0.5, 0.09 * i) for i, f in enumerate(notas)]
    t = t_(1.3)
    brilho = np.zeros(len(t))
    for _ in range(60):
        k = int(r.uniform(0.1, 1.1) * SR)
        f = r.uniform(4000, 7000)
        g = ressoa(f, 0.08, 0.02) * r.uniform(0.1, 0.3)
        brilho[k:k + len(g)] += g[:len(brilho) - k]
    return mix(*partes, brilho)


def kitsune_sombria_super():
    # Kitsune Sombria: sopro ao contrário que cresce, rosnado grave e estalos de chama.
    r = np.random.default_rng(44)
    dur = 1.2
    t = t_(dur)
    sopro = passa_baixa(r.standard_normal(len(t)), 1200) * (t / dur) ** 2
    rosnado = np.sin(2 * np.pi * (55 + 6 * np.sin(2 * np.pi * 9 * t)) * t) * np.minimum(1, t / 0.4) * np.exp(-(t - dur) ** 2 / 0.2)
    rosnado *= 1 + 0.5 * np.sign(np.sin(2 * np.pi * 27 * t))
    chama = np.zeros(len(t))
    for _ in range(25):
        k = int(r.uniform(0.5, 1.15) * SR)
        e = estalo(int(r.integers(1000))) * r.uniform(0.15, 0.35)
        chama[k:k + len(e)] += e[:len(chama) - k]
    return mix(sopro * 0.7, rosnado * 0.6, chama)


def samurai_super():
    # Samurai: katana saindo da bainha (raspão metálico subindo) + taiko grave.
    r = np.random.default_rng(45)
    dur = 0.55
    t = t_(dur)
    raspa = passa_alta(r.standard_normal(len(t)), 2500) * (t / dur) * np.exp(-((t - 0.45) / 0.2) ** 2)
    canto = atrasa(mix(sino(2350, 0.9) * 0.5, sino(3520, 0.7) * 0.3), 0.45)
    tt = t_(0.8)
    taiko = np.sin(2 * np.pi * (95 - 40 * tt) * tt) * np.exp(-tt / 0.18) * np.minimum(1, tt / 0.004)
    pele = passa_baixa(r.standard_normal(len(tt)), 900) * np.exp(-tt / 0.03) * 0.5
    return mix(raspa * 0.7, canto, atrasa(mix(taiko, pele), 0.5))


if __name__ == "__main__":
    for i in range(4):
        salvar("estalo_%d" % (i + 1), estalo(100 + i))
    salvar("arqueiro_super", arqueiro_super())
    salvar("construtor_super", construtor_super())
    salvar("kitsune_luz_super", kitsune_luz_super())
    salvar("kitsune_sombria_super", kitsune_sombria_super())
    salvar("samurai_super", samurai_super())
    print("ok:", OUT)
