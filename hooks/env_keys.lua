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

    -- Build Saxon classpath from all JARs in the Saxon ZIP
    local saxon_dir = mainPath .. "/saxon"
    local classpath = build_saxon_classpath(saxon_dir)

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

-- Helper to build Saxon classpath from all JARs in the Saxon ZIP
function build_saxon_classpath(saxon_dir)
    local classpath_parts = {}
    
    -- Find all JAR files in the Saxon directory and its subdirectories
    local handle = io.popen("find '" .. saxon_dir .. "' -name '*.jar' 2>/dev/null | sort")
    if handle then
        local line = handle:read("*l")
        while line do
            if line ~= "" then
                table.insert(classpath_parts, line)
            end
            line = handle:read("*l")
        end
        handle:close()
    end
    
    -- Join all JAR paths with colons
    if #classpath_parts > 0 then
        return table.concat(classpath_parts, ":")
    else
        -- Fallback if no JARs found - look for the main Saxon JAR
        return find_saxon_main_jar(saxon_dir) or ""
    end
end

-- Helper to find the main Saxon JAR file as fallback
function find_saxon_main_jar(saxon_dir)
    local handle = io.popen("find '" .. saxon_dir .. "' -name 'saxon-he-*.jar' 2>/dev/null | head -1")
    if handle then
        local result = handle:read("*l")
        handle:close()
        if result and result ~= "" then
            return result
        end
    end
    return nil
end
