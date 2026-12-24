import QtQuick
import qs.config

// Barcode drawn from `code`: the same text always gives the same pattern.
Canvas {
    id: root

    property string code: ""
    property color tint: Theme.flavor

    visible: Theme.showFlavor
    implicitWidth: 132
    implicitHeight: 18
    onCodeChanged: requestPaint()
    onTintChanged: requestPaint()

    onPaint: {
        const ctx = getContext("2d");
        ctx.clearRect(0, 0, width, height);
        ctx.fillStyle = tint;

        let seed = 2166136261;
        for (const c of code) seed = Math.imul(seed ^ c.charCodeAt(0), 16777619) >>> 0;
        const next = () => {
            seed = (Math.imul(seed, 1664525) + 1013904223) >>> 0;
            return seed / 4294967296;
        };

        // Solid bars at both ends, blocks in between
        for (const [x, w] of [[0, 8], [10, 2], [14, 1], [width - 15, 1], [width - 12, 2], [width - 8, 8]])
            ctx.fillRect(x, 0, w, height);
        const cell = 3;
        const rows = Math.floor(height / cell);
        for (let x = 18; x + cell <= width - 18; x += cell)
            for (let y = 0; y < rows; y++)
                if (next() > 0.5) ctx.fillRect(x, y * cell, cell, cell);
    }
}
