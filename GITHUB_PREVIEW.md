# Preview and GitHub hosting

## Open the visual preview
Open `preview.html` in a modern browser. It is a clickable visual prototype with sample opportunity cards, filters, and registration/login modals. The forms are demonstration-only and do not create accounts or save data.

## Publish this preview with GitHub Pages
1. Create a new GitHub repository named `county-procurement-portal`.
2. Upload `preview.html` to the repository root and rename it `index.html`.
3. In the repository, open Settings → Pages.
4. Under Build and deployment, choose Deploy from a branch.
5. Select `main` and `/ (root)`, then Save.
6. GitHub will show the public Pages URL after deployment finishes.

## Important
GitHub Pages can host the static visual preview, but it cannot run the secure Next.js/Supabase application backend. For the real registration/login, vendor approval, private opportunity access, and admin dashboard, deploy the Next.js app to a server host such as Vercel and connect a Supabase project. Keep secrets out of GitHub. Do not commit `.env.local`.
