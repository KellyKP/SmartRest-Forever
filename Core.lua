-- SmartRest: namespace, saved settings, slash commands.

local ADDON, ns = ...
_G.SmartRest = ns

ns.defaults = {
    maintainFood      = true,
    maintainDrink     = true,
    maintainHealthPot = true,
    maintainManaPot   = true,
    avoidQuest        = true, -- never pick quest items
    warnings          = true, -- on-screen message for food/drink in combat or an empty category
}

-- Game reads can throw; wrap them in Safe().
function ns.Safe(fn, ...)
    local ok, a, b, c, d = pcall(fn, ...)
    if ok then return a, b, c, d end
    return nil
end

function ns.IsSecret(v)
    return issecretvalue and issecretvalue(v) or false
end

function ns.Chat(msg)
    print("|cffffd100SmartRest:|r " .. msg)
end

-- Saved variables left over from the developer test builds
local OBSOLETE = { "debugMode", "consolePos", "menuMode", "menuTest", "menuInspect", "blocked", "skipBuffFood" }

local EVENTS = CreateFrame("Frame")
EVENTS:RegisterEvent("ADDON_LOADED")
EVENTS:RegisterEvent("PLAYER_LOGIN")
EVENTS:SetScript("OnEvent", function(_, event, ...)
    if event == "ADDON_LOADED" then
        if (...) ~= ADDON then return end
        SmartRestDB = SmartRestDB or {}
        for _, k in ipairs(OBSOLETE) do SmartRestDB[k] = nil end
        for k, v in pairs(ns.defaults) do
            if SmartRestDB[k] == nil then SmartRestDB[k] = v end
        end
        SmartRestDB.protect = SmartRestDB.protect or {}
        ns.db = SmartRestDB
        -- Settings pages are built now, while the game is still loading;
        -- later is too late for Forever's Settings window.
        if ns.Options then ns.Safe(ns.Options.Build, ns.Options) end
    elseif event == "PLAYER_LOGIN" then
        if ns.Options then ns.Options:Build() end -- no-op if already built
    end
end)

SLASH_SMARTREST1 = "/smartrest"
SLASH_SMARTREST2 = "/sr"
SlashCmdList.SMARTREST = function(msg)
    msg = (msg or ""):lower():gsub("^%s+", ""):gsub("%s+$", "")
    if msg:match("^check ") then
        ns.Macros:Check(msg:match("^check%s+(%S+)%s*(%d*)"))
    elseif msg:match("^never") or msg:match("^allow") or msg:match("^reserve") or msg == "protected" then
        ns.Protection:Slash(msg)
    elseif msg == "why" then
        ns.Scanner:Explain()
    elseif msg == "scan" then
        ns.Macros:ScanNow()
    elseif msg == "help" or msg == "?" then
        ns.Chat("/smartrest opens the settings. /smartrest scan updates the macros now. /smartrest why shows what each macro picked and why. " ..
            "/smartrest never|allow|reserve <item id or link> [amount], /smartrest protected.")
    elseif not (ns.Options and ns.Options:Open()) then
        ns.Chat("Settings are unavailable. Try /smartrest help.")
    end
end
