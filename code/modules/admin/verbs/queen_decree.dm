GLOBAL_LIST_EMPTY(queen_decrees)

/client/proc/queen_announcement()
	set category = "Admin.Special"
	set name = "Queen's Announcement"
	set desc = "Send a realm-wide announcement in the Queen's name."

	if(!check_rights(R_ADMIN))
		return

	var/text = input(src, "What does the Queen say?", "Queen's Announcement") as message|null
	if(!text || !length(trim(text)))
		return

	var/title = pick("The Queen Announces", "Queen Alexia Announces")

	for(var/mob/M in GLOB.player_list)
		if(M.can_hear())
			to_chat(M, "<span style='font-size: 85%'><i>A voice echoes throughout the lands of Ferentia</i></span>")

	priority_announce(trim(text), "<span style='color: #d4af37'>[title]</span>", 'sound/misc/queen_decree.ogg')

	log_admin("[key_name(usr)] sent a Queen's announcement ([title]): [text]")
	message_admins("[key_name_admin(usr)] sent a Queen's announcement ([title]).")

/client/proc/queen_decree()
	set category = "Admin.Special"
	set name = "Queen's Decree"
	set desc = "Add, remove or purge the Queen's decrees"

	if(!check_rights(R_ADMIN))
		return

	var/action = input(usr, "What would you like to do?", "Queen's Decree") as null|anything in list("Add Decree", "Remove Decree", "Purge Decrees")
	if(!action)
		return

	if(action == "Add Decree")
		var/decree = input(usr, "The new decree:", "Queen's Decree") as null|text
		decree = html_encode(trim(decree))
		if(!decree || !check_rights(R_ADMIN))
			return
		make_queen_decree(decree)
		log_admin("Queen's decree declared by [key_name(usr)]: [decree]")
		message_admins("[key_name_admin(usr)] declared a Queen's decree: [decree]")
		return

	if(!length(GLOB.queen_decrees))
		to_chat(usr, "<span class='warning'>The Queen has no decrees.</span>")
		return

	if(action == "Remove Decree")
		var/list/choices = list()
		for(var/i in 1 to length(GLOB.queen_decrees))
			choices["[i]. [GLOB.queen_decrees[i]]"] = i
		var/choice = input(usr, "Which decree?", "Queen's Decree") as null|anything in choices
		if(!choice || !check_rights(R_ADMIN))
			return
		remove_queen_decree(choices[choice])
		log_admin("Queen's decree abolished by [key_name(usr)]: [choice]")
		message_admins("[key_name_admin(usr)] abolished a Queen's decree: [choice]")
		return

	if(alert(usr, "Purge all of the Queen's decrees?", "Queen's Decree", "Yes", "No") != "Yes" || !check_rights(R_ADMIN))
		return
	purge_queen_decrees()
	log_admin("Queen's decrees purged by [key_name(usr)]")
	message_admins("[key_name_admin(usr)] purged the Queen's decrees.")

/proc/make_queen_decree(raw_message)
	GLOB.queen_decrees += raw_message
	queen_decree_announce("[length(GLOB.queen_decrees)]. [raw_message]", pick("The Queen Decrees", "Queen Alexia Decrees"))

/proc/remove_queen_decree(decree_index)
	if(decree_index > length(GLOB.queen_decrees))
		return
	var/decree_text = GLOB.queen_decrees[decree_index]
	GLOB.queen_decrees.Cut(decree_index, decree_index + 1)
	queen_decree_announce("[decree_index]. [decree_text]", "A Queen's Decree is Abolished")

/proc/purge_queen_decrees()
	GLOB.queen_decrees = list()
	queen_decree_announce("All of the Queen's decrees have been purged!", "The Queen's Decrees are Purged")

/proc/queen_decree_announce(message, heading)
	for(var/mob/M in GLOB.player_list)
		if(M.can_hear())
			to_chat(M, "<span style='font-size: 85%'><i>A voice echoes throughout the lands of Ferentia</i></span>")
	priority_announce(message, "<span style='color: #d4af37'>[heading]</span>", 'sound/misc/queen_decree.ogg')
