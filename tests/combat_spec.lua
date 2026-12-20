local runner = require("tests.test_runner")
local mock = require("tests.helpers.wow_mock")
local fixtures = require("tests.fixtures.combat_events")

local test = runner.test
local equal = runner.equal
local truthy = runner.truthy
local doesNotError = runner.doesNotError
local matches = runner.matches

test("starts and completes a fight", function()
    mock.loadAddon()
    mock.now = 100

    CombatTracker:StartCombat()
    mock.now = 112.5
    CombatTracker:EndCombat()

    equal(false, CombatTracker.inCombat)
    equal(1, #CombatTracker.session.fights)
    equal(12.5, CombatTracker.currentFight.duration)
    equal(CombatTracker.currentFight, CombatTracker.session.fights[1])
    matches("Duration: 12.50 seconds", mock.output())
    matches("Combat ended", mock.output())
end)

test("ignores combat end while inactive", function()
    mock.loadAddon()

    CombatTracker:EndCombat()

    equal(false, CombatTracker.inCombat)
    equal(nil, CombatTracker.currentFight)
    equal(0, #CombatTracker.session.fights)
    equal(0, #mock.messages)
end)

test("ignores combat end without a current fight", function()
    mock.loadAddon()
    CombatTracker.inCombat = true

    doesNotError(function()
        CombatTracker:EndCombat()
    end)

    truthy(CombatTracker.inCombat)
    equal(nil, CombatTracker.currentFight)
    equal(0, #CombatTracker.session.fights)
    equal(0, #mock.messages)
end)

test("ignores duplicate and out-of-order combat ends", function()
    mock.loadAddon()

    CombatTracker:EndCombat()

    mock.now = 100
    CombatTracker:StartCombat()
    local activeFight = CombatTracker.currentFight

    mock.now = 110
    CombatTracker:EndCombat()
    local messageCount = #mock.messages
    mock.now = 120
    CombatTracker:EndCombat()

    equal(false, CombatTracker.inCombat)
    equal(1, #CombatTracker.session.fights)
    equal(activeFight, CombatTracker.session.fights[1])
    equal(10, activeFight.duration)
    equal(messageCount, #mock.messages)
end)

test("preserves an active fight on duplicate combat start", function()
    mock.loadAddon()
    mock.now = 100
    CombatTracker:StartCombat()

    local activeFight = CombatTracker.currentFight
    mock.setCombatLogEvent(fixtures.spellDamage)
    CombatTracker:HandleCombatLogEvent()
    mock.setCombatLogEvent(fixtures.spellHeal)
    CombatTracker:HandleCombatLogEvent()
    mock.setCombatLogEvent(fixtures.playerDeath)
    CombatTracker:HandleCombatLogEvent()
    mock.setCombatLogEvent(fixtures.playerKill)
    CombatTracker:HandleCombatLogEvent()

    mock.now = 150
    CombatTracker:StartCombat()

    truthy(CombatTracker.inCombat)
    equal(activeFight, CombatTracker.currentFight)
    equal(100, CombatTracker.currentFight.startTime)
    equal(125, CombatTracker.currentFight.damage)
    equal(75, CombatTracker.currentFight.healing)
    equal(1, CombatTracker.currentFight.deaths)
    equal(1, CombatTracker.currentFight.kills)
    equal(0, #CombatTracker.session.fights)

    mock.now = 160
    CombatTracker:EndCombat()

    equal(1, #CombatTracker.session.fights)
    equal(activeFight, CombatTracker.session.fights[1])
    equal(60, activeFight.duration)
end)

test("routes regeneration events through the WoW frame", function()
    mock.loadAddon()

    mock.emit("PLAYER_REGEN_DISABLED")
    truthy(CombatTracker.currentFight, "combat start did not create a fight")
    mock.emit("PLAYER_REGEN_ENABLED")

    equal(1, #CombatTracker.session.fights)
end)

test("records player spell damage and healing", function()
    mock.loadAddon()
    CombatTracker:StartCombat()

    mock.setCombatLogEvent(fixtures.spellDamage)
    CombatTracker:HandleCombatLogEvent()
    mock.setCombatLogEvent(fixtures.spellHeal)
    CombatTracker:HandleCombatLogEvent()

    equal(125, CombatTracker.currentFight.damage)
    equal(75, CombatTracker.currentFight.healing)
end)

test("ignores damage from another source", function()
    mock.loadAddon()
    CombatTracker:StartCombat()

    mock.setCombatLogEvent(fixtures.otherSourceDamage)
    CombatTracker:HandleCombatLogEvent()

    equal(0, CombatTracker.currentFight.damage)
end)

test("records player deaths and player-sourced kills", function()
    mock.loadAddon()
    CombatTracker:StartCombat()

    mock.setCombatLogEvent(fixtures.playerDeath)
    CombatTracker:HandleCombatLogEvent()
    mock.setCombatLogEvent(fixtures.playerKill)
    CombatTracker:HandleCombatLogEvent()

    equal(1, CombatTracker.currentFight.deaths)
    equal(1, CombatTracker.currentFight.kills)
end)

test("ignores combat log events without an active fight", function()
    mock.loadAddon()

    mock.setCombatLogEvent(fixtures.spellDamage)
    doesNotError(function()
        CombatTracker:HandleCombatLogEvent()
    end)
end)

test("ignores combat log events after combat ends", function()
    mock.loadAddon()
    mock.now = 100
    CombatTracker:StartCombat()

    mock.setCombatLogEvent(fixtures.spellDamage)
    CombatTracker:HandleCombatLogEvent()

    mock.now = 110
    CombatTracker:EndCombat()

    local completedFight = CombatTracker.currentFight
    CombatTracker:HandleCombatLogEvent()

    equal(1, #CombatTracker.session.fights)
    equal(completedFight, CombatTracker.session.fights[1])
    equal(10, completedFight.duration)
    equal(125, completedFight.damage)
    equal(0, completedFight.healing)
    equal(0, completedFight.deaths)
    equal(0, completedFight.kills)
end)

test("ignores a combat log amount that is unavailable", function()
    mock.loadAddon()
    CombatTracker:StartCombat()

    mock.setCombatLogEvent(fixtures.missingAmount)
    CombatTracker:HandleCombatLogEvent()

    equal(0, CombatTracker.currentFight.damage)
end)

test("reports an empty session without dividing by zero", function()
    mock.loadAddon()

    doesNotError(CombatTracker.LogSessionStats)
    matches("No fights recorded this session", mock.output())
end)

test("aggregates completed fight totals and averages", function()
    mock.loadAddon()

    CombatTracker.session.fights = {
        {duration = 10, damage = 100, healing = 20, deaths = 1, kills = 2},
        {duration = 20, damage = 200, healing = 40, deaths = 0, kills = 1},
    }
    CombatTracker.LogSessionStats()

    matches("Total Fights: 2", mock.output())
    matches("Totals %- Damage: 300, Healing: 60, Deaths: 1, Kills: 3", mock.output())
    matches("Averages %- Damage: 150, Healing: 30, Duration: 15.00s", mock.output())
end)

test("registers and routes the session stats slash command", function()
    mock.loadAddon()

    equal("/ct", SLASH_COMBATTRACKER1)
    truthy(SlashCmdList.COMBATTRACKER, "the slash command was not registered")

    SlashCmdList.COMBATTRACKER("sessionstats")
    matches("No fights recorded this session", mock.output())
end)
