# Household retainer QA

Use a disposable local roguetest save and a registered property (including a clear guard post, bed, food, water, locked door, at least two rooms and an adjacent non-property turf). Do not use the live housing records for accelerated round testing. A mapped/admin-spawned guard is adequate for speech and combat tests, but wages require a real, filed employment agreement.

## Contracts and persistence
- Hire a watchman (T1), veteran or huntsman (T2), and knight or battlemage (T3) through the registry. Confirm capacity, higher-tier offers, fee/wage text and identity. Verify a non-owner cannot order or equip them; a ghost or masked owner is not an intruder.
- Change post, bed and provision points. Introduce a guest, revoke their access, and check that guests and patrol waypoints survive restart.
- Give upgraded weapon/armor/ring; reject lower-quality, heavy armor without training and heretical gear. Watch stats change, holster and recover gear after sleep. Restart with weapons both holstered and held at round end.
- Walk through a locked property door to fetch supplies; confirm it locks behind the guard. Make sure a foreign door and cellar cannot be used as a path.
- Confirm Rockhill/Dunworld/roguetest remain separate, and a linked basement saves and loads without a retainer spawning there.

## Non-lootable equipment
- Test strip-panel access as owner, guest and intruder while the retainer is conscious, sleeping, in crit, and dead. Shift-click dressing and equipment offers remain available to the owner; successful donations are permanent.
- Test upgrades: replaced weapons and garments (including attachments) disappear, while failed offers return the incoming item and leave the old item intact. Replace an item while its predecessor is disarmed.
- Disarm a guard or force a hand drop through sleep/stun. People cannot pick up, equip, store, sell, smelt or craft with bound gear; the guard can still recover it and holster/draw normally.
- Add a decoration, quiver and ammunition; try removing them through the aesthetic grid or quiver UI. Fired ammunition must not create recoverable loot. Confirm bow/crossbow attacks and ammunition counts still work.
- Kill, gib, dismiss, evict or desert a retainer. All bound gear disappears, including previously dropped equipment; a successful paladin resurrection does not restore it. Restart after a normal living retainer save and confirm donated gear, decorations and remaining arrows persist only in that retainer's contract.

## Speech and duty
- Say greetings and status phrases in mixed case. "Willy, how are you?", "Willy, what's up?", "Willy, you good?"
- "Willy, add patrol point", then point at a valid floor. Repeat twice, then "Willy, patrol". Reject a point outside the property, on another floor or in a wall; clear the route.
- "Willy, follow me", "Willy, protect me", "Willy, protect [guest's name]", "Willy, hold position", "Willy, return to your post". No following beyond the estate. An escort does not persist to the next round.
- Attack the owner/guest with a hostile mob. Guards converge and one alarm sounds; check the alarm cooldown. Owner starting a fight should not automatically authorize aggression, but "HELP" should call aid. Let the threat leave: no chase beyond the permitted boundaries.
- Have the owner strike the guard and apologize; verify the existing three-strike/two-apology rules, and decreasing morale/loyalty. Do not mix this with practice.
- Huntsman shoots a pointed dummy in bounds, refuses an outside/obstructed target, consumes arrows, accepts refills, swaps to knife in close combat. Battlemage casts native spells only against approved threats. Place allies in firing lines and test a skybridger.
- Veteran/knight should make appropriate group calls with multiple guards and visible opponents. No permanent buffs after combat.

## Sparring
- Draw an ordinary melee weapon, enter combat mode and stand next to the named guard. "Willy, spar with me". Perform normal melee swings; switch between parry/dodge, turn away, step out of reach, and step back in.
- First to five clean touches, 60-second timeout, or fatigue cutoff. No HP/wound, poison, durability, XP, arrows, spell, owner-strike or alarm changes from the practice blows. Stamina should change. Guard uses a melee weapon even if a huntsman/battlemage.
- Try "Willy, stop sparring" or "Willy, return to your post"; repeat immediately after a scheduled windup. A delayed practice swing must not land after cancellation. Normal duty then resumes.
- Try a different player attacking either participant, go out of bounds, toggle combat mode off, ghost, stun, or end the round. Practice should stop and real defense should remain functional.
- Ordinary melee only. Kicks, grabs, spells and projectiles are not part of the exercise. After a normal conclusion, a brief two-second grace prevents an extra melee click from becoming a real blow. Do not test damage with valuable equipment until ordinary sparring is confirmed.

## Wages, morale, loyalty and desertion
- File an employment agreement with a wage of 100m. Ask "Willy, wages". Offer him a stack of 40m using touch/offer intent out of combat. Confirm credit 40m; no coins remain. Pay another 60m via the Rentclerk's Retainer wages option. It should show 100m credit, not rent or Jawbank balance.
- Try wrong coin type, a different owner's retainer, cancelled input, and payment after ending the agreement. No coins should disappear.
- Newly hired retainers get the partial hire round free. Each subsequent completed deployed round advances the three-week clock. After three, 100m credit becomes zero. After another three with no payment, status shows 100m owed. Partial repayment leaves the balance due; clearing it restores morale/loyalty and clears missed wages.
- On a disposable save, accelerate by setting the contract's wage_rounds to 2 in VV, then completing a real round and restarting. Repeat using a negative wage_balance and wage_missed=1 to test a second missed wage. Do not invoke close_rent_round on a normal live round. Check that shutdown alone does not advance wages and that two close calls cannot charge twice.
- Withhold food/water or bed on a test lot, then provision it. Watch retainer_morale (0-100) in VV; it updates every two minutes while active. Retainer_loyalty changes slowly on completed rounds and during owner abuse. Low morale plus low loyalty should refuse optional patrol/escort/practice orders but not actual household defense.
- For desertion testing, use VV on a contracted guard: retainer_wage_missed=2, retainer_wage_balance=-200, retainer_loyalty=25, retainer_desert_at=1 and next_retainer_morale=0. Natural test: two unpaid wage periods and low loyalty, or three severely unhappy completed rounds and very low loyalty. An unhappy guard warns and gets a 15-minute active-service grace. To test rescuing him, clear arrears before deadline and confirm the warning clears.
- When the deadline passes, wait for the guard to be idle and safe on the estate. Verify he leaves, the contract is removed, capacity is freed and all issued and donated gear is destroyed (including disarmed gear, attachments, ammunition and repair kits), then restart and ensure the guard does not respawn.
- Check zero-wage agreements, old contracts without service fields, a retainer unable to deploy, owner on approved leave, and dismissal. Zero-wage contracts do not accrue arrears; unspawned retainers do not accrue wages; active retainers keep working and charging wages during leave.

## Performance
- At least four retainers on one property; repeat with several properties. Exercise patrols, alarms, combat, sleep, sparring and multiple round saves. Monitor NPC subsystem and world tick, runtimes, duplicate contracts, gear, and arrows.

## Front gates and siege relief

- With a leased or owned estate and a sound registered door, say `[name], this is the front gate` and point at the door within 15 seconds. Repeat for additional entrances. An unregistered, foreign, broken or basement door must not be accepted.
- Save/reload the estate: the designation follows the physical saved door and its tenure revision. A replacement door or new tenure must not inherit the designation.
- As a registered guest or household member, approach an adjacent tile. An available guard should walk to the gate, unlock/open it, then secure it around six seconds later, provided nobody occupies its turf. An unknown visitor cannot trigger admission. The existing per-retainer guest list remains authoritative.
- Previously admitted guests lingering beside the entrance should not trigger fresh open/close cycles. Step away and return or ask the guard for entry again to test re-entry.
- During peace, a Knight or Man at Arms without guest authorization should not get automatic admission. Strike a household member with a separate hostile character to start a genuine siege; an eligible garrison character now should be recognized and not warned as an intruder.
- During siege, request entry as a garrison character at the gate. A guard should physically travel there, unlock/open the gate, leave it unlocked, and return to existing combat duties. No other door should be unlocked by this admission and no keys should be issued.
- Have the garrison character attack the household: hostility must override role and guest status for the siege; guards must not treat that character as relief.
- Wait five minutes after the last actual reported attack or sustained engagement: a surviving available retainer should close and lock the designated entrance. A blocked or broken gate must not be magically repaired or closed on an occupant.
- Try `[name], open the gates`, `[name], leave the gates open`, `[name], secure the gates`, and `[name], resume gatekeeping`. Only the household can give these orders. Securing cannot override the active siege relief interval.
- Try `[name], remove front gate` and point at the designated gate. Automatic gatekeeping should cease on that door. Try multiple guards and entrances; a single guard claims each task, and inaccessible gates should time out rather than permanently interrupt combat or normal duties.


## Ejecting defeated intruders
- Fight a retainer inside its estate until the hostile player enters critical condition. The guard should stop attacking, grab the player normally, drag them through a reachable exit, release them fully outside the registered property, and return inside.
- Test a locked registered gate, a large estate with multiple exits, and a blocked exit. No dragging through walls, no entering a neighbouring property, and no indefinite ejection duty if an exit cannot be reached.
- Test two guards attacking the same intruder: only one should claim and drag the defeated player. The remaining defenders continue fighting.
- Test a new attack midway through dragging, the victim recovering from crit or dying, the guard being incapacitated, and the victim being grabbed by another player. Ejection must stop rather than override combat or other grabs.
- Test a critical household member, an unrelated sleeping/unconscious guest and a practice opponent. They should never be ejected by this duty.
- Check normal gate locking and siege relief after the guard returns, and ensure the guard's issued weapons remain in its possession.
