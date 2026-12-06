# P1 Fatebreaker: Mana strat notes

Source: https://ffxiv.tuufless.com/mana/fru/01_fatebreaker/ (Mana PF = "new Lily Doll": Lily Doll strats for P1–3, Nukemaru for P4–5).
Diagrams: `https://ffxiv.tuufless.com/images/ultimates/fru_mana/01/` → `cyclonic_break_01..05` (+`03a` blue / `03b` red), `utopian_sky_01..10` (+`05a`), `fall_of_faith_01..10`, `towers_01..04` (+`03a` blue / `03b` red), `powder_mark_trail.png`. Exact file extensions unknown: check the page HTML.

> **Status: UNVERIFIED.** These notes were made from an automated summary of the page text, without the diagrams. Before building a mechanic, re-read that section of the page, view its diagrams, and fix this file. ⚠️ marks the places most likely to be wrong or incomplete. Record confirmed answers from the user here.

**Role mapping (confirmed by user 2026-12-04):** guide D1/D2/D3/D4 = sim `m1`/`m2`/`r1`/`r2`. MT = `t1`, ST = `t2`.
**General priority used in the guide:** H1, H2, MT, ST, D1, D2, D3, D4.

## Sim split (one selectable sequence each)
| Sequence | Covers | cactbot time |
|---|---|---|
| P1-A Cyclonic Break + Utopian Sky | CB1, Powder Mark Trail, Utopian Sky, Burn Mark, Sinbound Fire/Thunder III, Blasting Zone | 0 – ~52 s |
| P1-B Turn of the Heavens | clone CB2, Turn of the Heavens, Burnt Strike lightning + fire (knockback), Burnout/Blastburn, Floating Fetters, Sinsmoke | ~55 – 80 s |
| P1-C Fall of Faith | conga, 4 tethers, Sinblaze/Sinsmite ×4 | ~95 – 121 s |
| P1-D Towers | Powder Mark Trail, Burnt Strike + knockback into towers, Explosion, enrage | ~128 – 160 s |

Suggested build order: **C (Fall of Faith)** → A → B → D.

## 1. Cyclonic Break (guide steps 1–5)
- Party takes spread spots around the boss. The boss shows a red or blue dragon. ⚠️ Usually fire (red) = pair stacks and lightning (blue) = spreads, so confirm which "Sinsmoke/Sinsmite" resolution each colour means.
- Protean cleaves at each player's position, then repeated cleaves at the previous positions. Alternate positions to dodge.
- Blue: everyone rotates clockwise, and H1, H2, ST, D3, D4 pull back to avoid clipping. Red: tanks/healers rotate anticlockwise, DPS clockwise. ⚠️ Exact spots: see the `cyclonic_break_0x` diagrams.
- Step 5: the 4th hit is **Powder Mark Trail** on the MT (tankbuster + Physical Vulnerability Up + trail debuff). The ST provokes. When the trail debuff expires, it hits that player and the closest player with a large AoE.

## 2. Utopian Sky (steps 6–15)
- The boss glows red or blue: note the colour.
- Step 6: ST and D4 swap spots. 8 clones at the cardinals and intercardinals, each visible only to nearby players. D3 stands away from the MT but close enough to see the NW clone. ⚠️ Need exact standing spots for all 8 roles (diagram `utopian_sky_0x`).
- Step 7: the MT's Powder Mark Trail resolves on MT + ST. 3 clones raise gunblades and fire lines through the middle. The 2 opposite sectors without a line are safe.
- Steps 8–9 (information sharing): if your clone raised its gunblade, go to the middle. If the player opposite you moved in, go to the middle. 6 end up in the middle, and the 2 left outside mark the safe sectors (always opposite each other).
- Step 10: go to your safe sector. **Blue = spread, red = stack.** Group 1 = MT, H1, D1, D3 (north → SW side ⚠️ wording unclear). Group 2 = ST, H2, D2, D4 (south → NE side ⚠️). When spreading, DPS stand 3.5 tick marks from the tanks.
- Sim note: the player only "sees" their own clone. Either show the clone's gunblade only near the player, or show all for practice with an option.

## 3. Turn of the Heavens (guide steps 11–15, inside the Utopian Sky section)
- The boss reappears untargetable in the centre and does another Cyclonic Break: return to the CB spots. A clone appears North and glows a colour: note it.
- Step 12: red and blue circles appear. The circles matching the North clone's colour are the larger AoEs. A clone casts **Burnt Strike (lightning)** east→west. 2 random players get a **Prey** marker + **Fated Burn Mark** (the party wipes if they die).
- Step 13: split into two groups of 4, each with one Prey. North = tanks + healers, South = DPS. If both Preys are in one group, fill North by priority H1, H2, MT, ST, D1, D2, D3, D4. If neither group has one (⚠️ meaning "no Prey in a group"), MT and D1 swap. Stack and wait for **Burnt Strike (fire)** going north→south. Move in after the first hit so the knockback sends you to the edge. **Knockback immunity doesn't work** on this knockback.
- Steps 14–15: the circles resolve (matching colour is bigger), then the 2 Prey stacks.
- Then **Burnished Glory** (raidwide + DoT).

## 4. Fall of Faith (steps 16–26): VERIFIED, full build spec in `fall_of_faith_spec.md`
- Step 16, conga line south of the boss, West → East: **H1, H2, MT, ST, D1, D2, D3, D4**.
- Steps 17–20: 4 tethers go to random players one at a time, each red (fire) or blue (lightning).
  - Tether 1 → just **west** of the boss. Tether 2 → just **east**. Tether 3 → **west**, past tether 1. Tether 4 → **east**, past tether 2.
- Step 21: the remaining 4 untethered players: the 2 westmost join West, the 2 eastmost join East. For a lightning tether, the joiner earlier in H1 H2 MT ST D1 D2 D3 D4 goes North of the tethered player, the other South; the outer tethered player covers the West/East spot (diagram 06/07).
- Resolution (tethered players are immobilised by Floating Fetters):
  - **Lightning** = cleaves at the 3 closest players: spread N, S and outward (W/E) of the rooted tethered player. **Fire** = one shared cleave at the closest player: the other 3 stack outward (toward the edge) of the tethered player.
  - After tether 1 resolves, tether-1 and tether-3 players swap positions. After tether 2, tether-2 and tether-4 swap.
- Then Burnished Glory, then **Powder Mark Trail** (invuln priority: PLD > ST ⚠️ for the sim, just treat it as the ST's tankbuster).

## 5. Towers (steps 27–30)
- 3 towers spawn along the **West or East** edge, 6 soakers total split randomly among them (pip counts).
- Fixed soakers: **H1 = North tower, H2 = Center, D4 = South**. D1, D2, D3 fill the remaining pips: default D1 North, D2/D3 South, adjusting by pip count ⚠️ need the exact adjust rule.
- Step 29: the boss glows for **Burnt Strike**. **Blue = walk straight to your tower. Red = stand in so the knockback pushes you into the towers.**
- Step 30: the ST's Powder Mark Trail resolves, then the towers. Then **Burnished Glory** enrage.

## Misc from the guide
- If your Utopian Sky sector is safe, stand still. Jumping looks like movement and gets misread.
- Burst timing notes (1-min after Utopian Sky, etc.) aren't relevant to the sim.
