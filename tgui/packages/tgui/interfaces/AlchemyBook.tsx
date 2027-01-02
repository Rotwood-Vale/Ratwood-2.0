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

type BookIngredient = {
  name: string;
  icon: string;
  icon_state: string;
  runes: Record<string, number>;
};

type WikiIngredient = {
  name: string;
  icon: string;
  icon_state: string;
  tier: 'easy' | 'medium' | 'complex';
  runes: Record<string, number>;
};

type BookRecipe = {
  name: string;
  skill: string;
  skill_met: boolean;
  base: string;
  base_name?: string;
  base_color?: string;
  base_icon?: string;
  base_amount: number;
  high_tier: boolean;
  requires_rainbow: boolean;
  potion_color: string;
  req_runes: Record<string, number>;
  ingredients: BookIngredient[];
};

type Data = {
  recipes: BookRecipe[];
  ingredients_wiki: WikiIngredient[];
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
};

const BASE_INFO: Record<string, { label: string; color: string; icon: string }> = {
  water: { label: 'Water', color: '#527494', icon: 'tint' },
  wine: { label: 'Wine', color: '#6b2222', icon: 'wine-glass-alt' },
  milk: { label: 'Milk', color: '#a8a499', icon: 'mug-hot' },
};

const TIER_INFO: Record<string, { label: string; color: string; border: string }> = {
  easy: { label: 'Tier I', color: '#8f8778', border: '#4a3d2d' },
  medium: { label: 'Tier II', color: '#c2a15f', border: '#755c2e' },
  complex: { label: 'Tier III', color: '#c79cd1', border: '#734e78' },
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

const BookIngredientCard = ({
  item,
  tier,
  fullWidth,
}: {
  item: BookIngredient;
  tier?: 'easy' | 'medium' | 'complex';
  fullWidth?: boolean;
}) => {
  const tierCfg = tier ? TIER_INFO[tier] : null;

  return (
    <div
      style={{
        display: 'flex',
        flexDirection: 'column',
        alignItems: 'center',
        justifyContent: 'space-between',
        width: fullWidth ? '100%' : '96px',
        padding: '6px',
        backgroundColor: 'rgba(10, 8, 6, 0.8)',
        border: '1px solid #38291a',
        borderRadius: '4px',
        boxSizing: 'border-box',
      }}
    >
      {Boolean(tierCfg) && tierCfg && (
        <div
          style={{
            width: '100%',
            display: 'flex',
            justifyContent: 'flex-end',
            marginBottom: '2px',
          }}
        >
          <span
            style={{
              padding: '1px 4px',
              borderRadius: '2px',
              border: `1px solid ${tierCfg.border}`,
              color: tierCfg.color,
              fontSize: '0.66em',
              fontWeight: 'bold',
            }}
          >
            {tierCfg.label}
          </span>
        </div>
      )}

      <div
        style={{
          width: '58px',
          height: '58px',
          backgroundImage: `url(${resolveAsset('alchemy_slot.png')})`,
          backgroundSize: '100% 100%',
          backgroundRepeat: 'no-repeat',
          imageRendering: 'pixelated',
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'center',
          marginBottom: '5px',
          filter: 'drop-shadow(0 2px 4px rgba(0, 0, 0, 0.85))',
        }}
      >
        {Boolean(item.icon && item.icon_state) && (
          <div
            style={{
              width: '32px',
              height: '32px',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'center',
              transform: 'scale(1.4)',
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
          fontSize: '0.76em',
          fontWeight: 'bold',
          color: '#c2a15f',
          textAlign: 'center',
          lineHeight: '1.15em',
          minHeight: '22px',
          wordBreak: 'break-word',
          marginBottom: '4px',
        }}
      >
        {item.name}
      </div>

      <div style={{ display: 'flex', gap: '3px', flexWrap: 'wrap', justifyContent: 'center' }}>
        {['red', 'green', 'blue'].map((color) => {
          const count = item.runes[color] || 0;
          if (count <= 0) return null;
          const cfg = RUNE_COLORS[color];
          return (
            <span
              key={color}
              style={{
                padding: '1px 4px',
                borderRadius: '2px',
                backgroundColor: cfg.bg,
                border: `1px solid ${cfg.border}`,
                color: cfg.text,
                fontSize: '0.72em',
                fontWeight: 'bold',
              }}
            >
              {count}{cfg.label[0]}
            </span>
          );
        })}
      </div>
    </div>
  );
};

const RainbowWildcardCard = () => {
  return (
    <div
      style={{
        display: 'flex',
        flexDirection: 'column',
        alignItems: 'center',
        justifyContent: 'center',
        width: '96px',
        padding: '6px',
        background: 'linear-gradient(135deg, rgba(82,34,34,0.25), rgba(34,61,38,0.25), rgba(35,51,77,0.25))',
        border: '1px solid #734e78',
        borderRadius: '4px',
        boxSizing: 'border-box',
      }}
    >
      <div
        style={{
          width: '58px',
          height: '58px',
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'center',
          marginBottom: '5px',
        }}
      >
        <Icon name="star" size={2} color="#c79cd1" style={{ filter: 'drop-shadow(0 0 6px #9e5eb0)' }} />
      </div>

      <div
        style={{
          fontSize: '0.74em',
          fontWeight: 'bold',
          color: '#d7b4e0',
          textAlign: 'center',
          lineHeight: '1.15em',
          marginBottom: '4px',
        }}
      >
        Any Rainbow Item
      </div>

      <span
        style={{
          padding: '1px 5px',
          borderRadius: '2px',
          backgroundColor: 'rgba(115, 78, 120, 0.3)',
          border: '1px solid #734e78',
          color: '#d7b4e0',
          fontSize: '0.7em',
          fontWeight: 'bold',
        }}
      >
        ★ Rank I-III
      </span>
    </div>
  );
};

const BookRecipeEntry = ({ recipe }: { recipe: BookRecipe }) => {
  const fallbackBase = BASE_INFO[recipe.base];
  const baseLabel = recipe.base_name || fallbackBase?.label || recipe.base;
  const baseColor = getReadableColor(recipe.base_color || fallbackBase?.color || '#527494');
  const baseIcon = recipe.base_icon || fallbackBase?.icon || 'flask';
  const potionColor = getReadableColor(recipe.potion_color || '#527494');
  const hasSolution = recipe.ingredients && recipe.ingredients.length > 0;

  return (
    <div
      style={{
        width: '100%',
        boxSizing: 'border-box',
        padding: '10px 14px',
        backgroundColor: 'rgba(14, 11, 9, 0.88)',
        border: '1px solid #362719',
        borderRadius: '5px',
        marginBottom: '10px',
        flexShrink: 0,
      }}
    >
      <div
        style={{
          display: 'flex',
          justifyContent: 'space-between',
          alignItems: 'center',
          marginBottom: '10px',
          paddingBottom: '6px',
          borderBottom: '1px solid #261b12',
          gap: '8px',
          flexWrap: 'wrap',
        }}
      >
        <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
          <Icon name="flask" size={1.1} color={potionColor} />
          <span style={{ fontWeight: 'bold', color: '#d4b475', fontSize: '1.05em' }}>
            {recipe.name}
          </span>
          {Boolean(recipe.high_tier) && (
            <span
              style={{
                padding: '1px 5px',
                borderRadius: '2px',
                backgroundColor: 'rgba(173, 114, 47, 0.15)',
                border: '1px solid #7a5021',
                color: '#c98638',
                fontSize: '0.72em',
                fontWeight: 'bold',
              }}
            >
              ★ Lab Only
            </span>
          )}
        </div>

        <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
          <span
            style={{
              padding: '2px 7px',
              borderRadius: '3px',
              backgroundColor: 'rgba(18, 16, 14, 0.75)',
              border: `1px solid ${baseColor}`,
              color: baseColor,
              fontSize: '0.78em',
              fontWeight: 'bold',
              display: 'inline-flex',
              alignItems: 'center',
              gap: '4px',
            }}
          >
            <Icon name={baseIcon} size={0.85} />
            {recipe.base_amount || 60} oz {baseLabel}
          </span>

          <span
            style={{
              fontSize: '0.78em',
              fontWeight: 'bold',
              color: recipe.skill_met ? '#598c60' : '#9c3a3a',
            }}
          >
            {recipe.skill}
          </span>
        </div>
      </div>

      {hasSolution ? (
        <div style={{ display: 'flex', alignItems: 'center', gap: '8px', flexWrap: 'wrap' }}>
          {recipe.ingredients.map((item, idx) => (
            <div key={idx} style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
              {idx > 0 && <Icon name="plus" size={1} color="#6e5d4a" />}
              <BookIngredientCard item={item} />
            </div>
          ))}

          {Boolean(recipe.requires_rainbow) && (
            <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
              <Icon name="plus" size={1} color="#734e78" />
              <RainbowWildcardCard />
            </div>
          )}

          <div style={{ marginLeft: 'auto', display: 'flex', flexDirection: 'column', alignItems: 'flex-end', gap: '4px', paddingLeft: '8px' }}>
            <Box fontSize="0.72em" color="#786b5c">
              Total Runes:
            </Box>
            <div style={{ display: 'flex', gap: '4px', flexWrap: 'wrap', justifyContent: 'flex-end' }}>
              {['red', 'green', 'blue'].map((color) => {
                const amt = recipe.req_runes[color] || 0;
                if (amt <= 0) return null;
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
            </div>
          </div>
        </div>
      ) : (
        <Box p={1} style={{ backgroundColor: 'rgba(0,0,0,0.35)', borderRadius: '4px', border: '1px dashed #3d2c1e' }}>
          <Box fontSize="0.82em" color="#946538" mb={0.5}>
            No exact match found from current round rolls — combine any ingredients totaling:
          </Box>
          <div style={{ display: 'flex', gap: '5px', flexWrap: 'wrap' }}>
            {['red', 'green', 'blue'].map((color) => {
              const amt = recipe.req_runes[color] || 0;
              if (amt <= 0) return null;
              const cfg = RUNE_COLORS[color];
              return (
                <span
                  key={color}
                  style={{
                    padding: '2px 6px',
                    borderRadius: '2px',
                    backgroundColor: cfg.bg,
                    border: `1px solid ${cfg.border}`,
                    color: cfg.text,
                    fontSize: '0.78em',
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
                  padding: '2px 6px',
                  borderRadius: '2px',
                  border: '1px solid #734e78',
                  color: '#d7b4e0',
                  fontSize: '0.78em',
                  fontWeight: 'bold',
                }}
              >
                + ★ Rainbow Rune
              </span>
            )}
          </div>
        </Box>
      )}
    </div>
  );
};

export const AlchemyBook = () => {
  const { data } = useBackend<Data>();
  const [tab, setTab] = useState<'recipes' | 'wiki'>('recipes');
  const [search, setSearch] = useState('');
  const [recipeFilter, setRecipeFilter] = useState<'all' | 'cauldron' | 'lab' | 'mythic'>('all');
  const [wikiSearch, setWikiSearch] = useState('');
  const [colorFilter, setColorFilter] = useState<'all' | 'red' | 'green' | 'blue'>('all');
  const [tierFilter, setTierFilter] = useState<'all' | 'easy' | 'medium' | 'complex'>('all');

  const filteredRecipes = (data.recipes || []).filter((recipe) => {
    if (recipeFilter === 'cauldron' && recipe.high_tier) return false;
    if (recipeFilter === 'lab' && (!recipe.high_tier || recipe.requires_rainbow)) return false;
    if (recipeFilter === 'mythic' && !recipe.requires_rainbow) return false;
    return recipe.name.toLowerCase().includes(search.toLowerCase());
  });

  const filteredWiki = (data.ingredients_wiki || [])
    .filter((item) => {
      if (tierFilter !== 'all' && item.tier !== tierFilter) return false;
      if (colorFilter !== 'all' && (item.runes[colorFilter] || 0) <= 0) return false;
      return item.name.toLowerCase().includes(wikiSearch.toLowerCase());
    })
    .sort((a, b) => {
      if (colorFilter !== 'all') {
        const diff = (b.runes[colorFilter] || 0) - (a.runes[colorFilter] || 0);
        if (diff !== 0) return diff;
      }
      return a.name.localeCompare(b.name);
    });

  return (
    <Window title="Alchemist's Compendium" width={860} height={680}>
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
              <Tabs.Tab selected={tab === 'recipes'} onClick={() => setTab('recipes')} icon="book">
                Potion Formulas
              </Tabs.Tab>
              <Tabs.Tab selected={tab === 'wiki'} onClick={() => setTab('wiki')} icon="list">
                Ingredients Wiki
              </Tabs.Tab>
            </Tabs>
          </Stack.Item>

          <Stack.Item grow style={{ minHeight: 0, overflow: 'hidden' }}>
            {tab === 'recipes' ? (
              <Section
                title="Recorded Round Formulas"
                fill
                style={{ backgroundColor: '#130f0c', border: '1px solid #38291a' }}
              >
                <div style={{ display: 'flex', flexDirection: 'column', width: '100%' }}>
                  <div style={{ display: 'flex', gap: '8px', alignItems: 'center', flexWrap: 'wrap', marginBottom: '10px' }}>
                    <div style={{ flex: '1 1 220px' }}>
                      <Input
                        fluid
                        placeholder="Search potion recipes..."
                        value={search}
                        onChange={(val: string) => setSearch(val)}
                      />
                    </div>

                    <div style={{ display: 'flex', gap: '4px' }}>
                      <Button selected={recipeFilter === 'all'} onClick={() => setRecipeFilter('all')}>
                        All
                      </Button>
                      <Button selected={recipeFilter === 'cauldron'} onClick={() => setRecipeFilter('cauldron')}>
                        Cauldron
                      </Button>
                      <Button selected={recipeFilter === 'lab'} onClick={() => setRecipeFilter('lab')}>
                        Grand Lab
                      </Button>
                      <Button selected={recipeFilter === 'mythic'} onClick={() => setRecipeFilter('mythic')}>
                        Mythic
                      </Button>
                    </div>
                  </div>

                  <div
                    className="alchemy-scroll-area"
                    style={{
                      height: 'calc(100vh - 195px)',
                      overflowY: 'scroll',
                      overflowX: 'hidden',
                      display: 'flex',
                      flexDirection: 'column',
                      paddingRight: '6px',
                      boxSizing: 'border-box',
                    }}
                  >
                    {filteredRecipes.length > 0 ? (
                      filteredRecipes.map((recipe, idx) => (
                        <BookRecipeEntry key={idx} recipe={recipe} />
                      ))
                    ) : (
                      <Box textAlign="center" color="#666" mt={4} italic>
                        No matching recipes found in the compendium.
                      </Box>
                    )}
                  </div>
                </div>
              </Section>
            ) : (
              <Section
                title={`Ingredients & Runes Encyclopedia (${filteredWiki.length})`}
                fill
                style={{ backgroundColor: '#130f0c', border: '1px solid #38291a' }}
              >
                <div style={{ display: 'flex', flexDirection: 'column', width: '100%' }}>
                  <div style={{ display: 'flex', gap: '8px', alignItems: 'center', flexWrap: 'wrap', marginBottom: '10px' }}>
                    <div style={{ flex: '1 1 180px' }}>
                      <Input
                        fluid
                        placeholder="Search ingredients..."
                        value={wikiSearch}
                        onChange={(val: string) => setWikiSearch(val)}
                      />
                    </div>

                    <div style={{ display: 'flex', gap: '4px' }}>
                      <Button selected={colorFilter === 'all'} onClick={() => setColorFilter('all')}>
                        All Runes
                      </Button>
                      <Button
                        selected={colorFilter === 'red'}
                        onClick={() => setColorFilter('red')}
                        style={colorFilter === 'red' ? { borderColor: '#7a2525', color: '#b84d4d' } : undefined}
                      >
                        Red
                      </Button>
                      <Button
                        selected={colorFilter === 'green'}
                        onClick={() => setColorFilter('green')}
                        style={colorFilter === 'green' ? { borderColor: '#3b5e3f', color: '#629968' } : undefined}
                      >
                        Green
                      </Button>
                      <Button
                        selected={colorFilter === 'blue'}
                        onClick={() => setColorFilter('blue')}
                        style={colorFilter === 'blue' ? { borderColor: '#344f6e', color: '#597c9e' } : undefined}
                      >
                        Blue
                      </Button>
                    </div>

                    <div style={{ display: 'flex', gap: '4px' }}>
                      <Button selected={tierFilter === 'all'} onClick={() => setTierFilter('all')}>
                        All Tiers
                      </Button>
                      <Button selected={tierFilter === 'easy'} onClick={() => setTierFilter('easy')}>
                        T1
                      </Button>
                      <Button selected={tierFilter === 'medium'} onClick={() => setTierFilter('medium')}>
                        T2
                      </Button>
                      <Button selected={tierFilter === 'complex'} onClick={() => setTierFilter('complex')}>
                        T3
                      </Button>
                    </div>
                  </div>

                  <div
                    className="alchemy-scroll-area"
                    style={{
                      height: 'calc(100vh - 195px)',
                      overflowY: 'scroll',
                      overflowX: 'hidden',
                      paddingRight: '6px',
                      boxSizing: 'border-box',
                    }}
                  >
                    {filteredWiki.length > 0 ? (
                      <div
                        style={{
                          display: 'grid',
                          gridTemplateColumns: 'repeat(auto-fill, minmax(128px, 1fr))',
                          gap: '8px',
                        }}
                      >
                        {filteredWiki.map((item, idx) => (
                          <BookIngredientCard key={idx} item={item} tier={item.tier} fullWidth />
                        ))}
                      </div>
                    ) : (
                      <Box textAlign="center" color="#666" mt={4} italic>
                        No matching ingredients found.
                      </Box>
                    )}
                  </div>
                </div>
              </Section>
            )}
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};
