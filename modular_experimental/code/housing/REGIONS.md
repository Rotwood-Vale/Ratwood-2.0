# Mapping an estate

Use one `/obj/effect/landmark/property_definition` per estate. Put a
`/obj/effect/landmark/property_region` on each saved turf. The same
`property_id` ties all floors to one record, lease, key and guard allowance.

* Leave `region_id` at `main` for the house. Each Z-level gets its own map.
* Use `region_id = "basement"` for the cellar. Give other disconnected
  rooms distinct region IDs, especially on the same Z. Only main tiles
  are eligible for retainer posts and patrols.
* Map the paired travel tiles with their normal links. They remain part of
  the base map. Put the surface estate basement ladder on a registered main
  turf and its exit on a registered basement turf of the same property.
  The surface ladder blocks descent until a holder has met the entry-payment
  requirement; the basement exit remains usable even after repossession.
  Keep guard beds and provisions on the guard's own floor.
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

## Map-specific registries

The loaded base map determines the save prefix for the entire round:
`rockhill--`, `dun_world--`, or `roguetest--`. Other base maps
get a stable hashed prefix. Detached floors keep their base map's prefix.
Map votes select the next round and never change the active registry.

Property IDs are still local to their map. You can use `guardtest` on
both maps without sharing the estate. The snapshots, records (including
mortgages and employment contracts), archive, safe slots and housing
Jawbank balance/payment ledger each use the same prefix. Only the active
map's payment clocks advance. Approved leave still expires on its stated
real-world date. Document IDs start independently in each registry.

**Before the first boot with this change**, stop the server and back up
`modular_experimental/data/housing`. If all existing unprefixed saves
belong to Roguetest, from the repository root run:

    py tools/migrate_housing_map.py roguetest
    py tools/migrate_housing_map.py roguetest --apply

On Linux use `python3` in place of `py`. Substitute `rockhill` or
`dun_world` only if all of the old data belongs to that map. The first
command previews the moves; the second moves the files, including
treasury, documents, backups and both snapshot slots. It refuses to merge
with an already populated destination. If old data spans multiple maps,
sort it manually from a backup, keeping each map's matching payment
ledger and archive with its records. There is deliberately no runtime
fallback to unscoped files, since that could duplicate ownership and cash.
Existing keys from the unscoped registry need to be reissued after migration.

### Rotation smoke test

1. Use the same property ID in two test maps. Buy or lease the estate on
   map A, hire a guard, pay rent and put a distinctive item in the safe.
   Save normally. Note the registry balance, archive and rent clock.
2. Start map B. The estate is vacant and map A's safe, guard, archive and
   Jawbank balance do not appear. Acquire it separately and save.
3. Return to A. Its ownership, guard, safe and furnishing snapshots are
   intact. Only completed rounds on A count toward payment deadlines.
   Check the startup log for the active namespace on each boot.

## Administrative recovery after live play

Do not use the snapshot fallback as a rollback command for a robbed or
damaged estate. Both slots include eligible furniture and loose items, not
just the building shell. The live loader clears saved object types and
applies a complete DMM; it is intended for startup, not selective repair.
Restoring an older map may recreate items that left the estate, and may
delete legitimate additions. Safe slots, construction receipts/demolition
markers, contracts, payments and retainer equipment are authoritative
separate records and must not be rewound independently.

Until a selective restoration tool is implemented, use an offline copy
to inspect a previous generation, verify the map scope and property ID,
then repair only the affected walls, floors and immovable ordinary fixtures
in the live map under staff supervision. Never spawn the contents of
containers or safes from historical data. Do not copy paid fixture objects
from a DMM; their receipts govern whether they exist. Keep a backup and
record the affected coordinates/reason in the admin log. A future tool
must preview a strict structural allowlist, skip occupied/changed tiles,
preserve existing contents and native lock state, support cancellation
before application, and never write older financial or item records.

## Household and alarm smoke test

- Create a paid estate and invite a second character while both stand
  at the Rentclerk. Decline once, then accept; check the registry list and
  member key, door registration, defense and ordinary guard speech. Verify
  that only the owner can dismiss a guard or administer tenure.
- Remove the member. Verify old keys for both accounts no longer unlock
  estate doors, remaining members can request new keys, and previously
  paid blueprint orders and rent/mortgage accounts still work. A separately
  granted guest permission is independent of household membership.
- Save/restart and verify members, key reissuance, and repossession clearing
  membership. Invite a builder temporarily; verify ordinary structure
  crafting, turf crafting and architecture matrices reject an outsider
  without spending materials, including if permission is revoked mid-craft.
- Order and fully pay for the alarm bell. Assemble on three planks and
  three iron ingots in the main estate. Verify no second bell can be
  ordered or redeemed while the first is active. Trigger a real combat
  alert; test audible range, cooldown, hand activation by a member, restart
  and destruction persistence. No Nexus or fuel is required.


## Basement ladder smoke test

- Use linked estate basement ladders on main and basement regions with the
  same property ID. Test both clicking and stepping onto the surface ladder
  while vacant: neither should allow descent. Peering through should also fail.
- File a mortgage or deed without making the required deposit/full purchase
  payment. Descent must remain blocked. Pay the entry amount (the down
  payment for a mortgage or the whole price for a deed) and test again.
- Sign a valid lease. The ladder should open according to the existing lease
  entry-payment rules; guests and other visitors can use an occupied estate's
  unlocked ladder without holding a property key.
- While a player is downstairs, repossess the estate. They must still be
  able to ascend, but not descend again. Repeat repossession during the climb
  delay on the surface: the player and any pulled object must remain outside.
- Test disconnected surface and cellar rooms on the same Z-level, as well
  as different Z-levels. The region label, not world height, controls access.


## Barkus: unique basement discovery

Map exactly one `/mob/living/simple_animal/pet/dog/corgi/estate_barkus`
inside a holding's registered `basement` region. Use the existing
`/obj/structure/fluff/traveltile/estate_basement/barkus` on the surface
if you want the barking clue. No new landmarks are required.

- Start an unclaimed estate: Barkus stays in its cellar and cannot be
  coaxed out, grabbed or made incorporeal before adoption. Normal local
  wandering, food and banter remain available.
- Acquire the estate and meet its entry-payment requirement. A household
  member entering Barkus's line of sight within four tiles should adopt
  him once. A guest or intruder cannot adopt him. The discovery is written
  immediately to the map-scoped housing documents directory.
- Leave the cellar normally or carry Barkus upstairs. Once the family
  leaves, the discovered dog moves to a free main-region tile near the
  entrance. On subsequent rounds the mapped dog starts upstairs after
  restoration. A blocked main region is retried rather than spawning
  him inside furniture or another property.
- Verify that the holder, household members and guests authorized in
  retainer contracts can say 'Barkus, walkies?' or receive fortune rolls;
  outsiders cannot. Revoke a guest while Barkus is following: he should
  cease following. All ordinary dog behavior continues after adoption.
- Let him follow a family member outside. After losing interest he walks
  home if nearby, or uses the archmage teleport at 25+ tiles from a safe
  home tile, on another Z-level, or after three failed nearby routes.
  Both ends play the teleport sound. Test a locked gate, a blocked estate,
  a carried/pulled dog, and an active walkies order: no occupied landing,
  passenger teleport or interruption of an ongoing walk should occur.
- Kill the original Barkus (before or after adoption), including while
  away from the property, and restart: no Barkus should spawn from that
  map placement again. Mirror images do not affect the estate record.
  Repossession, sale and snapshot restoration do not reset either marker.
- Admin-spawned test dogs outside a basement remain nonpersistent. Two
  mapped Barkus mobs in the same basement must not produce two companions.
  Retain both Barkus marker files with housing records when migrating
  or backing up the map. A deliberate staff reset requires removing the
  relevant map-scoped marker files while the server is stopped.

## Royal Seal of Permanence approval
- As Landwarden, use the seal on an eligible weapon or armour piece and confirm the request. Verify the item is not sealed, cannot be put into a persistent safe, and does not enter an estate snapshot while pending.
- A staff member with full admin rights should receive a Review link with VV access; the Admin > Permanence Seal Requests verb lists pending requests even if no admin was present at submission. A non-admin must not be able to review/resolve a link.
- Deny one request and verify the Landwarden is notified and cannot resubmit that same item this round. Approve another and verify only that item gains the seal, persists in an estate or safe, and restores with zero resale value.
- Open the same request on two admin clients; resolve on the first, then attempt the opposite decision on the second. Only the first resolution must apply. Repeat with a deleted or newly ineligible item, and at round end: approval must fail.
- Requests expire at round end. Ordinary unapproved combat gear (including protective helmets with no armour skill class) must not enter persistent safes. A previously approved safe record should load; a legacy unsealed weapon/armour safe record must remain on disk but not spawn an item under the new policy.

## Ownership limits and payment lifecycle
- Attempt to file a second lease, purchase or mortgage for the same account on the same map, including a different character. It must fail even before a mortgage deposit is paid. Household membership alone does not count. Existing duplicate holders retain their properties but cannot acquire another until all are surrendered.
- At the Rentclerk and registry Jawbank, pay up to the arrears plus the next 15 rounds of rent or land tax. An extra coin stack must be refused intact, including after reloading the registry. Existing over-cap balances are not confiscated. Mortgage purchase balances remain payable in full.
- Verify 2% owner tax every three payment rounds (50/150/250m at tier minima). A migrated record's previous 1% assessments and all existing payments must survive reload unchanged.
- Leave a rented, mortgaged or owned estate unpaid until its existing delinquency threshold. An automatic notice must grant three additional completed payment rounds. Verify payment cures the notice, the notice survives restart, approved leave pauses the clock, pending leave protects repossession, and the registry never evicts before the grace period expires. A later manual notice remains protected by its own deadline.
- Complete grace without curing: property becomes vacant, keys and household access are revoked, retainers are dismissed, buildings and possessions remain. Verify the old owner can no longer pay or spawn there.
- Select Surrender property at the Rentclerk. Cancel leaves everything intact; confirming as the holder forfeits payments, preserves belongings and rekeys the vacant property. Household members must not be able to surrender it. Reacquire another property after surrender and ensure the old payment account cannot affect the new tenancy.

## Round-end security structure repairs
- Damage an anchored repairable wooden door, barred gate and window within registered estate tiles (including an upper floor or basement). Break one without destroying it. Complete a round and restart normally: surviving structures must be restored to full integrity, with broken lock/repair state cleared and normal collision/opacity restored. Existing key identity, lock setting, door names and reinforcements must not change.
- Fully destroy another door/window; it must stay missing. Do not repair non-repairable ruins, unanchored objects, furniture, walls, or structures outside the estate. Missing items and stolen contents must not return. Quarantined properties must not be modified.
- A damaged but still-open door must remain open during maintenance; a broken barred gate must remain transparent when repaired. An occupied door tile must not be closed onto a living mob.
- Confirm that no repair runs while the round is ongoing or during an incomplete-round shutdown. No material items are generated by the repair pass.
