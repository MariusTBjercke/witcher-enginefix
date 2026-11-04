# Fixes index

One entry per runtime change. Fixes (`[fixes]`) change what was broken; QoL changes (`[qol]`) leave
the game as it was unless the player uses them; `[graphics]` is opt-in. Open questions and leads
are in [`../research.md`](../research.md). "Shipped" means the change is in a release; the entry
itself says what was seen in game.

## Crashes and combat

| Entry | What it covers | State | Off switch |
|---|---|---|---|
| [fix1-death-effect-crash.md](fix1-death-effect-crash.md) | Crash at `0x979DF8`, death effect whose creator is gone | Shipped | `[fixes] fix1` |
| [fix14-karma-pool.md](fix14-karma-pool.md) | Crash at `0x9FFFE0`, physics objects freed twice | Shipped | `[fixes] fix14` |
| [fix15-charge-out-of-reach.md](fix15-charge-out-of-reach.md) | Combat lock after a charge released out of reach | Shipped | `[fixes] fix15` |
| [qol8-endurance-blink.md](qol8-endurance-blink.md) | Endurance bar blinks when an attack cannot be paid | Shipped | `[qol] endurance_blink`, `endurance_message` |

## Saves and loading

| Entry | What it covers | State | Off switch |
|---|---|---|---|
| [save-list.md](save-list.md) | Load/save list: Lua batching, fix 4 (thumbnails), fix 7 (warm saves at startup) | Shipped | `[fixes] fix4`, `fix7` |
| [fix5-crc32.md](fix5-crc32.md) | Slicing-by-8 crc32 for saves | Shipped | `[fixes] fix5` |
| [fix8-mip-cache.md](fix8-mip-cache.md) | Cache of the mip levels D3DX builds; fix 9 (texture wait) is in `../research.md`, "Sleep polling waits" | Shipped | `[fixes] fix8`, `fix9` |
| [fix3-effect-cache.md](fix3-effect-cache.md) | Shader effect cache keep-alive | Off: no measured benefit | `[fixes] fix3` |

## Frame pacing, window and input

| Entry | What it covers | State | Off switch |
|---|---|---|---|
| [fix2-main-thread-cpu0.md](fix2-main-thread-cpu0.md) | Main thread pinned to CPU 0 | Shipped | `[fixes] fix2` |
| [fix6-dangly-damping.md](fix6-dangly-damping.md) | Hair damping depends on frame rate | Shipped | `[fixes] fix6` |
| [fix10-cursor-park.md](fix10-cursor-park.md) | Cursor back in the top-left after mouse look | Shipped | `[fixes] fix10` |
| [fix11-inactive-sleep.md](fix11-inactive-sleep.md) | Up to 1 s late after coming back to the game | Shipped | `[fixes] fix11` |
| [fix12-main-menu-shift-cursor.md](fix12-main-menu-shift-cursor.md) | Cursor vanishes in the main menu | Shipped | `[fixes] fix12` |
| [fix13-alt-tab-hotkeys.md](fix13-alt-tab-hotkeys.md) | `bindkey` hotkeys lost after Alt+Tab in exclusive full screen | Shipped | `[fixes] fix13` |
| [qol1-ots-pause-camera.md](qol1-ots-pause-camera.md) | Middle mouse turns the OTS camera in active pause | Shipped | `[qol] ots_pause_mmb_camera` |
| [qol3-borderless.md](qol3-borderless.md) | Borderless window option | Shipped, off by default | `[qol] borderless` |
| [qol6-windows-key.md](qol6-windows-key.md) | Windows key combinations and Print Screen in game | Shipped | `[qol] windows_key` |

## Menus, Lua and scripts

| Entry | What it covers | State | Off switch |
|---|---|---|---|
| [qol2-pause-exit-button.md](qol2-pause-exit-button.md) | "Exit game" in the pause menu | Shipped | none (Lua hook) |
| [qol4-quick-loot.md](qol4-quick-loot.md) | Space = Take all, steps aside for Witcher Quick Loot | Shipped | `[qol] quick_loot` |
| [qol5-skip-intro.md](qol5-skip-intro.md) | Skip the startup movies | Shipped, off by default | `[qol] skip_intro` |
| [qol7-continue.md](qol7-continue.md) | "Continue" in the main menu | Shipped | `[qol] continue_button` |
| [the-source-door.md](the-source-door.md) | Kidnappers' door in "The Source" (NWScript fix) | Shipped | none (Lua hook) |
| [texts.md](texts.md) | The mod's texts in the game's ten languages | Shipped | |

## Graphics

| Entry | What it covers | State | Off switch |
|---|---|---|---|
| [graphics-detail.md](graphics-detail.md) | Longer draw distances, Ctrl+F12 | Shipped, off by default | `[graphics] detail`, `hotkey` |
