import { useEffect } from 'react';
import { useBackend } from 'tgui/backend';
import { ByondUi, Section } from 'tgui-core/components';

/** The character from all four sides. BYOND draws it on top of the page, so nothing may open over it. */
export const CharacterView = () => {
  const { act } = useBackend();

  useEffect(() => {
    act('show_character');
  }, []);

  return (
    <Section fill className="PreferencesWindow__character">
      <ByondUi
        height="100%"
        params={{
          id: 'preferences_character_map',
          type: 'map',
          'background-color': '#000000',
          'zoom-mode': 'distort',
        }}
      />
    </Section>
  );
};
