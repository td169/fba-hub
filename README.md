# FBA Hub

Open `index.html` in your browser (double-click it).

- `index.html`: the app
- `my-data.js`: your starting records. Private; `.gitignore` keeps it out of git. Do not drag it into a GitHub upload.

- `supabase.js`: the official Supabase library, version 2.121.0
- `supabase-setup.sql`: creates the online records table and its access rules
- `supabase-two-step.sql`: makes the database require two-step sign-in
- `supabase-pd.sql`: shares the Need to buy list, and nothing else, with a deal bot

Changes you make are saved in that browser only, unless online records are turned on. Use Home > Download backup either way.

## Online records

Set `SUPA_URL` and `SUPA_KEY` near the top of the script in `index.html` to the Supabase project URL and publishable key. The app then asks for a login and keeps records in Supabase. Both values are safe to publish because the rules in `supabase-setup.sql` protect the data. Never use a secret or service_role key.

### Two-step sign-in

Home > Two-step sign-in links an authenticator app to your login. Once it is on, run `supabase-two-step.sql` in the Supabase SQL editor, so the database refuses anyone who has only the password. Run it after setup, not before, or the app cannot open your records. If you get locked out, run `drop policy "two-step sign-in required" on public.hub;` in the same place.

Not built yet: automatic Gmail reading, screenshot reading, Amazon fee lookup.

## Costs and refunds

Total spent is orders minus refunds, plus everything in the Costs tab and the fees on your Amazon statements. A monthly or yearly cost counts one payment on its first date and one more each time it falls due, until you press Stop. Returned and Cancelled orders are left out of stock.

## Sales summary and Analytics

The four circles on Home cover the chosen period, by order date:

- **Profit on sales** is sales minus Amazon's fees on them and what the units sold cost to buy, oldest stock first. It leaves out Amazon's monthly selling fee, which still counts in Total spent.
- **Sales revenue** fills to the share left after Amazon's fees.
- **Units sold** fills to the share of all units sent to Amazon.
- **ROI** is profit divided by what the units sold cost.

A sale with its own `fee` uses it. Any other sale gets an average worked out from the statements. The spending charts are on Analytics.

## Import

Home > Import reads an `email-import*.json` file. These files hold private records, and `.gitignore` keeps them out of git. The app shows every new or changed item with a tick box and saves nothing until you press Add ticked items. Orders match on shop and order number, and costs match on `id`, so importing twice does not add duplicates.

```json
{ "fbaHubImport": 1,
  "orders": [ { "shop": "", "ref": "", "date": "YYYY-MM-DD", "total": 0, "refund": 0, "status": "Ordered", "courier": "", "tracking": "", "note": "", "items": [ { "name": "", "qty": 1, "line": 0, "asin": "" } ], "group": "Orders", "tick": true } ],
  "costs": [ { "id": "", "name": "", "type": "Subscription", "amount": 0, "date": "YYYY-MM-DD", "every": "month", "until": "", "note": "", "group": "Costs", "tick": true } ],
  "statements": [ { "id": "amz-YYYY-MM-DD", "from": "YYYY-MM-DD", "to": "YYYY-MM-DD", "sales": 0, "refunds": 0, "fees": 0, "monthly": 0 } ],
  "sales": [ { "id": "Amazon order number", "date": "YYYY-MM-DD", "asin": "", "name": "", "qty": 1, "total": 0, "fee": 0 } ],
  "replaces": [],
  "avoid": [ "Brand name" ] }
```

`every` is `month`, `year` or empty for a one-off. `statements` are Amazon settlement periods, with every amount written as a positive number. Fees count as spending from the `from` date. `replaces` lists the `id` of any cost those fees already include, such as Amazon charging your card, so it is taken out when the statements are added. `sales` are Amazon orders, matched on order number; leave buyer names and addresses out. `monthly` is the part of a statement's `fees` that is Amazon's monthly selling fee, and `fee` is the exact Amazon fee on a sale: leave either out if you do not know it. A sale with `qty` 0 and no `asin` is other income, such as delivery paid by buyers. Statements and sales already saved are updated when the file knows more.

## Product pictures

Products show Amazon's picture for their ASIN, loaded straight from Amazon when the page opens. An item can also have its own picture: put `img` (an https address) on it in an import file, or add pictures to products already saved with `"pics": [ { "name": "Product name", "img": "https://..." } ]`. If no picture loads, the first letter of the name shows.

## Brands to avoid

**Need to buy.** Deal check lists the deals you still have to buy. A deal can be added by a link that carries it after `#pd=` (that part of an address is never sent to the website), or saved from the sums you work out by hand. Change the buy price and the profit is worked out again. A deal leaves the list when an order for it is added, or when you press Bought.

**Sharing the list with a bot.** After `supabase-pd.sql` has been run, the page keeps a copy of the open list in its own table, `pd`. A bot with its own key can read that list and save a price, stock and ROI check next to it. It can do nothing else. The word `FINGERPRINT` in the file must be replaced with the SHA-256 of the bot's key, never the key itself. The refresh icon on a card, and Refresh all, load the last check. They do not check anything live.

Deal check and Orders warn you when a product name contains a brand on your list. Search the list at the top of Deal check: type a brand or a whole product name and it says whether to stay away. Add or remove brands there too, or add many at once with `avoid` in an import file. The list is saved with your records, not in this repository. A warning only means the name matches, and no warning does not mean a brand is safe.

## Amazon tab

The tab shows the statements you have imported, and units sent and sold for each product. It can also show live stock and sales from `amazon-data.js`, which does not exist until you create it. Ask Claude Code to fetch the data with the `amazon-sp` tools and write the file in this shape (sales in GBP):

```js
window.AMAZON = {
  updated: "YYYY-MM-DD HH:mm",
  days: 30,
  sales: { units: 0, revenue: 0 },
  stock: [ { asin: "", title: "", available: 0, inbound: 0, reserved: 0 } ]
};
```

Do not include buyer names or addresses. Refresh the page afterwards.
