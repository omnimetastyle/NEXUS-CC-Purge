-- NEXUS PURGE CONTROLLER
-- Mekanism + CC:Tweaked

local START_AT = 0.95
local STOP_AT = 0.75
local HEATER_SIDE = "right"

-- Laisser vide pour détecter automatiquement
-- l'unique périphérique compatible.
local TURBINE_NAME = ""

local function hasEnergyAPI(p)
    return type(p.getEnergy) == "function"
       and type(p.getEnergyCapacity) == "function"
end

local turbine
local turbineName

if TURBINE_NAME ~= "" then
    turbine = peripheral.wrap(TURBINE_NAME)
    if not turbine or not hasEnergyAPI(turbine) then
        error("Turbine incompatible : " .. TURBINE_NAME)
    end
    turbineName = TURBINE_NAME
else
    local candidates = {}

    for _, name in ipairs(peripheral.getNames()) do
        local p = peripheral.wrap(name)
        if p and hasEnergyAPI(p) then
            table.insert(candidates, {name=name, device=p})
        end
    end

    if #candidates ~= 1 then
        print("Nombre de périphériques énergétiques : " ..
            #candidates)
        for _, item in ipairs(candidates) do
            print(item.name)
        end
        error("Configure TURBINE_NAME manuellement.")
    end

    turbineName = candidates[1].name
    turbine = candidates[1].device
end

local heater = false

redstone.setOutput(HEATER_SIDE, false)

print("NEXUS PURGE ACTIVE")
print("Turbine : " .. turbineName)

while true do
    local ok, energy = pcall(function()
        local stored = turbine.getEnergy()
        local capacity = turbine.getEnergyCapacity()

        if capacity <= 0 then
            error("Capacite energetique invalide")
        end

        return stored / capacity
    end)

    if not ok then
        heater = false
        redstone.setOutput(HEATER_SIDE, false)
        print("ERREUR : " .. tostring(energy))
    else
        if energy >= START_AT then
            heater = true
        elseif energy <= STOP_AT then
            heater = false
        end

        redstone.setOutput(HEATER_SIDE, heater)

        term.clear()
        term.setCursorPos(1, 1)
        print("NEXUS PURGE")
        print("----------------")
        print("Turbine : " ..
            math.floor(energy * 100) .. "%")
        print("Heater : " ..
            (heater and "ON" or "OFF"))
        print("Activation : 95%")
        print("Arret : 75%")
    end

    sleep(1)
end