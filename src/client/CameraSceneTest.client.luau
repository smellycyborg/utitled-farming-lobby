if not game["Run Service"]:IsStudio() then return end

local AnimationClass = require(game.ReplicatedStorage:WaitForChild("Classes"):WaitForChild("AnimationClass"))

local player = game.Players.LocalPlayer

local character = player.Character or player.CharacterAdded:Wait()

if not character:FindFirstChild("Humanoid") then
	character:WaitForChild("Humanoid")
end

local CameraRig = game.ReplicatedStorage:WaitForChild("CameraRig")
CameraRig:PivotTo(character:FindFirstChild("HumanoidRootPart").CFrame:ToWorldSpace(CFrame.new(0, 5, 15)))
CameraRig.Parent = workspace

local cameraAnimation = AnimationClass.new("rbxassetid://81935086197086", false, 0, 1, 1)
local success = cameraAnimation:setTrack(CameraRig, Enum.AnimationPriority.Action)
if success then
    cameraAnimation:play(true)
end

warn("Camera Test : ", success)