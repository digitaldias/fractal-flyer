# Fractal Flyer

Fly through six fractal worlds on macOS: Mandelbrot, Julia, Burning Ship, Mandelbulb, Mandelbox and an
Apollonian sphere packing. Written in Blood 0.0.25 with no dependencies; the GPU work is Metal.

```sh
just run      # build for this CPU, fully optimised, and fly
just debug    # unoptimised, with Metal validation
just install  # copy the app to ~/Applications
just          # everything else
```

It opens on a guided tour. Steer at any time to take over, `T` to hand control back, `H` for all keys.

## How it works

| Folder | Holds |
| --- | --- |
| `deep/` | 256-bit fixed point, reference orbits and iteration skipping: zoom to 10³⁰ |
| `gpu/` | Metal kernels: escape time, ray marching, temporal upscaling, bloom, film curve |
| `flight/` | cameras, input, flight physics, the tour |
| `hud/` | glass panels and the readout |
| `app/` | window, main loop, frame pacing |
| `mac/` | AppKit and Metal declarations |
| `shot/` | stills, PNG, the icon |

- **Deep zoom:** the CPU follows one point per view with 256 bits; the GPU computes each pixel's tiny
  difference from it in `f32`. The Burning Ship stops at 10¹⁸.
- **Smoothness:** resolution follows the measured GPU time, and each frame reuses the ones before it.
  Hold still and the picture sharpens to full quality, after which the GPU rests.
- **Dives seek detail:** holding `W` heads for structure near the cursor. Scroll and pinch go exactly
  where you point.

After adding a selector or symbol to `mac/cocoa.blood`, run `just symbols`.
