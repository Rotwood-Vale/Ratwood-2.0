# Preference entries

Each setting stored in `preferences.json` that has been moved off the hand-written load and save code is a `/datum/preference`. The design follows tgstation's `code/modules/client/preferences/_preference.dm`, with fewer hooks.

## Reading and writing

```dm
var/volume = prefs.read_preference(/datum/preference/numeric/volume/music)
prefs.write_preference(/datum/preference/numeric/volume/music, 40)
```

- `read_preference()` returns the live value from `prefs.value_cache`. It never reads the file.
- `write_preference()` runs the input through `deserialize()` and `is_valid()`, and returns FALSE if the value is rejected. Otherwise it stores the value as adjusted by `fit_value()`, queues a save for a player setting and starts `apply_to_client()` asynchronously. It never sleeps, so callers such as a tgui `ui_act` return at once; the hook may sleep (the volume hooks wait on `SoundQuery()`).
- `flush_preferences()` writes queued changes: 3 minutes after the first queued change (later changes don't restart the timer, so steady editing still writes every 3 minutes at most), before any `load_preferences()` or `load_character()` (so a slot switch never saves into the wrong slot), on logout, and for every player on world reboot and shutdown. A server crash loses up to 3 minutes of changes. `save_preferences()` only queues too. `save_preferences_now()` and `save_character()` write at once and clear their queue; use them only where the file must be current straight away (explicit Save buttons that report failure, the first save of a new player). `export_savefile` flushes before sending the file.
- Character settings are saved only by `save_character()`. It writes the whole slot, including changes the old character page keeps in vars, so `write_preference()` just marks the character as unsaved (`has_unsaved_character()`). Loading a slot drops what was not saved. Closing the preferences window reminds the player in chat, and Change Character asks first (`confirm_slot_switch()`). While `slot_randomized` is set, the live character is a random one and must not be saved: `restore_randomized_slot()` loads the real one back.
- Never keep a copy of a value in another var. The cache is the only live copy.

## Load and save

`load_preferences()` and `load_character()` call `load_preference_entries()`. It reads every entry of that savefile identifier from the save data in `priority` order. `load_character()` does so after the species is loaded, because some entries depend on it. A missing value gets `create_default_value()`. A stored value that fails `is_valid()` is logged to the game log and replaced by the default. `save_preferences_now()` and `save_character()` call `save_preference_entries()`, which writes every entry back under its `savefile_key`.

Values are stored through the codec in `preferences_json.dm`, so typepaths stay typepaths.

## Adding a setting

```dm
/// What it does, in one line
/datum/preference/numeric/volume/example
	savefile_key = "examplevol"

/datum/preference/numeric/volume/example/apply_to_client(client/client, value)
	client.mob?.update_music_volume(CHANNEL_EXAMPLE, client.prefs.slider_volume(type))
```

- `savefile_key` is the key in the file. Changing it loses every stored value unless a migration moves them.
- `savefile_identifier` is `PREFERENCE_PLAYER` (file root, the default) or `PREFERENCE_CHARACTER` (current slot).
- `default_value`, or override `create_default_value(prefs)` when the default depends on something. A default may read other entries only if they have a lower `priority`, because those load first. No default may read itself or depend on an entry that depends on it.
- `apply_to_client(client, value)` runs only when the value changes through `write_preference()`, not on load. It runs asynchronously, so it may sleep.
- `redraws_character` draws the character in the preferences window again when the value changes.
- `group`, `name` and `desc` put the setting in the preferences windows; see below. Without a `group` it stays out of them.
- The unit tests in `unit_tests/preferences_datums.dm` check that every key is unique, every default is valid, and every shown setting has a name and a kind the windows can draw.

## Types

| Type | Value | Notes |
|---|---|---|
| `toggle` | TRUE or FALSE | `inverted` means TRUE turns the feature off (`mute_anthro_noises`), so the windows show FALSE as on. |
| `choiced` | one key of `choices` | `choices` maps each value to its label, in display order. |
| `numeric` | number in `minimum` to `maximum`, rounded to `step` | Out of range is invalid and falls back to the default; it is not clamped. |
| `numeric/clamped` | as `numeric` | Out of range is moved to the nearest end instead. Override `get_range(prefs)` when the range depends on another setting, and give the entry a higher `priority` than that one. |
| `choiced/listed` | one item of `get_choices()` | For choices kept in a global list, each its own label. More than 5 choices, or long labels, are drawn as a dropdown. |
| `bitflags` | number made of the bits in `flags` | `flags` maps each flag's id to its bit, `flag_names` and `flag_descs` label it. Any other bit makes the value invalid. `inverted` means a set bit turns its feature off. The windows show one switch per flag. |
| `subset` | list of items of `get_choices()` | Items no longer on the list are dropped. Drawn as one checkbox per item. |
| `color` | `"#rrggbb"` | Typed as a hex code, or picked in BYOND's colour picker, which `change_from_ui()` opens when the window sends no value. Told `refusal` when it is refused. |
| `color/bare` | `"rrggbb"` | For the older character colours, which are stored and used without `#`. |
| `choiced/by_species` | one key of `get_species_choices(species)` | For choices that come from the species (age, title, bonus). A stored value the species lacks becomes its first option. Hidden when there is only one. |
| `text` | text up to `max_length` | Told `refusal` when it is refused. `random_action` adds a dice button that sends that window action. |
| `text/profile` | text others read about the character | `text/profile/long` has a large box of its own. |
| `text/name` | text that passes `reject_bad_name()` | |

`color/bare/body` also accepts 3 digits, which old saves hold, and refuses colours close to black when picked in a window.

## Moved settings

`migrate_legacy_preferences()` in `legacy_migration.dm` runs on the player save data before `load_preference_entries()`. It fills the keys of settings that moved out of the packed `toggles`, `chat_toggles`, `floating_text_toggles` and `admin_chat_toggles` fields from their old bits, and Hear Vocal Barks from the default character slot, but only where the key is missing. The old bits stay in the packed fields and nothing reads them. Once no save older than this is left, the proc and its call can go.

## Windows

Settings with a `group` are drawn from their datums, so adding one needs no UI code.

- A `/datum/preference_group` is a titled block (`name`, `desc`, `icon`) in one `category`, which is a rail entry of the Settings tab. Groups appear in definition order. `entry_order` lists the settings of a group in the order they are shown; without it they follow the type tree, so give one to every group that mixes kinds of settings.
- `compile_constant_data()` describes a setting for the windows: its key, name, description and `kind`, plus the fields of that kind (range and unit, the flags, or the choices). The windows send changes back as `set_preference` with the `savefile_key`, which goes through `set_preference_from_ui()` and refuses settings without a group.
- `is_accessible(prefs)` decides who may see and change a setting. The windows leave out what a player may not see, including groups and categories left empty, and `set_preference_from_ui()` refuses it. `read_preference()` does not check it. Admin settings are `/datum/preference/toggle/admin`, open to admins and deadminned admins. `required_rights` hides one from ranks it does nothing for. Widescreen is hidden while the config sets both view sizes the same.
- `overridden_by` names a toggle that, while on, stops a setting from having any effect (Plain Gallery over the other gallery settings). The windows show `override_note` beside it then.
- `change_from_ui()` is how a window changes a setting. A setting the player must confirm overrides it and starts the confirmation asynchronously, because it runs inside `ui_act()` (Permanent Binding).
- Verbs that flip one toggle use `prefs.flip_preference(type)`, which returns the new value for their chat message.
- `write_preference()` refreshes every open preferences window of the player (`update_preference_windows()`), so the windows stay in step with each other and with verbs that change a setting.
- The preferences window (`ui.dm`, `interfaces/PreferencesWindow/`) is one window with tabs. Each tab is a `/datum/preferences_tab` with its own `tab_static_data()`, `tab_data()` and `tab_act()`. The static data of every tab is sent once, when the window opens: tgui delays a second full update by up to a second, so switching tabs must only send `tab_data()`. Open it with `prefs.open_preferences_window(user, tab_id, section)`, which opens the window on that tab or switches the open window to it. The Settings verb and the Settings link on the character page open the Settings tab, and the Keybindings verb and the Keybinds link open the Keybinds tab.
- The bar at the bottom shows on every tab (`BottomBar.tsx`, actions in `/datum/preferences_window/ui_act()`): the theme and parchment look, which are entries without a group, player quality and triumphs. Its tooltips must stay at the left, clear of the character view.
- Keybinds (`keybinds.dm`) are one entry, `/datum/preference/keybinds`, mapping each key to the keybindings it triggers. Change them with `set_keybind_keys()`, which leaves other keybindings on the same key alone, and look them up per keybinding with `get_keys_by_keybind()`. The tab turns browser keys into BYOND key names in `keyNames.ts`.
- The Character tab (`character_tab.dm`, `CharacterTab.tsx`) shows the categories in `CHARACTER_PREFERENCE_CATEGORIES`, each under the heading given there, with Save and Undo, beside a live view of the character and its headshot. The Misc category there holds player settings, which save on their own; the tab only decides where a category is shown. The Settings tab shows every other category. Rows here describe themselves in tooltips, as the view takes the place of the detail card.
- The species is not an entry. `pref_species` holds a live `/datum/species`, and changing it resets the name, looks and classes, so the window changes it through `choose_species()`, which goes through `set_new_race()`. That and loading a slot resend the window's static data, because the settings on offer depend on the species.
- The Body category (`body.dm`) holds the skin, mutant and taur settings. Code that needs the `features` list of a character's DNA uses `get_dna_features()`, which adds the mutant colors and sprite scale to `prefs.features`. The taur body reads as a typepath, or null for none, and is stored as "None" then. Changing a skin or mutant color resets the colors of markings and features (`try_update_mutant_colors()`) unless the player turned that off.
- The Features category (`features.dm`, `FeaturesPage.tsx`) has no entries. It shows the customizers and body markings, and the Description category the descriptors and brands. These keep their own storage on the character. The server describes each setting with `feature_control()`, in the shape of a preference entry plus its value, so the page draws them with the same rows; `SetPreferenceContext` sends their changes elsewhere. To add a setting to a feature, add it to the `get_controls()` of its `/datum/customizer_choice`: `change_control()` only accepts what is listed there, and stores it in the entry's variable of the same name unless `set_control()` is overridden. Call `on_character_changed()` after changing the character outside `write_preference()`. The lists of styles and descriptors are in the `feature_options` asset, and the current values are only sent while the category is shown. `compile_descriptor_preview()` runs the naming and examine procs of the round on a stand-in mob, so the preview of a hidden face always matches the game.
- Hairstyles and beards are picked from pictures (`HairPages.tsx`). The browser draws them itself: the hairstyle comes from its icon file, is colored with an SVG filter, and lies over a picture of the character without hair from `draw_hair_guide()` (`hair_details.dm`). That picture is only sent while the page is open. Gradients and details do not show on the small pictures.
- Hair details are single pixels painted on or cut out of a hairstyle. How they are stored and drawn is in `bodypart_features/hair_details.dm`. They belong to one hairstyle: picking another hides them, and painting on that one replaces them. The size of the area is in `code/__DEFINES/customization/hair_details.dm` and again in `HairPages.tsx`, so change both; saved details have the old size and would be dropped.
- The origin and the patron (`origin.dm`) are entries without a group, as they have pickers instead of rows: a map for the origin (`OriginPanel.tsx`) and `PickerPanel` for the patron. The window changes them through `choose_origin()` and `choose_patron()`. Both are stored as typepaths, so look them up in `GLOB.origins` (null until chosen) and `GLOB.patronlist`. The faith is not stored; it is the patron's `associated_faith`. The extra language is only granted when the origin brings none. Food and drink (`culinary.dm`) are one entry holding all four slots, changed through `choose_culinary()`. Their long option lists are a JSON asset (`culinary_options`) that a client downloads once, not static data.
- The Loadout category has no entries. It holds the traits (`traits.dm`) and the items (`loadout.dm`) as two tabs under the presets, which save both. The presets are written to the slot at once by `save_trait_presets_now()`; loading one changes the character, which waits for Save. The statpack, `virtue`, `virtuetwo`, `quirks`, `vices` and `loadout` are variables of the preferences, and the page is `LoadoutPage` in `TraitsPage.tsx`. `save_traits()` and `load_traits()` write and read all of them, for the character slot and for the three presets alike, so anything added there is in both. `get_trait_refusal()` is the one place that decides whether a trait can be picked; the page greys out what it refuses and shows its reason. `validate_traits()` drops what no longer fits after a load or a change of species or traits. A virtue, quirk or vice with choices of its own lists them in `get_controls()` and keeps them in `save_config()` and `load_config()`. Names, descriptions and costs are in the `trait_options` asset. Items are picked in a window of their own (`/datum/loadout_window`, `LoadoutMenu.tsx`), whose changes also wait for Save. `apply_loadout()` hands them out at spawn: worn if the player asked for it and it fits, otherwise in the stash. The Identity category shows a summary of both (`compile_loadout_summary()`, in the form of a preset) and can load a preset.
- The Flavor Text category (`flavor_text.dm`, `FlavorTextPage.tsx`) shows one tab per group. Entries of `text/profile/long` get a large box, which sends the text when typing pauses. Its values are only sent to the window while it is shown (`get_sent_categories()`). The texts are stored as typed, so pass them through `html_encode()` before showing them. A stored text may be longer than `max_length`, which only limits what is typed. A long text reaches the server in several messages, so Save and Undo wait for it on the client.
- The Relationships category shows its settings (`relationships.dm`) and the live relationship board (`relationship_board.dm`, `RelationshipsPanel.tsx`). The board itself is in `SSfamilytree`. Its data is only sent while the category is shown, and refreshes every second with the window. Ads, blocks and links are not entries: they are written to the slot at once by `save_family_data()`, because they involve another player, so Save and Undo do not touch them. Never send another player's ckey or id to the window; use `SSfamilytree.Token()`.
- The character view (`preview.dm`, `CharacterView.tsx`) is a BYOND map control that BYOND draws on top of the page, so popups, tooltips and dropdowns must not open over it. `queue_window_preview()` redraws it, once for several changes in a row, and does nothing while it is not shown. `update_preview_icon()` draws both this view and the old character page's.
- `PickerPanel.tsx` is the searchable list with descriptions, for choices too big for a dropdown. With `instant` it has no descriptions and a click chooses at once. With `tile` the options are a grid of pictures. With `held` it stays open to add and remove several options, and `status` shows text above the list, such as the points left. Options with a `group` are listed under headings. It takes the place of the rows, so the character stays in view.
- Categories appear in `PREFERENCE_CATEGORY_ORDER`, then any others in definition order.
- The Toggles window (`preferences_toggles.dm`, `ToggleOptionsMenu.tsx`) draws the toggle and choiced settings of its categories as checkboxes, from the same data.
- In the Settings tab, a category is drawn one section per group (`PreferenceCategoryPanel`) unless it has its own layout. Audio has one (`AudioSettingsPanel` in `interfaces/common/preferences.tsx`), shared with the small Audio Settings window that the chat panel opens.
