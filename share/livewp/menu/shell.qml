// livewp menu: pick a live wallpaper and turn it on or off.
// Started by livewp-menu, which sets LIVEWP_DIR, LIVEWP_BIN, LIVEWP_LANG
// and LIVEWP_ICON. This is a separate Quickshell instance that quits when
// the menu closes, so it uses no memory while it is closed.
//
// While the menu is open, a shortcuts inhibitor sends every key to the menu
// instead of Hyprland. So Super+Q closes the menu, not the window behind it,
// and the menu handles its own shortcut (LIVEWP_MENU_KEY) and Alt+F1..F12.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

ShellRoot {
    id: shell

    readonly property string dir: Quickshell.env("LIVEWP_DIR") || Quickshell.env("HOME") + "/Videos/livewp"
    readonly property string bin: Quickshell.env("LIVEWP_BIN") || Quickshell.env("HOME") + "/.local/bin"
    readonly property string icon: Quickshell.env("LIVEWP_ICON") || ""
    readonly property bool indonesian: (Quickshell.env("LIVEWP_LANG") || "") === "id"

    // The shortcut that opens the menu, as in the Hyprland config. Pressed
    // again it closes the menu.
    readonly property var menuKey: parseKey(Quickshell.env("LIVEWP_MENU_KEY") || "ALT + SHIFT + W")

    readonly property var tr: indonesian ? {
        "search": "Cari wallpaper...",
        "active": "Aktif",
        "off": "Live wallpaper dimatikan",
        "emptyTitle": "Belum ada video",
        "emptyHint": "Taruh video di %1",
        "noMatch": "Tidak ada wallpaper yang cocok dengan “%1”",
        "loading": "Memuat..."
    } : {
        "search": "Search wallpaper...",
        "active": "Active",
        "off": "Live wallpaper is off",
        "emptyTitle": "No videos yet",
        "emptyHint": "Put videos in %1",
        "noMatch": "No wallpaper matches “%1”",
        "loading": "Loading..."
    }

    readonly property color accent: "#2dd4ec"

    // State
    property var videos: []         // file names from livewp-list
    property bool listed: false
    property var items: []          // { file, name, key }
    property var thumbs: ({})       // file name -> thumbnail path
    property string current: ""     // from .current
    property bool live: true
    property bool closing: false
    property string query: ""

    readonly property var shown: {
        const q = query.trim().toLowerCase();
        if (!q)
            return items;
        return items.filter(it => it.name.toLowerCase().includes(q) || it.file.toLowerCase().includes(q));
    }

    // "moonlit-mountain.1080p.mp4" -> "Moonlit Mountain"
    function prettyName(file) {
        let n = file.replace(/\.[^.]+$/, "");
        n = n.replace(/\.(\d{3,4}p|\d+x\d+)$/i, "");
        n = n.replace(/[-_]+/g, " ").replace(/\s+/g, " ").trim();
        return n.split(" ").map(w => w === w.toLowerCase() ? w.charAt(0).toUpperCase() + w.slice(1) : w).join(" ") || file;
    }

    // Videos on lines 1-12 of shortcut.txt first, with their key, then the rest.
    function buildItems() {
        const all = new Set(videos);
        const used = new Set();
        const list = [];
        const lines = shortcutFile.loaded ? shortcutFile.text().split("\n") : [];
        for (let i = 0; i < lines.length && i < 12; i++) {
            const f = lines[i];
            if (f && all.has(f) && !used.has(f)) {
                used.add(f);
                list.push({ file: f, name: prettyName(f), key: "F" + (i + 1) });
            }
        }
        for (const f of videos)
            if (!used.has(f))
                list.push({ file: f, name: prettyName(f), key: "" });
        items = list;
        selectCurrent();
    }

    function selectCurrent() {
        const i = shown.findIndex(it => it.file === current);
        grid.currentIndex = i >= 0 ? i : 0;
        grid.positionViewAtIndex(grid.currentIndex, GridView.Contain);
    }

    function apply(it) {
        if (!it)
            return;
        if (live && it.file === current)
            return;
        Quickshell.execDetached([bin + "/livewp-set", it.file]);
        current = it.file;
        live = true;
        recheck.restart();
    }

    function setLive(on) {
        if (on && !current) {
            // Nothing played yet: turning on means playing the selection.
            apply(shown[grid.currentIndex]);
            return;
        }
        Quickshell.execDetached([bin + "/livewp-toggle", on ? "on" : "off"]);
        live = on;
        recheck.restart();
    }

    function move(step) {
        if (shown.length === 0)
            return;
        const i = Math.max(0, Math.min(shown.length - 1, grid.currentIndex + step));
        grid.currentIndex = i;
        grid.positionViewAtIndex(i, GridView.Contain);
    }

    // "ALT + SHIFT + W" -> { mods, key }
    function parseKey(text) {
        const names = { "SUPER": Qt.MetaModifier, "WIN": Qt.MetaModifier, "META": Qt.MetaModifier,
            "ALT": Qt.AltModifier, "SHIFT": Qt.ShiftModifier, "CTRL": Qt.ControlModifier, "CONTROL": Qt.ControlModifier };
        let mods = 0, key = -1;
        for (const part of text.toUpperCase().split(/[\s+]+/).filter(p => p)) {
            if (names[part] !== undefined)
                mods |= names[part];
            else
                key = Qt["Key_" + part.charAt(0) + part.slice(1).toLowerCase()] ?? Qt["Key_" + part] ?? -1;
        }
        return { mods: mods, key: key };
    }

    // Keys typed in the search box. Returns true when the key was used.
    function handleKey(key, modifiers) {
        const mods = (modifiers || 0) & (Qt.MetaModifier | Qt.AltModifier | Qt.ShiftModifier | Qt.ControlModifier);

        // Super+Q closes the menu. Hyprland doesn't see it while the menu is open.
        if (key === Qt.Key_Q && mods === Qt.MetaModifier) {
            close();
            return true;
        }
        if (key === menuKey.key && mods === menuKey.mods) {
            close();
            return true;
        }
        // Alt+F1..F12 still set the wallpaper while the menu is open.
        if (mods === Qt.AltModifier && key >= Qt.Key_F1 && key <= Qt.Key_F12) {
            apply(items.find(it => it.key === "F" + (key - Qt.Key_F1 + 1)));
            return true;
        }
        // Other Super shortcuts do nothing here, and don't type into the search.
        if (mods & Qt.MetaModifier)
            return true;

        switch (key) {
        case Qt.Key_Escape:
            close();
            return true;
        case Qt.Key_Tab:
        case Qt.Key_Backtab:
            setLive(!live);
            return true;
        case Qt.Key_Return:
        case Qt.Key_Enter:
            apply(shown[grid.currentIndex]);
            return true;
        case Qt.Key_Left:
            move(-1);
            return true;
        case Qt.Key_Right:
            move(1);
            return true;
        case Qt.Key_Up:
            move(-3);
            return true;
        case Qt.Key_Down:
            move(3);
            return true;
        }
        return false;
    }

    function close() {
        if (closing)
            return;
        closing = true;
        quitTimer.start();
    }

    // Data

    Process {
        id: listProc
        running: true
        command: [shell.bin + "/livewp-list"]
        stdout: StdioCollector {
            onStreamFinished: {
                shell.videos = this.text.split("\n").filter(l => l !== "");
                shell.listed = true;
                shell.buildItems();
            }
        }
        onExited: code => {
            if (code !== 0) {
                shell.listed = true;
                shell.buildItems();
            }
        }
    }

    Process {
        id: thumbProc
        running: true
        command: [shell.bin + "/livewp-thumbs"]
        stdout: SplitParser {
            onRead: line => {
                const tab = line.indexOf("\t");
                if (tab < 0)
                    return;
                const t = Object.assign({}, shell.thumbs);
                t[line.slice(0, tab)] = line.slice(tab + 1);
                shell.thumbs = t;
            }
        }
    }

    Process {
        id: statusProc
        running: true
        command: [shell.bin + "/livewp-toggle", "status"]
        stdout: StdioCollector {
            onStreamFinished: shell.live = this.text.trim() === "on"
        }
    }

    // A switch takes a moment. Ask again afterwards, in case it failed.
    Timer {
        id: recheck
        interval: 3000
        onTriggered: statusProc.running = true
    }

    FileView {
        id: shortcutFile
        path: shell.dir + "/shortcut.txt"
        printErrors: false
        onLoaded: if (shell.listed) shell.buildItems()
        onLoadFailed: if (shell.listed) shell.buildItems()
    }

    // Alt+F1..F12 while the menu is open moves the "Active" badge too.
    FileView {
        id: currentFile
        path: shell.dir + "/.current"
        printErrors: false
        watchChanges: true
        onFileChanged: reload()
        onLoaded: {
            shell.current = this.text().trim();
            if (grid.count > 0 && grid.currentIndex <= 0)
                shell.selectCurrent();
        }
    }

    Timer {
        id: quitTimer
        interval: 130
        onTriggered: Qt.quit()
    }

    // Window

    PanelWindow {
        id: win

        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"

        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "livewp-menu"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

        // Keys go to the menu, not to Hyprland, while it is open. Closing the
        // menu removes the inhibitor, so Super+Q works as usual again.
        ShortcutInhibitor {
            id: inhibitor
            window: win
            enabled: true
            // Hyprland stopped it: Super+Q would reach the window behind the
            // menu again, so close the menu right away.
            onCancelled: shell.close()
        }

        // Click outside the popup closes the menu.
        MouseArea {
            anchors.fill: parent
            onClicked: shell.close()
        }

        Rectangle {
            id: popup

            readonly property int pad: 26
            readonly property int gap: 14

            width: 840
            height: column.implicitHeight + pad * 2
            anchors.centerIn: parent
            radius: 24
            color: Qt.rgba(0.05, 0.13, 0.18, 0.95)
            border.width: 1
            border.color: Qt.rgba(0.6, 0.88, 0.96, 0.16)

            opacity: shell.closing ? 0 : 1
            scale: shell.closing ? 0.98 : 1
            Component.onCompleted: { opacity = 0; scale = 0.96; showAnim.start(); }

            ParallelAnimation {
                id: showAnim
                NumberAnimation { target: popup; property: "opacity"; to: 1; duration: 170; easing.type: Easing.OutCubic }
                NumberAnimation { target: popup; property: "scale"; to: 1; duration: 200; easing.type: Easing.OutCubic }
            }
            Behavior on opacity { enabled: shell.closing; NumberAnimation { duration: 120 } }
            Behavior on scale { enabled: shell.closing; NumberAnimation { duration: 120 } }

            // Clicks on the popup itself must not close it.
            MouseArea { anchors.fill: parent }

            Column {
                id: column
                x: popup.pad
                y: popup.pad
                width: popup.width - popup.pad * 2
                spacing: 20

                // Header
                Item {
                    width: parent.width
                    height: 48

                    Image {
                        id: logo
                        width: 48
                        height: 48
                        anchors.verticalCenter: parent.verticalCenter
                        source: shell.icon ? "file://" + shell.icon : ""
                        sourceSize: Qt.size(96, 96)
                        mipmap: true
                        opacity: shell.live ? 1 : 0.75
                        Behavior on opacity { NumberAnimation { duration: 200 } }
                    }

                    Text {
                        anchors.left: logo.right
                        anchors.leftMargin: 16
                        anchors.verticalCenter: parent.verticalCenter
                        text: "Live Wallpaper"
                        color: shell.live ? "#f4f8fb" : "#a3b2bf"
                        font.pixelSize: 24
                        font.weight: Font.DemiBold
                        Behavior on color { ColorAnimation { duration: 200 } }
                    }

                    Text {
                        anchors.right: toggle.left
                        anchors.rightMargin: 16
                        anchors.verticalCenter: parent.verticalCenter
                        text: shell.tr.off
                        color: "#8fa3b2"
                        font.pixelSize: 14
                        opacity: shell.live ? 0 : 1
                        Behavior on opacity { NumberAnimation { duration: 200 } }
                    }

                    Switch {
                        id: toggle
                        anchors.right: closeButton.left
                        anchors.rightMargin: 18
                        anchors.verticalCenter: parent.verticalCenter
                        on: shell.live
                        accent: shell.accent
                        onToggled: shell.setLive(!shell.live)
                    }

                    // Close button: only closes the menu.
                    Rectangle {
                        id: closeButton
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        width: 36
                        height: 36
                        radius: 18
                        color: Qt.rgba(1, 1, 1, closeMouse.pressed ? 0.2 : closeMouse.containsMouse ? 0.13 : 0.06)
                        border.width: 1
                        border.color: Qt.rgba(1, 1, 1, closeMouse.containsMouse ? 0.2 : 0.1)
                        Behavior on color { ColorAnimation { duration: 120 } }

                        Repeater {
                            model: [45, -45]
                            Rectangle {
                                required property int modelData
                                anchors.centerIn: parent
                                width: 14
                                height: 2
                                radius: 1
                                rotation: modelData
                                color: closeMouse.containsMouse ? "#ffffff" : "#c3cdd6"
                                antialiasing: true
                            }
                        }

                        MouseArea {
                            id: closeMouse
                            anchors.fill: parent
                            anchors.margins: -2
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: shell.close()
                        }
                    }
                }

                // Grid: 3 columns, 2 rows visible, scrolls when there are more.
                Item {
                    width: parent.width
                    height: grid.cellHeight * 2 - popup.gap

                    // The view is one gap taller than this box, so the last row's
                    // gap is cut off here and every row lines up with the edges.
                    // A little room around it keeps the cyan border of the top row.
                    Item {
                        anchors.fill: parent
                        anchors.topMargin: -3
                        anchors.leftMargin: -3
                        anchors.rightMargin: -3
                        clip: true

                        GridView {
                            id: grid
                            x: 3
                            y: 3

                            readonly property int tileWidth: Math.floor((parent.width - 6 - popup.gap * 2) / 3)

                            // One extra pixel, so rounding never drops the third column.
                            width: (tileWidth + popup.gap) * 3 + 1
                            height: cellHeight * 2
                            cellWidth: tileWidth + popup.gap
                            cellHeight: Math.round(tileWidth * 9 / 16) + 36 + popup.gap
                            boundsBehavior: Flickable.StopAtBounds
                            highlightFollowsCurrentItem: false
                            model: shell.shown
                            cacheBuffer: cellHeight * 2

                            delegate: Tile {
                                required property var modelData
                                required property int index
                                width: grid.tileWidth
                                height: grid.cellHeight - popup.gap
                                name: modelData.name
                                key: modelData.key
                                thumb: shell.thumbs[modelData.file] || ""
                                active: modelData.file === shell.current
                                selected: index === grid.currentIndex
                                live: shell.live
                                accent: shell.accent
                                activeText: shell.tr.active
                                liveText: "Live"
                                onClicked: {
                                    grid.currentIndex = index;
                                    shell.apply(modelData);
                                }
                            }
                        }
                    }

                    // Thin scroll bar, only when the list scrolls.
                    Rectangle {
                        visible: grid.contentHeight > grid.height + 1
                        anchors.right: parent.right
                        anchors.rightMargin: -popup.pad / 2 - 2
                        y: grid.visibleArea.yPosition * parent.height
                        width: 3
                        height: grid.visibleArea.heightRatio * parent.height
                        radius: 1.5
                        color: Qt.rgba(1, 1, 1, grid.moving ? 0.35 : 0.18)
                    }

                    // Empty folder, or nothing matches the search.
                    Column {
                        anchors.centerIn: parent
                        width: parent.width - 40
                        spacing: 8
                        visible: shell.listed && shell.shown.length === 0

                        Text {
                            width: parent.width
                            horizontalAlignment: Text.AlignHCenter
                            wrapMode: Text.Wrap
                            text: shell.items.length === 0 ? shell.tr.emptyTitle : shell.tr.noMatch.arg(shell.query.trim())
                            color: "#dce6ec"
                            font.pixelSize: 18
                            font.weight: Font.DemiBold
                        }
                        Text {
                            width: parent.width
                            visible: shell.items.length === 0
                            horizontalAlignment: Text.AlignHCenter
                            wrapMode: Text.Wrap
                            text: shell.tr.emptyHint.arg(shell.dir.replace(Quickshell.env("HOME"), "~"))
                            color: "#8fa3b2"
                            font.pixelSize: 14
                        }
                    }

                    Text {
                        anchors.centerIn: parent
                        visible: !shell.listed
                        text: shell.tr.loading
                        color: "#8fa3b2"
                        font.pixelSize: 14
                    }
                }

                // Search
                Rectangle {
                    width: parent.width
                    height: 44
                    radius: 22
                    color: Qt.rgba(1, 1, 1, search.activeFocus ? 0.075 : 0.055)
                    border.width: 1
                    border.color: Qt.rgba(1, 1, 1, search.activeFocus ? 0.14 : 0.07)

                    // Magnifying glass
                    Canvas {
                        id: glass
                        x: 16
                        anchors.verticalCenter: parent.verticalCenter
                        width: 18
                        height: 18
                        onPaint: {
                            const ctx = getContext("2d");
                            ctx.strokeStyle = "#c9d5de";
                            ctx.lineWidth = 2;
                            ctx.lineCap = "round";
                            ctx.beginPath();
                            ctx.arc(7.5, 7.5, 5.8, 0, Math.PI * 2);
                            ctx.stroke();
                            ctx.beginPath();
                            ctx.moveTo(12, 12);
                            ctx.lineTo(16.5, 16.5);
                            ctx.stroke();
                        }
                    }

                    TextInput {
                        id: search
                        anchors.left: glass.right
                        anchors.leftMargin: 12
                        anchors.right: parent.right
                        anchors.rightMargin: 16
                        anchors.verticalCenter: parent.verticalCenter
                        color: "#eef4f8"
                        selectionColor: Qt.rgba(0.18, 0.83, 0.93, 0.4)
                        font.pixelSize: 15
                        clip: true
                        focus: true
                        activeFocusOnTab: false

                        onTextChanged: {
                            shell.query = text;
                            grid.currentIndex = 0;
                            grid.positionViewAtBeginning();
                        }

                        Keys.onPressed: event => {
                            if (shell.handleKey(event.key, event.modifiers))
                                event.accepted = true;
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: search.text === ""
                            text: shell.tr.search
                            color: "#7f93a2"
                            font: search.font
                        }
                    }
                }
            }
        }

        Component.onCompleted: search.forceActiveFocus()
    }
}
