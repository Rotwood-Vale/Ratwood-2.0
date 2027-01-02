"""Move pre-map-namespace housing saves into one registry. Stop the server first."""

import argparse
import re
from pathlib import Path

SCOPED = re.compile(r"^(rockhill|dun_world|roguetest|map-[a-f0-9]{32})--")
DEFAULT_ROOT = Path(__file__).resolve().parents[1] / "modular_experimental/data/housing"


def migration_plan(root, scope):
    files = []
    for folder in ("records", "properties", "documents", "safes"):
        files.extend(p for p in (root / folder).glob("*")
                     if p.is_file() and p.suffix in (".json", ".dmm", ".tmp"))
    files.extend(p for p in root.glob("*") if p.is_file() and
                 re.fullmatch(r"(?:(?:rockhill|dun_world|roguetest|map-[a-f0-9]{32})--)?treasury\.json(?:\.backup\.tmp|\.tmp)?", p.name))
    prefix = scope + "--"
    if any(p.name.startswith(prefix) for p in files):
        raise ValueError(f"{scope} already has saves. Refusing to merge registries.")
    return [(p, p.with_name(prefix + p.name)) for p in sorted(files)
            if not SCOPED.match(p.name)]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("scope", choices=("rockhill", "dun_world", "roguetest"))
    parser.add_argument("--root", type=Path, default=DEFAULT_ROOT)
    parser.add_argument("--apply", action="store_true", help="Move files instead of previewing")
    args = parser.parse_args()
    if not args.root.is_dir():
        parser.error(f"Housing directory not found: {args.root}")
    try:
        moves = migration_plan(args.root, args.scope)
    except ValueError as error:
        parser.error(str(error))
    for src, dst in moves:
        print(f"{src.relative_to(args.root)} -> {dst.relative_to(args.root)}")
    if not args.apply:
        print(f"Preview: {len(moves)} file(s). Back up the directory and use --apply to move them.")
        return
    completed = []
    try:
        for src, dst in moves:
            if dst.exists():
                raise FileExistsError(dst)
            src.rename(dst)
            completed.append((src, dst))
    except OSError:
        for src, dst in reversed(completed):
            dst.rename(src)
        raise
    print(f"Moved {len(completed)} file(s) to {args.scope}.")


if __name__ == "__main__":
    main()
