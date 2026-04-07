local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

--// CONFIGURATION
local CONFIG = {
    CreatorId = 1821519115,
    CreatorName = "omid1246",
    CreatorProfileUrl = "https://www.roblox.com/users/1821519115/profile",
    Password = "burgers", -- PREMIUM PASSWORD
    ExternalScriptUrl = "https://raw.githubusercontent.com/lyutovovk/dwdamn/refs/heads/main/main.lua",
    Colors = {
        Background = Color3.fromRGB(20, 20, 25),
        Surface = Color3.fromRGB(30, 30, 35),
        Primary = Color3.fromRGB(88, 101, 242),
        Success = Color3.fromRGB(59, 165, 93),
        Error = Color3.fromRGB(237, 66, 69),
        Text = Color3.fromRGB(255, 255, 255),
        TextDim = Color3.fromRGB(180, 180, 190),
        Glass = Color3.fromRGB(40, 40, 45),
        Accent = Color3.fromRGB(255, 153, 204),
        Gold = Color3.fromRGB(255, 215, 0)
    }
}

--// STATE
local State = {
    Verified = false,
    MainGuiOpen = false,
    MainGui = nil,
    ToggleButton = nil
}

--// UTILITIES
local function CreateElement(className, properties)
    local element = Instance.new(className)
    for prop, value in pairs(properties) do
        element[prop] = value
    end
    return element
end

local function Tween(obj, info, properties)
    return TweenService:Create(obj, info or TweenInfo.new(0.3), properties)
end

--// SCRIPT INJECTION FUNCTION
local function InjectExternalScript()
    local success, err = pcall(function()
        -- Check if required executor functions exist
        if not game.HttpGet then
            error("HttpGet not supported by your executor")
        end
        if not loadstring then
            error("loadstring not supported by your executor")
        end
        
        -- Fetch and execute the external script
        local scriptContent = game:HttpGet(CONFIG.ExternalScriptUrl)
        loadstring(scriptContent)()
    end)
    
    if not success then
        warn("❌ Failed to inject script: " .. tostring(err))
        -- Show error to user
        local errorGui = CreateElement("ScreenGui", {
            Name = "InjectionError",
            Parent = CoreGui
        })
        local errorFrame = CreateElement("Frame", {
            Size = UDim2.new(0, 300, 0, 100),
            Position = UDim2.new(0.5, -150, 0.5, -50),
            BackgroundColor3 = CONFIG.Colors.Error,
            Parent = errorGui
        })
        CreateElement("UICorner", {Parent = errorFrame, CornerRadius = UDim.new(0, 8)})
        CreateElement("TextLabel", {
            Size = UDim2.new(1, -20, 1, -20),
            Position = UDim2.new(0, 10, 0, 10),
            BackgroundTransparency = 1,
            Text = "Injection Failed:\n" .. tostring(err),
            TextColor3 = CONFIG.Colors.Text,
            TextWrapped = true,
            Font = Enum.Font.GothamBold,
            Parent = errorFrame
        })
        delay(5, function() errorGui:Destroy() end)
        return false
    else
        print("✅ External script injected successfully!")
        return true
    end
end

--// COPY TO CLIPBOARD FUNCTION (Executor Compatible)
local function CopyToClipboard(text)
    if setclipboard then
        setclipboard(text)
        return true
    else
        -- Fallback for non-clipboard executors
        local gui = CreateElement("ScreenGui", {Parent = CoreGui})
        local frame = CreateElement("Frame", {
            Size = UDim2.new(0, 300, 0, 100),
            Position = UDim2.new(0.5, -150, 0.5, -50),
            BackgroundColor3 = CONFIG.Colors.Surface,
            Parent = gui
        })
        CreateElement("UICorner", {Parent = frame, CornerRadius = UDim.new(0, 8)})
        
        local label = CreateElement("TextLabel", {
            Size = UDim2.new(1, -20, 0, 60),
            Position = UDim2.new(0, 10, 0, 10),
            BackgroundTransparency = 1,
            Text = "Copy this link manually:\n" .. text,
            TextColor3 = CONFIG.Colors.Text,
            TextWrapped = true,
            Parent = frame
        })
        
        local btn = CreateElement("TextButton", {
            Size = UDim2.new(0, 100, 0, 30),
            Position = UDim2.new(0.5, -50, 1, -40),
            Text = "Close",
            BackgroundColor3 = CONFIG.Colors.Error,
            Parent = frame
        })
        btn.MouseButton1Click:Connect(function() gui:Destroy() end)
        
        delay(5, function() if gui then gui:Destroy() end end)
        return false
    end
end

--// VERIFICATION SUCCESS
local function VerificationSuccess(verifyFrame, screenGui)
    -- Clear frame and show success
    for _, child in pairs(verifyFrame:GetChildren()) do
        if not child:IsA("UIScale") and child.Name ~= "Shadow" then
            child:Destroy()
        end
    end
    
    local check = CreateElement("ImageLabel", {
        Size = UDim2.new(0, 100, 0, 100),
        Position = UDim2.new(0.5, -50, 0.3, 0),
        BackgroundTransparency = 1,
        Image = "rbxassetid://6031071058",
        ImageColor3 = CONFIG.Colors.Success,
        Parent = verifyFrame
    })
    
    local text = CreateElement("TextLabel", {
        Size = UDim2.new(1, 0, 0, 40),
        Position = UDim2.new(0, 0, 0, 200),
        BackgroundTransparency = 1,
        Text = "Access Granted!\nInjecting Script...",
        TextColor3 = CONFIG.Colors.Success,
        TextSize = 28,
        Font = Enum.Font.GothamBold,
        Parent = verifyFrame
    })
    
    Tween(check, TweenInfo.new(0.5, Enum.EasingStyle.Back), {Size = UDim2.new(0, 120, 0, 120), Position = UDim2.new(0.5, -60, 0.3, -10)}):Play()
    
    wait(1.5)
    
    Tween(verifyFrame, TweenInfo.new(0.4), {BackgroundTransparency = 1, Size = UDim2.new(0, 0, 0, 0)}):Play()
    wait(0.4)
    screenGui:Destroy()
    State.Verified = true
    
    -- INJECT EXTERNAL SCRIPT INSTEAD OF CREATING MAIN GUI
    InjectExternalScript()
end

--// CREATE MAIN GUI (Optional - kept for reference but not used)
function CreateMainGui()
    if State.MainGui then return end
    
    local screenGui = CreateElement("ScreenGui", {
        Name = "MainGUI_Premium",
        Parent = CoreGui,
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    })
    
    local mainFrame = CreateElement("Frame", {
        Name = "MainFrame",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        Size = UDim2.new(0, 0, 0, 0),
        BackgroundColor3 = CONFIG.Colors.Background,
        BackgroundTransparency = 0.05,
        BorderSizePixel = 0,
        Parent = screenGui
    })
    CreateElement("UICorner", {Parent = mainFrame, CornerRadius = UDim.new(0, 16)})
    CreateElement("UIStroke", {Parent = mainFrame, Color = Color3.fromRGB(255,255,255), Transparency = 0.9})
    
    -- Shadow
    local shadow = CreateElement("ImageLabel", {
        Size = UDim2.new(1, 40, 1, 40),
        Position = UDim2.new(0.5, -20, 0.5, -20),
        BackgroundTransparency = 1,
        Image = "rbxassetid://6014261993",
        ImageColor3 = Color3.new(0,0,0),
        ImageTransparency = 0.6,
        ScaleType = Enum.ScaleType.Slice,
        SliceCenter = Rect.new(49, 49, 450, 450),
        Parent = mainFrame
    })
    shadow.ZIndex = -1
    
    local scale = CreateElement("UIScale", {Parent = mainFrame, Scale = 0.8})
    
    -- Close Button
    local closeBtn = CreateElement("TextButton", {
        Size = UDim2.new(0, 35, 0, 35),
        Position = UDim2.new(1, -45, 0, 10),
        BackgroundColor3 = CONFIG.Colors.Surface,
        Text = "×",
        TextColor3 = CONFIG.Colors.Text,
        TextSize = 24,
        Font = Enum.Font.GothamBold,
        Parent = mainFrame
    })
    CreateElement("UICorner", {Parent = closeBtn, CornerRadius = UDim.new(1, 0)})
    
    closeBtn.MouseEnter:Connect(function()
        Tween(closeBtn, nil, {BackgroundColor3 = CONFIG.Colors.Error, Rotation = 90}):Play()
    end)
    closeBtn.MouseLeave:Connect(function()
        Tween(closeBtn, nil, {BackgroundColor3 = CONFIG.Colors.Surface, Rotation = 0}):Play()
    end)
    
    -- Avatar
    local avatarFrame = CreateElement("Frame", {
        Size = UDim2.new(0, 130, 0, 130),
        Position = UDim2.new(0.5, -65, 0, 60),
        BackgroundColor3 = CONFIG.Colors.Primary,
        Parent = mainFrame
    })
    CreateElement("UICorner", {Parent = avatarFrame, CornerRadius = UDim.new(1, 0)})
    
    local avatarImg = CreateElement("ImageLabel", {
        Size = UDim2.new(0, 120, 0, 120),
        Position = UDim2.new(0.5, -60, 0.5, -60),
        BackgroundColor3 = CONFIG.Colors.Surface,
        Image = Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420),
        Parent = avatarFrame
    })
    CreateElement("UICorner", {Parent = avatarImg, CornerRadius = UDim.new(1, 0)})
    
    -- Name Labels
    local displayName = CreateElement("TextLabel", {
        Size = UDim2.new(1, 0, 0, 30),
        Position = UDim2.new(0, 0, 0, 200),
        BackgroundTransparency = 1,
        Text = LocalPlayer.DisplayName,
        TextColor3 = CONFIG.Colors.Text,
        TextSize = 24,
        Font = Enum.Font.GothamBold,
        Parent = mainFrame
    })
    
    local userName = CreateElement("TextLabel", {
        Size = UDim2.new(1, 0, 0, 20),
        Position = UDim2.new(0, 0, 0, 230),
        BackgroundTransparency = 1,
        Text = "@" .. LocalPlayer.Name,
        TextColor3 = CONFIG.Colors.TextDim,
        TextSize = 16,
        Font = Enum.Font.Gotham,
        Parent = mainFrame
    })
    
    -- Content Box
    local content = CreateElement("Frame", {
        Size = UDim2.new(1, -40, 1, -280),
        Position = UDim2.new(0, 20, 0, 260),
        BackgroundColor3 = CONFIG.Colors.Surface,
        Parent = mainFrame
    })
    CreateElement("UICorner", {Parent = content, CornerRadius = UDim.new(0, 12)})
    
    local contentText = CreateElement("TextLabel", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = "External Script Injected!\n\nIf the script didn't load, check the console (F9) for errors.",
        TextColor3 = CONFIG.Colors.Success,
        TextSize = 18,
        Font = Enum.Font.GothamBold,
        TextWrapped = true,
        Parent = content
    })
    
    -- Open Animation
    Tween(mainFrame, TweenInfo.new(0.6, Enum.EasingStyle.Back), {Size = UDim2.new(0, 450, 0, 500)}):Play()
    Tween(scale, TweenInfo.new(0.6, Enum.EasingStyle.Back), {Scale = 1}):Play()
    
    -- Close Logic
    local function CloseGui()
        Tween(mainFrame, TweenInfo.new(0.4, Enum.EasingStyle.Quart), {Size = UDim2.new(0, 0, 0, 0), BackgroundTransparency = 1}):Play()
        wait(0.4)
        mainFrame.Visible = false
        if State.ToggleButton then State.ToggleButton.Visible = true end
    end
    
    closeBtn.MouseButton1Click:Connect(CloseGui)
    
    State.MainGui = screenGui
    State.CloseGui = CloseGui
    
    -- Create Toggle Button
    CreateToggleButton()
end

--// CREATE TOGGLE BUTTON
function CreateToggleButton()
    if State.ToggleButton then return end
    
    local screenGui = CreateElement("ScreenGui", {
        Name = "ToggleBtn",
        Parent = CoreGui,
        ResetOnSpawn = false
    })
    
    local btn = CreateElement("ImageButton", {
        Size = UDim2.new(0, 60, 0, 60),
        Position = UDim2.new(1, -80, 1, -80),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = CONFIG.Colors.Primary,
        Image = "",
        Parent = screenGui
    })
    CreateElement("UICorner", {Parent = btn, CornerRadius = UDim.new(1, 0)})
    
    -- Shadow
    local shadow = CreateElement("ImageLabel", {
        Size = UDim2.new(1, 20, 1, 20),
        Position = UDim2.new(0.5, -10, 0.5, -10),
        BackgroundTransparency = 1,
        Image = "rbxassetid://6014261993",
        ImageColor3 = Color3.new(0,0,0),
        ImageTransparency = 0.6,
        Parent = btn
    })
    shadow.ZIndex = -1
    
    local icon = CreateElement("ImageLabel", {
        Size = UDim2.new(0.5, 0, 0.5, 0),
        Position = UDim2.new(0.25, 0, 0.25, 0),
        BackgroundTransparency = 1,
        Image = "rbxassetid://6031360368",
        ImageColor3 = CONFIG.Colors.Text,
        Parent = btn
    })
    
    btn.MouseEnter:Connect(function()
        Tween(btn, TweenInfo.new(0.3, Enum.EasingStyle.Back), {Size = UDim2.new(0, 65, 0, 65)}):Play()
    end)
    btn.MouseLeave:Connect(function()
        Tween(btn, nil, {Size = UDim2.new(0, 60, 0, 60)}):Play()
    end)
    
    btn.MouseButton1Click:Connect(function()
        if State.MainGui then
            local mainFrame = State.MainGui:FindFirstChild("MainFrame")
            if mainFrame then
                mainFrame.Visible = true
                Tween(mainFrame, TweenInfo.new(0.6, Enum.EasingStyle.Back), {Size = UDim2.new(0, 450, 0, 500), BackgroundTransparency = 0.05}):Play()
                Tween(mainFrame:FindFirstChildOfClass("UIScale"), nil, {Scale = 1}):Play()
            end
        end
        btn.Visible = false
    end)
    
    State.ToggleButton = btn
end

--// CREATE VERIFICATION GUI
local function CreateVerifyGui()
    -- Remove old GUI
    if PlayerGui:FindFirstChild("DualVerification") then
        PlayerGui.DualVerification:Destroy()
    end
    if CoreGui:FindFirstChild("DualVerification") then
        CoreGui.DualVerification:Destroy()
    end
    
    local screenGui = CreateElement("ScreenGui", {
        Name = "DualVerification",
        Parent = CoreGui, -- Use CoreGui for executors
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    })
    
    local mainFrame = CreateElement("Frame", {
        Name = "VerifyFrame",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.new(0.5, 0, 0.5, 0),
        Size = UDim2.new(0, 0, 0, 0),
        BackgroundColor3 = CONFIG.Colors.Background,
        BackgroundTransparency = 0.1,
        BorderSizePixel = 0,
        Parent = screenGui
    })
    CreateElement("UICorner", {Parent = mainFrame, CornerRadius = UDim.new(0, 16)})
    CreateElement("UIStroke", {Parent = mainFrame, Color = Color3.fromRGB(255,255,255), Transparency = 0.9})
    
    -- Shadow
    local shadow = CreateElement("ImageLabel", {
        Size = UDim2.new(1, 40, 1, 40),
        Position = UDim2.new(0.5, -20, 0.5, -20),
        BackgroundTransparency = 1,
        Image = "rbxassetid://6014261993",
        ImageColor3 = Color3.new(0,0,0),
        ImageTransparency = 0.6,
        ScaleType = Enum.ScaleType.Slice,
        SliceCenter = Rect.new(49, 49, 450, 450),
        Parent = mainFrame
    })
    shadow.ZIndex = -1
    
    local scale = CreateElement("UIScale", {Parent = mainFrame, Scale = 0.8})
    
    -- Header
    local header = CreateElement("TextLabel", {
        Size = UDim2.new(1, 0, 0, 30),
        Position = UDim2.new(0, 0, 0, 20),
        BackgroundTransparency = 1,
        Text = "🔒 Verification Required",
        TextColor3 = CONFIG.Colors.Text,
        TextSize = 24,
        Font = Enum.Font.GothamBold,
        Parent = mainFrame
    })
    
    local subtitle = CreateElement("TextLabel", {
        Size = UDim2.new(1, 0, 0, 20),
        Position = UDim2.new(0, 0, 0, 50),
        BackgroundTransparency = 1,
        Text = "Choose your access method:",
        TextColor3 = CONFIG.Colors.TextDim,
        TextSize = 14,
        Font = Enum.Font.Gotham,
        Parent = mainFrame
    })
    
    --// FREE SECTION (LEFT)
    local freeSection = CreateElement("Frame", {
        Size = UDim2.new(0.45, 0, 0, 220),
        Position = UDim2.new(0.03, 0, 0, 80),
        BackgroundColor3 = CONFIG.Colors.Surface,
        BackgroundTransparency = 0.5,
        Parent = mainFrame
    })
    CreateElement("UICorner", {Parent = freeSection, CornerRadius = UDim.new(0, 12)})
    CreateElement("UIStroke", {Parent = freeSection, Color = CONFIG.Colors.Primary, Transparency = 0.7})
    
    local freeHeader = CreateElement("TextLabel", {
        Size = UDim2.new(1, 0, 0, 25),
        Position = UDim2.new(0, 0, 0, 10),
        BackgroundTransparency = 1,
        Text = "🆓 Free Access",
        TextColor3 = CONFIG.Colors.Primary,
        TextSize = 16,
        Font = Enum.Font.GothamBold,
        Parent = freeSection
    })
    
    local freeDesc = CreateElement("TextLabel", {
        Size = UDim2.new(1, -20, 0, 40),
        Position = UDim2.new(0, 10, 0, 35),
        BackgroundTransparency = 1,
        Text = "Follow @" .. CONFIG.CreatorName,
        TextColor3 = CONFIG.Colors.TextDim,
        TextSize = 12,
        Font = Enum.Font.Gotham,
        TextWrapped = true,
        Parent = freeSection
    })
    
    -- Creator Card
    local creatorCard = CreateElement("Frame", {
        Size = UDim2.new(0.9, 0, 0, 40),
        Position = UDim2.new(0.05, 0, 0, 80),
        BackgroundColor3 = CONFIG.Colors.Background,
        Parent = freeSection
    })
    CreateElement("UICorner", {Parent = creatorCard, CornerRadius = UDim.new(0, 8)})
    
    CreateElement("TextLabel", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = "@" .. CONFIG.CreatorName,
        TextColor3 = CONFIG.Colors.Primary,
        TextSize = 14,
        Font = Enum.Font.GothamBold,
        Parent = creatorCard
    })
    
    -- Follow Button
    local followBtn = CreateElement("TextButton", {
        Size = UDim2.new(0.42, 0, 0, 32),
        Position = UDim2.new(0.05, 0, 0, 130),
        BackgroundColor3 = CONFIG.Colors.Primary,
        Text = "Follow",
        TextColor3 = CONFIG.Colors.Text,
        TextSize = 12,
        Font = Enum.Font.GothamBold,
        Parent = freeSection
    })
    CreateElement("UICorner", {Parent = followBtn, CornerRadius = UDim.new(0, 6)})
    
    -- Copy Button
    local copyBtn = CreateElement("TextButton", {
        Size = UDim2.new(0.42, 0, 0, 32),
        Position = UDim2.new(0.53, 0, 0, 130),
        BackgroundColor3 = CONFIG.Colors.Surface,
        Text = "Copy",
        TextColor3 = CONFIG.Colors.TextDim,
        TextSize = 12,
        Font = Enum.Font.Gotham,
        Parent = freeSection
    })
    CreateElement("UICorner", {Parent = copyBtn, CornerRadius = UDim.new(0, 6)})
    
    -- Verify Button
    local verifyBtn = CreateElement("TextButton", {
        Size = UDim2.new(0.9, 0, 0, 32),
        Position = UDim2.new(0.05, 0, 0, 170),
        BackgroundColor3 = CONFIG.Colors.Success,
        Text = "Verify Follow",
        TextColor3 = CONFIG.Colors.Text,
        TextSize = 13,
        Font = Enum.Font.GothamBold,
        Parent = freeSection
    })
    CreateElement("UICorner", {Parent = verifyBtn, CornerRadius = UDim.new(0, 6)})
    
    local freeStatus = CreateElement("TextLabel", {
        Size = UDim2.new(1, -10, 0, 20),
        Position = UDim2.new(0, 5, 1, -22),
        BackgroundTransparency = 1,
        Text = "",
        TextColor3 = CONFIG.Colors.Success,
        TextSize = 11,
        Font = Enum.Font.Gotham,
        Parent = freeSection
    })
    
    --// PREMIUM SECTION (RIGHT)
    local premiumSection = CreateElement("Frame", {
        Size = UDim2.new(0.45, 0, 0, 220),
        Position = UDim2.new(0.52, 0, 0, 80),
        BackgroundColor3 = CONFIG.Colors.Surface,
        BackgroundTransparency = 0.5,
        Parent = mainFrame
    })
    CreateElement("UICorner", {Parent = premiumSection, CornerRadius = UDim.new(0, 12)})
    CreateElement("UIStroke", {Parent = premiumSection, Color = CONFIG.Colors.Accent, Transparency = 0.7})
    
    local premHeader = CreateElement("TextLabel", {
        Size = UDim2.new(1, 0, 0, 25),
        Position = UDim2.new(0, 0, 0, 10),
        BackgroundTransparency = 1,
        Text = "💎 Premium",
        TextColor3 = CONFIG.Colors.Accent,
        TextSize = 16,
        Font = Enum.Font.GothamBold,
        Parent = premiumSection
    })
    
    local premDesc = CreateElement("TextLabel", {
        Size = UDim2.new(1, -20, 0, 40),
        Position = UDim2.new(0, 10, 0, 35),
        BackgroundTransparency = 1,
        Text = "Enter password for instant access",
        TextColor3 = CONFIG.Colors.TextDim,
        TextSize = 12,
        Font = Enum.Font.Gotham,
        TextWrapped = true,
        Parent = premiumSection
    })
    
    -- Password Input
    local passBg = CreateElement("Frame", {
        Size = UDim2.new(0.9, 0, 0, 40),
        Position = UDim2.new(0.05, 0, 0, 85),
        BackgroundColor3 = CONFIG.Colors.Background,
        Parent = premiumSection
    })
    CreateElement("UICorner", {Parent = passBg, CornerRadius = UDim.new(0, 8)})
    
    local passInput = CreateElement("TextBox", {
        Size = UDim2.new(1, -20, 1, 0),
        Position = UDim2.new(0, 10, 0, 0),
        BackgroundTransparency = 1,
        Text = "",
        PlaceholderText = "Password...",
        TextColor3 = CONFIG.Colors.Text,
        PlaceholderColor3 = CONFIG.Colors.TextDim,
        TextSize = 14,
        Font = Enum.Font.Gotham,
        ClearTextOnFocus = true,
        Parent = passBg
    })
    
    -- Unlock Button
    local unlockBtn = CreateElement("TextButton", {
        Size = UDim2.new(0.9, 0, 0, 35),
        Position = UDim2.new(0.05, 0, 0, 140),
        BackgroundColor3 = CONFIG.Colors.Accent,
        Text = "Unlock",
        TextColor3 = CONFIG.Colors.Text,
        TextSize = 14,
        Font = Enum.Font.GothamBold,
        Parent = premiumSection
    })
    CreateElement("UICorner", {Parent = unlockBtn, CornerRadius = UDim.new(0, 6)})
    
    local premStatus = CreateElement("TextLabel", {
        Size = UDim2.new(1, -10, 0, 20),
        Position = UDim2.new(0, 5, 1, -22),
        BackgroundTransparency = 1,
        Text = "",
        TextColor3 = CONFIG.Colors.Success,
        TextSize = 11,
        Font = Enum.Font.Gotham,
        Parent = premiumSection
    })
    
    -- Bottom Text
    CreateElement("TextLabel", {
        Size = UDim2.new(1, -40, 0, 20),
        Position = UDim2.new(0, 20, 1, -25),
        BackgroundTransparency = 1,
        Text = "Select either option to continue",
        TextColor3 = CONFIG.Colors.TextDim,
        TextSize = 12,
        Font = Enum.Font.Gotham,
        Parent = mainFrame
    })
    
    --// ANIMATIONS
    Tween(mainFrame, TweenInfo.new(0.6, Enum.EasingStyle.Back), {Size = UDim2.new(0, 420, 0, 350)}):Play()
    Tween(scale, TweenInfo.new(0.6, Enum.EasingStyle.Back), {Scale = 1}):Play()
    
    --// FUNCTIONALITY
    
    -- Free: Follow
    followBtn.MouseButton1Click:Connect(function()
        GuiService:OpenBrowserWindow(CONFIG.CreatorProfileUrl)
    end)
    
    copyBtn.MouseButton1Click:Connect(function()
        if CopyToClipboard(CONFIG.CreatorProfileUrl) then
            freeStatus.Text = "✓ Copied!"
            freeStatus.TextColor3 = CONFIG.Colors.Success
        else
            freeStatus.Text = "Copy manually"
        end
        wait(2)
        freeStatus.Text = ""
    end)
    
    verifyBtn.MouseButton1Click:Connect(function()
        freeStatus.Text = "Checking..."
        freeStatus.TextColor3 = CONFIG.Colors.TextDim
        
        local success, result = pcall(function()
            local url = "https://friends.roblox.com/v1/users/" .. LocalPlayer.UserId .. "/followings?limit=100"
            local response = HttpService:JSONDecode(HttpService:GetAsync(url))
            for _, follow in ipairs(response.data) do
                if follow.id == CONFIG.CreatorId then return true end
            end
            return false
        end)
        
        if success and result then
            VerificationSuccess(mainFrame, screenGui)
        else
            freeStatus.Text = "✗ Not following"
            freeStatus.TextColor3 = CONFIG.Colors.Error
        end
    end)
    
    -- Premium: Password
    local function CheckPassword()
        local input = passInput.Text:lower():gsub("%s+", "")
        if input == CONFIG.Password then
            premStatus.Text = "✓ Success!"
            VerificationSuccess(mainFrame, screenGui)
        else
            premStatus.Text = "✗ Wrong password"
            premStatus.TextColor3 = CONFIG.Colors.Error
            
            -- Shake
            local pos = premiumSection.Position
            Tween(premiumSection, TweenInfo.new(0.05), {Position = pos + UDim2.new(0, 5, 0, 0)}):Play()
            wait(0.05)
            Tween(premiumSection, TweenInfo.new(0.05), {Position = pos - UDim2.new(0, 5, 0, 0)}):Play()
            wait(0.05)
            Tween(premiumSection, nil, {Position = pos}):Play()
        end
    end
    
    unlockBtn.MouseButton1Click:Connect(CheckPassword)
    passInput.FocusLost:Connect(function(enter) if enter then CheckPassword() end end)
end

--// EXECUTE
CreateVerifyGui()

print("✅ Dual Verification GUI Loaded | Password: burgers")
