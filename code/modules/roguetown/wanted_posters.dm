/**
 * Wanted posters, shared by the wanted boards in town and the round end Outlaws tab.
 *
 * In-round (wanted boards) only publicly named people are shown: declared outlaws
 * (GLOB.outlawed_players) and bounty targets whose name is on the Excidium (/datum/bounty/target).
 * Hidden-identity bounties set target_hidden instead; those are only shown once the round is over.
 * Portraits come from SScrediticons.
 */
/datum/wanted_poster
	var/name
	/// BOUNTY_FACTION_* (or "" for no faction) => /datum/wanted_poster_line, one for each power that wants this person.
	/// Kept apart because each faction's Castifico only pays its own faction's bounty.
	var/list/lines = list()

/datum/wanted_poster/New(name)
	src.name = name

/// Adds a bounty to the line for the faction that posted it.
/datum/wanted_poster/proc/add_bounty_line(datum/bounty/bounty)
	var/line_key = bounty.faction || ""
	var/datum/wanted_poster_line/line = lines[line_key]
	if(!line)
		line = new
		line.issuer = get_bounty_faction(bounty.faction)?.get_issuer()
		lines[line_key] = line
	if(isnum(bounty.amount))
		line.amount += bounty.amount
	if(bounty.reason)
		line.crimes |= bounty.reason

/// One issuer's bounties on a wanted poster.
/datum/wanted_poster_line
	/// The faction's issuer name, as on collars and keys. Null for bounties with no faction, which
	/// show no issuer rather than an employer that may be a character's name. Not html-encoded.
	var/issuer
	/// Sum of this issuer's bounties on the person, in mammons.
	var/amount = 0
	/// Reasons from each bounty. Already html-encoded by add_bounty().
	var/list/crimes = list()

/// Builds the current wanted list. One poster per person, with their bounties grouped by issuer.
/// include_hidden adds hidden-identity bounties; only use it once identities no longer matter (round end).
/proc/collect_wanted_posters(include_hidden = FALSE)
	var/list/posters = list()
	for(var/outlaw_name in GLOB.outlawed_players)
		if(!posters[outlaw_name])
			posters[outlaw_name] = new /datum/wanted_poster(outlaw_name)
	for(var/datum/bounty/bounty as anything in GLOB.head_bounties)
		var/target_name = bounty.target
		if(!target_name && include_hidden)
			target_name = bounty.target_hidden
		if(!target_name)
			continue
		var/datum/wanted_poster/poster = posters[target_name]
		if(!poster)
			poster = new /datum/wanted_poster(target_name)
			posters[target_name] = poster
		poster.add_bounty_line(bounty)
	. = list()
	for(var/poster_name in posters)
		. += posters[poster_name]

/// HTML for a set of wanted posters, or empty_text if there are none.
/proc/render_wanted_posters(list/posters, empty_text, client/viewer, window_id)
	if(!length(posters))
		return "<div style='text-align: center; color: #999; font-style: italic;'>[empty_text]</div>"

	var/list/pending = list()
	var/list/html = list({"
	<script>
		function wanted_poster_ready(id, b64) {
			var placeholder = document.getElementById(id);
			if (!placeholder) return;
			var img = document.createElement('img');
			img.className = 'wanted-icon';
			img.src = 'data:image/png;base64,' + b64;
			placeholder.parentNode.replaceChild(img, placeholder);
		}
	</script>
	<style>
		.wanted-container {
			display: flex;
			flex-wrap: wrap;
			justify-content: center;
			gap: 20px;
			padding: 15px;
			max-width: calc(200px * 3 + 20px * 2);
			margin: 0 auto;
		}
		.wanted-poster {
			width: 175px;
			min-height: 228px;
			border: 3px double #5c2c0f;
			background-color: #f5e7d0;
			padding: 8px;
			box-shadow: 3px 3px 5px rgba(0,0,0,0.3);
			font-family: 'Times New Roman', serif;
			display: flex;
			flex-direction: column;
		}
		.wanted-header {
			color: #c70404;
			font-size: 28px;
			font-weight: bold;
			text-align: center;
			margin-bottom: 5px;
			text-transform: uppercase;
		}
		.wanted-divider {
			border-bottom: 2px solid #8B0000;
			margin: 5px 0;
		}
		.wanted-footer {
			color: #8B0000;
			font-size: 16px;
			font-weight: bold;
			text-align: center;
			margin-bottom: 8px;
			text-transform: uppercase;
		}
		.wanted-icon-container {
			width: 120px;
			height: 80px;
			margin: 0 auto;
			border: 2px solid #5c2c0f;
			background-color: #ccac74;
			padding: 3px;
		}
		.wanted-icon {
			/* Exactly the poster icon's size (SScrediticons), so it isn't rescaled. */
			display: block;
			width: 120px;
			height: 80px;
			margin: 0 auto;
			image-rendering: pixelated;
		}
		.wanted-name-container {
			flex-grow: 1;
			display: flex;
			flex-direction: column;
			justify-content: center;
			min-height: 65px;
			margin-top: 5px;
		}
		.wanted-name {
			color: #000000;
			font-size: 18px;
			font-weight: bold;
			text-align: center;
			padding: 0 5px;
			text-transform: uppercase;
			word-break: break-word;
			overflow: hidden;
			display: -webkit-box;
			-webkit-line-clamp: 3;
			-webkit-box-orient: vertical;
		}
		.wanted-bounty {
			color: #5c2c0f;
			font-size: 15px;
			font-weight: bold;
			text-align: center;
		}
		.wanted-line + .wanted-line {
			border-top: 1px dashed #8B0000;
			margin-top: 4px;
			padding-top: 4px;
		}
		.wanted-issuer {
			color: #5c2c0f;
			font-size: 12px;
			text-align: center;
			word-break: break-word;
		}
		.wanted-crime {
			color: #333;
			font-size: 13px;
			font-style: italic;
			text-align: center;
			word-break: break-word;
		}
	</style>
	<div class='wanted-container'>
	"})

	for(var/datum/wanted_poster/poster as anything in posters)
		var/mutable_appearance/portrait = SScrediticons.get_portrait_by_name(poster.name)
		var/portrait_b64 = SScrediticons.get_poster_base64(portrait)
		var/icon_html
		if(portrait_b64)
			icon_html = "<img class='wanted-icon' src='data:image/png;base64,[portrait_b64]'>"
		else if(portrait && viewer && window_id)
			var/element_id = "wanted-[md5(poster.name)]"
			pending[element_id] = portrait
			icon_html = "<div class='wanted-icon' id='[element_id]' style='background:#8B4513;'></div>"
		else
			icon_html = "<div class='wanted-icon' style='background:#8B4513;'></div>"
		var/bounty_html = ""
		for(var/line_key in poster.lines)
			var/datum/wanted_poster_line/line = poster.lines[line_key]
			bounty_html += "<div class='wanted-line'>"
			if(line.amount > 0)
				bounty_html += "<div class='wanted-bounty'>[line.amount] MAMMONS</div>"
			if(line.issuer)
				bounty_html += "<div class='wanted-issuer'>by [html_encode(line.issuer)]</div>"
			for(var/crime in line.crimes)
				bounty_html += "<div class='wanted-crime'>[crime]</div>"
			bounty_html += "</div>"
		html += {"
		<div class='wanted-poster'>
			<div class='wanted-header'>WANTED</div>
			<div class='wanted-divider'></div>
			<div class='wanted-footer'>DEAD OR ALIVE</div>
			<div class='wanted-icon-container'>
				[icon_html]
			</div>
			<div class='wanted-name-container'>
				<div class='wanted-name'>[html_encode(poster.name)]</div>
			</div>
			[bounty_html]
		</div>
		"}

	html += "</div>"
	if(length(pending))
		SScrediticons.push_pending_posters(viewer, window_id, pending)
	return html.Join()
