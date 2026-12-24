import QtQuick
import Quickshell
import Quickshell.Services.Pam

// Password state shared by every monitor, checked through PAM.
Scope {
    id: root

    property string password: ""
    property bool revealed: false    // show the real characters
    property bool failed: false
    property string notice: ""       // anything PAM wants to say, e.g. a lockout
    readonly property bool checking: pam.active

    signal unlocked()
    signal rejected()

    onPasswordChanged: {
        if (password !== "") failed = false;
        else revealed = false;
    }

    function submit(): void {
        if (checking || password === "") return;
        failed = false;
        revealed = false;
        notice = "";
        if (!pam.start()) reject();
    }

    function reject(): void {
        password = "";
        failed = true;
        rejected();
    }

    PamContext {
        id: pam
        config: "login"   // same rules as logging in, including the lockout

        onPamMessage: {
            if (responseRequired) respond(root.password);
            else if (message) root.notice = message;
        }
        onCompleted: result => {
            if (result === PamResult.Success) {
                root.password = "";
                root.unlocked();
            } else {
                root.reject();
            }
        }
    }
}
