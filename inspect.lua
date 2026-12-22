print("=== NEXUS PERIPHERAL INSPECTOR ===")

for _, name in ipairs(peripheral.getNames()) do
    print("\n[" .. name .. "]")

    local types = {peripheral.getType(name)}
    print("Types: " .. table.concat(types, ", "))

    local methods = peripheral.getMethods(name) or {}
    table.sort(methods)

    for _, method in ipairs(methods) do
        print("  " .. method)
    end
end