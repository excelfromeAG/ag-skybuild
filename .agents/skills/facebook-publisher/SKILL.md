---
name: facebook-publisher
description: Drafts, previews, and publishes text, link, or photo updates to the SkybuildUK Facebook Page via Meta Graph API.
---

# Facebook Publisher Skill

## Mission
Publish updates to the SkybuildUK Facebook Page from `D:\Projects\WEBSITES\Skybuild\skybuild.uk` using `publish_facebook.ps1` and Windows User environment variables (`FB_PAGE_ID`, `FB_PAGE_ACCESS_TOKEN`).

## Directives
1. **Approval Gate**: Always display the exact post copy, target link (if any), and local image path (if any) before running with `-Publish`. Never publish live without explicit confirmation.
2. **Environment Credentials**: Read `FB_PAGE_ID` and `FB_PAGE_ACCESS_TOKEN` exclusively from Windows User environment variables (`[Environment]::GetEnvironmentVariable(..., "User")`). Never hardcode or log tokens.
3. **Copy Guidelines**:
   - Match SkybuildUK's grounded, practical, direct tone.
   - Keep posts concise: 1–2 sentence hook, 2–3 concrete bullet points if needed, and a clear link back to `skybuild.uk` or the Blogger post.
4. **Media & Links**:
   - For link posts without a custom image, pass `-Link "<url>"` so Facebook generates the Open Graph link card.
   - For posts with a local image (e.g., from `public/` or `marketing/campaigns/`), pass `-ImagePath "<path>"` and include any URL inside `-Message`.
5. **Result Reporting**: Report the resulting Facebook Post ID, post type (Text, Link, or Photo), and direct post URL.
