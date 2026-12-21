import { useAtomValue } from 'jotai';
import {
  Button,
  LabeledList,
  NoticeBox,
  Section,
  Slider,
  Stack,
} from 'tgui-core/components';
import { toFixed } from 'tgui-core/math';
import { capitalize } from 'tgui-core/string';

import { updateSettings } from './actions';
import { settingsAtom } from './atoms';

const TabsViews = ['default', 'classic', 'scrollable'];
const LinkedToChat = () => (
  <NoticeBox color="red">Unlink Stat Panel from chat!</NoticeBox>
);

export function SettingsStatPanel(props) {
  const {
    statLinked,
    statFontSize,
    statTabFontSize,
    statVerbFontSize,
    statTabsStyle,
  } = useAtomValue(settingsAtom);

  return (
    <Section fill>
      <Stack fill vertical>
        <Stack.Item>
          <LabeledList>
            <LabeledList.Item label="Tabs" verticalAlign="middle">
              {TabsViews.map((view) => (
                <Button
                  key={view}
                  color="transparent"
                  selected={statTabsStyle === view}
                  onClick={() => updateSettings({ statTabsStyle: view })}
                >
                  {capitalize(view)}
                </Button>
              ))}
            </LabeledList.Item>
            <LabeledList.Item label="Font size">
              <Stack.Item grow>
                {statLinked ? (
                  <LinkedToChat />
                ) : (
                  <Slider
                    width="100%"
                    step={1}
                    stepPixelSize={20}
                    minValue={8}
                    maxValue={32}
                    value={statFontSize}
                    unit="px"
                    format={(value) => toFixed(value)}
                    onChange={(e, value) =>
                      updateSettings({ statFontSize: value })
                    }
                  />
                )}
              </Stack.Item>
            </LabeledList.Item>
            <LabeledList.Item label="Tab font size">
              <Slider
                width="100%"
                step={1}
                stepPixelSize={10}
                minValue={10}
                maxValue={48}
                value={statTabFontSize}
                unit="px"
                format={(value) => toFixed(value)}
                onChange={(e, value) =>
                  updateSettings({ statTabFontSize: value })
                }
              />
            </LabeledList.Item>
            <LabeledList.Item label="Verb font size">
              <Slider
                width="100%"
                step={1}
                stepPixelSize={10}
                minValue={8}
                maxValue={32}
                value={statVerbFontSize}
                unit="px"
                format={(value) => toFixed(value)}
                onChange={(e, value) =>
                  updateSettings({ statVerbFontSize: value })
                }
              />
            </LabeledList.Item>
          </LabeledList>
        </Stack.Item>
        <Stack.Divider mt={2.5} />
        <Stack.Item textAlign="center">
          <Button
            fluid
            icon={statLinked ? 'unlink' : 'link'}
            color={statLinked ? 'bad' : 'good'}
            onClick={() => updateSettings({ statLinked: !statLinked })}
          >
            {statLinked ? 'Unlink from chat' : 'Link to chat'}
          </Button>
        </Stack.Item>
      </Stack>
    </Section>
  );
}
