import { useEffect, useLayoutEffect, useRef, useState } from 'react';
import { dragStartHandler, recallWindowGeometry, setupDrag } from 'tgui/drag';
import { sendAct } from 'tgui/events/act';
import {
  acknowledgePayloadChunk,
  oversizePayloadResponse,
} from 'tgui/events/handlers/chunking';
import { isEscape, KEY } from 'tgui-core/keys';

import { type Channel, fitText, nextChannel } from './channels';
import { ChatHistory } from './ChatHistory';

const WINDOW_WIDTH = 400;
const LINE_HEIGHT = 20;
const FRAME_HEIGHT = 24;
const MAX_LINES = 10;
const BIG_LINES = 5;
/** How far the mouse may move, in pixels, for a press to still be a click */
const CLICK_TOLERANCE = 3;

/** Ctrl with one of these keys puts the mark around the selected text */
const MARKUP = { u: '_', i: '|', b: '+' };

type Props = {
  channels: Channel[];
  theme: string;
};

type OpenRequest = {
  channel: string;
  big: boolean;
};

const windowHeight = (lines: number) => lines * LINE_HEIGHT + FRAME_HEIGHT;

const windowSize = (lines: number) => {
  const ratio = window.devicePixelRatio || 1;
  return `${Math.ceil(WINDOW_WIDTH * ratio)}x${Math.ceil(windowHeight(lines) * ratio)}`;
};

/** The speech window. It stays loaded and hidden, and the speech keys show it without asking the server */
export const TguiSay = () => {
  const [props, setProps] = useState<Props>({ channels: [], theme: '' });
  const [channelName, setChannelName] = useState('');
  const [text, setText] = useState('');
  const [big, setBig] = useState(false);
  /** Which older message is shown, counting back from 1, or 0 for the new one */
  const [historyIndex, setHistoryIndex] = useState(0);
  const [isOpen, setIsOpen] = useState(false);
  const inputRef = useRef<HTMLTextAreaElement>(null);
  const sendRef = useRef<HTMLButtonElement>(null);
  const history = useRef(new ChatHistory());
  const shownLines = useRef(1);
  const pressedAt = useRef([0, 0]);

  const { channels, theme } = props;
  const channel =
    channels.find(({ name }) => name === channelName) ?? channels[0];

  const hide = () => {
    history.current.reset();
    setHistoryIndex(0);
    setIsOpen(false);
    setText('');
    setBig(false);
    Byond.winset(Byond.windowId, { 'is-visible': false });
    resize(1);
    Byond.winset('mapwindow.map', { focus: true });
  };

  const resize = (lines: number) => {
    if (lines === shownLines.current) return;
    shownLines.current = lines;
    Byond.winset(Byond.windowId, { size: windowSize(lines) });
  };

  const show = (request: OpenRequest) => {
    if (!text) resize(request.big ? BIG_LINES : 1);
    Byond.winset(Byond.windowId, { 'is-visible': true });
    Byond.winset(`${Byond.windowId}.browser`, { focus: true });
    inputRef.current?.focus();
    setIsOpen(true);
    setChannelName(request.channel);
    setBig(!!request.big);
    Byond.sendMessage('open', { channel: request.channel });
  };

  const close = () => {
    hide();
    Byond.sendMessage('close');
  };

  const changeChannel = (name: string) => {
    if (name === channelName) return;
    setChannelName(name);
    Byond.sendMessage('channel', { channel: name });
  };

  const switchChannel = () => {
    changeChannel(nextChannel(channels, channel).name);
  };

  const showOlder = () => {
    if (history.current.isAtLatest()) history.current.saveTemp(text);
    const message = history.current.getOlderMessage();
    if (message === null) return;
    setHistoryIndex(history.current.getIndex());
    setText(fitText(message, channel));
  };

  const showNewer = () => {
    if (history.current.isAtLatest()) return;
    const message =
      history.current.getNewerMessage() ?? history.current.getTemp() ?? '';
    setHistoryIndex(history.current.getIndex());
    setText(fitText(message, channel));
  };

  const submit = () => {
    const entry = fitText(text, channel);
    if (!entry.trim()) {
      close();
      return;
    }
    history.current.add(text);
    hide();
    sendAct('entry', { channel: channel.name, entry });
  };

  const handlers = useRef({ show, hide });
  handlers.current = { show, hide };

  useEffect(() => {
    Byond.subscribeTo('props', setProps);
    Byond.subscribeTo('open', (request) => handlers.current.show(request));
    Byond.subscribeTo('close', () => handlers.current.hide());
    Byond.subscribeTo('oversizePayloadResponse', oversizePayloadResponse);
    Byond.subscribeTo('acknowlegePayloadChunk', acknowledgePayloadChunk);
    setupDrag();
    recallWindowGeometry({
      scale: true,
      size: [WINDOW_WIDTH, windowHeight(1)],
    });
  }, []);

  useLayoutEffect(() => {
    const input = inputRef.current;
    if (!input || !isOpen) return;
    input.style.height = '0';
    const needed = Math.ceil(input.scrollHeight / LINE_HEIGHT);
    input.style.height = '';
    resize(Math.min(MAX_LINES, Math.max(big ? BIG_LINES : 1, needed)));
  }, [text, big, isOpen, theme]);

  if (!channel) return null;

  const hasSend = big && !!channel.multiline;

  const handleKeyDown = (event: React.KeyboardEvent<HTMLTextAreaElement>) => {
    if (event.nativeEvent.isComposing || event.getModifierState('AltGraph')) {
      return;
    }
    const input = event.currentTarget;
    const { selectionStart, selectionEnd } = input;
    const mark = event.ctrlKey && MARKUP[event.key.toLowerCase()];
    const arrowsBrowse = shownLines.current === 1 || historyIndex > 0;

    if (isEscape(event.key)) {
      close();
    } else if (event.key === KEY.Enter) {
      if (hasSend && !event.ctrlKey) return;
      if (channel.multiline && !big && event.ctrlKey) {
        document.execCommand('insertText', false, '\n');
      } else {
        submit();
      }
    } else if (event.key === KEY.Tab) {
      if (hasSend) sendRef.current?.focus();
      else switchChannel();
    } else if (event.key === KEY.Up && arrowsBrowse) {
      showOlder();
    } else if (event.key === KEY.Down && arrowsBrowse) {
      showNewer();
    } else if (mark) {
      const selected = text.slice(selectionStart, selectionEnd);
      input.setRangeText(mark + selected + mark);
      input.setSelectionRange(
        selectionStart + mark.length,
        selectionEnd + mark.length,
      );
      input.dispatchEvent(new Event('input', { bubbles: true }));
    } else {
      return;
    }
    event.preventDefault();
  };

  const handleSendKeyDown = (event: React.KeyboardEvent<HTMLButtonElement>) => {
    if (isEscape(event.key)) {
      close();
    } else if (event.key === KEY.Tab) {
      inputRef.current?.focus();
    } else {
      return;
    }
    event.preventDefault();
  };

  return (
    <div
      className={`Say theme-${theme}`}
      style={{ '--channel-color': channel.color } as React.CSSProperties}
      onMouseDown={(event) => {
        if (event.target === event.currentTarget) dragStartHandler(event);
      }}
    >
      <div className="Say__field">
        <div className="Say__side">
          <div
            className="Say__channel"
            title="Click to change the channel. Drag to move."
            onMouseDown={(event) => {
              pressedAt.current = [event.screenX, event.screenY];
              dragStartHandler(event);
            }}
            onMouseUp={(event) => {
              const [x, y] = pressedAt.current;
              const moved = Math.hypot(event.screenX - x, event.screenY - y);
              if (moved <= CLICK_TOLERANCE) switchChannel();
              inputRef.current?.focus();
            }}
          >
            {historyIndex || channel.name}
          </div>
          {hasSend && (
            <button
              className="Say__send"
              ref={sendRef}
              title="Tab, then Enter. Or Ctrl+Enter."
              type="button"
              onClick={submit}
              onKeyDown={handleSendKeyDown}
            >
              Send
            </button>
          )}
        </div>
        <textarea
          className="Say__input"
          ref={inputRef}
          value={text}
          spellCheck={false}
          autoComplete="off"
          onChange={(event) => {
            history.current.reset();
            setHistoryIndex(0);
            setText(fitText(event.currentTarget.value, channel));
          }}
          onKeyDown={handleKeyDown}
        />
      </div>
    </div>
  );
};
