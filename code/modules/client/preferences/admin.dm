/// Sounds and notices about what admins need to react to
/datum/preference_group/admin_alerts
	category = "Admin"
	name = "Alerts"
	icon = "bell"

/// Extra messages only admins get
/datum/preference_group/admin_chat
	category = "Admin"
	name = "Chat"
	icon = "comments"

/// The stat panel, combo HUD and admin ghosting
/datum/preference_group/admin_interface
	category = "Admin"
	name = "Interface"
	icon = "desktop"

/// When admin powers are dropped automatically
/datum/preference_group/admin_deadmin
	category = "Admin"
	name = "Deadmin While Playing"
	icon = "user-shield"

/// A toggle only admins can see and change, including those who are deadminned
/datum/preference/toggle/admin
	abstract_type = /datum/preference/toggle/admin
	/// R_* rights an admin needs for this setting to do anything. The windows hide it from other ranks
	var/required_rights = NONE

/datum/preference/toggle/admin/is_accessible(datum/preferences/prefs)
	return prefs.has_admin_rights(required_rights)

/// Returns whether the player is an admin with these R_* rights, deadminned or not
/datum/preferences/proc/has_admin_rights(rights = NONE)
	var/ckey = parent?.ckey
	if(!ckey)
		return FALSE
	var/datum/admins/admin_datum = GLOB.admin_datums[ckey] || GLOB.deadmins[ckey]
	return !!admin_datum?.check_for_rights(rights)

/// A sound for new adminhelps and admin PMs. Was the SOUND_ADMINHELP bit of toggles
/datum/preference/toggle/admin/adminhelp_sound
	savefile_key = "sound_adminhelp"
	group = /datum/preference_group/admin_alerts
	name = "Adminhelp Sound"
	desc = "Play a sound when an adminhelp or a reply to an admin PM arrives."

/// A sound for prayers. Was the SOUND_PRAYERS bit of toggles
/datum/preference/toggle/admin/prayer_sound
	savefile_key = "sound_prayers"
	group = /datum/preference_group/admin_alerts
	name = "Prayer Sound"
	desc = "Play a sound when a prayer arrives. Only heard while Prayers are shown."

/// A sound for player deaths. Was the SOUND_DEATH_ALARM bit of toggles
/datum/preference/toggle/admin/death_alarm
	savefile_key = "sound_death_alarm"
	required_rights = R_ADMIN
	group = /datum/preference_group/admin_alerts
	name = "Death Alarm"
	desc = "Play a sound when a death appears in the admin log."

/// Other admins are told when this admin logs in. Was the ANNOUNCE_LOGIN bit of toggles
/datum/preference/toggle/admin/announce_login
	savefile_key = "announce_login"
	default_value = FALSE
	group = /datum/preference_group/admin_alerts
	name = "Announce Login"
	desc = "Tell other admins when you log in."

/datum/preference/toggle/admin/announce_login/is_accessible(datum/preferences/prefs)
	return ..() && CONFIG_GET(flag/announce_admin_login)

/// Prayers appear in chat. Was the CHAT_PRAYER bit of chat_toggles
/datum/preference/toggle/admin/prayers
	savefile_key = "show_prayers"
	group = /datum/preference_group/admin_chat
	name = "Prayers"
	desc = "Show prayers and voices in chat."

/// LOOC from anywhere on the map. Was the CHAT_ADMINLOOC bit of admin_chat_toggles
/datum/preference/toggle/admin/global_looc
	savefile_key = "global_looc"
	group = /datum/preference_group/admin_chat
	name = "Global LOOC"
	desc = "Show LOOC from everywhere, with who sent it, instead of only around you."

/// Lobby OOC while playing or observing
/datum/preference/toggle/admin/lobby_ooc
	savefile_key = "admin_lobby_ooc"
	group = /datum/preference_group/admin_chat
	name = "Lobby OOC"
	desc = "Show lobby OOC messages while you are not in the lobby."

/// Dead chat for admins who are not ghosts. The deadchat setting still turns it off everywhere
/datum/preference/toggle/admin/dsay
	savefile_key = "admin_dsay"
	group = /datum/preference_group/admin_chat
	name = "DSAY"
	desc = "Show dead chat while you are not a ghost. Show Deadchat under Gameplay turns it off for ghosts too."

/// Notices of admin spawned items. Was the CHAT_ADMINSPAWN bit of admin_chat_toggles
/datum/preference/toggle/admin/spawn_logs
	savefile_key = "spawn_logs"
	required_rights = R_ADMIN
	group = /datum/preference_group/admin_chat
	name = "Spawn Logs"
	desc = "Show what other admins spawn."

/// Speech and whispers from any distance, for admin ghosts only. See /client/proc/hears_all(). Was the CHAT_GHOSTEARS and CHAT_GHOSTWHISPER bits of chat_toggles
/datum/preference/toggle/admin/hear_all
	savefile_key = "hear_all"
	default_value = FALSE
	group = /datum/preference_group/admin_chat
	name = "Hear All"
	desc = "Hear all speech and whispers from any distance while you are an admin ghost."

/// Returns whether this client hears speech from any distance
/client/proc/hears_all()
	return holder && istype(mob, /mob/dead/observer/admin) && prefs.read_preference(/datum/preference/toggle/admin/hear_all)

/// Text colour of this admin's asay messages, darkened to stay readable
/datum/preference/color/asay
	savefile_key = "asaycolor"
	default_value = "#cc3700"
	group = /datum/preference_group/admin_chat
	name = "Asay Color"
	desc = "Color of your admin chat messages. Bright colors are darkened."

/datum/preference/color/asay/deserialize(input)
	. = ..()
	if(is_valid(.))
		return LOWER_TEXT(sanitize_ooccolor(.))

/datum/preference/color/asay/is_accessible(datum/preferences/prefs)
	return CONFIG_GET(flag/allow_admin_asaycolor) && prefs.has_admin_rights()

/// Each admin verb section gets its own stat panel tab. Was the ADMIN_SPLIT_TABS bit of admin_chat_toggles. SSstatpanels applies it
/datum/preference/toggle/admin/split_tabs
	savefile_key = "split_admin_tabs"
	default_value = FALSE
	group = /datum/preference_group/admin_interface
	name = "Split Admin Tabs"
	desc = "Give each section of admin verbs its own tab instead of sharing the Admin tab."

/// The MC tab updates on every stat panel tick. Was the ADMIN_FAST_MC_REFRESH bit of admin_chat_toggles
/datum/preference/toggle/admin/fast_mc_refresh
	savefile_key = "fast_mc_refresh"
	required_rights = R_DEBUG
	default_value = FALSE
	group = /datum/preference_group/admin_interface
	name = "Fast MC Refresh"
	desc = "Refresh the MC tab every 0.4 seconds instead of every 2 seconds."

/// The combo HUD removes darkness. Was the COMBOHUD_LIGHTING bit of toggles
/datum/preference/toggle/admin/combohud_lighting
	savefile_key = "combohud_lighting"
	required_rights = R_ADMIN
	default_value = FALSE
	group = /datum/preference_group/admin_interface
	name = "Full-bright Combo HUD"
	desc = "See in the dark while the combo HUD is on."

/// Admin ghosting hides the body left behind
/datum/preference/toggle/admin/aghost_invisible
	savefile_key = "aghost_invisible"
	default_value = FALSE
	group = /datum/preference_group/admin_interface
	name = "Hide Body on Aghost"
	desc = "Turn your mob invisible when you admin ghost out of it."

/// Deadmin on every spawn. Was the DEADMIN_ALWAYS bit of toggles
/datum/preference/toggle/admin/deadmin_always
	savefile_key = "deadmin_always"
	default_value = FALSE
	group = /datum/preference_group/admin_deadmin
	name = "Always"
	desc = "Drop your admin powers whenever you play."

/datum/preference/toggle/admin/deadmin_always/is_accessible(datum/preferences/prefs)
	return ..() && !CONFIG_GET(flag/auto_deadmin_players)

/// Deadmin when made an antagonist. Was the DEADMIN_ANTAGONIST bit of toggles
/datum/preference/toggle/admin/deadmin_antagonist
	savefile_key = "deadmin_antagonist"
	default_value = FALSE
	group = /datum/preference_group/admin_deadmin
	name = "As Antagonist"
	desc = "Drop your admin powers when you become an antagonist."
	overridden_by = /datum/preference/toggle/admin/deadmin_always
	override_note = "covered by Always"

/datum/preference/toggle/admin/deadmin_antagonist/is_accessible(datum/preferences/prefs)
	return ..() && !CONFIG_GET(flag/auto_deadmin_players) && !CONFIG_GET(flag/auto_deadmin_antagonists)
