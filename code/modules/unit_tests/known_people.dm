/// People are remembered by both sides, and the window lists them without telling more than the player may know.
/datum/unit_test/known_people/Run()
	var/mob/living/carbon/human/knower = allocate(/mob/living/carbon/human/consistent)
	var/mob/living/carbon/human/friend = allocate(/mob/living/carbon/human/consistent)
	knower.mind_initialize()
	friend.mind_initialize()
	friend.fully_replace_character_name(friend.real_name, "Hesta Morrow")
	friend.social_rank = SOCIAL_RANK_YEOMAN
	var/datum/mind/mind = knower.mind

	TEST_ASSERT_EQUAL(length(mind.ui_data(knower)["people"]), 0, "Somebody is known from the start")
	mind.i_know_person(friend)
	friend.mind.i_know_person(knower)
	var/list/people = mind.ui_data(knower)["people"]
	TEST_ASSERT_EQUAL(length(people), 1, "The friend is not listed once")
	TEST_ASSERT_EQUAL(people[1]["name"], "Hesta Morrow", "The friend has the wrong name")
	TEST_ASSERT_EQUAL(people[1]["title"], "unknown", "Someone without a job has a title")
	TEST_ASSERT(people[1]["rank_color"], "The rank of the friend is missing")

	mind.unknow_all_people()
	friend.mind.person_knows_me(knower)
	TEST_ASSERT_EQUAL(length(mind.ui_data(knower)["people"]), 1, "The friend did not make themselves known")

	ADD_TRAIT(knower, TRAIT_OUTLANDER, TRAIT_GENERIC)
	TEST_ASSERT_NULL(mind.ui_data(knower)["people"][1]["rank_color"], "An outlander can tell ranks")
	REMOVE_TRAIT(knower, TRAIT_OUTLANDER, TRAIT_GENERIC)

	friend.mind.become_unknown_to(mind)
	TEST_ASSERT_EQUAL(length(mind.ui_data(knower)["people"]), 0, "The friend was not forgotten")

/// Titles in the actors window and the arrival message follow the job and the pronouns.
/datum/unit_test/shown_title/Run()
	var/mob/living/carbon/human/holder = allocate(/mob/living/carbon/human/consistent)
	for(var/datum/job/job as anything in SSjob.occupations)
		holder.pronouns = HE_HIM
		TEST_ASSERT_EQUAL(job.get_shown_title(holder), job.display_title || job.title, "[job.type] has the wrong title")
		holder.pronouns = SHE_HER
		TEST_ASSERT_EQUAL(job.get_shown_title(holder), job.f_title || job.display_title || job.title, "[job.type] has the wrong female title")
	TEST_ASSERT_NOTNULL(SSjob.GetJob("Adventurer"), "Hidden jobs have no Adventurer job to be shown as")
