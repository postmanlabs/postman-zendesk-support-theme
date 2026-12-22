# Postman Support Center theme

The Zendesk Guide theme for [support.postman.com](https://support.postman.com). It's built on
Zendesk's [Copenhagen](https://github.com/zendesk/copenhagen_theme) **v4.60.0** (Templating API
v4), with Postman's global navbar and footer, copy, styles, and integrations layered on top.

## Table of contents

- [Project structure](#project-structure)
- [Prerequisites](#prerequisites)
- [Local development](#local-development)
- [Building](#building)
- [Postman customizations](#postman-customizations)
- [Updating Copenhagen](#updating-copenhagen)
- [Deployment](#deployment)
- [Security](#security)
- [License](#license)

## Project structure

| Path | What it is | Edit it? |
| --- | --- | --- |
| `templates/` | Curlybars page templates (`.hbs`) | Yes |
| `styles/` | SCSS, compiled into `style.css`. Postman styles live in `styles/_postman-*.scss` | Yes |
| `src/*.js`, `src/postman/` | Vanilla JS, bundled into `script.js` (ES2015 only, no Babel) | Yes |
| `src/modules/` | Copenhagen React modules (request form, request list, service catalog, approvals, flash notifications) | Only when porting upstream changes |
| `style.css`, `script.js`, `assets/*-bundle.js` | **Build output.** Committed because Zendesk's GitHub import doesn't run a build | Never by hand |
| `manifest.json` | Theme name, version, and Guide admin settings with Postman defaults | Yes |
| `settings/` | Default images for file settings (logo, favicon, backgrounds) | Yes |
| `translations/`, `translations.yml` | Copenhagen's theme strings | Rarely |

## Prerequisites

- **Node.js** 22 (`.nvmrc` pins `22.15.1`; `nvm use`). Node 24 also builds identically.
- **Yarn 4** is vendored in `.yarn/releases/`, so there's nothing to install globally.
- **A Zendesk account** with Guide admin access, for the preview.

## Local development

Yarn installs dependencies; npm runs everything else.

```bash
npm run setup               # yarn install (uses the vendored Yarn 4.10.3)
npx zcli login -s postman   # one time: browser sign-in, session stored in the OS keychain
npm run dev                 # rollup watch + zcli themes:preview on port 4567
```

When the terminal prints `Ready`, open these in a browser where you're signed in to Zendesk:

- **Start preview:** `https://postman.zendesk.com/hc/admin/local_preview/start`
- **Stop preview:** `https://postman.zendesk.com/hc/admin/local_preview/stop`

Saving a template, SCSS, or JS file rebuilds and refreshes the preview. Preview mode only
affects the browser that opened the start link; the live theme doesn't change. `npm run restart`
frees port 4567 if an old preview is still running.

Without a browser login, ZCLI reads `ZENDESK_SUBDOMAIN`, `ZENDESK_EMAIL`, and
`ZENDESK_API_TOKEN`. Enter the token at a hidden prompt so it stays out of your shell history:

```bash
read -rs "ZENDESK_API_TOKEN?Zendesk API token: " && export ZENDESK_API_TOKEN   # zsh
ZENDESK_SUBDOMAIN=postman ZENDESK_EMAIL=you@postman.com npm run dev
```

## Building

```bash
npm run build     # production build: style.css, script.js, assets/*-bundle.js, import map
npm test          # Jest
npm run eslint    # ESLint on src/
```

**Always commit the build output** with your source change. CI rebuilds and fails if the
committed files don't match.

The build also rewrites the import map in `templates/document_head.hbs`
(`generate-import-map.mjs`). Don't edit that block by hand.

SCSS can read every manifest setting as `$identifier` (for example `$brand_color`) and every
file in `assets/` as `$assets-<name>-<ext>`. Settings are passed through as literals, so use
`zass-darken()` / `zass-lighten()` on them instead of Sass color functions.

## Postman customizations

- **Global navbar** (`templates/header.hbs`): the prerendered `<postman-navbar>` web component
  from `marketing-global-navbar-footer`, plus the Support Center bar built on Copenhagen's
  header markup and JS. Read the comment at the top of the file before touching the navbar
  block.
- **Footer** (`templates/footer.hbs`): `<postman-footer>` with the Transcend privacy link.
- **Integrations** (`templates/document_head.hbs`): fonts, GTM/gtag, Facebook and LinkedIn
  pixels, GigaML chat, Statuspage, PMT analytics, Transcend consent.
- **Styles**: Postman tokens and components in `styles/_postman-*.scss`, imported last in
  `styles/index.scss`.
- **Flash notifications** load only when a toast is pending or the page mounts a React module
  that can show one (`data-copenhagen-notify`). Upstream loads them on every page.

## Updating Copenhagen

This repo holds a snapshot of Copenhagen without its git history. To take a newer release:

1. Read the [Copenhagen changelog](https://github.com/zendesk/copenhagen_theme/blob/master/CHANGELOG.md)
   between our version (see `NOTICE`) and the new tag.
2. Diff upstream between the 2 tags and apply the changes to `src/`, `styles/`, `templates/`,
   `package.json`, and `yarn.lock`, keeping Postman edits.
3. `npm run setup && npm run build && npm test`, preview, and commit source plus build output.
4. Update the version in `NOTICE`.

## Deployment

The [Zendesk GitHub integration](https://support.zendesk.com/hc/en-us/articles/4408832476698-Setting-up-the-GitHub-integration-with-your-help-center-theme)
syncs the published branch to the live theme. Don't edit the live theme in the Zendesk UI;
those changes aren't tracked here. See [`docs/DEPLOYMENT.md`](docs/DEPLOYMENT.md) for staging,
cutover, and rollback.

## Security

This is a public repository.

- **Never commit secrets**: API tokens, `.zat`, `.env`, or credentials. Stage files by name and
  review the diff before every commit.
- **No customer data** or internal-only information in templates, assets, or commit messages.
- **Report vulnerabilities privately** through the [Postman Trust Center](https://www.postman.com/trust/),
  not in a public issue.

## License

[Apache License 2.0](LICENSE). Based on Zendesk Copenhagen (Apache-2.0); see [`NOTICE`](NOTICE).
