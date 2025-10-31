-- hooks/available.lua
-- Returns a list of available versions for the tool
-- Documentation: https://mise.jdx.dev/tool-plugin-development.html#available-hook

function PLUGIN:Available(ctx)
    local http = require("http")
    local json = require("json")

    -- Example 1: GitHub Tags API (most common)
    -- XSpec releases are available via GitHub releases API
    local repo_url = "https://api.github.com/repos/xspec/xspec/releases"

    -- mise automatically handles GitHub authentication - no manual token setup needed
    local resp, err = http.get({
        url = repo_url,
    })

    if err ~= nil then
        error("Failed to fetch versions: " .. err)
    end
    if resp.status_code ~= 200 then
        error("GitHub API returned status " .. resp.status_code .. ": " .. resp.body)
    end

    local releases = json.decode(resp.body)
    local result = {}

    -- Process releases
    for _, release in ipairs(releases) do
        if not release.draft and not release.prerelease then
            -- Strip 'v' prefix from tag names (e.g., v3.3.2 -> 3.3.2)
            local version = release.tag_name:gsub("^v", "")
            table.insert(result, {
                version = version,
                note = nil, -- Could add "latest" for the first one
            })
        end
    end

    return result
end
