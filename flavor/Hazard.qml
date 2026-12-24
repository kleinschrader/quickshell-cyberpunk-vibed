import QtQuick
import qs.config

// Diagonal warning stripes.
Canvas {
    property color tint: Theme.redDim

    visible: Theme.showFlavor
    implicitWidth: 96
    implicitHeight: 12
    onTintChanged: requestPaint()

    onPaint: {
        const ctx = getContext("2d");
        ctx.clearRect(0, 0, width, height);
        ctx.fillStyle = tint;
        for (let x = 0; x + height + 5 <= width; x += 10) {
            ctx.beginPath();
            ctx.moveTo(x + height, 0);
            ctx.lineTo(x + height + 5, 0);
            ctx.lineTo(x + 5, height);
            ctx.lineTo(x, height);
            ctx.fill();
        }
    }
}
