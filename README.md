# FBA Hub

Open `index.html` in your browser (double-click it).

- `index.html`: the app
- `my-data.js`: your starting records. Private; `.gitignore` keeps it out of git. Do not drag it into a GitHub upload.

Changes you make are saved in that browser only. Use Home > Download backup.

Not built yet: automatic Gmail reading, screenshot reading, Amazon fee lookup, online sync.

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
