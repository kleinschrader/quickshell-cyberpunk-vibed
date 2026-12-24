import QtQuick
import qs.components
import qs.config

// Tiny technical print.
Label {
    visible: Theme.showFlavor && text !== ""
    color: Theme.flavor
    font.pixelSize: 12
    font.weight: Font.DemiBold
    font.letterSpacing: 1
    font.capitalization: Font.AllUppercase
}
