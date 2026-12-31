// Polyfills and compatibility ------------------------------------------------
var decoder = decodeURIComponent || unescape;
if (!Array.prototype.includes) {
  Array.prototype.includes = function (thing) {
    for (var i = 0; i < this.length; i++) {
      if (this[i] == thing) return true;
    }
    return false;
  };
}
if (!String.prototype.trim) {
  String.prototype.trim = function () {
    return this.replace(/^[\s\uFEFF\xA0]+|[\s\uFEFF\xA0]+$/g, '');
  };
}

// Status panel implementation ------------------------------------------------
//status_tab_parts expects a list to be returned, to which we'll send a list within a list
//with just "loading" to not appear broken.
var status_tab_parts = [['Loading...']];
var stats_tab_parts = [];
var current_tab = null;
//mc_tab_parts expects a list to be returned, to which we'll send a list within a list
//with just "loading" to not appear broken.
var mc_tab_parts = [['Loading...']];
var href_token = null;
var verb_tabs = [];
var verbs = [['', '']]; // list with a list inside
var verbSearch = '';
var lastVerbCat = '';
var emoteFavourites = [];
var emoteFavouritesOnly = false;
var emoteStarsUnlocked = true;
var emoteStateLoaded = false;

function save_emote_state(key, value) {
  try {
    window.hubStorage.setItem(key, String(value));
  } catch (e) {}
}

function load_emote_state() {
  emoteStateLoaded = true;
  try {
    Promise.all([
      window.hubStorage.getItem('statbrowser-emote-stars'),
      window.hubStorage.getItem('statbrowser-emote-favourites-only'),
    ])
      .then(([stars, favouritesOnly]) => {
        emoteStarsUnlocked = stars !== 'false';
        emoteFavouritesOnly = favouritesOnly === 'true';
        if (is_emote_tab(current_tab)) draw_verbs(current_tab);
      })
      .catch(() => {});
  } catch (e) {}
}
var changelogUnread = false;
var verbsReceived = false;
var tickets = [];
var unhandledTickets = 0;
var sdql2 = [];
var permanent_tabs = []; // tabs that won't be cleared by wipes
var turfcontents = [];
var turfname = '';
var imageRetryDelay = 500;
var imageRetryLimit = 10;
var menu = document.getElementById('menu');
var statcontentdiv = document.getElementById('statcontent');
statcontentdiv.addEventListener('mouseover', (e) => {
  var item =
    e.target.closest && e.target.closest('.grid-item, .turf-entry');
  if (!item) return;
  var text = item.querySelector('.grid-item-text, .turf-name');
  item.classList.toggle(
    'truncated',
    !!text && text.scrollWidth > text.clientWidth,
  );
});
var storedimages = [];
var southedimages = {};
var split_admin_tabs = false;

function admin_split_name(section) {
  return section === 'Preferences' ? 'Admin Prefs' : section;
}
//The 'default' tab that everyone should have, that we swap to if the tab you're on is deleted or anything similar.
var defaultTab = 'Round Info';

// Any BYOND commands that could result in the client's focus changing go through this
// to ensure that when we relinquish our focus, we don't do it after the result of
// a command has already taken focus for itself.
function run_after_focus(callback) {
  setTimeout(callback, 0);
}

function update_ticket_badge(button) {
  if (unhandledTickets) button.dataset.count = unhandledTickets;
  else delete button.dataset.count;
}

function createStatusTab(name) {
  if (name.indexOf('.') != -1) {
    var splitName = name.split('.');
    if (split_admin_tabs && splitName[0] === 'Admin') name = admin_split_name(splitName[1]);
    else name = splitName[0];
  }
  if (document.getElementById(name) || name.trim() == '') {
    return;
  }
  if (!verb_tabs.includes(name) && !permanent_tabs.includes(name)) {
    return;
  }
  var button = document.createElement('DIV');
  button.onclick = function () {
    tab_change(name);
    this.blur();
    statcontentdiv.focus();
  };
  button.id = name;
  button.textContent = name;
  button.className = 'button';
  if (name == 'OOC' && changelogUnread) button.classList.add('unread');
  if (name == 'Tickets') update_ticket_badge(button);
  //ORDERING ALPHABETICALLY
  button.style.order =
    { 'Round Info': 1, Stats: 2, MC: 3 }[name] || name.charCodeAt(0);
  //END ORDERING
  menu.appendChild(button);
  SendTabToByond(name);
}

function removeStatusTab(name) {
  if (!document.getElementById(name) || permanent_tabs.includes(name)) {
    return;
  }
  for (var i = verb_tabs.length - 1; i >= 0; --i) {
    if (verb_tabs[i] == name) {
      verb_tabs.splice(i, 1);
    }
  }
  menu.removeChild(document.getElementById(name));
  TakeTabFromByond(name);
}

function sortVerbs() {
  verbs.sort((a, b) => {
    var selector = a[0] == b[0] ? 1 : 0;
    if (a[selector].toUpperCase() < b[selector].toUpperCase()) {
      return 1;
    } else if (a[selector].toUpperCase() > b[selector].toUpperCase()) {
      return -1;
    }
    return 0;
  });
}

function addPermanentTab(name) {
  if (!permanent_tabs.includes(name)) {
    permanent_tabs.push(name);
  }
  createStatusTab(name);
}

function removePermanentTab(name) {
  for (var i = permanent_tabs.length - 1; i >= 0; --i) {
    if (permanent_tabs[i] == name) {
      permanent_tabs.splice(i, 1);
    }
  }
  removeStatusTab(name);
}

function checkStatusTab() {
  for (var i = 0; i < menu.children.length; i++) {
    if (
      !verb_tabs.includes(menu.children[i].id) &&
      !permanent_tabs.includes(menu.children[i].id)
    ) {
      menu.removeChild(menu.children[i]);
    }
  }
}

function remove_verb(v) {
  var verb_to_remove = v; // to_remove = [verb:category, verb:name]
  for (var i = verbs.length - 1; i >= 0; i--) {
    var part_to_remove = verbs[i];
    if (part_to_remove[1] == verb_to_remove[1]) {
      verbs.splice(i, 1);
    }
  }
}

function check_verbs() {
  for (var v = verb_tabs.length - 1; v >= 0; v--) {
    verbs_cat_check(verb_tabs[v]);
  }
}

function verbs_cat_check(cat) {
  var tabCat = cat;
  if (cat.indexOf('.') != -1) {
    var splitName = cat.split('.');
    if (split_admin_tabs && splitName[0] === 'Admin') tabCat = admin_split_name(splitName[1]);
    else tabCat = splitName[0];
  }
  var verbs_in_cat = 0;
  var verbcat = '';
  if (!verb_tabs.includes(tabCat)) {
    removeStatusTab(tabCat);
    return;
  }
  for (var v = 0; v < verbs.length; v++) {
    var part = verbs[v];
    verbcat = part[0];
    if (verbcat.indexOf('.') != -1) {
      var splitName = verbcat.split('.');
      if (split_admin_tabs && splitName[0] === 'Admin') verbcat = admin_split_name(splitName[1]);
      else verbcat = splitName[0];
    }
    if (verbcat != tabCat || verbcat.trim() == '') {
    } else {
      verbs_in_cat = 1;
      break; // we only need one
    }
  }
  if (verbs_in_cat != 1) {
    removeStatusTab(tabCat);
    if (current_tab == tabCat) tab_change(defaultTab);
  }
}

function findVerbindex(name, verblist) {
  for (var i = 0; i < verblist.length; i++) {
    var part = verblist[i];
    if (part[1] == name) return i;
  }
}
function wipe_verbs() {
  verbs = [['', '']];
  verb_tabs = [];
  checkStatusTab(); // remove all empty verb tabs
}

function update_verbs() {
  wipe_verbs();
  Byond.sendMessage('Update-Verbs');
}

function SendTabsToByond() {
  var tabstosend = [];
  tabstosend = tabstosend.concat(permanent_tabs, verb_tabs);
  for (var i = 0; i < tabstosend.length; i++) {
    SendTabToByond(tabstosend[i]);
  }
}

function SendTabToByond(tab) {
  Byond.sendMessage('Send-Tabs', { tab: tab });
}

//Byond can't have this tab anymore since we're removing it
function TakeTabFromByond(tab) {
  Byond.sendMessage('Remove-Tabs', { tab: tab });
}

function tab_change(tab) {
  if (tab == current_tab) return;
  if (document.getElementById(current_tab))
    document.getElementById(current_tab).className = 'button'; // disable active on last button
  current_tab = tab;
  set_byond_tab(tab);
  if (document.getElementById(tab))
    document.getElementById(tab).className = 'button active'; // make current button active
  var verb_tabs_thingy = verb_tabs.includes(tab);
  statcontentdiv.className = 'statcontent';
  if (tab == 'Round Info') {
    draw_status();
  } else if (tab == 'Stats') {
    draw_stats();
  } else if (tab == 'MC') {
    draw_mc();
  } else if (verb_tabs_thingy) {
    draw_verbs(tab);
  } else if (tab == 'Debug Stat Panel') {
    draw_debug();
  } else if (tab == 'Tickets') {
    draw_tickets();
  } else if (tab == 'SDQL2') {
    draw_sdql2();
  } else if (tab == turfname) {
    draw_listedturf();
  } else {
    statcontentdiv.textContext = 'Loading...';
  }
  Byond.winset(Byond.windowId, {
    'is-visible': true,
  });
}

function set_byond_tab(tab) {
  Byond.sendMessage('Set-Tab', { tab: tab });
}

function draw_debug() {
  statcontentdiv.textContent = '';
  var wipeverbstabs = document.createElement('div');
  var link = document.createElement('a');
  link.onclick = () => {
    wipe_verbs();
  };
  link.textContent = 'Wipe All Verbs';
  wipeverbstabs.appendChild(link);
  document.getElementById('statcontent').appendChild(wipeverbstabs);
  var wipeUpdateVerbsTabs = document.createElement('div');
  var updateLink = document.createElement('a');
  updateLink.onclick = () => {
    update_verbs();
  };
  updateLink.textContent = 'Wipe and Update All Verbs';
  wipeUpdateVerbsTabs.appendChild(updateLink);
  document.getElementById('statcontent').appendChild(wipeUpdateVerbsTabs);
  var text = document.createElement('div');
  text.textContent = 'Verb Tabs:';
  document.getElementById('statcontent').appendChild(text);
  var table1 = document.createElement('table');
  for (var i = 0; i < verb_tabs.length; i++) {
    var part = verb_tabs[i];
    // Hide subgroups except admin subgroups if they are split
    if (verb_tabs[i].lastIndexOf('.') != -1) {
      var splitName = verb_tabs[i].split('.');
      if (split_admin_tabs && splitName[0] === 'Admin') part = admin_split_name(splitName[1]);
      else continue;
    }
    var tr = document.createElement('tr');
    var td1 = document.createElement('td');
    td1.textContent = part;
    var a = document.createElement('a');
    a.onclick = ((part) => () => {
      removeStatusTab(part);
    })(part);
    a.textContent = ' Delete Tab ' + part;
    td1.appendChild(a);
    tr.appendChild(td1);
    table1.appendChild(tr);
  }
  document.getElementById('statcontent').appendChild(table1);
  var header2 = document.createElement('div');
  header2.textContent = 'Verbs:';
  document.getElementById('statcontent').appendChild(header2);
  var table2 = document.createElement('table');
  for (var v = 0; v < verbs.length; v++) {
    var part2 = verbs[v];
    var trr = document.createElement('tr');
    var tdd1 = document.createElement('td');
    tdd1.textContent = part2[0];
    var tdd2 = document.createElement('td');
    tdd2.textContent = part2[1];
    trr.appendChild(tdd1);
    trr.appendChild(tdd2);
    table2.appendChild(trr);
  }
  document.getElementById('statcontent').appendChild(table2);
  var text3 = document.createElement('div');
  text3.textContent = 'Permanent Tabs:';
  document.getElementById('statcontent').appendChild(text3);
  var table3 = document.createElement('table');
  for (var i = 0; i < permanent_tabs.length; i++) {
    var part3 = permanent_tabs[i];
    var trrr = document.createElement('tr');
    var tddd1 = document.createElement('td');
    tddd1.textContent = part3;
    trrr.appendChild(tddd1);
    table3.appendChild(trrr);
  }
  document.getElementById('statcontent').appendChild(table3);
}

function draw_status() {
  if (!document.getElementById('Round Info')) {
    createStatusTab('Round Info');
    current_tab = 'Round Info';
  }
  statcontentdiv.textContent = '';
  let lastdiv;
  const table = document.createElement('table');
  for (let i = 0; i < status_tab_parts.length; i++) {
    const part = status_tab_parts[i];
    // status tab elements can be a simple string, or an array with instructions
    if (!Array.isArray(part)) {
      // if it's a string, just make a div and slap the text in it
      const div = document.createElement('div');
      lastdiv = div;
      if (part.trim() === '') {
        table.appendChild(document.createElement('br'));
      } else {
        div.textContent = part;
        table.appendChild(div);
      }
      continue;
    }

    // complex handling needed
    let div;
    const base = part[0].trim();
    if (base === 'tod') {
      div = document.createElement('div');
      lastdiv = div;
      const todText = part[2];
      let todWord;
      let todIdx;
      if (part[3]) {
        todWord = part[3];
        todIdx = todText.lastIndexOf(todWord);
      } else {
        todWord = part[1].charAt(0).toUpperCase() + part[1].slice(1);
        todIdx = todText.indexOf(todWord);
        if (todWord === 'Dae') todIdx = todText.indexOf(todWord, todIdx + 1);
      }
      if (todIdx === -1) {
        div.textContent = todText;
      } else {
        div.appendChild(document.createTextNode(todText.slice(0, todIdx)));
        const todSpan = document.createElement('span');
        todSpan.className = 'tod-' + part[1];
        todSpan.textContent = todWord;
        div.appendChild(todSpan);
        div.appendChild(
          document.createTextNode(todText.slice(todIdx + todWord.length)),
        );
      }
      table.appendChild(div);
      continue;
    }
    if (base === 'load' || base === 'god') {
      div = document.createElement('div');
      lastdiv = div;
      if (part[3] !== undefined) {
        div.appendChild(document.createTextNode(part[2]));
        const loadSpan = document.createElement('span');
        loadSpan.className = base + '-' + part[1];
        loadSpan.textContent = part[3];
        div.appendChild(loadSpan);
      } else {
        div.className = base + '-' + part[1];
        div.textContent = part[2];
      }
      table.appendChild(div);
      continue;
    }
    // 'same_line' = append the following content to the last div created
    // as a link, rather than creating a new div
    if (base === 'same_line') {
      const a = document.createElement('a');
      a.href = 'byond://?' + part[2];
      a.textContent = part[1];
      lastdiv.appendChild(a);
    } else {
      div = document.createElement('div');
      lastdiv = div;
    }

    // '' = newline
    if (base === '') {
      table.appendChild(document.createElement('br'));
      // 'img' = display an image with optional caption
    } else if (base === 'img') {
      if (part.length > 3) {
        const img_with_caption_table = document.createElement('table');
        const mainrow = document.createElement('tr');
        const img = document.createElement('img');
        img.src = part[1];
        img.alt = part[2];
        img.title = part[2];
        const img_td = document.createElement('td');
        img_td.appendChild(img);
        mainrow.appendChild(img_td);
        const caption_td = document.createElement('td');
        caption_td.textContent = part[3];
        caption_td.title = part.length > 4 ? part[4] : '';
        mainrow.appendChild(caption_td);
        img_with_caption_table.appendChild(mainrow);
        table.appendChild(img_with_caption_table);
      } else {
        const img = document.createElement('img');
        img.src = part[1];
        img.alt = part[2];
        div.appendChild(img);
        table.appendChild(div);
      }
      // default = interpret it as a link
    } else {
      div.textContent = part[0];
      if (part[2]) {
        const a = document.createElement('a');
        a.href = 'byond://?' + part[2];
        a.textContent = part[1];
        div.appendChild(a);
      }
      table.appendChild(div);
    }
  }
  document.getElementById('statcontent').appendChild(table);
  if (verb_tabs.length == 0 || !verbs) {
    Byond.command('Fix-Stat-Panel');
  }
}

function draw_mc() {
  statcontentdiv.textContent = '';
  statcontentdiv.className = 'mcstatcontent';
  var table = document.createElement('table');
  for (var i = 0; i < mc_tab_parts.length; i++) {
    var part = mc_tab_parts[i];
    var tr = document.createElement('tr');
    var td0 = document.createElement('td');
    td0.className = 'monospace';
    td0.textContent = part[0];
    var td1 = document.createElement('td');
    td1.textContent = part[1];
    var td2 = document.createElement('td');
    if (part[3]) {
      var a = document.createElement('a');
      a.href =
        'byond://?_src_=vars;admin_token=' + href_token + ';Vars=' + part[3];
      a.textContent = part[2];
      td2.appendChild(a);
    } else if (part[4]) {
      var a = document.createElement('a');
      a.href = '#';
      a.onclick = make_verb_onclick(part[4]);
      a.textContent = part[2];
      td2.appendChild(a);
    } else {
      td2.textContent = part[2];
    }
    tr.appendChild(td0);
    tr.appendChild(td1);
    tr.appendChild(td2);
    table.appendChild(tr);
  }
  document.getElementById('statcontent').appendChild(table);
}

function remove_tickets() {
  if (tickets) {
    tickets = [];
    removePermanentTab('Tickets');
    if (current_tab == 'Tickets') tab_change(defaultTab);
  }
  checkStatusTab();
}

function remove_sdql2() {
  if (sdql2) {
    sdql2 = [];
    removePermanentTab('SDQL2');
    if (current_tab == 'SDQL2') tab_change(defaultTab);
  }
  checkStatusTab();
}

function iconError(e) {
  if (current_tab != turfname) {
    return;
  }
  // Retry only the failed node in place. Rebuilding the whole grid here used to
  // reset every node's data-attempts to 0, so the retry cap never accrued and N
  // dead icons spun up N full-grid rebuilds every tick. Keeping the node lets the
  // cap actually terminate.
  var node = e.target;
  setTimeout(() => {
    if (current_tab != turfname) {
      return;
    }
    var current_attempts = Number(node.getAttribute('data-attempts')) || 0;
    if (current_attempts > imageRetryLimit) {
      return;
    }
    var src = node.src.split('#')[0].replace(/[?&]r=\d+$/, '');
    node.src = null;
    node.src =
      src + (src.indexOf('?') == -1 ? '?' : '&') + 'r=' + current_attempts;
    node.setAttribute('data-attempts', current_attempts + 1);
  }, imageRetryDelay);
}

function iconLoad(e) {
  var node = e.target;
  if (!/[?&]dir=(?!2(?:&|$))\d+/.test(node.src) || !icon_is_empty(node)) {
    return;
  }
  var src = node.src.replace(/([?&]dir=)\d+/, (match, key) => key + '2');
  southedimages[node.getAttribute('data-origin')] = src;
  node.src = src;
}

function icon_is_empty(img) {
  if (!img.naturalWidth || !img.naturalHeight) {
    return true;
  }
  try {
    var canvas = document.createElement('canvas');
    canvas.width = img.naturalWidth;
    canvas.height = img.naturalHeight;
    var context = canvas.getContext('2d');
    context.drawImage(img, 0, 0);
    var pixels = context.getImageData(0, 0, canvas.width, canvas.height).data;
    for (var i = 3; i < pixels.length; i += 4) {
      if (pixels[i]) {
        return false;
      }
    }
    return true;
  } catch (err) {
    return false;
  }
}

var turfDrag = null;

function turf_href(ref, e) {
  var href = 'byond://?src=' + ref;
  if (e.shiftKey) href += ';statpanel_item_shiftclick=1';
  if (e.ctrlKey) href += ';statpanel_item_ctrlclick=1';
  if (e.altKey) href += ';statpanel_item_altclick=1';
  return href;
}

function turf_button(e) {
  return e.button == 1 ? 'middle' : e.button == 2 ? 'right' : 'left';
}

function turf_icon_offset(e, img) {
  if (!img || !img.classList || !img.classList.contains('turf-big-icon')) {
    return '';
  }
  var rect = img.getBoundingClientRect();
  var fx = (e.clientX - rect.left) / rect.width;
  var fy = 1 - (e.clientY - rect.top) / rect.height;
  if (fx < 0 || fx > 1 || fy < 0 || fy > 1) return '';
  return (
    ';statpanel_item_x=' + fx.toFixed(3) + ';statpanel_item_y=' + fy.toFixed(3)
  );
}

function turf_entry_at(e) {
  var el = document.elementFromPoint(e.clientX, e.clientY);
  return el && el.closest ? el.closest('.turf-entry') : null;
}

function end_turf_drag() {
  if (!turfDrag) return;
  document.body.classList.remove('turf-dragging');
  var over = document.querySelector('.turf-entry.drop-target');
  if (over) over.classList.remove('drop-target');
  turfDrag = null;
}

document.addEventListener('mousemove', (e) => {
  if (!turfDrag) return;
  if (!turfDrag.dragging) {
    if (
      Math.abs(e.clientX - turfDrag.x) + Math.abs(e.clientY - turfDrag.y) <
      5
    ) {
      return;
    }
    if (turfDrag.button == 'right') return;
    turfDrag.dragging = true;
    document.body.classList.add('turf-dragging');
  }
  var row = turf_entry_at(e);
  var old = document.querySelector('.turf-entry.drop-target');
  if (old && old != row) old.classList.remove('drop-target');
  if (row && row.dataset.ref && row.dataset.ref != turfDrag.ref) {
    row.classList.add('drop-target');
  }
});

document.addEventListener('mouseup', (e) => {
  if (!turfDrag) return;
  var drag = turfDrag;
  end_turf_drag();
  if (!drag.dragging) {
    window.location.href =
      turf_href(drag.ref, drag.event) +
      ';statpanel_item_click=' +
      drag.button +
      drag.offset;
    return;
  }
  var row = turf_entry_at(e);
  if (!row || !row.dataset.ref || row.dataset.ref == drag.ref) return;
  window.location.href =
    turf_href(drag.ref, drag.event) +
    ';statpanel_item_drop=' +
    row.dataset.ref +
    ';statpanel_item_button=' +
    drag.button +
    turf_icon_offset(e, document.elementFromPoint(e.clientX, e.clientY));
});

var turfSectionTitles = {
  mob: 'Creatures',
  furniture: 'Furniture',
  item: 'Items',
};

function draw_listedturf() {
  statcontentdiv.textContent = '';
  // Kill the native right-click menu and middle-click autoscroll, which
  // otherwise eat the button before navigation fires.
  var suppress = (e) => {
    if (e && e.preventDefault) e.preventDefault();
    return false;
  };
  var top = document.createElement('table');
  top.className = 'turf-grid';
  statcontentdiv.appendChild(top);
  var sections = {};
  for (var i = 0; i < turfcontents.length; i++) {
    var part = turfcontents[i];
    var section = part[4];
    var big = section == 'furniture';
    var container = top;
    if (section) {
      if (!sections[section]) {
        var title = document.createElement('div');
        title.className = 'turf-section-title';
        title.textContent = turfSectionTitles[section] || section;
        var grid = document.createElement('div');
        grid.className = big ? 'turf-big-grid' : 'turf-grid';
        sections[section] = [title, grid];
      }
      container = sections[section][1];
    }
    var iconsrc = part[2] || storedimages[part[1]];
    var row = document.createElement('div');
    row.className =
      'turf-entry' + (part[3] ? ' turf-self' : '') + (big ? ' turf-big' : '');
    row.setAttribute('data-fullname', part[0]);
    if (part[1]) {
      row.dataset.ref = part[1];
      row.onmousedown = (e) => {
        suppress(e);
        turfDrag = {
          ref: e.currentTarget.dataset.ref,
          button: turf_button(e),
          event: { shiftKey: e.shiftKey, ctrlKey: e.ctrlKey, altKey: e.altKey },
          offset: turf_icon_offset(e, e.target),
          x: e.clientX,
          y: e.clientY,
          dragging: false,
        };
        return false;
      };
    }
    row.oncontextmenu = suppress;
    if (iconsrc) {
      if (part[2]) {
        storedimages[part[1]] = part[2];
      }
      var img = document.createElement('img');
      img.setAttribute('data-origin', iconsrc);
      img.src = southedimages[iconsrc] || iconsrc;
      img.id = part[1];
      img.className = big ? 'turf-icon turf-big-icon' : 'turf-icon';
      img.draggable = false;
      img.onerror = iconError;
      img.onload = iconLoad;
      row.appendChild(img);
    } else {
      var placeholder = document.createElement('span');
      placeholder.className =
        'turf-icon turf-icon-placeholder' + (big ? ' turf-big-icon' : '');
      row.appendChild(placeholder);
    }
    if (!big) {
      var b = document.createElement('span');
      b.className = 'link turf-name';
      b.textContent = part[0];
      row.appendChild(b);
    }
    container.appendChild(row);
  }
  ['mob', 'furniture', 'item'].forEach((key) => {
    if (!sections[key]) return;
    statcontentdiv.appendChild(sections[key][0]);
    statcontentdiv.appendChild(sections[key][1]);
  });
}

function remove_listedturf() {
  removePermanentTab(turfname);
  checkStatusTab();
  storedimages = [];
  if (current_tab == turfname) {
    tab_change(defaultTab);
  }
}

function remove_mc() {
  removePermanentTab('MC');
  if (current_tab == 'MC') {
    tab_change(defaultTab);
  }
}

function draw_sdql2() {
  statcontentdiv.textContent = '';
  var table = document.createElement('table');
  for (var i = 0; i < sdql2.length; i++) {
    var part = sdql2[i];
    var tr = document.createElement('tr');
    var td1 = document.createElement('td');
    td1.textContent = part[0];
    var td2 = document.createElement('td');
    if (part[2]) {
      var a = document.createElement('a');
      a.href = 'byond://?src=' + part[2] + ';statpanel_item_click=left';
      a.textContent = part[1];
      td2.appendChild(a);
    } else {
      td2.textContent = part[1];
    }
    tr.appendChild(td1);
    tr.appendChild(td2);
    table.appendChild(tr);
  }
  document.getElementById('statcontent').appendChild(table);
}

function draw_tickets() {
  statcontentdiv.textContent = '';
  var table = document.createElement('table');
  if (!tickets) {
    return;
  }
  for (var i = 0; i < tickets.length; i++) {
    var part = tickets[i];
    var tr = document.createElement('tr');
    var td1 = document.createElement('td');
    td1.textContent = part[0];
    var td2 = document.createElement('td');
    if (part[2]) {
      var a = document.createElement('a');
      a.href =
        'byond://?_src_=holder;admin_token=' +
        href_token +
        ';ahelp=' +
        part[2] +
        ';ahelp_action=ticket;statpanel_item_click=left;action=ticket';
      a.textContent = part[1];
      td2.appendChild(a);
    } else if (part[3]) {
      var a = document.createElement('a');
      a.href = 'byond://?src=' + part[3] + ';statpanel_item_click=left';
      a.textContent = part[1];
      td2.appendChild(a);
    } else {
      td2.textContent = part[1];
    }
    tr.appendChild(td1);
    tr.appendChild(td2);
    table.appendChild(tr);
  }
  document.getElementById('statcontent').appendChild(table);
}

function is_emote_tab(cat) {
  return cat == 'Emotes';
}

function make_verb_onclick(command) {
  return () => {
    run_after_focus(() => {
      Byond.command(command);
    });
  };
}

function count_tab_verbs(cat) {
  var count = 0;
  for (var i = 0; i < verbs.length; i++) {
    var name = verbs[i][0];
    if (!verbs[i][1] || !name) continue;
    if (split_admin_tabs && name.lastIndexOf('.') != -1) {
      var splitName = name.split('.');
      if (splitName[0] === 'Admin') name = admin_split_name(splitName[1]);
    }
    if (
      name.lastIndexOf(cat, 0) != -1 &&
      (name.length == cat.length || name.charAt(cat.length) == '.')
    ) {
      count++;
    }
  }
  return count;
}

function draw_verbs(cat) {
  statcontentdiv.textContent = '';
  if (cat != lastVerbCat) {
    verbSearch = '';
    lastVerbCat = cat;
  }
  var verbSearchBox = document.createElement('input');
  verbSearchBox.type = 'text';
  verbSearchBox.className = 'verb-search';
  verbSearchBox.placeholder = 'Search verbs...';
  verbSearchBox.value = verbSearch;
  verbSearchBox.oninput = function () {
    verbSearch = this.value;
    filterVerbs();
  };
  var isEmotes = is_emote_tab(cat);
  var showSearch = count_tab_verbs(cat) >= 20;
  if (!showSearch) {
    verbSearch = '';
  }
  if (isEmotes) {
    if (!emoteStateLoaded) load_emote_state();
    var toolbar = document.createElement('div');
    toolbar.className = 'emote-toolbar';
    var toggle = document.createElement('div');
    toggle.className = 'emote-page-toggle';
    var pages = [
      ['All', false],
      ['Favourites', true],
    ];
    for (var p = 0; p < pages.length; p++) {
      var pageButton = document.createElement('button');
      pageButton.type = 'button';
      pageButton.className =
        'grid-item-text' + (emoteFavouritesOnly == pages[p][1] ? ' active' : '');
      pageButton.textContent = pages[p][0];
      pageButton.onclick = ((onlyFavourites) => () => {
        emoteFavouritesOnly = onlyFavourites;
        save_emote_state('statbrowser-emote-favourites-only', onlyFavourites);
        draw_verbs(current_tab);
      })(pages[p][1]);
      toggle.appendChild(pageButton);
    }
    var lockButton = document.createElement('button');
    lockButton.type = 'button';
    lockButton.className =
      'grid-item-text emote-lock' + (emoteStarsUnlocked ? ' active' : '');
    lockButton.title = emoteStarsUnlocked
      ? 'Hide favourite buttons'
      : 'Show favourite buttons';
    var lockIcon = document.createElement('i');
    lockIcon.className = emoteStarsUnlocked ? 'fas fa-lock-open' : 'fas fa-lock';
    lockButton.appendChild(lockIcon);
    lockButton.onclick = () => {
      emoteStarsUnlocked = !emoteStarsUnlocked;
      save_emote_state('statbrowser-emote-stars', emoteStarsUnlocked);
      draw_verbs(current_tab);
    };
    toggle.appendChild(lockButton);
    toolbar.appendChild(toggle);
    if (showSearch) {
      toolbar.appendChild(verbSearchBox);
    }
    statcontentdiv.appendChild(toolbar);
  } else if (showSearch) {
    statcontentdiv.appendChild(verbSearchBox);
  }
  var table = document.createElement('div');
  var additions = {}; // additional sub-categories to be rendered
  table.className = 'grid-container';
  sortVerbs();
  if (split_admin_tabs && cat.lastIndexOf('.') != -1) {
    var splitName = cat.split('.');
    if (splitName[0] === 'Admin') cat = admin_split_name(splitName[1]);
  }
  verbs.reverse(); // sort verbs backwards before we draw
  for (var i = 0; i < verbs.length; ++i) {
    var part = verbs[i];
    var name = part[0];
    if (split_admin_tabs && name.lastIndexOf('.') != -1) {
      var splitName = name.split('.');
      if (splitName[0] === 'Admin') name = admin_split_name(splitName[1]);
    }
    var command = part[1];

    if (
      command &&
      name.lastIndexOf(cat, 0) != -1 &&
      (name.length == cat.length || name.charAt(cat.length) == '.')
    ) {
      var subCat = name.lastIndexOf('.') != -1 ? name.split('.')[1] : null;
      if (subCat && !additions[subCat]) {
        var newTable = document.createElement('div');
        newTable.className = 'grid-container';
        additions[subCat] = newTable;
      }

      if (isEmotes) {
        (subCat ? additions[subCat] : table).appendChild(make_emote_cell(command));
        continue;
      }
      var a = document.createElement('a');
      a.href = '#';
      a.onclick = make_verb_onclick(command.replace(/\s/g, '-'));
      a.className = 'grid-item';
      a.setAttribute('data-label', command);
      if (command == 'Changelog' && changelogUnread) a.classList.add('unread');
      var t = document.createElement('span');
      t.textContent = command;
      t.className = 'grid-item-text';
      a.appendChild(t);
      (subCat ? additions[subCat] : table).appendChild(a);
    }
  }

  // Append base table to view
  var content = document.getElementById('statcontent');
  content.appendChild(table);

  // Append additional sub-categories if relevant
  for (var cat in additions) {
    if (Object.hasOwn(additions, cat)) {
      // do addition here
      var header = document.createElement('h3');
      header.textContent = cat;
      content.appendChild(header);
      content.appendChild(additions[cat]);
    }
  }
  filterVerbs();
}

function make_emote_cell(command) {
  var favourite = emoteFavourites.includes(command);
  var cell = document.createElement('div');
  cell.className = 'grid-item emote-cell';
  cell.setAttribute('data-label', command);
  var a = document.createElement('a');
  a.href = '#';
  a.className = 'grid-item-text emote-item-name';
  a.title = command;
  a.textContent = command;
  a.onclick = make_verb_onclick(command.replace(/\s/g, '-'));
  cell.appendChild(a);
  if (!emoteStarsUnlocked) return cell;
  var star = document.createElement('button');
  star.type = 'button';
  star.className = 'emote-star' + (favourite ? ' active' : '');
  star.title = favourite ? 'Remove from favourites' : 'Add to favourites';
  star.setAttribute('aria-pressed', favourite ? 'true' : 'false');
  star.textContent = '\u2605';
  star.onclick = function () {
    Byond.sendMessage('Emote-Favourite', { name: command });
  };
  cell.appendChild(star);
  return cell;
}

function filterVerbs() {
  var q = (verbSearch || '').toLowerCase();
  var items = document
    .getElementById('statcontent')
    .getElementsByClassName('grid-item');
  for (var i = 0; i < items.length; i++) {
    var label = items[i].getAttribute('data-label') || items[i].textContent;
    var show = !q || label.toLowerCase().indexOf(q) !== -1;
    if (
      show &&
      emoteFavouritesOnly &&
      items[i].classList.contains('emote-cell') &&
      !emoteFavourites.includes(label)
    ) {
      show = false;
    }
    items[i].style.display = show ? '' : 'none';
  }
  var sections = document
    .getElementById('statcontent')
    .getElementsByTagName('h3');
  for (var s = 0; s < sections.length; s++) {
    var grid = sections[s].nextElementSibling;
    if (!grid) continue;
    var anyShown = false;
    for (var c = 0; c < grid.children.length; c++) {
      if (grid.children[c].style.display != 'none') {
        anyShown = true;
        break;
      }
    }
    sections[s].style.display = anyShown ? '' : 'none';
    grid.style.display = anyShown ? '' : 'none';
  }
}

function set_theme(which) {
  if (which == 'light') {
    document.body.className = '';
    document.documentElement.className = 'light';
  } else if (which == 'dark') {
    document.body.className = 'dark';
    document.documentElement.className = 'dark';
  }
}

function set_font_size(size) {
  document.documentElement.style.setProperty('font-size', size);
}

function set_tab_font_size(size) {
  document.documentElement.style.setProperty('--tab-font-size', size);
}

function set_verb_font_size(size) {
  document.documentElement.style.setProperty('--verb-font-size', size);
}

function set_tabs_style(style) {
  if (style == 'default') {
    menu.classList.add('menu-wrap');
    menu.classList.remove('tabs-classic');
  } else if (style == 'classic') {
    menu.classList.add('menu-wrap');
    menu.classList.add('tabs-classic');
  } else if (style == 'scrollable') {
    menu.classList.remove('menu-wrap');
    menu.classList.remove('tabs-classic');
  }
}

function restoreFocus() {
  if (document.activeElement && document.activeElement.tagName === 'INPUT') {
    return;
  }
  run_after_focus(() => {
    Byond.winset('map', {
      focus: true,
    });
  });
}

function getCookie(cname) {
  var name = cname + '=';
  var ca = document.cookie.split(';');
  for (var i = 0; i < ca.length; i++) {
    var c = ca[i];
    while (c.charAt(0) == ' ') c = c.substring(1);
    if (c.indexOf(name) === 0) {
      return decoder(c.substring(name.length, c.length));
    }
  }
  return '';
}

function add_verb_list(payload) {
  var to_add = payload; // list of a list with category and verb inside it
  to_add.sort(); // sort what we're adding
  for (var i = 0; i < to_add.length; i++) {
    var part = to_add[i];
    if (!part[0]) continue;
    var category = part[0];
    if (category.indexOf('.') != -1) {
      var splitName = category.split('.');
      if (split_admin_tabs && splitName[0] === 'Admin') category = admin_split_name(splitName[1]);
      else category = splitName[0];
    }
    if (findVerbindex(part[1], verbs)) continue;
    if (verb_tabs.includes(category)) {
      verbs.push(part);
      if (current_tab == category) {
        draw_verbs(category); // redraw if we added a verb to the tab we're currently in
      }
    } else if (category) {
      verb_tabs.push(category);
      verbs.push(part);
      createStatusTab(category);
    }
  }
}

document.addEventListener('mouseup', restoreFocus);
document.addEventListener('keyup', restoreFocus);
document.addEventListener(
  'wheel',
  (e) => {
    if (e.ctrlKey) {
      e.preventDefault();
    }
  },
  { passive: false },
);

if (!current_tab) {
  addPermanentTab(defaultTab);
  tab_change(defaultTab);
}

Byond.sendMessage('Update-Verbs');
var verbRetries = 0;
var verbRetryTimer = setInterval(() => {
  if (verbsReceived || ++verbRetries > 10) {
    clearInterval(verbRetryTimer);
    return;
  }
  Byond.sendMessage('Update-Verbs');
}, 3000);

Byond.subscribeTo('remove_verb_list', (v) => {
  var to_remove = v;
  for (var i = 0; i < to_remove.length; i++) {
    remove_verb(to_remove[i]);
  }
  check_verbs();
  sortVerbs();
  if (verb_tabs.includes(current_tab)) draw_verbs(current_tab);
});

// passes a 2D list of (verbcategory, verbname) creates tabs and adds verbs to respective list
// example (IC, Say)
Byond.subscribeTo('init_verbs', (payload) => {
  wipe_verbs(); // remove all verb categories so we can replace them
  checkStatusTab(); // remove all status tabs
  verb_tabs = payload.panel_tabs;
  verb_tabs.sort(); // sort it
  var do_update = false;
  var cat = '';
  for (var i = 0; i < verb_tabs.length; i++) {
    cat = verb_tabs[i];
    createStatusTab(cat); // create a category if the verb doesn't exist yet
  }
  if (verb_tabs.includes(current_tab)) {
    do_update = true;
  }
  if (payload.verblist) {
    if (payload.verblist.length) verbsReceived = true;
    add_verb_list(payload.verblist);
    sortVerbs(); // sort them
    if (do_update) {
      draw_verbs(current_tab);
    }
  }
  SendTabsToByond();
});

Byond.subscribeTo('update_stat', (payload) => {
  status_tab_parts = [];

  var parsed = payload.global_data;

  for (var i = 0; i < parsed.length; i++)
    if (parsed[i] != null) status_tab_parts.push(parsed[i]);

  if (payload.ping_str) status_tab_parts.push(payload.ping_str);

  parsed = payload.other_str;

  for (var i = 0; i < parsed.length; i++)
    if (parsed[i] != null) status_tab_parts.push(parsed[i]);

  if (current_tab == 'Round Info') {
    draw_status();
  } else if (current_tab == 'Debug Stat Panel') {
    draw_debug();
  }
});

function draw_stats() {
  statcontentdiv.textContent = '';
  var table = document.createElement('table');
  for (var i = 0; i < stats_tab_parts.length; i++) {
    var div = document.createElement('div');
    var text = stats_tab_parts[i];
    var idx = text.indexOf(':');
    if (idx === -1) {
      div.textContent = text;
    } else {
      var label = text.substring(0, idx);
      var span = document.createElement('span');
      span.className = 'stat-label stat-label-' + label.trim().toLowerCase();
      span.textContent = label + ':';
      div.appendChild(span);
      div.appendChild(document.createTextNode(text.substring(idx + 1)));
    }
    table.appendChild(div);
  }
  document.getElementById('statcontent').appendChild(table);
}

Byond.subscribeTo('update_stats', (payload) => {
  stats_tab_parts = payload;
  if (current_tab == 'Stats') {
    draw_stats();
  }
});

Byond.subscribeTo('add_stats_tab', () => {
  addPermanentTab('Stats');
});

Byond.subscribeTo('remove_stats_tab', () => {
  removePermanentTab('Stats');
  if (current_tab == 'Stats') {
    tab_change(defaultTab);
  }
});

Byond.subscribeTo('update_mc', (payload) => {
  mc_tab_parts = payload.mc_data;
  mc_tab_parts.splice(0, 0, ['', 'Location:', payload.coord_entry]);

  if (!verb_tabs.includes('MC')) {
    verb_tabs.push('MC');
  }

  createStatusTab('MC');

  if (current_tab == 'MC') {
    draw_mc();
  }
});

Byond.subscribeTo('create_debug', () => {
  if (!document.getElementById('Debug Stat Panel')) {
    addPermanentTab('Debug Stat Panel');
  } else {
    removePermanentTab('Debug Stat Panel');
  }
});

Byond.subscribeTo('create_listedturf', (TN) => {
  remove_listedturf(); // remove the last one if we had one
  turfname = TN;
  addPermanentTab(turfname);
  tab_change(turfname);
});

Byond.subscribeTo('remove_admin_tabs', () => {
  href_token = null;
  remove_mc();
  remove_tickets();
  remove_sdql2();
});

Byond.subscribeTo('update_listedturf', (TC) => {
  turfcontents = TC;
  if (current_tab == turfname) {
    draw_listedturf();
  }
});

Byond.subscribeTo('update_split_admin_tabs', (status) => {
  status = status == true;

  if (split_admin_tabs !== status) {
    if (split_admin_tabs === true) {
      removeStatusTab('Special');
      removeStatusTab('Admin Prefs');
    }
    update_verbs();
  }
  split_admin_tabs = status;
});

Byond.subscribeTo('add_admin_tabs', (payload) => {
  href_token = payload.href_token;
  if (payload.mc) {
    addPermanentTab('MC');
  } else {
    remove_mc();
  }
  if (payload.tickets) {
    addPermanentTab('Tickets');
  } else {
    remove_tickets();
  }
});

Byond.subscribeTo('update_sdql2', (S) => {
  sdql2 = S;
  if (sdql2.length > 0 && !verb_tabs.includes('SDQL2')) {
    verb_tabs.push('SDQL2');
    addPermanentTab('SDQL2');
  }
  if (current_tab == 'SDQL2') {
    draw_sdql2();
  }
});

Byond.subscribeTo('update_tickets', (T) => {
  tickets = T;
  if (!verb_tabs.includes('Tickets')) {
    verb_tabs.push('Tickets');
    addPermanentTab('Tickets');
  }
  if (current_tab == 'Tickets') {
    draw_tickets();
  }
});

Byond.subscribeTo('update_unhandled_tickets', (count) => {
  unhandledTickets = count;
  var button = document.getElementById('Tickets');
  if (button) update_ticket_badge(button);
});

Byond.subscribeTo('remove_listedturf', remove_listedturf);

Byond.subscribeTo('remove_sdql2', remove_sdql2);

Byond.subscribeTo('remove_mc', remove_mc);

Byond.subscribeTo('add_verb_list', add_verb_list);

function set_changelog_unread(unread) {
  changelogUnread = unread;
  var oocTab = document.getElementById('OOC');
  if (oocTab) oocTab.classList.toggle('unread', unread);
  if (current_tab == 'OOC') draw_verbs(current_tab);
}

Byond.subscribeTo('unread_changelog', () => set_changelog_unread(true));
Byond.subscribeTo('read_changelog', () => set_changelog_unread(false));

Byond.subscribeTo('emote_panel_data', (payload) => {
  emoteFavourites = Array.isArray(payload.favourites) ? payload.favourites : [];
  if (current_tab && is_emote_tab(current_tab)) {
    draw_verbs(current_tab);
  }
});

Byond.subscribeTo('set_theme', (payload) => set_theme(payload));

set_theme('dark');
