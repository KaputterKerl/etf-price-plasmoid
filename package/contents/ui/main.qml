import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PC

PlasmoidItem {
    id: root

    // Yahoo Finance ticker. WEBQ.DE = Amundi Prime All Country World Acc, USD, Xetra.
    // EUR line: WEBN.DE. The currency symbol follows the ticker automatically.
    readonly property string ticker: "WEBQ.DE"
    readonly property string title: "Amundi Prime All Country World (Acc)"
    readonly property int refreshMs: 300000 // 5 minutes

    property string price: "…"
    property real chg: 0   // day, %
    property real wk: 0    // 7 days, %
    property real yr: 0    // 1 year, %

    function pct(v) { return (v >= 0 ? "+" : "") + v.toFixed(2) + " %" }
    readonly property string summary: price + "  " + pct(chg)
    readonly property color tint: chg >= 0 ? "#2ecc71" : "#e74c3c"

    function refresh() {
        const x = new XMLHttpRequest()
        x.onload = () => {
            try {
                const r = JSON.parse(x.responseText).chart.result[0]
                const m = r.meta, t = r.timestamp, c = r.indicators.quote[0].close
                const p = m.regularMarketPrice
                const n = p.toFixed(2)
                price = ({ USD: "$" + n, GBP: "£" + n, EUR: n + " €" })[m.currency] || n + " " + m.currency
                chg = m.regularMarketChangePercent
                const weekAgo = t[t.length - 1] - 7 * 86400
                let w = null, y = null
                for (let i = 0; i < t.length; i++) {
                    if (c[i] === null) continue
                    if (y === null) y = c[i]
                    if (t[i] <= weekAgo) w = c[i]
                }
                wk = w ? (p / w - 1) * 100 : 0
                yr = y ? (p / y - 1) * 100 : 0
            } catch (e) { price = "?" }
        }
        x.onerror = () => price = "?"
        x.open("GET", "https://query1.finance.yahoo.com/v8/finance/chart/" + ticker + "?range=1y&interval=1d")
        x.send()
    }
    Timer { interval: root.refreshMs; running: true; repeat: true; triggeredOnStart: true; onTriggered: root.refresh() }

    toolTipMainText: title
    toolTipSubText: "Day: " + pct(chg) + "\nWeek: " + pct(wk) + "\nYear: " + pct(yr)

    compactRepresentation: MouseArea {
        Layout.minimumWidth: lbl.implicitWidth + 12
        Layout.preferredWidth: lbl.implicitWidth + 12
        onClicked: root.refresh()
        PC.Label {
            id: lbl
            anchors.centerIn: parent
            text: root.summary
            color: root.tint
        }
    }

    fullRepresentation: PC.Label {
        text: root.summary
        color: root.tint
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        Layout.minimumWidth: 160
        Layout.minimumHeight: 40
    }
}
