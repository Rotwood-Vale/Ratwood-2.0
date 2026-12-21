import {
  IMPL_HUB_STORAGE,
  IMPL_IFRAME_INDEXED_DB,
  storage,
  type StorageImplementation,
} from 'common/storage';
import { useAtomValue } from 'jotai';
import { useEffect, useState } from 'react';
import {
  Box,
  Button,
  Collapsible,
  Divider,
  Icon,
  Input,
  LabeledList,
  Section,
  Slider,
  Stack,
  Tooltip,
} from 'tgui-core/components';
import { toFixed } from 'tgui-core/math';

import { chatRenderer } from '../chat/renderer';
import { exportSettings, updateSettings } from './actions';
import { settingsAtom } from './atoms';
import { FONTS } from './constants';
import { importChatSettings } from './settingsImExport';

export function SettingsGeneral(props) {
  const { fontFamily, fontSize, lineHeight } = useAtomValue(settingsAtom);
  const [freeFont, setFreeFont] = useState(false);

  const [editingPanes, setEditingPanes] = useState(false);

  return (
    <Section>
      <LabeledList>
        {/* <LabeledList.Item label="UI sizes">
          <Stack>
            <Stack.Item>
              <Button
                onClick={() =>
                  setEditingPanes((val) => {
                    setEditPaneSplitters(!val);
                    return !val;
                  })
                }
                color={editingPanes ? 'red' : undefined}
                icon={editingPanes ? 'save' : undefined}
              >
                {editingPanes ? 'Save' : 'Adjust UI Sizes'}
              </Button>
            </Stack.Item>
            <Stack.Item>
              <Button onClick={resetPaneSplitters} icon="refresh" color="red">
                Reset
              </Button>
            </Stack.Item>
          </Stack>
        </LabeledList.Item> */}
        <LabeledList.Item label="Font style">
          <Stack.Item>
            {!freeFont ? (
              <Collapsible
                title={fontFamily}
                width={'100%'}
                buttons={
                  <Button
                    icon={freeFont ? 'lock-open' : 'lock'}
                    color={freeFont ? 'good' : 'bad'}
                    onClick={() => {
                      setFreeFont(!freeFont);
                    }}
                  >
                    Custom font
                  </Button>
                }
              >
                {FONTS.map((FONT) => (
                  <Button
                    key={FONT}
                    fontFamily={FONT}
                    selected={fontFamily === FONT}
                    color="transparent"
                    onClick={() =>
                      updateSettings({
                        fontFamily: FONT,
                      })
                    }
                  >
                    {FONT}
                  </Button>
                ))}
              </Collapsible>
            ) : (
              <Stack>
                <Input
                  fluid
                  value={fontFamily}
                  onBlur={(value) =>
                    updateSettings({
                      fontFamily: value,
                    })
                  }
                />
                <Button
                  ml={0.5}
                  icon={freeFont ? 'lock-open' : 'lock'}
                  color={freeFont ? 'good' : 'bad'}
                  onClick={() => {
                    setFreeFont(!freeFont);
                  }}
                >
                  Custom font
                </Button>
              </Stack>
            )}
          </Stack.Item>
        </LabeledList.Item>
        <LabeledList.Item label="Font size" verticalAlign="middle">
          <Stack textAlign="center">
            <Stack.Item grow>
              <Slider
                width="100%"
                step={1}
                stepPixelSize={20}
                minValue={8}
                maxValue={32}
                value={fontSize}
                unit="px"
                format={(value) => toFixed(value)}
                onChange={(e, value) => updateSettings({ fontSize: value })}
              />
            </Stack.Item>
          </Stack>
        </LabeledList.Item>
        <LabeledList.Item label="Line height">
          <Slider
            width="100%"
            step={0.01}
            minValue={0.8}
            maxValue={5}
            value={lineHeight}
            format={(value) => toFixed(value, 2)}
            onChange={(e, value) =>
              updateSettings({
                lineHeight: value,
              })
            }
          />
        </LabeledList.Item>
        <LabeledList.Item label="Storage">
          <StorageIndicator />
        </LabeledList.Item>
      </LabeledList>
      <Divider />
      <Stack fill>
        <Stack.Item mt={0.15}>
          <Button
            icon="compact-disc"
            tooltip="Export chat settings"
            onClick={exportSettings}
          >
            Export settings
          </Button>
        </Stack.Item>
        <Stack.Item mt={0.15}>
          <Button.File
            accept=".json"
            tooltip="Import chat settings"
            icon="arrow-up-from-bracket"
            onSelectFiles={(files) => importChatSettings(files)}
          >
            Import settings
          </Button.File>
        </Stack.Item>
        <Stack.Item grow mt={0.15}>
          <Button
            icon="save"
            tooltip="Export current tab history into HTML file"
            onClick={() => chatRenderer.saveToDisk()}
          >
            Save chat log
          </Button>
        </Stack.Item>
        <Stack.Item mt={0.15}>
          <Button.Confirm
            icon="trash"
            tooltip="Erase current tab history"
            onClick={() => chatRenderer.clearChat()}
          >
            Clear chat
          </Button.Confirm>
        </Stack.Item>
      </Stack>
    </Section>
  );
}

function StorageIndicator() {
  const [impl, setImpl] = useState<StorageImplementation | null>(null);

  useEffect(() => {
    storage.getImpl().then(setImpl);
  }, []);

  switch (impl) {
    case IMPL_IFRAME_INDEXED_DB:
      return (
        <Tooltip content={`Saved to the storage CDN (${Byond.storageCdn}).`}>
          <Box inline color="good">
            <Icon mr={0.5} name="cloud" />
            Storage CDN
          </Box>
        </Tooltip>
      );
    case IMPL_HUB_STORAGE:
      if (!Byond.storageCdn) {
        return (
          <Tooltip content="Settings are saved in BYOND's built-in storage.">
            <Box inline>
              <Icon mr={0.5} name="hard-drive" />
              byondstorage
            </Box>
          </Tooltip>
        );
      }
      return (
        <Tooltip content="The storage CDN did not load, so settings are saved in BYOND's built-in storage instead.">
          <Box inline color="average">
            <Icon mr={0.5} name="hard-drive" />
            byondstorage (fallback)
          </Box>
        </Tooltip>
      );
    default:
      return (
        <Box inline color="label">
          Checking...
        </Box>
      );
  }
}
