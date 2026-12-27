import { memo, useCallback, useMemo, useState } from 'react';
import {
  Button,
  Collapsible,
  Icon,
  Input,
  NoticeBox,
  Section,
  Stack,
} from 'tgui-core/components';

import { useBackend } from '../backend';
import { Window } from '../layouts';

type OrbitTarget = {
  full_name: string;
  ref: string;
  orbiters?: number;
  job?: string;
  role?: string;
  subclass?: string;
  department?: string;
  antag_role?: string;
  antag_group?: 'minor' | 'major';
  antag_family?: string;
  selection_color?: string;
  health_percent?: number;
};

type OrbitData = {
  alive: OrbitTarget[];
  dead: OrbitTarget[];
  ghosts: OrbitTarget[];
  orbiting_ref?: string;
};

type OrbitSectionKey = (typeof SECTIONS)[number]['key'];

const SECTIONS = [
  { key: 'alive', title: 'Alive', color: 'blue' },
  { key: 'dead', title: 'Dead', color: 'average' },
  { key: 'ghosts', title: 'Ghosts', color: 'label' },
] as const;

type RoleGroup = {
  label: string;
  items: OrbitTargetIndexed[];
};

type OrbitTargetIndexed = OrbitTarget & {
  searchKey: string;
  displayName: string;
  tooltip: string;
  roleLabel: string;
  roleDisplay: string;
  groupKey: string;
  healthStateColor: string;
  healthTextColor: string;
  roleTextColor?: string;
};

type OrbitSection = (typeof SECTIONS)[number] & {
  items: OrbitTargetIndexed[];
  roleGroups: RoleGroup[];
};

const UNASSIGNED_ROLE_LABEL = 'Unassigned';
const TRAILING_MASKED_DESCRIPTOR_REGEX = / \[[^\]]+\]$/;
const TRAILING_DUPLICATE_SUFFIX_REGEX = / \(\d+\)$/;
const EMPTY_TARGETS: OrbitTarget[] = [];
const NORMAL_GROUP_ORDER = [
  'Noblemen',
  'Courtiers',
  'Garrison',
  'Church',
  'Dreamers',
  'Inquisition',
  'Yeomen',
  'Peasants',
  'Sidefolk',
  'Wanderers',
  'Tribe',
] as const;
const NORMAL_GROUP_ORDER_INDEX: Map<string, number> = new Map(
  NORMAL_GROUP_ORDER.map((label, index) => [label, index]),
);

function pushGroupedItem(
  grouped: Map<string, OrbitTargetIndexed[]>,
  label: string,
  item: OrbitTargetIndexed,
) {
  const bucket = grouped.get(label);
  if (bucket) {
    bucket.push(item);
    return;
  }

  grouped.set(label, [item]);
}

function groupsFromMap(grouped: Map<string, OrbitTargetIndexed[]>) {
  return [...grouped.entries()]
    .sort(([a], [b]) => a.localeCompare(b))
    .map(([label, groupedItems]) => ({ label, items: groupedItems }));
}

function sortNormalGroups(groups: RoleGroup[]) {
  const unknownGroupIndex = NORMAL_GROUP_ORDER.length;

  return [...groups].sort((a, b) => {
    const aIndex = NORMAL_GROUP_ORDER_INDEX.get(a.label) ?? unknownGroupIndex;
    const bIndex = NORMAL_GROUP_ORDER_INDEX.get(b.label) ?? unknownGroupIndex;

    if (aIndex !== bIndex) {
      return aIndex - bIndex;
    }

    return a.label.localeCompare(b.label);
  });
}

function buildRoleGroups(items: OrbitTargetIndexed[]): RoleGroup[] {
  const groupedMajor = new Map<string, OrbitTargetIndexed[]>();
  const groupedMinor = new Map<string, OrbitTargetIndexed[]>();
  const groupedNormal = new Map<string, OrbitTargetIndexed[]>();

  items.forEach((item) => {
    const antagLabel = item.antag_family || item.roleLabel;

    if (item.antag_group === 'major') {
      pushGroupedItem(groupedMajor, `Major - ${antagLabel}`, item);
    } else if (item.antag_group === 'minor') {
      pushGroupedItem(groupedMinor, `Minor - ${antagLabel}`, item);
    } else {
      pushGroupedItem(groupedNormal, item.groupKey, item);
    }
  });

  return [
    ...sortNormalGroups(groupsFromMap(groupedNormal)),
    ...groupsFromMap(groupedMajor),
    ...groupsFromMap(groupedMinor),
  ];
}

function buildSearchKey(item: OrbitTarget) {
  return [
    item.full_name,
    item.job,
    item.role,
    item.subclass,
    item.department,
    item.antag_role,
    item.antag_family,
  ]
    .filter(Boolean)
    .join(' ')
    .toLowerCase();
}

function getBaseRoleText(item: OrbitTarget) {
  return item.role || item.job || UNASSIGNED_ROLE_LABEL;
}

function getRoleLabel(item: OrbitTarget) {
  return item.antag_role || getBaseRoleText(item);
}

function getDisplayName(fullName: string) {
  // Keep main list labels concise: hide masked descriptor and duplicate suffixes.
  return fullName
    .replace(TRAILING_MASKED_DESCRIPTOR_REGEX, '')
    .replace(TRAILING_DUPLICATE_SUFFIX_REGEX, '');
}

function withSubclass(roleText: string, item: OrbitTarget) {
  return item.subclass && item.subclass !== roleText
    ? `${roleText} - ${item.subclass}`
    : roleText;
}

function getTooltipRoleText(item: OrbitTarget) {
  const baseRoleText = withSubclass(getBaseRoleText(item), item);
  if (!item.antag_role || item.antag_role === baseRoleText) {
    return baseRoleText;
  }

  return `${baseRoleText} | ${item.antag_role}`;
}

function getTextColorForBackground(hex: string) {
  const sanitized = hex.replace('#', '');
  if (sanitized.length !== 6) {
    return '#f4f4f4';
  }

  const r = Number.parseInt(sanitized.slice(0, 2), 16);
  const g = Number.parseInt(sanitized.slice(2, 4), 16);
  const b = Number.parseInt(sanitized.slice(4, 6), 16);
  const luminance = (0.299 * r + 0.587 * g + 0.114 * b) / 255;

  return luminance > 0.55 ? '#1a1a1a' : '#f4f4f4';
}

function getHealthStateColor(healthPercent?: number) {
  if (healthPercent === undefined || Number.isNaN(healthPercent)) {
    return '#6a6f77';
  }

  if (healthPercent >= 85) {
    return '#2f9e44';
  }
  if (healthPercent >= 65) {
    return '#66a80f';
  }
  if (healthPercent >= 40) {
    return '#e67700';
  }
  if (healthPercent >= 20) {
    return '#d9480f';
  }
  return '#c92a2a';
}

function buildItemTooltip(
  fullName: string,
  item: OrbitTarget,
  sectionKey: OrbitSectionKey,
) {
  if (sectionKey === 'ghosts') {
    return fullName;
  }

  const roleText = getTooltipRoleText(item);
  const healthText = `${item.health_percent ?? '?'}%`;
  return `${fullName} | ${roleText} | ${healthText} health`;
}

function buildIndexedTarget(
  item: OrbitTarget,
  sectionKey: OrbitSectionKey,
): OrbitTargetIndexed {
  const displayName = getDisplayName(item.full_name);
  const roleLabel = getRoleLabel(item);
  const healthStateColor = getHealthStateColor(item.health_percent);
  const roleTextColor = item.selection_color
    ? getTextColorForBackground(item.selection_color)
    : undefined;

  const groupKey = item.department || roleLabel;

  return {
    ...item,
    searchKey: buildSearchKey(item),
    displayName,
    tooltip: buildItemTooltip(item.full_name, item, sectionKey),
    roleLabel,
    roleDisplay: withSubclass(roleLabel, item),
    groupKey,
    healthStateColor,
    healthTextColor: getTextColorForBackground(healthStateColor),
    roleTextColor,
  };
}

type OrbitTargetButtonProps = {
  item: OrbitTargetIndexed;
  selected: boolean;
  sectionColor: string;
  colorMode: 'role' | 'health';
  showRole: boolean;
  onOrbit: (ref: string) => void;
};

const OrbitTargetButton = memo((props: OrbitTargetButtonProps) => {
  const { item, selected, sectionColor, colorMode, showRole, onOrbit } = props;
  const appliedColor = colorMode === 'health' ? item.healthStateColor : item.selection_color;
  const hasSelectionColor = !!appliedColor;
  const textColor = colorMode === 'health' ? item.healthTextColor : item.roleTextColor;
  const buttonStyle = hasSelectionColor
    ? {
        backgroundColor: appliedColor,
        color: textColor,
        border: `1px solid ${appliedColor}`,
      }
    : undefined;

  return (
    <Stack.Item>
      <Button
        color={hasSelectionColor ? 'transparent' : sectionColor}
        onClick={() => onOrbit(item.ref)}
        selected={selected}
        style={buttonStyle}
        tooltip={item.tooltip}
        tooltipPosition="bottom-start"
      >
        <Stack>
          <Stack.Item>
            {item.displayName}
            {showRole &&
              item.roleLabel !== UNASSIGNED_ROLE_LABEL &&
              ` [${item.roleDisplay}]`}
          </Stack.Item>
          {!!item.orbiters && (
            <Stack.Item>
              <Icon name="ghost" /> {item.orbiters}
            </Stack.Item>
          )}
        </Stack>
      </Button>
    </Stack.Item>
  );
});

OrbitTargetButton.displayName = 'OrbitTargetButton';

export const Orbit = () => {
  const { act, data } = useBackend<OrbitData>();
  const [query, setQuery] = useState('');
  const [colorMode, setColorMode] = useState<'role' | 'health'>('role');
  const [autoObserve, setAutoObserve] = useState(false);
  const orbitRef = data.orbiting_ref;
  const isRoleColorMode = colorMode === 'role';
  const aliveTargets = data.alive || EMPTY_TARGETS;
  const deadTargets = data.dead || EMPTY_TARGETS;
  const ghostTargets = data.ghosts || EMPTY_TARGETS;

  const normalizedQuery = query.trim().toLowerCase();
  const handleOrbit = useCallback(
    (ref: string) => act('orbit', { ref, auto_observe: autoObserve }),
    [act, autoObserve],
  );
  const toggleAutoObserve = useCallback(
    () => setAutoObserve((observing) => !observing),
    [],
  );
  const handleRefresh = useCallback(() => act('refresh'), [act]);
  const toggleColorMode = useCallback(() => {
    setColorMode((mode) => (mode === 'role' ? 'health' : 'role'));
  }, []);

  const indexedData = useMemo(() => {
    return SECTIONS.reduce((indexed, section) => {
      const source =
        section.key === 'alive'
          ? aliveTargets
          : section.key === 'dead'
            ? deadTargets
            : ghostTargets;
      indexed[section.key] = source.map((item) =>
        buildIndexedTarget(item, section.key),
      );
      return indexed;
    }, {} as Record<OrbitSectionKey, OrbitTargetIndexed[]>);
  }, [aliveTargets, deadTargets, ghostTargets]);

  const sections = useMemo(() => {
    return SECTIONS.reduce((builtSections, section) => {
      const source = indexedData[section.key] || [];
      const filtered = normalizedQuery
        ? source.filter((item) => item.searchKey.includes(normalizedQuery))
        : source;

      if (filtered.length === 0) {
        return builtSections;
      }

      builtSections.push({
        ...section,
        items: filtered,
        roleGroups:
          section.key === 'ghosts'
            ? []
            : buildRoleGroups(filtered),
      });

      return builtSections;
    }, [] as OrbitSection[]);
  }, [indexedData, normalizedQuery]);

  return (
    <Window title="Orbit" width={460} height={560}>
      <Window.Content>
        <Stack fill vertical>
          <Stack.Item>
            <Section>
              <Stack align="center">
                <Stack.Item>
                  <Icon name="search" />
                </Stack.Item>
                <Stack.Item grow>
                  <Input
                    autoFocus
                    fluid
                    placeholder="Search..."
                    value={query}
                    onChange={setQuery}
                  />
                </Stack.Item>
                <Stack.Item>
                  <Button icon="sync-alt" onClick={handleRefresh} tooltip="Refresh" />
                </Stack.Item>
                <Stack.Item>
                  <Button
                    color={autoObserve ? 'good' : 'transparent'}
                    icon={autoObserve ? 'toggle-on' : 'toggle-off'}
                    onClick={toggleAutoObserve}
                    tooltip="Toggle Auto-Observe. When active, orbiting someone also
                    shows you their screen, their vision and their inventory."
                    tooltipPosition="bottom-start"
                  />
                </Stack.Item>
                <Stack.Item>
                  <Button
                    icon={isRoleColorMode ? 'id-badge' : 'heartbeat'}
                    onClick={toggleColorMode}
                    tooltip={
                      isRoleColorMode
                        ? 'Switch to health-state colors'
                        : 'Switch to role colors'
                    }
                  >
                    {isRoleColorMode ? 'Role Colors' : 'Health Colors'}
                  </Button>
                </Stack.Item>
              </Stack>
            </Section>
          </Stack.Item>

          <Stack.Item grow>
            <Section fill scrollable>
              {sections.length === 0 && (
                <NoticeBox>No orbit targets match your search.</NoticeBox>
              )}

              {sections.map((section) => (
                <Collapsible key={section.key} title={`${section.title} - (${section.items.length})`}>
                  {section.key === 'ghosts' ? (
                    <Stack wrap>
                      {section.items.map((item) => (
                        <OrbitTargetButton
                          key={item.ref}
                          item={item}
                          selected={orbitRef === item.ref}
                          sectionColor={section.color}
                          colorMode="role"
                          showRole={false}
                          onOrbit={handleOrbit}
                        />
                      ))}
                    </Stack>
                  ) : (
                    <Stack vertical>
                      {section.roleGroups.map((group) => (
                        <Stack.Item key={`${section.key}-${group.label}`}>
                          <Section
                            title={`${group.label} - (${group.items.length})`}
                          >
                            <Stack wrap>
                              {group.items.map((item) => (
                                <OrbitTargetButton
                                  key={item.ref}
                                  item={item}
                                  selected={orbitRef === item.ref}
                                  sectionColor={section.color}
                                  colorMode={colorMode}
                                  showRole
                                  onOrbit={handleOrbit}
                                />
                              ))}
                            </Stack>
                          </Section>
                        </Stack.Item>
                      ))}
                    </Stack>
                  )}
                </Collapsible>
              ))}
            </Section>
          </Stack.Item>
        </Stack>
      </Window.Content>
    </Window>
  );
};
