#define SHIELD_BASH		/datum/intent/shield/bash
#define SHIELD_BLOCK		/datum/intent/shield/block
#define SHIELD_BASH_METAL 	/datum/intent/shield/bash/metal
#define SHIELD_BLOCK_METAL 	/datum/intent/shield/block/metal
#define SHIELD_SMASH 		/datum/intent/mace/smash/shield
#define SHIELD_SMASH_METAL 	/datum/intent/mace/smash/shield/metal
#define SHIELD_BANG_COOLDOWN (3 SECONDS)

/obj/item/rogueweapon/shield
	name = ""
	desc = ""
	icon_state = ""
	icon = 'icons/roguetown/weapons/shields32.dmi'
	slot_flags = ITEM_SLOT_BACK
	flags_1 = null
	force = 10
	throwforce = 5
	throw_speed = 1
	throw_range = 3
	w_class = WEIGHT_CLASS_BULKY
	possible_item_intents = list(SHIELD_BASH, SHIELD_BLOCK, SHIELD_SMASH)
	block_chance = 0
	sharpness = IS_BLUNT
	wlength = WLENGTH_SHORT
	resistance_flags = FLAMMABLE
	can_parry = TRUE
	associated_skill = /datum/skill/combat/shields		//Trained via blocking or attacking dummys with; makes better at parrying w/ shields.
	wdefense = 10										//should be pretty baller
	var/coverage = 50
	/// The icon state name of the heraldry that's currently applied to this shield
	var/heraldry_state = null
	/// The icon state name selected in the heraldry UI before it's applied
	var/heraldry_preview = null
	/// Horizontal pixel shift applied to flat heraldry for masking
	var/heraldry_x_offset = 0
	/// Vertical pixel shift applied to flat heraldry for masking
	var/heraldry_y_offset = 0
	parrysound = list('sound/combat/parry/shield/towershield (1).ogg','sound/combat/parry/shield/towershield (2).ogg','sound/combat/parry/shield/towershield (3).ogg')
	parrysound = list('sound/combat/parry/shield/towershield (1).ogg','sound/combat/parry/shield/towershield (2).ogg','sound/combat/parry/shield/towershield (3).ogg')
	max_integrity = 100
	anvilrepair = /datum/skill/craft/carpentry
	dropshrink = 0.9
	COOLDOWN_DECLARE(shield_bang)
	special = /datum/special_intent/limbguard

/obj/item/rogueweapon/shield/attackby(obj/item/attackby_item, mob/user, params)

	// Shield banging
	if(src == user.get_inactive_held_item())
		if(istype(attackby_item, /obj/item/rogueweapon))
			if(!COOLDOWN_FINISHED(src, shield_bang))
				return
			user.visible_message(span_danger("[user] bangs [src] with [attackby_item]!"))
			playsound(user.loc, 'sound/combat/shieldbang.ogg', 50, TRUE)
			COOLDOWN_START(src, shield_bang, SHIELD_BANG_COOLDOWN)
			return

	return ..()

/obj/item/rogueweapon/shield/hit_reaction(mob/living/carbon/human/owner, atom/movable/hitby, attack_text = "the projectile", final_block_chance = 0, damage = 0, attack_type = MELEE_ATTACK)
	SEND_SIGNAL(src, COMSIG_ITEM_HIT_REACT, args)
	var/mob/attacker
	var/obj/item/I
	if(attack_type == THROWN_PROJECTILE_ATTACK)
		if(istype(hitby, /obj/item)) // can't trust mob -> item assignments
			I = hitby
		if(I?.get_thrownby())
			attacker = I.get_thrownby()
	if(attack_type == PROJECTILE_ATTACK)
		var/obj/projectile/P = hitby
		if(P?.firer)
			attacker = P.firer
	if(attacker && istype(attacker))
		if (!owner.can_see_cone(attacker))
			return FALSE
		if(obj_broken) // No blocking with a broken shield you fool
			return FALSE
		if((owner.client?.chargedprog == 100 && owner.used_intent?.tranged) || prob(coverage))
			owner.visible_message(span_danger("[owner] expertly blocks [hitby] with [src]!"))
			src.take_damage(floor(damage / 4))
			return TRUE
	return FALSE

/datum/intent/shield/bash
	name = "bash"
	icon_state = "inbash"
	hitsound = list('sound/combat/shieldbash_wood.ogg')
	chargetime = 0
	penfactor = PEN_NONE
	item_d_type = "blunt"
	intent_intdamage_factor = BLUNT_DEFAULT_INT_DAMAGEFACTOR

/datum/intent/shield/bash/metal
	hitsound = list('sound/combat/parry/shield/metalshield (1).ogg')

/datum/intent/shield/block
	name = "block"
	icon_state = "inblock"
	tranged = 1 //we can't attack directly with this intent, but we can charge it
	tshield = 1
	chargetime = 1
	hitsound = list('sound/combat/shieldbash_wood.ogg')
	warnie = "shieldwarn"
	item_d_type = "blunt"
	charge_pointer = 'icons/effects/mousemice/charge/shield_charging.dmi'
	charged_pointer = 'icons/effects/mousemice/charge/shield_charged.dmi'

/datum/intent/shield/block/metal
	hitsound = list('sound/combat/parry/shield/metalshield (1).ogg')

/datum/intent/shield/deploy
	name = "indeploy"
	desc = "Plant the pavise on the turf you are standing on or the turf directly in front of you to create a protective barrier."
	icon = 'icons/mob/rogueintents.dmi'
	icon_state = "indeploy"
	no_attack = TRUE
	noaa = TRUE
	dodgeable_intent = FALSE
	misscost = 0

/datum/intent/mace/smash/shield
	hitsound = list('sound/combat/shieldbash_wood.ogg')

/datum/intent/mace/smash/shield/metal
	hitsound = list('sound/combat/parry/shield/metalshield (1).ogg')

/datum/intent/mace/smash/shield/metal/great
	chargetime = 8
	chargedrain = 2
	hitsound = list('sound/combat/parry/shield/metalshield (1).ogg')

/obj/item/rogueweapon/shield/wood
	name = "wooden shield"
	desc = "A sturdy wooden shield. Will block anything you can imagine."
	icon_state = "woodsh"
	dropshrink = 0.8
	anvilrepair = /datum/skill/craft/carpentry
	coverage = 60
	max_integrity = 120
	smeltresult = /obj/item/ash
	dropshrink = 0.8
	heraldry_x_offset = 1
	heraldry_y_offset = -1 // 1px right and down to make it look centered

/// Returns list of heraldry names native to this shield type (stripped of prefix)
/obj/item/rogueweapon/shield/proc/get_heraldry_options()
	var/static/list/cached_by_type = list()
	if(!cached_by_type[icon_state])
		var/list/options = list()
		var/icon/heraldry_icon = new('icons/roguetown/weapons/legacy_shield_heraldry.dmi')
		for(var/heraldry_state_name in heraldry_icon.IconStates())
			if(findtext(heraldry_state_name, "[icon_state]_") == 1)
				options += copytext(heraldry_state_name, length("[icon_state]_") + 1)
		cached_by_type[icon_state] = sortList(options)
	return cached_by_type[icon_state]

/// Returns list of generic flat heraldry states from shield_heraldry_flat.dmi
/obj/item/rogueweapon/shield/proc/get_other_heraldry_options()
	var/static/list/cached_flat = null
	if(!cached_flat)
		cached_flat = list()
		var/icon/J = new('icons/roguetown/weapons/shield_heraldry_flat.dmi')
		for(var/s in J.IconStates())
			if(length(s))
				cached_flat += s
		cached_flat = sortList(cached_flat)
	return cached_flat

/** 
* Mask a heraldry icon to only show within the paintable area of the shields. To create these masks, I copied the existing shield sprites and then applied a 7-color bright greyscale palette, mapping darkest to brightest in this order:
* #B8B8B8, #C2C2C2, #CCCCCC, #D6D6D6, #E2E2E2, #EFEFEF, #FFFFFF
* For kite shield I specifically applied dark edges to the side to create the illusion of edge
* This was done with Aseprite's Replace Color tool. Wooden Shield has 7 colors, Kite & Heater had 8, and Iron had something like 15. I compressed the rest's range.
* Iron Shield had like 7 colors that were just a tiny variation with one pixel it felt like - so I just compressed literally all of them into E2E2E2 with no actual loss of fidelity. 
* If you want edge, boss, rims etc. to be dynamically excluded just paint them transparent.
* This applies a shading and 3D depth to a flat heraldry, and allows us to in the future uses heraldry across multiple shields. For now, since I have no art skills I cannot retroactively convert the existing per shield heraldry to a flat heraldry that is then, applied dynamically on top.
* But once artist catch up to my work this will enables us to share 1 heraldry across 4 or more shields with very simple work.
*/
/obj/item/rogueweapon/shield/proc/mask_heraldry_to_shield(heraldry_state_name)
	var/icon/heraldry
	var/list/flat_states = icon_states('icons/roguetown/weapons/shield_heraldry_flat.dmi')
	var/is_flat = (heraldry_state_name in flat_states)
	if(is_flat)
		heraldry = new /icon('icons/roguetown/weapons/shield_heraldry_flat.dmi', heraldry_state_name)
	else
		heraldry = new /icon('icons/roguetown/weapons/legacy_shield_heraldry.dmi', heraldry_state_name)

	if(is_flat && (heraldry_x_offset || heraldry_y_offset))
		if(heraldry_x_offset > 0)
			heraldry.Shift(EAST, heraldry_x_offset)
		else if(heraldry_x_offset < 0)
			heraldry.Shift(WEST, abs(heraldry_x_offset))
		if(heraldry_y_offset > 0)
			heraldry.Shift(NORTH, heraldry_y_offset)
		else if(heraldry_y_offset < 0)
			heraldry.Shift(SOUTH, abs(heraldry_y_offset))

	var/mask_state = "[icon_state]_mask"
	var/icon/mask = new /icon('icons/roguetown/weapons/shield_heraldry_masks.dmi', mask_state)
	heraldry.Blend(mask, ICON_MULTIPLY)
	return heraldry

/obj/item/rogueweapon/shield/proc/apply_heraldry(full_state)
	cut_overlays()
	heraldry_state = full_state
	heraldry_preview = null
	if(full_state)
		var/icon/masked = mask_heraldry_to_shield(full_state)
		var/mutable_appearance/heraldry_overlay = mutable_appearance(masked)
		heraldry_overlay.appearance_flags = NO_CLIENT_COLOR
		add_overlay(heraldry_overlay)
	update_icon()

/obj/item/rogueweapon/shield/get_onmob_overlay_signature()
	return "[..()]|[heraldry_state]|[heraldry_x_offset]|[heraldry_y_offset]"

/obj/item/rogueweapon/shield/proc/open_heraldry_ui(mob/user)
	var/list/native = get_heraldry_options()
	var/list/others = get_other_heraldry_options()
	if(!length(native) && !length(others))
		to_chat(user, span_warning("No heraldries available."))
		return

	var/datum/browser/menu = new(user, "shield_heraldry", "Shield Heraldry", 800, 650, src)
	var/list/dat = list()
	dat += "<head><style>"
	dat += "body { background-color: #2b2b2b; color: #d4d4d4; font-family: Arial, sans-serif; text-align: center; margin: 8px; }"
	dat += "h3 { margin: 4px 0; color: #c8a84e; }"
	dat += "h4 { margin: 8px 0 4px; color: #a89060; font-size: 13px; }"
	dat += ".preview img, .grid img { image-rendering: pixelated; image-rendering: crisp-edges; }"
	dat += ".grid { display: flex; flex-wrap: wrap; justify-content: center; gap: 4px; margin: 4px 0; }"
	dat += ".hopt { display: inline-block; padding: 3px; border: 2px solid #444; text-align: center; text-decoration: none; color: #d4d4d4; vertical-align: top; }"
	dat += ".hopt:hover { border-color: #c8a84e; }"
	dat += ".hopt.sel { border-color: #ffd700; background-color: #3a3520; }"
	dat += ".hopt small { font-size: 10px; display: block; }"
	dat += ".actions { margin-top: 10px; }"
	dat += ".actions a { color: #c8a84e; text-decoration: none; padding: 4px 12px; border: 1px solid #c8a84e; margin: 0 4px; }"
	dat += ".actions a:hover { background-color: #c8a84e; color: #1a1a1a; }"
	dat += "</style></head>"
	dat += "<body>"
	dat += "<h3>Shield Heraldry</h3>"

	var/active = heraldry_preview || heraldry_state
	dat += "<div class='preview'>"
	if(active)
		var/icon/raw_preview
		var/list/flat_check = icon_states('icons/roguetown/weapons/shield_heraldry_flat.dmi')
		if(active in flat_check)
			raw_preview = new /icon('icons/roguetown/weapons/shield_heraldry_flat.dmi', active)
		else
			raw_preview = new /icon('icons/roguetown/weapons/legacy_shield_heraldry.dmi', active)
		var/icon/masked_heraldry = mask_heraldry_to_shield(active)
		var/icon/combined_preview = new /icon(icon, icon_state)
		combined_preview.Blend(masked_heraldry, ICON_OVERLAY)
		dat += "<img src='data:image/png;base64,[icon2base64(raw_preview)]' width='96' height='96'>"
		dat += "<img src='data:image/png;base64,[icon2base64(combined_preview)]' width='96' height='96'>"
		var/display_name = active
		if(findtext(active, "[icon_state]_") == 1)
			display_name = copytext(active, length("[icon_state]_") + 1)
		dat += "<br>[display_name]"
	else
		var/icon/shield_preview = new /icon(icon, icon_state, SOUTH)
		dat += "<img src='data:image/png;base64,[icon2base64(shield_preview)]' width='96' height='96'>"
		dat += "<br><small>No heraldry selected</small>"
	dat += "</div>"

	if(length(native))
		dat += "<h4>This Shield</h4>"
		dat += "<div class='grid'>"
		for(var/h_name in native)
			var/full = "[icon_state]_[h_name]"
			var/icon/h_icon = new /icon('icons/roguetown/weapons/legacy_shield_heraldry.dmi', full, SOUTH)
			var/sel_class = (active == full) ? " sel" : ""
			dat += "<a href='?src=\ref[src];pick_heraldry=[url_encode(full)]' class='hopt[sel_class]'>"
			dat += "<img src='data:image/png;base64,[icon2base64(h_icon)]' width='48' height='48'>"
			dat += "<small>[h_name]</small></a>"
		dat += "</div>"

	if(length(others))
		dat += "<h4>Generic Heraldry</h4>"
		dat += "<div class='grid'>"
		for(var/full_state in others)
			var/icon/o_raw = new /icon('icons/roguetown/weapons/shield_heraldry_flat.dmi', full_state)
			var/icon/o_masked = mask_heraldry_to_shield(full_state)
			var/sel_class = (active == full_state) ? " sel" : ""
			dat += "<a href='?src=\ref[src];pick_heraldry=[url_encode(full_state)]' class='hopt[sel_class]'>"
			dat += "<img src='data:image/png;base64,[icon2base64(o_raw)]' width='48' height='48'>"
			dat += "<img src='data:image/png;base64,[icon2base64(o_masked)]' width='48' height='48'>"
			dat += "<small>[full_state]</small></a>"
		dat += "</div>"

	dat += "<div class='actions'>"
	if(active)
		dat += "<a href='?src=\ref[src];apply_heraldry=1'>Apply</a>"
	if(heraldry_state)
		dat += "<a href='?src=\ref[src];clear_heraldry=1'>Remove</a>"
	dat += "</div>"
	dat += "</body>"

	menu.set_content("<html>[dat.Join("")]</html>")
	menu.open()

/obj/item/rogueweapon/shield/proc/has_heraldry_mask()
	var/mask_state = "[icon_state]_mask"
	var/list/available = icon_states('icons/roguetown/weapons/shield_heraldry_masks.dmi')
	return (mask_state in available)

/obj/item/rogueweapon/shield/obj_break(damage_flag)
	. = ..()
	// Clear heraldry so the player can re-apply it after repairing
	heraldry_state = null
	heraldry_preview = null

/obj/item/rogueweapon/shield/attack_right(mob/user)
	if(!has_heraldry_mask())
		to_chat(user, span_warning("This shield cannot bear heraldry."))
		return ..()
	if(heraldry_state)
		return ..()
	open_heraldry_ui(user)

/obj/item/rogueweapon/shield/Topic(href, href_list)
	. = ..()
	if(.)
		return
	if(!ishuman(usr))
		return
	if(!usr.canUseTopic(src, BE_CLOSE, NO_DEXTERITY))
		return

	if(href_list["pick_heraldry"])
		heraldry_preview = href_list["pick_heraldry"]
		open_heraldry_ui(usr)
	else if(href_list["apply_heraldry"])
		var/to_apply = heraldry_preview || heraldry_state
		if(to_apply)
			apply_heraldry(to_apply)
		open_heraldry_ui(usr)
	else if(href_list["clear_heraldry"])
		apply_heraldry(null)
		open_heraldry_ui(usr)

/obj/item/rogueweapon/shield/wood/getonmobprop(tag)
	. = ..()
	if(tag)
		switch(tag)
			if("gen")
				return list("shrink" = 0.6,"sx" = -5,"sy" = -1,"nx" = 6,"ny" = -1,"wx" = 0,"wy" = -2,"ex" = 0,"ey" = -2,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 0,"sflip" = 0,"wflip" = 0,"eflip" = 0)
			if("onback")
				return list("shrink" = 0.6,"sx" = 1,"sy" = 4,"nx" = 1,"ny" = 2,"wx" = 3,"wy" = 3,"ex" = 0,"ey" = 2,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 8,"sflip" = 0,"wflip" = 0,"eflip" = 0,"northabove" = 1,"southabove" = 0,"eastabove" = 0,"westabove" = 0)

/obj/item/rogueweapon/shield/tower
	name = "tower shield"
	desc = "A gigantic, iron reinforced shield that covers the entire body, a design-copy of the Aasimar shields of an era gone by."
	icon_state = "shield_tower"
	force = 6
	throwforce = 10
	throw_speed = 1
	throw_range = 3
	wlength = WLENGTH_NORMAL
	resistance_flags = FLAMMABLE
	var/swapped = FALSE
	wdefense = 10
	coverage = 70
	heraldry_x_offset = 1 // Shift right by 1px to center flat heraldry.
	parrysound = list('sound/combat/parry/shield/towershield (1).ogg','sound/combat/parry/shield/towershield (2).ogg','sound/combat/parry/shield/towershield (3).ogg')
	max_integrity = 280
	anvilrepair = /datum/skill/craft/weaponsmithing
	smeltresult = /obj/item/ingot/iron

/obj/item/rogueweapon/shield/tower/holysee
	name = "see shield"
	desc = "A final, staunch line against the darkness. For it's not what is before the shield-carrier that matters, but the home behind them."
	icon_state = "gsshield"
	force = 20
	throwforce = 10
	throw_speed = 1
	throw_range = 3
	possible_item_intents = list(SHIELD_BASH_METAL, SHIELD_BLOCK, SHIELD_SMASH_METAL)
	wlength = WLENGTH_NORMAL
	resistance_flags = null
	flags_1 = CONDUCT_1
	wdefense = 11
	coverage = 70
	attacked_sound = list('sound/combat/parry/shield/metalshield (1).ogg','sound/combat/parry/shield/metalshield (2).ogg','sound/combat/parry/shield/metalshield (3).ogg')
	parrysound = list('sound/combat/parry/shield/metalshield (1).ogg','sound/combat/parry/shield/metalshield (2).ogg','sound/combat/parry/shield/metalshield (3).ogg')
	max_integrity = 300
	smeltresult = /obj/item/ingot/steelholy

/obj/item/rogueweapon/shield/tower/holysee/MiddleClick(mob/user, params)
	. = ..()
	swapped = !swapped
	update_icon()

/obj/item/rogueweapon/shield/tower/holysee/update_icon()
	. = ..()
	if(swapped)
		icon_state = "gsshielddark"
	else
		icon_state = "gsshield"


/obj/item/rogueweapon/shield/tower/getonmobprop(tag)
	. = ..()
	if(tag)
		switch(tag)
			if("gen")
				return list("shrink" = 0.6,"sx" = -5,"sy" = -1,"nx" = 6,"ny" = -1,"wx" = 0,"wy" = -2,"ex" = 0,"ey" = -2,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 0,"sflip" = 0,"wflip" = 0,"eflip" = 0)
			if("onback")
				return list("shrink" = 0.6,"sx" = 1,"sy" = 4,"nx" = 1,"ny" = 2,"wx" = 3,"wy" = 3,"ex" = 0,"ey" = 2,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 8,"sflip" = 0,"wflip" = 0,"eflip" = 0,"northabove" = 1,"southabove" = 0,"eastabove" = 0,"westabove" = 0)

/obj/item/rogueweapon/shield/tower/pavise
	name = "pavise shield"
	desc = "An imposing rectangular shield crafted from thick ash planks reinforced with wrought-iron bands. A prominent central ridge runs down its front, while the face is wrapped in boiled leather."
	icon_state = "pavise_basic_icon"
	item_state = "pavise_basic_icon"
	icon = 'icons/roguetown/weapons/pavise_shield.dmi'
	lefthand_file = 'icons/roguetown/weapons/pavise_shield.dmi'
	righthand_file = 'icons/roguetown/weapons/pavise_shield.dmi'
	experimental_inhand = FALSE
	experimental_onback = FALSE
	possible_item_intents = list(SHIELD_BASH, SHIELD_BLOCK, SHIELD_SMASH, /datum/intent/shield/deploy)
	coverage = 80
	max_integrity = 320
	parrysound = list('sound/combat/parry/shield/towershield (1).ogg','sound/combat/parry/shield/towershield (2).ogg','sound/combat/parry/shield/towershield (3).ogg')
	attacked_sound = list('sound/combat/parry/shield/towershield (1).ogg','sound/combat/parry/shield/towershield (2).ogg','sound/combat/parry/shield/towershield (3).ogg')
	anvilrepair = /datum/skill/craft/weaponsmithing
	resistance_flags = FLAMMABLE
	smeltresult = /obj/item/rogueore/coal
	var/heraldry = "basic"
	var/heraldry_changed = FALSE

/obj/item/rogueweapon/shield/tower/pavise/Initialize(mapload)
	. = ..()
	update_icon()

/obj/item/rogueweapon/shield/tower/pavise/update_icon()
	icon_state = "pavise_[heraldry]_icon"
	item_state = icon_state
	return ..()

/proc/pick_pavise_heraldry(mob/user)
	var/choice = input(user, "Choose the pavise heraldry", "ROGUETOWN") as null|anything in list("White", "Yellow", "Red", "Army")
	switch(choice)
		if("White")
			return "basic"
		if("Yellow")
			return "yellow"
		if("Red")
			return "red"
		if("Army")
			return "army"

/obj/item/rogueweapon/shield/tower/pavise/build_worn_icon(default_layer = 0, default_icon_file = null, isinhands = FALSE, femaleuniform = NO_FEMALE_UNIFORM, override_state = null, female = FALSE, customi = null, sleeveindex, boobed_overlay = FALSE, icon/clip_mask = null)
	if(isinhands && isliving(loc))
		var/mob/living/holder = loc
		var/held_index = holder.get_held_index_of_item(src)
		if(held_index)
			override_state = "pavise_[heraldry]_in_[held_index % 2 ? "left" : "right"]"
	else
		default_icon_file = icon
		override_state = "pavise_[heraldry]_back"
	return ..(default_layer, default_icon_file, isinhands, femaleuniform, override_state, female, customi, sleeveindex, boobed_overlay, clip_mask)

/obj/item/rogueweapon/shield/tower/pavise/attack_right(mob/user)
	if(!user || user.incapacitated())
		return
	if(heraldry_changed)
		to_chat(user, span_warning("The pavise's heraldry can only be changed once."))
		return

	var/new_heraldry = pick_pavise_heraldry(user)
	if(isnull(new_heraldry) || QDELETED(src))
		return

	heraldry = new_heraldry
	heraldry_changed = TRUE
	update_icon()
	if(iscarbon(user))
		var/mob/living/carbon/carbon_user = user
		carbon_user.update_inv_hands()
		carbon_user.update_inv_back()

/obj/item/rogueweapon/shield/tower/pavise/afterattack(atom/target, mob/user, proximity_flag, click_parameters)
	. = ..()
	if(!proximity_flag || !isturf(target) || user.used_intent?.type != /datum/intent/shield/deploy)
		return

	var/turf/user_turf = get_turf(user)
	var/turf/front_turf = get_step(user, user.dir)
	var/turf/deploy_turf
	if(target == user_turf)
		deploy_turf = user_turf
	else if(target == front_turf)
		deploy_turf = front_turf
	else
		return
	var/exclude_mobs = deploy_turf == user_turf
	if(!isopenturf(deploy_turf) || istype(deploy_turf, /turf/open/water) || istype(deploy_turf, /turf/open/transparent/openspace) || deploy_turf.is_blocked_turf(exclude_mobs = exclude_mobs))
		to_chat(user, span_warning("There isn't enough room to deploy the pavise."))
		return
	if(!do_after(user, 2 SECONDS, target = deploy_turf, same_direction = TRUE))
		return
	if(QDELETED(src) || !user.is_holding(src) || get_turf(user) != user_turf)
		return
	if(deploy_turf == front_turf && get_step(user, user.dir) != deploy_turf)
		return
	if(!isopenturf(deploy_turf) || istype(deploy_turf, /turf/open/water) || istype(deploy_turf, /turf/open/transparent/openspace) || deploy_turf.is_blocked_turf(exclude_mobs = exclude_mobs))
		return

	var/obj/structure/fluff/railing/pavise/deployed = new(deploy_turf)
	deployed.dir = user.dir
	deployed.getwlayer(deployed.dir)
	deployed.heraldry = heraldry
	deployed.heraldry_changed = heraldry_changed
	deployed.update_icon()
	deployed.max_integrity = max_integrity
	deployed.obj_integrity = obj_integrity
	qdel(src)

/obj/structure/fluff/railing/pavise
	name = "deployed pavise shield"
	desc = "A pavise shield planted firmly in the ground, serving as a protective barrier."
	icon = 'icons/roguetown/weapons/pavise_shield.dmi'
	icon_state = "pavise_basic_ground"
	anchored = TRUE
	density = TRUE
	opacity = TRUE
	climbable = FALSE
	pass_crawl = FALSE
	max_integrity = 320
	resistance_flags = FLAMMABLE
	var/heraldry = "basic"
	var/heraldry_changed = FALSE

/obj/structure/fluff/railing/pavise/getwlayer(dirin)
	. = ..()
	if(dirin == WEST || dirin == EAST)
		layer = ABOVE_MOB_LAYER
	if(dirin == SOUTH)
		plane = GAME_PLANE_UPPER
	else
		plane = GAME_PLANE

/obj/structure/fluff/railing/pavise/update_icon()
	icon_state = "pavise_[heraldry]_ground"
	return ..()

/obj/structure/fluff/railing/pavise/attack_right(mob/user)
	if(!user || user.incapacitated())
		return
	if(!user.get_active_held_item() && get_turf(user) == get_turf(src))
		setDir(turn(dir, -90))
		getwlayer(dir)
		return
	if(heraldry_changed)
		to_chat(user, span_warning("The pavise's heraldry can only be changed once."))
		return

	var/new_heraldry = pick_pavise_heraldry(user)
	if(isnull(new_heraldry) || QDELETED(src))
		return

	heraldry = new_heraldry
	heraldry_changed = TRUE
	update_icon()

/obj/structure/fluff/railing/pavise/attack_hand(mob/living/user)
	. = ..()
	if(.)
		return
	if(!user || user.incapacitated())
		return
	if(!do_after(user, 3 SECONDS, needhand = FALSE, target = src, same_direction = TRUE))
		return
	if(QDELETED(src))
		return

	var/obj/item/rogueweapon/shield/tower/pavise/picked_up = new(get_turf(src))
	picked_up.heraldry = heraldry
	picked_up.heraldry_changed = heraldry_changed
	picked_up.update_icon()
	picked_up.max_integrity = max_integrity
	picked_up.obj_integrity = obj_integrity
	user.put_in_hands(picked_up)
	qdel(src)

/obj/item/rogueweapon/shield/tower/metal
	name = "kite shield"
	desc = "A kite-shaped iron shield. Reliable and sturdy."
	icon_state = "kitesh"
	force = 20
	throwforce = 10
	throw_speed = 1
	throw_range = 3
	possible_item_intents = list(SHIELD_BASH_METAL, SHIELD_BLOCK, SHIELD_SMASH_METAL)
	wlength = WLENGTH_NORMAL
	resistance_flags = null
	flags_1 = CONDUCT_1
	wdefense = 12
	coverage = 70
	attacked_sound = list('sound/combat/parry/shield/metalshield (1).ogg','sound/combat/parry/shield/metalshield (2).ogg','sound/combat/parry/shield/metalshield (3).ogg')
	parrysound = list('sound/combat/parry/shield/metalshield (1).ogg','sound/combat/parry/shield/metalshield (2).ogg','sound/combat/parry/shield/metalshield (3).ogg')
	max_integrity = 300
	anvilrepair = /datum/skill/craft/weaponsmithing
	smeltresult = /obj/item/ingot/steel

/obj/item/rogueweapon/shield/tower/metal/getonmobprop(tag)
	if(tag)
		switch(tag)
			if("gen")
				return list("shrink" = 0.6,"sx" = -5,"sy" = -1,"nx" = 6,"ny" = -1,"wx" = 0,"wy" = -2,"ex" = 0,"ey" = -2,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 0,"sflip" = 0,"wflip" = 0,"eflip" = 0)
			if("onback")
				return list("shrink" = 0.6,"sx" = 1,"sy" = 4,"nx" = 1,"ny" = 2,"wx" = 3,"wy" = 3,"ex" = 0,"ey" = 2,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 8,"sflip" = 0,"wflip" = 0,"eflip" = 0,"northabove" = 1,"southabove" = 0,"eastabove" = 0,"westabove" = 0)
	return ..()

/obj/item/rogueweapon/shield/tower/metal/ancient
	name = "ancient shield"
	desc = "A venerable scutum, plated with polished gilbranze. An undying legionnaire's closest friend; that which rebukes arrow-and-bolt alike with unphasing prejudice. It is a reminder - one of many - that Her ambition cannot be stopped."
	icon_state = "ancientsh"
	smeltresult = /obj/item/ingot/aaslag

/obj/item/rogueweapon/shield/tower/metal/ancient/getonmobprop(tag)
	if(tag)
		switch(tag)
			if("gen")
				return list("shrink" = 0.8,"sx" = -5,"sy" = -1,"nx" = 6,"ny" = -1,"wx" = 0,"wy" = -2,"ex" = 0,"ey" = -2,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 0,"sflip" = 0,"wflip" = 0,"eflip" = 0)
			if("onback")
				return list("shrink" = 0.8,"sx" = 1,"sy" = 4,"nx" = 1,"ny" = 2,"wx" = 3,"wy" = 3,"ex" = 0,"ey" = 2,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 8,"sflip" = 0,"wflip" = 0,"eflip" = 0,"northabove" = 1,"southabove" = 0,"eastabove" = 0,"westabove" = 0)
	return ..()

/obj/item/rogueweapon/shield/tower/metal/zizo
	name = "avantyne darkshield"
	desc = "An interloper in causality's ever-so-fragile stream, woven from wafers to ward against those who're not yet ready to comprehend \
	the gospel of Her disciples. Zizo sought to ward Her children from extinction, but failed, and in the throes of divine mania, She had come \
	to realize that this world was no longer worth saving."
	unenchantable = TRUE
	max_integrity = 400
	force = 25
	throwforce = 20
	coverage = 75
	wdefense = 13
	icon_state = "zizoshield"

/obj/item/rogueweapon/shield/tower/metal/zizo/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/cursed_item, TRAIT_CABAL, "SHIELD")

/obj/item/rogueweapon/shield/iron/graggar
	name = "vicious targe"
	desc = "A decorated targe, splattered and sanctified with the trophies of Psydonia's most dangerous hunters. No matter the icy rains, \
	no matter the scorching heat – no matter the wrath of their enemies, Graggar never faltered in His arms. When Ravox broke their oath and \
	rescinded their claim to Godhood, grief could not describe what He had felt."
	icon_state = "graggarshield"
	unenchantable = TRUE
	max_integrity = 300

/obj/item/rogueweapon/shield/iron/graggar/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/cursed_item, TRAIT_HORDE, "SHIELD", "RENDERED ASUNDER")

/obj/item/rogueweapon/shield/tower/metal/ancient/decrepit
	name = "decrepit shield"
	desc = "A hefty tower shield, wrought from frayed bronze. Looped with dried kelp and reeking of saltwater, you'd assume that this had been fished out from the remains of a long-sunken warship.. alongside its former legionnaire."
	max_integrity = 120
	wdefense = 9
	blade_dulling = DULLING_SHAFT_CONJURED
	color = "#bb9696"
	anvilrepair = null

/obj/item/rogueweapon/shield/tower/metal/gold
	name = "golden shield"
	desc = "A resplendant kite shield, assembled from six golden plates that've been hooked together by a glimmering holy sigil. Nobility may be fragile, \
	but - so long as its grip remains steadfast - none could ever hope to sever its weakest link."
	icon_state = "goldshield"
	force = 25
	throwforce = 35
	throw_speed = 1
	throw_range = 3
	possible_item_intents = list(SHIELD_BASH_METAL, SHIELD_BLOCK, SHIELD_SMASH_METAL)
	wlength = WLENGTH_NORMAL
	resistance_flags = null
	flags_1 = CONDUCT_1
	wdefense = 14
	coverage = 90
	attacked_sound = list('sound/combat/parry/shield/metalshield (1).ogg','sound/combat/parry/shield/metalshield (2).ogg','sound/combat/parry/shield/metalshield (3).ogg')
	parrysound = list('sound/combat/parry/shield/metalshield (1).ogg','sound/combat/parry/shield/metalshield (2).ogg','sound/combat/parry/shield/metalshield (3).ogg')
	max_integrity = 50
	smeltresult = /obj/item/ingot/gold
	unenchantable = TRUE

/obj/item/rogueweapon/shield/tower/metal/gold/king
	name = "golden shield"
	desc = "A resplendant kite shield, assembled from six golden plates that've been hooked together by a glimmering holy sigil socketed with a dorpel. Nobility may be fragile, \
	but - so long as its grip remains steadfast - none could ever hope to sever its weakest link."
	icon_state = "goldshieldking"
	max_integrity = 75
	sellprice = 300

/obj/item/rogueweapon/shield/tower/metal/psy
	name = "Covenant"
	desc = "A Psydonian endures. A Psydonian preserves themselves. A Psydonian preserves His flock."
	icon_state = "psyshield"
	force = 15
	throwforce = 5
	throw_speed = 1
	throw_range = 3
	possible_item_intents = list(SHIELD_BASH_METAL, SHIELD_BLOCK, SHIELD_SMASH_METAL)
	wlength = WLENGTH_NORMAL
	resistance_flags = null
	flags_1 = CONDUCT_1
	wdefense = 14
	coverage = 50
	attacked_sound = list('sound/combat/parry/shield/metalshield (1).ogg','sound/combat/parry/shield/metalshield (2).ogg','sound/combat/parry/shield/metalshield (3).ogg')
	parrysound = list('sound/combat/parry/shield/metalshield (1).ogg','sound/combat/parry/shield/metalshield (2).ogg','sound/combat/parry/shield/metalshield (3).ogg')
	max_integrity = 350
	is_silver = TRUE
	smeltresult = /obj/item/ingot/silverblessed

/obj/item/rogueweapon/shield/tower/metal/psy/ComponentInitialize()
	AddComponent(\
		/datum/component/silverbless,\
		pre_blessed = BLESSING_PSYDONIAN,\
		silver_type = SILVER_PSYDONIAN,\
		added_force = -3,\
		added_blade_int = 0,\
		added_int = 100,\
		added_def = 1,\
	)

/obj/item/rogueweapon/shield/tower/zyb
	name = "rider shield"
	desc = "A shield of Zybantine design. Clever usage of wood, iron, and leather make an impressive match for any weapon."
	icon_state = "desert_rider"
	possible_item_intents = list(SHIELD_BASH_METAL, SHIELD_BLOCK)
	force = 25
	throwforce = 25 //for cosplaying captain Zybantine
	wdefense = 11
	max_integrity = 220 //not fully metal but not fully wood either
	anvilrepair = /datum/skill/craft/carpentry
	smeltresult = /obj/item/ingot/iron
	dropshrink = 0.75

/obj/item/rogueweapon/shield/tower/zyb/getonmobprop(tag)
	. = ..()
	if(tag)
		switch(tag)
			if("gen")
				return list("shrink" = 0.6,"sx" = -5,"sy" = -1,"nx" = 6,"ny" = -1,"wx" = 0,"wy" = -2,"ex" = 0,"ey" = -2,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 0,"sflip" = 0,"wflip" = 1,"eflip" = 0)
			if("onback")
				return list("shrink" = 0.6,"sx" = 1,"sy" = 4,"nx" = 1,"ny" = 2,"wx" = 3,"wy" = 3,"ex" = 0,"ey" = 2,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 8,"sflip" = 0,"wflip" = 0,"eflip" = 0,"northabove" = 1,"southabove" = 0,"eastabove" = 0,"westabove" = 0)

/obj/item/rogueweapon/shield/tower/spidershield
	name = "spider shield"
	desc = "A bulky shield of spike-like lengths molten together. The motifs evoke anything but safety and protection."
	icon_state = "spidershield"
	coverage = 55
	force = 25//it's a big spikey shield, it should hurt people
	resistance_flags = FIRE_PROOF//need this so it doesnt inherit flammability from tower shield parent
	possible_item_intents = list(SHIELD_BASH_METAL, SHIELD_BLOCK, SHIELD_SMASH_METAL)

/obj/item/rogueweapon/shield/buckler
	name = "buckler"
	desc = "A sturdy buckler shield. Will block anything you can imagine."
	icon_state = "bucklersh"
	slot_flags = ITEM_SLOT_HIP | ITEM_SLOT_BACK
	force = 20
	throwforce = 10
	dropshrink = 0.8
	resistance_flags = null
	possible_item_intents = list(SHIELD_BASH_METAL, SHIELD_BLOCK, SHIELD_SMASH_METAL)
	wdefense = 9
	coverage = 10
	attacked_sound = list('sound/combat/parry/shield/metalshield (1).ogg','sound/combat/parry/shield/metalshield (2).ogg','sound/combat/parry/shield/metalshield (3).ogg')
	parrysound = list('sound/combat/parry/shield/metalshield (1).ogg','sound/combat/parry/shield/metalshield (2).ogg','sound/combat/parry/shield/metalshield (3).ogg')
	max_integrity = 130
	associated_skill = /datum/skill/combat/shields
	grid_width = 32
	grid_height = 64
	anvilrepair = /datum/skill/craft/weaponsmithing
	smeltresult = /obj/item/ingot/steel

/obj/item/rogueweapon/shield/buckler/equipped(mob/user, slot, initial)
	. = ..()
	if(HAS_TRAIT(user, TRAIT_GNARLYDIGITS))
		to_chat(user, span_danger("Woe! the handle of the [src] is too small for me to hold onto!"))
		forceMove(user.loc)

/obj/item/rogueweapon/shield/buckler/examine(mob/living/user)
	. = ..()
	. += "Buckler uses the skill of your active weapon to parry. Otherwise it uses your shields skill."

/// Returns the associated skill to be used to parry with. Changes based on the associated_skill of the main hand so long as it's a combat skill
/obj/item/rogueweapon/shield/buckler/proc/bucklerskill(mob/living/blocker)
	if(!ishuman(blocker))
		return
	associated_skill = /datum/skill/combat/shields
	var/obj/item/mainhand = blocker.get_active_held_item()
	if(!isitem(mainhand) || istype(mainhand, /obj/item/rogueweapon/shield/buckler))
		return
	if(mainhand.can_parry && mainhand.associated_skill && ispath(mainhand.associated_skill, /datum/skill/combat))
		associated_skill = mainhand.associated_skill

/obj/item/rogueweapon/shield/buckler/getonmobprop(tag)
	. = ..()
	if(tag)
		switch(tag)
			if("gen")
				return list("shrink" = 0.6,"sx" = -5,"sy" = -1,"nx" = 6,"ny" = -1,"wx" = 0,"wy" = -2,"ex" = 0,"ey" = -2,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 0,"sflip" = 0,"wflip" = 1,"eflip" = 0)
			if("onback")
				return list("shrink" = 0.6,"sx" = 1,"sy" = 4,"nx" = 1,"ny" = 2,"wx" = 3,"wy" = 3,"ex" = 0,"ey" = 2,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 8,"sflip" = 0,"wflip" = 0,"eflip" = 0,"northabove" = 1,"southabove" = 0,"eastabove" = 0,"westabove" = 0)

/obj/item/rogueweapon/shield/buckler/ancient
	name = "ancient buckler"
	desc = "A rounded parrying shield, cast from polished gilbranze. Despite its unseemly, brittle appearance, the scars inflicted by \
	reflected blades only faintly mar the unnatural craftsmanship."
	icon_state = "ancient_buckler"
	smeltresult = /obj/item/ingot/aaslag

/obj/item/rogueweapon/shield/buckler/ancient/decrepit
	name = "decrepit buckler"
	desc = "An object once before its time, now out of it. The artisan's hammerstrikes are still visible in the mottled surface, yet \
	the encroach of rust and rot threatens even this memory."
	force = 12
	throwforce = 6
	max_integrity = 40

/obj/item/rogueweapon/shield/heater
	name = "heater shield"
	desc = "A sturdy wood and leather shield. Made to not be too encumbering while still providing good protection."
	icon_state = "heatersh"
	force = 15
	throwforce = 10
	dropshrink = 0.8
	coverage = 50
	attacked_sound = list('sound/combat/parry/shield/towershield (1).ogg','sound/combat/parry/shield/towershield (2).ogg','sound/combat/parry/shield/towershield (3).ogg')
	parrysound = list('sound/combat/parry/shield/towershield (1).ogg','sound/combat/parry/shield/towershield (2).ogg','sound/combat/parry/shield/towershield (3).ogg')
	max_integrity = 220
	smeltresult = /obj/item/ash

/obj/item/rogueweapon/shield/heater/getonmobprop(tag)
	. = ..()
	if(tag)
		switch(tag)
			if("gen")
				return list("shrink" = 0.6,"sx" = -5,"sy" = -1,"nx" = 6,"ny" = -1,"wx" = 0,"wy" = -2,"ex" = 0,"ey" = -2,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 0,"sflip" = 0,"wflip" = 0,"eflip" = 0)
			if("onback")
				return list("shrink" = 0.6,"sx" = 1,"sy" = 4,"nx" = 1,"ny" = 2,"wx" = 3,"wy" = 3,"ex" = 0,"ey" = 2,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 8,"sflip" = 0,"wflip" = 0,"eflip" = 0,"northabove" = 1,"southabove" = 0,"eastabove" = 0,"westabove" = 0)


/obj/item/rogueweapon/shield/iron
	name = "iron shield"
	desc = "A heavy iron shield. It's cheaper than steel, but more encumbering."
	icon_state = "ironsh"
	force = 20
	throwforce = 25 // "I can do this all day."
	dropshrink = 0.8
	coverage = 50
	attacked_sound = list('sound/combat/parry/shield/metalshield (1).ogg','sound/combat/parry/shield/metalshield (2).ogg','sound/combat/parry/shield/metalshield (3).ogg')
	parrysound = list('sound/combat/parry/shield/metalshield (1).ogg','sound/combat/parry/shield/metalshield (2).ogg','sound/combat/parry/shield/metalshield (3).ogg')
	possible_item_intents = list(SHIELD_SMASH_METAL, SHIELD_BLOCK) // No SHIELD_BASH. Too heavy to swing quickly, or something.
	max_integrity = 220
	anvilrepair = /datum/skill/craft/weaponsmithing
	smeltresult = /obj/item/ingot/iron

/obj/item/rogueweapon/shield/iron/getonmobprop(tag)
	. = ..()
	if(tag)
		switch(tag)
			if("gen")
				return list("shrink" = 0.6,"sx" = -5,"sy" = -1,"nx" = 6,"ny" = -1,"wx" = 0,"wy" = -2,"ex" = 0,"ey" = -2,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 0,"sflip" = 0,"wflip" = 0,"eflip" = 0)
			if("onback")
				return list("shrink" = 0.6,"sx" = 1,"sy" = 4,"nx" = 1,"ny" = 2,"wx" = 3,"wy" = 3,"ex" = 0,"ey" = 2,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 8,"sflip" = 0,"wflip" = 0,"eflip" = 0,"northabove" = 1,"southabove" = 0,"eastabove" = 0,"westabove" = 0)

#undef SHIELD_BANG_COOLDOWN

/obj/item/rogueweapon/shield/iron/steppesman
	name = "steppesman shield"
	desc = "A banded iron shield decorated with traditional Aavnic colours, often seen in the hands of the Steppesmen."
	icon_state = "ironsh_steppeman"
	max_integrity = 250 //+30

/obj/item/rogueweapon/shield/iron/nomad
	name = "nomad shield"
	desc = "A slim shield, likely wrought of gilbranze and iron alike. An unholy combination. \
	The work is of another lyfe, not yet seen since the first era."
	icon_state = "ironsh_nomad"//Temp, but it works.
	coverage = 40//+10
	max_integrity = 200//-20

/*/obj/item/rogueweapon/shield/buckler/freelancer
	name = "fencer's wrap"
	desc = "A traditional Etruscan quilted cloth square with a woolen cover. It can be used to daze and distract people with its bright colours and hanging steel balls."
	force = 10
	throwforce = 10
	coverage = 15
	max_integrity = 200
	possible_item_intents = list(SHIELD_BLOCK, FENCER_DAZE) */

/obj/item/rogueweapon/shield/capbuckler // unique, better buckler for knight captain
	name = "'Order'"
	desc = "A special buckler shield made out of blacksteel for the captain of the guard, adorned with the realm's crest."
	icon_state = "capbuckler"
	icon = 'icons/roguetown/weapons/special/captain.dmi'
	slot_flags = ITEM_SLOT_HIP | ITEM_SLOT_BACK
	force = 20
	throwforce = 10
	dropshrink = 0.8
	resistance_flags = null
	possible_item_intents = list(SHIELD_BASH_METAL, SHIELD_BLOCK, SHIELD_SMASH_METAL)
	wdefense = 10
	coverage = 10
	attacked_sound = list('sound/combat/parry/shield/metalshield (1).ogg','sound/combat/parry/shield/metalshield (2).ogg','sound/combat/parry/shield/metalshield (3).ogg')
	parrysound = list('sound/combat/parry/shield/metalshield (1).ogg','sound/combat/parry/shield/metalshield (2).ogg','sound/combat/parry/shield/metalshield (3).ogg')
	max_integrity = 215 // more integrity cuz blacksteel
	blade_dulling = DULLING_SHAFT_METAL
	associated_skill = /datum/skill/combat/shields
	grid_width = 32
	grid_height = 64
	sellprice = 100 // lets not make it too profitable
	smeltresult = /obj/item/ingot/blacksteel

/obj/item/rogueweapon/shield/capbuckler/examine(mob/living/user)
	. = ..()
	. += "Buckler uses the skill of your active weapon to parry. Otherwise it uses your shields skill."

/obj/item/rogueweapon/shield/capbuckler/proc/bucklerskill(mob/living/user)
	if(!ishuman(user))
		return
	var/mob/living/carbon/bucklerer = user
	var/obj/item/mainhand = bucklerer.get_active_held_item()
	var/weapon_parry = FALSE
	if(mainhand)
		if(mainhand.can_parry)
			weapon_parry = TRUE
	if(istype(mainhand, /obj/item/rogueweapon/shield/capbuckler))
		associated_skill = /datum/skill/combat/shields
	if(weapon_parry && mainhand.associated_skill)
		associated_skill = mainhand.associated_skill
	else
		associated_skill = /datum/skill/combat/shields

/obj/item/rogueweapon/shield/capbuckler/getonmobprop(tag)
	. = ..()
	if(tag)
		switch(tag)
			if("gen")
				return list("shrink" = 0.6,"sx" = -5,"sy" = -1,"nx" = 6,"ny" = -1,"wx" = 0,"wy" = -2,"ex" = 0,"ey" = -2,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 0,"sflip" = 0,"wflip" = 1,"eflip" = 0)
			if("onback")
				return list("shrink" = 0.6,"sx" = 1,"sy" = 4,"nx" = 1,"ny" = 2,"wx" = 3,"wy" = 3,"ex" = 0,"ey" = 2,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 8,"sflip" = 0,"wflip" = 0,"eflip" = 0,"northabove" = 1,"southabove" = 0,"eastabove" = 0,"westabove" = 0)

/obj/item/rogueweapon/shield/bronze
	name = "hoplon shield"
	desc = "The finest companion to a javelin, gladius, and warclub; a thick-yet-sturdy shield of bronze."
	icon_state = "bronzeshield"
	force = 25
	throwforce = 30 // DO NOT GIVE ANYTHING; BUT TAKE FROM THEM.. EVERYTHING!
	dropshrink = 0.8 // Free free to add actual designs to this shield, too, if-or-whenever.
	coverage = 60
	resistance_flags = null
	flags_1 = CONDUCT_1
	minstr = 11 //Particularly heavy to use as a melee weapon.
	attacked_sound = list('sound/combat/parry/shield/metalshield (1).ogg','sound/combat/parry/shield/metalshield (2).ogg','sound/combat/parry/shield/metalshield (3).ogg')
	parrysound = list('sound/combat/parry/shield/metalshield (1).ogg','sound/combat/parry/shield/metalshield (2).ogg','sound/combat/parry/shield/metalshield (3).ogg')
	possible_item_intents = list(/datum/intent/shield/block, /datum/intent/mace/smash/shield/metal, /datum/intent/effect/daze) // No SHIELD_BASH. Able to inflict Daze due to its weight.
	max_integrity = 260
	anvilrepair = /datum/skill/craft/weaponsmithing

/obj/item/rogueweapon/shield/bronze/getonmobprop(tag)
	. = ..()
	if(tag)
		switch(tag)
			if("gen")
				return list("shrink" = 0.6,"sx" = -5,"sy" = -1,"nx" = 6,"ny" = -1,"wx" = 0,"wy" = -2,"ex" = 0,"ey" = -2,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 0,"sflip" = 0,"wflip" = 0,"eflip" = 0)
			if("onback")
				return list("shrink" = 0.6,"sx" = 1,"sy" = 4,"nx" = 1,"ny" = 2,"wx" = 3,"wy" = 3,"ex" = -3,"ey" = 3,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 8,"sflip" = 0,"wflip" = 0,"eflip" = 0,"northabove" = 1,"southabove" = 0,"eastabove" = 0,"westabove" = 0)

/obj/item/rogueweapon/shield/bronze/great
	name = "hoplon greatshield"
	desc = "A heavy shield, taller and thicker than most of their contemporaries. It has survived the Calamity, endured the Apotheosis, and blunted the Sundering; \
	and for one final time, it shall ward this dying world from a crueler fate."
	icon_state = "bronzegreatshield"
	item_state = "bronzegreatshield"
	max_integrity = 360 //Highest integrity and passive projectile-blocking chance of most non-unique shields.
	possible_item_intents = list(/datum/intent/shield/block, /datum/intent/mace/smash/shield/metal/great, /datum/intent/effect/daze) // No SHIELD_BASH. Able to inflict Daze due to its weight.
	force = 28
	coverage = 75//for dealing with MANY persian archers
	wdefense = 10
	minstr = 12 //Requires a natural +STR modifier or statpack to double as a melee weapon, for its given class. Note that it has a heavier charge time and active stamina drain, too, as.. well, it's quite heavy.

/obj/item/rogueweapon/shield/tower/metal/blacksteel
	name = "blacksteel shield"
	desc = "A magnificent kite shield of blacksteel. Be it knight-or-knave, those who have the strength to lift it shall yet stand against perdition."
	icon_state = "blacksteelsh"
	max_integrity = 400
	force = 25
	throwforce = 30 // Funny. in a perfect world I would set this to 50
	coverage = 85//i raised this so it beats out the bronze greatshield
	smeltresult = /obj/item/ingot/blacksteel
	possible_item_intents = list(SHIELD_BASH_METAL, SHIELD_BLOCK, SHIELD_SMASH_METAL, /datum/intent/effect/daze)
	minstr = 11
	wdefense = 14

/obj/item/rogueweapon/shield/steam
	name = "steam shield"
	desc = "A sturdy wood shield that's been highly modified by an artificer. It seems to have several pipes and gears built into it."
	icon_state = "artificershield"
	force = 15
	throwforce = 10
	dropshrink = 0.8
	coverage = 60
	attacked_sound = list('sound/combat/parry/shield/towershield (1).ogg','sound/combat/parry/shield/towershield (2).ogg','sound/combat/parry/shield/towershield (3).ogg')
	parrysound = list('sound/combat/parry/shield/towershield (1).ogg','sound/combat/parry/shield/towershield (2).ogg','sound/combat/parry/shield/towershield (3).ogg')
	max_integrity = 200
	var/smoke_path = /obj/effect/particle_effect/smoke
	var/cooldowny
	var/cdtime = 20 SECONDS

/obj/item/rogueweapon/shield/steam/attack_self(mob/user)
	if(cooldowny)
		if(world.time < cooldowny + cdtime)
			to_chat(user, span_warning("[src] hisses weakly, It's still building up steam!"))
			return
	if(prob(25))
		smoke_path = /obj/effect/particle_effect/smoke/bad
	else
		smoke_path = /obj/effect/particle_effect/smoke
	var/list/thrownatoms = list()
	var/atom/throwtarget
	var/distfromcaster
	user.visible_message(span_notice("Loud whizzing clockwork and the hiss of steam comes from within [src]."))
	to_chat(user, span_warning("[user] activates a mechanism on [src]!"))
	sleep(15)
	playsound(user, 'sound/items/steamrelease.ogg', 100, FALSE, -1)
	cooldowny = world.time
	addtimer(CALLBACK(src,PROC_REF(steamready), user), cdtime)
	for(var/atom/movable/AM in oview(1, user))
		thrownatoms += AM
	for(var/turf/T in oview(2, user))
		new smoke_path(T) //smoke everywhere!

	for(var/atom/movable/AM as anything in thrownatoms)
		if(AM == user || AM.anchored)
			continue
		throwtarget = get_edge_target_turf(user, get_dir(user, get_step_away(AM, user)))
		distfromcaster = get_dist(user, AM)

		if(distfromcaster == 0)
			if(isliving(AM))
				var/mob/living/M = AM
				M.Paralyze(10)
				M.adjustFireLoss(25)
				to_chat(M, span_danger("You're slammed into the floor by [user]!"))
		else
			if(isliving(AM))
				var/mob/living/M = AM
				M.adjustFireLoss(25)
				to_chat(M, span_danger( "You're thrown back by [user]!"))
			AM.safe_throw_at(throwtarget, 4, 2, user, TRUE, force = MOVE_FORCE_OVERPOWERING)

/obj/item/rogueweapon/shield/steam/proc/steamready(mob/user)
	playsound(user, 'sound/items/steamcreation.ogg', 100, FALSE, -1)
	to_chat(user, span_warning("[src] is ready to be used again!"))
/obj/item/rogueweapon/shield/steam/getonmobprop(tag)
	. = ..()
	if(tag)
		switch(tag)
			if("gen")
				return list("shrink" = 0.6,"sx" = -5,"sy" = -1,"nx" = 6,"ny" = -1,"wx" = 0,"wy" = -2,"ex" = 0,"ey" = -2,"northabove" = 0,"southabove" = 1,"eastabove" = 1,"westabove" = 0,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 0,"sflip" = 0,"wflip" = 0,"eflip" = 0)
			if("onback")
				return list("shrink" = 0.6,"sx" = 1,"sy" = 4,"nx" = 1,"ny" = 2,"wx" = 3,"wy" = 3,"ex" = 0,"ey" = 2,"nturn" = 0,"sturn" = 0,"wturn" = 0,"eturn" = 0,"nflip" = 8,"sflip" = 0,"wflip" = 0,"eflip" = 0,"northabove" = 1,"southabove" = 0,"eastabove" = 0,"westabove" = 0)
