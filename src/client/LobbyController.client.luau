local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Classes = ReplicatedStorage:WaitForChild("Classes")
local Components = ReplicatedStorage:WaitForChild("Components")
local Modules = ReplicatedStorage:WaitForChild("Modules")

local React = require(Packages:WaitForChild("react"))
local ReactRoblox = require(Packages:WaitForChild("react-roblox"))
local ReactSpring = require(Packages:WaitForChild("react-spring"))
local Lobby = require(Modules:WaitForChild("Lobby"))
local LobbyInfoComponent = require(Components:WaitForChild("LobbyInfoComponent"))

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local LobbiesFolder: Folder = Workspace:WaitForChild("Lobbies") :: Folder




local Lobbies: {[string]: {[number]: boolean}} = {}
local LobbiesTeleporting: {[string]: boolean} = {}
local LobbiesProcessing: {[string]: {[string]: number}} = {}




local ScreenGui: ScreenGui = Instance.new("ScreenGui", playerGui) :: ScreenGui
ScreenGui.Name = "Lobbies"
ScreenGui.ResetOnSpawn = false




local function lobbyComponent(props)
    local lobbyInfoComponents = {}
    for _, model in LobbiesFolder:GetChildren() do
        local lobbyKey: string, maxCount: number
        local success, result = pcall(function(...)  
            return model:GetAttribute("Key")
        end)

        if success then
            lobbyKey = result
            maxCount = model:GetAttribute("MaxCount")
        else
            continue
        end

        if typeof(lobbyKey) ~= "string" then
            continue
        end

        local lobby: {} = props.lobbies[lobbyKey] :: {}
        if typeof(lobby) ~= "table" then
            continue
        end

        local timeLeft: number
        local lobbyProcessing: {[string]: number} = props.lobbiesProcessing[lobbyKey]
        if typeof(lobbyProcessing) ~= "table" then
            timeLeft = 0
        else 
            timeLeft = lobbyProcessing.timeLeft
        end

        local lobbyInfoPart: BasePart = model:FindFirstChild("LobbyInfoPart")
        if lobbyInfoPart ~= nil and not lobbyInfoPart:IsA("BasePart") then
            continue
        end

        lobbyInfoComponents[#lobbyInfoComponents+1] = React.createElement(LobbyInfoComponent, {
            adornee = lobbyInfoPart,
            lobby = lobby,
            timeLeft = timeLeft or 0,
            maxCount = maxCount,
        })
    end

    return React.createElement("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
    }, lobbyInfoComponents)
end

local root = ReactRoblox.createRoot(ScreenGui)

function updateRoot(lobbies: {[string]: {[number]: boolean}},
    lobbiesProcessing: {[string]: {[string]: number}}, 
    lobbiesTeleporting: {[string]: boolean})

    root:render(React.createElement(lobbyComponent, {
        lobbies = lobbies,
        lobbiesProcessing = lobbiesProcessing,
        lobbiesTeleporting = lobbiesTeleporting,
    }))
end
updateRoot(Lobbies, LobbiesProcessing, LobbiesTeleporting)

Lobby.InitLobbies(workspace:WaitForChild("Lobbies"))
Lobby.UpdateLobbies.OnClientEvent:Connect(function(lobbies, lobbiesProcessing, lobbiesTeleporting)
    Lobbies = lobbies
    LobbiesProcessing = lobbiesProcessing
    LobbiesTeleporting = lobbiesTeleporting

    updateRoot(Lobbies, LobbiesProcessing, LobbiesTeleporting)
end)

LobbiesFolder.ChildAdded:Connect(function(lobbyModel)
    updateRoot(Lobbies, LobbiesProcessing, LobbiesTeleporting)

    lobbyModel:GetAttributeChangedSignal("Key"):Connect(function(...: any) 
        updateRoot(Lobbies, LobbiesProcessing, LobbiesTeleporting)
    end)
end)
