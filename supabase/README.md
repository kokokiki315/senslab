# Online leaderboard setup (Supabase, free tier)

GitHub Pages only serves static files, so the scores live in a free Supabase database.
Until you do this, the leaderboard shows each player's own best runs from their browser.

1. Create a free account at https://supabase.com and click **New project**. Any name and region are fine.
2. Open **SQL Editor → New query**, paste the contents of [`schema.sql`](schema.sql), and click **Run**.
   (If you ran an older version of it, run it again: it adds the game, sensitivity, DPI and cm/360 columns.)
3. Open **Project Settings → API** (or **Data API**) and copy:
   - the **Project URL**, like `https://abcdefgh.supabase.co`
   - the **anon / public** key (a long `eyJ...` string, or `sb_publishable_...` on newer projects)
4. In `index.html`, find this line and paste both values in:
   ```js
   const LB={url:'',key:''};
   ```
   for example
   ```js
   const LB={url:'https://abcdefgh.supabase.co',key:'eyJhbGciOi...'};
   ```
5. Commit and push. The game-over screen now has a name box and **Submit score**, and the
   leaderboard shows the online top 10 (all time and this week).

The anon key is meant to be public: the row-level security in `schema.sql` only lets visitors
read scores and add new ones, never edit or delete them. Never put the `service_role` key in the page.

**About cheating:** any browser game that sends its own score can be faked by someone who opens
the developer tools. The checks in `schema.sql` throw out impossible scores, and you can delete
bad rows any time in **Table Editor → roach_scores**.

Free Supabase projects pause after a week with no traffic; if the board stops loading, open the
dashboard and click **Restore**.

## Progress backups (backup codes)

Players can save their achievements, best runs and sensitivity to a short code like
`ROACH-7KF2-QX9D` and restore it on any device. No accounts and no personal data.

To turn it on, run [`backups.sql`](backups.sql) once in **SQL Editor → New query → Run**
(it's also included at the end of `schema.sql`, so running that whole file again works too).

How it works:
- The browser can't read or list the `roach_backups` table. It can only call two functions:
  `roach_backup` (save, returns the code) and `roach_restore` (load by code).
- Codes are 8 random characters (no 0/O/1/I to avoid mix-ups), so they can't be guessed.
- Once a player has a code, their progress saves to it automatically after every game. Each save
  merges what's already in the backup first, so playing on a phone and a PC never loses anything.
- If someone loses their code, it can't be recovered: there's no email or account behind it.
