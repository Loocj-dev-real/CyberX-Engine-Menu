#!/usr/bin/env python3
"""Đóng gói các module trong src/ thành một file Single-File duy nhất trong dist/."""

import os
import re

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DIST_OUT = os.path.join(ROOT, "dist", "CyberX_Engine_Menu_Pro.luau")
WORKSPACE_OUT = "/data/user/0/ai.antigem/files/home/projects/CyberX_Engine_Menu_Pro.luau"

MODULE_ORDER = [
    ("Shared/Types", "src/Shared/Types.luau"),
    ("Shared/Utils", "src/Shared/Utils.luau"),
    ("Engine/MiniReact", "src/Engine/MiniReact.luau"),
    ("Engine/Core", "src/Engine/Core.luau"),
    ("Engine/Combat", "src/Engine/Combat.luau"),
    ("Engine/Telemetry", "src/Engine/Telemetry.luau"),
    ("Engine/Movement", "src/Engine/Movement.luau"),
    ("UI/FeatureCatalog", "src/UI/FeatureCatalog.luau"),
    ("UI/Components", "src/UI/Components.luau"),
    ("UI/App", "src/UI/App.luau"),
]

REQUIRE_MAP = {
    'Types': '__M["Shared/Types"]',
    'Utils': '__M["Shared/Utils"]',
    'React': '__M["Engine/MiniReact"]',
    'Core': '__M["Engine/Core"]',
    'Combat': '__M["Engine/Combat"]',
    'Telemetry': '__M["Engine/Telemetry"]',
    'Movement': '__M["Engine/Movement"]',
    'Catalog': '__M["UI/FeatureCatalog"]',
    'Components': '__M["UI/Components"]',
}

def transform_module(mod_name: str, raw: str) -> str:
    out_lines = []
    skip_header = True
    for line in raw.splitlines():
        s = line.strip()
        if skip_header and (s == "--!strict" or s.startswith("-- Shared/") or s.startswith("-- Engine/") or s.startswith("-- UI/") or s == ""):
            if s != "":
                continue
        skip_header = False

        # Bỏ các dòng lookup thư mục ReplicatedStorage.CyberX trong bản bundle
        if 'WaitForChild("CyberX")' in line or 'local CyberX =' in line or 'local Shared =' in line or 'local Engine =' in line or 'local ReplicatedStorage = game:GetService("ReplicatedStorage")' in line:
            continue

        # Thay thế require(...) sang __M[...] (bỏ local Types vì đã hoist lên top-level)
        m = re.match(r'^local\s+(\w+)\s*=\s*require\(', s)
        if m:
            var_name = m.group(1)
            if var_name == "Types":
                continue
            if var_name in REQUIRE_MAP:
                out_lines.append(f"\tlocal {var_name} = {REQUIRE_MAP[var_name]}")
                continue

        # Bỏ alias type X = Types.X và export type trong closure (giữ ở top-level từ Types.luau)
        if mod_name != "Shared/Types":
            if re.match(r'^type\s+\w+(?:<[^>]+>)?\s*=\s*Types\.\w+(?:<[^>]+>)?$', s):
                continue
            if s.startswith("export type "):
                out_lines.append("\t" + s.replace("export type ", "type ", 1))
                continue

        out_lines.append("\t" + line if line != "" else "")

    return f'__M["{mod_name}"] = (function()\n' + "\n".join(out_lines) + "\nend)()"

def main():
    parts = [
        "--!strict",
        "-- CYBER X ENGINE MENU v4.0.0 — Single-File Bundle (auto-generated from src/)",
        "",
    ]

    # Top-level Types cho --!strict
    with open(os.path.join(ROOT, "src/Shared/Types.luau"), "r", encoding="utf-8") as f:
        types_src = f.read()
    for line in types_src.splitlines():
        s = line.strip()
        if s in ("--!strict", "return {}") or s.startswith("-- Shared/"):
            continue
        parts.append(line)

    parts.append("")
    parts.append("local __M: { [string]: any } = {}")
    parts.append("")

    for mod_name, rel_path in MODULE_ORDER:
        if mod_name == "Shared/Types":
            parts.append('__M["Shared/Types"] = {}')
            parts.append("")
            continue
        with open(os.path.join(ROOT, rel_path), "r", encoding="utf-8") as f:
            raw = f.read()
        parts.append(transform_module(mod_name, raw))
        parts.append("")

    parts.append('__M["UI/App"].Bootstrap()')
    bundle = "\n".join(parts) + "\n"

    os.makedirs(os.path.dirname(DIST_OUT), exist_ok=True)
    with open(DIST_OUT, "w", encoding="utf-8") as f:
        f.write(bundle)
    with open(WORKSPACE_OUT, "w", encoding="utf-8") as f:
        f.write(bundle)

    print(f"Built bundle: {len(bundle.splitlines())} lines, {len(bundle.encode('utf-8'))} bytes")

if __name__ == "__main__":
    main()