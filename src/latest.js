// The newest version of each app and what is new in it, read from its GitHub releases while the site is built.
// AGENTS.md says how the release notes have to look.

const headings = { tr: /^## Yenilikler/, en: /^## What['’]s new/, ru: /^## Что нового/ };

/** The bold titles of the first list under a heading, or the whole item if it has none. */
function changes(notes, heading) {
  const lines = notes.replace(/<!--.*?-->/gs, '').split(/\r?\n/);
  const isItem = (line) => /^[-*] +\S/.test(line);
  const items = [];
  let inside = false;
  for (const line of lines) {
    if (heading.test(line)) inside = true;
    else if (inside && isItem(line)) items.push(line);
    // text after the list ends it, unless it is indented and so part of an item
    else if (inside && (/^(## |---)/.test(line) || (items.length && /^\S/.test(line)))) break;
  }
  return items.map((line) => (line.match(/\*\*(.+?):?\*\*/)?.[1] ?? line.slice(2)).replace(/[`*]/g, '').trim());
}

async function newest(app) {
  const token = process.env.GITHUB_TOKEN;
  const answer = await fetch(`https://api.github.com/repos/quietbox-dpi/quietbox-${app}/releases`, { headers: token ? { authorization: `Bearer ${token}` } : {} });
  // without an answer there is no new site, and the old one stays
  if (!answer.ok) throw new Error(`GitHub does not give the releases of quietbox-${app}: ${answer.status}`);
  for (const release of await answer.json()) {
    const [tr, en, ru] = Object.values(headings).map((heading) => changes(release.body ?? '', heading));
    if (tr.length && en.length) return [app, release, { tr, en, ru: ru.length ? ru : en }];
    console.log(`quietbox-${app} ${release.tag_name} waits for its release notes in Turkish and English`);
  }
  throw new Error(`no release of quietbox-${app} has release notes`);
}

const releases = await Promise.all(['desktop', 'android', 'ios'].map(newest));

/** What the apps read from /latest.json. */
export default Object.fromEntries(releases.map(([app, release, changes]) => [app, { version: release.tag_name, changes }]));

/** A download of the newest release, by the end of its name. */
export function file(app, end) {
  const asset = releases.find(([name]) => name === app)[1].assets.find(({ name }) => name.endsWith(end));
  if (!asset) throw new Error(`the newest release of quietbox-${app} has no file ending in ${end}`);
  return { href: asset.browser_download_url, size: `${Math.round(asset.size / 1e6)} MB` };
}
