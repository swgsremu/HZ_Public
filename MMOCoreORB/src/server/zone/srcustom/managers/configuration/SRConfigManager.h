#ifndef SR_CONFIG_MANAGER_H_
#define SR_CONFIG_MANAGER_H_

#include "conf/ConfigManager.h"

class SRConfigManager final : public Singleton<SRConfigManager>, public ConfigManager {
public:
    SRConfigManager();
    bool getStructurePackupEnabled();
    bool getInactiveStructurePackupEnabled();
    int getInactiveStructurePackupDays();
    int getFactoryTimerMultiplier();
    int getCraftingTimerInterval();
    int getCraftingTimerIncrement();

    // Storage / banking tunables
    int getHouseItemsPerLot();       // items of storage granted per lot a house costs
    int getHouseMaxPlayerItems();    // hard cap on stored items per house (perf ceiling)
    bool getRemoteBankingEnabled();  // access bank from anywhere, no terminal needed

    // Combat / armor durability
    float getArmorConditionWearRatePve(); // fraction of penetrating damage applied as condition damage vs NPCs
    float getArmorConditionWearRatePvp(); // same, for player-vs-player engagements
    float getArmorConditionWearRate(bool isPvp); // dispatches to the Pve/Pvp rate above

    using Singleton<SRConfigManager>::instance;
private:
    void loadCustomConfig();
};

#endif // SR_CONFIG_MANAGER_H_
