/// Picker entry that lets the writer name a recipient not on the list.
#define MESSENGER_BIRD_ELSEWHERE "Elsewhere (name the recipient)"
/// Longest custom recipient a writer may name.
#define MESSENGER_BIRD_RECIPIENT_LENGTH 100

/// Fixed destinations every messenger bird can reach. Keys are shown in the picker, values are how the bird is told where to go.
GLOBAL_LIST_INIT(messenger_bird_destinations, list(
	"My family" = "their family",
	"The Crown of Ferentia" = "Queen Alexia's court at Kingsfield",
	"The Archbishop of the Holy See" = "the Archbishop of the Holy See in Grenzelhoft",
	"The Grand Inquisitor" = "the Grand Inquisitor in Otava",
	"The Holy Ecclesial" = "the Holy Ecclesial of the Four Ascendants",
	"The Merchant Guild" = "the Merchant Guild",
	"The Court of Grenzelhoft" = "the court of Grenzelhoft",
	"The Court of Otava" = "the court of Otava",
	"The Zybantine Empire" = "the court of the Zybantine Empire",
	"The Czwarteki Commonwealth" = "the lords of the Czwarteki Commonwealth",
	"Hammerhold" = "the halls of Hammerhold",
	"The Gronn Steppes" = "the khans of the Gronn steppes",
	"Kazengun" = "the court of Kazengun",
	"Naledi" = "the courts of Naledi",
	"The Etruscan Isles" = "the merchant princes of the Etruscan Isles",
))

/obj/effect/proc_holder/spell/self/call_messenger_bird
	name = "Call Messenger Bird"
	desc = "Whistle for your messenger bird. Hand it a written letter and it will carry your words beyond the Vale. Whistle again to send it off. You must be able to see the sky."
	overlay_state = "zad"
	antimagic_allowed = TRUE
	recharge_time = 30 SECONDS
	/// The bird currently answering this whistle, if any.
	var/obj/item/reagent_containers/food/snacks/crow/messenger/owned_bird
	/// Set once the bird has died. There will never be another like them.
	var/bird_lost = FALSE

/obj/effect/proc_holder/spell/self/call_messenger_bird/Destroy()
	if(owned_bird)
		owned_bird.source_spell = null
		owned_bird = null
	return ..()

/obj/effect/proc_holder/spell/self/call_messenger_bird/cast(list/targets, mob/living/user = usr)
	. = ..()
	if(!isliving(user))
		revert_cast()
		return FALSE

	user.emote("attnwhistle", forced = TRUE)
	var/turf/user_turf = user.loc
	if(!istype(user_turf) || !user_turf.can_see_sky())
		to_chat(user, span_warning("I whistle, but feel like a fool as nothing happens. The bird cannot find me under a roof."))
		revert_cast()
		return FALSE

	if(owned_bird?.dead)
		bird_lost = TRUE
	if(bird_lost)
		to_chat(user, span_warning("I whistle, but nothing answers..."))
		user.add_stress(/datum/stressevent/dead_messenger_bird)
		return FALSE

	if(owned_bird)
		owned_bird.fly_away()
		return TRUE

	owned_bird = new(user_turf)
	owned_bird.source_spell = src
	owned_bird.bird_owner = WEAKREF(user)
	playsound(user, 'sound/vo/mobs/bird/birdfly.ogg', 100, TRUE, -1)
	user.put_in_hands(owned_bird)
	user.visible_message(span_notice("A messenger bird swoops down to [user]."), span_notice("My messenger bird swoops down to me. I can give it a written letter."))
	return TRUE

/obj/item/reagent_containers/food/snacks/crow/messenger
	name = "messenger bird"
	desc = "A small, clever bird kept by the well-born to carry letters beyond the Vale. A little pouch is tied to its leg."
	icon_state = "messenger"
	icon = 'icons/roguetown/mob/monster/messenger.dmi'
	/// The spell that called this bird, told when the bird leaves or dies.
	var/obj/effect/proc_holder/spell/self/call_messenger_bird/source_spell
	/// The mob that whistled for this bird. Only they can send letters with it.
	var/datum/weakref/bird_owner

/obj/item/reagent_containers/food/snacks/crow/messenger/Destroy()
	if(source_spell)
		if(dead)
			source_spell.bird_lost = TRUE
		source_spell.owned_bird = null
		source_spell = null
	bird_owner = null
	return ..()

/obj/item/reagent_containers/food/snacks/crow/messenger/attackby(obj/item/attacking_item, mob/user, params)
	if(dead || !istype(attacking_item, /obj/item/paper) || user != bird_owner?.resolve())
		return ..()
	send_letter(attacking_item, user)

/// Lets the owner pick a destination, then sends the letter to the admins and flies away.
/obj/item/reagent_containers/food/snacks/crow/messenger/proc/send_letter(obj/item/paper/letter, mob/user)
	if(!length(letter.info))
		to_chat(user, span_warning("The letter is blank!"))
		return

	var/destination = pick_destination(user)
	if(!destination)
		to_chat(user, span_notice("I decide not to send the bird anywhere."))
		return
	if(QDELETED(src) || QDELETED(letter) || dead || !user.Adjacent(src) || !user.is_holding(letter))
		return

	to_chat(user, span_notice("I tuck the letter into the bird's pouch and tell it to fly to [destination]."))
	letter.mailer = user.real_name
	letter.mailedto = destination
	log_game("LETTER SENT: from [key_name(user)] to [destination] by messenger bird:\n[STRIP_HTML_SIMPLE(replacetext(letter.info, "<br>", "\n"), MAX_MESSAGE_LEN)]")
	GLOB.fax_panel.register_player_letter(user.real_name, destination, letter.info, user.ckey, null, null, LETTER_COURIER_BIRD)
	GLOB.fax_panel.notify_kingsfield_mail(letter, user, destination, LETTER_COURIER_BIRD)
	qdel(letter)
	fly_away()

/// Asks the owner where the letter goes. Returns the recipient as a phrase, or null if they cancel.
/obj/item/reagent_containers/food/snacks/crow/messenger/proc/pick_destination(mob/user)
	var/list/choices = GLOB.messenger_bird_destinations.Copy()
	var/list/region_choices = list()
	for(var/region_id in GLOB.economic_regions)
		var/datum/economic_region/region = GLOB.economic_regions[region_id]
		var/region_label = region.subtitle ? "[region.name] ([region.subtitle])" : region.name
		region_choices[region_label] = region
		choices[region_label] = null
	choices[MESSENGER_BIRD_ELSEWHERE] = null

	var/choice = tgui_input_list(user, "Where should the bird fly?", "Messenger Bird", choices)
	if(!choice)
		return null

	if(choice == MESSENGER_BIRD_ELSEWHERE)
		var/custom_recipient = tgui_input_text(user, "Who should the bird find, and where?", "Messenger Bird", max_length = MESSENGER_BIRD_RECIPIENT_LENGTH)
		return reject_bad_text(custom_recipient, MESSENGER_BIRD_RECIPIENT_LENGTH)

	var/datum/economic_region/chosen_region = region_choices[choice]
	if(!chosen_region)
		return choices[choice]

	var/region_at_large = "Anyone in [chosen_region.name]"
	var/list/recipients = list(region_at_large) + chosen_region.order_celebrants
	var/recipient = tgui_input_list(user, chosen_region.description, "Write to [chosen_region.name]", recipients)
	if(!recipient)
		return null
	if(recipient == region_at_large)
		return chosen_region.name
	return "[recipient] in [chosen_region.name]"

/// Sends the bird off, freeing its spell to call it again later.
/obj/item/reagent_containers/food/snacks/crow/messenger/proc/fly_away()
	if(dead)
		return
	playsound(src, 'sound/vo/mobs/bird/birdfly.ogg', 100, TRUE, -1)
	visible_message(span_notice("The messenger bird flies away!"))
	qdel(src)

/datum/stressevent/dead_messenger_bird
	stressadd = 2
	desc = span_red("My messenger bird is gone. There will never be another like them.")
	timer = 10 MINUTES

#undef MESSENGER_BIRD_ELSEWHERE
#undef MESSENGER_BIRD_RECIPIENT_LENGTH
