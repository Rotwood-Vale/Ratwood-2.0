import { useEffect, useState } from 'react';

/** A choice kept by the server that shows as soon as it is made, instead of when the server answers. */
export const useInstantChoice = <T>(stored: T) => {
  const [shown, setShown] = useState(stored);
  useEffect(() => setShown(stored), [stored]);
  return [shown, setShown] as const;
};
