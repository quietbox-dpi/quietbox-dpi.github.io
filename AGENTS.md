# AGENTS.md

The quietbox website. Read [README.md](README.md) first: it says how to run it and what goes where.

## Checks

There are no tests. After a change, run `npm run build`, which must finish without errors or warnings, then
look at the page in a browser: all three languages, dark and light, at 360px and 1280px wide.

## Text

- Plain, friendly words for people who aren't technical. Not defensive, and no marketing talk.
- Check every claim about the apps against their repositories before writing it.
- Write "iOS", not "iPhone". Recommend AltStore or SideStore for signing and Potatso for connecting apps, nothing else.
- Every key in `src/text/en.js` also has to be in `tr.js` and `ru.js`. Turkish says "sen", Russian says "вы".
- Use the apps' own words for buttons and setup steps.

## Release notes

`src/latest.js` reads the GitHub releases of quietbox-desktop, quietbox-android and quietbox-ios. The download buttons and the "new version" window in the apps follow them, so the notes of every release have to look like this:

```md
## Yenilikler

- **Kurulum daha hızlı:** any explanation

---

## What's new

- **Setup is faster:** any explanation

---

## Что нового

- **Настройка стала быстрее:** any explanation
```

- The apps show only the bold titles, so each has to make sense alone: "Wrong colour at start fixed", not "Fixed".
- Only the first list under a heading counts. Remarks go below it.
- Nobody hears about a release before its notes have items in Turkish and English. Without Russian, Russians see the English ones.
- A new release starts with these headings, which the release workflow of each app writes. If the form changes, change those and `src/latest.js` together.

## Code

- One page, no components and no UI framework. Don't add dependencies for small things.
- Colours, shapes and animation timings come from the apps: `theme.slint` and `widgets.slint` in quietbox-desktop, `Motion.kt` and `PowerButton.kt` in quietbox-android. Use the colour variables at the top of `src/style.css`.
- Animations stay inside the `prefers-reduced-motion: no-preference` block. `src/motion.js` does only what iOS 16 can't do in CSS. Nothing may stay hidden without it.
- Has to work on iOS 16, so no `light-dark()`, and nothing newer without a fallback. Put new selectors in a rule of their own, as older browsers drop the whole rule.
- Keep `cssMinify: false` and `compressHTML: true` in `astro.config.mjs`. The minifier rewrites the phone layout in a way iOS 16 can't read, and Astro's default drops the spaces between links.

## Don't break

- The addresses `/` (Turkish), `/en/` and `/ru/`. `/` sends visitors to their language, but not search engines.
- `public/install/linux.sh` and `public/icon.png`, which the Linux install command downloads.
- `public/google467e588d81948647.html`, which verifies the site with Google.
- A push to `main` goes live right away. Use Conventional Commits.
