//@ pragma Env QSG_RHI_BACKEND=vulkan
//@ pragma Env QT_SCALE_FACTOR=1
//@ pragma UseQApplication
import Quickshell
import "osd"
import "screenshot"
import "notifications"

ShellRoot {
    Corners {}

    Wallpaper {}

    Bar {}

    Spotlight {}

    Hyprview {}

    OsdWindow {}

    NotificationPopups {}

    ScreenshotOverlay {}

    //AI {}

    DynamicDock {}
}
