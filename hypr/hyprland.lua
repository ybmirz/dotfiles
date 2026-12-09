-- DRAFT: same behaviour as the live hyprland 0.45.2 .conf, for Hyprland 0.57.x. Not in use.
-- Source: ~/.config/hypr/*.conf as of 2026-11-23. Lines marked UNSURE need your eyes or a live test.
-- Agreed Phase 2 changes (new binds, gaps, Oxocarbon) are NOT here on purpose.
-- Install later as ~/.config/hypr/hyprland.lua, with windowrules.lua beside it.

local home = os.getenv("HOME")
local scr  = home .. "/.local/share/bin"
local run  = hl.dsp.exec_cmd
local function sh(name) return run(scr .. "/" .. name) end
local function rofi(cmd) return run("pkill -x rofi || " .. scr .. "/" .. cmd) end

---- MONITORS ---------------------------------------------------------------
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })
hl.monitor({ output = "DP-3",     mode = "1920x1080@60.0", position = "1920x0", scale = 1 })
hl.monitor({ output = "HDMI-A-1", mode = "1920x1080@60.0", position = "0x0",    scale = 1 })  -- unplugged today

---- ENVIRONMENT ------------------------------------------------------------
hl.env("PATH", (os.getenv("PATH") or "") .. ":" .. scr)
hl.env("XDG_CURRENT_DESKTOP", "Hyprland")
hl.env("XDG_SESSION_TYPE", "wayland")
hl.env("XDG_SESSION_DESKTOP", "Hyprland")
hl.env("QT_QPA_PLATFORM", "wayland;xcb")
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")
hl.env("QT_WAYLAND_DISABLE_WINDOWDECORATION", "1")
hl.env("QT_AUTO_SCREEN_SCALE_FACTOR", "1")
hl.env("MOZ_ENABLE_WAYLAND", "1")
hl.env("GDK_SCALE", "1")
-- UNSURE: hyprctl setcursor takes only hyprcursor themes now, so the cursor also goes in the environment.
hl.env("XCURSOR_THEME", "Bibata-Modern-Ice")
hl.env("XCURSOR_SIZE", "20")

---- AUTOSTART (was exec-once) ----------------------------------------------
hl.on("hyprland.start", function()
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
    hl.exec_cmd("dbus-update-activation-environment --systemd --all")
    hl.exec_cmd("systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")
    hl.exec_cmd(scr .. "/polkitkdeauth.sh")
    hl.exec_cmd("waybar")
    hl.exec_cmd("blueman-applet")
    hl.exec_cmd("udiskie --no-automount --smart-tray")
    hl.exec_cmd("nm-applet --indicator")
    hl.exec_cmd("dunst")
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")
    -- swwwallpaper.sh calls swww, which is gone: no wallpaper, so a black screen. awww directly, last picture chosen.
    hl.exec_cmd("awww-daemon >/dev/null 2>&1 & for i in 1 2 3 4 5 6 7 8 9 10; do awww query >/dev/null 2>&1 && break; sleep 0.5; done; awww img \"$HOME/.cache/hyde/wall.set\"")
    hl.exec_cmd(scr .. "/batterynotify.sh")                   -- no battery here; kept for sameness
end)

-- was "exec" in themes/common.conf and theme.conf: ran on every reload. config.reloaded also fires on first load (seen in the 0.57.2 check).
local function theme_settings()
    local g = "gsettings set org.gnome.desktop.interface "
    hl.exec_cmd("hyprctl setcursor Bibata-Modern-Ice 20")
    for _, v in ipairs({
        "cursor-theme 'Bibata-Modern-Ice'", "cursor-size 20", "font-name 'Cantarell 10'",
        "document-font-name 'Cantarell 10'", "monospace-font-name 'CaskaydiaCove Nerd Font Mono 9'",
        "font-antialiasing 'rgba'", "font-hinting 'full'", "icon-theme Tela-circle-grey",
        "gtk-theme Graphite-Mono", "color-scheme prefer-dark",
    }) do hl.exec_cmd(g .. v) end
end
hl.on("config.reloaded", theme_settings)

---- OPTIONS ----------------------------------------------------------------
local active   = { colors = { "rgba(78a9ffff)" } }              -- Oxocarbon, as the Mac borders
local inactive = { colors = { "rgba(393939ff)" } }
hl.config({
    input = {
        kb_layout = "us",
        kb_options = "caps:escape,shift:both_capslock",         -- confirmed live on 0.45.2
        follow_mouse = 1, sensitivity = 0, force_no_accel = true, numlock_by_default = true,
        touchpad = { natural_scroll = false },
    },
    general = {
        gaps_in = 3, gaps_out = 8, border_size = 2, layout = "dwindle", resize_on_border = true,
        col = { active_border = active, inactive_border = inactive },
    },
    group = {
        col = { border_active = active, border_inactive = inactive,
                border_locked_active = active, border_locked_inactive = inactive },
    },
    decoration = {
        rounding = 10, dim_special = 0.3,
        shadow = { enabled = false },
        blur = { enabled = true, size = 6, passes = 3, new_optimizations = true,
                 ignore_opacity = true, xray = false, special = true },
    },
    dwindle = { preserve_split = true },      -- pseudotile no longer exists as an option
    master  = { new_status = "master" },
    misc = { vrr = 0, disable_hyprland_logo = true, disable_splash_rendering = true, force_default_wallpaper = 0,
             background_color = "rgb(161616)" },          -- visible even if the wallpaper fails
    xwayland = { force_zero_scaling = true },
    animations = { enabled = true },
})
hl.device({ name = "epic-mouse-v1", sensitivity = -0.5 })   -- stale example; matches nothing here
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

---- ANIMATIONS -------------------------------------------------------------
hl.curve("wind",   { type = "bezier", points = { {0.05, 0.9},  {0.1, 1.05} } })
hl.curve("winIn",  { type = "bezier", points = { {0.1, 1.1},   {0.1, 1.1} } })
hl.curve("winOut", { type = "bezier", points = { {0.3, -0.3},  {0, 1} } })
hl.curve("liner",  { type = "bezier", points = { {1, 1},       {1, 1} } })
hl.animation({ leaf = "windows",     enabled = true, speed = 6,  bezier = "wind",   style = "slide" })
hl.animation({ leaf = "windowsIn",   enabled = true, speed = 6,  bezier = "winIn",  style = "slide" })
hl.animation({ leaf = "windowsOut",  enabled = true, speed = 5,  bezier = "winOut", style = "slide" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 5,  bezier = "wind",   style = "slide" })
hl.animation({ leaf = "border",      enabled = true, speed = 1,  bezier = "liner" })
hl.animation({ leaf = "borderangle", enabled = true, speed = 30, bezier = "liner",  style = "loop" })
hl.animation({ leaf = "fade",        enabled = true, speed = 10, bezier = "default" })
hl.animation({ leaf = "workspaces",  enabled = true, speed = 5,  bezier = "wind" })

require("windowrules")                        -- UNSURE: path lookup beside this file
hl.layer_rule({ match = { namespace = "waybar" }, blur = true })

---- BINDS ------------------------------------------------------------------
local M = "SUPER"
local function b(keys, d, flags) return hl.bind(keys, d, flags) end
local lk, lr = { locked = true }, { locked = true, repeating = true }

-- dontkillsteam.sh used "hyprctl dispatch killactive", which 0.57 no longer accepts. Same behaviour, native.
local function close_not_steam()
    local w = hl.get_active_window()
    if w and w.class == "Steam" then                        -- UNSURE: Steam's class may be "steam" now
        hl.exec_cmd("xdotool windowunmap $(xdotool getactivewindow)")
    else
        hl.dispatch(hl.dsp.window.close())
    end
end
-- windowpin.sh: float if tiled, toggle pin, un-float again when it ends up unpinned.
local function pin_toggle()
    local w = hl.get_active_window()
    if not w then return end
    if w.pinned then                                         -- UNSURE: field name "pinned"
        hl.dispatch(hl.dsp.window.pin({ action = "toggle" }))
        hl.dispatch(hl.dsp.window.float({ action = "disable" }))
    else
        hl.dispatch(hl.dsp.window.float({ action = "enable" }))
        hl.dispatch(hl.dsp.window.pin({ action = "toggle" }))
    end
end

b(M .. " + SHIFT + P", run("hyprpicker -a"), { description = "Color Picker" })
b(M .. " + Q", close_not_steam)
b("ALT + F4", close_not_steam)
b(M .. " + Delete", hl.dsp.exit())
b(M .. " + W", hl.dsp.window.float({ action = "toggle" }))
b(M .. " + ALT + L", run("swaylock"))
b(M .. " + SHIFT + F", pin_toggle)
b(M .. " + BackSpace", sh("logoutlaunch.sh"))                -- UNSURE: wlogout actions may use old dispatch syntax
b("CTRL + ALT + W", run("killall waybar || (env reload_flag=1 " .. scr .. "/wbarconfgen.sh)"))

b(M .. " + T", run("kitty"))
b(M .. " + Return", run("kitty"))                             -- same key as fallback.lua
b(M .. " + E", run("dolphin"))
b(M .. " + C", run("code"))
b(M .. " + F", run("zen-browser"))
b("CTRL + SHIFT + Escape", sh("sysmonlaunch.sh"))
b(M .. " + O", run("obsidian"))
b(M .. " + D", run("nwg-displays"))
b(M .. " + M", run("spotify"))

b(M .. " + H", hl.dsp.window.move({ direction = "left" }))
b(M .. " + L", hl.dsp.window.move({ direction = "right" }))
b(M .. " + K", hl.dsp.window.move({ direction = "up" }))
b(M .. " + SHIFT + H", hl.dsp.window.move({ monitor = "HDMI-A-1" }))
b(M .. " + SHIFT + L", hl.dsp.window.move({ monitor = "DP-3" }))
b(M .. " + ALT + F", hl.dsp.window.fullscreen({ mode = "fullscreen" }))

b(M .. " + period", run("emote"))
b("ALT + SPACE", run("pidof albert && echo -n toggle | nc -U ~/.cache/albert/ipc_socket || albert"))
b(M .. " + A", rofi("rofilaunch.sh d"))
b(M .. " + Tab", rofi("rofilaunch.sh w"))
b(M .. " + SHIFT + E", rofi("rofilaunch.sh f"))

b("F10", sh("volumecontrol.sh -o m"), lk)
b("F11", sh("volumecontrol.sh -o d"), lr)
b("F12", sh("volumecontrol.sh -o i"), lr)
b("XF86AudioMute", sh("volumecontrol.sh -o m"), lk)
b("XF86AudioMicMute", sh("volumecontrol.sh -i m"), lk)
b("XF86AudioLowerVolume", sh("volumecontrol.sh -o d"), lr)
b("XF86AudioRaiseVolume", sh("volumecontrol.sh -o i"), lr)
b("XF86AudioPlay", run("playerctl play-pause"), lk)
b("XF86AudioPause", run("playerctl play-pause"), lk)
b("XF86AudioNext", run("playerctl next"), lk)
b("XF86AudioPrev", run("playerctl previous"), lk)
b("XF86MonBrightnessUp", sh("brightnesscontrol.sh i"), lr)
b("XF86MonBrightnessDown", sh("brightnesscontrol.sh d"), lr)

b(M .. " + CTRL + H", hl.dsp.group.prev())
b(M .. " + CTRL + L", hl.dsp.group.next())

-- screenshot.sh needs grimblast and hyprshade, which are not installed. Same four actions with grim, slurp and swappy.
b(M .. " + P", run([[g=$(slurp) && grim -g "$g" - | swappy -f -]]))
-- frozen area: hyprpicker freezes the screen; it is always stopped and the temporary file always deleted, even if slurp is cancelled
b(M .. " + CTRL + P", run([[f=$(mktemp --suffix=.png) || exit 1; hyprpicker -r -z & p=$!; trap 'kill $p 2>/dev/null; rm -f "$f"' EXIT; trap 'exit 1' INT TERM HUP; sleep 0.3; g=$(slurp); [ -n "$g" ] && grim -g "$g" "$f"; kill $p 2>/dev/null; wait $p 2>/dev/null; [ -s "$f" ] && swappy -f "$f"]]))
b(M .. " + ALT + P", run([[grim -o "$(hyprctl activeworkspace -j | jq -r .monitor)" - | swappy -f -]]))
b("Print", run([[grim - | swappy -f -]]))

b(M .. " + ALT + G", sh("gamemode.sh"))                      -- UNSURE: uses hyprctl keyword; will not work on 0.57
-- wallpaper next/previous removed until swwwallpaper.sh is ported to awww
b(M .. " + ALT + up", sh("wbarconfgen.sh n"))
b(M .. " + ALT + down", sh("wbarconfgen.sh p"))
b(M .. " + SHIFT + R", rofi("wallbashtoggle.sh -m"))         -- UNSURE: HyDE theming, to be dropped
b(M .. " + SHIFT + T", rofi("themeselect.sh"))               -- UNSURE: HyDE theming, to be dropped
b(M .. " + SHIFT + A", rofi("rofiselect.sh"))
b(M .. " + SHIFT + X", rofi("themestyle.sh"))                -- UNSURE: HyDE theming, to be dropped
b(M .. " + V", rofi("cliphist.sh c"))
b(M .. " + SHIFT + V", rofi("cliphist.sh"))
b(M .. " + K", sh("keyboardswitch.sh"))                      -- second bind on SUPER+K, as today (both fire)
b(M .. " + slash", rofi("keybinds_hint.sh c"))               -- UNSURE: parses the .conf files

b(M .. " + left", hl.dsp.focus({ direction = "left" }))
b(M .. " + right", hl.dsp.focus({ direction = "right" }))
b(M .. " + up", hl.dsp.focus({ direction = "up" }))
b(M .. " + down", hl.dsp.focus({ direction = "down" }))
b("ALT + Tab", hl.dsp.focus({ direction = "down" }))
b("ALT + SHIFT + H", hl.dsp.focus({ workspace = "e+1" }))    -- reversed, as today
b("ALT + SHIFT + L", hl.dsp.focus({ workspace = "e-1" }))

for i = 1, 10 do
    local k = tostring(i % 10)
    b(M .. " + " .. k, hl.dsp.focus({ workspace = i }))
    b(M .. " + SHIFT + " .. k, hl.dsp.window.move({ workspace = i, follow = true }))
    b(M .. " + ALT + " .. k, hl.dsp.window.move({ workspace = i, follow = false }))
end
b(M .. " + CTRL + right", hl.dsp.focus({ workspace = "r+1" }))
b(M .. " + CTRL + left", hl.dsp.focus({ workspace = "r-1" }))
b(M .. " + CTRL + down", hl.dsp.focus({ workspace = "empty" }))
b(M .. " + CTRL + ALT + right", hl.dsp.window.move({ workspace = "r+1", follow = true }))
b(M .. " + CTRL + ALT + left", hl.dsp.window.move({ workspace = "r-1", follow = true }))

for key, d in pairs({ right = { 30, 0 }, left = { -30, 0 }, up = { 0, -30 }, down = { 0, 30 } }) do
    b(M .. " + SHIFT + " .. key, hl.dsp.window.resize({ x = d[1], y = d[2], relative = true }), { repeating = true })
    -- was "SUPER SHIFT $CONTROL": live as SUPER+CTRL+SHIFT. Floating: nudge. Tiled: move in the layout.
    b(M .. " + CTRL + SHIFT + " .. key, function()
        local w = hl.get_active_window()
        if w and w.floating then                             -- UNSURE: field name "floating"
            hl.dispatch(hl.dsp.window.move({ x = d[1], y = d[2], relative = true }))
        else
            hl.dispatch(hl.dsp.window.move({ direction = key }))
        end
    end, { description = "Move active window " .. key, repeating = true })
end

b(M .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
b(M .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))
b(M .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
b(M .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })
b(M .. " + Z", hl.dsp.window.drag(), { mouse = true })
b(M .. " + X", hl.dsp.window.resize(), { mouse = true })

-- was the unnamed special workspace; given a name so both halves agree.
b(M .. " + ALT + S", hl.dsp.window.move({ workspace = "special:scratch", follow = false }))
b(M .. " + S", hl.dsp.workspace.toggle_special("scratch"))
b(M .. " + J", hl.dsp.layout("togglesplit"))
