# Sounding: website version

This folder is the whole site. Everything runs in the browser; there is no server to maintain.

| File | What it is |
|---|---|
| `index.html` | The game (prompts and scoring data are built in) |
| `config.js` | Leaderboard settings. Edit this one file to switch the leaderboard on |
| `favicon.svg` | Tab icon |
| `supabase.sql` | One-time database setup for the leaderboard |
| `vendor/` | Supabase's browser library (MIT licence), so the site doesn't depend on another server |

## 1. Put it online (pick one, all free)

**Netlify Drop (fastest, no account needed to try):** open app.netlify.com/drop and drag this whole folder onto the page. You get a live link in a few seconds. Create a free account to keep the site and choose its name.

**GitHub Pages:** see the next section.

**Cloudflare Pages:** Workers & Pages > Create > Pages > Upload assets, then drag in this folder.

The game works straight away. Until step 2 is done, the leaderboard says it isn't set up and players' bests are kept on their own devices.

## Publishing on GitHub Pages

The folder is ready as it is: `index.html` sits at the top level, `.nojekyll` tells GitHub to serve the files untouched, and `404.html` sends mistyped links back to the game.

**In the browser (no git needed):**
1. On github.com, click **New repository**. Name it (for example `sounding`), make it **Public**, and create it with no README.
2. On the empty repository's page, click **uploading an existing file**. Drag in *everything inside* this folder, including the `vendor` folder, and click **Commit changes**. `.nojekyll` is a hidden file: on a Mac press **Cmd+Shift+.** in Finder to show it before dragging. If it gets left out the site still works; it just tells GitHub to skip an unneeded build step.
3. Go to **Settings > Pages**. Under **Build and deployment**, choose **Deploy from a branch**, branch **main**, folder **/ (root)**, then **Save**.
4. After a minute or two the address appears at the top of that page: `https://<your-username>.github.io/sounding/`.

**With git (Terminal):**
```
cd ~/Desktop/sounding/site
git init -b main
git add -A
git commit -m "Sounding"
git remote add origin https://github.com/<your-username>/sounding.git
git push -u origin main
```
Then do step 3 above.

**Updating later:** rebuild with `python3 build_site.py` in the sounding folder, then upload the new `index.html` (in the browser: **Add file > Upload files**), or run `git add -A && git commit -m "Update" && git push` from the `site` folder.

The repository is public, so anyone can see `config.js`. That's expected: the Supabase key in it is the public one. Never commit the secret or `service_role` key.

## 2. Switch on the shared leaderboard (about 10 minutes, free)

1. Create a free project at supabase.com.
2. In the project, open **SQL Editor**, paste in all of `supabase.sql`, and click **Run**.
3. Under **Authentication > Sign In / Providers**, turn on **Allow anonymous sign-ins**. Each player's browser gets a private anonymous ID, so nobody needs an account. Their chosen diver name is the only thing shown.
4. Under **Project Settings > API** (or **API Keys**), copy the **Project URL** and the public **anon** (or **publishable**) key.
5. Paste both into `config.js` and upload the folder again (or just the updated `config.js`).

The public key is meant to be visible in the page. The database rules in `supabase.sql` are what keep each player to their own row. Never put the secret or `service_role` key in `config.js`.

**Moderating:** open **Table Editor > players** in Supabase and delete any row (for example, a rude name).

**Good to know:**
- Scores are checked against sensible limits (daily dive 0–700 points, depth 0–20,000 m). Someone determined could still post a fake score inside those limits, which is normal for a hobby leaderboard.
- Only a player's first daily dive of each day counts. For endless dives, the board keeps each player's best.
- Clearing browser data gives a player a new anonymous ID, so they'd show up as a new entry.
- If the site gets a lot of traffic, Supabase's free plan limits anonymous sign-ups per IP address per hour; the defaults are fine for sharing with friends. You can also turn on CAPTCHA protection under Authentication > Attack Protection.

## Updating the game later

Rebuild with `python3 build_site.py` (in the `sounding` folder), then upload the new `index.html`. Your `config.js` isn't overwritten.
