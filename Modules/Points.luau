local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Packages = ReplicatedStorage:WaitForChild("Packages")

local TypedPromise = require(Packages:WaitForChild("typed-remote"))
local Signal = require(Packages:WaitForChild("signal"))

local UpdatePoints = TypedPromise.event("UpdatePoints", ReplicatedStorage) :: TypedPromise.Event<number, number>

local Points = {}
local PointsPerPlayer: {[Player]: number} = {}




function Points.Add(player: Player, amount: number): (number?, number?)
    if not RunService:IsServer() then
        return
    end

    local config = player:FindFirstChild("PointsConfig")
    if not config then
        config = Instance.new("Configuration")
        config.Name = "PointsConfig"
        config.Parent = player
    end

    local prevPoints: number, updatedPoints: number

    if not PointsPerPlayer[player] then
        PointsPerPlayer[player] = 0
    end

    prevPoints = PointsPerPlayer[player]

    PointsPerPlayer[player] += amount

    config:SetAttribute("Points", PointsPerPlayer[player])

    updatedPoints = PointsPerPlayer[player]

    UpdatePoints:FireClient(player, prevPoints, updatedPoints)

    if RunService:IsStudio() then
        -- print(`Points: {amount} added for {player}`)
    end

    return prevPoints, updatedPoints
end

function Points.SetPoints(player: Player, value: number)
    if not RunService:IsStudio() then
        return
    end

    PointsPerPlayer[player] = value
end

function Points.GetPointsByUserIds()
    local pointsPerUserId: {[number]: number} = {}
    for player: Player, points: number in PointsPerPlayer do
        pointsPerUserId[player.UserId] = points
    end
    return pointsPerUserId
end

function Points.Subtract(player: Player, amount: number)
    if not RunService:IsServer() then
        return
    end

    local prevPoints = PointsPerPlayer[player]

    PointsPerPlayer[player] -= amount

    UpdatePoints:FireClient(player, prevPoints, PointsPerPlayer[player])
end

function Points.GetCurrencyByPlayer(player: Player)
    return PointsPerPlayer[player]
end

Points.UpdateData = Signal.new()




Points.ClientObserver = UpdatePoints




return Points