#!/usr/bin/env python3
"""Generate warm, kid-friendly procedural WAV sound effects for Tiny Worlds.

Uses only Python's standard library (wave, math, struct, random).
"""

import math
import os
import random
import struct
import wave

SAMPLE_RATE = 22050
OUT_DIR = os.path.join(os.path.dirname(os.path.dirname(__file__)), "assets", "audio")


def write_wav(filename: str, samples: list[float]) -> None:
    os.makedirs(OUT_DIR, exist_ok=True)
    path = os.path.join(OUT_DIR, filename)
    peak = max((abs(s) for s in samples), default=1.0)
    scale = 0.78 / peak if peak > 0.78 else 1.0
    with wave.open(path, "w") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(SAMPLE_RATE)
        frames = bytearray()
        for s in samples:
            v = max(-1.0, min(1.0, s * scale))
            frames.extend(struct.pack("<h", int(v * 32767)))
        wf.writeframes(bytes(frames))
    print(f"wrote {filename} ({len(samples) / SAMPLE_RATE:.2f}s)")


def envelope(t: float, dur: float, attack: float = 0.015, release: float = 0.12) -> float:
    if t < 0 or t > dur:
        return 0.0
    if t < attack:
        return t / attack
    if t > dur - release:
        return max(0.0, (dur - t) / release)
    return 1.0


def make_countdown_beep() -> list[float]:
    dur = 0.28
    n = int(SAMPLE_RATE * dur)
    out = []
    for i in range(n):
        t = i / SAMPLE_RATE
        env = math.sin(min(1.0, t / 0.012) * math.pi * 0.5) * math.exp(-t * 9.5)
        freq = 587.33  # D5 warm marimba-like note
        s = (
            0.70 * math.sin(2 * math.pi * freq * t)
            + 0.20 * math.sin(2 * math.pi * freq * 2.0 * t) * math.exp(-t * 14.0)
            + 0.10 * math.sin(2 * math.pi * freq * 3.0 * t) * math.exp(-t * 20.0)
        )
        out.append(s * env * 0.8)
    return out


def make_launch_blast() -> list[float]:
    rng = random.Random(42)
    dur = 1.35
    n = int(SAMPLE_RATE * dur)
    out = []
    lp = 0.0
    phase = 0.0
    for i in range(n):
        t = i / SAMPLE_RATE
        u = t / dur
        noise = rng.uniform(-1.0, 1.0)
        # Gentle low-pass filtered rumble that opens up as rocket climbs.
        alpha = 0.03 + 0.11 * min(1.0, u * 1.4)
        lp = lp + alpha * (noise - lp)
        # Warm rising pitch core so it feels joyful instead of scary.
        freq = 85.0 + 180.0 * (u ** 1.3)
        phase += 2 * math.pi * freq / SAMPLE_RATE
        tone = 0.35 * math.sin(phase) + 0.18 * math.sin(phase * 1.5)
        # Sparkly top sweep near liftoff.
        spark = 0.10 * math.sin(2 * math.pi * (420 + 680 * u) * t) * math.exp(-((t - 0.5) ** 2) * 8.0)
        env = envelope(t, dur, attack=0.06, release=0.45)
        out.append((0.75 * lp + 0.45 * tone + spark) * env * 0.72)
    return out


def make_boost_whoosh() -> list[float]:
    rng = random.Random(7)
    dur = 0.78
    n = int(SAMPLE_RATE * dur)
    out = []
    lp = 0.0
    phase = 0.0
    for i in range(n):
        t = i / SAMPLE_RATE
        u = t / dur
        noise = rng.uniform(-1.0, 1.0)
        alpha = 0.07 + 0.18 * math.sin(u * math.pi)
        lp = lp + alpha * (noise - lp)
        freq = 260.0 + 520.0 * (u ** 0.9)
        phase += 2 * math.pi * freq / SAMPLE_RATE
        shimmer = 0.25 * math.sin(phase) + 0.15 * math.sin(phase * 2.0)
        env = envelope(t, dur, attack=0.04, release=0.28)
        out.append((0.65 * lp + 0.42 * shimmer) * env * 0.68)
    return out


def make_spin_whee() -> list[float]:
    dur = 0.72
    n = int(SAMPLE_RATE * dur)
    out = []
    phase = 0.0
    for i in range(n):
        t = i / SAMPLE_RATE
        u = t / dur
        # Cheerful slide-whistle arc: up, wobble, back up happily.
        freq = 440.0 + 480.0 * math.sin(u * math.pi) + 45.0 * math.sin(2 * math.pi * 10.0 * t)
        phase += 2 * math.pi * freq / SAMPLE_RATE
        env = envelope(t, dur, attack=0.025, release=0.14)
        s = 0.75 * math.sin(phase) + 0.22 * math.sin(phase * 2.0)
        out.append(s * env * 0.65)
    return out


def make_horn_toot() -> list[float]:
    dur = 0.54
    n = int(SAMPLE_RATE * dur)
    out = []
    for i in range(n):
        t = i / SAMPLE_RATE
        s = 0.0
        # Silly cartoon double-toot ("meep-meep!").
        for start, length, base_freq in [(0.0, 0.19, 415.0), (0.24, 0.26, 523.25)]:
            if start <= t <= start + length:
                lt = t - start
                env = envelope(lt, length, attack=0.018, release=0.05)
                freq = base_freq + 28.0 * math.sin(2 * math.pi * 7.0 * lt)
                w = (
                    0.55 * math.sin(2 * math.pi * freq * lt)
                    + 0.28 * math.sin(2 * math.pi * freq * 2.0 * lt)
                    + 0.14 * math.sin(2 * math.pi * freq * 3.0 * lt)
                )
                s += w * env
        out.append(s * 0.66)
    return out


def make_star_chime(freq: float) -> list[float]:
    dur = 0.45
    n = int(SAMPLE_RATE * dur)
    out = []
    for i in range(n):
        t = i / SAMPLE_RATE
        env = math.sin(min(1.0, t / 0.008) * math.pi * 0.5) * math.exp(-t * 7.2)
        s = (
            0.68 * math.sin(2 * math.pi * freq * t)
            + 0.24 * math.sin(2 * math.pi * freq * 2.0 * t) * math.exp(-t * 9.0)
            + 0.10 * math.sin(2 * math.pi * freq * 3.01 * t) * math.exp(-t * 15.0)
        )
        out.append(s * env * 0.72)
    return out


def make_parachute_pop() -> list[float]:
    rng = random.Random(99)
    dur = 0.46
    n = int(SAMPLE_RATE * dur)
    out = []
    lp = 0.0
    phase = 0.0
    for i in range(n):
        t = i / SAMPLE_RATE
        # Crisp bubble pop first 110ms.
        pop = 0.0
        if t < 0.14:
            u = t / 0.14
            freq = 180.0 + 540.0 * (u ** 0.55)
            phase += 2 * math.pi * freq / SAMPLE_RATE
            pop = math.sin(phase) * math.exp(-t * 18.0)
        # Soft billowing air puff afterwards.
        noise = rng.uniform(-1.0, 1.0)
        lp = lp + 0.09 * (noise - lp)
        puff_env = envelope(t - 0.05, 0.38, attack=0.03, release=0.25)
        out.append((0.72 * pop + 0.48 * lp * puff_env) * 0.75)
    return out


def make_ufo_giggle() -> list[float]:
    dur = 0.56
    n = int(SAMPLE_RATE * dur)
    out = []
    phase = 0.0
    for i in range(n):
        t = i / SAMPLE_RATE
        u = t / dur
        # Cute alien warble rising into playful bounce.
        freq = 560.0 + 240.0 * math.sin(2 * math.pi * 8.5 * t) + 180.0 * math.sin(u * math.pi)
        phase += 2 * math.pi * freq / SAMPLE_RATE
        env = envelope(t, dur, attack=0.02, release=0.14)
        out.append((0.7 * math.sin(phase) + 0.25 * math.sin(phase * 1.5)) * env * 0.6)
    return out


def make_landing_fanfare() -> list[float]:
    dur = 1.15
    n = int(SAMPLE_RATE * dur)
    out = [0.0] * n
    notes = [
        (0.00, 0.32, 523.25),  # C5
        (0.14, 0.34, 659.25),  # E5
        (0.28, 0.38, 783.99),  # G5
        (0.44, 0.68, 1046.50),  # C6
    ]
    for start, length, freq in notes:
        si = int(start * SAMPLE_RATE)
        ln = int(length * SAMPLE_RATE)
        for j in range(ln):
            if si + j >= n:
                break
            t = j / SAMPLE_RATE
            env = math.sin(min(1.0, t / 0.01) * math.pi * 0.5) * math.exp(-t * 4.0)
            s = (
                0.65 * math.sin(2 * math.pi * freq * t)
                + 0.22 * math.sin(2 * math.pi * freq * 2.0 * t) * math.exp(-t * 7.0)
                + 0.12 * math.sin(2 * math.pi * freq * 0.5 * t)
            )
            out[si + j] += s * env * 0.48
    return out


def make_warp_zoom() -> list[float]:
    rng = random.Random(101)
    dur = 1.25
    n = int(SAMPLE_RATE * dur)
    out = []
    phase = 0.0
    lp = 0.0
    for i in range(n):
        t = i / SAMPLE_RATE
        u = t / dur
        # Shimmering rising sci-fi rainbow sweep with gentle sparkle flutter.
        freq = 220.0 + 780.0 * (u ** 1.35) + 45.0 * math.sin(2 * math.pi * 14.0 * t)
        phase += 2 * math.pi * freq / SAMPLE_RATE
        tone = 0.48 * math.sin(phase) + 0.24 * math.sin(phase * 1.5) + 0.14 * math.sin(phase * 2.0)
        noise = rng.uniform(-1.0, 1.0)
        alpha = 0.04 + 0.16 * math.sin(u * math.pi)
        lp = lp + alpha * (noise - lp)
        env = envelope(t, dur, attack=0.05, release=0.28)
        out.append((tone + 0.45 * lp) * env * 0.68)
    return out


def make_firework_pop() -> list[float]:
    rng = random.Random(202)
    dur = 0.78
    n = int(SAMPLE_RATE * dur)
    out = [0.0] * n
    phase = 0.0
    lp = 0.0
    # Cute upward whistle (0.0 -> 0.26s)
    for i in range(n):
        t = i / SAMPLE_RATE
        if t < 0.26:
            u = t / 0.26
            freq = 480.0 + 960.0 * (u ** 0.85)
            phase += 2 * math.pi * freq / SAMPLE_RATE
            env = envelope(t, 0.26, attack=0.02, release=0.06)
            out[i] += 0.36 * math.sin(phase) * env
        # Soft cheerful bubble-pop burst + sparkle shimmer starting at 0.24s.
        if t >= 0.24:
            lt = t - 0.24
            noise = rng.uniform(-1.0, 1.0)
            lp = lp + 0.22 * (noise - lp)
            pop_env = math.exp(-lt * 10.5)
            out[i] += 0.45 * lp * pop_env
            twinkle = (
                0.26 * math.sin(2 * math.pi * 1046.5 * lt) * math.exp(-lt * 8.0)
                + 0.20 * math.sin(2 * math.pi * 1318.5 * max(0.0, lt - 0.05)) * math.exp(-max(0.0, lt - 0.05) * 9.0)
                + 0.16 * math.sin(2 * math.pi * 1568.0 * max(0.0, lt - 0.11)) * math.exp(-max(0.0, lt - 0.11) * 10.0)
            )
            out[i] += twinkle
    return out


def make_color_magic() -> list[float]:
    dur = 0.58
    n = int(SAMPLE_RATE * dur)
    out = [0.0] * n
    # Ascending bright harp/glockenspiel sparkle arpeggio.
    notes = [
        (0.00, 0.26, 659.25),   # E5
        (0.07, 0.28, 783.99),   # G5
        (0.14, 0.30, 987.77),   # B5
        (0.21, 0.36, 1318.51),  # E6
    ]
    for start, length, freq in notes:
        si = int(start * SAMPLE_RATE)
        ln = int(length * SAMPLE_RATE)
        for j in range(ln):
            if si + j >= n:
                break
            t = j / SAMPLE_RATE
            env = math.sin(min(1.0, t / 0.008) * math.pi * 0.5) * math.exp(-t * 8.5)
            s = (
                0.68 * math.sin(2 * math.pi * freq * t)
                + 0.22 * math.sin(2 * math.pi * freq * 2.0 * t) * math.exp(-t * 12.0)
            )
            out[si + j] += s * env * 0.48
    return out


def make_music_jingle() -> list[float]:
    dur = 1.62
    n = int(SAMPLE_RATE * dur)
    out = [0.0] * n
    # Cheerful bouncing 6-note C5-E5-G5-A5-G5-C6 xylophone melody.
    notes = [
        (0.00, 0.26, 523.25),   # C5
        (0.20, 0.26, 659.25),   # E5
        (0.40, 0.26, 783.99),   # G5
        (0.60, 0.28, 880.00),   # A5
        (0.84, 0.26, 783.99),   # G5
        (1.06, 0.52, 1046.50),  # C6
    ]
    for start, length, freq in notes:
        si = int(start * SAMPLE_RATE)
        ln = int(length * SAMPLE_RATE)
        for j in range(ln):
            if si + j >= n:
                break
            t = j / SAMPLE_RATE
            env = math.sin(min(1.0, t / 0.009) * math.pi * 0.5) * math.exp(-t * 6.0)
            s = (
                0.64 * math.sin(2 * math.pi * freq * t)
                + 0.22 * math.sin(2 * math.pi * freq * 2.0 * t) * math.exp(-t * 10.0)
                + 0.14 * math.sin(2 * math.pi * freq * 0.5 * t)
            )
            out[si + j] += s * env * 0.45
    return out


def make_train_whistle() -> list[float]:
    dur = 0.88
    n = int(SAMPLE_RATE * dur)
    out = [0.0] * n
    # Warm, cheerful steam-train chord "TOOT-TOOOOT!" (E4-G#4-B4 major-ish whistle).
    for start, length in [(0.00, 0.24), (0.31, 0.52)]:
        si = int(start * SAMPLE_RATE)
        ln = int(length * SAMPLE_RATE)
        for j in range(ln):
            if si + j >= n:
                break
            t = j / SAMPLE_RATE
            env = envelope(t, length, attack=0.025, release=0.08)
            wobble = 1.0 + 0.008 * math.sin(2 * math.pi * 6.0 * t)
            s = (
                0.42 * math.sin(2 * math.pi * 392.0 * wobble * t)
                + 0.34 * math.sin(2 * math.pi * 493.88 * wobble * t)
                + 0.28 * math.sin(2 * math.pi * 587.33 * wobble * t)
                + 0.12 * math.sin(2 * math.pi * 784.0 * wobble * t)
            )
            out[si + j] += s * env * 0.52
    return out


def make_train_chug() -> list[float]:
    rng = random.Random(303)
    dur = 0.28
    n = int(SAMPLE_RATE * dur)
    out = []
    lp = 0.0
    for i in range(n):
        t = i / SAMPLE_RATE
        noise = rng.uniform(-1.0, 1.0)
        lp = lp + 0.16 * (noise - lp)
        env = math.sin(min(1.0, t / 0.03) * math.pi * 0.5) * math.exp(-t * 11.0)
        out.append(lp * env * 0.72)
    return out


def make_train_boing() -> list[float]:
    dur = 0.46
    n = int(SAMPLE_RATE * dur)
    out = []
    phase = 0.0
    for i in range(n):
        t = i / SAMPLE_RATE
        u = t / dur
        # Bouncy cartoon spring frequency sweep with cheerful wobble.
        freq = 210.0 + 360.0 * (u ** 0.65) + 95.0 * math.sin(2 * math.pi * 16.0 * t) * (1.0 - u * 0.5)
        phase += 2 * math.pi * freq / SAMPLE_RATE
        env = envelope(t, dur, attack=0.015, release=0.14)
        out.append((0.72 * math.sin(phase) + 0.24 * math.sin(phase * 2.0)) * env * 0.65)
    return out


def make_station_bell() -> list[float]:
    dur = 0.74
    n = int(SAMPLE_RATE * dur)
    out = [0.0] * n
    # Bright friendly brass "DING-DING!" station bell.
    for start, freq in [(0.00, 1046.5), (0.24, 1318.5)]:
        si = int(start * SAMPLE_RATE)
        ln = int(0.48 * SAMPLE_RATE)
        for j in range(ln):
            if si + j >= n:
                break
            t = j / SAMPLE_RATE
            env = math.sin(min(1.0, t / 0.006) * math.pi * 0.5) * math.exp(-t * 6.5)
            s = (
                0.62 * math.sin(2 * math.pi * freq * t)
                + 0.25 * math.sin(2 * math.pi * freq * 2.02 * t) * math.exp(-t * 9.0)
                + 0.14 * math.sin(2 * math.pi * freq * 3.0 * t) * math.exp(-t * 14.0)
            )
            out[si + j] += s * env * 0.52
    return out


def make_boat_horn() -> list[float]:
    dur = 0.85
    n = int(SAMPLE_RATE * dur)
    out = [0.0] * n
    # Warm, jovial tugboat foghorn chord ("TOOOOT-TOOT!").
    for start, length in [(0.00, 0.44), (0.52, 0.28)]:
        si = int(start * SAMPLE_RATE)
        ln = int(length * SAMPLE_RATE)
        for j in range(ln):
            if si + j >= n:
                break
            t = j / SAMPLE_RATE
            env = envelope(t, length, attack=0.04, release=0.10)
            wobble = 1.0 + 0.009 * math.sin(2 * math.pi * 5.0 * t)
            s = (
                0.44 * math.sin(2 * math.pi * 196.00 * wobble * t)   # G3
                + 0.34 * math.sin(2 * math.pi * 246.94 * wobble * t) # B3
                + 0.28 * math.sin(2 * math.pi * 293.66 * wobble * t) # D4
                + 0.14 * math.sin(2 * math.pi * 392.00 * wobble * t) # G4 warmth
            )
            out[si + j] += s * env * 0.56
    return out


def make_water_splash() -> list[float]:
    rng = random.Random(404)
    dur = 0.62
    n = int(SAMPLE_RATE * dur)
    out = [0.0] * n
    lp = 0.0
    # Filtered bubbly noise splash ("SPLOOOSH!").
    for i in range(n):
        t = i / SAMPLE_RATE
        u = t / dur
        noise = rng.uniform(-1.0, 1.0)
        alpha = 0.06 + 0.22 * math.sin(min(1.0, u * 1.3) * math.pi)
        lp = lp + alpha * (noise - lp)
        env = envelope(t, dur, attack=0.02, release=0.26) * math.exp(-t * 2.2)
        out[i] += lp * env * 0.78
    # Three cheerful rising cartoon droplet bloops.
    for start, length, f0, f1 in [
        (0.06, 0.16, 320.0, 680.0),
        (0.18, 0.18, 390.0, 760.0),
        (0.31, 0.17, 450.0, 820.0),
    ]:
        si = int(start * SAMPLE_RATE)
        ln = int(length * SAMPLE_RATE)
        phase = 0.0
        for j in range(ln):
            if si + j >= n:
                break
            t = j / SAMPLE_RATE
            u = t / length
            freq = f0 + (f1 - f0) * (u ** 0.75)
            phase += 2 * math.pi * freq / SAMPLE_RATE
            env = envelope(t, length, attack=0.012, release=0.05)
            out[si + j] += 0.34 * math.sin(phase) * env
    return out


def make_water_cannon() -> list[float]:
    rng = random.Random(505)
    dur = 0.55
    n = int(SAMPLE_RATE * dur)
    out = []
    lp = 0.0
    hp = 0.0
    phase = 0.0
    for i in range(n):
        t = i / SAMPLE_RATE
        u = t / dur
        noise = rng.uniform(-1.0, 1.0)
        lp = lp + (0.28 + 0.14 * u) * (noise - lp)
        hp = hp + 0.05 * (lp - hp)
        spray = lp - hp
        # Playful rising bubbly glissando.
        freq = 360.0 + 480.0 * (u ** 0.8) + 48.0 * math.sin(2 * math.pi * 18.0 * t)
        phase += 2 * math.pi * freq / SAMPLE_RATE
        env = envelope(t, dur, attack=0.025, release=0.18)
        out.append((0.72 * spray + 0.30 * math.sin(phase)) * env * 0.70)
    return out


def make_treasure_ding() -> list[float]:
    dur = 0.80
    n = int(SAMPLE_RATE * dur)
    out = [0.0] * n
    # Sparkling pirate-treasure harp + coin chime cascade.
    notes = [
        (0.00, 0.30, 523.25),   # C5
        (0.07, 0.32, 659.25),   # E5
        (0.14, 0.34, 783.99),   # G5
        (0.21, 0.36, 987.77),   # B5
        (0.28, 0.42, 1046.50),  # C6
        (0.36, 0.42, 1318.51),  # E6
    ]
    for start, length, freq in notes:
        si = int(start * SAMPLE_RATE)
        ln = int(length * SAMPLE_RATE)
        for j in range(ln):
            if si + j >= n:
                break
            t = j / SAMPLE_RATE
            env = math.sin(min(1.0, t / 0.006) * math.pi * 0.5) * math.exp(-t * 7.0)
            s = (
                0.62 * math.sin(2 * math.pi * freq * t)
                + 0.24 * math.sin(2 * math.pi * freq * 2.01 * t) * math.exp(-t * 10.0)
                + 0.12 * math.sin(2 * math.pi * freq * 3.0 * t) * math.exp(-t * 15.0)
            )
            out[si + j] += s * env * 0.42
    return out


def make_plane_whoosh() -> list[float]:
    rng = random.Random(606)
    dur = 0.62
    n = int(SAMPLE_RATE * dur)
    out = []
    lp = 0.0
    phase = 0.0
    for i in range(n):
        t = i / SAMPLE_RATE
        u = t / dur
        noise = rng.uniform(-1.0, 1.0)
        alpha = 0.05 + 0.16 * math.sin(u * math.pi)
        lp = lp + alpha * (noise - lp)
        # Warm upbeat propeller hum sweeping smoothly upward.
        freq = 165.0 + 210.0 * math.sin(u * math.pi) + 22.0 * math.sin(2 * math.pi * 24.0 * t)
        phase += 2 * math.pi * freq / SAMPLE_RATE
        hum = 0.36 * math.sin(phase) + 0.18 * math.sin(phase * 2.0)
        env = envelope(t, dur, attack=0.04, release=0.20)
        out.append((0.62 * lp + 0.48 * hum) * env * 0.70)
    return out


def make_plane_loop() -> list[float]:
    dur = 0.78
    n = int(SAMPLE_RATE * dur)
    out = []
    phase = 0.0
    for i in range(n):
        t = i / SAMPLE_RATE
        u = t / dur
        # Joyful aerobatic loop-de-loop whistle swoop (up, sparkle peak, swoop down & up!).
        freq = 360.0 + 540.0 * math.sin(u * math.pi) + 120.0 * math.sin(u * math.pi * 2.0)
        phase += 2 * math.pi * freq / SAMPLE_RATE
        env = envelope(t, dur, attack=0.03, release=0.14)
        s = 0.68 * math.sin(phase) + 0.24 * math.sin(phase * 2.0) + 0.08 * math.sin(phase * 3.0)
        out.append(s * env * 0.66)
    return out


def make_plane_ring() -> list[float]:
    dur = 0.56
    n = int(SAMPLE_RATE * dur)
    out = [0.0] * n
    # Sparkling golden sky-hoop chord shimmer (E5 -> G#5 -> B5 -> E6).
    notes = [
        (0.00, 0.28, 659.25),
        (0.05, 0.30, 830.61),
        (0.10, 0.34, 987.77),
        (0.16, 0.38, 1318.51),
    ]
    for start, length, freq in notes:
        si = int(start * SAMPLE_RATE)
        ln = int(length * SAMPLE_RATE)
        for j in range(ln):
            if si + j >= n:
                break
            t = j / SAMPLE_RATE
            env = math.sin(min(1.0, t / 0.006) * math.pi * 0.5) * math.exp(-t * 7.8)
            s = (
                0.64 * math.sin(2 * math.pi * freq * t)
                + 0.26 * math.sin(2 * math.pi * freq * 2.0 * t) * math.exp(-t * 11.0)
            )
            out[si + j] += s * env * 0.45
    return out


def make_plane_drop() -> list[float]:
    rng = random.Random(707)
    dur = 0.58
    n = int(SAMPLE_RATE * dur)
    out = [0.0] * n
    lp = 0.0
    phase = 0.0
    for i in range(n):
        t = i / SAMPLE_RATE
        # Soft playful descending parachute puff (0.0 -> 0.24s) followed by cheerful ding!
        if t < 0.26:
            u = t / 0.26
            freq = 640.0 - 260.0 * (u ** 0.8)
            phase += 2 * math.pi * freq / SAMPLE_RATE
            env = envelope(t, 0.26, attack=0.015, release=0.07)
            noise = rng.uniform(-1.0, 1.0)
            lp = lp + 0.11 * (noise - lp)
            out[i] += (0.48 * math.sin(phase) + 0.32 * lp) * env
        if t >= 0.22:
            lt = t - 0.22
            ding_env = math.sin(min(1.0, lt / 0.008) * math.pi * 0.5) * math.exp(-lt * 8.2)
            out[i] += (
                0.55 * math.sin(2 * math.pi * 880.0 * lt)
                + 0.24 * math.sin(2 * math.pi * 1318.51 * lt)
            ) * ding_env * 0.68
    return out


def main() -> None:
    write_wav("countdown_beep.wav", make_countdown_beep())
    write_wav("launch_blast.wav", make_launch_blast())
    write_wav("boost_whoosh.wav", make_boost_whoosh())
    write_wav("spin_whee.wav", make_spin_whee())
    write_wav("horn_toot.wav", make_horn_toot())
    write_wav("star_chime_1.wav", make_star_chime(523.25))  # C5
    write_wav("star_chime_2.wav", make_star_chime(659.25))  # E5
    write_wav("star_chime_3.wav", make_star_chime(783.99))  # G5
    write_wav("parachute_pop.wav", make_parachute_pop())
    write_wav("ufo_giggle.wav", make_ufo_giggle())
    write_wav("landing_fanfare.wav", make_landing_fanfare())
    write_wav("warp_zoom.wav", make_warp_zoom())
    write_wav("firework_pop.wav", make_firework_pop())
    write_wav("color_magic.wav", make_color_magic())
    write_wav("music_jingle.wav", make_music_jingle())
    write_wav("train_whistle.wav", make_train_whistle())
    write_wav("train_chug.wav", make_train_chug())
    write_wav("train_boing.wav", make_train_boing())
    write_wav("station_bell.wav", make_station_bell())
    write_wav("boat_horn.wav", make_boat_horn())
    write_wav("water_splash.wav", make_water_splash())
    write_wav("water_cannon.wav", make_water_cannon())
    write_wav("treasure_ding.wav", make_treasure_ding())
    write_wav("plane_whoosh.wav", make_plane_whoosh())
    write_wav("plane_loop.wav", make_plane_loop())
    write_wav("plane_ring.wav", make_plane_ring())
    write_wav("plane_drop.wav", make_plane_drop())


if __name__ == "__main__":
    main()
