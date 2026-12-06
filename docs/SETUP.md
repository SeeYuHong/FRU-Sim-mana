# Project setup

## The problem
- **GitHub source (WCGH/FRU-Sim `main`)** = v1.7, Godot **4.3**, last commit March 2025. **It has no `assets/` folder.** Over 460 `res://assets/...` references (character and boss models, icons, fonts, shaders) point to files that were never committed. A plain clone opens in Godot but scenes are full of missing dependencies and won't run.
- **Latest release v1.8** (fru_sim.exe in a zip from the Releases page) runs on Godot **4.7**, with reworked UI and settings. Its source isn't on GitHub.

## Option A (preferred): ask the author
Contact WCGH (Discord/GitHub) and ask for the full project with assets (ideally v1.8). Mention you want to add P1 Fatebreaker with Mana strats and contribute it back. That gives the cleanest base and a path to an upstream PR.

## Option B: recover the project from the release build
Use **Godot RE Tools (GDRE)**, an open-source tool that rebuilds a Godot project (scenes, scripts, textures, models) from an exported game.
1. Download the latest GDRE release: https://github.com/GDRETools/gdsdecomp/releases (or `scoop bucket add games; scoop install gdsdecomp` on Windows).
2. Download and unzip the latest FRU Sim release.
3. In GDRE: **RE Tools → Recover project…**, select `fru_sim.exe` (or the `.pck` next to it, if there is one), and pick an empty output folder. Or drag the exe onto the GDRE window. CLI: `gdre_tools --headless --recover=fru_sim.exe --output=<dir>`.
4. Read the recovery log. It states the **Godot version the game was built with**. Install exactly that editor version (expected 4.7) and open the recovered `project.godot`.
5. Scripts come back decompiled from bytecode. Comments are lost, but the logic is intact. For code readability, compare with the commented v1.7 GitHub source.
6. Put the recovered project under git (your own repo). **Add `assets/` to `.gitignore`** and never push it publicly. It's game-ripped art the author kept out of Git on purpose. Personal, local use only.

## Option C (fallback): GitHub v1.7 source + assets from the release
If you want the commented v1.7 code on Godot 4.3, recover the release as in option B and copy only its `assets/` folder into a clone of the GitHub repo. Some assets may not match v1.7 exactly (v1.8 updated the player models), so expect some fixing. Only do this if option B causes problems.

## Godot
- Use the exact version from `project.godot` (`config/features`), standard build (not .NET).
- If the editor offers to convert or upgrade the project to a newer version, cancel.
- Blank window or crash on start → known GPU issue. Try switching the rendering method (Project Settings → Rendering → Renderer, or the dropdown at the top right of the editor), e.g. Compatibility, or D3D12 vs Vulkan on 4.7.
- Optional: put the Godot executable on PATH as `godot` so Claude Code can parse-check scripts headless.

## Smoke test
Press F5 in the editor. The sim should open the last-selected sequence. Pick **Sextuple Apocalypse** with the **Mana** strat and play it once. If that works, the project is ready.

## What was actually done (2026-12-04)
- Option B. GDRE v2.7.4 (`Desktop\FFXIV_SIM\tools\gdre-2.7.4\gdre_tools.exe`) recovered `Desktop\FFXIV_SIM\FRU\fru-sim.pck` (v1.8.0) into `Desktop\FFXIV_SIM\FRU\FRU-Sim-v1.8`.
  Command: `gdre_tools.exe --headless --recover=<pck> --output=<dir>`. Result: 1780 files, 885 converted, 0 failed, 0 scripts left undecompiled. Engine: **Godot 4.7.0**.
- Local git repo in that folder. Ignored: `.godot/`, `assets/`, `.autoconverted/`, `gdre_export.log`.
- The v1.7 GitHub checkout (`FRU\test\FRU-Sim`, Godot 4.3) is kept as commented reference code only.
- Godot 4.7 editor: `C:\Users\user\Desktop\FFXIV_SIM\Godot_v4.7-stable_win64.exe` (GUI) and `Godot_v4.7-stable_win64_console.exe` (same folder, use this for headless checks). Version `4.7.stable.official.5b4e0cb0f`.
- Headless import + boot test (2026-12-04): imports cleanly; boots into Light Rampant. Only error: `global_res.gd` preloads `uid://bul486qjg22n4` ("dkt"), which is not in the release and is unused. Harmless.
