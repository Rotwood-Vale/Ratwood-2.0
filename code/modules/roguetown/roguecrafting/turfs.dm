///////////
// WOOD //
//////////

//Master wood crafting - standardizes all wood crafting.
/datum/crafting_recipe/roguetown/turfs/wood
	name = "floor (crude wood) (1 small log)"
	result = /turf/open/floor/rogue/ruinedwood
	reqs = list(/obj/item/grown/log/tree/small = 1)
	skillcraft = /datum/skill/craft/carpentry
	verbage_simple = "construct"
	verbage = "constructs"
	craftdiff = 0

/datum/crafting_recipe/roguetown/turfs/wood/TurfCheck(mob/user, turf/T)
	if(isclosedturf(T))
		return
	if(!istype(T, /turf/open/floor/rogue))
		return
	return TRUE

/datum/crafting_recipe/roguetown/turfs/wood/floor
	name = "floor (crude wood) (1 wooden plank)"
	result = /turf/open/floor/rogue/ruinedwood
	reqs = list(/obj/item/natural/wood/plank = 1)

/datum/crafting_recipe/roguetown/turfs/wood/floor
	name = "floor (wood) (1 wooden plank)"
	result = /turf/open/floor/rogue/wood
	reqs = list(/obj/item/natural/wood/plank = 1)
	craftdiff = 2

/datum/crafting_recipe/roguetown/turfs/wood/platform
	name = "platform (wood) (2 wooden planks)"
	result = /turf/open/floor/rogue/ruinedwood/platform
	reqs = list(/obj/item/natural/wood/plank = 2)
	craftdiff = 2

/datum/crafting_recipe/roguetown/turfs/wood/floorhw
	name = "floor (herringbone weathered)"
	result = /turf/open/floor/rogue/ruinedwood/herringbone
	reqs = list(/obj/item/natural/wood/plank = 1)
	craftdiff = 4

/datum/crafting_recipe/roguetown/turfs/wood/floorhs
	name = "floor (herringbone stamped)"
	result = /turf/open/floor/rogue/ruinedwood/chevron
	reqs = list(/obj/item/natural/wood/plank = 1)
	craftdiff = 4

/datum/crafting_recipe/roguetown/turfs/wood/floorslanted
	name = "floor (slanted)"
	result = /turf/open/floor/rogue/ruinedwood/spiral
	reqs = list(/obj/item/natural/wood/plank = 1)
	craftdiff = 3

//Platform has unique turf-check vs normal turf.
/datum/crafting_recipe/roguetown/turfs/wood/platform/TurfCheck(mob/user, turf/T)
	if(isclosedturf(T))
		return
	if(!istype(T, /turf/open/transparent/openspace))
		if(!istype(T, /turf/open/water))
			return
	return TRUE

/datum/crafting_recipe/roguetown/turfs/wood/wall
	name = "wall (wood) (2 small logs)"
	result = /turf/closed/wall/mineral/rogue/wood
	reqs = list(/obj/item/grown/log/tree/small = 2)
	craftdiff = 2

/datum/crafting_recipe/roguetown/turfs/wood/wall/alt
	reqs = list(/obj/item/natural/wood/plank = 2)

/datum/crafting_recipe/roguetown/turfs/wood/fancy
	name = "wall fancy (wood) (2 wooden planks)"
	result = /turf/closed/wall/mineral/rogue/decowood
	reqs = list(/obj/item/natural/wood/plank = 2)
	craftdiff = 3

/datum/crafting_recipe/roguetown/turfs/wood/murderhole
	name = "murder hole (wood) (2 small logs)"
	result = /turf/closed/wall/mineral/rogue/wood/window
	reqs = list(/obj/item/grown/log/tree/small = 2)
	skillcraft = /datum/skill/craft/carpentry
	verbage_simple = "construct"
	verbage = "constructs"
	craftdiff = 2

/datum/crafting_recipe/roguetown/turfs/wood/murderhole/alt
	reqs = list(/obj/item/natural/wood/plank = 2)

/// carpet
/datum/crafting_recipe/roguetown/turfs/carpet
	name = "carpet(inn)"
	result = /turf/open/floor/carpet/inn
	reqs = list(/obj/item/natural/silk= 2)
	skillcraft = /datum/skill/craft/carpentry
	verbage_simple = "construct"
	verbage = "constructs"
	craftdiff = 2

/datum/crafting_recipe/roguetown/turfs/carpet/purple
	name = "carpet(purple)"
	result = /turf/open/floor/carpet/purple
	craftdiff = 3

/datum/crafting_recipe/roguetown/turfs/carpet/red
	name = "carpet(red)"
	result = /turf/open/floor/carpet/red
	craftdiff = 3

/datum/crafting_recipe/roguetown/turfs/carpet/stellar
	name = "carpet(stellar)"
	result = /turf/open/floor/carpet/stellar
	craftdiff = 3

/datum/crafting_recipe/roguetown/turfs/carpet/royalblack
	name = "carpet(royal black)"
	result = /turf/open/floor/carpet/royalblack
	craftdiff = 3

/// STONE

/datum/crafting_recipe/roguetown/turfs/stone
	reqs = list(/obj/item/natural/stoneblock = 1)
	skillcraft = /datum/skill/craft/masonry
	verbage_simple = "build"
	verbage = "builds"

/datum/crafting_recipe/roguetown/turfs/stone/TurfCheck(mob/user, turf/T)
	if(isclosedturf(T))
		return
	if(!istype(T, /turf/open/floor/rogue))
		return
	return TRUE

/datum/crafting_recipe/roguetown/turfs/stone/cobblerock
	name = "road (cobblerock) (1 stone)"
	result = /turf/open/floor/rogue/cobblerock
	reqs = list(/obj/item/natural/stone = 1)
	craftdiff = 0

/datum/crafting_recipe/roguetown/turfs/stone/cobblerock/TurfCheck(mob/user, turf/T)
	if(isclosedturf(T))
		return
	if(!istype(T, /turf/open/floor/rogue/dirt))
		return
	return TRUE

/datum/crafting_recipe/roguetown/turfs/stone/cobble
	name = "floor (cobblestone) (1 stone)"
	result = /turf/open/floor/rogue/cobble
	reqs = list(/obj/item/natural/stone = 1)
	craftdiff = 1

/datum/crafting_recipe/roguetown/turfs/stone/block
	name = "floor (stoneblock) (1 stone)"
	result = /turf/open/floor/rogue/blocks
	craftdiff = 1

/datum/crafting_recipe/roguetown/turfs/stone/newstone
	name = "floor (newstone) (2 stoneblocks)"
	result = /turf/open/floor/rogue/blocks/newstone/alt
	craftdiff = 2

/datum/crafting_recipe/roguetown/turfs/stone/herringbone
	name = "floor (herringbone) (2 stoneblocks)"
	result = /turf/open/floor/rogue/herringbone
	craftdiff = 3

/datum/crafting_recipe/roguetown/turfs/stone/hexstone
	name = "floor (hexstone) (2 stoneblocks)"
	result = /turf/open/floor/rogue/hexstone
	craftdiff = 4

/datum/crafting_recipe/roguetown/turfs/stone/platform
	name = "platform (stone) (2 stoneblocks)"
	result = /turf/open/floor/rogue/blocks/platform
	reqs = list(/obj/item/natural/stoneblock = 2)
	craftdiff = 2

/datum/crafting_recipe/roguetown/turfs/stone/redstone
	name = "floor (red stone)"
	result = /turf/open/floor/rogue/blocks/stonered
	craftdiff = 2

/datum/crafting_recipe/roguetown/turfs/stone/tinyredstone
	name = "floor (tiny red stone)"
	result = /turf/open/floor/rogue/blocks/stonered/tiny
	craftdiff = 2

/datum/crafting_recipe/roguetown/turfs/stone/marblefloor
	name = "Marble Floor (stone)"
	result = /turf/open/floor/rogue/churchmarble
	reqs = list(/obj/item/natural/stoneblock = 4)
	craftdiff = 4

/datum/crafting_recipe/roguetown/turfs/stone/bluestone2
	name = "Bluestone Slabs"
	result = /turf/open/floor/rogue/blocks/bluestone
	reqs = list(/obj/item/natural/stoneblock = 3)
	craftdiff = 3

/datum/crafting_recipe/roguetown/turfs/stone/concreteslab
	name = "Large Stone Slabs"
	result = /turf/open/floor/rogue/concrete
	reqs = list(/obj/item/natural/stoneblock = 2)
	craftdiff = 2

/datum/crafting_recipe/roguetown/turfs/stone/masonic
	name = "Masonic Decorative Floor"
	result = /turf/open/floor/rogue/tile/masonic
	reqs = list(/obj/item/natural/stoneblock = 2)
	craftdiff = 3

/datum/crafting_recipe/roguetown/turfs/stone/masonicalt
	name = "Masonic Inverse Decorative Floor"
	result = /turf/open/floor/rogue/tile/masonic/inverted
	reqs = list(/obj/item/natural/stoneblock = 2)
	craftdiff = 3

/datum/crafting_recipe/roguetown/turfs/stone/masonicspiral
	name = "Masonic Spiral Decorative Floor"
	result = /turf/open/floor/rogue/tile/masonic/spiral
	reqs = list(/obj/item/natural/stoneblock = 2)
	craftdiff = 3

/datum/crafting_recipe/roguetown/turfs/stone/masonicmoondark
	name = "Masonic Dark Moon Decorative Floor"
	result = /turf/open/floor/rogue/tile/masonic/moondark
	reqs = list(/obj/item/natural/stoneblock = 2)
	craftdiff = 3

/datum/crafting_recipe/roguetown/turfs/stone/masonicmoonbw
	name = "Masonic Black and White Moon Decorative Floor"
	result = /turf/open/floor/rogue/tile/masonic/moonbw
	reqs = list(/obj/item/natural/stoneblock = 2)
	craftdiff = 3

/datum/crafting_recipe/roguetown/turfs/stone/masonicsun
	name = "Masonic Sun Decorative Floor"
	result = /turf/open/floor/rogue/tile/masonic/suntile
	reqs = list(/obj/item/natural/stoneblock = 2)
	craftdiff = 3

/datum/crafting_recipe/roguetown/turfs/stone/bluelargetile
	name = "Blue Large Tiles"
	result = /turf/open/floor/rogue/tile/bfloorz
	reqs = list(/obj/item/natural/stoneblock = 2)
	craftdiff = 3

/datum/crafting_recipe/roguetown/turfs/stone/churchredbrick
	name = "Large Red Masonic Bricks"
	result = /turf/open/floor/rogue/churchbrick
	reqs = list(/obj/item/natural/stoneblock = 2)
	craftdiff = 3

/datum/crafting_recipe/roguetown/turfs/stone/haremgreenbricks
	name = "Harem Green Bricks"
	result = /turf/open/floor/rogue/tile/harem1
	reqs = list(/obj/item/natural/stoneblock = 2)
	craftdiff = 3

/datum/crafting_recipe/roguetown/turfs/stone/haremredbricks
	name = "Harem Red Bricks"
	result = /turf/open/floor/rogue/tile/harem
	reqs = list(/obj/item/natural/stoneblock = 2)
	craftdiff = 3

/datum/crafting_recipe/roguetown/turfs/stone/harempink
	name = "Harem Pink Bricks"
	result = /turf/open/floor/rogue/tile/harem2
	reqs = list(/obj/item/natural/stoneblock = 2)
	craftdiff = 3

/datum/crafting_recipe/roguetown/turfs/stone/platform/TurfCheck(mob/user, turf/T)
	if(isclosedturf(T))
		return
	if(!istype(T, /turf/open/transparent/openspace))
		if(!istype(T, /turf/open/water))
			return
	return TRUE

/datum/crafting_recipe/roguetown/turfs/stone/wall
	name = "wall (stone) (2 stone)"
	result = /turf/closed/wall/mineral/rogue/stone
	reqs = list(/obj/item/natural/stone = 2)
	craftdiff = 2

/datum/crafting_recipe/roguetown/turfs/stone/brick
	name = "wall (stonebrick) (2 stoneblocks)"
	result = /turf/closed/wall/mineral/rogue/stonebrick
	reqs = list(/obj/item/natural/stoneblock = 2)
	craftdiff = 3

/datum/crafting_recipe/roguetown/turfs/stone/brick/bricklight
	name = "wall (stonebrick light) (2 stoneblocks, 1 lamptern)"
	result = /turf/closed/wall/mineral/rogue/stonebrick/stonebricklight
	reqs = list(/obj/item/natural/stoneblock = 2, /obj/item/flashlight/flare/torch/lantern = 1)
	craftdiff = 3

/datum/crafting_recipe/roguetown/turfs/stone/decorated
	name = "wall decorated (stone) (2 stone)"
	result = /turf/closed/wall/mineral/rogue/decostone
	reqs = list(/obj/item/natural/stone = 2)
	craftdiff = 3

/datum/crafting_recipe/roguetown/turfs/stone/craft
	name = "wall (craftstone) (3 stoneblocks)"
	result = /turf/closed/wall/mineral/rogue/craftstone
	reqs = list(/obj/item/natural/stoneblock = 3)
	craftdiff = 4

/datum/crafting_recipe/roguetown/turfs/stone/window
	name = "murder hole (stone) (2 stoneblocks)"
	result = /turf/closed/wall/mineral/rogue/stone/window
	reqs = list(/obj/item/natural/stoneblock = 2)
	craftdiff = 2


/// BRICK

/datum/crafting_recipe/roguetown/turfs/brick
	reqs = list(/obj/item/natural/brick = 1)
	skillcraft = /datum/skill/craft/masonry
	verbage_simple = "build"
	verbage = "builds"

/datum/crafting_recipe/roguetown/turfs/brick/TurfCheck(mob/user, turf/T)
	if(isclosedturf(T))
		return
	if(!istype(T, /turf/open/floor/rogue))
		return
	return TRUE

//Needs brick walls, windows, and platforms added at some point but need sprites for this.
/datum/crafting_recipe/roguetown/turfs/brick/floor
	name = "floor (brick) (1 brick)"
	result = /turf/open/floor/rogue/tile/brick
	reqs = list(/obj/item/natural/brick = 1)
	craftdiff = 1

/datum/crafting_recipe/roguetown/turfs/brick/wall
	name = "wall (brick) (1 brick)"
	result = /turf/closed/wall/mineral/rogue/brick
	reqs = list(/obj/item/natural/brick = 1)
	craftdiff = 2

/datum/crafting_recipe/roguetown/turfs/brick/window
	name = "murder hole (brick) (2 brick)"
	result = /turf/closed/wall/mineral/rogue/brick/window
	reqs = list(/obj/item/natural/brick = 2)
	craftdiff = 2

/datum/crafting_recipe/roguetown/turfs/brick/window/openclose
	name = "reinforced window (brick) (2 brick, 1 iron, 1 glass, 1 dirtclod)"
	result = /obj/structure/roguewindow/openclose/reinforced/brick
	reqs = list(
	  /obj/item/natural/brick = 2,
	  /obj/item/ingot/iron = 1,
	  /obj/item/natural/glass = 1,
	  /obj/item/natural/dirtclod = 1,
	)
	skillcraft = /datum/skill/craft/blacksmithing
	craftsound = 'sound/items/bsmith1.ogg'
	verbage_simple = "build"
	verbage = "builds"
	craftdiff = 2
	display_category = ITEM_CAT_ENG_CONSTRUCTION

/// WINDOWS

/datum/crafting_recipe/roguetown/turfs/roguewindow
	name = "window (wooden) (2 small logs)"
	result = /obj/structure/roguewindow
	reqs = list(/obj/item/grown/log/tree/small = 2)
	skillcraft = /datum/skill/craft/carpentry
	craftsound = 'sound/foley/Building-01.ogg'
	verbage_simple = "build"
	verbage = "builds"
	craftdiff = 2
	display_category = ITEM_CAT_ENG_CONSTRUCTION

/datum/crafting_recipe/roguetown/turfs/fancywindow/openclose
	name = "window (fancy) (2 small logs, 1 stone, 1 glass, 1 dirtclod)"
	result = /obj/structure/roguewindow/openclose
	reqs = list(
	  /obj/item/grown/log/tree/small = 2,
	  /obj/item/natural/stone = 1,
	  /obj/item/natural/glass = 1,
	  /obj/item/natural/dirtclod = 1,
	)
	skillcraft = /datum/skill/craft/carpentry
	craftsound = 'sound/foley/Building-01.ogg'
	verbage_simple = "build"
	verbage = "builds"
	craftdiff = 3
	display_category = ITEM_CAT_ENG_CONSTRUCTION

/datum/crafting_recipe/roguetown/turfs/reinforcedwindow/openclose
	name = "window (reinforced) (2 small logs, 1 iron, 1 glass, 1 dirtclod)"
	result = /obj/structure/roguewindow/openclose/reinforced
	reqs = list(
		/obj/item/grown/log/tree/small = 2,
		/obj/item/ingot/iron = 1,
		/obj/item/natural/glass = 1,
		/obj/item/natural/dirtclod = 1,
	)
	skillcraft = /datum/skill/craft/blacksmithing
	craftsound = 'sound/items/bsmith1.ogg'
	verbage_simple = "build"
	verbage = "builds"
	craftdiff = 2
	display_category = ITEM_CAT_ENG_CONSTRUCTION
/// HAY, TWIG AND TENT

/datum/crafting_recipe/roguetown/turfs/hay
	name = "floor (hay) (2 wheat stalks)"
	result = /turf/open/floor/rogue/hay
	reqs = list(/obj/item/natural/chaff/wheat = 2)
	skillcraft = /datum/skill/craft/crafting
	verbage_simple = "assemble"
	verbage = "assembles"
	craftdiff = 0

/datum/crafting_recipe/roguetown/turfs/twig
	name = "floor (twig) (2 sticks)"
	result = /turf/open/floor/rogue/twig
	reqs = list(/obj/item/grown/log/tree/stick = 2)
	skillcraft = /datum/skill/craft/crafting
	verbage_simple = "assemble"
	verbage = "assembles"
	craftdiff = 0
	loud = TRUE

/datum/crafting_recipe/roguetown/turfs/twig/TurfCheck(mob/user, turf/T)
	if(isclosedturf(T))
		return
	if(!istype(T, /turf/open/floor/rogue/dirt))
		if(!(istype(T, /turf/open/floor/rogue/grass) || istype(T, /turf/open/floor/rogue/grassred) || istype(T, /turf/open/floor/rogue/grassyel) || istype(T, /turf/open/floor/rogue/grasscold)))
			return
	return TRUE

/datum/crafting_recipe/roguetown/turfs/twigplatform
	name = "platform (twig) (2 sticks)" //no more cursed single stick left over
	result = /turf/open/floor/rogue/twig/platform
	reqs = list(/obj/item/grown/log/tree/stick = 2)
	skillcraft = /datum/skill/craft/crafting
	verbage_simple = "assemble"
	verbage = "assembles"
	craftdiff = 1
	loud = TRUE

/datum/crafting_recipe/roguetown/turfs/twigplatform/TurfCheck(mob/user, turf/T)
	if(isclosedturf(T))
		return
	if(!istype(T, /turf/open/transparent/openspace))
		if(!istype(T, /turf/open/water))
			return
	return TRUE

/datum/crafting_recipe/roguetown/turfs/tentwall
	name = "tent wall (1 stick, 1 cloth)"
	result = /turf/closed/wall/mineral/rogue/tent
	reqs = list(/obj/item/grown/log/tree/stick = 1,
				/obj/item/natural/cloth = 1)
	skillcraft = /datum/skill/craft/crafting
	verbage_simple = "set up"
	verbage = "sets up"
	craftdiff = 1

/datum/crafting_recipe/roguetown/turfs/tentwall/TurfCheck(mob/user, turf/T)
	if(isclosedturf(T))
		return
	if(!istype(T, /turf/open/floor/rogue) && !istype(T, /turf/open/transparent/openspace))
		return
	return TRUE

/datum/crafting_recipe/roguetown/turfs/tentdoor
	name = "tent door (1 stick, 1 cloth)"
	result = /obj/structure/roguetent
	reqs = list(/obj/item/grown/log/tree/stick = 1,
				/obj/item/natural/cloth = 1)
	skillcraft = /datum/skill/craft/crafting
	verbage_simple = "set up"
	verbage = "sets up"
	craftdiff = 1

/datum/crafting_recipe/roguetown/turfs/tentdoor/TurfCheck(mob/user, turf/T)
	if(isclosedturf(T))
		return
	if(!istype(T, /turf/open/floor/rogue) && !istype(T, /turf/open/transparent/openspace))
		return
	return ..()

/datum/crafting_recipe/roguetown/turfs/tentwall/leather
	name = "leather tent wall (1 stick, 1 leather)"
	result = /turf/closed/wall/mineral/rogue/tent/leather
	reqs = list(/obj/item/grown/log/tree/stick = 1,
				/obj/item/natural/hide/cured = 1)

/datum/crafting_recipe/roguetown/turfs/tentdoor/leather
	name = "leather tent door (1 stick, 1 leather)"
	result = /obj/structure/roguetent/leather
	reqs = list(/obj/item/grown/log/tree/stick = 1,
				/obj/item/natural/hide/cured = 1)

/datum/crafting_recipe/roguetown/turfs/tentwall/blue
	name = "blue tent wall (1 stick, 1 cloth)"
	result = /turf/closed/wall/mineral/rogue/tent/blue

/datum/crafting_recipe/roguetown/turfs/tentwall/cyan
	name = "cyan tent wall (1 stick, 1 cloth)"
	result = /turf/closed/wall/mineral/rogue/tent/cyan

/datum/crafting_recipe/roguetown/turfs/tentwall/brown
	name = "brown tent wall (1 stick, 1 cloth)"
	result = /turf/closed/wall/mineral/rogue/tent/brown

/datum/crafting_recipe/roguetown/turfs/tentwall/green
	name = "green tent wall (1 stick, 1 cloth)"
	result = /turf/closed/wall/mineral/rogue/tent/green

/datum/crafting_recipe/roguetown/turfs/tentwall/purple
	name = "purple tent wall (1 stick, 1 cloth)"
	result = /turf/closed/wall/mineral/rogue/tent/purple

/datum/crafting_recipe/roguetown/turfs/tentwall/red
	name = "red tent wall (1 stick, 1 cloth)"
	result = /turf/closed/wall/mineral/rogue/tent/red

/datum/crafting_recipe/roguetown/turfs/tentwall/bluedeco
	name = "decorated blue tent wall (1 stick, 1 cloth)"
	result = /turf/closed/wall/mineral/rogue/tent/bluedeco

/datum/crafting_recipe/roguetown/turfs/tentwall/cyandeco
	name = "decorated cyan tent wall (1 stick, 1 cloth)"
	result = /turf/closed/wall/mineral/rogue/tent/cyandeco

/datum/crafting_recipe/roguetown/turfs/tentwall/browndeco
	name = "decorated brown tent wall (1 stick, 1 cloth)"
	result = /turf/closed/wall/mineral/rogue/tent/browndeco

/datum/crafting_recipe/roguetown/turfs/tentwall/greendeco
	name = "decorated green tent wall (1 stick, 1 cloth)"
	result = /turf/closed/wall/mineral/rogue/tent/greendeco

/datum/crafting_recipe/roguetown/turfs/tentwall/purpledeco
	name = "decorated purple tent wall (1 stick, 1 cloth)"
	result = /turf/closed/wall/mineral/rogue/tent/purpledeco

/datum/crafting_recipe/roguetown/turfs/tentwall/reddeco
	name = "decorated red tent wall (1 stick, 1 cloth)"
	result = /turf/closed/wall/mineral/rogue/tent/reddeco

/datum/crafting_recipe/roguetown/turfs/tentwall/noc
	name = "decorated navy tent wall (1 stick, 1 cloth)"
	result = /turf/closed/wall/mineral/rogue/tent/noc

/datum/crafting_recipe/roguetown/turfs/tentdoor/blue
	name = "blue tent door (1 stick, 1 cloth)"
	result = /obj/structure/roguetent/colored

/datum/crafting_recipe/roguetown/turfs/tentdoor/cyan
	name = "cyan tent door (1 stick, 1 cloth)"
	result = /obj/structure/roguetent/colored/cyan

/datum/crafting_recipe/roguetown/turfs/tentdoor/brown
	name = "brown tent door (1 stick, 1 cloth)"
	result = /obj/structure/roguetent/colored/brown

/datum/crafting_recipe/roguetown/turfs/tentdoor/green
	name = "green tent door (1 stick, 1 cloth)"
	result = /obj/structure/roguetent/colored/green

/datum/crafting_recipe/roguetown/turfs/tentdoor/purple
	name = "purple tent door (1 stick, 1 cloth)"
	result = /obj/structure/roguetent/colored/purple

/datum/crafting_recipe/roguetown/turfs/tentdoor/red
	name = "red tent door (1 stick, 1 cloth)"
	result = /obj/structure/roguetent/colored/red

/datum/crafting_recipe/roguetown/turfs/tentdoor/bluedeco
	name = "decorated blue tent door (1 stick, 1 cloth)"
	result = /obj/structure/roguetent/colored/bluedeco

/datum/crafting_recipe/roguetown/turfs/tentdoor/cyandeco
	name = "decorated cyan tent door (1 stick, 1 cloth)"
	result = /obj/structure/roguetent/colored/cyandeco

/datum/crafting_recipe/roguetown/turfs/tentdoor/browndeco
	name = "decorated brown tent door (1 stick, 1 cloth)"
	result = /obj/structure/roguetent/colored/browndeco

/datum/crafting_recipe/roguetown/turfs/tentdoor/greendeco
	name = "decorated green tent door (1 stick, 1 cloth)"
	result = /obj/structure/roguetent/colored/greendeco

/datum/crafting_recipe/roguetown/turfs/tentdoor/purpledeco
	name = "decorated purple tent door (1 stick, 1 cloth)"
	result = /obj/structure/roguetent/colored/purpledeco

/datum/crafting_recipe/roguetown/turfs/tentdoor/reddeco
	name = "decorated red tent door (1 stick, 1 cloth)"
	result = /obj/structure/roguetent/colored/reddeco

/datum/crafting_recipe/roguetown/turfs/tentdoor/noc
	name = "decorated navy tent door (1 stick, 1 cloth)"
	result = /obj/structure/roguetent/colored/noc

// Normal, non-openable window
/datum/crafting_recipe/roguetown/turfs/roguewindow
	name = "static glass window (2 small logs)"
	result = /obj/structure/roguewindow
	reqs = list(/obj/item/grown/log/tree/small = 2)
	skillcraft = /datum/skill/craft/carpentry
	verbage_simple = "build"
	verbage = "builds"
	craftdiff = 4
	display_category = ITEM_CAT_ENG_CONSTRUCTION

	/*
	By the way, glass windows needing Masonry and Carpentry instead of Ceramics isn't an oversight.
	The Mason and the Carpenter are the ones who will build the window itself from wood and
	an already prepared pane of glass. The potter has nothing to do with this part of the process.
	*/// - SunriseOYH
	// Glass requirement removed from the wooden windows due to the sheer annoyance of actually getting glass - annikaRU

/datum/crafting_recipe/roguetown/turfs/roguewindow/TurfCheck(mob/user, turf/T)
	if(isclosedturf(T))
		return
	if(!istype(T, /turf/open/floor/rogue))
		return
	return TRUE

// The windows you can open and close
/datum/crafting_recipe/roguetown/turfs/roguewindow/dynamic
	name = "openable glass window (2 small logs)"
	result = /obj/structure/roguewindow/openclose
	reqs = list(/obj/item/grown/log/tree/small = 2)
	craftdiff = 4

// The 'windows' of the church that almost no one knows exists.
/datum/crafting_recipe/roguetown/turfs/roguewindow/stone
	name = "static glass window (2 stone, 1 glass)"
	result = /obj/structure/roguewindow/stained/silver
	reqs = list(/obj/item/natural/stone = 2, /obj/item/natural/glass = 1)
	skillcraft = /datum/skill/craft/masonry
	craftdiff = 3

// Reinfored windows
/datum/crafting_recipe/roguetown/turfs/roguewindow/reinforced
	name = "reinforced glass window (2 small logs, 1 iron, 1 glass)"
	result = /obj/structure/roguewindow/openclose/reinforced
	reqs = list(/obj/item/grown/log/tree/small = 2, /obj/item/natural/glass = 1, /obj/item/ingot/iron = 1)
	craftdiff = 3

// Dark Wood Walls

/datum/crafting_recipe/roguetown/turfs/wood/darkwoodwall
	name = "dark wood wall (2 wood planks)"
	result = /turf/closed/wall/mineral/rogue/wooddark
	reqs = list(/obj/item/natural/wood/plank = 2)
	skillcraft = /datum/skill/craft/carpentry
	verbage_simple = "construct"
	verbage = "constructs"
	craftdiff = 3

/datum/crafting_recipe/roguetown/turfs/wood/darkwoodwindow
	name =	"dark wood murderhole (2 wood planks)"
	result = /turf/closed/wall/mineral/rogue/wooddark/window
	reqs = list(/obj/item/natural/wood/plank = 2)
	skillcraft = /datum/skill/craft/carpentry
	verbage_simple = "construct"
	verbage = "constructs"
	craftdiff = 3

/datum/crafting_recipe/roguetown/turfs/wood/darkwoodwall/vertical
	name = "dark wood wall vertical (2 wood planks)"
	result = /turf/closed/wall/mineral/rogue/wooddark/vertical
	reqs = list(/obj/item/natural/wood/plank = 2)
	skillcraft = /datum/skill/craft/carpentry
	verbage_simple = "construct"
	verbage = "constructs"
	craftdiff = 3

/datum/crafting_recipe/roguetown/turfs/wood/darkwoodwall/horizontal
	name = "dark wood wall horizontal (2 wood planks)"
	result = /turf/closed/wall/mineral/rogue/wooddark/horizontal
	reqs = list(/obj/item/natural/wood/plank = 2)
	skillcraft = /datum/skill/craft/carpentry
	verbage_simple = "construct"
	verbage = "constructs"
	craftdiff = 3

// Druidic Grass Turfs

/datum/crafting_recipe/roguetown/turfs/druidic_grass
	abstract_type = /datum/crafting_recipe/roguetown/turfs/druidic_grass
	req_table = FALSE
	always_availible = TRUE
	skillcraft = /datum/skill/magic/druidic
	craftdiff = SKILL_LEVEL_MASTER
	reqs = list(
		/obj/item/fertilizer = 1,
		/obj/item/natural/fibers = 3,
	)
	tools = list(/obj/item/alch/bloomstone = 1)
	verbage_simple = "grow"
	verbage = "grows"

/datum/crafting_recipe/roguetown/turfs/druidic_grass/TurfCheck(mob/user, turf/T)
	if(isclosedturf(T))
		return
	if(!istype(T, /turf/open/floor/rogue))
		return
	return TRUE

/datum/crafting_recipe/roguetown/turfs/druidic_grass/grass
	name = "grass"
	result = /turf/open/floor/rogue/grass

/datum/crafting_recipe/roguetown/turfs/druidic_grass/grassred
	name = "red grass"
	result = /turf/open/floor/rogue/grassred

/datum/crafting_recipe/roguetown/turfs/druidic_grass/grassyel
	name = "yellow grass"
	result = /turf/open/floor/rogue/grassyel

/datum/crafting_recipe/roguetown/turfs/druidic_grass/grasscold
	name = "cold grass"
	result = /turf/open/floor/rogue/grasscold

/datum/crafting_recipe/roguetown/turfs/druidic_grass/desert_grass
	name = "desert grass"
	result = /turf/open/floor/rogue/desert_grass

/datum/crafting_recipe/roguetown/turfs/druidic_grass/grasspurple
	name = "purple grass"
	result = /turf/open/floor/rogue/grasspurple
