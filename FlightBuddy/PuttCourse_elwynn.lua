-- Flight Buddy :: PuttCourse_elwynn.lua
-- Elwynn Forest: nine wide greens, each given as shapes (see PuttSketch.lua) so it can be played and
-- reshaped before anything is painted. A hole gets its picture only once it plays right.
local ADDON, NS = ...
NS.PuttCourses = NS.PuttCourses or {}
-- These greens roll the way a real one does: a putt slows at one even rate from start to finish (about
-- what a green running 10 on the stimpmeter does at the size of this ball), and a ball stops only where
-- the slope pulls less than the grass holds. The slopes are steep, so the lie of the land has the say.
-- The edge is a soft turf kerb: it takes most of the pace off a ball, so the way to the flag is over
-- the ground, not off the walls.
local FELT = { decel = 170, drag = 0.1, vmax = 600, kerb = 0.35, steady = true }
NS.PuttCourses.elwynn = { key = "elwynn", name = "Elwynn Forest", wip = true, holes = {
    {
        key = "ef_northshire",
        name = "Northshire Abbey",
        par = 2,
        felt = FELT,
        tip = "The knoll is in the way. Send it up the bank in the top corner and the bank carries it round to the flag. The firmer you hit it the likelier it drops, and the likelier it runs on into the water behind.",
        tee = { 112, 472 },
        cup = { 352, 112 },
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
            { t = "w", { "oval", 436, 118, 26, 74, 0 } },
        },
        surface = {
            { k = "grade", x1 = 240, y1 = 356, x2 = 240, y2 = 236, h = 20000 },
            { k = "mound", x = 240, y = 292, r = 108, h = 50000, flat = 0.14 },
            { k = "ridge", h = 45000, w = 85, pts = { 10, 360, 12, 200, 50, 90, 130, 30, 260, 12 } },
            { k = "mound", x = 352, y = 112, r = 30, h = -4500, flat = 0.05 },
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
            { k = "mound", x = 270, y = 172, r = 30, h = -4500, flat = 0.05 },
        },
    },
    {
        key = "ef_maclure",
        name = "Maclure Vineyards",
        par = 2,
        felt = FELT,
        tip = "Two slopes, one after the other. The near one swings the ball to the left, the far one brings it back to the right, towards the pond. Start it a little right of the flag, and softly.",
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
            { t = "w", { "oval", 424, 205, 30, 78, 0 } },
        },
        surface = {
            -- the near slope: steep, leaning down to the left, between the tee's level ground and the seam
            { k = "lean", ox = 215, oy = 0, dx = 1, dy = 0, a = 210, x1 = 240, y1 = 456, x2 = 240, y2 = 416 },
            { k = "lean", ox = 215, oy = 0, dx = 1, dy = 0, a = -210, x1 = 240, y1 = 330, x2 = 240, y2 = 270 },
            -- the far slope: gentler, leaning down to the right, towards the pond
            { k = "lean", ox = 215, oy = 0, dx = -1, dy = 0, a = 120, x1 = 240, y1 = 330, x2 = 240, y2 = 270 },
            { k = "mound", x = 346, y = 186, r = 34, h = -5000, flat = 0.05 },
        },
    },
    {
        key = "ef_fargodeep",
        name = "Fargodeep Mine",
        par = 3,
        felt = FELT,
        tip = "The flag is in the hollow on top of the mine hill. Give it just enough to get up there: too little and it rolls back down, too much and it runs over the top into the pool behind. Mind the kobold: it will walk off with your ball.",
        tee = { 150, 505 },
        cup = { 262, 215 },
        blend = 44,
        green = {
            { "bar", 140, 470, 340, 474, 78 },
            { "bar", 130, 330, 350, 320, 110 },
            { "bar", 150, 170, 340, 160, 120 },
        },
        areas = {
            { t = "w", { "oval", 262, 58, 95, 24, 0 } },
        },
        surface = {
            { k = "mound", x = 262, y = 215, r = 125, h = 32000, flat = 0.38 },
            { k = "mound", x = 262, y = 215, r = 38, h = -5600, flat = 0.05 },
        },
        movers = {
            { kind = "patrol", faction = "kobold", x1 = 120, y1 = 372, x2 = 360, y2 = 392, r = 13, spd = { 0.9, 1.1 }, carry = 1.2 },
        },
    },
} }

-- Work the greens out a little after login, one at a time, so that starting a round never stutters.
if C_Timer and C_Timer.After then
    for i, tpl in ipairs(NS.PuttCourses.elwynn.holes) do
        C_Timer.After(4 + i * 0.4, function() if not tpl.grid then pcall(NS.Putt.Sketch, tpl) end end)
    end
end
