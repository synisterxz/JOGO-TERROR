"""Cut and fit the new one-shots for O Ferrolho. Python 3, numpy, scipy."""
from pathlib import Path
import numpy as np
from scipy import signal
from scipy.io import wavfile

ROOT = Path(__file__).resolve().parents[2]
MASTERS = ROOT / "tools/masters/lock"


def take(name, source, start, stop, rate, peak):
    hz, stereo = wavfile.read(MASTERS / f"{source}.wav")
    mono = stereo[int(start*hz):int(stop*hz)].astype(float).mean(axis=1)
    highpass = signal.butter(2, 40, btype="highpass", fs=hz, output="sos")
    dry = signal.sosfilt(highpass, mono)
    cut = signal.resample_poly(dry, 1000, int(1000*rate))
    cut *= peak / np.max(np.abs(cut))
    cut[:260] *= np.linspace(0, 1, 260)
    cut[-3700:] *= np.linspace(1, 0, 3700)
    pcm = np.int16(cut*32767)
    if name == "ward_chime":
        pcm = np.concatenate([pcm, np.zeros(6400, dtype=np.int16)])
    print(f"{name:16s} {len(pcm)/hz:.3f}s peak {abs(pcm).max()/32767:.3f}")
    wavfile.write(ROOT / "assets/audio" / f"{name}.wav", hz, pcm)


if __name__ == "__main__":
    take("ward_chime", "keys", .413, 1.242, .826, .81)
    take("ward_chain", "keys", 1.338, 1.946, .734, .672)
    take("ward_breath", "bolt_gasp", .076, 1.643, .763, .76)
    take("ward_cry", "bolt_bellow", .0, 1.535, .712, .8)
    take("shutter", "spring", .083, .89, .915, .737)
