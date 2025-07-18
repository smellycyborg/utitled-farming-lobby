local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")



local Packages = ReplicatedStorage:WaitForChild("Packages")

local TypedRemote = require(Packages:WaitForChild("typed-remote"))
local Signal = require(Packages:WaitForChild("signal"))

local AddPlayerToLobby = TypedRemote.event("AddPlayerToLobby", ReplicatedStorage) :: TypedRemote.Event<Player, string>
local RemovePlayerFromLobby = TypedRemote.event("RemovePlayerFromLobby", ReplicatedStorage) :: TypedRemote.Event<Player>
local UpdateLobbies = TypedRemote.event("UpdateLobbies", ReplicatedStorage) :: TypedRemote.Event<
{[string]: {[number]: boolean}}, {[string]: {[string]: number}}, {[string]: boolean}>

local TeleportLobby = Signal.new()



local MINIMUM_PLAYERS_TO_START: number = 2
local DEFAULT_LOBBY_TIME: number = 12




local Lobby = {}

local Lobbies: {[string]: {[number]: boolean}} = {}
local LobbiesTeleporting: {[string]: boolean} = {}
local LobbiesProcessing: {[string]: {[string]: number}} = {}
local PlayersProcessing: {[number]: boolean} = {}

local raycastParams: RaycastParams




local function getDictLength(dict)
    local count = 0
    for _ in pairs(dict) do
        count += 1
    end
    return count
end




function Lobby.InitLobbies(lobbies: Folder)
    if RunService:IsClient() then
        raycastParams = RaycastParams.new()
        raycastParams.FilterType = Enum.RaycastFilterType.Include
        raycastParams.FilterDescendantsInstances = {lobbies}
    end

    if RunService:IsStudio() then
        for _, lobbyModel in lobbies:GetChildren() do
            if not lobbyModel:IsA("Model") then
                continue
            end

            local uniqueKey = lobbyModel:GetAttribute("Key")
            if typeof(uniqueKey) ~= "string" then
                uniqueKey = HttpService:GenerateGUID()
                lobbyModel:SetAttribute("Key", uniqueKey)
            end

            Lobbies[uniqueKey] = {}
        end
    end

    RunService.PostSimulation:Connect(function(step: number)
        if RunService:IsClient() then
            local player = Players.LocalPlayer
            local character = player.Character
            if not character then
                return
            end

            local rootPart = character:FindFirstChild("HumanoidRootPart")
            if not rootPart then
                return
            end

            local raycastResult = Workspace:Raycast(rootPart.Position + Vector3.new(0, 10, 0), Vector3.new(0, -1, 0) * 100, raycastParams)
            if raycastResult 
            and raycastResult.Instance 
            and raycastResult.Instance:FindFirstAncestorOfClass("Model") then
                local lobbyKey: string?
                local success, result = pcall(function()
                    return raycastResult.Instance:FindFirstAncestorOfClass("Model"):GetAttribute("Key")
                end)

                if success and typeof(result) == "string" then
                    lobbyKey = result
                end

                if lobbyKey then
                    if not Lobbies[lobbyKey][player.UserId] then
                        AddPlayerToLobby:FireServer(lobbyKey)
                    end
                end
            else
                RemovePlayerFromLobby:FireServer()
            end
        elseif RunService:IsStudio() then
            for lobbyKey, data in LobbiesProcessing do
                if typeof(LobbiesProcessing[lobbyKey].timeElapsed) ~= "number" then
                    continue
                end

                if LobbiesTeleporting[lobbyKey] then
                    continue
                end

                LobbiesProcessing[lobbyKey].timeElapsed += step
                if LobbiesProcessing[lobbyKey].timeElapsed >= 1 then
                    LobbiesProcessing[lobbyKey].timeElapsed = 0

                    LobbiesProcessing[lobbyKey].timeLeft -= 1

                    Lobby.UpdateAllLobbies()
                end

                if LobbiesProcessing[lobbyKey].timeLeft <= 0 and not LobbiesTeleporting[lobbyKey] then
                    LobbiesTeleporting[lobbyKey] = true

                    local players = {}
                    for userId, _boolean in Lobbies[lobbyKey] do
                        local player = Players:GetPlayerByUserId(userId)
                        if typeof(player) ~= "Player" then
                            continue
                        end
                        table.insert(players, player)
                    end

                    Lobby.Teleport:Fire(players)

                    Lobby.UpdateAllLobbies()
                end
            end
        end
    end)
end

function Lobby.AddPlayer(player: Player, lobbyKey: string): boolean
    if not RunService:IsServer() then
        return false
    end

    local userId: number?
    local success, result = pcall(function()
        if not player or not player:IsDescendantOf(game) then
            return false
        end

        userId = player.UserId
        if typeof(userId) ~= "number" then
            return false
        end

        if PlayersProcessing[userId] then
            return false
        end

        PlayersProcessing[userId] = true

        local lobby = Lobbies[lobbyKey]
        if not lobby then
            return false
        end

        if lobby[userId] then
            return false
        end

        lobby[userId] = true

        Lobby.UpdateAllLobbies()

        return true
    end)

    if userId ~= nil then
        PlayersProcessing[userId] = false
    end

    if getDictLength(Lobbies[lobbyKey]) >= MINIMUM_PLAYERS_TO_START then
        Lobby.Start(lobbyKey)
    end

    return success and result == true
end

function Lobby.RemovePlayer(player: Player): boolean
    if not RunService:IsServer() then
        return false
    end

    local userId: number?
    local success, result = pcall(function()
        if not player or not player:IsDescendantOf(game) then
            return false
        end

        userId = player.UserId
        if typeof(userId) ~= "number" then
            return false
        end

        if PlayersProcessing[userId] then
            return false
        end

        PlayersProcessing[userId] = true

        local removedPlayer: boolean = false
        for lobbyKey, userIds in Lobbies do
            local lobby = Lobbies[lobbyKey]
            if not lobby then
                continue
            end

            if not lobby[userId] then
                continue
            end

            Lobbies[lobbyKey][userId] = nil
            removedPlayer = true

            Lobby.UpdateAllLobbies()
        end
        
        return removedPlayer
    end)

    if userId ~= nil then
        PlayersProcessing[userId] = false
    end

    return success and result == true
end

function Lobby.Start(lobbyKey: string)
    if not RunService:IsServer() then
        return
    end

    if not Lobbies[lobbyKey] then
        return
    end

    LobbiesProcessing[lobbyKey] = {
        timeStamp = os.clock(),
        timeElapsed = 0,
        timeLeft = DEFAULT_LOBBY_TIME,
    }

    Lobby.UpdateAllLobbies()
end

function Lobby.Clear(lobbyKey: string): boolean
    if not RunService:IsServer() then
        return false
    end

    if not Lobbies[lobbyKey] then
        return false
    end

    Lobbies[lobbyKey] = {}

    if LobbiesProcessing[lobbyKey] then
        LobbiesProcessing[lobbyKey] = nil
    end

    if LobbiesTeleporting[lobbyKey] then
        LobbiesTeleporting[lobbyKey] = nil
    end

    Lobby.UpdateAllLobbies()

    return true
end

function Lobby.UpdateAllLobbies()
    UpdateLobbies:FireAllClients(Lobby.GetAllLobbies())
    warn(Lobby.GetAllLobbies())
end

function Lobby.GetAllLobbies(): (
    {[string]: {[number]: boolean}},  -- Lobbies
    {[string]: {[string]: number}},   -- LobbiesProcessing
    {[string]: boolean}               -- LobbiesTeleporting
)
    return Lobbies, LobbiesProcessing, LobbiesTeleporting
end

Lobby.Teleport = Signal.new()

if RunService:IsClient() then
    Lobby.RemovePlayerFromLobby = RemovePlayerFromLobby
    Lobby.UpdateLobbies = UpdateLobbies
end

if RunService:IsServer() then
    AddPlayerToLobby.OnServerEvent:Connect(function(player: Player, lobbyKey: string)
        Lobby.AddPlayer(player, lobbyKey)
    end)
    RemovePlayerFromLobby.OnServerEvent:Connect(function(player: Player)
        Lobby.RemovePlayer(player)
    end)
end

return Lobby