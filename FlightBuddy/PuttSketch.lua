-- Flight Buddy :: PuttSketch.lua
-- A green described as a handful of shapes instead of a painting. From the shapes this works out
-- everything a painted hole ships with: the fine terrain grid, the kerb round the edge, and the
-- outlines of its sand and water. The screen then draws the hole itself (PuttUI: RenderSketch), so
-- a hole can be reshaped by changing a few numbers, with no picture to redo.
--
--   green   = { shape, ... }      the putting surface: every shape joined, the joins rounded by `blend`
--   cut     = { shape, ... }      islands taken out of it (a flower bed, a tree): kerbed all round
--   areas   = { { t = "s", shape, ... }, ... }   sand "s", water "w", ice "i" and so on, laid on the green
--   surface = { ... }             the lie of the land (see Putt.lua, ex.surface)
--   posts   = { { x, y, r }, ... } round obstacles
--
-- Shapes (hole units, 480 x 560, y down):
--   { "disc", x, y, r }                    { "bar", x1, y1, x2, y2, r }   a fat line with round ends
--   { "oval", x, y, rx, ry, turn }         { "path", r, x1, y1, x2, y2, ... }   a fat line through points
--   { "box", x1, y1, x2, y2, round }
local ADDON, NS = ...
local Putt = NS.Putt
local P = Putt.C

local sqrt, abs, min, max, floor = math.sqrt, math.abs, math.min, math.max, math.floor
local cos, sin = math.cos, math.sin

local RES = 4

local function toSegment(x, y, x1, y1, x2, y2)
    local ex, ey = x2 - x1, y2 - y1
    local l2 = ex * ex + ey * ey
    local t = l2 > 0 and ((x - x1) * ex + (y - y1) * ey) / l2 or 0
    if t < 0 then t = 0 elseif t > 1 then t = 1 end
    local dx, dy = x - (x1 + ex * t), y - (y1 + ey * t)
    return sqrt(dx * dx + dy * dy)
end

-- how far (x, y) is from the edge of one shape: negative inside it
local function Dist(s, x, y)
    local k = s[1]
    if k == "disc" then
        local dx, dy = x - s[2], y - s[3]
        return sqrt(dx * dx + dy * dy) - s[4]
    elseif k == "bar" then
        return toSegment(x, y, s[2], s[3], s[4], s[5]) - s[6]
    elseif k == "path" then
        local best = 1e18
        for i = 3, #s - 3, 2 do
            local d = toSegment(x, y, s[i], s[i + 1], s[i + 2], s[i + 3])
            if d < best then best = d end
        end
        return best - s[2]
    elseif k == "oval" then
        local dx, dy = x - s[2], y - s[3]
        local a = s[6]
        if a then
            local c, sn = cos(a), sin(a)
            dx, dy = dx * c + dy * sn, -dx * sn + dy * c
        end
        local rx, ry = s[4], s[5]
        local k0 = sqrt((dx / rx) ^ 2 + (dy / ry) ^ 2)
        local k1 = sqrt((dx / (rx * rx)) ^ 2 + (dy / (ry * ry)) ^ 2)
        if k1 < 1e-9 then return -min(rx, ry) end
        return k0 * (k0 - 1) / k1
    elseif k == "box" then
        local r = s[6] or 0
        local cx, cy = (s[2] + s[4]) / 2, (s[3] + s[5]) / 2
        local qx, qy = abs(x - cx) - (abs(s[4] - s[2]) / 2 - r), abs(y - cy) - (abs(s[5] - s[3]) / 2 - r)
        local ox, oy = max(qx, 0), max(qy, 0)
        return sqrt(ox * ox + oy * oy) + min(max(qx, qy), 0) - r
    end
    return 1e18
end

-- every shape in the list joined into one; k rounds the joins (0 leaves them sharp)
local function Union(list, x, y, k)
    local d = 1e18
    for i = 1, #list do
        local e = Dist(list[i], x, y)
        if k and k > 0 and d < 1e17 then
            local h = max(k - abs(d - e), 0) / k
            d = min(d, e) - h * h * k * 0.25
        elseif e < d then
            d = e
        end
    end
    return d
end
Putt.SketchDist, Putt.SketchUnion = Dist, Union

-- the green's edge as one function: negative on the green, positive off it
function Putt.SketchField(def)
    local green, cut = def.green, def.cut
    local k, kc, M = def.blend or 30, def.cutBlend or 0, def.margin or 10
    return function(x, y)
        local d = Union(green, x, y, k)
        if cut and cut[1] then
            local c = -Union(cut, x, y, kc)
            if c > d then d = c end
        end
        -- never closer to the edge of the board than M
        local e = max(M - x, x - (P.W - M), M - y, y - (P.H - M))
        if e > d then d = e end
        return d
    end
end

-- The outline where v crosses zero, on a lattice of cols x rows samples spaced `res` apart (the
-- first at (ox, oy)). Returns closed loops, each a flat list of points.
local function Trace(v, cols, rows, res, ox, oy)
    local segs, at = {}, {}
    local function cross(i, j, horiz)
        local a = v[j * cols + i + 1]
        local b = horiz and v[j * cols + i + 2] or v[(j + 1) * cols + i + 1]
        local t = a / (a - b)
        local key = (j * cols + i) * 2 + (horiz and 0 or 1)
        if horiz then return key, ox + (i + t) * res, oy + j * res end
        return key, ox + i * res, oy + (j + t) * res
    end
    local function add(k1, x1, y1, k2, x2, y2)
        local s = { k1, x1, y1, k2, x2, y2 }
        segs[#segs + 1] = s
        at[k1] = at[k1] or {}; at[k1][#at[k1] + 1] = s
        at[k2] = at[k2] or {}; at[k2][#at[k2] + 1] = s
    end
    for j = 0, rows - 2 do
        for i = 0, cols - 2 do
            local n = j * cols + i + 1
            local a, b, c, d = v[n], v[n + 1], v[n + cols + 1], v[n + cols]
            local ia, ib, ic, id = a < 0, b < 0, c < 0, d < 0
            if ia ~= ib or ib ~= ic or ic ~= id then
                local e, m = {}, 0
                if ia ~= ib then m = m + 1; e[m] = { cross(i, j, true) } end          -- top
                if ib ~= ic then m = m + 1; e[m] = { cross(i + 1, j, false) } end     -- right
                if id ~= ic then m = m + 1; e[m] = { cross(i, j + 1, true) } end      -- bottom
                if ia ~= id then m = m + 1; e[m] = { cross(i, j, false) } end         -- left
                if m == 2 then
                    add(e[1][1], e[1][2], e[1][3], e[2][1], e[2][2], e[2][3])
                elseif m == 4 then
                    -- a saddle: the middle of the square says which pair of corners is joined
                    local mid = (a + b + c + d) / 4 < 0
                    if mid == ia then
                        add(e[1][1], e[1][2], e[1][3], e[2][1], e[2][2], e[2][3])
                        add(e[3][1], e[3][2], e[3][3], e[4][1], e[4][2], e[4][3])
                    else
                        add(e[1][1], e[1][2], e[1][3], e[4][1], e[4][2], e[4][3])
                        add(e[2][1], e[2][2], e[2][3], e[3][1], e[3][2], e[3][3])
                    end
                end
            end
        end
    end
    local loops, used = {}, {}
    for _, s0 in ipairs(segs) do
        if not used[s0] then
            local pts = { s0[2], s0[3] }
            local s, key = s0, s0[4]
            used[s0] = true
            pts[#pts + 1], pts[#pts + 2] = s0[5], s0[6]
            while true do
                local nxt
                for _, c in ipairs(at[key] or {}) do
                    if not used[c] then nxt = c; break end
                end
                if not nxt then break end
                used[nxt] = true
                if nxt[1] == key then
                    key = nxt[4]; pts[#pts + 1], pts[#pts + 2] = nxt[5], nxt[6]
                else
                    key = nxt[1]; pts[#pts + 1], pts[#pts + 2] = nxt[2], nxt[3]
                end
                s = nxt
            end
            loops[#loops + 1] = pts
        end
    end
    return loops
end

-- drop the points a line doesn't need: nothing ends up more than tol from where it was
local function Simplify(pts, tol)
    local n = #pts / 2
    if n < 4 then return pts end
    local keep = {}
    local function far(i0, i1)
        local x1, y1, x2, y2 = pts[i0 * 2 - 1], pts[i0 * 2], pts[i1 * 2 - 1], pts[i1 * 2]
        local best, bi = tol, nil
        for i = i0 + 1, i1 - 1 do
            local d = toSegment(pts[i * 2 - 1], pts[i * 2], x1, y1, x2, y2)
            if d > best then best, bi = d, i end
        end
        return bi
    end
    local function walk(i0, i1)
        local stack = { { i0, i1 } }
        while #stack > 0 do
            local top = table.remove(stack)
            local m = far(top[1], top[2])
            if m then
                keep[m] = true
                stack[#stack + 1] = { top[1], m }
                stack[#stack + 1] = { m, top[2] }
            end
        end
    end
    -- a loop has no ends: anchor it at its first point and the point furthest from that
    local fx, fy, anchor, ad = pts[1], pts[2], 1, -1
    for i = 2, n do
        local d = (pts[i * 2 - 1] - fx) ^ 2 + (pts[i * 2] - fy) ^ 2
        if d > ad then ad, anchor = d, i end
    end
    keep[1], keep[anchor], keep[n] = true, true, true
    walk(1, anchor); walk(anchor, n)
    local out = {}
    for i = 1, n do
        if keep[i] then out[#out + 1], out[#out + 2] = pts[i * 2 - 1], pts[i * 2] end
    end
    return out
end

-- f at the middle of every cell. Only cells near the edge need working out one by one: a block
-- whose middle is well clear of the edge is all on one side of it.
local BLOCK = 4
local function Sample(f, cols, rows)
    local v = {}
    local clear = BLOCK * RES * 0.7072 * 2 + 2
    for bj = 0, rows - 1, BLOCK do
        for bi = 0, cols - 1, BLOCK do
            local d = f((bi + BLOCK / 2) * RES, (bj + BLOCK / 2) * RES)
            local far = d > clear or d < -clear
            for j = bj, min(rows, bj + BLOCK) - 1 do
                local y = (j + 0.5) * RES
                for i = bi, min(cols, bi + BLOCK) - 1 do
                    local e = far and d or f((i + 0.5) * RES, y)
                    if e == 0 then e = -1e-6 end
                    v[j * cols + i + 1] = e
                end
            end
        end
    end
    return v
end

local function Segments(loops, tol, out)
    out = out or {}
    for _, lp in ipairs(loops) do
        local p = Simplify(lp, tol)
        if #p >= 6 then
            for i = 1, #p - 3, 2 do
                local x1, y1, x2, y2 = p[i], p[i + 1], p[i + 2], p[i + 3]
                if abs(x1 - x2) > 0.01 or abs(y1 - y2) > 0.01 then
                    out[#out + 1], out[#out + 2], out[#out + 3], out[#out + 4] = x1, y1, x2, y2
                end
            end
        end
    end
    return out
end

-- Works the hole out in place: afterwards the template has everything a painted one has (grid,
-- walls, res), plus tpl.sketch for the screen: the outline of every sand trap and pond.
function Putt.Sketch(tpl)
    if tpl.grid then return tpl end
    local cols, rows = floor(P.W / RES), floor(P.H / RES)
    local field = Putt.SketchField(tpl)
    local v = Sample(field, cols, rows)
    local cells = {}
    for n = 1, cols * rows do cells[n] = v[n] < 0 and "." or " " end
    local rims = {}
    for _, area in ipairs(tpl.areas or {}) do
        local k = area.blend or 12
        local av = Sample(function(x, y)
            local a, g = Union(area, x, y, k), field(x, y)
            return a > g and a or g       -- only the part of it that lies on the green
        end, cols, rows)
        local any = false
        for n = 1, cols * rows do
            if av[n] < 0 then cells[n] = area.t; any = true end
        end
        if any then rims[#rims + 1] = { t = area.t, segs = Segments(Trace(av, cols, rows, RES, RES / 2, RES / 2), 0.6) } end
    end
    local grid = {}
    for j = 0, rows - 1 do
        grid[j + 1] = table.concat(cells, "", j * cols + 1, (j + 1) * cols)
    end
    tpl.res, tpl.grid = RES, grid
    tpl.walls = Segments(Trace(v, cols, rows, RES, RES / 2, RES / 2), 0.55)
    tpl.sketch = { rims = rims }
    tpl.extra = tpl.extra or {}
    if tpl.surface and not tpl.extra.surface then tpl.extra.surface = tpl.surface end
    if tpl.posts and not tpl.extra.bumpers then tpl.extra.bumpers = tpl.posts end
    return tpl
end
