import React, { useEffect, useMemo, useState } from 'react';
import {
  Box,
  Button,
  Divider,
  LabeledList,
  Section,
  Stack,
  Tabs,
  TextArea,
} from 'tgui-core/components';

import { useBackend } from '../backend';
import { Window } from '../layouts';

type HermesEntry = {
  num: number;
  tag: string;
};

type PlayerEntry = {
  name: string;
  ckey: string;
};

type LetterEntry = {
  id: number;
  kind: 'player' | 'admin';
  // Admin letters are admin-written HTML; player letters are plain text and must be shown escaped.
  is_html: boolean;
  sender: string;
  recipient: string;
  sender_ckey: string;
  recipient_ckey: string;
  body: string;
  contents: string[] | null;
  item_path: string | null;
  // Older entries may lack this; treat a missing courier as HERMES.
  courier?: 'hermes' | 'bird';
};

type ArchiveFilter = 'all' | 'player' | 'admin';

type SendMode = 'player' | 'hermes' | 'bird';

type Data = {
  hermes_list: HermesEntry[];
  player_list: PlayerEntry[];
  master_exists: boolean;
  letter_history: LetterEntry[];
};

const STAMPS = [
  { key: 'none', label: 'None' },
  { key: 'royal', label: '✦ Royal Seal' },
  { key: 'inquisitor', label: '✠ Otavan Inquisition' },
  { key: 'merchant', label: '⚖ Guild Merchant' },
  { key: 'steward', label: '❧ Steward of Roguetown' },
  { key: 'kingsfield', label: '⚜ Kingsfield' },
  { key: 'kf_academy', label: '✦ Kingsfield Academy' },
  { key: 'kf_army', label: '⚔ Kingsfield Army' },
  { key: 'kf_tax', label: '⚖ Taxation Office' },
  { key: 'kf_council', label: '★ High Council' },
  { key: 'ferentia_crown', label: '♛ Crown of Ferentia' },
  { key: 'holy_see', label: '✝ Holy See of Grenzelhoft' },
  { key: 'holy_ecclesial', label: '☄ Holy Ecclesial' },
  { key: 'grenzelhoft', label: '⚔ Grenzelhoft' },
  { key: 'otava', label: '⚜ Court of Otava' },
  { key: 'zybantine', label: '☾ Zybantine Empire' },
  { key: 'czwarteki', label: '⚔ Czwarteki Commonwealth' },
  { key: 'hammerhold', label: '⚒ Hammerhold' },
  { key: 'gronn', label: '♞ Gronn' },
  { key: 'kazengun', label: '✿ Kazengun' },
  { key: 'naledi', label: '☀ Naledi' },
  { key: 'etruscan', label: '⚓ Etruscan Isles' },
];

// Matches fax_round_stamp() in fax_panel.dm, scaled down for the preview.
const roundStamp = (
  border: string,
  background: string,
  color: string,
  fontSize = 7,
): React.CSSProperties => ({
  display: 'inline-flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center',
  width: '64px', height: '64px', borderRadius: '50%',
  border, background, fontSize: `${fontSize}px`, fontWeight: 'bold', color, textAlign: 'center',
});

const RIMS = [
  { key: 'none', label: 'None' },
  { key: 'simple', label: 'Simple' },
  { key: 'ornate', label: 'Ornate (Gold)' },
  { key: 'royal', label: 'Royal (Purple)' },
  { key: 'inquisition', label: 'Inquisition (Crimson)' },
];

const STAMP_PREVIEW_STYLE: Record<string, React.CSSProperties> = {
  royal: {
    display: 'inline-block', width: '64px', height: '64px', borderRadius: '50%',
    border: '3px solid #4a1a6e', background: '#f9f3e3', lineHeight: '58px',
    fontSize: '8px', fontWeight: 'bold', color: '#4a1a6e', textAlign: 'center', letterSpacing: '1px',
  },
  inquisitor: {
    display: 'inline-block', width: '64px', height: '64px', borderRadius: '50%',
    border: '3px solid #6b0000', background: '#fff8f5', lineHeight: '58px',
    fontSize: '8px', fontWeight: 'bold', color: '#6b0000', textAlign: 'center',
  },
  merchant: {
    display: 'inline-block', width: '64px', height: '64px', borderRadius: '50%',
    border: '3px solid #8b6914', background: '#fdfbe8', lineHeight: '58px',
    fontSize: '8px', fontWeight: 'bold', color: '#8b6914', textAlign: 'center',
  },
  steward: {
    display: 'inline-block', width: '64px', height: '64px', borderRadius: '50%',
    border: '3px solid #1a3a1a', background: '#f5fdf5', lineHeight: '58px',
    fontSize: '8px', fontWeight: 'bold', color: '#1a3a1a', textAlign: 'center',
  },
  kingsfield: {
    display: 'inline-flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center',
    width: '64px', height: '64px', borderRadius: '50%',
    border: '3px solid #1a2e4a', background: '#eef4ff',
    fontSize: '8px', fontWeight: 'bold', color: '#1a2e4a', textAlign: 'center',
  },
  kf_academy: {
    display: 'inline-flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center',
    width: '64px', height: '64px', borderRadius: '50%',
    border: '3px double #2a0a6e', background: '#f4f0ff',
    fontSize: '7px', fontWeight: 'bold', color: '#2a0a6e', textAlign: 'center',
    boxShadow: 'inset 0 0 8px #8060d0',
  },
  kf_army: {
    display: 'inline-flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center',
    width: '64px', height: '64px', borderRadius: '50%',
    border: '3px solid #1c1c1c', background: '#e8e8ec',
    fontSize: '7px', fontWeight: 'bold', color: '#1c1c1c', textAlign: 'center', letterSpacing: '1px',
  },
  kf_tax: {
    display: 'inline-flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center',
    width: '64px', height: '64px', borderRadius: '50%',
    border: '2px solid #6b4400', background: '#fffae8',
    fontSize: '6px', fontWeight: 'bold', color: '#6b4400', textAlign: 'center', lineHeight: '1.5',
  },
  kf_council: {
    display: 'inline-flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center',
    width: '78px', height: '78px', borderRadius: '50%',
    border: '4px double #8b6914', background: '#fffdf0',
    fontSize: '9px', fontWeight: 'bold', color: '#7a5500', textAlign: 'center',
    boxShadow: 'inset 0 0 12px #e0b840, 0 0 6px #c9a84c',
  },
  ferentia_crown: roundStamp('4px double #7a5500', '#fff8e0', '#5a3a00'),
  holy_see: roundStamp('3px double #b8962e', '#fffdf5', '#7a5a10', 6),
  holy_ecclesial: roundStamp('3px double #3a0a0a', '#1a1414', '#b02020'),
  grenzelhoft: roundStamp('3px solid #1c1c1c', '#f4f0e0', '#1c1c1c', 6),
  otava: roundStamp('3px solid #2a4a8a', '#f0f4ff', '#2a4a8a'),
  zybantine: roundStamp('3px solid #8a2a6a', '#fff0fa', '#8a2a6a'),
  czwarteki: roundStamp('3px solid #8b1a1a', '#fff4f0', '#8b1a1a', 5),
  hammerhold: roundStamp('3px solid #4a4a4a', '#ececec', '#3a3a3a', 6),
  gronn: roundStamp('3px solid #6b4a1a', '#fbf3e4', '#6b4a1a', 8),
  kazengun: roundStamp('3px solid #a01818', '#fff5f0', '#a01818'),
  naledi: roundStamp('3px solid #a06a00', '#fffaea', '#a06a00'),
  etruscan: roundStamp('3px solid #1a6a6a', '#eefcfc', '#1a6a6a'),
};

const STAMP_LABELS: Record<string, React.ReactNode> = {
  royal: '✦ ROYAL ✦',
  inquisitor: '✠ OTAVAN ✠',
  merchant: '⚖ GUILD ⚖',
  steward: '❧ STEWARD ❧',
  kingsfield: <><span>CITY OF</span><span>KINGSFIELD</span></>,
  kf_academy: <><span>KINGSFIELD</span><span>ACADEMY</span></>,
  kf_army: <><span>KINGSFIELD</span><span>ARMY</span></>,
  kf_tax: <><span>KINGSFIELD</span><span>TAXATION</span><span>OFFICE</span></>,
  kf_council: <><span>HIGH</span><span>COUNCIL</span></>,
  ferentia_crown: <><span>CROWN OF</span><span>FERENTIA</span></>,
  holy_see: <><span>HOLY SEE</span><span>OF</span><span>GRENZELHOFT</span></>,
  holy_ecclesial: <><span>HOLY</span><span>ECCLESIAL</span></>,
  grenzelhoft: <span>GRENZELHOFT</span>,
  otava: <><span>COURT OF</span><span>OTAVA</span></>,
  zybantine: <><span>ZYBANTINE</span><span>EMPIRE</span></>,
  czwarteki: <><span>CZWARTEKI</span><span>COMMONWEALTH</span></>,
  hammerhold: <span>HAMMERHOLD</span>,
  gronn: <span>GRONN</span>,
  kazengun: <span>KAZENGUN</span>,
  naledi: <span>NALEDI</span>,
  etruscan: <><span>ETRUSCAN</span><span>ISLES</span></>,
};

const RIM_PREVIEW_STYLE: Record<string, React.CSSProperties> = {
  simple: { border: '8px solid #2c1a0e' },
  ornate: { border: '12px double #8b6914', boxShadow: 'inset 0 0 14px #c9a84c' },
  royal: { border: '10px solid #4a1a6e', boxShadow: 'inset 0 0 16px #7a3db5' },
  inquisition: { border: '10px solid #6b0000', boxShadow: 'inset 0 0 14px #8b0000' },
};

export const FaxPanel = (props) => {
  const { act, data } = useBackend<Data>();
  const { hermes_list, player_list, master_exists, letter_history } = data;

  const [activePage, setActivePage] = useState<'send' | 'archive'>('send');
  const [archiveFilter, setArchiveFilter] = useState<ArchiveFilter>('all');
  const [previewId, setPreviewId] = useState<number | null>(null);
  const [sendMode, setSendMode] = useState<SendMode>('player');
  const [sender, setSender] = useState('');
  const [body, setBody] = useState('');
  const [previewBody, setPreviewBody] = useState('');
  const [previewDirty, setPreviewDirty] = useState(false);
  const [stamp, setStamp] = useState('none');
  const [rim, setRim] = useState('none');
  const [itemPath, setItemPath] = useState('');
  const [itemName, setItemName] = useState('');
  const [itemDesc, setItemDesc] = useState('');
  const [packageSize, setPackageSize] = useState(0); // 0 = auto
  // Holds the recipient's ckey; the server resolves their current name when sending.
  const [playerRecipient, setPlayerRecipient] = useState(
    player_list?.[0]?.ckey || '',
  );
  const [hermesNum, setHermesNum] = useState<number>(
    hermes_list?.[0]?.num ?? 1,
  );

  // Keep the selection in step with what the dropdown shows. A <select> whose value
  // isn't among its options displays the first option while state still holds the stale one.
  useEffect(() => {
    if (!player_list?.some((p) => p.ckey === playerRecipient)) {
      setPlayerRecipient(player_list?.[0]?.ckey || '');
    }
  }, [player_list, playerRecipient]);

  useEffect(() => {
    if (!hermes_list?.some((h) => h.num === hermesNum)) {
      setHermesNum(hermes_list?.[0]?.num ?? 1);
    }
  }, [hermes_list, hermesNum]);

  const filteredHistory = useMemo(
    () => (letter_history || []).filter(
      (entry) => archiveFilter === 'all' || entry.kind === archiveFilter,
    ),
    [letter_history, archiveFilter],
  );

  const trimmedSender = sender.trim();
  const trimmedBody = body.trim();
  const trimmedItemPath = itemPath.trim();
  const trimmedItemName = itemName.trim();
  const trimmedItemDesc = itemDesc.trim();

  const canSend = useMemo(
    () => (trimmedBody.length > 0 || stamp !== 'none' || trimmedItemPath.length > 0)
      && trimmedSender.length > 0
      && (sendMode === 'hermes'
        ? hermes_list?.length > 0
        : sendMode === 'bird'
          ? !!playerRecipient
          : master_exists && !!playerRecipient),
    [trimmedBody, stamp, trimmedItemPath, trimmedSender, sendMode, hermes_list, master_exists, playerRecipient],
  );

  useEffect(() => {
    setPreviewDirty(true);
  }, [body]);

  useEffect(() => {
    if (!previewDirty) {
      return;
    }
    const handle = setTimeout(() => {
      setPreviewBody(body);
      setPreviewDirty(false);
    }, 450);
    return () => clearTimeout(handle);
  }, [previewDirty, body]);

  const updatePreview = () => {
    setPreviewBody(body);
    setPreviewDirty(false);
  };

  const previewHtml = useMemo(() => previewBody.replace(/\n/g, '<br>'), [previewBody]);

  // Shared by the by-name and messenger bird modes.
  const playerSelect = player_list?.length > 0 ? (
    <select
      style={{ width: '100%', padding: '2px' }}
      value={playerRecipient}
      onChange={(e) =>
        setPlayerRecipient(
          (e.target as HTMLSelectElement).value,
        )
      }
    >
      {player_list.map((player) => (
        <option key={player.ckey} value={player.ckey}>
          {player.name} ({player.ckey})
        </option>
      ))}
    </select>
  ) : (
    <Box color="average">No players online.</Box>
  );

  return (
    <Window width={900} height={760} title="Admin Fax Panel">
      <Window.Content scrollable>
        <Stack vertical fill>
          <Stack.Item>
            <Tabs>
              <Tabs.Tab
                selected={activePage === 'send'}
                onClick={() => setActivePage('send')}
              >
                Send Letter
              </Tabs.Tab>
              <Tabs.Tab
                selected={activePage === 'archive'}
                onClick={() => setActivePage('archive')}
              >
                Letter Archive
              </Tabs.Tab>
            </Tabs>
          </Stack.Item>

          {activePage === 'archive' ? (
            <Stack.Item>
              <Section title="Letter Archive">
                <Stack>
                  <Stack.Item>
                    <Button icon="sync" onClick={() => act('refresh')}>
                      Refresh
                    </Button>
                  </Stack.Item>
                  <Stack.Item grow>
                    <Tabs>
                      <Tabs.Tab
                        selected={archiveFilter === 'all'}
                        onClick={() => setArchiveFilter('all')}
                      >
                        All
                      </Tabs.Tab>
                      <Tabs.Tab
                        selected={archiveFilter === 'player'}
                        onClick={() => setArchiveFilter('player')}
                      >
                        Player
                      </Tabs.Tab>
                      <Tabs.Tab
                        selected={archiveFilter === 'admin'}
                        onClick={() => setArchiveFilter('admin')}
                      >
                        Admin
                      </Tabs.Tab>
                    </Tabs>
                  </Stack.Item>
                </Stack>
                <Box mt={1}>
                  {filteredHistory.length === 0 ? (
                    <Box color="label" italic>
                      No letters have been sent yet.
                    </Box>
                  ) : (
                    filteredHistory.map((entry) => (
                      <Box
                        key={entry.id}
                        className="candystripe"
                        p={1}
                        mb={1}
                        style={{
                          border: '1px solid rgba(255, 255, 255, 0.08)',
                          borderRadius: '4px',
                          whiteSpace: 'pre-wrap',
                          wordBreak: 'break-word',
                        }}
                      >
                        <Box bold>
                          <Box
                            inline
                            mr={1}
                            px={0.5}
                            color={entry.kind === 'admin' ? 'average' : 'good'}
                          >
                            [{entry.kind === 'admin' ? 'Admin' : 'Player'}]
                          </Box>
                          {entry.courier === 'bird' && (
                            <Box inline mr={1} px={0.5} color="teal">
                              [Messenger Bird]
                            </Box>
                          )}
                          From: {entry.sender || 'Anonymous'}
                        </Box>
                        <Box color="label" fontSize="0.85em">
                          {entry.kind === 'admin' ? 'Sent by admin' : 'Sender ckey'}: {entry.sender_ckey || 'unknown'}
                        </Box>
                        <Box bold>
                          To: {entry.recipient || 'Unknown'}
                        </Box>
                        <Box color="label" fontSize="0.85em">
                          Recipient ckey: {entry.recipient_ckey || 'unknown'}
                        </Box>
                        {entry.contents && (
                          <Box mt={0.5}>
                            Package contents: {entry.contents.length > 0 ? entry.contents.join(', ') : 'nothing'}
                            {entry.item_path && (
                              <Box inline ml={1} color="label" style={{ fontFamily: 'monospace' }}>
                                ({entry.item_path})
                              </Box>
                            )}
                          </Box>
                        )}
                        <Box mt={1}>
                          <Button
                            compact
                            icon="file-alt"
                            onClick={() => setPreviewId(previewId === entry.id ? null : entry.id)}
                          >
                            {previewId === entry.id ? 'Hide Preview' : 'Preview Letter'}
                          </Button>
                        </Box>
                        {previewId === entry.id && (
                          <Box mt={1} style={{ border: '1px solid #8f7142', borderRadius: '4px', overflow: 'hidden' }}>
                            <Box
                              style={{
                                background: '#fdf6e3',
                                color: '#2c1a0e',
                                padding: '12px',
                                fontFamily: 'serif',
                                minHeight: '80px',
                                lineHeight: 1.5,
                              }}
                            >
                              <Box
                                style={{
                                  fontStyle: 'italic',
                                  color: '#5a3e1b',
                                  borderBottom: '1px solid #c8aa7a',
                                  paddingBottom: '4px',
                                  marginBottom: '6px',
                                }}
                              >
                                From: {entry.sender || 'Anonymous'}
                              </Box>
                              {entry.is_html ? (
                                <Box
                                  dangerouslySetInnerHTML={{
                                    __html: entry.body || '(empty letter)',
                                  }}
                                />
                              ) : (
                                // Player-written: rendered as text so their HTML can't run in an admin's panel.
                                <Box style={{ whiteSpace: 'pre-wrap' }}>
                                  {entry.body || '(empty letter)'}
                                </Box>
                              )}
                            </Box>
                          </Box>
                        )}
                      </Box>
                    ))
                  )}
                </Box>
              </Section>
            </Stack.Item>
          ) : (
            <>
              <Stack.Item>
                <Section title="Sender">
                  <LabeledList>
                    <LabeledList.Item label="From">
                      <input
                        style={{ width: '100%', padding: '2px 4px' }}
                        placeholder="e.g. The Grand Duke, Anonymous..."
                        value={sender}
                        onChange={(e) => setSender((e.target as HTMLInputElement).value)}
                      />
                    </LabeledList.Item>
                  </LabeledList>
                </Section>
              </Stack.Item>

              <Stack.Item>
                <Section title="Recipient">
                  <Stack>
                    <Stack.Item>
                      <Button
                        selected={sendMode === 'player'}
                        onClick={() => setSendMode('player')}
                      >
                        By Player Name
                      </Button>
                    </Stack.Item>
                    <Stack.Item>
                      <Button
                        selected={sendMode === 'hermes'}
                        onClick={() => setSendMode('hermes')}
                      >
                        By HERMES #
                      </Button>
                    </Stack.Item>
                    <Stack.Item>
                      <Button
                        selected={sendMode === 'bird'}
                        onClick={() => setSendMode('bird')}
                      >
                        By Messenger Bird
                      </Button>
                    </Stack.Item>
                    <Stack.Item>
                      <Button icon="sync" onClick={() => act('refresh')}>
                        Refresh
                      </Button>
                    </Stack.Item>
                  </Stack>
                  <Box mt={1}>
                    {sendMode === 'bird' ? (
                      <>
                        {playerSelect}
                        <Box mt={0.5} color="label">
                          A messenger bird drops it straight into their hands, wherever they are.
                        </Box>
                      </>
                    ) : sendMode === 'player' ? (
                      master_exists ? (
                        playerSelect
                      ) : (
                        <Box color="bad">Master mailer is offline — cannot send by name.</Box>
                      )
                    ) : hermes_list?.length > 0 ? (
                      <select
                        style={{ width: '100%', padding: '2px' }}
                        value={hermesNum}
                        onChange={(e) =>
                          setHermesNum(
                            Number((e.target as HTMLSelectElement).value),
                          )
                        }
                      >
                        {hermes_list.map((h) => (
                          <option key={h.num} value={h.num}>
                            #{h.num}
                            {h.tag ? ` — ${h.tag}` : ''}
                          </option>
                        ))}
                      </select>
                    ) : (
                      <Box color="bad">No HERMES machines on this map.</Box>
                    )}
                  </Box>
                </Section>
              </Stack.Item>

              <Stack.Item>
                <Section title="Letter Body">
                  <Box mb={1}>
                    <Button
                      icon="sync"
                      color={previewDirty ? 'average' : undefined}
                      onClick={updatePreview}>
                      Update Preview
                    </Button>
                  </Box>
                  <TextArea
                    height="200px"
                    width="100%"
                    style={{ display: 'block', boxSizing: 'border-box' }}
                    value={body}
                    onChange={(value: string) => setBody(value)}
                    placeholder="Write your letter here. HTML is supported: &lt;b&gt;bold&lt;/b&gt;, &lt;i&gt;italic&lt;/i&gt;, &lt;br&gt;. Shift+Enter for new lines."
                  />
                </Section>
              </Stack.Item>

              <Stack.Item>
                <Stack>
                  <Stack.Item grow>
                    <Section title="Wax Stamp">
                      <Stack vertical>
                        {STAMPS.map((s) => (
                          <Stack.Item key={s.key}>
                            <Button
                              fluid
                              selected={stamp === s.key}
                              onClick={() => setStamp(s.key)}
                            >
                              {s.label}
                            </Button>
                          </Stack.Item>
                        ))}
                      </Stack>
                    </Section>
                  </Stack.Item>
                  <Stack.Item grow>
                    <Section title="Letter Rim">
                      <Stack vertical>
                        {RIMS.map((r) => (
                          <Stack.Item key={r.key}>
                            <Button
                              fluid
                              selected={rim === r.key}
                              onClick={() => setRim(r.key)}
                            >
                              {r.label}
                            </Button>
                          </Stack.Item>
                        ))}
                      </Stack>
                    </Section>
                  </Stack.Item>
                </Stack>
              </Stack.Item>

              <Stack.Item>
                <Section title="Preview">
                  <Box style={rim !== 'none' ? RIM_PREVIEW_STYLE[rim] : {}}>
                    <Box
                      style={{
                        background: '#fdf6e3',
                        padding: '12px',
                        fontFamily: 'serif',
                        minHeight: '80px',
                      }}
                    >
                      {sender && (
                        <Box
                          style={{
                            fontStyle: 'italic',
                            color: '#5a3e1b',
                            borderBottom: '1px solid #c8aa7a',
                            paddingBottom: '4px',
                            marginBottom: '6px',
                          }}
                        >
                          From: {sender}
                        </Box>
                      )}
                      {body && (
                        <Box
                          color="black"
                          style={{ fontFamily: 'serif' }}
                          dangerouslySetInnerHTML={{ __html: previewHtml }}
                        />
                      )}
                      {stamp !== 'none' && (
                        <Box textAlign="center" mt={1}>
                          <span style={STAMP_PREVIEW_STYLE[stamp]}>
                            {STAMP_LABELS[stamp]}
                          </span>
                        </Box>
                      )}
                      {!sender && !body && stamp === 'none' && (
                        <Box color="grey" italic>
                          Nothing to preview.
                        </Box>
                      )}
                    </Box>
                  </Box>
                </Section>
              </Stack.Item>

              <Stack.Item>
                <Section title="Parcel Item (Optional)">
                  <LabeledList>
                    <LabeledList.Item label="Item Path">
                      <input
                        style={{ width: '100%', padding: '2px 4px', fontFamily: 'monospace' }}
                        placeholder="e.g. /obj/item/coin/gold"
                        value={itemPath}
                        onChange={(e) => setItemPath((e.target as HTMLInputElement).value)}
                      />
                    </LabeledList.Item>
                    {trimmedItemPath && (
                      <>
                        <LabeledList.Item label="Item Name">
                          <input
                            style={{ width: '100%', padding: '2px 4px' }}
                            placeholder="Override item name (blank = keep default)"
                            value={itemName}
                            onChange={(e) => setItemName((e.target as HTMLInputElement).value)}
                          />
                        </LabeledList.Item>
                        <LabeledList.Item label="Item Desc">
                          <input
                            style={{ width: '100%', padding: '2px 4px' }}
                            placeholder="Override item description (blank = keep default)"
                            value={itemDesc}
                            onChange={(e) => setItemDesc((e.target as HTMLInputElement).value)}
                          />
                        </LabeledList.Item>
                        <LabeledList.Item label="Package Size">
                          <select
                            style={{ padding: '2px' }}
                            value={packageSize}
                            onChange={(e) => setPackageSize(Number((e.target as HTMLSelectElement).value))}
                          >
                            <option value={0}>Auto (from item)</option>
                            <option value={1}>1 — Tiny</option>
                            <option value={2}>2 — Small</option>
                            <option value={3}>3 — Normal</option>
                            <option value={4}>4 — Bulky</option>
                            <option value={5}>5 — Huge</option>
                            <option value={6}>6 — Gigantic</option>
                          </select>
                        </LabeledList.Item>
                        <LabeledList.Item label="">
                          <Box color="average">
                            The letter (if any) will be attached as a readable note inside the package.
                          </Box>
                        </LabeledList.Item>
                      </>
                    )}
                  </LabeledList>
                </Section>
              </Stack.Item>

              <Divider />

              <Stack.Item textAlign="right">
                <Button
                  color="good"
                  disabled={!canSend}
                  onClick={() =>
                    act('send', {
                      sender,
                      body,
                      stamp,
                      rim,
                      send_mode: sendMode,
                      recipient_ckey: playerRecipient,
                      hermes_num: hermesNum,
                      item_path: trimmedItemPath,
                      item_name: trimmedItemName,
                      item_desc: trimmedItemDesc,
                      package_size: packageSize,
                    })
                  }
                >
                  {trimmedItemPath ? 'Send Parcel' : 'Send Letter'}
                </Button>
              </Stack.Item>
            </>
          )}
        </Stack>
      </Window.Content>
    </Window>
  );
};
