# Chocolate Doom on AIX 7.3

An unofficial recipe to build [Chocolate Doom](https://github.com/chocolate-doom/chocolate-doom) for IBM AIX and play
[Freedoom](https://github.com/freedoom/freedoom) in a window. It is not made, endorsed or supported by the authors of
Chocolate Doom, SDL or Freedoom, or by IBM.

This is part of a personal project to port modern software to AIX, using AI. The full list is at [porting-to-aix-with-ai](https://github.com/okajimamas/porting-to-aix-with-ai).

Chocolate Doom itself needs no change. The one patch here is for SDL2, the library it uses for the screen and the keyboard.

## Why this exists

I like AIX, and it made me sad that there is not a single supported web browser for it. So I decided to see modern software
running on AIX, using AI.

This is an experimental project, not a polished or production-ready port, and it has only been tested lightly. If you use
AIX, I hope it saves you some time.

## Credits

- **Chocolate Doom** is the work of Simon Howard and the Chocolate Doom contributors, based on the Doom source code of
  id Software.
- **SDL** is the work of Sam Lantinga and the SDL contributors.
- **Freedoom** is the work of the contributors to the Freedoom project.

Thank you. The credit for the software belongs to them. This repository only adds a small patch and a build script.
Mistakes in them are ours: please report problems with this build here, not to the original projects.

## How this was made

The patch, `build-aix.sh` and this text were written by [Claude Code](https://claude.com/claude-code), the AI coding tool
of Anthropic. okajimamas directed the work.

Only source is published here: a patch and a build recipe. There are no built packages and no game data. There is no
warranty of any kind.

## What the patch changes

Two names in SDL2 clash with the AIX system headers and stop the build:

- **`src/libm/math_private.h`:** AIX defines `hz` as a macro, and SDL uses it as a variable.
- **`src/audio/paudio/SDL_paudio.c`:** the flag `BIG_ENDIAN` is called `AUDIO_BIG_ENDIAN` on AIX 7.3. This part was
  compiled, but not tried with a sound device.

## Get the source

| What | Version | SHA-256 |
|---|---|---|
| [SDL2](https://github.com/libsdl-org/SDL/releases/download/release-2.32.10/SDL2-2.32.10.tar.gz) | 2.32.10 | `5f5993c530f084535c65a6879e9b26ad441169b3e25d789d83287040a9ca5165` |
| [Chocolate Doom](https://github.com/chocolate-doom/chocolate-doom/archive/refs/tags/chocolate-doom-3.1.1.tar.gz) | 3.1.1 | `1edcc41254bdc194beb0d33e267fae306556c4d24110a1d3d3f865717f25da23` |
| [Freedoom](https://github.com/freedoom/freedoom/releases/download/v0.13.0/freedoom-0.13.0.zip) (game data) | 0.13.0 | `3f9b264f3e3ce503b4fb7f6bdcb1f419d93c7b546f4df3e874dd878db9688f59` |

Unpack them (with GNU tar and unzip) and apply the patch with GNU patch:

```sh
cd SDL2-2.32.10
patch -p1 < /path/to/this/repository/patches/0001-SDL2-build-on-AIX.patch
```

## Build on AIX

You need from the AIX Toolbox: GCC 13, CMake, Ninja, GNU make, bash and pkg-config. You also need the X11 client libraries
as 64-bit shared libraries with their headers in one folder: libX11, libXext, libXcursor, libXi, libXfixes and libXrandr.
Here they were built from the X.Org sources (libX11 1.8.14). The X11 that comes with AIX was
not enough on the machine used here: SDL2 stopped at the missing header `Xext.h`, and there was no libXrandr either.

```sh
X11=/path/to/x11 PREFIX=/opt/chocolate-doom JOBS=2 sh build-aix.sh SDL2-2.32.10 chocolate-doom-chocolate-doom-3.1.1
```

SDL2 is linked statically. Only the Doom game is built, not Heretic, Hexen, Strife or the setup program.

## Play

In a terminal on the desktop, with `DISPLAY` set:

```sh
SDL_VIDEODRIVER=x11 SDL_AUDIODRIVER=dummy /opt/chocolate-doom/bin/chocolate-doom -iwad freedoom1.wad -window -nosound
```

`freedoom2.wad` is the second game. Add `-nomouse` to play with the keyboard only. F10 and then Y quits; the goodbye screen
closes with a key.

## Tested

Built with `build-aix.sh` from the archives above on AIX 7.3 TL4 on POWER11, with GCC 13.3. Checked on a virtual X display:
start, new game, move, shoot, save, load and quit with Freedoom Phase 1, and the first level of Phase 2.

## Known limits

- There is no sound and no music: both are left out of this build.
- There is no network game.
- Full screen works inside an Xfce desktop (checked at 1024x768 on a virtual X display). Without a window manager the
  picture is cut off.
- Joysticks were not tried.

## License

The origin and license of every part are listed below. Corrections are welcome: please open an issue.

| Part | Origin | Author | License |
|---|---|---|---|
| Chocolate Doom (not included) | [chocolate-doom/chocolate-doom](https://github.com/chocolate-doom/chocolate-doom) | Copyright 1993-1996 Id Software, Inc., 2005-2014 Simon Howard and others | GPL-2.0-or-later |
| Freedoom (not included) | [freedoom/freedoom](https://github.com/freedoom/freedoom) | Copyright 2001-2024 Contributors to the Freedoom project | BSD-3-Clause |
| SDL2 (not included) | [libsdl-org/SDL](https://github.com/libsdl-org/SDL) | Copyright 1997-2025 Sam Lantinga | Zlib |
| the patch, part for `SDL_paudio.c` | changes a file of SDL2 | file: Copyright 1997-2025 Sam Lantinga; change: okajimamas, 2026, written with Claude Code | Zlib, `licenses/SDL2.txt` |
| the patch, part for `math_private.h` | changes a file of SDL2 that comes from fdlibm | file: Copyright 1993 Sun Microsystems, Inc.; change: okajimamas, 2026, written with Claude Code | SunPro, `licenses/SunPro.txt` |
| `build-aix.sh` and this text | this project | Copyright 2026 okajimamas, written with Claude Code | MIT, `LICENSE` |

Both changed files carry a notice of the change.
