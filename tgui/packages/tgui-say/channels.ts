import type { BooleanLike } from 'tgui-core/react';

/** One place to speak in, described by /datum/speech_channel */
export type Channel = {
  name: string;
  color: string;
  maxLength: number;
  /** Whether the text may have line breaks */
  multiline: BooleanLike;
  /** Whether Tab stops at this channel */
  cycles: BooleanLike;
};

/** The channel Tab moves to, or the current one if Tab does not leave it */
export function nextChannel(channels: Channel[], current: Channel): Channel {
  if (!current.cycles) return current;
  const cycling = channels.filter((channel) => channel.cycles);
  return cycling[(cycling.indexOf(current) + 1) % cycling.length];
}

/** Text a channel accepts: line breaks become spaces where it has none, and it is cut to length */
export function fitText(text: string, channel: Channel): string {
  const lines = channel.multiline ? text : text.replace(/[\r\n]+/g, ' ');
  return Array.from(lines).slice(0, channel.maxLength).join('');
}
