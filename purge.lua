
-- ==================================================
-- NEXUS POWER MANAGEMENT SYSTEM
-- Mekanism + CC:Tweaked
-- Version 2.0
-- ==================================================

-- CONFIGURATION
local CONFIG = {
    TURBINE = "back",
    HEATER = "bottom",

    START_THRESHOLD = 0.95,
    STOP_THRESHOLD = 0.75,

    MAX_HEATER_USAGE = 10000000, -- 10 MFE/t

    UPDATE_INTERVAL = 1
}

-- ==================================================
-- PERIPHERAL INITIALIZATION
-- ==================================================

print("================================")
print("       NEXUS INITIALIZATION")
print("================================")

local turbine = peripheral.wrap(CONFIG.TURBINE)
local heater = peripheral.wrap(CONFIG.HEATER)

if not turbine then
    error("NEXUS ERROR: Turbine 'back' not found")
end

if not heater then
    error("NEXUS ERROR: Heater 'bottom' not found")
end

-- Verify turbine API
if type(turbine.getEnergyFilledPercentage) ~= "function" then
    error("NEXUS ERROR: Turbine energy API missing")
end

if type(turbine.getProductionRate) ~= "function" then
    error("NEXUS ERROR: Turbine production API missing")
end

-- Verify heater API
if type(heater.setEnergyUsage) ~= "function" then
    error("NEXUS ERROR: Heater control API missing")
end

if type(heater.getEnergyUsage) ~= "function" then
    error("NEXUS ERROR: Heater energy API missing")
end

print("Turbine detected: " .. CONFIG.TURBINE)
print("Heater detected: " .. CONFIG.HEATER)

-- ==================================================
-- INITIALIZATION
-- ==================================================

local heaterActive = false

-- Disable heater at startup
heater.setEnergyUsage(0)

print("Heater initialized")
sleep(1)

-- ==================================================
-- HEATER CONTROL
-- ==================================================

local function setHeater(active)

    if active == heaterActive then
        return
    end

    if active then

        heater.setEnergyUsage(
            CONFIG.MAX_HEATER_USAGE
        )

        heaterActive = true

    else

        heater.setEnergyUsage(0)

        heaterActive = false
    end
end

-- ==================================================
-- MONITORING
-- ==================================================

local function getTurbineEnergy()

    local percentage =
        turbine.getEnergyFilledPercentage()

    if type(percentage) ~= "number" then
        error("Invalid turbine energy value")
    end

    -- Normalize percentage if necessary
    if percentage > 1 then
        percentage = percentage / 100
    end

    if percentage < 0 or percentage > 1 then
        error("Invalid turbine energy percentage")
    end

    return percentage
end

-- ==================================================
-- DASHBOARD
-- ==================================================

local function displayDashboard(
    energy,
    production,
    usage,
    steam
)

    term.clear()
    term.setCursorPos(1, 1)

    print("================================")
    print("       NEXUS POWER SYSTEM")
    print("================================")

    print("")

    print("TURBINE")
    print("-------------------------------")

    print("Energy: " ..
        math.floor(energy * 100) .. "%")

    print("Production: " ..
        tostring(production) .. " FE/t")

    if steam ~= nil then
        print("Steam: " ..
            math.floor(steam * 100) .. "%")
    end

    print("")
    print("RESISTIVE HEATER")
    print("-------------------------------")

    print("Status: " ..
        (heaterActive and "ACTIVE" or "INACTIVE"))

    print("Configured usage: " ..
        (heaterActive and
        CONFIG.MAX_HEATER_USAGE or 0) ..
        " FE/t")

    print("Actual usage: " ..
        tostring(usage) .. " FE/t")

    print("")
    print("REGULATION")
    print("-------------------------------")

    print("Start: 95%")
    print("Stop: 75%")

    print("")
    print("NEXUS SYSTEM ONLINE")
end

-- ==================================================
-- MAIN CONTROLLER
-- ==================================================

local function main()

    while true do

        -- Read turbine energy
        local energy = getTurbineEnergy()

        -- Read production
        local production =
            turbine.getProductionRate()

        -- Read heater consumption
        local usage = heater.getEnergyUsage()

        -- Read steam level
        local steam = nil

        if type(turbine.getSteamFilledPercentage)
            == "function" then

            steam = turbine.getSteamFilledPercentage()
        end

        -- HYSTERESIS REGULATION
        if energy >= CONFIG.START_THRESHOLD then

            setHeater(true)

        elseif energy <= CONFIG.STOP_THRESHOLD then

            setHeater(false)
        end

        -- Display
        displayDashboard(
            energy,
            production,
            usage,
            steam
        )

        sleep(CONFIG.UPDATE_INTERVAL)
    end
end

-- ==================================================
-- ERROR HANDLING AND SHUTDOWN
-- ==================================================

local success, errorMessage = pcall(main)

-- Always disable heater when controller exits
pcall(function()
    heater.setEnergyUsage(0)
end)

if not success then

    term.clear()
    term.setCursorPos(1, 1)

    print("================================")
    print("       NEXUS SYSTEM ERROR")
    print("================================")

    print(tostring(errorMessage))

    print("")
    print("Heater disabled for safety.")
end
