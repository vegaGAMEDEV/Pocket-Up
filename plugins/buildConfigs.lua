-- Build Configuration Templates
-- Используйте эти шаблоны для настройки сборки проектов

local buildConfigs = {}

-- Android (APK) Configuration
buildConfigs.android = {
    platform = "apk",
    appName = "My Awesome Game",
    appPackage = "com.example.myawesomegame",
    versionCode = "1",
    versionName = "1.0",
    permissions = {
        "android.permission.INTERNET",
        "android.permission.ACCESS_NETWORK_STATE",
        "android.permission.WRITE_EXTERNAL_STORAGE",
    },
    minSdkVersion = 21,
    targetSdkVersion = 33,
    orientations = {"portrait"},
}

-- iOS (IPA) Configuration
buildConfigs.ios = {
    platform = "ipa",
    appName = "My Awesome Game",
    bundleId = "com.example.myawesomegame",
    teamId = "XXXXXXXXXX",  -- Your Apple Team ID
    version = "1.0",
    buildNumber = "1",
    orientations = {"portrait"},
    devices = {"iphone", "ipad"},
    minimumOSVersion = "11.0",
}

-- Web (HTML) Configuration
buildConfigs.web = {
    platform = "html",
    appName = "My Awesome Game",
    outputPath = "/path/to/web/output",
    author = "Game Developer",
    description = "An awesome game",
    viewport = {
        width = "device-width",
        initialScale = 1.0,
    },
}

-- Windows (EXE) Configuration
buildConfigs.windows = {
    platform = "exe",
    appName = "My Awesome Game",
    outputPath = "/path/to/exe/output",
    version = "1.0.0.0",
    companyName = "My Company",
    description = "An awesome game for Windows",
    productName = "MyAwesomeGame",
}

-- Advanced Configuration Examples

-- APK with detailed options
buildConfigs.androidAdvanced = {
    platform = "apk",
    appName = "Advanced Game",
    appPackage = "com.example.advancedgame",
    versionCode = "2",
    versionName = "1.1",
    
    -- Optional: Icon settings
    icon = {
        default = "icon.png",
        hdpi = "icon-hdpi.png",
        xhdpi = "icon-xhdpi.png",
        xxhdpi = "icon-xxhdpi.png",
    },
    
    -- Optional: Permissions
    permissions = {
        "android.permission.INTERNET",
        "android.permission.ACCESS_NETWORK_STATE",
        "android.permission.WRITE_EXTERNAL_STORAGE",
        "android.permission.VIBRATE",
    },
    
    -- Optional: Features
    features = {
        {name = "android.hardware.screen.portrait", required = true},
        {name = "android.hardware.touchscreen", required = false},
    },
    
    minSdkVersion = 21,
    targetSdkVersion = 33,
    orientations = {"portrait", "portraitUpsideDown"},
    
    -- Optional: Custom signing
    signing = {
        keyAlias = "my-key-alias",
        keyPassword = "key-password",
        storeFile = "keystore.jks",
        storePassword = "store-password",
    },
}

-- IPA with detailed options
buildConfigs.iosAdvanced = {
    platform = "ipa",
    appName = "Advanced Game",
    bundleId = "com.example.advancedgame",
    teamId = "XXXXXXXXXX",
    version = "1.1",
    buildNumber = "2",
    
    -- Optional: Provisioning profile
    provisioningProfile = "path/to/profile.mobileprovision",
    
    -- Optional: Code signing
    codeSigningIdentity = "iPhone Distribution",
    
    -- Optional: Capabilities
    capabilities = {
        "push-notification",
        "network-extension",
    },
    
    orientations = {"portrait", "portraitUpsideDown"},
    devices = {"iphone", "ipad"},
    minimumOSVersion = "12.0",
    supportedLanguages = {"en", "es", "fr", "de", "ru"},
}

-- Helper function to validate config
function buildConfigs.validate(config)
    if not config.platform then
        return false, "Platform not specified"
    end
    
    local platform = string.lower(config.platform)
    local requiredFields = {}
    
    if platform == "apk" or platform == "android" then
        requiredFields = {"appName", "appPackage", "versionCode", "versionName"}
    elseif platform == "ipa" or platform == "ios" then
        requiredFields = {"appName", "bundleId", "teamId"}
    elseif platform == "html" or platform == "web" then
        requiredFields = {"appName", "outputPath"}
    elseif platform == "exe" or platform == "windows" then
        requiredFields = {"appName", "outputPath"}
    end
    
    for _, field in ipairs(requiredFields) do
        if not config[field] then
            return false, "Missing required field: " .. field
        end
    end
    
    return true, "Config is valid"
end

-- Helper function to get template
function buildConfigs.getTemplate(platform)
    local platform_lower = string.lower(platform or "")
    
    if platform_lower == "apk" or platform_lower == "android" then
        return buildConfigs.android
    elseif platform_lower == "ipa" or platform_lower == "ios" then
        return buildConfigs.ios
    elseif platform_lower == "html" or platform_lower == "web" then
        return buildConfigs.web
    elseif platform_lower == "exe" or platform_lower == "windows" then
        return buildConfigs.windows
    end
    
    return nil
end

return buildConfigs
