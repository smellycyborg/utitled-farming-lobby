local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Config = ReplicatedStorage:WaitForChild("Config")
local Packages = ReplicatedStorage:WaitForChild("Packages")

local ShopItems = require(Config:WaitForChild("ShopItems"))
local TypedRemote = require(Packages:WaitForChild("typed-remote"))




local UpdatePlayerItems = TypedRemote.event("UpdatePlayerItems", ReplicatedStorage) :: TypedRemote.Event<{[string]: {[string]: boolean}}>
local UpdateEquipped = TypedRemote.event("UpdateEquipped", ReplicatedStorage) :: TypedRemote.Event<{[Player]: {[string]: boolean}}>
local EquipItem = TypedRemote.event("EquipItem", ReplicatedStorage) :: TypedRemote.Event<string>




local PlayerItems = {}




local EquippedPerPlayer = {}
local ItemsPerPlayer = {}



local function getItemInfoByName(itemName: string): {[string]: any}
    for categoryType, shopItems in ShopItems do
        if typeof(ShopItems[categoryType][itemName]) ~= "table" then
            continue
        end

        return ShopItems[categoryType][itemName]
    end
    return {}
end




function PlayerItems.AddItemByName(player: Player, itemName: string)
    local success, err = pcall(function(...)
        if not RunService:IsServer() then
            return false
        end

        if not player or not player:IsDescendantOf(game) then
            return false
        end

        local itemInfo = getItemInfoByName(itemName)
        if not next(itemInfo) then
            return false 
        end

        local categoryType: string = itemInfo.categoryType :: string
        if typeof(categoryType) ~= "string" then
            return false 
        end

        if not ItemsPerPlayer[player] then
            ItemsPerPlayer[player] = {}
        end
        
        if not ItemsPerPlayer[player][categoryType] then
            ItemsPerPlayer[player][categoryType] = {}
        end

        ItemsPerPlayer[player][categoryType][itemName] = true

        UpdatePlayerItems:FireClient(player, ItemsPerPlayer[player])

        return true
    end)

    if not success then
        warn(err)
    end
end

function PlayerItems.EquipItemByName(player: Player, itemName: string)
    local success, err = pcall(function(...)
        if not RunService:IsServer() then
            return false
        end

        if not player or not player:IsDescendantOf(game) then
            return false
        end

        local itemInfo = getItemInfoByName(itemName)
        if not next(itemInfo) then
            return false 
        end

        local categoryType: string = itemInfo.categoryType :: string
        if typeof(categoryType) ~= "string" then
            return false 
        end

        if not EquippedPerPlayer[player] then
            EquippedPerPlayer[player] = {}
        end

        EquippedPerPlayer[categoryType] = itemName

        UpdateEquipped:FireClient(player, EquippedPerPlayer[player])

        return true
    end)

    if not success then
        warn(err)
    end
end

function PlayerItems.GetEquipped(player: Player): {[string]: string}
    return EquippedPerPlayer[player]
end




PlayerItems.UpdatePlayerItems = UpdatePlayerItems
PlayerItems.UpdateEquipped = UpdateEquipped
PlayerItems.EquipItem = EquipItem

if RunService:IsServer() then
    EquipItem.OnServerEvent:Connect(function(player, itemName)
        PlayerItems.EquipItemByName(player, itemName)
    end)
end


return PlayerItems