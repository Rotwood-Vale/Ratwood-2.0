
/datum/crafting_recipe/roguetown/structure
	abstract_type = /datum/crafting_recipe/roguetown/structure
	req_table = FALSE
	subtype_reqs = TRUE
	craftsound = 'sound/foley/Building-01.ogg'
	verbage_simple = "construct"
	verbage = "constructs"
	display_category = ITEM_CAT_DECORATION

/datum/crafting_recipe/roguetown/structure/TurfCheck(mob/user, turf/T)
	if(istype(T,/turf/open/transparent/openspace))
		return FALSE
	if(istype(T, /turf/open/water))
		return FALSE
	return ..()

/datum/crafting_recipe/roguetown/structure/handcart
	name = "wooden handcart"
	result = /obj/structure/handcart
	reqs = list(/obj/item/grown/log/tree/small = 3,
				/obj/item/rope = 1)

/datum/crafting_recipe/roguetown/structure/handcart/bronze
	name = "bronze handcart"
	result = /obj/structure/handcart/bronze
	reqs = list(/obj/item/natural/wood/plank = 3,
				/obj/item/ingot/bronze = 4,
				/obj/item/roguegear/bronze = 2)
	skillcraft = /datum/skill/craft/engineering
	craftdiff = 3

/datum/crafting_recipe/roguetown/structure/handcart/iron
	name = "iron handcart"
	result = /obj/structure/handcart/iron
	reqs = list(/obj/item/natural/wood/plank = 3,
				/obj/item/ingot/iron = 2)
	skillcraft = /datum/skill/craft/engineering
	craftdiff = 2

/datum/crafting_recipe/roguetown/structure/handcart/steel
	name = "steel handcart"
	result = /obj/structure/handcart/steel
	reqs = list(/obj/item/natural/wood/plank = 5,
				/obj/item/ingot/steel = 5)
	skillcraft = /datum/skill/craft/engineering
	craftdiff = 4

/datum/crafting_recipe/roguetown/structure/noose
	name = "noose"
	result = /obj/structure/noose
	reqs = list(/obj/item/rope = 1)
	verbage = "tie"
	craftsound = 'sound/foley/noose_idle.ogg'
	ontile = TRUE

/datum/crafting_recipe/roguetown/structure/noose/TurfCheck(mob/user, turf/T)
	var/turf/checking = get_step_multiz(T, UP)
	if(!checking)
		return FALSE
	if(!isopenturf(checking))
		return FALSE
	if(istype(checking,/turf/open/transparent/openspace))
		return FALSE
	return TRUE

/datum/crafting_recipe/roguetown/structure/wooden_horse
	name = "static wooden horse"
	result = /obj/structure/wooden_horse
	reqs = list(/obj/item/natural/wood/plank = 3)
	verbage_simple = "construct"
	verbage = "constructs"
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 0

/datum/crafting_recipe/roguetown/structure/wooden_horse/small
	name = "static wooden horse (small)"
	result = /obj/structure/wooden_horse/small
	reqs = list(/obj/item/natural/wood/plank = 2)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 0

/datum/crafting_recipe/roguetown/structure/wooden_horse/iron
	name = "static wooden horse (iron)"
	result = /obj/structure/wooden_horse/iron
	reqs = list(
		/obj/item/natural/wood/plank = 2,
		/obj/item/ingot/iron = 1,
	)
	verbage_simple = "construct"
	verbage = "constructs"
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 0

/datum/crafting_recipe/roguetown/structure/wooden_horse/mobile
	name = "mobile wooden horse"
	result = /obj/structure/wooden_horse/mobile
	reqs = list(/obj/item/natural/wood/plank = 3)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 0

/datum/crafting_recipe/roguetown/structure/torture_table
	name = "torture table"
	result = /obj/structure/bondage/torture_table
	reqs = list(
		/obj/item/natural/wood/plank = 3,
		/obj/item/ingot/iron = 1,
	)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 2

/datum/crafting_recipe/roguetown/structure/torture_table/lever
	name = "torture table lever"
	result = /obj/structure/bondage/torture_table/lever
	reqs = list(
		/obj/item/natural/wood/plank = 3,
		/obj/item/ingot/iron = 1,
	)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 2

/datum/crafting_recipe/roguetown/structure/x_pillory
	name = "x-pillory"
	result = /obj/structure/bondage/x_pillory
	reqs = list(
		/obj/item/grown/log/tree/small = 2,
		/obj/item/ingot/iron = 1,
	)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 2

/datum/crafting_recipe/roguetown/structure/gloryhole
	name = "gloryhole"
	result = /obj/structure/bondage/gloryhole
	reqs = list(/obj/item/natural/wood/plank = 2)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 0

/datum/crafting_recipe/roguetown/structure/chains
	name = "chains"
	result = /obj/structure/bondage/chains
	reqs = list(/obj/item/rope/chain = 2)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 1

/datum/crafting_recipe/roguetown/structure/psycrss
	name = "wooden cross"
	result = /obj/structure/fluff/psycross/crafted
	reqs = list(/obj/item/grown/log/tree/small = 1,
				/obj/item/grown/log/tree/stake = 3)

/datum/crafting_recipe/roguetown/structure/psycruci
	name = "wooden psydonic cross"
	result = /obj/structure/fluff/psycross/psycrucifix
	reqs = list(/obj/item/grown/log/tree/small = 1,
				/obj/item/grown/log/tree/stake = 3)

/datum/crafting_recipe/roguetown/structure/stonepsycruci
	name = "stone psydonic cross"
	result = /obj/structure/fluff/psycross/psycrucifix/stone
	reqs =	list(/obj/item/natural/stone = 3)

/datum/crafting_recipe/roguetown/structure/silverpsycruci
	name = "silver psydonic cross"
	result = /obj/structure/fluff/psycross/psycrucifix/silver
	reqs = list(/obj/item/ingot/silverblessed = 1,
				/obj/item/ingot/steel = 2)
	skillcraft = /datum/skill/craft/masonry
	craftdiff = 3

/datum/crafting_recipe/roguetown/structure/stonepsycrss
	name = "stone cross"
	result = /obj/structure/fluff/psycross
	reqs = list(/obj/item/natural/stone = 2)

/datum/crafting_recipe/roguetown/structure/zizo_shrine
	name = "wooden inverse cross"
	reqs = list(
		/obj/item/grown/log/tree/small = 1,
		/obj/item/grown/log/tree/stake = 2
	)
	result = /obj/structure/fluff/psycross/zizocross

/datum/crafting_recipe/roguetown/structure/zizo_shrine/stone
	name = "stone inverse cross"
	reqs = list(/obj/item/natural/stone = 3)
	result = /obj/structure/fluff/psycross/zizocross/stone

/datum/crafting_recipe/roguetown/structure/zizo_shrine/gold
	name = "gold inverse cross"
	reqs = list(/obj/item/ingot/gold = 1,
				/obj/item/ingot/steel = 2)
	result = /obj/structure/fluff/psycross/zizocross/golden

/datum/crafting_recipe/roguetown/structures/psycross/graggar
	name = "stone graggarite cross"
	reqs = list(/obj/item/natural/stone = 3)
	result = /obj/structure/fluff/psycross/graggar

/datum/crafting_recipe/roguetown/structures/psycross/matthios
	name = "stone matthios cross"
	reqs = list(/obj/item/natural/stone = 3)
	result = /obj/structure/fluff/psycross/matthios

/datum/crafting_recipe/roguetown/structures/psycross/baotha
	name = "stone baotha cross"
	reqs = list(/obj/item/natural/stone = 3)
	result = /obj/structure/fluff/psycross/baotha

/datum/crafting_recipe/roguetown/structures/psycross/necra
	name = "stone necra cross"
	reqs = list(/obj/item/natural/stone = 3)
	result = /obj/structure/fluff/psycross/crafted/necra

/datum/crafting_recipe/roguetown/structure/swing_door
	name = "swing door"
	result = /obj/structure/mineral_door/swing_door
	reqs = list(/obj/item/grown/log/tree/small = 2)
	skillcraft = /datum/skill/craft/carpentry

/datum/crafting_recipe/roguetown/structure/door
	name = "wooden door"
	result = /obj/structure/mineral_door/wood
	reqs = list(/obj/item/grown/log/tree/small = 2)
	skillcraft = /datum/skill/craft/carpentry

/datum/crafting_recipe/roguetown/structure/stonedoor
	name = "stone door"
	result = /obj/structure/mineral_door/wood/donjon/stone
	reqs = list(/obj/item/natural/stone = 2)
	verbage_simple = "build"
	verbage = "builds"
	skillcraft = /datum/skill/craft/masonry

/datum/crafting_recipe/roguetown/structure/donjon
	name = "metal door"
	result = /obj/structure/mineral_door/wood/donjon
	reqs = list(/obj/item/grown/log/tree/small = 1, /obj/item/ingot/iron = 2)
	verbage_simple = "build"
	verbage = "builds"
	skillcraft = /datum/skill/craft/carpentry

/datum/crafting_recipe/roguetown/structure/celldoor
	name = "cell door"
	result =  /obj/structure/mineral_door/bars
	reqs = list(/obj/item/ingot/iron = 2)
	verbage_simple = "build"
	verbage = "builds"
	skillcraft = /datum/skill/craft/engineering
	craftdiff = 1

/datum/crafting_recipe/roguetown/structure/doorbolt
	name = "wooden door (deadbolt)"
	result = /obj/structure/mineral_door/wood/deadbolt
	reqs = list(/obj/item/grown/log/tree/small = 2,
				/obj/item/grown/log/tree/stick = 1)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 2

/datum/crafting_recipe/roguetown/structure/fancydoor
	name = "fancy door"
	result = /obj/structure/mineral_door/wood/fancywood
	reqs = list(/obj/item/grown/log/tree/small = 2)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 3

/datum/crafting_recipe/roguetown/structure/glassdoor
	name = "Wooden Glass Door"
	result = /obj/structure/mineral_door/wood/window
	reqs = list(/obj/item/grown/log/tree/small = 2, /obj/item/natural/glass = 2)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 3

/datum/crafting_recipe/roguetown/structure/barrel
	name = "wooden barrel"
	result = /obj/structure/fermentation_keg/crafted
	reqs = list(/obj/item/grown/log/tree/small = 1)
	verbage_simple = "make"
	verbage = "makes"
	skillcraft = /datum/skill/craft/carpentry

/datum/crafting_recipe/roguetown/structure/display_stand
	name = "display stand"
	reqs = list(/obj/item/grown/log/tree/small = 2, /obj/item/grown/log/tree/stick = 2)
	result = /obj/structure/mannequin
	craftdiff = 2
	skillcraft = /datum/skill/craft/carpentry

/datum/crafting_recipe/roguetown/structure/mannequin_female
	name = "mannequin (female)"
	reqs = list(/obj/item/grown/log/tree/small = 2, /obj/item/grown/log/tree/stick = 2)
	result = /obj/structure/mannequin/male/female
	craftdiff = 2
	skillcraft = /datum/skill/craft/carpentry

/datum/crafting_recipe/roguetown/structure/mannequin_male
	name = "mannequin (male)"
	reqs = list(/obj/item/grown/log/tree/small = 2, /obj/item/grown/log/tree/stick = 2)
	result = /obj/structure/mannequin/male
	craftdiff = 2
	skillcraft = /datum/skill/craft/carpentry

/obj/structure/fermentation_keg/crafted
	sellprice = 6

/datum/crafting_recipe/roguetown/structure/meathook
	name = "meat hook"
	result = /obj/structure/meathook
	reqs = list(/obj/item/grown/log/tree = 2,
				/obj/item/rope = 1)
	skillcraft = /datum/skill/craft/crafting
	craftdiff = 2

/datum/crafting_recipe/roguetown/roguebin
	name = "wooden bin"
	result = /obj/item/roguebin
	reqs = list(/obj/item/grown/log/tree/small = 2)
	verbage_simple = "make"
	verbage = "makes"
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 0

/datum/crafting_recipe/roguetown/structure/chair
	name = "wooden chair"
	result = /obj/item/chair/rogue/crafted
	reqs = list(/obj/item/grown/log/tree/small = 1)
	skillcraft = /datum/skill/craft/carpentry

/datum/crafting_recipe/roguetown/structure/chairthrone
	name = "small throne"
	result = /obj/structure/chair/wood/rogue/throne
	reqs = list(/obj/item/natural/wood/plank = 2, /obj/item/natural/silk = 2)
	skillcraft = /datum/skill/craft/carpentry

/obj/item/chair/rogue/crafted

/datum/crafting_recipe/roguetown/structure/parkbenchleft
	name = "park bench (left)"
	result = /obj/structure/chair/hotspring_bench/left
	reqs = list(/obj/item/grown/log/tree/small = 1)
	skillcraft = /datum/skill/craft/carpentry

/datum/crafting_recipe/roguetown/structure/parkbenchmiddle
	name = "park bench (middle)"
	result = /obj/structure/chair/hotspring_bench
	reqs = list(/obj/item/grown/log/tree/small = 1)
	skillcraft = /datum/skill/craft/carpentry

/datum/crafting_recipe/roguetown/structure/parkbenchright
	name = "park bench (right)"
	result = /obj/structure/chair/hotspring_bench/right
	reqs = list(/obj/item/grown/log/tree/small = 1)
	skillcraft = /datum/skill/craft/carpentry

/datum/crafting_recipe/roguetown/structure/fancychair
	name = "fancy wooden chair"
	result = /obj/item/chair/rogue/fancy/crafted
	reqs = list(/obj/item/grown/log/tree/small = 1,
				/obj/item/natural/silk = 1)
	skillcraft = /datum/skill/craft/carpentry

/obj/item/chair/rogue/fancy/crafted

/datum/crafting_recipe/roguetown/structure/stool
	name = "wooden stool"
	result = /obj/item/chair/stool/bar/rogue/crafted
	reqs = list(/obj/item/grown/log/tree/small = 1)
	skillcraft = /datum/skill/craft/carpentry

/obj/item/chair/stool/bar/rogue/crafted

/datum/crafting_recipe/roguetown/structure/anvil
	name = "anvil"
	result = /obj/machinery/anvil
	reqs = list(/obj/item/ingot/iron = 1)
	skillcraft = /datum/skill/craft/blacksmithing
	verbage_simple = "forge"
	verbage = "forges"

/datum/crafting_recipe/roguetown/structure/smelter
	name = "ore furnace"
	result = /obj/machinery/light/rogue/smelter
	reqs = list(/obj/item/natural/stone = 4,
			/obj/item/rogueore/coal = 1)
	verbage_simple = "build"
	verbage = "builds"
	craftsound = null

/datum/crafting_recipe/roguetown/structure/smelterhiron
	name = "iron bloomery"
	result = /obj/machinery/light/rogue/smelter/hiron
	reqs = list(/obj/item/natural/stone = 7,
			/obj/item/rogueore/coal = 2,
			/obj/item/rogueore/iron = 1)
	verbage_simple = "build"
	verbage = "builds"
	craftsound = null

/datum/crafting_recipe/roguetown/structure/smelterbronze
	name = "bronze melter"
	result = /obj/machinery/light/rogue/smelter/bronze
	reqs = list(/obj/item/natural/stone = 6,
			/obj/item/rogueore/coal = 1,
			/obj/item/rogueore/iron = 1)
	verbage_simple = "build"
	verbage = "builds"
	craftsound = null

/datum/crafting_recipe/roguetown/structure/greatsmelter
	name = "great furnace"
	result = /obj/machinery/light/rogue/smelter/great
	reqs = list(/obj/item/ingot/iron = 2,
				/obj/item/riddleofsteel = 1,
				/obj/item/rogueore/coal = 1)
	verbage_simple = "build"
	verbage = "builds"
	craftsound = null
	craftdiff = 2

/datum/crafting_recipe/roguetown/structure/forge
	name = "forge"
	result = /obj/machinery/light/rogue/forge
	reqs = list(/obj/item/natural/stone = 4,
				/obj/item/rogueore/coal = 1)
	verbage_simple = "build"
	verbage = "builds"
	craftsound = null

/datum/crafting_recipe/roguetown/structure/sharpwheel
	name = "sharpening wheel"
	result = /obj/structure/fluff/grindwheel
	reqs = list(/obj/item/ingot/iron = 1,
				/obj/item/natural/stone = 1)
	skillcraft = /datum/skill/craft/blacksmithing
	verbage_simple = "build"
	verbage = "builds"
	craftsound = null


/datum/crafting_recipe/roguetown/structure/art_table
	name = "artificer table"
	result = /obj/machinery/artificer_table
	reqs = list(/obj/item/natural/wood/plank = 1)
	skillcraft = /datum/skill/craft/engineering
	verbage_simple = "constructs"
	verbage = "constructs"

/datum/crafting_recipe/roguetown/structure/loom
	name = "loom"
	result = /obj/machinery/loom
	reqs = list(/obj/item/grown/log/tree/small = 2,
				/obj/item/grown/log/tree/stick = 2,
				/obj/item/natural/fibers = 2)
	craftdiff = 2

/datum/crafting_recipe/roguetown/structure/alch
	name = "alchemy station"
	result = /obj/structure/fluff/alch
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/stone = 4,
				/obj/item/grown/log/tree/small = 1)
	skillcraft = /datum/skill/craft/alchemy
	craftdiff = 0
	verbage_simple = "assemble"
	verbage = "assembles"

/datum/crafting_recipe/roguetown/structure/dyestation
	name = "dye station"
	result = /obj/machinery/gear_painter
	reqs = list(/obj/item/natural/stone = 2)
	verbage_simple = "make"
	verbage = "makes"
	craftdiff = 0
/*
/datum/crafting_recipe/roguetown/structure/stairs
	name = "stairs (up)"
	result = /obj/structure/stairs
	reqs = list(/obj/item/grown/log/tree/small = 1)

	verbage = "constructs"
	craftsound = 'sound/foley/Building-01.ogg'
	ontile = TRUE

/datum/crafting_recipe/roguetown/structure/stairs/TurfCheck(mob/user, turf/T)
	var/turf/checking = get_step_multiz(T, UP)
	if(!checking)
		return FALSE
	if(!istype(checking,/turf/open/transparent/openspace))
		return FALSE
	checking = get_step(checking, user.dir)
	if(!checking)
		return FALSE
	if(!isopenturf(checking))
		return FALSE
	if(istype(checking,/turf/open/transparent/openspace))
		return FALSE
	for(var/obj/structure/S in checking)
		if(istype(S, /obj/structure/stairs))
			return FALSE
		if(S.density)
			return FALSE
	return TRUE
*/
/datum/crafting_recipe/roguetown/structure/stairsd
	name = "wooden stairs (down)"
	result = /obj/structure/stairs/d
	reqs = list(/obj/item/grown/log/tree/small = 2)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 2
	ontile = TRUE

/datum/crafting_recipe/roguetown/structure/stairsd/TurfCheck(mob/user, turf/T)
	var/turf/checking = get_step(T, user.dir)
	if(!checking)
		return FALSE
	if(!istype(checking,/turf/open/transparent/openspace))
		return FALSE
	checking = get_step_multiz(checking, DOWN)
	if(!checking)
		return FALSE
	if(!isopenturf(checking))
		return FALSE
	if(istype(checking,/turf/open/transparent/openspace))
		return FALSE
	for(var/obj/structure/S in checking)
		if(istype(S, /obj/structure/stairs))
			return FALSE
		if(S.density)
			return FALSE
	return TRUE

/datum/crafting_recipe/roguetown/structure/stonestairsd
	name = "stone stairs (down)"
	result = /obj/structure/stairs/stone/d
	reqs = list(/obj/item/natural/stone = 2)
	skillcraft = /datum/skill/craft/masonry
	craftdiff = 2
	verbage_simple = "builds"
	verbage = "builds"
	ontile = TRUE

/datum/crafting_recipe/roguetown/structure/stonestairsd/TurfCheck(mob/user, turf/T)
	var/turf/checking = get_step(T, user.dir)
	if(!checking)
		return FALSE
	if(!istype(checking,/turf/open/transparent/openspace))
		return FALSE
	checking = get_step_multiz(checking, DOWN)
	if(!checking)
		return FALSE
	if(!isopenturf(checking))
		return FALSE
	if(istype(checking,/turf/open/transparent/openspace))
		return FALSE
	for(var/obj/structure/S in checking)
		if(istype(S, /obj/structure/stairs))
			return FALSE
		if(S.density)
			return FALSE
	return TRUE

/datum/crafting_recipe/roguetown/structure/bordercorner
	name = "border corner"
	result = /obj/structure/fluff/railing/corner
	reqs = list(/obj/item/natural/wood/plank = 1)
	ontile = TRUE
	skillcraft = /datum/skill/craft/carpentry
	buildsame = TRUE
	diagonal = TRUE
	craftdiff = 1

/datum/crafting_recipe/roguetown/structure/border
	name = "border"
	result = /obj/structure/fluff/railing/border
	reqs = list(/obj/item/natural/wood/plank = 1)
	ontile = TRUE
	skillcraft = /datum/skill/craft/carpentry
	buildsame = TRUE
	craftdiff = 1

/datum/crafting_recipe/roguetown/structure/railing
	name = "railing"
	result = /obj/structure/fluff/railing/wood
	reqs = list(/obj/item/grown/log/tree/stick = 2)
	ontile = TRUE
	skillcraft = /datum/skill/craft/carpentry
	buildsame = TRUE

/datum/crafting_recipe/roguetown/structure/wallshelf
	name = "wall shelf (1 plank)"
	result = /obj/structure/rack/rogue/shelf
	reqs = list(/obj/item/natural/wood/plank = 1)
	wallcraft = TRUE
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 2

/datum/crafting_recipe/roguetown/structure/mineshaft_support
	name = "mineshaft support"
	result = /obj/structure/barricade/mineshaft
	reqs = list(/obj/item/grown/log/tree/small = 1)
	ontile = TRUE
	verbage_simple = "set up"
	verbage = "sets up"
	buildsame = TRUE

/datum/crafting_recipe/roguetown/structure/fence
	name = "palisade (stakes)"
	result = /obj/structure/fluff/railing/fence
	reqs = list(/obj/item/grown/log/tree/stake = 2)
	ontile = TRUE
	verbage_simple = "set up"
	verbage = "sets up"
	buildsame = TRUE

/datum/crafting_recipe/roguetown/structure/headstake
	name = "head stake"
	result = /obj/structure/fluff/headstake
	reqs = list(/obj/item/grown/log/tree/stake = 1,
				/obj/item/bodypart/head = 1)
	parts = list(/obj/item/bodypart/head = 1,
			/obj/item/grown/log/tree/stake = 1)
	verbage_simple = "set up"
	verbage = "sets up"
	craftdiff = 0


/datum/crafting_recipe/roguetown/structure/fencealt
	name = "palisade (log)"
	result = /obj/structure/fluff/railing/fence
	reqs = list(/obj/item/grown/log/tree/small = 1)
	ontile = TRUE
	verbage_simple = "set up"
	verbage = "sets up"
	buildsame = TRUE

/datum/crafting_recipe/roguetown/structure/rack
	name = "rack"
	result = /obj/structure/rack/rogue
	reqs = list(/obj/item/grown/log/tree/stick = 3)
	craftdiff = 0

/datum/crafting_recipe/roguetown/structure/chest
	name = "chest"
	result = /obj/structure/closet/crate/chest/crafted
	reqs = list(/obj/item/grown/log/tree/small = 1)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 0

/obj/structure/closet/crate/chest/crafted
	keylock = FALSE
	sellprice = 6

/datum/crafting_recipe/roguetown/structure/closet
	name = "closet"
	result = /obj/structure/closet/crate/roguecloset
	reqs = list(/obj/item/grown/log/tree/small = 2)
	skillcraft = /datum/skill/craft/carpentry

/datum/crafting_recipe/roguetown/structure/coffin
	name = "wooden coffin"
	result = /obj/structure/closet/crate/coffin
	reqs = list(/obj/item/grown/log/tree/small = 2)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 1

/datum/crafting_recipe/roguetown/structure/sleepcoffin
	name = "sleep coffin"
	result = /obj/structure/closet/crate/coffin/vampire
	reqs = list(/obj/item/natural/wood/plank = 2, /obj/item/natural/silk = 1)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 0 // I don't like lickers or wretches. but they cannot make this by default to even level up. I guess fair is fair. changed to 0

/obj/structure/closet/crate/roguecloset/crafted
	sellprice = 6

/datum/crafting_recipe/roguetown/structure/campfire
	name = "campfire"
	result = /obj/machinery/light/rogue/campfire
	reqs = list(/obj/item/grown/log/tree/stick = 2)
	verbage_simple = "build"
	verbage = "builds"
	craftdiff = 0

/datum/crafting_recipe/roguetown/structure/densefire
	name = "greater campfire"
	result = /obj/machinery/light/rogue/campfire/densefire
	reqs = list(/obj/item/grown/log/tree/stick = 2,
				/obj/item/natural/stone = 2)
	verbage_simple = "build"
	verbage = "builds"

/datum/crafting_recipe/roguetown/structure/wooden_spit
	name = "wooden spit"
	result = /obj/machinery/light/rogue/hearth/wooden_spit
	reqs = list(/obj/item/grown/log/tree/stick = 2)
	structurecraft = /obj/machinery/light/rogue/campfire
	ignoredensity = TRUE
	verbage_simple = "set up"
	verbage = "sets up"
	craftdiff = 0

/datum/crafting_recipe/roguetown/structure/wooden_spit/TurfCheck(mob/user, turf/T)
	for(var/obj/machinery/light/rogue/campfire/fire in T)
		if(fire.can_support_spit)
			return TRUE
	return FALSE

/datum/crafting_recipe/roguetown/structure/cookpit
	name = "hearth"
	result = /obj/machinery/light/rogue/hearth
	reqs = list(/obj/item/grown/log/tree/stick = 1,
				/obj/item/natural/stone = 3)
	verbage_simple = "build"
	verbage = "builds"

/datum/crafting_recipe/roguetown/structure/brazier
	name = "brazier"
	result = /obj/machinery/light/rogue/firebowl/stump
	reqs = list(/obj/item/grown/log/tree/small = 1,
				/obj/item/rogueore/coal = 1)
	verbage_simple = "assembles"
	verbage = "assembles"

/datum/crafting_recipe/roguetown/structure/standing
	name = "standing fire"
	result = /obj/machinery/light/rogue/firebowl/standing
	reqs = list(/obj/item/natural/stone = 1,
				/obj/item/rogueore/coal = 1)

/datum/crafting_recipe/roguetown/structure/standingblue
	name = "standing blue fire"
	result = /obj/machinery/light/rogue/firebowl/standing/blue
	reqs = list(/obj/item/natural/stone = 1,
				/obj/item/rogueore/coal = 1,
				/obj/item/ash = 1)

/datum/crafting_recipe/roguetown/structure/oven
	name = "oven"
	result = /obj/machinery/light/rogue/oven
	reqs = list(/obj/item/grown/log/tree/small = 1,
				/obj/item/natural/stone = 3)
	verbage_simple = "build"
	verbage = "builds"
	skillcraft = /datum/skill/craft/masonry
	wallcraft = TRUE

/datum/crafting_recipe/roguetown/structure/tanningrack
	name = "drying rack (3 sticks)"
	result = /obj/machinery/tanningrack
	reqs = list(/obj/item/grown/log/tree/stick = 3)
	craftdiff = 0

/datum/crafting_recipe/roguetown/structure/strawbed
	name = "bed, straw"
	result = /obj/structure/bed/rogue/shit
	reqs = list(/obj/item/grown/log/tree/small = 1,
				/obj/item/natural/fibers = 1)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 0

/datum/crafting_recipe/roguetown/structure/bed
	name = "bed, nice"
	result = /obj/structure/bed/rogue/inn
	reqs = list(/obj/item/grown/log/tree/small = 2,
				/obj/item/natural/cloth = 2)
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 1

/datum/crafting_recipe/roguetown/structure/woolbed
	name = "bed, wood"
	result = /obj/structure/bed/rogue/inn/wool
	reqs = list(/obj/item/grown/log/tree/small = 2,
				/obj/item/natural/cloth = 1)
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 1

/datum/crafting_recipe/roguetown/structure/doublebed
	name = "bed, double nice"
	result = /obj/structure/bed/rogue/inn/double
	reqs = list(/obj/item/grown/log/tree/small = 3,
				/obj/item/natural/cloth = 4)
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 2


/datum/crafting_recipe/roguetown/structure/wooldoublebed
	name = "bed, double wool"
	result = /obj/structure/bed/rogue/inn/wooldouble
	reqs = list(/obj/item/grown/log/tree/small = 3,
				/obj/item/natural/cloth = 3)
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 2

/datum/crafting_recipe/roguetown/structure/table
	name = "wooden table (1 small log)"
	result = /obj/structure/table/wood/crafted
	reqs = list(/obj/item/grown/log/tree/small = 1)
	skillcraft = /datum/skill/craft/carpentry

/datum/crafting_recipe/roguetown/structure/fancytableblack
	name = "fancy wooden table(black)"
	result = /obj/structure/table/wood/fancy/black
	reqs = list(/obj/item/natural/wood/plank = 1, /obj/item/natural/silk = 1)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 3

/datum/crafting_recipe/roguetown/structure/fancytableblue
	name = "fancy wooden table(blue)"
	result = /obj/structure/table/wood/fancy/blue
	reqs = list(/obj/item/natural/wood/plank = 1, /obj/item/natural/silk = 1)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 3

/datum/crafting_recipe/roguetown/structure/fancytablecyan
	name = "fancy wooden table(cyan)"
	result = /obj/structure/table/wood/fancy/cyan
	reqs = list(/obj/item/natural/wood/plank = 1, /obj/item/natural/silk = 1)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 3

/datum/crafting_recipe/roguetown/structure/fancytablegreen
	name = "fancy wooden table(green)"
	result = /obj/structure/table/wood/fancy/green
	reqs = list(/obj/item/natural/wood/plank = 1, /obj/item/natural/silk = 1)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 3

/datum/crafting_recipe/roguetown/structure/fancytableorange
	name = "fancy wooden table(orange)"
	result = /obj/structure/table/wood/fancy/orange
	reqs = list(/obj/item/natural/wood/plank = 1, /obj/item/natural/silk = 1)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 3

/datum/crafting_recipe/roguetown/structure/fancytablepurple
	name = "fancy wooden table(purple)"
	result = /obj/structure/table/wood/fancy/purple
	reqs = list(/obj/item/natural/wood/plank = 1, /obj/item/natural/silk = 1)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 3

/datum/crafting_recipe/roguetown/structure/fancytablered
	name = "fancy wooden table(red)"
	result = /obj/structure/table/wood/fancy/red
	reqs = list(/obj/item/natural/wood/plank = 1, /obj/item/natural/silk = 1)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 3

/datum/crafting_recipe/roguetown/structure/fancytableroyalblack
	name = "fancy wooden table(royal black)"
	result = /obj/structure/table/wood/fancy/royalblack
	reqs = list(/obj/item/natural/wood/plank = 1, /obj/item/natural/silk = 1)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 4

/datum/crafting_recipe/roguetown/structure/fancytableroyalblue
	name = "fancy wooden table(royal blue)"
	result = /obj/structure/table/wood/fancy/royalblue
	reqs = list(/obj/item/natural/wood/plank = 1, /obj/item/natural/silk = 1)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 4

/datum/crafting_recipe/roguetown/structure/longtable
	name = "nice long table (2 planks)"
	result = /obj/structure/table/wood/long_table
	reqs = list(/obj/item/natural/wood/plank = 2)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 4

/datum/crafting_recipe/roguetown/structure/longtablealt
	name = "nice long table(middle) (2 planks)"
	result = /obj/structure/table/wood/long_table/mid/alt
	reqs = list(/obj/item/natural/wood/plank = 2)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 4

/datum/crafting_recipe/roguetown/structure/largetable
	name = "large table (2 planks)"
	result = /obj/structure/table/wood/large_table
	reqs = list(/obj/item/natural/wood/plank = 2)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 3

/datum/crafting_recipe/roguetown/structure/operatingtable
	name = "operating table (2 small logs)"
	result = /obj/structure/table/optable
	reqs = list(/obj/item/grown/log/tree/small = 2)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 2

/datum/crafting_recipe/roguetown/structure/stonetable
	name = "stone table (1 stone)"
	result = /obj/structure/table/church
	reqs = list(/obj/item/natural/stone = 1)
	verbage_simple = "build"
	verbage = "builds"
	skillcraft = /datum/skill/craft/masonry

/datum/crafting_recipe/roguetown/structure/finestonetable
	name = "fine stone table (1 stone block)"
	result = /obj/structure/table/finestone
	reqs = list(/obj/item/natural/stoneblock = 1)
	verbage_simple = "build"
	verbage = "builds"
	skillcraft = /datum/skill/craft/masonry
	craftdiff = 3

/datum/crafting_recipe/roguetown/structure/millstone
	name = "millstone"
	result = /obj/item/millstone
	reqs = list(/obj/item/natural/stone = 3)
	verbage = "assembles"
	craftsound = null
	skillcraft = /datum/skill/craft/masonry


/datum/crafting_recipe/roguetown/structure/trapdoor/TurfCheck(mob/user, turf/T)
	if(istype(T,/turf/open/transparent/openspace))
		return TRUE
	if(istype(T,/turf/open/lava))
		return FALSE
	return ..()

/datum/crafting_recipe/roguetown/structure/floorgrille
	name = "floorgrille"
	result = /obj/structure/bars/grille
	reqs = list(/obj/item/ingot/iron = 1,
					/obj/item/roguegear/bronze = 1)
	verbage_simple = "engineer"
	verbage = "engineers"
	skillcraft = /datum/skill/craft/engineering
	craftdiff = 3

/datum/crafting_recipe/roguetown/structure/floorgrille/TurfCheck(mob/user, turf/T)
	if(istype(T,/turf/open/transparent/openspace))
		return TRUE
	if(istype(T,/turf/open/lava))
		return FALSE
	return ..()


/datum/crafting_recipe/roguetown/structure/sign
	name = "custom sign"
	result = /obj/structure/fluff/customsign
	reqs = list(/obj/item/grown/log/tree/small = 1)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 1

//icon signs

/datum/crafting_recipe/roguetown/structure/sign/zizoiconsign
	name = "wooden zizo sign (1 small log)"
	result = /obj/structure/fluff/iconsign/zizosign
	reqs = list(/obj/item/grown/log/tree/small = 1)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 1

/datum/crafting_recipe/roguetown/structure/sign/psydoniconsign
	name = "wooden psydon sign (1 small log)"
	result = /obj/structure/fluff/iconsign/psycrosssign
	reqs = list(/obj/item/grown/log/tree/small = 1)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 1

/datum/crafting_recipe/roguetown/structure/sign/eaglesign
	name = "wooden eagle sign (1 small log)"
	result = /obj/structure/fluff/iconsign/eaglesign
	reqs = list(/obj/item/grown/log/tree/small = 1)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 1

/datum/crafting_recipe/roguetown/structure/sign/spidersign
	name = "wooden spider sign (1 small log)"
	result = /obj/structure/fluff/iconsign/spidersign
	reqs = list(/obj/item/grown/log/tree/small = 1)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 1

/datum/crafting_recipe/roguetown/structure/sign/smithsign
	name = "wooden smith sign (1 small log)"
	result = /obj/structure/fluff/iconsign/smithsign
	reqs = list(/obj/item/grown/log/tree/small = 1)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 1

/datum/crafting_recipe/roguetown/structure/sign/innsign
	name = "wooden inn sign (1 small log)"
	result = /obj/structure/fluff/iconsign/innsign
	reqs = list(/obj/item/grown/log/tree/small = 1)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 1

/datum/crafting_recipe/roguetown/structure/sign/elksign
	name = "wooden elk sign (1 small log)"
	result = /obj/structure/fluff/iconsign/elksign
	reqs = list(/obj/item/grown/log/tree/small = 1)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 1

/datum/crafting_recipe/roguetown/structure/sign/skullsign
	name = "wooden skull sign (1 small log)"
	result = /obj/structure/fluff/iconsign/skullsign
	reqs = list(/obj/item/grown/log/tree/small = 1)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 1

// end of icon signs

/datum/crafting_recipe/roguetown/structure/dummy
	name = "training dummy"
	result = /obj/structure/fluff/statue/tdummy
	reqs = list(/obj/item/grown/log/tree/small = 1,
				/obj/item/grown/log/tree/stick = 1,
				/obj/item/natural/fibers = 1)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 1



/datum/crafting_recipe/roguetown/structure/wallladder
	name = "wall ladder"
	result = /obj/structure/wallladder
	reqs = list(/obj/item/grown/log/tree/small = 1)
	skillcraft = /datum/skill/craft/carpentry
	wallcraft = TRUE
	craftdiff = 2

/datum/crafting_recipe/roguetown/structure/torchholder
	name = "sconce"
	result = /obj/machinery/light/rogue/torchholder
	reqs = list(/obj/item/natural/stone = 2)
	verbage_simple = "build"
	verbage = "builds"
	skillcraft = /datum/skill/craft/masonry
	wallcraft = TRUE
	craftdiff = 0

/datum/crafting_recipe/roguetown/structure/stonelantern
	name = "stone lantern on ground"
	result = /obj/machinery/light/rogue/torchholder/hotspring
	reqs = list(/obj/item/natural/stone = 2)
	verbage_simple = "build"
	verbage = "builds"
	wallcraft = FALSE
	skillcraft = /datum/skill/craft/masonry

/datum/crafting_recipe/roguetown/structure/stonelanternstanding
	name = "stone lantern standing"
	result = /obj/machinery/light/rogue/torchholder/hotspring/standing
	reqs = list(/obj/item/natural/stone = 2)
	verbage_simple = "build"
	verbage = "builds"
	wallcraft = FALSE
	skillcraft = /datum/skill/craft/masonry

/datum/crafting_recipe/roguetown/structure/wallcandle
	name = "wall candles"
	result = /obj/machinery/light/rogue/candle
	reqs = list(/obj/item/natural/stone = 1, /obj/item/candle/yellow = 1)
	verbage_simple = "build"
	verbage = "builds"
	skillcraft = /datum/skill/craft/masonry
	wallcraft = TRUE
	craftdiff = 0

/datum/crafting_recipe/roguetown/structure/wallcandleblue
	name = "wall candles blue"
	result = /obj/machinery/light/rogue/candle/blue
	reqs = list(/obj/item/natural/stone = 1, /obj/item/candle/yellow = 1, /obj/item/ash = 1)
	verbage_simple = "build"
	verbage = "builds"
	skillcraft = /datum/skill/craft/masonry
	wallcraft = TRUE
	craftdiff = 0

/datum/crafting_recipe/roguetown/structure/stonewalldeco
	name = "stone wall decoration"
	result = /obj/structure/fluff/walldeco/stone
	reqs = list(/obj/item/natural/stone = 1)
	verbage_simple = "build"
	verbage = "builds"
	skillcraft = /datum/skill/craft/masonry
	wallcraft = TRUE
	craftdiff = 2

// SCOM is not constructable, only the receive only version is constructable to prevent unactionable sneeding.
/datum/crafting_recipe/roguetown/structure/rcom
	name = "RCOM"
	result = /obj/structure/roguemachine/scomm/receive_only
	reqs = list(/obj/item/ingot/iron = 1,
					/obj/item/reagent_containers/food/snacks/smallrat = 1)
	verbage_simple = "assemble"
	verbage = "assembles"
	skillcraft = /datum/skill/magic/arcane
	craftdiff = 3
	wallcraft = TRUE
	ontile = TRUE

/datum/crafting_recipe/roguetown/structure/cauldronalchemy
	name = "alchemy cauldron"
	result = /obj/machinery/light/rogue/cauldron
	reqs = list(/obj/item/grown/log/tree/stick = 2, /obj/item/natural/stone = 3, /obj/item/reagent_containers/glass/bucket/pot/stone = 1) // changed to ore because this can be bought or mined. witches or even doctors who dont get a house get badly screwed over not having this.
	verbage_simple = "assemble"
	verbage = "assembles"
	skillcraft = /datum/skill/craft/alchemy
	craftdiff = 1

/datum/crafting_recipe/roguetown/structure/ceramicswheel
	name = "potter's wheel"
	result = /obj/structure/fluff/ceramicswheel
	reqs = list(/obj/item/natural/stone = 2, /obj/item/grown/log/tree/small = 2, /obj/item/cooking/platter = 1) // changed to platter. not always artificer to make cogs or anyone to even make bronze.
	verbage_simple = "construct"
	craftdiff = 2
	verbage = "constructs"

/datum/crafting_recipe/roguetown/structure/bearrug
	name = "bearpelt rug"
	result = /obj/structure/bearpelt
	reqs = list(/obj/item/natural/fur/direbear = 2, /obj/item/natural/head/direbear = 1)
	craftdiff = 0

/datum/crafting_recipe/roguetown/structure/foxrug
	name = "foxpelt rug"
	result = /obj/structure/foxpelt
	reqs = list(/obj/item/natural/fur/fox = 2, /obj/item/natural/head/fox = 1)
	craftdiff = 0

/datum/crafting_recipe/roguetown/structure/bobcatrug
	name = "lynxpelt rug"
	result = /obj/structure/bobcatpelt
	reqs = list(/obj/item/natural/fur/bobcat = 2)	//Gives no head for lynx, plus it's the smallest rug anyway.
	craftdiff = 0

/datum/crafting_recipe/roguetown/structure/curtain
	name = "curtain"
	result = /obj/structure/curtain
	reqs = list(/obj/item/natural/cloth = 2)
	craftdiff = 0
	ignoredensity = TRUE

/datum/crafting_recipe/roguetown/structure/curtaindirectional
	name = "curtain (directional)"
	result = /obj/structure/curtain/directional/crafted
	reqs = list(/obj/item/natural/cloth = 2)
	craftdiff = 1
	ignoredensity = TRUE

/datum/crafting_recipe/roguetown/structure/curtainblack
	name = "curtain(black)"
	result = /obj/structure/curtain/black
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/natural/silk= 1 )
	craftdiff = 3
	ignoredensity = TRUE

/datum/crafting_recipe/roguetown/structure/curtainblue
	name = "curtain(blue)"
	result = /obj/structure/curtain/blue
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/natural/silk= 1 )
	craftdiff = 3
	ignoredensity = TRUE

/datum/crafting_recipe/roguetown/structure/curtainbrown
	name = "curtain(brown)"
	result = /obj/structure/curtain/brown
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/natural/silk= 1 )
	craftdiff = 3
	ignoredensity = TRUE

/datum/crafting_recipe/roguetown/structure/curtaingreen
	name = "curtain(green)"
	result = /obj/structure/curtain/green
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/natural/silk= 1 )
	craftdiff = 3
	ignoredensity = TRUE

/datum/crafting_recipe/roguetown/structure/curtainmagenta
	name = "curtain(magenta)"
	result = /obj/structure/curtain/magenta
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/natural/silk= 1 )
	craftdiff = 3
	ignoredensity = TRUE

/datum/crafting_recipe/roguetown/structure/curtainpurple
	name = "curtain(purple)"
	result = /obj/structure/curtain/purple
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/natural/silk= 1 )
	craftdiff = 3
	ignoredensity = TRUE

/datum/crafting_recipe/roguetown/structure/curtainred
	name = "curtain(red)"
	result = /obj/structure/curtain/red
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/natural/silk= 1 )
	craftdiff = 3
	ignoredensity = TRUE

/datum/crafting_recipe/roguetown/structure/apiary
	name = "apiary"
	result = /obj/structure/apiary
	reqs = list(/obj/item/grown/log/tree/small = 2, /obj/item/grown/log/tree/stick = 4)
	verbage_simple = "build"
	verbage = "builds"
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 2

// Here for now until we get a new file for anything trap related.
/datum/crafting_recipe/roguetown/structure/spike_pit
	name = "spike pit (Dirt Floor needed)"
	result = list(/obj/structure/spike_pit)
	tools = list(/obj/item/rogueweapon/shovel = 1)
	reqs = list(/obj/item/grown/log/tree/stake = 3)
	skillcraft = /datum/skill/craft/crafting
	craftdiff = 1	//Low skill, but at least some. Kinda decently strong after all w/ combat.

/datum/crafting_recipe/roguetown/structure/spike_pit/TurfCheck(mob/user, turf/T)
	var/turf/to_check = get_step(user.loc, user.dir)
	if(!istype(to_check, /turf/open/floor/rogue/dirt))
		to_chat(user, span_info("I need a dirt floor to do this."))
		return FALSE
	for(var/obj/O in T.contents)
		if(istype(O, /obj/structure/spike_pit))
			to_chat(user, span_info("There's already a pit of spikes here."))
			return FALSE
	return TRUE

/datum/crafting_recipe/roguetown/structure/wicker
	name = "wicker basket"
	result = /obj/structure/closet/crate/chest/wicker
	reqs = list(/obj/item/grown/log/tree/stick = 4,
				/obj/item/natural/fibers = 3)
	verbage_simple = "weave"
	verbage = "weaves"
	craftdiff = 0

/datum/crafting_recipe/roguetown/structure/noose
	name = "noose"
	result = /obj/structure/noose
	reqs = list(/obj/item/rope = 1)
	craftdiff = 1
	verbage = "tie"
	craftsound = 'sound/foley/noose_idle.ogg'
	ontile = TRUE

/datum/crafting_recipe/roguetown/structure/noose/TurfCheck(mob/user, turf/T)
	var/turf/checking = get_step_multiz(T, UP)
	if(!checking)
		return TRUE // Letting you craft in centcom Z-level (bandit/vampire/wretch camps)
	if(!isopenturf(checking))
		return FALSE
	if(istype(checking, /turf/open/transparent/openspace))
		return FALSE
	return TRUE

/datum/crafting_recipe/roguetown/structure/gallows
	name = "gallows"
	result = /obj/structure/noose/gallows
	reqs = list(/obj/item/rope = 1, /obj/item/grown/log/tree/small = 2)
	craftdiff = 2
	craftsound = 'sound/foley/Building-01.ogg'
	ontile = TRUE

/datum/crafting_recipe/roguetown/structure/pillory
	name = "pillory"
	result = /obj/structure/pillory
	reqs = list(/obj/item/ingot/iron = 1, /obj/item/grown/log/tree/small = 1)
	craftdiff = 2
	craftsound = 'sound/foley/Building-01.ogg'
	ontile = TRUE

// Sofas and other furnishing

/datum/crafting_recipe/roguetown/structure/couchleft
	name = "couch (left)"
	result = /obj/structure/chair/bench/couch
	reqs = list(/obj/item/natural/wood/plank = 3,
				/obj/item/natural/silk = 2)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 4

/datum/crafting_recipe/roguetown/structure/couchright
	name = "couch (right)"
	result = /obj/structure/chair/bench/couch/r
	reqs = list(/obj/item/natural/wood/plank = 3,
				/obj/item/natural/silk = 2)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 4

/datum/crafting_recipe/roguetown/structure/blackcouchleft
	name = "black couch (left)"
	result = /obj/structure/chair/bench/couchablack
	reqs = list(/obj/item/natural/wood/plank = 3,
				/obj/item/natural/silk = 2)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 4

/datum/crafting_recipe/roguetown/structure/blackcouchright
	name = "black couch (right)"
	result = /obj/structure/chair/bench/couchablack/r
	reqs = list(/obj/item/natural/wood/plank = 3,
				/obj/item/natural/silk = 2)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 4

/datum/crafting_recipe/roguetown/structure/ultimacouchleft
	name = "ultima couch (left)"
	result = /obj/structure/chair/bench/ultimacouch
	reqs = list(/obj/item/natural/wood/plank = 3,
				/obj/item/natural/silk = 2)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 4

/datum/crafting_recipe/roguetown/structure/ultimacouchright
	name = "ultima couch (right)"
	result = /obj/structure/chair/bench/ultimacouch/r
	reqs = list(/obj/item/natural/wood/plank = 3,
				/obj/item/natural/silk = 2)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 4

/datum/crafting_recipe/roguetown/structure/altcouchleft
	name = "couch alt (left)"
	result = /obj/structure/chair/bench/coucha
	reqs = list(/obj/item/natural/wood/plank = 3,
				/obj/item/natural/silk = 2)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 4

/datum/crafting_recipe/roguetown/structure/altcouchright
	name = "couch alt (right)"
	result = /obj/structure/chair/bench/coucha/r
	reqs = list(/obj/item/natural/wood/plank = 3,
				/obj/item/natural/silk = 2)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 4

/datum/crafting_recipe/roguetown/structure/magentacouchleft
	name = "magenta couch (left)"
	result = /obj/structure/chair/bench/couchamagenta
	reqs = list(/obj/item/natural/wood/plank = 3,
				/obj/item/natural/silk = 2)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 4

/datum/crafting_recipe/roguetown/structure/magentacouchright
	name = "magenta couch (right)"
	result = /obj/structure/chair/bench/couchamagenta/r
	reqs = list(/obj/item/natural/wood/plank = 3,
				/obj/item/natural/silk = 2)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 4

/datum/crafting_recipe/roguetown/structure/fireplace
	name = "fireplace (north)"
	result = /obj/machinery/light/rogue/campfire/fireplace/crafted
	reqs = list(/obj/item/grown/log/tree/small = 1,
				/obj/item/natural/stoneblock = 3)
	verbage_simple = "build"
	verbage = "builds"
	skillcraft = /datum/skill/craft/masonry
	wallcraft = TRUE

/datum/crafting_recipe/roguetown/structure/fireplace/blue
	name = "blue fireplace (north)"
	result = /obj/machinery/light/rogue/campfire/fireplace/crafted/blue
	reqs = list(/obj/item/grown/log/tree/small = 1,
				/obj/item/natural/stoneblock = 3,
				/obj/item/rogueore/copper = 1) //did you know that copper not only can produce green fire but blue too in high concentration?

/datum/crafting_recipe/roguetown/structure/mirror
	name = "mirror (north)"
	result = /obj/structure/mirror
	reqs = list(/obj/item/natural/wood/plank = 2,
				/obj/item/ingot/iron = 1,
				/obj/item/natural/glass = 1)
	skillcraft = /datum/skill/craft/carpentry
	verbage = "constructs"
	wallcraft = TRUE
	craftdiff = 4

/datum/crafting_recipe/roguetown/structure/fancymirror
	name = "fancy mirror (north)"
	result = /obj/structure/mirror/fancy
	reqs = list(/obj/item/natural/wood/plank = 1,
				/obj/item/ingot/silver = 1,
				/obj/item/ingot/gold = 1,
				/obj/item/natural/glass = 1)
	skillcraft = /datum/skill/craft/carpentry
	wallcraft = TRUE
	craftdiff = 5

/datum/crafting_recipe/roguetown/structure/floorclock
	name = "floor clock (anchored)"
	result = /obj/structure/fluff/clock
	reqs = list(/obj/item/natural/wood/plank = 2,/obj/item/roguegear/bronze = 1, /obj/item/ingot/iron = 1)
	skillcraft = /datum/skill/craft/engineering
	craftdiff = 2

/datum/crafting_recipe/roguetown/structure/wallclock
	name = "wall clock (north)"
	result = /obj/structure/fluff/wallclock
	reqs = list(/obj/item/natural/wood/plank = 2,/obj/item/roguegear/bronze = 1, /obj/item/ingot/iron = 1)
	skillcraft = /datum/skill/craft/engineering
	craftdiff = 2
	wallcraft = TRUE

/datum/crafting_recipe/roguetown/structure/drawer1// oh boy time to add drawers for all five of them, drawers are randomized and theres five different sprites that are all unique enough
	name = "long dresser (2 planks)"
	result = /obj/structure/closet/crate/drawer/drawer2
	reqs= list(/obj/item/natural/wood/plank = 2)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 2

/datum/crafting_recipe/roguetown/structure/drawer2
	name = "long dresser (alt) (2 planks)"
	result = /obj/structure/closet/crate/drawer/drawer2
	reqs = list(/obj/item/natural/wood/plank = 2)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 2

/datum/crafting_recipe/roguetown/structure/drawer3
	name = "tall and long dresser (2 planks)"
	result = /obj/structure/closet/crate/drawer/drawer3
	reqs = list(/obj/item/natural/wood/plank = 2)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 2

/datum/crafting_recipe/roguetown/structure/drawer4
	name = "tall and skinny dresser (2 planks)"
	result = /obj/structure/closet/crate/drawer/drawer4
	reqs = list(/obj/item/natural/wood/plank = 2)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 2

/datum/crafting_recipe/roguetown/structure/drawer5
	name = "bedside drawer (2 planks)"
	result = /obj/structure/closet/crate/drawer
	reqs = list(/obj/item/natural/wood/plank = 2)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 2

/datum/crafting_recipe/roguetown/structure/telescope
	name = "telescope"
	result = /obj/structure/telescope
	reqs = list(/obj/item/grown/log/tree/stick = 2, /obj/item/ingot/iron = 1, /obj/item/natural/glass = 1)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 2

/datum/crafting_recipe/roguetown/structure/globe
	name = "globe"
	result = /obj/structure/globe
	reqs = list(/obj/item/grown/log/tree/stick = 2, /obj/item/natural/wood/plank = 3)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 3

/datum/crafting_recipe/roguetown/structure/tablewood3
	name = "wooden table (alt) (1 plank)"
	result = /obj/structure/table/wood/poor/alt_alt
	reqs = list(/obj/item/natural/wood/plank = 1)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 2

/datum/crafting_recipe/roguetown/structure/actualfancytable
	name = "metallic wooden table (2 planks)"
	result = /obj/structure/table/wood
	reqs = list(/obj/item/natural/wood/plank = 2)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 3

/datum/crafting_recipe/roguetown/structure/ornatetable
	name = "ornate wooden table (2 planks)"
	result = /obj/structure/table/fine
	reqs = list(/obj/item/natural/wood/plank = 2)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 3

// hanging chains

/datum/crafting_recipe/roguetown/structure/hangingchains
	name = "hanging chains (2 chains)"
	result = /obj/structure/fluff/walldeco/chains
	reqs = list(/obj/item/rope/chain = 2)
	skillcraft = /datum/skill/craft/engineering
	craftdiff = 1

// floor candles

/datum/crafting_recipe/roguetown/structure/floorcandle
	name = "floor candles (2 candles)"
	result = /obj/machinery/light/rogue/candle/floorcandle
	reqs = list(/obj/item/candle/yellow = 2)
	verbage_simple = "build"
	verbage = "builds"
	skillcraft = /datum/skill/craft/masonry
	wallcraft = FALSE
	craftdiff = 0


/datum/crafting_recipe/roguetown/structure/floorcandlealt
	name = "alt floor candles (2 candles)"
	result = /obj/machinery/light/rogue/candle/floorcandle/alt
	reqs = list(/obj/item/candle/yellow = 2)
	verbage_simple = "build"
	verbage = "builds"
	skillcraft = /datum/skill/craft/masonry
	wallcraft = FALSE
	craftdiff = 0


/datum/crafting_recipe/roguetown/structure/floorcandlepink
	name = "eoran floor candles"
	result = /obj/machinery/light/rogue/candle/floorcandle/pink
	reqs = list(/obj/item/candle/eora = 2)
	verbage_simple = "build"
	verbage = "builds"
	skillcraft = /datum/skill/craft/masonry
	wallcraft = FALSE
	craftdiff = 0


/datum/crafting_recipe/roguetown/structure/floorcandlealtpink
	name = "alt eoran floor candles"
	result = /obj/machinery/light/rogue/candle/floorcandle/alt/pink
	reqs = list(/obj/item/candle/eora = 2)
	verbage_simple = "build"
	verbage = "builds"
	skillcraft = /datum/skill/craft/masonry
	wallcraft = FALSE
	craftdiff = 0

// floor pillows

/datum/crafting_recipe/roguetown/structure/redpillows
	name = "red pillows (2 cloth)"
	result = /obj/structure/fluff/pillow/red
	reqs = list(/obj/item/natural/cloth = 2)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 2

/datum/crafting_recipe/roguetown/structure/bluepillows
	name = "blue pillows (2 cloth)"
	result = /obj/structure/fluff/pillow/blue
	reqs = list(/obj/item/natural/cloth = 2)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 2

/datum/crafting_recipe/roguetown/structure/greenpillows
	name = "green pillows (2 cloth)"
	result = /obj/structure/fluff/pillow/green
	reqs = list(/obj/item/natural/cloth = 2)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 2

/datum/crafting_recipe/roguetown/structure/brownpillows
	name = "brown pillows (2 cloth)"
	result = /obj/structure/fluff/pillow/brown
	reqs = list(/obj/item/natural/cloth = 2)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 2

/datum/crafting_recipe/roguetown/structure/magentapillows
	name = "magenta pillows (2 cloth)"
	result = /obj/structure/fluff/pillow/magenta
	reqs = list(/obj/item/natural/cloth = 2)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 2

/datum/crafting_recipe/roguetown/structure/purplepillows
	name = "purple pillows (2 cloth)"
	result = /obj/structure/fluff/pillow/purple
	reqs = list(/obj/item/natural/cloth = 2)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 2

/datum/crafting_recipe/roguetown/structure/blackpillows
	name = "black pillows (2 cloth)"
	result = /obj/structure/fluff/pillow/black
	reqs = list(/obj/item/natural/cloth = 2)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 2

/datum/crafting_recipe/roguetown/structure/smooth_table
	name = "wooden table (joining)"
	result = /obj/structure/table/wood/smooth
	reqs = list(/obj/item/grown/log/tree/stick = 2,
				/obj/item/natural/wood/plank = 1)
	verbage_simple = "build"
	verbage = "builds"
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 0

/datum/crafting_recipe/roguetown/structure/wooden_barrier
	name = "wooden barrier"
	result = /obj/structure/bars/wood
	reqs = list(/obj/item/grown/log/tree/stick = 2,
				/obj/item/natural/wood/plank = 1)
	verbage_simple = "build"
	verbage = "builds"
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 0

/datum/crafting_recipe/roguetown/structure/fancy_curtain
	name = "fancy curtain (blue)"
	result = /obj/structure/curtain/fancy
	reqs = list(/obj/item/grown/log/tree/stick = 1,
				/obj/item/natural/cloth = 2)
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 2
	ignoredensity = TRUE

/datum/crafting_recipe/roguetown/structure/fancy_curtain/cyan
	name = "fancy curtain (cyan)"
	result = /obj/structure/curtain/fancy/cyan

/datum/crafting_recipe/roguetown/structure/fancy_curtain/brown
	name = "fancy curtain (brown)"
	result = /obj/structure/curtain/fancy/brown

/datum/crafting_recipe/roguetown/structure/fancy_curtain/green
	name = "fancy curtain (green)"
	result = /obj/structure/curtain/fancy/green

/datum/crafting_recipe/roguetown/structure/fancy_curtain/purple
	name = "fancy curtain (purple)"
	result = /obj/structure/curtain/fancy/purple

/datum/crafting_recipe/roguetown/structure/fancy_curtain/red
	name = "fancy curtain (red)"
	result = /obj/structure/curtain/fancy/red

/datum/crafting_recipe/roguetown/structure/fancy_curtain/noc
	name = "fancy curtain (navy)"
	result = /obj/structure/curtain/fancy/noc

/datum/crafting_recipe/roguetown/structure/wickertrunk
	name = "wicker trunk"
	result = /obj/structure/closet/crate/chest/wickertrunk
	reqs = list(/obj/item/grown/log/tree/stick = 1,
				/obj/item/natural/fibers = 2)
	verbage_simple = "weave"
	verbage = "weaves"
	craftdiff = 0

/datum/crafting_recipe/roguetown/structure/wickertrunk/blue
	name = "wicker trunk (blue throw)"
	result = /obj/structure/closet/crate/chest/wickertrunk/blue
	reqs = list(/obj/item/grown/log/tree/stick = 1,
				/obj/item/natural/fibers = 2,
				/obj/item/natural/cloth = 1)

/datum/crafting_recipe/roguetown/structure/wickertrunk/red
	name = "wicker trunk (red throw)"
	result = /obj/structure/closet/crate/chest/wickertrunk/red
	reqs = list(/obj/item/grown/log/tree/stick = 1,
				/obj/item/natural/fibers = 2,
				/obj/item/natural/cloth = 1)

/datum/crafting_recipe/roguetown/structure/shippingcrate
	name = "shipping crate"
	result = /obj/structure/closet/crate/chest/shippingcrate
	reqs = list(/obj/item/grown/log/tree/stick = 3)
	tools = list(/obj/item/rogueweapon/hammer)
	verbage_simple = "build"
	verbage = "builds"
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 0

/datum/crafting_recipe/roguetown/structure/navy_carpet
	name = "carpet (navy)"
	result = /obj/structure/carpet/navy
	reqs = list(/obj/item/natural/silk = 2)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 3

/datum/crafting_recipe/roguetown/structure/moon_rug
	name = "moon rug"
	result = /obj/structure/fluff/floor_mat/moon
	reqs = list(/obj/item/natural/cloth = 3)
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 2

/datum/crafting_recipe/roguetown/structure/fiber_mat
	name = "fiber mat (round)"
	result = /obj/structure/fluff/floor_mat
	reqs = list(/obj/item/natural/fibers = 2)
	tools = list(/obj/item/needle)
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 0

/datum/crafting_recipe/roguetown/structure/fiber_mat/square
	name = "fiber mat (square)"
	result = /obj/structure/fluff/floor_mat/square

/datum/crafting_recipe/roguetown/structure/clutter_books
	name = "clutter (books)"
	result = /obj/structure/fluff/clutter/books
	reqs = list(/obj/item/natural/fibers = 2,
				/obj/item/natural/hide/cured = 1)
	craftdiff = 0
	ignoredensity = TRUE // Meant to sit on tables.

/datum/crafting_recipe/roguetown/structure/clutter_teapot
	name = "clutter (teapot)"
	result = /obj/structure/fluff/clutter/teapot
	reqs = list(/obj/item/natural/stone = 2)
	craftdiff = 0
	ignoredensity = TRUE // Meant to sit on tables.

/datum/crafting_recipe/roguetown/structure/potted_shrub
	name = "potted shrub (red)"
	result = /obj/structure/fluff/clutter/shrub
	reqs = list(/obj/item/natural/stone = 2,
				/obj/item/natural/dirtclod = 1)
	craftdiff = 0

/datum/crafting_recipe/roguetown/structure/potted_shrub/tundra
	name = "potted shrub (tundra)"
	result = /obj/structure/fluff/clutter/shrub/tundra

/datum/crafting_recipe/roguetown/structure/fancytablenavy
	name = "fancy wooden table(navy)"
	result = /obj/structure/table/wood/fancy/navy
	reqs = list(/obj/item/natural/wood/plank = 1, /obj/item/natural/silk = 1)
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 4

/datum/crafting_recipe/roguetown/structure/round_table
	name = "round wooden table"
	result = /obj/structure/table/wood/round
	reqs = list(/obj/item/grown/log/tree/stick = 2,
				/obj/item/natural/wood/plank = 1)
	verbage_simple = "build"
	verbage = "builds"
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 0

/datum/crafting_recipe/roguetown/structure/draped_table
	name = "draped table (brown)"
	result = /obj/structure/table/wood/cloth
	reqs = list(/obj/item/grown/log/tree/stick = 2,
				/obj/item/natural/wood/plank = 1,
				/obj/item/natural/cloth = 2)
	verbage_simple = "build"
	verbage = "builds"
	skillcraft = /datum/skill/craft/carpentry
	craftdiff = 0

/datum/crafting_recipe/roguetown/structure/draped_table/beige
	name = "draped table (beige)"
	result = /obj/structure/table/wood/cloth/beige

/datum/crafting_recipe/roguetown/structure/draped_table/red
	name = "draped table (red)"
	result = /obj/structure/table/wood/cloth/red

/datum/crafting_recipe/roguetown/structure/draped_table/blue
	name = "draped table (blue)"
	result = /obj/structure/table/wood/cloth/blue

/datum/crafting_recipe/roguetown/structure/draped_table/green
	name = "draped table (green)"
	result = /obj/structure/table/wood/cloth/green

/datum/crafting_recipe/roguetown/structure/draped_table/purple
	name = "draped table (purple)"
	result = /obj/structure/table/wood/cloth/purple

/datum/crafting_recipe/roguetown/structure/fancy_curtain/old
	name = "old curtain (brown)"
	result = /obj/structure/curtain/fancy/old

/datum/crafting_recipe/roguetown/structure/fancy_curtain/old/beige
	name = "old curtain (beige)"
	result = /obj/structure/curtain/fancy/old/beige

/datum/crafting_recipe/roguetown/structure/fancy_curtain/old/red
	name = "old curtain (red)"
	result = /obj/structure/curtain/fancy/old/red

/datum/crafting_recipe/roguetown/structure/fancy_curtain/old/blue
	name = "old curtain (blue)"
	result = /obj/structure/curtain/fancy/old/blue

/datum/crafting_recipe/roguetown/structure/fancy_curtain/old/green
	name = "old curtain (green)"
	result = /obj/structure/curtain/fancy/old/green

/datum/crafting_recipe/roguetown/structure/fancy_curtain/old/purple
	name = "old curtain (purple)"
	result = /obj/structure/curtain/fancy/old/purple

/datum/crafting_recipe/roguetown/structure/fancy_curtain/sun
	name = "sun curtain"
	result = /obj/structure/curtain/fancy/sun

/datum/crafting_recipe/roguetown/structure/moon_rug/sun
	name = "sun rug"
	result = /obj/structure/fluff/floor_mat/sun

/datum/crafting_recipe/roguetown/structure/clutter_sewing
	name = "clutter (sewing kit)"
	result = /obj/structure/fluff/clutter/sewing
	reqs = list(/obj/item/natural/fibers = 1,
				/obj/item/natural/cloth = 2)
	craftdiff = 0
	ignoredensity = TRUE // Meant to sit on tables.

/datum/crafting_recipe/roguetown/structure/tablecloth
	name = "tablecloth (moon)"
	result = /obj/structure/fluff/clutter/tablecloth
	reqs = list(/obj/item/natural/cloth = 2)
	craftdiff = 0
	ignoredensity = TRUE // Meant to sit on tables.

/datum/crafting_recipe/roguetown/structure/tablecloth/sun
	name = "tablecloth (sun)"
	result = /obj/structure/fluff/clutter/tablecloth/sun

/datum/crafting_recipe/roguetown/structure/large_pillow
	name = "large floor pillow"
	result = /obj/structure/bed/rogue/pillow
	reqs = list(/obj/item/natural/cloth = 2,
				/obj/item/natural/feather = 2)
	tools = list(/obj/item/needle)
	verbage_simple = "sew"
	verbage = "sews"
	skillcraft = /datum/skill/craft/sewing
	craftdiff = 2

/datum/crafting_recipe/roguetown/structure/large_pillow/red
	name = "large floor pillow (red)"
	result = /obj/structure/bed/rogue/pillow/red

/datum/crafting_recipe/roguetown/structure/large_pillow/red/regal
	name = "large floor pillow (regal red)"
	result = /obj/structure/bed/rogue/pillow/red/regal
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/natural/feather = 3, /obj/item/alch/golddust = 2)
	craftdiff = 3

/datum/crafting_recipe/roguetown/structure/large_pillow/blue
	name = "large floor pillow (blue)"
	result = /obj/structure/bed/rogue/pillow/blue

/datum/crafting_recipe/roguetown/structure/large_pillow/blue/regal
	name = "large floor pillow (regal blue)"
	result = /obj/structure/bed/rogue/pillow/blue/regal
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/natural/feather = 3, /obj/item/alch/golddust = 2)
	craftdiff = 3

/datum/crafting_recipe/roguetown/structure/large_pillow/cyan
	name = "large floor pillow (cyan)"
	result = /obj/structure/bed/rogue/pillow/cyan

/datum/crafting_recipe/roguetown/structure/large_pillow/cyan/regal
	name = "large floor pillow (regal cyan)"
	result = /obj/structure/bed/rogue/pillow/cyan/regal
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/natural/feather = 3, /obj/item/alch/golddust = 2)
	craftdiff = 3

/datum/crafting_recipe/roguetown/structure/large_pillow/purple
	name = "large floor pillow (purple)"
	result = /obj/structure/bed/rogue/pillow/purple

/datum/crafting_recipe/roguetown/structure/large_pillow/purple/regal
	name = "large floor pillow (regal purple)"
	result = /obj/structure/bed/rogue/pillow/purple/regal
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/natural/feather = 3, /obj/item/alch/golddust = 2)
	craftdiff = 3

/datum/crafting_recipe/roguetown/structure/large_pillow/navy
	name = "large floor pillow (navy)"
	result = /obj/structure/bed/rogue/pillow/navy

/datum/crafting_recipe/roguetown/structure/large_pillow/navy/regal
	name = "large floor pillow (regal navy)"
	result = /obj/structure/bed/rogue/pillow/navy/regal
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/natural/feather = 3, /obj/item/alch/golddust = 2)
	craftdiff = 3

/datum/crafting_recipe/roguetown/structure/large_pillow/orange
	name = "large floor pillow (orange)"
	result = /obj/structure/bed/rogue/pillow/orange

/datum/crafting_recipe/roguetown/structure/large_pillow/orange/regal
	name = "large floor pillow (regal orange)"
	result = /obj/structure/bed/rogue/pillow/orange/regal
	reqs = list(/obj/item/natural/cloth = 2, /obj/item/natural/feather = 3, /obj/item/alch/golddust = 2)
	craftdiff = 3

/datum/crafting_recipe/roguetown/structure/topiary
	name = "topiary (saiga)"
	result = /obj/structure/fluff/statue/topiary
	reqs = list(/obj/item/grown/log/tree/small = 1,
				/obj/item/natural/thorn = 2,
				/obj/item/natural/fibers = 3)
	tools = list(/obj/item/rogueweapon/huntingknife/scissors)
	verbage_simple = "trim"
	verbage = "trims"
	skillcraft = /datum/skill/labor/farming
	craftdiff = 1

/datum/crafting_recipe/roguetown/structure/topiary/sphere
	name = "topiary (sphere)"
	result = /obj/structure/fluff/statue/topiary/sphere

/datum/crafting_recipe/roguetown/structure/topiary/spiral
	name = "topiary (spiral)"
	result = /obj/structure/fluff/statue/topiary/spiral

/datum/crafting_recipe/roguetown/structure/topiary/stack
	name = "topiary (stack)"
	result = /obj/structure/fluff/statue/topiary/stack

/datum/crafting_recipe/roguetown/structure/topiary/spear
	name = "topiary (spear)"
	result = /obj/structure/fluff/statue/topiary/spear

/datum/crafting_recipe/roguetown/structure/topiary/man
	name = "topiary (man)"
	result = /obj/structure/fluff/statue/topiary/man

/datum/crafting_recipe/roguetown/structure/topiary/man/flowers
	name = "topiary (man with flowers)"
	result = /obj/structure/fluff/statue/topiary/man/flowers
	reqs = list(/obj/item/grown/log/tree/small = 1,
				/obj/item/natural/thorn = 2,
				/obj/item/natural/fibers = 3,
				/obj/item/alch/salvia = 1,
				/obj/item/alch/matricaria = 1)

/datum/crafting_recipe/roguetown/structure/topiary/bunny
	name = "topiary (bunny)"
	result = /obj/structure/fluff/statue/topiary/bunny

/datum/crafting_recipe/roguetown/structure/topiary/bunny/flowers
	name = "topiary (bunny with flowers)"
	result = /obj/structure/fluff/statue/topiary/bunny/flowers
	reqs = list(/obj/item/grown/log/tree/small = 1,
				/obj/item/natural/thorn = 2,
				/obj/item/natural/fibers = 3,
				/obj/item/alch/salvia = 1,
				/obj/item/alch/matricaria = 1)

/datum/crafting_recipe/roguetown/structure/rosa_tub
	name = "wooden rosa tub"
	result = /obj/structure/fluff/clutter/woodbucket_rosa
	reqs = list(/obj/item/grown/log/tree/small = 1,
				/obj/item/natural/thorn = 2,
				/obj/item/natural/fibers = 3,
				/obj/item/alch/rosa = 4)
	verbage_simple = "plant"
	verbage = "plants"
	skillcraft = /datum/skill/labor/farming
	craftdiff = 0

/datum/crafting_recipe/roguetown/structure/rosa_tub/blue
	name = "wooden azurosa tub"
	result = /obj/structure/fluff/clutter/woodbucket_rosa/blue
	reqs = list(/obj/item/grown/log/tree/small = 1,
				/obj/item/natural/thorn = 2,
				/obj/item/natural/fibers = 3,
				/obj/item/alch/azurosa = 4)
