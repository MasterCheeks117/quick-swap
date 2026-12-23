# Quick Swap

A script mod for Ratchet & Clank: Going Commando in OpenRAC. It makes weapon
swaps quick, in the style of DOOM Eternal: fire, swap, fire again.

![Ratchet swapping between weapons and firing each one right away](media/quickswap.gif)

Works with all three discs OpenRAC supports: NTSC-U v1.01, NTSC-U v2.00
(Greatest Hits) and PAL (Locked and Loaded).

- **No equip wait:** a weapon can fire as soon as it is in Ratchet's hands. The
  original game makes you wait about 0.4 seconds after every swap, and the
  Tesla Claw a little longer.
- **No recovery wait:** you can swap as soon as the last weapon's shot is out.
  A swap pressed too early is remembered for up to 0.75 seconds; the original
  game ignores it.
- **No lost shots from gloves:** in the original game, a swap right after
  throwing uses up the ammo and nothing comes out. The swap now waits the
  moment it takes to let go (about a third of a second).

## Settings

- **Swap speed:** Instant, Fast (about half the original wait) or Original.
- **Swap out of recovery:** on by default. It covers the last two points above.

## What stays as it was

- Cooldowns do not carry over a swap in the original game either, so swapping
  away and back can beat a slow weapon's reload. With this mod that is faster.
- The Chopper and the Zodiac still wind up before they fire, and the Chopper
  finishes its throw before you can swap.
- Weapons you steer keep the controls until you are done: the Visibomb Gun, the
  Spiderbot Glove, and the Hoverbomb Gun while you hold fire.
- The wrench and the gadgets keep their own timing. The one difference: right after
  throwing with a glove, swapping to them also waits for the throw.

## Install

In the OpenRAC launcher, choose Going Commando, open **Mods**, then **Add a mod**
and pick the release's `.zip`. Or use **Add from a link** with this repository's
address.

## Notes

- In multiplayer, everyone in the party needs the mod with the same settings.
- Made with AI assistance (Claude).
- MIT license.
