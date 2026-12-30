/// Letters are written, filled in and read through their windows without letting raw HTML through.
/datum/unit_test/paper_writing/Run()
	var/mob/living/carbon/human/writer = allocate(/mob/living/carbon/human/consistent)
	var/obj/item/paper/letter = allocate(/obj/item/paper)
	var/datum/paper_writer/editor = new(letter)
	letter.forceMove(writer)

	editor.set_draft("Hail", "default")
	TEST_ASSERT(!editor.write_down(writer), "A letter was written without a feather")
	var/obj/item/natural/feather/feather = allocate(/obj/item/natural/feather)
	TEST_ASSERT(writer.put_in_active_hand(feather), "The writer could not hold the feather")

	var/datum/tgui/window = new(writer, editor, "PaperWriterPanel", "Letter Editor")
	window.status = UI_INTERACTIVE
	editor.ui_act("update_draft", list("draft" = "Dear", "font" = "default", "seq" = 5), window)
	writer.dropItemToGround(feather)
	editor.ui_act("sign", list("draft" = "Dear friend", "font" = "default", "seq" = 6), window)
	TEST_ASSERT_NULL(letter.info, "A letter was written after the feather was put away")
	TEST_ASSERT_EQUAL(editor.draft, "Dear friend", "Putting the feather away lost the draft")
	TEST_ASSERT(writer.put_in_active_hand(feather), "The writer could not pick the feather up again")
	TEST_ASSERT(letter.can_use_writer(writer), "The letter stayed locked after the feather was put away")
	editor.ui_act("sign", list("draft" = "Dear friend", "font" = "default", "seq" = editor.ui_data(writer)["action_seq"] + 1), window)
	TEST_ASSERT(findtext(letter.info, "Dear friend"), "The letter could not be written after picking the feather up again")
	letter.info = null
	editor.times_written = 0
	qdel(window)

	editor.set_draft("<script>x</script> %f and %f", "Comic Sans")
	TEST_ASSERT_EQUAL(editor.font, "default", "An unknown font was accepted")
	TEST_ASSERT(!findtext(editor.get_page(writer), "<script"), "The preview holds raw HTML")
	TEST_ASSERT_NULL(letter.info, "The preview changed the letter")
	TEST_ASSERT(editor.write_down(writer), "The letter was not written")
	TEST_ASSERT(!findtext(letter.info, "<script"), "The letter holds raw HTML")
	TEST_ASSERT_EQUAL(editor.draft, "", "The draft was kept after it was written down")
	TEST_ASSERT_EQUAL(editor.times_written, 1, "The editor was not told that the draft was written down")

	TEST_ASSERT(letter.has_empty_fields(), "The letter has no blanks")
	TEST_ASSERT(letter.fill_blank(writer, 2, "<b>second</b>"), "The second blank could not be filled in")
	TEST_ASSERT(!findtext(letter.info, "<b>second"), "The blank holds raw HTML")
	TEST_ASSERT(!letter.fill_blank(writer, 2, "again"), "A filled blank was written over")
	TEST_ASSERT(letter.fill_blank(writer, 1, "first"), "The first blank could not be filled in")
	TEST_ASSERT(findtext(letter.info, "first") < findtext(letter.info, "second"), "The blanks were filled in out of order")
	TEST_ASSERT(!letter.fill_blank(writer, 3, "third"), "A blank that does not exist was filled in")
	TEST_ASSERT(!letter.has_empty_fields(), "A blank is left over")

	var/written = letter.info
	editor.set_draft(repeat_string(letter.maxlen, "a"), "default")
	TEST_ASSERT(!editor.write_down(writer), "A letter longer than the page was written")
	TEST_ASSERT_EQUAL(letter.info, written, "A refused draft changed the letter")

	letter.folded = TRUE
	editor.set_draft("more", "default")
	TEST_ASSERT(!editor.write_down(writer), "A folded letter was written on")
	TEST_ASSERT_EQUAL(letter.ui_status(writer, GLOB.default_state), UI_CLOSE, "A folded letter can be read")

	var/obj/item/paper/scroll/scroll = allocate(/obj/item/paper/scroll)
	TEST_ASSERT(!scroll.is_open(), "A rolled scroll lies open")
	scroll.open = TRUE
	TEST_ASSERT(scroll.is_open(), "An unrolled scroll is not open")
	scroll.seal_label = "Test"
	TEST_ASSERT(!scroll.is_open(), "A sealed scroll lies open")
	qdel(editor)
