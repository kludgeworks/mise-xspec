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

    -- Step 2: Download Saxon HE ZIP from GitHub releases
    local saxon_version = get_saxon_version_for_xspec(version)
    local saxon_dir = path .. "/saxon"
    
    print("Downloading Saxon " .. saxon_version .. " from GitHub releases...")
    os.execute("mkdir -p " .. saxon_dir)

    -- Download Saxon HE ZIP from GitHub releases (includes all dependencies)
    local saxon_zip_url = get_saxon_github_url(saxon_version)
    local saxon_zip_file = saxon_dir .. "/saxon-he-" .. saxon_version .. ".zip"

    local download_result = os.execute(string.format(
        "curl -fSL '%s' -o '%s'",
        saxon_zip_url, saxon_zip_file
    ))

    if download_result ~= 0 then
        error("Failed to download Saxon ZIP from " .. saxon_zip_url)
    end

    -- Extract Saxon ZIP
    local extract_result = os.execute(string.format(
        "cd '%s' && unzip -q '%s' && rm '%s'",
        saxon_dir, saxon_zip_file, saxon_zip_file
    ))

    if extract_result ~= 0 then
        error("Failed to extract Saxon ZIP")
    end

    print("✓ Saxon " .. saxon_version .. " downloaded and extracted with all dependencies")

    -- Step 3: Make XSpec scripts executable
    local bin_path = path .. "/bin"
    if os.execute("test -d " .. bin_path) == 0 then
        os.execute("chmod +x " .. bin_path .. "/xspec.sh 2>/dev/null || true")
        os.execute("chmod +x " .. bin_path .. "/xspec.bat 2>/dev/null || true")
        print("✓ XSpec scripts made executable")
    end

    -- Step 4: Create Saxon configuration file for XSpec
    local saxon_config = path .. "/saxon-config.properties"
    local saxon_jar_path = find_saxon_jar_in_zip(saxon_dir, saxon_version)
    if saxon_jar_path then
        local config_content = string.format("saxon.jar.path=%s\n", saxon_jar_path)
        local config_file = io.open(saxon_config, "w")
        if config_file then
            config_file:write(config_content)
            config_file:close()
            print("✓ Saxon configuration created")
        end
    end

    print("\n✅ XSpec " .. version .. " setup complete!")
    print("Saxon " .. saxon_version .. " installed with all dependencies in: " .. saxon_dir)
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

-- Helper function to get Saxon GitHub release URL
function get_saxon_github_url(saxon_version)
    -- Convert version format: "12.9" -> "SaxonHE12-9"
    local major, minor = saxon_version:match("^(%d+)%.(%d+)")
    if major and minor then
        local tag = "SaxonHE" .. major .. "-" .. minor
        return string.format(
            "https://github.com/Saxonica/Saxon-HE/releases/download/%s/%sJ.zip",
            tag, tag
        )
    else
        error("Unsupported Saxon version format: " .. saxon_version)
    end
end

-- Helper function to find Saxon JAR in extracted ZIP
function find_saxon_jar_in_zip(saxon_dir, saxon_version)
    -- Try to find the main Saxon JAR file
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
