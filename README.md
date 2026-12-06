# FRU-Sim (Mana strats fork)

A solo/offline sim for FFXIV *Futures Rewritten (Ultimate)*, built in Godot 4.7.
This is a fork of [WCGH/FRU-Sim](https://github.com/WCGH/FRU-Sim) (v1.8) that adds the
missing mechanics using the [Tuufless "Mana" strats](https://ffxiv.tuufless.com/mana/fru/).

## Added in this fork
- **P1 Fatebreaker**, played back to back with checkpoints: Cyclonic Break + Utopian Sky,
  Turn of the Heavens, Fall of Faith, Towers.
- **P2**, played back to back with checkpoints: Diamond Dust (ice floor, Sinbound Holy,
  Twin Silence/Stillness), Mirror Mirror, Light Rampant.
- **P3 Ultimate Relativity**: Mana ("Poni Kone") option in the strat menu.
- Sequence dropdown in fight order (scrollable).

Progress and open questions: [docs/ROADMAP.md](docs/ROADMAP.md).

## Running it
The game models, icons, fonts and shaders (`assets/`) come from the game and are **not**
in this repository. See [docs/SETUP.md](docs/SETUP.md) for how to get them, then open the
project in **Godot 4.7**.

## Credits and licence
Original sim by WCGH ([Discord](https://discord.gg/P9adFHADrX)). Strats by Tuufless.
Timings from [cactbot](https://github.com/OverlayPlugin/cactbot).

Licensed under the GNU General Public License v3.0, see [LICENSE](LICENSE).
