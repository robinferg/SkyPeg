-- Flight Buddy :: PuttCourse_elwynn.lua
-- Elwynn Forest: nine wide greens, each given as shapes (see PuttSketch.lua) so it can be played and
-- reshaped before anything is painted. A hole gets its picture only once it plays right.
local ADDON, NS = ...
NS.PuttCourses = NS.PuttCourses or {}
-- These greens roll true: steady resistance and little drag, so a ball keeps its pace longer and the
-- lie of the land has time to turn it. The slopes are steeper to match.
local FELT = { decel = 170, drag = 0.1, vmax = 720 }
NS.PuttCourses.elwynn = { key = "elwynn", name = "Elwynn Forest", wip = true, holes = {
    {
        key = "ef_northshire",
        name = "Northshire Abbey",
        par = 2,
        felt = FELT,
        tip = "Send it up the bank in the top corner and the bank carries it round to the flag. Or go straight over the knoll: its sides throw a ball off line.",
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
            { t = "w", { "oval", 404, 352, 34, 46, 0.25 } },
        },
        surface = {
            { k = "mound", x = 240, y = 292, r = 104, h = 26000, flat = 0.15 },
            { k = "ridge", h = 45000, w = 85, pts = { 10, 360, 12, 200, 50, 90, 130, 30, 260, 12 } },
            { k = "mound", x = 360, y = 112, r = 50, h = -3200, flat = 0.05 },
        },
    },
} }

-- Work the greens out a little after login, one at a time, so that starting a round never stutters.
if C_Timer and C_Timer.After then
    for i, tpl in ipairs(NS.PuttCourses.elwynn.holes) do
        C_Timer.After(4 + i * 0.4, function() if not tpl.grid then pcall(NS.Putt.Sketch, tpl) end end)
    end
end
