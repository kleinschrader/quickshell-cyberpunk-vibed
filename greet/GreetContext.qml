import QtQuick
import Quickshell
import Quickshell.Services.Greetd

// Login state for the greeter. Same shape as the lock screen's LockContext,
// but the password goes to greetd, which starts the session on success.
Scope {
    id: root

    property string user
    property list<string> command   // the session to start

    property string password: ""
    property bool revealed: false
    property bool failed: false
    property string notice: ""
    property bool checking: false

    signal rejected()

    onPasswordChanged: {
        if (password !== "") failed = false;
        else revealed = false;
    }

    function submit(): void {
        if (checking || password === "") return;
        if (user === "" || command.length === 0) {
            reject("no user or session to start");
            return;
        }
        failed = false;
        revealed = false;
        notice = "";
        checking = true;
        if (!Greetd.available) {
            preview.restart();
            return;
        }
        if (Greetd.state !== GreetdState.Inactive) Greetd.cancelSession();
        Greetd.createSession(user);
    }

    function reject(message: string): void {
        if (Greetd.available && Greetd.state !== GreetdState.Inactive) Greetd.cancelSession();
        checking = false;
        password = "";
        notice = message;
        failed = true;
        rejected();
    }

    // Outside greetd (a preview), every attempt fails
    Timer {
        id: preview
        interval: 600
        onTriggered: root.reject("preview, greetd isn't running")
    }

    Connections {
        target: Greetd

        function onAuthMessage(message: string, error: bool, responseRequired: bool, echoResponse: bool) {
            if (responseRequired) Greetd.respond(root.password);
            else if (message) root.notice = message;
        }
        function onAuthFailure(message: string) { root.reject(message); }
        function onError(error: string) { root.reject(error); }
        function onReadyToLaunch() {
            root.password = "";
            Greetd.launch(root.command);
        }
    }
}
