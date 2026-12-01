-- Flight Buddy :: PuttCourse_elwynn.lua
-- Elwynn Forest: nine wide greens, each given as shapes (see PuttSketch.lua) so it can be played and
-- reshaped before anything is painted. A hole gets its picture only once it plays right.
local ADDON, NS = ...
NS.PuttCourses = NS.PuttCourses or {}
-- These greens roll true: steady resistance and little drag, so a ball keeps its pace longer and the
-- lie of the land has time to turn it. The slopes are steeper to match.
local FELT = { decel = 170, drag = 0.1, vmax = 600 }
NS.PuttCourses.elwynn = { key = "elwynn", name = "Elwynn Forest", wip = true, holes = {
    {
        key = "ef_northshire",
        name = "Northshire Abbey",
        par = 3,
        felt = FELT,
        tip = "Over the knoll is the short way: it takes nearly a full pull, and a ball that misses the crown is thrown off towards the pond. The bank in the top corner carries a firm putt round to the flag.",
        tee = { 112, 472 },
        cup = { 360, 112 },
        blend = 44,
        green = {
            { "bar", 115, 440, 330, 452, 88 },
            { "bar", 102, 420, 108, 170, 84 },
            { "bar", 150, 118, 362, 110, 94 },
            { "bar", 384, 150, 392, 350, 72 },
            { "disc", 240, 290, 130 },
        },
        areas = {
            { t = "w", { "oval", 396, 318, 40, 54, 0.2 } },
        },
        surface = {
            { k = "grade", x1 = 240, y1 = 356, x2 = 240, y2 = 236, h = 20000 },
            { k = "mound", x = 240, y = 292, r = 108, h = 50000, flat = 0.14 },
            { k = "ridge", h = 45000, w = 85, pts = { 10, 360, 12, 200, 50, 90, 130, 30, 260, 12 } },
            { k = "mound", x = 360, y = 112, r = 50, h = -3200, flat = 0.05 },
        },
    },
    {
        key = "ef_echo_ridge",
        name = "Echo Ridge",
        par = 3,
        felt = FELT,
        tip = "The flag is just over the ridge, with the lake behind it. Too soft and the ball rolls back to you; too hard and it is in the water. The gap at the left end of the ridge is the safe way through.",
        tee = { 200, 505 },
        cup = { 270, 172 },
        blend = 44,
        green = {
            { "bar", 128, 462, 352, 470, 80 },
            { "bar", 112, 335, 372, 315, 104 },
            { "bar", 126, 152, 358, 136, 106 },
        },
        areas = {
            { t = "w", { "oval", 282, 56, 80, 22, 0 } },
        },
        surface = {
            { k = "ridge", h = 30000, w = 62, pts = { 150, 318, 236, 335, 462, 379 } },
            { k = "mound", x = 270, y = 172, r = 48, h = -3400, flat = 0.05 },
        },
    },
    {
        key = "ef_maclure",
        name = "Maclure Vineyards",
        par = 3,
        felt = FELT,
        tip = "Two slopes, one after the other. The near one swings the ball hard to the left, the far one brings it back to the right. Straight at the flag ends up far to the left: start it well right.",
        tee = { 215, 492 },
        cup = { 346, 186 },
        blend = 44,
        green = {
            { "bar", 150, 468, 330, 470, 74 },
            { "bar", 130, 330, 350, 330, 98 },
            { "bar", 140, 160, 345, 150, 100 },
        },
        areas = {
            { t = "w", { "oval", 62, 372, 30, 78, 0 } },
            { t = "w", { "oval", 414, 205, 38, 78, 0 } },
        },
        surface = {
            -- the near slope: steep, leaning down to the left, between the tee's level ground and the seam
            { k = "lean", ox = 215, oy = 0, dx = 1, dy = 0, a = 170, x1 = 240, y1 = 456, x2 = 240, y2 = 416 },
            { k = "lean", ox = 215, oy = 0, dx = 1, dy = 0, a = -170, x1 = 240, y1 = 330, x2 = 240, y2 = 270 },
            -- the far slope: gentler, leaning down to the right, towards the pond
            { k = "lean", ox = 215, oy = 0, dx = -1, dy = 0, a = 70, x1 = 240, y1 = 330, x2 = 240, y2 = 270 },
        },
    },
} }

-- Work the greens out a little after login, one at a time, so that starting a round never stutters.
if C_Timer and C_Timer.After then
    for i, tpl in ipairs(NS.PuttCourses.elwynn.holes) do
        C_Timer.After(4 + i * 0.4, function() if not tpl.grid then pcall(NS.Putt.Sketch, tpl) end end)
    end
end
