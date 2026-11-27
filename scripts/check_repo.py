#!/usr/bin/env python3
"""Offline checks: no PDK/foundry names, LF endings, Markdown links, ahdl_include
paths, Python syntax and analyzer `--help`."""

from __future__ import annotations

import pathlib
import py_compile
import re
import subprocess
import sys
import tempfile

ROOT = pathlib.Path(__file__).resolve().parent.parent

LEAK_RE = re.compile(
    r"tsmc|gf22|fdx|globalfoundries|gpdk|nmos1v|pmos1v|28nm|28 nm|22nm|22 nm|nch_|pch_|"
    r"_mac\b|crn28|hpc\+|slvt|ulvt|ehvt|/home/|/usr/pack|nesthorn",
    re.IGNORECASE,
)


def main() -> int:
    errors: list[str] = []
    files = sorted(
        p for p in ROOT.rglob("*")
        if p.is_file() and ".git" not in p.parts and "__pycache__" not in p.parts
        and "out" not in p.relative_to(ROOT).parts
    )
    for p in files:
        rel = p.relative_to(ROOT).as_posix()
        raw = p.read_bytes()
        if b"\r" in raw:
            errors.append(f"CRLF in {rel}")
        if rel == "scripts/check_repo.py":
            continue
        for n, line in enumerate(raw.decode("utf-8", "replace").splitlines(), 1):
            m = LEAK_RE.search(line)
            if m:
                errors.append(f"PDK/private term '{m.group(0)}' in {rel}:{n}")

    link_re = re.compile(r"\[[^\]]+\]\(([^)]+)\)")
    for md in (p for p in files if p.suffix == ".md"):
        for target in link_re.findall(md.read_text(encoding="utf-8")):
            t = target.split("#", 1)[0].strip()
            if t and not t.startswith(("http://", "https://", "mailto:")):
                if not (md.parent / t).resolve().exists():
                    errors.append(f"Broken link in {md.relative_to(ROOT)}: {target}")

    inc_re = re.compile(r'^\s*ahdl_include\s+"([^"]+)"', re.M)
    for scs in (p for p in files if p.suffix == ".scs"):
        for inc in inc_re.findall(scs.read_text(encoding="utf-8")):
            if not (scs.parent / inc).exists() and not (ROOT / "va" / inc).exists():
                errors.append(f"Missing ahdl_include '{inc}' in {scs.relative_to(ROOT)}")

    for py in (p for p in files if p.suffix == ".py"):
        with tempfile.NamedTemporaryFile(suffix=".pyc") as tf:
            py_compile.compile(str(py), cfile=tf.name, doraise=True)
        if py.name.startswith("analyze_"):
            r = subprocess.run([sys.executable, "-B", str(py), "--help"], capture_output=True, text=True)
            if r.returncode != 0:
                errors.append(f"{py.relative_to(ROOT)} --help failed: {r.stderr.strip()[-200:]}")

    if errors:
        print("\n".join(errors))
        return 1
    n_scs = sum(p.suffix == ".scs" for p in files)
    print(f"All checks passed ({n_scs} .scs files, {len(files)} files).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
