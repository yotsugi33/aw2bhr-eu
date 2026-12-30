# Advance Wars 2: Black Hole Rising — EU (AW2P) Port Analysis

This document records the binary and structural differences between the US ROM (`AW2E`, SHA-1 `14dd0b22c894865867aff89e8116b2dffae25605`, targeted by upstream `Eebit/aw2bhr`) and the European 5-language ROM (`AW2P`, rev 0, SHA-1 `8f78398a33254ff2ba935b5bccfdcccce661684f`).

---

## 1. ROM Header & Save Format

| Field | US (`AW2E`) | EU (`AW2P`) | Offset |
|---|---|---|---|
| Entry point | `b crt0` (`0x080000C0`) | `b crt0` (`0x080000C0`) | `0x00` |
| Game Title | `ADVANCEWARS2` | `ADVANCEWARS2` | `0xA0` |
| Game Code | `AW2E` | `AW2P` | `0xAC` (diff at `0xAF`: `0x45` -> `0x50`) |
| Maker Code | `01` | `01` | `0xB0` |
| Software Version | `0` | `0` | `0xBC` |
| Header Checksum | `0x80` | `0x75` | `0xBD` |
| ROM Size | 8 MiB (`0x800000`) | 8 MiB (`0x800000`) | — |
| Save Type | `FLASH_V126` (64 KiB Flash) | `FLASH_V126` (at `0x0850872C`) | — |
| Used ROM End | ~`0x086173F0` (trailing `0xFF`) | `0x0878F8EC` (449.8 KiB free `0xFF`) | — |

The header differs in only **two bytes**: game code country byte (`'E'` -> `'P'`) and the header complement checksum (`0x80` -> `0x75`). The save SDK string (`FLASH_V126`) and save format are identical.

---

## 2. RAM Layout (EWRAM & IWRAM)

Relocation-based symbol analysis across all 4,340 matched functions shows:

- **EWRAM (`0x02000000`):** **177 / 177** observed symbols have **delta = 0** (exact same addresses in US and EU, including `sProcArray` at `0x0200D610` and `gProcTreeRootArray` at `0x0200E418`).
- **IWRAM (`0x03000000`):** **426 / 426** observed symbols have **delta = 0** (exact same addresses in US and EU, including `gUnknown_03001FDC`, `gDispIo` at `0x030030CC`, `gpKeySt` at `0x03002EE0`, and `gPal` at `0x030020C0`).
- **EU Language Selector Global:** EU uses `u8 gLanguage` at `0x02028E40` (0..4 for EN/FR/DE/ES/IT) to index localized graphics and text tables (observed directly in `sub_0806CC64` in `src/title-screen.c`).

Because EWRAM and IWRAM layouts are unchanged, `aw2bhr_eu.lds` can share the exact same RAM symbol addresses as `aw2bhr.lds`.

---

## 3. Code (`.text`) Signature-Matching Results

Every upstream US object (`src/*.o` and `asm/*.o`) was compiled with `agbcc` / `arm-none-eabi-as`. Using each object's ELF relocation table (`R_ARM_ABS32`, `R_ARM_THM_CALL`, `R_ARM_PC24`, etc.) to mask relocated bytes, all **4,661** upstream US functions were signature-matched against `baserom_eu.gba`:

| Object | US Range | Matched Funcs | Matched Bytes | Notes |
|---|---|---:|---:|---|
| `src/rom-header.o` | `0x08000000..0x080000C0` | 1 / 1 (100.0%) | 192 / 192 (100.0%) | Only game code + checksum differ |
| `src/crt0.o` | `0x080000C0..0x08000228` | 2 / 2 (100.0%) | 360 / 360 (100.0%) | Exact same address (delta `+0`) |
| `asm/code.o` | `0x08000228..0x0801C878` | 900 / 927 (97.1%) | 110,548 / 116,292 (95.1%) | Delta `+0` -> `+0xF0` |
| `src/proc.o` | `0x0801C878..0x0801D348` | 85 / 85 (100.0%) | 2,768 / 2,768 (100.0%) | Constant delta `+0xF0` (`0x0801C968`) |
| `asm/code-0801D390.o` | `0x0801D348..0x0806C9B4` | 2,527 / 2,698 (93.7%) | 284,898 / 325,228 (87.6%) | Delta `+0xF0` -> `+0x828` |
| `src/title-screen.o` | `0x0806C9B4..0x0806CFC8` | 19 / 20 (95.0%) | 1,532 / 1,556 (98.5%) | Only `sub_0806CC64` changed (+20 B) |
| `asm/code-0806CFC8.o` | `0x0806CFC8..0x0808BBBC` | 807 / 928 (87.0%) | 76,142 / 125,940 (60.5%) | Delta `+0x83C` -> `+0xAD8` (UI/text heavy) |
| `*libgcc.a` | `0x0808BBBC..0x0808D680` | 100% | 6,852 / 6,852 (100.0%) | Exact same size (`0x1AC4`) at `0x0808C694` |
| `asm/code-0808D680.o` | `0x0808D680..0x0808D6DC` | 1 / 1 (100.0%) | 92 / 92 (100.0%) | Delta `+0xAD8` (`0x0808E158`) |
| **Total (`.text`)** | **`0x08000000..0x0808D6DC`** | **4,340 / 4,661 (93.1%)** | **476,320 / 572,236 (83.24%)** | Total EU `.text` growth: **+2,776 B (`+0xAD8`)** |

---

## 4. Major Differing Code & Data Regions

### Code (`.text`) Growth Hotspots
Total `.text` grew from `0x8D6DC` (US) to `0x8E1B4` (EU), a net difference of **+2,776 bytes (`+0xAD8`)**:

| US Address | EU Address | Delta After | Jump | Region / Cause |
|---|---|---:|---:|---|
| `0x08000000..0x08002844` | `0x08000000..0x08002844` | `+0x0` | `0` | Header, `crt0`, core engine/IRQ/BIOS wrappers (51 funcs identical) |
| `0x08005474` | `0x080054D8` | `+0x64` | `+0x48` | Early system/text/font init (followed by 330 identical funcs / 62 KB) |
| `0x0801C878` | `0x0801C968` | `+0xF0` | `0` | `src/proc.c` — 100% identical (85/85 funcs) |
| `0x0802813C..0x0804A17C` | `0x08028330..0x0804A824` | `+0x660` | `+0x570` | Menus, dialogue, language-aware layout & string rendering |
| `0x0806C9B4..0x0806CFC8` | `0x0806D1DC..0x0806D804` | `+0x83C` | `+0x14` | `src/title-screen.c`: `sub_0806CC64` loads localized title sprites via `gLocalizedGraphicsTable[0x140 + gLanguage]` instead of a single `Img_TitleScreenSprites` |
| `0x0806CFC8..0x0808BBBC` | `0x0806D804..0x0808C694` | `+0xAD8` | `+0x29C` | Highest concentration of unmatched funcs (60.5% byte match) — UI/menu/localization screens |
| `0x0808BBBC..0x0808D6DC` | `0x0808C694..0x0808E1B4` | `+0xAD8` | `0` | `libgcc.a` (`0x1AC4` B) + `code-0808D680.s` (`0x5C` B) — 100% identical |

### Data (`.rodata` & `.data`) & 5-Language Localization
- **`.rodata`:** `src/proc.o(.rodata)` sits at EU `0x0808FB6C` (US `0x0808F090`, delta `+0xADC`).
- **`.data`:**
  - `src/proc.o(.data)` (`gProcCmdTable`) sits at EU `0x0850E878` (US `0x0848B5DC`, delta `+0x8329C`, ~525 KiB larger before this point due to localized graphics/fonts).
  - `src/title-screen.o(.data)` sits at EU `0x0860511C` (US `0x08581C68`, delta `+0x834B4`).
- **5-Language Text & Graphics (`0x08648000..0x0878F8EC`):**
  - EU adds full **English, French, German, Spanish, and Italian** dialogue, UI strings, and localized graphics (e.g., `Kommandant` 139 hits in `0x0865D6D8..0x08734F33`, `Victoire`/`Victoria`/`Vittoria`/`Sieg` across `0x0865E679..0x0877A580`).
  - A localized graphics pointer table lives at `0x0878E524` (near the end of used ROM at `0x0878F8EC`), indexed by `gLanguage` (`0x02028E40`).
  - Overall, EU uses **~1.5 MiB more ROM data** than US (`0x78F8EC` vs ~`0x6173F0`), leaving 449.8 KiB of trailing `0xFF` padding.

---

## 5. Build Architecture (`VERSION=EU`)

- Default build remains `VERSION=US` (`aw2bhr.gba`, `aw2bhr.lds`, `aw2bhr.sha1`, `baserom.gba`).
- `make VERSION=EU compare` builds `aw2bhr_eu.gba` using `aw2bhr_eu.lds`, `aw2bhr_eu.sha1`, `baserom_eu.gba`, and `-DEU` / `--defsym EU=1`.
- Shared C and ASM files (`src/rom-header.s`, `src/crt0.s`, `src/proc.c`, `src/title-screen.c`, `*libgcc.a`, `asm/code-0808D680.s`, plus matched upstream assembly blocks) compile directly into the EU ROM, while unmapped/EU-specific regions use `.incbin "baserom_eu.gba", ...` until decompiled.

---

## 6. Current EU Port Progress (`python3 tools/progress.py`)

- **Code (`.text`, 582,068 B):** **82.72%** (`481,494 B`) built from shared/decompiled source:
  - Decompiled C (`src/proc.c`, `src/title-screen.c`): `4,344 B` (`0.75%`)
  - Shared header / `crt0` / `libgcc.a`: `7,404 B` (`1.27%`)
  - Shared upstream ASM (`asm/code*.s`, 4,211 matched functions): `469,746 B` (`80.70%`)
  - Remaining EU code incbins: `100,574 B` (`17.28%`, 205 EU-specific gaps)
- **Full 8 MiB ROM (8,388,608 B):** **5.75%** (`482,194 B`, including `700 B` of C `.rodata`/`.data`) built from shared/decompiled source; **94.25%** (`7,906,414 B`) incbin (mostly graphics, maps, audio, and 5-language text).
- **Verification:** `make VERSION=EU compare` passes with exact SHA-1 `8f78398a33254ff2ba935b5bccfdcccce661684f`.
