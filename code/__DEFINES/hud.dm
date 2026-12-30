//HUD styles.  Index order defines how they are cycled in F12.
/// Standard hud
#define HUD_STYLE_STANDARD 1
/// Reduced hud (just hands and intent switcher)
#define HUD_STYLE_REDUCED 2
/// No hud (for screenshots)
#define HUD_STYLE_NOHUD 3

/// Used in show_hud(); Please ensure this is the same as the maximum index.
#define HUD_VERSIONS 3
/// Screen object is in its default position
#define SCRN_OBJ_DEFAULT "default"
/// Screen object is in a list (e.g. action palette)
#define SCRN_OBJ_IN_LIST "list"

/// Saved HUD accessibility palette choices.
#define HUD_COLORBLIND_NONE "none"
#define HUD_COLORBLIND_DEUTERANOPIA "deuten"
#define HUD_COLORBLIND_PROTANOPIA "protan"
#define HUD_COLORBLIND_TRITANOPIA "tritan"

//1:1 HUD layout stuff
#define UI_BOXCRAFT "EAST-4:22,SOUTH+1:6"
#define UI_BOXAREA "EAST-4:6,SOUTH+1:6"
#define UI_BOXLANG "EAST-5:22,SOUTH+1:6"

/// A stylized canine-like blue-yellow palette: merge red and green, preserve blue, alpha and neutral greys.
#define DICHROMATIC_VISION_MATRIX list(0.3,0.3,0,0, 0.7,0.7,0,0, 0,0,1,0, 0,0,0,1, 0,0,0,0)
