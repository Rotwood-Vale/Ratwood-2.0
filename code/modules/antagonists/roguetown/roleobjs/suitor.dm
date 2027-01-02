/datum/antagonist/suitor
	name = "Suitor"
	increase_votepwr = FALSE
	/// Shown to the suitor on spawn
	var/greet_text = "I've been sent here with a purpose. I must secure a marriage with the local duke in order to bolster my house's relations with the realm, by any means necessary."
	/// Shown to the suitor if they marry the ruler
	var/win_text = "I've successfully married into the throne and secured an alliance for my house!"
	/// Shown to the suitor if they dont
	var/lose_text = "I've failed to secure a marriage into the throne of the realm! My house will be disappointed!"
	/// End of the world message, after "X successfully married Y"
	var/win_announcement = "and secured an alliance with the realm for their house!"
	/// Objective this suitor gets
	var/objective_type = /datum/objective/marry
	/// Triumphs for marrying the ruler
	var/win_triumphs = 3

/datum/antagonist/suitor/romantic
	greet_text = "No house sent me, and no treaty hangs on this. I love the Grand Duke, and I must win their hand honestly, before someone who only wants the crown does."
	win_text = "I've married the one I love! Let the others keep their treaties!"
	lose_text = "I've failed to win the heart I came for. I will love them all the same."
	win_announcement = "for no reason but true love!"

/datum/antagonist/suitor/widowed
	greet_text = "I have buried three spouses, and I am done with mourning. I must marry the Grand Duke, and this time I mean to keep them alive."
	win_text = "I've married the Grand Duke, and nobody has died! Not yet, at least!"
	lose_text = "I've failed to win the Grand Duke. Perhaps it is safer for them this way."
	win_announcement = "and the realm wishes them better luck than the last three!"

/datum/antagonist/suitor/runaway
	greet_text = "I fled one wedding, and only a grander one will keep me safe. I must marry the Grand Duke before my family drags me home."
	win_text = "I've married the Grand Duke! Let my family try to drag me home now!"
	lose_text = "I've failed to marry the Grand Duke. I had best be gone before the riders find me."
	win_announcement = "and is safely out of their family's reach!"

/// The Proxy's employer, played by whoever answers the poll
/datum/antagonist/suitor/employer
	greet_text = "My Proxy has won me a signed betrothal contract, and I have come at last to be wed. I have no idea what they told the court about me. I must see the Grand Duke honor that contract, whatever their face does when I walk in."
	win_text = "They took one look at me and married me anyway! I must give my Proxy a raise!"
	lose_text = "The contract was signed, and still there was no wedding. I blame the portrait."
	win_announcement = "exactly as the contract promised, and more or less as advertised!"
	win_triumphs = 5

/datum/antagonist/suitor/get_antag_cap_weight()
	return 0

/datum/antagonist/suitor/on_gain()
	if(!(locate(/datum/objective/marry) in objectives))
		var/datum/objective/marry/marry_objective = new objective_type
		marry_objective.owner = owner
		objectives += marry_objective
		if(!owner.active)
			addtimer(CALLBACK(src, PROC_REF(greet)), 5 SECONDS)
		else
			greet()
		return
//	ADD_TRAIT(owner.current, TRAIT_ANTAG, TRAIT_GENERIC)
	return ..()

/datum/antagonist/suitor/on_removal()
	return ..()

/datum/antagonist/suitor/greet()
	to_chat(owner.current, span_userdanger(greet_text))
	owner.announce_objectives()
	..()

/datum/antagonist/suitor/roundend_report()
	var/traitorwin = TRUE
	var/count = 0
	var/mob/living/carbon/human/marriagepartner = owner.current
	marriagepartner = marriagepartner.marriedto

	if(objectives.len)//If the traitor had no objectives, don't need to process this.
		for(var/datum/objective/objective in objectives)
			objective.update_explanation_text()
			if(!objective.check_completion())
				traitorwin = FALSE
			count++

	if(!count)
		count = 1

	if(traitorwin)
		owner.adjust_triumphs(win_triumphs)
		to_chat(owner.current, span_greentext(win_text))
		to_chat(world, span_greentext("[owner.current.real_name] successfully married [marriagepartner] [win_announcement]"))
		if(owner?.current)
			owner.current.playsound_local(get_turf(owner.current), 'sound/misc/triumph.ogg', 100, FALSE, pressure_affected = FALSE)
	else
		to_chat(owner.current, span_redtext(lose_text))
		to_chat(world, span_redtext("[owner.current.real_name] failed to secure a marriage with the throne!"))
		if(owner?.current)
			owner.current.playsound_local(get_turf(owner.current), 'sound/misc/fail.ogg', 100, FALSE, pressure_affected = FALSE)

/datum/antagonist/suitor/proxy
	greet_text = "I court the Grand Duke on behalf of my employer, and I carry the contract that will bind them. I need only a signature. An heir's would serve as well, if I can see them crowned. I could marry the Grand Duke myself, of course, but that would be a betrayal, and a poorer prize."
	win_text = "The contract is signed and sealed! My employer will be overjoyed, and I shall be paid!"
	lose_text = "I've failed to bring home the match I was sent for. I dread the letter I must write to my employer."
	objective_type = /datum/objective/marry/proxy
	/// Shown to the Proxy if the ruler married their employer
	var/upheld_text = "The Grand Duke met my employer and married them anyway! I am the finest matchmaker in Grimoria!"
	/// Shown to the Proxy if they married the ruler themselves
	var/betrayal_text = "I was sent to win the Grand Duke for another, and I kept them for myself. I will not be writing home."
	/// If word was already sent to the employer
	var/employer_called = FALSE
	/// If the pity triumphs were already paid
	var/pity_paid = FALSE

/datum/antagonist/suitor/proxy/on_gain()
	. = ..()
	var/datum/objective/marry/proxy/betrothal = locate() in objectives
	if(!betrothal || !owner.current)
		return
	var/obj/item/paper/scroll/betrothal_contract/contract = new(owner.current)
	contract.proxy_ref = WEAKREF(owner.current)
	betrothal.contract_ref = WEAKREF(contract)
	for(var/slot in list(SLOT_BACK_R, SLOT_BACK_L))
		var/obj/item/satchel = owner.current.get_item_by_slot(slot)
		if(satchel && SEND_SIGNAL(satchel, COMSIG_TRY_STORAGE_INSERT, contract, null, TRUE, TRUE))
			return
	// No bag or no room
	owner.current.put_in_hands(contract)

/// Polls for somebody to arrive as the employer. Pays the pity triumphs if nobody does.
/datum/antagonist/suitor/proxy/proc/call_employer(mob/living/carbon/human/signer)
	if(employer_called)
		return
	employer_called = TRUE
	var/proxy_name = owner.current?.real_name || owner.name
	var/signer_name = signer.real_name
	to_chat(owner.current, span_notice("The contract is signed. I send word to my employer at once."))
	var/list/candidates = pollGhostCandidates("[proxy_name] has talked [signer_name] into signing a betrothal contract with an absent suitor! Will you arrive as that suitor? You need not resemble anything they promised. (You will join as a Suitor, with your currently selected character.)", "Suitor", poll_time = 30 SECONDS, poll_height = 220)
	if(QDELETED(src) || SSticker.current_state != GAME_STATE_PLAYING)
		return
	for(var/mob/candidate as anything in shuffle(candidates))
		var/datum/mind/employer = send_employer(candidate)
		if(!employer)
			continue
		var/datum/objective/marry/proxy/betrothal = locate() in objectives
		betrothal?.employer = employer
		to_chat(employer.current, span_boldnotice("My Proxy is [proxy_name], and the contract was signed by [signer_name]."))
		to_chat(owner.current, span_boldnotice("My employer, [employer.current.real_name], is on the road and will be here shortly! I do hope they resemble what I described."))
		return
	pity_paid = TRUE
	to_chat(owner.current, span_boldnotice("A letter comes back. My employer is delayed, and will arrive another week. They enclose a little something for my trouble."))
	owner.adjust_triumphs(2)

/// Spawns a candidate as the employer. Returns their mind, or null if they couldnt join.
/datum/antagonist/suitor/proxy/proc/send_employer(mob/candidate)
	var/client/player = candidate?.client
	if(!player || player.ckey == ckey(owner.key) || SSticker.late_join_disabled)
		return
	if(!isnewplayer(candidate))
		candidate.returntolobby()
	var/mob/dead/new_player/arrival = player?.mob
	if(!istype(arrival) || !arrival.mind)
		return
	var/datum/job/suitor_job = SSjob.GetJob("Suitor")
	suitor_job.total_positions++
	var/error = arrival.IsJobUnavailable("Suitor")
	if(error != JOB_AVAILABLE)
		suitor_job.total_positions--
		to_chat(arrival, span_warning("[get_job_unavailable_error_message(error, "Suitor")]"))
		return
	// Has to be on the mind before class selection, it's what hides the Proxy class
	var/datum/mind/arrival_mind = arrival.mind
	arrival_mind.add_antag_datum(/datum/antagonist/suitor/employer)
	arrival.AttemptLateSpawn("Suitor")
	if(ishuman(arrival_mind.current))
		return arrival_mind
	arrival_mind.remove_antag_datum(/datum/antagonist/suitor/employer)
	suitor_job.total_positions--

/datum/antagonist/suitor/proxy/roundend_report()
	var/mob/living/carbon/human/proxy = owner.current
	var/mob/living/carbon/human/ruler = SSticker.rulermob
	var/proxy_name = proxy?.real_name || owner.name
	var/end_sound = 'sound/misc/triumph.ogg'
	var/datum/objective/marry/proxy/betrothal = locate() in objectives
	if(betrothal?.employer_wed())
		owner.adjust_triumphs(5)
		to_chat(proxy, span_greentext(upheld_text))
		to_chat(world, span_greentext("[proxy_name] promised [ruler.real_name] a spouse sight unseen, and the contract was upheld at the altar!"))
	else if(betrothal?.check_completion())
		if(!pity_paid)
			owner.adjust_triumphs(2)
		to_chat(proxy, span_greentext(win_text))
		to_chat(world, span_greentext("[proxy_name] secured [ruler.real_name]'s hand in marriage on behalf of an absent suitor!"))
	else if(istype(proxy) && istype(ruler) && proxy.marriedto == ruler.real_name)
		owner.adjust_triumphs(1)
		to_chat(proxy, span_greentext(betrayal_text))
		to_chat(world, span_greentext("[proxy_name] was sent to court [ruler.real_name] for another, and married them instead! Somewhere, a jilted suitor weeps!"))
	else
		end_sound = 'sound/misc/fail.ogg'
		to_chat(proxy, span_redtext(lose_text))
		to_chat(world, span_redtext("[proxy_name] failed to secure a betrothal for their employer!"))
	proxy?.playsound_local(get_turf(proxy), end_sound, 100, FALSE, pressure_affected = FALSE)
