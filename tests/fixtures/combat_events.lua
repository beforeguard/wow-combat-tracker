local playerGUID = "Player-0-0000000001"
local enemyGUID = "Creature-0-0000000002"

local function combatLogEvent(subevent, sourceGUID, destGUID, amount)
    return {
        n = 15,
        100,
        subevent,
        false,
        sourceGUID,
        "Source",
        0,
        0,
        destGUID,
        "Destination",
        0,
        0,
        1,
        "Ability",
        1,
        amount,
    }
end

return {
    playerGUID = playerGUID,
    enemyGUID = enemyGUID,
    spellDamage = combatLogEvent("SPELL_DAMAGE", playerGUID, enemyGUID, 125),
    spellHeal = combatLogEvent("SPELL_HEAL", playerGUID, playerGUID, 75),
    otherSourceDamage = combatLogEvent("SPELL_DAMAGE", enemyGUID, enemyGUID, 999),
    playerDeath = combatLogEvent("UNIT_DIED", enemyGUID, playerGUID),
    playerKill = combatLogEvent("PARTY_KILL", playerGUID, enemyGUID),
    missingAmount = combatLogEvent("SPELL_DAMAGE", playerGUID, enemyGUID, nil),
    accountingFixtures = {
        duplicateCombatStart = {
            "PLAYER_REGEN_DISABLED",
            "PLAYER_REGEN_DISABLED",
        },
        combatEndWithoutFight = {
            "PLAYER_REGEN_ENABLED",
        },
    },
}
