#define FOOD_CAT_COMBINATION "Combination"
#define FOOD_CAT_CAKES "Cakes"
#define FOOD_CAT_BAKED "Baked Goods"
#define FOOD_CAT_RICE "Rice Meals"
#define FOOD_CAT_SANDWICH "Sandwiches"
#define FOOD_CAT_EGGS "Eggs"
#define FOOD_CAT_SEAFOOD "Seafood"
#define FOOD_CAT_DRYING "Drying Rack"
#define FOOD_CAT_STEW "Stews & Teas"
#define FOOD_CAT_OVEN "Oven"
#define FOOD_CAT_PAN "Pan"
#define FOOD_CAT_DEEP_FRIED "Deep Fried"
#define FOOD_CAT_BOILED "Boiled"
#define FOOD_CAT_SMOKER "Smoker"
#define FOOD_CAT_SLICING "Slicing"
#define FOOD_CAT_HAND_MADE "By Hand"
#define FOOD_CAT_MILLING "Millstone"
/// The Culinary Codex category for crafting-menu recipes that are not made on the drying rack.
#define CODEX_CAT_CRAFTING "Crafting Menu"
/// The Culinary Codex category every brewing recipe is listed under.
#define CODEX_CAT_BREWING "Brewing"

/// Marks a food_recipe ingredient as a tool. It is needed for the step, but not used up.
#define COOKSTEP_TOOL "tool"
/// Amount of juice one piece of fruit gives when crushed in a mortar.
#define JUICE_YIELD 25
/// Clean water turned into juice by one piece of fruit in a pot. Each sugar also sweetens this much lemon juice, plus as much water.
#define POT_JUICE_VOLUME 30
/// Water a pot uses up per ingredient while a stew cooks.
#define VOLUME_PER_STEW_COOK 29
/// Water a pot uses up per stew ingredient once it has finished cooking.
#define VOLUME_PER_STEW_COOK_AFTER 1
/// Tallow a pot uses up per deep fry (1 fat = 4 fry).
#define TALLOW_PER_DEEP_FRY 5
/// Amount of water used up when boiling a food that stays solid, such as noodles.
#define VOLUME_PER_BOIL 10
