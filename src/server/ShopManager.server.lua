local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local TeleportService = game:GetService("TeleportService")

local Packages = ReplicatedStorage.Packages
local Classes = ReplicatedStorage.Classes
local Config = ReplicatedStorage.Config
local Modules = ReplicatedStorage.Modules

local Shop = require(Modules.Shop)
local Currency = require(Modules.Currency)
local Points = require(Modules.Points)
local PlayerItems = require(Modules.PlayerItems)
local ShopItems = require(Config.ShopItems)




Shop.InitServer()
Shop.PurchaseItem.OnServerEvent:Connect(function(player: Player, itemName: string)
    if not player or not player:IsDescendantOf(game) then
        return
    end

    if typeof(itemName) ~= "string" then
        return
    end

    local itemInfo = ShopItems[itemName] 
    if typeof(itemInfo) ~= "table" then
        return
    end

    local itemCost = itemInfo.cost
    if typeof(itemCost) ~= "number" then
        error(`Invalid itemCost [expected number got {itemCost}]`)
    end

    local playerCurrency = Points.GetCurrencyByPlayer(player)
    if typeof(playerCurrency) ~= "number" then
        return
    end

    if playerCurrency >= itemCost then
        local success = PlayerItems.AddItemByName(player, itemName)
        if success then
            Points.Subtract(player, itemCost)
        end
    end
end)

for _, player in Players:GetPlayers() do
    player.CharacterAdded:Connect(function(character: Model) 
        character.Archivable = true
    end)
end
Players.PlayerAdded:Connect(function(player: Player)
    player.CharacterAdded:Connect(function(character: Model) 
        character.Archivable = true
    end)
end)
