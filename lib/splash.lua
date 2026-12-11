-- the opening: poche, the pocket, asleep; it wakes, starts to dance on the
-- beat, ducking for each kick, and on the off-beats lifts its flap and
-- throws out the title a letter at a time; then it dances on under it, the
-- letters nodding along. Silent; any key skips it.

local Title = include("lib/title")

local S = {}

S.DUR = 3.3
local WORD = "poche"
local SC = 3
local TY = 2                    -- the title's ascender line
local CX, FOOT = 64, 52         -- the pocket: its middle, where it stands
local WAKE = 0.5
local BEAT0, BEAT = 0.7, 0.22
local FLY = 0.4
local SUB0 = 2.3

local function ease(x) x = util.clamp(x, 0, 1); return 1 - (1 - x) ^ 3 end
local function lv(x) return util.clamp(math.floor(x + 0.5), 0, 15) end

-- the same scatter every time
local function hash(i, k)
  local h = math.sin(i * 12.9898 + k * 78.233) * 43758.5453
  return h - math.floor(h)
end

local function line(...)
  local pts = { ... }
  screen.move(pts[1], pts[2])
  for i = 3, #pts, 2 do screen.line(pts[i], pts[i + 1]) end
  screen.stroke()
end

-- the beat at t: how many came before, and how long since it fell
local function beat_at(t)
  if t < BEAT0 then return -1, 0 end
  local k = math.floor((t - BEAT0) / BEAT)
  return k, t - BEAT0 - k * BEAT
end

-- when letter i is thrown: on the off-beat
local function throw_t(i) return BEAT0 + (i - 1) * BEAT + BEAT / 2 end

local cells, x0, n_letters
local function layout()
  if cells then return end
  cells = Title.cell_list(WORD, SC)
  x0 = math.floor(64 - Title.cells(WORD) * SC / 2)
  n_letters = 0
  local count = {}
  for n, c in ipairs(cells) do
    local i = c[3]
    n_letters = math.max(n_letters, i)
    count[i] = (count[i] or 0) + 1
    c.t = throw_t(i) + (count[i] % 7) * 0.012
    c.sx = CX - 3 + hash(n, 1) * 6
  end
end

-- poche, as the script draws it: a pocket with a flap, eyes, arms and feet
local function pocket(t, fade)
  local awake = t >= WAKE
  local k, a = beat_at(t)
  local squash, bob, foot, arms, flap, mouth = 0, 0, 1, false, 0, false
  if k >= 0 then
    -- it ducks for the kick, bobs, steps from foot to foot
    squash = 3 * math.exp(-a / 0.07)
    bob = math.max(0, 1 - a / 0.15)
    foot = (k % 2 == 0) and 1 or 2
    local off = a - BEAT / 2
    if k < n_letters and off >= 0 then
      -- the off-beat: the flap up, a letter out, arms up, mouth open
      flap = 4 * math.exp(-off / 0.1)
      arms, mouth = off < 0.1, off < 0.12
    elseif k >= n_letters then
      -- then a clap every other beat
      arms = (k % 2 == 1) and a < 0.1
    end
  elseif awake then
    -- just woken: a little jump, the flap up
    local w = t - WAKE
    flap = 3 * math.exp(-w / 0.12)
    bob = math.sin(util.clamp(w / 0.2, 0, 1) * math.pi)
  end
  local w = 18 + math.floor(squash)
  local h = 16 - math.floor(squash)
  local x, top = CX - w / 2, FOOT - h - math.floor(bob * 2 + 0.5)
  -- feet, one up and one down
  screen.level(lv(5 * fade))
  local up = awake and foot or 0
  screen.rect(CX - 6, FOOT - (up == 1 and 1 or 0), 4, 2)
  screen.rect(CX + 2, FOOT - (up == 2 and 1 or 0), 4, 2)
  screen.fill()
  -- arms
  screen.level(lv(7 * fade))
  local swing = awake and (foot == 1 and 1 or -1) or 0
  local lift = arms and -6 or 2
  line(x + 0.5, top + 9.5, x - 3.5, top + 9.5 + lift + swing)
  line(x + w - 0.5, top + 9.5, x + w + 3.5, top + 9.5 + lift - swing)
  -- the body, with its seam
  screen.level(lv(6 * fade))
  screen.rect(x, top, w, h)
  screen.fill()
  screen.level(0)
  screen.rect(x, top, 1, 1)
  screen.rect(x + w - 1, top, 1, 1)
  screen.rect(x, top + h - 1, 1, 1)
  screen.rect(x + w - 1, top + h - 1, 1, 1)
  screen.fill()
  screen.level(lv(3 * fade))
  for s = x + 2, x + w - 3, 2 do screen.rect(s, top + h - 2, 1, 1) end
  screen.fill()
  -- the flap
  local fl = math.floor(flap)
  screen.level(lv(10 * fade))
  screen.move(x - 1, top - fl)
  screen.line(x + w + 1, top)
  screen.line(x + w - 2, top + 4)
  screen.line(x + 2, top + 4 - fl)
  screen.close()
  screen.fill()
  screen.level(lv(4 * fade))
  screen.rect(CX - 1, top + 2, 2, 2)
  screen.fill()
  -- eyes: shut, a z rising; then open, looking up at the letters
  local ey = top + 6
  if not awake then
    screen.level(lv(9 * fade))
    screen.rect(CX - 6, ey + 1, 4, 1)
    screen.rect(CX + 2, ey + 1, 4, 1)
    screen.fill()
    local zt = t / WAKE
    screen.level(lv(12 * (1 - zt) * fade))
    screen.move(CX + 8 + zt * 4, top - 2 - zt * 8)
    screen.text("z")
  else
    screen.level(lv(15 * fade))
    screen.rect(CX - 6, ey, 4, 4)
    screen.rect(CX + 2, ey, 4, 4)
    screen.fill()
    screen.level(0)
    screen.rect(CX - 5, ey, 2, 2)
    screen.rect(CX + 3, ey, 2, 2)
    screen.fill()
  end
  -- mouth: open as it throws, a smile otherwise
  screen.level(lv(1 * fade))
  if mouth then
    screen.rect(CX - 2, top + 11, 4, 2)
    screen.fill()
  else
    line(CX - 2.5, top + 11.5, CX - 1.5, top + 12.5, CX + 1.5, top + 12.5, CX + 2.5, top + 11.5)
  end
end

function S.draw(t)
  layout()
  screen.clear()
  screen.line_width(1)
  screen.font_face(1)
  screen.font_size(8)
  local fade = 1
  if t > S.DUR - 0.4 then fade = util.clamp((S.DUR - t) / 0.4, 0, 1) end
  pocket(t, util.clamp(t / 0.25, 0, 1) * fade)
  -- the letters, thrown out of the flap: small as they leave, full size as
  -- they land; once all are up, every other one nods on the beat
  local _, a = beat_at(t)
  local done = throw_t(n_letters) + FLY + 0.1
  local nod = (t > done) and math.max(0, 1 - a / 0.12) or 0
  local sy = FOOT - 18
  for _, c in ipairs(cells) do
    local u = (t - c.t) / FLY
    if u > 0 then
      local e = ease(u)
      local tx, ty = x0 + c[1], TY + c[2]
      if c[3] % 2 == 1 then ty = ty - math.floor(nod + 0.5) end
      local x = c.sx + (tx - c.sx) * e
      local y = sy + (ty - sy) * e - math.sin(e * math.pi) * 10
      local sz = (u >= 1) and SC or math.max(1, math.floor(SC * e + 0.5))
      local land = (u >= 1) and math.exp(-(t - c.t - FLY) / 0.12) or 0
      screen.level(lv(((u >= 1) and (12 + 3 * land) or 15) * fade))
      screen.rect(math.floor(x + 0.5), math.floor(y + 0.5), sz, sz)
      screen.fill()
    end
  end
  -- the line under it
  if t > SUB0 then
    screen.level(lv(util.clamp((t - SUB0) / 0.35, 0, 1) * 8 * fade))
    screen.move(64, 61)
    screen.text_center("a pocket full of drums")
  end
end

return S
