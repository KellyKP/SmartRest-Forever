-- SmartRest: the protected-items list on the settings page.
-- A mouse-friendly list: every consumable in your bags plus every item you have
-- protected. Each row has a button that cycles Allow -> Never -> Reserve, and an
-- amount box for Reserve. No game menus are touched.

local _, ns = ...
local UI = {}
ns.ProtectedUI = UI

local ROW_H = 30
local rows, content, page, emptyText, addBox
local requested, classCache = {}, {}

local function ItemName(id)
    local n = ns.Safe(function() return C_Item and C_Item.GetItemNameByID and C_Item.GetItemNameByID(id) end)
    if not n then n = ns.Safe(function() return (GetItemInfo(id)) end) end
    if not n and not requested[id] then
        requested[id] = true
        if C_Item and C_Item.RequestLoadItemDataByID then ns.Safe(C_Item.RequestLoadItemDataByID, id) end
    end
    return n or ("item " .. id)
end

local function ItemIcon(id)
    local i = ns.Safe(function() return C_Item and C_Item.GetItemIconByID and C_Item.GetItemIconByID(id) end)
    return i or 134400
end

local function ClassOf(id)
    if classCache[id] ~= nil then return classCache[id] end
    local f = (C_Item and C_Item.GetItemInfoInstant) or GetItemInfoInstant
    local c = f and ns.Safe(function() return select(6, f(id)) end)
    if c ~= nil then classCache[id] = c end
    return c
end

-- itemID -> how many you carry, for consumables (item class 0) in your bags
local function BagConsumables()
    local counts = {}
    local last = NUM_TOTAL_EQUIPPED_BAG_SLOTS or ((NUM_BAG_SLOTS or 4) + 1)
    for bag = 0, last do
        local n = ns.Safe(C_Container.GetContainerNumSlots, bag) or 0
        for slot = 1, n do
            local info = ns.Safe(C_Container.GetContainerItemInfo, bag, slot)
            local id = info and info.itemID
            if id and ClassOf(id) == 0 then
                counts[id] = (counts[id] or 0) + (info.stackCount or 1)
            end
        end
    end
    return counts
end

local NEXT = { allow = "never", never = "reserve", reserve = "allow" }

local function GetRow(i)
    local r = rows[i]
    if r then return r end
    r = CreateFrame("Frame", nil, content)
    r:SetSize(540, ROW_H)
    r:SetPoint("TOPLEFT", 0, -(i - 1) * ROW_H)
    r.icon = r:CreateTexture(nil, "ARTWORK")
    r.icon:SetSize(24, 24); r.icon:SetPoint("LEFT", 4, 0)
    r.name = r:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    r.name:SetPoint("LEFT", 36, 0); r.name:SetWidth(210); r.name:SetJustifyH("LEFT")
    r.count = r:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
    r.count:SetPoint("LEFT", 252, 0); r.count:SetWidth(50); r.count:SetJustifyH("LEFT")
    r.mode = CreateFrame("Button", nil, r, "UIPanelButtonTemplate")
    r.mode:SetSize(130, 22); r.mode:SetPoint("LEFT", 306, 0)
    r.mode:SetScript("OnClick", function()
        local id = r.itemID
        local cur, n = ns.Protection:Get(id)
        local nxt = NEXT[cur] or "allow"
        ns.Protection:Set(id, nxt, (n and n > 0) and n or 5)
        ns.Macros:Request(0.1)
        UI:Refresh()
    end)
    r.edit = CreateFrame("EditBox", nil, r, "InputBoxTemplate")
    r.edit:SetSize(44, 20); r.edit:SetPoint("LEFT", r.mode, "RIGHT", 10, 0)
    r.edit:SetAutoFocus(false); r.edit:SetNumeric(true); r.edit:SetMaxLetters(4)
    local function Commit()
        local n = tonumber(r.edit:GetText())
        if r.itemID and n and n >= 1 then
            ns.Protection:Set(r.itemID, "reserve", n)
            ns.Macros:Request(0.1)
        end
        r.edit:ClearFocus()
        UI:Refresh()
    end
    r.edit:SetScript("OnEnterPressed", Commit)
    r.edit:SetScript("OnEditFocusLost", Commit)
    r.edit:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    rows[i] = r
    return r
end

function UI:Refresh()
    if not content or not page:IsShown() then return end
    local owned = BagConsumables()
    local set = {}
    for id in pairs(owned) do set[id] = true end
    for _, id in ipairs(ns.Protection:Ids()) do set[id] = true end
    local list = {}
    for id in pairs(set) do
        local mode = ns.Protection:Get(id)
        list[#list + 1] = { id = id, name = ItemName(id), mode = mode, n = owned[id] or 0 }
    end
    table.sort(list, function(a, b)
        local pa, pb = a.mode ~= "allow", b.mode ~= "allow"
        if pa ~= pb then return pa end
        return a.name:lower() < b.name:lower()
    end)
    for i, e in ipairs(list) do
        local r = GetRow(i)
        r.itemID = e.id
        r.icon:SetTexture(ItemIcon(e.id))
        r.name:SetText(e.name)
        r.count:SetText("x" .. e.n)
        local mode, reserve = ns.Protection:Get(e.id)
        if mode == "never" then
            r.mode:SetText("|cffff6060Never consume|r")
            r.edit:Hide()
        elseif mode == "reserve" then
            r.mode:SetText("|cffffd100Reserve|r")
            r.edit:SetText(tostring(reserve)); r.edit:Show()
        else
            r.mode:SetText("Allow")
            r.edit:Hide()
        end
        r:Show()
    end
    for i = #list + 1, #rows do rows[i]:Hide() end
    content:SetHeight(math.max(1, #list * ROW_H))
    emptyText:SetShown(#list == 0)
end

-- Builds the list inside the settings page `f`, starting `top` pixels down (negative number).
function UI:Attach(f, top)
    page = f

    local h = f:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    h:SetPoint("TOPLEFT", 16, top)
    h:SetText("Protected items")
    local s = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
    s:SetPoint("TOPLEFT", h, "BOTTOMLEFT", 0, -4)
    s:SetWidth(560); s:SetJustifyH("LEFT")
    s:SetText("Click an item's button to cycle: Allow (normal), Never consume, or Reserve " ..
        "(keep that many; SmartRest only uses the item while you own more).")

    addBox = CreateFrame("EditBox", nil, f, "InputBoxTemplate")
    addBox:SetSize(190, 22); addBox:SetPoint("TOPLEFT", 22, top - 56)
    addBox:SetAutoFocus(false)
    addBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    local add = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
    add:SetSize(170, 24); add:SetPoint("LEFT", addBox, "RIGHT", 10, 0)
    add:SetText("Protect item ID / link")
    local function DoAdd()
        local id = ns.Protection.ItemIDFrom(addBox:GetText())
        if id then
            if ns.Protection:Get(id) == "allow" then ns.Protection:Set(id, "never") end
            addBox:SetText(""); addBox:ClearFocus()
            ns.Macros:Request(0.1)
            UI:Refresh()
        end
    end
    add:SetScript("OnClick", DoAdd)
    addBox:SetScript("OnEnterPressed", DoAdd)

    local scroll = CreateFrame("ScrollFrame", nil, f, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", 16, top - 90)
    scroll:SetPoint("BOTTOMRIGHT", -34, 16)
    content = CreateFrame("Frame", nil, scroll)
    content:SetSize(540, 1)
    scroll:SetScrollChild(content)
    rows = {}

    emptyText = f:CreateFontString(nil, "OVERLAY", "GameFontDisable")
    emptyText:SetPoint("TOPLEFT", 24, top - 98)
    emptyText:SetText("No consumables in your bags and nothing protected yet.")

    -- keep the list current while the page is open
    local ev = CreateFrame("Frame")
    local pending
    ev:SetScript("OnEvent", function()
        if pending then return end
        pending = true
        C_Timer.After(0.3, function() pending = nil; UI:Refresh() end)
    end)
    f:HookScript("OnShow", function()
        ev:RegisterEvent("BAG_UPDATE_DELAYED")
        ev:RegisterEvent("ITEM_DATA_LOAD_RESULT")
        UI:Refresh()
    end)
    f:HookScript("OnHide", function() ev:UnregisterAllEvents() end)
end
