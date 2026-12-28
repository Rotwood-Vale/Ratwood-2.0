// categories
GLOBAL_LIST_INIT(pref_categories, list(
	"Character Settings" = /datum/preferences/proc/page_character_settings,
))

// skips char preview update on these options 2 avoid topic lag
GLOBAL_LIST_INIT(no_preview_prefs, list("category", "combat_music", "dnr", "familiar_prefs", "gnoll_prefs"))

GLOBAL_LIST_INIT(pref_columns, list(
	list("Character Settings"),
))

/datum/preferences
	var/list/open_categories = list("Character Settings")
	var/scroll_pos = 0

/datum/preferences/proc/yes_no(value)
	if(value)
		return "Yes"
	return "No"

/datum/preferences/proc/pref_link(label, preference, task = "input", byond_link = FALSE)
	var/href = "[byond_link ? "byond://" : ""]?_src_=prefs;preference=[preference]"
	if(task)
		href += ";task=[task]"
	return "<a href='[href]'>[label]</a>"

/datum/preferences/proc/pref_item(label, value)
	return "<b>[label]:</b> [value]"

/datum/preferences/proc/pref_line(list/items)
	return "<div class='r'>[items.Join("<br>")]</div>"

// da categories get built here
/datum/preferences/proc/get_character_page(mob/user)
	var/html = {"<style>
		body { font-size: 14px; }
		table { table-layout: fixed; }
		td { word-wrap: break-word; }
		.r { line-height: 1.5; font-size: 14px; margin: 2px 0; }
		.lab { font-weight: bold; color: #c9a96e; margin: 4px 0 1px 2px; }
		.lab a { background: none; border-color: transparent; padding: 0; color: #c9a96e; }
		.cbox { border: 1px solid #7b5353; background: #00000033; padding: 3px 6px; margin: 0 0 6px 0; }
		.cbox a { background: none; border-color: transparent; padding: 0; margin: 0 8px 0 0; }
		</style>
		<script>
		function stamp(e) {
			e = e || window.event;
			var t = e.target || e.srcElement;
			while(t && t.tagName != 'A')
				t = t.parentNode;
			if(!t || !t.href || t.href.indexOf('_src_=prefs') == -1)
				return;
			var y = window.pageYOffset || document.documentElement.scrollTop || document.body.scrollTop || 0;
			t.href = t.href.replace(/;scroll=\[0-9.\]*/, '') + ';scroll=' + y;
		}
		document.onmousedown = stamp;
		document.onclick = stamp;
		var saved = parseInt(window.name);
		var target = isNaN(saved) ? [scroll_pos] : saved;
		var tracking = false;
		function restore() { window.scrollTo(0, target); }
		function track() {
			if(tracking)
				window.name = String(window.pageYOffset || document.documentElement.scrollTop || document.body.scrollTop || 0);
		}
		window.onscroll = track;
		window.onload = function() {
			restore();
			setTimeout(restore, 50);
			setTimeout(restore, 200);
			setTimeout(function() { tracking = true; track(); }, 300);
		};
		</script>[get_top_html(user)]<table width='100%'><tr>"}
	for(var/list/column in GLOB.pref_columns)
		if(column == GLOB.pref_columns[1])
			html += "<td width='37%' valign='top'>"
		else
			html += "<td width='38%' valign='top'>"
		for(var/category in column)
			var/page = call(src, GLOB.pref_categories[category])(user)
			var/arrow = "+"
			if(category in open_categories)
				arrow = "-"
				page = "<div class='cbox'>[page]</div>"
			else
				page = ""
			html += "<div class='lab'><a href='?_src_=prefs;preference=category;name=[url_encode(category)]'>[arrow] [category]</a></div>[page]"
		html += "</td>"
		if(column == GLOB.pref_columns[1])
			html += "<td width='25%'></td>"
	return "[html]</tr></table><script>restore();</script>"

/datum/preferences/proc/get_top_html(mob/user)
	var/html = "<center>"
	html += "[pref_link("Change Character", "changeslot", "")] | [pref_link("Class Selection", "job", "menu")] | [pref_link("Villain Selection", "antag", "menu")] | [pref_link("Identity, Origin, Traits, Body, Features, Voice, Relationships, Loadout, Flavor Text & Misc", "open_character", "")] | [pref_link("Keybinds", "open_keybinds", "")] | [pref_link("Settings", "open_settings", "")]<br>"
	html += get_preview_html()
	html += "</center><hr>"
	return html

/datum/preferences/proc/get_preview_html()
	var/html = ""
	var/datum/job/highest_pref
	for(var/job in job_preferences)
		if(job_preferences[job] > highest_pref)
			highest_pref = SSjob.GetJob(job)
	if(!isnull(highest_pref) && !istype(highest_pref, /datum/job/roguetown/jester))
		var/subclass_name = "None"
		if(preview_subclass)
			subclass_name = preview_subclass.name
		html += "Subclass Preview: [pref_link(subclass_name, "subclassoutfit")]"
	else
		preview_subclass = null
	return html

/datum/preferences/proc/page_character_settings(mob/user)
	var/html = pref_line(list(pref_item("Unrevivable", pref_link(yes_no(dnr_pref), "dnr"))))
	html += pref_line(list(pref_item("Combat Music", pref_link(combat_music.shortname || combat_music.name || "INVALID", "combat_music"))))
	html += pref_line(list(pref_item("Familiar Preferences", pref_link("Change", "familiar_prefs")), pref_item("Gnoll Preferences", pref_link("Change", "gnoll_prefs"))))
	return html
