# dmgbuild settings for KeepAwake.dmg, used by scripts/package.sh:
#   dmgbuild -s scripts/dmg/settings.py -D app=<KeepAwake.app> -D background=<background.png> \
#            -D icon=<AppIcon.icns> KeepAwake <out.dmg>
# The window size and icon positions must match scripts/dmg/make-background.swift.
import os.path

app = defines["app"]  # noqa: F821 (provided by dmgbuild)
app_name = os.path.basename(app)

format = "UDZO"
filesystem = "HFS+"
files = [app]
symlinks = {"Applications": "/Applications"}
# The mounted volume shows the app icon in Finder's sidebar and on the desktop (optional)
icon = defines.get("icon")  # noqa: F821

background = defines["background"]  # noqa: F821; background@2x.png next to it is picked up for Retina
# The height includes the title bar (about 28 points) on top of the 360-point background.
# Finder may also show its path bar at the bottom if the user turned it on. The icons sit a
# little above the middle so that each icon together with its label looks centered.
window_rect = ((200, 120), (600, 388))
default_view = "icon-view"
show_status_bar = False
show_tab_view = False
show_toolbar = False
show_pathbar = False
show_sidebar = False
icon_size = 96
text_size = 13
# Centers of the icons, from the top left of the window
icon_locations = {
    app_name: (160, 150),
    "Applications": (440, 150),
}
