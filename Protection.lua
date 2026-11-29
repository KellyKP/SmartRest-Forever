-- SmartRest: item protection rules, stored by item ID in SavedVariables.
--   allow   : SmartRest may use the item normally (this is the default; no entry stored)
--   never   : SmartRest must never select it
--   reserve : SmartRest may select it only while you own MORE than the reserved number
-- Nothing here touches the game UI or any menu.

local _, ns = ...
local P = {}
ns.Protection = P

local function DB()
    ns.db.protect = ns.db.protect or {}
    return ns.db.protect
end

-- accepts an item link, "item:123", or a plain number / numeric text
function P.ItemIDFrom(v)
    if type(v) == "number" then return v end
    if type(v) ~= "string" then return nil end
    local id = v:match("item:(%d+)") or v:match("^%s*(%d+)%s*$")
    return id and tonumber(id) or nil
end

-- returns mode, reserveAmount
function P:Get(itemID)
    local r = DB()[itemID]
    if not r then return "allow", 0 end
    return r.mode, r.reserve or 0
end

function P:Set(itemID, mode, reserve)
    local db = DB()
    if mode == "never" then
        db[itemID] = { mode = "never" }
    elseif mode == "reserve" then
        reserve = math.max(1, math.floor(tonumber(reserve) or 1))
        db[itemID] = { mode = "reserve", reserve = reserve }
    else
        db[itemID] = nil -- allow = default, nothing stored
    end
end

-- Will SmartRest be allowed to pick this item, given how many the player owns?
-- (The scanner, a later stage, calls this for every candidate.)
function P:CanSelect(itemID, owned)
    local mode, reserve = self:Get(itemID)
    if mode == "never" then return false end
    if mode == "reserve" then return (owned or 0) > reserve end
    return true
end

function P:Ids()
    local out = {}
    for id in pairs(DB()) do out[#out + 1] = id end
    table.sort(out)
    return out
end

local function Say(msg)
    print("|cffffd100SmartRest:|r " .. msg)
end

-- /smartrest never|allow|reserve <item link or id> [amount]   /smartrest protected
function P:Slash(msg)
    local cmd, rest = msg:match("^(%a+)%s*(.*)$")
    if cmd == "protected" then
        local ids = self:Ids()
        if #ids == 0 then Say("No protected items.") end
        for _, id in ipairs(ids) do
            local mode, n = self:Get(id)
            Say(string.format("item %d: %s%s", id, mode, mode == "reserve" and (" " .. n) or ""))
        end
        return
    end
    local id = self.ItemIDFrom(rest)
    if not id then Say("Give an item link or item ID, e.g. /smartrest never 4536"); return end
    if cmd == "reserve" then
        local n = tonumber(rest:match("(%d+)%s*$"))
        if n == id or not n then Say("Reserve needs an amount, e.g. /smartrest reserve 4536 5"); return end
        self:Set(id, "reserve", n)
        Say(string.format("item %d: keep %d in reserve.", id, n))
    elseif cmd == "never" then
        self:Set(id, "never"); Say(string.format("item %d: never consume.", id))
    else
        self:Set(id, "allow"); Say(string.format("item %d: allowed normally.", id))
    end
    if ns.ProtectedUI then ns.ProtectedUI:Refresh() end
    if ns.Macros then ns.Macros:Request(0.1) end
end
