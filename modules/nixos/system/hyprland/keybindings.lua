---------------------
---- KEYBINDINGS ----
---------------------

local mainMod = "SUPER"
local terminal = "kitty"
local fileManager = "kitty yazi"
local browser = "librewolf"
local editor = "kitty nvim"
local menu = "rofi -show drun"
local lock = "hyprlock"

local pxie = "kitty zsh -i -c 'pxie; exec zsh'"
local pogo = "kitty nix develop github:sudo-mac/nix-dev-shells#pogo"
-- Claude Code in a kitty window running zsh; when Claude exits the window stays as a normal zsh prompt (Dec 18, 2026)
local claude = "kitty zsh -i -c 'claude; exec zsh'"
-- Region screenshot, to the clipboard and to a dated file. hyprland already
-- runs `exec` through a shell, so this is a plain script rather than a nested
-- `sh -c '...'`. Cancelling slurp exits cleanly instead of handing grim an
-- empty geometry, which is what the old one-liner did (silently, and it wrote
-- its output to hyprland's working directory).
local screenshot = [[
dir="$HOME/Pictures/Screenshots"
mkdir -p "$dir"
geom=$(slurp -d) || exit 0
[ -n "$geom" ] || exit 0
file="$dir/$(date +%Y-%m-%d_%H-%M-%S).png"
grim -g "$geom" "$file" && wl-copy < "$file" &&
	notify-send "Screenshot" "Copied to clipboard and saved to $file"
]]

hl.bind(mainMod .. " + W", hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + B", hl.dsp.exec_cmd(browser))
hl.bind(mainMod .. " + SHIFT + B", hl.dsp.exec_cmd("chromium")) -- Chromium (Dec 18, 2026)
hl.bind(mainMod .. " + C", hl.dsp.exec_cmd(editor))
hl.bind(mainMod .. " + SHIFT + C", hl.dsp.exec_cmd(claude)) -- Claude Code session (Dec 18, 2026)
hl.bind(mainMod .. " + E", hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + A", hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + L", hl.dsp.exec_cmd(lock))

hl.bind(mainMod .. " + D", hl.dsp.exec_cmd("discord"))
hl.bind(mainMod .. " + SHIFT + D", hl.dsp.exec_cmd("vesktop")) -- personal Discord account (Dec 15, 2026)
hl.bind(mainMod .. " + P", hl.dsp.exec_cmd(pxie))
hl.bind(mainMod .. " + R", hl.dsp.exec_cmd(pogo))
hl.bind(mainMod .. " + V", hl.dsp.exec_cmd(screenshot))
hl.bind(mainMod .. " + F11", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }))
hl.bind(mainMod .. " + SHIFT + F11", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))

local closeWindowBind = hl.bind(mainMod .. " + Q", hl.dsp.window.close())
closeWindowBind:set_enabled(true)

-- SUPER+ESCAPE used to end the session outright, with no confirmation, on a key
-- that sits next to SUPER -- `hyprshutdown` does not exist here, so the fallback
-- always ran. It now opens the power menu, which is otherwise reachable only by
-- clicking the bar. The real exit moved one modifier away.
hl.bind(mainMod .. " + ESCAPE", hl.dsp.exec_cmd("wlogout"))
hl.bind(mainMod .. " + SHIFT + ESCAPE", hl.dsp.exit())

hl.bind(mainMod .. " + T", hl.dsp.window.float({ action = "toggle" }))
-- P is the pxie shell above -- that is the bind reached for daily, pseudo is
-- not -- so pseudo took the shifted chord rather than the bare key.
hl.bind(mainMod .. " + SHIFT + P", hl.dsp.window.pseudo())
hl.bind(mainMod .. " + J", hl.dsp.layout("togglesplit")) -- dwindle only; see tokens.layout.window.engine

-- Move focus with mainMod + arrow keys
hl.bind(mainMod .. " + left", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down", hl.dsp.focus({ direction = "down" }))

-- Alternate chords for the LMB/RMB drag modifiers bound at the end of this
-- file. These are pointer-tracking binds, not keyboard-only ones: the key only
-- chooses which button starts the drag, you still move the mouse.
hl.bind(mainMod .. " + Z", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + X", hl.dsp.window.resize(), { mouse = true })

hl.bind(mainMod .. " + SHIFT + RIGHT", hl.dsp.window.resize({ x = 30, y = 0, relative = true }), { repeating = true })
hl.bind(mainMod .. " + SHIFT + LEFT", hl.dsp.window.resize({ x = -30, y = 0, relative = true }), { repeating = true })
hl.bind(mainMod .. " + SHIFT + UP", hl.dsp.window.resize({ x = 0, y = -30, relative = true }), { repeating = true })
hl.bind(mainMod .. " + SHIFT + DOWN", hl.dsp.window.resize({ x = 0, y = 30, relative = true }), { repeating = true })

-- Move floating windows with mainMod + ALT + arrow keys
hl.bind(mainMod .. " + ALT + RIGHT", hl.dsp.window.move({ x = 30, y = 0, relative = true }), { repeating = true })
hl.bind(mainMod .. " + ALT + LEFT", hl.dsp.window.move({ x = -30, y = 0, relative = true }), { repeating = true })
hl.bind(mainMod .. " + ALT + UP", hl.dsp.window.move({ x = 0, y = -30, relative = true }), { repeating = true })
hl.bind(mainMod .. " + ALT + DOWN", hl.dsp.window.move({ x = 0, y = 30, relative = true }), { repeating = true })

-- Switch workspaces with mainMod + [0-9]
-- Move active window to a workspace with mainMod + SHIFT + [0-9]
for i = 1, 10 do
	local key = i % 10 -- 10 maps to key 0
	hl.bind(mainMod .. " + " .. key, hl.dsp.focus({ workspace = i }))
	hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
	hl.bind(mainMod .. " + ALT + " .. key, hl.dsp.window.move({ workspace = i, follow = false }))
end

hl.bind(mainMod .. " + CTRL + RIGHT", hl.dsp.focus({ workspace = "r+1" }))
hl.bind(mainMod .. " + CTRL + LEFT", hl.dsp.focus({ workspace = "r-1" }))
hl.bind(mainMod .. " + SHIFT + CTRL + RIGHT", hl.dsp.window.move({ workspace = "r+1" }))
hl.bind(mainMod .. " + SHIFT + CTRL + LEFT", hl.dsp.window.move({ workspace = "r-1" }))

hl.bind(mainMod .. " + CTRL + DOWN", hl.dsp.window.move({ workspace = "emptyn" }))

-- Example special workspace (scratchpad)
hl.bind(mainMod .. " + S", hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))
hl.bind(mainMod .. " + ALT + S", hl.dsp.window.move({ workspace = "special:magic", follow = false }))

-- Scroll through existing workspaces with mainMod + scroll
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up", hl.dsp.focus({ workspace = "e-1" }))

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Laptop multimedia keys for volume and LCD brightness
hl.bind(
	"XF86AudioRaiseVolume",
	hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioLowerVolume",
	hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioMute",
	hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),
	{ locked = true, repeating = true }
)
hl.bind(
	"XF86AudioMicMute",
	hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),
	{ locked = true, repeating = true }
)
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"), { locked = true, repeating = true })

-- Requires playerctl
hl.bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"), { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"), { locked = true })
