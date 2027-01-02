"""Compare complete RenderCensus runs for the same scene, never FPS.

Pass reference, full-detail and automatic output directories, in that order.
Counters need only Python 3.9+. The optional pixel check needs Pillow.
"""
import argparse
import json
from pathlib import Path

OUTDOOR = ("road", "back", "woods", "porch")
INDOOR = ("hall", "study", "kitchen", "mirror", "landing", "balcony", "piano")
POSES = OUTDOOR + INDOOR


def read_run(path):
    report = json.loads((path / "work.json").read_text(encoding="utf-8"))
    if not isinstance(report, dict) or set(report) != set(POSES):
        raise ValueError(f"{path} precisa de uma tomada por posição, use 'all'")
    for name in POSES:
        row = report[name]
        for layer in ("view", "shadow"):
            counts = row.get(layer) if isinstance(row, dict) else None
            if (not isinstance(counts, list) or len(counts) != 3
                    or any(type(x) is not int or x < 0 for x in counts)
                    or (layer == "view" and min(counts) == 0)):
                raise ValueError(f"Contagem inválida em {path} / {name} / {layer}")
    return report


def percentage(before, after):
    return f"{100 * (after / before - 1):+.2f}%" if before else "n/d"


def totals(runs, labels):
    for layer in ("view", "shadow"):
        for index, unit in ((2, "chamadas"), (1, "primitivas")):
            # Godot 4.8 Forward+ may count a MultiMesh with index LOD
            # as a single instance. Omit this particular data point.
            sample = runs if index == 2 else runs[:2]
            values = [sum(r[p][layer][index] for p in labels) for r in sample]
            delta = percentage(values[0], values[-1])
            fields = [str(n) for n in values]
            if len(fields) == 2:
                fields.append("n/d")
            print(f"{layer:6} {unit:10} {fields[0]:>12} {fields[1]:>12} "
                  f"{fields[2]:>12} {delta:>9}")


def compare_images(paths, expected=None):
    from PIL import Image, ImageChops

    print("posição        erro médio   pico   pixels com |diferença| > 6")
    error_sum = pixels = above = peak = 0
    for key in POSES:
        with Image.open(paths[0] / (key + ".png")) as a, Image.open(paths[1] / (key + ".png")) as b:
            if expected is None:
                expected = a.size
            if a.size != expected or b.size != expected:
                raise ValueError(f"Resoluções diferentes em {key}, esperado {expected}")
            diff = ImageChops.difference(a.convert("RGB"), b.convert("RGB"))
        red, green, blue = diff.split()
        highest = ImageChops.lighter(red, ImageChops.lighter(green, blue))
        extreme = highest.getextrema()[1]
        total = sum((idx % 256) * count for idx, count in enumerate(diff.histogram()))
        count = sum(highest.histogram()[7:])
        n = expected[0] * expected[1]
        print(f"{key:12} {total / (3 * n):12.6f} {extreme:6d} {count:15d}")
        pixels += n
        error_sum += total
        above += count
        peak = max(peak, extreme)
    print(f"{'total':12} {error_sum / (3 * pixels):12.6f} {peak:6d} {above:15d} / {pixels}")
    return expected


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    for name in ("reference", "maximum", "automatic"):
        parser.add_argument(name, type=Path)
    parser.add_argument("--images", action="store_true",
                        help="compare all RGB screenshots in each pair of consecutive folders")
    args = parser.parse_args()
    paths = (args.reference, args.maximum, args.automatic)
    if len({p.resolve() for p in paths}) != 3:
        parser.error("Escolha três pastas diferentes")
    try:
        runs = [read_run(p) for p in paths]
        for group, labels in (("Exterior", OUTDOOR), ("Casa", INDOOR), ("Total", POSES)):
            print(f"\n{group:16}   referência       máximo   automático  variação")
            totals(runs, labels)
        print("\nVariação em relação à referência. Primitivas usam Máximo.")
        if args.images:
            print("\nReferência e Máximo")
            size = compare_images(paths[:2])
            print("\nMáximo e Automático")
            compare_images(paths[1:], size)
    except ImportError:
        parser.error("Instale Pillow para comparar as capturas ou omita --images")
    except (ValueError, OSError) as error:
        parser.error(str(error))


if __name__ == "__main__":
    main()
