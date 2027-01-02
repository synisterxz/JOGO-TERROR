#!/usr/bin/env python3
"""Check an unsigned Godot 4.8 Windows export against the local source tree.

Run python tools/verify_release.py path/to/Ecos.exe from a checkout. Checks the
uncompressed PCK v4 profile used by the Windows Desktop preset. All reads are
local. The built-in entry checksums detect accidental corruption, not origin.
"""
import argparse
from collections import Counter
import hashlib
from pathlib import Path, PurePosixPath
import struct

ROOT = Path(__file__).resolve().parents[1]
U32 = struct.Struct("<I")
TAIL = struct.Struct("<Q4s")
HEADER = struct.Struct("<4s5I2Q")
ENTRY = struct.Struct("<QQ16sI")


def require(value, message):
    if not value:
        raise ValueError(message)


def take(stream, struct_type):
    raw = stream.read(struct_type.size)
    require(len(raw) == struct_type.size, "Unexpected end of file")
    return struct_type.unpack(raw)


def read_index(stream, start, base, index, end):
    stream.seek(start + index)
    (count,) = take(stream, U32)
    require(0 < count < 1000000, "Invalid file count")
    files = {}
    for _ in range(count):
        (width,) = take(stream, U32)
        require(0 < width <= 16384 and width % 4 == 0, "Invalid resource name length")
        name = stream.read(width).rstrip(b"\0").decode("utf-8")
        path = PurePosixPath(name)
        require(name and name not in files, f"Empty or duplicate entry {name}")
        require(not path.is_absolute() and ".." not in path.parts, f"Invalid path {name}")
        offset, size, checksum, flags = take(stream, ENTRY)
        require(flags == 0 and base + offset + size <= index, f"Invalid extent for {name}")
        files[name] = (start + base + offset, size, checksum)
    require(stream.tell() <= end, "Directory extends past PCK")
    return files


def inspect(exe):
    with exe.open("rb") as f:
        require(f.read(2) == b"MZ", "Expected a Windows executable")
        f.seek(0x3C)
        (header,) = take(f, U32)
        f.seek(header)
        require(f.read(6) == b"PE\0\0\x64\x86", "Expected Windows x86-64")
        end = f.seek(-TAIL.size, 2)
        length, magic = take(f, TAIL)
        start = end - length
        require(magic == b"GDPC" and start > header, "Missing embedded PCK")
        f.seek(start)
        signature, revision, major, minor, patch, flags, base, index = take(f, HEADER)
        require((signature, revision, major, minor, flags) == (magic, 4, 4, 8, 2),
                "Expected the Godot 4.8 unsigned, unencrypted export profile")
        require(HEADER.size <= base <= index < length, "Invalid data or index offset")
        files = read_index(f, start, base, index, end)
        for name, (pos, size, checksum) in sorted(files.items(), key=lambda pair: pair[1][0]):
            f.seek(pos)
            # PCK v4 stores this 16-byte checksum for every contained file.
            check = hashlib.md5(usedforsecurity=False)
            while size:
                block = f.read(min(size, 1 << 20))
                require(block, f"Truncated {name}")
                check.update(block)
                size -= len(block)
            require(check.digest() == checksum, f"Corrupt resource {name}")
    print(f"Godot {major}.{minor}.{patch} | {len(files)} embedded files checked")
    return set(files)


def check_project(files):
    missing = []
    counts = Counter()
    groups = {
        "scenes": ("scenes/*.tscn", ".remap"),
        "scripts": ("scripts/*.gd", "c"),
        "shaders": ("shaders/*.gdshader", ""),
        "meshes and scene data": ("assets/act/**/*.res", ""),
        "first-person models": ("assets/models/*.glb", ".import"),
        "night materials": ("assets/night/*.png", ".import"),
        "sounds": ("assets/audio/**/*.wav", ".import"),
        "ambient loops": ("assets/audio/**/*.ogg", ".import"),
        "music": ("assets/music/*.ogg", ".import"),
        "fonts": ("assets/fonts/*", ".import"),
    }
    for group, (pattern, suffix) in groups.items():
        for source in ROOT.glob(pattern):
            if group == "fonts" and source.suffix not in {".ttf", ".woff2"}:
                continue
            name = source.relative_to(ROOT).as_posix()
            counts[group] += 1
            if name + suffix not in files:
                missing.append(name)
    for source in (ROOT / "assets").rglob("*"):
        if not source.is_file() or source.suffix not in {".res", ".import"}:
            continue
        name = source.relative_to(ROOT).as_posix()
        # The source sheet is sliced into individual prints before export.
        if name != "assets/art/estampas.png.import" and name not in files and name not in missing:
            missing.append(name)
    for key in ("project.binary", "assets/audio/reels/index.json",
                "assets/art/chegada.webp.import", "assets/art/chegada-vertical.webp.import"):
        if key not in files:
            missing.append(key)
    require(not missing, f"Missing exported resources {missing}")
    require(not any(p.startswith(("tests/", "tools/", ".git/")) for p in files),
            "Development files found in game")
    print(" | ".join(f"{v} {k}" for k, v in counts.items()))


def main():
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("exe", type=Path)
    game = cli.parse_args().exe
    check_project(inspect(game))
    digest = hashlib.sha256()
    with game.open("rb") as stream:
        for block in iter(lambda: stream.read(1 << 20), b""):
            digest.update(block)
    print(f"{digest.hexdigest()}  {game.name}")


if __name__ == "__main__":
    main()
