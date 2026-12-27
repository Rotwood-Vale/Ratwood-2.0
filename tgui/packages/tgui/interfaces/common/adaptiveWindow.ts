import { useLayoutEffect } from 'react';

/** Share of the screen's height an adaptive window opens at. */
const SCREEN_SHARE = 0.72;
/** Share of the window's growth that goes into larger text. The rest becomes extra room. */
const TEXT_SHARE = 0.6;
const MAX_TEXT_SCALE = 1.5;

type Size = [width: number, height: number];

/** The size to open at: the smallest size on small screens, and the same shape but larger on big ones. */
export const adaptiveWindowSize = (
  [width, height]: Size,
  [screenWidth, screenHeight]: Size,
): Size => {
  const growth = Math.max(
    1,
    Math.min(
      (screenHeight * SCREEN_SHARE) / height,
      (screenWidth * SCREEN_SHARE) / width,
    ),
  );
  return [Math.round(width * growth), Math.round(height * growth)];
};

/** How much larger than normal the text should be in a window of this size. */
export const adaptiveTextScale = (
  [width, height]: Size,
  [currentWidth, currentHeight]: Size,
) => {
  const growth = Math.min(currentWidth / width, currentHeight / height);
  return Math.min(MAX_TEXT_SCALE, Math.max(1, 1 + (growth - 1) * TEXT_SHARE));
};

/** Scales the whole interface with its window, also while it is resized. Takes the smallest size, where the scale is 1. */
export const useAdaptiveScale = (width: number, height: number) => {
  useLayoutEffect(() => {
    const root = document.documentElement;
    const update = () => {
      const scale = adaptiveTextScale(
        [width, height],
        [window.innerWidth, window.innerHeight],
      );
      root.style.setProperty('--interface-scale', String(scale));
    };
    update();
    window.addEventListener('resize', update);
    return () => {
      window.removeEventListener('resize', update);
      root.style.removeProperty('--interface-scale');
    };
  }, [width, height]);
};
