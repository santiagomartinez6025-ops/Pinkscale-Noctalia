import QtQuick

Item {
    id: root

    property string hours: "00"
    property string minutes: "00"
    property real uiScale: 1
    property string family: "Noto Sans"

    readonly property real size: 220 * uiScale
    readonly property real gap: 36 * uiScale

    implicitWidth: hoursText.implicitWidth + minutesText.implicitWidth + gap
    implicitHeight: Math.max(hourMetrics.tightBoundingRect.height, minuteMetrics.tightBoundingRect.height)

    TextMetrics {
        id: hourMetrics

        text: hoursText.text
        font: hoursText.font
    }

    TextMetrics {
        id: minuteMetrics

        text: minutesText.text
        font: minutesText.font
    }

    readonly property real hourTopOffset: hourMetrics.tightBoundingRect.y - hourMetrics.boundingRect.y
    readonly property real minuteTopOffset: minuteMetrics.tightBoundingRect.y - minuteMetrics.boundingRect.y

    Text {
        id: hoursText

        x: 0
        y: -root.hourTopOffset
        text: root.hours
        color: config.primary
        font.family: root.family
        font.pixelSize: root.size
        font.weight: Font.Medium
        font.variableAxes: ({
            "wdth": 30,
            "wght": 500
        })
    }

    Text {
        id: minutesText

        x: hoursText.implicitWidth + root.gap
        y: -root.minuteTopOffset
        text: root.minutes
        color: config.secondary
        font.family: root.family
        font.pixelSize: root.size
        font.weight: Font.Medium
        font.variableAxes: ({
            "wdth": 30,
            "wght": 500
        })
    }
}