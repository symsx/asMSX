# asMSX

![asmsx](doc/asmsx.png)

[CHANGELOG](CHANGELOG.md)

asMSX is a Z80 cross-assembler for MSX, originally developed by Eduardo "pitpan" A. Robsy Petrus and now mantained by the asMSX team.
This project is based on [GPLv3 code release by Lucas "cjv99"](https://code.google.com/archive/p/asmsx-license-gpl/).
MRC wiki has an entry for [asMSX](https://www.msx.org/wiki/asMSX).

## Project status

- Current version: **1.1.0 (13/01/2026)** — see the [CHANGELOG](CHANGELOG.md).
- License: GPLv3, see [LICENSE.md](LICENSE.md).

## Requirements

- GCC/Clang toolchain
- Flex and Bison
- make
- Optional: UPX for packing binaries

## Build from source

```sh
make
./asmsx -h
```

## Quick usage

```sh
./asmsx demo.asm          # assemble to demo.rom
./asmsx -o out/demo demo.asm   # custom output path
./asmsx -r demo.asm       # resolve includes relative to source path
```

Docker image (prebuilt):

```sh
docker pull ghcr.io/fubukimaru/asmsx
```

## Reporting issues

Please include:
- asMSX version (`./asmsx -h`), platform, and command line used
- Minimal repro asm snippet or project
- Expected vs. actual result and any error output

## Contributing

- Follow the coding style in [doc/coding-style.md](doc/coding-style.md).
- Run the test guidance in [doc/testing.md](doc/testing.md) before submitting PRs.
- Keep the [CHANGELOG](CHANGELOG.md) updated when user-facing behavior changes.

## Related docs

- User manual: [doc/asmsx.md](doc/asmsx.md)
- Programming guide: [PROGRAMMATION_GUIDE.md](PROGRAMMATION_GUIDE.md)

Please read [asMSX manual](doc/asmsx.md) to learn more.

**DOWNLOAD:** You can find latest binary release [here](https://github.com/Fubukimaru/asMSX/releases/).

Also you can use Docker image from GitHub Packages:

```sh
docker pull ghcr.io/fubukimaru/asmsx
```

If you'd like to contribute to this project, please take a look at our [coding style guide](doc/coding-style.md).

Please help us improve test coverage for the code. Read our [testing guide](doc/testing.md) and contribure!

## asMSX team
The asMSX team is a undefined collective that has worked on this program or has helped with it. asMSX wont be as it is if it wasn't for the colaboration of:

- Eduardo Robsy
- @cjv99 (Thanks for buying and sharing it!)
- @ibannieto
- @theNestruo
- @Fubukimaru
- @oboroc
- @jamque
- @mvac7
- @duhow
- @LocoMJ
- @libertium
- vim
- The game

# List of related projects

Contact us to include yours!

## Projects done using asMSX

- [TPMSX-Engine](https://github.com/jamque/TPMSX-Engine): The Pets Mode Engine. An engine born from TPM projects like Bitlogic.
- [MSX_ngine](https://github.com/knightfox75/msx_ngine): A set of MSX libraries by KnightFox75.


## Projects that may be interesting for you if you use asMSX!

- [Santiago Ontañon's mdlz80optimizer](https://github.com/santiontanon/mdlz80optimizer): A great Z80 code optimizer compatible with asMSX syntax.

