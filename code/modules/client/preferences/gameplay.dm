/// Automation, chat notices and interface behaviour
/datum/preference_group/gameplay
	category = "Gameplay"
	name = "Gameplay"
	icon = "gamepad"

/// Keep eating or feeding until stopped
/datum/preference/toggle/autoconsume
	savefile_key = "autoconsume"
	default_value = FALSE
	group = /datum/preference_group/gameplay
	name = "AutoConsume"
	desc = "Repeat consume/feed interactions automatically."

/// Keep drinking blood from a grabbed limb
/datum/preference/toggle/autoblooddrink
	savefile_key = "autoblooddrink"
	default_value = FALSE
	group = /datum/preference_group/gameplay
	name = "Auto Blood Drinking"
	desc = "Automatically repeat blood drinking."

/// Keep chopping a tree after the first swing
/datum/preference/toggle/autowoodcut
	savefile_key = "autowoodcut"
	group = /datum/preference_group/gameplay
	name = "AutoWoodcut"
	desc = "Automatically continue chopping a tree after the first swing."

/// Keep mining a rock wall after the first swing
/datum/preference/toggle/autopicking
	savefile_key = "autopicking"
	group = /datum/preference_group/gameplay
	name = "AutoPicking"
	desc = "Automatically continue mining after clicking or bumping a rock wall with a pickaxe in hand."

/// Roll details in chat
/datum/preference/toggle/showrolls
	savefile_key = "showrolls"
	group = /datum/preference_group/gameplay
	name = "Show Rolls"
	desc = "Show combat and check roll details in chat."

/// The strip menu opens in combat mode. Was the CMODE_STRIPPING bit of toggles
/datum/preference/toggle/cmode_stripping
	savefile_key = "cmode_stripping"
	default_value = FALSE
	group = /datum/preference_group/gameplay
	name = "Combat Mode Stripping"
	desc = "Allow opening strip menu while in combat mode."

/// Noise verbs your body cannot use are hidden
/datum/preference/toggle/hide_unavailable_emotes
	savefile_key = "hide_unavailable_emotes"
	default_value = FALSE
	group = /datum/preference_group/gameplay
	name = "Hide Unavailable Noises"
	desc = "Hide anatomy-specific noise verbs your current body cannot use."

/datum/preference/toggle/hide_unavailable_emotes/apply_to_client(client/client, value)
	if(ishuman(client.mob))
		var/mob/living/carbon/human/human_mob = client.mob
		human_mob.update_tongue_noise_verbs()

/// Vocal bark sounds of speech. Was saved in each character slot
/datum/preference/toggle/hear_barks
	savefile_key = "hear_barks"
	group = /datum/preference_group/gameplay
	name = "Hear Vocal Barks"
	desc = "Enable hearing vocal bark sounds."

/// Chat notices when compliance mode changes
/datum/preference/toggle/compliance_notifs
	savefile_key = "compliance_notifs"
	group = /datum/preference_group/gameplay
	name = "Compliance Notifications"
	desc = "Show chat notices when compliance mode changes."

/// Chat notices when a skill reaches its XP cap
/datum/preference/toggle/skillcap_notifs
	savefile_key = "skillcap_notifs"
	group = /datum/preference_group/gameplay
	name = "Skillcap Notifications"
	desc = "Notify when a skill reaches its XP cap."

/// Speech is not punctuated automatically
/datum/preference/toggle/no_autopunctuate
	savefile_key = "no_autopunctuate"
	default_value = FALSE
	group = /datum/preference_group/gameplay
	name = "Disable Autopunctuation"
	desc = "Prevent automatic punctuation in your chat messages."

/// Deadchat messages. Was the CHAT_DSAY bit of chat_toggles
/datum/preference/toggle/deadchat
	savefile_key = "deadchat"
	group = /datum/preference_group/gameplay
	name = "Show Deadchat"
	desc = "Receive deadchat messages."

/// The old crafting menu instead of the tgui one. Was a client var that reset every connection
/datum/preference/toggle/legacycraft
	savefile_key = "legacycraft"
	default_value = FALSE
	group = /datum/preference_group/gameplay
	name = "Enable Legacy Craft"
	desc = "Use legacy crafting UI/behavior."

/// Notices of new roleplay ads. Was the ROLEPLAY_ADS bit of toggles
/datum/preference/toggle/roleplay_ads
	savefile_key = "roleplay_ads"
	group = /datum/preference_group/gameplay
	name = "Receive Roleplay Ads"
	desc = "Receive notifications for new roleplay ads."

/// The voting window opens when a vote is called. Was never saved
/datum/preference/toggle/voting_popup
	savefile_key = "voting_popup"
	group = /datum/preference_group/gameplay
	name = "Enable Voting UI Popup"
	desc = "Allow a popup of the voting-ui."

/// Ghosts cannot orbit the player or see what they say and do, see has_ghost_protection()
/datum/preference/toggle/ghost_protection
	savefile_key = "ghost_protection"
	default_value = FALSE
	group = /datum/preference_group/gameplay
	name = "Ghost Protection"
	desc = "Stop ghosts from orbiting you and from seeing what you say and do. Admins are not affected."
