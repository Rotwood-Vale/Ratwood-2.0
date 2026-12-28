import { Fragment } from 'react';
import { Box } from 'tgui-core/components';

/** A stat a statpack changes. The change is random between the two numbers. */
export type StatChange = { name: string; low: number; high: number };

const signed = (value: number) => (value > 0 ? `+${value}` : `${value}`);

const formatChange = ({ low, high }: StatChange) =>
  low === high ? signed(low) : `${signed(low)} to ${signed(high)}`;

/** What a search in a list of statpacks looks through: "+2 str", "strength" and "+str" all find a pack with +2 strength. */
export const statSearchText = (stats: StatChange[]) =>
  stats
    .map((stat) => {
      const sign = stat.low > 0 ? '+' : stat.high < 0 ? '-' : '';
      return `${formatChange(stat)} ${stat.name}, ${sign}${stat.name}`;
    })
    .join(', ');

/** The changes of a statpack in one line. */
export const Statline = (props: { stats: StatChange[] }) => {
  const { stats } = props;
  if (!stats.length) {
    return <Box as="span">No stat changes</Box>;
  }
  return stats.map((stat, index) => (
    <Fragment key={stat.name}>
      {index > 0 && ', '}
      <Box
        as="span"
        color={stat.low > 0 ? 'good' : stat.high < 0 ? 'bad' : undefined}
        style={{ whiteSpace: 'nowrap' }}
      >
        {formatChange(stat)} {stat.name.slice(0, 3).toUpperCase()}
      </Box>
    </Fragment>
  ));
};
