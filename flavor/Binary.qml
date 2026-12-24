import QtQuick
import qs.config

// A word written out in binary, one letter per line. Yes, you can decode it.
Micro {
    property string word: ""
    text: [...word].map(c => c.charCodeAt(0).toString(2).padStart(8, "0")).join("\n")
    font.capitalization: Font.MixedCase
    font.letterSpacing: 2
    lineHeight: 0.95
}
