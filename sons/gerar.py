"""Gera os efeitos sonoros do jogo: py -3 -I sons/gerar.py"""
import math, os, random, struct, sys, wave

TAXA = 32000
AQUI = os.path.dirname(os.path.abspath(__file__))
sorte = random.Random(420)


def vazio(dur):
    return [0.0] * int(dur * TAXA)


def tom(dur, freq, forma="seno", vol=1.0, ataque=0.003, queda=6.0):
    """freq é um número ou uma função da parte já tocada (0 a 1)."""
    n = int(dur * TAXA)
    fase, saida = 0.0, []
    for i in range(n):
        p = i / n
        fase += (freq(p) if callable(freq) else freq) / TAXA
        c = fase % 1.0
        if forma == "seno":
            v = math.sin(math.tau * c)
        elif forma == "tri":
            v = 4 * abs(c - 0.5) - 1
        elif forma == "quadrada":
            v = math.tanh(4 * math.sin(math.tau * c))
        else:
            v = sum(math.sin(math.tau * c * h) / h for h in range(1, 7)) * 0.6
        saida.append(v * vol * _envelope(i, n, ataque, queda))
    return saida


def ruido(dur, corte, vol=1.0, ataque=0.003, queda=6.0, tipo="faixa", foco=0.7):
    n = int(dur * TAXA)
    baixo = banda = 0.0
    saida = []
    for i in range(n):
        f = 2 * math.sin(math.pi * min(corte(i / n) if callable(corte) else corte, 5200) / TAXA)
        baixo += f * banda
        alto = sorte.uniform(-1, 1) - baixo - foco * banda
        banda += f * alto
        saida.append((banda if tipo == "faixa" else baixo) * vol * _envelope(i, n, ataque, queda))
    return saida


def _envelope(i, n, ataque, queda):
    p = i / n
    return min(1.0, i / max(1, ataque * TAXA)) * math.exp(-queda * p) * min(1.0, (n - i) / (0.008 * TAXA))


def juntar(*partes):
    """Cada parte é (quando começa, amostras)."""
    fim = max(int(t * TAXA) + len(s) for t, s in partes)
    saida = [0.0] * fim
    for t, s in partes:
        k = int(t * TAXA)
        for i, v in enumerate(s):
            saida[k + i] += v
    return saida


def notas(lista, passo, dur, forma="tri", queda=5.0):
    return juntar(*[(i * passo, tom(dur, f, forma, 0.8, queda=queda)) for i, f in enumerate(lista)])


def desce(de, ate, curva=1.0):
    return lambda p: de * (ate / de) ** (p ** curva)


def emendar(s, cruza):
    """O fim se funde com o começo: dá para repetir sem ouvir a emenda."""
    k = int(cruza * TAXA)
    s = s[int(0.01 * TAXA):-int(0.01 * TAXA)]
    n = len(s) - k
    return [s[i] * math.sin(math.pi / 2 * i / k) + s[n + i] * math.cos(math.pi / 2 * i / k) if i < k else s[i] for i in range(n)]


def torcida(dur):
    """Meia dúzia de vozes longe, num "eeeh" que sobe e cai."""
    vozes = []
    for _ in range(9):
        f = sorte.uniform(150, 330)
        treme = sorte.uniform(20, 36)
        voz = tom(dur - 0.3, lambda p, f=f, t=treme: f * (1 + 0.16 * math.sin(math.pi * min(1, p * 1.4)) + 0.012 * math.sin(p * t)), "serra", 0.13, 0.12, 2.2)
        vozes.append((sorte.uniform(0, 0.2), voz))
    return juntar((0, ruido(dur, lambda p: 900 + 500 * math.sin(math.pi * p), 0.5, 0.15, 2.4, foco=0.6)), *vozes)


def rolar(corpo, juntas=0, junta=None, dur=2.4):
    """Som de roda que se repete sem emenda; as juntas do piso caem sempre no compasso."""
    s = emendar(corpo(dur + 0.42), 0.4)
    n = len(s)
    pico = max(abs(v) for v in s)
    s = [v / pico for v in s]
    for k in range(juntas):
        for atraso, forca in ((0.0, 1.0), (0.075, 0.7)):
            for i, v in enumerate(junta()):
                s[(int((k + 0.1) * n / juntas) + int(atraso * TAXA) + i) % n] += v * forca * sorte.uniform(0.8, 1.0)
    return s


def pedrinhas(dur, quantas, corte, forca):
    """Grãos soltos estalando debaixo da roda."""
    return juntar((0, vazio(dur)), *[(sorte.uniform(0, dur - 0.05), ruido(sorte.uniform(0.006, 0.02), corte * sorte.uniform(0.6, 1.5), forca * sorte.uniform(0.3, 1.0), 0.0005, 4)) for _ in range(quantas)])


def firme(dur, corte, vol=1.0, foco=0.7, tipo="faixa"):
    return ruido(dur, corte, vol, 0.0, 0.0, tipo, foco)


def corda(freq, dur, vol=1.0):
    """Corda dedilhada: um chiado curto que dá voltas e vai perdendo o brilho."""
    n = max(2, int(TAXA / freq - 0.5))
    volta = [sorte.uniform(-1, 1) for _ in range(n)]
    volta = [(volta[i] + volta[i - 1] + volta[i - 2]) / 3 for i in range(n)]
    saida = []
    total = int(dur * TAXA)
    for i in range(total):
        k = i % n
        v = volta[k]
        volta[k] = (v + volta[(k + 1) % n]) * 0.4985
        saida.append(v * vol * min(1.0, (total - i) / (0.05 * TAXA)))
    return saida


def violao():
    """Quatro acordes de roda, baixo e batida, que emendam no começo."""
    acordes = [(98.0, 196.0, 246.9, 293.7, 392.0), (82.4, 164.8, 196.0, 246.9, 329.6), (130.8, 196.0, 261.6, 329.6, 392.0), (146.8, 220.0, 293.7, 370.0, 440.0)]
    tempo = 0.3
    dura = len(acordes) * 8 * tempo
    s = vazio(dura)
    def por(t, c):
        k = int(t * TAXA)
        for i, v in enumerate(c):
            s[(k + i) % len(s)] += v
    for a, notas_ in enumerate(acordes):
        for b in range(8):
            t = (a * 8 + b) * tempo
            if b in (0, 4):
                por(t, corda(notas_[0], 1.4, 1.0))
            if b in (0, 2, 3, 5, 6, 7):
                ordem = notas_[1:] if b % 2 == 0 else notas_[:0:-1]
                for i, f in enumerate(ordem):
                    por(t + i * 0.013, corda(f, 1.1, 0.5 if b in (0, 3, 6) else 0.32))
    return s


def croc(graos, dur, corte):
    partes = [(0, ruido(dur, corte * 0.5, 0.6, queda=9))]
    for _ in range(graos):
        partes.append((sorte.uniform(0, dur * 0.7), ruido(sorte.uniform(0.012, 0.03), corte * sorte.uniform(0.7, 1.6), sorte.uniform(0.5, 1.0), 0.0005, 4, foco=0.4)))
    return juntar(*partes)


DO, RE, MI, FA, SOL, LA, SI = 523.25, 587.33, 659.25, 698.46, 783.99, 880.0, 987.77

def ressoa(s, freq, largura, ganho):
    """Uma ressonância do focinho; freq é função da parte tocada: a boca abre e fecha."""
    y1 = y2 = 0.0
    r = math.exp(-math.pi * largura / TAXA)
    saida = []
    for i, x in enumerate(s):
        y = (1 - r) * x * 2 + 2 * r * math.cos(math.tau * freq(i / len(s)) / TAXA) * y1 - r * r * y2
        y2, y1 = y1, y
        saida.append(y * ganho)
    return saida


def au(dur, base, forca, acaso):
    """Um latido: a garganta em pulsos roucos, passada por três ressonâncias."""
    n = int(dur * TAXA)
    fase = ar = 0.0
    garganta = []
    for i in range(n):
        p = i / n
        # A voz sobe num estalo e despenca, com a rouquidão tremendo o tom.
        fase += base * (0.72 + 0.62 * math.sin(math.pi * min(1, p * 1.25) ** 0.6)) * (1 + 0.035 * acaso.uniform(-1, 1)) / TAXA
        c = fase % 1.0
        pulso = (1 - c / 0.38) * math.sin(math.pi * c / 0.38) if c < 0.38 else -0.12
        ar = 0.55 * ar + 0.45 * acaso.uniform(-1, 1)
        forma = min(1, i / (0.007 * TAXA)) * (1 - p) ** 1.3 * min(1, (n - i) / (0.02 * TAXA))
        garganta.append((pulso * (0.8 + 0.2 * math.sin(math.pi * fase)) + ar * (0.55 * math.exp(-p * 9) + 0.16)) * forma)
    boca = lambda p: math.sin(math.pi * min(1, p * 1.15) ** 0.7)
    s = juntar((0, ressoa(garganta, lambda p: 480 + 520 * boca(p), 150, 1.0)), (0, ressoa(garganta, lambda p: 1150 + 550 * boca(p), 220, 0.75)),
        (0, ressoa(garganta, lambda p: 2700, 420, 0.35)), (0, [0.1 * v for v in garganta]))
    pico = max(map(abs, s))
    return [math.tanh(1.9 * v / pico) * forca for v in s]


def latido():
    """Au, au: com um eco curto da rua, para não soar colado no ouvido."""
    acaso = random.Random(7)
    dois = juntar((0, au(0.17, 300, 1.0, acaso)), (0.27, au(0.21, 265, 0.9, acaso)))
    return juntar((0, dois), (0.047, [0.13 * v for v in dois]))


SONS = {
    # Lâmina cortando o ar: um sopro agudo que sobe e um fio de metal no fim.
    "corte_1": lambda: juntar((0, ruido(0.11, lambda p: 1600 + 3400 * p, 1.0, 0.012, 4, foco=0.25)), (0.035, tom(0.16, 3150, "seno", 0.16, 0.001, 7)), (0.035, tom(0.12, 4730, "seno", 0.09, 0.001, 8))),
    "corte_2": lambda: juntar((0, ruido(0.1, lambda p: 4800 - 3000 * p, 1.0, 0.01, 4, foco=0.25)), (0.03, tom(0.15, 3530, "seno", 0.16, 0.001, 7)), (0.03, tom(0.11, 5020, "seno", 0.08, 0.001, 8))),
    "corte_forte": lambda: juntar((0, ruido(0.18, lambda p: 900 + 4100 * p, 1.0, 0.03, 4, foco=0.2)), (0.09, tom(0.09, desce(190, 70), "seno", 0.9, 0.001, 5)), (0.08, tom(0.34, 2350, "seno", 0.2, 0.001, 6)), (0.08, tom(0.3, 3710, "seno", 0.12, 0.001, 7))),
    "giro_de_lamina": lambda: juntar(*[(0.14 * i, ruido(0.16, lambda p: 1500 + 3300 * math.sin(math.pi * p), 1.0 - 0.15 * i, 0.04, 3, foco=0.2)) for i in range(3)] + [(0.1, tom(0.4, 3300, "seno", 0.12, 0.01, 5))]),
    # Partiu no meio: um estalo seco e o farelo.
    "fatiar": lambda: juntar((0, ruido(0.025, 5000, 1.0, 0.0005, 4, foco=0.3)), (0.012, tom(0.05, desce(900, 260), "tri", 0.5, 0.001, 6)), (0.02, ruido(0.08, lambda p: 2600 - 1800 * p, 0.6, 0.002, 6))),
    # O elástico estala e a madeira responde.
    "estilingue": lambda: juntar((0, tom(0.11, desce(640, 190, 0.6), "tri", 0.9, 0.001, 6)), (0, ruido(0.03, 3000, 0.7, 0.0005, 5)), (0.01, tom(0.07, 1250, "seno", 0.25, queda=9))),
    "acerto": lambda: juntar((0, tom(0.07, desce(300, 110), "seno", 1.0, 0.001, 5)), (0, ruido(0.05, 1500, 0.8, 0.0005, 6))),
    "croc_1": lambda: croc(7, 0.16, 2100),
    "croc_2": lambda: croc(5, 0.13, 2700),
    "croc_3": lambda: croc(9, 0.2, 1700),
    "fogo": lambda: juntar((0, ruido(0.03, 4200, 1.0, 0.0005, 5)), (0.05, ruido(0.6, lambda p: 500 + 1300 * math.sin(math.pi * min(1, p * 1.3)), 0.9, 0.06, 2.2)), (0.05, ruido(0.6, 180, 1.3, 0.05, 2.5, "baixo"))),
    "vento": lambda: juntar((0, ruido(0.55, lambda p: 350 + 1500 * math.sin(math.pi * p), 1.0, 0.09, 1.8, foco=0.45)), (0, tom(0.45, lambda p: 95 + 45 * math.sin(math.pi * p), "serra", 0.13, 0.08, 2))),
    "baforada": lambda: juntar((0, ruido(0.5, lambda p: 900 - 500 * p, 1.0, 0.05, 2.5, foco=0.9)), (0, ruido(0.45, 240, 1.2, 0.04, 3, "baixo"))),
    "poder": lambda: juntar((0, tom(0.5, lambda p: 260 * 2 ** (int(p * 7) / 3.5), "tri", 0.7, 0.005, 1.2)), (0.42, tom(0.5, DO * 2, "seno", 0.5, 0.005, 4)), (0.42, tom(0.5, SOL * 2, "seno", 0.35, 0.005, 4))),
    "raio": lambda: juntar((0, ruido(0.05, 5000, 1.0, 0.0005, 4)), (0.01, tom(0.24, lambda p: 1500 * (1 - 0.8 * p) * (1 + 0.5 * math.sin(p * 190)), "quadrada", 0.6, 0.001, 4)), (0.03, ruido(0.2, 3200, 0.7, 0.001, 5))),
    "tesoura": lambda: juntar(*[(t, juntar((0, ruido(0.05, 5000, 0.8, 0.001, 4, foco=0.3)), (0, tom(0.12, 2900 + 500 * k, "seno", 0.4, 0.001, 7)), (0, tom(0.1, 4300 + 300 * k, "seno", 0.25, 0.001, 8)))) for k, t in enumerate((0, 0.07))]),
    "vapor": lambda: ruido(0.26, lambda p: 4200 - 2200 * p, 1.0, 0.012, 3.5, foco=0.6),
    "brotar": lambda: juntar(*[(i * 0.05, croc(2, 0.06, 1100)) for i in range(5)], (0, tom(0.35, lambda p: 120 + 190 * p + 25 * math.sin(p * 50), "tri", 0.5, 0.02, 2))),
    "agua": lambda: ruido(0.7, lambda p: 1600 + 700 * math.sin(p * 31), 0.9, 0.06, 1.6, foco=0.9),
    # A chuva em camadas: o chiado fino, a pancada grossa e as gotas de perto,
    # que caem na poça, na folha e na lata.
    "chuva_chiado": lambda: emendar(juntar((0, firme(6.4, 4600, 0.75, 1.7)), (0, firme(6.4, 1900, 0.35, 1.7)), (0, pedrinhas(6.4, 700, 3600, 0.35))), 0.8),
    "chuva_pancada": lambda: emendar(juntar((0, firme(5.4, 900, 0.6, 1.5)), (0, firme(5.4, 260, 0.9, 1.3, "baixo")), (0, firme(5.4, 3200, 0.45, 1.6)), (0, pedrinhas(5.4, 1500, 1700, 0.7))), 0.8),
    "gota_poca": lambda: juntar((0, ruido(0.006, 3000, 0.4, 0.0004, 5)), (0.004, tom(0.09, lambda p: 720 + 900 * p ** 0.6, "seno", 0.9, 0.002, 6)), (0.05, tom(0.06, lambda p: 1250 + 700 * p, "seno", 0.3, 0.002, 6))),
    "gota_folha": lambda: juntar((0, ruido(0.02, 1500, 0.9, 0.0005, 6)), (0, tom(0.05, desce(420, 240), "seno", 0.8, 0.001, 6))),
    "gota_lata": lambda: juntar((0, ruido(0.008, 3800, 0.5, 0.0004, 5)), (0, tom(0.16, 1130, "seno", 0.6, 0.0005, 8)), (0, tom(0.1, 2710, "seno", 0.3, 0.0005, 9))),
    "trovao": lambda: juntar((0, ruido(0.12, 2600, 0.8, 0.001, 5)), (0.05, ruido(1.4, lambda p: 210 - 130 * p, 2.2, 0.02, 2.6, "baixo"))),
    "esquiva": lambda: ruido(0.22, lambda p: 700 + 2600 * p, 1.0, 0.02, 2.5, foco=0.4),
    "fritar": lambda: juntar((0, croc(12, 0.45, 2900)), (0, ruido(0.5, 3600, 0.35, 0.03, 2))),
    "explosao": lambda: juntar((0, tom(0.45, desce(150, 38, 0.5), "seno", 1.0, 0.002, 4)), (0, ruido(0.5, desce(2600, 220), 1.0, 0.001, 5))),
    "plantar": lambda: juntar((0, ruido(0.09, 700, 0.8, 0.002, 5)), (0.05, tom(0.2, lambda p: 280 + 420 * p + 60 * math.sin(p * 38), "tri", 0.8, 0.004, 4))),
    "cuspe": lambda: juntar((0, tom(0.07, desce(820, 330), "seno", 0.9, 0.001, 4)), (0, ruido(0.03, 1800, 0.5, 0.001, 5))),
    "bastao": lambda: ruido(0.24, lambda p: 380 + 1700 * math.sin(math.pi * p) ** 2, 1.0, 0.05, 1.5, foco=0.35),
    "pancada": lambda: juntar((0, tom(0.17, desce(410, 300), "tri", 0.8, 0.001, 8)), (0, tom(0.13, 905, "seno", 0.4, 0.001, 9)), (0, tom(0.14, desce(170, 65), "seno", 1.0, 0.001, 5)), (0, ruido(0.03, 2400, 0.9, 0.0005, 5))),
    "triturar": lambda: juntar(*[(i * 0.028, croc(2, 0.045, 2300)) for i in range(7)], (0, tom(0.22, lambda p: 92 + 18 * math.sin(p * 40), "serra", 0.35, 0.01, 2))),
    "gema": lambda: juntar((0, tom(0.12, LA * 1.5, "seno", 0.7, 0.002, 6)), (0, tom(0.09, LA * 3, "seno", 0.25, 0.002, 8))),
    "ouro": lambda: juntar((0, tom(0.09, SI, "quadrada", 0.4, 0.001, 4)), (0.06, tom(0.28, MI * 2, "quadrada", 0.4, 0.001, 6))),
    "nivel": lambda: juntar((0, notas([DO, MI, SOL, DO * 2], 0.075, 0.3)), (0.225, tom(0.45, MI * 2, "seno", 0.3, queda=5))),
    "escolher": lambda: notas([SOL, DO * 2], 0.05, 0.14, "tri", 5),
    "achou": lambda: notas([SOL, SI, RE * 2, SOL * 2], 0.06, 0.24),
    "conquista": lambda: juntar((0, notas([DO, DO, DO, SOL], 0.1, 0.22, "serra", 3)), (0.4, tom(0.7, DO * 2, "serra", 0.6, queda=3.5)), (0.4, tom(0.7, MI * 2, "tri", 0.5, queda=3.5)), (0.4, tom(0.7, SOL, "tri", 0.5, queda=3.5))),
    "comida": lambda: juntar(*[(i * 0.13, croc(3, 0.08, 1200)) for i in range(3)], (0.4, tom(0.22, desce(300, 520), "tri", 0.6, 0.01, 3))),
    "ima": lambda: tom(0.6, lambda p: 180 * 5 ** p * (1 + 0.07 * math.sin(p * 75)), "tri", 0.9, 0.02, 1.5),
    "mordida": lambda: juntar((0, tom(0.2, desce(330, 120, 0.7), "serra", 0.8, 0.002, 4)), (0, ruido(0.06, 900, 1.0, 0.001, 5))),
    # O trombone triste de desenho animado.
    "fim": lambda: juntar(*[(i * 0.34, tom(0.32 if i < 3 else 1.0, (lambda p, f=f, i=i: f * (1 + 0.018 * math.sin(p * (14 if i < 3 else 42))) * (1 - 0.05 * p)), "serra", 0.8, 0.03, 1.0 if i < 3 else 2.2)) for i, f in enumerate([293.7, 277.2, 261.6, 246.9])]),
    "cerco": lambda: juntar(*[(i * 0.3, tom(0.3, lambda p: 520 + 330 * math.sin(math.pi * p), "quadrada", 0.6, 0.02, 0.6)) for i in range(4)]),
    "chefe": lambda: juntar((0, tom(1.1, lambda p: 74 + 14 * math.sin(p * 9) + 5 * math.sin(p * 160), "serra", 1.0, 0.08, 1.8)), (0, ruido(1.0, lambda p: 260 + 260 * math.sin(math.pi * p), 1.0, 0.1, 1.8)), (0, tom(0.9, 147, "quadrada", 0.3, 0.05, 2))),
    "pedido": lambda: juntar(*[(t, tom(0.35, f, "seno", 0.6, 0.002, 5)) for t, f in ((0, MI * 2), (0, MI * 4.02), (0.16, DO * 2), (0.16, DO * 4.02))]),
    "entregue": lambda: juntar((0, ruido(0.04, 3200, 0.8, 0.0005, 5)), (0.06, tom(0.6, SOL * 3, "seno", 0.6, 0.001, 5)), (0.06, tom(0.5, SOL * 4.5, "seno", 0.35, 0.001, 6)), (0.06, tom(0.4, SOL * 8.1, "seno", 0.12, 0.001, 8)), (0.12, notas([DO * 2, MI * 2, SOL * 2], 0.07, 0.2, "tri"))),
    "desistiu": lambda: notas([MI * 0.5, DO * 0.5], 0.17, 0.26, "serra", 3),
    "cavar": lambda: juntar((0, ruido(0.13, lambda p: 1500 - 700 * p, 1.0, 0.01, 4)), (0.02, ruido(0.08, 420, 0.7, 0.004, 5))),
    "molinete": lambda: juntar((0, ruido(0.02, 3400, 0.8, 0.0005, 5)), (0, tom(0.03, 1250, "quadrada", 0.4, 0.0005, 6))),
    "fisgada": lambda: juntar((0, tom(0.16, lambda p: 260 + 620 * p, "seno", 1.0, 0.002, 3)), (0.03, ruido(0.25, 1500, 0.6, 0.01, 4))),
    "arrebentou": lambda: juntar((0, ruido(0.03, 3600, 1.0, 0.0005, 5)), (0.01, tom(0.3, desce(900, 160), "tri", 0.8, 0.001, 4))),
    # Couro: um estalo seco e um baque grave, e mais nada.
    "chute": lambda: juntar((0, ruido(0.018, 2100, 0.8, 0.0004, 5)), (0, tom(0.085, desce(210, 88, 0.6), "seno", 1.0, 0.001, 5)), (0, ruido(0.05, 480, 0.7, 0.001, 6, "baixo"))),
    "gol": lambda: juntar(*[(t, tom(d, lambda p: 2350 + 90 * math.sin(p * d * 170), "seno", 0.32, 0.01, 1.0)) for t, d in ((0.12, 0.14), (0.3, 0.42))], (0, ruido(0.25, 2600, 0.35, 0.01, 5)), (0.2, torcida(1.7))),
    "quique": lambda: juntar((0, tom(0.12, desce(180, 105), "seno", 1.0, 0.001, 5)), (0, tom(0.07, 640, "tri", 0.18, 0.0005, 7)), (0, ruido(0.012, 1500, 0.4, 0.0004, 5))),
    "aro": lambda: juntar(*[(0, tom(0.45, f, "seno", v, 0.0005, q)) for f, v, q in ((523, 0.6, 7), (1210, 0.45, 9), (2130, 0.25, 12))], (0, tom(0.08, 170, "seno", 0.7, 0.001, 6))),
    "cesta": lambda: juntar((0, ruido(0.28, lambda p: 3400 - 1900 * p, 1.0, 0.03, 2.5, foco=0.8)), (0.09, ruido(0.14, 2300, 0.6, 0.02, 4))),
    "pouso": lambda: juntar((0, ruido(0.03, 1500, 0.9, 0.0005, 5)), (0, tom(0.1, desce(150, 80), "seno", 0.9, 0.001, 5)), (0.035, ruido(0.03, 2100, 0.6, 0.0005, 6))),
    "ventania": lambda: emendar(juntar((0, ruido(7.0, 1500, 0.8, 0.0, 0.0, foco=1.3)), (0, ruido(7.0, 420, 1.4, 0.0, 0.0, foco=1.0))), 0.9),
    "pisada_areia": lambda: juntar((0, ruido(0.16, lambda p: 2300 - 900 * p, 0.8, 0.03, 3, foco=1.1)), (0, pedrinhas(0.16, 14, 3200, 0.5)), (0, ruido(0.1, 300, 0.7, 0.01, 4, "baixo"))),
    # O pé em cada piso. Tênis no asfalto: um tapa seco de borracha e mais nada.
    "pisada_asfalto": lambda: juntar((0, ruido(0.03, 1700, 1.0, 0.0008, 6)), (0, tom(0.05, desce(190, 95), "seno", 0.7, 0.001, 6)), (0.028, ruido(0.025, 2600, 0.3, 0.002, 6))),
    # Calçada: laje, um pouco mais oca e clara.
    "pisada_calcada": lambda: juntar((0, ruido(0.024, 2300, 0.9, 0.0006, 6)), (0, tom(0.06, desce(270, 170), "tri", 0.6, 0.001, 6)), (0.04, ruido(0.03, 1900, 0.35, 0.003, 5))),
    # Pedra e azulejo: estalo agudo com um restinho de eco.
    "pisada_pedra": lambda: juntar((0, ruido(0.012, 3600, 1.0, 0.0004, 5)), (0, tom(0.05, 620, "tri", 0.5, 0.0005, 7)), (0, tom(0.05, 210, "seno", 0.6, 0.001, 6)), (0.06, ruido(0.05, 2600, 0.12, 0.004, 4))),
    # Tábua: toc oco, com a madeira cantando embaixo.
    "pisada_madeira": lambda: juntar((0, ruido(0.012, 1300, 0.6, 0.0006, 5)), (0, tom(0.13, desce(165, 120, 0.5), "tri", 1.0, 0.001, 5)), (0, tom(0.09, 338, "seno", 0.45, 0.001, 6)), (0.05, tom(0.06, 470, "seno", 0.15, 0.002, 6))),
    # Grama: só folha amassando.
    "pisada_grama": lambda: juntar((0, ruido(0.13, lambda p: 3600 - 1500 * p, 0.7, 0.025, 3.5, foco=1.2)), (0.01, pedrinhas(0.1, 9, 2600, 0.35)), (0, ruido(0.08, 240, 0.8, 0.006, 5, "baixo"))),
    # Terra batida: baque fofo e uns grãos.
    "pisada_terra": lambda: juntar((0, ruido(0.07, 700, 0.9, 0.002, 5)), (0, tom(0.07, desce(150, 80), "seno", 0.8, 0.002, 5)), (0.02, pedrinhas(0.09, 7, 2300, 0.4))),
    # Quadra lisa: borracha macia, com um guincho bem curto.
    "pisada_quadra": lambda: juntar((0, ruido(0.03, 900, 0.9, 0.001, 6)), (0, tom(0.06, desce(160, 100), "seno", 0.8, 0.001, 5)), (0.015, tom(0.045, lambda p: 1500 + 500 * p, "tri", 0.1, 0.01, 4))),
    # Tapete: abafado.
    "pisada_tapete": lambda: juntar((0, ruido(0.1, 330, 1.0, 0.006, 5, "baixo")), (0, tom(0.08, desce(120, 70), "seno", 0.7, 0.004, 5))),
    # O skate em cada chão: asfalto áspero, calçada com juntas, pedra que bate,
    # tábua oca, mato abafado, areia que raspa, quadra lisa, rampa funda e cano.
    "rolar_asfalto": lambda: rolar(lambda d: juntar((0, firme(d, 520, 0.9)), (0, firme(d, 190, 1.0, 0.8)), (0, pedrinhas(d, 90, 1900, 0.7)))),
    "rolar_calcada": lambda: rolar(lambda d: juntar((0, firme(d, 380, 0.8)), (0, firme(d, 150, 0.9))), 4, lambda: juntar((0, ruido(0.02, 1500, 0.9, 0.0005, 5)), (0, tom(0.07, 150, "seno", 0.9, 0.001, 5)))),
    "rolar_pedra": lambda: rolar(lambda d: juntar((0, firme(d, 700, 0.35)), (0, firme(d, 170, 0.5))), 9, lambda: juntar((0, ruido(0.018, 2300, 1.0, 0.0005, 5)), (0, tom(0.05, 240, "tri", 0.8, 0.001, 6)))),
    "rolar_madeira": lambda: rolar(lambda d: juntar((0, firme(d, 230, 0.7, 0.35)), (0, firme(d, 120, 0.6))), 8, lambda: juntar((0, tom(0.09, sorte.uniform(175, 215), "tri", 1.2, 0.001, 5)), (0, tom(0.05, 470, "seno", 0.4, 0.001, 7)))),
    "rolar_grama": lambda: rolar(lambda d: juntar((0, firme(d, 1500, 0.25, 1.3)), (0, firme(d, 210, 1.2, 1.2, "baixo")), (0, pedrinhas(d, 40, 1100, 0.35)))),
    "rolar_areia": lambda: rolar(lambda d: juntar((0, firme(d, 2700, 0.8, 1.3)), (0, firme(d, 900, 0.4, 1.0)), (0, pedrinhas(d, 260, 3400, 0.8)))),
    "rolar_quadra": lambda: rolar(lambda d: juntar((0, firme(d, 260, 1.0, 0.5)), (0, firme(d, 1050, 0.12, 0.3)))),
    "rolar_rampa": lambda: rolar(lambda d: juntar((0, firme(d, 135, 1.2, 0.3)), (0, firme(d, 330, 0.6, 0.4))), 2, lambda: tom(0.14, 98, "seno", 0.9, 0.002, 5)),
    "rolar_metal": lambda: rolar(lambda d: juntar((0, firme(d, 2850, 0.7, 0.18)), (0, firme(d, 1720, 0.6, 0.12)), (0, firme(d, 4300, 0.35, 0.2)))),
    "violao": violao,
    "sirene": lambda: tom(1.5, lambda p: 620 + 300 * math.sin(math.pi * ((p * 2) % 1)), "tri", 0.8, 0.05, 1.2),
    "latido": latido,
    # Toques de mensagem do Highphone.
    "cel_brisa": lambda: juntar(*[(0.11 * i, juntar((0, tom(0.6, f, "seno", 0.8, 0.004, 5)), (0, tom(0.35, f * 2, "tri", 0.18, 0.002, 7)))) for i, f in enumerate([659.3, 784.0, 987.8, 1318.5])]),
    "cel_vibra": lambda: juntar(*[(t, juntar((0, tom(0.24, 96, "quadrada", 0.8, 0.012, 1.0)), (0, tom(0.24, 192, "serra", 0.25, 0.012, 1.0)))) for t in [0, 0.34]]),
    "cel_gotinha": lambda: juntar(*[(t, tom(0.13, lambda p, f=f: f * (1 + 0.9 * p), "seno", 0.9, 0.002, 5)) for t, f in [(0, 620), (0.15, 820), (0.3, 540)]]),
    "cel_reggae": lambda: juntar(*[(t, tom(0.12, f, "serra", 0.35, 0.003, 5)) for t in [0.2, 0.6, 1.0] for f in [440.0, 523.3, 659.3]], *[(t, tom(0.32, f, "seno", 1.0, 0.008, 3)) for t, f in [(0, 110), (0.4, 110), (0.6, 130.8), (0.8, 98)]]),
    "cel_flauta": lambda: juntar(*[(t, juntar((0, tom(d, lambda p, f=f: f * (1 + 0.008 * math.sin(math.tau * 5 * p)), "seno", 0.8, 0.05, 1.2)), (0, ruido(d, 1800, 0.06, 0.05, 1.5)))) for t, d, f in [(0, 0.35, 587.3), (0.32, 0.3, 698.5), (0.6, 0.8, 440.0)]]),
    "toque": lambda: tom(0.045, desce(900, 620), "tri", 0.8, 0.001, 4),
}


def gravar(nome, s):
    media = sum(s) / len(s)
    pico = max(abs(v - media) for v in s)
    dados = b"".join(struct.pack("<h", int((v - media) / pico * 0.89 * 32767)) for v in s)
    with wave.open(os.path.join(AQUI, nome + ".wav"), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(TAXA)
        w.writeframes(dados)
    forca = math.sqrt(sum((v / pico * 0.89) ** 2 for v in s) / len(s))
    print("%-11s %.2f s  %5.1f dB" % (nome, len(s) / TAXA, 20 * math.log10(forca)))


for nome, fazer in SONS.items():
    if len(sys.argv) < 2 or nome in sys.argv[1:]:
        gravar(nome, fazer())
