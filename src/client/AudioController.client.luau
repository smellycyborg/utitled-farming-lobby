local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Classes = ReplicatedStorage:WaitForChild("Classes")
local Components = ReplicatedStorage:WaitForChild("Components")
local Modules = ReplicatedStorage:WaitForChild("Modules")
local Music = ReplicatedStorage:WaitForChild("Music")

local Audio = require(Modules:WaitForChild("Audio"))




Audio.PlaySong.OnClientEvent:Connect(function(songName, timeLength)
    local foundSong = ReplicatedStorage:FindFirstChild("Song")
    if foundSong then
        foundSong:Destroy()
    end

    local songClone = Music:FindFirstChild(songName):Clone()
    songClone.Name = "Song"
    songClone.Volume = 0.4

    if timeLength then
        songClone.TimePosition = timeLength
    end
    
    songClone.Parent = ReplicatedStorage

    songClone:Play()
end)