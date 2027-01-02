/// Assoc list mapping /datum/charflaw typepaths to detached instances. Mainly for getting stuff like names from the typepath.
/// Initialized at runtime. Should remain stable if nobody's calling procs on New().
GLOBAL_LIST_INIT(charflaw_singletons, init_charflaw_singletons())

/// Associative list mapping the "menu name" of each vice in the list to its typepath. This list is all of the vices you can choose. 
/// Used primarily for adding a vice, but also for randomly picking a vice from the selectable space. Try pick_assoc().
GLOBAL_LIST_INIT(character_flaws, list(
	"Alcoholic"=/datum/charflaw/addiction/alcoholic,
	"Asundered Mind (+2 Q-Points)"=/datum/charflaw/mind_broken,
	"Bad Sight (+2 Q-Points)"=/datum/charflaw/badsight,
	"Blindness (+2 Q-Points)"=/datum/charflaw/noeyeall,
	"Clingy"=/datum/charflaw/clingy,
	"Colorblind (+2 Q-Points)"=/datum/charflaw/colorblind,
	"Compliant"=/datum/charflaw/compliant,
	"Corpulent"=/datum/charflaw/addiction/corpulent,
	"Critical Weakness (+2 Q-Points)"=/datum/charflaw/critweakness,
	"Cyclops (L) (+2 Q-Points)"=/datum/charflaw/noeyel,
	"Cyclops (R) (+2 Q-Points)"=/datum/charflaw/noeyer,
	"Devout Follower"=/datum/charflaw/addiction/godfearing,
	"Greedy"=/datum/charflaw/greedy,
	"Indebted"=/datum/charflaw/indebted,
	"Isolationist"=/datum/charflaw/isolationist,
	"Caffiend"=/datum/charflaw/addiction/caffiend,
	"Junkie"=/datum/charflaw/addiction/junkie,
	"Lawless"=/datum/charflaw/lawless,
	"Marked by Baotha" =/datum/charflaw/marked_by_baotha,
	"Leper (+2 Q-Points)"=/datum/charflaw/leprosy,
	"Loose Straps"=/datum/charflaw/loose_armor,
	"Masochist"=/datum/charflaw/addiction/masochist,
	"Missing Nose"=/datum/charflaw/missing_nose,
	"Mute (+2 Q-Points)"=/datum/charflaw/mute,
	"Narcoleptic (+2 Q-Points)"=/datum/charflaw/narcoleptic,
	"Nude Sleeper"=/datum/charflaw/nude_sleeper,
	"Nudist"=/datum/charflaw/nudist,
	"Nymphomaniac"=/datum/charflaw/addiction/lovefiend,
	"Pacifism"=/datum/charflaw/pacifism,
	"Paranoid"=/datum/charflaw/paranoid,
	"Random or No Flaw"=/datum/charflaw/randflaw,
	"Sadist"=/datum/charflaw/addiction/sadist,
	"Silver Weakness"=/datum/charflaw/silverweakness,
	"Sleepless (+2 Q-Points)"=/datum/charflaw/sleepless,
	"Smoker"=/datum/charflaw/addiction/smoker,
	"Unintelligible (+2 Q-Points)"=/datum/charflaw/unintelligible,
	"Wood Arm (L) (+2 Q-Points)"=/datum/charflaw/limbloss/arm_l,
	"Wood Arm (R) (+2 Q-Points)"=/datum/charflaw/limbloss/arm_r,
	"Wood Leg (L) (+2 Q-Points)"=/datum/charflaw/limbloss/leg_l,
	"Wood Leg (R) (+2 Q-Points)"=/datum/charflaw/limbloss/leg_r,
	"Hemophage (+2 Q-Points)"=/datum/charflaw/hemophage,
	"Feeble-bodied"=/datum/charflaw/weak,
	"Frail"=/datum/charflaw/frail,
	"Doddering"=/datum/charflaw/slow,
	"Nimrodded"=/datum/charflaw/dull,
	"Unlucky"=/datum/charflaw/unlucky,
	"Virgin"=/datum/charflaw/virgin,
	"Weak Heart (+2 Q-Points)"=/datum/charflaw/weak_heart,
	))

/datum/charflaw
	var/name
	var/desc
	var/ephemeral = FALSE // This flaw is currently disabled and will not process
	var/point_value = 1 // Quirk points granted by this vice. Insignificant vices set this to zero.
	var/list/incompatible_vices = list()
	var/configurable = FALSE

/datum/charflaw/proc/on_mob_creation(mob/user)
	return

/// Whether this vice can apply to the body set in these preferences. Vices that don't fit can't be picked and give no quirk points.
/datum/charflaw/proc/fits_preferences(datum/preferences/prefs)
	return TRUE

/datum/charflaw/proc/configure(mob/user)
	return

/datum/charflaw/proc/config_summary()
	return

/datum/charflaw/proc/save_config()
	return list()

/datum/charflaw/proc/load_config(list/data)
	return

/datum/charflaw/proc/apply_post_equipment(mob/user)
	return

/datum/charflaw/proc/flaw_on_life(mob/user)
	return

// Called when a vice is removed from a character to clean up persistent effects
/datum/charflaw/proc/on_removal(mob/user)
	return

/datum/charflaw/proc/on_bath(mob/user)
	return

/// Removes our main flaw for good, letting it clean up its lasting effects first, such as Blindness taking its senses back.
/mob/living/carbon/human/proc/remove_charflaw()
	if(!charflaw)
		return
	charflaw.on_removal(src)
	vices -= charflaw
	QDEL_NULL(charflaw)

/mob/proc/has_flaw(flaw)
	return

/mob/living/carbon/human/has_flaw(flaw)
	if(!flaw)
		return
	// Check new multiple vices system
	if(length(vices))
		for(var/datum/charflaw/vice in vices)
			if(istype(vice, flaw))
				return TRUE
	// Legacy single vice check
	if(istype(charflaw, flaw))
		return TRUE
	return FALSE

/mob/proc/get_flaw(flaw_type)
	return

/mob/living/carbon/human/get_flaw(flaw_type)
	if(!flaw_type)
		return
	// Check new multiple vices system
	if(length(vices))
		for(var/datum/charflaw/vice in vices)
			if(istype(vice, flaw_type))
				return vice
	// Legacy single vice check
	if(istype(charflaw, flaw_type))
		return charflaw
	return

/datum/charflaw/randflaw
	name = "Random or None"
	desc = "A 50% chance to be given a random flaw, or a 50% chance to have NO flaw."

/datum/charflaw/randflaw/apply_post_equipment(mob/user)
	var/mob/living/carbon/human/H = user
	if(prob(50))
		var/flawz = GLOB.character_flaws.Copy()
		var/charflaw = pick_n_take(flawz)
		charflaw = GLOB.character_flaws[charflaw]
		if((charflaw == type) || (charflaw == /datum/charflaw/noflaw))
			charflaw = pick_n_take(flawz)
			charflaw = GLOB.character_flaws[charflaw]
		if((charflaw == type) || (charflaw == /datum/charflaw/noflaw))
			charflaw = pick_n_take(flawz)
			charflaw = GLOB.character_flaws[charflaw]
		H.charflaw = new charflaw()
		H.charflaw.on_mob_creation(H)
	else
		H.charflaw = new /datum/charflaw/eznoflaw()
		H.charflaw.on_mob_creation(H)


/datum/charflaw/eznoflaw
	name = "No Flaw"
	desc = "I'm a normal person, how rare!"
	point_value = 0 // Not a flaw.

/datum/charflaw/noflaw
	name = "No Flaw (-3 TRI)"
	desc = "I'm a normal person, how rare! (Consumes 3 triumphs or gives a random flaw.)"
	point_value = 0 // Not a flaw.

/datum/charflaw/noflaw/apply_post_equipment(mob/user)
	var/mob/living/carbon/human/H = user
	if(H.get_triumphs() < 3)
		var/flawz = GLOB.character_flaws.Copy()
		var/charflaw = pick_n_take(flawz)
		charflaw = GLOB.character_flaws[charflaw]
		if((charflaw == type) || (charflaw == /datum/charflaw/randflaw))
			charflaw = pick_n_take(flawz)
			charflaw = GLOB.character_flaws[charflaw]
		if((charflaw == type) || (charflaw == /datum/charflaw/randflaw))
			charflaw = pick_n_take(flawz)
			charflaw = GLOB.character_flaws[charflaw]
		H.charflaw = new charflaw()
		H.charflaw.on_mob_creation(H)
	else
		H.adjust_triumphs(-3)

/datum/charflaw/badsight
	name = "Bad Eyesight"
	desc = "I need spectacles to see normally from my years spent reading books."
	point_value = 2
	incompatible_vices = list(/datum/charflaw/noeyer, /datum/charflaw/noeyel, /datum/charflaw/noeyeall, /datum/charflaw/colorblind)

/datum/charflaw/badsight/flaw_on_life(mob/user)
	if(!ishuman(user))
		return
	var/mob/living/carbon/human/H = user
	if(H.wear_mask)
		if(isclothing(H.wear_mask))
			if(istype(H.wear_mask, /obj/item/clothing/mask/rogue/spectacles))
				var/obj/item/I = H.wear_mask
				if(!I.obj_broken)
					return
	H.blur_eyes(2)
	H.apply_status_effect(/datum/status_effect/debuff/badvision)

/datum/status_effect/debuff/badvision
	id = "badvision"
	alert_type = null
	effectedstats = list(STATKEY_PER = -20, STATKEY_SPD = -5)
	duration = 10 SECONDS

/datum/charflaw/badsight/on_mob_creation(mob/user)
	..()
	// we don't seem to have a mind when on_mob_creation fires, so set up a timer to check when we probably will
	addtimer(CALLBACK(src, PROC_REF(apply_effects), user), 10 SECONDS)

/datum/charflaw/badsight/proc/apply_effects(mob/living/carbon/human/user)
	user.adjust_skillrank(/datum/skill/misc/reading, 1, TRUE)
	user.mind?.special_items["Spectacles"] = /obj/item/clothing/mask/rogue/spectacles

/datum/charflaw/paranoid
	name = "Paranoid"
	desc = "I'm even more anxious than most people. I'm extra paranoid of other races and the sight of blood."
	var/last_check = 0

/datum/charflaw/paranoid/flaw_on_life(mob/user)
	if(world.time < last_check + 10 SECONDS)
		return
	if(!user)
		return
	last_check = world.time
	var/cnt = 0
	for(var/mob/living/carbon/human/L in hearers(7, user))
		if(L == src)
			continue
		if(L.stat)
			continue
		if(L.dna?.species)
			if(ishuman(user))
				var/mob/living/carbon/human/H = user
				if(L.dna.species.id != H.dna.species.id)
					cnt++
		if(cnt > 2)
			break
	if(cnt > 2)
		user.add_stress(/datum/stressevent/paracrowd)
	cnt = 0
	for(var/obj/effect/decal/cleanable/blood/B in view(7, user))
		cnt++
		if(cnt > 3)
			break
	if(cnt > 6)
		user.add_stress(/datum/stressevent/parablood)

/datum/charflaw/isolationist
	name = "Isolationist"
	desc = "I don't like being near people. They might be trying to do something to me..."
	var/last_check = 0

/datum/charflaw/isolationist/flaw_on_life(mob/user)
	. = ..()
	if(world.time < last_check + 10 SECONDS)
		return
	if(!user)
		return
	last_check = world.time
	var/cnt = 0
	for(var/mob/living/carbon/human/L in hearers(7, user))
		if(L == user)
			continue
		if(L.stat)
			continue
		if(L.dna.species)
			cnt++
		if(cnt > 3)
			break
	var/mob/living/carbon/P = user
	if(cnt > 3)
		P.add_stress(/datum/stressevent/crowd)

/datum/charflaw/clingy
	name = "Clingy"
	desc = "I am attached to my preferred person. If I am ever too far from them, I get very panicky."
	point_value = 1
	/// The person we have marked. If they are ever gone we can establish a new mark
	var/datum/weakref/special_person
	/// Grace period, allowing us to spend *some* time away from our person without having a breakdown
	COOLDOWN_DECLARE(lost_person)
	/// How long before our stress worsens
	COOLDOWN_DECLARE(effect_scaling)
	/// List of people that have denied us clinging to them, prevents us from trying to cling onto them again
	var/list/denied_cling = list()

/datum/charflaw/clingy/flaw_on_life(mob/user)
	. = ..()
	// So our person is either gone, or not set, so let's start our grace period before we start losing our shit
	if(isnull(special_person))
		user?.client?.verbs |= /client/proc/declare_clingy_person
		if(!COOLDOWN_STARTED(src, lost_person))
			COOLDOWN_START(src, lost_person, 10 MINUTES) // Enough time for you to spawn in, grab your shit, mark your person
			to_chat(user, span_warning("I need to find someone to cling to before I start to panic. (Choose preferred person in IC tab)"))
		else if(COOLDOWN_FINISHED(src, lost_person))
			autistic_meltdown(user)
		return

	var/mob/favorite = special_person.resolve()
	if(!istype(favorite))
		user?.client?.verbs |= /client/proc/declare_clingy_person
		// So we set our mark, but they are gone? They either despawned or shenanigans ensued.
		if(!COOLDOWN_STARTED(src, lost_person))
			COOLDOWN_START(src, lost_person, 5 MINUTES) // Enough time for you to realize you need to find a new person to cling to
			to_chat(user, span_warning("I need to find myself a new person to comfort me before things become worse. (Choose preferred person in IC tab)"))
		else if(COOLDOWN_FINISHED(src, lost_person))
			autistic_meltdown(user)
		return

	// At this point, we have a mark and we no longer need to check if they exist.
	if(get_dist(user, favorite) <= 10)
		COOLDOWN_RESET(src, lost_person)
		soothe_meltdown(user)
		return // All good here, free to chill out

	// Okay, don't panic, we've lost our person. But it's ok because we can find them again quickly... Right?
	if(!COOLDOWN_STARTED(src, lost_person))
		COOLDOWN_START(src, lost_person, 3 MINUTES)
		return

	// Okay we've lost our person... PANIC!!!
	if(COOLDOWN_FINISHED(src, lost_person))
		autistic_meltdown(user)

/datum/charflaw/clingy/proc/autistic_meltdown(mob/user)
	if(!COOLDOWN_FINISHED(src, effect_scaling))
		return
	user.remove_stress(/datum/stressevent/comfort_person_neaby)
	var/datum/stressevent/missing_person/stress_event = user.get_stress_event(/datum/stressevent/missing_person)
	if(!stress_event)
		stress_event = user.add_stress(/datum/stressevent/missing_person)
	stress_event.stressadd = min(5, stress_event.stressadd + 1) // Capped to 5 stress
	user.update_stress()
	COOLDOWN_START(src, effect_scaling, 2 MINUTES)

/datum/charflaw/clingy/proc/soothe_meltdown(mob/user)
	user.remove_stress(/datum/stressevent/missing_person)
	user.add_stress(/datum/stressevent/comfort_person_neaby)

/datum/charflaw/clingy/on_mob_creation(mob/user)
	. = ..()
	user?.client?.verbs |= /client/proc/declare_clingy_person

/datum/charflaw/clingy/Topic(href, href_list)
	. = ..()
	if(href_list["deny_cling"])
		dont_cling(href_list["deny_cling"], href_list["clingy_person"])

/// Takes 2 REFs. A user, and a clingy person. Blacklists the clingy person from being able to cling to the user and handles the vice
/datum/charflaw/clingy/proc/dont_cling(mob/user, mob/clingy_person)
	// This handles REFs because we pass the user and person via an HREF
	user = locate(user)
	clingy_person = locate(clingy_person)
	if(!istype(user) || !istype(clingy_person))
		CRASH("dont_cling() was called when either user or clingy_person was not a REF. Or possibly an HREF exploit")
	if(locate(user.ckey) in denied_cling)
		return
	denied_cling |= user.ckey
	special_person = null
	log_admin("[key_name(clingy_person)] no longer clings on to [key_name(user)]. This means they were either denied right away, or removed later.")
	to_chat(user, span_notice("[clingy_person.real_name], will no longer cling to me"))
	to_chat(clingy_person, span_danger("[user.real_name] has rejected me! I will need to find someone else to cling to."))

/client/proc/declare_clingy_person()
	set name = "Choose preferred person"
	set category = "IC"

	var/mob/clingy_person = src.mob
	if(!istype(clingy_person))
		return
	var/datum/charflaw/clingy/clingy_flaw = clingy_person.get_flaw(/datum/charflaw/clingy)
	if(isnull(clingy_flaw))
		verbs -= /client/proc/declare_clingy_person // If you aren't clingy how are you using this??
		return

	var/list/potential_list = list()
	for(var/mob/living/carbon/human/person in hearers(7, clingy_person))
		if(person.ckey in clingy_flaw.denied_cling) // If we have been denied from clinging to someone we can't re-add them
			continue
		if(person == clingy_person)
			continue
		potential_list += person
	if(!length(potential_list))
		to_chat(clingy_person, span_warning("There's nobody nearby..."))
		return
	var/mob/living/carbon/human/selection = tgui_input_list(clingy_person, "Choose your preferred person", "CHOOSE PERSON", potential_list)
	if(!istype(selection))
		return
	clingy_flaw.special_person = WEAKREF(selection)
	clingy_flaw.soothe_meltdown(clingy_person)
	selection?.client?.verbs |= /client/proc/reject_clingy_people
	to_chat(clingy_person, span_boldnotice("I've selected [selection.real_name] as my preferred person."))
	to_chat(selection, span_big(span_warn("[clingy_person] has selected me as the person they cling to <a href='byond://?src=[REF(clingy_flaw)];deny_cling=[REF(selection)];clingy_person=[REF(clingy_person)]'>REJECT?</a>")))
	LAZYADD(selection.list_of_people_who_are_clinging_onto_me, WEAKREF(clingy_person))
	verbs -= /client/proc/declare_clingy_person

/client/proc/reject_clingy_people()
	set name = "Reject clingy people"
	set category = "IC"

	var/mob/living/carbon/human/user = src.mob
	if(!istype(user))
		return
	list_clear_nulls(user.list_of_people_who_are_clinging_onto_me)
	if(!LAZYLEN(user.list_of_people_who_are_clinging_onto_me))
		verbs -= /client/proc/reject_clingy_people
		to_chat(user, span_notice("Nobody is clinging onto me..."))
		return
	var/list/clinging_people = list()
	for(var/datum/weakref/clingy_ref in user.list_of_people_who_are_clinging_onto_me)
		var/mob/living/carbon/human/clingy_human = clingy_ref.resolve()
		if(!istype(clingy_human))
			user.list_of_people_who_are_clinging_onto_me -= clingy_ref
			continue
		clinging_people += clingy_human
		clinging_people[clingy_human] += clingy_ref
	var/mob/living/carbon/human/selection = tgui_input_list(user, "Choose anyone you wish to reject", "CHOOSE PERSON", clinging_people)
	if(!istype(selection))
		return
	var/confirm = tgui_alert(user, "Reject [selection.name]? THEY WONT BE ABLE TO CLING TO YOU AGAIN.", "Reject clingy person?", list("Yae", "Nae"))
	if(confirm != "Yae")
		return
	// At this point, we've chosen someone to remove from our list.
	user.list_of_people_who_are_clinging_onto_me -= clinging_people[selection]
	if(!LAZYLEN(user.list_of_people_who_are_clinging_onto_me))
		verbs -= /client/proc/reject_clingy_people

	// Now we handle their vice
	var/datum/charflaw/clingy/clingy_flaw = selection.get_flaw(/datum/charflaw/clingy)
	if(!istype(clingy_flaw))
		return
	clingy_flaw.dont_cling(REF(user), REF(selection))

/datum/charflaw/noeyer
	name = "Cyclops (R)"
	desc = "I lost my right eye long ago."
	point_value = 2
	incompatible_vices = list(/datum/charflaw/badsight, /datum/charflaw/noeyel, /datum/charflaw/noeyeall, /datum/charflaw/colorblind)

/datum/charflaw/noeyer/on_mob_creation(mob/user)
	..()
	if(!ishuman(user))
		return
	var/mob/living/carbon/human/H = user
	if(!H.wear_mask)
		H.equip_to_slot_or_del(new /obj/item/clothing/mask/rogue/eyepatch(H), SLOT_WEAR_MASK)
	var/obj/item/bodypart/head/head = H.get_bodypart(BODY_ZONE_HEAD)
	head?.add_wound(/datum/wound/facial/eyes/right/permanent)
	H.update_fov_angles()

/datum/charflaw/noeyel
	name = "Cyclops (L)"
	desc = "I lost my left eye long ago."
	point_value = 2
	incompatible_vices = list(/datum/charflaw/badsight, /datum/charflaw/noeyer, /datum/charflaw/noeyeall, /datum/charflaw/colorblind)

/datum/charflaw/noeyel/on_mob_creation(mob/user)
	..()
	if(!ishuman(user))
		return
	var/mob/living/carbon/human/H = user
	if(!H.wear_mask)
		H.equip_to_slot_or_del(new /obj/item/clothing/mask/rogue/eyepatch/left(H), SLOT_WEAR_MASK)
	var/obj/item/bodypart/head/head = H.get_bodypart(BODY_ZONE_HEAD)
	head?.add_wound(/datum/wound/facial/eyes/left/permanent)
	H.update_fov_angles()

/datum/charflaw/noeyeall
	name = "Blindness"
	desc = "Either through tragedy or an unlucky hand dealt at birth, I am completely blind. <br>\
	<small>I sense only a few paces around me, and hear what I cannot see. I find my way with a staff, a guiding hand, and my fingertips.</small>"
	point_value = 2
	incompatible_vices = list(/datum/charflaw/badsight, /datum/charflaw/noeyer, /datum/charflaw/noeyel, /datum/charflaw/colorblind)
	/// The blind senses this flaw gave, so they can be taken away again if the flaw is removed.
	var/datum/weakref/given_senses

/datum/charflaw/noeyeall/on_mob_creation(mob/user)
	..()
	// Preview dummies get every flaw applied, and have no use for a processing component and timers.
	if(!ishuman(user) || istype(user, /mob/living/carbon/human/dummy))
		return
	var/mob/living/carbon/human/blind_human = user
	given_senses = WEAKREF(blind_human.AddComponent(/datum/component/blind_senses))
	// Neither the player nor the mind is attached yet when flaws apply
	addtimer(CALLBACK(src, PROC_REF(finish_setup), blind_human), 5 SECONDS)

/**
 * Once the class is picked, stashes a wooden staff and a blindfold, and gives the player a short reminder of how they get around.
 *
 * Both go in the stash rather than on the body, since some classes already start with a staff or a mask of their own.
 */
/datum/charflaw/noeyeall/proc/finish_setup(mob/living/carbon/human/blind_human)
	if(QDELETED(blind_human))
		return
	if(blind_human.advsetup)
		addtimer(CALLBACK(src, PROC_REF(finish_setup), blind_human), 5 SECONDS)
		return
	blind_human.mind?.special_items["Wooden Staff"] = /obj/item/rogueweapon/woodstaff
	blind_human.mind?.special_items["Blindfold"] = /obj/item/clothing/glasses/blindfold
	to_chat(blind_human, span_info("I am blind. Right-click a staff in hand to tap the way ahead, and there is a wooden one in my stash if I need it. Examining something within reach lets me feel it. Holding someone's hand or arm lets them guide me."))

/// Takes away the blind senses this flaw gave, so the mob can see again.
/datum/charflaw/noeyeall/on_removal(mob/user)
	var/datum/component/blind_senses/senses = given_senses?.resolve()
	if(senses)
		qdel(senses)
	given_senses = null
	return ..()

/datum/charflaw/colorblind
	name = "Colorblind"
	desc = "I was cursed with flawed eyesight from birth, and can't discern things others can. Incompatible with Night-eyed virtue."
	point_value = 2
	incompatible_vices = list(/datum/charflaw/badsight, /datum/charflaw/noeyer, /datum/charflaw/noeyel, /datum/charflaw/noeyeall)

/datum/charflaw/colorblind/on_mob_creation(mob/user)
	..()
	user.add_client_colour(/datum/client_colour/monochrome)

/datum/charflaw/compliant
	name = "Compliant"
	desc = "No matter how hard I try, I can't put up a fight against others. <br>\
	<small>I will fail every attempt to resist out of a grab, and others will always be able to break free of mine. Thieves will be able to rob me without issue.</small>"

/datum/charflaw/compliant/on_mob_creation(mob/user)
	..()
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		ADD_TRAIT(H, TRAIT_COMPLIANT, TRAIT_GENERIC)
		H.compliance = 1
		H.apply_status_effect(/datum/status_effect/compliance)

/datum/charflaw/compliant/on_removal(mob/user)
	..()
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		REMOVE_TRAIT(H, TRAIT_COMPLIANT, TRAIT_GENERIC)
		H.compliance = 0
		H.remove_status_effect(/datum/status_effect/compliance)

/datum/charflaw/nudist
	name = "Nudist"
	desc = "I refuse to wear clothes. They are a hindrance to my freedom. I can tolerate certain accessories."

/datum/charflaw/nudist/on_mob_creation(mob/user)
	..()
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		ADD_TRAIT(H, TRAIT_NUDIST, TRAIT_GENERIC)

/datum/charflaw/nudist/on_removal(mob/user)
	..()
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		REMOVE_TRAIT(H, TRAIT_NUDIST, TRAIT_GENERIC)

/datum/charflaw/inhumen_anatomy
	name = "Inhumen Anatomy"
	desc = "My anatomy is inhumen, preventing me from wearing hats and shoes."

/datum/charflaw/inhumen_anatomy/on_mob_creation(mob/user)
	..()
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		ADD_TRAIT(H, TRAIT_INHUMEN_ANATOMY, TRAIT_GENERIC)

/datum/charflaw/inhumen_anatomy/on_removal(mob/user)
	..()
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		REMOVE_TRAIT(H, TRAIT_INHUMEN_ANATOMY, TRAIT_GENERIC)

/datum/charflaw/missing_nose
	name = "Missing Nose"
	desc = "I struggle to breathe. My stamina regeneration is halved."

/datum/charflaw/missing_nose/on_mob_creation(mob/user)
	..()
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		ADD_TRAIT(H, TRAIT_MISSING_NOSE, TRAIT_GENERIC)

/datum/charflaw/missing_nose/on_removal(mob/user)
	..()
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		REMOVE_TRAIT(H, TRAIT_MISSING_NOSE, TRAIT_GENERIC)

/datum/charflaw/disfigured
	name = "Disfigured"
	desc = "No one can recognize me. My face has been permanently altered."

/datum/charflaw/disfigured/on_mob_creation(mob/user)
	..()
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		ADD_TRAIT(H, TRAIT_DISFIGURED, TRAIT_GENERIC)

/datum/charflaw/disfigured/on_removal(mob/user)
	..()
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		REMOVE_TRAIT(H, TRAIT_DISFIGURED, TRAIT_GENERIC)

/datum/charflaw/pacifism
	name = "Pacifist"
	desc = "I cannot harm another living being."

/datum/charflaw/pacifism/on_mob_creation(mob/user)
	..()
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		ADD_TRAIT(H, TRAIT_PACIFISM, TRAIT_GENERIC)

/datum/charflaw/pacifism/on_removal(mob/user)
	..()
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		REMOVE_TRAIT(H, TRAIT_PACIFISM, TRAIT_GENERIC)

/datum/charflaw/nude_sleeper
	name = "Nude Sleeper"
	desc = "I can't fall asleep unless I'm nude and in bed. I cannot sleep while wearing equipment. (Unremovable clothing and certain accessories are allowed.)"

/datum/charflaw/nude_sleeper/on_mob_creation(mob/user)
	..()
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		ADD_TRAIT(H, TRAIT_NUDE_SLEEPER, TRAIT_GENERIC)

/datum/charflaw/nude_sleeper/on_removal(mob/user)
	..()
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		REMOVE_TRAIT(H, TRAIT_NUDE_SLEEPER, TRAIT_GENERIC)

/datum/charflaw/loose_armor
	name = "Loose Straps"
	desc = "My armor never seems to fit quite right. It has a nasty habit of exploding off my body when under inordinate stress."

/datum/charflaw/loose_armor/on_mob_creation(mob/user)
	..()
	if(!ishuman(user))
		return
	var/mob/living/carbon/human/H = user
	ADD_TRAIT(H, TRAIT_LOOSE_STRAPS, TRAIT_GENERIC)

/datum/charflaw/loose_armor/on_removal(mob/user)
	..()
	if(!ishuman(user))
		return
	var/mob/living/carbon/human/H = user
	REMOVE_TRAIT(H, TRAIT_LOOSE_STRAPS, TRAIT_GENERIC)

/datum/charflaw/unintelligible
	name = "Unintelligible"
	desc = "I cannot speak the common tongue!"
	point_value = 2
	incompatible_vices = list(/datum/charflaw/mute)

/datum/charflaw/unintelligible/on_mob_creation(mob/user)
	var/mob/living/carbon/human/recipient = user
	addtimer(CALLBACK(src, PROC_REF(unintelligible_apply), recipient), 5 SECONDS)

/datum/charflaw/unintelligible/proc/unintelligible_apply(mob/living/carbon/human/user)
	if(user.advsetup)
		addtimer(CALLBACK(src, PROC_REF(unintelligible_apply), user), 5 SECONDS)
		return
	user.remove_language(/datum/language/common, source = LANGUAGE_SOURCE_ALL)
	user.adjust_skillrank(/datum/skill/misc/reading, -6, TRUE)

/datum/charflaw/greedy
	name = "Greedy"
	desc = "I can't get enough of mammons, I need more and more! I've also become good at knowing how much things are worth"
	var/last_checked_mammons = 0
	var/required_mammons = 0
	var/next_mammon_increase = 0
	var/last_passed_check = 0
	var/first_tick = FALSE
	var/extra_increment_value = 0

/datum/charflaw/greedy/on_mob_creation(mob/user)
	next_mammon_increase = world.time + rand(15 MINUTES, 25 MINUTES)
	last_passed_check = world.time
	ADD_TRAIT(user, TRAIT_SEEPRICES_SHITTY, "[type]")

/datum/charflaw/greedy/flaw_on_life(mob/user)
	if(!first_tick)
		determine_starting_mammons(user)
		first_tick = TRUE
		return
	if(world.time >= next_mammon_increase)
		mammon_increase(user)
	mammon_check(user)

/datum/charflaw/greedy/proc/determine_starting_mammons(mob/living/carbon/human/user)
	var/starting_mammons = get_mammons_in_atom(user)
	required_mammons = round(starting_mammons * 0.7)
	extra_increment_value = round(starting_mammons * 0.15)

/datum/charflaw/greedy/proc/mammon_increase(mob/living/carbon/human/user)
	if(last_passed_check + (50 MINUTES) < world.time) //If we spend a REALLY long time without being able to satisfy, then pity downgrade
		required_mammons -= rand(10, 20)
		to_chat(user, span_blue("Maybe a little less mammons is enough..."))
	else
		required_mammons += rand(25, 35) + extra_increment_value
	required_mammons = min(required_mammons, 250) //Cap at 250 coins maximum
	next_mammon_increase = world.time + rand(35 MINUTES, 40 MINUTES)
	var/current_mammons = get_mammons_in_atom(user)
	if(current_mammons >= required_mammons)
		to_chat(user, span_blue("I'm quite happy with the amount of mammons I have..."))
	else
		to_chat(user, span_boldwarning("I need more mammons, what I have is not enough..."))

	last_checked_mammons = current_mammons

/datum/charflaw/greedy/proc/mammon_check(mob/living/carbon/human/user)
	var/new_mammon_amount = get_mammons_in_atom(user)
	var/ascending = (new_mammon_amount > last_checked_mammons)

	var/do_update_msg = TRUE
	if(new_mammon_amount >= required_mammons)
		// Feel better
		if(user.has_stress_event(/datum/stressevent/vice/greedy))
			to_chat(user, span_blue("[new_mammon_amount] mammons... That's more like it.."))
		user.remove_stress(/datum/stressevent/vice/greedy)
		user.remove_status_effect(/datum/status_effect/debuff/addiction/greedy)
		last_passed_check = world.time
		do_update_msg = FALSE
	else
		// Feel bad
		user.add_stress(/datum/stressevent/vice/greedy)
		user.apply_status_effect(/datum/status_effect/debuff/addiction/greedy)

	if(new_mammon_amount == last_checked_mammons)
		do_update_msg = FALSE

	if(do_update_msg)
		if(ascending)
			to_chat(user, span_warning("Only [new_mammon_amount] mammons.. I need more..."))
		else
			to_chat(user, span_boldwarning("No! My precious mammons..."))

	last_checked_mammons = new_mammon_amount

/datum/status_effect/debuff/addiction/greedy
	id = "addiction_greedy"
	alert_type = /atom/movable/screen/alert/status_effect/debuff/addiction/greedy
	effectedstats = list(STATKEY_WIL = -1, STATKEY_LCK = -1)

/atom/movable/screen/alert/status_effect/debuff/addiction/greedy
	name = "Greed"
	desc = "My coinpurse doesn't jingle. Why even lyve?"
	icon_state = "greedy"

/datum/charflaw/narcoleptic
	name = "Narcoleptic"
	desc = "I get drowsy during the day and tend to fall asleep suddenly, but I can sleep easier if I want to, and moon dust can help me stay awake."
	point_value = 2
	incompatible_vices = list(/datum/charflaw/sleepless)
	var/last_unconsciousness = 0
	var/next_sleep = 0
	var/concious_timer = (10 MINUTES)
	var/do_sleep = FALSE
	var/pain_pity_charges = 3
	var/drugged_up = FALSE

/datum/charflaw/narcoleptic/on_mob_creation(mob/user)
	ADD_TRAIT(user, TRAIT_FASTSLEEP, "[type]")
	reset_timer()

/datum/charflaw/narcoleptic/proc/reset_timer()
	do_sleep = FALSE
	last_unconsciousness = world.time
	concious_timer = rand(7 MINUTES, 15 MINUTES)
	pain_pity_charges = rand(2,4)

/datum/charflaw/narcoleptic/flaw_on_life(mob/living/carbon/human/user)
	if(user.stat != CONSCIOUS)
		reset_timer()
		return
	if(do_sleep)
		if(next_sleep <= world.time)
			var/pain = user.get_complex_pain()
			if(pain >= 40 && pain_pity_charges > 0)
				pain_pity_charges--
				concious_timer = rand(1 MINUTES, 2 MINUTES)
				to_chat(user, span_warning("The pain keeps me awake..."))
			else
				if(prob(40) || drugged_up)
					drugged_up = FALSE
					concious_timer = rand(4 MINUTES, 6 MINUTES)
					to_chat(user, span_info("The feeling has passed."))
				else
					concious_timer = rand(7 MINUTES, 15 MINUTES)
					to_chat(user, span_boldwarning("I can't keep my eyes open any longer..."))
					user.Sleeping(rand(30 SECONDS, 50 SECONDS))
					user.visible_message(span_warning("[user] suddenly collapses!"))
			do_sleep = FALSE
			last_unconsciousness = world.time
	else
		// Been conscious for ~10 minutes (whatever is the conscious timer)
		if(last_unconsciousness + concious_timer < world.time)
			drugged_up = FALSE
			to_chat(user, span_blue("I'm getting drowsy..."))
			user.emote("yawn", forced = TRUE)
			next_sleep = world.time + rand(7 SECONDS, 11 SECONDS)
			do_sleep = TRUE

/proc/narcolepsy_drug_up(mob/living/living)
	var/datum/charflaw/narcoleptic/narco = living.get_flaw(/datum/charflaw/narcoleptic)
	if(!narco)
		return
	narco.drugged_up = TRUE

/proc/get_mammons_in_atom(atom/movable/movable)
	var/static/list/coins_types = typecacheof(/obj/item/roguecoin)
	var/mammons = 0
	if(coins_types[movable.type])
		var/obj/item/roguecoin/coin = movable
		mammons += coin.quantity * coin.sellprice
	for(var/atom/movable/content in movable.contents)
		mammons += get_mammons_in_atom(content)
	return mammons

/datum/charflaw/sleepless
	name = "Insomnia"
	desc = "I do not sleep. I cannot sleep. I've tried everything."
	point_value = 2
	incompatible_vices = list(/datum/charflaw/narcoleptic)

/datum/charflaw/sleepless/on_mob_creation(mob/user)
	ADD_TRAIT(user, TRAIT_NOSLEEP, TRAIT_GENERIC)

/datum/charflaw/sleepless/on_removal(mob/user)
	..()
	REMOVE_TRAIT(user, TRAIT_NOSLEEP, TRAIT_GENERIC)

/datum/charflaw/mute
	name = "Mute"
	desc = "I was born without the ability to speak."
	point_value = 2
	incompatible_vices = list(/datum/charflaw/unintelligible)

/datum/charflaw/mute/on_mob_creation(mob/user)
	ADD_TRAIT(user, TRAIT_PERMAMUTE, TRAIT_GENERIC)

/datum/charflaw/mute/on_removal(mob/user)
	..()
	REMOVE_TRAIT(user, TRAIT_PERMAMUTE, TRAIT_GENERIC)

/datum/charflaw/critweakness
	name = "Critical Weakness"
	desc = "My body is as fragile as an eggshell. A critical strike is like to end me then and there."
	point_value = 2

/datum/charflaw/critweakness/on_mob_creation(mob/user)
	ADD_TRAIT(user, TRAIT_CRITICAL_WEAKNESS, TRAIT_GENERIC)

/datum/charflaw/critweakness/on_removal(mob/user)
	..()
	REMOVE_TRAIT(user, TRAIT_CRITICAL_WEAKNESS, TRAIT_GENERIC)

/datum/charflaw/virgin
	name = "Virgin"
	desc = "Dark forces lust after my purity!"

/datum/charflaw/virgin/apply_post_equipment(mob/user)
	var/mob/living/carbon/human/H = user
	to_chat(user, "You're a virgin!")
	H.virginity = TRUE
	H.purity = TRUE

/datum/charflaw/silverweakness
	name = "Silver Weakness"
	desc = "I'm sensitive to silver — it burns and injures me more than it should."

/datum/charflaw/silverweakness/on_mob_creation(mob/user)
	ADD_TRAIT(user, TRAIT_SILVER_WEAK, TRAIT_GENERIC)

/datum/charflaw/silverweakness/on_removal(mob/user)
	..()
	REMOVE_TRAIT(user, TRAIT_SILVER_WEAK, TRAIT_GENERIC)

/datum/charflaw/leprosy
	name = "Leper"
	desc = "I am cursed with leprosy! Too poor to afford treatment, my skin now lays violated by lesions, my extremities are numb, and my presence disturbs even the most stalwart men."
	point_value = 2

/datum/charflaw/leprosy/apply_post_equipment(mob/user)
	var/mob/living/carbon/human/H = user
	to_chat(user, "I am afflicted. I am outcast and weak. I am a pox on this world.")
	ADD_TRAIT(user, TRAIT_LEPROSY, TRAIT_GENERIC)
	H.change_stat(STATKEY_STR, -1)
	H.change_stat(STATKEY_INT, -1)
	H.change_stat(STATKEY_PER, -1)
	H.change_stat(STATKEY_CON, -1)
	H.change_stat(STATKEY_WIL, -1)
	H.change_stat(STATKEY_SPD, -1)
	H.change_stat(STATKEY_LCK, -1)

/datum/charflaw/mind_broken
	name = "Asundered Mind"
	desc = "My mind is asundered, whether it was by my own means or an unfortunate accident. Nothing seems real to me..."
	point_value = 2

/datum/charflaw/mind_broken/apply_post_equipment(mob/living/carbon/human/insane_fool)
	insane_fool.hallucination = INFINITY
	ADD_TRAIT(insane_fool, TRAIT_PSYCHOSIS, TRAIT_GENERIC)

/datum/charflaw/marked_by_baotha
	name = "Marked by Baotha"
	desc = "Whether through intentionally seeking out heretical ritualists or against my will, I have been marked by Baotha. I am branded visibly on my groin and am able to be impregnated regardless of physical states that would usually prevent this. I will need to sate my new urges often to avoid stress..."

/datum/charflaw/marked_by_baotha/on_mob_creation(mob/user)

	var/mutable_appearance/marking_overlay = mutable_appearance('icons/roguetown/misc/baotha_marking.dmi', "marking_[user.gender == "male" ? "m" : "f"]", -BODY_LAYER)
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		if(isdwarf(H) || isgoblinp(H) || iskobold(H) || iscritter(H))
			if(H.gender == MALE)
				marking_overlay.pixel_y -= 5
			else
				marking_overlay.pixel_y -= 3
	user.add_overlay(marking_overlay)

	// A bodyless spawn(40) sat here. DM binds the next single statement as the spawn body,
	// so the boon has always landed 4 seconds after the marking, not with it.
	addtimer(CALLBACK(src, PROC_REF(grant_fertility_boon), user), 40)

	var/obj/item/organ/vagina/vagina = user.getorganslot(ORGAN_SLOT_VAGINA)
	if(vagina && !vagina.fertility)
		vagina.fertility = TRUE
	var/obj/item/organ/tail/manticore/tail = get_manticore_tail(user)
	if(tail)
		tail.fertility = TRUE

	if(ishuman(user))
		var/mob/living/carbon/human/H = user

		// Add the adjusted Nymphomaniac addiction flaw
		if(!HAS_TRAIT(H, TRAIT_DEPRAVED))
			var/datum/charflaw/addiction/baothamarked/L = new
			H.vices += L
			L.on_mob_creation(H)

/datum/charflaw/marked_by_baotha/proc/grant_fertility_boon(mob/user)
	if(QDELETED(user))
		return
	ADD_TRAIT(user, TRAIT_BAOTHA_FERTILITY_BOON, TRAIT_GENERIC)

/datum/charflaw/hemophage
	name = "Hemophage"
	desc = "By an unknown zizonic curse, blood is the only thing to keep me alive. Normal sources of nutrition and hydration will make me ill. <br>\
	<small>Any element of a virtue that modifies eating will be canceled out by Hemophage.</small>"
	point_value = 2

/datum/charflaw/hemophage/on_mob_creation(mob/living/carbon/human/vamp_wannabe)
	ADD_TRAIT(vamp_wannabe, TRAIT_HEMOPHAGE, TRAIT_GENERIC)
	ADD_TRAIT(vamp_wannabe, TRAIT_VAMPBITE, TRAIT_GENERIC)

/datum/charflaw/hemophage/on_removal(mob/user)
	..()
	REMOVE_TRAIT(user, TRAIT_HEMOPHAGE, TRAIT_GENERIC)
	REMOVE_TRAIT(user, TRAIT_VAMPBITE, TRAIT_GENERIC)

/datum/charflaw/weak
	name = "Feeble-bodied"
	desc = "Limp-wristed and ineffectual, I am not as physically strong as most. <br>\
	<small>-4 to Strength.</small>"

/datum/charflaw/weak/apply_post_equipment(mob/user)
	var/mob/living/carbon/human/H = user
	to_chat(user, "You are weaker than most")
	H.change_stat(STATKEY_STR, -4)

/datum/charflaw/frail
	name = "Frail"
	desc = "Prone to bruising as well as coughs and sneezes, I am more easily injured than most. <br>\
	<small>-4 to Constitution.</small>"

/datum/charflaw/frail/apply_post_equipment(mob/user)
	var/mob/living/carbon/human/H = user
	to_chat(user, "You are more vulnerable than most")
	H.change_stat(STATKEY_CON, -4)

/datum/charflaw/slow
	name = "Doddering"
	desc = "Slow and Steady, you say to yourself. Perhaps a torn ankle, or perhaps it is simply your nature. You are slower than most. <br>\
	<small>-4 to Speed.</small>"

/datum/charflaw/slow/apply_post_equipment(mob/user)
	var/mob/living/carbon/human/H = user
	to_chat(user, "You are slower than most")
	H.change_stat(STATKEY_SPD, -4)

/datum/charflaw/dull
	name = "Nimrodded"
	desc = "Everyone keeps saying fancy words around you but you've never been able to figure out why... You are less intellectual than most. <br>\
	<small>- 4 to Intellect.</small>"

/datum/charflaw/dull/apply_post_equipment(mob/user)
	var/mob/living/carbon/human/H = user
	to_chat(user, "You are duller than most")
	H.change_stat(STATKEY_INT, -4)

/datum/charflaw/unlucky
	name = "Unlucky"
	desc = "Perhaps it is the glass mirror you cracked, or the black cat that follows you, or a curse of the gods. You just feel... off. <br>\
	<small>-4 to Luck.</small>"

/datum/charflaw/unlucky/apply_post_equipment(mob/user)
	var/mob/living/carbon/human/H = user
	to_chat(user, "You are unluckier than most")
	H.change_stat(STATKEY_LCK, -4)

// bank_accounts here are integer balances keyed by mob (not
// /datum/fund), so the debt is deducted directly, bypassing give_money_account's fine path on
// purpose (personal debt to an NPC creditor, not a Crown fine: no fine caps, and the money
// leaves the realm instead of minting back into the Crown's Purse). Bounty goes through the
// descriptor-based add_bounty_noface().
/datum/charflaw/indebted
	name = "Indebted"
	desc = "Whether by divorce, gambling debts, or wages due, I must pay a sum from my nervelock every dae. Not doing this will bring about great stress and potentially a bounty."
	var/minimum = 30
	var/relative = 0.2
	var/interval = 30 MINUTES
	var/next_alimony
	var/is_active = FALSE
	var/bounty_added = FALSE

/datum/charflaw/indebted/apply_post_equipment(mob/living/carbon/human/alimony)
	addtimer(CALLBACK(src, PROC_REF(setup_self), alimony), 5 SECONDS)

/datum/charflaw/indebted/proc/setup_self(mob/living/carbon/human/user)
	if(!user?.mind)
		return
	if(!SStreasury.has_account(user))
		SStreasury.create_bank_account(user, minimum)
	is_active = TRUE
	next_alimony = world.time + interval

/datum/charflaw/indebted/flaw_on_life(mob/user)
	. = ..()
	if(!is_active)
		return
	if(world.time <= next_alimony)
		return
	// Undeath cancels mortal obligations. A vampiric servant has no nervelock account to speak of
	// and the repeated fine attempts spam error notes every life tick.
	if(user?.mind?.has_antag_datum(/datum/antagonist/vampire))
		is_active = FALSE
		return
	calculate_childsupport(user)

/datum/charflaw/indebted/proc/calculate_childsupport(mob/deadbeat)
	// Always reschedule first, regardless of outcome, so a broke debtor doesn't re-enter every
	// life tick and spam.
	next_alimony = world.time + interval
	if(!SStreasury.has_account(deadbeat))
		return
	var/bankamt = SStreasury.get_balance(deadbeat)
	var/alimony = minimum
	if(bankamt > minimum)
		if((bankamt * relative) > minimum)
			alimony = round(bankamt * relative)
		SStreasury.bank_accounts[deadbeat] -= alimony
		send_ooc_note("<b>NERVELOCK:</b> [alimony]m was taken in debts owed.", name = deadbeat.real_name)
	else
		if(bankamt > 0)
			SStreasury.bank_accounts[deadbeat] = 0
			send_ooc_note("<b>NERVELOCK:</b> [bankamt]m was taken in defaulted debts.", name = deadbeat.real_name)
		deadbeat.add_stress(/datum/stressevent/debt)
		if(!bounty_added)
			if(ishuman(deadbeat))
				var/mob/living/carbon/human/H = deadbeat
				var/list/d_list = H.get_mob_descriptors()
				var/height = build_coalesce_description_nofluff(d_list, H, list(MOB_DESCRIPTOR_SLOT_HEIGHT), "%DESC1%")
				var/body = build_coalesce_description_nofluff(d_list, H, list(MOB_DESCRIPTOR_SLOT_BODY), "%DESC1%")
				var/voice = build_coalesce_description_nofluff(d_list, H, list(MOB_DESCRIPTOR_SLOT_VOICE), "%DESC1%")
				add_bounty_noface(H.real_name, H.dna.species, H.gender, height, body, voice, rand(100, 200), FALSE, "Failure to pay outstanding debts.", "The Justiciary of [SSmapping.map_adjustment.realm_name]")
			bounty_added = TRUE
