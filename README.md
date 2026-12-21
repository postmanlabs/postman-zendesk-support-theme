![Postman logo](https://assets.getpostman.com/common-share/postman-github-logo.png 'Postman logo')

# Postman Zendesk Support Center

The Zendesk Guide theme that powers the [Postman Support Center](https://support.postman.com).
Internally referred to as the **post-zen** theme, it targets the Zendesk Guide **Templating API
v4** and is maintained by the Postman DXE team.

The theme is composed of Handlebars (Curlybars) templates, a single stylesheet, a JavaScript
file (primarily for interactions), a set of static assets, and the vendored
[Copenhagen](https://github.com/zendesk/copenhagen_theme) React bundles that render the new
request form.

## Table of contents

- [Project structure](#project-structure)
- [Prerequisites](#prerequisites)
- [Local development](#local-development)
- [Copenhagen bundles](#copenhagen-bundles)
- [Code style](#code-style)
- [Deployment](#deployment)
- [Legacy v2 theme](#legacy-v2-theme)
- [Security](#security)
- [License](#license)

## Project structure

When a theme is imported into Zendesk Guide, the platform looks for the following
top-level files and folders:

| Path | Purpose |
| --- | --- |
| [`templates/`](templates/) | Handlebars markup for each page type (home, article, section, search, etc.). |
| [`style.css`](style.css) | All theme styles. |
| [`script.js`](script.js) | Main theme script, used mainly for interactions. |
| [`assets/`](assets/) | Static assets (fonts, plus the vendored Copenhagen `*-bundle.js` files) served from the Zendesk CDN. |
| [`manifest.json`](manifest.json) | Theme metadata (including `api_version`) and the settings exposed in the Zendesk theming UI. |
| [`settings/`](settings/) | Default files backing `file`-type variables declared in `manifest.json`. |
| [`translations/`](translations/) | Localized strings used by the settings panel. |
| [`docs/`](docs/) | Deployment notes, including what changed from v2 to v4. |

### Templates

Zendesk Guide renders markup with Curlybars, a subset of [Handlebars](https://handlebarsjs.com/).
Each page type has its own template in [`templates/`](templates/). Every page is server-rendered
Handlebars except the **new request page**, which mounts Copenhagen's React form (see
[Copenhagen bundles](#copenhagen-bundles)).

### Styles

All styles live in [`style.css`](style.css) at the repository root. Templates and CSS can
reference theme settings (for example `{{settings.brand_color}}` in templates, or
`$homepage_background_image` in CSS), which means the theme only renders correctly when served
through Zendesk or a local preview. Opening the files directly in a browser will not work.

### Assets

Add images, fonts, and other static files to [`assets/`](assets/) and reference them from
your CSS and templates with the `{{asset 'file.ext'}}` helper. Assets are uploaded to the
Zendesk CDN. See the Zendesk documentation on
[theme assets](https://support.zendesk.com/hc/en-us/articles/115012399428) for details.

### Manifest

[`manifest.json`](manifest.json) holds theme metadata and defines the settings that can be
edited from the Zendesk theming UI. `api_version` must stay at `4`. See the Zendesk docs on
[theme settings and the manifest](https://support.zendesk.com/hc/en-us/articles/115012547687).

### Settings

Any variable declared with `"type": "file"` in `manifest.json` must have a matching default
file in [`settings/`](settings/), named after the variable's `identifier`. For example, a
variable for a section background image:

```json
{
  "settings": [
    {
      "label": "Images",
      "variables": [
        {
          "identifier": "background_image",
          "type": "file",
          "description": "background image description",
          "label": "background image label"
        }
      ]
    }
  ]
}
```

Zendesk will use the file named `background_image` in [`settings/`](settings/) as the
default, and editors can upload their own from the settings panel.

The React request form reads the color settings (`brand_color`, `text_color`, `link_color`,
`hover_link_color`, `visited_link_color`, `background_color`) to theme its Zendesk Garden
components, so changing them in the theming UI also restyles the form.

## Prerequisites

- **Node.js** `>=22.12.0` (see the `engines` field of [`package.json`](package.json)). With
  [nvm](https://github.com/nvm-sh/nvm): `npm run nvmrc && nvm use`.
- **A Zendesk account** with Guide admin access. An API token is only needed for the
  environment-variable or ZAT fallbacks below.

[ZCLI](https://github.com/zendesk/zcli) (the Zendesk CLI) is installed as a dev dependency, so
there is no Ruby requirement anymore.

## Local development

Install dependencies, authenticate once, and start a live preview:

```bash
npm install
npx zcli login -s postman   # one time: browser sign-in (OAuth), session stored in the OS keychain
npm run dev                 # runs: zcli themes:preview
```

`zcli themes:preview` serves your local files (default port `4567`) with live reload. When it
prints `Ready`, open the URL it shows in a browser where you're signed in to Zendesk:

- **Start preview:** `https://postman.zendesk.com/hc/admin/local_preview/start`
- **Stop preview:** `https://postman.zendesk.com/hc/admin/local_preview/stop`

While preview mode is active, browse your Help Center normally and it will render your local
[`templates/`](templates/), [`style.css`](style.css), [`script.js`](script.js), and
[`assets/`](assets/). Saving a file refreshes the preview automatically. Template compile errors
are reported in the terminal.

`npm run restart` frees port `4567` if a previous preview is still running.

### Authentication

`zcli login -s postman` opens your browser, you sign in to Zendesk, and ZCLI stores the OAuth
session in the OS keychain (it refreshes on its own). No secrets live in the repo. Check that
you're logged in with `npx zcli profiles:list`, and sign out with `npx zcli logout`.

Without a browser (CI, or if OAuth is blocked), ZCLI reads the `ZENDESK_SUBDOMAIN`,
`ZENDESK_EMAIL`, and `ZENDESK_API_TOKEN` environment variables:

```bash
ZENDESK_SUBDOMAIN=postman ZENDESK_EMAIL=you@postman.com ZENDESK_API_TOKEN=<token> npm run dev
```

ZCLI marks API token auth as deprecated and prints a warning, but it still works. Use an API
token (not your account password), keep it out of shared terminals and chat, and rotate it
immediately if it's ever exposed.

### ZAT fallback

The old Ruby-based preview still works as `npm run dev:zat` if you have
[ZAT](https://developer.zendesk.com/documentation/apps/zendesk-app-tools-zat/installing-and-using-zat/)
installed. It reads credentials from a gitignored `.zat` file in the repo root:

```json
{
  "subdomain": "https://your-subdomain.zendesk.com",
  "username": "you@example.com/token",
  "password": "<your-zendesk-api-token>"
}
```

> [!IMPORTANT]
> The `.zat` file contains a secret and is listed in [`.gitignore`](.gitignore). **Never
> commit it or share its contents.** Prefer `zcli login` for new setups.

## Copenhagen bundles

Templating API v4 removed the `{{request_form}}` helper. The new request page instead mounts
the React + [Zendesk Garden](https://garden.zendesk.com/) form from Zendesk's
[Copenhagen theme](https://github.com/zendesk/copenhagen_theme). We vendor only the prebuilt
bundles that form needs, so there is no React or Rollup toolchain in this repo.

The pinned Copenhagen tag lives in [`.copenhagen-version`](.copenhagen-version).

| File in `assets/` | Role |
| --- | --- |
| `new-request-form-bundle.js` | The form itself (`renderNewRequestForm`). |
| `new-request-form-translations-bundle.js` | Form strings, loaded on demand. |
| `ticket-fields-bundle.js` | Ticket field components. |
| `wysiwyg-bundle.js` | Rich-text description editor, loaded on demand. |
| `shared-bundle.js` | React, Garden, and shared utilities. |
| `flash-notifications-bundle.js` | "Request submitted" style notifications after redirects. |
| `es-module-shims.js` | Import-map polyfill for older browsers. |

They are wired up in two places that **must stay in sync with the bundle version**:

1. [`templates/document_head.hbs`](templates/document_head.hbs): the import map (which must
   stay above every `<script type="module">`) and the flash-notifications block.
2. [`templates/new_request_page.hbs`](templates/new_request_page.hbs): the
   `renderNewRequestForm` props block, copied verbatim from Copenhagen.

### Getting notified of updates

[`.github/workflows/copenhagen-update-check.yml`](.github/workflows/copenhagen-update-check.yml)
runs every Monday. It compares `.copenhagen-version` with the latest Copenhagen release and stays
quiet unless one of the 7 bundles above, or upstream's `new_request_page.hbs` /
`document_head.hbs`, changed. When something did change, it opens a draft PR with the new bundles
and a checklist. It also checks that the import map still covers every bundle import and that the
`HC_FLASH_NOTIFICATIONS` key the flash gate relies on still exists. If Actions can't open PRs, it
opens an issue instead.

- **Skipping a release:** close its PR or issue. The next upstream release re-raises those changes,
  since the check compares from the pinned tag.
- **Manual run:** Actions tab, **Run workflow**. The optional `pin` input compares from an older
  tag, which is handy for testing (close the PR it opens).
- **Schedule pauses:** this repo is public, so GitHub disables the schedule after 60 days with no
  repo activity. Re-enable it from the Actions tab.

Locally:

```bash
.github/scripts/check-copenhagen.sh            # report only
.github/scripts/check-copenhagen.sh --apply    # also download bundles + bump the pin
```

### Updating to a newer Copenhagen release

The weekly check does the download for you. To do it by hand:

```bash
TAG=vX.Y.Z   # the new tag; afterwards: echo "$TAG" > .copenhagen-version
for f in new-request-form-bundle.js new-request-form-translations-bundle.js \
         ticket-fields-bundle.js wysiwyg-bundle.js shared-bundle.js \
         flash-notifications-bundle.js es-module-shims.js; do
  curl -fsSL "https://raw.githubusercontent.com/zendesk/copenhagen_theme/$TAG/assets/$f" -o "assets/$f"
done

# Then compare the props block and the import map against upstream:
curl -fsSL "https://raw.githubusercontent.com/zendesk/copenhagen_theme/$TAG/templates/new_request_page.hbs"
curl -fsSL "https://raw.githubusercontent.com/zendesk/copenhagen_theme/$TAG/templates/document_head.hbs"
```

Re-copy the `<script type="module">` block into `new_request_page.hbs` if it changed, check
that the bundles don't import a new module name that's missing from the import map, update the
pinned version above, and test the full request flow in preview.

**Flash notifications are gated, unlike upstream.** Copenhagen loads them on every page, which
pulls `shared-bundle.js` (~220 KB gzipped) into every page view. `document_head.hbs` only loads
them when `sessionStorage["HC_FLASH_NOTIFICATIONS"]` has something pending or the page has
`#new-request-form`. On a bump, confirm that storage key still exists in `shared-bundle.js`, and
add any new page whose bundles call `notify()` to the gate.

## Code style

Formatting uses [Prettier](https://prettier.io/) (config in
[`.prettierrc.json`](.prettierrc.json)):

```bash
npm run prettier:verify   # check formatting
npm run prettier:write    # apply formatting
```

Prettier's Handlebars parser (Glimmer) can't parse some Curlybars syntax (for example `../`
context paths), so some templates currently fail the check. Don't mass-format templates. In
particular, [`templates/header.hbs`](templates/header.hbs) is a generated navbar fragment and is
excluded in [`.prettierignore`](.prettierignore).

## Deployment

Production deploys are handled by the
[Zendesk GitHub integration](https://support.zendesk.com/hc/en-us/articles/4408832476698-Setting-up-the-GitHub-integration-with-your-help-center-theme),
which syncs the published branch to the live theme. Avoid editing the live theme directly in
the Zendesk UI, as those changes are not tracked in this repository and can be overwritten.

See [`docs/DEPLOYMENT.md`](docs/DEPLOYMENT.md) for the step-by-step deploy, staging, and rollback
process, and for what changed between the v2 and v4 themes.

## Legacy v2 theme

The last Templating API v2 version of this theme is preserved on the
`archive/templating-api-v2` branch.

Zendesk is
[removing Templating APIs v1–v3](https://support.zendesk.com/hc/en-us/articles/11058580642202-Announcing-the-removal-of-help-center-templating-APIs-v1-v2-and-v3):
importing v1–v3 themes is blocked for all accounts from **March 1, 2027**, and remaining legacy
themes are force-upgraded to v4 on **July 31, 2027** (the developer docs say August 3, 2027).
After March 1, 2027 the v2 theme can't be re-imported, so it no longer works as a rollback target.

## Security

This is a public repository. Please help keep it safe:

- **Never commit secrets**: API tokens, credentials, or the `.zat` file. Review your diff
  before every commit.
- **Do not include customer data** or internal-only information in templates, assets, or
  commit messages.
- **Report vulnerabilities privately.** Do not open a public GitHub issue for security
  concerns. Instead, disclose them through Postman's responsible disclosure process described
  at the [Postman Trust Center](https://www.postman.com/trust/).

## License

[Apache License 2.0](LICENSE)
