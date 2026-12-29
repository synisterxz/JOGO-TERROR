"""Create a compressed, self-contained recipe for our Windows releases.

Each copy operation contains one offset per supported source. The writer only
uses bytes that are present verbatim in every source, and includes all the
SHA-256 digests for file identification and verification.
"""
import argparse
from contextlib import ExitStack
import hashlib
import mmap
from pathlib import Path
import re
import struct
import zlib

MAGIC = b"ECOS12D2"
MARK = re.compile(rb"[\x18\x37\x5D\xA3\xBC\xD1\xE6\xFE][\x07\x27\x47\x67\x87\xa7\xc7\xe7]|\xc3[\x11\x51\x91\xd1]")
MAX = 131072


def blocks(data):
    """Split at content-dependent boundaries, so moving an asset is cheap."""
    cursor = 0
    for cut in MARK.finditer(data):
        pos = cut.start()
        if pos - cursor < 256:
            continue
        while pos - cursor > MAX:
            yield cursor, data[cursor:cursor + MAX]
            cursor += MAX
        yield cursor, data[cursor:pos]
        cursor = pos
    while cursor < len(data):
        yield cursor, data[cursor:cursor + MAX]
        cursor += MAX


def digest(data):
    return hashlib.sha256(data).digest()


def operations(sources, new):
    indices = [{digest(data): start for start, data in blocks(old)} for old in sources]
    base = None
    count = 0
    offsets = struct.Struct("<" + "I" * (len(sources) + 1))
    for pos, data in blocks(new):
        key = digest(data)
        addresses = tuple(index.get(key) for index in indices)
        if None in addresses:
            addresses = None
        else:
            for old, addr in zip(sources, addresses):
                if old[addr:addr + len(data)] != data:
                    raise ValueError("Source block mismatch")
        if base is not None and addresses == tuple(start + count for start in base) and count + len(data) < 1 << 29:
            count += len(data)
            continue
        if base is not None:
            yield offsets.pack(count, *base)
        base, count = addresses, len(data)
        if addresses is None:
            assert data == new[pos:pos + count]
            yield struct.pack("<I", 0x80000000 | count) + data
    if base is not None:
        yield offsets.pack(count, *base)
    yield bytes(4)


def build(old_paths, new_path, out):
    if not 1 <= len(old_paths) <= 8:
        raise ValueError("Choose one to eight previous Windows builds")
    with ExitStack() as files:
        def windows(path):
            if not path.is_file() or not 80 < path.stat().st_size < 1 << 31:
                raise ValueError(f"Use Windows exports smaller than 2 GiB: {path}")
            if path.resolve() == out.resolve():
                raise ValueError("Choose a separate output file")
            fp = files.enter_context(path.open("rb"))
            data = files.enter_context(mmap.mmap(fp.fileno(), 0, access=mmap.ACCESS_READ))
            if data[:2] != b"MZ":
                raise ValueError(f"Expected a Windows executable: {path}")
            return data

        sources = [windows(path) for path in old_paths]
        new = windows(new_path)
        header = struct.pack("<8sII32s", MAGIC, len(sources), len(new), digest(new))
        for old in sources:
            header += struct.pack("<I32s", len(old), digest(old))
        encoder = zlib.compressobj(9)
        copied = fresh = 0
        with out.open("xb") as target:
            target.write(header)
            for op in operations(sources, new):
                length = struct.unpack_from("<I", op)[0]
                if length >> 31:
                    fresh += length & 0x7fffffff
                else:
                    copied += length
                target.write(encoder.compress(op))
            target.write(encoder.flush())
        assert copied + fresh == len(new)
        print(f"Reused {copied:,} bytes. Added {fresh:,}. Patch {out.stat().st_size:,}.")


if __name__ == "__main__":
    cli = argparse.ArgumentParser(description=__doc__)
    cli.add_argument("old", type=Path, nargs="+", help="One or more original Windows .exe files")
    cli.add_argument("new", type=Path, help="New game executable")
    cli.add_argument("output", type=Path, help="New recipe, usually ecos.delta")
    opts = cli.parse_args()
    build(opts.old, opts.new, opts.output)
