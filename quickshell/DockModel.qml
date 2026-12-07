pragma Singleton

import Quickshell
import QtQuick
import Quickshell.Hyprland

Singleton {
    id: root

    //  Pinned dock apps ─
    //  `match` lists the app ids / window classes that belong to this icon.
    //  An empty list means the entry is an action (Trash) and never tracks
    //  running windows.
    readonly property var pinnedApps: [
        { key: "files", icon: "system-file-manager", exec: ["dolphin"], match: ["org.kde.dolphin", "dolphin"] },
        { key: "firefox", icon: "firefox", exec: ["firefox"], match: ["firefox", "navigator"] },
        { key: "terminal", icon: "utilities-terminal", exec: ["foot"], match: ["foot", "footclient"] },
        { key: "fooyin", icon: "multimedia-audio-player", exec: ["fooyin"], match: ["fooyin", "org.fooyin.fooyin"] },
        { key: "settings", icon: "preferences-system", exec: ["systemsettings"], match: ["org.kde.systemsettings", "systemsettings", "kdesystemsettings"] },
        { key: "discord", icon: "discord", exec: ["vesktop"], match: ["vesktop", "discord"], separatorAfter: true },
        { key: "trash", icon: "user-trash", exec: ["dolphin", "trash://"], match: [] }
    ]

    //  Windows belonging to these apps are ignored entirely.
    readonly property var ignoredApps: ["org.quickshell", "quickshell"]

    //  Recent window addresses, most recent first. Used to pick the most
    //  recently focused window when an app has more than one.
    property var focusOrder: []

    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (event.name === "activewindowv2")
                root.noteFocus(event.data);
        }
    }

    //  Live window aggregation ─
    //  This binding reads the toplevel list and each window's appId/class, so
    //  QML re-evaluates it when a window opens, closes, or remaps.
    readonly property var groupedWindows: {
        const pinned = pinnedApps.map(function () { return []; });
        const dynamic = new Map();
        const order = [];
        const values = Hyprland.toplevels.values || [];

        for (const win of values) {
            if (!win)
                continue;

            const appIdRaw = win.wayland ? String(win.wayland.appId || "") : "";
            const clsRaw = win.lastIpcObject ? String(win.lastIpcObject.class || "") : "";
            const appId = normalize(appIdRaw);
            const cls = normalize(clsRaw);
            const keys = [appId, cls].filter(Boolean);
            if (keys.length === 0)
                continue;
            if (keys.some(function (key) { return ignoredApps.indexOf(key) >= 0; }))
                continue;

            let pinnedIndex = -1;
            for (let i = 0; i < pinnedApps.length && pinnedIndex < 0; i++) {
                const match = pinnedApps[i].match;
                if (match && match.some(function (id) { return keys.indexOf(normalize(id)) >= 0; }))
                    pinnedIndex = i;
            }

            if (pinnedIndex >= 0) {
                pinned[pinnedIndex].push(win);
                continue;
            }

            const key = keys[0];
            if (!dynamic.has(key)) {
                const rawKey = appId ? appIdRaw : clsRaw;
                dynamic.set(key, {
                    key: "app:" + key,
                    appId: rawKey,
                    icon: resolveAppIcon(rawKey, key, clsRaw),
                    windows: []
                });
                order.push(key);
            }
            dynamic.get(key).windows.push(win);
        }

        const apps = order.map(function (key) { return dynamic.get(key); });
        apps.sort(function (a, b) { return addressOf(a.windows[0]) - addressOf(b.windows[0]); });

        return { pinned: pinned, dynamic: apps };
    }

    //  Stable dynamic app list. Reuse the previous array when the set of
    //  non-dock apps has not changed, so the dock Repeater does not rebuild
    //  when a pinned app opens or closes a window.
    property var nonDockApps: []

    onGroupedWindowsChanged: root.updateNonDockApps()
    Component.onCompleted: root.updateNonDockApps()

    function updateNonDockApps() {
        const next = groupedWindows.dynamic;
        if (sameApps(next, nonDockApps))
            return;
        nonDockApps = next;
    }

    function sameApps(a, b) {
        if (a.length !== b.length)
            return false;

        for (let i = 0; i < a.length; i++) {
            if (a[i].key !== b[i].key || a[i].appId !== b[i].appId || a[i].icon !== b[i].icon)
                return false;
            if (a[i].windows.length !== b[i].windows.length)
                return false;
            for (let j = 0; j < a[i].windows.length; j++) {
                if (a[i].windows[j].address !== b[i].windows[j].address)
                    return false;
            }
        }
        return true;
    }

    function windowsFor(entry) {
        if (entry.windows !== undefined)
            return entry.windows;

        for (let i = 0; i < pinnedApps.length; i++) {
            if (pinnedApps[i].key === entry.key)
                return groupedWindows.pinned[i] || [];
        }
        return [];
    }

    function activate(entry) {
        const wins = windowsFor(entry);
        if (wins.length > 0) {
            focusWindow(pickWindow(wins));
            return;
        }
        if (entry.exec)
            Quickshell.execDetached(entry.exec);
    }

    function normalize(value) {
        return String(value || "").toLowerCase().replace(/\.desktop$/, "");
    }

    function normalizeAddress(address) {
        if (!address)
            return "";
        let value = String(address).trim().toLowerCase();
        if (!value.startsWith("0x"))
            value = "0x" + value;
        return value;
    }

    function addressOf(win) {
        const value = parseInt(win && win.address ? win.address : "", 16);
        return isNaN(value) ? 0 : value;
    }

    function noteFocus(address) {
        const value = normalizeAddress(address);
        if (value === "")
            return;

        const next = [value];
        for (const item of focusOrder) {
            if (item !== value && next.length < 64)
                next.push(item);
        }
        focusOrder = next;
    }

    function resolveAppIcon(rawKey, key, clsRaw) {
        const entry = DesktopEntries.byId(rawKey)
            || (key !== rawKey && DesktopEntries.byId(key))
            || (clsRaw && DesktopEntries.byId(clsRaw))
            || (clsRaw && DesktopEntries.byId(normalize(clsRaw)))
            || DesktopEntries.heuristicLookup(rawKey)
            || DesktopEntries.heuristicLookup(key);
        return entry && entry.icon ? entry.icon : (rawKey || key);
    }

    function focusWindow(win) {
        if (!win || !win.address)
            return;

        const address = normalizeAddress(win.address);
        root.noteFocus(address);

        Hyprland.dispatch(
            'hl.dsp.focus({ window = "address:' + address + '"})'
        );
        Hyprland.dispatch('hl.dsp.window.alter_zorder({ window = "address:' + address + '", mode = "top" })');
    }

    function focusRank(win) {
        const history = win.lastIpcObject ? win.lastIpcObject.focusHistoryID : undefined;
        if (typeof history === "number" && history >= 0)
            return history;
        return 1e9 + addressOf(win);
    }

    function pickWindow(wins) {
        for (const address of focusOrder) {
            for (const win of wins) {
                if (normalizeAddress(win.address) === address)
                    return win;
            }
        }

        let best = wins[0];
        let bestRank = focusRank(best);
        for (let i = 1; i < wins.length; i++) {
            const rank = focusRank(wins[i]);
            if (rank < bestRank) {
                best = wins[i];
                bestRank = rank;
            }
        }
        return best;
    }
}
