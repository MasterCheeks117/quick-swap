# Quick Swap

DOOM Eternal style weapon swapping for Ratchet & Clank: Going Commando on
[OpenRAC](https://openrac.dev). Fire, swap, and fire again right away.

![Ratchet swapping between weapons and firing each one right away](media/quickswap.gif)

## What it does

| | Original game | With Quick Swap |
|---|---|---|
| **From swap to first shot**, most weapons | About 0.4 seconds | Just over 0.1 seconds |
| **Swapping while a weapon recovers** | The swap is ignored | You swap as soon as the shot is out |
| **Swapping right after a glove throw** | The ammo is spent, but nothing comes out | The throw finishes, then you swap |

If you press swap a little too early, the mod remembers it for up to 0.75 seconds
and swaps as soon as it can.

There are no new buttons: swap with quick select as you always do. A weapon you
keep in hand fires at its normal rate.

## Install

1. In the OpenRAC launcher, select **Going Commando**.
2. Open **Mods**, choose **Add from a link** and paste:

   ```text
   https://github.com/MasterCheeks117/quick-swap
   ```

3. Install it, switch it on and start the game. If the game was already running,
   restart it.

You can also download the `.zip` from the
[latest release](https://github.com/MasterCheeks117/quick-swap/releases/latest)
and add it with **Mods**, **Add a mod**.

## Settings

Change these on the mod's row in the launcher's **Mods** tab. They apply the next
time you start the game.

| Setting | Default | Choices | What it does |
|---|---|---|---|
| Swap speed | Instant | Instant, Fast, Original | How soon a weapon can fire after you swap to it. Fast is about half the original wait. |
| Swap out of recovery | On | On, Off | Swap as soon as the shot is out, remember a swap pressed too early, and let glove throws finish first. |

## Good to know

- **Cooldowns:** the original game already forgets a weapon's cooldown when you
  swap away. Swapping away and back can beat a slow weapon's reload, and this mod
  makes that faster.
- **Wind-ups stay:** the Chopper and the Zodiac still wind up before they fire,
  and the Chopper finishes its throw before you can swap.
- **Weapons you steer:** the Visibomb Gun, the Spiderbot Glove, and the Hoverbomb
  Gun while you hold fire keep the controls until you are done.
- **Wrench and gadgets** keep their own timing. Swapping to one right after a
  glove throw waits for the throw.

## Compatibility

Works on all three discs OpenRAC supports, each played by hand and checked with
scripted input in the game:

- NTSC-U v1.01
- NTSC-U v2.00 (Greatest Hits)
- PAL (*Locked and Loaded*)

Also good to know:

- **OpenRAC:** tested on 1.2.0 for Windows. It is a script mod, so the same file is
  meant to run on every system OpenRAC supports.
- **Multiplayer:** not tested yet. Everyone in the party needs the same version of
  the mod with the same settings.

## How it works

Going Commando makes a weapon wait in Ratchet's hand before it can fire, and it
ignores swaps while the weapon in hand is still firing or recovering. Quick Swap
is a small [Luau script](main.luau) that runs after each game tick in OpenRAC's
sandbox. It skips that wait, and asks for an ignored swap again once the shot is
out. PAL runs at 50 Hz, so it has its own timings. No game files are included.

## Feedback

Found a bug or have an idea? Open an
[issue](https://github.com/MasterCheeks117/quick-swap/issues) and say which disc
and which weapons you were using. Reports from multiplayer are especially
useful.

## Credits and license

By MasterCheeks117, made with AI assistance (Claude). [MIT license](LICENSE).
