SRConfig = {
    factoryTimerMultiplier = 2,
    craftingTimerInterval = 1,  -- Time in seconds to decrement from main timer
    craftingTimerIncrement = 1000,  -- Time in milliseconds to increment counter

    -- Structure packup feature flags
    structurePackupEnabled = "true",
    inactiveStructurePackupEnabled = "false",
    inactiveStructurePackupDays = 365,

    -- Storage tunables
    houseItemsPerLot = 150,     -- items of storage granted per lot a house costs
    houseMaxPlayerItems = 800,  -- per-house ceiling (perf cap; lots * houseItemsPerLot is clamped to this)

    -- Banking
    remoteBankingEnabled = "true", -- access the bank from anywhere (no terminal proximity required)
}
