#!/usr/bin/env python3
"""Rebuild missing *test* sounds for Echoes of Santa Mônica, offline.

Run "python generate_audio.py" next to project.godot. Never overwrites shipped
recordings. --output PATH makes a separate audition bank. --force only replaces
files in that alternate directory. Requires numpy and scipy. An installed
ffmpeg adds Vorbis copies of ambience and mechanical loops automatically.
Godot can loop either format. No text to speech, web service or music data.
"""
import argparse
import json
from pathlib import Path
import shutil
import subprocess
import wave

import numpy as np
from scipy.signal import butter, sosfilt, resample_poly

RATE = 48000
ROOT = Path(__file__).resolve().parent / 'assets' / 'audio'
RNG = np.random.default_rng(214)


def timeline(seconds):
    return np.arange(round(RATE * seconds), dtype=float) / RATE


def norm(x):
    return x / max(1.e-8, np.max(np.abs(x)))


def air(seconds, lo, hi):
    n = RNG.normal(size=round(seconds * RATE))
    sos = butter(3, [lo, hi], fs=RATE, btype='bandpass', output='sos')
    return norm(sosfilt(sos, n))


def gate(x, attack=.005, release=.044):
    a = min(len(x) // 2, max(1, round(attack * RATE)))
    b = min(len(x) // 2, max(1, round(release * RATE)))
    x = x.copy()
    x[:a] *= np.sin(np.linspace(0, np.pi / 2, a)) ** 2
    x[-b:] *= np.cos(np.linspace(0, np.pi / 2, b)) ** 2
    return x


def add(x, t, part, gain=1.):
    i = round(t * RATE)
    k = min(len(part), len(x) - i)
    if k > 0:
        x[i:i+k] += part[:k] * gain


def damped(f, decay, length=.45, drop=.09):
    t = timeline(length)
    phase = 2 * np.pi * f * (t + drop * .025 * (1 - np.exp(-t / .025)))
    return gate(np.sin(phase) * np.exp(-t / decay), .001, .022)


def thud(base, length=.56, metal=False):
    t = timeline(length)
    x = air(length, 112, 6500 if metal else 2110) * np.exp(-t/.027)
    modes = [1., 1.74, 2.93, 5.02, 7.21, 11.37]
    for i, m in enumerate(modes):
        x += damped(m * base, (.132 if metal else .083) / (1 + i*.38), length) / (1 + i)
    return norm(gate(x, .0015))


def rain(roof=False):
    length = 14
    t = timeline(length)
    x = air(length, 116, 1650 if roof else 9560) * (.42 + .062*np.sin(t*.95))
    x += air(length, 78, 460) * (.42 if roof else .17)
    for at in RNG.uniform(0, length, 2400 if roof else 3650):
        f = RNG.uniform(240, 1100) if roof else RNG.uniform(930, 3800)
        drop = damped(f, RNG.uniform(.002, .012), .06, -.2)
        add(x, at, drop, RNG.uniform(.006, .15) ** 1.13)
    return x


def seam(x):
    n = round(.9 * RATE)
    t = np.linspace(0, np.pi/2, n)
    return np.r_[x[n:-n], x[-n:] * np.cos(t) + x[:n] * np.sin(t)]


def creak(seconds, f):
    t = timeline(seconds)
    w = 1 + .32*np.sin(5*t) + .23*np.sin(11*t) + air(seconds, 1, 19)*.23
    phase = 2 * np.pi * np.cumsum(w*f) / RATE
    x = sum(np.sin(k*phase)/(k**1.18) for k in [1, 2, 3, 4, 5, 7])
    x *= .25 + .72*np.sin(t*9.8)**4 + .34*air(seconds, 3, 140)
    x += .56 * air(seconds, 144, 1480)
    for i in RNG.uniform(0, seconds, round(31*seconds)):
        add(x, i, thud(f * 1.4, .15), RNG.uniform(.09, .4))
    return norm(gate(x, .09, .16))


def step(kind):
    wood = kind in ('wood','tile')
    wet = kind == 'puddle'
    sec = .51
    t = timeline(sec)
    x = thud(RNG.uniform(91, 145) if wood else RNG.uniform(55, 80), sec)
    add(x, RNG.uniform(.083, .137), thud(RNG.uniform(133, 260), .29), .43)
    x += air(sec, 90, 790) * np.exp(-t/.115)
    x += air(sec, 550, 5300) * np.exp(-((t-.15)/.105)**2) * (.13 if wood else .69)
    if kind == 'tile':
        add(x, .013, thud(460,.21,True),.13)
        add(x, .065, x[:round(.35*RATE)],.23)
    elif wood:
        add(x, .064, creak(.275, RNG.uniform(260, 350)), .19)
    else:
        for a in RNG.uniform(.03, .3, 112 if wet else 39):
            add(x, a, damped(RNG.uniform(750, 2700), .007, .039, -.45), RNG.uniform(.015, .11))
        if wet:
            x += air(sec, 330, 7800) * (1.3*np.exp(-((t-.091)/.055)**2) + .62*np.exp(-((t-.23)/.085)**2))
    return gate(x)


def breath(seconds):
    t = timeline(seconds)
    env = np.sin(np.pi*t/seconds)**1.65
    return gate((air(seconds, 233, 1800)+.39*air(seconds, 540, 760))*env)


def bank():
    yield 'rain_loop', seam(rain())
    yield 'roof_loop', seam(rain(True))
    yield 'rain_indoors_muffled', seam(sosfilt(butter(2,1250,fs=RATE,output='sos'),rain(True)))
    t = timeline(18)
    yield 'wind_loop', seam((air(18, 52, 540) + .21*air(18, 453, 1250)) * (.6+.26*np.sin(.92*t)+.13*np.cos(2.5*t)))
    t = timeline(8.8)
    roll = (air(8.8, 27, 155) + .37*air(8.8, 74, 640)) * np.exp(-t/3.)
    roll *= .86 + .33*np.sin(t*7.) + .49*air(8.8, .25, 6.)
    for at in (0, .11, .37, 1.51, 2.93, 4.23):
        add(roll, at, thud(RNG.uniform(29, 47), 1.8), .35*np.exp(-at*.5))
    yield 'thunder_distant', gate(roll, .046, 1.23)
    t = timeline(.58)
    f = 428 + 134*np.sin(np.pi*t/.45) + air(.58, 15, 98)*61
    phase = np.cumsum(2*np.pi*f/RATE)
    caw = sum(np.sin(phase*k)/np.sqrt(k) for k in range(1, 9))
    yield 'crow_caw', gate(caw * (.83+.16*np.cos(phase/6.)) + air(.58, 640, 4200), .068, .21)
    for kind in ('mud', 'wood', 'puddle', 'tile'):
        for i in range(1, 5):
            yield f'footstep_{kind}_{i:02d}', step(kind)
    yield 'concrete', step('concrete')
    for name, seconds, hz in [('door_creak', 1.75, 235), ('house_groan', 2.82, 85),
                              ('chair_creak', .92, 305), ('gate', 2.41, 157)]:
        x = creak(seconds, hz)
        add(x, .014, thud(198, .42, True), .31)
        yield name, x
    slam = thud(48, 1.54)
    for at, hz in [(.009, 89), (.039, 161), (.1, 115), (.32, 205)]:
        add(slam, at, thud(hz), .55*np.exp(-at*7))
    add(slam, .043, air(1.46, 33, 300)*np.exp(-timeline(1.46)*4), .61)
    yield 'door_slam', slam
    for name, times in [('bolt',[0,.11,.36,.52]), ('switch',[0,.026]),
                        ('rattle',[0,.068,.112,.238]), ('reload',[0,.133,.35])]:
        x = timeline(times[-1]+.28)*0
        for t in times:
            add(x, t, thud(RNG.uniform(310, 913), .23, True), RNG.uniform(.6, 1.))
        yield name, x
    beat = damped(57, .064, .64, .48) + .18*air(.64, 30, 147)*np.exp(-timeline(.64)*9.)
    add(beat, .209, damped(76, .057, .35), .71)
    yield 'heartbeat', gate(beat, .013, .064)
    knock = thud(197, .33)
    yield 'knock', knock
    yield 'drip', damped(1260, .05, .3, -.67) + .34*damped(644, .06, .3)
    yield 'breath', breath(1.85)
    w = np.zeros(4 * RATE)
    inhale = breath(2.74)
    for i in range(7):
        add(w, .04 + i*.173, inhale, .64**i)
    yield 'well_echo', w
    for key, length, freq, count in [('paper',.71,1200,45), ('scratch',1.87,730,67), ('wing',.64,162,3)]:
        x = np.zeros(round(RATE*length))
        for t in RNG.uniform(0, length-.16, count):
            add(x, t, gate(air(.15, freq, freq*4), .016, .11), RNG.uniform(.22, .88))
        yield key, x
    # A replacement tape contains rain and knocks only. Its dialogue remains
    # accessible as text if the supplied performance has been removed.
    tape = .31*rain(True)[:12*RATE]
    for at in (.84, 1.32, 2.01):
        add(tape, at, knock, .3)
    add(tape, 3., breath(3.1), .19)
    add(tape, 8., breath(2.3), .21)
    yield 'cassette', tape
    yield 'well_voice', w * .7 + air(4, 1200, 1600) * .022
    for name in ('eyes', 'bells', 'train', 'record'):
        yield 'clara_'+name, breath(3.5)
    yield 'bird', caw
    yield 'tin_rain', rain(True)[:3*RATE]
    yield 'bell', thud(632, 1.2, True) + .4*damped(622, .45, 1.2)
    yield 'train', roll[:5*RATE]
    yield 'tv_static', seam(air(5,290,9200))
    yield 'radio_loop', seam(air(6,430,3400))
    yield 'tv_switch', thud(203, .72, True) + .21*air(.72,410,6300)
    yield 'drawer', creak(.85,219) + .36*thud(124,.85)
    yield 'breaker', thud(236,.47,True) + .33*thud(69,.47)
    yield 'chair_drag', creak(1.43,95) + .29*air(1.43,116,273)
    yield 'water_drip', damped(1746,.049,.67,-.49) + .35*thud(349,.67,True)
    steps = np.zeros(RATE*7)
    for i in range(11):
        add(steps, .19+i*.57, step('wood'), 1-i*.05)
    yield 'upstairs', steps
    motor = air(8,36,172)*.5
    for i in range(124):
        add(motor, i*.064, thud(RNG.uniform(57,62),.12),.31)
    yield 'generator_loop', seam(motor)
    yield 'generator_start', motor[:4*RATE] * (1-np.exp(-timeline(4)))
    yield from night_bank()


def night_bank():
    """Standalone test foley. Shipped performances live in tools/masters/night."""
    t = timeline(1.12)
    crack = air(1.12, 190, 14700)*np.exp(-t/.026)
    boom = thud(78, 1.12)*1.48 + .67*air(1.12, 35, 327)*np.exp(-t/.16)
    report = np.zeros_like(t)
    for delay, amount in [(0, 1), (.056, .24), (.113, .15), (.226, .09), (.475, .05)]:
        add(report, delay, crack+boom, amount)
    yield "report", report
    mechanism = np.zeros(round(2.14*RATE))
    for delay, pitch, gain in [(.05, 430, .7), (.22, 180, .32), (.72, 312, .93),
                               (.78, 570, .35), (1.04, 197, .8), (1.21, 343, 1)]:
        add(mechanism, delay, thud(pitch, .34, True), gain)
        add(mechanism, delay, gate(air(.109, 1523, 7600), .014, .067), gain*.19)
    yield "rack", mechanism
    yield "eject", mechanism[:round(.41*RATE)].copy()
    for name, duration, base in [("keeper_cry", 4.79, 129), ("hound_cry", 2.82, 184),
                                 ("hound_growl", 3., 61)]:
        t = timeline(duration)
        sweep = 1. - .37*t/duration + .32*np.sin(t*np.pi/duration)
        jitter = np.clip(air(duration, 5., 52.), -1., 1.)
        phase = np.cumsum((sweep + .13*jitter)*base*2.*np.pi/RATE)
        throat = sum(np.sin(k*phase)/k**.92 for k in range(1, 14))
        rasp = air(duration, 212, 3150)*(.48+.16*np.sin(phase*2.))
        cry = (.56*throat+rasp)*(.81+.19*np.sin(t*39.))
        yield name, gate(cry, .125, min(1.47, duration*.43))
    yield "keeper_inhale", breath(1.19)
    wood = np.zeros(round(7.465*RATE))
    for delay, gain in [(.26,.81), (.87,1.), (1.62,.61), (4.81,.38)]:
        add(wood, delay, thud(64, 1.05) + .29*thud(148, 1.05), gain)
        add(wood, delay+.072, thud(52, 1.27), gain*.27)
    add(wood, 5., creak(2.34, 114), .117)
    yield "knock_deep", wood
    pieces = np.zeros(round(3.64*RATE))
    add(pieces, .012, thud(145, .81))
    for i in range(77):
        at = RNG.exponential(.66)
        add(pieces, at, thud(RNG.uniform(437,1533), .29, True), .29*np.exp(-at/2.))
    yield "break_mask", pieces
    # Timing stand-ins for an isolated diagnostic bank. The recorded
    # performances and dialogue shipped with the game remain untouched.
    ring = timeline(2.6)
    ring = np.zeros_like(ring)
    for i in range(17):
        add(ring, .07 + i * .049, thud(1340 + 580 * (i % 2), .45, True), .22)
    yield "line_ring", ring
    yield "line_hook", thud(217, .475, True)
    for key, length in [("line_call", 8.61), ("line_reply", 10.46)]:
        yield key, gate(air(length, 350, 2700), .2, .31) * .06
    yield "token_flick", thud(2317, .163, True)
    yield "token_land", thud(1710, .97, True)
    yield "token_skip", thud(2495, .30, True)
    yield "veil_listen", breath(3.47)
    yield "veil_cry", gate(air(2.84, 73, 2180), .18, 1.1)
    yield "veil_drag", gate(air(2.23, 680, 4490), .13, 1.4)


def field_reels(root, force=False):
    """Mix fourteen 24 kHz PCM masters. Integer deciseconds are sample boundaries."""
    index = ROOT / "reels" / "index.json"
    out = root / "reels"
    out.mkdir(exist_ok=True)
    local_index = out / "index.json"
    if not local_index.exists() or force:
        if index.is_file() and index.resolve() != local_index.resolve():
            shutil.copyfile(index, local_index)
        elif not local_index.is_file():
            local_index.write_text(DEFAULT_CATALOGUE + "\n", encoding="utf-8")
    spec = json.loads(local_index.read_text(encoding="utf-8"))
    parts = spec["library"]
    hz = 24000
    rng = np.random.default_rng(14112006)
    cache = {}

    def source(cue):
        if cue not in cache:
            with wave.open(str(root / (cue + ".wav")), "rb") as stream:
                if stream.getsampwidth() != 2:
                    raise ValueError(f"{cue} must be PCM16")
                x = np.frombuffer(stream.readframes(stream.getnframes()), dtype="<i2")
                x = x.astype(float).reshape(-1, stream.getnchannels()).mean(axis=1)
                raw = resample_poly(x, hz, stream.getframerate())
                cache[cue] = norm(raw)
        return cache[cue]

    def stamp(cue, number):
        count = int(parts[cue]["units"]) * (hz // 10)
        recording = source(cue)
        # The speech stays at recorded pitch. Repeated contacts have distinct takes.
        events = [(cue, .082, 1.)]
        if cue.startswith("footstep"):
            events = [(cue[:-2] + f"{(number+i)%4+1:02d}", .09 + i*.52, 1.-i*.13)
                      for i in range(3)]
        elif cue in ("heartbeat", "drip", "knock", "crow_caw", "chair_creak", "wing"):
            delay = {"heartbeat":.876, "drip":.73, "knock":.409, "crow_caw":.872,
                     "chair_creak":.97, "wing":.77}[cue]
            events = [(cue, .103+delay*i+(.057 if i==2 else 0.), 1.-i*.19)
                      for i in range(3 if cue in ("heartbeat","drip","knock") else 2)]
        x = np.zeros(count)
        for sound, t, level in events:
            recording = source(sound)
            start = int(t*hz)
            n = min(count-start, len(recording))
            if n>0:
                x[start:start+n] += recording[:n]*level
        # The edge ramps keep cutting, reversing and rejoining click-free.
        peak = max(.00001, np.max(np.abs(x)))
        rms = max(.00001, np.sqrt(np.mean(x*x)))
        x = x * min(.116/rms,1.16/peak)
        presence = butter(2, [68, 9520-number*120], 'bandpass', fs=hz, output='sos')
        x = sosfilt(presence,x)
        x = .89*np.tanh(1.34*x)
        noise = rng.normal(0,.0026,len(x))
        x += noise
        if cue in ("thunder_distant", "radio_loop"):
            x[-hz//2:] *= np.cos(np.linspace(0,np.pi/2,hz//2))**2
        k = round(hz*.014)
        x[:k] *= np.linspace(0,1,k)
        x[-k:] *= np.linspace(1,0,k)
        return x

    for number, (key, data) in enumerate(spec["reels"].items()):
        dst = out / (key+".wav")
        if dst.exists() and not force:
            continue
        chunks = [stamp(cue,number) for cue in data["cut"]]
        pcm = (np.clip(np.concatenate(chunks),-.96,.96)*32767).round().astype("<i2")
        with wave.open(str(dst), "wb") as stream:
            stream.setparams((1,2,hz,0,"NONE","NONE"))
            stream.writeframes(pcm.tobytes())
        print(dst, f"{len(pcm)/hz:.1f} s")



def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument('--output', type=Path, default=ROOT)
    cli.add_argument('--force', action='store_true', help='Overwrite test files in a separate directory.')
    args = cli.parse_args()
    if args.force and args.output.resolve() == ROOT.resolve():
        cli.error('Use --output with a separate directory to protect the field recordings.')
    args.output.mkdir(parents=True, exist_ok=True)
    converter = shutil.which('ffmpeg')
    for name, x in bank():
        path = args.output / (name + '.wav')
        ogg = path.with_suffix('.ogg')
        if (path.exists() or ogg.exists()) and not args.force:
            continue
        loop = name.endswith('_loop') or name in ('rain_indoors_muffled','tv_static')
        y = np.int16(norm(x if loop else gate(x, .002, .042))*24500)
        with wave.open(str(path), 'wb') as file:
            file.setparams((1, 2, RATE, 0, 'NONE', 'NONE'))
            file.writeframes(y.astype('<i2').tobytes())
        print(path)
        if loop and converter:
            result = subprocess.run([converter, '-loglevel', 'error', '-y', '-i', str(path),
                                     '-c:a', 'libvorbis', '-q:a', '6', str(ogg)])
            if result.returncode:
                if ogg.exists():
                    ogg.unlink()
                print('Vorbis unavailable. Using WAV loop.')
    field_reels(args.output, args.force)
    print('Audio bank ready in', args.output)


# A single-file download can also rebuild the reel cue sheet in an empty tree.
# An existing project catalogue always takes precedence.
DEFAULT_CATALOGUE = r"""{
  "library": {
    "tin_rain": {
      "units": 37,
      "label": [
        "Tin roof",
        "Chuva no zinco"
      ]
    },
    "water_drip": {
      "units": 21,
      "label": [
        "Dripping pan",
        "Panela"
      ]
    },
    "bell": {
      "units": 41,
      "label": [
        "Bell",
        "Sino"
      ]
    },
    "bird": {
      "units": 35,
      "label": [
        "Sparrow",
        "Pardal"
      ]
    },
    "clara_eyes": {
      "units": 45,
      "label": [
        "Clara",
        "Clara"
      ]
    },
    "clara_bells": {
      "units": 50,
      "label": [
        "Clara",
        "Clara"
      ]
    },
    "clara_train": {
      "units": 45,
      "label": [
        "Clara",
        "Clara"
      ]
    },
    "clara_record": {
      "units": 49,
      "label": [
        "Clara",
        "Clara"
      ]
    },
    "footstep_mud_01": {
      "units": 22,
      "label": [
        "Mud",
        "Barro"
      ]
    },
    "footstep_wood_01": {
      "units": 21,
      "label": [
        "Boards",
        "Tábuas"
      ]
    },
    "footstep_tile_01": {
      "units": 23,
      "label": [
        "Tiles",
        "Piso frio"
      ]
    },
    "footstep_puddle_01": {
      "units": 20,
      "label": [
        "Puddle",
        "Poça"
      ]
    },
    "crow_caw": {
      "units": 18,
      "label": [
        "Crow",
        "Corvo"
      ]
    },
    "switch": {
      "units": 9,
      "label": [
        "Click",
        "Clique"
      ]
    },
    "gate": {
      "units": 30,
      "label": [
        "Gate",
        "Portão"
      ]
    },
    "paper": {
      "units": 16,
      "label": [
        "Page",
        "Página"
      ]
    },
    "train": {
      "units": 60,
      "label": [
        "Train",
        "Trem"
      ]
    },
    "chair_creak": {
      "units": 19,
      "label": [
        "Rocker",
        "Balanço"
      ]
    },
    "chair_drag": {
      "units": 38,
      "label": [
        "Chair",
        "Cadeira"
      ]
    },
    "knock": {
      "units": 15,
      "label": [
        "Knocks",
        "Batidas"
      ]
    },
    "wing": {
      "units": 17,
      "label": [
        "Wings",
        "Asas"
      ]
    },
    "rattle": {
      "units": 17,
      "label": [
        "Latch",
        "Trinco"
      ]
    },
    "door_creak": {
      "units": 25,
      "label": [
        "Door",
        "Porta"
      ]
    },
    "door_slam": {
      "units": 24,
      "label": [
        "Slam",
        "Pancada"
      ]
    },
    "bolt": {
      "units": 17,
      "label": [
        "Bolt",
        "Ferrolho"
      ]
    },
    "drawer": {
      "units": 21,
      "label": [
        "Drawer",
        "Gaveta"
      ]
    },
    "reload": {
      "units": 13,
      "label": [
        "Battery",
        "Pilha"
      ]
    },
    "generator_start": {
      "units": 42,
      "label": [
        "Engine",
        "Motor"
      ]
    },
    "breaker": {
      "units": 18,
      "label": [
        "Breaker",
        "Disjuntor"
      ]
    },
    "radio_loop": {
      "units": 25,
      "label": [
        "Radio",
        "Rádio"
      ]
    },
    "tv_switch": {
      "units": 33,
      "label": [
        "CRT",
        "Tubo de TV"
      ]
    },
    "thunder_distant": {
      "units": 40,
      "label": [
        "Thunder",
        "Trovão"
      ]
    },
    "well_echo": {
      "units": 43,
      "label": [
        "Well",
        "Poço"
      ]
    },
    "breath": {
      "units": 27,
      "label": [
        "Breath",
        "Respiração"
      ]
    },
    "scratch": {
      "units": 28,
      "label": [
        "Scratching",
        "Riscos"
      ]
    },
    "heartbeat": {
      "units": 28,
      "label": [
        "Heartbeat",
        "Coração"
      ]
    },
    "house_groan": {
      "units": 35,
      "label": [
        "Beam",
        "Viga"
      ]
    },
    "concrete": {
      "units": 17,
      "label": [
        "Concrete",
        "Cimento"
      ]
    },
    "drip": {
      "units": 18,
      "label": [
        "Drops",
        "Gotas"
      ]
    }
  },
  "reels": {
    "rain": {
      "style": "splice",
      "cut": [
        "switch",
        "paper",
        "tin_rain",
        "thunder_distant",
        "drip",
        "heartbeat"
      ],
      "clue": [
        "It opens with a click. I opened the book straight after. I counted drops between the thunder and my heartbeat. The roof rattled before the thunder.",
        "A primeira coisa é o clique. Abri o caderno logo depois. Contei gotas entre o trovão e meu coração. A chuva no telhado veio antes do trovão."
      ],
      "reward": [
        "My heart sped up twice. First at the flash, then when a warm hand covered mine. I had forgotten she trembled too.",
        "O coração acelerou duas vezes. Uma quando clareou, outra quando uma mão quente cobriu a minha. Eu tinha esquecido que ela também tremia."
      ]
    },
    "pump": {
      "style": "slide",
      "cut": [
        "concrete",
        "rattle",
        "well_echo",
        "water_drip",
        "knock",
        "switch"
      ],
      "clue": [
        "I switched off last. Just before that I knocked on the pump, with water dripping into the pan. The pan follows the well. I crossed the concrete, released the latch and heard the well.",
        "Desliguei por último. Antes disso bati na bomba, já com a panela pingando. A panela vem logo depois do poço. Vim pelo cimento, soltei o trinco e ouvi o poço."
      ],
      "reward": [
        "The last knock gets an answer. It travels down the pipe and comes back changed. That was how Clara convinced me every well had another one below.",
        "A última batida tem resposta. O som desce pelo tubo e volta diferente. Foi assim que Clara me convenceu de que cada poço tinha outro poço embaixo."
      ]
    },
    "school": {
      "style": "splice",
      "cut": [
        "bell",
        "paper",
        "chair_drag",
        "footstep_tile_01",
        "clara_eyes",
        "bird"
      ],
      "clue": [
        "School ends with the bell. The page turns before the chair moves. Steps on tiles follow the chair. Clara waits for everyone to leave before speaking. The sparrow answers her.",
        "A aula acaba com o sino. A página vira antes da cadeira arrastar. Os passos no piso frio vêm logo após a cadeira. Clara só fala depois que todos saíram. O pardal responde."
      ],
      "reward": [
        "We stayed after school to use the class recorder. Clara rubbed out my name just to write it bigger. Once she wrote the S backwards. I never corrected it.",
        "A gente ficava depois da aula pra usar o gravador da escola. Clara apagava meu nome da etiqueta pra escrever de novo, maior. Uma vez ela virou o S ao contrário e eu nunca mais corrigi."
      ]
    },
    "station": {
      "style": "fold",
      "cut": [
        "footstep_wood_01",
        "gate",
        "bell",
        "train",
        "crow_caw",
        "wing"
      ],
      "clue": [
        "I took the tape from my pocket on the boards. The gate was the second sound. The train follows the bell. The crow waits for the train to leave. Wings come last.",
        "Tirei a fita do bolso nas tábuas. O portão foi a segunda coisa. O trem passa logo depois do sino. O corvo espera o trem ir embora. A última coisa são as asas."
      ],
      "reward": [
        "The platform led to town. The train passed so close I thought it might carry off my shadow if I stood still. Clara always checked the ground.",
        "A plataforma dava na vila. O trem passava tão perto que eu achava que, se ficasse bem quieto, ele levava a minha sombra pra longe. Clara sempre conferia no chão."
      ]
    },
    "camp": {
      "style": "slide",
      "cut": [
        "footstep_mud_01",
        "knock",
        "breath",
        "tin_rain",
        "clara_train",
        "train"
      ],
      "clue": [
        "I arrived through the mud, knocked on the cup and blew on the ember. The train closes the reel, her voice just before it. Clara speaks after the rain on metal.",
        "Cheguei pelo barro. Em seguida bati na caneca e soprei a brasa. O trem encerra a fita e a voz vem colada nele, um instante antes. Clara fala depois da chuva no zinco."
      ],
      "reward": [
        "We covered the campfire with a sheet of tin at dusk. On the way home she made up a tune to the sound of the rain. I could never remember the second part.",
        "No fim da tarde a gente cobriu a fogueira com um pedaço de zinco. Na volta ela inventou uma música com o som da chuva. Nunca consegui lembrar a segunda parte."
      ]
    },
    "glass": {
      "style": "fold",
      "cut": [
        "door_creak",
        "paper",
        "scratch",
        "wing",
        "bird",
        "door_slam"
      ],
      "clue": [
        "A door opens and finally slams. We hung up the page before the scratching at the glass. Wings followed the scratches. The sparrow sang once it was airborne.",
        "Uma porta abre e, no fim, bate. Penduramos a folha de papel antes dos riscos no vidro. Ouvi asas logo após os riscos. O pardal cantou quando já estava no ar."
      ],
      "reward": [
        "There was a paper strip in the box. Two seeds drawn so small I only saw them when I held the paper against my torch.",
        "Encontrei uma tira de papel dentro da caixa. Um desenho de duas sementes, desenhado tão pequeno que só vi quando encostei o papel na lanterna."
      ]
    },
    "bridge": {
      "style": "splice",
      "cut": [
        "footstep_puddle_01",
        "footstep_wood_01",
        "clara_bells",
        "bell",
        "bird",
        "wing"
      ],
      "clue": [
        "A puddle opens it and wings close it. A sparrow sings between the bell and the wings. Clara gives the order before the bell, right after we stepped onto the boards.",
        "Começa na poça, termina com asas. Entre o sino e as asas canta o pardal. Clara dá a ordem antes do sino, logo depois de pisarmos nas tábuas."
      ],
      "reward": [
        "On tape the bridge sounds like the Sunday bell. Clara noticed first. Whenever I said it was late, she invited me to listen to the time.",
        "No gravador a ponte soa como o sino de domingo. Clara foi a primeira a perceber. Toda vez que eu dizia que estava tarde, ela me chamava pra ouvir as horas."
      ]
    },
    "hive": {
      "style": "fold",
      "cut": [
        "switch",
        "breath",
        "heartbeat",
        "wing",
        "crow_caw",
        "footstep_mud_01"
      ],
      "clue": [
        "I pressed the switch and left through the mud. A heartbeat follows a breath. Wings cut off the heartbeat and startle the crow.",
        "Liguei no clique, fui embora pelo barro. O coração vem logo depois da respiração. As asas interrompem o coração e assustam o corvo."
      ],
      "reward": [
        "The box was empty. The hum was coming from my throat. She waited so long for me to admit it that we missed lunch.",
        "A caixa estava vazia. O zumbido vinha da minha garganta. Ela ficou tanto tempo esperando eu admitir que a gente perdeu a hora do almoço."
      ]
    },
    "wreck": {
      "style": "slide",
      "cut": [
        "gate",
        "footstep_mud_01",
        "reload",
        "generator_start",
        "breaker",
        "rattle"
      ],
      "clue": [
        "The gate opens first. The engine starts straight after a new battery. Muddy footsteps come before the battery change. The breaker cuts the engine. The latch is last.",
        "O portão abre primeiro. O motor pega logo depois da pilha nova. Pisei no barro antes de mexer na pilha. O disjuntor corta o motor. A última coisa é o trinco."
      ],
      "reward": [
        "The recording is dated a week before she disappeared. He was still testing machinery in the small hours, timing every start.",
        "A gravação tem a data de uma semana antes do sumiço. Ele ainda testava máquinas na madrugada e anotava cada segundo que o motor levava pra pegar."
      ]
    },
    "beacon": {
      "style": "splice",
      "cut": [
        "switch",
        "radio_loop",
        "thunder_distant",
        "clara_record",
        "knock",
        "paper"
      ],
      "clue": [
        "The first click switches the radio on. Thunder drowns the hiss. The only voice follows it. We knocked on the mic just before the last page turned.",
        "O primeiro clique liga o rádio. Um trovão abafa o chiado. A única fala vem logo depois dele. Antes de virar a página, no fim, batemos no microfone."
      ],
      "reward": [
        "In his hand on the tissue paper inside the box was an instruction to tape over it. Someone used a different pencil to circle the part that had to be spared.",
        "No papel de seda da caixa, a letra dele. “Gravar por cima.” Depois, com outro lápis, alguém circulou o trecho que devia ser poupado."
      ]
    },
    "pier": {
      "style": "fold",
      "cut": [
        "footstep_wood_01",
        "knock",
        "well_echo",
        "breath",
        "drip",
        "footstep_puddle_01"
      ],
      "clue": [
        "From the boards to the puddle. I put an ear to the pipe after the knocks. The well echo came right after those knocks. I held my breath between the echo and the drops.",
        "Da madeira até a poça. Encostei o ouvido no cano depois das batidas. O eco do poço veio logo após as batidas. Segurei a respiração entre o eco e as gotas."
      ],
      "reward": [
        "Two cans and a piece of string would have done. She wanted us to talk under the lake. All afternoon I heard the water trying to pronounce my name.",
        "Duas latas e um barbante teriam bastado. Ela queria conversar comigo debaixo do lago. Durante uma tarde inteira ouvi a água tentando pronunciar meu nome."
      ]
    },
    "mill": {
      "style": "slide",
      "cut": [
        "house_groan",
        "chair_creak",
        "paper",
        "train",
        "bell",
        "switch"
      ],
      "clue": [
        "The beam groaned first and the rocker answered. The page turned right after the rocker. The train whistle precedes the bell. The last click cuts the bell short.",
        "Primeiro a viga rangeu e o balanço respondeu. A página virou logo depois do balanço. O apito do trem precede o sino. O clique final corta o sino."
      ],
      "reward": [
        "Helena noted the window that still got afternoon light. There she showed me how to splice without leaving a trace. My first job was repairing our family Sundays.",
        "Helena anotou a janela em que a luz da tarde ainda chegava. Foi ali que ela me ensinou a colar uma fita sem deixar marca. Meu primeiro emprego foi consertar os domingos da família."
      ]
    },
    "kiln": {
      "style": "fold",
      "cut": [
        "door_creak",
        "concrete",
        "scratch",
        "knock",
        "drawer",
        "bolt"
      ],
      "clue": [
        "I opened the door and stepped onto concrete. The scratching is right before the knocks. The drawer opens after them. The bolt closes everything.",
        "Abri a porta, pisei no cimento. Os riscos aparecem imediatamente antes das batidas. A gaveta abre depois delas. O ferrolho fecha tudo."
      ],
      "reward": [
        "There was green enamel at the back of the drawer. A fingernail left a mark on the lid the size of a daisy’s smallest petal.",
        "No fundo da gaveta havia esmalte verde. A impressão de uma unha ficou na tampa. Tinha o tamanho da menor pétala de uma margarida."
      ]
    },
    "cross": {
      "style": "splice",
      "cut": [
        "bird",
        "bell",
        "tin_rain",
        "train",
        "heartbeat",
        "breath"
      ],
      "clue": [
        "Clara had me reverse the first two sounds of the chapel game. The sparrow opened, followed by the bell. Then came the rain and only then the train. A heartbeat and a breath close the recording, in that order.",
        "Clara me fez inverter os dois primeiros sons da brincadeira da capela. O pardal abriu, seguido do sino. Depois veio a chuva e só então o trem. Um coração e uma respiração encerram a gravação, nessa ordem."
      ],
      "reward": [
        "This is what she wanted to record. The pause after we stopped running, when we could no longer tell whose heart was beating faster.",
        "Era isso que ela queria gravar. O intervalo depois que a gente para de correr, quando já não dá pra saber de quem é o coração batendo mais depressa."
      ]
    }
  }
}"""


if __name__ == '__main__':
    main()
