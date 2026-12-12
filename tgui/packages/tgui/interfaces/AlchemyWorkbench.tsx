import { useState } from 'react';
import {
  Box,
  Button,
  DmIcon,
  Icon,
  Input,
  Section,
  Stack,
  Tabs,
} from 'tgui-core/components';

import { resolveAsset } from '../assets';
import { useBackend } from '../backend';
import { Window } from '../layouts';

type IngredientData = {
  name: string;
  ref: string;
  runes: Record<string, number>;
  icon?: string;
  icon_state?: string;
};

type StabilizerData = {
  name: string;
  icon?: string;
  icon_state?: string;
};

type RecipeData = {
  name: string;
  skill: string;
  skill_met: boolean;
  base: string;
  base_name: string;
  base_color: string;
  base_icon: string;
  base_need: number;
  high_tier: boolean;
  requires_rainbow: boolean;
  runes: Record<string, number>;
};

type SynthReagentReq = {
  name: string;
  vol: number;
  color: string;
};

type SynthesisRecipeData = {
  name: string;
  desc: string;
  skill: string;
  skill_met: boolean;
  req_item: string | null;
  req_v1: SynthReagentReq[];
  req_v2: SynthReagentReq[];
  result_item: string | null;
  result_reagents: SynthReagentReq[];
};

type VesselContent = {
  name: string;
  vol: number;
  color: string;
};

type VesselData = {
  name: string;
  cur: number;
  max: number;
  icon?: string;
  icon_state?: string;
  contents: VesselContent[];
};

type Data = {
  on: boolean;
  brewing: number;
  upgrade_lvl: number;
  base_type: string;
  base_name: string;
  base_color: string;
  base_icon: string;
  base_amount: number;
  base_need: number;
  ingredients: IngredientData[];
  stabilizer: StabilizerData | null;
  suppressed_ref: string | null;
  suppressed_color: string | null;
  total_runes: {
    red: number;
    green: number;
    blue: number;
    rainbow?: number;
  };
  matched_recipe: string | null;
  matched_base: string | null;
  matched_base_name: string | null;
  recipes: RecipeData[];
  user_has_ingredient_in_hand: boolean;
  user_has_stabilizer_in_hand: boolean;

  synth_item: { name: string; icon: string; icon_state: string } | null;
  synth_vessel_1: VesselData | null;
  synth_vessel_2: VesselData | null;
  synth_result: { name: string; icon: string; icon_state: string } | null;
  matched_synth_recipe: string | null;
  matched_synth_desc: string | null;
  synth_recipes: SynthesisRecipeData[];
};

const RUNE_COLORS: Record<string, { bg: string; border: string; text: string; label: string }> = {
  red: {
    bg: 'rgba(92, 28, 28, 0.4)',
    border: '#7a2525',
    text: '#b84d4d',
    label: 'Red',
  },
  green: {
    bg: 'rgba(38, 69, 42, 0.4)',
    border: '#3b5e3f',
    text: '#629968',
    label: 'Green',
  },
  blue: {
    bg: 'rgba(35, 56, 79, 0.4)',
    border: '#344f6e',
    text: '#597c9e',
    label: 'Blue',
  },
  rainbow: {
    bg: 'linear-gradient(135deg, rgba(82,34,34,0.4), rgba(34,61,38,0.4), rgba(35,51,77,0.4))',
    border: '#734e78',
    text: '#b094b5',
    label: 'Rainbow',
  },
};

const getReadableColor = (hex: string, minLuma = 120): string => {
  if (!hex || !hex.startsWith('#')) return '#8aa8c7';
  let clean = hex.slice(1);
  if (clean.length === 3) {
    clean = clean
      .split('')
      .map((c) => c + c)
      .join('');
  }
  if (clean.length < 6) return '#8aa8c7';

  const r = parseInt(clean.slice(0, 2), 16);
  const g = parseInt(clean.slice(2, 4), 16);
  const b = parseInt(clean.slice(4, 6), 16);
  if (Number.isNaN(r) || Number.isNaN(g) || Number.isNaN(b)) return '#8aa8c7';

  const luma = 0.299 * r + 0.587 * g + 0.114 * b;
  if (luma >= minLuma) return `#${clean.slice(0, 6)}`;

  const mix = Math.min(0.85, (minLuma - luma) / (255 - luma));
  const nr = Math.round(r + (255 - r) * mix);
  const ng = Math.round(g + (255 - g) * mix);
  const nb = Math.round(b + (255 - b) * mix);

  const toHex = (n: number) => n.toString(16).padStart(2, '0');
  return `#${toHex(nr)}${toHex(ng)}${toHex(nb)}`;
};

const LiquidBaseStatus = ({
  baseType,
  baseName,
  baseColor,
  baseIcon,
  baseAmount,
  baseNeed,
  brewing,
}: {
  baseType: string;
  baseName: string;
  baseColor: string;
  baseIcon: string;
  baseAmount: number;
  baseNeed: number;
  brewing: number;
}) => {
  const hasBase = baseAmount >= baseNeed && baseType !== 'none';
  const displayColor = getReadableColor(baseColor);

  return (
    <Box
      style={{
        padding: '8px 12px',
        backgroundColor: 'rgba(0, 0, 0, 0.5)',
        borderRadius: '4px',
        border: '1px solid #2e2217',
      }}
    >
      <Stack align="center" justify="space-between">
        <Stack.Item>
          <Stack align="center">
            <Icon name={baseIcon} color={displayColor} mr={1} />
            <Box fontSize="0.95em" bold color={hasBase ? displayColor : '#8f3333'}>
              Base: {baseName} ({baseAmount} / {baseNeed} oz)
            </Box>
          </Stack>
        </Stack.Item>
        <Stack.Item>
          <Box fontSize="0.85em" color="#777">
            {brewing > 0 ? (
              <span style={{ color: '#b87b32', fontWeight: 'bold' }}>Transmuting ({brewing}/3)...</span>
            ) : hasBase ? (
              <span style={{ color: '#598c60' }}>Ready</span>
            ) : (
              <span style={{ color: '#8f3333' }}>Needs {baseNeed} oz base.</span>
            )}
          </Box>
        </Stack.Item>
      </Stack>
    </Box>
  );
};

const StabilizerSlot = ({
  stabilizer,
  canInsert,
  isBrewing,
  onInsert,
  onRemove,
}: {
  stabilizer: StabilizerData | null;
  canInsert: boolean;
  isBrewing: boolean;
  onInsert: () => void;
  onRemove: () => void;
}) => {
  return (
    <div
      title={stabilizer ? `${stabilizer.name} (Click a rune badge to suppress it)` : 'Stabilizer Slot'}
      style={{
        position: 'absolute',
        top: '8px',
        right: '8px',
        width: '66px',
        height: '66px',
        backgroundImage: `url(${resolveAsset('alchemy_slot2.png')})`,
        backgroundSize: '100% 100%',
        backgroundRepeat: 'no-repeat',
        imageRendering: 'pixelated',
        padding: '6px',
        boxSizing: 'border-box',
        zIndex: 4,
        filter: stabilizer
          ? 'drop-shadow(0 0 6px rgba(176, 148, 181, 0.55))'
          : 'drop-shadow(0 3px 6px rgba(0, 0, 0, 0.8))',
      }}
    >
      {stabilizer ? (
        <>
          <Button
            icon="times"
            color="danger"
            compact
            disabled={isBrewing}
            onClick={onRemove}
            style={{
              position: 'absolute',
              top: '2px',
              right: '2px',
              padding: '0px 4px',
              fontSize: '8px',
              backgroundColor: '#6e2727',
              borderColor: '#4a1717',
              zIndex: 3,
            }}
          />
          <div
            style={{
              width: '100%',
              height: '100%',
              display: 'flex',
              flexDirection: 'column',
              alignItems: 'center',
              justifyContent: 'center',
              pointerEvents: 'none',
            }}
          >
            {stabilizer.icon && stabilizer.icon_state && (
              <div style={{ transform: 'scale(1.25)' }}>
                <DmIcon
                  icon={stabilizer.icon}
                  icon_state={stabilizer.icon_state}
                  style={{ width: '32px', height: '32px', imageRendering: 'pixelated' }}
                />
              </div>
            )}
            <div
              style={{
                fontSize: '0.6em',
                fontWeight: 'bold',
                color: '#c79cd1',
                textShadow: '0 1px 2px black',
                marginTop: '-2px',
              }}
            >
              Stabilizer
            </div>
          </div>
        </>
      ) : (
        <div
          onClick={() => {
            if (canInsert && !isBrewing) onInsert();
          }}
          style={{
            width: '100%',
            height: '100%',
            display: 'flex',
            flexDirection: 'column',
            alignItems: 'center',
            justifyContent: 'center',
            cursor: canInsert && !isBrewing ? 'pointer' : 'default',
            userSelect: 'none',
          }}
        >
          <Icon
            name="plus"
            size={1.1}
            color={canInsert && !isBrewing ? '#b094b5' : '#554b42'}
            style={{ filter: 'drop-shadow(0 1px 2px black)' }}
          />
          <Box
            fontSize="0.62em"
            color={canInsert && !isBrewing ? '#c79cd1' : '#6e6255'}
            mt={0.3}
            style={{ textShadow: '0 1px 2px black' }}
          >
            Stabilizer
          </Box>
        </div>
      )}
    </div>
  );
};

const WorkbenchSlot = ({
  item,
  canInsert,
  isBrewing,
  hasStabilizer,
  suppressedRef,
  suppressedColor,
  onInsert,
  onRemove,
  onToggleRune,
}: {
  item?: IngredientData;
  canInsert: boolean;
  isBrewing: boolean;
  hasStabilizer: boolean;
  suppressedRef: string | null;
  suppressedColor: string | null;
  onInsert: () => void;
  onRemove: (ref: string) => void;
  onToggleRune: (ref: string, color: string) => void;
}) => {
  return (
    <div
      style={{
        width: '128px',
        height: '128px',
        backgroundImage: `url(${resolveAsset('alchemy_slot.png')})`,
        backgroundSize: '100% 100%',
        backgroundRepeat: 'no-repeat',
        imageRendering: 'pixelated',
        position: 'relative',
        padding: '10px',
        boxSizing: 'border-box',
        filter: 'drop-shadow(0 4px 8px rgba(0, 0, 0, 0.8))',
      }}
    >
      {item ? (
        <>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', zIndex: 2 }}>
            <span
              style={{
                fontSize: '0.85em',
                fontWeight: 'bold',
                color: '#c2a15f',
                lineHeight: '1.1em',
                maxWidth: '82px',
                wordBreak: 'break-word',
                textShadow: '0 1px 2px black',
              }}
            >
              {item.name}
            </span>
            <Button
              icon="times"
              color="danger"
              compact
              disabled={isBrewing}
              onClick={() => onRemove(item.ref)}
              style={{ padding: '1px 5px', fontSize: '9px', backgroundColor: '#6e2727', borderColor: '#4a1717' }}
            />
          </div>

          <div
            style={{
              position: 'absolute',
              top: '50%',
              left: '50%',
              transform: 'translate(-50%, -50%)',
              width: '64px',
              height: '64px',
              pointerEvents: 'none',
              zIndex: 1,
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'center',
              filter: 'drop-shadow(0 2px 5px rgba(0,0,0,0.9))',
            }}
          >
            {item.icon && item.icon_state && (
              <div
                style={{
                  width: '32px',
                  height: '32px',
                  display: 'flex',
                  alignItems: 'center',
                  transform: 'scale(1.8)',
                  transformOrigin: 'center',
                }}
              >
                <DmIcon
                  icon={item.icon}
                  icon_state={item.icon_state}
                  style={{ width: '32px', height: '32px', imageRendering: 'pixelated' }}
                />
              </div>
            )}
          </div>

          <div
            style={{
              position: 'absolute',
              bottom: '-12px',
              left: '8px',
              display: 'flex',
              gap: '4px',
              flexWrap: 'wrap',
              zIndex: 5,
            }}
          >
            {['red', 'green', 'blue', 'rainbow'].map((color) => {
              const count = item.runes[color] || 0;
              if (count <= 0) return null;
              const cfg = RUNE_COLORS[color];
              const isRainbow = color === 'rainbow';
              const isSuppressed = hasStabilizer && suppressedRef === item.ref && suppressedColor === color;
              const isClickable = hasStabilizer && !isRainbow && !isBrewing;

              return (
                <span
                  key={color}
                  onClick={() => {
                    if (isClickable) onToggleRune(item.ref, color);
                  }}
                  title={
                    isClickable
                      ? isSuppressed
                        ? 'Click to re-enable this rune'
                        : 'Click to suppress this rune'
                      : undefined
                  }
                  style={{
                    padding: '2px 5px',
                    borderRadius: '3px',
                    backgroundColor: isSuppressed ? '#1a1a1a' : isClickable ? '#1e1712' : '#120f0c',
                    border: isSuppressed
                      ? '1px solid #4a4a4a'
                      : isClickable
                      ? `1px solid ${cfg.text}`
                      : `1px solid ${cfg.border}`,
                    fontSize: '0.8em',
                    color: isSuppressed ? '#666' : cfg.text,
                    fontWeight: 'bold',
                    textDecoration: isSuppressed ? 'line-through' : 'none',
                    opacity: isSuppressed ? 0.65 : 1,
                    cursor: isClickable ? 'pointer' : 'default',
                    userSelect: 'none',
                    boxShadow: isSuppressed
                      ? 'none'
                      : isClickable
                      ? `0 0 6px ${cfg.border}, 0 2px 5px rgba(0, 0, 0, 0.9)`
                      : '0 2px 5px rgba(0, 0, 0, 0.9)',
                    textShadow: isRainbow ? '0 0 3px #734e78' : '0 1px 2px black',
                  }}
                >
                  {isRainbow ? `★ ${count}` : `${count}${cfg.label[0]}`}
                </span>
              );
            })}
          </div>
        </>
      ) : (
        <div
          onClick={() => {
            if (canInsert && !isBrewing) onInsert();
          }}
          style={{
            width: '100%',
            height: '100%',
            display: 'flex',
            flexDirection: 'column',
            alignItems: 'center',
            justifyContent: 'center',
            cursor: canInsert && !isBrewing ? 'pointer' : 'default',
            userSelect: 'none',
          }}
        >
          <Icon name="plus" size={1.8} color="#554b42" style={{ filter: 'drop-shadow(0 1px 2px black)' }} />
          <Box fontSize="0.75em" color="#6e6255" mt={0.5} style={{ textShadow: '0 1px 2px black' }}>
            Add
          </Box>
        </div>
      )}
    </div>
  );
};

const SingleFlask = ({
  color,
  count,
}: {
  color: 'red' | 'green' | 'blue';
  count: number;
}) => {
  const cfg = RUNE_COLORS[color];

  const getCalibratedFill = (cnt: number) => {
    if (cnt <= 0) return 0;
    return Math.min(82, Math.round((cnt / 6) * 74));
  };

  const fillPercent = getCalibratedFill(count);

  return (
    <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', width: '56px' }}>
      <div
        style={{
          width: '46px',
          height: '125px',
          position: 'relative',
          userSelect: 'none',
        }}
      >
        <div
          style={{
            position: 'absolute',
            top: 0,
            left: 0,
            width: '100%',
            height: '100%',
            WebkitMaskImage: `url(${resolveAsset('alchemy_layer.png')})`,
            WebkitMaskSize: '100% 100%',
            WebkitMaskRepeat: 'no-repeat',
            WebkitMaskPosition: 'center',
            maskImage: `url(${resolveAsset('alchemy_layer.png')})`,
            maskSize: '100% 100%',
            maskRepeat: 'no-repeat',
            maskPosition: 'center',
            display: 'flex',
            alignItems: 'flex-end',
            zIndex: 1,
            pointerEvents: 'none',
          }}
        >
          <div
            style={{
              width: '100%',
              height: `${fillPercent}%`,
              backgroundColor: cfg.border,
              position: 'relative',
              transition: 'height 0.4s ease',
              boxShadow: `inset 4px 0 6px rgba(0,0,0,0.6), inset -4px 0 6px rgba(0,0,0,0.6), inset 0 -6px 8px rgba(0,0,0,0.7), 0 0 6px ${cfg.bg}`,
            }}
          >
            <div
              style={{
                position: 'absolute',
                top: 0,
                bottom: 0,
                left: 0,
                right: 0,
                background:
                  'linear-gradient(to right, rgba(0,0,0,0.55) 0%, transparent 20%, rgba(255,255,255,0.18) 46%, transparent 66%, rgba(0,0,0,0.65) 100%)',
                pointerEvents: 'none',
              }}
            />

            {fillPercent > 0 && (
              <div
                style={{
                  position: 'absolute',
                  top: 0,
                  left: '2px',
                  right: '2px',
                  height: '2px',
                  backgroundColor: 'rgba(215, 215, 215, 0.45)',
                  borderRadius: '50%',
                  pointerEvents: 'none',
                }}
              />
            )}
          </div>
        </div>

        <img
          src={resolveAsset('alchemy_colb.png')}
          style={{
            position: 'absolute',
            top: 0,
            left: 0,
            width: '100%',
            height: '100%',
            imageRendering: 'pixelated',
            pointerEvents: 'none',
            zIndex: 2,
            opacity: 0.85,
          }}
        />
      </div>

      <div style={{ fontWeight: 'bold', fontSize: '1.05em', color: cfg.text, marginTop: '6px' }}>
        {count}
      </div>
      <div style={{ fontSize: '0.7em', color: '#666' }}>
        {cfg.label}
      </div>
    </div>
  );
};

const RuneFlasks = ({ totalRunes }: { totalRunes: Record<string, number> }) => {
  return (
    <Box
      style={{
        padding: '14px 10px',
        backgroundColor: 'rgba(10, 8, 7, 0.9)',
        borderRadius: '6px',
        border: '1px solid #291d12',
      }}
    >
      <Box textAlign="center" color="#6e5d4a" fontSize="0.82em" bold mb={1.5} style={{ letterSpacing: '0.5px' }}>
        HIGH CONCENTRATION ESSENCES
      </Box>

      <div style={{ display: 'flex', justifyContent: 'center', alignItems: 'center', gap: '36px' }}>
        <SingleFlask color="red" count={totalRunes.red || 0} />
        <SingleFlask color="green" count={totalRunes.green || 0} />
        <SingleFlask color="blue" count={totalRunes.blue || 0} />
      </div>
    </Box>
  );
};

const VesselSlot = ({
  num,
  vessel,
  onInsert,
  onRemove,
}: {
  num: string;
  vessel: VesselData | null;
  onInsert: () => void;
  onRemove: () => void;
}) => {
  return (
    <div
      style={{
        width: '128px',
        height: '128px',
        backgroundImage: `url(${resolveAsset('alchemy_slot2.png')})`,
        backgroundSize: '100% 100%',
        backgroundRepeat: 'no-repeat',
        imageRendering: 'pixelated',
        position: 'relative',
        padding: '12px',
        boxSizing: 'border-box',
        filter: 'drop-shadow(0 4px 8px rgba(0, 0, 0, 0.8))',
      }}
    >
      {vessel ? (
        <div style={{ display: 'flex', flexDirection: 'column', justifyContent: 'space-between', height: '100%' }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
            <span style={{ fontWeight: 'bold', color: '#527494', fontSize: '0.75em', textShadow: '0 1px 2px black' }}>
              Vessel {num}
            </span>
            <Button
              icon="times"
              color="danger"
              compact
              onClick={onRemove}
              style={{ padding: '1px 4px', fontSize: '9px', backgroundColor: '#6e2727', borderColor: '#4a1717' }}
            />
          </div>

          <div style={{ textAlign: 'center', margin: 'auto 0' }}>
            <Icon name="flask" size={1.8} color="#527494" />
            <div style={{ fontWeight: 'bold', fontSize: '0.75em', color: '#d0c8b8', overflow: 'hidden', whiteSpace: 'nowrap' }}>
              {vessel.name}
            </div>
            <div style={{ fontSize: '0.7em', color: '#888' }}>
              {vessel.cur} / {vessel.max} oz
            </div>
          </div>

          <div style={{ maxHeight: '22px', overflowY: 'auto', fontSize: '0.65em' }}>
            {vessel.contents.map((c, i) => (
              <div key={i} style={{ color: getReadableColor(c.color) }}>
                • {c.name}: {c.vol} oz
              </div>
            ))}
          </div>
        </div>
      ) : (
        <div
          onClick={onInsert}
          style={{
            width: '100%',
            height: '100%',
            display: 'flex',
            flexDirection: 'column',
            alignItems: 'center',
            justifyContent: 'center',
            cursor: 'pointer',
            userSelect: 'none',
          }}
        >
          <Icon name="plus" size={1.8} color="#554b42" style={{ filter: 'drop-shadow(0 1px 2px black)' }} />
          <Box fontSize="0.72em" color="#6e6255" mt={0.5} style={{ textShadow: '0 1px 2px black' }}>
            Insert Vial {num}
          </Box>
        </div>
      )}
    </div>
  );
};

const CoreItemSlot = ({
  item,
  onInsert,
  onRemove,
}: {
  item: { name: string; icon: string; icon_state: string } | null;
  onInsert: () => void;
  onRemove: () => void;
}) => {
  return (
    <div
      style={{
        width: '128px',
        height: '128px',
        backgroundImage: `url(${resolveAsset('alchemy_slot2.png')})`,
        backgroundSize: '100% 100%',
        backgroundRepeat: 'no-repeat',
        imageRendering: 'pixelated',
        position: 'relative',
        padding: '12px',
        boxSizing: 'border-box',
        filter: 'drop-shadow(0 4px 8px rgba(0, 0, 0, 0.8))',
      }}
    >
      {item ? (
        <div style={{ display: 'flex', flexDirection: 'column', justifyContent: 'space-between', height: '100%' }}>
          <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
            <span style={{ fontWeight: 'bold', color: '#c2a15f', fontSize: '0.75em', textShadow: '0 1px 2px black' }}>
              Core Item
            </span>
            <Button
              icon="times"
              color="danger"
              compact
              onClick={onRemove}
              style={{ padding: '1px 4px', fontSize: '9px', backgroundColor: '#6e2727', borderColor: '#4a1717' }}
            />
          </div>

          <div
            style={{
              position: 'absolute',
              top: '50%',
              left: '50%',
              transform: 'translate(-50%, -50%)',
              width: '64px',
              height: '64px',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'center',
              pointerEvents: 'none',
            }}
          >
            <div style={{ transform: 'scale(1.8)' }}>
              <DmIcon icon={item.icon} icon_state={item.icon_state} style={{ width: '32px', height: '32px', imageRendering: 'pixelated' }} />
            </div>
          </div>

          <div style={{ fontWeight: 'bold', fontSize: '0.75em', color: '#c2a15f', textAlign: 'center', wordBreak: 'break-word', textShadow: '0 1px 2px black' }}>
            {item.name}
          </div>
        </div>
      ) : (
        <div
          onClick={onInsert}
          style={{
            width: '100%',
            height: '100%',
            display: 'flex',
            flexDirection: 'column',
            alignItems: 'center',
            justifyContent: 'center',
            cursor: 'pointer',
            userSelect: 'none',
          }}
        >
          <Icon name="cube" size={1.8} color="#554b42" style={{ filter: 'drop-shadow(0 1px 2px black)' }} />
          <Box fontSize="0.72em" color="#6e6255" mt={0.5} style={{ textShadow: '0 1px 2px black' }}>
            Place Item
          </Box>
        </div>
      )}
    </div>
  );
};

const ResultSlot = ({
  item,
  onTake,
}: {
  item: { name: string; icon: string; icon_state: string } | null;
  onTake: () => void;
}) => {
  return (
    <div
      style={{
        width: '128px',
        height: '128px',
        backgroundImage: `url(${resolveAsset('alchemy_slot2.png')})`,
        backgroundSize: '100% 100%',
        backgroundRepeat: 'no-repeat',
        imageRendering: 'pixelated',
        position: 'relative',
        padding: '12px',
        boxSizing: 'border-box',
        filter: item ? 'drop-shadow(0 0 10px rgba(89, 140, 96, 0.7))' : 'drop-shadow(0 4px 8px rgba(0, 0, 0, 0.8))',
      }}
    >
      {item ? (
        <div style={{ display: 'flex', flexDirection: 'column', justifyContent: 'space-between', height: '100%' }}>
          <span style={{ fontWeight: 'bold', color: '#6fa374', fontSize: '0.75em', textAlign: 'center', textShadow: '0 1px 2px black' }}>
            Result Item
          </span>

          <div
            style={{
              position: 'absolute',
              top: '46%',
              left: '50%',
              transform: 'translate(-50%, -50%)',
              width: '64px',
              height: '64px',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'center',
              pointerEvents: 'none',
            }}
          >
            <div style={{ transform: 'scale(1.8)' }}>
              <DmIcon icon={item.icon} icon_state={item.icon_state} style={{ width: '32px', height: '32px', imageRendering: 'pixelated' }} />
            </div>
          </div>

          <div>
            <div style={{ fontWeight: 'bold', fontSize: '0.75em', color: '#6fa374', textAlign: 'center', wordBreak: 'break-word', textShadow: '0 1px 2px black', marginBottom: '4px' }}>
              {item.name}
            </div>
            <Button
              fluid
              icon="hand-holding"
              onClick={onTake}
              style={{
                fontSize: '0.75em',
                height: '22px',
                backgroundColor: '#305436',
                borderColor: '#47784f',
                color: '#c7dfc9',
              }}
            >
              Take
            </Button>
          </div>
        </div>
      ) : (
        <div
          style={{
            width: '100%',
            height: '100%',
            display: 'flex',
            flexDirection: 'column',
            alignItems: 'center',
            justifyContent: 'center',
            userSelect: 'none',
          }}
        >
          <Icon name="sparkles" size={1.8} color="#443c33" />
          <Box fontSize="0.7em" color="#554b40" mt={0.5}>
            Empty
          </Box>
        </div>
      )}
    </div>
  );
};

const SynthesisRecipeCard = ({
  recipe,
  isMatch,
}: {
  recipe: SynthesisRecipeData;
  isMatch: boolean;
}) => {
  return (
    <div
      style={{
        width: '100%',
        boxSizing: 'border-box',
        padding: '8px 12px',
        backgroundColor: isMatch ? 'rgba(46, 82, 51, 0.22)' : 'rgba(12, 10, 8, 0.75)',
        border: isMatch ? '1px solid #4a7550' : '1px solid #2b2014',
        borderRadius: '4px',
        boxShadow: isMatch ? '0 0 6px rgba(59, 107, 65, 0.25)' : 'none',
        marginBottom: '8px',
        flexShrink: 0,
      }}
    >
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '4px', gap: '6px', flexWrap: 'wrap' }}>
        <span style={{ fontWeight: 'bold', color: isMatch ? '#6fa374' : '#c2a15f', fontSize: '0.92em' }}>
          {recipe.name}
        </span>
        <span style={{ fontSize: '0.72em', color: recipe.skill_met ? '#666' : '#8a3333' }}>
          {recipe.skill}
        </span>
      </div>

      {Boolean(recipe.desc) && (
        <div style={{ fontSize: '0.76em', color: '#8a8275', marginBottom: '6px', lineHeight: '1.25em' }}>
          {recipe.desc}
        </div>
      )}

      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-end', gap: '6px', flexWrap: 'wrap' }}>
        <div style={{ display: 'flex', gap: '5px', flexWrap: 'wrap', flex: '1 1 auto' }}>
          {Boolean(recipe.req_item) && (
            <span
              style={{
                padding: '2px 6px',
                borderRadius: '2px',
                backgroundColor: 'rgba(194, 161, 95, 0.12)',
                border: '1px solid #6b5632',
                color: '#c2a15f',
                fontSize: '0.74em',
                fontWeight: 'bold',
                display: 'inline-flex',
                alignItems: 'center',
                gap: '4px',
              }}
            >
              <Icon name="cube" size={0.85} />
              {recipe.req_item}
            </span>
          )}

          {recipe.req_v1.map((r, idx) => (
            <span
              key={`v1-${idx}`}
              style={{
                padding: '2px 6px',
                borderRadius: '2px',
                backgroundColor: 'rgba(20, 26, 33, 0.85)',
                border: '1px solid #344f6e',
                color: '#cfd6de',
                fontSize: '0.74em',
                fontWeight: 'bold',
                display: 'inline-flex',
                alignItems: 'center',
                gap: '4px',
              }}
            >
              <Icon name="flask" size={0.85} color={getReadableColor(r.color)} />
              {r.vol} oz {r.name}
            </span>
          ))}

          {recipe.req_v2.map((r, idx) => (
            <span
              key={`v2-${idx}`}
              style={{
                padding: '2px 6px',
                borderRadius: '2px',
                backgroundColor: 'rgba(20, 26, 33, 0.85)',
                border: '1px solid #344f6e',
                color: '#cfd6de',
                fontSize: '0.74em',
                fontWeight: 'bold',
                display: 'inline-flex',
                alignItems: 'center',
                gap: '4px',
              }}
            >
              <Icon name="flask" size={0.85} color={getReadableColor(r.color)} />
              {r.vol} oz {r.name}
            </span>
          ))}
        </div>

        <div style={{ display: 'flex', gap: '4px', flexWrap: 'wrap', flexShrink: 0 }}>
          {Boolean(recipe.result_item) && (
            <span
              style={{
                padding: '2px 6px',
                borderRadius: '2px',
                backgroundColor: 'rgba(48, 84, 54, 0.28)',
                border: '1px solid #47784f',
                color: '#7ec487',
                fontSize: '0.72em',
                fontWeight: 'bold',
                display: 'inline-flex',
                alignItems: 'center',
                gap: '4px',
              }}
            >
              <Icon name="arrow-right" size={0.8} />
              {recipe.result_item}
            </span>
          )}

          {recipe.result_reagents.map((r, idx) => (
            <span
              key={`res-${idx}`}
              style={{
                padding: '2px 6px',
                borderRadius: '2px',
                backgroundColor: 'rgba(48, 84, 54, 0.28)',
                border: '1px solid #47784f',
                color: '#7ec487',
                fontSize: '0.72em',
                fontWeight: 'bold',
                display: 'inline-flex',
                alignItems: 'center',
                gap: '4px',
              }}
            >
              <Icon name="arrow-right" size={0.8} />
              {r.vol} oz {r.name}
            </span>
          ))}
        </div>
      </div>
    </div>
  );
};

const SynthesisView = () => {
  const { act, data } = useBackend<Data>();
  const [synthSearch, setSynthSearch] = useState('');

  const filteredSynthRecipes = (data.synth_recipes || []).filter((r) =>
    r.name.toLowerCase().includes(synthSearch.toLowerCase())
  );

  return (
    <div style={{ display: 'flex', width: '100%', height: '100%', gap: '10px' }}>
      <div style={{ flex: '1 1 auto', height: '100%', minWidth: '450px', minHeight: 0 }}>
        <Section title="Alchemical Synthesis & Infusion" fill style={{ backgroundColor: '#130f0c', border: '1px solid #38291a' }}>
          <div style={{ display: 'flex', flexDirection: 'column', height: '100%', justifyContent: 'space-between' }}>
            <Box textAlign="center" color="#9c8052" fontSize="0.92em" bold mb={1}>
              COMBINE MATTER AND DISTILLED ELIXIRS
            </Box>

            <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', width: '100%', margin: 'auto 0' }}>
              <div style={{ display: 'flex', justifyContent: 'center', alignItems: 'center', gap: '16px', width: '100%' }}>
                <VesselSlot
                  num="1"
                  vessel={data.synth_vessel_1}
                  onInsert={() => act('insert_synth_vessel', { slot: '1' })}
                  onRemove={() => act('remove_synth_vessel', { slot: '1' })}
                />

                <CoreItemSlot
                  item={data.synth_item}
                  onInsert={() => act('insert_synth_item')}
                  onRemove={() => act('remove_synth_item')}
                />

                <VesselSlot
                  num="2"
                  vessel={data.synth_vessel_2}
                  onInsert={() => act('insert_synth_vessel', { slot: '2' })}
                  onRemove={() => act('remove_synth_vessel', { slot: '2' })}
                />
              </div>

              <div style={{ margin: '14px 0' }}>
                <Icon name="chevron-down" size={2} color="#856b45" style={{ filter: 'drop-shadow(0 0 4px #856b45)' }} />
              </div>

              <div style={{ display: 'flex', justifyContent: 'center', alignItems: 'center', width: '100%' }}>
                <ResultSlot item={data.synth_result} onTake={() => act('take_synth_result')} />
              </div>
            </div>

            <Box p={1.5} style={{ backgroundColor: 'rgba(0,0,0,0.5)', borderRadius: '4px', border: '1px solid #2e2217' }}>
              {data.matched_synth_recipe ? (
                <Box textAlign="center">
                  <Box bold fontSize="1.05em" color="#598c60" mb={0.2}>
                    Synthesis Discovered: {data.matched_synth_recipe}
                  </Box>
                  <Box fontSize="0.8em" color="#999">
                    {data.matched_synth_desc}
                  </Box>
                </Box>
              ) : (
                <Box textAlign="center" color="#777" italic fontSize="0.85em">
                  Place matching components to discover a synthesis reaction...
                </Box>
              )}

              <Button
                fluid
                mt={1}
                disabled={!data.matched_synth_recipe || !!data.synth_result}
                onClick={() => act('do_synthesis')}
                style={{
                  height: '40px',
                  fontSize: '1.05em',
                  fontWeight: 'bold',
                  backgroundColor: data.matched_synth_recipe && !data.synth_result ? '#305436' : '#2b231b',
                  borderColor: data.matched_synth_recipe && !data.synth_result ? '#47784f' : '#453526',
                  color: data.matched_synth_recipe && !data.synth_result ? '#c7dfc9' : '#574e44',
                }}
              >
                {data.synth_result ? 'Take result item first.' : 'Synthesize Transmutation'}
              </Button>
            </Box>
          </div>
        </Section>
      </div>

      <div style={{ flex: '0 0 30%', minWidth: '300px', height: '100%', minHeight: 0, overflow: 'hidden' }}>
        <Section
          title="Synthesis Folio"
          fill
          style={{ backgroundColor: 'rgba(19, 15, 12, 0.85)', border: '1px solid #38291a' }}
        >
          <div style={{ display: 'flex', flexDirection: 'column', width: '100%' }}>
            <div style={{ marginBottom: '10px', flexShrink: 0 }}>
              <Input
                fluid
                placeholder="Search synthesis recipes..."
                value={synthSearch}
                onChange={(val: string) => setSynthSearch(val)}
              />
            </div>

            <div
              className="alchemy-scroll-area"
              style={{
                height: 'calc(100vh - 190px)',
                overflowY: 'scroll',
                overflowX: 'hidden',
                display: 'flex',
                flexDirection: 'column',
                paddingRight: '6px',
                boxSizing: 'border-box',
              }}
            >
              {filteredSynthRecipes.map((r, i) => (
                <SynthesisRecipeCard
                  key={i}
                  recipe={r}
                  isMatch={data.matched_synth_recipe === r.name}
                />
              ))}
            </div>
          </div>
        </Section>
      </div>
    </div>
  );
};

const RecipeCard = ({ recipe, isMatch }: { recipe: RecipeData; isMatch: boolean }) => {
  const displayColor = getReadableColor(recipe.base_color);

  return (
    <div
      style={{
        width: '100%',
        boxSizing: 'border-box',
        padding: '8px 12px',
        backgroundColor: isMatch ? 'rgba(46, 82, 51, 0.22)' : 'rgba(12, 10, 8, 0.75)',
        border: isMatch ? '1px solid #4a7550' : '1px solid #2b2014',
        borderRadius: '4px',
        boxShadow: isMatch ? '0 0 6px rgba(59, 107, 65, 0.25)' : 'none',
        marginBottom: '8px',
        flexShrink: 0,
      }}
    >
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: '6px', gap: '6px', flexWrap: 'wrap' }}>
        <span style={{ fontWeight: 'bold', color: isMatch ? '#6fa374' : '#c2a15f', fontSize: '0.92em' }}>
          {recipe.name}
        </span>
        <div>
          {Boolean(recipe.high_tier) && (
            <span style={{ color: '#ad722f', fontSize: '0.7em', fontWeight: 'bold', marginRight: '6px' }}>
              ★ Lab Only
            </span>
          )}
          <span style={{ fontSize: '0.72em', color: recipe.skill_met ? '#666' : '#8a3333' }}>
            {recipe.skill}
          </span>
        </div>
      </div>

      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', gap: '6px', flexWrap: 'wrap' }}>
        <div style={{ display: 'flex', gap: '5px', flexWrap: 'wrap' }}>
          {['red', 'green', 'blue'].map((color) => {
            const amt = recipe.runes[color];
            if (!amt) return null;
            const cfg = RUNE_COLORS[color];
            return (
              <span
                key={color}
                style={{
                  padding: '2px 5px',
                  borderRadius: '2px',
                  backgroundColor: cfg.bg,
                  border: `1px solid ${cfg.border}`,
                  color: cfg.text,
                  fontSize: '0.75em',
                  fontWeight: 'bold',
                }}
              >
                {amt} {cfg.label}
              </span>
            );
          })}

          {Boolean(recipe.requires_rainbow) && (
            <span
              style={{
                padding: '2px 5px',
                borderRadius: '2px',
                background: 'linear-gradient(135deg, rgba(82,34,34,0.35), rgba(34,61,38,0.35), rgba(35,51,77,0.35))',
                border: '1px solid #734e78',
                color: '#b094b5',
                fontSize: '0.75em',
                fontWeight: 'bold',
              }}
            >
              + ★ Rainbow
            </span>
          )}
        </div>

        <span
          style={{
            padding: '2px 5px',
            borderRadius: '2px',
            backgroundColor: 'rgba(18, 16, 14, 0.75)',
            border: `1px solid ${displayColor}`,
            color: displayColor,
            fontSize: '0.72em',
            fontWeight: 'bold',
            display: 'flex',
            alignItems: 'center',
            gap: '4px',
          }}
        >
          <Icon name={recipe.base_icon} size={0.85} />
          {recipe.base_need} oz {recipe.base_name}
        </span>
      </div>
    </div>
  );
};

export const AlchemyWorkbench = () => {
  const { act, data } = useBackend<Data>();
  const [tab, setTab] = useState<'distill' | 'synth'>('distill');
  const [recipeSearch, setRecipeSearch] = useState('');

  const ingredients = data.ingredients || [];
  const totalRunes = data.total_runes || { red: 0, green: 0, blue: 0, rainbow: 0 };
  const hasBase = (data.base_amount || 0) >= (data.base_need || 60) && data.base_type !== 'none';
  const isBaseCorrect = data.matched_recipe && data.matched_base === data.base_type;
  const hasStabilizer = Boolean(data.stabilizer);
  const isReadyToBrew = ingredients.length >= 1 && hasBase && data.on && data.brewing === 0;

  const filteredRecipes = (data.recipes || []).filter((r) =>
    r.name.toLowerCase().includes(recipeSearch.toLowerCase())
  );

  return (
    <Window title="Great Alchemical Laboratory" width={1024} height={720}>
      <Window.Content>
        <style>
          {`
            .alchemy-scroll-area {
              scrollbar-width: thin !important;
              scrollbar-color: #57412b #100d0a !important;
            }
            .alchemy-scroll-area::-webkit-scrollbar {
              width: 8px !important;
              display: block !important;
            }
            .alchemy-scroll-area::-webkit-scrollbar-track {
              background: #100d0a !important;
              border-radius: 2px !important;
            }
            .alchemy-scroll-area::-webkit-scrollbar-thumb {
              background: #473523 !important;
              border-radius: 2px !important;
              border: 1px solid #634b33 !important;
            }
            .alchemy-scroll-area::-webkit-scrollbar-thumb:hover {
              background: #634b33 !important;
            }
          `}
        </style>

        <Stack vertical fill>
          <Stack.Item mb={1}>
            <Tabs>
              <Tabs.Tab selected={tab === 'distill'} onClick={() => setTab('distill')} icon="flask">
                Distillation
              </Tabs.Tab>
              <Tabs.Tab selected={tab === 'synth'} onClick={() => setTab('synth')} icon="atom">
                Synthesis & Infusion
              </Tabs.Tab>
            </Tabs>
          </Stack.Item>

          <Stack.Item grow style={{ minHeight: 0, overflow: 'hidden' }}>
            {tab === 'synth' ? (
              <SynthesisView />
            ) : (
              <div style={{ display: 'flex', width: '100%', height: '100%', gap: '10px' }}>
                <div style={{ flex: '1 1 auto', height: '100%', minWidth: '450px', minHeight: 0 }}>
                  <Section
                    title="Grand Distillation Workstation"
                    fill
                    style={{ backgroundColor: '#130f0c', border: '1px solid #38291a' }}
                    buttons={
                      <Button
                        icon="fire"
                        color={data.on ? 'danger' : 'default'}
                        onClick={() => act('toggle_fire')}
                        style={{
                          backgroundColor: data.on ? '#6e2727' : '#2b231b',
                          borderColor: data.on ? '#8f3333' : '#453526',
                        }}
                      >
                        {data.on ? 'Fire: Burning' : 'Fire: Extinguished'}
                      </Button>
                    }
                  >
                    <Stack vertical fill justify="space-between">
                      <Stack.Item mb={1}>
                        <LiquidBaseStatus
                          baseType={data.base_type}
                          baseName={data.base_name}
                          baseColor={data.base_color}
                          baseIcon={data.base_icon}
                          baseAmount={data.base_amount}
                          baseNeed={data.base_need}
                          brewing={data.brewing}
                        />
                      </Stack.Item>

                      <Stack.Item mb={1}>
                        <div
                          style={{
                            position: 'relative',
                            padding: '36px 10px 24px 10px',
                            backgroundColor: 'rgba(10, 8, 6, 0.75)',
                            borderRadius: '6px',
                            border: '1px solid #291d12',
                            minHeight: '185px',
                            display: 'flex',
                            flexDirection: 'column',
                            justifyContent: 'space-between',
                          }}
                        >
                          <img
                            src={resolveAsset('alchemy_couldron.png')}
                            style={{
                              position: 'absolute',
                              top: '55%',
                              left: '50%',
                              transform: 'translate(-50%, -50%)',
                              width: '420px',
                              height: '250px',
                              objectFit: 'contain',
                              opacity: 0.28,
                              imageRendering: 'pixelated',
                              pointerEvents: 'none',
                              zIndex: 0,
                            }}
                          />

                          <StabilizerSlot
                            stabilizer={data.stabilizer}
                            canInsert={data.user_has_stabilizer_in_hand}
                            isBrewing={data.brewing > 0}
                            onInsert={() => act('insert_stabilizer')}
                            onRemove={() => act('remove_stabilizer')}
                          />

                          <Box
                            bold
                            color="#9c8052"
                            mb={1}
                            fontSize="0.92em"
                            textAlign="center"
                            style={{ position: 'relative', zIndex: 1, textShadow: '0 1px 3px black' }}
                          >
                            Laboratory Reaction Chamber
                          </Box>

                          <div
                            style={{
                              display: 'flex',
                              justifyContent: 'center',
                              gap: '16px',
                              position: 'relative',
                              zIndex: 1,
                            }}
                          >
                            {[0, 1, 2].map((index) => (
                              <WorkbenchSlot
                                key={index}
                                item={ingredients[index]}
                                canInsert={data.user_has_ingredient_in_hand}
                                isBrewing={data.brewing > 0}
                                hasStabilizer={hasStabilizer}
                                suppressedRef={data.suppressed_ref}
                                suppressedColor={data.suppressed_color}
                                onInsert={() => act('insert_item')}
                                onRemove={(ref) => act('remove_item', { ref })}
                                onToggleRune={(ref, color) => act('toggle_suppress_rune', { ref, color })}
                              />
                            ))}
                          </div>
                        </div>
                      </Stack.Item>

                      <Stack.Item mb={1}>
                        <RuneFlasks totalRunes={totalRunes} />
                      </Stack.Item>

                      <Stack.Item>
                        {data.matched_recipe && isBaseCorrect && (
                          <Box textAlign="center" mb={1} bold color="#598c60">
                            Grand Formula Identified: {data.matched_recipe}
                          </Box>
                        )}

                        {data.matched_recipe && !isBaseCorrect && (
                          <Box textAlign="center" mb={1} bold color="#8f3333">
                            Wrong Base. Needs {data.matched_base_name || 'Unknown'} (currently has {data.base_name})
                          </Box>
                        )}

                        {!data.matched_recipe && ingredients.length >= 1 && (
                          <Box textAlign="center" mb={1} color="#946538" fontSize="0.85em">
                            Unknown Formula (Essences might fail to meld)
                          </Box>
                        )}

                        {!hasBase && (
                          <Box textAlign="center" mb={0.5} color="#8f3333" fontSize="0.85em" bold>
                            Needs at least {data.base_need} oz of {data.matched_base_name || 'liquid base'}.
                          </Box>
                        )}

                        <Button
                          fluid
                          disabled={!isReadyToBrew}
                          onClick={() => act('brew')}
                          style={{
                            height: '42px',
                            fontSize: '1.05em',
                            fontWeight: 'bold',
                            backgroundColor: data.matched_recipe && isBaseCorrect ? '#305436' : '#2b231b',
                            borderColor: data.matched_recipe && isBaseCorrect ? '#47784f' : '#453526',
                            color: isReadyToBrew ? '#c7dfc9' : '#574e44',
                          }}
                        >
                          {data.brewing > 0 ? `Boiling (${data.brewing}/3)...` : 'Transmute Grand Potion'}
                        </Button>
                      </Stack.Item>
                    </Stack>
                  </Section>
                </div>

                <div style={{ flex: '0 0 30%', minWidth: '300px', height: '100%', minHeight: 0, overflow: 'hidden' }}>
                  <Section
                    title="Alchemist Folio"
                    fill
                    style={{ backgroundColor: 'rgba(19, 15, 12, 0.85)', border: '1px solid #38291a' }}
                  >
                    <div style={{ display: 'flex', flexDirection: 'column', width: '100%' }}>
                      <div style={{ marginBottom: '10px', flexShrink: 0 }}>
                        <Input
                          fluid
                          placeholder="Search recipes..."
                          value={recipeSearch}
                          onChange={(val: string) => setRecipeSearch(val)}
                        />
                      </div>

                      <div
                        className="alchemy-scroll-area"
                        style={{
                          height: 'calc(100vh - 190px)',
                          overflowY: 'scroll',
                          overflowX: 'hidden',
                          display: 'flex',
                          flexDirection: 'column',
                          paddingRight: '6px',
                          boxSizing: 'border-box',
                        }}
                      >
                        {filteredRecipes.map((r, i) => (
                          <RecipeCard
                            key={i}
                            recipe={r}
                            isMatch={data.matched_recipe === r.name && data.base_type === r.base}
                          />
                        ))}
                      </div>
                    </div>
                  </Section>
                </div>
              </div>
            )}
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};
