<p align="center">
  <img src="docs/img/banner.svg" alt="Aqua banner: an original chibi fan-art drawing of Yotsugi Ononoki, with turquoise twintails, an orange googly-eyed hat, a frilly orange dress and a sideways peace sign, beside a tiny pixel tank, titled Advance Wars 2: Black Hole Rising, European AW2P port" width="100%">
</p>

# 🌸 Advance Wars 2: Black Hole Rising — European (AW2P) decompilation port

<p align="center">
  <a href="#building"><img src="https://img.shields.io/static/v1?label=build&amp;message=byte-matching&amp;color=85CED1&amp;labelColor=1E5961&amp;style=flat-square" alt="build: byte-matching"></a>
  <a href="#legal"><img src="https://img.shields.io/static/v1?label=ROM&amp;message=not%20included&amp;color=FFCBB0&amp;labelColor=1E5961&amp;style=flat-square" alt="ROM: not included"></a>
  <a href="#progress"><img src="https://img.shields.io/static/v1?label=code%20from%20shared%20source&amp;message=82.72%25&amp;color=BFE9E9&amp;labelColor=1E5961&amp;style=flat-square" alt="code from shared source: 82.72%"></a>
  <a href="#honest-status"><img src="https://img.shields.io/static/v1?label=decompiled%20C&amp;message=0.75%25&amp;color=F4F8F7&amp;labelColor=1E5961&amp;style=flat-square" alt="decompiled C: 0.75%"></a>
  <a href="#us-vs-eu-differences"><img src="https://img.shields.io/static/v1?label=EU%20languages&amp;message=5&amp;color=A9DEE0&amp;labelColor=1E5961&amp;style=flat-square" alt="EU languages: 5"></a>
</p>

Hello. I am here to explain a byte-matching port. (・_・)

This is a port of the [**Eebit/aw2bhr**](https://github.com/Eebit/aw2bhr) decompilation of *Advance Wars 2: Black Hole Rising* from the US ROM (`AW2E`) to the **European 5-language ROM (`AW2P`, rev 0)**. It's the cutest repository I've ever seen... is what I'd say, if I had emotions. I said that with a blank expression.

> **All credit for the original decompilation goes to [Eebit](https://github.com/Eebit) and the contributors of [Eebit/aw2bhr](https://github.com/Eebit/aw2bhr).** The US disassembly, the decompiled C (`proc`, title screen), the symbols, the linker script and the build system are their work. This repository adds the EU target on top of it.

**No ROM is included.** You must supply your own legally obtained dump of the game. This repository contains only source code, disassembly, symbol tables, build scripts and original documentation graphics.

I would summon a ROM out of thin air for you... is what I'd say. I won't. Bring your own. (・_・)

<p align="center">
  <a href="#headline-results">Results</a> ·
  <a href="#progress">Progress</a> ·
  <a href="#how-the-port-works">How it works</a> ·
  <a href="#us-vs-eu-differences">US vs EU</a> ·
  <a href="#building">Building</a> ·
  <a href="#roadmap">Roadmap</a> ·
  <a href="#credits">Credits</a> ·
  <a href="#legal">Legal</a>
</p>

<p align="center"><img src="docs/img/divider.svg" alt="" width="100%"></p>

<a id="headline-results"></a>

## ✨ Headline results

> 📜 **Unlimited Rulebook** — *Match every byte of the original EU ROM.*
>
> Verdict: **compliant**. The rebuilt EU ROM is byte-identical. ✌︎('ω')✌︎

That was the big moment. I performed it with a blank expression.

| | |
|---|---|
| **Byte-matching EU build** | `make VERSION=EU compare` rebuilds the EU ROM exactly, SHA-1 `8f78398a33254ff2ba935b5bccfdcccce661684f` |
| **Code built from shared source** | **82.72%** of the EU `.text` section (481,494 of 582,068 bytes) |
| **US functions found in EU** | **4,340 of 4,661** (93.1%) matched by relocation-masked signature; 476,320 of 572,236 US code bytes (83.24%) |
| **Header** | Differs in only **2 bytes**: the game code `AW2E` → `AW2P` and the header checksum `0x80` → `0x75` |
| **RAM layout** | **Zero shift**: all 177 observed EWRAM and 426 observed IWRAM symbols sit at the same addresses in US and EU |
| **Code growth** | EU `.text` is only **+2,776 bytes** larger than US, mostly in menu, dialogue and text code |
| **5 languages** | EU adds about **1.5 MiB** of English, French, German, Spanish and Italian text and localized graphics, selected by `gLanguage` at `0x02028E40` |

<a id="honest-status"></a>

### 🎀 Honest status

This is a **matching port, not a full decompilation**. Of the 82.72% of EU code built from shared source, **80.70% is still the upstream disassembly** (matched assembly), 1.27% is the ROM header, `crt0` and `libgcc`, and only **0.75% is decompiled C** (`src/proc.c` and `src/title-screen.c`, as decompiled upstream). The remaining 17.28% of code, and all of the data, graphics, maps, audio and text, are copied from your own ROM at build time with `.incbin`. Across the whole 8 MiB ROM, 5.75% is built from source.

<p align="center"><img src="docs/img/progress.svg" alt="EU code breakdown: 0.75% decompiled C, 1.27% header, crt0 and libgcc, 80.70% shared assembly, 17.28% copied from your ROM" width="100%"></p>

"The whole game is decompiled now!" ...is what I'd say if I were lying. I'm not lying. Most of it is still assembly. (・_・)

<p align="center"><img src="docs/img/divider.svg" alt="" width="100%"></p>

<a id="progress"></a>

## 🌷 Progress

From `python3 tools/progress.py` (after an EU build):

```
Code (.text, 582,068 bytes / 0x8E1B4):
  Decompiled C (src/*.c):            4,344 B (  0.75%)
  Shared header/crt0/libgcc:         7,404 B (  1.27%)
  Shared upstream ASM (asm/*.s):   469,746 B ( 80.70%)
  --------------------------------------------------------
  Total shared/decompiled code:    481,494 B ( 82.72%)
  Remaining EU code incbins:       100,574 B ( 17.28%)  [205 gaps]

Full ROM (8,388,608 bytes / 8 MiB):
  Built from shared/decomp code:   482,194 B (  5.75%)
    (includes C .rodata/.data:         700 B)
  Remaining EU incbins (total):   7,906,414 B ( 94.25%)
    (code incbins: 100,574 B, data/rodata/assets incbins: 7,805,840 B)
```

I counted everything. I did not get excited. peace peace ✌️

<p align="center"><img src="docs/img/divider.svg" alt="" width="100%"></p>

<a id="how-the-port-works"></a>

## 🧵 How the port works

Every US function went looking for its twin in the EU ROM. Like a doll checking that all of its parts are where they should be. (・_・)

1. **Toolchain.** The upstream US objects are built with `agbcc` and `arm-none-eabi-as`, exactly as upstream does.
2. **Signature matching.** Each US object's ELF relocation table (`R_ARM_ABS32`, `R_ARM_THM_CALL`, `R_ARM_PC24`, ...) is used to mask relocated bytes, and every US function is searched for in the EU ROM. This gives each matched function its EU address and shift.
3. **EU linker script.** `aw2bhr_eu.lds` places the shared objects at their EU addresses. Because RAM symbols did not move, it reuses the US RAM addresses unchanged.
4. **Shared assembly with EU gaps.** The upstream `asm/*.s` files are shared between both versions. Where an EU function differs, the EU build pulls that range from your EU ROM (`.ifdef EU` / `.incbin "baserom_eu.gba"`), and the US build still assembles the original instructions. `asm/eu/symbols-eu.s` maps symbols that moved or were not matched to their EU addresses.
5. **Localized title screen.** In EU, `sub_0806CC64` in `src/title-screen.c` loads the title sprites from `gLocalizedGraphicsTable.titleScreenSprites[gLanguage]` instead of the single US `Img_TitleScreenSprites`. This is the only title-screen function that changed (+20 bytes).
6. **Header.** `src/rom-header.s` emits `AW2P` and checksum `0x75` for `VERSION=EU`.

Full analysis: [`docs/EU_PORT.md`](docs/EU_PORT.md).

<p align="center"><img src="docs/img/divider.svg" alt="" width="100%"></p>

<a id="us-vs-eu-differences"></a>

## 🗺️ US vs EU differences

| Area | US (`AW2E`) | EU (`AW2P`) |
|---|---|---|
| Game code / checksum | `AW2E` / `0x80` | `AW2P` / `0x75` |
| ROM size | 8 MiB | 8 MiB |
| Save type | `FLASH_V126` | `FLASH_V126` (same format) |
| EWRAM / IWRAM symbols | — | identical addresses (delta 0) |
| `.text` end | `0x0808D6DC` | `0x0808E1B4` (+2,776 B) |
| `crt0`, `proc`, `libgcc` | — | byte-identical (shifted only) |
| Title screen | single sprite image | per-language sprite via `gLocalizedGraphicsTable` |
| Languages | English | English, French, German, Spanish, Italian |
| End of used ROM | ~`0x086173F0` | `0x0878F8EC` (449.8 KiB free `0xFF` at the end) |

RAM did not move at all. Very obedient. I said that with a blank expression.

<p align="center"><img src="docs/img/divider.svg" alt="" width="100%"></p>

<a id="building"></a>

## 🛠️ Building

📜 **Unlimited Rulebook** — *You shall bring your own legally dumped ROM.* The build cannot start without it.

You need `build-essential`, `gcc-arm-none-eabi`, and `agbcc` (installed by the script below).

```sh
git clone https://github.com/yotsugi33/aw2bhr-eu.git
cd aw2bhr-eu

# Debian/Ubuntu (or WSL)
sudo apt install build-essential gcc-arm-none-eabi
tools/install-agbcc.sh

# Copy your own legally dumped ROMs into the repo root (never commit them):
#   baserom_eu.gba  EU, AW2P rev 0, SHA-1 8f78398a33254ff2ba935b5bccfdcccce661684f
#   baserom.gba     US, AW2E,       SHA-1 14dd0b22c894865867aff89e8116b2dffae25605

# Build and verify the EU ROM (byte-identical)
make VERSION=EU compare -j

# Progress report
python3 tools/progress.py

# Build and verify the US ROM (default, unchanged from upstream)
make compare -j
```

The expected SHA-1 values are stored in `aw2bhr_eu.sha1` and `aw2bhr.sha1`. ROMs, build outputs and extracted assets are git-ignored.

If the last line says `OK`, that is your cue to say peace peace ✌️.

<p align="center"><img src="docs/img/divider.svg" alt="" width="100%"></p>

<a id="roadmap"></a>

## 🪄 Roadmap

None of these are done yet. I ticked nothing. Honesty is cute too. (・_・)

- [ ] Decompile the remaining 205 EU-specific code gaps (100,574 bytes), starting with the menu, dialogue and text code where EU differs most.
- [ ] Decompile the combat code, the damage table and the unit stats into C.
- [ ] Decompile the CO (commanding officer) code and CO powers into C.
- [ ] Use those C sources for balance mods, custom COs and multiplayer balance experiments, built as patches on top of your own ROM.
- [ ] Split the EU data `.incbin` ranges into labelled graphics, map, audio and text sections.
- [ ] Keep `make VERSION=EU compare` and `make compare` byte-matching at every step.

<p align="center"><img src="docs/img/divider.svg" alt="" width="100%"></p>

<a id="credits"></a>

## 💗 Credits

- [**Eebit/aw2bhr**](https://github.com/Eebit/aw2bhr): the original *Advance Wars 2: Black Hole Rising* (US) decompilation. Everything this port builds on.
- [pret/agbcc](https://github.com/pret/agbcc): the GCC build used to match the original compiler.
- Related decomps listed by upstream: [FireEmblemUniverse/fireemblem6j](https://github.com/FireEmblemUniverse/fireemblem6j), [MokhaLeee/FireEmblem7J](https://github.com/MokhaLeee/FireEmblem7J), [StanHash/fe7_us](https://github.com/StanHash/fe7_us), [FireEmblemUniverse/fireemblem8u](https://github.com/FireEmblemUniverse/fireemblem8u).

I bowed to Eebit and the upstream contributors. It was a very stiff bow. Doll joints.

The banner, divider and progress graphic in `docs/img/` are original illustrations made for this README.

<p align="center"><img src="docs/img/divider.svg" alt="" width="100%"></p>

<a id="legal"></a>

## 📜 Legal

*Advance Wars 2: Black Hole Rising* is © Nintendo / Intelligent Systems. This repository is an unofficial research project, not affiliated with or endorsed by Nintendo. It distributes no ROM, no game assets and no extracted game data. To build it you must provide a ROM you dumped yourself from a copy you own. Please do not open issues or pull requests that attach ROM files or extracted assets.

Upstream [Eebit/aw2bhr](https://github.com/Eebit/aw2bhr) does not include a license file, and this repository does not add one.

That is the end of the rulebook. peace peace ✌️
