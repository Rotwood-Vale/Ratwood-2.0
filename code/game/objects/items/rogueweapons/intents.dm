////click cooldowns, in tenths of a second, used for various combat actions
//#define CLICK_CD_EXHAUSTED 35
//#define CLICK_CD_MELEE 12
//#define CLICK_CD_RANGE 4
//#define CLICK_CD_RAPID 2

/datum/intent
	var/name = "intent"
	var/desc = ""
	var/icon = 'icons/mob/rogueintents.dmi'
	var/icon_state = "instrike"
	var/list/attack_verb = list("hits", "strikes")
	var/obj/item/masteritem
	var/mob/living/mastermob
	var/unarmed = FALSE
	var/intent_type
	var/animname = "strike"
	var/blade_class = BCLASS_BLUNT
	var/accuracy_modifier = 0
	var/list/hitsound = list('sound/combat/hits/blunt/bluntsmall (1).ogg', 'sound/combat/hits/blunt/bluntsmall (2).ogg')
	/// Used in `checkdefense()` to see if the mob is able to parry this intent
	var/parriable_intent = TRUE
	/// Used in `checkdefense()` to see if the mob is able to dodge this intent
	var/dodgeable_intent = TRUE
	/// If above 0, this attack must be charged to reach full damage.
	var/chargetime = 0
	/// Amount of fatigue removed per tick of full charge.
	var/chargedrain = 0
	/// Fatigue removed on release.
	var/releasedrain = 1
	/// Extra fatigue removed on missing the target, or if the enemy dodges.
	var/misscost = 1
	var/tranged = 0
	/// Turns of auto-aim as well as the attack anim.
	var/noaa = FALSE
	/// Restores turf-click auto-aim on a noaa intent silently (so without the attack anim).
	var/force_autoaim = FALSE
	var/warnie = ""
	var/pointer = 'icons/effects/mousemice/human_attack.dmi'
	/// Simple unique charge icon
	var/charge_pointer = null
	/// Simple unique charged icon
	var/charged_pointer = null
	/// Invoked clickCD.
	var/clickcd = CLICK_CD_MELEE
	/// Amount of time required to stay stationary after attack. Moving during this period incurs off-balance.
	var/recovery = 0
	/// String list of chants during invoke.
	var/list/charge_invocation
	/// Allowing shooting during charge.
	var/no_early_release = FALSE
	/// Changing mob direction to cancel charge.
	var/movement_interrupt = FALSE
	/// Executes a ranged RMB proc of the same name, with no off-hand intent selected.
	var/rmb_ranged = FALSE
	var/tshield = FALSE
	var/datum/looping_sound/chargedloop = null
	var/keep_looping = TRUE
	/// Multiplied damage modifier.
	var/damfactor = 1
	/// Multiplied armour penetration modifier.
	var/penfactor = 0
	/// Whether the intent itself has integrity damage modifier. Used for rend.
	var/intent_intdamage_factor = 1
	/// Intent's demolition mod. Applied to structures / objects and shields.
	/// Minimum damage from the intent.
	var/min_intent_damage = 0
	/// Maximum damage from the intent.
	var/max_intent_damage = 99999 ///We're just gonna set it to this.
	var/demolition_mod = 1
	/// Changes the item's attack type ("blunt" - area-pressure attack, "slash" - line-pressure attack, "stab" - point-pressure attack)
	var/item_d_type = "blunt"
	var/charging_slowdown = 0
	var/warnoffset = 0
	var/swingdelay = 0
	var/swingdelay_type = SWINGDELAY_NORMAL
	/// Causes a return in /attack() but still allows to be used in attackby()
	var/no_attack = FALSE
	/// Range in tiles for melee attacks.
	var/reach = 1
	/// Unarmed miss string.
	var/miss_text
	/// Unarmed sound string.
	var/miss_sound
	/// Bool to toggle hether off-hand is required to be free or not.
	var/allow_offhand = TRUE
	/// How much glow this intent has. Used for spells
	var/glow_intensity = null
	/// The color of the glow. Used for spells
	var/glow_color = null
	/// Used to store and track mob lights.
	var/mob_light = null
	/// The effect to be added (on top) of the mob while it is charging.
	var/obj/effect/mob_charge_effect = null
	/// Custom icon for its swingdelay.
	var/custom_swingdelay = null

	/// Effective range for penfactor to apply fully.
	var/effective_range = null
	/**
	 * Effective range type. Can be Exact, Below or Above. Be sure to set this if you use effective_range!
	 * Only use this with reach is >1 because otherwise like... why.
	 */
	var/effective_range_type = EFF_RANGE_NONE
	/// Extra sharpness drain per successful & parried hit.
	var/sharpness_penalty = 0
	//--The below is for chipping on intents. Damage applied through armour, as a mechanic.
	/// If the weapon is able to blunt chip at all
	var/blunt_chipping = FALSE
	/// Effectiveness of the blunt chipping
	var/blunt_chip_strength = null

	/// Cleave pattern for hitting secondary targets on normal attacks. Null = no cleave.
	var/datum/cleave_pattern/cleave

	var/static/list/bonk_animation_types = list(
		BCLASS_BLUNT,
		BCLASS_SMASH,
	)
	var/static/list/swipe_animation_types = list(
		BCLASS_CUT,
		BCLASS_CHOP,
	)
	var/static/list/thrust_animation_types = list(
		BCLASS_STAB,
		BCLASS_PICK,
	)

/datum/intent/Destroy()
	if(istype(chargedloop))
		QDEL_NULL(chargedloop)
	if(mob_light)
		QDEL_NULL(mob_light)
	if(mob_charge_effect)
		mastermob.vis_contents -= mob_charge_effect
	if(mastermob?.curplaying == src)
		mastermob.curplaying = null
	mastermob = null
	masteritem = null
	QDEL_NULL(cleave)
	return ..()

/datum/intent/proc/examine(mob/user)
	var/list/inspec = list("----------------------")
	inspec += "<br><span class='notice'><b>[name]</b> intent</span>"
	if(desc)
		inspec += "\n[desc]"
	if(reach != 1)
		inspec += "\n<b>Reach:</b> [reach] paces"
	if(effective_range)
		var/suffix
		switch(effective_range_type)
			if(EFF_RANGE_EXACT)
				suffix = "exactly"
			if(EFF_RANGE_ABOVE)
				suffix = "at and beyond"
			if(EFF_RANGE_BELOW)
				suffix = "at and within"
			else
				CRASH("effective_range found without a valid effective_range_type on [src] intent by [user]")
		inspec += "\n<b>Effective Range:</b> [suffix] [effective_range] paces"
	if(damfactor != 1)
		inspec += "\n<b>Damage:</b> [damfactor]"
	inspec += "\n<b>Armor Penetration:</b> [penfactor > PEN_NONE ? colorgrade_rating(uppertext(item_d_type), penfactor) : "<font color='#808080'>NONE</font>"]"
	if(masteritem)
		inspec += " <span class='info'><a href='?src=[REF(masteritem)];explainpenfactor=1'>{?}</a></span>"
	if(get_chargetime())
		inspec += "\n<b>Charge Time</b>"
	if(movement_interrupt)
		inspec += "\n<b>Interrupted by Movement</b>"
	if(no_early_release)
		inspec += "\n<b>No Early Release</b>"
	if(chargedrain)
		inspec += "\n<b>Drain While Charged:</b> [chargedrain]"
	if(releasedrain)
		inspec += "\n<b>Drain On Release:</b> [releasedrain]"
	if(misscost)
		inspec += "\n<b>Drain On Miss:</b> [misscost]"
	inspec += "\n<b>Attack Speed:</b> "
	if(clickcd <= CLICK_CD_FAST)
		inspec += "<font color='#4af'>Very Quick</font>"
	else if(clickcd <= CLICK_CD_QUICK)
		inspec += "<font color='#8f8'>Quick</font>"
	else if(clickcd <= CLICK_CD_MELEE)
		inspec += "Normal"
	else if(clickcd <= CLICK_CD_CHARGED)
		inspec += "<font color='#fa4'>Sluggish</font>"
	else if(clickcd <= CLICK_CD_HEAVY)
		inspec += "<font color='#f44'>Very Sluggish</font>"
	else if(clickcd <= CLICK_CD_MASSIVE)
		inspec += "<font color='#f22'>Extremely Sluggish</font>"
	else
		inspec += "<font color='#d11'>Glacial</font>"
	if(!allow_offhand)
		inspec += "\nThis intent requires a free off-hand."
	if(blade_class == BCLASS_EFFECT)
		var/datum/intent/effect/int = src
		inspec += "\nThis intent will apply a status effect on a successful hit. Damage dealt is not required."
		if(length(int.target_parts))
			inspec += "\nWorks on these bodyparts: "
			var/str
			for(var/part in int.target_parts)
				str +="|[bodyzone2readablezone(part)]|"
			inspec += str
	if(intent_intdamage_factor != 1)
		inspec += "\n<b>Integrity Damage:</b> [intent_intdamage_factor * 100]%"
		if(masteritem)
			inspec += " <span class='info'><a href='?src=[REF(masteritem)];explaindemolitionmod=1'>{?}</a></span>"
	if(demolition_mod != 1)
		inspec += "\n<b>Demolition Modifier:</b> [demolition_mod * 100]%"
		if(masteritem)
			inspec += " <span class='info'><a href='?src=[REF(masteritem)];explaindemolitionmod=1'>{?}</a></span>"
	if(sharpness_penalty)
		inspec += "\nThis intent will cost some sharpness for every attack made."
	if(swingdelay > 0)
		inspec += "\n<b>Attack Delay:</b> "
		if(swingdelay <= 4)
			inspec += "<font color='#fa4'>Moderate</font>"
		else if(swingdelay <= 8)
			inspec += "<font color='#f44'>Significant</font>"
		else
			inspec += "<font color='#f22'>Heavy</font>"
	if(swingdelay_type)
		inspec += " | Type: "
		switch(swingdelay_type)
			if(SWINGDELAY_NORMAL)
				inspec += SPAN_TOOLTIP("The swing will be without any unusual effects.", "<font color='#e6e6e6'><u>Normal</u></font>")
			if(SWINGDELAY_PENALTY)
				inspec += SPAN_TOOLTIP("The swing will reduce my defense by a significant amount.", "<font color='#dab141'><u>Difficult</u></font>")
			if(SWINGDELAY_CANCEL, SWINGDELAY_CANCELSLOW)
				inspec += SPAN_TOOLTIP("I will have no chance to defend while swinging, and a strike against me will interrupt it.", "<font color='#a70d0d'><u>Rigid</u></font>")

	if(cleave)
		inspec += "\n<b>Cleave:</b> [cleave.desc]"
		inspec += "\n	Max additional targets: [cleave.max_targets ? cleave.max_targets : "Unlimited"]"
		inspec += "\n	Prioritizes living targets over dead."
		if(cleave.diagonal_desc)
			inspec += "\n	[cleave.diagonal_desc]"
		inspec += "\n<tt>[cleave.get_pattern_display()]</tt>"
	inspec += "<br>----------------------"

	to_chat(user, "[inspec.Join()]")

/datum/intent/proc/get_chargetime()
	if(chargetime)
		return chargetime
	else
		return 0

/datum/intent/proc/get_chargedrain(held_for = 0)
	if(chargedrain)
		return chargedrain
	else
		return 0

/datum/intent/proc/get_releasedrain()
	if(releasedrain)
		return releasedrain
	else
		return 0

/datum/intent/proc/parrytime()
	return 0

/datum/intent/proc/prewarning()
	return

/datum/intent/proc/rmb_ranged(atom/target, mob/user)
	return

/datum/intent/proc/can_charge(atom/clicked_object)
	return TRUE

/datum/intent/proc/afterchange()
	if(masteritem)
		masteritem.d_type = item_d_type
		var/list/benis = hitsound
		if(benis)
			masteritem.hitsound = benis
	return

/datum/intent/proc/height2limb(height as num)
	var/list/returned
	switch(height)
		if(2)
			returned += list(BODY_ZONE_HEAD)
		if(1)
			returned += list(BODY_ZONE_R_ARM, BODY_ZONE_L_ARM, BODY_ZONE_CHEST)
		if(0)
			returned += list(BODY_ZONE_L_LEG, BODY_ZONE_R_LEG)
	return returned


/// returns the attack animation type this intent uses
/datum/intent/proc/get_attack_animation_type()
	if(blade_class in bonk_animation_types)
		return ATTACK_ANIMATION_BONK
	if(blade_class in swipe_animation_types)
		return ATTACK_ANIMATION_SWIPE
	if(blade_class in thrust_animation_types)
		return ATTACK_ANIMATION_THRUST
	return null

/datum/intent/New(Mastermob, Masteritem)
	..()
	if(Mastermob)
		if(isliving(Mastermob))
			mastermob = Mastermob
			if(chargedloop)
				update_chargeloop()
	if(Masteritem)
		masteritem = Masteritem
	if(ispath(cleave))
		cleave = new cleave()

/datum/intent/proc/update_chargeloop() //what the fuck is going on here lol
	if(mastermob)
		if(chargedloop)
			if(!istype(chargedloop))
				chargedloop = new chargedloop(mastermob)

/datum/intent/proc/on_charge_start() //what the fuck is going on here lol
	if(mastermob.curplaying)
		mastermob.curplaying.chargedloop.stop()
		mastermob.curplaying = null
	if(chargedloop)
		if(!istype(chargedloop, /datum/looping_sound))
			chargedloop = new chargedloop(mastermob)
		else
			chargedloop.stop()
		chargedloop.start(chargedloop.parent)
		mastermob.curplaying = src
	if(glow_color && glow_intensity)
		mob_light = mastermob.mob_light(glow_color, glow_intensity, FLASH_LIGHT_SPELLGLOW)
	if(mob_charge_effect)
		mastermob.vis_contents += mob_charge_effect

/datum/intent/proc/on_mouse_up()
	if(chargedloop)
		chargedloop.stop()
	if(mastermob?.curplaying == src)
		mastermob?.curplaying = null
	if(mob_light)
		qdel(mob_light)
	if(mob_charge_effect)
		mastermob?.vis_contents -= mob_charge_effect

/datum/intent/proc/on_mmb(atom/target, mob/living/user, params)
	return

// Do something special when this intent is applied to a living target, H being the receiver and user being the attacker
/datum/intent/proc/spec_on_apply_effect(mob/living/H, mob/living/user, params)
	return

/datum/intent/use
	name = "use"
	icon_state = "inuse"
	chargetime = 0
	noaa = TRUE
	dodgeable_intent = FALSE
	parriable_intent = FALSE
	misscost = 0
	no_attack = TRUE
	releasedrain = 0
	blade_class = BCLASS_PUNCH

/datum/intent/give
	name = "give"
	dodgeable_intent = FALSE
	parriable_intent = FALSE
	chargedrain = 0
	chargetime = 0
	noaa = TRUE
	pointer = 'icons/effects/mousemice/human_give.dmi'

/**
 * Positional spell-charge loops, active from on_charge_start() until on_mouse_up().
 *
 * Tokens track movement during a charge. Native repeat keeps playback active when the charge
 * outlasts its clip.
 */

/datum/looping_sound/invokegen
	mid_sounds = list('sound/magic/charging.ogg')
	mid_length = 130
	volume = 100
	extra_range = 3
	use_sound_tokens = TRUE

/datum/looping_sound/invokefire
	mid_sounds = list('sound/magic/charging_fire.ogg')
	mid_length = 130
	volume = 100
	extra_range = 3
	use_sound_tokens = TRUE

/datum/looping_sound/invokelightning
	mid_sounds = list('sound/magic/charging_lightning.ogg')
	mid_length = 130
	volume = 100
	extra_range = 3
	use_sound_tokens = TRUE

/datum/looping_sound/invokeholy
	mid_sounds = list('sound/magic/holycharging.ogg')
	mid_length = 320
	volume = 100
	extra_range = 3
	use_sound_tokens = TRUE

/datum/looping_sound/invokeascendant
	mid_sounds = list('sound/magic/chargingold.ogg')
	mid_length = 320
	volume = 100
	extra_range = 5
	use_sound_tokens = TRUE

/datum/looping_sound/flailswing
	mid_sounds = list('sound/combat/wooshes/flail_swing.ogg')
	mid_length = 7
	volume = 100


/datum/intent/hit
	name = "hit"
	icon_state = "instrike"
	attack_verb = list("hit", "strike")
	item_d_type = "blunt"
	chargetime = 0
	swingdelay = 0

/datum/intent/stab
	name = "stab"
	icon_state = "instab"
	attack_verb = list("stab")
	hitsound = list('sound/combat/hits/bladed/genstab (1).ogg', 'sound/combat/hits/bladed/genstab (2).ogg', 'sound/combat/hits/bladed/genstab (3).ogg')
	animname = "stab"
	item_d_type = "stab"
	blade_class = BCLASS_STAB
	chargetime = 0
	swingdelay = 0

/datum/intent/stab/militia
	name = "militia stab"
	damfactor = 1.1
	penfactor = PEN_HEAVY

/datum/intent/pick //now like icepick intent, we really went in a circle huh
	name = "pick"
	icon_state = "inpick"
	attack_verb = list("picks","impales")
	hitsound = list('sound/combat/hits/pick/genpick (1).ogg', 'sound/combat/hits/pick/genpick (2).ogg')
	penfactor = PEN_BSTEEL
	animname = "strike"
	item_d_type = "stab"
	blade_class = BCLASS_PICK
	chargetime = 0
	clickcd = 14 // Just like knife pick!
	swingdelay = 12

/datum/intent/pick/bad	//One-handed intents
	name = "sluggish pick"
	icon_state = "inpick"
	attack_verb = list("picks","impales")
	hitsound = list('sound/combat/hits/pick/genpick (1).ogg', 'sound/combat/hits/pick/genpick (2).ogg')
	penfactor = PEN_BSTEEL
	animname = "strike"
	item_d_type = "stab"
	blade_class = BCLASS_PICK
	chargetime = 0
	clickcd = 16 // Just like knife pick!
	swingdelay = 16

/datum/intent/pick/ranged
	name = "ranged pick"
	icon_state = "inpick"
	attack_verb = list("stabs", "impales")
	hitsound = list('sound/combat/hits/bladed/genstab (1).ogg', 'sound/combat/hits/bladed/genstab (2).ogg', 'sound/combat/hits/bladed/genstab (3).ogg')
	penfactor = PEN_BSTEEL
	damfactor = 1.1
	clickcd = CLICK_CD_CHARGED
	releasedrain = 4
	reach = 2
	no_early_release = TRUE
	blade_class = BCLASS_PICK

/datum/intent/pick/ranged/bad
	name = "ranged pick"
	icon_state = "inpick"
	attack_verb = list("stabs", "impales")
	hitsound = list('sound/combat/hits/bladed/genstab (1).ogg', 'sound/combat/hits/bladed/genstab (2).ogg', 'sound/combat/hits/bladed/genstab (3).ogg')
	penfactor = PEN_BSTEEL
	damfactor = 0.8
	clickcd = CLICK_CD_CHARGED
	releasedrain = 4
	reach = 2
	no_early_release = TRUE
	blade_class = BCLASS_PICK

/datum/intent/shoot //shooting crossbows or other guns, no parrydrain
	name = "shoot"
	icon_state = "inshoot"
	tranged = 1
	warnie = "aimwarn"
	item_d_type = "stab"
	chargetime = 0.1
	no_early_release = FALSE
	noaa = TRUE
	charging_slowdown = 3
	warnoffset = 20
	var/strength_check = FALSE //used when we fire HEAVY bows

/datum/intent/shoot/prewarning()
	if(masteritem && mastermob)
		mastermob.visible_message(span_warning("[mastermob] aims [masteritem]!"))

/datum/intent/arc
	name = "arc"
	icon_state = "inarc"
	tranged = 1
	warnie = "aimwarn"
	item_d_type = "blunt"
	chargetime = 0
	no_early_release = FALSE
	noaa = TRUE
	charging_slowdown = 3
	warnoffset = 20
	var/strength_check = FALSE //used when we fire HEAVY bows

/datum/intent/proc/arc_check()
	return FALSE

/datum/intent/arc/arc_check()
	return TRUE

/datum/intent/arc/prewarning()
	if(masteritem && mastermob)
		mastermob.visible_message(span_warning("[mastermob] aims [masteritem]!"))

/datum/intent/swing //swinging a sling, no parrydrain
	name = "swing"
	icon_state = "inshoot"
	tranged = 1
	warnie = "aimwarn"
	item_d_type = "stab"
	chargetime = 0.1
	no_early_release = FALSE
	noaa = TRUE
	charging_slowdown = 3
	warnoffset = 20

/datum/intent/swing/prewarning()
	if(masteritem && mastermob)
		mastermob.visible_message(span_warning("[mastermob] swings [masteritem]!"))

/datum/intent/unarmed
	unarmed = TRUE

/datum/intent/unarmed/punch
	name = "punch"
	icon_state = "inpunch"
	attack_verb = list("punches", "jabs", "clocks", "strikes")
	chargetime = 0
	noaa = FALSE
	animname = "bite"
	hitsound = list('sound/combat/hits/punch/punch (1).ogg', 'sound/combat/hits/punch/punch (2).ogg', 'sound/combat/hits/punch/punch (3).ogg')
	misscost = 1
	releasedrain = 1
	swingdelay = 0
	clickcd = CLICK_CD_QUICK
	rmb_ranged = TRUE
	blade_class = BCLASS_PUNCH
	miss_text = "swing a fist at the air"
	miss_sound = "punchwoosh"
	item_d_type = "blunt"
	intent_intdamage_factor = 1

/datum/intent/unarmed/punch/rmb_ranged(atom/target, mob/user)
	if(user.stat >= UNCONSCIOUS)
		return
	if(ismob(target))
		var/mob/M = target
		var/list/targetl = list(target)
		var/mob/living/L = user
		var/taunticon = "taunt"
		var/custom_offset = 21
		var/taunt_message = "[user] taunts [M]!"
		var/is_pacifist = istype(L.patron, /datum/patron/divine/eora) || HAS_TRAIT(L, TRAIT_PACIFISM)
		if(M.mind)
			if(is_pacifist)
				taunticon = "thumbsdown"
				custom_offset = 24
				taunt_message = "[user] berates [M] disapprovingly!"
			else
				if(istype(L.patron, /datum/patron/inhumen/graggar))
					taunticon = "midfinger"
					custom_offset = 23
					taunt_message = "[user] rudely flips [M] off!"

				else if(L.get_stress_amount() > 10 || L.get_flaw(/datum/charflaw/paranoid))
					taunticon = "midfinger"
					custom_offset = 23
					taunt_message = "[user] flips [M] off!"
			L.play_overhead_private_rclickemote(targetl, taunticon, custom_offset)
			to_chat(M, span_taunt(taunt_message))
			user.visible_message(span_taunt(taunt_message), span_taunt(taunt_message), ignored_mobs = targetl)
			user.emote("taunt")
			user.changeNext_move(CLICK_CD_FAST) // Mostly to prevent spamming the animation too heavily.
		else
			if(is_pacifist)
				taunticon = "thumbsdown"
				custom_offset = 24
				taunt_message = "[user] berates [M] disapprovingly!"

			user.visible_message(span_taunt(taunt_message), span_taunt(taunt_message), ignored_mobs = targetl)
			user.emote("taunt")

			M.taunted(user)
			if(M.ai_controller)
				M.ai_controller.set_blackboard_key(BB_BASIC_MOB_CURRENT_TARGET, user)
				M.ai_controller.set_blackboard_key(BB_HIGHEST_THREAT_MOB, user)
			var/datum/component/ai_aggro_system/aggro = M.GetComponent(/datum/component/ai_aggro_system)
			if(aggro)
				aggro.add_threat_to_mob(user, 300)
	return

/datum/intent/unarmed/claw
	name = "claw"
	//icon_state
	attack_verb = list("mauls", "scratches", "claws")
	chargetime = 0
	animname = "blank22"
	hitsound = list('sound/combat/hits/punch/punch (1).ogg', 'sound/combat/hits/punch/punch (2).ogg', 'sound/combat/hits/punch/punch (3).ogg')
	misscost = 1
	releasedrain = 1	//More than punch cus pen factor.
	swingdelay = 0
	penfactor = PEN_NONE
	blade_class = BCLASS_CUT
	miss_text = "claw at the air"
	miss_sound = "punchwoosh"
	item_d_type = "slash"


/datum/intent/unarmed/shove
	name = "shove"
	icon_state = "inshove"
	attack_verb = list("shoves", "pushes")
	chargetime = 0
	noaa = TRUE
	force_autoaim = TRUE
	rmb_ranged = TRUE
	misscost = 5
	item_d_type = "blunt"

/datum/intent/unarmed/shove/rmb_ranged(atom/target, mob/user)
	if(user.stat >= UNCONSCIOUS)
		return
	if(ismob(target))
		var/mob/M = target
		var/list/targetl = list(target)
		user.visible_message(span_blue("[user] shoos [M] away."), span_blue("I shoo [M] away."), ignored_mobs = targetl)
		if(M.mind)
			var/mob/living/L = user
			L.play_overhead_private_rclickemote(targetl, "dismiss")
			user.changeNext_move(CLICK_CD_FAST)	// Mostly to prevent spamming the animation too heavily.
			to_chat(M, span_blue("[user] shoos me away."))
		else
			M.shood(user)
	return

/datum/intent/unarmed/grab
	name = "grab"
	icon_state = "ingrab"
	attack_verb = list("grabs")
	chargetime = 0
	noaa = TRUE
	force_autoaim = TRUE
	rmb_ranged = TRUE
	releasedrain = 2
	misscost = 8
	item_d_type = "blunt"

/datum/intent/unarmed/grab/rmb_ranged(atom/target, mob/user)
	if(user.stat >= UNCONSCIOUS)
		return
	if(ismob(target))
		var/mob/M = target
		var/list/targetl = list(target)
		user.visible_message(span_yellow("[user] beckons [M] to come closer."), span_yellow("I beckon [M] to come closer."), ignored_mobs = targetl)
		if(M.mind)
			var/mob/living/L = user
			L.play_overhead_private_rclickemote(targetl, "beckon")
			user.changeNext_move(CLICK_CD_FAST)	// Mostly to prevent spamming the animation too heavily.
			to_chat(M, span_yellow("[user] beckons me to come closer."))
		else
			M.beckoned(user)
	return

/datum/intent/unarmed/help
	name = "touch"
	icon_state = "intouch"
	chargetime = 0
	noaa = TRUE
	dodgeable_intent = FALSE
	misscost = 0
	releasedrain = 0
	rmb_ranged = TRUE

/datum/intent/unarmed/help/rmb_ranged(atom/target, mob/user)
	if(user.stat >= UNCONSCIOUS)
		return
	if(ismob(target))
		var/mob/M = target
		var/list/targetl = list(target)
		user.visible_message(span_green("[user] waves friendly at [M]."), span_green("I wave friendly at [M]."), ignored_mobs = targetl)
		if(M.mind)	// Waving at an NPC doesn't need to show this.
			var/mob/living/L = user
			L.play_overhead_private_rclickemote(targetl, "wavefriendly")
			user.changeNext_move(CLICK_CD_FAST)	// Mostly to prevent spamming the animation too heavily.
			to_chat(M, span_green("[user] gives me a friendly wave."))
	return

/datum/intent/simple/headbutt
	name = "headbutt"
	icon_state = "instrike"
	attack_verb = list("headbutts", "rams")
	animname = "blank22"
	blade_class = BCLASS_BLUNT
	hitsound = "punch_hard"
	chargetime = 0
	penfactor = PEN_NONE
	swingdelay = 0
	item_d_type = "blunt"

/datum/intent/simple/claw
	name = "claw"
	icon_state = "instrike"
	attack_verb = list("claws", "pecks")
	animname = "blank22"
	blade_class = BCLASS_CUT
	hitsound = "smallslash"
	chargetime = 0
	penfactor = PEN_NONE
	swingdelay = 3
	miss_text = "slash the air"
	item_d_type = "slash"

/datum/intent/simple/bite
	name = "bite"
	icon_state = "instrike"
	attack_verb = list("bites")
	animname = "blank22"
	blade_class = BCLASS_CUT
	hitsound = "smallslash"
	chargetime = 0
	penfactor = PEN_NONE
	swingdelay = 3
	item_d_type = "stab"


/datum/intent/simple/axe
	name = "hack"
	icon_state = "instrike"
	attack_verb = list("hacks at", "chops at", "bashes")
	animname = "blank22"
	blade_class = BCLASS_CUT
	hitsound = list("genchop", "genslash")
	chargetime = 0
	penfactor = PEN_NONE
	swingdelay = 3
	item_d_type = "slash"

/datum/intent/simple/spear
	name = "spear"
	icon_state = "instrike"
	attack_verb = list("stabs", "skewers")
	animname = "blank22"
	blade_class = BCLASS_CUT
	hitsound = list("genthrust", "genstab")
	chargetime = 0
	penfactor = PEN_NONE
	swingdelay = 3
	item_d_type = "stab"

/datum/intent/bless
	name = "bless"
	icon_state = "inbless"
	no_attack = TRUE

/datum/intent/weep
	name = "weep"
	icon_state = "inweep"
	no_attack = TRUE
	dodgeable_intent = FALSE
	parriable_intent = FALSE

/datum/intent/effect
	blade_class = BCLASS_EFFECT
	var/datum/status_effect/intent_effect	//Status effect this intent will apply on a successful hit (damage not needed)
	var/list/target_parts					//Targeted bodyparts which will apply the effect. Leave blank for anywhere on the body.

/datum/intent/effect/daze
	name = "dazing strike"
	icon_state = "indaze"
	attack_verb = list("dazes")
	animname = "strike"
	hitsound = list('sound/combat/hits/blunt/daze_hit.ogg')
	chargetime = 0
	penfactor = PEN_NONE
	swingdelay = 6
	damfactor = 1
	item_d_type = "blunt"
	intent_effect = /datum/status_effect/debuff/dazed
	target_parts = list(BODY_ZONE_HEAD)
	intent_intdamage_factor = BLUNT_DEFAULT_INT_DAMAGEFACTOR

/*/datum/intent/effect/daze/shield
	intent_effect = /datum/status_effect/debuff/dazed/shield
	swingdelay = 3 */

/datum/intent/hand
	name = "hand"
	icon_state = "inuse"
	no_attack = TRUE
	noaa = TRUE

/datum/intent/hand/clean
	name = "clean"
	icon_state = "intouch"

/datum/intent/hand/draw
	name = "draw"
	icon_state = "indraw"

/datum/intent/hand/light
	name = "light"
	icon_state = "inlight"

/datum/intent/hand/sense
	name = "sense"
	icon_state = "insense"

/datum/intent/hand/spark
	name = "spark"
	icon_state = "inspark"
