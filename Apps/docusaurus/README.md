---
site: https://docusaurus.io
source: https://github.com/facebook/docusaurus
keywords: [documentation, docs site, static site generator, Markdown, MDX, React, GitBook, MkDocs]
---

# Docusaurus

Docusaurus is the documentation site generator from Meta, used by React, Jest, Supabase and thousands of other projects. You write docs and blog posts in Markdown or MDX, and Docusaurus turns them into a fast website with a sidebar, versioned docs, search, dark mode and translations. This app starts with the classic starter site in its data folder and runs the Docusaurus server on it, so every change you save shows up in the browser right away.

## Features

- Docs and blog from Markdown and MDX
- Live reload while you edit
- Sidebars, versioned docs and translations
- Dark mode and themeable React components
- Search plug-ins and SEO-friendly pages
- Build a static site to host anywhere

## How to use

1. Open the app to see the starter site.
2. Edit the files in the app's site folder (docs, blog, src/pages, docusaurus.config.js) with the Files app or your editor.
3. Save and the page reloads with your changes. Run npm run build in the container to make a static copy.

## Before you install

The site lives in the app's site folder (/DATA/AppData/docusaurus/site). Edit the Markdown there and the page updates by itself. This runs the Docusaurus development server, meant for writing. To publish, build the site (npm run build) and host the build folder with any web server.
