import { type PointerEvent, useEffect, useRef, useState } from 'react';
import { useBackend } from 'tgui/backend';
import { Box, Button, Section, Stack } from 'tgui-core/components';

import { GameIcon } from '../common/GameIcon';
import type { PickerOption } from './PickerPanel';

/** The defines in hair_details.dm: the size of the area that can be painted, and where it starts in a 32x32 icon. */
const AREA = 24;
const AREA_LEFT = 4;
const ICON = 32;

/** Kinds of pixels. The digits 1 to 9 are shades of the hair. */
const UNTOUCHED = '0';
const CUT = 'x';

/** From draw_feature_guide(). Pictures as base64: of the paintable area for hair, of the whole character for anything else. */
type FeatureGuide = {
  feature: string;
  dir: number;
  bare: string;
  /** With the hairstyle, before any details. */
  full?: string;
  /** The body shape. Not sent for hair. */
  gender?: 'm' | 'f';
};

/** Asks the server for pictures of the character to draw a feature on, and again when redraw changes. Null until they have arrived. */
export const useFeatureGuide = (
  feature: string | null,
  dir: number,
  withHair?: boolean,
  redraw?: string,
) => {
  const { act, data } = useBackend<{
    tab_data: { feature_guide: FeatureGuide | null };
  }>();
  const guide = data.tab_data.feature_guide;

  useEffect(() => {
    if (feature) {
      act('show_feature_guide', { feature, dir, with_hair: withHair ? 1 : 0 });
    }
  }, [feature, dir, withHair, redraw]);

  useEffect(() => {
    if (feature) {
      return () => act('hide_feature_guide');
    }
  }, [feature]);

  return guide?.feature === feature && guide.dir === dir ? guide : null;
};

export const asPicture = (base64: string) => `data:image/png;base64,${base64}`;

/** The most colors a style of a feature can have. */
export const TILE_COLORS = 3;

/** The filter that a Tint with this number provides. */
export const tintUrl = (index: number) => `url(#feature-tint-${index})`;

/** Lets tiles color their grey icons the way the game does. One for each color is enough for every tile on the page. */
export const Tint = (props: { color: string; index?: number }) => {
  const { color, index = 1 } = props;
  const [red, green, blue] = [1, 3, 5].map(
    (start) => Number.parseInt(color.slice(start, start + 2), 16) / 255,
  );
  return (
    <svg width={0} height={0} style={{ position: 'absolute' }}>
      <filter id={`feature-tint-${index}`} colorInterpolationFilters="sRGB">
        <feColorMatrix
          values={`${red} 0 0 0 0  0 ${green} 0 0 0  0 0 ${blue} 0 0  0 0 0 1 0`}
        />
      </filter>
    </svg>
  );
};

const TILE_ZOOM = 4;

/** Columns of the area a tile leaves out on each side. The rows at the bottom that do not fit are cut off too. */
const TILE_TRIM = 2;

const tileStyle = (size: number, left: number) => ({
  left: `${-left * TILE_ZOOM}px`,
  width: `${size * TILE_ZOOM}px`,
  height: `${size * TILE_ZOOM}px`,
});

/** Loads an icon only once it is scrolled near. The image passes it on, though its type does not list it. */
export const LAZY = { loading: 'lazy' };

/** A hairstyle on the head of the character. */
export const HairTile = (props: {
  image: PickerOption['image'];
  bare: string | undefined;
}) => {
  const { image, bare } = props;
  return (
    <div className="PreferencesWindow__hairTile">
      {bare && (
        <img src={asPicture(bare)} alt="" style={tileStyle(AREA, TILE_TRIM)} />
      )}
      {image && (
        <GameIcon
          {...image}
          {...LAZY}
          style={{
            ...tileStyle(ICON, AREA_LEFT + TILE_TRIM),
            filter: tintUrl(1),
          }}
        />
      )}
    </div>
  );
};

const SIDES = [
  { dir: 2, name: 'Front' },
  { dir: 1, name: 'Back' },
  { dir: 8, name: 'Left' },
  { dir: 4, name: 'Right' },
];

/** In the order of the server, but shown from dark to light. */
const SHADES = [
  { offset: 1, name: 'darker' },
  { offset: 0, name: 'normal' },
  { offset: 2, name: 'lighter' },
];

const NO_DETAILS = UNTOUCHED.repeat(AREA * AREA);

/** One character per pixel, from left to right and from the top row down, by direction. */
export type HairDetails = Record<string, string>;

const useImage = (src: string | undefined) => {
  const [image, setImage] = useState<HTMLImageElement | null>(null);

  useEffect(() => {
    setImage(null);
    if (!src) {
      return;
    }
    const loading = new Image();
    let dropped = false;
    loading.onload = () => !dropped && setImage(loading);
    loading.src = src;
    return () => {
      dropped = true;
    };
  }, [src]);

  return image;
};

type Point = { x: number; y: number };

/** Every pixel on the line between two points, so a fast stroke has no gaps. */
const pixelsBetween = (from: Point, to: Point) => {
  const steps = Math.max(Math.abs(to.x - from.x), Math.abs(to.y - from.y));
  return Array.from({ length: steps + 1 }, (_, step) => {
    const part = steps ? step / steps : 0;
    return {
      x: Math.round(from.x + (to.x - from.x) * part),
      y: Math.round(from.y + (to.y - from.y) * part),
    };
  });
};

/** Paints single pixels on the hairstyle in shades of the hair, or cuts them out of it. Each stroke is sent when it ends. */
export const HairEditor = (props: {
  feature: string;
  style: string;
  details: HairDetails | null;
  /** Colors by the kind of pixel. */
  shades: Record<string, string>;
  /** The first shade of each color the hair has now. */
  shadeGroups: Record<string, number>;
  onPaint: (details: HairDetails | null) => void;
  onClose: () => void;
}) => {
  const { feature, style, details, shades, shadeGroups, onPaint, onClose } =
    props;
  const [dir, setDir] = useState(SIDES[0].dir);
  const [brush, setBrush] = useState('1');
  const [draft, setDraft] = useState<string | null>(null);
  const stroke = useRef<{
    last: Point;
    pixel: string;
    pixels: string;
  } | null>(null);
  const canvasRef = useRef<HTMLCanvasElement>(null);

  const colors = Object.values(shades).join();
  const guide = useFeatureGuide(feature, dir, true, `${style} ${colors}`);
  const bare = useImage(guide ? asPicture(guide.bare) : undefined);
  const full = useImage(guide?.full && asPicture(guide.full));
  const saved = details?.[dir] ?? NO_DETAILS;
  const pixels = draft ?? saved;

  /** What the server sends back replaces the drawn stroke, unless another one is being drawn. */
  useEffect(() => {
    if (!stroke.current) {
      setDraft(null);
    }
  }, [saved, dir]);

  useEffect(() => {
    const context = canvasRef.current?.getContext('2d');
    if (!context) {
      return;
    }
    context.clearRect(0, 0, AREA, AREA);
    if (!bare || !full) {
      return;
    }
    context.drawImage(full, 0, 0);
    [...pixels].forEach((pixel, index) => {
      if (pixel === UNTOUCHED) {
        return;
      }
      const x = index % AREA;
      const y = Math.floor(index / AREA);
      if (pixel === CUT) {
        context.clearRect(x, y, 1, 1);
        context.drawImage(bare, x, y, 1, 1, x, y, 1, 1);
      } else {
        context.fillStyle = shades[pixel];
        context.fillRect(x, y, 1, 1);
      }
    });
  }, [bare, full, pixels, colors]);

  const pointOf = (event: PointerEvent<HTMLCanvasElement>): Point => {
    const { left, top, width, height } =
      event.currentTarget.getBoundingClientRect();
    return {
      x: Math.floor(((event.clientX - left) / width) * AREA),
      y: Math.floor(((event.clientY - top) / height) * AREA),
    };
  };

  const paintTo = (point: Point) => {
    if (!stroke.current) {
      return;
    }
    const { last, pixel } = stroke.current;
    const next = [...stroke.current.pixels];
    for (const { x, y } of pixelsBetween(last, point)) {
      if (x >= 0 && y >= 0 && x < AREA && y < AREA) {
        next[y * AREA + x] = pixel;
      }
    }
    stroke.current.last = point;
    stroke.current.pixels = next.join('');
    setDraft(stroke.current.pixels);
  };

  const onPointerDown = (event: PointerEvent<HTMLCanvasElement>) => {
    if (stroke.current || !full) {
      return;
    }
    event.currentTarget.setPointerCapture(event.pointerId);
    const point = pointOf(event);
    stroke.current = {
      last: point,
      pixel: event.button ? UNTOUCHED : brush,
      pixels,
    };
    paintTo(point);
  };

  const onPointerEnd = () => {
    if (!stroke.current) {
      return;
    }
    const drawn = stroke.current.pixels;
    stroke.current = null;
    if (drawn !== saved) {
      onPaint({ [dir]: drawn });
    }
  };

  return (
    <Section
      fill
      title="Hair Details"
      buttons={
        <>
          <Button.Confirm
            key={dir}
            icon="eraser"
            disabled={!details?.[dir]}
            confirmContent="Clear this side?"
            onClick={() => onPaint({ [dir]: NO_DETAILS })}
          >
            {`Clear ${SIDES.find((side) => side.dir === dir)?.name}`}
          </Button.Confirm>
          <Button.Confirm
            icon="trash"
            disabled={!details}
            confirmContent="Clear every side?"
            onClick={() => onPaint(null)}
          >
            Clear All
          </Button.Confirm>
          <Button icon="check" onClick={onClose}>
            Done
          </Button>
        </>
      }
    >
      <Stack fill>
        <Stack.Item grow basis={0} minWidth={0}>
          <Stack fill vertical>
            <Stack.Item color="label">
              {full
                ? 'Right-click puts a pixel back.'
                : 'Your character is being drawn.'}
            </Stack.Item>
            <Stack.Item grow className="PreferencesWindow__hairArea">
              <canvas
                ref={canvasRef}
                width={AREA}
                height={AREA}
                className="PreferencesWindow__hairCanvas"
                onPointerDown={onPointerDown}
                onPointerMove={(event) => paintTo(pointOf(event))}
                onPointerUp={onPointerEnd}
                onPointerCancel={onPointerEnd}
                onContextMenu={(event) => event.preventDefault()}
              />
            </Stack.Item>
          </Stack>
        </Stack.Item>
        <Stack.Item width={8} className="PreferencesWindow__pickerScroll">
          {SIDES.map((side) => (
            <Button
              key={side.dir}
              fluid
              selected={side.dir === dir}
              icon={details?.[side.dir] ? 'paintbrush' : undefined}
              onClick={() => setDir(side.dir)}
            >
              {side.name}
            </Button>
          ))}
          {Object.entries(shadeGroups).map(([name, first]) => (
            <Box key={name} mt={1}>
              <Box color="label">{name}</Box>
              <Stack>
                {SHADES.map((shade) => {
                  const pixel = String(first + shade.offset);
                  return (
                    <Stack.Item key={pixel}>
                      <Button
                        selected={pixel === brush}
                        tooltip={`${name}, ${shade.name}`}
                        tooltipPosition="left"
                        onClick={() => setBrush(pixel)}
                      >
                        <div
                          className="PreferencesWindow__hairShade"
                          style={{ backgroundColor: shades[pixel] }}
                        />
                      </Button>
                    </Stack.Item>
                  );
                })}
              </Stack>
            </Box>
          ))}
          <Box mt={1}>
            <Button
              fluid
              icon="scissors"
              selected={brush === CUT}
              tooltip="Cuts pixels out of the hairstyle."
              tooltipPosition="left"
              onClick={() => setBrush(CUT)}
            >
              Cut
            </Button>
            <Button
              fluid
              icon="eraser"
              selected={brush === UNTOUCHED}
              tooltip="Puts pixels back the way the hairstyle has them."
              tooltipPosition="left"
              onClick={() => setBrush(UNTOUCHED)}
            >
              Restore
            </Button>
          </Box>
        </Stack.Item>
      </Stack>
    </Section>
  );
};
