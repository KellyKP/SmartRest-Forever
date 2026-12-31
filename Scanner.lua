-- SmartRest: reads the items in your bags and picks the best one for each macro.
--   Food       restores health while you sit (and does not restore mana)
--   Drink      restores mana while you sit
--   Food and drink that also give a buff (Well Fed etc.) count too, as long as they heal.
--   Crafting reagents (raw fish like Mud Snappers, cooking mats) are never Food or Drink.
--   Health Pot a potion that restores health
--   Mana Pot   a potion that restores mana
-- English tooltips only. The scanner only reads; it never changes anything.

local _, ns = ...
local S = {}
ns.Scanner = S

local cache = {} -- itemID -> facts read from the tooltip (item text does not change)
local tip

local function Num(s) return tonumber((tostring(s):gsub(",", ""))) end

-- the tooltip lines of the item in a bag slot
local function Lines(bag, slot)
    local out = {}
    if C_TooltipInfo and C_TooltipInfo.GetBagItem then
        local data = ns.Safe(C_TooltipInfo.GetBagItem, bag, slot)
        if data and type(data.lines) == "table" then
            for _, l in ipairs(data.lines) do
                local t = l.leftText
                if type(t) == "string" and not ns.IsSecret(t) then out[#out + 1] = t end
            end
        end
    end
    if #out == 0 then
        if not tip then
            tip = CreateFrame("GameTooltip", "SmartRestScanTip", nil, "GameTooltipTemplate")
        end
        tip:SetOwner(UIParent, "ANCHOR_NONE")
        tip:ClearLines()
        if pcall(tip.SetBagItem, tip, bag, slot) then
            for i = 1, tip:NumLines() do
                local fs = _G["SmartRestScanTipTextLeft" .. i]
                local t = fs and fs:GetText()
                if type(t) == "string" and not ns.IsSecret(t) then out[#out + 1] = t end
            end
        end
    end
    return out
end

-- an amount in "Use: Restores A to B <stat>" or "Use: Restores A <stat>" (not "... over N sec")
local function PotionAmount(low, stat)
    local a, b = low:match("use: restores ([%d,]+) to ([%d,]+) " .. stat)
    if a then return (Num(a) + Num(b)) / 2 end
    local s, pos = low:match("use: restores ([%d,]+) " .. stat .. "()")
    if s and low:sub(pos, pos + 5) ~= " over " then return Num(s) end
end

-- Turn tooltip text into facts. Returns nil while the game is still loading the text.
local function Parse(lines, classID, subClassID)
    local low = table.concat(lines, "\n"):lower()
    if #lines == 0 or low:find("retrieving item information", 1, true) then return nil end

    local f = { minLevel = tonumber(low:match("requires level (%d+)")) or 0 }
    f.quest = classID == 12
    for _, l in ipairs(lines) do
        local ll = l:lower()
        if ll == "quest item" or ll:find("this item begins a quest", 1, true) then f.quest = true end
        if ll:find("crafting reagent", 1, true) then f.reagent = true end
    end

    if low:find("must remain seated", 1, true) then
        -- food and drink: restore over time while seated
        local h = low:match("restores ([%d,]+) health")
        local m = low:match("restores ([%d,]+) mana")
            or low:match("restores [%d,]+ health and ([%d,]+) mana")
        if not h then h = low:match("restores [%d,]+ mana and ([%d,]+) health") end
        f.sitHealth = h and Num(h)
        f.sitMana = m and Num(m)
    elseif classID == nil or (classID == 0 and (subClassID == nil or subClassID == 1)) then
        -- potions: instant, "Use: Restores ..."
        f.potHealth = PotionAmount(low, "health")
        f.potMana = PotionAmount(low, "mana")
        if low:find("health and mana", 1, true) then
            local shared = f.potHealth or f.potMana
            f.potHealth, f.potMana = f.potHealth or shared, f.potMana or shared
        end
    end
    return f
end

-- what an item is worth in each category (nil = not that kind of item)
local function Amounts(f)
    return {
        food      = (f.sitHealth and not f.sitMana) and f.sitHealth or nil,
        drink     = f.sitMana,
        healthpot = f.potHealth,
        manapot   = f.potMana,
    }
end

local function ItemName(id)
    local n = ns.Safe(function() return C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(id) end)
    if not n then n = ns.Safe(function() return (GetItemInfo(id)) end) end
    return n or ("item " .. id)
end

local function ClassOf(id)
    local f = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
    if not f then return nil end
    local ok, _, _, _, _, _, classID, subClassID = pcall(f, id)
    if not ok then return nil end
    return classID, subClassID
end

-- Reads the bags. Returns picks, incomplete.
--   picks[category] = { id, amount, owned, name }   (category missing = nothing usable)
--   incomplete = true when some item text was not loaded yet (scan again shortly)
function S:Scan()
    local picks, incomplete = {}, false
    local owned, where, seen = {}, {}, {}
    local last = NUM_TOTAL_EQUIPPED_BAG_SLOTS or ((NUM_BAG_SLOTS or 4) + 1)
    for bag = 0, last do
        local n = ns.Safe(C_Container.GetContainerNumSlots, bag) or 0
        for slot = 1, n do
            local info = ns.Safe(C_Container.GetContainerItemInfo, bag, slot)
            local id = info and info.itemID
            if id and not ns.IsSecret(id) then
                owned[id] = (owned[id] or 0) + (info.stackCount or 1)
                if not where[id] then where[id] = { bag, slot } end
            end
        end
    end

    local level = UnitLevel("player") or 1
    local avoidQuest = ns.db.avoidQuest
    for id, count in pairs(owned) do
        local classID, subClassID = ClassOf(id)
        if classID == nil or classID == 0 then -- consumables only
            local facts = cache[id]
            if not facts then
                facts = Parse(Lines(where[id][1], where[id][2]), classID, subClassID)
                if facts then cache[id] = facts else incomplete = true end
            end
            if facts then
                local why
                if facts.minLevel > level then why = "needs level " .. facts.minLevel
                elseif avoidQuest and facts.quest then why = "quest item"
                elseif not ns.Protection:CanSelect(id, count) then why = "protected" end
                for cat, amount in pairs(Amounts(facts)) do
                    local why = why
                    if not why and facts.reagent and (cat == "food" or cat == "drink") then
                        why = "crafting reagent"
                    end
                    seen[#seen + 1] = { cat = cat, id = id, amount = amount, owned = count, why = why }
                    if not why then
                        local best = picks[cat]
                        if not best or amount > best.amount or (amount == best.amount and id < best.id) then
                            picks[cat] = { id = id, amount = amount, owned = count }
                        end
                    end
                end
            end
        end
    end
    for _, p in pairs(picks) do p.name = ItemName(p.id) end
    S.seen = seen
    return picks, incomplete
end

-- /smartrest why: what the last scan found for each macro, and why items were skipped
function S:Explain()
    local picks = ns.Scanner:Scan()
    local any = false
    for _, cat in ipairs(ns.Macros.CATS) do
        local list = {}
        for _, e in ipairs(S.seen or {}) do if e.cat == cat.key then list[#list + 1] = e end end
        table.sort(list, function(a, b) return a.amount > b.amount end)
        local p = picks[cat.key]
        ns.Chat(cat.label .. ": " .. (p and ("|cff80ff80" .. p.name .. "|r") or "|cffff6060nothing usable|r"))
        for _, e in ipairs(list) do
            any = true
            local note = e.why or ((p and p.id == e.id) and "picked" or "")
            print(string.format("   %s x%d  restores %d  %s", ItemName(e.id), e.owned, e.amount, note))
        end
    end
    if not any then
        ns.Chat("No food, drink or potions recognised in your bags. Tooltips are read in English only.")
    end
end
