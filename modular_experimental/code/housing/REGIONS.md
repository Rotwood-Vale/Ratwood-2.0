# Mapping an estate

Use one `/obj/effect/landmark/property_definition` per estate. Put a
`/obj/effect/landmark/property_region` on each saved turf. The same
`property_id` ties all floors to one record, lease, key and guard allowance.

* Leave `region_id` at `main` for the house. Each Z-level gets its own map.
* Use `region_id = "basement"` for the cellar. Give other disconnected
  rooms distinct region IDs, especially on the same Z. Only main tiles
  are eligible for retainer posts and patrols.
* Map the paired travel tiles with their normal links. They remain part of
  the base map. Keep guard beds and provisions on the guard's own floor.
* Keep the property ID, region labels and existing world coordinates stable.
  Extending a footprint in any direction is fine. Removing or relabelling
  saved tiles blocks restoration. Leave a tile of margin at the north and
  east world edges for the template loader.

## Upgrading an existing save

Back up the housing data directory with the server stopped. Old DMM files
lack absolute coordinates. On the property definition set `legacy_x`,
`legacy_y`, `legacy_z` to the ORIGINAL minima from the old startup bounds.
All previously saved tiles must still be in main. New basement tiles can
be mapped now. If the original bounds are unknown, check the old map first.
The server refuses to guess and blocks that estate's saves on failure.

The first successful shutdown writes a snapshot. The old DMM stays intact.
Each JSON slot holds the complete set of independently anchored TGM maps.
Keep both slots together. The newest intact generation wins. A broken
checksum permits fallback to the other generation. A mapping mismatch
blocks the estate instead of rolling it back. Check the log and restart
after correcting the map. A runtime during application can leave the live
estate partially loaded. Do not open it to play until restored.
Records, contracts and safes still have their own persistence lifecycles.

## Local smoke test

1. Use a fresh ID. Place distinct furniture upstairs and downstairs, one
   estate door, a sealed item, and paired travel tiles. Shut down normally.
2. Extend the main footprint west and the basement south. Restart and check
   the original furniture coordinates, both travel directions, the key, the
   item count and the guard's spawn floor. New tiles retain their map defaults.
3. Save a second generation. On a disposable copy truncate the newer slot
   and check that the previous generation loads with a warning.
4. Restore the backup and remove a saved marker. Verify that restoration
   stops before clearing either room and shutdown leaves both files intact.
