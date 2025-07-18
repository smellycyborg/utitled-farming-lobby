local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Classes = ReplicatedStorage:WaitForChild("Classes")
local Components = ReplicatedStorage:WaitForChild("Components")

local TypedRemote = require(Packages:WaitForChild("typed-remote"))
local React = require(Packages:WaitForChild("react"))
local ReactRoblox = require(Packages:WaitForChild("react-roblox"))
local ReactSpring = require(Packages:WaitForChild("react-spring"))
local Lobby = require(Classes:WaitForChild("Lobby"))

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")




local FONT_ID: number = 12187368625




local Lobbies: {[string]: {[number]: boolean}} = {}
local LobbiesTeleporting: {[string]: boolean} = {}
local LobbiesProcessing: {[string]: {[string]: number}} = {}




local ScreenGui: ScreenGui = Instance.new("ScreenGui", playerGui) :: ScreenGui
ScreenGui.Name = "Countdown"
ScreenGui.ResetOnSpawn = false

local Font = Font.fromId(FONT_ID, Enum.FontWeight.Bold, Enum.FontStyle.Italic)




local function lobbyComponent(props)
    return React.createElement("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
    }, {
        
    })
end

local root = ReactRoblox.createRoot(ScreenGui)

local function updateRoot(lobbies: {[string]: {[number]: boolean}},
    lobbiesProcessing: {[string]: {[string]: number}}, 
    lobbiesTeleporting: {[string]: boolean})
    root:render(React.createElement(lobbyComponent, {
        
    }))
end
updateRoot(Lobbies, LobbiesProcessing, LobbiesTeleporting)

Lobby.InitLobbies(workspace:WaitForChild("Lobbies"))
Lobby.UpdateLobbies.OnClientEvent:Connect(function(lobbies, lobbiesProcessing, lobbiesTeleporting)
    Lobbies = lobbies
    LobbiesProcessing = lobbiesProcessing
    LobbiesTeleporting = lobbiesTeleporting
end)
