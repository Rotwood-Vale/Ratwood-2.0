
/obj/item/clothing/head/roguetown/crown/
	sewrepair = FALSE
	anvilrepair = /datum/skill/craft/armorsmithing

/obj/item/clothing/head/roguetown/crown/fakecrown
	no_loot_taint = TRUE
	name = "fake crown"
	desc = "You shouldn't be seeing this."
	icon_state = "serpcrown"

/obj/item/clothing/head/roguetown/crown/surplus
	no_loot_taint = TRUE
	name = "crown"
	icon_state = "serpcrowno"
	sellprice = 100
	allowed_race = list(/datum/species/goblinp)
	dropshrink = null

/obj/item/clothing/head/roguetown/crown/byos
	no_loot_taint = TRUE
	name = "ancient crown"
	desc = "ooga chacka..."
	color = "#ffe6db"
	icon_state = "serpcrowno"
	sellprice = 100
	slot_flags = ITEM_SLOT_HEAD|ITEM_SLOT_MASK
	dropshrink = null

/obj/item/clothing/head/roguetown/crown/sparrowcrown
	no_loot_taint = TRUE
	name = "champion's circlet"
	desc = ""
	icon_state = "sparrowcrown"
	//dropshrink = 0
	dynamic_hair_suffix = null
	resistance_flags = FIRE_PROOF | ACID_PROOF
	sellprice = 50

/obj/item/clothing/head/roguetown/nyle
	no_loot_taint = TRUE
	name = "jewel of nyle"
	icon_state = "nile"
	body_parts_covered = null
	slot_flags = ITEM_SLOT_HEAD
	dynamic_hair_suffix = null
	sellprice = 100
	resistance_flags = FIRE_PROOF
	sewrepair = FALSE
	anvilrepair = /datum/skill/craft/armorsmithing

/obj/item/clothing/head/roguetown/nyle/consortcrown
	name = "gem-encrusted crown"
	icon_state = "consortcrown"
	item_state = "consortcrown"
	sellprice = 100

/obj/item/clothing/head/roguetown/circlet
	is_gold = TRUE
	no_loot_taint = TRUE
	name = "golden circlet"
	icon_state = "circlet"
	item_state = "circlet"
	sewrepair = FALSE
	anvilrepair = /datum/skill/craft/armorsmithing
	nudist_approved = TRUE
	resistance_flags = FIRE_PROOF
	sellprice = 50

/obj/item/clothing/head/roguetown/circlet/diadem_gold
	name = "gold diadem"
	desc = "A luxurious diadem forged out of gold. Often associated with the nobility of the early Grenzelhoftian Empire."
	icon_state = "diadem_g"
	item_state = "diadem_g"
	sellprice = 120
	smeltresult = /obj/item/ingot/gold

/obj/item/clothing/head/roguetown/circlet/diadem_silver
	name = "silver diadem"
	desc = "A luxurious diadem forged out of silver. Often associated with the nobility of the early Grenzelhoftian Empire."
	icon_state = "diadem_s"
	item_state = "diadem_s"
	sellprice = 90
	smeltresult = /obj/item/ingot/silver
	is_gold = FALSE
	is_silver = TRUE

/obj/item/clothing/head/roguetown/circlet/tiara
	name = "ornate golden tiara"
	desc = "A delicate tiara, made of gold. It seems to be a symbol of nobility, but also of beauty. It is said that the one who wears it will be blessed by Astrata's light."
	icon_state = "tiara"
	item_state = "tiara"
	sellprice = 120
	smeltresult = /obj/item/ingot/gold

/obj/item/clothing/head/roguetown/circlet/headdress_gold
	name = "zenarii headdress"
	desc = "A fancy headdress made out of zenarii. Light and fashionable, it's worn by the noble ladies of Zybantium."
	icon_state = "headdress_g"
	item_state = "headdress_g"
	sellprice = 120
	smeltresult = /obj/item/ingot/gold

/obj/item/clothing/head/roguetown/circlet/headdress_silver
	name = "ziliquae headdress"
	desc = "A fancy headdress made out of ziliquae. Light and fashionable, it's worn by the noble ladies of Zybantium."
	icon_state = "headdress_s"
	item_state = "headdress_s"
	sellprice = 90
	smeltresult = /obj/item/ingot/silver
	is_gold = FALSE
	is_silver = TRUE

/obj/item/clothing/head/roguetown/circlet/carvedgem
	name = "generic carved gem circlet"
	desc = "You shouldn't see this."
	smeltresult = null
	salvage_result = null

/obj/item/clothing/head/roguetown/circlet/carvedgem/jade
	name = "jade circlet"
	desc = "An ornate circlet carved out of jade."
	icon_state = "circlet_jade"
	sellprice = 65

/obj/item/clothing/head/roguetown/circlet/carvedgem/amber
	name = "amber circlet"
	desc = "An ornate circlet carved out of amber."
	icon_state = "circlet_amber"
	sellprice = 65

/obj/item/clothing/head/roguetown/circlet/carvedgem/shell
	name = "shell circlet"
	desc = "An ornate circlet carved out of shell."
	icon_state = "circlet_shell"
	sellprice = 25

/obj/item/clothing/head/roguetown/circlet/carvedgem/rose
	name = "rosestone circlet"
	desc = "An ornate circlet carved out of rosestone."
	icon_state = "circlet_rose"
	sellprice = 30

/obj/item/clothing/head/roguetown/circlet/carvedgem/turq
	name = "cerulite circlet"
	desc = "An ornate circlet carved out of cerulite."
	icon_state = "circlet_turq"
	sellprice = 90

/obj/item/clothing/head/roguetown/circlet/carvedgem/onyxa
	name = "onyxa circlet"
	desc = "An ornate circlet carved out of onyxa."
	icon_state = "circlet_onyxa"
	sellprice = 45

/obj/item/clothing/head/roguetown/circlet/carvedgem/coral
	name = "heartstone circlet"
	desc = "An ornate circlet carved out of heartstone."
	icon_state = "circlet_coral"
	sellprice = 75

/obj/item/clothing/head/roguetown/circlet/carvedgem/opal
	name = "opal circlet"
	desc = "An ornate circlet carved out of opal."
	icon_state = "circlet_opal"
	sellprice = 95

/obj/item/clothing/head/roguetown/circlet/carvedgem/chitin
	name = "chitin circlet"
	desc = "An ornate circlet carved out of beetle chitin."
	icon_state = "circlet_shell"
	color = "#7B8C5E"
	sellprice = 20
