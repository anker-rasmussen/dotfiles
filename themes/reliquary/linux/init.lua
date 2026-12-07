-- ---------------------------------------------------------------
-- RELIQUARY // Hyprland layer
-- Loaded last from ~/.config/hypr/custom.lua:  pcall(require, "reliquary.init")
-- ~/.config/hypr/reliquary is a symlink to themes/reliquary/linux in the
-- dotfiles repo. Does nothing unless ~/.config/reliquary/active exists, so
-- "reliquary off" hands everything back to ML4W. Colours and shape come from
-- the active variant, rendered by "reliquary variant NAME" into
-- ~/.config/reliquary/build/vars.lua.
-- ---------------------------------------------------------------
local HOME  = os.getenv("HOME")
local STATE = HOME .. "/.config/reliquary"
local BUILD = STATE .. "/build"
local DIR   = HOME .. "/.config/hypr/reliquary"

local function read(path)
    local f = io.open(path, "r")
    if not f then return nil end
    local v = f:read("*l")
    f:close()
    return v and v:match("^%s*(.-)%s*$") or ""
end

if read(STATE .. "/active") == nil then return end
local ok, v = pcall(dofile, BUILD .. "/vars.lua")
if not ok or type(v) ~= "table" then return end

-- shader: "default" follows the variant; off | static | live override it
local mode = read(STATE .. "/shader") or "default"
if mode == "default" or mode == "" then mode = v.shader end
local shader = ""
if mode == "static" then shader = BUILD .. "/shaders/screen.frag"
elseif mode == "live" then shader = BUILD .. "/shaders/screen-live.frag" end

hl.config({
    general = {
        gaps_in = v.gaps_in,
        gaps_out = v.gaps_out,
        border_size = v.border,
        col = {
            active_border   = "rgba(" .. v.accent .. "ff)",
            inactive_border = "rgba(" .. v.line .. "ff)",
        },
    },
    decoration = {
        rounding = v.radius,
        active_opacity = 1.0,
        inactive_opacity = 1.0,
        dim_inactive = v.dim > 0,
        dim_strength = v.dim,
        shadow = { enabled = false },
        blur = { enabled = false },
        screen_shader = shader,
    },
    misc = {
        background_color = "rgba(" .. v.bg .. "ff)",
    },
})

-- motion per variant
local A = {
    hard   = { curve = { {0.9, 0}, {0.1, 1} }, out = { {0.4, 0}, {1, 1} }, speed = 2.5, style = "popin 92%", ws = "fade" },
    slow   = { curve = { {0.7, 0}, {0.2, 1} }, out = { {0.4, 0}, {1, 1} }, speed = 4.5, style = "popin 96%", ws = "fade" },
    bouncy = { curve = { {0.34, 1.56}, {0.64, 1} }, out = { {0.36, 0}, {0.66, -0.56} }, speed = 4, style = "popin 80%", ws = "slide" },
    calm   = { curve = { {0.22, 1}, {0.36, 1} }, out = { {0.4, 0}, {1, 1} }, speed = 3.5, style = "popin 95%", ws = "slide" },
}
local a = A[v.anim] or A.hard
hl.curve("rq_in",  { type = "bezier", points = a.curve })
hl.curve("rq_out", { type = "bezier", points = a.out })
hl.animation({ leaf = "windowsIn",   enabled = true, speed = a.speed,       bezier = "rq_in",  style = a.style })
hl.animation({ leaf = "windowsOut",  enabled = true, speed = a.speed * 0.6, bezier = "rq_out", style = a.style })
hl.animation({ leaf = "windowsMove", enabled = true, speed = a.speed,       bezier = "rq_in" })
hl.animation({ leaf = "border",      enabled = true, speed = 1,             bezier = "linear" })
hl.animation({ leaf = "fade",        enabled = true, speed = a.speed * 0.8, bezier = "rq_in" })
hl.animation({ leaf = "workspaces",  enabled = true, speed = a.speed,       bezier = "rq_in",  style = a.ws })
hl.animation({ leaf = "layersIn",    enabled = true, speed = a.speed * 0.8, bezier = "rq_in",  style = "fade" })
hl.animation({ leaf = "layersOut",   enabled = true, speed = a.speed * 0.6, bezier = "rq_out", style = "fade" })

-- Keys
local mainMod = "SUPER"
local rq = DIR .. "/bin/reliquary"
hl.unbind(mainMod .. " + CTRL + RETURN")
hl.bind(mainMod .. " + CTRL + RETURN", hl.dsp.exec_cmd(rq .. " launcher"), { description = "Launcher (reliquary)" })
hl.unbind(mainMod .. " + CTRL + L")
hl.bind(mainMod .. " + CTRL + L", hl.dsp.exec_cmd(rq .. " lock"), { description = "Lock (reliquary)" })
hl.bind(mainMod .. " + SHIFT + G", hl.dsp.exec_cmd(rq .. " shader cycle"), { description = "Cycle screen shader" })
pcall(hl.unbind, mainMod .. " + SHIFT + V")
pcall(hl.unbind, mainMod .. " + SHIFT + W")
hl.bind(mainMod .. " + SHIFT + V", hl.dsp.exec_cmd(rq .. " variant pick"), { description = "Pick reliquary variant" })
hl.bind(mainMod .. " + SHIFT + W", hl.dsp.exec_cmd(rq .. " wall next"), { description = "Next wallpaper plate" })
