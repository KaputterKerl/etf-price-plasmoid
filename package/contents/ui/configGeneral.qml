import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    property alias cfg_ticker: tickerField.text
    property alias cfg_title: titleField.text
    property alias cfg_refreshMin: refreshSpin.value

    Kirigami.FormLayout {
        QQC2.TextField {
            id: tickerField
            Kirigami.FormData.label: i18n("Yahoo Finance ticker:")
            placeholderText: "WEBQ.DE"
        }
        QQC2.Label {
            text: i18n("Find tickers at finance.yahoo.com (search name or ISIN).\nUSD: WEBQ.DE · EUR: WEBN.DE · others: VWCE.DE, AAPL, …")
            font: Kirigami.Theme.smallFont
            opacity: 0.7
        }
        QQC2.TextField {
            id: titleField
            Kirigami.FormData.label: i18n("Tooltip title:")
            placeholderText: i18n("(fund name from Yahoo)")
        }
        QQC2.SpinBox {
            id: refreshSpin
            Kirigami.FormData.label: i18n("Refresh every (minutes):")
            from: 1
            to: 1440
        }
    }
}
