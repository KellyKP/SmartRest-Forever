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
local waitingForData = false -- some item text hadn't loaded at the last scan

-- What a button shows when you're out of that item: a red X, so an empty button can
-- never be mistaken for one that still has something in it. Looked up in the game's
-- files at run time; the first one found is used.
local EMPTY_PATHS = {
    "Interface\\RaidFrame\\ReadyCheck-NotReady",   -- the ready-check red X
    "Interface\\Buttons\\UI-GroupLoot-Pass-Up",    -- the loot-roll "pass" red X
}
local emptyIcon
local function EmptyIcon()
    if emptyIcon then return emptyIcon end
    if GetFileIDFromPath then
        for _, path in ipairs(EMPTY_PATHS) do
            local id = ns.Safe(GetFileIDFromPath, path)
            if type(id) == "number" and not ns.IsSecret(id) then emptyIcon = id; return id end
        end
    end
    return ICON
end

-- true = done (or nothing to do); false = try again shortly
local function Write(cat, body, icon)
    if MacroFrame and MacroFrame:IsShown() then return false end -- an edit under /macro can be lost
    local index = ns.Safe(GetMacroIndexByName, cat.macro)
    if index and index > 0 then
        local _, curIcon, current = GetMacroInfo(index)
        if current == body and curIcon == icon then return true end
        local ok = pcall(EditMacro, index, cat.macro, icon, body)
        return ok
    end
    local ok, made = pcall(CreateMacro, cat.macro, icon, body, true) -- per character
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
            -- with an item: question-mark icon, so #showtooltip shows the item.
            -- out of items: no #showtooltip, and the category's own icon.
            local body, icon
            if p then
                body = "#showtooltip\n/smartrest check " .. cat.key .. " " .. p.id .. "\n/use item:" .. p.id
                icon = ICON
            else
                body = "/smartrest check " .. cat.key
                icon = EmptyIcon()
            end
            if not Write(cat, body, icon) then blocked = true end
        end
    end
    if ns.Options and ns.Options.RefreshStatus then ns.Options:RefreshStatus() end
    waitingForData = incomplete
    if blocked then
        -- the /macro window is open: keep checking until it closes, however long that takes
        M:Request(2)
    elseif incomplete and retries < 4 then
        retries = retries + 1
        M:Request(1.5)
    else
        -- still-loading items are picked up by the item-data events below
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

-- how many of an item are in your bags, read the same way the scanner reads them,
-- so a warning can never disagree with what the macro picked
local function Count(id)
    local n, known = 0, false
    local last = NUM_TOTAL_EQUIPPED_BAG_SLOTS or ((NUM_BAG_SLOTS or 4) + 1)
    for bag = 0, last do
        local slots = ns.Safe(C_Container.GetContainerNumSlots, bag) or 0
        if slots > 0 then known = true end
        for slot = 1, slots do
            local info = ns.Safe(C_Container.GetContainerItemInfo, bag, slot)
            if info then
                local iid = info.itemID
                if iid == nil or ns.IsSecret(iid) then return nil end -- unknown: don't claim we're out
                if iid == id then n = n + (info.stackCount or 1) end
            end
        end
    end
    return known and n or nil
end

function M:Check(key, id)
    local cat = key and BYKEY[key]
    if not cat or not ns.db then return end
    local warn = ns.db.warnings
    local combat = InCombatLockdown()
    id = tonumber(id)
    if id and Count(id) ~= 0 then
        if warn and cat.combat and combat then Warn(cat.combat) end
        return
    end
    -- The macro is empty or its item is gone. Before saying you're out, look in your bags
    -- again: the macro may be stale (new food looted in combat, or an update that hadn't
    -- happened yet).
    local picks, incomplete = ns.Scanner:Scan()
    local p = picks[cat.key]
    if p then
        if not combat then
            retries = 0
            M:Run() -- point the macro at it right now
            if warn then Warn(cat.label .. " is now " .. p.name .. ". Press again.") end
        elseif warn then
            if cat.combat then
                Warn(cat.combat)
            else
                Warn(cat.label .. " switches to " .. p.name .. " after combat.")
            end
        end
        return
    end
    if not combat then M:Request(0.2) end
    if not warn then return end
    if incomplete then
        -- some item text hadn't loaded, so we can't be sure you're out
        if cat.combat and combat then Warn(cat.combat) end
        return
    end
    Warn(cat.out)
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("BAG_UPDATE_DELAYED")
ev:RegisterEvent("PLAYER_ENTERING_WORLD")
ev:RegisterEvent("PLAYER_LEVEL_UP")
ev:RegisterEvent("PLAYER_REGEN_ENABLED")
ev:RegisterEvent("GET_ITEM_INFO_RECEIVED")
ev:RegisterEvent("ITEM_DATA_LOAD_RESULT")
ev:SetScript("OnEvent", function(_, event)
    if not ns.db then return end
    if event == "GET_ITEM_INFO_RECEIVED" or event == "ITEM_DATA_LOAD_RESULT" then
        -- an item's text finished loading: rescan only if the last scan was waiting on one
        if waitingForData then M:Request(1) end
    elseif event == "PLAYER_REGEN_ENABLED" then
        M:Request(0.5) -- always: anything looted in combat goes into the macros now
    elseif event == "PLAYER_ENTERING_WORLD" then
        M:Request(2)
    else
        M:Request(0.5)
    end
end)
