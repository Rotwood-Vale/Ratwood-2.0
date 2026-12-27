/// The skin's browser control tooltips are drawn in
#define TOOLTIP_CONTROL "mainwindow.tooltip"

/// One client's examine tooltip, shown after hovering over a carried or stored item for a while. tooltip.html places it
/datum/tooltip
	/// The client this tooltip is shown to
	var/client/owner
	/// The item the tooltip is waiting for or describes
	var/obj/item/target
	/// The timer that shows the tooltip once Examine Tooltip Delay has passed
	var/show_timer

/datum/tooltip/New(client/owner)
	. = ..()
	src.owner = owner
	owner << browse(file2text('code/modules/tooltip/tooltip.html'), "window=[TOOLTIP_CONTROL]")

/datum/tooltip/Destroy(force)
	hide()
	owner = null
	return ..()

/// Shows an item's tooltip after the player's delay, if they have tooltips on. params are those of MouseEntered()
/datum/tooltip/proc/queue(obj/item/item, params)
	hide()
	if(!owner.prefs?.read_preference(/datum/preference/toggle/examine_tooltips))
		return
	target = item
	RegisterSignal(item, list(COMSIG_MOVABLE_MOVED, COMSIG_QDELETING), PROC_REF(on_target_gone))
	var/delay = owner.prefs.read_preference(/datum/preference/numeric/examine_tooltip_delay) * (1 SECONDS / 1000)
	show_timer = addtimer(CALLBACK(src, PROC_REF(show), params), delay, TIMER_STOPPABLE)

/// Sends the target's name and hover examine text to the tooltip
/datum/tooltip/proc/show(params)
	show_timer = null
	var/mob/user = owner?.mob
	if(!user || !target)
		return
	var/html = "<h1>[html_encode(html_decode("[target]"))]</h1>[target.get_hover_examine_html(user, target.loc == user)]"
	var/list/view_size = getviewsize(owner.view)
	owner << output(list2params(list(html, params, view_size[1], view_size[2])), "[TOOLTIP_CONTROL]:showTooltip")

/// Hides the tooltip, or stops it from showing if it is still waiting
/datum/tooltip/proc/hide()
	if(!target)
		return
	UnregisterSignal(target, list(COMSIG_MOVABLE_MOVED, COMSIG_QDELETING))
	target = null
	if(show_timer)
		deltimer(show_timer)
		show_timer = null
	else if(owner)
		winshow(owner, TOOLTIP_CONTROL, FALSE)

/// Hides the tooltip when its item is moved or deleted under the cursor, which does not call MouseExited()
/datum/tooltip/proc/on_target_gone(datum/source)
	SIGNAL_HANDLER
	hide()

#undef TOOLTIP_CONTROL
