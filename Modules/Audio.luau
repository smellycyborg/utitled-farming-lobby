local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Music = ReplicatedStorage:WaitForChild("Music")

local TypedRemote = require(Packages:WaitForChild("typed-remote"))
local Sift = require(Packages:WaitForChild("sift"))

local PlaySong = TypedRemote.event("PlaySong", ReplicatedStorage) :: TypedRemote.Event<string>


local Audio = {}

local PlayersMutedMusic: {Player} = {}

local CurrentSong: Sound? = nil
local TimePlaying: number = 0
local PlayingSong: boolean = true




local function _playSongForPlayer()
    for _, player in Players:GetPlayers() do
        task.spawn(function()
            if not Sift.Array.find(PlayersMutedMusic, player) then
                local songName = CurrentSong and CurrentSong.Name
                if songName then
                    PlaySong:FireClient(player, songName, TimePlaying)
                end
            end
        end)
    end
end

local function _setSong(name)
    local song = Music:FindFirstChild(name)
    if not song then
        error("That song does not exist.")
    end

    CurrentSong = song
    TimePlaying = 0
    PlayingSong = true

    _playSongForPlayer()
end

function Audio.InitClient()
    
end

function Audio.InitServer()
    if not RunService:IsServer() then
        return
    end

    local songs = {}
    for _, sound in Music:GetChildren() do
        table.insert(songs, sound.Name)
    end

    local function playerAdded(player)
        if CurrentSong then
            PlaySong:FireClient(player, CurrentSong.Name, TimePlaying)
        end
    end

    local function playerRemoving(player)
        local index = Sift.Array.find(PlayersMutedMusic, player)
        if index then
            PlayersMutedMusic = Sift.Array.removeIndex(PlayersMutedMusic, index)
        end
    end

    local function onHeartbeat(step)
        if not CurrentSong and next(songs) then
            _setSong(songs[math.random(1, #songs)])
        end

        if PlayingSong then
            TimePlaying += step

            local timeLength = CurrentSong and CurrentSong.TimeLength
            if timeLength then
                if TimePlaying >= timeLength then
                    TimePlaying = 0

                    CurrentSong = nil
                    PlayingSong = false
                end
            end
        end
    end

    for _, player in Players:GetPlayers() do
        task.spawn(playerAdded, player)
    end
    Players.PlayerAdded:Connect(playerAdded)
    Players.PlayerRemoving:Connect(playerRemoving)
    RunService.Heartbeat:Connect(onHeartbeat)
end

Audio.PlaySong = PlaySong

return Audio