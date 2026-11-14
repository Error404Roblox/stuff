if game.PlaceId ~= 86635275427451 then return end

-- Rayfield UI Setup (Moved to top so windows/tabs exist before listeners register)
local Rayfield = loadstring(game:HttpGet("https://sirius.menu/gen2"))()

local Window = Rayfield:CreateWindow({
    name = "Codename: Script",
    subtitle = "by Anon",
    sidebarLayout = true,
    theme = "cobalt"
    --ConfigurationSaving = { Enabled = true }
})

-- Content itself; Announcement tab
local AnnouncementsTab = Window:CreateTab({name = "Announcements", icon = 4483362458})
AnnouncementsTab:CreateSection({name = "Project Information", icon = 4483362458})
--[[AnnouncementsTab:CreateParagraph({
    Title = "General Information",
    Content = "First time doing it..."
})]]--

-- Reference to the folders
local PlayersFolder = workspace:WaitForChild("Players")
local KillerFolder = Players:WaitForChild("Killers")
local SurvivorFolder = Players:WaitForChild("Survivors")
local SpectatingFolder = Players:WaitForChild("Spectating")

-- Outside reference values
local speedMulti = 1

-- Outside codes
local function SetDirectionalMovement(folder, playerName, value)
    for _, character in ipairs(folder:GetChildren()) do
        if character:GetAttribute("Username") == playerName then

            local speedMultipliers = character:FindFirstChild("SpeedMultipliers")

            if speedMultipliers then
                local directionalMovement = speedMultipliers:FindFirstChild("DirectionalMovement")

                if directionalMovement then
                    directionalMovement.Value = value
                end
            end

        end
    end
end
-- Get the player's character model
local function GetPlayerModel(folder, playerName, isSpectating)
    if isSpectating then
        return folder:FindFirstChild(playerName)
    end

    for _, character in ipairs(folder:GetChildren()) do
        if character:GetAttribute("Username") == playerName then
            return character
        end
    end

    return nil
end

-- Enforce SpeedStatus
local function EnforceSpeedStatus(character, multiplier)
    if not character then return end

    local speedMultipliers = character:FindFirstChild("SpeedMultipliers")
    if not speedMultipliers then return end

    local speedStatus = nil

    -- Find existing SpeedStatus values and remove duplicates
    --[[for _, object in ipairs(speedMultipliers:GetChildren()) do
        if object.Name == "SpeedStatus" and object:IsA("NumberValue") then
            if not speedStatus then
                speedStatus = object
            else
                object:Destroy()
            end
        end
    end]]--

    -- Create SpeedStatus if it doesn't exist
    if not speedStatus then
        speedStatus = Instance.new("NumberValue")
        speedStatus.Name = "SpeedStatus"
        speedStatus.Parent = speedMultipliers
    end

    -- Enforce local multiplier
    if speedStatus.Value ~= multiplier then
        speedStatus.Value = multiplier
    end
end
-- Apply multiplier to all possible player locations
local function ApplySpeedMultiplier(playerName, multiplier)
    local spectatingCharacter = GetPlayerModel(SpectatingFolder, playerName, true)
    local survivorCharacter = GetPlayerModel(SurvivorFolder, playerName, false)
    local killerCharacter = GetPlayerModel(KillerFolder, playerName, false)

    EnforceSpeedStatus(spectatingCharacter, multiplier)
    EnforceSpeedStatus(survivorCharacter, multiplier)
    EnforceSpeedStatus(killerCharacter, multiplier)
end

local MainTab=Window:CreateTab("Main", 4483362458)
MainTab:CreateSection("Speed")
local nullDMdependency = MainTab:CreateToggle({
    name = "Null Directional Movement",
    flag = "NullDirectionalMovement",
    description = "Disables directional movement dependency.",
    value = true,
    callback = function(value)
        print("Null Directional Movement: ", value)
        _G.NDM = value
        if _G.NDM then
            local playerName = game.Players.LocalPlayer.Name
            task.spawn(function()
                while _G.NDM do
                    if SpectatingFolder:FindFirstChild(playerName) then
                        local player = SpectatingFolder:FindFirstChild(playerName)
                        if player and player:FindFirstChild("SpeedMultipliers") then
                            local speedMultipliers = player.SpeedMultipliers
                            if speedMultipliers:FindFirstChild("DirectionalMovement") then
                                speedMultipliers.DirectionalMovement.Value = 1
                            end
                        end
                    end
                    SetDirectionalMovement(SurvivorFolder, playerName, 1)
                    SetDirectionalMovement(KillerFolder, playerName, 1)
                task.wait(0.1)
                end
            end)
        end
    end,
})
local speedMultiAdjust = MainTab:CreateInput({
    name = "SpeedMulti Value",
    numeric = true,
    value = "1",
    placeholder = "Enter a number",
    callback = function(text)
        --print("Committed:", text)
        local newValue = tonumber(text)

        if newValue and newValue > 0 then
            speedMulti = newValue
            print("Speed multiplier set to:", speedMulti)
        else
            print("Invalid speed multiplier!")
        end
    end,
})
local speedMultiToggle = MainTab:CreateToggle({
    name = "Speed Multiplier",
    flag = "SpeedMulti",
    description = "Uses SpeedMulti Value as its dependent factor for increased speed.",
    value = false,
    callback = function(value)
        print("SpeedMulti:", value)
        _G.SpeedMultiEnabled = value

        if value then
            task.spawn(function()
                local playerName = game.Players.LocalPlayer.Name
                while _G.SpeedMultiEnabled do
                    ApplySpeedMultiplier(playerName, speedMulti)
                task.wait(0.1)
                end
            end)
        end
    end,
})

speedMultiToggle:Set(false)
nullDMdependency:Set(false)

--[[
SpeedStatus in SpeedMultipliers - DONE(?)
ResistanceStatus in ResistanceMultipliers
Stunned in SpeedMultipliers
SlowedStatus in SpeedMultipliers
DirectionalMovement in SpeedMultipliers - DONE(?)
]]--
