IAEA Project: Nuclear Sanctions + RHAI — READY CLEAN BUILD
Generated: 2026-06-30 14:37:30

This is the current stable clean build based on Stage 4D.
No debug force is enabled.

Included stable features:
1. Nuclear Fission / nuclear project surveillance.
2. Manhattan / Ivy / nuclear weapon project detection.
3. One-time anti-nuclear crisis when nuclear weapon production starts.
4. Coalition emergency wars against the nuclear project owner.
5. Tank spawning outside target borders near the target city.
6. Controlled pressure reinforcements, maximum 2 crisis tanks per participant.
7. Crisis ending when target obtains nuclear / thermonuclear WMD.
8. Peace retry after crisis end until wars close.
9. Nuclear sanctions after a player has a WMD:
   - gold tax = about 10 percent of positive gold yield each turn.
10. Nuclear influence bonus is calculated and stored/logged:
   - normal nuclear: +5 first, +1 each extra.
   - thermonuclear: +7 first thermo, +1 each extra thermo, +1 each normal.

Not included yet / intentionally not forced:
1. Real diplomatic influence/favor application. It is calculated, but final API needs a probe before applying.
2. Forced unit cleanup after crisis. Previous cleanup experiments were unstable, so they are not in this clean build.
3. Forced tactical AI orders. Civ VI Lua does not expose reliable tactical AI control; pressure works through spawned units/reinforcements.

Known stable baseline:
Stage 4A crisis system + Stage 4D sanctions throttling.

Do not use old unstable test branches:
Stage 3L, Stage 3M, Stage 3N, Stage 3O.
