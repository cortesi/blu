#!/usr/bin/env python3
"""Compares the type checker with Ruau's saved answers, and keeps the list of cases that don't agree yet.

    blu/corpus/pending.py            run every case, say how many agree, and what changed since the list
    blu/corpus/pending.py TOPIC...   only these topics
    blu/corpus/pending.py --update   also write the list
    blu/corpus/pending.py --accept [TOPIC or TOPIC/NAME]...
                                 write blu's own answers, and show how they change

`blu/corpus/types/pending.txt` has a line for each case that doesn't agree: `errors` if blu reports something else, `types`
if only the type of an expression differs. The tests hold every other case to Ruau's answers. A new one goes under "Not
looked at yet".

`blu/corpus/types/different.txt` has the cases where blu differs on purpose, because Ruau is wrong. Move a case there by hand,
after reading it. Its heading is the start of an entry under "Different on purpose" in `docs/design.md`.

A wrong answer goes under "Ruau is right" in `pending.txt`, with a few words on what's wrong if that isn't plain. Once
blu gets that right, its answer can still differ from Ruau's: read it again then.

Such a case also needs an answer of its own, `NAME.luau.checked`, beside Ruau's `NAME.luau.types`. The tests hold blu to that
one, to the letter. After a change that alters some of them, a plain run shows how. Read that, and `--accept` it if it's right.
Without names, `--accept` writes each answer that has a file already, and those that `different.txt` lacks. With names, it also gives other
cases an answer of their own, except those in `pending.txt`: a wrong answer isn't worth keeping. Once a case has its own answer,
Ruau's file is only there to compare with, and may go.
"""

import difflib
import subprocess
import sys
from collections import Counter
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
LIST = HERE / "types" / "pending.txt"
DIFFERENT = HERE / "types" / "different.txt"
DESIGN = ROOT / "docs" / "design.md"
RUNNER = ROOT / ".blood" / "list"
SECONDS = 5


NEW = "# Not looked at yet"
TYPES = "# Only types differ"


def read_list() -> dict[str, tuple[Path, str, str]]:
    """Each case's file, word and heading."""
    out: dict[str, tuple[Path, str, str]] = {}
    for path in (LIST, DIFFERENT):
        heading = NEW
        for line in path.read_text().splitlines():
            if line.startswith("#"):
                heading = line
            elif line:
                word, name = line.split(" ")
                out[name] = (path, word, heading)
    return out


def write_list(cases: dict[str, tuple[Path, str, str]]) -> None:
    for path in (LIST, DIFFERENT):
        groups: dict[str, list[str]] = {}
        for name, (where, word, heading) in cases.items():
            if where == path:
                groups.setdefault(heading, []).append(f"{word} {name}\n")
        order = sorted(groups, key=lambda h: (h == TYPES, h == NEW, h))
        path.write_text("\n".join(h + "\n" + "".join(sorted(groups[h])) for h in order))


def undocumented() -> list[str]:
    """The headings of deliberate differences that the design doesn't explain."""
    design = DESIGN.read_text()
    headings = [line[2:] for line in DIFFERENT.read_text().splitlines() if line.startswith("# ")]
    return [h for h in headings if f"- **{h}**" not in design]


def argument(stem: str) -> str:
    """How the runner wants a case: a saved answer, or a folder of modules."""
    if (ROOT / stem).is_dir():
        return f"{stem}/"
    return f"{stem}.luau.types" if (ROOT / f"{stem}.luau.types").exists() else f"{stem}.luau.checked"


def answers(stem: str, kind: str) -> list[Path]:
    """The files with the saved answers of a case, one for each module."""
    folder = ROOT / stem
    return sorted(folder.rglob(f"*.luau.{kind}")) if folder.is_dir() else [p for p in [ROOT / f"{stem}.luau.{kind}"] if p.exists()]


def own_answers(stems: list[str]) -> dict[Path, str]:
    """What blu says of these cases now, by the file that holds it."""
    if not stems:
        return {}
    done = subprocess.run([RUNNER, "--checked", *map(argument, stems)], cwd=ROOT, capture_output=True, text=True, check=True)
    parts = [part.split("\n", 1) for part in ("\n" + done.stdout).split("\n== ")[1:]]
    return {ROOT / path: text.rstrip("\n") + "\n" for path, text in parts}


def compare_own(stems: list[str], accept: bool) -> None:
    """Shows how blu's own answers differ from the saved ones, and writes them if that's wanted."""
    changed = 0
    for path, now in own_answers(stems).items():
        before = path.read_text() if path.exists() else ""
        if now == before:
            continue
        changed += 1
        name = str(path.relative_to(ROOT))
        if before:
            print("".join(difflib.unified_diff(before.splitlines(True), now.splitlines(True), name, "blu now", n=0)), end="")
        else:
            print(f"new: {name}\n" + now[now.index("errors\n") : now.index("types\n")], end="")
        if accept:
            path.write_text(now)
    if changed:
        print(f"own answers: {changed} {'written' if accept else 'changed. If they are right, run blu/corpus/pending.py --accept'}")


def accept(names: list[str], stems: list[str]) -> None:
    listed = read_list()
    case = lambda stem: stem.removeprefix("blu/corpus/types/")
    pending = {name for name, (path, _, _) in listed.items() if path == LIST}
    if names:
        chosen = [s for s in stems if case(s) in names or case(s).split("/")[0] in names]
        for name in names:
            if not any(name in (case(s), case(s).split("/")[0]) for s in chosen):
                sys.exit(f"no such case or topic: {name}")
    else:
        chosen = [s for s in stems if s in owned(stems, listed)]
    for s in chosen:
        if case(s) in pending:
            print(f"left out, because pending.txt has it: {case(s)}")
    compare_own([s for s in chosen if case(s) not in pending], True)
    subprocess.run([HERE / "embed.py"], check=True)


def owned(stems: list[str], listed: dict[str, tuple[Path, str, str]]) -> set[str]:
    """The cases that have, or need, an answer of their own."""
    return {s for s in stems if answers(s, "checked") or listed.get(s.removeprefix("blu/corpus/types/"), (LIST,))[0] == DIFFERENT}


def level(stem: str) -> str:
    try:
        done = subprocess.run([RUNNER, "--types", argument(stem)], cwd=ROOT, capture_output=True, text=True, timeout=SECONDS)
    except subprocess.TimeoutExpired:
        return "slow"
    word = done.stdout.split(" ")[0]
    return word if word in ("ok", "types", "errors") else "crash"


def levels(stems: list[str]) -> dict[str, str]:
    """Checks a group in one process. If something in it crashes or takes too long, checks each alone."""
    try:
        done = subprocess.run([RUNNER, "--types", *map(argument, stems)], cwd=ROOT, capture_output=True, text=True, timeout=SECONDS)
        words = [line.split(" ")[0] for line in done.stdout.splitlines()]
        if done.returncode == 0 and len(words) == len(stems):
            return dict(zip(stems, words))
    except subprocess.TimeoutExpired:
        pass
    return {s: level(s) for s in stems}


def main() -> None:
    topics = [a for a in sys.argv[1:] if not a.startswith("--")]
    subprocess.run([HERE / "embed.py"], check=True)
    subprocess.run([Path.home() / ".blood/bin/blood", "build", "blu.corpus.main", "-o", RUNNER], cwd=ROOT, check=True, stdout=subprocess.DEVNULL)
    files = [p for kind in ("types", "checked") for p in (HERE / "types").glob(f"*/*.luau.{kind}")]
    stems = sorted({str(p.with_suffix("").with_suffix("").relative_to(ROOT)) for p in files})
    stems += sorted(str(p.relative_to(ROOT)) for p in (HERE / "types" / "modules").glob("*") if p.is_dir())
    if "--accept" in sys.argv:
        accept(topics, stems)
        return
    stems = [s for s in stems if not topics or s.split("/")[3] in topics]
    compare_own(sorted(owned(stems, read_list())), False)
    stems = [s for s in stems if answers(s, "types")]
    groups = [stems[i : i + 60] for i in range(0, len(stems), 60)]
    with ThreadPoolExecutor(6) as pool:
        found = {stem: word for words in pool.map(levels, groups) for stem, word in words.items()}
    before = read_list()
    rank = ["ok", "types", "errors", "crash", "slow"]
    by_topic: dict[str, Counter] = {}
    for stem, now in found.items():
        by_topic.setdefault(stem.split("/")[3], Counter())[now] += 1
        name = stem.removeprefix("blu/corpus/types/")
        if LIST.exists() and rank.index(now) > rank.index(before.get(name, (LIST, "ok", ""))[1]):
            print(f"worse: {name}: {before.get(name, (LIST, 'ok', ''))[1]} -> {now}")
    for topic, c in sorted(by_topic.items()):
        print(f"{topic:28}" + "  ".join(f"{w} {c[w]:4}" for w in rank if c[w]))
    total = Counter(found.values())
    print("all: " + ", ".join(f"{total[w]} {w}" for w in rank if total[w]))
    for name, (path, _, _) in before.items():
        if path == LIST and answers(f"blu/corpus/types/{name}", "checked"):
            print(f"a wrong answer is kept as blu's own: {name}")
    for heading in undocumented():
        print(f"not in the design: {heading}")
    if "--update" in sys.argv:
        for stem, now in found.items():
            name = stem.removeprefix("blu/corpus/types/")
            path, _, heading = before.pop(name, (LIST, "ok", NEW))
            if now != "ok":
                before[name] = (path, now, heading if path == DIFFERENT else TYPES if now == "types" else NEW if heading == TYPES else heading)
        write_list(before)
        subprocess.run([HERE / "embed.py"], check=True)


if __name__ == "__main__":
    main()
