// categories
GLOBAL_LIST_INIT(pref_categories, list(
	"Character Settings" = /datum/preferences/proc/page_character_settings,
))

// skips char preview update on these options 2 avoid topic lag
GLOBAL_LIST_INIT(no_preview_prefs, list("category", "flavortext", "nsfwflavortext", "ooc_notes", "erpprefs", "character_gallery", "rumour", "gossip", "rumour_preview", "ooc_extra", "change_title", "change_artist", "ooc_preview", "formathelp", "combat_music", "dnr", "familiar_prefs", "gnoll_prefs"))

GLOBAL_LIST_INIT(pref_columns, list(
	list("Character Settings"),
	list("Flavor Text"),
))

/datum/preferences
	var/list/open_categories = list("Flavor Text")
	var/scroll_pos = 0
	/// Thumbnail HTML last sent to the Flavor Text section
	var/displayed_gallery_headshot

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
		[js_byjax]
		function syncFlavorTextToggle() {
			var toggle = document.getElementById('preferences_flavor_toggle');
			var content = document.getElementById('preferences_flavor_content');
			if(!toggle || !content)
				return;
			var open = !!content.firstElementChild;
			toggle.setAttribute('aria-expanded', open ? 'true' : 'false');
			toggle.innerHTML = (open ? '- ' : '+ ') + 'Flavor Text';
		}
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
			if(category == "Flavor Text")
				var/expanded = (category in open_categories)
				html += "<div class='lab'><a id='preferences_flavor_toggle' href='byond://?_src_=prefs;preference=category;name=[url_encode(category)]' aria-controls='preferences_flavor_content' aria-expanded='[expanded ? "true" : "false"]'>[expanded ? "-" : "+"] [category]</a></div>"
				html += "<div id='preferences_flavor_content'>[expanded ? page_flavor_text() : ""]</div>"
				continue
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
	html += "[pref_link("Change Character", "changeslot", "")] | [pref_link("Class Selection", "job", "menu")] | [pref_link("Villain Selection", "antag", "menu")] | [pref_link("Identity, Origin, Traits, Body, Features, Voice, Relationships, Loadout & Misc", "open_character", "")] | [pref_link("Keybinds", "open_keybinds", "")] | [pref_link("Settings", "open_settings", "")]<br>"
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

/datum/preferences/proc/flavor_text_label()
	if(length(flavortext) < MINIMUM_FLAVOR_TEXT)
		return "<font color='#802929'>Flavortext</font>"
	return "Flavortext"

/datum/preferences/proc/page_flavor_text()
	var/ooc_label = "OOC Notes"
	if(length(ooc_notes) < MINIMUM_OOC_NOTES)
		ooc_label = "<font color='#802929'>OOC Notes</font>"
	var/help = pref_link("(?)", "formathelp")
	var/html = pref_line(list(pref_item("Character Gallery", pref_link("Change", "character_gallery", byond_link = TRUE))))
	displayed_gallery_headshot = character_gallery_headshot_thumbnail()
	html += "<div id='preferences_gallery_headshot'>[displayed_gallery_headshot]</div>"
	html += pref_line(list(pref_item("<span id='preferences_flavortext_label'>[flavor_text_label()]</span>", "[help] [pref_link("Change", "flavortext", byond_link = TRUE)]")))
	html += pref_line(list(pref_item("NSFW Flavortext", "[help] [pref_link("Change", "nsfwflavortext", byond_link = TRUE)]")))
	html += pref_line(list(pref_item(ooc_label, "[help] [pref_link("Change", "ooc_notes")]")))
	html += pref_line(list(pref_item("ERP Preferences", "[help] [pref_link("Change", "erpprefs")]")))
	html += pref_line(list(pref_item("Rumours & Noble Gossip", help), "[pref_link("Set Rumours", "rumour")] [pref_link("Set Gossip", "gossip")] [pref_link("<i>Preview</i>", "rumour_preview")]"))
	html += pref_line(list(pref_item("Song", ""), "[pref_link("Change URL", "ooc_extra")] [pref_link("Title", "change_title")] [pref_link("Artist", "change_artist")]"))
	html += pref_line(list(pref_link("<b>Preview Examine</b>", "ooc_preview")))
	return "<div class='cbox'>[html]</div>"
