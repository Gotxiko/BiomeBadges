-- Edit Mode (through LibEditMode): each row of badges is a system there. Click it for its settings
-- (show, lock to minimap, size, margin, gap, grow direction, animation); drag it, once unlocked, to move it. All of
-- them are kept per Edit Mode layout (Core.lua).
local _, ns = ...

local LEM = ns.LibEditMode
local TEXT = ns.L

local function Round(v)
    return math.floor(v + 0.5)
end

local function Settings(prefix)
    local function Locked() return ns.Get(prefix .. "Locked") and true or false end
    local function Slider(name, suffix, min, max, step, fmt, hidden)
        return {
            kind = LEM.SettingType.Slider, name = name, default = ns.DEFAULTS[prefix .. suffix],
            minValue = min, maxValue = max, valueStep = step, hidden = hidden,
            formatter = function(v) return fmt:format(Round(v)) end,
            get = function() return tonumber(ns.Get(prefix .. suffix)) end,
            set = function(_, v) ns.Set(prefix .. suffix, Round(v)) end,
        }
    end
    local function Options(list)
        local out = {}
        for _, v in ipairs(list) do
            out[#out + 1] = { text = TEXT["dir" .. v:sub(1, 1) .. v:sub(2):lower()], value = v }
        end
        return out
    end
    local function Animate() return ns.Get(prefix .. "Animate") and true or false end
    return {
        {
            kind = LEM.SettingType.Checkbox, name = TEXT.show, desc = TEXT[prefix .. "Desc"], default = true,
            get = function() return ns.Get(prefix) and true or false end,
            set = function(_, v) ns.Set(prefix, v and true or false) end,
        },
        {
            kind = LEM.SettingType.Checkbox, name = TEXT.lock, default = true,
            get = Locked,
            set = function(_, v)
                if v then ns.Set(prefix .. "Locked", true) elseif Locked() then ns.Detach(prefix) end
            end,
        },
        Slider(TEXT.size, "Size", 60, 160, 10, "%d%%"),
        -- the room from the day / night badge: only on the minimap
        Slider(TEXT.margin, "Margin", -4, 20, 1, "%d px", function() return not Locked() end),
        Slider(TEXT.gap, "Gap", -4, 20, 1, "%d px"),
        {
            kind = LEM.SettingType.Dropdown, name = TEXT.grow, default = ns.DEFAULTS[prefix .. "Grow"],
            values = Options({ "RIGHT", "LEFT", "DOWN", "UP" }), hidden = Locked,
            get = function() return ns.Get(prefix .. "Grow") end,
            set = function(_, v) ns.Set(prefix .. "Grow", v) end,
        },
        {
            kind = LEM.SettingType.Checkbox, name = TEXT.animate, default = true,
            get = Animate,
            set = function(_, v, fromReset)
                if v and not fromReset then ns.Replay(prefix) end
                ns.Set(prefix .. "Animate", v and true or false)
            end,
        },
        {
            kind = LEM.SettingType.Dropdown, name = TEXT.slide, default = "AUTO",
            values = Options({ "AUTO", "RIGHT", "LEFT", "DOWN", "UP", "NONE" }),
            hidden = function() return not Animate() end,
            get = function() return ns.Get(prefix .. "Slide") end,
            set = function(_, v, fromReset)
                if not fromReset then ns.Replay(prefix) end
                ns.Set(prefix .. "Slide", v)
            end,
        },
    }
end

for _, prefix in ipairs({ "biome", "weather" }) do
    local holder = ns.Holder(prefix)
    LEM:AddFrame(holder, function() ns.HolderMoved(prefix) end, { point = "CENTER", x = 0, y = 0 }, TEXT[prefix])
    LEM:AddFrameSettings(holder, Settings(prefix))

    local selection = LEM.frameSelections[holder]
    -- above the badges, which take the mouse for their tooltips
    selection:SetFrameLevel(holder:GetFrameLevel() + 20)
    -- a row on the minimap follows it: no dragging until it is unlocked
    local start, stop = selection:GetScript("OnDragStart"), selection:GetScript("OnDragStop")
    selection:SetScript("OnDragStart", function(self, ...)
        if ns.Get(prefix .. "Locked") then return end
        holder.moving = true
        start(self, ...)
    end)
    selection:SetScript("OnDragStop", function(self, ...)
        if not holder.moving then return end
        stop(self, ...)
    end)
end

-- screen-pixel bounds of the row's shown badges
local function Bounds(prefix)
    local row = ns.rows[prefix]
    if not row then return nil end
    local l, b, r, t
    for _, f in pairs(row.frames) do
        if f:IsVisible() then
            local fl, fb, fw, fh = f:GetRect()
            if fl then
                local s = f:GetEffectiveScale()
                fl, fb = fl * s, fb * s
                local fr, ft = fl + fw * s, fb + fh * s
                l, b = math.min(l or fl, fl), math.min(b or fb, fb)
                r, t = math.max(r or fr, fr), math.max(t or ft, ft)
            end
        end
    end
    return l, b, r, t
end

-- while editing, a row locked to the minimap has its holder kept over its badges, through slides
local PAD = 4
local follow = CreateFrame("Frame")
follow:Hide()
follow:SetScript("OnUpdate", function()
    local us = UIParent:GetEffectiveScale()
    for _, prefix in ipairs({ "biome", "weather" }) do
        local holder = ns.Holder(prefix)
        local l, b, r, t = Bounds(prefix)
        if l and ns.Get(prefix .. "Locked") and not holder.moving then
            holder:ClearAllPoints()
            holder:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", l / us - PAD, b / us - PAD)
            holder:SetSize((r - l) / us + 2 * PAD, (t - b) / us + 2 * PAD)
        end
    end
end)

LEM:RegisterCallback("layout", function(name) ns.SetLayout(name) end)
LEM:RegisterCallback("create", function(name, _, copiedFrom) ns.CopyLayout(copiedFrom, name) end)
LEM:RegisterCallback("rename", function(old, new) ns.RenameLayout(old, new) end)
LEM:RegisterCallback("delete", function(name) ns.DeleteLayout(name) end)

LEM:RegisterCallback("enter", function()
    ns.editing = true
    follow:Show()
    ns.Queue(0) -- sample badges for empty rows
end)
LEM:RegisterCallback("exit", function()
    ns.editing = false
    follow:Hide()
    ns.Queue(0)
end)
