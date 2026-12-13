# PumpkinOS on the Nokia N900

This branch (`n900`) of [PumpkinOS](https://github.com/migueletto/PumpkinOS) makes it run on the N900 with Maemo 5. It is experimental: there is no package yet.

## Changes against upstream

- `libpit`: no `pthread_setname_np` with glibc older than 2.12.
- `Window`: solid horizontal lines are filled row by row (clearing a window took seconds).
- `PinsDispatch`: `SysGetOrientationTriggerState` is mapped (eReader needs it).
- `liblsdl2`: Ctrl+H is the Home key.
- `script/pumpkin_n900.lua` (landscape) and `script/pumpkin_n900_portrait.lua` (320x320 applications with the Graffiti area).

## Build

On a PC, with a cross compiler for the Maemo 5 sysroot and SDL2 built for Maemo:

```bash
CC=/path/to/maemo-gcc SDLROOT=/path/to/sdl2 n900/build.sh
```

The [N900 applications repository](https://github.com/n900-resurrection/nokia-n900-apps) has such a toolchain and SDL2 package.

## Run

Copy `pumpkin`, `bin/`, `script/`, `vfs/` and `n900/` to the phone (not to `MyDocs`, which cannot run programs). As the user `user`, in that directory:

```sh
export DISPLAY=:0 LD_LIBRARY_PATH=./bin:/opt/sdl2/lib
./pumpkin -s libscriptlua ./script/pumpkin_n900.lua
```

For portrait, start `pumpkin_n900_portrait.lua` in the background and then run `python2.5 n900/portrait.py`, which asks Hildon to rotate the window.

Palm applications (`.prc`, `.pdb`) put into `vfs/app_install` are installed at the next start. Do not start two copies: the phone runs out of memory.

## Known problems

- It sometimes crashes with a segmentation fault; the cause is unknown.
- A fatal error in a Palm application shows no dialog: the screen stays blank and the CPU stays busy. A debug build (without `TYPE=release`, run with `-d 1 -f pumpkin.log`) names the error in the log.
- Acid Freecell stops with "Can't Find ADB".
