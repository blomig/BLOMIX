#!/usr/bin/env python3
"""Esquisses Néon : flipper doux + électricité. Hors du jeu, rien n'est branché.

Sortie : WAV mono 44,1 kHz, 16 bits, à côté de ce script.
Relancer : python3 generer.py
"""

from __future__ import annotations

import math
import random
import struct
import wave
from pathlib import Path

SR = 44100
OUT = Path(__file__).resolve().parent
rng = random.Random(9)


def n_of(seconds: float) -> int:
    return max(1, int(seconds * SR))


def silence(seconds: float) -> list[float]:
    return [0.0] * n_of(seconds)


def add(dst: list[float], src: list[float], at: float = 0.0, gain: float = 1.0) -> None:
    start = n_of(at) if at else 0
    end = start + len(src)
    if end > len(dst):
        dst.extend([0.0] * (end - len(dst)))
    for i, sample in enumerate(src):
        dst[start + i] += sample * gain


def fade_edges(samples: list[float], fade_in: float = 0.002, fade_out: float = 0.012) -> list[float]:
    n = len(samples)
    inn = min(n, n_of(fade_in))
    out = min(n, n_of(fade_out))
    out_data = samples[:]
    for i in range(inn):
        out_data[i] *= i / inn
    for i in range(out):
        out_data[n - 1 - i] *= i / out
    return out_data


def normalize(samples: list[float], peak: float = 0.72) -> list[float]:
    hot = max((abs(s) for s in samples), default=0.0)
    if hot < 1e-6:
        return samples
    scale = peak / hot
    return [max(-1.0, min(1.0, s * scale)) for s in samples]


def bell(
    freq: float,
    seconds: float = 0.42,
    brightness: float = 1.0,
    attack: float = 0.0,
    tick: float = 0.22,
) -> list[float]:
    """Cling de flipper : deux voix légèrement désaccordées, aigus qui meurent vite."""
    n = n_of(seconds)
    partials = (
        (1.0, 1.0, 0.46),
        (2.01, 0.42 * brightness, 0.24),
        (2.99, 0.18 * brightness, 0.13),
        (4.16, 0.07 * brightness, 0.07),
    )
    detunes = (0.996, 1.004)
    out = [0.0] * n
    attack_n = n_of(attack) if attack > 0 else 0
    for detune in detunes:
        for ratio, amp, decay in partials:
            f = freq * ratio * detune
            k = math.exp(-1.0 / (decay * SR))
            env = 1.0
            phase = rng.random() * math.tau
            step = math.tau * f / SR
            for i in range(n):
                gate = (i / attack_n) if attack_n and i < attack_n else 1.0
                out[i] += math.sin(phase) * env * amp * gate
                phase += step
                env *= k
    tick_n = n_of(0.008)
    state = 0.0
    for i in range(tick_n):
        white = rng.uniform(-1.0, 1.0)
        state = state * 0.55 + white * 0.45
        out[i] += (white - state) * (1.0 - i / tick_n) * tick * brightness
    scale = 0.5 / len(detunes)
    return [s * scale for s in out]


def bump(freq: float = 168.0, seconds: float = 0.11, *, click_amp: float = 0.12, decay: float = 0.028) -> list[float]:
    """Caoutchouc de flipper : grave court qui descend, petit clic."""
    n = n_of(seconds)
    out = [0.0] * n
    phase = 0.0
    for i in range(n):
        t = i / SR
        f = freq * (1.0 - 0.28 * min(1.0, t / 0.05))
        env = math.exp(-t / decay)
        phase += math.tau * f / SR
        click = math.exp(-t / 0.003) * math.sin(math.tau * 1400 * t)
        out[i] = math.sin(phase) * env * 0.9 + click * click_amp
    return out


def spark(start: float, end: float, seconds: float = 0.07, amp: float = 0.35) -> list[float]:
    """Étincelle : sinus qui chute, plus un peu de friture filtrée."""
    n = n_of(seconds)
    out = [0.0] * n
    phase = 0.0
    state = 0.0
    for i in range(n):
        u = i / max(1, n - 1)
        f = start * ((end / start) ** u)
        phase += math.tau * f / SR
        env = math.exp(-u * 4.2) * (u / 0.04 if u < 0.04 else 1.0)
        white = rng.uniform(-1.0, 1.0)
        state = state * 0.72 + white * 0.28
        out[i] = (math.sin(phase) * 0.82 + state * 0.18) * env * amp
    return out


def crackle(seconds: float, bursts: int = 14, cutoff: float = 2400.0) -> list[float]:
    """Friture douce : grains courts, passe-bas, jamais un bruit blanc continu."""
    n = n_of(seconds)
    out = [0.0] * n
    coeff = math.exp(-math.tau * cutoff / SR)
    state = 0.0
    for _ in range(bursts):
        at = rng.randrange(0, max(1, n - n_of(0.02)))
        length = n_of(rng.uniform(0.008, 0.022))
        amp = rng.uniform(0.25, 1.0)
        for i in range(length):
            if at + i >= n:
                break
            white = rng.uniform(-1.0, 1.0)
            state = state * coeff + white * (1.0 - coeff)
            env = math.sin(math.pi * i / length)
            out[at + i] += state * env * amp
    return out


def whine(start: float, end: float, seconds: float) -> list[float]:
    """Bobine qui monte, avec un léger tremblement."""
    n = n_of(seconds)
    out = [0.0] * n
    phase = 0.0
    for i in range(n):
        u = i / max(1, n - 1)
        swell = math.sin(u * math.pi) ** 1.3
        trem = 1.0 - 0.12 * (0.5 + 0.5 * math.sin(math.tau * 6.5 * i / SR))
        f = start * ((end / start) ** u)
        phase += math.tau * f / SR
        out[i] = math.sin(phase) * swell * trem * 0.55
    return out


def write_wav(name: str, samples: list[float], peak: float = 0.72) -> None:
    cooked = fade_edges(normalize(samples, peak))
    path = OUT / name
    with wave.open(str(path), "w") as handle:
        handle.setnchannels(1)
        handle.setsampwidth(2)
        handle.setframerate(SR)
        frames = b"".join(struct.pack("<h", int(max(-1.0, min(1.0, s)) * 32767)) for s in cooked)
        handle.writeframes(frames)
    peak = max(abs(s) for s in cooked)
    rms = math.sqrt(sum(s * s for s in cooked) / len(cooked))
    print(f"{name:22} {len(cooked) / SR:5.2f}s  crête {peak:.2f}  rms {rms:.3f}")


def place() -> list[float]:
    buf: list[float] = []
    add(buf, bump(172, 0.10), gain=0.85)
    add(buf, spark(2600, 980, 0.05, 0.28), at=0.0, gain=0.55)
    return buf


def connect(freq: float, brightness: float, spark_gain: float) -> list[float]:
    buf: list[float] = []
    add(buf, bump(180, 0.09), gain=0.55)
    add(buf, bell(freq, 0.40, brightness), gain=1.0)
    add(buf, spark(freq * 3.2, freq * 1.4, 0.06, 0.4), gain=spark_gain)
    return buf


def chain(notes: list[float], gap: float, crackle_s: float, bursts: int) -> list[float]:
    buf: list[float] = []
    add(buf, crackle(crackle_s, bursts, 2800), gain=0.55)
    add(buf, spark(3200, 700, 0.09, 0.45), gain=0.7)
    for index, freq in enumerate(notes):
        add(buf, bell(freq, 0.55, 0.9 + index * 0.08), at=0.06 + index * gap, gain=0.85)
    return buf


def bomb() -> list[float]:
    buf: list[float] = []
    add(buf, bump(92, 0.22), gain=1.0)
    add(buf, crackle(0.34, 28, 1600), gain=0.7)
    add(buf, bell(220, 0.40, 0.7), at=0.02, gain=0.45)
    add(buf, bell(330, 0.28, 0.8), at=0.05, gain=0.28)
    add(buf, spark(1800, 240, 0.16, 0.5), at=0.0, gain=0.6)
    return buf


def line_preview() -> list[float]:
    buf: list[float] = []
    add(buf, whine(480, 1320, 0.52), gain=0.7)
    add(buf, bell(1568, 0.22, 0.7), at=0.40, gain=0.35)
    add(buf, spark(2200, 1400, 0.05, 0.3), at=0.40, gain=0.4)
    return buf


def line_arrive() -> list[float]:
    buf: list[float] = []
    add(buf, bump(78, 0.28), gain=0.7)
    for i in range(7):
        freq = 150 + i * 12
        add(buf, bump(freq, 0.07), at=i * 0.048, gain=0.42)
        add(buf, spark(1800 + i * 80, 700, 0.04, 0.25), at=i * 0.048, gain=0.35)
    add(buf, bell(1046, 0.30, 0.6), at=0.30, gain=0.3)
    return buf


def bomb_arm() -> list[float]:
    buf: list[float] = []
    add(buf, bump(210, 0.05), gain=0.7)
    add(buf, spark(2400, 900, 0.03, 0.4), gain=0.5)
    add(buf, bump(240, 0.05), at=0.09, gain=0.55)
    add(buf, whine(640, 1680, 0.22), at=0.12, gain=0.55)
    return buf


def magix(follow: bool) -> list[float]:
    notes = [659.25, 830.61, 987.77] if follow else [659.25, 830.61]
    buf: list[float] = []
    add(buf, crackle(0.45 if follow else 0.28, 8, 3200), gain=0.22)
    for index, freq in enumerate(notes):
        add(buf, bell(freq, 0.48, 0.85), at=index * 0.13, gain=0.9)
        add(buf, spark(freq * 3, freq * 1.5, 0.05, 0.25), at=index * 0.13, gain=0.4)
    return buf


def brix_vanish() -> list[float]:
    buf: list[float] = []
    add(buf, bell(2093, 0.22, 1.15), gain=0.8)
    add(buf, spark(3600, 1200, 0.06, 0.45), gain=0.55)
    add(buf, crackle(0.08, 4, 4000), gain=0.25)
    return buf


def column_full() -> list[float]:
    buf: list[float] = []
    add(buf, bump(96, 0.16), gain=1.0)
    add(buf, bump(70, 0.12), at=0.02, gain=0.35)
    return buf


def column_clear() -> list[float]:
    buf: list[float] = []
    for index, freq in enumerate((1046.5, 1318.5, 1568.0, 2093.0)):
        add(buf, bell(freq, 0.36, 0.75), at=index * 0.08, gain=0.75)
    add(buf, spark(2400, 1100, 0.06, 0.3), at=0.24, gain=0.4)
    return buf


def begin() -> list[float]:
    buf: list[float] = []
    for index, freq in enumerate((523.25, 659.25, 783.99)):
        add(buf, bell(freq, 0.45, 0.7), at=index * 0.14, gain=0.8)
    add(buf, spark(1800, 900, 0.06, 0.3), at=0.28, gain=0.45)
    return buf


def stage() -> list[float]:
    buf: list[float] = []
    add(buf, crackle(0.35, 10, 1400), gain=0.28)
    add(buf, bell(783.99, 0.36, 0.7), gain=0.75)
    add(buf, bell(1046.5, 0.42, 0.85), at=0.16, gain=0.85)
    return buf


def game_over() -> list[float]:
    buf: list[float] = []
    add(buf, crackle(0.9, 12, 1200), gain=0.2)
    for index, freq in enumerate((783.99, 659.25, 523.25)):
        add(buf, bell(freq, 0.5, 0.55), at=index * 0.22, gain=0.85 - index * 0.12)
    return buf


def victory() -> list[float]:
    buf: list[float] = []
    for index, freq in enumerate((1046.5, 1318.5, 1568.0, 2093.0)):
        add(buf, bell(freq, 0.48, 0.9), at=index * 0.11, gain=0.8)
    add(buf, crackle(0.2, 8, 3000), at=0.33, gain=0.35)
    add(buf, spark(2800, 1400, 0.08, 0.35), at=0.33, gain=0.5)
    return buf


def read_wav(name: str) -> list[float]:
    with wave.open(str(OUT / name), "r") as handle:
        raw = handle.readframes(handle.getnframes())
    count = len(raw) // 2
    return [sample / 32767.0 for sample in struct.unpack("<" + "h" * count, raw)]


def connect_soft(freq: float, brightness: float) -> list[float]:
    """Groupe 2–4 : même do-mi-sol, attaque fondue, peu d’aigu, étincelle en halo."""
    buf: list[float] = []
    add(buf, bump(146, 0.16, click_amp=0.03, decay=0.05), gain=0.28)
    add(buf, bell(freq, 0.62, brightness, attack=0.02, tick=0.05), gain=0.62)
    add(buf, spark(freq * 2.0, freq * 1.25, 0.09, 0.16), gain=0.18)
    return buf


def brix_soft() -> list[float]:
    buf: list[float] = []
    add(buf, bell(1568.0, 0.36, 0.5, attack=0.014, tick=0.04), gain=0.7)
    add(buf, spark(2000, 1300, 0.08, 0.16), gain=0.22)
    return buf


def column_full_soft() -> list[float]:
    buf: list[float] = []
    add(buf, bump(74, 0.26, click_amp=0.0, decay=0.07), gain=0.8)
    return buf


def frizzle() -> list[float]:
    """Frétillement électrique : court, sec, sans cloche ni caoutchouc.

    Cinq grains de friture, plus deux petits arcs qui chutent, une octave plus bas.
    Le tout tient en 0,16 s pour pouvoir se rejouer souvent.
    """
    n = n_of(0.16)
    out = [0.0] * n
    # Une octave sous la passe précédente : la friture coupe vers 2,6 kHz, pas 5 kHz.
    coeff = math.exp(-math.tau * 2600.0 / SR)
    state = 0.0
    grains = (
        (0.000, 0.022, 1.00),
        (0.024, 0.018, 0.70),
        (0.046, 0.016, 0.82),
        (0.070, 0.018, 0.40),
        (0.098, 0.016, 0.20),
    )
    for at, length, amp in grains:
        start = n_of(at)
        span = n_of(length)
        for i in range(span):
            if start + i >= n:
                break
            white = rng.uniform(-1.0, 1.0)
            state = state * coeff + white * (1.0 - coeff)
            high = white - state
            env = math.sin(math.pi * i / span)
            out[start + i] += high * env * amp
    buf: list[float] = []
    add(buf, out, gain=0.85)
    add(buf, spark(3600, 1200, 0.050, 0.5), at=0.002, gain=0.34)
    add(buf, spark(2550, 900, 0.036, 0.35), at=0.042, gain=0.16)
    return buf


def column_clear_rubber() -> list[float]:
    """Colonne vidée : un coup de caoutchouc, court et sourd."""
    buf: list[float] = []
    add(buf, bump(112, 0.13, click_amp=0.0, decay=0.034), gain=1.0)
    add(buf, bump(78, 0.15, click_amp=0.0, decay=0.05), gain=0.4)
    return buf


def sequence_from_files() -> list[float]:
    buf: list[float] = []
    for at, name in (
        (0.00, "01-pose.wav"),
        (0.45, "02-groupe-2.wav"),
        (1.05, "03-groupe-3.wav"),
        (1.70, "04-groupe-4.wav"),
        (2.40, "05-chaine-5.wav"),
        (3.40, "09-ligne-apercu.wav"),
        (4.20, "10-ligne-arrivee.wav"),
        (5.10, "08-bombe.wav"),
    ):
        add(buf, read_wav(name), at=at)
    return buf


def main() -> None:
    # Les fichiers validés ne sont pas réécrits.
    # Une octave sous le do-mi-sol précédent. Même durée, même douceur.
    write_wav("02-groupe-2.wav", connect_soft(523.25, 0.38), peak=0.44)
    write_wav("03-groupe-3.wav", connect_soft(659.25, 0.46), peak=0.46)
    write_wav("04-groupe-4.wav", connect_soft(784.0, 0.54), peak=0.48)
    write_wav("16-colonne-vide.wav", column_clear_rubber(), peak=0.50)
    write_wav("00-enchainement.wav", sequence_from_files(), peak=0.72)


if __name__ == "__main__":
    main()
