import { Icon } from 'tgui-core/components';

/** Shown in place of content the server has not sent yet. Fades in, so quick loads do not flash it. */
export const LoadingNote = (props: { children: string }) => (
  <div className="PreferencesWindow__loading">
    <Icon name="circle-notch" spin mr={1} />
    {props.children}
  </div>
);
