# ETF Price – KDE Plasma 6 widget

A tiny panel widget that shows the live price of an ETF and its daily change.
By default it tracks the **Amundi Prime All Country World UCITS ETF (Acc)** in USD
(Xetra: `WEBQ`, ISIN IE0003XJA0J9).

![Panel screenshot](screenshot.png)

- Green/red text for positive/negative day change
- Tooltip with day, week and year change
- Click the widget to refresh immediately; auto-refresh every 5 minutes
- Currency symbol is taken from the data, so changing the ticker is enough

## Requirements

KDE Plasma 6 (e.g. Fedora KDE, Nobara KDE, Arch, Kubuntu 24.10+) and an internet connection.
It does not work on GNOME.

## Install

```bash
git clone https://github.com/KaputterKerl/etf-price-plasmoid.git
cd etf-price-plasmoid
kpackagetool6 -t Plasma/Applet -i package     # use -u instead of -i to update
plasmashell --replace &                       # or log out and back in
```

Then right-click the panel → *Add Widgets…* → search for **ETF Price** → drag it onto the panel.

Uninstall: `kpackagetool6 -t Plasma/Applet -r org.local.etfprice`

## Configure

Edit the top of `package/contents/ui/main.qml` (or the installed copy in
`~/.local/share/plasma/plasmoids/org.local.etfprice/contents/ui/main.qml`):

| Property    | Default       | Meaning                                                      |
|-------------|---------------|--------------------------------------------------------------|
| `ticker`    | `WEBQ.DE`     | Yahoo Finance symbol, e.g. `WEBN.DE` (EUR), `VWCE.DE`, `AAPL` |
| `title`     | Amundi Prime… | Tooltip heading                                              |
| `refreshMs` | `300000`      | Refresh interval in milliseconds                             |

Restart Plasma afterwards: `plasmashell --replace &`

## Data source and limitations

Prices come from Yahoo Finance's unofficial chart endpoint. It is undocumented and may
change or rate-limit without notice; the widget then shows `?`. Quotes may be delayed and
are not investment advice. Week and year change are computed from daily closes
(current price vs. the close 7 days / 1 year ago).

## Troubleshooting

- Not in the widget list: `kpackagetool6 -t Plasma/Applet --list | grep etf`, then restart Plasma.
- "Unsupported widget": `metadata.json` needs `X-Plasma-API-Minimum-Version`.
- Errors: `plasmashell --replace 2>&1 | grep -iE "etf|qml"`

## License

[MIT](LICENSE)
