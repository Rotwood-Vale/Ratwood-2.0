/obj/structure/ritualcircle
	name = "ritual circle"
	desc = ""
	icon = 'icons/roguetown/misc/rituals.dmi'
	icon_state = "ritual_base"
	layer = BELOW_OBJ_LAYER
	density = FALSE
	anchored = TRUE
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | UNACIDABLE | ACID_PROOF
	var/allow_dreamwalkers = FALSE

/obj/structure/ritualcircle/attack_hand(mob/living/user)
	if(!allow_dreamwalkers && HAS_TRAIT(user, TRAIT_DREAMWALKER))
		to_chat(user, span_danger("Only the rune of stirring calls to me now..."))
		return FALSE
	return TRUE

/obj/structure/ritualcircle/attack_right(mob/living/carbon/human/user)
	user.visible_message(span_warning("[user] begins wiping away the rune"))
	if(do_after(user, 15))
		playsound(loc, 'sound/foley/cloth_wipe (1).ogg', 100, TRUE)
		qdel(src)

/proc/deconvert_zizo(mob/living/carbon/human/target, obj/structure/ritualcircle/circle, patron_type)
	var/datum/antagonist/zizocultist/cult = target?.mind?.has_antag_datum(/datum/antagonist/zizocultist)
	if(!cult || target.loc != circle.loc || target.stat == DEAD)
		return
	if(!cult.islesser || alert(target, "Will you refuse the Dark Lady, and free your soul?", "CLEANSING", "YIELD", "RESIST") == "RESIST")
		new /obj/effect/temp_visual/heal(get_turf(target), "#000000")
		target.add_filter("deconvert_fail", 2, list(type = "outline", color = "#000000", size = 2))
		target.transition_filter("deconvert_fail", list(size = 0), 2 SECONDS)
		addtimer(CALLBACK(target, TYPE_PROC_REF(/atom/movable, remove_filter), "deconvert_fail"), 2 SECONDS)
		target.visible_message(span_notice("Nothing happens."))
		return
	new /obj/effect/temp_visual/heal(get_turf(target), "#ffd700")
	target.add_filter("deconvert_win", 2, list(type = "outline", color = "#ffd700", size = 2))
	target.transition_filter("deconvert_win", list(size = 0), 2 SECONDS)
	addtimer(CALLBACK(target, TYPE_PROC_REF(/atom/movable, remove_filter), "deconvert_win"), 2 SECONDS)
	to_chat(target, span_userdanger("I am free from the Dark Lady's service, and any chance for greater power..."))
	cult.on_removal()
	target.set_patron(new patron_type)
	target.say("Praise [target.patron.name]!", forced = "deconversion")
	target.emote("agony", forced = TRUE)
	target.Stun(30)
	target.Knockdown(30)

// This'll be our tutorial ritual for those who want to make more later, let's go into details in comments, mm? - Onutsio
/obj/structure/ritualcircle/astrata
	name = "Rune of the Sun" // defines name of the circle itself
	icon_state = "astrata_chalky" // the icon state, so, the sprite the runes use on the floor. As of making, we have 6, each needs an active/inactive state.
	desc = "A Holy Rune of Astrata. Warmth irradiates from the rune." // description on examine
	var/solarrites = list("Guiding Light", "Cleansing") // This is important - This is the var which stores every ritual option available to a ritualist - Ideally, we'd have like, 3 for each God. Right now, just 1.

/obj/structure/ritualcircle/astrata/attack_hand(mob/living/user)
	if(!..())
		return
	if((user.patron?.type) != /datum/patron/divine/astrata)
		to_chat(user,span_smallred("I don't know the proper rites for this..."))
		return
	if(!HAS_TRAIT(user, TRAIT_RITUALIST))
		to_chat(user,span_smallred("I don't know the proper rites for this...")) // You need ritualist to use them
		return
	if(user.has_status_effect(/datum/status_effect/debuff/ritesexpended))
		to_chat(user,span_smallred("I have performed enough rituals for the day... I must rest before communing more.")) // If you have already done a ritual in the last 30 minutes, you cannot do another.
		return
	var/riteselection = input(user, "Rituals of the Sun", src) as null|anything in solarrites // When you use a open hand on a rune, It'll give you a selection of all the rites available from that rune
	switch(riteselection) // rite selection goes in this section, try to do something fluffy. Presentation is most important here, truthfully.
		if("Guiding Light") // User selects Guiding Light, begins the stuff for it
			if(do_after(user, 50)) // just flavor stuff before activation
				user.say("I beseech the Absolute Order, the Sun and Dae!!")
				if(do_after(user, 50))
					user.say("To bring Order to a world of naught!!")
					if(do_after(user, 50))
						user.say("Place your gaze upon me, oh Radiant one!!")
						to_chat(user,span_danger("You feel the eye of Astrata turned upon you. Her warmth dances upon your cheek. You feel yourself warming up...")) // A bunch of flavor stuff, slow incanting.
						icon_state = "astrata_active"
						if(!HAS_TRAIT(user, TRAIT_CHOSEN)) //Priests don't burst into flames.
							loc.visible_message(span_warning("[user]'s bursts to flames! Embraced by Her Warmth wholly!"))
							playsound(loc, 'sound/combat/hits/burn (1).ogg', 100, FALSE, -1)
							user.adjust_fire_stacks(10)
							user.ignite_mob()
							user.fullscreen_redflash("redflash3")
							user.emote("firescream")
						guidinglight(src) // Actually starts the proc for applying the buff
						user.apply_status_effect(/datum/status_effect/debuff/ritesexpended)
						addtimer(VARSET_CALLBACK(src, icon_state, "astrata_chalky"), 120)
		if("Cleansing")
			var/list/valids_on_rune = list()
			for(var/mob/living/carbon/human/peep in range(0, loc))
				valids_on_rune += peep
			var/mob/living/carbon/human/target = input(user, "Deconvert") as null|anything in valids_on_rune
			if(!target || target.loc != loc)
				return
			if(!do_after(user, 5 SECONDS))
				return
			user.say("In the Name of the Sun Queen, and of Her Light, and of Her Father's holy Corpse!!")
			if(!do_after(user, 5 SECONDS))
				return
			user.say("Astrata rises, and those who hate Her flee before Her!!")
			if(!do_after(user, 5 SECONDS))
				return
			user.say("AS WAX MELTS BENEATH HER FLAME, SO TOO DOES THE ARCHENEMY PERISH AT THE PRESENCE OF HER LIGHT!!")
			icon_state = "astrata_active"
			deconvert_zizo(target, src, /datum/patron/divine/astrata)
			addtimer(VARSET_CALLBACK(src, icon_state, "astrata_chalky"), 120)

/obj/structure/ritualcircle/astrata/proc/guidinglight(src)
	var/ritualtargets = view(7, loc) // Range of 7 from the source, which is the rune
	for(var/mob/living/carbon/human/target in ritualtargets) // defines the target as every human in this range
		target.apply_status_effect(/datum/status_effect/buff/guidinglight) // applies the status effect
		to_chat(target,span_cultsmall("Astrata's light guides me forward, drawn to me by the Ritualist's pyre!"))
		playsound(target, 'sound/magic/holyshield.ogg', 80, FALSE, -1) // Cool sound!
// If you want to review a more complicated one, Undermaiden's Bargain is probs the most complicated of the starting set. - Have fun! - Onutsio 🏳️‍⚧️


/obj/structure/ritualcircle/noc
	name = "Rune of the Moon"
	icon_state = "noc_chalky"
	desc = "A Holy Rune of Noc. Moonlight shines upon thee."
	var/lunarrites = list("Moonlight Dance") // list for more to be added later

/obj/structure/ritualcircle/noc/attack_hand(mob/living/user)
	if(!..())
		return
	if((user.patron?.type) != /datum/patron/divine/noc)
		to_chat(user,span_smallred("I don't know the proper rites for this..."))
		return
	if(!HAS_TRAIT(user, TRAIT_RITUALIST))
		to_chat(user,span_smallred("I don't know the proper rites for this..."))
		return
	if(user.has_status_effect(/datum/status_effect/debuff/ritesexpended))
		to_chat(user,span_smallred("I have performed enough rituals for the day... I must rest before communing more."))
		return
	var/riteselection = input(user, "Rituals of the Moon", src) as null|anything in lunarrites
	switch(riteselection) // put ur rite selection here
		if("Moonlight Dance")
			if(do_after(user, 50))
				user.say("I beseech the Father of Secrets, the Moon and Night!!")
				if(do_after(user, 50))
					user.say("To bring Wisdom to a world of naught!!")
					if(do_after(user, 50))
						user.say("Place your gaze upon me, oh wise one!!")
						to_chat(user,span_cultsmall("The Moon God's gaze falls upon you. With some effort, it can be drawn upon supplicants."))
						playsound(loc, 'sound/magic/holyshield.ogg', 80, FALSE, -1)
						moonlightdance(src)
						user.apply_status_effect(/datum/status_effect/debuff/ritesexpended)

/obj/structure/ritualcircle/noc/proc/moonlightdance(src)
	var/ritualtargets = view(7, loc)
	for(var/mob/living/carbon/human/target in ritualtargets)
		target.apply_status_effect(/datum/status_effect/buff/moonlightdance)

/obj/structure/ritualcircle/xylix
	name = "Rune of Trickery"
	desc = "A Holy Rune of Xylix. The air feels untrustworthy."
	icon_state = "xylix_chalky"
	var/trickeryrites = list("Rite of the Pratfall", "Stagehand's Silence")

/obj/structure/ritualcircle/xylix/attack_hand(mob/living/user)
	if(!istype(user.patron, /datum/patron/divine/xylix))
		to_chat(user, span_smallred("I don't know the proper rites for this..."))
		return

	if(!HAS_TRAIT(user, TRAIT_RITUALIST))
		to_chat(user, span_smallred("I don't know the proper rites for this..."))
		return

	if(user.has_status_effect(/datum/status_effect/debuff/ritesexpended))
		to_chat(user, span_smallred("I have performed enough rituals for the day..."))
		return

	var/riteselection = input(user, "Rituals of Trickery", src) as null|anything in trickeryrites
	switch(riteselection)
		if("Rite of the Pratfall")
			if(!do_after(user, 40))
				return
			user.say("Hehe! Tippy toes and tumbling woes...")
			playsound(loc, 'sound/misc/clownedhehe.ogg', 90, FALSE)

			if(!do_after(user, 40))
				return
			user.say("Hoohoo! Step with care, or embrace the air!")
			playsound(loc, 'sound/misc/clownedhohoho.ogg', 90, FALSE)

			if(!do_after(user, 30))
				return
			user.say("Hahaha! Your slippery fate awaits every move! A pratfall a day keeps the dignity away!")
			playsound(loc, 'sound/magic/decoylaugh.ogg', 90, FALSE)

			icon_state = "xylix_active"
			loc.visible_message(span_warning("[user] traces a mocking sigil upon the rune."))

			for(var/mob/living/M in range(1, src))
				M.apply_status_effect(/datum/status_effect/buff/xylix_pratfall)

			user.apply_status_effect(/datum/status_effect/debuff/ritesexpended)
			addtimer(CALLBACK(src, PROC_REF(reset_rune)), 120)

		if("Stagehand's Silence")
			if(!do_after(user, 50))
				return
			user.say("I CALL UPON THE MANY-FACED TRAGEDIAN!!")
			playsound(loc, 'sound/misc/clownedhehe.ogg', 90, FALSE)

			if(!do_after(user, 50))
				return
			user.say("PLAY YOUR HARP- LET EACH STRING DEAFEN MY FOES!!")
			playsound(loc, 'sound/misc/clownedhohoho.ogg', 90, FALSE)

			if(!do_after(user, 50))
				return
			user.say("--ON WITH THE SHOW!!")
			to_chat(user, span_cultsmall("Every play needs its stagehands. Xylix will quicken the slow, speed your sneaking, and quiet your footsteps... for a time."))
			playsound(loc, 'sound/magic/mockery.ogg', 90, FALSE, -1)
			icon_state = "xylix_active"
			stagehands_silence()
			user.apply_status_effect(/datum/status_effect/debuff/ritesexpended)
			addtimer(CALLBACK(src, PROC_REF(reset_rune)), 120)

/obj/structure/ritualcircle/xylix/proc/stagehands_silence()
	var/list/ritualtargets = view(1, loc)
	for(var/mob/living/carbon/human/target in ritualtargets)
		target.apply_status_effect(/datum/status_effect/buff/stagehands_silence)

/obj/structure/ritualcircle/xylix/proc/reset_rune()
	icon_state = "xylix_chalky"

/obj/structure/ritualcircle/ravox
	name = "Rune of Justice"
	icon_state = "ravox_chalky"
	desc = "A Holy Rune of Ravox. A blade to protect the weak with."
	var/ravoxrites = list("Vow to Ravox")

/obj/structure/ritualcircle/ravox/attack_hand(mob/living/user)
	if(!..())
		return
	if((user.patron?.type) != /datum/patron/divine/ravox)
		to_chat(user,span_warning("I feel a scornful gaze. This rune isn't for me."))
		return
	if(!HAS_TRAIT(user, TRAIT_RITUALIST))
		to_chat(user,span_warning("I don't know the proper rites for this..."))
		return
	if(user.has_status_effect(/datum/status_effect/debuff/ritesexpended))
		to_chat(user,span_warning("I have performed enough rituals for the day... I must rest before communing more."))
		return
	var/riteselection = input(user, "Rituals of Justice", src) as null|anything in ravoxrites
	switch(riteselection)
		if("Vow to Ravox") // Ideally stick to this style for rites. Early returns + negatives. Minimises the "pyramid" shape you can see in Astrata, which I've left untouched for now -- CODEATHON
			var/target = user
			if(!do_after(user, 5 SECONDS))
				return
			user.say("My steel is sharp, my heart is true!")
			if(!do_after(user, 5 SECONDS))
				return
			user.say("For the weak, my blade I drew!")
			if(!do_after(user, 5 SECONDS))
				return
			user.say("Let foes of justice face my might!")
			if(!do_after(user, 3 SECONDS))
				return
			user.say("Ravox, guide my hand in righteous fight!")
			playsound(loc, 'sound/magic/holyshield.ogg', 80, FALSE, -1)
			ravoxvow(target)
			user.apply_status_effect(/datum/status_effect/debuff/ritesexpended)

/obj/structure/ritualcircle/ravox/proc/ravoxvow(mob/living/carbon/human/target)
	target.apply_status_effect(/datum/status_effect/buff/ravox_vow)

/obj/structure/ritualcircle/pestra
	name = "Rune of Plague"
	desc = "A Holy Rune of Pestra. A sickle to cleanse the weeds, and bring forth life."
	icon_state = "pestra_chalky"
	var/plaguerites = list("Flylord's Triage")


/obj/structure/ritualcircle/pestra/attack_hand(mob/living/user)
	if(!..())
		return
	if((user.patron?.type) != /datum/patron/divine/pestra)
		to_chat(user,span_smallred("I don't know the proper rites for this..."))
		return
	if(!HAS_TRAIT(user, TRAIT_RITUALIST))
		to_chat(user,span_smallred("I don't know the proper rites for this..."))
		return
	if(user.has_status_effect(/datum/status_effect/debuff/ritesexpended))
		to_chat(user,span_smallred("I have performed enough rituals for the day... I must rest before communing more."))
		return
	var/riteselection = input(user, "Rituals of Plague", src) as null|anything in plaguerites
	switch(riteselection) // put ur rite selection here
		if("Flylord's Triage")
			if(do_after(user, 50))
				user.say("Buboes, phlegm, blood and guts!!")
				if(do_after(user, 50))
					user.say("Boils, bogeys, rots and pus!!")
					if(do_after(user, 50))
						user.say("Blisters, fevers, weeping sores!!")
						to_chat(user,span_danger("You feel something crawling up your throat, humming and scratching..."))
						if(do_after(user, 30))
							icon_state = "pestra_active"
							user.say("From your wounds, the fester pours!!")
							to_chat(user,span_cultsmall("My devotion to the Plague Queen allowing, her servants crawl up from my throat. Come now, father fly..."))
							loc.visible_message(span_warning("[user] opens their mouth, disgorging a great swarm of flies!"))
							playsound(loc, 'sound/misc/fliesloop.ogg', 100, FALSE, -1)
							flylordstriage(src)
							user.apply_status_effect(/datum/status_effect/debuff/ritesexpended)
							addtimer(VARSET_CALLBACK(src, icon_state, "pestra_chalky"), 120)

/obj/structure/ritualcircle/pestra/proc/flylordstriage(src)
	var/ritualtargets = view(0, loc)
	for(var/mob/living/carbon/human/target in ritualtargets)
		to_chat(target,span_userdanger("You feel them crawling into your wounds and pores. Their horrific hum rings through your ears as they do their work!"))
		target.fullscreen_redflash("redflash3")
		target.emote("agony")
		target.Stun(200)
		target.Knockdown(200)
		to_chat(target, span_userdanger("UNIMAGINABLE PAIN!"))
		target.apply_status_effect(/datum/status_effect/buff/flylordstriage)

/obj/structure/ritualcircle/dendor
	name = "Rune of Beasts"
	desc = "A Holy Rune of Dendor. Becoming one with nature is to connect with ones true instinct."
	icon_state = "dendor_chalky"
	var/bestialrites = list("Rite of the Lesser Wolf", "Borrowed Madness", "Spider Kinship")

/obj/structure/ritualcircle/dendor/attack_hand(mob/living/user)
	if(!..())
		return
	if((user.patron?.type) != /datum/patron/divine/dendor)
		to_chat(user,span_smallred("I don't know the proper rites for this..."))
		return
	if(!HAS_TRAIT(user, TRAIT_RITUALIST))
		to_chat(user,span_smallred("I don't know the proper rites for this..."))
		return
	if(user.has_status_effect(/datum/status_effect/debuff/ritesexpended))
		to_chat(user,span_smallred("I have performed enough rituals for the day... I must rest before communing more."))
		return
	var/riteselection = input(user, "Rituals of Beasts", src) as null|anything in bestialrites
	switch(riteselection) // put ur rite selection here
		if("Rite of the Lesser Wolf")
			if(do_after(user, 50))
				user.say("RRRGH GRRRHHHG GRRRRRHH!!")
				playsound(loc, 'sound/vo/mobs/vw/idle (1).ogg', 100, FALSE, -1)
				if(do_after(user, 50))
					user.say("GRRRR GRRRRHHHH!!")
					playsound(loc, 'sound/vo/mobs/vw/idle (4).ogg', 100, FALSE, -1)
					if(do_after(user, 50))
						loc.visible_message(span_warning("[user] snaps and snarls at the rune. Drool runs down their lip..."))
						playsound(loc, 'sound/vo/mobs/vw/bark (1).ogg', 100, FALSE, -1)
						if(do_after(user, 30))
							icon_state = "dendor_active"
							loc.visible_message(span_warning("[user] snaps their head upward, they let out a howl!"))
							playsound(loc, 'sound/vo/mobs/wwolf/howl (2).ogg', 100, FALSE, -1)
							lesserwolf(src)
							user.apply_status_effect(/datum/status_effect/debuff/ritesexpended)
							addtimer(VARSET_CALLBACK(src, icon_state, "dendor_chalky"), 120)
		if("Borrowed Madness")
			if(do_after(user, 50))
				user.say("I pray for strength...")
				playsound(loc, 'sound/vo/mobs/vw/idle (1).ogg', 100, FALSE, -1)
				if(do_after(user, 50))
					user.say("I pray for pain...")
					playsound(loc, 'sound/vo/mobs/vw/idle (4).ogg', 100, FALSE, -1)
					if(do_after(user, 50))
						loc.visible_message(span_warning("[user] produces an eerie sound as they titter quietly, softly weeping. Their body twitches ever so slightly..."))
						playsound(loc, 'sound/vo/mobs/vw/bark (1).ogg', 100, FALSE, -1)
						if(do_after(user, 30))
							icon_state = "dendor_active"
							loc.visible_message(span_warning("[user] suddenly snaps their head upward, letting out a twisted howl!"))
							playsound(loc, 'sound/vo/mobs/wwolf/howl (2).ogg', 100, FALSE, -1)
							borrowedmadness(src)
							user.apply_status_effect(/datum/status_effect/debuff/ritesexpended)
							addtimer(VARSET_CALLBACK(src, icon_state, "dendor_chalky"), 120)
		if("Spider Kinship")
			if(do_after(user, 50))
				user.say("I call to the ruthless wilds,")
				playsound(loc, 'sound/vo/mobs/spider/idle (1).ogg', 100, FALSE, -1)
				if(do_after(user, 50))
					user.say("... grant me an agile form of your dominion..!")
					playsound(loc, 'sound/vo/mobs/spider/idle (3).ogg', 100, FALSE, -1)
					if(do_after(user, 30))
						icon_state = "dendor_active"
						loc.visible_message(span_warning("[user] seizes up, suddenly covered in a mess of silky webs, which then slough away into a sticky pile!"))
						playsound(loc, 'sound/vo/mobs/spider/pain.ogg', 100, FALSE, -1)
						spiderkinship(src)
						user.apply_status_effect(/datum/status_effect/debuff/ritesexpended)
						addtimer(VARSET_CALLBACK(src, icon_state, "dendor_chalky"), 120)

/obj/structure/ritualcircle/dendor/proc/lesserwolf(src)
	var/ritualtargets = view(1, loc)
	for(var/mob/living/carbon/human/target in ritualtargets)
		target.apply_status_effect(/datum/status_effect/buff/lesserwolf)

/obj/structure/ritualcircle/dendor/proc/borrowedmadness(src)
	var/ritualtargets = view(1, loc)
	for(var/mob/living/carbon/human/target in ritualtargets)
		if(!istype(target.patron, /datum/patron/divine/dendor))
			to_chat(target, span_warning("The ritual's power does not recognize me..."))
			continue
		to_chat(target, span_userdanger("Do you like hurting other people?"))
		target.fullscreen_redflash("redflash3")
		target.emote("agony")
		target.Unconscious(200)
		target.Knockdown(200)
		var/obj/effect/proc_holder/spell/self/wildshape/ws = target.mind?.get_spell(/obj/effect/proc_holder/spell/self/wildshape)
		if(ws)
			var/form_path = /mob/living/carbon/human/species/wildshape/dendormole
			if(!(form_path in ws.possible_shapes))
				ws.possible_shapes += form_path
				to_chat(target, span_notice("The Moss Crawler form stirs within my soul..."))
				addtimer(CALLBACK(src, PROC_REF(remove_ritual_form), target, form_path), 30 MINUTES)
		else
			to_chat(target, span_warning("I lack the Beast Form ability to channel this power..."))

/obj/structure/ritualcircle/dendor/proc/spiderkinship(src)
	var/ritualtargets = view(1, loc)
	for(var/mob/living/carbon/human/target in ritualtargets)
		if(!istype(target.patron, /datum/patron/divine/dendor))
			to_chat(target, span_warning("The ritual's power does not recognize me..."))
			continue
		to_chat(target, span_userdanger("The webs of madness and nature whisper to me. The webs are eternal. Long live the Nest!"))
		target.fullscreen_redflash("redflash3")
		target.emote("agony")
		target.Unconscious(100)
		target.Knockdown(200)
		var/obj/effect/proc_holder/spell/self/wildshape/ws = target.mind?.get_spell(/obj/effect/proc_holder/spell/self/wildshape)
		if(ws)
			var/form_path = /mob/living/carbon/human/species/wildshape/mirecrawler
			if(!(form_path in ws.possible_shapes))
				ws.possible_shapes += form_path
				to_chat(target, span_notice("The Mire Crawler form stirs within my soul..."))
				addtimer(CALLBACK(src, PROC_REF(remove_ritual_form), target, form_path), 30 MINUTES)
		else
			to_chat(target, span_warning("I lack the Beast Form ability to channel this power..."))

/// Removes a temporary ritual form from the druid's Beast Form wheel when the duration expires.
/obj/structure/ritualcircle/dendor/proc/remove_ritual_form(mob/living/carbon/human/target, form_path)
	if(QDELETED(target) || !target.mind)
		return
	var/obj/effect/proc_holder/spell/self/wildshape/ws = target.mind.get_spell(/obj/effect/proc_holder/spell/self/wildshape)
	if(ws && (form_path in ws.possible_shapes))
		ws.possible_shapes -= form_path
		to_chat(target, span_warning("The borrowed form fades from my soul..."))



/obj/structure/ritualcircle/malum
	name = "Rune of Forge"
	desc = "A Holy Rune of Malum. A hammer and heat, to fix any imperfections with."
	icon_state = "malum_chalky"
	var/forgerites = list("Ritual of Blessed Reforgance")

/obj/structure/ritualcircle/malum/attack_hand(mob/living/user)
	if(!..())
		return
	if((user.patron?.type) != /datum/patron/divine/malum)
		to_chat(user,span_smallred("I don't know the proper rites for this..."))
		return
	if(!HAS_TRAIT(user, TRAIT_RITUALIST))
		to_chat(user,span_smallred("I don't know the proper rites for this..."))
		return
	if(user.has_status_effect(/datum/status_effect/debuff/ritesexpended))
		to_chat(user,span_smallred("I have performed enough rituals for the day... I must rest before communing more."))
		return
	var/riteselection = input(user, "Rituals of Creation", src) as null|anything in forgerites
	switch(riteselection) // put ur rite selection here
		if("Ritual of Blessed Reforgance")
			if(do_after(user, 50))
				user.say("God of craft and heat of the forge!!")
				if(do_after(user, 50))
					user.say("Take forth these metals and rebirth them in your furnaces!")
					if(do_after(user, 50))
						user.say("Grant unto me the metals in which to forge great works!")
						to_chat(user,span_danger("You feel a sudden heat rising within you, burning within your chest.."))
						if(do_after(user, 30))
							icon_state = "malum_active"
							user.say("From your forge, may these creations be remade!!")
							loc.visible_message(span_warning("A wave of heat rushes out from the ritual circle before [user]. The metal is reforged in a flash of light!"))
							playsound(loc, 'sound/magic/churn.ogg', 100, FALSE, -1)
							holyreforge(src)
							user.apply_status_effect(/datum/status_effect/debuff/ritesexpended)
							addtimer(VARSET_CALLBACK(src, icon_state, "malum_chalky"), 120)

/obj/structure/ritualcircle/malum/proc/holyreforge(src)
	var/ritualtargets = view(7, loc)
	for(var/mob/living/carbon/human/target in ritualtargets)
		target.fullscreen_redflash("whiteflash") //Cool effect!
	for (var/obj/item/ingot/silver/I in loc)
		qdel(I)
		new /obj/item/ingot/silverblessed(loc)
	for (var/obj/item/ingot/steel/I in loc)
		qdel(I)
		new /obj/item/ingot/steelholy(loc)

/obj/structure/ritualcircle/abyssor
	name = "Rune of Storm"
	desc = "A Holy Rune of Abyssor. You sense your mind getting pulled into the drawn spiral."
	icon_state = "abyssor_chalky"
	var/stormrites = list("Rite of the Tides")

/obj/structure/ritualcircle/abyssor_alt
	name = "Rune of Stirring"
	desc = "A Holy Rune of Abyssor. This one seems different to the rest. Something observes."
	icon_state = "abyssoralt_active"

/obj/structure/ritualcircle/abyssor_alt_inactive
	name = "Rune of Stirring"
	desc = "A Holy Rune of Abyssor. This one seems different to the rest. Something observes."
	icon_state = "abyssoralt_chalky"
	allow_dreamwalkers = TRUE
	var/stirringrites = list("Rite of the Crystal Spire")
	var/list/dreamwalker_rites = list("Rite of Dreamcraft")

// Ritual implementation
/obj/structure/ritualcircle/abyssor_alt_inactive/attack_hand(mob/living/user)
	if(!..())
		return
	// Allow both Abyssorites and Dreamwalkers to use the rune
	if((user.patron?.type) != /datum/patron/divine/abyssor && !HAS_TRAIT(user, TRAIT_DREAMWALKER))
		to_chat(user,span_smallred("I don't know the proper rites for this..."))
		return
	if(!HAS_TRAIT(user, TRAIT_RITUALIST))
		to_chat(user,span_smallred("I don't know the proper rites for this..."))
		return
	if(user.has_status_effect(/datum/status_effect/debuff/ritesexpended))
		to_chat(user,span_smallred("I have performed enough rituals for the day... I must rest before communing more."))
		return

	// Build available rites based on user's status
	var/list/available_rites = list()

	// Abyssorites get access to stirring rites
	if(user.patron?.type == /datum/patron/divine/abyssor)
		available_rites += stirringrites

		// Time check for Rite of the Crystal Spire
		var/time_elapsed = STATION_TIME_PASSED() / (1 MINUTES)
		if(time_elapsed < 30 && ("Rite of the Crystal Spire" in available_rites))
			var/time_left = 30 - time_elapsed
			to_chat(user, span_smallred("The veil is too thin to summon crystal spires. Wait another [round(time_left, 0.1)] minutes."))
			available_rites -= "Rite of the Crystal Spire"

	if(HAS_TRAIT(user, TRAIT_DREAMWALKER))
		available_rites += dreamwalker_rites

	if(!length(available_rites))
		to_chat(user,span_smallred("No rites are currently available."))
		return

	var/riteselection = input(user, "Rites of his dream", src) as null|anything in available_rites
	switch(riteselection)
		if("Rite of the Crystal Spire")
			if(do_after(user, 50))
				user.say("Deep Father, hear my call!")
				if(do_after(user, 50))
					user.say("From the Abyss, split the earth!")
					if(do_after(user, 50))
						icon_state = "abyssoralt_active"
						user.say("Let your tempest chase away the craven ones!")
						to_chat(user, span_cultsmall("A crystalline shard forms at the center of the rune, humming with Abyssor's power."))
						new /obj/item/abyssal_marker(loc)
						user.apply_status_effect(/datum/status_effect/debuff/ritesexpended)
						addtimer(VARSET_CALLBACK(src, icon_state, "abyssoralt_chalky"), 240)
		if("Rite of Dreamcraft")
			if(!HAS_TRAIT(user, TRAIT_DREAMWALKER))
				return

			var/list/weapon_options = list(
				"Dreamreaver Greataxe" = image(icon = 'icons/roguetown/weapons/64.dmi', icon_state = "dreamaxe"),
				"Harmonious Spear" = image(icon = 'icons/roguetown/weapons/64.dmi', icon_state = "dreamspear"),
				"Oozing Sword" = image(icon = 'icons/roguetown/weapons/64.dmi', icon_state = "dreamsword"),
				"Thunderous Trident" = image(icon = 'icons/roguetown/weapons/64.dmi', icon_state = "dreamtri")
			)

			var/choice = show_radial_menu(user, src, weapon_options, require_near = TRUE, tooltips = TRUE)
			if(!choice)
				return
			if(!do_after(user, 5 SECONDS))
				return
			user.say("DREAM! DREAM! MANIFEST MY VISION!!")
			if(!do_after(user, 5 SECONDS))
				return
			user.say("DREAM! DREAM! BEND TO MY WILL!!")
			if(!do_after(user, 5 SECONDS))
				return
			user.say("DREAM! DREAM! FORGE MY WEAPON!!")
			if(!do_after(user, 5 SECONDS))
				return

			icon_state = "abyssoralt_active"
			user.apply_status_effect(/datum/status_effect/debuff/ritesexpended)
			dreamarmor(user)
			dreamcraft_weapon(user, choice)
			if(ishuman(user))
				var/mob/living/carbon/human/H = user
				if(H.mind)
					H.mind.special_role = "dreamwalker"
			addtimer(VARSET_CALLBACK(src, icon_state, "abyssoralt_chalky"), 240)

/obj/structure/ritualcircle/abyssor_alt_inactive/proc/dreamcraft_weapon(mob/living/user, choice)
	var/obj/item/new_weapon
	var/datum/skill/skill_to_teach

	switch(choice)
		if("Harmonious Spear")
			new_weapon = new /obj/item/rogueweapon/halberd/glaive/dreamscape(user.loc)
			skill_to_teach = /datum/skill/combat/polearms
		if("Oozing Sword")
			new_weapon = new /obj/item/rogueweapon/greatsword/bsword/dreamscape(user.loc)
			skill_to_teach = /datum/skill/combat/swords
		if("Dreamreaver Greataxe")
			new_weapon = new /obj/item/rogueweapon/greataxe/dreamscape(user.loc)
			skill_to_teach = /datum/skill/combat/axes
		if("Thunderous Trident")
			new_weapon = new /obj/item/rogueweapon/spear/dreamscape_trident(user.loc)
			skill_to_teach = /datum/skill/combat/polearms

	if(new_weapon)
		user.put_in_hands(new_weapon)
		to_chat(user, span_warning("The dream solidifies into a [choice]!"))

		var/current_skill = user.get_skill_level(skill_to_teach)
		var/current_athletics = user.get_skill_level(/datum/skill/misc/athletics)
		if(current_skill < 4)
			user.adjust_skillrank_up_to(skill_to_teach, 4)
			to_chat(user, span_notice("Knowledge of [skill_to_teach.name] floods your mind!"))
		if(current_athletics < 6)
			user.adjust_skillrank_up_to(/datum/skill/misc/athletics, 6)
			to_chat(user, span_notice("Your endurance swells!"))
	else
		to_chat(user, span_warning("The dream fails to take shape."))

/obj/structure/ritualcircle/abyssor_alt_inactive/proc/dreamarmor(mob/living/carbon/human/target)
	if(!HAS_TRAIT(target, TRAIT_DREAMWALKER))
		loc.visible_message(span_cult("THE RITE REJECTS ONE WHO DOES NOT BEND THE DREAMS TO THEIR WILL."))
		return
	target.Stun(60)
	target.Knockdown(60)
	to_chat(target, span_userdanger("UNIMAGINABLE PAIN!"))
	target.emote("Agony")
	playsound(loc, 'sound/combat/newstuck.ogg', 50)
	loc.visible_message(span_cult("Ethereal tendrils emerge from the rune, wrapping around [target]'s body. Their form shifts and warps as dream-stuff solidifies into armor."))
	addtimer(CALLBACK(src, PROC_REF(dreamarmor_stage2), target), 20)
/obj/structure/ritualcircle/abyssor/attack_hand(mob/living/user)
	if(!..())
		return
	if((user.patron?.type) != /datum/patron/divine/abyssor)
		to_chat(user,span_smallred("I don't know the proper rites for this..."))
		return
	if(!HAS_TRAIT(user, TRAIT_RITUALIST))
		to_chat(user,span_smallred("I don't know the proper rites for this..."))
		return
	if(user.has_status_effect(/datum/status_effect/debuff/ritesexpended))
		to_chat(user,span_smallred("I have performed enough rituals for the day... I must rest before communing more."))
		return
	var/riteselection = input(user, "Rite of the Tides", src) as null|anything in stormrites
	switch(riteselection)
		if("Rite of the Tides")
			if(do_after(user, 50))
				user.say("Deep Father, hear my call!")
				if(do_after(user, 50))
					user.say("I beg thee! A deluge upon your annointed!")
					if(do_after(user, 50))
						icon_state = "abyssor_active"
						user.say("Let your waters swallow the land!")
						to_chat(user, span_cultsmall("A crystalline shard forms at the center of the rune, humming with Abyssor's power."))
						new /obj/item/abyssal_marker/tidal(loc)
						user.apply_status_effect(/datum/status_effect/debuff/ritesexpended)
						addtimer(VARSET_CALLBACK(src, icon_state, "abyssor_chalky"), 240)

/obj/item/abyssal_marker
	name = "abyssal marker"
	desc = "A pulsating crystal shard that hums with otherworldly energy."
	icon = 'icons/roguetown/misc/rituals.dmi'
	icon_state = "abyssal_marker"
	w_class = WEIGHT_CLASS_SMALL
	var/turf/marked_location
	var/effect_desc = " Use in-hand to mark a location, then activate it to break the barrier between the dream and this realm where you put a mark down earlier. You recall the teachings of your Hierophant... these things are dangerous to all."
	var/obj/rune_type = /obj/structure/active_abyssor_rune
	var/faith_locked = TRUE
	var/obj/upgraded_rune_type = /obj/structure/active_abyssor_rune/greater

/obj/item/abyssal_marker/volatile
	name = "volatile abyssal marker"
	effect_desc = " Whispers fill your head. The crystal yearns to be used, it shall bring forth a beautiful dream. The first use shall mark, the second shall unleash. Seems fragile, like it might explode violently with energies when thrown..."
	faith_locked = FALSE
	icon_state = "abyssal_marker_volatile"
	var/cooldown = 0
	var/creation_time

/obj/item/abyssal_marker/tidal
	name = "tidal abyssal marker"
	desc = "A pulsating crystal shard that hums with the power of the deep. It feels wet to the touch."
	icon_state = "abyssal_marker_tidal"
	effect_desc = " Use in-hand to mark a location, then activate it to break the barrier between the dream and this realm where you put a mark down earlier. This one calls forth the tidal waters of the abyss."
	rune_type = /obj/structure/active_abyssor_rune/tidal
	upgraded_rune_type = null

/obj/item/abyssal_marker/volatile/Initialize(mapload)
	. = ..()
	creation_time = world.time
	var/area/A = get_area(src)
	if(istype(A, /area/rogue/underworld/dream))
		cooldown = 3 MINUTES

/obj/item/abyssal_marker/volatile/throw_impact(atom/hit_atom, datum/thrownthing/throwingdatum)
	if(cooldown > 0 && world.time < creation_time + cooldown)
		visible_message(span_warning("[src] bounces off the floor. It doesn't seem ready yet."))
		return ..()

	var/turf/T = get_turf(hit_atom)
	if(T)
		marked_location = T
		visible_message(span_warning("[src] shatters on impact!"))
		playsound(src, 'sound/magic/lightning.ogg', 50, TRUE)
		var/mob/thrower = throwingdatum?.get_thrower()
		if(thrower && HAS_TRAIT(thrower, TRAIT_HERESIARCH) && upgraded_rune_type)
			rune_type = upgraded_rune_type
		new rune_type(T)
		qdel(src)
	else
		return ..()

/obj/item/abyssal_marker/examine(mob/user)
	. = ..()
	if(iscarbon(user))
		var/mob/living/carbon/c = user
		if(c.patron.type == /datum/patron/divine/abyssor || !faith_locked)
			. += span_info(effect_desc)

/obj/item/abyssal_marker/attack_self(mob/user)
	if(iscarbon(user))
		var/mob/living/carbon/c = user
		if(c.patron.type != /datum/patron/divine/abyssor && faith_locked)
			to_chat(user, span_warning("My connection to Abyssor's dream is too weak to invoke his power with this crystal."))
			return ..()
		//Heretics get FAR stronger spires!
		if(HAS_TRAIT(user, TRAIT_HERESIARCH) && upgraded_rune_type)
			rune_type = upgraded_rune_type
	if(do_after(user, 2 SECONDS) && !marked_location)
		marked_location = get_turf(user)
		to_chat(user, span_notice("You charge the crystal with the essence of this location."))
		playsound(src, 'sound/magic/vlightning.ogg', 50, TRUE)
	else if (marked_location)
		user.visible_message(span_warning("[user] crushes the [src] in their hands!"))
		playsound(src, 'sound/magic/lightning.ogg', 50, TRUE)
		new rune_type(marked_location)
		qdel(src)

/obj/item/abyssal_marker/volatile/attack_self(mob/user)
	if(cooldown > 0 && world.time < creation_time + cooldown)
		to_chat(user, span_warning("The crystal is still unstable. It needs more time to attune to this realm. Try again later."))
		return
	return ..()

/obj/structure/active_abyssor_rune
	name = "awakened abyssal rune"
	desc = "A violently pulsating rune emitting storm energy."
	icon = 'icons/roguetown/misc/rituals.dmi'
	icon_state = "abyssoralt_active"
	anchored = TRUE
	layer = BELOW_OBJ_LAYER
	density = FALSE
	light_outer_range = 3
	light_color = LIGHT_COLOR_BLUE
	var/spawn_time = 10 SECONDS
	var/obj/spire_type = /obj/structure/crystal_spire

/obj/structure/active_abyssor_rune/tidal
	spire_type = /obj/structure/crystal_spire/tidal
	icon_state = "abyssor_active"

/obj/structure/active_abyssor_rune/greater
	spire_type = /obj/structure/crystal_spire/greater

/obj/structure/active_abyssor_rune/Initialize(mapload)
	. = ..()
	addtimer(CALLBACK(src, PROC_REF(spawn_spire)), spawn_time)
	src.visible_message(span_userdanger("A glowing, pulsating rune etches itself into the ground. Reality cracks visibly around it! Something is coming!"))

/obj/structure/active_abyssor_rune/proc/spawn_spire()
	new spire_type(get_turf(src))

#define ABYSSAL_GLOW_FILTER "abyssal_glow"

// Crystal Spire Structure
/obj/structure/crystal_spire
	name = "crystal spire"
	desc = "A massive crystalline structure pulsing with abyssal energy. Dark ice spreads from its base."
	icon = 'icons/roguetown/misc/rituals.dmi'
	icon_state = "crystal_spire"
	anchored = TRUE
	density = TRUE
	resistance_flags = FIRE_PROOF | ACID_PROOF
	max_integrity = 500
	var/current_radius = 1
	var/max_radius = 4
	var/fiend_count = 0
	var/max_fiends = 3
	// Holds all the turf data so it can be unconverted.
	var/list/turf_data = list()
	var/expansion_timer = 3 MINUTES
	var/next_expansion_time = 0
	var/spawn_timer = 45 SECONDS
	var/next_fiend_time = 0
	var/awakened = FALSE
	var/converting = FALSE
	var/turf_to_use = /turf/open/floor/rogue/dark_ice
	var/mob/living/initial_fiend = /mob/living/simple_animal/hostile/rogue/dreamfiend/major/unbound
	pixel_y = 8

/obj/structure/crystal_spire/greater
	name = "greater crystal spire"
	initial_fiend = /mob/living/simple_animal/hostile/rogue/dreamfiend/ancient/unbound
	max_integrity = 1000
	max_radius = 5
	max_fiends = 7

/obj/structure/crystal_spire/tidal
	name = "tidal spire"
	desc = "A massive crystalline structure pulsing with abyssal energy. Salt water spreads from its base."
	icon_state = "crystal_spire_tidal"
	max_integrity = 300
	max_fiends = 0
	turf_to_use = /turf/open/water/ocean/deep

/obj/structure/crystal_spire/Initialize(mapload)
	. = ..()
	spawn_fiends(1, initial_fiend)

	next_fiend_time = world.time + spawn_timer
	next_expansion_time = world.time + expansion_timer

	var/turf/T = loc
	turf_data[T] = T.type
	T.ChangeTurf(turf_to_use, flags = CHANGETURF_IGNORE_AIR)

	START_PROCESSING(SSobj, src)

/obj/structure/crystal_spire/tidal/spawn_fiends(amount, mob/living/fiend_type)
	return

/obj/structure/crystal_spire/process()
	if(world.time >= next_fiend_time)
		spawn_fiends(1)
		next_fiend_time = world.time + spawn_timer

	if(world.time >= next_expansion_time && current_radius < max_radius || !awakened)
		if(!awakened)
			awakened = TRUE
		expand_radius()
		next_expansion_time = world.time + expansion_timer

/obj/structure/crystal_spire/tidal/process()
	if(world.time >= next_expansion_time && current_radius < max_radius || !awakened)
		if(!awakened)
			awakened = TRUE
		expand_radius()
		next_expansion_time = world.time + expansion_timer

/obj/structure/crystal_spire/Destroy()
	for(var/turf/T in turf_data)
		T.ChangeTurf(turf_data[T], flags = CHANGETURF_IGNORE_AIR)
	turf_data.Cut()

	for(var/obj/structure/active_abyssor_rune/R in range(1, src))
		qdel(R)

	src.visible_message(span_danger("The spire shatters with a painful ringing. In an instant the dream recedes back to Abyssor's realm, restoring the world as it was."))
	STOP_PROCESSING(SSobj, src)
	playsound(src, 'sound/foley/glassbreak.ogg', 50, TRUE)
	new /obj/effect/particle_effect/smoke(src.loc)

	var/list/witnesses = view(7, src)
	for(var/mob/living/carbon/human/H in witnesses)
		teleport_to_dream(H, 1000, 1)

	return ..()

/obj/structure/crystal_spire/proc/start_conversion()
	converting = TRUE
	resistance_flags |= INDESTRUCTIBLE

	add_filter(ABYSSAL_GLOW_FILTER, 2, list("type" = "outline", "color" = "#6A0DAD", "alpha" = 0, "size" = 2))
	update_icon()

/obj/structure/crystal_spire/proc/end_conversion()
	converting = FALSE
	resistance_flags &= ~INDESTRUCTIBLE

	remove_filter(ABYSSAL_GLOW_FILTER)
	update_icon()

/obj/structure/crystal_spire/proc/convert_surroundings()
	start_conversion()
	var/turf/center = get_turf(src)
	var/radius_sq = current_radius * current_radius

	for(var/turf/T in spiral_range_turfs(current_radius, center))
		// Skip if already converted
		if(istype(T, /turf/open/floor/rogue/dark_ice))
			continue

		// Calculate distance from center
		// P.S I hate math :)
		var/dx = abs(T.x - center.x)
		var/dy = abs(T.y - center.y)
		var/dist_sq = dx*dx + dy*dy

		// Skip corners with higher probability
		var/is_corner = (dx == dy) || (dx == current_radius && dy == current_radius)
		if(is_corner && prob(60))
			continue

		// Skip random tiles (10% chance)
		if(prob(10))
			continue

		// Only convert tiles within circular radius
		if(dist_sq <= radius_sq)
			turf_data[T] = T.type
			T.ChangeTurf(/turf/open/floor/rogue/dark_ice, flags = CHANGETURF_IGNORE_AIR)
			playsound(T, 'sound/magic/fleshtostone.ogg', 30, TRUE)
			sleep(10)

	end_conversion()

/obj/structure/crystal_spire/tidal/convert_surroundings()
	start_conversion()
	var/turf/center = get_turf(src)
	var/radius_sq = current_radius * current_radius

	for(var/turf/T in spiral_range_turfs(current_radius, center))
		// Skip if already converted
		// Additionally, we don't want this to be a reliable breaching tool, so ignore dense stuff and open spaces!
		if(istype(T, turf_to_use))
			continue
		if(T.density)
			continue
		if(istransparentturf(T))
			continue

		// Calculate distance from center
		var/dx = abs(T.x - center.x)
		var/dy = abs(T.y - center.y)
		var/dist_sq = dx*dx + dy*dy

		// Convert all tiles within circular radius. More circular than normal spires.
		if(dist_sq <= radius_sq)
			turf_data[T] = T.type
			T.ChangeTurf(turf_to_use, flags = CHANGETURF_IGNORE_AIR)
			playsound(T, 'sound/magic/fleshtostone.ogg', 30, TRUE)
			//Faster since it's less harmful.
			sleep(5)

	// Stop processing if fully expanded
	if(current_radius >= max_radius)
		STOP_PROCESSING(SSobj, src)
	end_conversion()

/obj/structure/crystal_spire/proc/expand_radius()
	if(current_radius >= max_radius)
		return

	current_radius++
	convert_surroundings()

/obj/structure/crystal_spire/take_damage(damage_amount, damage_type, damage_flag, sound_effect, attack_dir, armour_penetration)
	if(converting)
		visible_message(span_warning("The spire pulses with abyssal energy, deflecting the attack!"))
		playsound(src, 'sound/magic/repulse.ogg', 50, TRUE)
		return FALSE
	return ..()

/obj/structure/crystal_spire/proc/spawn_spire_fiend(turf/spawn_turf, obj/structure/crystal_spire/spire, mob/living/fiend_type = /mob/living/simple_animal/hostile/rogue/dreamfiend/unbound)
	if(!spawn_turf || !spire || !ispath(fiend_type))
		return FALSE

	var/mob/living/F = new fiend_type(spawn_turf)
	F.visible_message(span_danger("[F] manifests, countless teeth bared in hostility towards all life!"))

	var/datum/component/comp = F.AddComponent(/datum/component/spire_fiend, spire)
	return comp ? TRUE : FALSE

/obj/structure/crystal_spire/proc/spawn_fiends(amount, mob/living/fiend_type = /mob/living/simple_animal/hostile/rogue/dreamfiend/unbound)
	if(fiend_count >= max_fiends)
		return

	for(var/i in 1 to amount)
		if(fiend_count >= max_fiends)
			break

		var/turf/T = find_safe_spawn()
		if(T && spawn_spire_fiend(T, src, fiend_type))
			fiend_count++

/obj/structure/crystal_spire/proc/find_safe_spawn(outer_tele_radius = 3, inner_tele_radius = 2, include_dense = FALSE, include_teleport_restricted = FALSE)
	var/turf/target_turf = get_turf(src)
	var/list/turfs = list()

	for(var/turf/T in range(target_turf, outer_tele_radius))
		if(T in range(target_turf, inner_tele_radius))
			continue
		if(istransparentturf(T))
			continue
		if(T.density && !include_dense)
			continue
		if(T.teleport_restricted && !include_teleport_restricted)
			continue
		if(T.x>world.maxx-outer_tele_radius || T.x<outer_tele_radius)
			continue
		if(T.y>world.maxy-outer_tele_radius || T.y<outer_tele_radius)
			continue
		turfs += T

	if(!length(turfs))
		for(var/turf/T in orange(target_turf, outer_tele_radius))
			if(!(T in orange(target_turf, inner_tele_radius)))
				turfs += T

	if(!length(turfs))
		return null

	return pick(turfs)

/obj/structure/crystal_spire/proc/fiend_died()
	fiend_count = max(fiend_count - 1, 0)

/datum/component/spire_fiend
	var/obj/structure/crystal_spire/linked_spire

/datum/component/spire_fiend/Initialize(obj/structure/crystal_spire/spire)
	if(!isliving(parent))
		return COMPONENT_INCOMPATIBLE

	linked_spire = spire
	RegisterSignal(parent, COMSIG_LIVING_DEATH, PROC_REF(on_death))
	RegisterSignal(linked_spire, COMSIG_QDELETING, PROC_REF(on_spire_deleted))

/datum/component/spire_fiend/proc/on_spire_deleted()
	linked_spire = null
	var/mob/living/living_parent = parent
	if(!istype(living_parent) || QDELETED(living_parent))
		return
	living_parent.dust()

/datum/component/spire_fiend/proc/on_death()
	SIGNAL_HANDLER
	if(linked_spire)
		linked_spire.fiend_died()
	qdel(src)

/obj/structure/ritualcircle/necra
	name = "Rune of Death"
	desc = "A Holy Rune of Necra. Quiet acceptance stirs within you."
	icon_state = "necra_chalky"
	var/deathrites = list("Undermaiden's Bargain", "Vow to the Undermaiden", "The Toll")
	var/coinslot = 0


/obj/structure/ritualcircle/necra/examine(mob/user)
	. = ..()
	if(coinslot)
		. += "</br>The circle has been sprinkled with [coinslot] toll coins..."

/obj/structure/ritualcircle/necra/attackby(obj/item/I, mob/user, params)
	. = ..()
	if(istype(I, /obj/item/thetoll))
		loc.visible_message(span_warning("[user] begins to break [I] over the ritual circle..."))
		if(do_after(user, 50))
			loc.visible_message(span_warning("[user] shatters [I] over the ritual circle..."))
			coinslot += 1
			qdel(I)

/obj/structure/ritualcircle/necra/attack_hand(mob/living/user)
	if(!..())
		return
	if((user.patron?.type) != /datum/patron/divine/necra)
		to_chat(user,span_smallred("I don't know the proper rites for this..."))
		return
	if(!HAS_TRAIT(user, TRAIT_RITUALIST))
		to_chat(user,span_smallred("I don't know the proper rites for this..."))
		return
	if(user.has_status_effect(/datum/status_effect/debuff/ritesexpended))
		to_chat(user,span_smallred("I have performed enough rituals for the day... I must rest before communing more."))
		return
	var/riteselection = input(user, "Rituals of Death", src) as null|anything in deathrites
	switch(riteselection) // put ur rite selection here
		if("Undermaiden's Bargain")
			loc.visible_message(span_warning("[user] sways before the rune, they open their mouth, though no words come out..."))
			playsound(user, 'sound/vo/mobs/ghost/whisper (3).ogg', 100, FALSE, -1)
			if(do_after(user, 60))
				loc.visible_message(span_warning("[user] silently weeps, yet their tears do not flow..."))
				playsound(user, 'sound/vo/mobs/ghost/whisper (1).ogg', 100, FALSE, -1)
				if(do_after(user, 60))
					loc.visible_message(span_warning("[user] locks up, as though someone had just grabbed them..."))
					to_chat(user,span_danger("You feel cold breath on the back of your neck..."))
					playsound(user, 'sound/vo/mobs/ghost/death.ogg', 100, FALSE, -1)
					if(do_after(user, 20))
						icon_state = "necra_active"
						user.say("Forgive me, the bargain is intoned!!")
						to_chat(user,span_cultsmall("My devotion to the Undermaiden has allowed me to strike a bargain for these souls...."))
						playsound(loc, 'sound/vo/mobs/ghost/moan (1).ogg', 100, FALSE, -1)
						undermaidenbargain(src)
						user.apply_status_effect(/datum/status_effect/debuff/ritesexpended)
						addtimer(VARSET_CALLBACK(src, icon_state, "necra_chalky"), 120)
		if("Vow to the Undermaiden")
			loc.visible_message(span_warning("[user] sways before the rune, they open their mouth, though no words come out..."))
			playsound(user, 'sound/vo/mobs/ghost/whisper (3).ogg', 100, FALSE, -1)
			if(do_after(user, 60))
				loc.visible_message(span_warning("[user] silently weeps, yet their tears do not flow..."))
				playsound(user, 'sound/vo/mobs/ghost/whisper (1).ogg', 100, FALSE, -1)
				if(do_after(user, 60))
					loc.visible_message(span_warning("[user] locks up, as though someone had just grabbed them..."))
					to_chat(user,span_danger("You feel cold breath on the back of your neck..."))
					playsound(user, 'sound/vo/mobs/ghost/death.ogg', 100, FALSE, -1)
					if(do_after(user, 20))
						icon_state = "necra_active"
						user.say("This soul pledges themselves to thee!!")
						to_chat(user,span_cultsmall("My devotion to the Undermaiden has allowed me to anoint a vow for this soul...."))
						if(undermaidenvow(src))
							playsound(loc, 'sound/vo/mobs/ghost/moan (1).ogg', 100, FALSE, -1)
							user.apply_status_effect(/datum/status_effect/debuff/ritesexpended)
							addtimer(VARSET_CALLBACK(src, icon_state, "necra_chalky"), 120)
						else
							loc.visible_message(span_warning("Then... nothing. The Undermaiden does not care for the vows of the damned, or those of other faiths."))
		if("The Toll")
			if(!coinslot)
				to_chat("This rite requires the toll to be prepared...")
				return
			var/onrune = view(1, loc)
			var/list/folksonrune = list()
			for(var/mob/living/carbon/human/persononrune in onrune)
				if(persononrune.stat == DEAD)
					folksonrune += persononrune
			var/target = input(user, "Choose a supplicant") as null|anything in folksonrune
			if(target)
				loc.visible_message(span_warning("[user] draws spectral strands of Lux up through the air, tearing the veil between lyfe and death!"))
				playsound(user, 'sound/vo/mobs/ghost/whisper (3).ogg', 100, FALSE, -1)
				if(do_after(user, 60))
					playsound(user, 'sound/vo/mobs/ghost/whisper (1).ogg', 100, FALSE, -1)
					if(do_after(user, 60))
						loc.visible_message(span_warning("[user] moves their lips but no words can be heard, speaking to a massive spectral figure on the other side!"))
						playsound(user, 'sound/vo/mobs/ghost/death.ogg', 100, FALSE, -1)
						if(do_after(user, 20))
							icon_state = "necra_active"
							user.say("For this toll, a soul!!")
							to_chat(user,span_cultsmall("[user] grasps the strands of Lux and attempts to pull a soul through the rift!"))
							thetoll(target, user)
							addtimer(VARSET_CALLBACK(src, icon_state, "necra_chalky"), 120)



/obj/structure/ritualcircle/necra/proc/thetoll(mob/living/carbon/human/target, mob/living/user)
	var/revive_pq = PQ_GAIN_REVIVE
	if(!target.mind) // run the revive, but in ritual form!
		to_chat(user, "This one is inert.")
		return
	if(!target.mind.active)
		to_chat(user, "Necra is not done with [target], yet.")
		return
	if(target.mob_biotypes & MOB_UNDEAD) //positive energy harms the undead
		target.visible_message(span_danger("[target] is unmade by divine magic! The Toll is accepted, and [target] is dragged to ever-death!"), span_userdanger("I'm unmade by divine magic!"))
		target.gib()
		return
	target.adjustOxyLoss(-target.getOxyLoss()) //Ye Olde CPR
	if(!target.revive(full_heal = FALSE))
		to_chat(user, span_warning("Nothing happens."))
		return
	var/mob/living/carbon/spirit/underworld_spirit = target.get_spirit()
	if(underworld_spirit)
		var/mob/dead/observer/ghost = underworld_spirit.ghostize()
		qdel(underworld_spirit)
		ghost.mind.transfer_to(target, TRUE)
	target.grab_ghost(force = TRUE)
	target.emote("breathgasp")
	target.Jitter(100)
	target.visible_message(span_notice("[target] JUMPS AWAKE! Spirits nearly break free from their shackles as they look for a exit in [target]!"), span_green("I BARELY MANAGED TO GET PAST OTHER DESPERATE SPIRITS TO MY EMPTY BODY... IT IS SO COLD"))
	if(revive_pq && !HAS_TRAIT(target, TRAIT_IWASREVIVED) && user?.ckey)
		adjust_playerquality(revive_pq, user.ckey)
		ADD_TRAIT(target, TRAIT_IWASREVIVED, "[type]")
	target.mind.remove_antag_datum(/datum/antagonist/zombie)
	target.remove_status_effect(/datum/status_effect/debuff/rotted_zombie)
	target.apply_status_effect(/datum/status_effect/debuff/revived)
	target.apply_status_effect(/datum/status_effect/buff/healing, 14)
	target.add_stress(/datum/stressevent/necrarevive)
	src.coinslot -= 1 // -1 coin, please insert more coins.
	user.apply_status_effect(/datum/status_effect/debuff/ritesexpended) // only after a succesful revive

/obj/structure/ritualcircle/necra/proc/undermaidenbargain(src)
	var/ritualtargets = view(7, loc)
	for(var/mob/living/carbon/human/target in ritualtargets)
		target.apply_status_effect(/datum/status_effect/buff/undermaidenbargain)

/obj/structure/ritualcircle/necra/proc/undermaidenvow(src)
	var/ritualtargets = view(1, loc)
	for(var/mob/living/carbon/human/target in ritualtargets)
		if(HAS_TRAIT(target, TRAIT_ROTMAN) || HAS_TRAIT(target, TRAIT_NOBREATH) || target.mob_biotypes & MOB_UNDEAD)	//No Undead, no Rotcured, no Deathless
			return FALSE
		if(target.patron.type != /datum/patron/divine/necra)
			return FALSE
		target.apply_status_effect(/datum/status_effect/buff/necras_vow)
		target.apply_status_effect(/datum/status_effect/buff/healing/necras_vow)
		return TRUE
	return FALSE


/obj/item/soulthread
	name = "lux-thread"
	desc = "Eerie glowing thread, cometh from the grave"
	icon = 'icons/roguetown/items/natural.dmi'
	icon_state = "luxthread"
	var/strungtogether = 1
	sellprice = 3
	grid_width = 32
	grid_height = 32


/obj/item/soulthread/examine(mob/user)
	. = ..()
	. += "</br>[strungtogether] threads are gathered of 10..."

/obj/item/soulthread/attackby(obj/item/attacking_item, mob/user)
	if(istype(attacking_item, /obj/item/soulthread))
		var/obj/item/soulthread/thread2combine = attacking_item
		strungtogether += thread2combine.strungtogether
		sellprice += 3
		to_chat(user, "...[strungtogether] of 10 to the toll...")
		qdel(thread2combine)
	if(strungtogether >= 10)
		to_chat(user, "The lux-stuff coalesces into a toll!")
		new /obj/item/thetoll((get_turf(user)))
		qdel(src)

/obj/item/thetoll
	grid_width = 32
	grid_height = 32
	name = "toll"
	desc = "Proof of ten souls being sent to Necra, formed of a material that is not metal, constantly weeping a minute amount of blood. Ten souls for one, the Ferryman may send one back before Necra fully has them."
	icon = 'icons/roguetown/underworld/enigma_husks.dmi'
	icon_state = "soultoken"
	sellprice = 30


/obj/structure/ritualcircle/eora
	name = "Rune of Love"
	desc = "A Holy Rune of Eora. A gentle warmth and joy spreads across your soul."
	icon_state = "eora_chalky"

	var/peacerites = list("Rite of Pacification", "Rite of the Open Hearth")

/obj/structure/ritualcircle/eora/attack_hand(mob/living/user)
	if((user.patron?.type) != /datum/patron/divine/eora)
		to_chat(user,span_smallred("I don't know the proper rites for this..."))
		return
	if(!HAS_TRAIT(user, TRAIT_RITUALIST))
		to_chat(user,span_smallred("I don't know the proper rites for this..."))
		return
	if(user.has_status_effect(/datum/status_effect/debuff/ritesexpended))
		to_chat(user,span_smallred("I have performed enough rituals for the day... I must rest before communing more."))
		return
	var/riteselection = input(user, "Rituals of Love", src) as null|anything in peacerites
	switch(riteselection) // put ur rite selection here
		if("Rite of Pacification")
			if(do_after(user, 50))
				user.say("#Blessed be your weary head...")
				if(do_after(user, 50))
					user.say("#Full of strife and pain...")
					if(do_after(user, 50))
						user.say("#Let Her ease your fear...")
						if(do_after(user, 50))
							icon_state = "eora_active"
							pacify(src)
							user.apply_status_effect(/datum/status_effect/debuff/ritesexpended)
							addtimer(VARSET_CALLBACK(src, icon_state, "eora_chalky"), 120)
		if("Rite of the Open Hearth")
			var/onrune = view(1, loc)
			var/list/folksonrune = list()
			for(var/mob/living/carbon/human/persononrune in onrune)
				if(HAS_TRAIT(persononrune, TRAIT_EXTEROCEPTION))//Only works on Eorans
					folksonrune += persononrune
			if(!folksonrune.len)
				to_chat(user, span_warning("There are no Eorans on the rune to perform this rite on."))
				return
			var/target = input(user, "Choose a host") as null|anything in folksonrune
			if(!target)
				return
			user.say("I stand before you Mother to beg your ear and swear an oath!!")
			if(!do_after(user, 5 SECONDS))
				return
			user.say("To stoke no anguish! To cause no pain!!")
			if(!do_after(user, 5 SECONDS))
				return
			user.say("To mend what is frayed and redeem what has strayed!!")
			if(!do_after(user, 5 SECONDS))
				return
			user.say("To shelter the lost and warm the forgotten!!")
			if(!do_after(user, 5 SECONDS))
				return
			icon_state = "eora_active"
			user.apply_status_effect(/datum/status_effect/debuff/ritesexpended)
			eoranaura(target)
			addtimer(VARSET_CALLBACK(src, icon_state, "eora_chalky"), 120)

/obj/structure/ritualcircle/eora/proc/pacify(src)
	var/ritualtargets = view(0, loc)
	for(var/mob/living/carbon/human/target in ritualtargets)
		loc.visible_message(span_warning("[target] sways like windchimes in the wind..."))
		target.visible_message(span_green("I feel the burdens of my heart lifting. Something feels very wrong... I don't mind at all..."))
		target.apply_status_effect(/datum/status_effect/buff/pacify)

/obj/structure/ritualcircle/eora/proc/eoranaura(mob/living/carbon/human/target)
	loc.visible_message(span_good("[target]'s form becomes enveloped in calming aura."))
	addtimer(CALLBACK(src, PROC_REF(eoranaura_stage2), target), 20)
// TIME FOR THE ASCENDANT. These can be stronger. As they are pretty much antag exclusive - Iconoclast for Matthios, Lich for ZIZO. ZIZO!


/obj/structure/ritualcircle/zizo
	name = "Rune of Ambition"
	desc = "A Holy Rune of ZIZO. Ambition at any cost."
	icon_state = "zizo_chalky"
	var/zizorites = list("Rite of Armaments", "Conversion")

/obj/structure/ritualcircle/zizo/attack_hand(mob/living/user)
	if(!..())
		return
	if((user.patron?.type) != /datum/patron/inhumen/zizo)
		to_chat(user,span_smallred("I don't know the proper rites for this..."))
		return
	if(!HAS_TRAIT(user, TRAIT_RITUALIST))
		to_chat(user,span_smallred("I don't know the proper rites for this..."))
		return
	if(user.has_status_effect(/datum/status_effect/debuff/ritesexpended))
		to_chat(user,span_smallred("I have performed enough rituals for the day... I must rest before communing more."))
		return
	var/riteselection = input(user, "Rituals of Ambition", src) as null|anything in zizorites
	switch(riteselection)
		if("Rite of Armaments")
			var/onrune = view(1, loc)
			var/list/folksonrune = list()
			for(var/mob/living/carbon/human/persononrune in onrune)
				if(HAS_TRAIT(persononrune, TRAIT_CABAL))
					folksonrune += persononrune
			var/target = input(user, "Choose a host") as null|anything in folksonrune
			if(!target)
				return
			if(!do_after(user, 5 SECONDS))
				return
			user.say("ZIZO! ZIZO! DAME OF AMBITION!!")
			if(!do_after(user, 5 SECONDS))
				return
			user.say("ZIZO! ZIZO! HEED MY CALL!!")
			if(!do_after(user, 5 SECONDS))
				return
			user.say("ZIZO! ZIZO! ARMS TO SLAY THE IGNORANT!!")
			if(!do_after(user, 5 SECONDS))
				return
			icon_state = "zizo_active"
			user.apply_status_effect(/datum/status_effect/debuff/ritesexpended)
			zizoarmaments(target)
			addtimer(VARSET_CALLBACK(src, icon_state, "zizo_chalky"), 120)
		if("Conversion")
			if(!Adjacent(user))
				to_chat(user, "You must stand close to the rune to receive Zizo's blessing.")
				return
			var/list/valids_on_rune = list()
			for(var/mob/living/carbon/human/peep in range(0, loc))
				if(HAS_TRAIT(peep, TRAIT_CABAL))
					continue
				valids_on_rune += peep
			if(!valids_on_rune.len)
				to_chat(user, "No valid targets on the rune!")
				return
			var/mob/living/carbon/human/target = input(user, "Choose a host") as null|anything in valids_on_rune
			if(!target || QDELETED(target) || target.loc != loc)
				return
			if(HAS_TRAIT(target, TRAIT_INCONVERTIBLE))
				to_chat(user, span_warning("Your voice stops still in your throat. [target] will not be swayed."))
				user.Stun(50)
				return
			if(!do_after(user, 5 SECONDS))
				return
			user.say("ZIZO! ZIZO! DAME OF AMBITION!!")
			if(!do_after(user, 5 SECONDS))
				return
			user.say("ZIZO! ZIZO! HEED MY CALL!!")
			if(!do_after(user, 5 SECONDS))
				return
			user.say("ZIZO! ZIZO! LET THEM KNOW YOUR WORKS!!")
			if(!do_after(user, 5 SECONDS))
				return
			icon_state = "zizo_active"
			zizoconversion(target) // removed CD bc it's gonna be coal to sit there and wait for it to go off rite cooldown, this one is purely social in its nature
			addtimer(VARSET_CALLBACK(src, icon_state, "zizo_chalky"), 120)

/obj/structure/ritualcircle/zizo/proc/zizoarmaments(mob/living/carbon/human/target)
	if(!HAS_TRAIT(target, TRAIT_CABAL))
		loc.visible_message(span_cult("THE RITE REJECTS ONE NOT OF THE CABAL"))
		return
	target.Stun(60)
	target.Knockdown(60)
	to_chat(target, span_userdanger("UNIMAGINABLE PAIN!"))
	target.emote("Agony")
	playsound(loc, 'sound/combat/newstuck.ogg', 50)
	if(HAS_TRAIT(target, TRAIT_INFINITE_STAMINA) || (target.mob_biotypes & MOB_UNDEAD))
		loc.visible_message(span_cult("Great hooks come from the rune, embedding into [target]'s ankles, pulling them onto the rune. Then, into their wrists. As their black, rotten lux is torn from their chest, the very essence of their body surges to form it into armor. "))
		target.Paralyze(120)
	else
		loc.visible_message(span_cult("Great hooks come from the rune, embedding into [target]'s ankles, pulling them onto the rune. Then, into their wrists. Their lux is torn from their chest, and reforms into armor. "))
	addtimer(CALLBACK(src, PROC_REF(zizoarmaments_stage2), target), 20)

/datum/outfit/job/roguetown/darksteelrite/pre_equip(mob/living/carbon/human/H)
	..()
	var/list/items = list()
	items |= H.get_equipped_items(TRUE)
	for(var/I in items)
		H.dropItemToGround(I, TRUE)
	H.drop_all_held_items()

	var/helmets = list("BARBUTE - VISORED", "FROGMOUTH - NECK PROTECTION", "BASCINET", "VOLF-FACE - VISORED")
	var/helmet_choice = input(H, "Choose your helmet.", "PROTECTION FROM THE LADY") as anything in helmets
	switch(helmet_choice)
		if("BARBUTE - VISORED")
			head = /obj/item/clothing/head/roguetown/helmet/heavy/zizo
		if("FROGMOUTH - NECK PROTECTION")
			head = /obj/item/clothing/head/roguetown/helmet/heavy/frogmouth/zizo
		if("BASCINET")
			head = /obj/item/clothing/head/roguetown/helmet/heavy/knight/zizo
		if("VOLF-FACE - VISORED")
			head = /obj/item/clothing/head/roguetown/helmet/heavy/volfplate/zizo

	var/armors = list("HEAVY ARMOR", "MEDIUM ARMOR")
	var/armors_choice = input(H, "Choose your ARMOR.", "PROTECTION FROM THE LADY") as anything in armors
	switch(armors_choice)
		if("HEAVY ARMOR")
			armor = /obj/item/clothing/suit/roguetown/armor/plate/full/zizo
			pants = /obj/item/clothing/under/roguetown/platelegs/zizo
			gloves = /obj/item/clothing/gloves/roguetown/plate/zizo
			shoes = /obj/item/clothing/shoes/roguetown/boots/armor/zizo
			shirt = /obj/item/clothing/suit/roguetown/armor/chainmail/hauberk/zizo
			wrists = /obj/item/clothing/wrists/roguetown/bracers/zizo
			neck = /obj/item/clothing/neck/roguetown/bevor/zizo
		if("MEDIUM ARMOR")
			armor = /obj/item/clothing/suit/roguetown/armor/plate/fluted/zizo
			pants = /obj/item/clothing/under/roguetown/platelegs/medium/zizo
			shoes = /obj/item/clothing/shoes/roguetown/boots/armor/avantyne/zizo
			gloves = /obj/item/clothing/gloves/roguetown/plate/medium/zizo
			shirt = /obj/item/clothing/suit/roguetown/armor/chainmail/hauberk/zizo
			wrists = /obj/item/clothing/wrists/roguetown/bracers/zizo
			neck = /obj/item/clothing/neck/roguetown/bevor/zizo

	var/weapons = list("Absolutio - (greatsword)", "Vindicatio - (longsword)", "Damnatio - (rapier)", "Perditio - (kriegmesser)", "Messis - (billhook)", "Devotio - (arming sword)") // Funny evyl names
	var/weapons_choice = input(H, "Choose your ARMS.", "ARMS FROM THE LADY") as anything in weapons
	switch(weapons_choice)
		if("Absolutio - (greatsword)")
			r_hand = /obj/item/rogueweapon/greatsword/avantyne
			l_hand = /obj/item/rogueweapon/scabbard/gwstrap
		if("Vindicatio - (longsword)")
			r_hand = /obj/item/rogueweapon/sword/long/zizo
			l_hand = /obj/item/rogueweapon/shield/tower/metal/zizo
		if("Damnatio - (rapier)")
			r_hand = /obj/item/rogueweapon/sword/rapier/zizo
			l_hand = /obj/item/rogueweapon/shield/tower/metal/zizo
		if("Perditio - (kriegmesser)")
			r_hand = /obj/item/rogueweapon/sword/long/kriegmesser/zizo
			l_hand = /obj/item/rogueweapon/shield/tower/metal/zizo
		if("Messis - (billhook)")
			r_hand = /obj/item/rogueweapon/spear/billhook/zizo
			l_hand = /obj/item/rogueweapon/shield/tower/metal/zizo
			if(HAS_TRAIT(H, TRAIT_RITUALIST))
				H.adjust_skillrank_up_to(/datum/skill/combat/polearms, 4, TRUE)
		if("Devotio - (arming sword)")
			r_hand = /obj/item/rogueweapon/sword/arming/zizo
			l_hand = /obj/item/rogueweapon/shield/tower/metal/zizo

	H.mind.RemoveSpell(/datum/action/cooldown/spell/mending)
	H.mind.AddSpell(new /datum/action/cooldown/spell/mending/lesser)

/obj/structure/ritualcircle/zizo/proc/zizoconversion(mob/living/carbon/human/target)
	if(!target || QDELETED(target) || target.loc != loc)
		to_chat(usr, "Selected target is not on the rune! [target.p_they(TRUE)] must be directly on top of the rune to receive Zizo's blessing.")
		return
	if(HAS_TRAIT(target, TRAIT_CABAL))
		loc.visible_message(span_cult("THE RITE REJECTS ONE ALREADY OF THE CABAL"))
		return
	if(target.already_converted_once)
		loc.visible_message(span_cult("BLOODY NIMROD!!"))
		target.apply_damage(150, BRUTE, BODY_ZONE_HEAD)
		return
	var/prompt = alert(target, "SUBMISSION OR DEATH",, "SUBMISSION", "DEATH")
	if(prompt == "SUBMISSION")
		to_chat(target, span_warning("Images of Her Work most grandoise flood your mind, as the heretical knowledge is seared right into your very body and soul."))
		target.Stun(60)
		target.Knockdown(60)
		to_chat(target, span_userdanger("UNIMAGINABLE PAIN!"))
		target.emote("Agony")
		playsound(loc, 'sound/combat/newstuck.ogg', 50)
		loc.visible_message(span_cult("Great hooks come from the rune, embedding into [target]'s ankles, pulling them onto the rune. Then, into their wrists. [target] is convulsing on the ground, as they finally accept the truth. "))
		addtimer(CALLBACK(src, PROC_REF(zizoconversion_stage2), target), 20)
	if(prompt == "DEATH")
		to_chat(target, span_warning("Images of Her Work most grandoise flood your mind yet... you choose to reject them. Only final death awaits now, you foolish thing."))
		target.Stun(60)
		target.Knockdown(60)
		to_chat(target, span_userdanger("UNIMAGINABLE PAIN!"))
		target.apply_damage(100, BURN, BODY_ZONE_HEAD)
		target.emote("Agony")
		loc.visible_message(span_cult("[target] is violently thrashing atop the rune, writhing, as they dare to defy ZIZO."))




/obj/structure/ritualcircle/matthios
	name = "Rune of Transaction"
	desc = "A Holy Rune of Matthios. All has a price."
	icon_state = "matthios_chalky"
	var/matthiosrites = list("Rite of Armaments", "Defenestration", "Conversion")


/obj/structure/ritualcircle/matthios/attack_hand(mob/living/user)
	if(!..())
		return
	if((user.patron?.type) != /datum/patron/inhumen/matthios)
		to_chat(user,span_smallred("I don't know the proper rites for this..."))
		return
	if(!HAS_TRAIT(user, TRAIT_RITUALIST))
		to_chat(user,span_smallred("I don't know the proper rites for this..."))
		return
	if(user.has_status_effect(/datum/status_effect/debuff/ritesexpended))
		to_chat(user,span_smallred("I have performed enough rituals for the day... I must rest before communing more."))
		return
	var/riteselection = input(user, "Rituals of Transaction", src) as null|anything in matthiosrites
	switch(riteselection) // put ur rite selection here
		if("Rite of Armaments")
			var/onrune = view(1, loc)
			var/list/folksonrune = list()
			for(var/mob/living/carbon/human/persononrune in onrune)
				if(HAS_TRAIT(persononrune, TRAIT_COMMIE))
					folksonrune += persononrune
			var/target = input(user, "Choose a host") as null|anything in folksonrune
			if(!target)
				return
			if(!do_after(user, 5 SECONDS))
				return
			user.say("Gold and Silver, he feeds!!")
			if(!do_after(user, 5 SECONDS))
				return
			user.say("Pieces Tens, Hundreds, Thousands. The transactor feeds 'pon them all!!")
			if(!do_after(user, 5 SECONDS))
				return
			user.say("Arms to claim, Arms to take!!")
			if(!do_after(user, 5 SECONDS))
				return
			icon_state = "matthios_active"
			user.apply_status_effect(/datum/status_effect/debuff/ritesexpended)
			matthiosarmaments(target)
			addtimer(VARSET_CALLBACK(src, icon_state, "matthios_chalky"), 120)
		if("Defenestration")
			if(!do_after(user, 5 SECONDS))
				return
			user.say("The window is open, the transaction is made!!")
			if(!do_after(user, 5 SECONDS))
				return
			user.say("Pieces Tens, Hundreds, Thousands. The transactor feeds 'pon them all!!")
			if(!do_after(user, 5 SECONDS))
				return
			user.say("The Transactor, feast upon this gluttonous pig!!")
			if(!do_after(user, 5 SECONDS))
				return
			icon_state = "matthios_active"
			if(defenestration())
				to_chat(user, span_cultsmall("The ritual is complete, the noble gift of Astrata has been taken!"))
				user.apply_status_effect(/datum/status_effect/debuff/ritesexpended)
			else
				to_chat(user, span_cultsmall("The ritual fails. A noble must be in the center of the circle!"))
			addtimer(VARSET_CALLBACK(src, icon_state, "matthios_chalky"), 120)
		if("Conversion")
			if(!Adjacent(user))
				to_chat(user, "You must stand close to the rune to receive Matthios' blessing.")
				return
			var/list/valids_on_rune = list()
			for(var/mob/living/carbon/human/peep in range(0, loc))
				if(HAS_TRAIT(peep, TRAIT_COMMIE))
					continue
				valids_on_rune += peep
			if(!valids_on_rune.len)
				to_chat(user, "No valid targets on the rune!")
				return
			var/mob/living/carbon/human/target = input(user, "Choose a host") as null|anything in valids_on_rune
			if(!target || QDELETED(target) || target.loc != loc)
				return
			if(HAS_TRAIT(target, TRAIT_INCONVERTIBLE))
				to_chat(user, span_warning("Your voice stops still in your throat. [target] will not be swayed."))
				user.Stun(50)
				return
			if(!do_after(user, 5 SECONDS))
				return
			user.say("Hear my call, maw of Avarice!")
			if(!do_after(user, 5 SECONDS))
				return
			user.say("Once a slave, now of your cause!")
			if(!do_after(user, 5 SECONDS))
				return
			user.say("Break this fool's bonds!")
			if(!do_after(user, 5 SECONDS))
				return
			icon_state = "matthios_active"
			matthiosconversion(target)
			addtimer(VARSET_CALLBACK(src, icon_state, "matthios_chalky"), 120)

/obj/structure/ritualcircle/matthios/proc/matthiosarmaments(mob/living/carbon/human/target)
	if(!HAS_TRAIT(target, TRAIT_COMMIE))
		loc.visible_message(span_cult("THE RITE REJECTS ONE WITHOUT GREED IN THEIR HEART!!"))
		return
	target.Stun(60)
	target.Knockdown(60)
	to_chat(target, span_userdanger("UNIMAGINABLE PAIN!"))
	target.emote("Agony")
	playsound(loc, 'sound/misc/smelter_fin.ogg', 50)
	if(HAS_TRAIT(target, TRAIT_INFINITE_STAMINA) || (target.mob_biotypes & MOB_UNDEAD))
		loc.visible_message(span_cult("[target]'s rotten lux pours from their nose like viscous tar, sizzling and bubbling around the rune. The solution erupts upwards, searing their skin!"))
		target.adjustFireLoss(200) //This gets spread across all limbs, 500+ is needed before it knocks someone out.
		playsound(src,'sound/misc/lava_death.ogg', rand(30,60), TRUE)
		return
	loc.visible_message(span_cult("[target]'s lux pours from their nose, into the rune, gleaming golds sizzles. Molten gold and metals swirl into armor, seered to their skin."))
	addtimer(CALLBACK(src, PROC_REF(matthiosarmaments_stage2), target), 20)
/// Performs the de-noblification ritual, which requires a noble character in the center of the circle. TRUE on success, FALSE on failure.
/obj/structure/ritualcircle/matthios/proc/defenestration()
	var/mob/living/carbon/human/victim = null
	for(var/mob/living/carbon/human/H in get_turf(src))
		if(HAS_TRAIT(H, TRAIT_OUTLAW))
			continue

		if(!H.is_noble() || H.has_status_effect(/datum/status_effect/debuff/ritualdefiled))
			continue

		victim = H
		break

	if(!victim)
		return FALSE

	playsound(loc, 'sound/combat/gib (1).ogg', 100, FALSE, -1)
	loc.visible_message(span_cult("[victim]'s lux pours from their nose, into the rune... Transforming into freshly mint zennies!"))
	new /obj/item/roguecoin/gold/virtuepile(get_turf(src))
	new /obj/item/roguecoin/silver/pile(get_turf(src))
	new /obj/item/roguecoin/silver/pile(get_turf(src))
	if(victim.mind?.assigned_role in GLOB.noble_positions) // Intentionally stacked with rulermob/regent/prince to get extra payout for royals
		new /obj/item/roguecoin/gold/virtuepile(get_turf(src))
		new /obj/item/roguecoin/gold/virtuepile(get_turf(src))
	// Draining nobility from the duke or the heirs increases payout and causes CHAOS. Astrata weeps!
	if((victim == SSticker.rulermob) || (victim == SSticker.regentmob) || (victim.mind?.assigned_role in list ("Prince", "Princess")))
		new /obj/item/roguecoin/gold/virtuepile(get_turf(src))
		new /obj/item/roguecoin/gold/virtuepile(get_turf(src))
		new /obj/item/roguecoin/gold/virtuepile(get_turf(src))
		new /obj/item/roguecoin/gold/virtuepile(get_turf(src))
		// Astrata loses her bearing due to this vile ritual
		priority_announce("The Noble Gift of Astrata was tainted! The Sun, she is weeping!", "Bad Omen", 'sound/misc/evilevent.ogg')
		var/datum/round_event_control/lightsout/E = new()
		E.req_omen = FALSE
		E.earliest_start = 0
		E.min_players = 0
		E.runEvent()

		var/datum/round_event_control/haunts/H = new()
		H.req_omen = FALSE
		H.earliest_start = 0
		H.min_players = 0
		if(LAZYLEN(GLOB.hauntstart))
			H.runEvent()

	victim.Stun(60)
	victim.Knockdown(60)
	to_chat(victim, span_userdanger("UNIMAGINABLE PAIN!"))
	victim.apply_status_effect(/datum/status_effect/debuff/ritualdefiled)

	to_chat(victim, span_userdanger("ASTRATA WEEPS!"))
	victim.emote("Agony")
	REMOVE_TRAIT(victim, TRAIT_NOBLE, TRAIT_GENERIC)
	REMOVE_TRAIT(victim, TRAIT_NOBLE, TRAIT_VIRTUE)
	ADD_TRAIT(victim, TRAIT_DEFILED_NOBLE, TRAIT_GENERIC)
	playsound(loc, 'sound/misc/evilevent.ogg', 100, FALSE, -1)
	to_chat(victim, span_cult("You feel your Astrata's gift of nobility stripped from you, the inhumen feasting upon it!"))
	return TRUE

/datum/outfit/job/roguetown/gildedrite/pre_equip(mob/living/carbon/human/H)
	..()
	var/list/items = list()
	items |= H.get_equipped_items(TRUE)
	for(var/obj/item/I in items)
		if(istype(I, /obj/item/clothing/suit/roguetown/armor/regenerating/skin))//dont remove nat armor
			continue
		H.dropItemToGround(I, TRUE)
	H.drop_all_held_items()
	armor = /obj/item/clothing/suit/roguetown/armor/plate/full/matthios
	pants = /obj/item/clothing/under/roguetown/platelegs/matthios
	shirt = /obj/item/clothing/suit/roguetown/armor/chainmail/hauberk/matthios
	shoes = /obj/item/clothing/shoes/roguetown/boots/armor/matthios
	gloves = /obj/item/clothing/gloves/roguetown/plate/matthios
	wrists = /obj/item/clothing/wrists/roguetown/bracers/matthios
	head = /obj/item/clothing/head/roguetown/helmet/heavy/matthios
	neck = /obj/item/clothing/neck/roguetown/chaincoif/chainmantle/matthios
	var/weapons = list("Gilded Warflail", "Emancipator (Longsword)", "Drakkyrmaw (Katar)", "Kingslayer (Kriegmesser)")
	var/weapon_choice = input(H, "Choose your weapon.", "ARMS OF MATTHIOS") as anything in weapons
	switch(weapon_choice)
		if("Gilded Warflail")
			backr = /obj/item/rogueweapon/flail/peasantwarflail/matthios
		if("Emancipator (Longsword)")
			backr = /obj/item/rogueweapon/sword/long/matthios
		if("Drakkyrmaw (Katar)")
			l_hand = /obj/item/rogueweapon/katar/drakkyrmaw
		if("Kingslayer (Kriegmesser)")
			backr = /obj/item/rogueweapon/sword/long/oathbreaker_matthios
	if(istype(H.wear_armor, /obj/item/clothing/suit/roguetown/armor/regenerating/skin))//prevents getting free gilded armor for your hedge knight buddy if you have natural armor
		armor = null
	if(istype(H.wear_shirt, /obj/item/clothing/suit/roguetown/armor/regenerating/skin))
		shirt = null

	H.mind.RemoveSpell(/datum/action/cooldown/spell/mending)
	H.mind.AddSpell(new /datum/action/cooldown/spell/mending/lesser)

/obj/structure/ritualcircle/matthios/proc/matthiosconversion(mob/living/carbon/human/target)
	if(!target || QDELETED(target) || target.loc != loc)
		to_chat(usr, "Selected target is not on the rune! [target.p_they(TRUE)] must be directly on top of the rune to receive Matthios' blessing.")
		return
	if(HAS_TRAIT(target, TRAIT_COMMIE))
		loc.visible_message(span_cult("THE RITE REJECTS ONE WITH GREED IN THEIR HEART ALREADY PRESENT!!"))
		return
	if(target.already_converted_once)
		loc.visible_message(span_cult("BLOODY NIMROD!!"))
		target.apply_damage(150, BRUTE, BODY_ZONE_HEAD)
		return
	var/prompt = alert(target, "GOOD DEAL?",, "GOOD DEAL!", "NO DEAL!")
	if(prompt == "GOOD DEAL!")
		target.Stun(60)
		target.Knockdown(60)
		target.emote("Laugh")
		playsound(loc, 'sound/misc/smelter_fin.ogg', 50)
		loc.visible_message(span_cult("[target]'s eyes gleam and shine with a glimmer of a thousand gems and jewels, as they give in to their lust for wealth."))
		addtimer(CALLBACK(src, PROC_REF(matthiosconversion_stage2), target), 20)
	if(prompt == "NO DEAL!")
		to_chat(target, span_warning("All that does glimmer could be yours... if only you would submit to your own greedy nature. Only final death awaits now, you, fellow most austere."))
		target.Stun(60)
		target.Knockdown(60)
		to_chat(target, span_userdanger("UNIMAGINABLE PAIN!"))
		target.emote("Agony")
		target.apply_damage(100, BURN, BODY_ZONE_HEAD)
		loc.visible_message(span_cult("[target] is violently thrashing atop the rune, writhing, as they dare to defy MATTHIOS."))



/obj/structure/ritualcircle/graggar
	name = "Rune of Violence"
	desc = "A Holy Rune of Graggar. Fate broken once, His gift is true freedom for all."
	icon_state = "graggar_chalky"
	var/graggarrites = list("Rite of Armaments", "War Ritual", "Conversion")

/obj/structure/ritualcircle/graggar/attack_hand(mob/living/user)
	if(!..())
		return
	if((user.patron?.type) != /datum/patron/inhumen/graggar)
		to_chat(user,span_smallred("I don't know the proper rites for this..."))
		return
	if(!HAS_TRAIT(user, TRAIT_RITUALIST))
		to_chat(user,span_smallred("I don't know the proper rites for this..."))
		return
	if(user.has_status_effect(/datum/status_effect/debuff/ritesexpended))
		to_chat(user,span_smallred("I have performed enough rituals for the day... I must rest before communing more."))
		return
	var/riteselection = input(user, "Rituals of Violence", src) as null|anything in graggarrites
	switch(riteselection) // put ur rite selection here
		if("Rite of Armaments")
			var/onrune = view(1, loc)
			var/list/folksonrune = list()
			for(var/mob/living/carbon/human/persononrune in onrune)
				if(HAS_TRAIT(persononrune, TRAIT_HORDE))
					folksonrune += persononrune
			var/target = input(user, "Choose a host") as null|anything in folksonrune
			if(!target)
				return
			if(!do_after(user, 5 SECONDS))
				return
			user.say("MOTIVE FORCE, OH VIOLENCE!!")
			if(!do_after(user, 5 SECONDS))
				return
			user.say("A GORGEOUS FEAST OF VIOLENCE, FOR YOU, FOR YOU!!")
			if(!do_after(user, 5 SECONDS))
				return
			user.say("A SLAUGHTER AWAITS!!") // see the numbers taste the violence
			if(!do_after(user, 5 SECONDS))
				return
			icon_state = "graggar_active"
			user.apply_status_effect(/datum/status_effect/debuff/ritesexpended)
			graggararmor(target)
			addtimer(VARSET_CALLBACK(src, icon_state, "graggar_chalky"), 120)
		if("War Ritual")
			to_chat(user, span_userdanger("This rite will get me more tired than usual... I wonder, should I proceed?"))
			if(!do_after(user, 5 SECONDS))
				return
			user.say("Blood for the war god, the circle is drawn!")
			if(!do_after(user, 5 SECONDS))
				return
			user.say("Let noble flesh be the price for the horde!")
			if(!do_after(user, 5 SECONDS))
				return
			user.say("Let portals open, let the goblins swarm!")
			if(!do_after(user, 5 SECONDS))
				return
			icon_state = "graggar_active"
			if(perform_warritual())
				user.apply_status_effect(/datum/status_effect/debuff/ritesexpended_heavy)
			else
				to_chat(user, span_smallred("The ritual fails. A noble, member of the inquisition or a tennite churchling body must be in the center of the circle!"))
			addtimer(VARSET_CALLBACK(src, icon_state, "graggar_chalky"), 120)
		if("Conversion")
			if(!Adjacent(user))
				to_chat(user, "You must stand close to the rune to receive Graggar's blessing.")
				return
			var/list/valids_on_rune = list()
			for(var/mob/living/carbon/human/peep in range(0, loc))
				if(HAS_TRAIT(peep, TRAIT_HORDE))
					continue
				valids_on_rune += peep
			if(!valids_on_rune.len)
				to_chat(user, "No valid targets on the rune!")
				return
			var/mob/living/carbon/human/target = input(user, "Choose a host") as null|anything in valids_on_rune
			if(!target || QDELETED(target) || target.loc != loc)
				return
			if(HAS_TRAIT(target, TRAIT_INCONVERTIBLE))
				to_chat(user, span_warning("Your voice stops still in your throat. [target] will not be swayed."))
				user.Stun(50)
				return
			if(!do_after(user, 5 SECONDS))
				return
			user.say("GLORIOUS SLAUGHTER!!")
			if(!do_after(user, 5 SECONDS))
				return
			user.say("FIELD OF CRIMSON!!")
			if(!do_after(user, 5 SECONDS))
				return
			user.say("ANOTHER CONQUEST, IN YOUR VISION!!")
			if(!do_after(user, 5 SECONDS))
				return
			icon_state = "graggar_active"
			graggarconversion(target)
			addtimer(VARSET_CALLBACK(src, icon_state, "graggar_chalky"), 120)

/obj/structure/ritualcircle/graggar/proc/graggararmor(mob/living/carbon/human/target)
	if(!HAS_TRAIT(target, TRAIT_HORDE))
		loc.visible_message(span_cult("THE RITE REJECTS ONE WITHOUT SLAUGHTER IN THEIR HEART!!"))
		return
	target.Stun(60)
	target.Knockdown(60)
	to_chat(target, span_userdanger("UNIMAGINABLE PAIN!"))
	target.emote("Agony")
	playsound(loc, 'sound/misc/smelter_fin.ogg', 50)
	if(HAS_TRAIT(target, TRAIT_INFINITE_STAMINA) || (target.mob_biotypes & MOB_UNDEAD))
		loc.visible_message(span_cult("[target]'s rotten lux pours from their nose like viscous tar, sizzling and bubbling around the rune. The solution erupts upwards, searing their skin!"))
		target.adjustFireLoss(200) //This gets spread across all limbs, 500+ is needed before it knocks someone out.
		playsound(src,'sound/misc/lava_death.ogg', rand(30,60), TRUE)
		return
	loc.visible_message(span_cult("[target]'s lux pours from their nose, into the rune, motive and metals swirl into armor, snug around their form!"))
	addtimer(CALLBACK(src, PROC_REF(graggararmor_stage2), target), 20)
/// Performs the war ritual, which requires a noble or inquisition member in the center of the circle. TRUE on success, FALSE on failure.
/obj/structure/ritualcircle/graggar/proc/perform_warritual()
	var/mob/living/carbon/human/victim = null
	for(var/mob/living/carbon/human/H in get_turf(src))
		if(H.has_status_effect(/datum/status_effect/debuff/ritualdefiled))
			continue

		if(H.is_noble() || HAS_TRAIT(H, TRAIT_INQUISITION) || (H.mind?.assigned_role in list("Priest", "Templar", "Martyr")))
			victim = H
			break

	if(!victim)
		return FALSE

	playsound(loc, 'sound/combat/gib (1).ogg', 100, FALSE, -1)
	loc.visible_message(span_cult("[victim]'s lux pours from their nose, into the rune!"))
	victim.Stun(60)
	victim.Knockdown(60)
	to_chat(victim, span_userdanger("UNIMAGINABLE PAIN!"))
	victim.apply_status_effect(/datum/status_effect/debuff/ritualdefiled)
	victim.emote("Agony")
	victim.visible_message(
		span_danger("[victim] writhes in unimaginable pain!"),
		span_userdanger("IT HURTS! IT BURNS!")
	)

	to_chat(world, span_danger("A war ritual has been completed! Goblin portals begin to tear open across the land!"))
	playsound(loc, 'sound/magic/bloodrage.ogg', 100, FALSE, -1)
	var/datum/round_event_control/gobinvade/E = new()
	E.req_omen = FALSE
	E.earliest_start = 0
	E.min_players = 0
	if(LAZYLEN(GLOB.hauntstart))
		E.runEvent()

	sleep(2 SECONDS)
	victim.emote("painscream", forced = TRUE)
	return TRUE

/datum/outfit/job/roguetown/viciousrite/pre_equip(mob/living/carbon/human/H)
	..()
	var/list/items = list()
	items |= H.get_equipped_items(TRUE)
	for(var/I in items)
		H.dropItemToGround(I, TRUE)
	H.drop_all_held_items()

	var/helmets = list("VICIOUS HELMET", "VICIOUS SKULLHELM")
	var/helmet_choice = input(H, "Choose your helmet.", "GRAGGAR'S ARMAMENTS") as anything in helmets
	switch(helmet_choice)
		if("VICIOUS HELMET")
			head = /obj/item/clothing/head/roguetown/helmet/heavy/graggar
		if("VICIOUS SKULLHELM")
			head = /obj/item/clothing/head/roguetown/helmet/heavy/graggar/skull

	var/armors = list("MEDIUM ARMOR", "HEAVY ARMOR")
	var/armor_choice = input(H, "Choose your armor.", "GRAGGAR'S ARMAMENTS") as anything in armors
	switch(armor_choice)
		if("MEDIUM ARMOR")
			armor = /obj/item/clothing/suit/roguetown/armor/plate/fluted/graggar
			pants = /obj/item/clothing/under/roguetown/platelegs/graggar
			shoes = /obj/item/clothing/shoes/roguetown/boots/armor/graggar
			gloves = /obj/item/clothing/gloves/roguetown/plate/graggar
			shirt = /obj/item/clothing/suit/roguetown/armor/chainmail/hauberk/graggar
			wrists = /obj/item/clothing/wrists/roguetown/bracers/graggar
			neck = /obj/item/clothing/neck/roguetown/gorget/steel/graggar
			mask = /obj/item/clothing/mask/rogue/facemask/steel/graggar
		if("HEAVY ARMOR")
			armor = /obj/item/clothing/suit/roguetown/armor/plate/full/graggar
			pants = /obj/item/clothing/under/roguetown/platelegs/graggar
			shoes = /obj/item/clothing/shoes/roguetown/boots/armor/graggar
			gloves = /obj/item/clothing/gloves/roguetown/plate/graggar/heavy
			shirt = /obj/item/clothing/suit/roguetown/armor/chainmail/hauberk/graggar
			wrists = /obj/item/clothing/wrists/roguetown/bracers/graggar/heavy
			neck = /obj/item/clothing/neck/roguetown/gorget/steel/graggar
			mask = /obj/item/clothing/mask/rogue/facemask/steel/graggar

	var/weapons = list("Sanguis - (tomahawk and targe)", "Carnifex - (two-handed greataxe)")
	var/weapon_choice = input(H, "Choose your ARMS.", "ARMS OF VIOLENCE") as anything in weapons
	switch(weapon_choice)
		if("Sanguis - (tomahawk and targe)")
			r_hand = /obj/item/rogueweapon/stoneaxe/woodcut/steel/graggar
			l_hand = /obj/item/rogueweapon/shield/iron/graggar
		if("Carnifex - (two-handed greataxe)")
			r_hand = /obj/item/rogueweapon/greataxe/steel/doublehead/graggar
			l_hand = /obj/item/rogueweapon/scabbard/gwstrap

	cloak = /obj/item/clothing/cloak/graggar

/obj/structure/ritualcircle/graggar/proc/graggarconversion(mob/living/carbon/human/target)
	if(!target || QDELETED(target) || target.loc != loc)
		to_chat(usr, "Selected target is not on the rune! [target.p_they(TRUE)] must be directly on top of the rune to receive Graggar's blessing.")
		return
	if(HAS_TRAIT(target, TRAIT_HORDE))
		loc.visible_message(span_cult("THE RITE REJECTS ONE WITH SLAUGHTER IN THEIR HEART!!"))
		return
	if(target.already_converted_once)
		loc.visible_message(span_cult("BLOODY NIMROD!!"))
		target.apply_damage(150, BRUTE, BODY_ZONE_HEAD)
		return
	var/prompt = alert(target, "CULL AND HUNT!",, "KILL KILL KILL!!", "I DEFY YOU!!")
	if(prompt == "KILL KILL KILL!!")
		target.Stun(60)
		target.Knockdown(60)
		to_chat(target, span_userdanger("UNIMAGINABLE PAIN!"))
		target.emote("Warcry")
		loc.visible_message(span_cult("[target]'s mind if flooded with images of slaughter most sublime, as they embrace their violent nature, casting away shackles of honour and empathy.")) // i cant
		addtimer(CALLBACK(src, PROC_REF(graggarconversion_stage2), target), 20)
	if(prompt == "I DEFY YOU!!")
		to_chat(target, span_warning("AAAAAAAAAAAAAAAAHHHH!!"))
		target.Stun(60)
		target.Knockdown(60)
		to_chat(target, span_userdanger("UNIMAGINABLE PAIN!"))
		target.emote("Agony")
		target.say("DIE, WRETCHES!!") // many enemies bring much honour
		target.apply_damage(100, BURN, BODY_ZONE_HEAD)
		loc.visible_message(span_cult("[target] is violently thrashing atop the rune, writhing, as they dare to defy GRAGGAR."))




/obj/structure/ritualcircle/baotha
	name = "Rune of Hedonism"
	desc = "A Holy Rune of Baotha. Relief for the broken hearted."
	icon_state = "baotha_chalky"
	var/baotharites = list("Conversion", "Unholy Boon of Fertility", "Rite of Armaments", "A Mote of Vice")

/obj/structure/ritualcircle/baotha/attack_hand(mob/living/user)
	if((user.patron?.type) != /datum/patron/inhumen/baotha)
		to_chat(user,span_smallred("I don't know the proper rites for this..."))
		return
	if(!HAS_TRAIT(user, TRAIT_RITUALIST))
		to_chat(user,span_smallred("I don't know the proper rites for this..."))
		return
	if(user.has_status_effect(/datum/status_effect/debuff/ritesexpended))
		to_chat(user,span_smallred("I have performed enough rituals for the day... I must rest before communing more."))
		return
	if(!Adjacent(user))
		to_chat(user, "You must stand close to the rune to receive Baotha's blessing.")
		return
	var/riteselection = input(user, "Rituals of Desire", src) as null|anything in baotharites
	switch(riteselection) // put ur rite selection here
		if("Conversion")
			var/list/valids_on_rune = list()
			for(var/mob/living/carbon/human/peep in range(0, loc))
				if(HAS_TRAIT(peep, TRAIT_DEPRAVED))
					continue
				valids_on_rune += peep
			if(!valids_on_rune.len)
				to_chat(user, "No valid targets on the rune!")
				return
			var/mob/living/carbon/human/target = input(user, "Choose a host") as null|anything in valids_on_rune
			if(!target || QDELETED(target) || target.loc != loc)
				return
			if(HAS_TRAIT(target, TRAIT_INCONVERTIBLE))
				to_chat(user, span_warning("Your voice stops still in your throat. [target] will not be swayed."))
				user.Stun(50)
				return
			if(do_after(user, 50))
				user.say("#Lady pleasure, comfort and please us...")
				if(do_after(user, 50))
					user.say("#We are alone. Abandoned. Embrace us both...")
					if(do_after(user, 50))
						user.say("#The world's momentary pleasures have left us wanting...") // can someone else write this instead of me
						if(do_after(user, 50))
							icon_state = "baotha_active"
							baothaconversion(target) // removed CD bc it's gonna be coal to sit there and wait for it to go off rite cooldown, this one is purely social in its nature
							addtimer(VARSET_CALLBACK(src, icon_state, "baotha_chalky"), 120)
		if("Unholy Boon of Fertility")
			var/list/valids_on_rune = list()
			for(var/mob/living/carbon/human/peep in range(0, loc))
				valids_on_rune += peep
			if(!valids_on_rune.len)
				to_chat(user, "No valid targets on the rune!")
				return
			var/mob/living/carbon/human/target = input(user, "Choose a host") as null|anything in valids_on_rune
			if(!target || QDELETED(target) || target.loc != loc)
				return
			if(do_after(user, 50))
				user.say("Purple flame, awaken desire!")
				if(do_after(user, 50))
					user.say("Claim this body, shape it to your will!")
					if(do_after(user, 50))
						user.say("Let them burn for thee alone!")
						if(do_after(user, 50))
							icon_state = "baotha_active"
							baothablessing(target)
							addtimer(VARSET_CALLBACK(src, icon_state, "baotha_chalky"), 120)
		if("Rite of Armaments")
			var/onrune = view(1, loc)
			var/list/folksonrune = list()
			for(var/mob/living/carbon/human/persononrune in onrune)
				if(HAS_TRAIT(persononrune, TRAIT_DEPRAVED))
					folksonrune += persononrune
			var/mob/living/carbon/human/target = input(user, "Choose a host") as null|anything in folksonrune
			if(!target)
				return
			if(HAS_TRAIT(target, TRAIT_NUDIST))
				to_chat(user, "The target is a nudist and cannot wear armor!")
				return
			if(!do_after(user, 5 SECONDS))
				return
			var/list/armor_options = list(
				"Baothan Cuirass" = image(icon = 'icons/roguetown/clothing/special/baotha.dmi', icon_state = "baothachest"),
				"Saccharine Plate Armor" = image(icon = 'icons/roguetown/clothing/armor.dmi', icon_state = "baothaplate"),
			)
			var/armor_choice = show_radial_menu(user, src, armor_options, require_near = TRUE, tooltips = TRUE)
			if(!armor_choice)
				return

			var/list/weapon_options = list(
				"Perfect Agony" = image(icon = 'icons/roguetown/weapons/whips32.dmi', icon_state = "baotha_whip"),
				"Saccharine Swordspear" = image(icon = 'icons/roguetown/weapons/polearms64.dmi', icon_state = "swordstaff"),
			)
			var/weapon_choice = show_radial_menu(user, src, weapon_options, require_near = TRUE, tooltips = TRUE)
			if(!weapon_choice)
				weapon_choice = "Perfect Agony"

			user.say("Lady, my Lady...")
			if(!do_after(user, 5 SECONDS))
				return
			user.say("Wrap thee in darkness, swaddle thee in cold bliss, and armor thee in desire...")
			if(!do_after(user, 5 SECONDS))
				return
			user.say("Let all those who look upon me see thy beauty and despair!!")
			if(!do_after(user, 5 SECONDS))
				return
			icon_state = "baotha_chalky"
			user.apply_status_effect(/datum/status_effect/debuff/ritesexpended)
			baothaarmor(target, armor_choice, weapon_choice)
			addtimer(VARSET_CALLBACK(src, icon_state, "pestra_chalky"), 120)
		if("A Mote of Vice")
			user.say("Lady of pleasure, spare us a mote of thy vice...")
			if (user.has_status_effect(/datum/status_effect/debuff/ritesexpended))
				return
			if(!do_after(user, 5 SECONDS, target = src))
				return
			user.apply_status_effect(/datum/status_effect/debuff/ritesexpended)
			summon_mote_of_vice()

/obj/structure/ritualcircle/baotha/proc/summon_mote_of_vice()
	var/static/list/smokes_and_powders = list(
		/obj/item/clothing/mask/cigarette/rollie/nicotine,
		/obj/item/clothing/mask/cigarette/rollie/cannabis,
		/obj/item/clothing/mask/cigarette/rollie/mentha,
		/obj/item/clothing/mask/cigarette/rollie/apple,
		/obj/item/clothing/mask/cigarette/rollie/blackberry,
		/obj/item/clothing/mask/cigarette/rollie/chocolate,
		/obj/item/clothing/mask/cigarette/rollie/strawberry,
		/obj/item/clothing/mask/cigarette/rollie/carrot,
		/obj/item/clothing/mask/cigarette/rollie/lime,
		/obj/item/clothing/mask/cigarette/rollie/salvia,
		/obj/item/clothing/mask/cigarette/rollie/salviavaleriana/cheroot,
		/obj/item/clothing/mask/cigarette/rollie/calendula,
		/obj/item/clothing/mask/cigarette/rollie/zigar,
		/obj/item/clothing/mask/cigarette/rollie/jacksberries,
		/obj/item/clothing/mask/cigarette/rollie/abyss,
		/obj/item/clothing/mask/cigarette/rollie/shhig,
		/obj/item/reagent_containers/powder/spice,
		/obj/item/reagent_containers/powder/ozium,
		/obj/item/reagent_containers/powder/moondust,
		/obj/item/reagent_containers/powder/moondust_purest,
		/obj/item/reagent_containers/powder/herozium,
		/obj/item/reagent_containers/powder/starsugar,
		/obj/item/reagent_containers/powder/starsugar/skysugar,
	)
	var/static/list/alcohol_bottles = list(
		/obj/item/reagent_containers/glass/bottle/rogue/beer,
		/obj/item/reagent_containers/glass/bottle/rogue/beer/zagul,
		/obj/item/reagent_containers/glass/bottle/rogue/beer/blackgoat,
		/obj/item/reagent_containers/glass/bottle/rogue/beer/ratkept,
		/obj/item/reagent_containers/glass/bottle/rogue/beer/hagwoodbitter,
		/obj/item/reagent_containers/glass/bottle/rogue/beer/aurorian,
		/obj/item/reagent_containers/glass/bottle/rogue/beer/fireleaf,
		/obj/item/reagent_containers/glass/bottle/rogue/beer/butterhairs,
		/obj/item/reagent_containers/glass/bottle/rogue/beer/stonebeardreserve,
		/obj/item/reagent_containers/glass/bottle/rogue/beer/sazdistal,
		/obj/item/reagent_containers/glass/bottle/rogue/beer/voddena,
		/obj/item/reagent_containers/glass/bottle/rogue/beer/jagdtrunk,
		/obj/item/reagent_containers/glass/bottle/rogue/beer/apfelweinheim,
		/obj/item/reagent_containers/glass/bottle/rogue/beer/rtoper,
		/obj/item/reagent_containers/glass/bottle/rogue/beer/nred,
		/obj/item/reagent_containers/glass/bottle/rogue/beer/hammerholdmead,
		/obj/item/reagent_containers/glass/bottle/rogue/beer/avarmead,
		/obj/item/reagent_containers/glass/bottle/rogue/beer/avarrice,
		/obj/item/reagent_containers/glass/bottle/rogue/beer/saigamilk,
		/obj/item/reagent_containers/glass/bottle/rogue/beer/kgunlager,
		/obj/item/reagent_containers/glass/bottle/rogue/beer/kgunsake,
		/obj/item/reagent_containers/glass/bottle/rogue/beer/kgunplum,
		/obj/item/reagent_containers/glass/bottle/rogue/beer/kgunshochu,
		/obj/item/reagent_containers/glass/bottle/rogue/beer/huangjiu,
		/obj/item/reagent_containers/glass/bottle/rogue/beer/baijiu,
		/obj/item/reagent_containers/glass/bottle/rogue/beer/yaojiu,
		/obj/item/reagent_containers/glass/bottle/rogue/beer/shejiu,
		/obj/item/reagent_containers/glass/bottle/rogue/beer/murkwine,
		/obj/item/reagent_containers/glass/bottle/rogue/beer/nocshine,
		/obj/item/reagent_containers/glass/bottle/rogue/beer/whipwine,
		/obj/item/reagent_containers/glass/bottle/rogue/beer/komuchisake,
		/obj/item/reagent_containers/glass/bottle/rogue/wine,
		/obj/item/reagent_containers/glass/bottle/rogue/wine/sourwine,
		/obj/item/reagent_containers/glass/bottle/rogue/redwine,
		/obj/item/reagent_containers/glass/bottle/rogue/whitewine,
		/obj/item/reagent_containers/glass/bottle/rogue/elfred,
		/obj/item/reagent_containers/glass/bottle/rogue/elfblue,
		/obj/item/reagent_containers/glass/bottle/rogue/luxwine,
		/obj/item/reagent_containers/glass/bottle/rogue/emberwine,
		/obj/item/reagent_containers/glass/bottle/claybottle/beer,
	)
	var/turf/rune_turf = get_turf(src)
	for(var/i in 1 to 5)
		var/vice_type = pick(smokes_and_powders)
		var/bottle_type = pick(alcohol_bottles)
		new vice_type(rune_turf)
		new bottle_type(rune_turf)
	visible_message(span_cult("Violet smoke spills from the rune, leaving Baotha's gifts in its wake."))

/obj/structure/ritualcircle/baotha/proc/baothaconversion(mob/living/carbon/human/target)
	if(!target || QDELETED(target) || target.loc != loc)
		to_chat(usr, "Selected target is not on the rune! [target.p_they(TRUE)] must be directly on top of the rune to receive Baotha's blessing.")
		return
	if(HAS_TRAIT(target, TRAIT_DEPRAVED))
		loc.visible_message(span_cult("THE RITE REJECTS ONE ALREADY DEPRAVED ENOUGH!!"))
		return
	if(target.already_converted_once)
		loc.visible_message(span_cult("BLOODY NIMROD!!"))
		target.apply_damage(150, BRUTE, BODY_ZONE_HEAD)
		return
	var/prompt = alert(target, "LEASH OF SUBMISSION OR LASH OF DEFIANCE?",, "LEASH", "LASH")
	if(prompt == "LEASH")
		to_chat(target, span_warning("Hedonistic visions of excess and indulgence echo in your brain, as a drug-addled haze settles over your mind. Your body yearns for more.")) // helloooOOOOOOOO
		target.Stun(60)
		target.Knockdown(60)
		to_chat(target, span_userdanger("PLEASURE FOR PLEASURE'S SAKE!"))
		target.sexcon.set_arousal(300)
		loc.visible_message(span_cult("[target] writhes and moans as sensations of pleasure and pain surge through their body...")) // warhammer 3 slaaneshi daemonette quotes
		addtimer(CALLBACK(src, PROC_REF(baothaconversion_stage2), target), 20)
	if(prompt == "LASH")
		to_chat(target, span_warning("All too asutere, aloof and prudish, aren't you? Bah, I shall not waste any more of my time on you.")) // gotta change it too
		target.Stun(60)
		target.Knockdown(60)
		to_chat(target, span_userdanger("UNIMAGINABLE PAIN!"))
		target.emote("Agony")
		target.apply_damage(100, BURN, BODY_ZONE_HEAD)
		loc.visible_message(span_cult("[target] is violently thrashing atop the rune, writhing, as they dare to defy Baotha."))

/obj/structure/ritualcircle/baotha/proc/baothablessing(mob/living/carbon/human/target)
	if(!target || QDELETED(target) || target.loc != loc)
		to_chat(usr, "Selected target is not on the rune! [target.p_they(TRUE)] must be directly on top of the rune to receive Baotha's blessing.")
		return
	if(HAS_TRAIT(target, TRAIT_BAOTHA_FERTILITY_BOON))
		loc.visible_message(span_cult("They have already been blessed!"))
		return
	var/prompt = alert(target, "The Goddess of corrupted affection is about to give you the boon of fertility; to bear children!",, "Let it happen...", "Resist!")
	if(prompt == "Let it happen...")
		to_chat(target, span_warning("A strange feeling of warmth spreads inside your abdomen, growing hotter and hotter untill it almost feels like you are on fire, but pain actually never comes..."))
		target.Stun(60)
		target.Knockdown(60)
		target.sexcon.set_arousal(100)
		loc.visible_message(span_cult("[target] moans and shivers on top of the rune. Lashes of purple flame dance across their lower abdomen as a new marking appears against their form."))
		addtimer(CALLBACK(src, PROC_REF(baothablessing_stage2), target), 20)
	if(prompt == "Resist!")
		to_chat(target, span_warning("I sincerely proposed you my greatest blessing, and you rejected me? How foolish!"))
		target.Stun(60)
		target.Knockdown(60)
		to_chat(target, span_userdanger("UNIMAGINABLE PAIN!"))
		target.emote("Agony")
		target.apply_damage(100, BRUTE, BODY_ZONE_CHEST)
		loc.visible_message(span_cult("[target] is violently thrashing atop the rune, writhing, as they dare to defy Baotha."))

/obj/structure/ritualcircle/baotha/proc/baothaarmor(mob/living/carbon/human/target, armor_choice, weapon_choice)
	if(!HAS_TRAIT(target, TRAIT_DEPRAVED))
		loc.visible_message(span_cult("THE RITE REJECTS ONE NOT OF HER LOVE"))
		return
	if(!armor_choice)
		armor_choice = "Baothan Cuirass"
	switch(armor_choice)
		if("Baothan Cuirass")
			target.equipOutfit(/datum/outfit/job/roguetown/baothaarmor)	
		if("Saccharine Plate Armor")
			target.equipOutfit(/datum/outfit/job/roguetown/baothalightarmor)
	if(!weapon_choice)
		weapon_choice = "Perfect Agony"
	switch(weapon_choice)
		if("Perfect Agony")
			target.put_in_hands(new /obj/item/rogueweapon/whip/baotha(target), TRUE)
			if(HAS_TRAIT(target, TRAIT_RITUALIST))
				target.adjust_skillrank_up_to(/datum/skill/combat/whipsflails, SKILL_LEVEL_EXPERT)
				target.adjust_skillrank_down_to(/datum/skill/combat/polearms, SKILL_LEVEL_APPRENTICE)
		if("Saccharine Swordspear")
			target.put_in_hands(new /obj/item/rogueweapon/spear/partizan/baotha(target), TRUE)
			if(HAS_TRAIT(target, TRAIT_RITUALIST))
				target.adjust_skillrank_up_to(/datum/skill/combat/polearms, SKILL_LEVEL_EXPERT)
				target.adjust_skillrank_down_to(/datum/skill/combat/whipsflails, SKILL_LEVEL_APPRENTICE)
	target.Stun(60)
	target.Knockdown(60)
	to_chat(target, span_userdanger("DELECTABLE PAIN!"))
	target.emote("Agony")
	playsound(loc, 'sound/combat/newstuck.ogg', 50)
	if(HAS_TRAIT(target, TRAIT_INFINITE_STAMINA) || (target.mob_biotypes & MOB_UNDEAD))
		loc.visible_message(span_cult("Great hooks come from the rune, embedding into [target]'s ankles, pulling them onto the rune. Then, into their wrists. As their black, rotten lux is torn from their chest, the very essence of their body surges to form it into armor. "))
		target.Paralyze(120)
	else
		loc.visible_message(span_cult("Great hooks come from the rune, embedding into [target]'s ankles, pulling them onto the rune. Then, into their wrists. Their lux is torn from their chest, and reforms into armor. "))
	spawn(20)
		playsound(loc, 'sound/combat/hits/onmetal/grille (2).ogg', 50)
		target.apply_status_effect(/datum/status_effect/debuff/devitalised)
		if(!HAS_TRAIT(target, TRAIT_OVERTHERETIC))
			ADD_TRAIT(target, TRAIT_OVERTHERETIC, TRAIT_MIRACLE)
		spawn(40)
			to_chat(target, span_purple("All will love you and despair."))

//TIME FOR THE ONE. Exclusive to ABSOLVERS. Allowing conversion, deconversion and removal of rite armour.
//'Lesser' expenditure allows us to have a stopgap to this, while not entirely making poultice farming useless.


/obj/structure/ritualcircle/psydon//No longer just a decoration.
	name = "Rune of Enduring"
	desc = "A Holy Rune of Psydon. It depicts His holy symbol, yet nothing stirs within you."
	icon_state = "psydon_chalky"
	var/psydonrites = list("Conversion", "Admonishment", "Freedom", "Cleansing")

/obj/structure/ritualcircle/psydon/attack_hand(mob/living/user)
	if((user.patron?.type) != /datum/patron/old_god)
		to_chat(user,span_smallred("I don't know the proper rites for this..."))
		return
	if(!HAS_TRAIT(user, TRAIT_RITUALIST))
		to_chat(user,span_smallred("I don't know the proper rites for this..."))
		return
	if(user.has_status_effect(/datum/status_effect/debuff/ritesexpended_lesser))
		to_chat(user,span_smallred("I have done enough for the moment. I should take a brief rest."))
		return
	var/riteselection = input(user, "Rites of the Lost", src) as null|anything in psydonrites
	switch(riteselection)
		if("Conversion")//Convert non-Psydonites to Psydon.
			if(!Adjacent(user))
				return
			var/list/valids_on_rune = list()
			for(var/mob/living/carbon/human/peep in range(0, loc))
				if(HAS_TRAIT(peep, TRAIT_PSYDONIAN_GRIT))
					continue
				valids_on_rune += peep
			if(!valids_on_rune.len)
				to_chat(user, "No valid targets on the rune!")
				return
			var/mob/living/carbon/human/target = input(user, "Choose a host") as null|anything in valids_on_rune
			if(!target || QDELETED(target) || target.loc != loc)
				return
			if(HAS_TRAIT(target, TRAIT_INCONVERTIBLE))
				to_chat(user, span_warning("[target]'s lux slips out of your grasp. A deathly chill runs down your spine."))
				user.Stun(50)
				return
			if(do_after(user, 5 SECONDS))
				user.say("Your silence, a test.")
				if(do_after(user, 5 SECONDS))
					user.say("Your will, a gift.")
					if(do_after(user, 5 SECONDS))
						user.say("I beg of you, accept this wayward soul.")//WEEP FOR THEM, LASZLO.
						user.emote("cry")
						var/luxshield = FALSE
						if(HAS_TRAIT(user, TRAIT_LUX_FREAK))
							loc.visible_message(span_cult("[user] weeps silver tears."))
							luxshield = TRUE
						else
							loc.visible_message(span_cult("[user] weeps."))
						if(do_after(user, 5 SECONDS))
							psydonconversion(target, luxshield)
		if("Admonishment")//Deconvert WWs/Vampires.
			if(!HAS_TRAIT(user, TRAIT_LUX_FREAK))
				to_chat(user, span_smallred("This isn't something I'm capable of. The conduction and manipulation of lux is beyond me."))
				return
			if(!Adjacent(user))
				return
			var/list/valids_on_rune = list()
			for(var/mob/living/carbon/human/peep in range(0, loc))
				if(HAS_TRAIT(peep, TRAIT_SILVER_BLESSED))
					continue
				valids_on_rune += peep
			if(!valids_on_rune.len)
				to_chat(user, "No valid targets on the rune!")
				return
			var/mob/living/carbon/human/target = input(user, "Choose a host") as null|anything in valids_on_rune
			if(!target || QDELETED(target) || target.loc != loc)
				return
			if(do_after(user, 5 SECONDS))
				to_chat(user, span_warning("You reach out, a hold upon [user.p_their()] lux..."))
				if(do_after(user, 5 SECONDS))
					to_chat(user, span_warning("You begin rooting around, searching for traces of the taint..."))
					if(do_after(user, 5 SECONDS))
						to_chat(user, span_warning("A blind leap, as you call upon the One to rebuke the Inhumen..."))
						user.emote("cry")
						loc.visible_message(span_cult("[user] weeps silver tears."))
						if(do_after(user, 5 SECONDS))
							psydonadmonishment(target, user)
							user.apply_status_effect(/datum/status_effect/debuff/ritesexpended_lesser)
		if("Freedom")//Strip folks in rite armour.
			if(!HAS_TRAIT(user, TRAIT_LUX_FREAK))
				to_chat(user, span_smallred("This isn't something I'm capable of. The conduction and manipulation of lux is beyond me."))
				return
			if(!Adjacent(user))
				return
			var/list/valids_on_rune = list()
			for(var/mob/living/carbon/human/peep in range(0, loc))
				valids_on_rune += peep
			if(!valids_on_rune.len)
				to_chat(user, "No valid targets on the rune!")
				return
			var/mob/living/carbon/human/target = input(user, "Choose a host") as null|anything in valids_on_rune
			if(!target || QDELETED(target) || target.loc != loc)
				return
			if(do_after(user, 5 SECONDS))
				to_chat(user, span_warning("You reach out, a hold upon [user.p_their()] lux..."))
				if(do_after(user, 5 SECONDS))
					to_chat(user, span_warning("You tug at the vice..."))
					if(do_after(user, 5 SECONDS))
						to_chat(user, span_warning("A measured strike, as you attempt to sever the cords..."))
						user.emote("cry")
						loc.visible_message(span_cult("[user] weeps silver tears."))
						if(do_after(user, 5 SECONDS))
							psydonstrip(target)
							user.apply_status_effect(/datum/status_effect/debuff/ritesexpended_lesser)
		if("Cleansing")
			var/list/valids_on_rune = list()
			for(var/mob/living/carbon/human/peep in range(0, loc))
				valids_on_rune += peep
			var/mob/living/carbon/human/target = input(user, "Deconvert") as null|anything in valids_on_rune
			if(!target || target.loc != loc)
				return
			if(!do_after(user, 5 SECONDS))
				return
			user.say("The blood of Psydon compels you!")
			if(!do_after(user, 5 SECONDS))
				return
			user.say("The blood of Psydon compels you!!")
			if(!do_after(user, 5 SECONDS))
				return
			user.say("THE POWER OF PSYDON COMPELS YOU!!")
			user.emote("cry")
			loc.visible_message(span_cult("[user] weeps."))
			if(!do_after(user, 5 SECONDS))
				return
			deconvert_zizo(target, src, /datum/patron/old_god)

/obj/structure/ritualcircle/psydon/proc/psydonconversion(mob/living/carbon/human/target, luxshield = FALSE)
	if(!target || QDELETED(target) || target.loc != loc)
		to_chat(usr, "Selected target is not on the rune! [target.p_they(TRUE)] must be directly on top of the rune to receive the One's will.")
		return
	if(HAS_TRAIT(target, TRAIT_PSYDONIAN_GRIT))
		loc.visible_message(span_cult("Anguish already plagues this one's heart."))
		return
	var/prompt = alert(target, "DO YOU ACCEPT THE ONE'S WILL?",, "VERILY", "NAE")
	if(prompt == "VERILY")
		to_chat(target, span_warning("A blunt pang of guilt surges through your thoughts. The One's gaze is upon you. He weeps."))
		target.emote("cry")
		loc.visible_message(span_cult("[target] weeps."))
		target.Stun(80)//Keep them in place, for a bit. Until we're done.
		if(luxshield)
			to_chat(target, span_danger("My former patron doesn't approve of my conversion, but something stops their wrath from hurting me.")) // absolver doing the legwork
			loc.visible_message(span_cult("The silver tears boil and evaporate but [target] stays safe in their new conviction."))
		else
			to_chat(target, span_danger("My former patron doesn't approve of my conversion, but I shall ENDURE their wrath.")) // no unnatural lux abomination to save you here!
			target.Knockdown(60)
			to_chat(target, span_userdanger("UNIMAGINABLE PAIN!"))
			target.emote("Agony")
			target.apply_damage(100, BURN, BODY_ZONE_HEAD)
			loc.visible_message(span_cult("[target] violently thrashes atop the rune, writhing as their former patron punishes their defiance!!"))
		addtimer(CALLBACK(src, PROC_REF(psydonconversion_stage2), target), 20)
	if(prompt == "NAE")
		to_chat(target, span_warning("You brace. Why do you brace? Nothing comes."))
		loc.visible_message(span_cult("[target] stands untouched. They reject His will."))

/obj/structure/ritualcircle/psydon/proc/psydonadmonishment(mob/living/carbon/human/target, mob/living/carbon/human/user)
	if(!target || QDELETED(target) || target.loc != loc)
		to_chat(usr, "Selected target is not on the rune! [target.p_they(TRUE)] must be directly on top of the rune to receive the One's admonishment.")
		return

	if(!target.mind) //Stopping null lookup runtimes
		loc.visible_message(span_warning("[target] does not have the mind to benefit from the One's guidance."))
		return

	if(target.stat == DEAD)
		loc.visible_message(span_warning("With their heart stilled, the ritual will have no purchase upon [target]. It would be a waste."))
		return

	// Remove divine curses
	for(var/datum/curse/C in target.curses)
		if(target.remove_curse(C))
			target.apply_status_effect(/datum/status_effect/debuff/devitalised)
			if(HAS_TRAIT(user, TRAIT_INQUISITION)) // aka absolver
				loc.visible_message(span_warning("With masterful precision, the divine curse on [target] is unwoven."))
			else
				loc.visible_message(span_warning("The divine curse on [target] is transferred to [user]"))
				user.add_curse(C.type)

	var/datum/antagonist/werewolf/Were = target.mind.has_antag_datum(/datum/antagonist/werewolf/)
	var/datum/antagonist/werewolf/lesser/Wereless = target.mind.has_antag_datum(/datum/antagonist/werewolf/lesser/)
	var/datum/antagonist/vampire/Vamp = target.mind.has_antag_datum(/datum/antagonist/vampire)

	//Werewolf deconversion
	if(Were && !Wereless) //The roundstart elder/alpha werewolf, it cannot be saved
		to_chat(target, span_userdanger("This wretched rite weighs heavy on my soul. Dendor's blessing shall not be quit of me so easily"))
		loc.visible_message(span_danger("[target] viscerally rejects the One's admonishment. They cannot be saved."))
		target.Stun(30)
		target.Knockdown(30)
		return

	else if(Wereless) //A lesser werewolf can be deconverted
		if(Wereless.transformed == TRUE)
			var/mob/living/carbon/human/I = target.stored_mob
			to_chat(target, span_userdanger("THIS FOUL RITE! MY BODY RENDS ITSELF ASUNDER!"))
			target.werewolf_untransform()
			Wereless.on_removal()
			ADD_TRAIT(I, TRAIT_SILVER_BLESSED, POULTICE_TRAIT)
			ADD_TRAIT(I, TRAIT_PACIFISM, POULTICE_TRAIT)
			I.emote("agony", forced = TRUE)
			I.Stun(30)
			I.Knockdown(30)
			I.Jitter(30)
			return
		else
			target.fullscreen_redflash("redflash3")
			target.emote("agony", forced = TRUE)
			to_chat(target, span_userdanger("THIS FOUL RITE! IT BURNS ME TO MY CORE!"))
			Were.on_removal()
			ADD_TRAIT(target, TRAIT_SILVER_BLESSED, POULTICE_TRAIT)
			target.poultice_pacify()
			target.Stun(30)
			target.Knockdown(30)
			target.Jitter(30)
			return

	else if(Vamp)
		if(target.get_vampire_generation() >= GENERATION_METHUSELAH || HAS_TRAIT(target, TRAIT_BLOODPOOL_BORN)) //Vampire Lords + their bloodpool summons cannot be deconverted.
			to_chat(target, span_userdanger("This wretched rite weighs heavy on my soul. An insult I shall never forget, for as long as I die."))
			loc.visible_message(span_danger("[target] viscerally rejects the One's admonishment. They cannot be saved."))
			target.Stun(30)
			target.Knockdown(30)
			return

		if(alert(target, "The rite is burning my nature from my veins! Do I resist the anointment?", "Rite of Admonishment", "YIELD", "RESIST") == "RESIST") //Opt in convert, opt in deconvert
			to_chat(target, span_userdanger("This wretched rite weighs heavy on my soul. But I am consigned to my reverie, and my heart remains still."))
			loc.visible_message(span_danger("[target] viscerally rejects the One's admonishment. They refuse to be saved."))
			target.Stun(30)
			target.Knockdown(30)
			return
		else
			target.fullscreen_redflash("redflash3")
			target.emote("agony", forced = TRUE)
			to_chat(target, span_userdanger("THIS FOUL RITE! MY STILL HEART QUICKENS ONCE MORE!"))
			Vamp.on_removal()
			ADD_TRAIT(target, TRAIT_SILVER_BLESSED, POULTICE_TRAIT)
			target.poultice_pacify()
			target.Stun(30)
			target.Knockdown(30)
			target.Jitter(30)
			return


/obj/structure/ritualcircle/psydon/proc/psydonstrip(mob/living/carbon/human/target)
	target.Stun(20)
	target.Knockdown(20)
	to_chat(target, span_userdanger("IT'S INSIDE MY HEAD!"))
	target.emote("Agony")
	playsound(loc, 'sound/misc/pressurepad_up.ogg', 50)
	loc.visible_message(span_cult("[target]'s flesh briefly warps, as some unseen force tears the equipment from their frame!"))
	addtimer(CALLBACK(src, PROC_REF(psydonstrip_stage2), target), 20)

//Dropping rite armour. Or, well, basically everything.
/datum/outfit/job/roguetown/rite_strip/pre_equip(mob/living/carbon/human/H)
	..()
	var/list/items = list()
	items |= H.get_equipped_items(TRUE)
	for(var/I in items)
		H.dropItemToGround(I, TRUE)
	H.drop_all_held_items()
	var/obj/item/chastity/device = H.chastity_device
	if(device)
		device.remove_chastity(H) // because ritual name is FREEDOM and I find it funny
		if(!QDELETED(device))
			device.forceMove(get_turf(H))

/obj/structure/ritualcircle/abyssor_alt_inactive/proc/dreamarmor_stage2(mob/living/carbon/human/target)
	playsound(loc, 'sound/combat/hits/onmetal/grille (2).ogg', 50)
	target.equipOutfit(/datum/outfit/job/roguetown/dreamwalker_armorrite)
	target.apply_status_effect(/datum/status_effect/debuff/devitalised)
	addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(to_chat), target, span_purple("Reality is but a fragile dream. You are the dreamer, and your will is law.")), 40)

/obj/structure/ritualcircle/eora/proc/eoranaura_stage2(mob/living/carbon/human/target)
	target.apply_status_effect(/datum/status_effect/eoranaura)
	playsound(target, 'sound/magic/eora_bless.ogg', 90, FALSE, -1)
	to_chat(target, span_boldred("I can do no HARM."))
	ADD_TRAIT(target, TRAIT_PACIFISM, TRAIT_MIRACLE)

/obj/structure/ritualcircle/zizo/proc/zizoarmaments_stage2(mob/living/carbon/human/target)
	playsound(loc, 'sound/combat/hits/onmetal/grille (2).ogg', 50)
	target.equipOutfit(/datum/outfit/job/roguetown/darksteelrite)
	target.apply_status_effect(/datum/status_effect/debuff/devitalised)
	if(!HAS_TRAIT(target, TRAIT_OVERTHERETIC))
		ADD_TRAIT(target, TRAIT_OVERTHERETIC, TRAIT_MIRACLE)
	addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(to_chat), target, span_purple("They are ignorant, backwards, without hope. You. You will be powerful.")), 40)

/obj/structure/ritualcircle/zizo/proc/zizoconversion_stage2(mob/living/carbon/human/target)
	playsound(target, 'sound/health/slowbeat.ogg', 60)
	playsound(loc, 'sound/ambience/creepywind.ogg', 80)
	target.adjust_skillrank(/datum/skill/misc/reading, 2, TRUE)
	target.adjust_skillrank(/datum/skill/craft/alchemy, 1, TRUE)
	target.adjust_skillrank(/datum/skill/misc/medicine, 1, TRUE)
	addtimer(CALLBACK(src, PROC_REF(zizoconversion_stage3), target), 40)

/obj/structure/ritualcircle/zizo/proc/zizoconversion_stage3(mob/living/carbon/human/target)
	playsound(loc, 'sound/misc/boatleave.ogg', 100)
	to_chat(target, span_purple("They are ignorant, backwards, without hope. You. You will fight in the name of Ambition."))
	if(target.devotion == null) // why can't it just go 'huh null? yeah ok dont care let's continue' why do i have to write this
		target.set_patron(new /datum/patron/inhumen/zizo)
		target.already_converted_once = TRUE
		return
	else
		var/previous_level = target.devotion.level // IF NULL JUST MOVE ON WHAT'S YOUR PROBLEM HOLY FUCKING SHIT!!!
		target.set_patron(new /datum/patron/inhumen/zizo) //now you might ask why we get previous_level variable before switching le patron. reason is when swapping patrons it completely fucks up devotion data for people
		var/datum/devotion/C = new /datum/devotion(target, target.patron)
		if(previous_level == 4)
			target.mind?.RemoveAllMiracles()
			C.grant_miracles(target, cleric_tier = CLERIC_T4, passive_gain = CLERIC_REGEN_MAJOR, start_maxed = TRUE) // gotta change?
		if(previous_level == 3)
			target.mind?.RemoveAllMiracles()
			C.grant_miracles(target, cleric_tier = CLERIC_T3, passive_gain = CLERIC_REGEN_MAJOR, devotion_limit = CLERIC_REQ_3) // gotta change?
		if(previous_level == 2)
			target.mind?.RemoveAllMiracles()
			C.grant_miracles(target, cleric_tier = CLERIC_T2, passive_gain = CLERIC_REGEN_MINOR, devotion_limit = CLERIC_REQ_2)
		if(previous_level == 1)
			target.mind?.RemoveAllMiracles()
			C.grant_miracles(target, cleric_tier = CLERIC_T1, passive_gain = CLERIC_REGEN_DEVOTEE, devotion_limit = CLERIC_REQ_1)
		target.already_converted_once = TRUE

/obj/structure/ritualcircle/matthios/proc/matthiosarmaments_stage2(mob/living/carbon/human/target)
	playsound(loc, 'sound/combat/hits/onmetal/grille (2).ogg', 50)
	target.equipOutfit(/datum/outfit/job/roguetown/gildedrite)
	target.apply_status_effect(/datum/status_effect/debuff/devitalised)
	if(!HAS_TRAIT(target, TRAIT_OVERTHERETIC))
		ADD_TRAIT(target, TRAIT_OVERTHERETIC, TRAIT_MIRACLE)
	addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(to_chat), target, span_cult("More to the maw, this shall help feed our greed.")), 40)

/obj/structure/ritualcircle/matthios/proc/matthiosconversion_stage2(mob/living/carbon/human/target)
	playsound(loc, 'sound/combat/hits/onmetal/grille (2).ogg', 50)
	target.adjust_skillrank(/datum/skill/misc/climbing, 1, TRUE) //fuck do they gotta get? a better grip
	target.adjust_skillrank(/datum/skill/misc/lockpicking, 1, TRUE)
	target.adjust_skillrank(/datum/skill/misc/stealing, 1, TRUE)
	addtimer(CALLBACK(src, PROC_REF(matthiosconversion_stage3), target), 40)

/obj/structure/ritualcircle/matthios/proc/matthiosconversion_stage3(mob/living/carbon/human/target)
	to_chat(target, span_cult("More to the maw, for [target] shall feed their own greed along with us!"))
	playsound(loc, 'sound/items/matidol2.ogg', 50)
	if(target.devotion == null) // why can't it just go 'huh null? yeah ok dont care let's continue' why do i have to write this
		target.set_patron(new /datum/patron/inhumen/matthios)
		return
	else
		var/previous_level = target.devotion.level // IF NULL JUST MOVE ON WHAT'S YOUR PROBLEM HOLY FUCKING SHIT!!!
		target.set_patron(new /datum/patron/inhumen/matthios) //now you might ask why we get previous_level variable before switching le patron. reason is when swapping patrons it completely fucks up devotion data for people
		var/datum/devotion/C = new /datum/devotion(target, target.patron)
		if(previous_level == 4)
			target.mind?.RemoveAllMiracles()
			C.grant_miracles(target, cleric_tier = CLERIC_T4, passive_gain = CLERIC_REGEN_MAJOR, start_maxed = TRUE) // gotta change?
		if(previous_level == 3)
			target.mind?.RemoveAllMiracles()
			C.grant_miracles(target, cleric_tier = CLERIC_T3, passive_gain = CLERIC_REGEN_MAJOR, devotion_limit = CLERIC_REQ_3) // gotta change?
		if(previous_level == 2)
			target.mind?.RemoveAllMiracles()
			C.grant_miracles(target, cleric_tier = CLERIC_T2, passive_gain = CLERIC_REGEN_MINOR, devotion_limit = CLERIC_REQ_2)
		if(previous_level == 1)
			target.mind?.RemoveAllMiracles()
			C.grant_miracles(target, cleric_tier = CLERIC_T1, passive_gain = CLERIC_REGEN_DEVOTEE, devotion_limit = CLERIC_REQ_1)

/obj/structure/ritualcircle/graggar/proc/graggararmor_stage2(mob/living/carbon/human/target)
	playsound(loc, 'sound/combat/hits/onmetal/grille (2).ogg', 50)
	target.equipOutfit(/datum/outfit/job/roguetown/viciousrite)
	target.apply_status_effect(/datum/status_effect/debuff/devitalised)
	if(!HAS_TRAIT(target, TRAIT_OVERTHERETIC))
		ADD_TRAIT(target, TRAIT_OVERTHERETIC, TRAIT_MIRACLE)
	addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(to_chat), target, span_cult("Break them.")), 40)

/obj/structure/ritualcircle/graggar/proc/graggarconversion_stage2(mob/living/carbon/human/target)
	playsound(target, 'sound/misc/heroin_rush.ogg', 100)
	playsound(target, 'sound/health/fastbeat.ogg', 100)
	target.adjust_skillrank(/datum/skill/misc/athletics, 1, TRUE)
	target.adjust_skillrank(/datum/skill/labor/butchering, 1, TRUE)
	addtimer(CALLBACK(src, PROC_REF(graggarconversion_stage3), target), 40)

/obj/structure/ritualcircle/graggar/proc/graggarconversion_stage3(mob/living/carbon/human/target)
	to_chat(target, span_cult("Break them."))
	target.say("SLAUGHTER!!") // many enemies bring much honour
	if(target.devotion == null) // why can't it just go 'huh null? yeah ok dont care let's continue' why do i have to write this
		target.set_patron(new /datum/patron/inhumen/graggar)
		return
	else
		var/previous_level = target.devotion.level // IF NULL JUST MOVE ON WHAT'S YOUR PROBLEM HOLY FUCKING SHIT!!!
		target.set_patron(new /datum/patron/inhumen/graggar) //now you might ask why we get previous_level variable before switching le patron. reason is when swapping patrons it completely fucks up devotion data for people
		var/datum/devotion/C = new /datum/devotion(target, target.patron)
		if(previous_level == 4)
			target.mind?.RemoveAllMiracles()
			C.grant_miracles(target, cleric_tier = CLERIC_T4, passive_gain = CLERIC_REGEN_MAJOR, start_maxed = TRUE) // gotta change?
		if(previous_level == 3)
			target.mind?.RemoveAllMiracles()
			C.grant_miracles(target, cleric_tier = CLERIC_T3, passive_gain = CLERIC_REGEN_MAJOR, devotion_limit = CLERIC_REQ_3) // gotta change?
		if(previous_level == 2)
			target.mind?.RemoveAllMiracles()
			C.grant_miracles(target, cleric_tier = CLERIC_T2, passive_gain = CLERIC_REGEN_MINOR, devotion_limit = CLERIC_REQ_2)
		if(previous_level == 1)
			target.mind?.RemoveAllMiracles()
			C.grant_miracles(target, cleric_tier = CLERIC_T1, passive_gain = CLERIC_REGEN_DEVOTEE, devotion_limit = CLERIC_REQ_1)

/obj/structure/ritualcircle/baotha/proc/baothaconversion_stage2(mob/living/carbon/human/target)
	playsound(target, 'sound/health/fastbeat.ogg', 60)
	playsound(loc, 'sound/ambience/creepywind.ogg', 80)
	target.adjust_skillrank(/datum/skill/misc/athletics, 1, TRUE)
	target.adjust_skillrank(/datum/skill/misc/music, 1, TRUE)
	target.adjust_skillrank(/datum/skill/misc/riding, 1, TRUE) // haha get it?
	addtimer(CALLBACK(src, PROC_REF(baothaconversion_stage3), target), 40)

/obj/structure/ritualcircle/baotha/proc/baothaconversion_stage3(mob/living/carbon/human/target)
	to_chat(target, span_purple("Enjoy yourself, for what is lyfe without pleasure, ha?")) // help
	if(target.devotion == null)
		target.set_patron(new /datum/patron/inhumen/baotha)
		return
	else
		var/previous_level = target.devotion.level //now you might ask why we get previous_level variable before switching le patron. reason is when swapping patrons it completely fucks up devotion data for people
		target.set_patron(new /datum/patron/inhumen/baotha)
		var/datum/devotion/C = new /datum/devotion(target, target.patron)
		if(previous_level == 4)
			target.mind?.RemoveAllMiracles()
			C.grant_miracles(target, cleric_tier = CLERIC_T4, passive_gain = CLERIC_REGEN_MAJOR, start_maxed = TRUE) // gotta change?
		if(previous_level == 3)
			target.mind?.RemoveAllMiracles()
			C.grant_miracles(target, cleric_tier = CLERIC_T3, passive_gain = CLERIC_REGEN_MAJOR, devotion_limit = CLERIC_REQ_3) // gotta change?
		if(previous_level == 2)
			target.mind?.RemoveAllMiracles()
			C.grant_miracles(target, cleric_tier = CLERIC_T2, passive_gain = CLERIC_REGEN_MINOR, devotion_limit = CLERIC_REQ_2)
		if(previous_level == 1)
			target.mind?.RemoveAllMiracles()
			C.grant_miracles(target, cleric_tier = CLERIC_T1, passive_gain = CLERIC_REGEN_DEVOTEE, devotion_limit = CLERIC_REQ_1)

/obj/structure/ritualcircle/baotha/proc/baothablessing_stage2(mob/living/carbon/human/target)
	var/mutable_appearance/marking_overlay = mutable_appearance('icons/roguetown/misc/baotha_marking.dmi', "marking_[target.gender == "male" ? "m" : "f"]", -BODY_LAYER)
	if(isdwarf(target) || isgoblinp(target) || iskobold(target) || iscritter(target))
		if(target.gender == MALE)
			marking_overlay.pixel_y -= 6
		else
			marking_overlay.pixel_y -= 4
	target.add_overlay(marking_overlay)
	playsound(target, 'sound/health/fastbeat.ogg', 60)
	addtimer(CALLBACK(src, PROC_REF(baothablessing_stage3), target), 40)

/obj/structure/ritualcircle/baotha/proc/baothablessing_stage3(mob/living/carbon/human/target)
	to_chat(target, span_purple("Enjoy the new you!"))
	ADD_TRAIT(target, TRAIT_BAOTHA_FERTILITY_BOON, TRAIT_GENERIC)
	var/obj/item/organ/vagina/vagina = target.getorganslot(ORGAN_SLOT_VAGINA)
	if(vagina && !vagina.fertility)
		vagina.fertility = TRUE

/obj/structure/ritualcircle/baotha/proc/baothaarmor_stage2(mob/living/carbon/human/target)
	playsound(loc, 'sound/combat/hits/onmetal/grille (2).ogg', 50)
	target.equipOutfit(/datum/outfit/job/roguetown/baothaarmor)
	target.apply_status_effect(/datum/status_effect/debuff/devitalised)
	if(!HAS_TRAIT(target, TRAIT_OVERTHERETIC))
		ADD_TRAIT(target, TRAIT_OVERTHERETIC, TRAIT_MIRACLE)
	addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(to_chat), target, span_purple("All will love you and despair.")), 40)

/obj/structure/ritualcircle/psydon/proc/psydonconversion_stage2(mob/living/carbon/human/target)
	playsound(target, 'sound/magic/PSYDONE.ogg', 60)
	to_chat(target, span_mind_control("..."))
	addtimer(CALLBACK(src, PROC_REF(psydonconversion_stage3), target), 20)

/obj/structure/ritualcircle/psydon/proc/psydonconversion_stage3(mob/living/carbon/human/target)
	to_chat(target, span_warning("Has it always been this quiet? It's all so dim..."))
	to_chat(target, span_mind_control("..."))
	addtimer(CALLBACK(src, PROC_REF(psydonconversion_stage4), target), 40)

/obj/structure/ritualcircle/psydon/proc/psydonconversion_stage4(mob/living/carbon/human/target)
	to_chat(target, span_mind_control("..."))
	
	// Remove divine punishments
	target.remove_status_effect(/datum/status_effect/debuff/apostasy)
	target.remove_status_effect(/datum/status_effect/debuff/excomm)
	target.remove_stress(/datum/stressevent/apostasy)
	target.remove_stress(/datum/stressevent/excommunicated)
	
	if(target.devotion == null)
		target.set_patron(new /datum/patron/old_god)
		return
	else
		var/previous_level = target.devotion.level //now you might ask why we get previous_level variable before switching le patron. reason is when swapping patrons it completely fucks up devotion data for people
		target.set_patron(new /datum/patron/old_god)
		var/datum/devotion/C = new /datum/devotion(target, target.patron)
		if(previous_level == 4)
			target.mind?.RemoveAllMiracles()
			C.grant_miracles(target, cleric_tier = CLERIC_T4, passive_gain = CLERIC_REGEN_MAJOR, start_maxed = TRUE) // gotta change?
		if(previous_level == 3)
			target.mind?.RemoveAllMiracles()
			C.grant_miracles(target, cleric_tier = CLERIC_T3, passive_gain = CLERIC_REGEN_MAJOR, devotion_limit = CLERIC_REQ_3) // gotta change?
		if(previous_level == 2)
			target.mind?.RemoveAllMiracles()
			C.grant_miracles(target, cleric_tier = CLERIC_T2, passive_gain = CLERIC_REGEN_MINOR, devotion_limit = CLERIC_REQ_2)
		if(previous_level == 1)
			target.mind?.RemoveAllMiracles()
			C.grant_miracles(target, cleric_tier = CLERIC_T1, passive_gain = CLERIC_REGEN_DEVOTEE, devotion_limit = CLERIC_REQ_1)

/obj/structure/ritualcircle/psydon/proc/psydonstrip_stage2(mob/living/carbon/human/target)
	playsound(loc, 'sound/misc/pressurepad_down.ogg', 50)
	target.equipOutfit(/datum/outfit/job/roguetown/rite_strip)
	if(HAS_TRAIT(target, TRAIT_OVERTHERETIC))
		REMOVE_TRAIT(target, TRAIT_OVERTHERETIC, TRAIT_MIRACLE)
