# Advance Wars 2: Black Hole Rising (US + EU Port)

This is a decompilation of **Advance Wars 2: Black Hole Rising**, forked from [**Eebit/aw2bhr**](https://github.com/Eebit/aw2bhr) (all credit for the original US decompilation, symbols, and build system goes to Eebit and upstream contributors) and extended with a byte-matching **European (`AW2P`)** port.

It builds the following ROMs:

* **US (`VERSION=US`, default):** **[aw2bhr.gba](https://datomatic.no-intro.org/index.php?page=show_record&s=23&n=1043)** `sha1sum: 14dd0b22c894865867aff89e8116b2dffae25605`
* **EU (`VERSION=EU`):** **aw2bhr_eu.gba** (`AW2P`, rev 0) `sha1sum: 8f78398a33254ff2ba935b5bccfdcccce661684f`

## Quick setup

Put a copy of your legally dumped ROM inside this folder (`baserom.gba` for US, or `baserom_eu.gba` for EU — never commit ROMs or extracted assets). Then run:

```sh
# on Debian/Ubuntu variants (such as default WSL2)
sudo apt install build-essential gcc-arm-none-eabi
tools/install-agbcc.sh

# Build and verify EU ROM (byte-identical)
make VERSION=EU compare -j

# Check EU port progress
python3 tools/progress.py

# Build and verify US ROM (default)
make compare -j
```

See [`docs/EU_PORT.md`](docs/EU_PORT.md) for the US vs EU binary analysis, symbol shifts, and porting notes.

## See also

* [**Eebit/aw2bhr**](https://github.com/Eebit/aw2bhr), the upstream US decompilation this repo is forked from.
* [**FireEmblemUniverse/fireemblem6j**](https://github.com/FireEmblemUniverse/fireemblem6j), a decompilation of Fire Emblem: The Binding Blade.
* [**MokhaLeee/FireEmblem7J**](https://github.com/MokhaLeee/FireEmblem7J), a decompilation of Fire Emblem: Rekka no Ken (JP).
* [**StanHash/fe7_us**](https://github.com/StanHash/fe7_us), a decompilation of Fire Emblem (US).
* [**FireEmblemUniverse/fireemblem8u**](https://github.com/FireEmblemUniverse/fireemblem8u), a decompilation of Fire Emblem: The Sacred Stones (US).
