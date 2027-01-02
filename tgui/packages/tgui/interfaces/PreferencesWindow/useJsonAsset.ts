import { useEffect, useState } from 'react';
import { resolveAsset } from 'tgui/assets';
import { fetchRetry } from 'tgui-core/http';

const loaded: Record<string, unknown> = {};

/** The contents of a JSON file the client keeps, for lists too long to send whenever the window opens. Undefined until it has loaded. */
export const useJsonAsset = <T>(name: string) => {
  const [contents, setContents] = useState(loaded[name] as T | undefined);

  useEffect(() => {
    if (loaded[name]) {
      return;
    }
    fetchRetry(resolveAsset(name))
      .then((response) => response.json())
      .then((json: T) => {
        loaded[name] = json;
        setContents(json);
      });
  }, [name]);

  return contents;
};
