local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Classes = ReplicatedStorage:WaitForChild("Classes")
local Config = ReplicatedStorage:WaitForChild("Config")
local Components = ReplicatedStorage:WaitForChild("Components")
local Modules = ReplicatedStorage:WaitForChild("Modules")
local Music = ReplicatedStorage:WaitForChild("Music")
local Emotes = ReplicatedStorage:WaitForChild("Emotes")

local AnimationClass = require(Classes:WaitForChild("AnimationClass"))
local EmoteIds = require(Config:WaitForChild("EmoteIds"))

local NOT_URL = false

local player = Players.LocalPlayer

local animations = {} 

for _, animation: Animation in Emotes:GetChildren() do
    if animation:IsA("Animation") then
        local id = animation.AnimationId
        animations[animation.Name] = AnimationClass.new(id, NOT_URL, 0, 1, 1)
    end
end


local function playAnimation(animationName: string, looped: boolean)
    local animation = animations[animationName]

    animation:play(looped)
end

local function characterAdded(character)
    for animationName, animationTrack in animations do
        task.spawn(function()
            animationTrack:setTrack(player, Enum.AnimationPriority.Action)
        end)
    end
end

if player.Character then
    characterAdded(player.Character)
else
    player.CharacterAdded:Wait()
    characterAdded(player.Character)
end