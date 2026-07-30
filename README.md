# KOS Markets static website

This repository is ready for direct deployment with Cloudflare Pages. The published pages are static HTML and require no PHP runtime, database, server function, environment variable, or build command.

## Cloudflare Pages

1. Connect the GitHub repository `supergama6/KOS2`.
2. Select the branch `KOS2-v3`.
3. Set **Framework preset** to `None`.
4. Leave **Build command** blank and set **Build output directory** to `/`.
5. Deploy.

Cloudflare Pages will serve `index.html` for the root route. Every internal link uses a static `.html` page. The `_headers` file is automatically applied by Cloudflare Pages. The `_redirects` file permanently redirects legacy `.php` URLs to their static HTML equivalents, so visitors never reach a PHP source file.

## Updating content

The legacy PHP files remain as source snapshots only and are not used by the published site. After changing a PHP source page or shared template, run the following command before committing so the matching static HTML is refreshed:

```powershell
Set-Location 'C:\Users\shuyi\Documents\Codex\Projects\KOS2'
powershell -NoProfile -ExecutionPolicy Bypass -File .\tools\build-static.ps1
```

`contact.html` opens a pre-filled email to `info@kosmarkets.com` using the visitor's email application. `demo.html` forwards visitors to the existing secure KOS Markets registration portal. These flows require no server-side deployment.
