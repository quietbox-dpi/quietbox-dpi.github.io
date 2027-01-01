# quietbox-dpi.github.io

English · [Türkçe](README.tr.md) · [Русский](README.ru.md)

The website of quietbox: <https://quietbox-dpi.github.io>. One page in Turkish, English and
Russian, built with [Astro](https://astro.build).

## Run it

You need Node.js 22.23.4 or newer.

```sh
npm install
npm run dev
```

`npm run build` writes the finished site to `dist/`. Every push to `main` publishes it.

## What goes where

- `src/text`: all the text, one file per language. Fixing a typo or a translation only needs this.
- `src/pages/[...lang].astro`: the page itself, the same one for every language.
- `src/latest.js`: reads the newest version of each app and what is new in it from its GitHub releases.
- `src/style.css`: the looks and the animations, which follow the desktop app.
- `src/motion.js`: the animations that older browsers can't do in CSS alone.
- `public/app-*.webp`: screenshots of the app, dark and light, in each language.
- `public/embed-*.png`: the pictures that chats show under a link.
- `public/install/linux.sh`: the Linux install command downloads this, and also `public/icon.png`. Don't move them.

## Good to know

- New releases need no change here. Every hour the site looks at the GitHub releases of the three apps and updates the download buttons, and `/latest.json`, which the apps read to tell people about a new version. A release counts once its notes say what is new, in the form that [AGENTS.md](AGENTS.md#release-notes) describes. To not wait for the hour, start **Deploy to GitHub Pages** under **Actions**. GitHub stops the hourly look when nothing in this repository changes for 60 days; turn it on again there.
- When you change a text, change it in all three languages.
- The page has to work without JavaScript. It is only there for the visitor's language, the light and dark button and some of the animations.
- No cookies and no trackers, as the footer says.
