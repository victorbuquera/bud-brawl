"""Gera a música do jogo, em duas faixas que tocam juntas: py -3 -I sons/musica.py
Com "gangorra" no fim, gera só as quatro faixas do minijogo da gangorra."""
import math, os, random, struct, sys, wave

TAXA = 22050
BPM = 80
AQUI = os.path.dirname(os.path.abspath(__file__))
BATIDA = 60 / BPM
COMPASSOS = 8
TOTAL = int(COMPASSOS * 4 * BATIDA * TAXA)
SUINGUE = 0.6
sorte = random.Random(420)


def nota(n):
    return 440 * 2 ** ((n - 69) / 12)


def por(faixa, quando, amostras, vol=1.0):
    """O que passa do fim volta no começo, para o laço não ter emenda."""
    k = int(quando * TAXA)
    for i, v in enumerate(amostras):
        faixa[(k + i) % TOTAL] += v * vol


def som(dur, onda, ataque, queda, corte=None):
    n = int(dur * TAXA)
    saida, baixo = [], 0.0
    for i in range(n):
        t = i / TAXA
        v = onda(t) * min(1, t / ataque) * math.exp(-queda * t) * min(1, (n - i) / (0.01 * TAXA))
        if corte:
            baixo += (1 - math.exp(-math.tau * corte / TAXA)) * (v - baixo)
            v = baixo
        saida.append(v)
    return saida


def serra(f, t):
    c = f * t % 1.0
    return 2 * c - 1


def orgao(f):
    return lambda t: math.sin(math.tau * f * t) + 0.5 * math.sin(math.tau * 2 * f * t) + 0.25 * math.sin(math.tau * 3 * f * t)


def chiado(dur, queda, alto):
    n, antes, saida = int(dur * TAXA), 0.0, []
    for i in range(n):
        r = sorte.uniform(-1, 1)
        saida.append((r - antes if alto else (r + antes) * 0.5) * math.exp(-queda * i / TAXA))
        antes = r
    return saida


def bumbo():
    return som(0.32, lambda t: math.sin(math.tau * (46 * t + 5.5 * (1 - math.exp(-28 * t)))), 0.002, 9)


ACORDES = [(57, 60, 64, 67), (57, 60, 64, 67), (62, 65, 69, 72), (62, 65, 69, 72), (65, 69, 72, 76), (55, 59, 62, 65), (57, 60, 64, 67), (52, 56, 59, 62)]
RAIZES = [33, 33, 38, 38, 41, 43, 33, 40]
# Em tempos do compasso: quando, quanto dura, quantos semitons acima da raiz.
BAIXOS = [[(0, 0.9, 0), (1.5, 0.4, 0), (2, 0.8, 7), (3, 0.4, 10), (3.5, 0.4, 7)], [(0.5, 0.4, 0), (1, 0.8, 0), (2, 0.4, 12), (2.5, 0.4, 7), (3, 0.9, 0)]]
MELODIA = [(16, 1.4, 76), (17.5, 0.5, 74), (18, 1.6, 72), (20.5, 0.5, 71), (21, 0.9, 72), (22, 1.7, 74), (24.5, 0.5, 72), (25, 0.5, 69), (25.5, 2.0, 67), (28.5, 0.5, 68), (29, 0.5, 71), (29.5, 1.8, 76)]


def suingado(tempo):
    inteiro = math.floor(tempo)
    return (inteiro + (SUINGUE if tempo - inteiro == 0.5 else tempo - inteiro)) * BATIDA


def calma():
    f = [0.0] * TOTAL
    caixa = som(0.09, lambda t: math.sin(math.tau * 1700 * t) + math.sin(math.tau * 820 * t), 0.001, 45)
    prato, aberto = chiado(0.05, 70, True), chiado(0.2, 16, True)
    for c in range(COMPASSOS):
        base = c * 4
        for tempo in (1, 3):
            # O contratempo do reggae: guitarra seca nos tempos fracos.
            for n in ACORDES[c]:
                fr = nota(n)
                por(f, suingado(base + tempo), som(0.17, lambda t: serra(fr, t) + serra(fr * 1.004, t), 0.003, 14, 1500), 0.16)
        for tempo in (0.5, 1.5, 2.5, 3.5):
            for n in ACORDES[c][:3]:
                por(f, suingado(base + tempo), som(0.16, orgao(nota(n)), 0.01, 8, 1100), 0.06)
        por(f, suingado(base + 2), bumbo(), 0.95)
        por(f, suingado(base + 2), caixa, 0.22)
        for k in range(8):
            por(f, suingado(base + k / 2), aberto if k == 7 else prato, 0.05 if k % 2 else 0.08)
        for quando, dura, sobe in BAIXOS[c % 2]:
            fr = nota(RAIZES[c] + sobe)
            por(f, suingado(base + quando), som(dura * BATIDA, lambda t: math.sin(math.tau * fr * t) + 0.35 * math.sin(math.tau * 2 * fr * t) + 0.12 * math.sin(math.tau * 3 * fr * t), 0.008, 1.6, 700), 0.62)
    for quando, dura, n in MELODIA:
        fr = nota(n)
        s = som(dura * BATIDA, lambda t: math.tanh(1.6 * math.sin(math.tau * fr * t + 0.12 * math.sin(math.tau * 5.2 * t) * min(1, t * 3))), 0.03, 1.0, 1800)
        for eco in range(3):
            por(f, suingado(quando) + eco * BATIDA * 0.75, s, 0.13 * 0.42 ** eco)
    for _ in range(260):
        por(f, sorte.uniform(0, TOTAL / TAXA), chiado(0.002, 900, True), sorte.uniform(0.02, 0.07))
    return f


def tensa():
    f = [0.0] * TOTAL
    prato = chiado(0.04, 90, True)
    caixa = [a + b for a, b in zip(chiado(0.16, 20, False), som(0.16, lambda t: math.sin(math.tau * 190 * t), 0.001, 22))]
    for c in range(COMPASSOS):
        for t in range(4):
            por(f, (c * 4 + t) * BATIDA, bumbo(), 0.8)
            if t % 2:
                por(f, (c * 4 + t) * BATIDA, caixa, 0.5)
            for k in range(4):
                fr = nota(RAIZES[c] + 12)
                por(f, (c * 4 + t + k / 4) * BATIDA, prato, 0.12 if k % 2 else 0.07)
                por(f, (c * 4 + t + k / 4) * BATIDA, som(0.12, lambda x: serra(fr, x), 0.003, 14, 600), 0.4)
        if c % 4 == 3:
            por(f, (c * 4 + 2) * BATIDA, som(2 * BATIDA, lambda t: math.sin(math.tau * (520 * t + 18 * math.sin(math.tau * 2.6 * t))), 0.05, 0.8), 0.12)
    return f


def gravar(nome, f, pico=None):
    if not pico:
        f = [math.tanh(v * 0.8) for v in f]
        pico = max(map(abs, f))
    with wave.open(os.path.join(AQUI, nome + ".wav"), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(TAXA)
        w.writeframes(b"".join(struct.pack("<h", int(v / pico * 0.89 * 32767)) for v in f))
    print("%s %.1f s, %.1f dB" % (nome, len(f) / TAXA, 20 * math.log10(math.sqrt(sum((v / pico * 0.89) ** 2 for v in f) / len(f)))))


def gangorra():
    """O mesmo reggae a 90 batidas por minuto: 4 de contagem, 12 compassos e o acorde final."""
    global BATIDA, TOTAL
    BATIDA = 60 / 90
    TOTAL = int(58 * BATIDA * TAXA)
    acordes = ACORDES + [ACORDES[4], ACORDES[5], ACORDES[0], ACORDES[0]]
    raizes = RAIZES + [41, 43, 33, 33]
    base, guitarra, teclas, melodia = ([0.0] * TOTAL for _ in range(4))
    estalo = som(0.09, lambda t: math.sin(math.tau * 1700 * t) + math.sin(math.tau * 820 * t), 0.001, 45)
    prato, aberto = chiado(0.05, 70, True), chiado(0.2, 16, True)

    def baixo(tempo, dura, n):
        fr = nota(n)
        por(base, suingado(tempo), som(dura * BATIDA, lambda t: math.sin(math.tau * fr * t) + 0.35 * math.sin(math.tau * 2 * fr * t) + 0.12 * math.sin(math.tau * 3 * fr * t), 0.008, 1.6, 700), 0.62)

    def acorde(tempo, c, dura=0.17, queda=14):
        for n in acordes[c]:
            fr = nota(n)
            por(guitarra, suingado(tempo), som(dura, lambda t: serra(fr, t) + serra(fr * 1.004, t), 0.003, queda, 1500), 0.32)

    for k in range(4):
        por(base, k * BATIDA, estalo, 0.4)
    for c in range(12):
        comeco = 4 + c * 4
        for tempo in (1, 3):
            acorde(comeco + tempo, c)
        for tempo in (0.5, 1.5, 2.5, 3.5):
            for n in acordes[c][:3]:
                por(teclas, suingado(comeco + tempo), som(0.16, orgao(nota(n)), 0.01, 8, 1100), 0.24)
        # Um bumbo em cada vez que a gangorra bate no chão.
        for tempo in (0, 2):
            por(base, suingado(comeco + tempo), bumbo(), 0.95)
        por(base, suingado(comeco + 2), estalo, 0.22)
        for k in range(8):
            por(base, suingado(comeco + k / 2), aberto if k == 7 else prato, 0.05 if k % 2 else 0.08)
        for quando, dura, sobe in BAIXOS[c % 2]:
            baixo(comeco + quando, dura, raizes[c] + sobe)
    por(base, 52 * BATIDA, bumbo(), 0.95)
    baixo(52, 3, 33)
    acorde(52, 0, 1.6, 2)
    # A melodia do jogo nos oito primeiros compassos; nos quatro últimos, a segunda metade dela.
    for quando, dura, n in MELODIA + [(q + 16, d, n) for q, d, n in MELODIA if q < 28] + [(44, 0.5, 72), (44.5, 0.5, 74), (45, 2.5, 76)]:
        if quando >= 48:
            continue
        fr = nota(n)
        s = som(dura * BATIDA, lambda t: math.tanh(1.6 * math.sin(math.tau * fr * t + 0.12 * math.sin(math.tau * 5.2 * t) * min(1, t * 3))), 0.03, 1.0, 1800)
        for eco in range(3):
            por(melodia, suingado(4 + quando) + eco * BATIDA * 0.75, s, 0.34 * 0.42 ** eco)
    return { "base": base, "guitarra": guitarra, "orgao": teclas, "melodia": melodia }


if "gangorra" in sys.argv:
    faixas = gangorra()
    # Um volume só para as quatro, medido com todas juntas.
    pico = max(abs(sum(v)) for v in zip(*faixas.values()))
    for nome, f in faixas.items():
        gravar("gangorra_" + nome, f, pico)
else:
    gravar("musica_calma", calma())
    gravar("musica_tensa", tensa())
