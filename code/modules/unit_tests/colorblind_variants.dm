/datum/unit_test/colorblind_variants/Run()
	var/datum/charflaw/colorblind/vice = new
	var/datum/charflaw/colorblind/restored = new
	allocated += list(vice, restored)
	TEST_ASSERT(vice.configurable, "The existing flaw should support variant selection.")
	TEST_ASSERT_EQUAL(vice.point_value, 2, "The flaw should retain its point value.")
	TEST_ASSERT_EQUAL(vice.vision_variant, "Monochromacy", "Existing characters must retain grayscale.")
	TEST_ASSERT_EQUAL(vice.vision_types[vice.vision_variant], /datum/client_colour/monochrome, "The default must use the existing monochrome effect.")
	var/mob/living/carbon/human/consistent/character = allocate(/mob/living/carbon/human/consistent)
	for(var/variant in vice.vision_types)
		vice.vision_variant = variant
		restored.load_config(vice.save_config())
		TEST_ASSERT_EQUAL(restored.vision_variant, variant, "Each variant must survive the existing configuration round trip.")
		var/colour_type = vice.vision_types[variant]
		restored.on_mob_creation(character)
		var/datum/client_colour/effect = locate(colour_type) in character.client_colours
		TEST_ASSERT_NOTNULL(effect, "The configured client colour must be applied.")
		TEST_ASSERT_EQUAL(effect.type, colour_type, "The applied color must match the selected variant.")
		restored.on_removal(character)
		TEST_ASSERT(!(effect in character.client_colours), "Removing the flaw should remove the applied color.")
	restored.load_config(list("vision_variant" = "invalid"))
	TEST_ASSERT_EQUAL(restored.vision_variant, "Monochromacy", "Invalid saved variants should fall back to grayscale.")
	restored.load_config(null)
	TEST_ASSERT_EQUAL(restored.vision_variant, "Monochromacy", "Old saves without configuration should retain grayscale.")
	var/atom/movable/screen/indicator = new
	allocated += indicator
	TEST_ASSERT(indicator.appearance_flags & NO_CLIENT_COLOR, "HUD objects should ignore the client color.")
