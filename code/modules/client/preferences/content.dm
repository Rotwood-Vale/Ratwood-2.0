/// Opt-in content and what others may do to your character
/datum/preference_group/content
	category = "Content"
	name = "Content"
	icon = "heart"

/// Anthro noise emote sounds are muted
/datum/preference/toggle/mute_anthro_noises
	savefile_key = "mute_animal_emotes"
	default_value = FALSE
	inverted = TRUE
	group = /datum/preference_group/content
	name = "Anthro Noise Emotes"
	desc = "Play anthro noise emote sound effects."

/// Others may use the ERP panel on you
/datum/preference/toggle/sexable
	savefile_key = "sexable"
	default_value = FALSE
	group = /datum/preference_group/content
	name = "Enable ERP Panel Interactions"
	desc = "Allow others to use ERP panel interactions on you."

/// Hearts and screen overlays during ERP
/datum/preference/toggle/erp_visuals
	savefile_key = "erp_visuals"
	group = /datum/preference_group/content
	name = "Enable ERP Visual Effects"
	desc = "Enable visual effects like hearts and screen overlays during ERP."

/datum/preference/toggle/erp_visuals/apply_to_client(client/client, value)
	if(value)
		return
	var/mob/living/carbon/human/human_mob = client.mob
	if(istype(human_mob))
		human_mob.sexcon?.update_pink_screen()

/// Chastity devices and everything about them
/datum/preference/toggle/chastenable
	savefile_key = "chastenable"
	default_value = FALSE
	group = /datum/preference_group/content
	name = "Enable Chastity Content"
	desc = "Show and allow chastity-related content."

/datum/preference/toggle/chastenable/apply_to_client(client/client, value)
	if(!value)
		client.modular_handle_chastity_toggle_disable()

/// Only the device's own key can unlock it. Changing it asks the player first, see /client/proc/request_permanent_binding()
/datum/preference/toggle/chastity_hardmode
	savefile_key = "chastity_hardmode"
	default_value = FALSE
	group = /datum/preference_group/content
	name = "Enable Permanent Binding"
	desc = "Enable irreversible key-only chastity lock behavior."

/datum/preference/toggle/chastity_hardmode/change_from_ui(datum/preferences/prefs, value)
	if(!prefs.parent)
		return FALSE
	INVOKE_ASYNC(prefs.parent, TYPE_PROC_REF(/client, request_permanent_binding), !!value)
	return TRUE

/datum/preference/toggle/chastity_hardmode/apply_to_client(client/client, value)
	var/mob/living/carbon/human/human_mob = client.mob
	if(istype(human_mob))
		human_mob.chastity_device?.sync_generated_key_metadata(human_mob, value ? human_mob : null)

/// Extreme categories in the ERP panel
/datum/preference/toggle/extreme_erp
	savefile_key = "extreme_erp"
	default_value = FALSE
	group = /datum/preference_group/content
	name = "Enable Extreme ERP Content"
	desc = "Allow extreme ERP content categories."

/datum/preference/toggle/extreme_erp/apply_to_client(client/client, value)
	if(!value)
		client.modular_handle_extreme_erp_toggle_disable()

/// Edging in the ERP panel
/datum/preference/toggle/edging
	savefile_key = "edging"
	default_value = FALSE
	group = /datum/preference_group/content
	name = "Enable Edging Content"
	desc = "Allow edging-related ERP content."

/// Others may lay eggs inside you, and egg bellies show on examine
/datum/preference/toggle/oviposition
	savefile_key = "oviposition"
	default_value = FALSE
	group = /datum/preference_group/content
	name = "Enable Oviposition Content"
	desc = "Others can lay eggs inside you! Also allows you to see egg-bellies."

/// Free Use starts enabled
/datum/preference/toggle/free_use_default
	savefile_key = "free_use_default"
	default_value = FALSE
	group = /datum/preference_group/content
	name = "Toggle Free Use Default"
	desc = "Start with Free Use enabled by default. You can manually disable it at any point in the ERP panel."

/// Others may brand your face
/datum/preference/toggle/facial_brands
	savefile_key = "facial_brands"
	default_value = FALSE
	group = /datum/preference_group/content
	name = "Enable Facial Branding"
	desc = "Allow others to brand your face."

/// Others may brand your genitals and breasts
/datum/preference/toggle/sensitive_brands
	savefile_key = "sensitive_brands"
	default_value = FALSE
	group = /datum/preference_group/content
	name = "Enable Sensitive Branding"
	desc = "Allow others to brand your genital & breast organs (if present)."

/// Pubic hair descriptors on examine
/datum/preference/toggle/pubes
	savefile_key = "pubes"
	default_value = FALSE
	group = /datum/preference_group/content
	name = "Enable Pubic Hair Descriptors"
	desc = "See pubic hair descriptors on examining someone with exposed pubic hair (if present)."

/// Armpit hair descriptors on examine
/datum/preference/toggle/pits
	savefile_key = "pits"
	default_value = FALSE
	group = /datum/preference_group/content
	name = "Enable Armpit Hair Descriptors"
	desc = "See armpit hair descriptors on examining someone with exposed underarms (if present)."

/// Descriptors coloured by arousal and hair colour
/datum/preference/toggle/descriptor_color
	savefile_key = "descriptor_color"
	default_value = FALSE
	group = /datum/preference_group/content
	name = "Enable Colored Descriptors"
	desc = "Color genital descriptors based on arousal and body hair descriptors based on hair color."

/// Others may put a cursed collar on you. Turning it off drops a worn one
/datum/preference/toggle/cursed_collarable
	savefile_key = "cursed_collarable"
	default_value = FALSE
	group = /datum/preference_group/content
	name = "Enable Cursed Collars"
	desc = "Allow others to equip a cursed collar on you."

/datum/preference/toggle/cursed_collarable/apply_to_client(client/client, value)
	if(value || !ishuman(client.mob))
		return
	var/mob/living/carbon/human/human_mob = client.mob
	var/obj/item/clothing/neck/roguetown/cursed_collar/collar = human_mob.wear_neck
	if(istype(collar))
		collar.dropped(human_mob)

/// Others may milk you
/datum/preference/toggle/milkable
	savefile_key = "milkable"
	default_value = FALSE
	group = /datum/preference_group/content
	name = "Enable Breast Milking"
	desc = "Allow other players to milk your breasts if lactating. You can still milk yourself when disabled. Only applies to clicking chest with a reagent container, NOT lactation during sex actions."

/// Manticore tail flavour messages and tail maw descriptions
/datum/preference/toggle/manticore_tail_messages
	savefile_key = "manticore_tail_messages"
	default_value = FALSE
	group = /datum/preference_group/content
	name = "Tailmaws"
	desc = "Show flavor messages from your manticore tail when moving or during intimate actions, and see tail maw descriptions when examining others."

/**
 * Asks the player to confirm a change of Permanent Binding, then makes it.
 *
 * Enabling needs the player to accept its terms. Disabling needs them to type the Prayer of Foolish Repentance by hand.
 */
/client/proc/request_permanent_binding(enable)
	if(!prefs || prefs.read_preference(/datum/preference/toggle/chastity_hardmode) == enable)
		return
	if(enable)
		var/confirm = alert(src,
			"PERMANENT CHASTITY BINDING:\n\n\
			• Only the device's unique key can unlock it\n\
			• Keys can be lost, stolen, or destroyed forever\n\
			• Divine intervention will not free you\n\
			• Lockpicks and tools will fail\n\
			• Even the Duke's master key holds no power\n\
			• Physical removal is impossible\n\
			• You will remain bound until the key releases you\n\n\
			Do you accept these terms of permanent binding?",
			"Permanent Chastity Binding",
			"I accept the binding",
			"I refuse")
		if(confirm != "I accept the binding")
			to_chat(src, span_notice("You decline the permanent binding."))
			return
		if(!prefs)
			return
		prefs.write_preference(/datum/preference/toggle/chastity_hardmode, TRUE)
		to_chat(src, span_boldwarning("You have accepted the terms of PERMANENT BINDING. Only keys shall grant freedom."))
		log_game("[key_name(src)] enabled permanent chastity binding.")
		message_admins("[key_name_admin(src)] enabled permanent chastity binding.")
		return
	// Disabling requires the humiliation prayer
	to_chat(src, span_notice("To disable permanent binding, you must recite the Prayer of Foolish Repentance to Eora."))
	var/sacred_prayer = "Dear Eora, I embraced this binding in foolish haste because I'm a dullard and I'm sorry, so so so sorry for being such a stupid stupid stupid person and I'm begging you please please please free my loins."
	var/encoded_sacred_prayer = html_encode(sacred_prayer)
	var/prayer_prompt = "Recite the Prayer of Foolish Repentance EXACTLY as written:\n\n\"[sacred_prayer]\"\n\n(You must type this yourself - copying is forbidden by divine law)"
	// multiline=TRUE so the wrapping textarea is readable; bigmodal=TRUE for a large window that shows the full prompt.
	// disable_paste=TRUE enforces hand-typing; max_length locks out anything longer than the prayer itself.
	var/prayer_attempt = tgui_input_text(src, prayer_prompt, "Prayer of Foolish Repentance", default = "", max_length = length(encoded_sacred_prayer), multiline = TRUE, encode = TRUE, ui_state = GLOB.tgui_always_state, bigmodal = TRUE, disable_paste = TRUE)
	if(!prayer_attempt)
		to_chat(src, span_warning("Eora does not hear your silence."))
		return
	// tgui_input_text() html-encodes player input, so compare against the prayer normalized the same way.
	if(prayer_attempt != encoded_sacred_prayer)
		to_chat(src, span_warning("Eora rejects your imperfect prayer. You must recite it EXACTLY as written."))
		to_chat(src, span_notice("You wrote: \"[prayer_attempt]\""))
		to_chat(src, span_notice("Required: \"[sacred_prayer]\""))
		log_game("[key_name(src)] failed the humiliation prayer (incorrect text).")
		return
	if(!prefs)
		return
	// They did it! The humiliation is complete
	prefs.write_preference(/datum/preference/toggle/chastity_hardmode, FALSE)
	to_chat(src, span_boldnotice("Eora hears your pathetic plea and takes pity upon you. The permanent binding is lifted."))
	to_chat(src, span_notice("You have revoked the permanent binding. Mortal means may now test the lock once more."))
	log_game("[key_name(src)] disabled permanent chastity binding via humiliation prayer.")
	message_admins("[key_name_admin(src)] disabled permanent chastity binding by reciting the humiliation prayer.")
