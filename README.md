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

Uninstall: `kpackagetool6 -t Plasma/Applet -r io.github.kaputterkerl.etfprice`

## Configure

Right-click the widget → *Configure ETF Price…*:

- **Yahoo Finance ticker** – default `WEBQ.DE` (USD). Use `WEBN.DE` for the EUR line, or any
  other symbol such as `VWCE.DE` or `AAPL`. The currency symbol follows the data automatically.
  Find tickers by searching the ETF name or ISIN on [finance.yahoo.com](https://finance.yahoo.com);
  the symbol is shown next to the name. Exchange suffixes: `.DE` Xetra, `.L` London, `.AS` Amsterdam.
- **Tooltip title** – optional; by default the fund name from Yahoo is shown.
- **Refresh interval** – in minutes (default 5).

Changes apply immediately, no restart needed.

### Popular tickers

All accumulating (Acc) UCITS ETFs, verified to return data from Yahoo Finance in the listed currency.

| ETF | EUR | USD |
|-----|-----|-----|
| Amundi Prime All Country World | `WEBN.DE` | `WEBQ.DE` |
| Vanguard FTSE All-World | `VWCE.DE` | `VWRA.L` |
| iShares Core MSCI World | `EUNL.DE` | `IWDA.L` |
| Xtrackers MSCI World | `XDWD.DE` | `XDWD.L` |
| iShares Core S&P 500 | `SXR8.DE` | `CSPX.L` |
| Vanguard S&P 500 | `VUAA.DE` | `VUAA.L` |
| iShares Core MSCI EM IMI | `EMIM.AS` | `EIMI.L` |

The USD lines trade in London (`.L`). Don't mix them up with the GBP lines (e.g. `SWDA.L`, `EMIM.L`
quote in pence).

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
