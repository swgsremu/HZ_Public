#include "SRConfigManager.h"

SRConfigManager::SRConfigManager() {
    loadConfigData();    // Load base config
    loadCustomConfig(); // Load custom config

    // Boot fingerprint: if this line is missing from the live server log, the
    // running binary predates this build. If the values differ from
    // conf/custom/config.lua, the deployed conf is stale.
    info(true) << "SRConfig effective: craftingTimerInterval=" << getCraftingTimerInterval()
               << " craftingTimerIncrement=" << getCraftingTimerIncrement()
               << " factoryTimerMultiplier=" << getFactoryTimerMultiplier()
               << " houseItemsPerLot=" << getHouseItemsPerLot()
               << " houseMaxPlayerItems=" << getHouseMaxPlayerItems()
               << " armorConditionWearRatePve=" << getArmorConditionWearRatePve()
               << " armorConditionWearRatePvp=" << getArmorConditionWearRatePvp()
               << " remoteBankingEnabled=" << (getRemoteBankingEnabled() ? "true" : "false");
}

bool SRConfigManager::getStructurePackupEnabled() {
    return getBool("SRConfig.structurePackupEnabled", false);
}

bool SRConfigManager::getInactiveStructurePackupEnabled() {
    return getBool("SRConfig.inactiveStructurePackupEnabled", false);
}

int SRConfigManager::getInactiveStructurePackupDays() {
    return getInt("SRConfig.inactiveStructurePackupDays", 365);
}

int SRConfigManager::getFactoryTimerMultiplier() {
    return getInt("SRConfig.factoryTimerMultiplier", 8);  // Default to 8 like the original
}

int SRConfigManager::getCraftingTimerInterval() {
    return getInt("SRConfig.craftingTimerInterval", 5);  // Default to 5 seconds
}

int SRConfigManager::getCraftingTimerIncrement() {
    return getInt("SRConfig.craftingTimerIncrement", 5000);  // Default to 5000 milliseconds
}

int SRConfigManager::getHouseItemsPerLot() {
    return getInt("SRConfig.houseItemsPerLot", 150);  // Default 150 items of storage per lot
}

int SRConfigManager::getHouseMaxPlayerItems() {
    return getInt("SRConfig.houseMaxPlayerItems", 800);  // Per-house ceiling; keeps large houses from unbounded item counts
}

bool SRConfigManager::getRemoteBankingEnabled() {
    return getBool("SRConfig.remoteBankingEnabled", true);  // Access bank from anywhere
}

float SRConfigManager::getArmorConditionWearRatePve() {
    // Stored as an integer percent (1-100). 20 = stock wear; 10 = armor lasts
    // twice as long before breaking. Only condition/durability is affected —
    // mitigation is untouched.
    int percent = getInt("SRConfig.armorConditionWearPercentPve", 10);
    return percent / 100.0f;
}

float SRConfigManager::getArmorConditionWearRatePvp() {
    // PvP wears armor more slowly than PvE so player-vs-player fights are not
    // dominated by repair cost. 5 = armor lasts 4x as long as stock.
    int percent = getInt("SRConfig.armorConditionWearPercentPvp", 5);
    return percent / 100.0f;
}

float SRConfigManager::getArmorConditionWearRate(bool isPvp) {
    return isPvp ? getArmorConditionWearRatePvp() : getArmorConditionWearRatePve();
}

void SRConfigManager::loadCustomConfig() {
    const auto lua = new Lua();
    lua->init();

    if (!lua->runFile("conf/custom/config.lua")) {
        info() << "Failed to load conf/custom/config.lua";
        delete lua;
        return;
    }

    // Append custom settings from SRConfig table
    LuaObject srConfig = lua->getGlobalObject("SRConfig");
    if (srConfig.isValidTable()) {
        const String packupEnabled = srConfig.getStringField("structurePackupEnabled");
        setBool("SRConfig.structurePackupEnabled", packupEnabled == "true" ? true : false);

        const String inactivePackupEnabled = srConfig.getStringField("inactiveStructurePackupEnabled");
        setBool("SRConfig.inactiveStructurePackupEnabled", inactivePackupEnabled == "true" ? true : false);

        // remoteBankingEnabled defaults to ON when the key is absent, so a missing
        // field keeps the built-in default rather than silently disabling it.
        const String remoteBanking = srConfig.getStringField("remoteBankingEnabled");
        if (remoteBanking.length() > 0)
            setBool("SRConfig.remoteBankingEnabled", remoteBanking == "true" ? true : false);
        else
            info() << "SRConfig.remoteBankingEnabled missing in conf/custom/config.lua — keeping built-in default (enabled).";

        // getIntField returns 0 for a MISSING field. Storing that would silently
        // override the C++ defaults with 0 (instant crafting, dead factory
        // multiplier) whenever an older config.lua lacks a key. Only accept
        // values a sane config would actually contain.
        auto setIntIfPresent = [this, &srConfig](const char* field, const String& key) {
            int value = static_cast<int>(srConfig.getIntField(field));
            if (value > 0)
                setInt(key, value);
            else
                info() << "SRConfig." << field << " missing or <= 0 in conf/custom/config.lua — keeping built-in default.";
        };

        setIntIfPresent("inactiveStructurePackupDays", "SRConfig.inactiveStructurePackupDays");
        setIntIfPresent("factoryTimerMultiplier", "SRConfig.factoryTimerMultiplier");
        setIntIfPresent("craftingTimerInterval", "SRConfig.craftingTimerInterval");
        setIntIfPresent("craftingTimerIncrement", "SRConfig.craftingTimerIncrement");
        setIntIfPresent("houseItemsPerLot", "SRConfig.houseItemsPerLot");
        setIntIfPresent("houseMaxPlayerItems", "SRConfig.houseMaxPlayerItems");
        setIntIfPresent("armorConditionWearPercentPve", "SRConfig.armorConditionWearPercentPve");
        setIntIfPresent("armorConditionWearPercentPvp", "SRConfig.armorConditionWearPercentPvp");
    } else {
        error() << "SRConfig table not found in conf/custom/config.lua";
    }
    srConfig.pop();

    delete lua;
}
