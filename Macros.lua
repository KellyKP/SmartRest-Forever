-- SmartRest: keeps the four character macros pointed at the picked items.
-- Macros are only touched outside combat; a change in combat waits until it ends.
-- Each macro also runs "/smartrest check <category> <item id>" (an addon slash command, so no
-- script prompt and fine in combat) to show an on-screen warning when it can't work.

local _, ns = ...
local M = {}
ns.Macros = M

M.CATS = {
    { key = "food",      macro = "Food",       opt = "maintainFood",      label = "Food",
      out = "Out of food!",          combat = "Can't eat in combat!" },
    { key = "drink",     macro = "Drink",      opt = "maintainDrink",     label = "Drink",
      out = "Out of drinks!",        combat = "Can't drink in combat!" },
    { key = "healthpot", macro = "Health Pot", opt = "maintainHealthPot", label = "Health Pot",
      out = "Out of health potions!" },
    { key = "manapot",   macro = "Mana Pot",   opt = "maintainManaPot",   label = "Mana Pot",
      out = "Out of mana potions!" },
}
local BYKEY = {}
for _, c in ipairs(M.CATS) do BYKEY[c.key] = c end

local ICON = 134400 -- question mark; #showtooltip shows the real item
M.last = {}         -- the latest picks, for the settings page
local pending, timer, retries, warnedFull = false, nil, 0, false

-- true = done (or nothing to do); false = try again shortly
local function Write(cat, body)
    if MacroFrame and MacroFrame:IsShown() then return false end -- an edit under /macro can be lost
    local index = ns.Safe(GetMacroIndexByName, cat.macro)
    if index and index > 0 then
        local _, icon, current = GetMacroInfo(index)
        if current == body then return true end
        local ok = pcall(EditMacro, index, cat.macro, icon or ICON, body)
        return ok
    end
    local ok, made = pcall(CreateMacro, cat.macro, ICON, body, true) -- per character
    if not ok or not made then
        if not warnedFull then
            warnedFull = true
            ns.Chat("couldn't create the " .. cat.macro .. " macro. Your character macros may be full.")
        end
    end
    return true
end

function M:Run()
    if InCombatLockdown() then pending = true; return end
    pending = false
    local picks, incomplete = ns.Scanner:Scan()
    M.last = picks
    local blocked = false
    for _, cat in ipairs(M.CATS) do
        if ns.db[cat.opt] then
            local p = picks[cat.key]
            local body = p and ("#showtooltip\n/smartrest check " .. cat.key .. " " .. p.id .. "\n/use item:" .. p.id)
                or ("#showtooltip\n/smartrest check " .. cat.key)
            if not Write(cat, body) then blocked = true end
        end
    end
    if ns.Options and ns.Options.RefreshStatus then ns.Options:RefreshStatus() end
    if (incomplete or blocked) and retries < 4 then
        retries = retries + 1
        M:Request(1.5)
    else
        retries = 0
    end
end

-- ask for an update soon (several requests in a row become one)
function M:Request(delay)
    if InCombatLockdown() then pending = true; return end
    if timer then return end
    timer = C_Timer.NewTimer(delay or 0.5, function() timer = nil; M:Run() end)
end

function M:ScanNow()
    if InCombatLockdown() then
        pending = true
        ns.Chat("In combat: the macros will update when combat ends.")
        return
    end
    retries = 0
    M:Run()
end

-- On-screen warnings, run from the macros themselves (see the top of this file).
local lastMsg, lastAt = nil, 0
local function Warn(text)
    local now = GetTime()
    if text == lastMsg and now - lastAt < 1 then return end -- button mashing
    lastMsg, lastAt = text, now
    if UIErrorsFrame and UIErrorsFrame.AddMessage then
        UIErrorsFrame:AddMessage(text, 1.0, 0.25, 0.25, 1.0)
    else
        ns.Chat(text)
    end
end

local function Count(id)
    local f = (C_Item and C_Item.GetItemCount) or GetItemCount
    local n = f and ns.Safe(f, id)
    if n == nil or ns.IsSecret(n) then return nil end -- unknown: don't claim we're out
    return n
end

function M:Check(key, id)
    local cat = key and BYKEY[key]
    if not cat or not ns.db or not ns.db.warnings then return end
    id = tonumber(id)
    -- the macro had no item, or its item ran out (macros can't be rewritten in combat)
    if not id or Count(id) == 0 then
        Warn(cat.out)
        if not InCombatLockdown() then M:Request(0.2) end
        return
    end
    if cat.combat and InCombatLockdown() then Warn(cat.combat) end
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("BAG_UPDATE_DELAYED")
ev:RegisterEvent("PLAYER_ENTERING_WORLD")
ev:RegisterEvent("PLAYER_LEVEL_UP")
ev:RegisterEvent("PLAYER_REGEN_ENABLED")
ev:SetScript("OnEvent", function(_, event)
    if not ns.db then return end
    if event == "PLAYER_REGEN_ENABLED" then
        if pending then M:Request(0.5) end
    elseif event == "PLAYER_ENTERING_WORLD" then
        M:Request(2)
    else
        M:Request(0.5)
    end
end)
