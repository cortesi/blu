#!/usr/bin/env python3
"""Embed the canvas declaration for the Luau checker and the web inspector."""

from pathlib import Path
import json

here = Path(__file__).resolve().parent
declaration = (here / "api.d.luau").read_text()
prefix = "declare canvas: "
assert declaration.startswith(prefix)
body = declaration.removeprefix(prefix).strip()


def literal(text):
    return json.dumps(text, ensure_ascii=False).replace("$", "$$")


out = here / "api.blood"
contents = f"""/// Generated from api.d.luau by embed.py.
namespace sandbox.canvas

pub const DECLARATION: str = {literal(declaration)}
pub const TYPE: str = {literal(body)}
"""
if not out.exists() or out.read_text() != contents:
    out.write_text(contents)
