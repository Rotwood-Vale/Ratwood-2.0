
/mob/living/simple_animal/Topic(href, href_list)
	. = ..()
	if(href_list["inspect_animal"] && (isobserver(usr) || usr.canUseTopic(src, BE_CLOSE, NO_DEXTERITY)))
		var/list/msg = list()
		if(length(simple_wounds))
			msg += "<B>Wounds:</B>"
			for(var/datum/wound/wound as anything in simple_wounds)
				msg += wound.get_visible_name(usr)

		if(length(simple_embedded_objects))
			msg += "<B>Embedded objects:</B>"
			for(var/obj/item/embedded as anything in simple_embedded_objects)
				msg += "<a href='?src=[REF(src)];embedded_object=[REF(embedded)]'>[embedded.name]</a>"

		to_chat(usr, span_info("[msg.Join("\n")]"))

	if(href_list["embedded_object"] && usr.canUseTopic(src, BE_CLOSE, NO_DEXTERITY))
		var/obj/item/I = locate(href_list["embedded_object"]) in simple_embedded_objects
		if(QDELETED(I) || !simple_remove_embedded_object(I))
			return
		usr.put_in_hands(I)
		playsound(loc, 'sound/foley/flesh_rem.ogg', 100, TRUE, -2)
		if(usr == src)
			usr.visible_message(span_notice("[usr] rips [I] out of [usr.p_them()]self!"), span_notice("I remove [I] from myself."))
		else
			usr.visible_message(span_notice("[usr] rips [I] out of [src]!"), span_notice("I rip [I] from [src]."))

/mob/living/simple_animal/pet/familiar/Topic(href, href_list)
	. = ..()
	if(href_list["task"] == "view_fam_headshot")
		var/datum/preferences/prefs = client?.prefs
		if(!ismob(usr) || !prefs)
			return
		var/mob/user = usr
		var/list/dat = list()
		dat += "<div align='center'><font size = 5; font color = '#dddddd'><b>[html_encode(prefs.read_preference(/datum/preference/text/name/familiar))]</b></font></div>"

		// Add species name below the title, centered
		var/specie_type = GLOB.familiar_display_names[prefs.read_preference(/datum/preference/familiar_type)]
		dat += "<div align='center'><font size=4 color='#bbbbbb'>[specie_type]</font></div>"

		// Add pronouns below species name
		var/datum/preference/choiced/pronouns_entry = GLOB.preference_entries[/datum/preference/choiced/form_pronouns/familiar]
		dat += "<div align='center'><font size=3 color='#bbbbbb'>[pronouns_entry.get_choice_name(prefs.read_preference(pronouns_entry.type))]</font></div>"

		var/headshot = prefs.read_preference(/datum/preference/text/profile/familiar_link/headshot)
		if(valid_headshot_link(null, headshot, TRUE))
			dat += ("<div align='center'><img src='[headshot]' width='325px' height='325px'></div>")
		var/flavor_text = prefs.read_preference(/datum/preference/text/profile/long/flavor_text/familiar)
		if(flavor_text)
			dat += "<div align='left'>[parsemarkdown_basic(html_encode(flavor_text), hyperlink = TRUE)]</div>"
		var/ooc_notes = prefs.read_preference(/datum/preference/text/profile/long/ooc_notes/familiar)
		if(ooc_notes)
			dat += "<br>"
			dat += "<div align='center'><b>OOC notes</b></div>"
			dat += "<div align='left'>[parsemarkdown_basic(html_encode(ooc_notes), hyperlink = TRUE)]</div>"
		var/datum/preference/text/profile/familiar_link/extra/extra_entry = GLOB.preference_entries[/datum/preference/text/profile/familiar_link/extra]
		dat += extra_entry.get_html(prefs.read_preference(extra_entry.type))
		var/datum/browser/popup = new(user, "[src]", nwidth = 600, nheight = 800)
		popup.set_content(dat.Join())
		popup.open(FALSE)
		return
