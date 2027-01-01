#define SKY_BLOCKED 0
#define SKY_VISIBLE 1
#define SKY_VISIBLE_BORDER 2

#define CEILING_SKY_VISIBLE (1<<0)
#define CEILING_WEATHERPROOF (1<<1)

/// Side of the patch that weather repeats across the world, in pixels. Must be a multiple of world.icon_size
#define WEATHER_PATCH_SIZE 512

#define PARTICLEWEATHER_RAIN "weather_rain"
#define PARTICLEWEATHER_SNOW "weather_snow"
#define PARTICLEWEATHER_BLOODRAIN "weather_blood"
#define PARTICLEWEATHER_LEAVES "weather_leaves"
#define PARTICLEWEATHER_SAKURA "weather_sakura"
#define PARTICLEWEATHER_SAND "weather_sand"
#define PARTICLEWEATHER_FIREFLY "weather_firefly"
#define PARTICLEWEATHER_ASH "weather_ashstorm"
/// Evenly sized slices that a weather pass is split into, one per subsystem fire
#define WEATHER_PASS_SLICES 5
/// Weather passes it takes to check every object in weather_act_upon_list once
#define WEATHER_OBJECT_PASSES 5
GLOBAL_LIST_EMPTY(weather_act_upon_list)

/// Weather immunities, also protect mobs inside them.
#define TRAIT_SNOWSTORM_IMMUNE "snowstorm_immune"
#define TRAIT_SANDSTORM_IMMUNE "sandstorm_immune"
#define TRAIT_WEATHER_IMMUNE "weather_immune" //Immune to ALL weather effects.
#define TRAIT_RAINSTORM_IMMUNE "rainstorm_immune"

#define SUNLIGHT_DARK_MATRIX \
	list                     \
	(                        \
		0, 0, 0, 0, \
		0, 0, 0, 0, \
		0, 0, 0, 0, \
		0, 0, 0, 0, \
		0, 0, 0, 1           \
	)
