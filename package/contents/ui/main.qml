import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PC
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root

    // Settings: right-click the widget -> Configure. Defaults live in contents/config/main.xml.
    readonly property string ticker: Plasmoid.configuration.ticker.trim() || "WEBQ.DE"
    readonly property int refreshMs: Math.max(1, Plasmoid.configuration.refreshMin) * 60000
    onTickerChanged: { price = "…"; name = ""; refresh() }

    property string name: ""
    property string price: "…"
    property real chg: 0   // day, %
    property bool noTradeYet: false // session open, but no trade yet today
    property real wk: 0    // 7 days, %
    property real yr: 0    // 1 year, %

    function pct(v) { return (v >= 0 ? "+" : "") + v.toFixed(2) + " %" }
    readonly property string dayText: noTradeYet ? "–" : pct(chg)
    readonly property string summary: noTradeYet ? price : price + "  " + dayText
    readonly property color tint: noTradeYet ? Kirigami.Theme.textColor : chg >= 0 ? "#2ecc71" : "#e74c3c"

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
                name = m.longName || m.symbol
                // Yahoo reports 0.00 % between session open and the first trade of the day.
                const open = m.currentTradingPeriod && m.currentTradingPeriod.regular.start
                noTradeYet = !!open && Date.now() / 1000 >= open && m.regularMarketTime < open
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

    toolTipMainText: Plasmoid.configuration.title || name
    toolTipSubText: "Day: " + dayText + "\nWeek: " + pct(wk) + "\nYear: " + pct(yr)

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
