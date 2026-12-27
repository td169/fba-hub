# FBA Hub

Open `index.html` in your browser (double-click it).

- `index.html`: the app
- `my-data.js`: your starting records. Private; `.gitignore` keeps it out of git. Do not drag it into a GitHub upload.

- `supabase.js`: the official Supabase library, version 2.121.0
- `supabase-setup.sql`: creates the online records table and its access rules

Changes you make are saved in that browser only, unless online records are turned on. Use Home > Download backup either way.

## Online records

Set `SUPA_URL` and `SUPA_KEY` near the top of the script in `index.html` to the Supabase project URL and publishable key. The app then asks for a login and keeps records in Supabase. Both values are safe to publish because the rules in `supabase-setup.sql` protect the data. Never use a secret or service_role key.

Not built yet: automatic Gmail reading, screenshot reading, Amazon fee lookup.

## Amazon tab

The tab reads `amazon-data.js`, which does not exist until you create it. Ask Claude Code to fetch the data with the `amazon-sp` tools and write the file in this shape (sales in GBP):

```js
window.AMAZON = {
  updated: "YYYY-MM-DD HH:mm",
  days: 30,
  sales: { units: 0, revenue: 0 },
  stock: [ { asin: "", title: "", available: 0, inbound: 0, reserved: 0 } ]
};
```

Do not include buyer names or addresses. Refresh the page afterwards.
