/client/proc/queen_announcement()
	set category = "Admin.Special"
	set name = "Queen's Announcement"
	set desc = "Send a realm-wide announcement in the Queen's name."

	if(!check_rights(R_ADMIN))
		return

	var/text = input(src, "What does the Queen say?", "Queen's Announcement") as message|null
	if(!text || !length(trim(text)))
		return

	var/title = pick("The Queen Decrees", "Queen Alexia Decrees", "The Queen Announces", "Queen Alexia Announces")

	for(var/mob/M in GLOB.player_list)
		if(M.can_hear())
			to_chat(M, "<span style='font-size: 85%'><i>A voice echoes throughout the lands of Ferentia</i></span>")

	priority_announce(trim(text), "<span style='color: #d4af37'>[title]</span>", 'sound/misc/queen_decree.ogg')

	log_admin("[key_name(usr)] sent a Queen's announcement ([title]): [text]")
	message_admins("[key_name_admin(usr)] sent a Queen's announcement ([title]).")
