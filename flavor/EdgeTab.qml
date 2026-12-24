import QtQuick
import QtQuick.Shapes
import qs.config

// Thick section on the outside of a panel's border.
Shape {
    id: root
    property bool flip: false   // true for a left edge

    visible: Theme.showFlavor
    width: 6
    preferredRendererType: Shape.CurveRenderer
    transform: Scale { origin.x: root.width / 2; xScale: root.flip ? -1 : 1 }

    ShapePath {
        fillColor: Theme.redMid
        strokeColor: "transparent"
        startX: 0; startY: 0
        PathLine { x: root.width; y: root.width }
        PathLine { x: root.width; y: root.height - root.width }
        PathLine { x: 0; y: root.height }
        PathLine { x: 0; y: 0 }
    }
}
