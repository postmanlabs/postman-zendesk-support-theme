# Deployment

How this theme ships, what changes at cutover from the hand-built v4 theme
(`feat/templating-api-v4`) to this Copenhagen-based one, and how to roll back.

## What changed

| | Hand-built v4 (`feat/templating-api-v4`) | Copenhagen-based (this branch) |
| --- | --- | --- |
| Base | Postman templates + 7 vendored Copenhagen bundles | Full Copenhagen v4.60.0 source |
| Theme version | `2.0.0` (`post-zen`) | `3.0.0` (`Postman Support Center`) |
| Styles | 7.3k-line hand-written `style.css` on Bootstrap 5 | SCSS in `styles/`, built to `style.css` |
| Scripts | `script.js` + jQuery + Bootstrap JS | `src/` built to `script.js`; no jQuery or Bootstrap |
| Package manager | npm | Yarn 4 installs (`npm run setup`), npm runs scripts |
| Requests page | Server-rendered table | Copenhagen React request list (filters, org requests, custom statuses) |
| New in Copenhagen | | Service catalog, approval requests, applications, generative answers in search, recently viewed articles, user menu |
| Theme settings | 15 of 30 ignored by the CSS | All settings are live (colors, fonts, toggles) |

## Rules for every deploy

1. **Commit build output.** The GitHub integration ships repo files as-is and runs no build.
   Run `npm run build` and commit `style.css`, `script.js`, `assets/`, and the import map in
   `templates/document_head.hbs` with your source change. CI fails if they're stale.
2. **Preview first** with `npm run dev` (signed in and signed out, desktop and mobile).
3. **Don't edit the live theme in Guide admin.** Changes there aren't tracked and get
   overwritten.

## One-time cutover

1. **Snapshot live settings.** Guide admin → Customize design → live theme → Settings. Record
   every value. Settings are stored per theme, and in this theme every one of them now affects
   the page.
2. **Stage it.** Guide admin → Customize design → Add theme → Import from GitHub → this branch.
   **Don't publish.** Copy the settings from step 1 that still apply.
3. **QA the staging theme** with its Preview link, using the checklist below.
4. **Ship** via the normal branch flow, then **Update from GitHub** on the live theme.
5. **Watch** for 24 hours: request volume, console errors, analytics.

### Rollback

Publish the previous theme (still in Guide as an unpublished backup), or import
`feat/templating-api-v4`. Both use Templating API v4, so neither is affected by the
March 1, 2027 block on v1–v3 imports.

## Post-deploy checklist

- [ ] Home, category, section, article, search, requests, request, profile, and 404 pages render.
- [ ] Global navbar hydrates with no console errors; signed in shows **Launch Postman**,
      signed out shows **Sign In / Sign Up for Free**. Mega-menus open above the Support Center bar.
- [ ] Support Center bar: dropdowns, search, user menu, and the mobile menu below 1150px.
- [ ] New request form: each ticket form, conditional fields, CCs, attachments, success toast.
- [ ] My requests: list, filters, search, organization tab.
- [ ] Status widget, GigaML chat bubble, and footer privacy link appear.
- [ ] Analytics fire (GTM, pixels, PMT `scalp`, Transcend).

## Sources

- [Announcing the removal of help center templating APIs v1, v2, and v3](https://support.zendesk.com/hc/en-us/articles/11058580642202-Announcing-the-removal-of-help-center-templating-APIs-v1-v2-and-v3)
- [Setting up the GitHub integration with your help center theme](https://support.zendesk.com/hc/en-us/articles/4408832476698-Setting-up-the-GitHub-integration-with-your-help-center-theme)
- [Copenhagen theme](https://github.com/zendesk/copenhagen_theme)
