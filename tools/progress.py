#!/usr/bin/env python3
"""
Report decompilation and EU port progress for Advance Wars 2: Black Hole Rising (AW2P).
Parses aw2bhr_eu.map and counts .incbin byte ranges in EU-active assembly/data files.
"""
import os
import re
import sys

REPO = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
ROM_SIZE = 0x800000  # 8 MiB
EU_TEXT_END = 0x0808E1B4
EU_TEXT_SIZE = EU_TEXT_END - 0x08000000

INCBIN_RE = re.compile(r'\.incbin\s+"baserom_eu\.gba"\s*,\s*(0x[0-9a-fA-F]+|\d+)\s*,\s*(0x[0-9a-fA-F]+|\d+)')

def count_eu_incbins(path):
    """Count total bytes inside .incbin "baserom_eu.gba" directives when EU is defined."""
    total = 0
    count = 0
    in_eu = True
    stack = []
    with open(path) as f:
        for line in f:
            s = line.strip()
            if s.startswith(".ifdef EU"):
                stack.append(in_eu)
                in_eu = in_eu and True
                continue
            elif s.startswith(".else"):
                if stack:
                    parent = stack[-1]
                    in_eu = parent and (not in_eu)
                continue
            elif s.startswith(".endif"):
                if stack:
                    in_eu = stack.pop()
                continue
            if in_eu:
                m = INCBIN_RE.search(line)
                if m:
                    total += int(m.group(2), 0)
                    count += 1
    return total, count

def parse_map_sizes(map_path):
    """Read exact object section sizes from aw2bhr_eu.map."""
    sizes = {}
    if not os.path.exists(map_path):
        return sizes
    with open(map_path) as f:
        for line in f:
            # e.g.  .text          0x0801c968      0xad0 src/proc.o
            m = re.match(r"^\s+(\.(?:text|rodata|data))\s+0x([0-9a-fA-F]+)\s+0x([0-9a-fA-F]+)\s+(\S+)", line)
            if m:
                sec, addr, sz, obj = m.group(1), int(m.group(2), 16), int(m.group(3), 16), m.group(4)
                sizes[(obj, sec)] = sizes.get((obj, sec), 0) + sz
    return sizes

def main():
    map_path = os.path.join(REPO, "aw2bhr_eu.map")
    sizes = parse_map_sizes(map_path)
    if not sizes:
        print("Error: aw2bhr_eu.map not found. Run 'make VERSION=EU compare' first.", file=sys.stderr)
        sys.exit(1)

    # Decompiled C code + data
    c_text = sum(sz for (obj, sec), sz in sizes.items() if sec == ".text" and obj.startswith("src/") and obj in ("src/proc.o", "src/title-screen.o"))
    c_data = sum(sz for (obj, sec), sz in sizes.items() if sec in (".rodata", ".data") and obj in ("src/proc.o", "src/title-screen.o"))

    # Shared ASM + libgcc in .text
    hdr_crt0_text = sizes.get(("src/rom-header.o", ".text"), 0) + sizes.get(("src/crt0.o", ".text"), 0)
    libgcc_text = sum(sz for (obj, sec), sz in sizes.items() if sec == ".text" and "libgcc.a" in obj)
    asm_files = [
        ("asm/code.s", "asm/code.o"),
        ("asm/code-0801D390.s", "asm/code-0801D390.o"),
        ("asm/code-0806CFC8.s", "asm/code-0806CFC8.o"),
        ("asm/code-0808D680.s", "asm/code-0808D680.o"),
    ]
    asm_total_text = 0
    asm_incbin_text = 0
    asm_incbin_count = 0
    for sfile, ofile in asm_files:
        tot = sizes.get((ofile, ".text"), 0)
        inc, cnt = count_eu_incbins(os.path.join(REPO, sfile))
        asm_total_text += tot
        asm_incbin_text += inc
        asm_incbin_count += cnt

    asm_shared_text = asm_total_text - asm_incbin_text
    total_non_incbin_text = c_text + hdr_crt0_text + libgcc_text + asm_shared_text

    # Data incbins
    data_incbin = 0
    data_incbin_count = 0
    for root, _, files in os.walk(os.path.join(REPO, "data/eu")):
        for fn in sorted(files):
            if fn.endswith(".s"):
                inc, cnt = count_eu_incbins(os.path.join(root, fn))
                data_incbin += inc
                data_incbin_count += cnt

    total_built_from_source = total_non_incbin_text + c_data
    total_incbin = asm_incbin_text + data_incbin

    print("=== Advance Wars 2: Black Hole Rising (EU / AW2P) Port Progress ===")
    print(f"Code (.text, {EU_TEXT_SIZE:,} bytes / 0x{EU_TEXT_SIZE:X}):")
    print(f"  Decompiled C (src/*.c):         {c_text:8,} B ({100.0 * c_text / EU_TEXT_SIZE:6.2f}%)")
    print(f"  Shared header/crt0/libgcc:      {hdr_crt0_text + libgcc_text:8,} B ({100.0 * (hdr_crt0_text + libgcc_text) / EU_TEXT_SIZE:6.2f}%)")
    print(f"  Shared upstream ASM (asm/*.s):  {asm_shared_text:8,} B ({100.0 * asm_shared_text / EU_TEXT_SIZE:6.2f}%)")
    print(f"  --------------------------------------------------------")
    print(f"  Total shared/decompiled code:   {total_non_incbin_text:8,} B ({100.0 * total_non_incbin_text / EU_TEXT_SIZE:6.2f}%)")
    print(f"  Remaining EU code incbins:      {asm_incbin_text:8,} B ({100.0 * asm_incbin_text / EU_TEXT_SIZE:6.2f}%)  [{asm_incbin_count} gaps]")
    print()
    print(f"Full ROM ({ROM_SIZE:,} bytes / 8 MiB):")
    print(f"  Built from shared/decomp code:  {total_built_from_source:8,} B ({100.0 * total_built_from_source / ROM_SIZE:6.2f}%)")
    print(f"    (includes C .rodata/.data:    {c_data:8,} B)")
    print(f"  Remaining EU incbins (total):   {total_incbin:8,} B ({100.0 * total_incbin / ROM_SIZE:6.2f}%)")
    print(f"    (code incbins: {asm_incbin_text:,} B, data/rodata/assets incbins: {data_incbin:,} B)")

if __name__ == "__main__":
    main()
