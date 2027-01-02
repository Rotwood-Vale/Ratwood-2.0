import DOMPurify from 'dompurify';

const purifier = DOMPurify(window);

const PAGE_TAGS = [
  'b',
  'big',
  'blockquote',
  'br',
  'center',
  'div',
  'em',
  'font',
  'h1',
  'h2',
  'h3',
  'h4',
  'h5',
  'h6',
  'hr',
  'i',
  'img',
  'li',
  'ol',
  'p',
  'pre',
  's',
  'small',
  'span',
  'strong',
  'sub',
  'sup',
  'table',
  'tbody',
  'td',
  'th',
  'thead',
  'tr',
  'u',
  'ul',
];

const PAGE_ATTRIBUTES = [
  'align',
  'alt',
  'class',
  'color',
  'colspan',
  'face',
  'height',
  'rowspan',
  'size',
  'src',
  'start',
  'style',
  'width',
];

/** Styles that load a file, cover the window or hide what they do. */
const UNSAFE_STYLE = /url|image|position|\\|\/\*/i;

purifier.addHook('uponSanitizeAttribute', (_node, event) => {
  if (event.attrName === 'style' && UNSAFE_STYLE.test(event.attrValue)) {
    event.keepAttr = false;
  }
  if (event.attrName === 'class' && event.attrValue !== 'paper_field') {
    event.keepAttr = false;
  }
});

/**
 * Removes everything a written page may not hold and turns the blanks that
 * are not filled in into buttons. Blanks are numbered from 1 in page order,
 * filled ones included, the same way as /obj/item/paper/proc/find_blank.
 */
export const cleanPage = (
  html: string,
  canFill = false,
  selected: number | null = null,
): string => {
  const page = document.createElement('div');
  page.innerHTML = purifier.sanitize(html, {
    ALLOWED_TAGS: PAGE_TAGS,
    ALLOWED_ATTR: PAGE_ATTRIBUTES,
    ALLOW_ARIA_ATTR: false,
    ALLOW_DATA_ATTR: false,
  });
  page.querySelectorAll('.paper_field').forEach((field, index) => {
    if (field.childNodes.length) {
      return;
    }
    const blank = document.createElement(canFill ? 'button' : 'span');
    blank.className = 'ParchmentPage__blank';
    if (canFill) {
      blank.setAttribute('data-blank', String(index + 1));
      blank.setAttribute('aria-label', 'Fill in this blank');
    }
    if (selected === index + 1) {
      blank.classList.add('ParchmentPage__blank--selected');
    }
    field.append(blank);
  });
  return page.innerHTML;
};
