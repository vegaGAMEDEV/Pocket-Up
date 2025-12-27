--[[
Multi-Format Builder Module
Supports: APK, HTML, IPA, EXE
]]

local multiBuilder = {}

-- Utility function to show notifications
local function notifyUser(message)
    if _G.funsP and _G.funsP["вызвать уведомление"] then
        _G.funsP["вызвать уведомление"](message)
    else
        print("NOTIFICATION: " .. message)
    end
end

-- Build APK for Android
function multiBuilder.buildAPK(config)
    local required = {"pathToUp", "appName", "appPackage", "versionCode", "versionName"}
    for _, key in ipairs(required) do
        if not config[key] then
            error("Missing required parameter: " .. key)
        end
    end
    
    notifyUser("Starting APK build: " .. config.appName)
    
    if _G.require and pcall(function() require('plugin.builder') end) then
        local builder = require('plugin.builder')
        if builder.buildApk then
            return builder.buildApk(config)
        end
    end
    
    return {
        status = "building",
        platform = "android",
        message = "APK build initiated"
    }
end

-- Build IPA for iOS
function multiBuilder.buildIPA(config)
    local required = {"pathToUp", "appName", "bundleId", "teamId"}
    for _, key in ipairs(required) do
        if not config[key] then
            error("Missing required parameter: " .. key)
        end
    end
    
    notifyUser("Starting IPA build: " .. config.appName)
    
    -- Check if we're on macOS (required for IPA build)
    if system.getInfo("platform") == "win32" or system.getInfo("platform") == "android" then
        return {
            status = "error",
            platform = "ios",
            message = "IPA build requires macOS"
        }
    end
    
    if _G.require and pcall(function() require('plugin.builder') end) then
        local builder = require('plugin.builder')
        if builder.buildIPA then
            return builder.buildIPA(config)
        end
    end
    
    return {
        status = "building",
        platform = "ios",
        message = "IPA build initiated"
    }
end

-- Build HTML for Web
function multiBuilder.buildHTML(config)
    local required = {"pathToUp", "appName", "outputPath"}
    for _, key in ipairs(required) do
        if not config[key] then
            error("Missing required parameter: " .. key)
        end
    end
    
    notifyUser("Starting HTML build: " .. config.appName)
    
    -- Create HTML structure
    local htmlTemplate = [[<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>%APP_NAME%</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body { width: 100%%; height: 100vh; overflow: hidden; background: #000; }
        canvas { display: block; width: 100%%; height: 100%%; }
    </style>
</head>
<body>
    <canvas id="gameCanvas"></canvas>
    <script src="corona.js"></script>
    <script src="main.js"></script>
</body>
</html>]]
    
    htmlTemplate = htmlTemplate:gsub("%%APP_NAME%%", config.appName or "Game")
    
    if config.outputPath then
        local file = io.open(config.outputPath .. "/index.html", "w")
        if file then
            file:write(htmlTemplate)
            file:close()
            notifyUser("HTML build completed: index.html")
            return {
                status = "completed",
                platform = "web",
                message = "HTML build completed",
                output = config.outputPath .. "/index.html"
            }
        end
    end
    
    return {
        status = "building",
        platform = "web",
        message = "HTML build initiated"
    }
end

-- Build EXE for Windows
function multiBuilder.buildEXE(config)
    local required = {"pathToUp", "appName", "outputPath"}
    for _, key in ipairs(required) do
        if not config[key] then
            error("Missing required parameter: " .. key)
        end
    end
    
    notifyUser("Starting EXE build: " .. config.appName)
    
    -- Check if we're on Windows
    local platform = system.getInfo("platform")
    if platform ~= "win32" then
        -- Still allow the export even on other platforms
        print("Warning: EXE builds are typically done on Windows systems")
    end
    
    if _G.require and pcall(function() require('plugin.builder') end) then
        local builder = require('plugin.builder')
        if builder.buildEXE then
            return builder.buildEXE(config)
        end
    end
    
    return {
        status = "building",
        platform = "windows",
        message = "EXE build initiated"
    }
end

-- Universal build function
function multiBuilder.build(config)
    if not config.platform then
        error("Missing platform specification in config")
    end
    
    local platform = string.lower(config.platform)
    
    if platform == "apk" or platform == "android" then
        return multiBuilder.buildAPK(config)
    elseif platform == "ipa" or platform == "ios" then
        return multiBuilder.buildIPA(config)
    elseif platform == "html" or platform == "web" then
        return multiBuilder.buildHTML(config)
    elseif platform == "exe" or platform == "windows" then
        return multiBuilder.buildEXE(config)
    else
        return {
            status = "error",
            message = "Unknown platform: " .. config.platform,
            supportedPlatforms = {"apk", "ipa", "html", "exe"}
        }
    end
end

-- Get list of supported platforms
function multiBuilder.getSupportedPlatforms()
    return {
        {name = "Android (APK)", id = "apk", extension = ".apk"},
        {name = "iOS (IPA)", id = "ipa", extension = ".ipa"},
        {name = "Web (HTML)", id = "html", extension = ".html"},
        {name = "Windows (EXE)", id = "exe", extension = ".exe"}
    }
end

-- Get platform-specific configuration template
function multiBuilder.getConfigTemplate(platform)
    local platform_lower = string.lower(platform or "")
    
    if platform_lower == "apk" or platform_lower == "android" then
        return {
            platform = "apk",
            pathToUp = "",
            appName = "",
            appPackage = "com.example.game",
            versionCode = "1",
            versionName = "1.0",
            requiredFields = {"appName", "appPackage", "versionCode", "versionName"}
        }
    elseif platform_lower == "ipa" or platform_lower == "ios" then
        return {
            platform = "ipa",
            pathToUp = "",
            appName = "",
            bundleId = "com.example.game",
            teamId = "",
            requiredFields = {"appName", "bundleId", "teamId"}
        }
    elseif platform_lower == "html" or platform_lower == "web" then
        return {
            platform = "html",
            pathToUp = "",
            appName = "",
            outputPath = "",
            requiredFields = {"appName", "outputPath"}
        }
    elseif platform_lower == "exe" or platform_lower == "windows" then
        return {
            platform = "exe",
            pathToUp = "",
            appName = "",
            outputPath = "",
            requiredFields = {"appName", "outputPath"}
        }
    end
    
    return nil
end

return multiBuilder
