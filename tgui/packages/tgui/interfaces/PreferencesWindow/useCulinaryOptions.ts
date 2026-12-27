import { useEffect, useState } from 'react';
import { resolveAsset } from 'tgui/assets';
import { fetchRetry } from 'tgui-core/http';

import type { PickerOption } from './PickerPanel';

type CulinaryOptions = {
  /** Both grouped by quality. */
  foods: PickerOption[];
  drinks: PickerOption[];
};

let loaded: CulinaryOptions | undefined;

/** The foods and drinks a player may pick, from a file the client keeps. Undefined until it has loaded. */
export const useCulinaryOptions = () => {
  const [options, setOptions] = useState(loaded);

  useEffect(() => {
    if (loaded) {
      return;
    }
    fetchRetry(resolveAsset('culinary_options.json'))
      .then((response) => response.json())
      .then((json: CulinaryOptions) => {
        loaded = json;
        setOptions(json);
      });
  }, []);

  return options;
};
