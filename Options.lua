-- SmartRest: Options > AddOns > SmartRest (one page).

local _, ns = ...
local Options = {}
ns.Options = Options

local category
local checks, statusLines = {}, {}

local function Check(parent, label, key, x, y)
    local b = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
    b:SetSize(26, 26)
    b:SetPoint("TOPLEFT", x, y)
    local t = parent:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    t:SetPoint("LEFT", b, "RIGHT", 2, 0)
    t:SetText(label)
    b:SetScript("OnClick", function(self)
        ns.db[key] = self:GetChecked() and true or false
        ns.Macros:Request(0.1)
        Options:RefreshStatus()
    end)
    b.key = key
    checks[#checks + 1] = b
end

local function BuildPage()
    local f = CreateFrame("Frame")
    f:Hide()
    f.OnCommit = function() end
    f.OnDefault = function() end
    f.OnRefresh = function() Options:RefreshStatus() end

    local title = f:CreateFontString(nil, "OVERLAY", "GameFontNormalHuge")
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetText("SmartRest")
    local sub = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
    sub:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -6)
    sub:SetWidth(560); sub:SetJustifyH("LEFT")
    sub:SetText("Keeps four character macros pointed at the best item in your bags: Food, Drink, " ..
        "Health Pot and Mana Pot. Macros only change out of combat. On-screen warnings tell you " ..
        "when you're out of something, or try to eat or drink in combat.")

    Check(f, "Maintain Food macro",       "maintainFood",      16,  -84)
    Check(f, "Maintain Drink macro",      "maintainDrink",     290, -84)
    Check(f, "Maintain Health Pot macro", "maintainHealthPot", 16,  -110)
    Check(f, "Maintain Mana Pot macro",   "maintainManaPot",   290, -110)
    Check(f, "Avoid quest items",         "avoidQuest",        16,  -136)
    Check(f, "Skip buff food and drink",  "skipBuffFood",      16,  -162)
    Check(f, "On-screen warnings",        "warnings",          290, -162)

    local scan = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
    scan:SetSize(130, 24)
    scan:SetPoint("TOPLEFT", 290, -137)
    scan:SetText("Scan now")
    scan:SetScript("OnClick", function() ns.Macros:ScanNow() end)

    local cur = f:CreateFontString(nil, "OVERLAY", "GameFontNormal")
    cur:SetPoint("TOPLEFT", 16, -198)
    cur:SetText("Current picks")
    for i = 1, #ns.Macros.CATS do
        local fs = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        fs:SetPoint("TOPLEFT", 24, -198 - i * 16)
        fs:SetWidth(540); fs:SetJustifyH("LEFT")
        statusLines[i] = fs
    end

    ns.ProtectedUI:Attach(f, -294)

    f:HookScript("OnShow", function()
        for _, b in ipairs(checks) do b:SetChecked(ns.db[b.key]) end
        Options:RefreshStatus()
    end)
    return f
end

function Options:RefreshStatus()
    for i, cat in ipairs(ns.Macros.CATS) do
        local fs = statusLines[i]
        if fs then
            local p = ns.Macros.last[cat.key]
            local text
            if not ns.db[cat.opt] then
                text = "|cff888888(macro off)|r"
            elseif p then
                text = string.format("%s  |cff888888x%d|r", p.name, p.owned)
            else
                text = "|cff888888nothing usable in your bags|r"
            end
            fs:SetText("|cffffd100" .. cat.label .. ":|r  " .. text)
        end
    end
end

function Options:Build()
    if category or not Settings or not Settings.RegisterCanvasLayoutCategory then return end
    local ok, err = pcall(function()
        category = Settings.RegisterCanvasLayoutCategory(BuildPage(), "SmartRest")
        Settings.RegisterAddOnCategory(category)
    end)
    if not ok then
        category = nil
        ns.Chat("settings page unavailable (" .. tostring(err) .. ")")
    end
end

function Options:Open()
    if not category then return false end
    if InCombatLockdown() then
        ns.Chat("Settings can't be opened in combat.")
        return true
    end
    pcall(Settings.OpenToCategory, category:GetID())
    -- the first open of a session can miss; call again a moment later
    C_Timer.After(0.05, function()
        if SettingsPanel and SettingsPanel:IsShown() then pcall(Settings.OpenToCategory, category:GetID()) end
    end)
    return true
end
