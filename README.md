# Compact Move Levels

[Ironmon Tracker](https://github.com/besteon/Ironmon-Tracker) extension. Replaces the `Moves x/y (z)` header with a list of the next few upcoming move levels.

![Compact Move Levels in action](screenshots/1.png)

Shows up to 5 levels. Colors:

- Yellow on the first one when you're one level away from learning it (same yellow the Tracker already uses).
- Teal on any level past the mon's lowest level-up evolution, so you can see at a glance which moves you'd skip if you evolved.

Falls back to the normal header when there are fewer than 2 upcoming moves. Enemy mons in trainer battles also keep the normal header.

## Install

In the Tracker, open the Extensions screen and click **Install a new extension**. Paste this repo's URL:

```
https://github.com/yukisaka0/compact-move-levels-extension
```

Then enable the extension in the list.

Manual fallback: download `CompactMoveLevels.lua` from this repo, drop it into your Tracker's `extensions/` folder, then enable it in the Tracker UI.
