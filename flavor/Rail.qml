import QtQuick
import qs.config

// Dotted ruler that runs down the margin of a panel.
Canvas {
    visible: Theme.showFlavor
    implicitWidth: 8
    onHeightChanged: requestPaint()

    onPaint: {
        const ctx = getContext("2d");
        ctx.clearRect(0, 0, width, height);
        ctx.fillStyle = Theme.flavor;
        for (let i = 0, y = 0; y < height; i++, y += 8)
            ctx.fillRect(0, y, i % 8 === 0 ? 8 : 2, 1);
    }
}
