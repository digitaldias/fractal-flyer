# Fractal Flyer

**Fly through six fractal worlds on macOS**, from the whole Mandelbrot set down to 10³⁰×.
Written in Blood 0.0.25 with no package dependencies; the GPU work is Metal.

![Seahorse valley in the Mandelbrot set](docs/images/mandelbrot.jpg)

## The worlds

| | |
| :---: | :---: |
| ![Mandelbulb](docs/images/mandelbulb.jpg)<br>**Mandelbulb** | ![Burning Ship](docs/images/burning-ship.jpg)<br>**Burning Ship** |
| ![Julia set](docs/images/julia.jpg)<br>**Julia** | ![Apollonian sphere packing](docs/images/apollonian.jpg)<br>**Apollonian** |
| ![Mandelbox](docs/images/mandelbox.jpg)<br>**Mandelbox** | ![The app flying over a Julia set](docs/images/app.jpg)<br>**In the app** |

## Run it

You need a Mac with Apple silicon, macOS 15 or later, Blood 0.0.25 (in `~/.blood`) and
[`just`](https://github.com/casey/just).

```sh
just run      # build for this CPU, fully optimised, and fly
just debug    # unoptimised, with Metal validation
just install  # copy the app to ~/Applications
just          # everything else
```

It opens on a guided tour. Steer at any time to take over.

## Controls

| Input | Does |
| --- | --- |
| `W` `S` | dive in, climb out |
| `A` `D` | slide sideways |
| `Q` `E` | roll |
| Arrows, drag | pan, or look around in 3D |
| `Shift` | fly faster |
| Scroll, pinch | zoom at the cursor |
| Right button | hold to dive |
| Double-click | plunge |
| `1` – `6` | choose a world |
| `J` | Mandelbrot ↔ Julia under the cursor |
| `Space` | morph the shape |
| `C` | next palette |
| `R` | back to the start |
| `T` | guided tour |
| `F` | full screen |
| `P` | save a picture |
| `U` | hide everything |
| `H` | key list |

## How it works

| Where | Holds |
| --- | --- |
| `deep/` | 256-bit fixed point, reference orbits and iteration skipping |
| `gpu/` | Metal kernels: escape time, ray marching, temporal upscaling, bloom, film curve |
| `flight/` | cameras, input, flight physics, the tour |
| `hud/` | glass panels and the readout |
| `app/` | window, main loop, frame pacing |
| `mac/` | AppKit and Metal declarations |
| `shot/` | stills, film frames, PNG, the icon |

- **Deep zoom:** the CPU follows one point per view with 256 bits; the GPU computes each pixel's tiny
  difference from it in `f32`. The Burning Ship stops at 10¹⁸.
- **Smoothness:** resolution follows the measured GPU time, and each frame reuses the ones before it.
  Hold still and the picture sharpens to full quality, after which the GPU rests.
- **Dives seek detail:** holding `W` heads for structure near the cursor. Scroll and pinch go exactly
  where you point.

After adding a selector or symbol to `mac/cocoa.blood`, run `just symbols`.

## Licence

[MIT](LICENSE)
