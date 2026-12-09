---
name: linkedin-publisher
description: Drafts, previews, and publishes text, link, or image updates to the SkybuildUK LinkedIn Company Page via the LinkedIn REST Posts API.
---

# LinkedIn Publisher Skill

## Mission
Publish updates to the SkybuildUK LinkedIn Company Page from `D:\Projects\WEBSITES\Skybuild\skybuild.uk` using `publish_linkedin.ps1` and Windows User environment variables (`LINKEDIN_ORG_ID`, `LINKEDIN_ACCESS_TOKEN`).

## Directives
1. **Approval Gate**: Always display the exact post copy, target link (if any), and local image path (if any) before running with `-Publish`. Never publish live without explicit confirmation.
2. **Environment Credentials**: Read `LINKEDIN_ORG_ID` and `LINKEDIN_ACCESS_TOKEN` exclusively from Windows User environment variables (`[Environment]::GetEnvironmentVariable(..., "User")`). Never hardcode or log tokens.
3. **Copy Guidelines**:
   - Match SkybuildUK's grounded, practical, direct tone.
   - Keep posts concise: 1–2 sentence hook, 2–3 concrete bullet points if needed, and a clear link back to `skybuild.uk` or the Blogger post.
4. **Media & Links**:
   - For text-only posts, pass `-Message "..."`.
   - For link/article posts, pass `-Link "<url>"` (and optional `-LinkTitle "..."`, `-LinkDescription "..."`, `-ImagePath "<path>"` as thumbnail). Note: LinkedIn's `/rest/posts` API does not auto-scrape URLs, so provide `-LinkTitle` for clean article cards.
   - For image posts without an article card, pass `-ImagePath "<path>"` (and optional `-AltText "..."`) and include any URL inside `-Message`.
5. **Result Reporting**: Report the resulting LinkedIn Post URN, post type (Text, Article, or Image), and direct post URL.

## First-Time Setup Checklist (LinkedIn Company Page)
1. Create an app in the LinkedIn Developer Portal and link it to your SkybuildUK LinkedIn Company Page.
2. Under **Products**, request access to **Community Management API** (required for `w_organization_social` on Company Pages).
3. Generate an OAuth 2.0 access token with the `w_organization_social` scope (you must be an `ADMINISTRATOR` or `CONTENT_ADMIN` on the Company Page).
4. Find your numeric Company Page Organization ID (from the Page admin URL, e.g. `linkedin.com/company/<ORG_ID>/admin/`).
5. Save both in Windows User environment variables:
   - `LINKEDIN_ORG_ID` = `<your-numeric-org-id>`
   - `LINKEDIN_ACCESS_TOKEN` = `<your-oauth-access-token>`
   *(Note: LinkedIn OAuth access tokens typically expire every 60 days and must be refreshed or regenerated.)*
