"""Generate deterministic Crystal Edition chapters, including playable solutions."""

import json
import random
from pathlib import Path

ASSETS = Path(__file__).resolve().parents[1] / "assets" / "campaign"
GRID = {(x, y) for y in range(8) for x in range(8)}
CHAPTERS = (
    (("Galerie szafiru", "Sapphire Galleries"), ("Szafirowy tunel", "Sapphire passage")),
    (("Prąd ametystu", "Amethyst Current"), ("Splot ametystu", "Amethyst crossing")),
    (("Złota kuźnia", "Golden Foundry"), ("Próba kuźni", "Foundry trial")),
    (("Serce pryzmatu", "Prism Heart"), ("Komnata pryzmatu", "Prism chamber")),
)
PIECES = (
    ((0, 0), (1, 0)),
    ((0, 0), (1, 0), (2, 0)),
    ((0, 0), (0, 1), (1, 1)),
    ((0, 0), (1, 0), (0, 1), (1, 1)),
    ((0, 0), (0, 1), (0, 2), (1, 2)),
    ((0, 0), (1, 0), (2, 0), (1, 1)),
    ((0, 0), (1, 0), (1, 1), (2, 1)),
    ((0, 0), (1, 0), (2, 0), (0, 1), (1, 1), (2, 1)),
)

def orientations():
    shapes = set()
    for piece in PIECES:
        for _ in range(4):
            shapes.add(tuple(sorted(piece)))
            height = max(y for _, y in piece) + 1
            piece = tuple((height - 1 - y, x) for x, y in piece)
    return sorted(shapes)

SHAPES = orientations()
PLACEMENTS = [
    (shape, (x, y), {(x + dx, y + dy) for dx, dy in shape})
    for shape in SHAPES
    for y in range(8 - max(dy for _, dy in shape))
    for x in range(8 - max(dx for dx, _ in shape))
]

def target_lines(chapter, ordinal, rng):
    first = rng.randrange(1, 6)
    if chapter == 2:
        second = rng.choice([line for line in range(8) if abs(first-line) >= 2])
        return ([], [first, second]) if ordinal % 2 else ([first, second], [])
    if chapter == 3:
        return [first], [rng.randrange(8)]
    if chapter == 4:
        return ([], [first, first + 1]) if ordinal % 2 else ([first, first + 1], [])
    return [first, first + 1], [rng.randrange(1, 7)]

def line_cells(rows, columns):
    return [{(x, y) for x in range(8)} for y in rows] + [
        {(x, y) for y in range(8)} for x in columns
    ]

def level(chapter, ordinal):
    identifier = (chapter - 1) * 10 + ordinal
    rng = random.Random(2026 * 100 + identifier)
    steps = chapter + int(ordinal >= 6)
    for _ in range(500):
        rows, columns = target_lines(chapter, ordinal, rng)
        lines = line_cells(rows, columns)
        work = set().union(*lines)
        candidates = [move for move in PLACEMENTS if move[2] & work]
        if chapter in (3, 5):
            corner = (columns[0], rows[0])
            finishes = [move for move in candidates if corner in move[2] and all(line & move[2] for line in lines)]
        elif chapter == 4:
            finishes = [move for move in candidates if all(line & move[2] for line in lines)]
        else:
            finishes = candidates
        if not finishes:
            continue
        final = rng.choice(finishes)
        used = set(final[2])
        plan = []
        for _ in range(steps - 1):
            fitting = [move for move in candidates if not used & move[2] and len(move[2] & work) >= 2]
            if not fitting:
                break
            move = rng.choice(fitting)
            used |= move[2]
            plan.append(move)
        if len(plan) != steps - 1:
            continue
        plan.append(final)
        initial = work - used
        if any(len(initial & line) < 3 or len(initial & line) > 7 for line in lines):
            continue
        scenery = sorted(GRID - work - used)
        initial |= set(rng.sample(scenery, min(len(scenery), 4 + chapter + ordinal % 4)))
        marks = rng.sample(sorted(initial & work), (chapter - 2) + int(ordinal % 3 == 0))
        goals = {}
        if rows:
            goals["rows"] = len(rows)
        if columns:
            goals["columns"] = len(columns)
        if marks:
            goals["markers"] = len(marks)
        if chapter >= 4:
            goals["doubles"] = 1

        # Replay against standard simultaneous clearing before emitting the board.
        filled = set(initial)
        remaining = set(marks)
        counts = dict.fromkeys(("rows", "columns", "markers", "doubles"), 0)
        won_at = 0
        for index, (_, _, cells) in enumerate(plan, 1):
            if cells & filled:
                break
            filled |= cells
            cleared_rows = [y for y in range(8) if all((x, y) in filled for x in range(8))]
            cleared_columns = [x for x in range(8) if all((x, y) in filled for y in range(8))]
            cleared_lines = set().union(*line_cells(cleared_rows, cleared_columns))
            counts["rows"] += len(cleared_rows)
            counts["columns"] += len(cleared_columns)
            counts["doubles"] += int(len(cleared_rows) + len(cleared_columns) >= 2)
            counts["markers"] += len(remaining & cleared_lines)
            remaining -= cleared_lines
            filled -= cleared_lines
            if all(counts[key] >= minimum for key, minimum in goals.items()):
                won_at = index
                break
        if won_at != steps:
            continue

        pieces = [shape for shape, _, _ in plan]
        if len(pieces) % 3:
            pieces.extend(rng.choice(SHAPES) for _ in range(3 - len(pieces) % 3))
        names = CHAPTERS[chapter - 2][1]
        return {
            "id": identifier,
            "title": {"pl": f"{names[0]} {ordinal}", "en": f"{names[1]} {ordinal}"},
            "hint": {
                "pl": "Zaplanuj ruchy całej tacki. Nie każda figura domyka linię.",
                "en": "Plan the whole tray. Some pieces are for preparing a line.",
            },
            "goals": goals,
            "move_limit": steps + 1 + (ordinal <= 5),
            "initial": [[1 + (x // 2 + y // 2 + chapter) % 5 if (x, y) in initial else 0 for x in range(8)] for y in range(8)],
            "markers": marks,
            "pieces": pieces,
            "solution": [{"slot": i % 3, "at": at} for i, (_, at, _) in enumerate(plan)],
        }
    raise RuntimeError(f"No valid puzzle sampled for level {identifier}")

def main():
    for chapter, (names, _) in enumerate(CHAPTERS, 2):
        levels = [level(chapter, ordinal) for ordinal in range(1, 11)]
        path = ASSETS / f"chapter_{chapter:02}.json"
        data = {"chapter": chapter, "title": dict(zip(("pl", "en"), names)), "levels": levels}
        path.write_text(json.dumps(data, ensure_ascii=False, separators=(",", ":")) + "\n")

if __name__ == "__main__":
    main()
