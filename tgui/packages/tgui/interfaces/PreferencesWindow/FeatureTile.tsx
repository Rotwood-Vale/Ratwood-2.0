import { GameIcon } from '../common/GameIcon';
import { asPicture, LAZY, TILE_COLORS, tintUrl } from './HairPages';

/** From compile_accessory_picture() in features.dm. */
export type AccessoryPicture = {
  icon: string;
  /** The part of the character it is shown on. */
  area: 'head' | 'back' | 'tail';
  width: number;
  height: number;
  /** Pixels it is moved to the right and up. */
  x: number;
  y: number;
  /** From the back to the front. */
  layers: {
    icon_state: string;
    /** Number of the color it takes, or 0 for its own. */
    color: number;
    /** Lies behind the character. */
    behind: boolean | number;
  }[];
};

/** Width and height of a tile in pixels. */
const TILE = 96;

/** Width and height of a character's icon. */
const BODY = 32;

/** The square of a character's icon that a tile shows, in icon pixels from its top left corner. */
type View = { left: number; top: number; size: number };

/** The head and as much of the chest as fits, with room above for a taller icon. */
const headView = (height: number): View => {
  const top = Math.min(0, BODY - height);
  const size = 24 - top;
  return { left: (BODY - size) / 2, top, size };
};

const BODY_VIEW: View = { left: 0, top: 0, size: BODY };

/** The biggest square a tile shows. Wider icons use the rest for open wings, which are not shown, except Megamoth, which loses its tips. */
const MAX_VIEW = 48;

/** The smallest square around the whole character that also has room for a bigger icon. */
const viewAround = (size: number): View => ({
  left: (BODY - size) / 2,
  top: BODY - size,
  size,
});

const place = (
  view: View,
  width: number,
  height: number,
  x: number,
  y: number,
) => {
  const zoom = TILE / view.size;
  return {
    left: `${(x - view.left) * zoom}px`,
    top: `${(BODY - height - y - view.top) * zoom}px`,
    width: `${width * zoom}px`,
    height: `${height * zoom}px`,
  };
};

const Body = (props: { bare: string | undefined; view: View }) =>
  props.bare ? (
    <img
      src={asPicture(props.bare)}
      alt=""
      style={place(props.view, BODY, BODY, 0, 0)}
    />
  ) : null;

/** A style of a feature on the character, in the colors the feature has now. */
export const AccessoryTile = (props: {
  picture: AccessoryPicture | null | undefined;
  bare: string | undefined;
  /** As BYOND numbers it. */
  dir: number;
}) => {
  const { picture, bare, dir } = props;
  if (!picture) {
    return (
      <div className="PreferencesWindow__featureTile">
        <Body bare={bare} view={BODY_VIEW} />
      </div>
    );
  }
  const { icon, area, width, height, x, y } = picture;
  const view =
    area === 'head'
      ? headView(height)
      : viewAround(Math.min(MAX_VIEW, Math.max(BODY, width, height)));
  const drawLayers = (behind: boolean) =>
    picture.layers
      .filter((layer) => !!layer.behind === behind)
      .map((layer) => (
        <GameIcon
          key={layer.icon_state}
          icon={icon}
          icon_state={layer.icon_state}
          direction={dir}
          {...LAZY}
          style={{
            ...place(view, width, height, x, y),
            filter: layer.color
              ? tintUrl(Math.min(layer.color, TILE_COLORS))
              : undefined,
          }}
        />
      ));
  return (
    <div className="PreferencesWindow__featureTile">
      {drawLayers(true)}
      <Body bare={bare} view={view} />
      {drawLayers(false)}
    </div>
  );
};

/** From the options file. */
export type MarkingPicture = {
  icon: string;
  width: number;
  height: number;
  /** Icon states by body part, then by body shape. */
  zones: Record<string, Record<'m' | 'f', string>>;
};

/** Markings on the character. All body parts they can be on, or just one. */
export const MarkingTile = (props: {
  pictures: (MarkingPicture | undefined)[];
  zone?: string;
  bare: string | undefined;
  gender: 'm' | 'f';
  dir: number;
}) => {
  const { pictures, zone, bare, gender, dir } = props;
  const view = zone === 'head' ? headView(BODY) : BODY_VIEW;
  return (
    <div className="PreferencesWindow__featureTile">
      <Body bare={bare} view={view} />
      {pictures.map(
        (picture) =>
          picture &&
          Object.entries(picture.zones)
            .filter(([name]) => !zone || name === zone)
            .map(([name, states]) => (
              <GameIcon
                key={states[gender]}
                icon={picture.icon}
                icon_state={states[gender]}
                direction={dir}
                {...LAZY}
                style={{
                  ...place(view, picture.width, picture.height, 0, 0),
                  filter: tintUrl(1),
                }}
              />
            )),
      )}
    </div>
  );
};
