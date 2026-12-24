import QtQuick
import QtQuick.Shapes
import qs.config

// A panel with chamfered corners. Set any of tl/tr/br/bl to cut that corner.
Item {
    id: root

    property color fill: Theme.bg
    property color stroke: Theme.redMid
    property real strokeWidth: 1
    property real tl: 0
    property real tr: 0
    property real br: Theme.cut
    property real bl: 0

    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer

        ShapePath {
            id: p
            readonly property real o: root.strokeWidth / 2
            readonly property real r: root.width - o
            readonly property real b: root.height - o

            fillColor: root.fill
            strokeColor: root.stroke
            strokeWidth: root.strokeWidth
            joinStyle: ShapePath.MiterJoin

            startX: o + root.tl; startY: o
            PathLine { x: p.r - root.tr; y: p.o }
            PathLine { x: p.r; y: p.o + root.tr }
            PathLine { x: p.r; y: p.b - root.br }
            PathLine { x: p.r - root.br; y: p.b }
            PathLine { x: p.o + root.bl; y: p.b }
            PathLine { x: p.o; y: p.b - root.bl }
            PathLine { x: p.o; y: p.o + root.tl }
            PathLine { x: p.o + root.tl; y: p.o }
        }
    }
}
