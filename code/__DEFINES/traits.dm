#define SIGNAL_ADDTRAIT(trait_ref) ("addtrait " + trait_ref)
#define SIGNAL_REMOVETRAIT(trait_ref) ("removetrait " + trait_ref)

// ROGUETRAITS (description when rmb skills button)
#define TRAIT_WEBWALK "Webwalker"
#define TRAIT_NOSTINK "Dead Nose"
#define TRAIT_REDOLENT "Redolent"
#define TRAIT_ZJUMP "High Jumping"
#define TRAIT_JESTERPHOBIA "Jesterphobic"
#define TRAIT_XENOPHOBIC "Xenophobic"
#define TRAIT_TOLERANT "Tolerant"
#define TRAIT_LEAPER "Leaper"
#define TRAIT_NUTCRACKER "Nutcracker"
#define TRAIT_SEEPRICES "Skilled Appraiser"
#define TRAIT_SEEPRICES_SHITTY "Appraiser"
#define TRAIT_VAMPBITE "Vampire bite"
#define TRAIT_STRONGBITE "Strong Bite"
#define TRAIT_STRONGKICK "Strong Kick"
#define TRAIT_NOBLE "Noble Blooded"
#define TRAIT_DEFILED_NOBLE "Drained Noble Blood"
#define TRAIT_DISGRACED_NOBLE "Formerly Noble Blooded"
#define TRAIT_ASSASSIN_TARGET "Marked for Death"
#define TRAIT_GNOLL_HUNTED "Marked by Gnolls"
#define TRAIT_EMPATH "Empath"
/// Royal Taster councillor and Seneschal. Tasting anything that holds a poison gives a warning.
#define TRAIT_DISCERNING_PALATE "Discerning Palate"
#define TRAIT_EXPLOSIVE_SUPPLY "Explosive Supply"
#define TRAIT_DRUG_SUPPLY "Drug Supply"
#define TRAIT_BOMBER_EXPERT "Explosive Specialist"
#define TRAIT_DUSTRUNNER "Dust Runner"
#define TRAIT_BREADY "Battleready"
#define TRAIT_ARMOUR_LIKED "Fitting Armour"
#define TRAIT_ARMOUR_DISLIKED "Misfitting Armour"
#define TRAIT_FENCERDEXTERITY "Fencer's Dexterity"
#define TRAIT_MAGEDEXTERITY "Mage's Dexterity"
#define TRAIT_MEDIUMARMOR "Maille Training"
#define TRAIT_HEAVYARMOR "Plate Training"
#define TRAIT_DODGEEXPERT "Expert Dodger"
#define TRAIT_MAGEARMOR "Magic Barrier"
/// Guarded: can raise and lower the guard. Grant this, never TRAIT_GUARD_RAISED
#define TRAIT_DECEIVING_MEEKNESS "Deceiving Meekness"
/// The guard is currently raised. Only the Guarded toggles add it, see TRAIT_DECEIVING_MEEKNESS
#define TRAIT_GUARD_RAISED "Guard Raised"
/// Identifying features hidden by Guarded's anonymity toggle
#define TRAIT_ANONYMOUS "Anonymous"
#define TRAIT_CRITICAL_RESISTANCE "Critical Resistance"
#define TRAIT_CRIT_THRESHOLD "NPC Respect Crit Threshold"
#define TRAIT_JOURNEYS_END "Journey's End"
/// Source-scoped pressure from an intact rescue cocoon; never changes wound data.
#define TRAIT_SILK_COMPRESSION "silk_compression"

#define TRAIT_BLOOD_RESISTANCE "Thick Blooded" //50% less bleeding
#define TRAIT_RAGE "Rage"
#define TRAIT_IRONMAN "Construct" // basically rotman but not really, used for diff flavor of some things
#define TRAIT_CRITICAL_WEAKNESS "Critical Weakness"
#define TRAIT_SHATTER_WEAKNESS "Brittle Form"
#define TRAIT_DNR "Bane of Existence"
#define TRAIT_MANIAC_AWOKEN "Awoken"
#define TRAIT_NALEDI "Naledi Complex"
#define TRAIT_SKILLBLESSED "Skill Blessed"
#define TRAIT_LONGSWORDSMAN "Master Longswordman"
#define TRAIT_SABRIST "Renowned Sabrist"
#define TRAIT_BARBARICFIGHTER "Barbaric Fighter"
#define TRAIT_HONORBOUND "Honorbound Tattoos"
#define TRAIT_INFINITE_STAMINA "Indefatigable" //for ai
#define TRAIT_NUDIST "Nudist" //you can't wear most clothes
#define TRAIT_CYCLOPS_LEFT "Cyclops (Left)" //poked left eye
#define TRAIT_CYCLOPS_RIGHT "Cyclops (Right)" //poked right eye
#define TRAIT_INHUMEN_ANATOMY "Inhumen Anatomy" //can't wear hats and shoes
#define TRAIT_NASTY_EATER "Inhumen Digestion" //can eat rotten food, organs, poison berries, and drink murky water
#define TRAIT_WILD_EATER "Beastly Digestion" //can eat raw and rotten food and drink murky water
/// can eat raw and uncooked food, not rotten, not organs, not murky water, etcetera
#define TRAIT_RAW_EATER "Raw Diet"
/// lets you cook spider meat as if you were a drow
#define TRAIT_UNDERDARK_CHEF "Underdark Chef"
/// lets you cut pretzels from butterdough as if you were a dwarf
#define TRAIT_DWARVEN_CHEF "Dwarven Chef"
/// lets you see noble gossip
#define TRAIT_GOSSIPER "Gossiper"
#define INSPIRING_MUSICIAN "Inspiring Musician" // unlocks bardic inspiration stuff
#define TRAIT_NOFALLDAMAGE1 "Fall Damage Reduction"
#define TRAIT_NOFALLDAMAGE2 "Fall Damage Immunity"
/// Trait given only temporarily to prevent being able to Z fall (at all)
#define TRAIT_PREVENT_Z_FALL "Prevent Z fall" // DO NOT GIVE THIS UNDER NORMAL CIRCUMSTANCES
#define TRAIT_MISSING_NOSE "Missing Nose" //halved stamina regeneration
#define TRAIT_OVERWEIGHT "Corpulent"
#define TRAIT_DISFIGURED "Disfigured"
#define TRAIT_SPELLCOCKBLOCK "Bewitched" //prevents spellcasting
#define TRAIT_ANTIMAGIC	"Anti-Magic"
#define TRAIT_ANTISCRYING "Non-Detection"
#define TRAIT_SHOCKIMMUNE "Shock Immunity"
#define TRAIT_PACIFISM	"Pacifism"
#define TRAIT_LUX_FREAK "Lux Abomination" // absolver and stigmata only. Dont give it to people unless they can freely manipulate lux of others (absolver, stigmata and gods so far)
#define TRAIT_NOSLEEP "Fatal Insomnia"
#define TRAIT_FASTSLEEP "Fast Sleeper"
#define TRAIT_BLOODBOUND "Bloodbound"
#define TRAIT_MONSTROUS "Monstrous"
#define TRAIT_LUX_RIPPED "Lux Ripped"
#define TRAIT_GOODLOVER "Fabled Lover"
#define TRAIT_SEEDKNOW "Seed Knower"
#define TRAIT_SQUIRE_REPAIR "Squire Knowledge"
#define TRAIT_TRAINED_SMITH "Trained Smith"
#define TRAIT_KAZENGUNITE_SMITH "Kazengunite Knowledge"
#define TRAIT_CAUTIOUS_FISHER "Cautious Fisher"
#define TRAIT_POLYTHEIST "Polytheist"
#define TRAIT_MONOTHEIST "Monotheist"
#define TRAIT_GUARDSMAN "Vigilant Guardsman"
#define TRAIT_TAVERN_FIGHTER "Tavern Fighter"
#define TRAIT_BATHHOUSE_DANCER "Bathhouse Dancer"
#define TRAIT_FROZEN_STAMINA "Frozen Stamina"
#define TRAIT_WOODSMAN "Talented Woodsman"
#define TRAIT_LAMIAN_TAIL "Lamian Tail"
#define TRAIT_DUNGEONMASTER "Ruthless Jailor"
#define TRAIT_DEATHBARGAIN "Death Bargain" // Used by UNDERMAIDEN'S BARGAIN
#define TRAIT_RITUALIST "Ritualist"  // Allows use of ritual chalk
#define TRAIT_INQUISITION "Otavan Adherent"
#define TRAIT_CLERGY "Clergy of the Azurian Church"
//Edge case Factionals
#define TRAIT_UNCONVERTIBLE "Unconvertible" //patron-change related, unconvertable.
#define TRAIT_RECENT_CONVERT "Recent Convert"
//Deadites - Handles self healing + Examines + Combat/Mobility Shutdowns
#define TRAIT_DEADITE "Deadite"
#define TRAIT_WEAPONLESS "Abboteer's Vow"//used by disciples to lock pure unarmed combat while allowing tool use.
#define TRAIT_GOODTRAINER "Good Trainer"
#define TRAIT_BADTRAINER "Bad Trainer"
#define TRAIT_OUTDOORSMAN "Outdoorsman"
#define TRAIT_WILDERNESSGUIDE "Wilderness Guide"
#define TRAIT_SEA_DRINKER "Denizen of the Deep"
/// Won't be frozen when swimming in water
#define TRAIT_WATERLOVING "Water loving"
#define TRAIT_BOGWALKER "Bog Walker"
#define TRAIT_STUDENT		"Student"
#define TRAIT_INTELLECTUAL "Intellectual"
#define TRAIT_GRAVEROBBER "Experienced Grave Robber"
#define TRAIT_PURITAN "Otavan Emissary"
#define TRAIT_PURITAN_ADVENTURER "Interrogator"
#define TRAIT_HEARTFELT "Heartfelt"
#define TRAIT_MIRROR_MAGIC "Mirror Magic"
#define TRAIT_WITCH "They fear me, but I am useful to them."
#define TRAIT_INFINITE_ENERGY "Boundless Energy" //infinite fatigue (blue bar) but not infinite stamina
#define TRAIT_PERMAMUTE "Permanent Mute"
#define TRAIT_EXCOMMUNICATED "Excommunicated"
#define TRAIT_HERESIARCH "Forbidden Knowledge"//Church curse protection. Stronger heretic spires. Heretic conversion handling.
#define TRAIT_DREAMWALKER "Dreamwalker"
#define TRAIT_PONYGIRL_RIDEABLE "Mount" //riding
#define TRAIT_BLACKLEG	"Blackleg" //Rig coin flips and dice. Fluvian exclusive.
#define TRAIT_BEWINGED "Bewinged" // gives u +1 to jump. I like to add & remove this via organ.
#define TRAIT_OVIPOSITOR "Oviposition"
#define TRAIT_DEATHBYSNUSNU "Bed Breaker" //What do you think? Pelvis crushing and increased pain.
#define TRAIT_HUMEN_INGENUITY "Humen Ingenuity"//25% cheaper sleep levels.
#define TRAIT_JACKOFALLTRADES "Jack of All Trades"	//Reduces skill up cost
#define TRAIT_HELLSPAWN "Hellspawn"//15% chance to avoid ignition.
#define TRAIT_WING_BOUND "Wing Bound"//Welcome back, OldAcrobat. Offbalance (12s) and stun(2s) from falling 1Z, but no damage.
#define TRAIT_DWARF_REPAIR "Dwarvish Knowledge"//Squire Repair, but very slightly worse. Only for needle / hammer.
#define TRAIT_DRUNK_HEALING "Drunk Healing"//Having anything with booze power of 25 or more in your system slowly heals you.
#define TRAIT_SIMPLESPEECH "Simple Speech" // Can only say the 1000 most common English-language words; other words get modified
#define TRAIT_BLOODPOOL_BORN "Bloodpool Born"
#define TRAIT_ROYALSERVANT "Household Insight" // Let's you see the keep inhabitants liked/hated food/drink
#define TRAIT_WAGES_SUSPENDED "Wages Suspended" //Stops nerve master daily pay for this guy
#define TRAIT_SCALEARMOR "Weathered Scales"//Mage armor, refluffed to scales.
#define TRAIT_HEMOPHAGE "Hemophage"//You can drink blood for heals, but normal food and water makes you ill. Shitty vampire.
#define TRAIT_THINBLOOD "Thinblood"
#define TRAIT_BAOTHA_FERTILITY_BOON "Marked and shaped by Baotha" //Able to be impregnated, has permanent womb tattoo and stronger version of nympho vice
// chastity traits are defined in chastity_core.dm since they're pretty specific and it's easier to keep them there, but here are the trait defines for them:
#define TRAIT_CHASTITY_FULL "Chastity Belt" //Prevents most penetrative sexual activity. Given by chastity belt.
#define TRAIT_CHASTITY_CAGE "Chastity Cage" //Prevents most penis action sexual activity. Given by chastity cage.
#define TRAIT_CHASTITY_PENIS_BLOCKED "Penis Shielded"
#define TRAIT_CHASTITY_VAGINA_BLOCKED "Vagina Shielded"
#define TRAIT_CHASTITY_ANAL "Anal Shield" //Prevents penetrative anal sex. Given by a chastity device with an anal shield.
#define TRAIT_CHASTITY_SPIKED "Genital Spikes" // Causes discomfort during arousal.
#define TRAIT_CHASTITY_LOCKED "Locked Chastity Device" // Prevents removal of the chastity device.
#define TRAIT_EXTREME_TEMPERATURE_IMMUNE "Extreme Temperature Immunity" //immunitty to heatstroke and frostbite without damage reduction
#define TRAIT_COMPLIANT "Compliant" //forced to be compliant
#define TRAIT_TRAINED_COMBATANT "Trained Combatant" //Allows reaching expert level in combat skills
#define TRAIT_MARTIAL_PROWESS "Martial Prowess" //allows mastering weapon skills
#define TRAIT_SELF_AWARE "Self Aware" //Absolver/Stigmata trait that allows them to self-diagnose and get full damage numbers.
#define TRAIT_DEADITE_RESISTANCE "Deadite Resistance"
#define TRAIT_COLD_RESISTANCE "Cold Resistance"
#define TRAIT_HEAT_RESISTANCE "Heat Resistance"
#define TRAIT_STEPPE_RIDER "Steppe Rider"
#define TRAIT_HEARTY_DRINKER "Hearty Drinker"
#define TRAIT_BATTLE_CRY "Battle Cry"
#define TRAIT_METICULOUS "Meticulous"
#define TRAIT_SLOW_METABOLISM "Slow Metabolism"
#define TRAIT_GOLD_AFFINITY "Gold Affinity"
#define TRAIT_WATCHFUL "Watchful"
#define TRAIT_LOCAL_KNOWLEDGE "Local Knowledge"
#define TRAIT_SOFT_FOOTED "Soft Footed"
#define TRAIT_LIGHT_SENSITIVITY "Light Sensitivity"
#define TRAIT_ANCESTOR_GUARDIAN "Ancestor Guardian"
#define TRAIT_SCOMGNET_AUTHORIZED "SCOMgnet Authorized" //If the inquisitor deems someone worthy of their communications.

//travel zone traits
#define TRAIT_BANDITCAMP "banditcamp"
#define TRAIT_DUNGEONMASTER_LABOR_CAMP "dungeonmasterlaborcamp"
#define TRAIT_VAMPMANSION "vampiremansion"
#define TRAIT_ZURCH 	"Hidden Domiciles" //allows entry to Wretch Camp
#define TRAIT_LICHLAIR "lichlair" //Access to the lich's lair on the CentCom Z level.

//Hearthstone port (Tracking)
#define TRAIT_PERFECT_TRACKER "Huntmaster" //Will always find any tracks and analyzes them perfectly.
#define TRAIT_ZIZOSIGHT "Blessing of Zizo" // I can see just a bit more clearly in darkness.
#define TRAIT_NOCSIGHT "Blessing of Noc" // I can see just a bit more clearly in darkness.
#define TRAIT_DEATHSIGHT "Veiled Whispers" // Is notified when a player character dies, but not told exactly where or how.
//Hearthstone/Azure end.

// ROGUEspecialTRAITS (description when rmb skills button)
#define TRAIT_CIVILIZEDBARBARIAN "Expert Pugilist"
#define TRAIT_COMICSANS "Annoying Face"
#define TRAIT_WATERBREATHING "Water Breathing"
#define TRAIT_INK_AFFINITY "Paint Affinity"
#define TRAIT_BLEED_PAINT "Paint Blood"
#define TRAIT_DREAM_FRAGMENTS "Dream Fragments"
#define TRAIT_INFUSION "Pylon Infusion"
#define TRAIT_POSSESSED "Possessed"
//Undivided
#define TRAIT_UNDIVIDED "The Ten Undivided"

// PATRON GOD TRAITS
#define TRAIT_ROT_EATER "Blessing of Pestra" //can eat rotten food
#define TRAIT_ORGAN_EATER "Blessing of Graggar" //can eat organs
#define TRAIT_KNEESTINGER_IMMUNITY "Blessing of Dendor"
/// Gained when you become soulbound to a tree
#define TRAIT_DENDOR_SOULBOUND "Dendor Soulbound"
#define TRAIT_SOUL_EXAMINE "Blessing of Necra" //can check bodies to see if they have departed
#define TRAIT_CRACKHEAD "Blessing of Baotha" //will never overdose
#define TRAIT_CHOSEN "Astrata's Chosen"
#define TRAIT_ABYSSOR_SWIM "Blessing of Abyssor" //less base fatigue drain when swimming
#define TRAIT_XYLIX "Blessing of Xylix" //secret thieves cant language
#define TRAIT_XYLIX_DEVOTEE "Xylixian Fateweaver" // fate-weaving and luck-based bonuses
#define TRAIT_FORGEBLESSED "Blessing of Malum" //Reduces the fatigue cost of smithing a bit.
#define TRAIT_APRICITY	"Apricity" //Decreased stamina regen time during "day" and less so during night
#define TRAIT_SHARPER_BLADES "Sharper Blades" //Weapons lose less blade integrity
#define TRAIT_JUSTICARSIGHT "Blessing of Ravox" //Allows seeing bounties and crimes when examining outlaws.
#define TRAIT_EXTEROCEPTION	"Exteroception" //See others' hunger and thirst; pairs well with empath.
#define TRAIT_BETTER_SLEEP	"Better Sleep" //Recover more energy (blue bar) when sleeping
#define TRAIT_LEECHIMMUNE "Unleechable" //leeches wont attach in bog squares + dendor boon.
#define TRAIT_LONGSTRIDER "Longstrider"
#define TRAIT_VOTARY "Votary"
#define TRAIT_HOLYWARRIOR "Holy Warrior"
#define TRAIT_PSYDONIAN_GRIT "Psydonian Grit" // Pain Tolerance. Through faith, ENDURE.
#define TRAIT_PSYDONITE "Psydonite's Devotion" // Anti-Miracles on a selective basis, anastasis / cure rot still apply.
#define TRAIT_BLACKBAGGER "Apprehension Techniques" // Capable of using Garrotes and Blackbags. Apprehension techniques.
#define TRAIT_RESONANCE "Resonance Caster"//Casting miracles will buff nearby miraclists. Or, would, had I finished it. Instead it applies fortify in an AoE. - Carl
/// Snowflake trait given to Eoran's wearing their bud
#define TRAIT_EORAN_CONTENTED "Eoran Contented"

// PATRON GOD CURSES

#define TRAIT_CURSE "Curse" //source
#define TRAIT_CURSE_ASTRATA "Curse of Astrata" //Cannot sleep and burn up in sunlight
#define TRAIT_CURSE_NOC "Curse of Noc" //Cannot use magic and burn up in moonlight
#define TRAIT_CURSE_DENDOR "Curse of Dendor"//It will do something once I decide what that will be
#define TRAIT_CURSE_ABYSSOR "Curse of Abyssor" //fears the water and cannot open sleep menu
#define TRAIT_CURSE_RAVOX "Curse of Ravox" // effect same as -2 (-40% parry -40% dodge -40% accuracy) to all weapon skills
#define TRAIT_CURSE_NECRA "Curse of Necra" //critical weakness and CON nuke
#define TRAIT_CURSE_XYLIX "Curse of Xylix" //no fortune
#define TRAIT_CURSE_PESTRA "Curse of Pestra" //less stamina, cannot run and missing nose
#define TRAIT_CURSE_MALUM "Curse of Malum" //cannot craft or use smith hammer or level skills in sleep menu
#define TRAIT_CURSE_EORA "Curse of Eora" //world is ugly
#define TRAIT_CURSE_RESIST "Curse Resistance" //Some folk with a tendency to get cursed are resistant

// ASCENDANT CULTIST TRAITS (all of them recognize each other)
#define TRAIT_COMMIE "Blessing of Matthios" //recognized by bandits as an ally
#define TRAIT_CABAL "Of the Cabal" //Zizo cultists recognize each other too
#define TRAIT_HORDE "Anointed" //Graggarites also recognize each other
#define TRAIT_DEPRAVED "Fallen" //Baothans also recognize each other
#define TRAIT_MATTHIOS_EYES	"Eyes of Matthios" //Examine to see the most expensive item someone has (Replaces shitty-appraisal)
#define TRAIT_GILDED_SIGHT "gilded_sight"
#define TRAIT_SILENT_LOCKPICK "silent_lockpick"
//The Archdevil, Vheslyn, The Leviathan, The Earth Mover
#define TRAIT_UNFORGIVABLE "Unforgivable" //Handles Vheslynite gibbing, miracle backfires, confession/conversion killing, etc.

//ASCENDANT GOD CURSES

#define TRAIT_CURSE_ZIZO "Curse of Zizo" //int nuke and no magic
#define TRAIT_CURSE_GRAGGAR "Curse of Graggar" //str nuke, inhumen anatomy and disfigurment
#define TRAIT_CURSE_MATTHIOS "Curse of Matthios" //lck nuke and clumsy
#define TRAIT_CURSE_BAOTHA "Curse of Baotha" //nudist

// Generic
#define TRAIT_BASHDOORS "Door Basher"
#define TRAIT_NOMOOD "Moodless"
#define TRAIT_DETACHED "Detached"
#define TRAIT_BAD_MOOD "Bad Mood"
#define TRAIT_NIGHT_OWL "Night Owl"
#define TRAIT_BEAUTIFUL "Beautiful"
/// lesser version of beautiful
#define TRAIT_PRETTY "Pretty"
#define TRAIT_UNSETTLING "Unsettling"
#define TRAIT_SCARRED "Scarred"
#define TRAIT_SIMPLE_WOUNDS "simple_wounds"
#define TRAIT_VAMP_DREAMS "vamp_dreams"
#define TRAIT_LIMPDICK "Limp Dick"
/// This body has a massive pintle: bought with triumphs at spawn (TRAIT_GENERIC) or free as a gnoll species trait. Re-applied whenever a Large pintle is inserted.
#define TRAIT_MASSIVE_PINTLE "massive_pintle"
#define TRAIT_SEXPASS "sexpass"
#define TRAIT_STEELHEARTED "Steelhearted" //no bad mood from dismembering or seeing this
#define TRAIT_IWASREVIVED "iwasrevived" //prevents PQ gain from reviving the same person twice
#define TRAIT_IWASUNZOMBIFIED "iwasunzombified" //prevents PQ gain from curing a zombie twice
#define TRAIT_IWASHAUNTED "iwashaunted" //prevents spawning a haunt from a decapitated body twice
#define TRAIT_PSYCHOSIS "Psychosis" //replaces all ambience with creepy shit
#define TRAIT_FRESHSPAWN "freshspawn" //marker on freshly-spawned ambush/quest mobs; set for 60s after spawn, never read - inert marker matching AP
#define TRAIT_SCREENSHAKE "Tremors" //screen will always be shaking, you cannot stop it
#define TRAIT_NORUN "Decayed Flesh"
#define TRAIT_PUNISHMENT_CURSE "PunishmentCurse"
#define TRAIT_LEPROSY "Leprosy"
#define TRAIT_NUDE_SLEEPER "Nude Sleeper"
#define TRAIT_LOOSE_STRAPS "Loose Straps"
#define TRAIT_WEAK_HEART "Weak Heart"
#define TRAIT_SILVER_BLESSED "Silverblessed"
#define TRAIT_UNLYCKERABLE "Lycker Immunity"
#define TRAIT_OUTLANDER "Outlander"
#define TRAIT_OUTLAW "Outlaw"
#define TRAIT_ALDERMAN "Alderman of the Assembly"
#define TRAIT_ALDERMAN_CENSURED "Assembly Censure"
#define TRAIT_ARREARS "In Arrears" // poll-tax defaulter (POLL_TAX_DEBT_DAYS_TO_DEBTOR+ days owed) — cleared when the debt is paid
#define TRAIT_DEBTOR "Debtor" // generic loan defaulter — always applied alongside a faction-specific trait
#define TRAIT_DEBTOR_CROWN "Debtor of the Crown"
#define TRAIT_DEBTOR_CHURCH "Debtor of the Church"
#define TRAIT_DEBTOR_MERCHANT "Debtor of the Merchant Guild"
#define TRAIT_DEBTOR_BATHHOUSE "Debtor of the Bathhouse"
#define TRAIT_AGENT_MERCHANT "Agent of the Merchant Guild"
#define TRAIT_AGENT_BATHHOUSE "Agent of the Bathhouse"
#define TRAIT_AGENT_CHURCH "Ecclesiastical Benefactor"
#define TRAIT_OWNED_SLAVE "Owned Slave"
#define TRAIT_KNOWNCRIMINAL "Known Criminal"
#define TRAIT_BIGGUY "Big Guy"
#define TRAIT_RESIDENT "Resident"
#define TRAIT_COUNTERCOUNTERSPELL "Counter Counterspell"
#define TRAIT_UNSEEMLY "Ugly"
#define TRAIT_HERETIC_SEER "Heretic Seer"
#define TRAIT_DUALWIELDER "Dual Wielder"
#define TRAIT_SENTINELOFWITS "Sentinel of Wits"
#define TRAIT_KEENEARS "Keen Ears"
#define TRAIT_CICERONE "Cicerone"
#define TRAIT_EASYDISMEMBER	"Easy Dismemberment"
#define TRAIT_HARDDISMEMBER	"Hard Dismemberment"
#define TRAIT_EASYDECAPITATION "Easy Decapitation"
#define TRAIT_NOPAIN	"Painless"
#define TRAIT_NOPAINSTUN	"Enduring"
// Bypass failure chances for the delimb paincrit roll
#define TRAIT_NUMBED_LIMBS	"Numbed Limbs"
#define TRAIT_NOBREATH	"Breathless"
#define TRAIT_TOXIMMUNE	"Poison Immune"
#define TRAIT_GRABIMMUNE "Unstoppable"
//Magic Related
#define TRAIT_ARCYNE "Arcyne Training" //enables full-mage interactions
#define TRAIT_LEYLINE_ATTUNEMENT "Leyline Attunement" //enables echanting
#define TRAIT_LEYLINE_EXPERTISE "Leyline Expertise" // gives more leyline charges
#define TRAIT_ROTMAN "Rotman"
#define TRAIT_ZOMBIE_IMMUNE "Deadite Immunity" //immune to deadite infection
//Dusting/Respawn related
#define TRAIT_DUSTABLE "Dustable"
#define TRAIT_DUST_DELETE_GEAR "Dust Delete Gear"
#define TRAIT_NOHUNGER	"Foodless"
#define TRAIT_DARKVISION "Darksight"
#define TRAIT_NITEVISION "Nitevision"
#define TRAIT_NOCSHADES "Nocshaded"
#define TRAIT_SANDSTORMED "Sandstormed"
#define TRAIT_LIGHT_STEP	"Light Step"
#define TRAIT_AZURENATIVE "Vale Native"
#define TRAIT_SLEUTH	"Sleuth"
#define TRAIT_HARDSHELL "Hardshell"
#define TRAIT_WOODWALKER "Woodwalker"
#define TRAIT_BITERHELM "Helmetbiter" // just use this to get helmets which are bitey.
#define TRAIT_THROWINGARM "Throwing Arm"
#define TRAIT_STRENGTH_UNCAPPED "Strength Unbound"	//ignores the STR softcap.
/// Allows you to move faster than the speed softcap
#define TRAIT_UNCAPPED_SPEED "Speed Unbound"
#define TRAIT_EORAN_CALM "Eoran Calm"
#define TRAIT_EORAN_SERENE "Eoran Serenity"
#define TRAIT_WARLOCK "Warlock" // Cancels out weapon w/ casting penalities, exclusive to rituos
#define TRAIT_NOWW "Werevolf Immunity"
#define TRAIT_EORAN_PITY "Eoran Commitment" //prevents using the eora seed pity mechanic
#define TRAIT_NECRAS_VOW "Necra's Vow"
#define TRAIT_PESTRAS_BLESSING "Pestra's blessing"
#define TRAIT_ADRENALINE_RUSH "Adrenaline Rush"
#define TRAIT_HALLOWED "Hallowed" //No need of psicross req for miracles.
#define TRAIT_DYES "Dyemaster"
#define TRAIT_GOODWRITER "Great Writer"
#define TRAIT_NODEF "Recklessness"
#define TRAIT_LEYLINE_HASTE "Leyline's Clarity"
#define TRAIT_ARCYNE_SAGE "Arcyne Sage"
#define TRAIT_SWIFTCAST "Spell Acceleration"
#define TRAIT_COMBAT_AWARE	"Combat Aware"
#define TRAIT_SILVER_WEAK "Silver Weakness"
#define TRAIT_BITENORECOIL "Sturdy Fangs"
/// Held while wearing a silver psycross in a valid slot. Wards off a vampire trying to drink from you.
#define TRAIT_WORN_SILVER_PSICROSS "worn_silver_psicross"
#define TRAIT_ASSASSIN	"Assassin"
#define TRAIT_EQUESTRIAN "Equestrian"
#define TRAIT_SPIDERBORN "Spiderborn"// drow merc snowflake version of saddleborn that only works with drider mounts
#define TRAIT_REGROW_LIMBS "Regrow Limbs" //OV ADD, regrows lost limbs at cost of nutrition
#define TRAIT_GANG_A "Gang Rontz Ratz"
#define TRAIT_GANG_B "Gang Blortz Volves"
#define TRAIT_NATURALARMOR "Tough Skin"
#define TRAIT_CLERGYRADICAL "Radical member of Clergy"
#define TRAIT_ON_BOAT "on_boat"
#define TRAIT_OAR "oar"
#define TRAIT_OAR_PROPELLED "oar_propelled"
#define TRAIT_ALLOWS_BUCKLED_FACING "allows_buckled_facing"
#define CONTRACT_SPAWN_TRAIT "contract-spawn"
#define TRAIT_FORBIDDEN_RESEARCH "Forbidden research"

// ARMOR / CLOTHING GIVEN TRAITS (GIVEN BY WEARING CLOTHES/ARMOR PIECES)
#define TRAIT_MONK_ROBE	"Holy Vestatures"
#define TRAIT_BLACKOAK "Heritage Vision"
#define TRAIT_VENOMOUS "Venomous"
#define TRAIT_OVERTHERETIC "Overt Heretic"//Applied on someone who has rites buffs. Armour, rituos, etc.
#define TRAIT_SPELL_DISPERSION "Barrier Dispersion"
#define TRAIT_CONVICTION "Conviction" //Can hear Tennite prayers. Praying heals and provides nutrition.
#define TRAIT_STANDARD_BEARER "Standard Bearer"//Can use the keep's standard to provide buffs and rally the retinue.
#define TRAIT_CHIRURGEONS_MATE "Chirurgeon's Mate" //Cant revive the dead. Weapon skills stop at journeyman.
#define TRAIT_THIEF_TAKER "Thief-Taker" //Reads clues with a magnifying glass, takes prints with a casebook.
#define TRAIT_CITY_WATCH "City Watch" //Ties people up faster, better town buff, hears the watch horn, sees unpaid fines.
#define TRAIT_KNOWN_FACES "Known Faces" //City Watch who see bounties on a bare face.
#define TRAIT_WHITE_STAG "Stag Protection"
#define TRAIT_EDIT_DESCRIPTORS "Edit Descriptors"

// Economic Roles Traits
// Most of these should NOT be given to any true combat roles (I.E. anything with Dexpert or Miracle / Good Magic) with very few exceptions
// Pilgrims and non-combat roles can have these as a treat
// Most crafting skills are now gated to Apprentice, unless there's a corresponding trait that unlocks them. These are gained for free by economic roles, and towner jobs
// Carpentry and Masonry are niche skills used for building and repairing structures, therefore they're not gated.
#define TRAIT_MEDICINE_EXPERT "Expert Physicker" // Medicine
#define TRAIT_ALCHEMY_EXPERT "Expert Alchemist" // Alchemy. This is gated to Jman by default.
#define TRAIT_SMITHING_EXPERT "Expert Forgehand" // X-Smithing, Smelting, Engineering, Mining, Pottery.
#define TRAIT_SEWING_EXPERT "Expert Clothier" // Sewing, Skincrafting, Leathercraft and Butchering.
#define TRAIT_SURVIVAL_EXPERT "Expert Survivalist" // Butchering, Cooking, Fishing & Skincraft, Sewing = Jman.
#define TRAIT_HOMESTEAD_EXPERT "Expert Homesteader" // Farming, Mining, Cooking, Fishing, Butchering, Lumberjacking (All Labor), Pottery. Skincraft + Sewing = Jman.
#define TRAIT_SELF_SUSTENANCE "Self-Sustenance" // Unlocks all gated crafting skills to Jman. Wretches & Antags only.

// To limit the legendary picaxes to specyfic classes. Everything else uncaps to expert max
#define TRAIT_LEGENDARY_MINER "Trained Miner"

// Additional trait given to the Tailor job, allowing it to weave cloth on a loom from 1 fibers instead of 2.
#define TRAIT_EFFICIENT_WEAVER "Efficient Weaver"

// Hunting Traits
#define TRAIT_MASTERFUL_HUNTER "Masterful Hunter"
#define TRAIT_EXPERT_HUNTER "Expert Hunter"
#define TRAIT_DEATHLESS "Deathless"

// Weaponry Traits
// Intended for very powerful, very specific or gimmicky weapon skills.
// Firearms, as an example, is one of them. We do not let someone get above JMAN without it.
#define TRAIT_FUSILIER "Fusilier"//Firearm above JMAN, since mass training is possible. On top of removing dangerous interactions.
#define TRAIT_ENGINEER "Engineer's Knowledge"// this should never be given to anyone besides the guild engineer.

//item and enchantment traits should go under here as new ones get added
#define TRAIT_ENGINEERING_GOGGLES "Engineering Goggles"

//role related traits
#define TRAIT_MASTER_CARPENTER "Master Carpenter"
#define TRAIT_MASTER_MASON "Master Masonry"
#define TRAIT_ROYAL_SUBSIDY "Royal Subsidy"

#define TRAIT_TRIBAL "Island Tribe-member"

// If you want description to show up you gotta have the trait name defined BEFORE this lol

GLOBAL_LIST_INIT(roguetraits, list(
	TRAIT_STEELHEARTED = span_info("I have hardened nerves, and do not waiver from the sight of violence in battle."),
	TRAIT_OUTLANDER = span_info("Those of the realm see me as not of their land."),
	TRAIT_OUTLAW = span_info("This land's nervelocks and castificos reject my touch."),
	TRAIT_ALDERMAN = span_info("Alderman of the Assembly, voice of the respectable citizenry of Rotwood Vale. Upon my charter I may spend the Crown's Purse and commission the realm's defense within the bounds the Commons have set me."),
	TRAIT_ALDERMAN_CENSURED = span_warning("The Assembly has censured my name. No seat, no warrant shall be mine until the week ends."),
	TRAIT_DEBTOR = span_warning("I am a defaulter on a debt. My name is known to those I owe."),
	TRAIT_DEBTOR_CROWN = span_warning("I am indebted to the Crown's coffers."),
	TRAIT_DEBTOR_CHURCH = span_warning("I am indebted to the Church."),
	TRAIT_DEBTOR_MERCHANT = span_warning("I am indebted to the Merchant Guild."),
	TRAIT_DEBTOR_BATHHOUSE = span_warning("I am indebted to the Bathhouse."),
	TRAIT_AGENT_MERCHANT = span_info("I am a chartered agent of the Merchant Guild. I keep its tally and ledger."),
	TRAIT_AGENT_BATHHOUSE = span_info("I am an agent of the Bathhouse. I keep its tally and ledger."),
	TRAIT_AGENT_CHURCH = span_info("I am a Benefactor of the Church. The faithful know my name."),
	TRAIT_OWNED_SLAVE = span_info("I am a marked slave, previously broken and now owned by a Master."),
	TRAIT_LEPROSY = span_necrosis("I'm a disgusting leper..."),
	TRAIT_VOTARY = span_info("I'm of the Holy See's own. I feel most comfortable on hallowed ground."),
	TRAIT_TAVERN_FIGHTER = span_info("I am vigilant in my duties. The Tavern is my home, none shall dare oppose me or skip out on payment."),
	TRAIT_BATHHOUSE_DANCER = span_info("I am trained in the bathhouse arts. Within its walls I can dance and shake for a patron all night without tiring."),
	TRAIT_GUARDSMAN = span_info("I am vigilant in my duties. In the town I am sworn to protect, my abilities are sharper due to my routine and familiarity."),
	TRAIT_WOODSMAN = span_info("I am vigilant in my duties. In the outdoor wilderness I am sworn to protect, my abilities are sharper due to my routine and familiarity."),
	TRAIT_DEATHBARGAIN = span_info("A horrible deal has been prepared in your name. May you never see it fulfilled..."),
	TRAIT_RITUALIST = span_info("I am skilled in the holy arts. Using ritual chalk, I can more deftly channel my God's powers via runes."),
	TRAIT_INSPIRING_MUSICIAN = span_info("The flow of battle dances to my song!"),
	TRAIT_INQUISITION = span_info("I serve the Holy Otavan Inquisition. From a passing glance, I can recognize all other adherents within the local sect."),
	TRAIT_WEAPONLESS = span_info("My vows forbid me from using weaponry... but they did not forbid me from using my fists!"),
	TRAIT_CHOSEN = "Astrata choose you to represent her glory.",
	TRAIT_WEBWALK = "I can move freely between webs.",
	TRAIT_NOSTINK = span_dead("My nose is numb to the smell of decay."),
	TRAIT_REDOLENT = span_warning("My body odor is strong and distinct. Without regular baths, others will notice..."),
	TRAIT_ZJUMP = "Time to reach a new high.",
	TRAIT_JESTERPHOBIA = span_warning("I have a severe irrational fear of Jesters"),
	TRAIT_XENOPHOBIC = span_warning("Lesser races pollute our land"),
	TRAIT_TOLERANT = span_info("I dream of an ideal future, one with peace between all races"),
	TRAIT_NIGHT_OWL = span_info("I enjoy spending my time in the night."),
	TRAIT_BEAUTIFUL = span_info("People love looking at my face"),
	TRAIT_PRETTY = span_info("I'm told I'm rather easy on the eyes."),
	TRAIT_BEAUTIFUL_UNCANNY = span_info("<i>Some</i> would say my visage is an artwork created by the gods themselves; the others call me an unsettling abomination."),
	TRAIT_UNSETTLING = span_warning("My appearance is deeply unsettling to most. There's something profoundly wrong about my features."),
	TRAIT_SCARRED = span_info("My face bears terrible scars that make identification difficult."),
	TRAIT_BAD_MOOD = span_warning("Everything just seems to piss me off"),
	TRAIT_LEAPER = "I can leap like a frog, landing where I want.",
	TRAIT_NUTCRACKER = "I love kicking idiots in the nuts!",
	TRAIT_SEEPRICES = "I can tell the prices of things down to the zenny.",
	TRAIT_SEEPRICES_SHITTY = "I can tell the prices of things... <i>Kind of</i>.",
	TRAIT_STRONGBITE = span_info("Stronger bites, critical bite attacks."),
	TRAIT_VAMPBITE = span_info("Your bite's victims going to feel very, VERY good."),
	TRAIT_STRONGKICK = span_info("My kicks knock people down and back a step, consistently. There's no need for obstacles."),
	TRAIT_THROWINGARM = span_info("I throw items slightly faster, farther, and harder."),
	TRAIT_IGNORESLOWDOWN = span_info("Nothing stops this carriage!"),
	TRAIT_IGNOREDAMAGESLOWDOWN = span_info("Hits slow me down no longer."),
	TRAIT_NOBLE = span_blue("I'm of noble blood."),
	TRAIT_PACIFISM = span_info("I cannot harm another living being."),
	TRAIT_LUX_FREAK = span_warning("I possess the ability to manipulate the lux of others."),
	TRAIT_EORAN_CONTENTED = span_info("I feel much at ease."),
	TRAIT_DEFILED_NOBLE = span_blue("I'm of noble blood but... Something feels off!"),
	TRAIT_DISGRACED_NOBLE = span_warning("I was a scion of a noble house... long ago."),
	TRAIT_ASSASSIN_TARGET = span_warning("Something in my past has made me a target. I'm always looking over my shoulder."),
	TRAIT_GNOLL_HUNTED = span_cultsmall("Graggar's champions hunger for me. I hear their cackles anywhere I go."),
	TRAIT_EMPATH = span_info("I can notice when people are in pain."),
	TRAIT_DISCERNING_PALATE = span_info("My tongue was trained in service of the Duke's table. I can taste when something has been poisoned."),
	TRAIT_BREADY = span_info("Defensive stance does not passively fatigue me. I regain energy slowly over time."),
	TRAIT_ARMOUR_LIKED = span_greentext("I'm wearing something more suited to my style."),
	TRAIT_ARMOUR_DISLIKED = span_warning("I'm wearing something that burdens me."),
	TRAIT_FENCERDEXTERITY = span_info("I've trained my entire lyfe around the art of unarmoured fencing, affording myself unmatched speed when wearing very light armour. I'm very choosy otherwise."),
	TRAIT_MAGEDEXTERITY = span_info("The stiff, miserly sensation of metal and hard leather impedes the fluidity of my spell gestures -  I shan't wear them if I can avoid it. Fie! Who needs armor when you've the infinite wisdom of the Arcyne?"),
	TRAIT_SKILLBLESSED = span_greentext("I've reunited with an old friend of mine. All is well."),
	TRAIT_LONGSWORDSMAN = span_info("\"I will crush anyone who opposes me. I am of royal blood. I dispense justice, advance the cause of good and destroy evil. To those who learn my crossings I will grant great fame and renown in the art of armed fighting.\" - I fight like a Master when I wield a traditional longsword and I know how to perform master strikes with them."),
	TRAIT_SABRIST = span_info("I've learned all there is to know about the Southern curve. When using a szöréndnížine sabre, I fight like a Master. My swings are innately more accurate when targetting hands and arms."),
	TRAIT_BARBARICFIGHTER = span_info("\"I AM NO COWARD - COME AND MAKE YOUR END, NOBLE WHORESONS! TO BLEED IS TO AWAKEN, AND MORE MUST FALL BEFORE I AM SATISFIED. \" - I am able to fight with the unrelenting fury and offensive savagery of a true barbarian when I wield my favored weapon, SAIGASPLITTER - although any poleaxe will do in a pinch."),
	TRAIT_MEDIUMARMOR = span_info("I can move freely in medium armor."),
	TRAIT_HEAVYARMOR = span_info("I can move freely in heavy armor."),
	TRAIT_DODGEEXPERT = span_info("I am much better at dodging incoming strikes, when dressed in either light armor or nothing at all. Heavier armor, such as maille or plate, is too burdensome for me to quickly maneuver in."),
	TRAIT_BOMBER_EXPERT = span_greentext("I know explosives inside and out. I can draw grenades from a bombdolier instantly, and I've learned how to squeeze an extra bomb out of my supply runs."),
	TRAIT_EXPLOSIVE_SUPPLY = span_greentext("I've a supplier of bombs. I can request one delivered to my mailbox once a day."),
	TRAIT_DRUG_SUPPLY = span_greentext("I've a supplier of drugs. I can request one delivered to my mailbox once a day."),
	TRAIT_DUSTRUNNER = span_greentext("I run dust for the Guild. Other runners and their patrons can recognize me by the signs."),
	TRAIT_MAGEARMOR = span_info("My magics can protect me from a blow every so often."),
	TRAIT_DECEIVING_MEEKNESS = span_info("People look at me and think I am a weakling. They are mistaken. I've learned how to hide my vices and true beliefs from others."),
	TRAIT_CRITICAL_RESISTANCE = span_info("My constitution is iron-clad. My lifeblood flows slowly, I can resist the first few criitical wounds that would fell others, but repeated punishment will overwhelm my defenses."),
	TRAIT_JOURNEYS_END = span_info ("As the lyfe ebbs from my veins, my resolve hardens to push through. Do not go quietly into that good nite."),
	TRAIT_BLOOD_RESISTANCE = span_info("My body is taut, and my blood runs slower. I bleed far less than others."),
	TRAIT_RAGE = span_info ("PAIN AND INJURY FUELS MY BATTLERAGE!"),
	TRAIT_CRITICAL_WEAKNESS = span_danger("I am weak to wounds that others could survive."),
	TRAIT_SHATTER_WEAKNESS = span_danger("My form is especially brittle and frail. A critical, shattering blow to my chest or spine will kill me instantly."),
	TRAIT_DNR = span_danger("My lux' vigor is weak. There is no hope for me. This lyfe is all I have."),
	TRAIT_MANIAC_AWOKEN = span_danger("I am <b>WAKING UP</b> and the sheeple know this. They will resist."),
	TRAIT_NALEDI = span_info("I hail from the Fallen lands of Naledi. My blood and knowledge storied in yils of texts and techniques. My birthright is my pride."),
	TRAIT_INFINITE_STAMINA = "I have boundless energy, I will never tire.",
	TRAIT_NUDIST = "I <b>refuse</b> to wear clothes. They are a hindrance to my freedom.",
	TRAIT_CYCLOPS_LEFT = span_warning("My left eye has been poked out..."),
	TRAIT_CYCLOPS_RIGHT = span_warning("My right eye has been poked out..."),
	TRAIT_LEECHIMMUNE = "Leeches are reluctant to bite me.",
	TRAIT_BITERHELM = "Whether through design or symbiosis, I can now bite into others while wearing a visored helmet.",
	TRAIT_INHUMEN_ANATOMY = "My anatomy is inhumen, preventing me from wearing hats and shoes.",
	TRAIT_NASTY_EATER = span_dead("I can eat bad food, and water that would be toxic to humen will not affect me."),
	TRAIT_WILD_EATER = span_info("I can eat raw food and drink from dirty water."),
	TRAIT_RAW_EATER = span_info("I can eat raw and uncooked food."),
	TRAIT_UNDERDARK_CHEF = span_info("I've learned the culinary secrets of the Underdark, and can prepare its delicacies."),
	TRAIT_DWARVEN_CHEF = span_info("I know the dwarven trick to cutting a proper pretzel."),
	TRAIT_GOSSIPER = span_info("I have an ear for gossip, even amongst those with blue blood."),
	TRAIT_NOFALLDAMAGE1 = span_warning("I can easily handle minor falls."),
	TRAIT_NOFALLDAMAGE2 = span_warning("I can handle a fall from any height."),
	TRAIT_GRABIMMUNE = span_warning("My great strength, or slippery agility, prevents others from getting ahold of me!"),
	TRAIT_DISFIGURED = span_warning("No one can recognize me..."),
	TRAIT_MISSING_NOSE = span_warning("I struggle to breathe."),
	TRAIT_OVERWEIGHT = span_warning("I've indulged deeply in lyfe's pleasures, and my waistline has taken a toll."),
	TRAIT_SPELLCOCKBLOCK = span_warning("I cannot cast any spells."),
	TRAIT_ANTIMAGIC = "I am immune to most forms of magic.",
	TRAIT_ANTISCRYING = "I am immune to most forms of magical divination.",
	TRAIT_SHOCKIMMUNE = "I am immune to electrical shocks.",
	TRAIT_NOSLEEP = span_warning("I can't sleep."),
	TRAIT_ROT_EATER = span_necrosis("I can eat rotten food."),
	TRAIT_ORGAN_EATER = span_bloody("I can eat organs and raw flesh."),
	TRAIT_KNEESTINGER_IMMUNITY = "I am immune to the shock of kneestingers and vines.",
	TRAIT_DENDOR_SOULBOUND = "I have soulbound to a tree. I must ensure that it is never destroyed!",
	TRAIT_SOUL_EXAMINE = span_deadsay("I know when someone's soul has departed."),
	TRAIT_CRACKHEAD = span_love("I can use drugs as much as I want!"),
	TRAIT_COMMIE = span_bloody("I can recognize other free men, and they can recognize me too. I can also speak in thieves' cant and pick locks a bit better than most."),
	TRAIT_KNOWNCRIMINAL = span_bloody("I am a branded criminal. Nothing can change this."),
	TRAIT_NORUN = span_warning("My body has atrophied in my state of decay; my leg joints just don't have the strength or durability for running anymore"),
	TRAIT_GOODLOVER = span_love("It's a lucky thing to share my bed."),
	TRAIT_LIMPDICK = span_crit("My soldier refuses to rise to attention! Curses!"),
	TRAIT_SEEDKNOW = span_info("I know which seeds grow which crops."),
	TRAIT_PERFECT_TRACKER = span_info("I am a master at pursuing those I hunt. I can discern every last detail within a spotted track, and any attempts to hide said-tracks will fail to deceive me."),//Hearthstone port.
	TRAIT_ZIZOSIGHT = span_info("Zizo blesses my eyes to be unburdened by the night."), //Hearthstone change.
	TRAIT_NOCSIGHT = span_info("My nocturnal nature allows me to see during the time of Noc."),
	TRAIT_CIVILIZEDBARBARIAN = span_info("My rigorous training in the martial arts has turned me into a living weapon. No limb is out of reach for my fists and feet, and my unarmed strikes are now stronger (+5 Unarmed Damage)."),
	TRAIT_COMICSANS = span_sans("I am cursed with a odd voice."),
	TRAIT_SQUIRE_REPAIR = span_info("Trained at my Master's side, I can restore any kind of gears with time and polish them until they gleam like new."),
	TRAIT_WATERBREATHING = span_info("I do not drown in bodies of water."),
	TRAIT_INK_AFFINITY = span_info("I can thread sacred Abyssorite paint splotches safely, and benefit from them."),
	TRAIT_BLEED_PAINT = span_info("I bleed sacred Abyssorite paint when I'm injured, as long as I can bleed."),
	TRAIT_DREAM_FRAGMENTS = span_info("I can receive dream fragments from Abyssor."),
	TRAIT_INFUSION = span_info("I am sustained by an Abyssorite dream pylon."),
	TRAIT_POSSESSED = span_warning("I am possessed by an outside spirit."),
	TRAIT_NUDE_SLEEPER = span_warning("I can't fall asleep unless I'm nude and in bed."),
	TRAIT_MONSTROUS = span_warning("My body is fundamentally inhumen. Nothing can hide this."),
	TRAIT_LOOSE_STRAPS = span_warning("My armor's straps are delicate, and may break easily. It's liable to be flung off if it takes too much damage."),
	TRAIT_WEAK_HEART = span_warning("My heart can't keep pace. Exertion and stress make it falter, and I only truly recover while resting."),
	TRAIT_ABYSSOR_SWIM = span_info("I get far less tired when swimming than my peers."),
	TRAIT_LONGSTRIDER = span_info("Each of my steps finds it's footing no matter how treacherous the terrain is."),
	TRAIT_TRAINED_SMITH = span_info("I've spent long training, and with some more, I will be able to smith legendary items."),
	TRAIT_ENGINEER = span_info("I have been trained to create specialized weapons and machines."),
	TRAIT_KAZENGUNITE_SMITH = span_info("I have studied the old Kazengunite smithing traditions — the folding of tamahagane, the shaping of kozane, the tempering of the yakiba. I can now craft their arms and armour at the anvil."),
	TRAIT_CAUTIOUS_FISHER = span_info("I know my way around the dangers of fishing, and know how to avoid unwanted attention from the depths."),
	TRAIT_DEATHSIGHT = span_info("I can feel when someone nearby draws the Undermaiden's attention."),
	TRAIT_FORGEBLESSED = span_info("Countless long nights spent forging metal have honed my endurance, allowing me to work an anvil far longer than most without tiring."),
	TRAIT_XYLIX = span_info("I know how to speak in code that only fellow tricksters or thieves can understand, and also grants me some talent in music."),
	TRAIT_XYLIX_DEVOTEE = span_info("Xylix smiles upon me. When there's a juncture in fate, I will be pulled toward the better outcome."),
	TRAIT_APRICITY = span_info("Astrata's light blesses and rejuvenates me, allowing me to regain my stamina quicker."),
	TRAIT_SHARPER_BLADES = span_info("My blades go dull slower, ensuring they stay sharp longer."),
	TRAIT_CABAL = span_info("In secret, I have studied the ways of Her ascension."),
	TRAIT_HORDE = span_info("BY BLOOD AND BONE, I AM OF GRAGGAR'S ANOINTED!"),
	TRAIT_PSYDONITE = span_info("Divine contempt leaves me unable to receive most miracles."),
	TRAIT_PSYDONIAN_GRIT = span_info("While I still stand, there is yet hope for mankind. The stronger my willpower is, the better I can struggle through crippling wounds."),
	TRAIT_BLACKBAGGER = span_info("I've been trained to properly abduct individuals through the use of seizing garrotes and blackbags."),
	TRAIT_FORTITUDE = span_info("The typical drain I feel from day to day life is lessened, my athleticism greater."),
	TRAIT_GUIDANCE = span_info("The arcyne aides me in battle."),
	TRAIT_DEPRAVED = span_info("The languid scent of Her debauchery is known to me."),
	TRAIT_SILVER_BLESSED = span_info("I have been baptized in fire. Blessed silverdust flows through my blood, protecting me from both vampyrism and lycanthropy."),
	TRAIT_UNLYCKERABLE = span_info("My kind cannot bear the Sun curse for it already has another."),
	TRAIT_GOODTRAINER = span_info("I am a good teacher, and when it comes to weaponry I can train others to be just as skilled as I am."),
	TRAIT_BADTRAINER = span_info("I've spent yils studying the art of a single weapon, but unfortunately I've no patience to train anyone else. Everyone learning from me will only learn up to two skill levels below mine."),
	TRAIT_SEA_DRINKER = span_info("As a denizen of the deep, I can drink salty ocean water safely."),
	TRAIT_BIGGUY = span_info("My immense frame and size allows me to smash through wooden doors, and throw people more easily."),
	TRAIT_OUTDOORSMAN = span_info("My experience in the wilds allows me to fall asleep on surfaces like treebranches as if they were beds."),
	TRAIT_WILDERNESSGUIDE = span_info("My presence in the wilderness calms the land itself. Those traveling near me are safe from ambush."),
	TRAIT_STUDENT =  span_info("I am overwhelmed by all this knowledge!"),
	TRAIT_LEGENDARY_ALCHEMIST = span_info("An expert in the art of finding herbs in the wild."),
	TRAIT_INTELLECTUAL = span_info("I have a keen eye and can assess a person's prowess in wit and blade."),
	TRAIT_COUNTERCOUNTERSPELL = span_info("I automatically know when to counter Counterspells, and can do so without even thinking about it."),
	TRAIT_UNSEEMLY = span_info("My face is ugly and makes everyone who looks at me miserable."),
	TRAIT_HERETIC_SEER = span_info("I can tell other Ascendant followers without sharing their faith."),
	TRAIT_DUALWIELDER = span_info("While wielding two one-hand weapons with at least Journeyman skill on each, I alternate attacks between them. After 4 strikes, I'll attack with both at once. My parry and dodge are reduced by 5% while holding two weapons."),
	TRAIT_SENTINELOFWITS = span_info("My Intelligence aids in my defense. Every 2 points above 10 INT become an additional 10% chance to dodge or parry. Does not count positive buffs from potions or substances."),
	TRAIT_KEENEARS = span_info("I've a good pair of ears, and can tell who is speaking, even when they're out of sight. I can also hear whispers from further away."),
	TRAIT_SCREENSHAKE = span_suicide("I don't feel very steady anymore..."),
	TRAIT_GRAVEROBBER = span_info("My experience with 'post-mortem artifact recovery' has allowed me to resist Necra's curse placed upon those who disturb resting places."),
	TRAIT_PURITAN = span_info("I am an emissary of the Holy Otavan Inquisition, and the one who shepherds the local sect. With a silver psycross, I can force restrained heathens to kneel before a crucifix and proclaim their true allegiance."),
	TRAIT_PURITAN_ADVENTURER = span_info("With a silver psycross, I can force the restrained to kneel before a crucifix and proclaim their true allegiance."),
	TRAIT_HEARTFELT = span_info("I serve the interests of the Lord of Heartfelt."),
	TRAIT_MIRROR_MAGIC = span_info("Mirror, mirror on the wall, who's the fairest of them all?"),
	TRAIT_JUSTICARSIGHT = span_info("I am able to remember someone's crimes by looking at them, and how much their bounty is."),
	TRAIT_CICERONE = span_info("I am well-versed in the differences of brews and spirits, and can tell them apart at a glance."),
	TRAIT_BETTER_SLEEP = span_info("I recover more energy when sleeping."),
	TRAIT_ROTMAN = span_info("I am partially undead. My heart does not beat."),
	TRAIT_EASYDISMEMBER = span_info("My limbs are frail and fragile. They can be dismembered with greater ease, including my neck."),
	TRAIT_HARDDISMEMBER = span_info("My body is strong and endurant. My limbs are not easily dismembered."),
	TRAIT_EASYDECAPITATION = span_info("I often find my head rolling from my shoulders."),
	TRAIT_NOPAIN = span_info("I feel no pain."),
	TRAIT_NOPAINSTUN = span_info("Pain does not impair me."),
	TRAIT_NUMBED_LIMBS = span_info("Yils of repeated trauma dealt to my body has left my limbs feeling numb and my sense of pain dulled. I won't crumple from pain if I lose any limbs."),
	TRAIT_NOBREATH = span_info("I do not breathe."),
	TRAIT_TOXIMMUNE = span_info("Poisons do nothing to me."),
	TRAIT_ZOMBIE_IMMUNE = span_info("Deadite bites cannot infect me."),
	TRAIT_NOHUNGER = span_info("I do not hunger, or thirst."),
	TRAIT_DARKVISION = span_info("I can see better in the dark."),
	TRAIT_NOCSHADES = span_info("The lens I look through allows me to see in the dark clear as dae, at the cost of greater vision."),
	TRAIT_RESIDENT = span_info("I've been granted a Nervelock account, and the ownership of a house in the realm."),
	TRAIT_LIGHT_STEP = span_info("My steps are light and swift. I make less noise while sneaking, and can sneak much quicker."),
	TRAIT_NOMOOD = span_info("I feel no sorrow, no joy, and no stress."),
	TRAIT_DETACHED = span_info("Nothing could move me. Any emotion I show is a facade."),
	TRAIT_AZURENATIVE = span_info("I've grown up and lived all my lyfe in these lands. I can only trigger ambushes if I sprint through them."),
	TRAIT_SLEUTH = span_info("I can track more frequently, and the act is not impaired by movement. I can examine tracks right away."),
	TRAIT_HARDSHELL = span_info("The bulk of this armor prevents me from parrying effectively, but I can still move out of the way."),
	TRAIT_MATTHIOS_EYES = span_notice("I have a sense for what the most valuable item someone has is."),
	TRAIT_WOODWALKER = span_notice("I can climb trees quicker, and gain climbing experience twice as quickly. I can step on thorns and branches safely in the woods. I can get twice as many things from searching bushes, and I can stand on leaves in trees safely."),
	TRAIT_INFINITE_ENERGY = span_notice ("I don't need rest; I won't ever feel fatigue."),
	TRAIT_PERMAMUTE = span_notice("I am a mute. I cannot speak."),
	TRAIT_STRENGTH_UNCAPPED = span_warning("MY STRENGTH IS UNBOUND!"),
	TRAIT_UNCAPPED_SPEED = span_notice("My movement is swift, my legs carry me like lightning."),
	TRAIT_MONK_ROBE = span_notice("I feel closer to the gods in my meager robes.. I feel vigorous, empowered by their light!"),
	TRAIT_EORAN_CALM = span_notice("Eora has touched me, granting me some calm. She protects me from the peaks of my stress."),
	TRAIT_EORAN_SERENE = span_greentext("Eora has blessed me with all-encompassing serenity. I feel no more stress."),
	TRAIT_NECRAS_VOW = span_warning("I've pledged myself to Necra. If I fall, I am Hers."),
	TRAIT_PESTRAS_BLESSING = span_infection("The sacred black rot of Pestra burns within me. Should intelligent foes try to harm me, they will feel her greatest plague."),
	TRAIT_HERESIARCH = span_warning("I've been touched by the truth of Psydonia. Lyfe as we understand cannot persist under the Ten or the pretense of Psydon. Something must change."),
	TRAIT_ZURCH = span_warning("I know of sacred sites of worship where followers of the Ascendants convene, and the path to the nearest conclave is etched into my memory."),
	TRAIT_CURSE_ASTRATA = span_warning("I am forsaken by the Sun. I will find no rest under Her unwavering gaze."),
	TRAIT_CURSE_NOC = span_warning("I am forsaken by the Moon. I will find no salvation in His grace."),
	TRAIT_CURSE_DENDOR = span_warning("I am forsaken by the Treefather. Reason and common sense abandon me."),
	TRAIT_CURSE_ABYSSOR = span_warning("I am forsaken by the Dreamer. His domain will surely become my grave."),
	TRAIT_CURSE_RAVOX = span_warning("I am forsaken by the Justicar. My opponents will show me no clemency."),
	TRAIT_CURSE_NECRA = span_warning("I am forsaken by the Undermaiden. Even the lightest strike could send me into Her embrace."),
	TRAIT_CURSE_XYLIX = span_warning("I am forsaken by the Trickster. Misfortune follows me on every step."),
	TRAIT_CURSE_PESTRA = span_warning("I am forsaken by the Plaguemother. Sickness overwhelms my body rendering even simplest of tasks into a challenge."),
	TRAIT_CURSE_MALUM = span_warning("I am forsaken by the Maker. My hands tremble and fog overwhelms my mind."),
	TRAIT_CURSE_EORA = span_warning("I am forsaken by the Lover. There is no beauty to be found for me in this world."),
	TRAIT_EXCOMMUNICATED = span_warning("I have been excommunicated."),
	TRAIT_CURSE_ZIZO = span_warning("I am forsaken by the Architect. Her grasp reaches for my heart."),
	TRAIT_CURSE_GRAGGAR = span_warning("I am forsaken by the Warlord. Bloodlust is only thing I know for real."),
	TRAIT_CURSE_MATTHIOS = span_warning("I am forsaken by the Dragon. Greed will be my only salvation."),
	TRAIT_CURSE_BAOTHA = span_warning("I am forsaken by the Heartbreaker. I am drowning in her promises."),
	TRAIT_BLOODLOSS_IMMUNE = span_notice("While I may bleed, I will feel nothing from it."),
	TRAIT_ADRENALINE_RUSH = span_notice("I'm invigorated in the midst of battle! I don't feel my wounds!"),
	TRAIT_MEDICINE_EXPERT = span_greentext("I've deep, intricate knowledge of my craft. I can learn to become a Master or above."),
	TRAIT_ALCHEMY_EXPERT = span_greentext("I've deep, intricate knowledge of the alchemical arts. This skill can progress to Expert and above levels."),
	TRAIT_SMITHING_EXPERT = span_greentext("I'm experienced with the arts of smithing and engineering. Smithing, Smelting, Engineering, Mining, Masonry and Pottery can progress to Legendary levels."),
	TRAIT_SEWING_EXPERT = span_greentext("I'm experienced with the arts of sewing and leathercraft. Sewing, Skincrafting and Butchering can progress to Legendary levels."),
	TRAIT_SURVIVAL_EXPERT = span_greentext("I'm experienced with the arts of survival in the wild. Cooking, Fishing, Butchering and Skincrafting can progress to Legendary levels. Sewing can progress to Journeyman levels."),
	TRAIT_HOMESTEAD_EXPERT = span_greentext("I'm experienced with the arts of homesteading. Farming, Mining, Cooking, Fishing, Butchering, Lumberjacking, Masonry and Pottery can progress to Legendary levels. Sewing and Skincrafting can progress to Journeyman levels. I am also quite savvy at repairing damaged equipment."),
	TRAIT_SELF_SUSTENANCE = span_greentext("Yils of experience running from the law and living off the land have made me a jack of all trades. All crafting and labor skills can progress to Journeyman levels."),
	TRAIT_LEGENDARY_MINER = span_greentext("I been trained in proper mining techniques. My mining skill can advance to Legendary."),
	TRAIT_TRAINED_COMBATANT = span_greentext("Whether through formal training or battlefield experience, I have developed enough expertise in combat to train my skills in arms up to Expert."),
	TRAIT_MARTIAL_PROWESS = span_greentext("I've been trained by a master in the art of combat, allowing me to train my skills in arms past Expert."),
	TRAIT_MASTERFUL_HUNTER = span_greentext("To hunt well, is to know the land. I have an advantage in becoming a masterful hunter here, for I know about the various watering holes, the feeding grounds, which thickets are bent by animal flanks."),
	TRAIT_EXPERT_HUNTER = span_greentext("I am a skilled local hunter; my hunting skill can progress to expert levels."),
	TRAIT_DEATHLESS = span_info("I cannot truly die by ordinary means."),
	TRAIT_NOWW = span_info("Dendor's madness shall find no hold in me."),
	TRAIT_SILVER_WEAK = span_warning("Silver is the greatest threat to my lyfe. Blows from silver weapons will set me alight, inhibit my ability to regenerate, and - if blessed - can strike me down in a single blow."),
	TRAIT_DYES = span_notice("I know my way around pigments and shades, and I'm able to create the exact colors I want in a dye station."),
	TRAIT_BLACKOAK = span_warning("The Black Oaks can spot <b>any</b> foreigners and outsiders, no matter how long they've lived in the Vale. I can spot an invader at a glance."),
	TRAIT_GOODWRITER = span_notice("I'm proficient at writing. Any skillbooks made by me will allow the reader to learn the subject more quickly."),
	TRAIT_ROYAL_SUBSIDY = span_notice("I am recognized under a Crown subsidy. I hold privileged access to the Stockpile without cost, and any goods returned to it are considered service rendered to the realm. My taxes are waived where applicable."),
	TRAIT_NODEF = span_warning("I expose myself in battle completely."),
	TRAIT_ARCYNE_SAGE = span_info("Decades of study have honed my mind beyond the limits of lesser magi. My intellect hastens my spellcraft further than theirs ever could."),
	TRAIT_LEYLINE_HASTE = span_warning("I can fully see and use the threads which bind the world together! Spell casting time and cooldowns are 25% faster now."),
	TRAIT_PONYGIRL_RIDEABLE = span_notice("Willing or not, I've been trained to carry other people's burdens."),
	TRAIT_VENOMOUS = span_necrosis("I am venomous. When chewing someone I've bitten, I will inject venom."),
	TRAIT_COMBAT_AWARE = span_notice("My honed senses and intuition allow me to spot notable things in the midst of battle with ease."),
	TRAIT_DREAMWALKER = span_warning("I walk the dream and reality at the same time. My mind frays, but my vision shall be reality."),
	TRAIT_BLACKLEG = span_warning("My people have an inherent connection to Xylix. This grants me the ability to rig coin flips and dice rolls in my favour."),
	TRAIT_BEWINGED = span_notice("I flutter my wings during a leap, allowing me to jump farther!"),
	TRAIT_OVIPOSITOR = span_notice("My kind reproduces via laying eggs..."),
	TRAIT_OVERTHERETIC = span_bloody("I've played my cards. Hallowed ground is now my bane."),
	TRAIT_DEATHBYSNUSNU = "With strong intent, I am a violent partner in bed. Breaking pelvis and spirit alike.",
	TRAIT_HUMEN_INGENUITY = span_notice("Like most of my people, I am blessed with knowledge. Learning comes easier."),
	TRAIT_HELLSPAWN = span_warning("My bloodline affords me an inherent resistance to catching ablaze."),
	TRAIT_WING_BOUND = span_info("The wings upon my back allow me to glide. Poorly. Falls will be less painful, but still not ideal."),
	TRAIT_DWARF_REPAIR = span_info("Never again will there be a people like ours. Repairs come easy to me."),
	TRAIT_DRUNK_HEALING = span_info("A little drinking never hurt!"),
	TRAIT_RESONANCE = span_suppradio("My miracles will <b><u>fortify</u></b> others nearby."),
	TRAIT_SIMPLESPEECH = span_info("I can not say hard words."),
	TRAIT_ENGINEERING_GOGGLES = span_warning("I can see structural details others can't."),
	TRAIT_ASSASSIN = span_warning("My soul has been tainted by foul spirits, through them I honor my pact."),
	TRAIT_MASTER_CARPENTER = span_warning("I've been trained to make the most of wood"),
	TRAIT_MASTER_MASON = span_warning("I've been trained to make the most of stone"),
	TRAIT_EFFICIENT_WEAVER = span_info("I can weave cloth on a loom more efficiently than others can."),
	TRAIT_EQUESTRIAN = span_warning("I am a capable rider. My mount is an extension of me."),
	TRAIT_SPIDERBORN = span_warning("I am a spider rider, my darleeng pet is et extension of moi."),
	TRAIT_BLOODPOOL_BORN = span_bloody("I emerged from the bloodpool of a Vampire Lord. There is no possibility for redemption for me in this land."),
	TRAIT_ROYALSERVANT = span_greentext("I've been serving the royal family for long enough to know their exotic tastes."),
	TRAIT_SPELL_DISPERSION = span_necrosis("Spells are useless against me, so long as I maintain my arcyne barrier."),
	TRAIT_CONVICTION = span_suppradio("My connection to the Ten is unwavering. Prayer alone keeps me alive, for I am a conduit of faith."),
	TRAIT_WAGES_SUSPENDED = span_warning("The Stewardry has halted my daily wages!"),
	TRAIT_SCALEARMOR = span_info("My scales can protect me from harm every so often."),
	TRAIT_STANDARD_BEARER = span_info("The banner is my lifeline. Just as I am to it. The retinue know to rally around me, so long as I keep it safe."),
	TRAIT_CHIRURGEONS_MATE = span_warning("I'm a chirurgeon's mate, not a chirurgeon. I can't bring back the dead, and my weapon skills will never pass Journeyman."),
	TRAIT_THIEF_TAKER = span_info("I know how to read a scene. A magnifying glass shows me clues and prints, and a casebook lets me match them to a bare hand."),
	TRAIT_CITY_WATCH = span_info("These are my streets. I move faster here, I tie people up quicker than most, and I know who owes the Watch a fine."),
	TRAIT_KNOWN_FACES = span_info("I never forget a wanted face, so long as it isn't covered."),
	TRAIT_WHITE_STAG = span_info("The power of the white stag lives on inside of me!"),
	TRAIT_BAOTHA_FERTILITY_BOON = span_info("I have been marked by Baotha. I am branded visibly on my groin and am able to be impregnated regardless of physical states that would usually prevent this"),
	TRAIT_FUSILIER = span_suppradio("I've been trained in the safe use of smokepowder. Additionally, knowledge above <b><u>journeyman</u></b> status is attainable."),
	TRAIT_HEMOPHAGE = span_bloody("Nothing but lyfeblood will keep me alive..."),
	TRAIT_THINBLOOD = span_bloody("The Curse of Kain runs thin in me. Only vitae sustains me, the sun and silver are my bane."),
	TRAIT_CHASTITY_FULL = span_info("My chastity device prevents me from engaging in most penetrative sex."),
	TRAIT_CHASTITY_CAGE = span_info("My chastity device prevents me getting an erection or engaging in penetrative sex."),
	TRAIT_CHASTITY_PENIS_BLOCKED = span_info("My chastity device blocks access to my penis."),
	TRAIT_CHASTITY_VAGINA_BLOCKED = span_info("My chastity device blocks access to my vagina."),
	TRAIT_CHASTITY_ANAL = span_info("My chastity device is equipped with a shield that protects my anus from penetration."),
	TRAIT_CHASTITY_SPIKED = span_info("My chastity device is equipped with spikes constantly pressing against my nethers."),
	TRAIT_CHASTITY_LOCKED = span_info("My chastity device is locked, it's impossible to remove without the key."),
	TRAIT_GANG_A = span_info("I belong to the Rontz Ratz gang"),
	TRAIT_GANG_B = span_info("I belong to the Blortz Volves gang"),
	TRAIT_EXTREME_TEMPERATURE_IMMUNE = span_info("I will not suffer ills from extreme temperatures, wether hot or cold, yet fire and ice can still harm me."),
	TRAIT_TRIBAL = span_info("I belong to the Island's tribe."),
	TRAIT_NATURALARMOR = span_info("Whether by natural or other means, my skin is strong enough to resist being pierced and cut."),
	TRAIT_CLERGYRADICAL = span_info("I follow the radical path of the clergy, abandoning the old road of devotion in favor of self-guided miracle study."),
	TRAIT_TRIBAL = span_info("I belong to the Island's tribe."),
	TRAIT_COMPLIANT = span_info("No matter how hard I try, I can't put up a fight against others."),
	TRAIT_SELF_AWARE = span_info("I know my body well, and know innately what its aches mean."),
	TRAIT_BOGWALKER = span_info("The bog's blessing graces me. Kneestingers and leeches will not harm me, and I cannot trigger ambushes within the bog unless sprinting."),
	TRAIT_DEADITE_RESISTANCE = span_info("I was raised in rot-infested lands. My body is more resistant to the infection."),
	TRAIT_COLD_RESISTANCE = span_info("I've grown a tolerance to the cold, due to the climate of my homeland."),
	TRAIT_HEAT_RESISTANCE = span_info("I've grown a tolerance to heat, due to the climate of my homeland."),
	TRAIT_STEPPE_RIDER = span_info("During my childhood, I was often around horses and taught to ride them from a young age. "),
	TRAIT_HEARTY_DRINKER = span_info("The blood of dwarves runs in my veins! I enjoy a hearty brew!"),
	TRAIT_BATTLE_CRY = span_info("In the land of Gronn, no battle begins without a battle cry. A warcry is sure to give me favor in a fight!"),
	TRAIT_METICULOUS = span_info("In Grenzelhoft, I was taught to be meticulous with what spare resources we had. Crafting is easier for me."),
	TRAIT_SLOW_METABOLISM = span_info("Every child in Otava has suffered through at least one famine. The frigid alpines are notoriously infertile. I eat less than others."),
	TRAIT_GOLD_AFFINITY = span_info("Hailing from the land of Naledi, I am invigorated by wearing gold. The sheen reminds me of grander times."),
	TRAIT_WATCHFUL = span_info("Zybantine is known for its pickpockets and thieves, and not without cause. I am wary of slippery hands."),
	TRAIT_LOCAL_KNOWLEDGE = span_info("I've lived in Ferentia long enough to avoid its dangers."),
	TRAIT_SOFT_FOOTED = span_info("In the far-off land of Kazengun, it's considered impolite to walk noisily. My steps are soft and light."),
	TRAIT_ANCESTOR_GUARDIAN = span_info("In Avar, we venerate our ancestors, and they ward us from danger. From time to time, they shall guide my hand in battle."),
	TRAIT_LIGHT_SENSITIVITY = span_info("Living in the dim caverns of the underdark has caused my eyes to adjust. Though I can see well in the dark, bright lights are anathema to me!"),
	TRAIT_BITENORECOIL = span_info("My fangs are sturdy, and I do not suffer recoil when biting."),
	TRAIT_FORBIDDEN_RESEARCH = span_info("I am studying the forbidden Knowledge of the Ascendents."),
))

// trait accessor defines
#define ADD_TRAIT(target, trait, source) \
	do { \
		var/list/_L; \
		if (!target.status_traits) { \
			target.status_traits = list(); \
			_L = target.status_traits; \
			_L[trait] = list(source); \
			SEND_SIGNAL(target, SIGNAL_ADDTRAIT(trait), trait); \
			SEND_GLOBAL_SIGNAL(COMSIG_ATOM_ADD_TRAIT, target, trait); \
		} else { \
			_L = target.status_traits; \
			if (_L[trait]) { \
				_L[trait] |= list(source); \
			} else { \
				_L[trait] = list(source); \
				SEND_SIGNAL(target, SIGNAL_ADDTRAIT(trait), trait); \
				SEND_GLOBAL_SIGNAL(COMSIG_ATOM_ADD_TRAIT, target, trait); \
			}; \
		} \
	} while (0)
#define REMOVE_TRAIT(target, trait, sources) \
	do { \
		var/list/_L = target.status_traits; \
		var/list/_S; \
		if (sources && !islist(sources)) { \
			_S = list(sources); \
		} else { \
			_S = sources; \
		}; \
		if (_L && _L[trait]) { \
			for (var/_T in _L[trait]) { \
				if ((!_S && (_T != ROUNDSTART_TRAIT)) || (_T in _S)) { \
					_L[trait] -= _T; \
				}; \
			};\
			if (!length(_L[trait])) { \
				_L -= trait; \
				SEND_SIGNAL(target, SIGNAL_REMOVETRAIT(trait), trait); \
				SEND_GLOBAL_SIGNAL(COMSIG_ATOM_REMOVE_TRAIT, target, trait); \
			}; \
			if (!length(_L)) { \
				target.status_traits = null; \
			}; \
		} \
	} while (0)
#define REMOVE_TRAITS_NOT_IN(target, sources) \
	do { \
		var/list/_L = target.status_traits; \
		var/list/_S = sources; \
		if (_L) { \
			for (var/_T in _L) { \
				_L[_T] &= _S; \
				if (!length(_L[_T])) { \
					_L -= _T; \
					SEND_SIGNAL(target, SIGNAL_REMOVETRAIT(_T), _T); \
					SEND_GLOBAL_SIGNAL(COMSIG_ATOM_REMOVE_TRAIT, target, trait); \
				}; \
			};\
			if (!length(_L)) { \
				target.status_traits = null\
			};\
		}\
	} while (0)

#define HAS_TRAIT(target, trait) (target.status_traits ? (target.status_traits[trait] ? TRUE : FALSE) : FALSE)
#define HAS_TRAIT_FROM(target, trait, source) (target.status_traits ? (target.status_traits[trait] ? (source in target.status_traits[trait]) : FALSE) : FALSE)
#define HAS_TRAIT_FROM_ONLY(target, trait, source) (HAS_TRAIT(target, trait) && (source in target._status_traits[trait]) && (length(target.status_traits[trait]) == 1))
#define HAS_TRAIT_NOT_FROM(target, trait, source) (HAS_TRAIT(target, trait) && (length(target.status_traits[trait] - source) > 0))

/*
Remember to update _globalvars/traits.dm if you're adding/removing/renaming traits.
*/

//mob traits
#define TRAIT_BLIND 			"blind"
#define TRAIT_MUTE				"mute"
#define TRAIT_ZOMBIE_SPEECH 	"zombie_speech"
#define TRAIT_GARGLE_SPEECH		"gargle_speech"
#define TRAIT_EMOTEMUTE			"emotemute"
#define TRAIT_DEAF				"deaf"
#define TRAIT_NEARSIGHT			"nearsighted"
#define TRAIT_FAT				"fat"
#define TRAIT_HUSK				"husk"
#define TRAIT_BADDNA			"baddna"
#define TRAIT_CLUMSY			"clumsy"
#define TRAIT_CHUNKYFINGERS		"chunkyfingers" //means that you can't use weapons with normal trigger guards.
#define TRAIT_GNARLYDIGITS		"gnarlydigits" //less aggressive version of chunky fingers to allow -some- fun.
#define TRAIT_DUMB				"dumb"
#define TRAIT_MONKEYLIKE		"monkeylike" //sets IsAdvancedToolUser to FALSE
#define TRAIT_NOTIGHTGRABMESSAGE "notightgrabmessage" // Hides grab tightening messages.
#define TRAIT_NOSSDINDICATOR "nossdindicator" // Hides the SSD indicator. Used with scrying.
#define TRAIT_NOSTRUGGLE "nostruggle" // Instant grabs on someone else.
#define TRAIT_OOZE_SUFFERING "ooze_suffering" // Held by a suffering ooze; dying now is permanent.
#define TRAIT_GARROTED "garroted" // Garrote-wired. Used for a snowflaked grab with item relevant tracking.
#define TRAIT_INDEXED "indexed" // Used in Indexer-mailing to prevent false-flags.
#define TRAIT_ACCUSED "accused" // Used in Indexer-mailing to prevent false-flags.
#define TRAIT_CBLOOD "cursedblood"  // Used in Indexer-mailing to prevent false-flags.
#define TRAIT_CONFESSED "confessed" // Used in Indexer-mailing to prevent false-flags. God, this is snowflakey.
#define TRAIT_BAGGED "bagged" // Black-bagged. More snowflaking.
#define TRAIT_IGNORESLOWDOWN	"Ignore Slow"
#define TRAIT_IGNOREDAMAGESLOWDOWN "Ignore Damage Slowdown"
#define TRAIT_RIGIDMOVEMENT		"Ignore Natural Health Slowdown"
#define TRAIT_DEATHCOMA			"Death Coma" //Causes death-like unconsciousness
#define TRAIT_DEATHS_DOOR		"Death's Door" //Shows the death's door overlay and lets the mob succumb regardless of health
#define TRAIT_RELAYING_ATTACKER "relaying_attacker"
#define TRAIT_FAKEDEATH			"Fake Death" //Makes the owner appear as dead to most forms of medical examination
#define TRAIT_STUNIMMUNE		"stun_immunity"
#define TRAIT_STUNRESISTANCE    "stun_resistance"
#define TRAIT_SLEEPIMMUNE		"sleep_immunity"
#define TRAIT_PUSHIMMUNE		"push_immunity"
#define TRAIT_STABLEHEART		"stable_heart"
#define TRAIT_STABLELIVER		"stable_liver"
#define TRAIT_RESISTHEAT		"resist_heat"
#define TRAIT_RESISTHEATHANDS	"resist_heat_handsonly" //For when you want to be able to touch hot things, but still want fire to be an issue.
#define TRAIT_RESISTCOLD		"resist_cold"
#define TRAIT_RESISTHIGHPRESSURE	"resist_high_pressure"
#define TRAIT_RESISTLOWPRESSURE	"resist_low_pressure"
#define TRAIT_RADIMMUNE			"rad_immunity"
#define TRAIT_VIRUSIMMUNE		"virus_immunity"
#define TRAIT_PIERCEIMMUNE		"Pierce Immunity"
#define TRAIT_CALTROPIMMUNE		"Caltrop Immunity"
#define TRAIT_NODISMEMBER		"Dismember Immunity"
#define TRAIT_FIRE_RESIST		"fire_resistance" // 50% fire damage/heating reduction + 2x stack decay - use this for player-accessible fire resistance
#define TRAIT_NOFIRE			"nonflammable"
#define TRAIT_PEAK_GRAPPLER		"peak_grappler"
#define TRAIT_NOGUNS			"no_guns"
#define TRAIT_NOMETABOLISM		"no_metabolism"
#define TRAIT_LIMBATTACHMENT 	"limb_attach"
#define TRAIT_NOLIMBDISABLE		"no_limb_disable"
#define TRAIT_EASYLIMBDISABLE	"easy_limb_disable"
#define TRAIT_TOXINLOVER		"toxinlover"
#define TRAIT_HOLDBREATH		"hold_breath"
#define TRAIT_HOLY				"holy"
#define TRAIT_DEPRESSION		"depression"
#define TRAIT_JOLLY				"jolly"
#define TRAIT_NOCRITDAMAGE		"no_crit"
#define TRAIT_NOSLIPWATER		"noslip_water"
#define TRAIT_NOSLIPALL			"noslip_all"
#define TRAIT_NODEATH			"nodeath"
#define TRAIT_NOHARDCRIT		"nohardcrit"
#define TRAIT_NOSOFTCRIT		"nosoftcrit"
#define TRAIT_MINDSHIELD		"mindshield"
#define TRAIT_DISSECTED			"dissected"
#define TRAIT_SIXTHSENSE		"sixth_sense" //I can hear dead people
#define TRAIT_FEARLESS			"fearless"
#define TRAIT_PARALYSIS_L_ARM	"para-l-arm" //These are used for brain-based paralysis, where replacing the limb won't fix it
#define TRAIT_PARALYSIS_R_ARM	"para-r-arm"
#define TRAIT_PARALYSIS_L_LEG	"para-l-leg"
#define TRAIT_PARALYSIS_R_LEG	"para-r-leg"
#define TRAIT_CANNOT_OPEN_PRESENTS "cannot-open-presents"
#define TRAIT_PRESENT_VISION    "present-vision"
#define TRAIT_DISK_VERIFIER     "disk-verifier"
#define TRAIT_XRAY_VISION       "xray_vision"
#define TRAIT_THERMAL_VISION    "thermal_vision"
#define TRAIT_ABDUCTOR_TRAINING "abductor-training"
#define TRAIT_ABDUCTOR_SCIENTIST_TRAINING "abductor-scientist-training"
#define TRAIT_SURGEON           "surgeon"
#define TRAIT_STRONG_GRABBER	"strong_grabber"
#define TRAIT_MAGIC_CHOKE		"magic_choke"
#define TRAIT_SOOTHED_THROAT    "soothed-throat"
#define TRAIT_LAW_ENFORCEMENT_METABOLISM "law-enforcement-metabolism"
#define TRAIT_ALWAYS_CLEAN      "always-clean"
#define TRAIT_BOOZE_SLIDER      "booze-slider"
#define TRAIT_QUICK_CARRY		"quick-carry"
#define TRAIT_QUICKER_CARRY		"quicker-carry"
#define TRAIT_UNINTELLIGIBLE_SPEECH "unintelligible-speech"
#define TRAIT_LANGUAGE_BARRIER	"language-barrier"
#define TRAIT_UNSTABLE			"unstable"
#define TRAIT_OIL_FRIED			"oil_fried"
#define TRAIT_MEDICAL_HUD		"med_hud"
#define TRAIT_SECURITY_HUD		"sec_hud"
#define TRAIT_MEDIBOTCOMINGTHROUGH "medbot" //Is a medbot healing you
#define TRAIT_PASSTABLE			"passtable"
#define TRAIT_NOFLASH			"noflash" //Makes you immune to flashes
#define TRAIT_BLIND_SENSES		"blind_senses" //Gets by on sound, touch and a sense of space, so covered or hurt eyes take nothing more away
#define TRAIT_XENO_IMMUNE		"xeno_immune"//prevents xeno huggies implanting skeletons
#define TRAIT_DRUQK				"druqk"
#define TRAIT_BURIED_COIN_GIVEN "buried_coin_given" // prevents a human corpse from being used for a corpse multiple times
#define TRAIT_BLOODLOSS_IMMUNE "bloodloss_immune" // can bleed, but will never die from blood loss
#define TRAIT_NO_BLEEDING "no_bleeding" // bleeding wounds do not cause blood loss
#define TRAIT_NO_BLOODLOSS_EFFECTS "no_bloodloss_effects" // being low on blood does not have any effects
#define TRAIT_NO_BLOOD_REGEN "no_blood_regen" // prevents blood regeneration for carbons and humans passively
#define TRAIT_NO_BITE "no_bite" //prevents biting
#define TRAIT_LEGENDARY_ALCHEMIST		"Expert Herb Finder"
#define TRAIT_STUCKITEMS "stuck_items" // Prevents removing items except for hand slots
/// Used to track if a player has rejected vampire convert
#define TRAIT_REFUSED_VAMP_CONVERT "refused_vampire_conversion"
/// makes your footsteps completely silent
#define TRAIT_SILENT_FOOTSTEPS "silent_footsteps"
#define TRAIT_SANDSTORM_GOGGLES "sandstorm_eyeprotection"
#define TRAIT_NO_VOICEPACK_OVERRIDE "DisablePrefVoicepacks" //Used for roles that should only be using their voicepacks added. MAKE sure you have a Fem+Masq one.
#define TRAIT_NOZIZORECRUIT "Non Recruitable NPC" //Non-user facing trait that prevents recruiting NPCs w/ gravemark, prevents exploits + edge cases
#define TRAIT_NPC_EXAMINE "NPC Examination" //Mindless NPC examination check, goes through armor.

//bodypart traits
#define TRAIT_PARALYSIS	"paralysis" //Used for limb-based paralysis and full body paralysis
#define TRAIT_BRITTLE "brittle" //The limb is more susceptible to fractures
#define TRAIT_FINGERLESS "fingerless" //The limb has no fingies
/// The mob-level effects of this limb's wounds (on_mob_gain/on_mob_loss) stay applied to the owner when the limb
#define TRAIT_PERSIST_WOUNDS "persist_wounds"

//item traits
#define TRAIT_NODROP "nodrop"
#define TRAIT_NOEMBED "noembed"
/// Visible on t-ray scanners if the atom/var/level == 1
#define TRAIT_T_RAY_VISIBLE "t-ray-visible"
/// you just can't
#define TRAIT_NO_TELEPORT "no-teleport"
/// For items you can't remove on wearing but can still hold freely
#define TRAIT_NO_SELF_UNEQUIP "no-self-unequip"
/// Items with this trait will not appear when examined. (only implemented for rings)
#define TRAIT_EXAMINE_SKIP "examine_skip"

//quirk traits
#define TRAIT_ALCOHOL_TOLERANCE	"alcohol_tolerance"
#define TRAIT_AGEUSIA			"ageusia"
#define TRAIT_HEAVY_SLEEPER		"heavy_sleeper"
#define TRAIT_NIGHT_VISION		"night_vision"
#define TRAIT_SPIRITUAL			"spiritual"
#define TRAIT_FAN_CLOWN			"fan_clown"
#define TRAIT_FAN_MIME			"fan_mime"
#define TRAIT_VORACIOUS			"voracious"
#define TRAIT_FREERUNNING		"freerunning"
#define TRAIT_SKITTISH			"skittish"
#define TRAIT_POOR_AIM			"poor_aim"
#define TRAIT_PROSOPAGNOSIA		"prosopagnosia"
#define TRAIT_TAGGER			"tagger"
#define TRAIT_PHOTOGRAPHER		"photographer"
#define TRAIT_MUSICIAN			"musician"
#define TRAIT_LIGHT_DRINKER		"light_drinker"
#define TRAIT_FRIENDLY			"friendly"
#define TRAIT_GRABWEAKNESS		"grab_weakness"
#define TRAIT_SNOB				"snob"

/*/mob/living/proc/on_trait_gain(trait, source)
	SEND_SIGNAL(src, COMSIG_TRAIT_GAIN, trait, source)
	switch(trait)
		if(TRAIT_COMMIE, TRAIT_CABAL, TRAIT_HORDE, TRAIT_DEPRAVED)
			if(ishuman(src))
				var/mob/living/carbon/human/H = src
				H.update_heretic_commune()

/mob/living/proc/on_trait_loss(trait, source)
	SEND_SIGNAL(src, COMSIG_TRAIT_LOSS, trait, source)
	switch(trait)
		if(TRAIT_COMMIE, TRAIT_CABAL, TRAIT_HORDE, TRAIT_DEPRAVED)
			if(ishuman(src))
				var/mob/living/carbon/human/H = src
				H.update_heretic_commune()*/

///The entity has AI 'access', so is either an AI, has an access wand, or is an admin ghost AI. Used to block off regular Silicons from things.
///This is put on the mob, it is used on the client for Admins but they are the exception as they use `isAdminGhostAI`.
#define TRAIT_AI_ACCESS "ai_access_trait"
#define TRAIT_UI_BLOCKED "uiblocked"
/// Prevents usage of manipulation appendages (picking, holding or using items, manipulating storage).
#define TRAIT_HANDS_BLOCKED "handsblocked"
/// This mob should never close UI even if it doesn't have a client
#define TRAIT_PRESERVE_UI_WITHOUT_CLIENT "preserve_ui_without_client"
//important_recursive_contents traits
/*
 * Used for movables that need to be updated, via COMSIG_ENTER_AREA and COMSIG_EXIT_AREA, when transitioning areas.
 * Use [/atom/movable/proc/become_area_sensitive(trait_source)] to properly enable it. How you remove it isn't as important.
 */
#define TRAIT_AREA_SENSITIVE "area-sensitive"
///every hearing sensitive atom has this trait
#define TRAIT_HEARING_SENSITIVE "hearing_sensitive"

#define TRAIT_CLAN_LEADER "clan_leader"
#define TRAIT_IN_FRENZY "in_frenzy"
#define TRAIT_VIOLATOR "Violator of the Coven"
#define TRAIT_TORPOR "Endless Slumber"
/// Trait given as a result of vampiric activities
#define VAMPIRE_TRAIT "vampire"
#define TABOO_TRAIT "taboo"
#define TRAIT_COVEN_BANE "coven_bane"
#define TRAIT_COVEN_RESISTANT "coven_resistance"
#define TRAIT_MOVEMENT_BLOCKED "movement_blocked"
/// Mobs that have this trait cannot be extinguished
#define TRAIT_NO_EXTINGUISH "no_extinguish"
#define TRAIT_EMPOWERED_UNARMED "Empowered Unarmed" // Temporary trait — next unarmed attack bypasses defense
