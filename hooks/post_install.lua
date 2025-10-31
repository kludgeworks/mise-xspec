-- hooks/post_install.lua
-- Performs additional setup after installation
-- Documentation: https://mise.jdx.dev/tool-plugin-development.html#postinstall-hook

function PLUGIN:PostInstall(ctx)
    local sdkInfo = ctx.sdkInfo[PLUGIN.name]
    local path = sdkInfo.path
    local version = sdkInfo.version

    print("Setting up XSpec " .. version .. "...")

    -- Step 1: Check Java availability (warning only)
    print("Checking for Java...")
    local java_check = os.execute("java -version >/dev/null 2>&1")
    if java_check ~= 0 then
        print("\n⚠️  WARNING: Java not detected!")
        print("XSpec requires Java to run Saxon.")
        print("Install Java with: mise use java@latest")
        print("Continuing installation anyway...\n")
    else
        print("✓ Java found")
    end

    -- Step 2: Download Saxon HE and XMLResolver dependency
    local saxon_version = get_saxon_version_for_xspec(version)
    local saxon_dir = path .. "/saxon"
    local saxon_jar = saxon_dir .. "/saxon-he-" .. saxon_version .. ".jar"
    local xmlresolver_jar = saxon_dir .. "/xmlresolver-5.2.2.jar"

    print("Downloading Saxon " .. saxon_version .. "...")
    os.execute("mkdir -p " .. saxon_dir)

    -- Download Saxon HE
    local saxon_url = string.format(
        "https://repo1.maven.org/maven2/net/sf/saxon/Saxon-HE/%s/Saxon-HE-%s.jar",
        saxon_version, saxon_version
    )

    local download_result = os.execute(string.format(
        "curl -fSL '%s' -o '%s'",
        saxon_url, saxon_jar
    ))

    if download_result ~= 0 then
        error("Failed to download Saxon JAR from " .. saxon_url)
    end
    print("✓ Saxon downloaded to " .. saxon_jar)

    -- Download XMLResolver (required for Saxon 12+)
    if tonumber(saxon_version:match("^(%d+)")) >= 12 then
        print("Downloading XMLResolver dependency...")
        local xmlresolver_url = "https://repo1.maven.org/maven2/org/xmlresolver/xmlresolver/5.2.2/xmlresolver-5.2.2.jar"
        
        local resolver_result = os.execute(string.format(
            "curl -fSL '%s' -o '%s'",
            xmlresolver_url, xmlresolver_jar
        ))

        if resolver_result ~= 0 then
            error("Failed to download XMLResolver JAR")
        end
        print("✓ XMLResolver downloaded to " .. xmlresolver_jar)
    end

    -- Step 3: Make XSpec scripts executable
    local bin_path = path .. "/bin"
    if os.execute("test -d " .. bin_path) == 0 then
        os.execute("chmod +x " .. bin_path .. "/xspec.sh 2>/dev/null || true")
        os.execute("chmod +x " .. bin_path .. "/xspec.bat 2>/dev/null || true")
        print("✓ XSpec scripts made executable")
    end

    -- Step 4: Create Saxon configuration file for XSpec
    local saxon_config = path .. "/saxon-config.properties"
    local config_content = string.format("saxon.jar.path=%s\n", saxon_jar)
    local config_file = io.open(saxon_config, "w")
    if config_file then
        config_file:write(config_content)
        config_file:close()
        print("✓ Saxon configuration created")
    end

    print("\n✅ XSpec " .. version .. " setup complete!")
    print("Saxon JAR: " .. saxon_jar)
end

-- Helper function to determine Saxon version compatibility
function get_saxon_version_for_xspec(xspec_version)
    -- XSpec 3.x requires Saxon 12.4+
    -- XSpec 2.x works with Saxon 9.9+
    local major = xspec_version:match("^(%d+)")

    if tonumber(major) >= 3 then
        return "12.9"  -- Latest Saxon 12.x
    else
        return "9.9.1-8"  -- For older XSpec versions
    end
end
