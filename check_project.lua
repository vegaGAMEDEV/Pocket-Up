#!/usr/bin/env lua
-- Project validation and build helper script

local function checkFile(path)
    local f = io.open(path, "r")
    if f then
        f:close()
        return true
    end
    return false
end

local function listDirectory(path)
    local files = {}
    for file in io.popen('find "' .. path .. '" -maxdepth 1 -type f 2>/dev/null'):lines() do
        table.insert(files, file)
    end
    return files
end

print("=================================")
print("Pocket Up - Build Verification")
print("=================================")
print()

-- Check essential files
local essential_files = {
    "main.lua",
    "config.lua",
    "build.settings",
}

print("[1] Checking essential files...")
local all_present = true
for _, file in ipairs(essential_files) do
    local present = checkFile(file)
    print(string.format("  %s %s", present and "✓" or "✗", file))
    if not present then all_present = false end
end
print()

-- Check build configuration
print("[2] Checking build configuration...")
if checkFile("build.settings") then
    local file = io.open("build.settings", "r")
    local content = file:read("*a")
    file:close()
    
    local has_android = content:find("android") ~= nil
    local has_ios = content:find("iphone") ~= nil
    
    print(string.format("  %s Android config", has_android and "✓" or "✗"))
    print(string.format("  %s iOS config", has_ios and "✓" or "✗"))
end
print()

-- Check plugin directory
print("[3] Checking plugins...")
local plugins = listDirectory("plugins")
if #plugins > 0 then
    print("  Found plugins:")
    for _, plugin in ipairs(plugins) do
        print("    " .. plugin)
    end
else
    print("  ✗ No plugins found")
end
print()

-- Check resources
print("[4] Checking resources...")
local has_images = checkFile("images")
local has_fonts = checkFile("fonts")
local has_android_res = checkFile("AndroidResources")

print(string.format("  %s images/", has_images and "✓" or "✗"))
print(string.format("  %s fonts/", has_fonts and "✓" or "✗"))
print(string.format("  %s AndroidResources/", has_android_res and "✓" or "✗"))
print()

-- Summary
print("=================================")
if all_present then
    print("✓ Project structure is valid!")
    print()
    print("Next steps:")
    print("1. Install Corona SDK or Solar2D")
    print("2. Run: chmod +x build_apk_simple.sh && ./build_apk_simple.sh")
    print("3. Or use Docker: docker build -f Dockerfile.apk -t pocketup . && docker run -it --rm -v $(pwd)/build:/project/build pocketup")
else
    print("✗ Some essential files are missing!")
end
print("=================================")
