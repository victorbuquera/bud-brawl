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


def croc(graos, dur, corte):
    partes = [(0, ruido(dur, corte * 0.5, 0.6, queda=9))]
    for _ in range(graos):
        partes.append((sorte.uniform(0, dur * 0.7), ruido(sorte.uniform(0.012, 0.03), corte * sorte.uniform(0.7, 1.6), sorte.uniform(0.5, 1.0), 0.0005, 4, foco=0.4)))
    return juntar(*partes)


DO, RE, MI, FA, SOL, LA, SI = 523.25, 587.33, 659.25, 698.46, 783.99, 880.0, 987.77

SONS = {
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
    "chuva": lambda: [v * min(1.0, 3 * (1 - i / 51200)) for i, v in enumerate(ruido(1.6, 3000, 0.8, 0.4, 0.2, foco=1.2))],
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
