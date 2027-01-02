// Whether or not an item can be worked.
#define FORGING_STAGE_READY 0
#define FORGING_STAGE_ACTIVE 1
#define FORGING_STAGE_COMPLETE 2

// How a hammer strike's outcome is decided.
/// The strike is rolled from skill, as in passive smithing.
#define ANVIL_STRIKE_ROLL 0
/// The strike lands, from a hit note in the smithing minigame.
#define ANVIL_STRIKE_HIT 1
/// The strike fails, from a missed note in the smithing minigame.
#define ANVIL_STRIKE_MISS 2
