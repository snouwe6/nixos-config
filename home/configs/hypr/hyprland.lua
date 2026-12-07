-- Hyprland on black-snow: a deliberately bare base for our own dots.
-- No shell, bar or theming here; build the rice on top. Docs: https://wiki.hypr.land
local mod = "SUPER"
local terminal = "ghostty"
local launcher = "fuzzel"
local browser = "zen-beta"
local files = "ghostty -e yazi"

-- LG on the left at 75 Hz, laptop right at 4/3; anything else plugged in: auto.
hl.monitor({ output = "HDMI-A-1", mode = "1920x1080@74.973", position = "0x0", scale = 1 })
hl.monitor({ output = "eDP-1", mode = "1920x1200@59.989", position = "1920x0", scale = 1.333333 })
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })

hl.config({
    input = {
        kb_layout = "us",
        follow_mouse = 1,
    },
})

hl.on("hyprland.start", function()
    hl.exec_cmd("systemctl --user import-environment XCURSOR_THEME XCURSOR_SIZE")
end)

-- Apps
hl.bind(mod .. " + RETURN", hl.dsp.exec_cmd(terminal))
hl.bind(mod .. " + SPACE", hl.dsp.exec_cmd(launcher))
hl.bind(mod .. " + B", hl.dsp.exec_cmd(browser))
hl.bind(mod .. " + E", hl.dsp.exec_cmd(files))
hl.bind(mod .. " + L", hl.dsp.exec_cmd("hyprlock"))

-- Windows
hl.bind(mod .. " + Q", hl.dsp.window.close())
hl.bind(mod .. " + SHIFT + Q", hl.dsp.exec_cmd("hyprctl dispatch 'hl.dsp.exit()'"))
hl.bind(mod .. " + V", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mod .. " + left", hl.dsp.focus({ direction = "left" }))
hl.bind(mod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mod .. " + up", hl.dsp.focus({ direction = "up" }))
hl.bind(mod .. " + down", hl.dsp.focus({ direction = "down" }))
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Workspaces 1-10: Super+N to go, Super+Shift+N to send the window (0 = 10)
for i = 1, 10 do
    local key = i % 10
    hl.bind(mod .. " + " .. key, hl.dsp.focus({ workspace = i }))
    hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Volume and brightness keys (work on the lock screen, repeat when held)
local keys = { locked = true, repeating = true }
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), keys)
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"), keys)
hl.bind("XF86AudioMute", hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"), keys)
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl set 5%+"), keys)
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set 5%-"), keys)

-- lucent rice (quickshell): blur rules, autostart, keybinds. Remove this line to go back to the bare base.
local lucent = os.getenv("HOME") .. "/.config/quickshell/lucent/hypr-lucent.lua"
local file = io.open(lucent, "r") -- machine-local rice: skip quietly where it is not installed
if file then
    file:close()
    dofile(lucent)
end
