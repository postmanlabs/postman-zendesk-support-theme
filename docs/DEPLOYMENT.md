# Deployment: v2 vs v4 theme

This doc covers how deploying the **Templating API v4** theme differs from the legacy **v2**
theme (preserved on `archive/templating-api-v2`), the one-time cutover, and routine deploys
after it.

## What changed

| | v2 (legacy) | v4 (current) |
| --- | --- | --- |
| `manifest.json` `api_version` | `2` | `4` |
| Theme version | `1.41.1` | `2.0.0` |
| New request page | Server-rendered `{{request_form}}` + `{{follow_up}}` | Copenhagen React + Garden form mounted in `#new-request-form` |
| Follow-up requests | `{{follow_up}}` hint | `parent` object (`parentId` / `parentIdPath` props) |
| Shipped assets | Fonts only | Fonts + 7 vendored Copenhagen files (~3 MB raw), committed to git |
| Page-level JS | Classic scripts | Classic scripts + an import map and 2 `<script type="module">` blocks |
| Breadcrumbs markup | `<ol class="breadcrumbs">` | `<nav aria-label="Current location"><ol class="breadcrumbs">` (wrapper in templates is now a `<div>`) |
| `{{wysiwyg}}` editor | Legacy editor | CKEditor |
| Requests list beta | `request_list_beta` setting + `{{request_list}}` | Removed (Handlebars list only) |
| Local preview | `zat theme preview` (Ruby) | `zcli themes:preview` (Node, dev dependency) |
| Credentials | Plaintext token in `.zat` | Browser OAuth via `zcli login -s postman`, stored in the OS keychain |
| Node | `20.11.1` (prettier only) | `>=22.12.0` (ZCLI requires `>=20.17.0`) |
| Import allowed until | Mar 1, 2027 | No end date announced |

What stays the same: the GitHub integration flow, the `develop` → `production` branch model,
every Postman template and style, the prerendered `<postman-navbar>`, the analytics stack (PMT,
Segment, Transcend, pixels), GigaML, the alert banner, and all theme settings except
`request_list_beta`.

### Behavior users will notice

- **New request form** looks like Zendesk Garden themed with our colors and Inter font. It
  supports conditional fields, CCs, attachments, suggested articles, and answer bot natively.
- **Attachments for anonymous users** are hidden if Admin Center has "Require authentication for
  request and uploads APIs" turned on. (v4 follows that setting; v2 did not.)
- **Status widget** on the home page ("All systems operational") renders again. It had been
  blank since 2026-08-19 because of a script error that the v4 branch fixes.
- **Secondary navbar** dropdown slide animation and the mobile dark overlay (`body.menu-open`)
  are active again, for the same reason. QA them in preview.

## One-time cutover (v2 → v4)

Do this **before March 1, 2027**. After that date Zendesk blocks importing v2 themes, so a
rollback to v2 is no longer possible.

1. **Snapshot live settings.** In Guide admin → Customize design → live theme → Settings,
   record every value (logo, favicon, colors, fonts, images, toggles). Settings are stored per
   theme.
2. **Check Admin Center** → "Require authentication for request and uploads APIs" and decide
   whether anonymous attachments matter.
3. **Stage it.** Create an unpublished theme from the v4 branch, using either option:
   - `npx zcli themes:import` from the branch checkout, or
   - Guide admin → Customize design → Add theme → Import from GitHub → pick the branch.

   Copy the settings from step 1 into it.
4. **QA the staging theme** (use its Preview link) with the checklist below.
5. **Ship.** Merge `develop` → `production` via PR. In Guide admin, run **Update from GitHub**
   on the live theme. This updates it in place, so its settings carry over.
6. **Watch** for 24 hours: request volume in Support, browser console errors, and analytics.

### Rollback

| When | How |
| --- | --- |
| Before Mar 1, 2027 | Revert the merge on `production` and run Update from GitHub, or publish a theme imported from `archive/templating-api-v2`. |
| After Mar 1, 2027 | v2 imports are blocked. Roll *forward* with a v4 fix instead. Keep the previous v4 theme as an unpublished backup in Guide. |

## Routine deploys (after cutover)

Same flow as v2, plus 2 new rules (items 2 and 3):

1. Branch off `develop` → preview locally (`npm run dev`) → PR to `develop` → PR `develop` →
   `production` → **Update from GitHub** on the live theme.
2. **Commit built assets.** The GitHub integration ships raw repo files and runs no build, so
   anything in `assets/` must be committed.
3. **Never edit the import map or the `new_request_page.hbs` props block by hand.** They are
   tied to the vendored Copenhagen version. Follow
   [README → Updating to a newer Copenhagen release](../README.md#updating-to-a-newer-copenhagen-release).

## Post-deploy checklist

- [ ] Home, category, section, article, search, requests, request, and profile pages render.
- [ ] New request: each ticket form, conditional fields, CCs, rich-text description,
      attachments (signed in and anonymous), validation errors, and the success notification
      after submitting.
- [ ] Follow-up from a closed request pre-links the parent.
- [ ] Request page: add comment, mark as solved, CC, upload.
- [ ] Browser console: no import-map or module errors, no `TypeError`s.
- [ ] Navbar hydrates without a flash. Secondary nav dropdown and mobile toggle work.
- [ ] Status widget, alert banner, and GigaML chat bubble appear.
- [ ] Analytics fire (PMT `scalp`, Segment page call, Transcend).

## Sources

- [Announcing the removal of help center templating APIs v1, v2, and v3](https://support.zendesk.com/hc/en-us/articles/11058580642202-Announcing-the-removal-of-help-center-templating-APIs-v1-v2-and-v3)
- [Upgrading from Templating API v3](https://developer.zendesk.com/api-reference/help_center/help-center-templates/v3/)
- [Upgrading from Templating API v2](https://developer.zendesk.com/api-reference/help_center/help-center-templates/v2/)
- [Setting up the GitHub integration with your help center theme](https://support.zendesk.com/hc/en-us/articles/4408832476698-Setting-up-the-GitHub-integration-with-your-help-center-theme)
