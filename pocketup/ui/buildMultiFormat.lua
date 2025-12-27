--[[
Multi-Format Build UI Scene
]]

function scene_buildMultiFormat(idProject, nameProject)
    local multiBuilder = require 'plugins.multiBuilder'
    local optionsProject = plugins.json.decode(funsP["получить сохранение"](idProject.."/options"))
    
    local groupScene = display.newGroup()
    local groupSceneScroll = display.newGroup()
    app.scene = "buildMultiFormat"
    app.scenes[app.scene] = {groupSceneScroll, groupScene}
    
    local funBackObjects = {}
    funBackObjects[1] = function ()
        display.remove(app.scenes[app.scene][1])
        display.remove(app.scenes[app.scene][2])
        native.setKeyboardFocus(nil)
        scene_projects()
    end
    
    local topBarArray = topBar(groupScene, app.words[570]..': '..nameProject, nil, nil, funBackObjects)
    topBarArray[4].alpha = 0
    
    local scrollProjects = plugins.widget.newScrollView({
        width=display.contentWidth,
        height=display.contentHeight-topBarArray[1].height,
        horizontalScrollDisabled=true,
        isBounceEnabled=true,
        hideBackground=true,
    })
    scrollProjects.x = CENTER_X
    groupScene:insert(groupSceneScroll)
    scrollProjects.anchorY=0
    scrollProjects.y = topBarArray[1].y+topBarArray[1].height
    scrollProjects:insert(groupSceneScroll)
    
    -- Title
    local headerTitle = display.newText(app.words[570] or "Build Format", CENTER_X-display.contentWidth/1.2/2-display.screenOriginX, display.contentWidth/20, nil, app.fontSize2)
    headerTitle.anchorX, headerTitle.anchorY = 0, 0
    headerTitle:setFillColor(1,1,1,0.5)
    groupSceneScroll:insert(headerTitle)
    
    local platforms = multiBuilder.getSupportedPlatforms()
    local currentY = headerTitle.y + headerTitle.height + display.contentWidth/20
    local selectedPlatform = nil
    local platformButtons = {}
    
    -- Create platform selection buttons
    for i, platform in ipairs(platforms) do
        local buttonHeight = display.contentWidth/8
        local button = display.newRoundedRect(CENTER_X-display.screenOriginX, currentY + (buttonHeight + 20) * (i-1), display.contentWidth/1.2, buttonHeight, app.roundedRect)
        button:setFillColor(0.2, 0.2, 0.2)
        button.platformId = platform.id
        button.platformIndex = i
        groupSceneScroll:insert(button)
        
        local label = display.newText(platform.name, CENTER_X-display.screenOriginX, button.y, nil, app.fontSize1)
        label:setFillColor(1, 1, 1)
        groupSceneScroll:insert(label)
        
        platformButtons[i] = button
        
        button:addEventListener("touch", function(event)
            if event.phase == "began" then
                button:setFillColor(101/255, 223/255, 100/255)
                display.getCurrentStage():setFocus(event.target, event.id)
            elseif event.phase == "moved" then
                local dy = math.abs((event.y - event.yStart))
                if dy > 10 then
                    scrollProjects:takeFocus(event)
                    display.getCurrentStage():setFocus(event.target, nil)
                end
                button:setFillColor(0.2, 0.2, 0.2)
            elseif event.phase == "ended" then
                display.getCurrentStage():setFocus(event.target, nil)
                selectedPlatform = platform.id
                
                -- Update button colors
                for j, btn in ipairs(platformButtons) do
                    if j == i then
                        btn:setFillColor(1/255, 213/255, 0)
                    else
                        btn:setFillColor(0.2, 0.2, 0.2)
                    end
                end
                
                -- Show format-specific options
                showFormatOptions(selectedPlatform, idProject, nameProject)
            end
            return true
        end)
    end
    
    -- Format-specific options panel
    local optionsPanel = display.newGroup()
    groupSceneScroll:insert(optionsPanel)
    
    function showFormatOptions(platformId, projectId, projectName)
        -- Clear previous options
        for i = optionsPanel.numChildren, 1, -1 do
            optionsPanel[i]:removeSelf()
        end
        
        local startY = currentY + (#platforms * (display.contentWidth/8 + 20)) + 30
        local config = multiBuilder.getConfigTemplate(platformId)
        
        if not config then return end
        
        -- Platform title
        local platformLabel = display.newText("Configuration: " .. platformId:upper(), CENTER_X-display.screenOriginX, startY, nil, app.fontSize2)
        platformLabel:setFillColor(1, 1, 1, 0.7)
        optionsPanel:insert(platformLabel)
        
        local optY = startY + 40
        local inputFields = {}
        
        -- Generate input fields based on config
        if platformId == "apk" then
            inputFields = createAPKOptions(optionsPanel, optY, config)
        elseif platformId == "ipa" then
            inputFields = createIPAOptions(optionsPanel, optY, config)
        elseif platformId == "html" then
            inputFields = createHTMLOptions(optionsPanel, optY, config)
        elseif platformId == "exe" then
            inputFields = createEXEOptions(optionsPanel, optY, config)
        end
        
        -- Build button
        local buildButtonY = optY + (#inputFields) * (display.contentWidth/10 + 20) + 40
        local buildButton = display.newRoundedRect(CENTER_X-display.screenOriginX, buildButtonY, display.contentWidth/1.5, display.contentWidth/8.5, app.roundedRect)
        buildButton:setFillColor(1/255, 213/255, 0)
        optionsPanel:insert(buildButton)
        
        local buildLabel = display.newText("BUILD " .. platformId:upper(), CENTER_X-display.screenOriginX, buildButtonY, nil, app.fontSize1)
        buildLabel:setFillColor(0, 0, 0)
        optionsPanel:insert(buildLabel)
        
        buildButton:addEventListener("touch", function(event)
            if event.phase == "began" then
                buildButton:setFillColor(101/255, 223/255, 100/255)
                display.getCurrentStage():setFocus(event.target, event.id)
            elseif event.phase == "moved" then
                local dy = math.abs((event.y - event.yStart))
                if dy > 10 then
                    scrollProjects:takeFocus(event)
                    display.getCurrentStage():setFocus(event.target, nil)
                end
                buildButton:setFillColor(1/255, 213/255, 0)
            elseif event.phase == "ended" then
                display.getCurrentStage():setFocus(event.target, nil)
                buildButton:setFillColor(1/255, 213/255, 0)
                
                -- Validate and build
                local isValid = true
                local buildConfig = {platform = platformId}
                
                for _, field in ipairs(inputFields) do
                    if field.input.text == "" then
                        isValid = false
                        break
                    end
                    buildConfig[field.key] = field.input.text
                end
                
                if isValid then
                    performBuild(projectId, projectName, buildConfig, platformId)
                else
                    funsP["вызвать уведомление"]("All fields are required")
                end
            end
            return true
        end)
    end
    
    function createAPKOptions(panel, startY, config)
        local fields = {}
        local y = startY
        
        -- App Name
        fields[#fields + 1] = createInputField(panel, y, "App Name:", "appName", nameProject)
        y = y + display.contentWidth/10 + 20
        
        -- Package Name
        fields[#fields + 1] = createInputField(panel, y, "Package Name:", "appPackage", config.appPackage)
        y = y + display.contentWidth/10 + 20
        
        -- Version Code
        fields[#fields + 1] = createInputField(panel, y, "Version Code:", "versionCode", config.versionCode)
        y = y + display.contentWidth/10 + 20
        
        -- Version Name
        fields[#fields + 1] = createInputField(panel, y, "Version Name:", "versionName", config.versionName)
        
        return fields
    end
    
    function createIPAOptions(panel, startY, config)
        local fields = {}
        local y = startY
        
        fields[#fields + 1] = createInputField(panel, y, "App Name:", "appName", nameProject)
        y = y + display.contentWidth/10 + 20
        
        fields[#fields + 1] = createInputField(panel, y, "Bundle ID:", "bundleId", config.bundleId)
        y = y + display.contentWidth/10 + 20
        
        fields[#fields + 1] = createInputField(panel, y, "Team ID:", "teamId", config.teamId)
        
        return fields
    end
    
    function createHTMLOptions(panel, startY, config)
        local fields = {}
        local y = startY
        
        fields[#fields + 1] = createInputField(panel, y, "App Name:", "appName", nameProject)
        y = y + display.contentWidth/10 + 20
        
        fields[#fields + 1] = createInputField(panel, y, "Output Path:", "outputPath", config.outputPath)
        
        return fields
    end
    
    function createEXEOptions(panel, startY, config)
        local fields = {}
        local y = startY
        
        fields[#fields + 1] = createInputField(panel, y, "App Name:", "appName", nameProject)
        y = y + display.contentWidth/10 + 20
        
        fields[#fields + 1] = createInputField(panel, y, "Output Path:", "outputPath", config.outputPath)
        
        return fields
    end
    
    function createInputField(panel, y, label, key, defaultValue)
        -- Label
        local labelText = display.newText(label, CENTER_X-display.contentWidth/1.2/2-display.screenOriginX, y, nil, app.fontSize2)
        labelText.anchorX, labelText.anchorY = 0, 0
        labelText:setFillColor(1, 1, 1, 0.7)
        panel:insert(labelText)
        
        -- Input field
        local inputField = native.newTextBox(CENTER_X-display.screenOriginX, y + 35, display.contentWidth/1.2, display.contentWidth/12)
        inputField.isEditable = true
        inputField.hasBackground = false
        inputField.text = defaultValue or ""
        if utils.isSim or utils.isWin then
            inputField:setTextColor(0, 0, 0)
            inputField.size = 20
        else
            inputField:setTextColor(1, 1, 1)
        end
        panel:insert(inputField)
        
        -- Line separator
        local line = display.newRect(CENTER_X-display.screenOriginX, y + 55, display.contentWidth, display.contentWidth/175)
        line.alpha = 0.25
        panel:insert(line)
        
        return {key = key, input = inputField}
    end
    
    function performBuild(projectId, projectName, buildConfig, platformId)
        funsP["вызвать уведомление"]("Exporting project for " .. platformId:upper() .. " build...")
        
        funsP["экспортировать проект апк"](projectId, projectName, function (e)
            if e then
                timer.performWithDelay(1000, function ()
                    buildConfig.pathToUp = system.pathForFile('export.zip', system.DocumentsDirectory)
                    buildConfig.appName = buildConfig.appName or projectName
                    
                    local result = multiBuilder.build(buildConfig)
                    
                    if result.status == "building" or result.status == "completed" then
                        funsP["вызвать уведомление"](platformId:upper() .. " build started!")
                    else
                        funsP["вызвать уведомление"]("Build error: " .. (result.message or "Unknown error"))
                    end
                end)
            end
        end)
    end
end
