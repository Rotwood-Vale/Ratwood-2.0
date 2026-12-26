/// Embedding for a lodged arrow: it stays until pulled out, which takes time and hurts. Heads differ in bleed and tearing.
#define ARROW_EMBEDDING(bloodloss, removal_pain) list("embedded_fall_chance" = 0, "embedded_unsafe_removal_time" = 15, "embedded_bloodloss" = bloodloss, "embedded_unsafe_removal_pain_multiplier" = removal_pain)

//parent of all bolts and arrows ฅ^•ﻌ•^ฅ
/obj/item/ammo_casing/caseless/rogue
	firing_effect_type = null
	icon = 'icons/roguetown/weapons/ammo.dmi'
	var/ammo_weight = 1 // Weight cost in a quiver. Default 1, heavy ammo costs more.

/obj/item/ammo_casing/caseless/rogue/get_mechanics_examine(mob/user)
	. = ..()
	. += span_info("Projectiles have maximum and minimum falloff ranges, with particular falloff factors for damage.")
	. += span_info("If the target is hit between the maximum and minimum tile range, then the full force is delivered.")

//bolts ฅ^•ﻌ•^ฅ

/obj/item/ammo_casing/caseless/rogue/bolt
	name = "bolt"
	desc = "A durable iron bolt that will pierce a skull easily."
	projectile_type = /obj/projectile/bullet/reusable/bolt
	possible_item_intents = list(/datum/intent/dagger/cut, /datum/intent/dagger/thrust)
	caliber = "regbolt"
	icon = 'icons/roguetown/weapons/ammo.dmi'
	icon_state = "bolt"
	dropshrink = 0.6
	max_integrity = 10
	force = 10

/obj/item/ammo_casing/caseless/rogue/bolt/bronze
	name = "bronze bolt"
	desc = "Bronze and wood, fitted by-hand to fashion a bolt's fuselage. The \
	design, perfected over a millennium of trial-and-error, sails with tremendous haste."
	icon_state = "bronzebolt"
	projectile_type = /obj/projectile/bullet/reusable/bolt/bronze

/obj/item/ammo_casing/caseless/rogue/bolt/ancient
	name = "ancient bolt"
	desc = "An ancient bolt, tipped with polished gilbranze. The razor-thin tip resembles a sabot more than an arrowhead; something that most alloys cannot reliably withstand."
	icon_state = "ancientbolt"
	projectile_type = /obj/projectile/bullet/reusable/bolt/ancient

/obj/item/ammo_casing/caseless/rogue/bolt/decrepit
	name = "decrepit bolt"
	desc = "An ancient bolt, tipped with frayed bronze. It lacks the luster that it once held, many centuries ago."
	icon_state = "ancientbolt"
	projectile_type = /obj/projectile/bullet/reusable/bolt/decrepit
	color = "#bb9696"

/obj/item/ammo_casing/caseless/rogue/bolt/blunt
	name = "practice bolt"
	desc = "A crossbow bolt headed with a padded wad. More annoying than deadly."
	projectile_type = /obj/projectile/bullet/reusable/bolt/blunt
	possible_item_intents = list(/datum/intent/mace/strike)
	icon_state = "bolt_blunt"
	force = 5

/obj/item/ammo_casing/caseless/rogue/bolt/heavyblunt
	name = "heavy blunt bolt"
	desc = "A crossbow bolt with a fat metal head. Built to break bones."
	projectile_type = /obj/projectile/bullet/reusable/bolt/heavyblunt
	possible_item_intents = list(/datum/intent/mace/strike)
	icon_state = "bolt_blunt_heavy"
	force = 10

/obj/projectile/bullet/reusable/bolt
	name = "bolt"
	damage = 70
	damage_type = BRUTE
	armor_penetration = PEN_HEAVY
	icon = 'icons/roguetown/weapons/ammo.dmi'
	icon_state = "bolt_proj"
	ammo_type = /obj/item/ammo_casing/caseless/rogue/bolt
	range = 15
	hitsound = 'sound/combat/hits/hi_arrow2.ogg'
	embedchance = 100
	woundclass = BCLASS_PIERCE
	flag = "piercing"
	speed = 0.5
	npc_simple_damage_mult = 2

//more speed and damage vs NPCs but less pen
/obj/projectile/bullet/reusable/bolt/bronze
	damage = 70
	armor_penetration = PEN_MEDIUM
	ammo_type = /obj/item/ammo_casing/caseless/rogue/bolt/bronze
	icon_state = "bronzebolt_proj"
	npc_simple_damage_mult = 3
	speed = 0.15

/obj/projectile/bullet/reusable/bolt/decrepit
	damage = 40
	armor_penetration = PEN_LIGHT
	ammo_type = /obj/item/ammo_casing/caseless/rogue/bolt/decrepit

/obj/projectile/bullet/reusable/bolt/ancient
	ammo_type = /obj/item/ammo_casing/caseless/rogue/bolt/ancient

/obj/projectile/bullet/reusable/bolt/blunt
	damage = 25
	armor_penetration = PEN_NONE
	embedchance = 1//freak accident
	woundclass = BCLASS_BLUNT
	ammo_type = /obj/item/ammo_casing/caseless/rogue/bolt/blunt
	hitsound = 'sound/combat/hits/blunt/woodblunt (2).ogg'
	speed = 0.3

/obj/projectile/bullet/reusable/bolt/heavyblunt
	damage = 70
	armor_penetration = PEN_HEAVY
	embedchance = 2//freak accident
	woundclass = BCLASS_BLUNT
	ammo_type = /obj/item/ammo_casing/caseless/rogue/bolt/heavyblunt
	hitsound = 'sound/combat/hits/blunt/woodblunt (2).ogg'
	icon_state = "bolt_blunt_proj"
	speed = 0.25

/obj/item/ammo_casing/caseless/rogue/bolt/blacksteel
	name = "blacksteel bolt"
	desc = "A magnificent bolt of blacksteel, sharp enough to pierce straight through plate armor."
	projectile_type = /obj/projectile/bullet/reusable/bolt/blacksteel
	possible_item_intents = list(/datum/intent/dagger/cut, /datum/intent/dagger/thrust)
	caliber = "regbolt"
	icon_state = "blacksteelbolt"

/obj/projectile/bullet/reusable/bolt/blacksteel
	name = "blacksteel bolt"
	damage = 70
	armor_penetration = PEN_BSTEEL
	icon_state = "blacksteelbolt_proj"
	ammo_type = /obj/item/ammo_casing/caseless/rogue/bolt/blacksteel
	embedchance = 80
	npc_simple_damage_mult = 6 //..or 420 damage against a mindless mob.

/obj/projectile/bullet/reusable/bolt/on_hit(atom/target)
	. = ..()

	var/mob/living/L = firer
	if(!L || !L.mind)
		return

	var/skill_multiplier = 0

	if(isliving(target)) // If the target theyre shooting at is a mob/living
		var/mob/living/T = target
		if(T.stat != DEAD) // If theyre alive
			skill_multiplier = 4

	if(skill_multiplier && can_train_combat_skill(L, /datum/skill/combat/crossbows, SKILL_LEVEL_EXPERT))
		L.mind.add_sleep_experience(/datum/skill/combat/crossbows, L.STAINT * skill_multiplier)

//arrows ฅ^•ﻌ•^ฅ

/obj/item/ammo_casing/caseless/rogue/arrow
	name = "arrow"
	desc = "Some devices are so simple in their nature and austere in their scope \
	that they feel as if they've sprung into being without mortal intervention. \
	Consult your gods."
	projectile_type = /obj/projectile/bullet/reusable/arrow
	caliber = "arrow"
	icon = 'icons/roguetown/weapons/ammo.dmi'
	icon_state = "arrow"
	force = 10
	dropshrink = 0.6
	possible_item_intents = list(/datum/intent/dagger/cut, /datum/intent/dagger/thrust)
	max_integrity = 10
	embedding = ARROW_EMBEDDING(1, 10)

/// Working an arrow out of yourself takes a moment. Someone else can pull it straight out.
/obj/item/ammo_casing/caseless/rogue/arrow/get_embed_removal_time(mob/user, mob/living/target)
	if(user != target)
		return 0
	return ..()

/// Lodged arrows are drawn from their projectile's sprite.
/obj/item/ammo_casing/caseless/rogue/arrow/get_embedded_overlay_state()
	var/obj/projectile/arrow_type = projectile_type
	return arrow_type ? initial(arrow_type.icon_state) : null

/obj/item/ammo_casing/caseless/rogue/arrow/blunt
	name = "blunt arrow"
	desc = "For when you really need to kill a zad."
	icon_state = "arrow_blunt"
	projectile_type = /obj/projectile/bullet/reusable/arrow/blunt
	force = 5
	possible_item_intents = list(/datum/intent/mace/strike)

/obj/item/ammo_casing/caseless/rogue/arrow/stone
	name = "stone arrow"
	desc = "A simple dowel sports lashed flint knapped and honed to a razor edge. Folk \
	wisdom holds that these cut finer than iron heads, but they tend to shatter \
	on impact with armor."
	max_integrity = 5
	projectile_type = /obj/projectile/bullet/reusable/arrow/stone

/obj/item/ammo_casing/caseless/rogue/arrow/bronze
	name = "bronze flight arrow"
	icon_state = "bronzearrow"
	desc = "Bronze, quenched and batonned onto a feathered stick. The stories scribed along its imperfect edge could fill a hundred tomes; lost to antiquity, but remembered through sheer generational instinct."
	max_integrity = 8
	projectile_type = /obj/projectile/bullet/reusable/arrow/bronze

/obj/item/ammo_casing/caseless/rogue/arrow/iron
	name = "iron broadhead arrow"
	icon_state = "ironarrow"
	desc = "Bundles of steam straightened dowels are notched at one end and fastened \
	to iron-heads on another. With flight feathers lashed it will fly true to its \
	shooters will."
	projectile_type = /obj/projectile/bullet/reusable/arrow/iron
	// Barbed: bleeds more and tears coming out.
	embedding = ARROW_EMBEDDING(1.5, 15)

/obj/item/ammo_casing/caseless/rogue/arrow/iron/decrepit
	name = "decrepit broadhead arrow"
	desc = "An arrow; one end, tipped with flattened and frayed bronze - the other, inlaid with decayed feathers. The alloy's decrepity forces it to burst into shrapnel upon impact, shredding flesh."
	icon_state = "ancientarrow"
	projectile_type = /obj/projectile/bullet/reusable/arrow/iron/decrepit
	color = "#bb9696"

/obj/item/ammo_casing/caseless/rogue/arrow/steel
	name = "steel bodkin arrow"
	icon_state = "steelarrow"
	desc = "Bundles of steam straightened dowels are notched at one end and fastened \
	to steel-heads on another. Crafted for more well-prepared targets."
	projectile_type = /obj/projectile/bullet/reusable/arrow/steel
	// Narrow point: a cleaner wound.
	embedding = ARROW_EMBEDDING(0.75, 8)

/obj/item/ammo_casing/caseless/rogue/arrow/steel/ancient
	name = "ancient bodkin arrow"
	desc = "An arrow; one end, tipped with a sharpened rod of polished gilbranze - the other, inlaid with feathers. The razor-thin tip resembles a sabot; an alloyed sliver that can punch straight through steel."
	icon_state = "ancientarrow"
	projectile_type = /obj/projectile/bullet/reusable/arrow/steel/ancient

/obj/projectile/bullet/reusable/arrow
	name = "arrow"
	damage = 20
	damage_type = BRUTE
	npc_simple_damage_mult = 2
	armor_penetration = PEN_LIGHT
	icon = 'icons/roguetown/weapons/ammo.dmi'
	icon_state = "arrow_proj"
	ammo_type = /obj/item/ammo_casing/caseless/rogue/arrow
	range = 15
	hitsound = 'sound/combat/hits/hi_arrow2.ogg'
	embedchance = 25
	woundclass = BCLASS_PIERCE
	flag = "piercing"
	speed = 0.4
	// Bow damage scales hard with PER, so arrows wear armor at a fraction of it: roughly a sword cut when they glance off,
	// between a sword and a mace when they get through.
	pen_integrity_factor = 0.5
	blocked_integrity_factor = 0.25
	embed_needs_full_pen = TRUE

/obj/projectile/bullet/reusable/arrow/on_hit(atom/target)
	..()

	var/mob/living/L = firer
	if(!L || !L.mind)
		return

	var/skill_multiplier = 0

	if(isliving(target)) // If the target theyre shooting at is a mob/living
		var/mob/living/T = target
		if(T.stat != DEAD) // If theyre alive
			skill_multiplier = 4

	if(skill_multiplier && can_train_combat_skill(L, /datum/skill/combat/bows, SKILL_LEVEL_EXPERT))
		L.mind.add_sleep_experience(/datum/skill/combat/bows, L.STAINT * skill_multiplier)

/obj/projectile/bullet/reusable/arrow/blunt
	name = "blunt arrow"
	ammo_type = /obj/item/ammo_casing/caseless/rogue/arrow/blunt
	damage = 15
	armor_penetration = PEN_NONE
	embedchance = 0
	woundclass = BCLASS_BLUNT

/obj/projectile/bullet/reusable/arrow/stone
	name = "stone arrow"
	ammo_type = /obj/item/ammo_casing/caseless/rogue/arrow/stone
	accuracy = 60

/obj/projectile/bullet/reusable/arrow/iron
	name = "broadhead arrow"
	ammo_type = /obj/item/ammo_casing/caseless/rogue/arrow/iron

	damage = 40
	armor_penetration = PEN_LIGHT
	embedchance = 60
	npc_simple_damage_mult = 2

/obj/projectile/bullet/reusable/arrow/iron/paint
	name = "painted arrow"
	ammo_type = null
	icon_state = "paint_arrow"
	damage = 10
	armor_penetration = PEN_LIGHT
	flag = "piercing"
	/// Track if this projectile was primed by the paint bow when shot
	var/primed = FALSE
	embedchance = 0

/obj/item/ammo_casing/caseless/rogue/arrow/iron/paint
	name = "dream shard"
	icon_state = "paint_arrow"
	desc = "A painted arrow, it almost doesn't seem real, if not for the fact it reflects with iridescent light."
	projectile_type = /obj/projectile/bullet/reusable/arrow/iron/paint/shard
	item_flags = DROPDEL

/obj/item/ammo_casing/caseless/rogue/arrow/iron/paint/coat
	name = "shielding paint"
	desc = "A glob of paint held together by an unseen force, it clings to flesh."
	projectile_type = /obj/projectile/bullet/reusable/arrow/iron/paint/coat

/obj/item/ammo_casing/caseless/rogue/arrow/iron/paint/grasp
	name = "abyssal tendril"
	desc = "A grasping appendage from the depths, its form shimmers and wavers in the light."
	projectile_type = /obj/projectile/bullet/reusable/arrow/iron/paint/grasp

/obj/projectile/bullet/reusable/arrow/iron/paint/shard/on_hit(atom/target, blocked = 0, piercing_hit = FALSE)
	// If not primed, or if it didn't hit a living mob, act like a standard arrow
	if(!primed || !isliving(target))
		return ..()

	var/mob/living/living_target = target
	var/mob/living/caster = firer

	living_target.adjustBruteLoss(10)
	living_target.apply_status_effect(/datum/status_effect/debuff/ink_leak, caster)
	return ..()

/obj/projectile/bullet/reusable/arrow/iron/paint/coat
	name = "shielding paint"
	nodamage = TRUE
	embedchance = 0

/obj/projectile/bullet/reusable/arrow/iron/paint/coat/on_hit(atom/target, blocked = 0, piercing_hit = FALSE)
	var/mob/living/carbon/human/H = target
	// If not primed, or if it didn't hit a living mob, or they have skin armor/ward already, act like a standard arrow
	if(!primed || !ishuman(target) || H.skin_armor)
		return ..()

	var/obj/item/clothing/suit/roguetown/armor/manual/arcyne_ward/bestowed/paint/ward = new /obj/item/clothing/suit/roguetown/armor/manual/arcyne_ward/bestowed/paint(H)
	H.skin_armor = ward
	ward.setup_ward(H)
	ward.set_duration(15 SECONDS) // shouldn't be impossible to wait out but mostly you just want to whack them

	H.visible_message(span_notice("[H] is coated in protective - but fragile - ink!"))

/obj/item/clothing/suit/roguetown/armor/manual/arcyne_ward/bestowed/paint
	name = "painted ward"
	desc = "A thick coating of shielding paint. Looks protective, but fragile."
	break_sound = 'sound/magic/slimesquish.ogg'	// it's paint
	armor = ARMOR_INDESTRUCTIBLE				// nearly total protection from everything...
	max_integrity = 1							// but only blocks 1 attack
	ward_color = "#5c0099"

/obj/item/clothing/suit/roguetown/armor/manual/arcyne_ward/bestowed/paint/obj_break(damage_flag)
	if(obj_broken)
		return
	obj_broken = TRUE
	if(ward_owner)
		ward_owner.visible_message(span_yellow("<i>[ward_owner]'s painted coating fades away!</i>"))
	if(break_sound)
		playsound(get_turf(src), break_sound, 120, TRUE)
	addtimer(CALLBACK(src, PROC_REF(shatter_delete)), 0)

/obj/projectile/bullet/reusable/arrow/iron/paint/grasp
	name = "abyssal tendril"
	nodamage = TRUE
	embedchance = 0

/obj/projectile/bullet/reusable/arrow/iron/paint/grasp/on_hit(atom/target, blocked = 0, piercing_hit = FALSE)
	// If not primed, or if it didn't hit a living mob, or they don't have paint affinity, act like a standard arrow
	if(!primed || !isliving(target) || !HAS_TRAIT(target, TRAIT_INK_AFFINITY))
		return ..()

	var/mob/living/living_target = target
	var/mob/living/caster = firer

	var/target_turf = get_step(caster, get_dir(caster, target))
	if(!istype(target_turf, /turf/open) || living_target.can_zFall(target_turf))
		target_turf = get_turf(caster) // fallback: don't put people in walls, or throw them off cliffs
		living_target.set_resting(TRUE, TRUE)
	playsound(get_turf(living_target), 'sound/foley/footsteps/FTWAT_1.ogg', 100)
	playsound(target_turf, 'sound/foley/footsteps/FTWAT_1.ogg', 100)
	living_target.visible_message(span_warning("[living_target] is pulled to [caster] by a shimmering tendril!"), span_warning("I'm grabbed by a shimmering tendril!")) // do this before move so the yanking isn't silent for those near the original location. also out the caster in case they're trying to be sneaky about this
	living_target.forceMove(target_turf)
	return ..()

/obj/projectile/bullet/reusable/arrow/iron/decrepit
	name = "decrepit broadhead arrow"
	ammo_type = /obj/item/ammo_casing/caseless/rogue/arrow/iron/decrepit
	damage = 20
	armor_penetration = PEN_NONE

/obj/projectile/bullet/reusable/arrow/steel
	name = "bodkin arrow"
	ammo_type = /obj/item/ammo_casing/caseless/rogue/arrow/steel

	accuracy = 75
	damage = 25
	armor_penetration = PEN_HEAVY
	embedchance = 50
	speed = 0.6
	npc_simple_damage_mult = 3
	// Bodkins beat most armor, so they wear it less per hit than blunt weapons do.
	pen_integrity_factor = 0.35

/obj/projectile/bullet/reusable/arrow/steel/ancient
	name = "ancient bodkin arrow"
	ammo_type = /obj/item/ammo_casing/caseless/rogue/arrow/steel/ancient

/obj/projectile/bullet/reusable/arrow/bronze
	name = "bronze flight arrow"
	ammo_type = /obj/item/ammo_casing/caseless/rogue/arrow/bronze
	icon_state = "bronzearrow_proj"
	damage = 50
	armor_penetration = PEN_NONE//buwomp
	embedchance = 70
	npc_simple_damage_mult = 3 //More damage over simplemobs!
	speed = 0.15 // Faster!

/obj/item/ammo_casing/caseless/rogue/arrow/blacksteel
	name = "blacksteel arrow"
	icon_state = "blacksteelarrow"
	desc = "A magnificent arrow of blacksteel. It shreds flesh, pierces armor, and \
	always lands where one aims; perfect, yet marred by a prohibitively high cost."
	projectile_type = /obj/projectile/bullet/reusable/arrow/blacksteel
	embedding = ARROW_EMBEDDING(0.75, 8)

/obj/projectile/bullet/reusable/arrow/blacksteel
	name = "blacksteel arrow"
	ammo_type = /obj/item/ammo_casing/caseless/rogue/arrow/blacksteel
	damage = 50
	armor_penetration = PEN_BSTEEL
	icon_state = "blacksteelarrow_proj"
	embedchance = 50
	npc_simple_damage_mult = 7 //..or 350 damage against a mindless mob.
	accuracy = 100

// POISON AMMO


/obj/item/ammo_casing/caseless/rogue/arrow/poison
	name = "poisoned arrow"
	desc = "Bundles of steam straightened dowels are notched at one end and fastened \
	to razor heads on another. Furrels cut into the arrow-head with an intoxicating concoction. \
	within."
	projectile_type = /obj/projectile/bullet/reusable/arrow/poison
	icon_state = "ironarrow_poison"
	max_integrity = 10 // same as normal arrow; usually breaks on impact with a mob anyway

/obj/item/ammo_casing/caseless/rogue/arrow/stone/poison
	name = "poisoned stone arrow"
	desc = "A simple dowel sports lashed flint honed to a razor edge and knapped \
	with furrels for carrying poison residue."
	projectile_type = /obj/projectile/bullet/reusable/arrow/poison/stone
	icon_state = "arrow_poison"

/obj/projectile/bullet/reusable/arrow/poison
	name = "poison iron arrow"
	damage = 20
	damage_type = BRUTE
	icon = 'icons/roguetown/weapons/ammo.dmi'
	icon_state = "arrow_proj"
	ammo_type = /obj/item/ammo_casing/caseless/rogue/arrow/iron
	range = 15
	hitsound = 'sound/combat/hits/hi_arrow2.ogg'
	poisontype = /datum/reagent/stampoison
	poisonamount = 2
	slur = 10
	eyeblur = 10
	drowsy = 5

/obj/projectile/bullet/reusable/arrow/poison/stone
	name = "poison stone arrow"
	ammo_type = /obj/item/ammo_casing/caseless/rogue/arrow/stone


// PYRO AMMO


/obj/item/ammo_casing/caseless/rogue/bolt/pyro
	name = "pyroclastic bolt"
	desc = "A bolt smeared with a flammable tincture."
	projectile_type = /obj/projectile/bullet/bolt/pyro
	possible_item_intents = list(/datum/intent/mace/strike)
	caliber = "regbolt"
	icon = 'icons/roguetown/weapons/ammo.dmi'
	icon_state = "bolt_pyroclastic"
	dropshrink = 0.8
	max_integrity = 10
	force = 10

/obj/projectile/bullet/bolt/pyro
	name = "pyroclastic bolt"
	desc = "A bolt smeared with a flammable tincture."
	damage = 20
	damage_type = BRUTE
	icon = 'icons/roguetown/weapons/ammo.dmi'
	icon_state = "boltpyro_proj"
	ammo_type = /obj/item/ammo_casing/caseless/rogue/bolt
	range = 15
	hitsound = 'sound/blank.ogg'
	embedchance = 0
	woundclass = BCLASS_BLUNT
	flag = "piercing"
	speed = 0.3

/obj/projectile/bullet/bolt/pyro/on_hit(target)
	..()
	if(!ismob(target))
		return
	var/mob/living/M = target
	M.adjust_fire_stacks(6)
	M.adjustFireLoss(15)
	M.ignite_mob()


/obj/item/ammo_casing/caseless/rogue/bolt/water
	name = "water bolt"
	desc = "A bolt with its tip containing a glass ampule filled with water. It will shatter on impact, useful for taking out pesky lights."
	projectile_type = /obj/projectile/bullet/bolt/water
	possible_item_intents = list(/datum/intent/mace/strike)
	caliber = "regbolt"
	icon = 'icons/roguetown/weapons/ammo.dmi'
	icon_state = "bolt_water"
	dropshrink = 0.8
	max_integrity = 10
	force = 0

/obj/projectile/bullet/bolt/water
	name = "water bolt"
	desc = "A bolt with its tip containing a glass ampule filled with water. It will shatter on impact, useful for taking out pesky lights."
	damage = 0
	damage_type = BRUTE
	icon = 'icons/roguetown/weapons/ammo.dmi'
	icon_state = "boltwater_proj"
	ammo_type = /obj/item/ammo_casing/caseless/rogue/bolt/water
	range = 15
	hitsound = 'sound/blank.ogg'
	embedchance = 0
	woundclass = BCLASS_BLUNT
	flag = "piercing"
	speed = 0.3

	var/explode_sound = list('sound/misc/explode/incendiary (1).ogg','sound/misc/explode/incendiary (2).ogg')

	//explosion values
	var/exp_heavy = 0
	var/exp_light = 0
	var/exp_flash = 0
	var/exp_fire = 1

/obj/projectile/bullet/bolt/water/on_hit(target)
	. = ..()
	if(ismob(target))
		var/mob/living/M = target
		for(var/obj/O in M.contents) //Checks for light sources in the mob's inventory
			O.extinguish() //Extinguishes light sources on the mob you hit with the arrow.
	var/turf/T = get_turf(target)
	for(var/obj/O in T)
		O.extinguish()
//pyro arrows
/obj/item/ammo_casing/caseless/rogue/arrow/pyro
	name = "pyroclastic arrow"
	desc = "An arrow with its tip drenched in a flammable tincture."
	projectile_type = /obj/projectile/bullet/arrow/pyro
	possible_item_intents = list(/datum/intent/mace/strike)
	caliber = "arrow"
	icon = 'icons/roguetown/weapons/ammo.dmi'
	icon_state = "arrow_pyroclastic"
	dropshrink = 0.8
	max_integrity = 10
	force = 10

/obj/projectile/bullet/arrow/pyro
	name = "pyroclatic arrow"
	desc = "An arrow with its tip drenched in a flammable tincture."
	damage = 15
	damage_type = BRUTE
	icon = 'icons/roguetown/weapons/ammo.dmi'
	icon_state = "arrowpyro_proj"
	ammo_type = /obj/item/ammo_casing/caseless/rogue/arrow
	range = 15
	hitsound = 'sound/blank.ogg'
	embedchance = 0
	woundclass = BCLASS_BLUNT
	flag = "piercing"
	speed = 0.4

/obj/projectile/bullet/arrow/pyro/on_hit(target)
	..()
	if(!ismob(target))
		return
	var/mob/living/M = target
	M.adjust_fire_stacks(4)
	M.adjustFireLoss(10)
	M.ignite_mob()

/obj/item/ammo_casing/caseless/rogue/arrow/water
	name = "water arrow"
	desc = "An arrow with its tip containing a glass ampule filled with water. It will shatter on impact, useful for taking out pesky lights."
	projectile_type = /obj/projectile/bullet/arrow/water
	possible_item_intents = list(/datum/intent/mace/strike)
	caliber = "arrow"
	icon = 'icons/roguetown/weapons/ammo.dmi'
	icon_state = "arrow_water"
	dropshrink = 0.8
	max_integrity = 10
	force = 0

/obj/projectile/bullet/arrow/water
	name = "water arrow"
	desc = "An arrow with its tip containing a glass ampule filled with water. It will shatter on impact, useful for taking out pesky lights."
	damage = 0
	damage_type = BRUTE
	icon = 'icons/roguetown/weapons/ammo.dmi'
	icon_state = "arrowwater_proj"
	ammo_type = /obj/item/ammo_casing/caseless/rogue/arrow
	range = 15
	hitsound = 'sound/blank.ogg'
	embedchance = 0
	woundclass = BCLASS_BLUNT
	flag = "piercing"
	speed = 0.4


/obj/projectile/bullet/arrow/water/on_hit(target)
	. = ..()
	if(ismob(target))
		var/mob/living/M = target
		for(var/obj/O in M.contents) //Checks for light sources in the mob's inventory.
			O.extinguish() //Extinguishes light sources on the mob you hit with the arrow.
	var/turf/T = get_turf(target)
	for(var/obj/O in T)
		O.extinguish()

/obj/projectile/bullet/reusable/arrow/poison/stone
	name = "stone arrow"
	ammo_type = /obj/item/ammo_casing/caseless/rogue/arrow/stone

//mob projectiles

/obj/projectile/bullet/reusable/arrow/orc
	damage = 20
	damage_type = BRUTE
	armor_penetration = PEN_LIGHT
	icon = 'icons/roguetown/weapons/ammo.dmi'
	icon_state = "arrow_proj"
	ammo_type = /obj/item/ammo_casing/caseless/rogue/arrow/stone
	range = 15
	hitsound = 'sound/combat/hits/hi_arrow2.ogg'
	embedchance = 100
	woundclass = BCLASS_STAB
	flag = "piercing"
	speed = 2

/obj/projectile/bullet/reusable/arrow/ancient
	damage = 10
	damage_type = BRUTE
	armor_penetration = PEN_LIGHT
	icon = 'icons/roguetown/weapons/ammo.dmi'
	icon_state = "arrow_proj"
	ammo_type = /obj/item/ammo_casing/caseless/rogue/arrow/stone
	range = 15
	hitsound = 'sound/combat/hits/hi_arrow2.ogg'
	embedchance = 100
	woundclass = BCLASS_STAB
	flag = "piercing"
	speed = 2
//deep one stone
/obj/projectile/bullet/reusable/deepone
	name = "stone"
	damage = 25
	damage_type = BRUTE
	armor_penetration = PEN_MEDIUM
	icon = 'icons/roguetown/items/natural.dmi'
	icon_state = "stone1"
	ammo_type = /obj/item/natural/stone
	range = 15
	hitsound = 'sound/combat/hits/hi_arrow2.ogg'
	embedchance = 50
	woundclass = BCLASS_STAB
	flag = "piercing"
	speed = 10

//Spider projectiles
/obj/projectile/bullet/spider
	name = "web glob"
	damage = 10
	damage_type = BRUTE
	icon = 'modular/Mapping/icons/webbing.dmi'
	icon_state = "webglob"
	range = 15
	hitsound = 'sound/combat/hits/hi_arrow2.ogg'
	embedchance = 0
	//Will not cause wounds.
	woundclass = null
	flag = "piercing"
	speed = 1

/obj/projectile/bullet/spider_shroom
	name = "web glob"
	damage = 10
	damage_type = BRUTE
	icon = 'modular/Mapping/icons/webbing.dmi'
	icon_state = "webglob"
	range = 15
	hitsound = 'sound/combat/hits/hi_arrow2.ogg'
	embedchance = 0
	//Will not cause wounds.
	woundclass = null
	flag = "piercing"
	speed = 2

/obj/projectile/bullet/spider/on_hit(target)
	. = ..()
	if(ismob(target))
		var/mob/living/M = target
		M.apply_status_effect(/datum/status_effect/debuff/vulnerable)
		M.Immobilize(15)
	var/turf/T
	if(isturf(target))
		T = target
	else
		T = get_turf(target)
	var/web = locate(/obj/structure/spider/stickyweb/mirespider) in T.contents
	if(!(web in T.contents))
		new /obj/structure/spider/stickyweb/mirespider(T)

/obj/projectile/bullet/spider_shroom/on_hit(target)
	. = ..()
	if(ismob(target))
		var/mob/living/M = target
		M.apply_status_effect(/datum/status_effect/debuff/vulnerable)
		M.apply_status_effect(/datum/status_effect/buff/druqks)
	var/turf/T
	if(isturf(target))
		T = target
	else
		T = get_turf(target)
	var/web = locate(/obj/structure/spider/stickyweb/mirespider) in T.contents
	if(!(web in T.contents))
		new /obj/structure/spider/stickyweb/mirespider(T)

//Mirespider webs are thinner and will not stop projectiles or obstruct movement as often.
/obj/structure/spider/stickyweb/mirespider
	opacity = 0
	pass_flags = LETPASSTHROW
	debris = null

/obj/structure/spider/stickyweb/mirespider/CanPass(atom/movable/mover, turf/target)
	if(isliving(mover))
		var/mob/living/passenger = mover
		if(passenger.get_mountable_mount())
			return TRUE
		if(prob(25) && !HAS_TRAIT(mover, TRAIT_WEBWALK))
			to_chat(mover, "<span class='danger'>I get stuck in \the [src] for a moment.</span>")
			return FALSE
	else if(istype(mover, /obj/projectile))
		return prob(85)
	return TRUE

//Javelins - Basically spears, but to get them working as proper javelins and able to fit in a bag, they are 'ammo'. (Maybe make an atlatl later?)
//Only ammo casing, no 'projectiles'. You throw the casing, as weird as it is.
/obj/item/ammo_casing/caseless/rogue/javelin
	force = 14
	throw_speed = 3		//1 lower than throwing knives, it hits harder + embeds more.
	name = "iron javelin"
	desc = "A tool used for centuries, as early as recorded history. This one is tipped with a iron head; standard among militiamen and irregulars alike."
	icon = 'icons/roguetown/weapons/ammo.dmi'
	icon_state = "ijavelin"
	wlength = WLENGTH_NORMAL
	w_class = WEIGHT_CLASS_BULKY
	armor_penetration = PEN_MEDIUM					//Redfined because.. it's not a weapon, it's an 'arrow' basically.
	max_integrity = 50						//Breaks semi-easy, stops constant re-use.
	wdefense = 3							//Worse than a spear
	thrown_bclass = BCLASS_STAB				//Knives are slash, lets try out stab and see if it's too strong in terms of wounding.
	throwforce = 25							//throwing knife is 22, slightly better for being bulkier.
	possible_item_intents = list(/datum/intent/sword/thrust, /datum/intent/spear/bash, /datum/intent/spear/cut)	//Sword-thrust to avoid having 2 reach.
	embedding = list("embedded_pain_multiplier" = 4, "embed_chance" = 35, "embedded_fall_chance" = 10)	//Better than iron throwing knife by 10%
	smeltresult = null
	anvilrepair = /datum/skill/craft/weaponsmithing
	associated_skill = /datum/skill/combat/polearms
	heavy_metal = FALSE						//Stops spin animation, maybe.
	thrown_damage_flag = "piercing"			//Checks peircing protection.

/obj/item/ammo_casing/caseless/rogue/javelin/getonmobprop(tag)
	. = ..()
	if(tag)
		switch(tag)
			if("gen")
				return list("shrink" = 0.6,"sx" = -6,"sy" = -1,"nx" = 8,"ny" = 0,"wx" = -4,"wy" = 0,"ex" = 2,"ey" = 1,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = -38,"sturn" = 37,"wturn" = 32,"eturn" = -23,"nflip" = 0,"sflip" = 8,"wflip" = 8,"eflip" = 0)
			if("wielded")
				return list("shrink" = 0.6,"sx" = 4,"sy" = -2,"nx" = -3,"ny" = -2,"wx" = -5,"wy" = -1,"ex" = 3,"ey" = -2,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = 7,"sturn" = -7,"wturn" = 16,"eturn" = -22,"nflip" = 8,"sflip" = 0,"wflip" = 8,"eflip" = 0)
			if("onbelt")
				return list("shrink" = 0.3,"sx" = -2,"sy" = -5,"nx" = 4,"ny" = -5,"wx" = 0,"wy" = -5,"ex" = 2,"ey" = -5,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 0,"sflip" = 0,"wflip" = 0,"eflip" = 0,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0)

/obj/item/ammo_casing/caseless/rogue/javelin/steel
	force = 16
	armor_penetration = PEN_HEAVY
	name = "steel javelin"
	desc = "A tool used for centuries, as early as recorded history. This one is tipped with a steel head; perfect for piercing armor!"
	icon_state = "javelin"
	max_integrity = 100						//In-line with other stabbing weapons.
	throwforce = 28							//Equal to steel knife BUT this has peircing damage type so..
	thrown_bclass = BCLASS_PICK				//Bypasses crit protection better than stabbing. Makes it better against heavy-targets.
	embedding = list("embedded_pain_multiplier" = 4, "embed_chance" = 45, "embedded_fall_chance" = 10) //Better than steel throwing knife by 10%

/obj/item/ammo_casing/caseless/rogue/javelin/steel/ancient
	name = "ancient javelin"
	desc = "A missile of polished gilbranze. Old Syon had drowned beneath His tears, and Her ascension had brought forth this world's end - so that You, with the killing blow, could become God."
	icon_state = "ajavelin"

/obj/item/ammo_casing/caseless/rogue/javelin/steel/ancient/decrepit
	name = "decrepit javelin"
	desc = "A missile of frayed bronze. Before you is your weapon; that which rose Man out of the mud, and brought the Beasts of Old Syon to heel. When were you last aware of any other part of you? Do you recall seeing the world in any other way?"
	force = 9
	armor_penetration = PEN_MEDIUM
	max_integrity = 50		
	throwforce = 20
	color = "#bb9696"
	anvilrepair = null

/obj/item/ammo_casing/caseless/rogue/javelin/bronze
	name = "bronze javelin"
	desc = "A tool used for centuries, as early as recorded history. This one is tipped with a bronze head, wide and serrated - a death knell to the unarmored, and a staggering wound to the beplated."
	icon_state = "bjavelin"
	force = 20
	throwforce = 36	//Devastating against unarmored foes, but with nearly halved armor penetration.
	armor_penetration = PEN_LIGHT
	embedding = list("embedded_pain_multiplier" = 4, "embed_chance" = 80, "embedded_fall_chance" = 5)
	thrown_bclass = BCLASS_PICK
	smeltresult = null // 1 Ingot = 2 Javelins

/obj/item/ammo_casing/caseless/rogue/javelin/silver
	name = "silver javelin"
	desc = "A tool used for centuries, as early as recorded history. This one appears to be tipped with a silver head. Decorative, perhaps.. or for some sort of specialized hunter."
	icon_state = "sjavelin"
	is_silver = TRUE
	throwforce = 25							//Less than steel because it's.. silver. Good at killing vampires/WW's still.
	armor_penetration = PEN_HEAVY
	thrown_bclass = BCLASS_PICK				//Bypasses crit protection better than stabbing. Makes it better against heavy-targets.
	smeltresult = /obj/item/ingot/silver // 2 ingots = 2 javelins so this can smelt.

/obj/item/ammo_casing/caseless/rogue/javelin/silver/ComponentInitialize()
	. = ..()
	AddComponent(\
		/datum/component/silverbless,\
		pre_blessed = BLESSING_NONE,\
		silver_type = SILVER_TENNITE,\
		added_force = -3,\
		added_blade_int = 50,\
		added_int = 50,\
		added_def = 3,\
	)

//Snowflake code to make sure the silver-bane is applied on hit to targeted mob. Thanks to Aurorablade for getting this code to work.
/obj/item/ammo_casing/caseless/rogue/javelin/silver/throw_impact(atom/hit_atom, datum/thrownthing/throwingdatum)
	..()
	if(!iscarbon(hit_atom))
		return//abort

/obj/item/ammo_casing/caseless/rogue/javelin/blacksteel
	name = "blacksteel javelin"
	desc = "A tool used for centuries, as early as recorded history. This one is tipped with a blacksteel head; unstoppable by even the finest plate armor!"
	icon_state = "bs_javelin"
	max_integrity = 50						//In-line with other stabbing weapons.
	force = 18
	throwforce = 36
	armor_penetration = PEN_BSTEEL //heart crits are funny
	thrown_bclass = BCLASS_PICK				
	embedding = list("embedded_pain_multiplier" = 5, "embed_chance" = 60, "embedded_fall_chance" = 10)
	smeltresult = null

//sling bullets

/obj/item/ammo_casing/caseless/rogue/sling_bullet //parent of sling ammo and the temporary sling bullet for stones. shouldn't ever be seen
	name = "soaring stone"
	desc = "You shouldn't be seeing this."
	projectile_type = /obj/projectile/bullet/sling_bullet
	caliber = "slingbullet"
	icon = 'icons/roguetown/weapons/ammo.dmi'
	icon_state = "arrow"
	force = 5
	throwforce = 20 //you can still throw them
	dropshrink = 0.6
	possible_item_intents = list(INTENT_GENERIC) //not intended to attack with them
	max_integrity = 20

/obj/item/ammo_casing/caseless/rogue/sling_bullet/stone //these should be seen
	name = "stone sling bullet"
	desc = "A stone refined for wrath."
	projectile_type = /obj/projectile/bullet/reusable/sling_bullet/stone
	icon = 'icons/roguetown/weapons/ammo.dmi'
	icon_state = "stone_sling_bullet"

/obj/item/ammo_casing/caseless/rogue/sling_bullet/bronze
	name = "bronze sling bullet"
	desc = "A small bronze sphere. It feels deceptively heavy in the palm of your hand."
	projectile_type = /obj/projectile/bullet/reusable/sling_bullet/bronze
	icon_state = "bronze_sling_bullet"

/obj/item/ammo_casing/caseless/rogue/sling_bullet/decrepit
	name = "decrepit sling bullet"
	desc = "A pellet of frayed bronze. The alloy flakes apart in your grasp, staining the palm with flecks of brown-and-red."
	projectile_type = /obj/projectile/bullet/reusable/sling_bullet/decrepit
	icon = 'icons/roguetown/weapons/ammo.dmi'
	icon_state = "ancient_sling_bullet"
	color = "#bb9696"

/obj/item/ammo_casing/caseless/rogue/sling_bullet/ancient
	name = "ancient sling bullet"
	desc = "A pellet of polished gilbranze. The bigger they are, the harder they'll fall; be it Man or God."
	projectile_type = /obj/projectile/bullet/reusable/sling_bullet/ancient
	icon = 'icons/roguetown/weapons/ammo.dmi'
	icon_state = "ancient_sling_bullet"

/obj/item/ammo_casing/caseless/rogue/sling_bullet/iron
	name = "iron sling bullet"
	desc = "Not to be mistakened for a ball bearing."
	projectile_type = /obj/projectile/bullet/reusable/sling_bullet/iron
	icon = 'icons/roguetown/weapons/ammo.dmi'
	icon_state = "iron_sling_bullet"

/obj/item/ammo_casing/caseless/rogue/sling_bullet/steel
	name = "steel sling bullet"
	desc = "A heavy, durable sphere of steel, able to punch a hole in most armours."
	projectile_type = /obj/projectile/bullet/reusable/sling_bullet/steel
	icon = 'icons/roguetown/weapons/ammo.dmi'
	icon_state = "steel_sling_bullet"

/obj/item/ammo_casing/caseless/rogue/sling_bullet/steelblessed
	name = "holy steel sling bullet"
	desc = "A heavy, durable sphere of steel, blessed with divine energy to strike down undead."
	projectile_type = /obj/projectile/bullet/reusable/sling_bullet/steelblessed
	icon = 'icons/roguetown/weapons/ammo.dmi'
	icon_state = "steelholy_sling_bullet"

/obj/item/ammo_casing/caseless/rogue/sling_bullet/silver
	name = "silver sling bullet"
	desc = "A ball of silver, terrible metal for an projectile yet no undead ever enjoyed a ball of their anathema placed inside their chest."
	projectile_type = /obj/projectile/bullet/reusable/sling_bullet/silver
	is_silver = TRUE
	icon = 'icons/roguetown/weapons/ammo.dmi'
	icon_state = "silver_sling_bullet"

/obj/item/ammo_casing/caseless/rogue/sling_bullet/silverblessed
	name = "blessed silver sling bullet"
	desc = "A round piece of blessed silver, the matherial weakness burned away in divine flames. Let the undead beware, for this is a weapon of the divine."
	projectile_type = /obj/projectile/bullet/reusable/sling_bullet/silverblessed
	is_silver = TRUE
	icon = 'icons/roguetown/weapons/ammo.dmi'
	icon_state = "holysilver_sling_bullet"

/obj/item/ammo_casing/caseless/rogue/sling_bullet/blacksteel
	name = "blacksteel sling bullet"
	desc = "An elegant sphere of blacksteel. This bullet bores through plate and meat like a comet. Once it's reached terminal velocity, you might want to duck."
	projectile_type = /obj/projectile/bullet/reusable/sling_bullet/blacksteel
	icon = 'icons/roguetown/weapons/ammo.dmi'
	icon_state = "bs_sling_bullet"

/obj/projectile/bullet/sling_bullet //not reusable since stones will break on impact. i couldnt figure out how to prevent that
	name = "sling bullet"
	desc = "If you're reading this: duck."
	damage = 25
	damage_type = BRUTE
	armor_penetration = PEN_NONE
	npc_simple_damage_mult = 2
	icon = 'icons/roguetown/items/natural.dmi'
	icon_state = "stone1"
	range = 15
	hitsound = 'sound/combat/hits/blunt/bluntsmall (1).ogg'
	embedchance = 0
	woundclass = BCLASS_BLUNT
	flag = "piercing"
	speed = 0.4

/obj/projectile/bullet/sling_bullet/on_hit(atom/target)
	. = ..()

	var/mob/living/L = firer
	if(!L || !L.mind) return

	var/skill_multiplier = 0

	if(isliving(target)) // If the target theyre shooting at is a mob/living
		var/mob/living/T = target
		if(T.stat != DEAD) // If theyre alive
			skill_multiplier = 4

	if(skill_multiplier && can_train_combat_skill(L, /datum/skill/combat/slings, SKILL_LEVEL_LEGENDARY))
		L.mind.add_sleep_experience(/datum/skill/combat/slings, L.STAINT * skill_multiplier)

/obj/projectile/bullet/reusable/sling_bullet //parent for proper reusable sling bullets
	name = "sling bullet"
	desc = "If you're reading this: duck."
	damage = 25
	damage_type = BRUTE
	armor_penetration = PEN_NONE
	icon = 'icons/roguetown/items/natural.dmi'
	icon_state = "stone1"
	ammo_type = /obj/item/ammo_casing/caseless/rogue/sling_bullet
	range = 15
	hitsound = 'sound/combat/hits/blunt/bluntsmall (1).ogg'
	embedchance = 0
	woundclass = BCLASS_BLUNT
	flag = "piercing"
	speed = 0.4
	npc_simple_damage_mult = 2

/obj/projectile/bullet/reusable/sling_bullet/on_hit(atom/target)
	. = ..()

	var/mob/living/L = firer
	if(!L || !L.mind) return

	var/skill_multiplier = 0

	if(isliving(target)) // If the target theyre shooting at is a mob/living
		var/mob/living/T = target
		if(T.stat != DEAD) // If theyre alive
			skill_multiplier = 4

	if(skill_multiplier && can_train_combat_skill(L, /datum/skill/combat/slings, SKILL_LEVEL_LEGENDARY))
		L.mind.add_sleep_experience(/datum/skill/combat/slings, L.STAINT * skill_multiplier)

/obj/projectile/bullet/reusable/sling_bullet/stone
	name = "stone sling bullet"
	damage = 30 //proper stones are better
	armor_penetration = PEN_NONE
	ammo_type = /obj/item/ammo_casing/caseless/rogue/sling_bullet/stone
	icon = 'icons/roguetown/weapons/ammo.dmi'
	icon_state = "musketball_proj"

/obj/projectile/bullet/reusable/sling_bullet/bronze
	name = "bronze sling bullet"
	damage = 35
	armor_penetration = PEN_LIGHT //Slightly more damage, but with -33% AP.
	ammo_type = /obj/item/ammo_casing/caseless/rogue/sling_bullet/bronze
	icon = 'icons/roguetown/weapons/ammo.dmi'
	icon_state = "bronzeslingbullet_proj"

/obj/projectile/bullet/reusable/sling_bullet/decrepit
	name = "decrepit sling bullet"
	damage = 15
	armor_penetration = PEN_NONE
	ammo_type = /obj/item/ammo_casing/caseless/rogue/sling_bullet/decrepit
	icon = 'icons/roguetown/weapons/ammo.dmi'
	icon_state = "musketball_proj"

/obj/projectile/bullet/reusable/sling_bullet/ancient
	name = "ancient sling bullet"
	damage = 30
	armor_penetration = PEN_MEDIUM
	ammo_type = /obj/item/ammo_casing/caseless/rogue/sling_bullet/ancient
	icon = 'icons/roguetown/weapons/ammo.dmi'
	icon_state = "musketball_proj"

/obj/projectile/bullet/reusable/sling_bullet/iron
	name = "iron sling bullet"
	damage = 30
	armor_penetration = PEN_MEDIUM
	ammo_type = /obj/item/ammo_casing/caseless/rogue/sling_bullet/iron
	icon = 'icons/roguetown/weapons/ammo.dmi'
	icon_state = "musketball_proj"

/obj/projectile/bullet/reusable/sling_bullet/steel
	name = "steel sling bullet"
	damage = 30
	armor_penetration = PEN_HEAVY // extra  50% armour pierce over iron
	ammo_type = /obj/item/ammo_casing/caseless/rogue/sling_bullet/steel
	icon = 'icons/roguetown/weapons/ammo.dmi'
	icon_state = "musketball_proj"
	color = "#1f1d19"

/obj/projectile/bullet/reusable/sling_bullet/steelblessed
	name = "holy steel sling bullet"
	damage = 30
	armor_penetration = PEN_HEAVY // extra  50% armour pierce over iron
	npc_simple_damage_mult = 4 // Ai doesnt need nice things
	ammo_type = /obj/item/ammo_casing/caseless/rogue/sling_bullet/steelblessed
	icon = 'icons/roguetown/weapons/ammo.dmi'
	icon_state = "musketball_proj"
	color = "#29241a"

/obj/projectile/bullet/reusable/sling_bullet/steelblessed/on_hit(atom/target)
	. = ..()
	if(ismob(target) && HAS_TRAIT(target, TRAIT_SILVER_WEAK))
		var/mob/living/M = target
		M.apply_damage(10, BURN)
		M.adjust_fire_stacks(2, /datum/status_effect/fire_handler/fire_stacks/sunder/blessed) // weaker then silver version
		M.ignite_mob()
		visible_message(span_warning("[target] erupts in divine flames upon being struck by [src]!"))

/obj/projectile/bullet/reusable/sling_bullet/silver
	name = "silver sling bullet"
	damage = 25   // 5 less damage and 10 less ap, but extra damage on silver weak
	armor_penetration = PEN_LIGHT
	npc_simple_damage_mult = 5 // AI doesnt need nice things
	ammo_type = /obj/item/ammo_casing/caseless/rogue/sling_bullet/silver
	icon = 'icons/roguetown/weapons/ammo.dmi'
	icon_state = "blacksteelslingbullet_proj"
	color = "#c0c0c0"

/obj/projectile/bullet/reusable/sling_bullet/silver/on_hit(atom/target)
	. = ..()
	if(ismob(target) && HAS_TRAIT(target, TRAIT_SILVER_WEAK))
		var/mob/living/M = target
		M.adjust_fire_stacks(2, /datum/status_effect/fire_handler/fire_stacks/sunder)
		M.ignite_mob()
		M.apply_damage(20, BURN)
		visible_message(span_warning("[target] erupts in flames upon being struck by [src]!"))

/obj/projectile/bullet/reusable/sling_bullet/silverblessed
	name = "blessed silver sling bullet"
	damage = 35   // better then bronze because divine power
	armor_penetration = PEN_MEDIUM
	npc_simple_damage_mult = 6 // AI doesnt need nice things (+ blessed)
	ammo_type = /obj/item/ammo_casing/caseless/rogue/sling_bullet/silverblessed
	icon = 'icons/roguetown/weapons/ammo.dmi'
	icon_state = "blacksteelslingbullet_proj"
	color = "#eaff76"

/obj/projectile/bullet/reusable/sling_bullet/silverblessed/on_hit(atom/target)
	. = ..()
	if(ismob(target) && HAS_TRAIT(target, TRAIT_SILVER_WEAK))
		var/mob/living/M = target
		M.apply_damage(30, BURN)
		M.adjust_fire_stacks(4, /datum/status_effect/fire_handler/fire_stacks/sunder/blessed)
		M.ignite_mob()
		visible_message(span_warning("[target] erupts in divine flames upon being struck by [src]!"))

/obj/projectile/bullet/reusable/sling_bullet/blacksteel
	name = "blacksteel sling bullet"
	icon = 'icons/roguetown/weapons/ammo.dmi'
	icon_state = "blacksteelslingbullet_proj"
	ammo_type = /obj/item/ammo_casing/caseless/rogue/sling_bullet/blacksteel
	damage = 50
	armor_penetration = PEN_HEAVY

/obj/item/ammo_casing/caseless/rogue/bolt/holy
	name = "sunderbolt"
	desc = "A silver-tipped bolt, containing a small vial of holy water. Though it inflicts lesser wounds on living flesh, it exceeds when employed against the unholy; a snap and a crack, followed by a fiery surprise. </br>'One baptism for the remission of sins.'"
	projectile_type = /obj/projectile/bullet/reusable/bolt/holy
	possible_item_intents = list(/datum/intent/dagger/cut, /datum/intent/dagger/thrust)
	caliber = "regbolt"
	icon = 'icons/roguetown/weapons/ammo.dmi'
	icon_state = "bolt_holywater"
	dropshrink = 0.6
	max_integrity = 10
	force = 10

/obj/projectile/bullet/reusable/bolt/holy
	name = "sunderbolt"
	damage = 35 //Halved damage, but same penetration.
	damage_type = BRUTE
	armor_penetration = PEN_HEAVY
	icon = 'icons/roguetown/weapons/ammo.dmi'
	icon_state = "bolthwater_proj"
	ammo_type = /obj/item/ammo_casing/caseless/rogue/bolt/holy
	range = 15
	hitsound = 'sound/combat/hits/hi_arrow2.ogg'
	embedchance = 100
	woundclass = BCLASS_PIERCE
	flag = "piercing"
	speed = 0.5
	poisontype = /datum/reagent/water/blessed
	poisonamount = 5
	npc_simple_damage_mult = 5 //175, compared to the regular bolt's 140. Slightly more damage, as to imitate its anti-unholy properties on mobs who aren't affected by any form of poison.

//Heavy bolts, for the funny heavy crossbow.
/obj/item/ammo_casing/caseless/rogue/heavy_bolt
	name = "heavy bolt"
	desc = "A durable steel bolt. It will pierce anything easily, perhaps by mass alone."
	projectile_type = /obj/projectile/bullet/reusable/heavy_bolt
	possible_item_intents = list(/datum/intent/dagger/cut, /datum/intent/dagger/thrust)
	caliber = "heabolt"
	icon = 'icons/roguetown/weapons/ammo.dmi'
	icon_state = "heavy_bolt"//Temp sprite.
	dropshrink = 0.8
	max_integrity = 10
	force = 12
	var/rune = null // Its raining evil blood runes, HALLELUJA!

/obj/item/ammo_casing/caseless/rogue/heavy_bolt/examine(mob/user)
	. = ..()
	if(user.mind)
		if(user.mind.has_spell(/obj/effect/proc_holder/spell/self/arbalist_blood_runes))
			if(rune)
				. += span_info(" A [rune] is drawn in blood on the bolt.")
		else
			if(rune)
				. += span_info("There is a bloody sign drawn on the bolt.")

/obj/item/ammo_casing/caseless/rogue/heavy_bolt/Initialize(mapload)
	. = ..()
	var/obj/projectile/bullet/reusable/heavy_bolt/loaded_bolt = BB
	loaded_bolt.orginal_speed = loaded_bolt.speed

//+10 damage/pen from bolt.
//Pen increase on heavy crossbow assures these will, effectively, ALWAYS go through.
/obj/projectile/bullet/reusable/heavy_bolt
	name = "heavy bolt"
	damage = 80
	damage_type = BRUTE
	armor_penetration = PEN_BSTEEL
	icon = 'icons/roguetown/weapons/ammo.dmi'
	icon_state = "bolt_proj"
	ammo_type = /obj/item/ammo_casing/caseless/rogue/heavy_bolt
	range = 30
	hitsound = 'sound/combat/hits/hi_bolt (2).ogg'
	embedchance = 100
	woundclass = BCLASS_PIERCE
	flag = "piercing"
	speed = 0.3
	npc_simple_damage_mult = 2
	var/rune = null
	var/orginal_speed = 0.3


/obj/projectile/bullet/reusable/heavy_bolt/on_hit(target)	
	if(!rune)
		return ..()

	var/turf/vinespot = get_turf(target)
	
	if(vinespot && rune == BLOODRUNE_NATURE && !isliving(target)) // only make vines if we didnt hit a person
		if(!locate(/obj/structure/vine) in vinespot)
			new /obj/structure/vine(vinespot) 
			vinespot.visible_message(span_warning("[src] errupts into vines!"))

	if(isstructure(target) || iswallturf(target) || ismineralturf(target))
		var/obj/maybe_obj = target        // BE AWARE THIS MIGHT BE A TURF! Doesnt matter here, but keep it in mind
		if(rune == BLOODRUNE_FORCE)
			maybe_obj.visible_message(span_warning("[src] errupts into a wave of force demolishing [target]!"))
			maybe_obj.take_damage(1000, BRUTE, "blunt", 1) // walls and baricadees, be scared
		if(rune == BLOODRUNE_EARTH)
			maybe_obj.visible_message(span_warning("[src] moves earth to destroy [target]!"))
			maybe_obj.take_damage(1000, BRUTE, "blunt", 1) // walls and baricadees, be scared
	
	if(!isliving(target))
		return ..()

	var/mob/living/victim = target
	var/mob/living/user = firer

	switch(rune)
		if(BLOODRUNE_FIRE)
			if(HAS_TRAIT(victim, TRAIT_SILVER_WEAK))
				victim.adjust_fire_stacks(5, /datum/status_effect/fire_handler/fire_stacks/sunder/blessed)
			else
				victim.adjust_fire_stacks(5)
			victim.ignite_mob()
			victim.visible_message(span_warning("[src] erupts in flames, setting [victim] on fire!"))
		if(BLOODRUNE_WIND)
			if(istype(user))
				user.apply_status_effect(/datum/status_effect/buff/lesser_haste, 15 SECONDS)
			victim.apply_status_effect(/datum/status_effect/debuff/slow, 15 SECONDS)
			victim.visible_message(span_warning("[src] emist a gust of wind, slowing [victim]!"))
		if(BLOODRUNE_EARTH)
			if(victim.has_status_effect(/datum/status_effect/buff/bloodrune_resistance))
				return ..()
			victim.apply_status_effect(/datum/status_effect/debuff/clickcd, 6 SECONDS)
			victim.apply_status_effect(/datum/status_effect/buff/bloodrune_resistance, 15 SECONDS)
			victim.visible_message(span_warning("[src] creates earthy restrains on [victim]!"))
		if(BLOODRUNE_WATER)
			if(victim.has_status_effect(/datum/status_effect/buff/bloodrune_resistance))
				return ..()
			ADD_TRAIT(victim, TRAIT_MUTE, "BLOOD_RUNES")
			addtimer(CALLBACK(src, PROC_REF(remove_silence), victim), wait = 10 SECONDS)
			victim.visible_message(span_warning("[src] secretes dark liquid, covering [victim] eyes and mouth!"))
			victim.blind_eyes(6)			
			victim.apply_status_effect(/datum/status_effect/buff/bloodrune_resistance, 15 SECONDS)
		if(BLOODRUNE_NATURE)
			if(victim.has_status_effect(/datum/status_effect/buff/bloodrune_resistance))
				return ..()
			victim.apply_status_effect(/datum/status_effect/buff/bloodrune_resistance, 15 SECONDS)
			victim.Immobilize(6 SECONDS)
			new /obj/effect/temp_visual/geas/long(get_turf(victim))
			victim.visible_message(span_warning("[src] errupts into roots, immobilising [victim]!"))
		if(BLOODRUNE_FORCE)
			if(victim.has_status_effect(/datum/status_effect/debuff/yeetcd))
				return ..()
			var/scaling = 5
			victim.apply_status_effect(/datum/status_effect/debuff/yeetcd)
			victim.Slowdown(scaling)
			var/knockback_tiles = scaling
			if(victim.resting)
				knockback_tiles = max(1, knockback_tiles / 2)
			var/turf/edge_target_turf = get_edge_target_turf(victim, get_dir(firer, victim))
			if(istype(edge_target_turf))
				victim.safe_throw_at(edge_target_turf, \
				knockback_tiles, \
				scaling, \
				firer, \
				spin = FALSE, \
				force = victim.move_force)
			victim.visible_message(span_warning("[src] errupts with a wave of force, trowing the [victim]!"))
	..()


/obj/projectile/bullet/reusable/heavy_bolt/proc/remove_silence(mob/living/carbon/target)
	REMOVE_TRAIT(target, TRAIT_MUTE, "BLOOD_RUNES")
	to_chat(target, span_warning("Black liquid leaves my mouth and eyes!"))


/obj/item/ammo_casing/caseless/rogue/heavy_bolt/holy
	name = "stake bolt"
	desc = "A silver stake, affixed with fins. Drive back the darkness!"
	projectile_type = /obj/projectile/bullet/reusable/heavy_bolt/holy
	icon_state = "heavy_stake"//Temp sprite.
	max_integrity = 30
	force = 12
	is_silver = TRUE

/obj/projectile/bullet/reusable/heavy_bolt/holy
	name = "stake bolt"
	damage = 70
	ammo_type = /obj/item/ammo_casing/caseless/rogue/heavy_bolt/holy
	icon = 'icons/roguetown/weapons/ammo.dmi'
	hitsound = 'sound/combat/hits/hi_bolt (3).ogg'
	speed = 0.5
	poisontype = /datum/reagent/water/blessed
	poisonamount = 5
	npc_simple_damage_mult = 5//RAAAAAA

/obj/item/ammo_casing/caseless/rogue/heavy_bolt/tempest
	name = "tempest bolt"
	desc = "The warding around this feels <b>heavy</b>. A payload of some sort in the nose. \
	What exactly is this meant for? \
	Need some time to recharge after each shot."
	projectile_type = /obj/projectile/bullet/reusable/heavy_bolt/tempest_discharged
	icon_state = "tempest_bolt"//Temp sprite.
	max_integrity = 30
	force = 12
	is_silver = TRUE//This is ALSO warded. Just as with the silver bolt.

/obj/item/ammo_casing/caseless/rogue/heavy_bolt/tempest/Initialize(mapload)
	. = ..()
	addtimer(CALLBACK(src, PROC_REF(recharge)), 5 MINUTES)  // 5 minute coldown on shoting it, othherwise you get just a worse bolt

/obj/item/ammo_casing/caseless/rogue/heavy_bolt/tempest/examine(mob/user)
	. = ..()
	if(projectile_type == /obj/projectile/bullet/reusable/heavy_bolt/tempest)
		. += span_info("The [src] seems to be charged and ready to be fired.")
	else
		. += span_info("The [src] is still recharging.")

/obj/item/ammo_casing/caseless/rogue/heavy_bolt/tempest/proc/recharge()
	projectile_type = /obj/projectile/bullet/reusable/heavy_bolt/tempest
	BB = null
	newshot()
	var/obj/projectile/bullet/reusable/heavy_bolt/loaded_bolt = BB
	loaded_bolt.rune = rune
	loaded_bolt.orginal_speed = loaded_bolt.speed
	if(rune == BLOODRUNE_WIND)
		loaded_bolt.speed = 0.01 // almost hitscan
	else
		loaded_bolt.speed = loaded_bolt.orginal_speed
	visible_message("<span class='notice'>The [src] hums with power, finishing its recharge.</span>")

//The super evil murderfuck bolt.
/obj/projectile/bullet/reusable/heavy_bolt/tempest
	name = "tempest bolt"
	damage = 50
	ammo_type = /obj/item/ammo_casing/caseless/rogue/heavy_bolt/tempest
	hitsound = 'sound/combat/hits/hi_bolt (1).ogg'
	speed = 0.5
	npc_simple_damage_mult = 7

/obj/projectile/bullet/reusable/heavy_bolt/tempest/on_hit(target) // very powerfull, but its 1 per arbalist and unobtanium
	. = ..()
	var/const/damage = 60
	var/const/radius = 3
	var/turf/fallzone = get_turf(target)
	if(!fallzone) // falback in case we hit somone without a turf (Harpy flying?)
		if(isliving(target))
			var/mob/living/carbon/human/M = target
			M.adjustFireLoss(damage)
			M.apply_status_effect(/datum/status_effect/buff/lightningstruck, 6 SECONDS)
			M.apply_status_effect(/datum/status_effect/debuff/clickcd, 6 SECONDS)
			M.Knockdown(2 SECONDS)
			M.do_jitter_animation(30)
		return

	for(var/mob/living/carbon/human/M in range(radius, fallzone))
		if(HAS_TRAIT(M, TRAIT_SILVER_WEAK)) // I plaed psydonate miraclist VL. The silveweakness has to override all else
			M.adjustFireLoss(damage)
			M.apply_status_effect(/datum/status_effect/buff/lightningstruck, 6 SECONDS)
			M.apply_status_effect(/datum/status_effect/debuff/clickcd, 6 SECONDS)
			M.Knockdown(2 SECONDS)
			M.do_jitter_animation(30)
			var/datum/beam/current_beam
			current_beam = new(fallzone, M, 1 SECONDS, icon_state = "lightning[ rand(1,12) ]", beam_type = /obj/effect/ebeam, max_distance = 10)
			INVOKE_ASYNC(current_beam, TYPE_PROC_REF(/datum/beam, Start))
		else
			if(!HAS_TRAIT(M, TRAIT_PSYDONITE)) // only for practicing psydonites, all of inqusition qualifies. I dont want arbalist linched
				M.adjustFireLoss(damage)
				M.apply_status_effect(/datum/status_effect/buff/lightningstruck, 6 SECONDS)
				M.apply_status_effect(/datum/status_effect/debuff/clickcd, 6 SECONDS)
				M.Knockdown(2 SECONDS)
				M.do_jitter_animation(30)
				var/datum/beam/current_beam
				current_beam = new(fallzone, M, 1 SECONDS, icon_state = "lightning[ rand(1,12) ]", beam_type = /obj/effect/ebeam, max_distance = 10)
				INVOKE_ASYNC(current_beam, TYPE_PROC_REF(/datum/beam, Start))

/obj/projectile/bullet/reusable/heavy_bolt/tempest_discharged // ups you havent waited long enought
	name = "tempest bolt"
	damage = 30 // no energy in it
	ammo_type = /obj/item/ammo_casing/caseless/rogue/heavy_bolt/tempest
	hitsound = 'sound/combat/hits/hi_bolt (1).ogg'
	speed = 0.5
	npc_simple_damage_mult = 2

/obj/item/ammo_casing/caseless/rogue/heavy_bolt/silver
	name = "heavy silver bolt"
	desc = "A silvered lance, poised to impale the unimaginable. You feel the hands of another guiding your own, as you prepare \
	to load; may it be guidence from a higher power, or your wit upon the verge of breaking? </br>'God, please..'"
	projectile_type = /obj/projectile/bullet/reusable/heavy_bolt/silver
	icon_state = "silvheavybolt"
	icon = 'icons/roguetown/weapons/ammo.dmi'
	max_integrity = 30
	force = 12
	is_silver = TRUE

/obj/projectile/bullet/reusable/heavy_bolt/silver
	name = "heavy silver bolt"
	damage = 110
	icon = 'icons/roguetown/weapons/ammo.dmi'
	armor_penetration = 90
	ammo_type = /obj/item/ammo_casing/caseless/rogue/heavy_bolt/silver
	icon_state = "silvheavybolt_proj"
	hitsound = 'sound/combat/hits/hi_bolt (3).ogg'
	speed = 0.8 //Same speed as a crossbow bolt.

// STAKE AMMO
/obj/item/ammo_casing/caseless/rogue/heavy_bolt/stake
	name = "siegestake"
	desc = "A large branch that has been broken off of a boswellia tree, sharpened to a fine point. Though its prodigious \
	size - comparable to a fencepost in length and width - makes it cumbersome for hand-to-hand stakings, siegestakes like these are perfect for disrupting \
	curses from afar. </br>'Vampyres, gargoyles, necromancers, they're all the same - best when cooked well.'"
	projectile_type = /obj/projectile/bullet/reusable/heavy_bolt/stake
	possible_item_intents = list(/datum/intent/dagger/cut, /datum/intent/dagger/thrust, /datum/intent/dagger/thrust/pick)
	icon = 'icons/roguetown/weapons/ammo.dmi'
	icon_state = "heavystake"
	max_integrity = 15
	force = 20

/obj/projectile/bullet/reusable/heavy_bolt/stake
	name = "siegestake"
	damage = 60
	armor_penetration = 80
	ammo_type = /obj/item/ammo_casing/caseless/rogue/heavy_bolt/stake
	icon = 'icons/roguetown/weapons/ammo.dmi'
	icon_state = "heavystake_proj"
	hitsound = 'sound/combat/hits/hi_bolt (2).ogg'
	speed = 0.8
	poisontype = /datum/reagent/water/blessed
	poisonamount = 6 //Deals 60 BRUTE and 30 BURN, on top of some mild afterburn.

/obj/item/ammo_casing/caseless/rogue/heavy_bolt/stake_silver
	name = "silver-tipped siegestake"
	desc = "A large branch that has been broken off of a boswellia tree, sharpened to a fine point and tipped with blessed silver. Though its prodigious \
	size - comparable to a fencepost in length and width - makes it cumbersome for hand-to-hand stakings, siegestakes like these are perfect for disrupting \
	curses from afar.	</br>'Requiescat in pace..' - '..may thee rest in peace.'"
	projectile_type = /obj/projectile/bullet/reusable/heavy_bolt/stake_silver
	possible_item_intents = list(/datum/intent/dagger/cut, /datum/intent/dagger/thrust, /datum/intent/dagger/thrust/pick)
	icon = 'icons/roguetown/weapons/ammo.dmi'
	icon_state = "silvheavystake"
	max_integrity = 15
	force = 20
	is_silver = TRUE

/obj/projectile/bullet/reusable/heavy_bolt/stake_silver
	name = "silver-tipped siegestake"
	damage = 70 // In essence, a lesser version of the traditional silver siegebolts.
	armor_penetration = 90
	ammo_type = /obj/item/ammo_casing/caseless/rogue/heavy_bolt/stake_silver
	icon = 'icons/roguetown/weapons/ammo.dmi'
	icon_state = "silvheavystake_proj"
	hitsound = 'sound/combat/hits/hi_bolt (2).ogg'
	speed = 0.6
	poisontype = /datum/reagent/water/blessed
	poisonamount = 4 //Deals 70 BRUTE and 40 BURN, on top of some mild afterburn.

#undef ARROW_EMBEDDING
