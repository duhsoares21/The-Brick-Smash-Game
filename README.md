# Brick Smash

A brick-breaker game written by hand in x86-64 Assembly (NASM), using SDL3 for the window, input, rendering, sound and text. No game engine.

> **Work in progress:** the game is still being developed, and more levels and features are on the way.

<p align="center">
  <img width="536" height="794" alt="bs" src="https://github.com/user-attachments/assets/2aa89c11-a8ae-4e52-9a97-bb55025688ae" />
</p>

## Features

- Four levels so far, each with its own brick layout and a faster ball, with more in progress
- Power-ups: three balls, sticky paddle and large paddle
- Main menu, pause, win and lose screens, driven by a state machine
- Score and hi-score HUD, and sound effects for walls, bricks, the paddle and losing a ball
- About 4,700 lines of hand-written Assembly across 19 modules in `src/`, with shared constants and level data in `includes/`

The Assembly code uses the System V calling convention. On Windows, a small C layer (`wrapper/wrapper_sysv.c`) forwards those calls to the SDL libraries, so the same Assembly builds for Windows and Linux.

## Controls

| Key | Action |
| --- | --- |
| Left / Right | Move the paddle |
| Space | Launch the ball |
| Enter | Start a game, go to the next level after a win, or back to the menu after a loss |
| Esc | Pause and resume |

## Building

You need CMake 3.20+, NASM and a C compiler (MinGW-w64 on Windows, GCC on Linux).

The SDL dependencies live in `external/`, which git ignores:

- `external/SDL`: SDL3 source (on Linux, SDL3 must also be installed on the system)
- `external/SDL_mixer` and `external/SDL_ttf`: SDL3_mixer and SDL3_ttf source
- `external/SDL3_gfx`: SDL3_gfx headers. On Windows the build expects `SDL3_gfx.lib` and `SDL3_gfx.dll` in `external/SDL3_gfx/x64/Debug`; on Linux it links the installed SDL3_gfx

Then build:

```sh
cmake -S . -B build
cmake --build build
```

On Windows, `CMakeLists.txt` points the resource compiler at the MinGW `windres` bundled with CLion. Change `CMAKE_RC_COMPILER` if yours is somewhere else.

## Running

Run the game from inside the build folder, because it loads its sounds and fonts from `../audio` and `../fonts`:

```sh
cd build
./BrickSmash
```

On Windows, the build copies the SDL DLLs next to `BrickSmash.exe`.
