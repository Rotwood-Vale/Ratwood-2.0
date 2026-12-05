#define VITAE_LEVEL_STARVING 100
#define VITAE_LEVEL_HUNGRY 250
#define VITAE_LEVEL_FED 500

#define BLOOD_PREFERENCE_ALL (BLOOD_PREFERENCE_RATS | BLOOD_PREFERENCE_HOLY | BLOOD_PREFERENCE_SLEEPING | BLOOD_PREFERENCE_LIVING | BLOOD_PREFERENCE_FANCY)

#define BLOOD_PREFERENCE_DEAD (1<<0)
#define BLOOD_PREFERENCE_LIVING (1<<1)
#define BLOOD_PREFERENCE_HOLY (1<<2)
#define BLOOD_PREFERENCE_SLEEPING (1<<3)
#define BLOOD_PREFERENCE_KIN (1<<4)
#define BLOOD_PREFERENCE_FANCY (1<<5)
#define BLOOD_PREFERENCE_RATS (1<<6)

#define GENERATION_METHUSELAH 5
#define GENERATION_ANCILLAE 4
#define GENERATION_NEONATE 3
#define GENERATION_FLEDGLING 2
/// Virtue only
#define GENERATION_THINBLOOD 1

#define GENERATION_MODIFIER 1

#define COVENS_PER_CLAN 3
#define COVENS_PER_WRETCH_CLAN 2

#define VAMPIRE_SIGHT_GREYSCALE list(0.299,0.299,0.299,0, 0.587,0.587,0.587,0, 0.114,0.114,0.114,0, 0,0,0,1, 0,0,0,0)
#define VAMPIRE_SIGHT_BODY_COLOR "#d02a2a"
#define VAMPIRE_SIGHT_PULSE_TIME 7
#define VAMPIRE_SIGHT_PULSE_PEAK 150
#define VAMPIRE_SIGHT_PULSE_PEAK_FRENZY 210
#define VAMPIRE_SIGHT_VIGNETTE_ALPHA 150
#define VAMPIRE_SIGHT_TARGET(plane) "vampsight_[plane]"
#define VAMPIRE_SIGHT_ANCHOR "CENTER-12,CENTER-7"
GLOBAL_LIST_INIT(vampire_sight_capture_planes, list(
	"[FLOOR_PLANE]" = 1,
	"[WALL_PLANE]" = 2,
	"[GAME_PLANE_LOWER]" = 3,
	"[GAME_PLANE]" = 4,
	"[GAME_PLANE_FOV_HIDDEN]" = 5,
	"[GAME_PLANE_UPPER]" = 6,
))

/// Mandatory mofe_after() before a vampire can batform. (SHAPESHIFT_MOVEAFTER - vampire.generation) SECONDS
#define SHAPESHIFT_MOVEAFTER 6

/// Vitae drained from mobs **with client** is multiplied by this define
#define CLIENT_VITAE_MULTIPLIER 3
/// Given to the vampire in case their victim refuses to be converted. Given only once per unique vamp victim.
#define VITAE_PER_UNIQUE_CONVERSION_REJECT 500

/// Trait source for everything /datum/component/vampirism hands out
#define VAMPIRISM_TRAIT "vampirism"
/// Traits every vampire gets whatever their clan
#define VAMPIRISM_TRAITS list(\
	TRAIT_STRONGBITE,\
	TRAIT_VAMPBITE,\
	TRAIT_NOHUNGER,\
	TRAIT_NOBREATH,\
	TRAIT_NOPAIN,\
	TRAIT_TOXIMMUNE,\
	TRAIT_STEELHEARTED,\
	TRAIT_NOSLEEP,\
	TRAIT_VAMP_DREAMS,\
	TRAIT_DARKVISION,\
	TRAIT_LIMBATTACHMENT,\
	TRAIT_SILVER_WEAK,\
	TRAIT_VAMPMANSION,\
	TRAIT_BITENORECOIL,\
)
/// Traits of the thinblooded
#define THINBLOOD_TRAITS list(\
	TRAIT_THINBLOOD,\
	TRAIT_STRONGBITE,\
	TRAIT_VAMPBITE,\
	TRAIT_NOHUNGER,\
	TRAIT_SILVER_WEAK,\
	TRAIT_ZOMBIE_IMMUNE,\
	TRAIT_NOWW,\
)
/// What becoming a vampire adds to the vitae cap
#define VAMPIRISM_VITAE_CAP_BONUS 2000
/// Vitae lost when mortal food is forced down
#define VAMPIRISM_FOOD_VITAE_LOSS 50

/// Vitae cap of the thinblooded
#define THINBLOOD_MAX_VITAE 500
#define THINBLOOD_START_VITAE 250
#define THINBLOOD_VITAE_FED 250
#define THINBLOOD_VITAE_HUNGRY 125
#define THINBLOOD_VITAE_STARVING 50
/// Vitae lost every life tick, empties a full bar in roughly an hour
#define THINBLOOD_VITAE_DRAIN 0.1
/// Vitae per sip from the living, multiplied by CLIENT_VITAE_MULTIPLIER for anyone with a mind
#define THINBLOOD_VITAE_PER_SIP 30
/// Extra blood a sip takes from the victim
#define THINBLOOD_BLOOD_PER_SIP 20
/// Vitae a point of their own lost blood costs them
#define THINBLOOD_VITAE_PER_BLOOD_LOST 1.25
/// Vitae per metabolism tick of drinking blood out of a container
#define THINBLOOD_VITAE_PER_BLOOD_TICK 2
/// The mortal guise fails below this, and the sun burns through it below twice this
#define THINBLOOD_DISGUISE_VITAE 50
#define THINBLOOD_SUN_DAMAGE 5
#define THINBLOOD_SUN_DRAIN 2
/// How good a coffin is as a bed to a thinblood
#define THINBLOOD_COFFIN_SLEEPY 3

GLOBAL_LIST_INIT(vamp_generation_to_text, list(
	"Thin Blood",
	"Fledgling",
	"Neonate",
	"Ancillae",
	"Methuselah",
))

//Coven Defines
#define POTENCE_PUNCH_DAMAGE_PER_LEVEL 5

/// Voluntary torpor, enter by lying down with your eyes closed
#define TORPOR_VOLUNTARY "voluntary"
/// Torpor when you die, forces you to be in torpor for awhile
#define TORPOR_DEATH "death"

/// How much we multiply healing and reduce forced dormancy time when in a grave/coffin
#define TORPOR_RESTING_PLACE_MULT 2
/// How much vitae it costs to heal while in voluntary torpor
#define TORPOR_VOLUNTARY_VITAE_COST 1
/// How much healing is required to regrow a head
#define TORPOR_HEAD_REGROW_AMOUNT 100
