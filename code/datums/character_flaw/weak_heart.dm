// Stress at which symptoms start at lower fatigue
#define WEAK_HEART_STRESS_THRESHOLD 15

/datum/charflaw/weak_heart
	name = "Weak Heart"
	desc = "My heart labors where others' hearts race. If I'm pushed too hard, or become frightened too much, it falters."
	point_value = 2
	var/next_chest_pain = 0
	var/next_faint = 0
	var/next_climax_strain = 0

/datum/charflaw/weak_heart/on_mob_creation(mob/user)
	ADD_TRAIT(user, TRAIT_WEAK_HEART, TRAIT_GENERIC)

/datum/charflaw/weak_heart/on_removal(mob/user)
	..()
	REMOVE_TRAIT(user, TRAIT_WEAK_HEART, TRAIT_GENERIC)

// Bodies without a beating heart can't take this vice
/datum/charflaw/weak_heart/fits_preferences(datum/preferences/prefs)
	if(prefs.pref_species.construct)
		return FALSE
	return !(NOBLOOD in prefs.pref_species.species_traits)

/datum/charflaw/weak_heart/flaw_on_life(mob/living/carbon/human/user)
	if(user.stat != CONSCIOUS || !user.max_stamina)
		return
	if(!user.can_heartattack())
		return
	var/fatigue_ratio = user.stamina / user.max_stamina
	var/stressed = user.get_stress_amount() >= WEAK_HEART_STRESS_THRESHOLD
	var/pain_threshold = stressed ? 0.35 : 0.5
	var/faint_threshold = stressed ? 0.6 : 0.75

	if(fatigue_ratio >= faint_threshold && world.time >= next_faint && prob(10))
		faint(user)
		return
	if(fatigue_ratio >= pain_threshold && world.time >= next_chest_pain && prob(20))
		chest_pain(user)

/datum/charflaw/weak_heart/proc/chest_pain(mob/living/carbon/human/user)
	next_chest_pain = world.time + 20 SECONDS
	var/list/pain_messages = list(
		"My chest tightens like a fist.",
		"My heart flutters and stumbles.",
		"A dull ache spreads behind my ribs.",
		"I can't catch my breath.",
	)
	to_chat(user, span_warning(pick(pain_messages)))
	user.playsound_local(null, 'sound/health/fastbeat.ogg', 40, FALSE)
	user.blur_eyes(2)
	user.Slowdown(10)
	if(!HAS_TRAIT(user, TRAIT_NOBREATH))
		user.emote("pant", forced = TRUE)

// Climax hits a weak heart hard: a burst of fatigue and a flare of chest pain
// Has its own cooldown so rapid climaxes don't stack it
/datum/charflaw/weak_heart/proc/climax_strain(mob/living/carbon/human/user)
	if(user.stat != CONSCIOUS || !user.can_heartattack())
		return
	if(world.time < next_climax_strain)
		return
	next_climax_strain = world.time + 2 MINUTES
	user.stamina_add(user.max_stamina * 0.15)
	to_chat(user, span_warning("My heart pounds far harder than it should..."))
	chest_pain(user)

/datum/charflaw/weak_heart/proc/faint(mob/living/carbon/human/user)
	next_faint = world.time + 60 SECONDS
	next_chest_pain = world.time + 20 SECONDS
	user.visible_message(span_danger("[user] clutches [user.p_their()] chest and crumples!"), \
		span_userdanger("My heart stutters. The world goes dark..."))
	user.flash_fullscreen("blackflash")
	user.stop_attack()
	user.Knockdown(2 SECONDS)
	user.Unconscious(2 SECONDS)
	user.add_stress(/datum/stressevent/weak_heart_faint)

// Replaces the exhaustion heart attack while mid FUCK: a longer blackout instead of death
/datum/charflaw/weak_heart/proc/pass_out(mob/living/carbon/human/user)
	next_faint = world.time + 60 SECONDS
	next_chest_pain = world.time + 20 SECONDS
	user.visible_message(span_danger("[user] gasps, clutches [user.p_their()] chest, and goes limp!"), \
		span_userdanger("My heart can't keep up. Everything fades..."))
	user.flash_fullscreen("blackflash")
	user.stop_attack()
	user.Unconscious(15 SECONDS)
	user.add_stress(/datum/stressevent/weak_heart_faint)

#undef WEAK_HEART_STRESS_THRESHOLD
