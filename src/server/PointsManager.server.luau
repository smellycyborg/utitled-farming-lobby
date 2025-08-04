local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local TeleportService = game:GetService("TeleportService")

local Packages = ReplicatedStorage.Packages
local Classes = ReplicatedStorage.Classes
local Modules = ReplicatedStorage.Modules

local Points = require(Modules.Points)
local Data = require(Modules.Data)



Players.PlayerAdded:Connect(function(player: Player)
    task.defer(function()
        task.wait(1)

        if not player:HasAppearanceLoaded() then
            player.CharacterAppearanceLoaded:Wait()
        end

        -- Wait for TeleportData to be available (max 5 seconds)
        local timeout = 5
        local joinData
        local start = tick()

        repeat
            local data = player:GetJoinData()
            joinData = data and data.TeleportData
            if joinData then break end
            task.wait()
        until tick() - start > timeout

        print("JoinData:", player:GetJoinData())

        if joinData and joinData.points then
            -- Wait for the player's data to load (up to 5 seconds)
            local timeout = 5
            local start = tick()

            repeat
                task.wait()
            until Data.Get(player) or tick() - start > timeout

            local playerData = Data.Get(player)
            if playerData then
                local prevPoints, updatedPoints = Points.Add(player, joinData.points)

                -- Sync the updated points to the saved data
                Data.UpdateData(player, "Points", updatedPoints)

                warn(`✅ Updated points for {player.Name}: {prevPoints} → {updatedPoints}`)
            else
                warn(`❌ Data not ready for {player.Name}. Could not apply teleport points.`)
            end
        else
            warn(`⚠️ No teleport points for {player.Name}.`)
        end
    end)
end)

-- Data.PointsObserver:Connect(function(player, value)
--     Points.SetPoints(player, value)
-- end)

