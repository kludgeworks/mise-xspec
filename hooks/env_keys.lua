-- hooks/env_keys.lua
-- Configures environment variables for the installed tool
-- Documentation: https://mise.jdx.dev/tool-plugin-development.html#envkeys-hook

function PLUGIN:EnvKeys(ctx)
    -- Available context:
    -- ctx.path - Main installation path
    -- ctx.runtimeVersion - Full version string
    -- ctx.sdkInfo[PLUGIN.name] - SDK information

    local mainPath = ctx.path
    -- local sdkInfo = ctx.sdkInfo[PLUGIN.name]
    -- local version = sdkInfo.version

    -- Construct Saxon JAR path dynamically
    local saxon_dir = mainPath .. "/saxon"
    local saxon_jar = find_saxon_jar(saxon_dir) or (saxon_dir .. "/saxon-he-12.9.jar")
    local xmlresolver_jar = saxon_dir .. "/xmlresolver-5.2.2.jar"
    
    -- Build classpath with both Saxon and XMLResolver (if exists)
    local classpath = saxon_jar
    if file_exists(xmlresolver_jar) then
        classpath = saxon_jar .. ":" .. xmlresolver_jar
    end

    return {
        {
            key = "XSPEC_HOME",
            value = mainPath,
        },
        {
            key = "SAXON_HOME", 
            value = saxon_dir,
        },
        {
            key = "SAXON_CP",
            value = classpath,
        },
        {
            key = "PATH",
            value = mainPath .. "/bin",
        },
    }

end

-- Helper to find Saxon JAR file
function find_saxon_jar(saxon_dir)
    -- Try to find any Saxon HE JAR
    local handle = io.popen("ls " .. saxon_dir .. "/saxon-he-*.jar 2>/dev/null | head -1")
    if handle then
        local result = handle:read("*l")
        handle:close()
        if result and result ~= "" then
            return result
        end
    end
    return nil
end

-- Helper to check if file exists
function file_exists(path)
    local file = io.open(path, "r")
    if file then
        file:close()
        return true
    end
    return false
end
