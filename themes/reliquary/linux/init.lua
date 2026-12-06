-- ---------------------------------------------------------------
-- RELIQUARY // Hyprland layer
-- Loaded last from ~/.config/hypr/custom.lua:  pcall(require, "reliquary.init")
-- ~/.config/hypr/reliquary is a symlink to themes/reliquary/linux in the
-- dotfiles repo. Does nothing unless ~/.config/reliquary/active exists, so
-- "reliquary off" hands everything back to ML4W.
-- ---------------------------------------------------------------
local HOME  = os.getenv("HOME")
local STATE = HOME .. "/.config/reliquary"
local DIR   = HOME .. "/.config/hypr/reliquary"

local function read(path)
    local f = io.open(path, "r")
    if not f then return nil end
    local v = f:read("*l")
    f:close()
    return v and v:match("^%s*(.-)%s*$") or ""
end

if read(STATE .. "/active") == nil then return end

-- Screen shader: off | static (default) | live (animated, costs battery)
local mode = read(STATE .. "/shader") or "static"
local shaders = {
    static = DIR .. "/shaders/crt.frag",
    live   = DIR .. "/shaders/crt-live.frag",
}

hl.config({
    general = {
        gaps_in = 3,
        gaps_out = 6,
        border_size = 1,
        col = {
            active_border   = "rgba(e3241bff)",
            inactive_border = "rgba(262523ff)",
        },
    },
    decoration = {
        rounding = 0,
        active_opacity = 1.0,
        inactive_opacity = 1.0,
        dim_inactive = true,
        dim_strength = 0.12,
        shadow = { enabled = false },
        blur = { enabled = false },
        screen_shader = shaders[mode] or "",
    },
    misc = {
        background_color = "rgba(080808ff)",
    },
})

-- Mechanical motion: short, hard-edged, nothing bouncy
hl.curve("rq_shutter", { type = "bezier", points = { {0.9, 0}, {0.1, 1} } })
hl.curve("rq_out",     { type = "bezier", points = { {0.4, 0}, {1, 1} } })
hl.animation({ leaf = "windowsIn",  enabled = true, speed = 2.5, bezier = "rq_shutter", style = "popin 92%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 1.5, bezier = "rq_out",     style = "popin 92%" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 2.5, bezier = "rq_shutter" })
hl.animation({ leaf = "border",     enabled = true, speed = 1,   bezier = "linear" })
hl.animation({ leaf = "fade",       enabled = true, speed = 2,   bezier = "rq_shutter" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 2.5, bezier = "rq_shutter", style = "fade" })
hl.animation({ leaf = "layersIn",   enabled = true, speed = 2,   bezier = "rq_shutter", style = "fade" })
hl.animation({ leaf = "layersOut",  enabled = true, speed = 1.5, bezier = "rq_out",     style = "fade" })

-- Keys
local mainMod = "SUPER"
local rq = DIR .. "/bin/reliquary"
hl.unbind(mainMod .. " + CTRL + RETURN")
hl.bind(mainMod .. " + CTRL + RETURN", hl.dsp.exec_cmd(rq .. " launcher"), { description = "Launcher (reliquary)" })
hl.unbind(mainMod .. " + CTRL + L")
hl.bind(mainMod .. " + CTRL + L", hl.dsp.exec_cmd(rq .. " lock"), { description = "Lock (reliquary)" })
hl.bind(mainMod .. " + SHIFT + G", hl.dsp.exec_cmd(rq .. " shader cycle"), { description = "Cycle CRT shader off/static/live" })
