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


if __name__ == "__main__":
    main()
