
-- NEXUS AUTOMATIC STARTUP

print("NEXUS: Initializing...")

if not fs.exists("/purge.lua") then
    print("ERROR: purge.lua not found")
    return
end

print("Starting Power Controller...")

shell.run("/purge.lua")
