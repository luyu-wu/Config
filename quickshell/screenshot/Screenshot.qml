pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io

Singleton {
    id: root
    property bool active: false
    property bool overlayVisible: false

    //  Entry points
    // Invoking the shortcut again while a capture is in progress cancels it.
    function start(): void {
        if (root.active) {
            root.cancel();
            return;
        }
        root.active = true;
        root.overlayVisible = false;
        freezeTimer.restart();
    }

    function cancel(): void {
        if (!root.active)
            return;
        root.teardown();
    }

    function discardFrames() {
        const paths = root.framePaths();
        if (paths.length > 0)
            cleanupProcess.exec(["rm", "-f"].concat(paths));
    }

    function teardown(): void {
        captureProcess.running = false;
        freezeTimer.stop();
        if (!screenshotProcess.running) {
            root.discardFrames();
            root.frames = {};
        }
        root.active = false;
        root.overlayVisible = false;
    }

    GlobalShortcut {
        name: "region"
        description: "Take a region screenshot (press again to cancel)"
        onPressed: root.start()
    }

    function shellEscape(s) {
        return "'" + String(s).replace(/'/g, "'\\''") + "'";
    }

    property var frames: ({})

    function frameFor(screenName) {
        return root.frames[screenName] || "";
    }

    function framePaths() {
        const paths = [];
        for (const name in root.frames) {
            if (root.frames[name])
                paths.push(root.frames[name]);
        }
        return paths;
    }

    function screenScale(screenName) {
        const screens = Quickshell.screens;
        for (let i = 0; i < screens.length; i++) {
            if (screens[i].name === screenName)
                return screens[i].devicePixelRatio || 1;
        }
        return 1;
    }

    function saveScreenshot(x, y, width, height, screenName) {
        const framePath = root.frameFor(screenName);
        if (!framePath)
            return;

        const scale = root.screenScale(screenName);
        const cropWidth = Math.round(width * scale);
        const cropHeight = Math.round(height * scale);
        const cropX = Math.round(x * scale);
        const cropY = Math.round(y * scale);

        const picturesBase = Quickshell.env("XDG_PICTURES_DIR") || (Quickshell.env("HOME") + "/Pictures");
        const picturesDir = picturesBase + "/Screenshots";
        const timestamp = Qt.formatDateTime(new Date(), "yyyy-MM-dd_hh-mm-ss");
        const outputPath = `${picturesDir}/screenshot-${timestamp}.png`;

        root.overlayVisible = false;

        const ePicturesDir = root.shellEscape(picturesDir);
        const eOutputPath = root.shellEscape(outputPath);
        const eFrame = root.shellEscape(framePath);
        // Frames for the other outputs are not needed once one is chosen.
        const eOtherFrames = root.framePaths()
            .filter(p => p !== framePath)
            .map(p => root.shellEscape(p))
            .join(" ");

        const cmd = `mkdir -p ${ePicturesDir} && magick ${eFrame} -crop ${cropWidth}x${cropHeight}+${cropX}+${cropY} +repage ${eOutputPath} && wl-copy --type image/png < ${eOutputPath} && notify-send -a "Screenshot" -i ${eOutputPath} -h string:image-path:${eOutputPath} "Screenshot Saved" "Saved to ${picturesDir}"; rm -f ${eFrame}${eOtherFrames ? " " + eOtherFrames : ""}`;

        screenshotProcess.command = ["sh", "-c", cmd];
        screenshotProcess.running = true;
    }

    function beginCapture() {
        const stamp = `${Date.now()}-${Math.floor(Math.random() * 100000)}`;
        const frames = {};
        const captures = [];
        const screens = Quickshell.screens;
        for (let i = 0; i < screens.length; i++) {
            const screen = screens[i];
            const path = `/tmp/hqs-frame-${stamp}-${screen.name}.png`;
            frames[screen.name] = path;
            captures.push(`grim -l 0 -s ${screen.devicePixelRatio || 1} -o ${root.shellEscape(screen.name)} ${root.shellEscape(path)}`);
        }
        root.frames = frames;
        if (captures.length === 0) {
            root.teardown();
            return;
        }
        captureProcess.command = ["sh", "-c", captures.join(" && ")];
        captureProcess.running = true;
    }

    function onCaptureFinished(code) {
        if (code !== 0 || !root.active) {
            root.teardown();
            return;
        }
        root.overlayVisible = true;
    }

    Process {
        id: captureProcess

        running: false
        onExited: code => root.onCaptureFinished(code)
    }

    Process {
        id: cleanupProcess

        running: false
    }

    Timer {
        id: freezeTimer

        interval: 50
        repeat: false
        onTriggered: {
            if (root.active)
                root.beginCapture();
        }
    }

    Process {
        id: screenshotProcess

        running: false
        onExited: code => {
            if (code !== 0)
                console.error("Screenshot pipeline failed with exit code:", code);
            root.teardown();
        }
    }
}
