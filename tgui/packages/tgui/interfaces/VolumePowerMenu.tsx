import { useEffect, useState } from 'react';
import { useBackend } from 'tgui/backend';
import { Window } from 'tgui/layouts';
import { Box } from 'tgui-core/components';

import {
  AudioSettingsPanel,
  type PreferenceCategory,
  type PreferenceValues,
} from './common/preferences';

type Data = {
  category: PreferenceCategory;
  values: PreferenceValues;
  replace_uploaded_songs: boolean;
};

export const VolumePowerMenu = () => {
  const { data, config } = useBackend<Data>();
  const [content, setContent] = useState<HTMLDivElement | null>(null);
  const [height, setHeight] = useState(420);
  useEffect(() => {
    if (!content) return;
    const fitHeight = () => {
      const scale = config.window.scale ? 1 : window.devicePixelRatio;
      const padding = parseFloat(
        getComputedStyle(document.documentElement).fontSize,
      );
      const bounds = content.getBoundingClientRect();
      const zoom = content.offsetHeight
        ? bounds.height / content.offsetHeight
        : 1;
      const titleHeight =
        content.closest('.Window__rest')?.getBoundingClientRect().top ?? 0;
      setHeight(
        Math.ceil((titleHeight + bounds.height + padding * 2 * zoom) * scale),
      );
    };
    const observer = new ResizeObserver(fitHeight);
    observer.observe(content);
    document.fonts.ready.then(fitHeight);
    return () => observer.disconnect();
  }, [content, config.window.scale, config.window.theme]);

  return (
    <Window width={440} height={height}>
      <Window.Content scrollable>
        <div ref={setContent} style={{ display: 'flow-root' }}>
          {data.category && (
            <AudioSettingsPanel
              category={data.category}
              values={data.values ?? {}}
              replaceUploadedSongs={!!data.replace_uploaded_songs}
            />
          )}
          <Box
            mt={0.5}
            fontSize="0.75em"
            textAlign="center"
            style={{ opacity: 0.7 }}
          >
            Hover over a setting to see its tooltip.
          </Box>
        </div>
      </Window.Content>
    </Window>
  );
};
