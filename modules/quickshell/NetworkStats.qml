import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    id: root

    property real receiveRate: -1
    property real transmitRate: -1
    property var previousCounters: ({})
    property double previousTime: 0

    function formatRate(rate: real): string {
        if (rate < 0)
            return "—"

        const units = ["B/s", "KiB/s", "MiB/s", "GiB/s"]
        let value = rate
        let unit = 0
        while (value >= 1024 && unit < units.length - 1) {
            value /= 1024
            ++unit
        }
        return `${value.toFixed(unit === 0 ? 0 : 1)} ${units[unit]}`
    }

    function updateCounters(contents: string): void {
        const now = Date.now()
        const elapsed = (now - previousTime) / 1000
        const counters = Object.create(null)
        let received = 0
        let transmitted = 0

        for (const line of contents.split("\n")) {
            const separator = line.lastIndexOf(":")
            if (separator < 0)
                continue

            const name = line.slice(0, separator).trim()
            if (name === "lo")
                continue

            // /proc/net/dev lists receive bytes first, then transmit bytes after eight receive fields.
            const fields = line.slice(separator + 1).trim().split(/\s+/)
            const rx = Number(fields[0])
            const tx = Number(fields[8])
            if (!Number.isFinite(rx) || !Number.isFinite(tx))
                continue

            counters[name] = [rx, tx]
            const previous = previousCounters[name]
            if (previous) {
                if (rx >= previous[0])
                    received += rx - previous[0]
                if (tx >= previous[1])
                    transmitted += tx - previous[1]
            }
        }

        const hasBaseline = previousTime > 0 && elapsed > 0
        receiveRate = hasBaseline ? received / elapsed : -1
        transmitRate = hasBaseline ? transmitted / elapsed : -1
        previousCounters = counters
        previousTime = now
    }

    FileView {
        id: networkCounters
        path: "/proc/net/dev"
        onLoaded: root.updateCounters(text())
        onLoadFailed: {
            root.previousTime = 0
            root.previousCounters = Object.create(null)
            root.receiveRate = -1
            root.transmitRate = -1
        }
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: networkCounters.reload()
    }
}
