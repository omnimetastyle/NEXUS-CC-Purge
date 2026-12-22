
-- NEXUS PERIPHERAL DIAGNOSTIC V2

local output = fs.open("inspect-results.txt", "w")

if not output then
    error("Impossible de creer le fichier")
end

local function log(message)
    message = tostring(message)
    print(message)
    output.writeLine(message)
end

log("=== NEXUS DIAGNOSTIC V2 ===")

local names = peripheral.getNames()

log("Devices found: " .. #names)

for _, name in ipairs(names) do
    log("")
    log("============================")
    log("DEVICE: " .. name)

    local ok, err = pcall(function()
        log("TYPE: " .. tostring(peripheral.getType(name)))

        local methods = peripheral.getMethods(name) or {}

        table.sort(methods)

        log("METHODS: " .. #methods)

        for _, method in ipairs(methods) do
            log("  " .. method)
        end
    end)

    if not ok then
        log("ERROR: " .. tostring(err))
    end
end

log("")
log("=== DIAGNOSTIC COMPLETE ===")

output.close()

print("Results saved successfully!")
