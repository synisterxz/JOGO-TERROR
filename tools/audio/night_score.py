"""Prepare the chase stems and one-shots from the original Sound takes.
Run from any directory with Python 3.10+, numpy, scipy and ffmpeg.
"""
from pathlib import Path
import subprocess
import numpy as np
from scipy.io import wavfile
from scipy.signal import butter, sosfilt

ROOT = Path(__file__).resolve().parents[2]
MASTERS = ROOT / "tools/masters/night"
RATE = 48000


def source(name):
    sr, values = wavfile.read(MASTERS / (name + ".wav"))
    assert sr == RATE and values.dtype == np.int16 and values.shape[1] == 2
    return values.astype(np.float64) / 32768.0


def peak(x, db):
    return x * (10 ** (db / 20) / max(1e-6, abs(x).max()))


def loop(x, start, pulses):
    # The cue pulses at 68 bpm in half-time. Crossfade the last beat
    # against the pre-roll, then follow it with the next contiguous sample.
    left = round(RATE * start)
    right = left + round(RATE * pulses * 120 / 68)
    width = round(RATE * 120 / 68)
    assert left > width and right <= len(x)
    body = x[left:right].copy()
    t = np.linspace(0, np.pi * .5, width)[:, None]
    body[-width:] = (body[-width:] * np.cos(t) + x[left-width:left] * np.sin(t))
    assert np.max(np.abs(body[0] - body[-1])) < .025
    return body


def vorbis(name, body):
    dst = ROOT / "assets/music" / (name + ".ogg")
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(RATE),
                    "-ac", "2", "-i", "pipe:0", "-c:a", "libvorbis", "-q:a", "6",
                    "-map_metadata", "-1", str(dst)], input=body.astype("<f4").tobytes(), check=True)
    print(dst.name, len(body), "samples", round(len(body) / RATE, 3), "s")


def cue(name, master, a, b, db=-1.6, attack=.008, tail=.095):
    mono = source(master)[round(a * RATE):round(b * RATE)].mean(axis=1)
    mono = sosfilt(butter(2, 37, btype="highpass", fs=RATE, output="sos"), mono)
    if name == "report":
        # Short early reflections from the surrounding buildings.
        dry = mono.copy()
        for delay, gain in ((.056, .23), (.113, .072), (.226, .058), (.475, .033)):
            i = round(delay * RATE)
            mono[i:] += dry[:-i] * gain
    if name in ("rack", "knock_deep"):
        mono = np.tanh(peak(mono, 6))
    n, m = round(attack * RATE), round(tail * RATE)
    mono[:n] *= np.linspace(0, 1, n)
    mono[-m:] *= np.linspace(1, 0, m)
    values = np.rint(peak(mono, db) * 32767).astype("<i2")
    dst = ROOT / "assets/audio" / (name + ".wav")
    wavfile.write(dst, RATE, values)
    print(dst.name, len(values), "samples")


if __name__ == "__main__":
    score = source("lastros")
    vorbis("lastro", peak(loop(score, 2.25, 24), -2.2))
    vorbis("lastro_perseguicao", peak(loop(score, 2.25 + 25 * 120 / 68, 16), -1.8))
    cue("report", "shot", 0, 1.12, -1.1, .0004)
    cue("rack", "magazine", .09, 2.23)
    cue("eject", "magazine", .1, .51, -3, .003)
    cue("keeper_cry", "keeper", .20, 4.99)
    cue("keeper_inhale", "keeper", .15, 1.34, -4, .055, .29)
    cue("hound_cry", "hound", .16, 2.98)
    cue("hound_growl", "hound", 2.44, 5.44)
    cue("knock_deep", "behind-door", .095, 7.56)
    cue("break_mask", "shatter", .22, 3.86)
