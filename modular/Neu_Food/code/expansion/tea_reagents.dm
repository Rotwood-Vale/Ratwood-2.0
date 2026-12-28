/datum/reagent/consumable/brew
	name = "herbal brew"
	reagent_state = LIQUID
	hydration_factor = 5
	overdose_threshold = 0
	metabolization_rate = REAGENTS_METABOLISM
	alpha = 173

/datum/reagent/consumable/brew/on_mob_metabolize(mob/living/drinker)
	. = ..()
	apply_brew(drinker, TRUE)

/datum/reagent/consumable/brew/on_mob_life(mob/living/carbon/drinker)
	. = ..()
	apply_brew(drinker)

/datum/reagent/consumable/caffeine/on_mob_metabolize(mob/living/drinker)
	. = ..()
	apply_brew(drinker, TRUE)

/datum/reagent/consumable/caffeine/raneshenbitter
	name = "Raneshen bitter tea"
	description = "Dark and foreboding; a bitter reminder of the loss of Psydon, to be followed by sweet exaltation of His sacrifice."
	reagent_state = LIQUID
	color = "#663854"
	taste_description = "smooth, intense bitterness"
	quality = DRINK_GOOD

/datum/reagent/consumable/brew/eorasgracetea
	name = "brew of Eora's grace"
	description = "And she held my hand gently and she smiled. I cried, for I remembered my mother. How I miss her so."
	color = "#fbaed2"
	taste_description = "fruity herbaceousness"

/datum/reagent/consumable/brew/eorasgracetea/on_mob_life(mob/living/carbon/drinker)
	. = ..()
	brew_mend(drinker, 0.2, 0.1)

/datum/reagent/consumable/brew/eorasloveteafake
	name = "faked brew of Eora's love"
	description = "A testament that humenkind can never reach the perfection of the gods. Is this love? Or just a really sweet tea?"
	color = "#fba0e3"
	taste_description = "saccharine fruitiness"
	quality = DRINK_GOOD

/datum/reagent/consumable/brew/eorasloveteafake/on_mob_life(mob/living/carbon/drinker)
	. = ..()
	brew_mend(drinker, 0.3, 0.1)

/datum/reagent/consumable/brew/eorasloveteatrue
	name = "brew of Eora's love"
	description = "Humenkind cannot love like the gods, but they do not need to. They have each other and this bond is Eora's most cherished fact of the world."
	color = "#fba0e3"
	taste_description = "affection"
	quality = DRINK_VERYGOOD

/datum/reagent/consumable/brew/eorasloveteatrue/on_mob_life(mob/living/carbon/drinker)
	. = ..()
	brew_mend(drinker, 0.45, 0.15, 1.5)

/datum/reagent/consumable/caffeine/ravoxtea
	name = "brew of Ravox's calm"
	description = "Brew this and drink deep. Feel the focus. Draw your blade with an unclouded mind and let justice speak where mercy was ignored."
	reagent_state = LIQUID
	color = "#482000"
	taste_description = "mind-clearing bitterness"
	brew_buff = /datum/status_effect/buff/brew/ravox_calm
	quality = DRINK_GOOD

/datum/reagent/consumable/caffeine/mocha
	name = "veranda coffee"
	description = "I make this pot in the name of the Allfather, stranger. Sit down and drink. As long as the brew remains, we shall be brothers. When it is empty, we will depart and maybe see each other again."
	reagent_state = LIQUID
	color = "#482000"
	taste_description = "bitter chocolate"
	quality = DRINK_GOOD

/datum/reagent/consumable/caffeine/mocha/on_mob_life(mob/living/carbon/drinker)
	. = ..()
	brew_mend(drinker, 0.3, 0.15, 1, -0.1)

/datum/reagent/consumable/brew/gerevine
	name = "gerevine brew"
	description = "It is said that this drink was the first offered to the Saints, when they descended and walked among the faithful. They wept, for it reminded them of the Allfather."
	color = "#fdbcb4"
	taste_description = "nostalgic homesickness"
	brew_buff = /datum/status_effect/buff/brew/willpower
	quality = DRINK_GOOD

/datum/reagent/consumable/brew/gerevine/on_mob_life(mob/living/carbon/drinker)
	. = ..()
	brew_mend(drinker, 0.1, 0.1)
	if(!(drinker.mob_biotypes & MOB_BEAST))
		drinker.adjustToxLoss(-1, 0)

/datum/reagent/consumable/caffeine/schorle
	name = "apfelschorle"
	description = "Come! Watch me drink the orchard's finest nectar! Ah, lyfe can be so wonderful."
	reagent_state = LIQUID
	color = "#d0f0c0"
	taste_description = "pearly tartness"
	quality = DRINK_GOOD

/datum/reagent/consumable/caffeine/schorle/on_mob_life(mob/living/carbon/drinker)
	. = ..()
	if(!HAS_TRAIT(drinker,TRAIT_INFINITE_STAMINA))
		drinker.energy_add(5)

/datum/reagent/consumable/brew/baothablend
	name = "void's embrace"
	description = "So dark it swallows the stars. Regret incarnate. Sup from it and forget."
	color = "#d00000"
	taste_description = "merciful oblivion"

/datum/reagent/consumable/brew/baothablend/on_mob_metabolize(mob/living/drinker)
	. = ..()
	to_chat(drinker, span_warning("As your lips touch the brew and you drink, you feel yourself cry. Pain surges through you, not physical, but within your heart. All the slights, the taunts, the hurts in your lyfe rush through your head as your body gives out.\n \
Your dreams are a confusing mess of visions of what you have to put up with, the great and the small anguishes of your lyfe and some more, memories you do not recognise. The smile of your sister, her tears when you are judged to die, his hands on your throat as they squeeze and squeeze-\n \
You wake up.\n \
What were you dreaming again? Wait... Where are you?\n \
Who are you?\n \
You have forgotten everything..."))
	if(ishuman(drinker))
		var/mob/living/carbon/human/human_drinker = drinker
		human_drinker.Sleeping(rand(30 SECONDS, 50 SECONDS))
		human_drinker.visible_message(span_warning("[human_drinker] suddenly collapses!"))
		human_drinker.apply_status_effect(/datum/status_effect/debuff/baothaforget)

/datum/reagent/consumable/brew/baothablend/on_mob_life(mob/living/carbon/drinker)
	. = ..()
	brew_mend(drinker, 0.75, 0.25, 2)

/datum/reagent/consumable/brew/forgottenlove
	name = "tea of sisters"
	description = "How can it be? Something so vile and something so pure combined brings forth something new and unprecedented."
	color = "#de6fa1"
	taste_description = "bittersweet nostalgia"

/datum/reagent/consumable/brew/forgottenlove/on_mob_metabolize(mob/living/drinker)
	. = ..()
	to_chat(drinker, span_warning("You remember something that you couldn't remember.\n\
Of staring into the night sky. \n\
Of wishing things could have been different.\n\
Of it not being too late.\n\
Regret weighs like a stone in your chest.\n\
How strange.\n\
You see the sky from a pit and a palace both."))

/datum/reagent/consumable/caffeine/chai
	name = "chai"
	description = "And on we march to unite the Isles. Gleaming naginatas clash against wicker shields and in the nite we drink Aisata's favoured tea."
	reagent_state = LIQUID
	color = "#b78727"
	taste_description = "peppery-sweet grassiness"
	quality = DRINK_GOOD

/datum/reagent/consumable/caffeine/chai/on_mob_life(mob/living/carbon/drinker)
	. = ..()
	brew_mend(drinker, 0.3, 0.15, 1, -0.1)

/datum/reagent/consumable/brew/volfmilk
	name = "vargmjölk"
	description = "And we ring the fire, backs turned in snide to the cold. Volf-skinned, we thank you for snatching this brew from the teats of the world..."
	color = "#d3003f"
	taste_description = "warm, fruity sweetness"
	quality = DRINK_GOOD

/datum/reagent/consumable/brew/icetea
	name = "fruktte"
	description = "And in the mountains we tear the frozen tears of the moose, for we do not lose ourselves in bloodshed yet like it wants us to. Instead, we enjoy a good cup with friends and clan."
	color = "#0f4d92"
	taste_description = "cooled fruitiness"
	quality = DRINK_GOOD

/datum/reagent/consumable/brew/barleytea
	name = "barley tea"
	description = "Reality is an affliction caused by the chronic lack of alcohol in the humours. This won't fix it, but at least it whets the tongue, lad."
	color = "#e08d3c"
	taste_description = "toasty bitterness"
	quality = DRINK_GOOD

/datum/reagent/consumable/brew/kvass
	name = "kvass"
	description = "'Tis the bread we drink. Mount the saigas then and let us ride. For the steppe waits for no one and our forefather gave us this so we don't have to chew our meal."
	color = "#b78727"
	taste_description = "astringent-sweet cereals"
	quality = DRINK_GOOD

/datum/reagent/consumable/brew/avantare
	name = "avantare"
	description = "Furl the sails, take down the mizzenmast. Drink our Avantare and hug your wife. We are home, finally home again."
	color = "#ffff66"
	taste_description = "freshening sourness"
	quality = DRINK_GOOD

/datum/reagent/consumable/brew/minttea
	name = "mint tea"
	description = "Steeped minthra. Etruscans love this stuff before going out for courting."
	color = "#e5ffe5"
	taste_description = "peppermint"
	brew_buff = /datum/status_effect/buff/brew/intelligence
	quality = DRINK_NICE

/datum/reagent/consumable/brew/wormwoodtea
	name = "wormwood tea"
	description = "Usually this is used as an intense bittering herb. Why would you drink this pure?"
	color = "#2f4f4f"
	taste_description = "extreme bitterness"

/datum/reagent/consumable/brew/wormwoodtea/on_mob_life(mob/living/carbon/drinker)
	. = ..()
	if(ishuman(drinker))
		var/mob/living/carbon/human/human_drinker = drinker
		if(human_drinker.culinary_preferences?[CULINARY_FAVOURITE_DRINK] != type)
			drinker.add_stress(/datum/stressevent/bittertea)

/datum/reagent/consumable/brew/sagetea
	name = "sage tea"
	description = "A pungent flavour, but favoured by Grenzelhoftian grandmothers to cure the sniffles."
	color = "#c2b280"
	taste_description = "herbal pepperiness"
	quality = DRINK_NICE

/datum/reagent/consumable/brew/valeriantea
	name = "valerian tea"
	description = "Most people don't drink this for its taste, but because it is reputed to ward off nightmares."
	color = "#967117"
	taste_description = "musky bitterness"
	quality = DRINK_NICE

/datum/reagent/consumable/brew/baothatea
	name = "tea of Baotha"
	description = "Those with little regard for their lyfe or Baothans drink this."
	color = "#ba55d3"
	taste_description = "sweet oblivion"

/datum/reagent/consumable/brew/baothatea/on_mob_life(mob/living/carbon/drinker)
	. = ..()
	if(!HAS_TRAIT(drinker, TRAIT_DEPRAVED) && volume > 0.09)
		if(isdwarf(drinker))
			drinker.add_nausea(1)
			drinker.adjustToxLoss(1)
		else
			drinker.add_nausea(3)
			drinker.adjustToxLoss(2.5)

/datum/reagent/consumable/brew/eyebrighttea
	name = "euphrasia tea"
	description = "Old people drink this to keep their eyes sharp. Some say elves distill its oil for a better effect."
	color = "#f3e5ab"
	taste_description = "astringent, herbal bitterness"
	brew_buff = /datum/status_effect/buff/brew/perception
	quality = DRINK_NICE

/datum/reagent/consumable/caffeine/bloomtea
	name = "bloom tea"
	description = "The drink of choice of the Celestial Academy, reputed to recover magical fatigue. Everyone knows they just like the pretty, deep blue colour."
	reagent_state = LIQUID
	color = "#000080"
	taste_description = "tingling lightning"
	overdose_threshold = 0
	metabolization_rate = REAGENTS_METABOLISM
	quality = DRINK_NICE

/datum/reagent/consumable/caffeine/fyretea
	name = "tì teine"
	description = "Fire Tea. A brew that spawned from the desire of emboldened cuisiners to enjoy the flavor of fyritius. The brewing process draws out the nectar's sweetness, and quenches the burn."
	reagent_state = LIQUID
	color = "#c05a1e"
	taste_description = "a stinging, herbal sweetness"
	metabolization_rate = REAGENTS_METABOLISM
	quality = DRINK_NICE

/datum/reagent/consumable/caffeine/fyrebloom
	name = "fyrebloom fizz"
	description = "A refreshing mixture of powdered manabloom and fyritius. The manabloom diffuses the burn of the fyritius, and unlocks a flavor combination that neither can match. If you look and listen closely, it seems to bubble and fizz..."
	color = "#ffff66"
	taste_description = "sweet, fizzy cinnamon"
	quality = DRINK_GOOD

/datum/reagent/consumable/brew/eorantea
	name = "tea of Eora"
	description = "Every child from Gronn to Naledi knows, if you are sick, drink this. You will feel better. At least that is what parents insist on."
	color = "#e9d66b"
	taste_description = "citric earthiness"
	quality = DRINK_NICE

/datum/reagent/consumable/brew/eorantea/on_mob_life(mob/living/carbon/drinker)
	. = ..()
	brew_mend(drinker, 0.1, 0.1)

/datum/reagent/consumable/brew/psytea
	name = "pilgrim's tea"
	description = "A favourite among Psydonic pilgrims, the hardy plant makes for a surprisingly palatable tea."
	color = "#87a96b"
	taste_description = "nostalgic herbaceousness"
	brew_buff = /datum/status_effect/buff/brew/willpower
	quality = DRINK_NICE

/datum/reagent/consumable/brew/dandelioncoffee
	name = "dandelion coffee"
	description = "Ravoxians and Graggarites alike drink this when not feasting, for it's reputed to give you a lion's heart."
	color = "#fdee00"
	taste_description = "dark, nutty bitterness"
	brew_buff = /datum/status_effect/buff/brew/constitution

/datum/reagent/consumable/brew/nettletea
	name = "nettle tea"
	description = "Drunk by soldiers who want to freshen up their water rations in the field."
	color = "#87a96b"
	taste_description = "mild herbaceousness"
	quality = DRINK_NICE

/datum/reagent/consumable/brew/chamomiletea
	name = "chamomile tea"
	description = "Nine barber-surgeons in ten prescribe this for tooth aches. The tenth just pulls it out."
	color = "#b8860b"
	taste_description = "herbaceous grassiness"
	quality = DRINK_NICE

/datum/reagent/consumable/tea
	name = "generic tea"
	description = "A common concept of a generic tea made from whatever, by whoever."
	reagent_state = LIQUID
	color = "#c38553"
	nutriment_factor = 2
	metabolization_rate = 0.3
	taste_description = "grass"
	taste_mult = 3
	nutriment_factor = 1
	hydration_factor = 1
	quality = DRINK_VERYGOOD
	alpha = 153

/datum/reagent/consumable/tea/on_mob_life(mob/living/carbon/drinker)
	if(drinker.get_blood_volume() < BLOOD_VOLUME_NORMAL)
		drinker.set_blood_volume(min(drinker.get_blood_volume() + 2, BLOOD_VOLUME_NORMAL))
	..()

/datum/reagent/consumable/tea/taraxamint
	name = "taraxacum-mentha tea"
	description = "Soothing herbal green tea, rumored to help ease burns, liver issues and help with head traumas."
	color = "#acaf01"
	nutriment_factor = 2
	metabolization_rate = 0.3
	taste_description = "relaxing texture, minty aftertaste"
	taste_mult = 3
	quality = 1

/datum/reagent/consumable/tea/taraxamint/on_mob_life(mob/living/carbon/drinker)
	if(volume >= 20)
		drinker.reagents.remove_reagent(/datum/reagent/consumable/tea/taraxamint, 2)
	var/list/wounds = drinker.get_wounds()
	if(length(wounds))
		drinker.heal_wounds(0.4)
	if(volume > 0.99)
		drinker.adjustFireLoss(-0.75*REAGENTS_EFFECT_MULTIPLIER, 0)
		drinker.adjustOrganLoss(ORGAN_SLOT_BRAIN, -1*REAGENTS_EFFECT_MULTIPLIER)
		drinker.adjustToxLoss(-1, 0)
	..()

/datum/reagent/consumable/tea/utricasalvia
	name = "urtica-salvia tea"
	description = "Deep, velvet tea. Taste of tingling sour fruits. Used by a traditional remedy by common folk to recover from bruises and burns. Some even say it can heal wounds."
	color = "#451853"
	nutriment_factor = 2
	metabolization_rate = 1
	taste_description = "tingling, sour fruits"
	taste_mult = 2
	quality = 3

/datum/reagent/consumable/tea/utricasalvia/on_mob_life(mob/living/carbon/drinker)
	if(volume >= 20)
		drinker.reagents.remove_reagent(/datum/reagent/consumable/tea/utricasalvia, 2)
	var/list/wounds = drinker.get_wounds()
	if(length(wounds))
		drinker.heal_wounds(2)
		drinker.adjustBruteLoss(-1*REAGENTS_EFFECT_MULTIPLIER, 0)
		drinker.adjustFireLoss(-1*REAGENTS_EFFECT_MULTIPLIER, 0)
	..()

/datum/reagent/consumable/tea/badidea
	name = "westleach tar tea"
	description = "Refined westleach resin, made by boiling leaves in water. Not good for consumption in this state, but widely used by Naledian nomads to be made into portable smoke paste."
	color = "#490100"
	nutriment_factor = 2
	metabolization_rate = 2
	taste_description = "HEROIC, amounts of westleach tar"
	taste_mult = 4
	hydration_factor = 0
	quality = 0

/datum/reagent/consumable/tea/badidea/on_mob_life(mob/living/carbon/drinker)
	if(volume > 1)

		if(isdwarf(drinker))
			drinker.add_nausea(1)
			drinker.adjustToxLoss(0.5)
			drinker.sate_addiction(/datum/charflaw/addiction/masochist)
		else
			drinker.add_nausea(2)
			drinker.adjustToxLoss(3)
			drinker.sate_addiction(/datum/charflaw/addiction/masochist)
			drinker.apply_status_effect(/datum/status_effect/debuff/rotfood)
	return ..()

/datum/reagent/consumable/tea/fourtwenty
	name = "swampweed brew"
	description = "Swampweed leaf brewed into a drink. Used by shamans and other spiritual guides. Its emerald color hides its true earthy taste."
	color = "#04750a"
	nutriment_factor = 2
	metabolization_rate = 1
	taste_description = "dirt, colors, future"
	taste_mult = 3
	hydration_factor = 2
	quality = 1

/datum/reagent/consumable/tea/fourtwenty/on_mob_life(mob/living/carbon/drinker)
	if(volume > 10)
		drinker.apply_status_effect(/datum/status_effect/buff/weed)
		drinker.sate_addiction(/datum/charflaw/addiction/junkie)
	return ..()

/datum/reagent/consumable/tea/manabloom
	name = "manabloom tea"
	description = "Manabloom flower is tossed into hot, boiling water. A crude, inefficient but cheap method to extract its properties."
	color = "#5986b1"
	nutriment_factor = 2
	metabolization_rate = 0.2
	taste_description = "stinging, floral tones. Did it just cast something in your mouth?..."
	taste_mult = 2
	hydration_factor = 1
	overdose_threshold = 20

/datum/reagent/consumable/tea/manabloom/on_mob_life(mob/living/carbon/drinker)
	if(volume > 0.99)
		drinker.energy_add(3)
	..()

/datum/reagent/consumable/tea/manabloom/overdose_process(mob/living/drinker)
	drinker.adjustToxLoss(1, 0)
	drinker.reagents.remove_reagent(/datum/reagent/consumable/tea/manabloom, 2)
	to_chat(drinker, span_danger("My stomach BURNS."))
	..()
	. = 1

/datum/reagent/consumable/tea/compot
	name = "compot"
	description = "Drink of Gronnic origin, dried fruit is made into a nutritious, sweet delicacy that they partake of regardless of status."
	color = "#cca358"
	nutriment_factor = 2
	metabolization_rate = 0.2
	taste_description = "strong berry taste, it's very sweet"
	taste_mult = 4
	hydration_factor = 3
	nutriment_factor = 2
	quality = 2

/datum/reagent/consumable/tea/compot/on_mob_life(mob/living/carbon/drinker)
	drinker.apply_status_effect(/datum/status_effect/buff/sweet)
	..()

/datum/reagent/consumable/tea/sbiten
	name = "sbiten"
	description = "Marvel of Gronnic cuisine, rivals even well aged liquors in how enjoyable it is. Honey is infused with spices and then diluted in hot water. Highly luxurious item in the North."
	reagent_state = LIQUID
	color = "#f0dba3"
	nutriment_factor = 2
	metabolization_rate = 0.3
	taste_description = "delectable spiced honey"
	taste_mult = 3
	nutriment_factor = 1
	hydration_factor = 2
	quality = 4
	alpha = 153

/datum/reagent/consumable/tea/sbiten/on_mob_life(mob/living/carbon/drinker)
	drinker.apply_status_effect(/datum/status_effect/buff/sweet)
	..()

/datum/reagent/consumable/tea/waddle
	name = "waddle tea"
	description = "A thin brown tea steeped from dried waddle. Foresters swear by it."
	color = "#b57232"
	metabolization_rate = 0.5
	taste_description = "slightly earthy, with a meaty aftertaste"
	nutriment_factor = 3
	quality = DRINK_NICE
