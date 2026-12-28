# FBA Hub

Open `index.html` in your browser (double-click it).

- `index.html`: the app
- `my-data.js`: your starting records. Private; `.gitignore` keeps it out of git. Do not drag it into a GitHub upload.

- `supabase.js`: the official Supabase library, version 2.121.0
- `supabase-setup.sql`: creates the online records table and its access rules
- `supabase-two-step.sql`: makes the database require two-step sign-in

Changes you make are saved in that browser only, unless online records are turned on. Use Home > Download backup either way.

## Online records

Set `SUPA_URL` and `SUPA_KEY` near the top of the script in `index.html` to the Supabase project URL and publishable key. The app then asks for a login and keeps records in Supabase. Both values are safe to publish because the rules in `supabase-setup.sql` protect the data. Never use a secret or service_role key.

### Passwords

The app asks for a new password the first time it is opened with a login it has not checked, and again once the password is a year old. It must have at least 12 characters, with a capital letter, a small letter, a number and a symbol, and must not contain the email name. Changing it signs out other devices. Set the same length and character rules in Supabase under Authentication > Sign In / Providers > Email, and turn on the setting that requires the current password when changing it.

### Two-step sign-in

Home > Two-step sign-in links an authenticator app to your login. Once it is on, run `supabase-two-step.sql` in the Supabase SQL editor, so the database refuses anyone who has only the password. Run it after setup, not before, or the app cannot open your records. If you get locked out, run `drop policy "two-step sign-in required" on public.hub;` in the same place.

Not built yet: automatic Gmail reading, screenshot reading, Amazon fee lookup.

## Costs and refunds

Total spent is orders minus refunds, plus everything in the Costs tab. A monthly or yearly cost counts one payment on its first date and one more each time it falls due, until you press Stop. Returned and Cancelled orders are left out of stock.

## Import from email

Home > Import from email reads an `email-import*.json` file. These files hold private records, and `.gitignore` keeps them out of git. The app shows every new or changed item with a tick box and saves nothing until you press Add ticked items. Orders match on shop and order number, and costs match on `id`, so importing twice does not add duplicates.

```json
{ "fbaHubImport": 1,
  "orders": [ { "shop": "", "ref": "", "date": "YYYY-MM-DD", "total": 0, "refund": 0, "status": "Ordered", "courier": "", "tracking": "", "note": "", "items": [ { "name": "", "qty": 1, "line": 0, "asin": "" } ], "group": "Orders", "tick": true } ],
  "costs": [ { "id": "", "name": "", "type": "Subscription", "amount": 0, "date": "YYYY-MM-DD", "every": "month", "until": "", "note": "", "group": "Costs", "tick": true } ] }
```

`every` is `month`, `year` or empty for a one-off.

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
