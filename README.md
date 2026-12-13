# gfx-research-water-reflections

[![C++20](https://img.shields.io/badge/C%2B%2B-20-00599C.svg)](https://en.cppreference.com/w/cpp/20)
[![OpenGL 4.6](https://img.shields.io/badge/OpenGL-4.6-5586A4.svg)](https://www.opengl.org/)
[![CMake](https://img.shields.io/badge/CMake-3.25%2B-064F8C.svg)](https://cmake.org/)

A screen-space water renderer for comparing guarded Newton refinement and projective bisection. A geometry-based first-hit reference separates missed intersections from incorrect ones.

[Scenes](#scenes) · [Method](#method) · [Build](#build) · [Controls](#controls) · [Experiments](#experiments) · [References](#references)

| Sail Cove | Beacon Bay |
|:---:|:---:|
| [![Striped sails and a wooden jetty reflected in a blue cove.](docs/sail-cove-oblique.webp)](docs/sail-cove-oblique.webp) | [![A sailboat and a lighthouse reflected in the bay at sunset.](docs/beacon-bay-oblique.webp)](docs/beacon-bay-oblique.webp) |
| Follow the mast and sail edges across the ripples. | Inspect the reflection of the striped lighthouse. |

Select either render to open the full 3840 × 2160 image.

## Scenes

In **Scene** select *Gallery / Sails at noon* or *Gallery / Evening beacon*. Use **Restore figure preset** to reset the settings. **Camera preset** selects one of three views. **F9** saves the current frame without controls.

The gallery script uses the project's Python environment and generates shaded and reflection-only images for the geometry reference, projective bisection and guarded Newton. Use `python tests/harbour_accuracy.py results/harbour_accuracy.csv` to score three methods at 12 and 48 steps in all six views. The output path must be new. For the image export the ray budget is 48 for the two approximate methods. The water parameter is 0.14. For calm water add `--flat` to the executable command. Boats, piers and shoreline objects use the same intersections for scene rendering and the reference. Sky and distant ridges are environment shading. See `frames.json` for the settings. The regular study plans exclude the harbours. The optional `python tests/gallery_gl_test.py` checks both harbours and regression cases on an OpenGL context.

### Export

Run the script in PowerShell for all cameras. The second command reproduces the two oblique views above. The script defaults to 3840 × 2160. Use `-Width 1920` for a quick check or `-Exe` to select another executable.

```powershell
.\export_gallery.ps1
.\out\build\gfx-research-water-reflections.exe --gallery --width 3840 --view oblique --budget 48 --out results/gallery
```

## Method

Let $\mathbf x(t)=\mathbf o+t\mathbf d$ be the reflected ray, $\pi$ be the camera projection and $z_g$ the first visible depth in the G-buffer. The screen-space bracket and the tangent-plane refinement use

```math
\begin{aligned}
f(t)&=z_v(\mathbf x(t))-z_g(\pi(\mathbf x(t))),&
f(t_-)&<0\le f(t_+),\\
t_{\rm plane}&=\frac{\mathbf n_s\cdot(\mathbf p_s-\mathbf o)}{\mathbf n_s\cdot\mathbf d},&
t_{\rm secant}&=\frac{t_- f(t_+)-t_+ f(t_-)}{f(t_+)-f(t_-)}.
\end{aligned}
```

Refinement admits proposals inside the current interval, with midpoint fallback. The recovery variant continues coarse projective stepping after an unresolved bracket while respecting one four-probe refinement budget for the entire ray. The pixel-stepped DDA control increments by one major-axis pixel in projected space and uses the same depth-acceptance tolerance. Geometry rays classify first hits as visible, hidden or off-screen, with a separate sky class for miss rays.

## Build

Use CMake 3.25 or newer, a C++20 compiler, Ninja, Python 3.10 or newer and a desktop OpenGL 4.6 driver. CMake detects a sibling `gfx-research-base` checkout and downloads missing dependencies into its `thirdparty` directory. Use Python and C++ toolchains of the same architecture. The build prepares a virtual environment from `requirements.txt`.

```powershell
python -m pip install jinja2
cmake -S . -B out/build -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build out/build --parallel
ctest --test-dir out/build --output-on-failure
.\out\build\gfx-research-water-reflections.exe
```

Run these commands from the repository root. For a different Base location, pass `-DGFX_RESEARCH_BASE_LOCAL_PATH=path/to/gfx-research-base` at configuration time. On Linux, launch `./out/build/gfx-research-water-reflections`.

## Controls

Launch `gfx-research-water-reflections.exe` for the Effect, Scene, Camera, Tests and Capture tabs. Use the Effect tab to switch traversal, ray budget and display diagnostics. `F9` captures the current view.

## Experiments

```powershell
.\out\build\gfx-research-water-reflections.exe --study run --profile smoke --out results/ssr-smoke
.\out\build\gfx-research-water-reflections.exe --study run --profile paper --out results/ssr-paper
.\out\build\gfx-research-water-reflections.exe --study analyze results/ssr-paper
```

The paper profile tests eight methods at 12, 20, 32, 48 and 96 coarse steps. It records linear RGB RMSE, object-ID recall, distance-only rejections and false hits. Quality and timing overlap at 640 × 360. Selected timing cases also run at 720p and 1080p.

| Output | Contents |
|---|---|
| `report/quality.csv` | Per-view metrics, including correct ID outside the distance tolerance and same-object distance p95 |
| `report/held_out_matched_cost.csv` | RGB RMSE at no greater measured cost for projective bisection, secant and pixel DDA |
| `quality/` | Geometry visibility classification, reference and measured signals |
| `timing/` | Randomized per-block GPU elapsed samples |

The paper analysis treats the tilted panel as a transfer case. Screen-space misses on hidden and off-screen geometry remain a measured limitation of the available depth buffer.

## References

1. Morgan McGuire and Michael Mara. [Efficient GPU Screen-Space Ray Tracing](https://jcgt.org/published/0003/04/04/). JCGT, 2014.
