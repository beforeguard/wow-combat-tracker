local WowMock = {
    playerGUID = "Player-0-0000000001",
    now = 0,
    messages = {},
}

local unpackValues = unpack or table.unpack
local function frameMethod() end

function WowMock.install()
    CombatTracker = nil
    SlashCmdList = {}
    SLASH_COMBATTRACKER1 = nil
    WowMock.now = 0
    WowMock.messages = {}
    WowMock.combatLogEvent = nil
    WowMock.frame = {
        RegisterEvent = frameMethod,
        SetScript = function(_, scriptName, callback)
            if scriptName == "OnEvent" then
                WowMock.eventHandler = callback
            end
        end,
    }

    CreateFrame = function()
        return WowMock.frame
    end

    GetTime = function()
        return WowMock.now
    end

    UnitGUID = function(unit)
        if unit == "player" then
            return WowMock.playerGUID
        end

        return nil
    end

    CombatLogGetCurrentEventInfo = function()
        if not WowMock.combatLogEvent then
            return nil
        end

        return unpackValues(WowMock.combatLogEvent, 1, WowMock.combatLogEvent.n)
    end

    print = function(message)
        table.insert(WowMock.messages, tostring(message))
    end
end

function WowMock.loadAddon()
    WowMock.install()

    local files = {
        "CombatTracker/Core.lua",
        "CombatTracker/Events.lua",
        "CombatTracker/Combat.lua",
        "CombatTracker/Commands.lua",
    }

    for _, path in ipairs(files) do
        assert(loadfile(path))("CombatTracker")
    end
end

function WowMock.emit(event, ...)
    assert(WowMock.eventHandler, "the addon event handler was not registered")
    WowMock.eventHandler(WowMock.frame, event, ...)
end

function WowMock.setCombatLogEvent(event)
    WowMock.combatLogEvent = event
end

function WowMock.output()
    return table.concat(WowMock.messages, "\n")
end

return WowMock
