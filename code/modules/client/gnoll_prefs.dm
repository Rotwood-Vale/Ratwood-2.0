/// The Character Gallery images of the gnoll form. Its other settings are preference entries, in preferences/gnoll.dm
/datum/gnoll_prefs
	var/headshot_link
	var/list/gallery_alternates = list()
	/// Links that fail validation or overflow their gallery, never shown to anyone but their owner
	var/list/blocked_links = list()
	var/headshot_zoom = HEADSHOT_ZOOM_MIN
	var/headshot_x = HEADSHOT_X_DEFAULT
	var/headshot_y = HEADSHOT_Y_DEFAULT
	var/headshot_framed = FALSE
	var/image_backdrop = GALLERY_BACKDROP_TAVERN
	var/list/card_backgrounds = list()
	var/list/art_view_settings = list()
	/// Presentation inherited by new artwork for this form
	var/list/artwork_defaults
	var/ooc_extra_img
	var/ooc_extra_img_link
	var/ooc_extra_img_size = OOC_EXTRA_SIZE_MAX
	var/nsfw_ooc_extra_img
	var/nsfw_ooc_extra_img_link
	var/nsfw_ooc_extra_img_size = OOC_EXTRA_SIZE_MAX
	var/list/img_gallery = list()
	var/list/nsfw_img_gallery = list()

/datum/gnoll_prefs/vv_edit_var(var_name, var_value)
	. = ..()
	for(var/client/client as anything in GLOB.clients)
		if(client?.prefs?.gnoll_prefs == src)
			client.prefs.refresh_character_gallery()
			return
