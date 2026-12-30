/datum/unit_test/dichromatic_vision/Run()
	var/datum/charflaw/dichromatic/vice = new
	allocated += vice
	TEST_ASSERT_EQUAL(GLOB.character_flaws["Dichromatic (+2 Q-Points)"], vice.type, "Dichromatic vision should be selectable.")
	TEST_ASSERT_EQUAL(vice.point_value, 2, "Dichromatic vision should grant two quirk points.")
	for(var/vice_type in vice.incompatible_vices)
		var/datum/charflaw/other = GLOB.charflaw_singletons[vice_type]
		TEST_ASSERT(vice.type in other.incompatible_vices, "Eyesight flaws should conflict in both directions.")
	var/datum/virtue/utility/night_vision/night_eyed = new
	allocated += night_eyed
	TEST_ASSERT(vice.type in night_eyed.incompatible_vices, "Night-eyed should not coexist with dichromatic vision.")

	var/mob/living/carbon/human/consistent/character = allocate(/mob/living/carbon/human/consistent)
	var/datum/hud/character_hud = new(character)
	character.hud_used = character_hud
	// The headless HUD creates fullscreen lighting screens independently of its plane masters.
	for(var/category in character.screens)
		allocated += character.screens[category]
	var/atom/movable/screen/plane_master/world_plane = character_hud.plane_masters["[GAME_PLANE]"]
	var/atom/movable/screen/plane_master/lighting_plane = character_hud.plane_masters["[LIGHTING_PLANE]"]
	var/atom/movable/screen/plane_master/vision_mask = character_hud.plane_masters["[FIELD_OF_VISION_BLOCKER_PLANE]"]
	var/atom/movable/screen/indicator = new
	character_hud.static_inventory += indicator
	indicator.color = "#FF0000"
	var/original_indicator_color = indicator.color
	var/original_client_colour_count = length(character.client_colours)
	TEST_ASSERT_NULL(world_plane.color, "Ordinary vision should remain unfiltered.")
	vice.on_mob_creation(character)
	TEST_ASSERT(HAS_TRAIT(character, TRAIT_DICHROMATIC), "The selected flaw should grant the actual body trait.")
	TEST_ASSERT(character_hud.dichromatic_vision_enabled, "An existing HUD should react to the trait immediately.")
	TEST_ASSERT(islist(world_plane.color), "World objects should have a colour matrix.")
	TEST_ASSERT(islist(lighting_plane.color), "World lighting should have a colour matrix.")
	TEST_ASSERT_NULL(vision_mask.color, "The field of vision mask must not be tinted.")
	TEST_ASSERT_EQUAL(indicator.color, original_indicator_color, "HUD colours must remain unchanged.")
	TEST_ASSERT_EQUAL(length(character.client_colours), original_client_colour_count, "The flaw must not use a global client colour.")

	qdel(character_hud)
	character_hud = new(character)
	character.hud_used = character_hud
	world_plane = character_hud.plane_masters["[GAME_PLANE]"]
	lighting_plane = character_hud.plane_masters["[LIGHTING_PLANE]"]
	TEST_ASSERT(character_hud.dichromatic_vision_enabled, "Recreated HUDs should inherit the existing trait.")
	ADD_TRAIT(character, TRAIT_DICHROMATIC, TRAIT_SOURCE_UNIT_TESTS)
	vice.on_removal(character)
	TEST_ASSERT(character_hud.dichromatic_vision_enabled, "Removing one source should not clear another source of the trait.")
	REMOVE_TRAIT(character, TRAIT_DICHROMATIC, TRAIT_SOURCE_UNIT_TESTS)
	TEST_ASSERT(!HAS_TRAIT(character, TRAIT_DICHROMATIC), "Removing the last source should clear the trait.")
	TEST_ASSERT(!character_hud.dichromatic_vision_enabled, "Trait removal should refresh the current HUD.")
	TEST_ASSERT_NULL(world_plane.color, "Removing the trait should restore the ordinary world palette.")
	TEST_ASSERT_NULL(lighting_plane.color, "Removing the trait should restore normal lighting.")
