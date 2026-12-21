--if game.PlaceId ~= 138884751515999 then return end

-- Rayfield UI Setup (Moved to top so windows/tabs exist before listeners register)
local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()

local Window = Rayfield:CreateWindow({
    Name = "Drone Hack 2",
    LoadingTitle = ".......",
    LoadingSubtitle = "by Anon",
    ConfigurationSaving =  {
                             Enabled = true,
                             FileName = "DD2Configs"}
})
--Flags
_G.AutoUseSD = false
_G.AutoUseEW = false

_G.DropSpeed = "1"

-- TABS
local AnnouncementsTab = Window:CreateTab("Announcements", 4483362458)
local MainTab = Window:CreateTab("Main Functions", 4483362458)
local AbilitiesTab = Window:CreateTab("Abilities", 4483362458)
local SettingsTab = Window:CreateTab("Settings", 4483362458)

-- Folders
local Workspace, RunService = game:GetService("Workspace"), game:GetService("RunService")
local RS = game:GetService("ReplicatedStorage")
local Functions = RS:FindFirstChild("Functions")
local Events = RS:FindFirstChild("Events")
local LPlayer = game:GetService("Players").LocalPlayer


AnnouncementsTab:CreateSection("Project Information")
AnnouncementsTab:CreateParagraph({
    Title = "General Information",
    Content = "First time doing it..."
})

-- Main Tab
MainTab:CreateSection("Main Features")

MainTab:CreateDropdown({
    Name = "Speed Up Game (IT'S FREEEEE)",
    Options = {"1", "1.5", "2"},
    CurrentOption = {"1"},
    MultipleOptions = false,
    Flag = "DropSpeed", -- A flag is the identifier for the configuration file; make sure every element has a different flag if you're using configuration saving to ensure no overlaps
    Callback = function(Options)
        local selectedSpeed = Options[1]

        if not selectedSpeed then
            warn("No game speed selected.")
            return
        end

        _G.DropSpeed = selectedSpeed
        local Event = Functions:FindFirstChild("ChangeGameSpeed")

        if not Event then
            warn("ChangeGameSpeed was not found.")
            return
        end

        local speedNumber = tonumber(selectedSpeed)
        local success, err = pcall(function()
            Event:InvokeServer(speedNumber)
        end)
        if success then
            print("Game speed was changed to " .. selectedSpeed)
        else
            warn("Game speed error:", err)
        end
    end,
})
--Abilities Tab
AbilitiesTab:CreateSection("Supply Drop")

-- Supply Drop delay input
AbilitiesTab:CreateInput({
    Name = "Use Supply Drop every...",
    CurrentValue = "150",
    PlaceholderText = "<x> second(s)",
    RemoveTextAfterFocusLost = false,
    Flag = "SDinput",

    Callback = function(Text)
        local number = tonumber(Text)

        if number and number > 0 then
            _G.SDinput = number
            print("Supply Drop delay set to:", number)
        else
            warn("Invalid Supply Drop delay:", Text)
        end
    end,
})
-- Auto Supply Drop
AbilitiesTab:CreateToggle({
    Name = "Auto Use Supply Drop",
    CurrentValue = false,
    Flag = "AutoUseSD",

    Callback = function(Value)
        _G.AutoUseSD = Value

        if not Value then
            print("Auto Supply Drop disabled.")
            return
        end

        print("Auto Supply Drop enabled.")

        task.spawn(function()
            while _G.AutoUseSD do
                local Event = Functions:FindFirstChild("UsePerk")

                if Event then
                    local success, err = pcall(function()
                        Event:InvokeServer("Supply Drop")
                    end)

                    if success then
                        print("Supply Drop was used.")
                    else
                        warn("Supply Drop error:", err)
                    end
                else
                    warn("UsePerk RemoteFunction not found.")
                end

                task.wait(_G.SDinput or 150)
            end

            print("Auto Supply Drop loop stopped.")
        end)
    end,
})
AbilitiesTab:CreateSection("Essence's Wrath")
-- Essence's Wrath delay input
AbilitiesTab:CreateInput({
    Name = "Use Essence's Wrath every...",
    CurrentValue = "140",
    PlaceholderText = "<x> second(s)",
    RemoveTextAfterFocusLost = false,
    Flag = "EWinput",

    Callback = function(Text)
        local number = tonumber(Text)

        if number and number > 0 then
            _G.EWinput = number
            print("Essence's Wrath delay set to:", number)
        else
            warn("Invalid Essence's Wrath delay:", Text)
        end
    end,
})
-- Auto Essence's Wrath
AbilitiesTab:CreateToggle({
    Name = "Auto Use Essence's Wrath",
    CurrentValue = false,
    Flag = "AutoUseEW",

    Callback = function(Value)
        _G.AutoUseEW = Value

        if not Value then
            print("Auto Essence's Wrath disabled.")
            return
        end

        print("Auto Essence's Wrath enabled.")

        task.spawn(function()
            while _G.AutoUseEW do
                local Event = Functions:FindFirstChild("UsePerk")

                if Event then
                    local success, err = pcall(function()
                        Event:InvokeServer("Essence's Wrath")
                    end)

                    if success then
                        print("Essence's Wrath was used.")
                    else
                        warn("Essence's Wrath error:", err)
                    end
                else
                    warn("UsePerk RemoteFunction not found.")
                end

                task.wait(_G.EWinput or 140)
            end

            print("Auto Essence's Wrath loop stopped.")
        end)
    end,
})
-- Settings Tab
SettingsTab:CreateButton({
    Name = "Dex++",
    Callback = function()
        loadstring(game:HttpGet("https://github.com/AZYsGithub/DexPlusPlus/releases/latest/download/out.lua"))()
    end,
})
SettingsTab:CreateButton({
    Name = "Increase Size of Sell Button",
    Callback = function()
        local button = LPlayer.PlayerGui.MainGui.MainFrame:WaitForChild("SelectedFrame"):WaitForChild("SellFrame"):WaitForChild("ButtonHitbox")
        button.Size = UDim2.new(button.Size.X.Scale+1,
                                button.Size.X.Offset,
                                button.Size.Y.Scale,
                                button.Size.Y.Offset)
    end,
})
