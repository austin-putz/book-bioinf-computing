#!/usr/bin/env python3
"""check-refs.py: finds cross-references that Pandoc reads as list markers.

Usage, from the book folder (or `make check-refs`):
  python3 tests/check-refs.py
Prints every problem and exits 1 if there is any. No network access.

Inside a list item, a line that starts with `(@sec-x) ` or `@sec-x. ` starts
a numbered example list (Pandoc's `(@label)` marker). The item is cut in
two, and every `@sec-x` in that file renders as a bare number with no link.
Quarto gives no warning. Fix: rewrap so the reference is not first on its
line. The book uses no example lists, so any that Pandoc finds is a mistake.

Code: MIT (LICENSE-CODE).
"""
import glob
import json
import os
import re
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor

MARKER = re.compile(r"^\s+\(?@[\w-]+[.)](\s|$)")


def example_lists(node):
    """Count the numbered example lists in a Pandoc JSON tree."""
    if isinstance(node, list):
        return sum(example_lists(x) for x in node)
    if not isinstance(node, dict):
        return 0
    here = node.get("t") == "OrderedList" and node["c"][0][1]["t"] == "Example"
    return here + sum(example_lists(x) for x in node.values())


def check(path):
    """Return (path, number of example lists) for one file."""
    # --quiet: Pandoc alone warns about Quarto's {ojs} cells; harmless here.
    # Pandoc writes to a file: `quarto pandoc` sometimes garbles large
    # output sent through a pipe (seen with Quarto 1.9.37).
    with tempfile.TemporaryDirectory() as tmp:
        out = os.path.join(tmp, "doc.json")
        subprocess.run(
            ["quarto", "pandoc", "--quiet", "-f", "markdown", "-t", "json",
             "-o", out, path],
            check=True,
        )
        with open(out, encoding="utf-8") as fh:
            return path, example_lists(json.load(fh)["blocks"])


if not os.path.exists("_quarto.yml"):
    sys.exit("Run from the book folder (_quarto.yml not found).")
files = sorted(
    glob.glob("*.qmd") + glob.glob("chapters/*.qmd")
    + glob.glob("appendices/*.qmd") + glob.glob("appendices/_tools/*.md")
)
with ThreadPoolExecutor(4) as pool:
    bad = [(p, n) for p, n in pool.map(check, files) if n]
for path, n in bad:
    print(f"{path}: {n} cross-reference(s) read as a list marker; likely lines:")
    with open(path, encoding="utf-8") as fh:
        for i, line in enumerate(fh, 1):
            if MARKER.match(line):
                print(f"  {i}: {line.strip()}")
if bad:
    sys.exit(1)
print(f"Cross-references OK: {len(files)} files, none read as a list marker.")
