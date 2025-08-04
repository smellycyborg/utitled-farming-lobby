local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local TeleportService = game:GetService("TeleportService")

local Packages = ReplicatedStorage.Packages
local Classes = ReplicatedStorage.Classes
local Modules = ReplicatedStorage.Modules
local Music = ReplicatedStorage.Music

local Lobby = require(Modules.Lobby)
local Points = require(Modules.Points)
local PlayerItems = require(Modules.PlayerItems)




local GAME_ID: number = 73172053579219




Players.PlayerRemoving:Connect(function(player: Player)
    Lobby.RemovePlayer(player)
end)

Lobby.InitLobbies(Workspace:WaitForChild("Lobbies"))
Lobby.Teleport:Connect(function(players, lobbyKey)
    local success, err = pcall(function()
        local teleportOptions = Instance.new("TeleportOptions")

        local randomSong = Music:GetChildren()[math.random(1, #Music:GetChildren())].Name

        local playersData: {[number]: {[string]: any}} = {}
        for _, player in players do
            playersData[player.UserId] = {
                points = Points.GetCurrencyByPlayer(player),
                equipped = PlayerItems.GetEquipped(player) or {
                    Boat = "Common", 
                    Emote = "Blazer"
                },
            }
        end

        teleportOptions:SetTeleportData({
            placeId = game.PlaceId,
            playersData = playersData,
            songName = randomSong,
            playerCount = #players,
        })

        local reservedServerCode = TeleportService:ReserveServer(GAME_ID)
        teleportOptions.ReservedServerAccessCode = reservedServerCode
        return TeleportService:TeleportAsync(GAME_ID, players, teleportOptions)
    end)

    if not success then
        warn(err)
    end

    if success or RunService:IsStudio() then
        Lobby.ClearTeleport(lobbyKey)
    end
end)

for _, model in workspace.Lobbies:GetChildren() do
    for _, part in model:GetDescendants() do
        -- part.Transparency = 1
        if part:IsA("BasePart") then
            part.CanCollide = false
        end
    end
end