"""Render the handset, the Listener and the thrown brass tokens for Ato I.

The source recordings are kept dry. The in-game version of Clara's calls is
band-limited and gently compressed before the house reverb is applied in Godot.
Run with Python 3.10+, NumPy and SciPy. No network connection is used.
"""
from pathlib import Path

import numpy as np
from scipy.io import wavfile
from scipy.signal import butter, sosfilt

PROJECT = Path(__file__).resolve().parents[2]
MASTERS = PROJECT / "tools/masters/line"
OUT = PROJECT / "assets/audio"
RATE = 48000


def cut(name, a, b):
    sr, data = wavfile.read(MASTERS / (name + ".wav"))
    assert sr == RATE and data.dtype == np.int16 and data.shape[1] == 2
    return data[round(a * sr):round(b * sr)].mean(axis=1) / 32768


def band(x, lo, hi):
    return sosfilt(butter(2, [lo, hi], fs=RATE, output="sos", btype="bandpass"), x)


def unit(x):
    return x / max(1e-8, np.max(np.abs(x)))


def out(name, x, top=-2.0, attack=.004, release=.09):
    y = np.copy(x)
    n, m = round(RATE * attack), round(RATE * release)
    assert n + m < y.size and np.std(y) > 1e-7
    y[:n] *= np.linspace(0, 1, n) ** 2
    y[-m:] *= np.linspace(1, 0, m) ** 2
    y = unit(y) * (10 ** (top / 20))
    dest = OUT / (name + ".wav")
    wavfile.write(dest, RATE, np.rint(y * 32767).astype("<i2"))
    print(f"{name:20s} {y.size/RATE:6.3f} s  RMS {20*np.log10(np.std(y)):.1f} dBFS")


def message(a, b, seed):
    dry = cut("distant", a, b)
    # Keep the consonants audible even with the rain on the windows.
    line = band(dry, 315, 4200)
    voice = .8 * np.tanh(6.2 * unit(line)) + .23 * np.tanh(4 * unit(dry))
    # A tiny reflection from the hybrid coil and a continuous low noise floor.
    lag = round(RATE * .038)
    voice[lag:] += .094 * voice[:-lag].copy()
    noise = np.random.default_rng(seed).normal(size=dry.size)
    return voice + .012 * band(noise, 520, 3600)


def render():
    out("line_ring", band(cut("bell", .23, 2.83), 150, 9800), -2.8, .003, .27)
    out("line_hook", band(cut("bell", 4.335, 4.81), 55, 5400), -2.7, .009, .23)
    out("line_call", message(1.08, 9.69, 1411))
    out("line_reply", message(10.94, 21.4, 2006))
    out("token_flick", cut("nickel", .463, .626), -3., .002, .044)
    out("token_land", cut("nickel", .61, 1.58), -1.6, .003, .29)
    out("token_skip", cut("nickel", 6.51, 6.81), -4.1, .003, .09)
    out("veil_listen", np.tanh(unit(band(cut("veil", .06, 3.53), 43, 8000))*2.23))
    out("veil_cry", band(cut("veil", 3.53, 6.37), 51, 10700), -1.8)
    out("veil_drag", cut("veil", 5.96, 8.19), -3.4, .043, .32)


if __name__ == "__main__":
    render()
