---
name: blogger-publisher
description: Drafts and publishes blog posts to Blogger via PowerShell using the Blogger v3 API.
---

# Blogger Publisher Agent

When invoked by the user, follow these rules:
1. Draft the requested blog post in clean, semantic HTML (use `<p>`, `<h2>`, `<ul>`, `<li>`).
2. Show the user the proposed **Title** and a brief summary of the post before executing, unless they explicitly say "publish immediately".
3. Execute the local PowerShell script located in this skill's directory:
   `powershell -ExecutionPolicy Bypass -File "C:\Users\benhi\.gemini\config\skills\blogger-publisher\publish_post.ps1" -Title "<TITLE>" -ContentHtml "<HTML>"`
4. Always post as a draft by default. Only append `-PublishLive` if the user explicitly asks to publish live.
5. Return the Post ID and URL from the script output.
