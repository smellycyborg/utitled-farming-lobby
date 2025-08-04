local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local MarketplaceService = game:GetService("MarketplaceService")
local DataStoreService = game:GetService("DataStoreService")

local Packages = ReplicatedStorage:WaitForChild("Packages")

local TypedRemote = require(Packages:WaitForChild("typed-remote"))
local Signal = require(Packages:WaitForChild("signal"))

local PurchaseItem = TypedRemote.event("PurchaseItem", ReplicatedStorage) :: TypedRemote.Event<string, string>



local Shop = {}
local productFunctions: {[number]: () -> ()} = {}


function Shop.InitClient()
    
end

function Shop.InitServer()
    if not RunService:IsServer() then
        return
    end

    local purchaseHistoryStore = DataStoreService:GetDataStore("PurchaseHistory")

    productFunctions[1] = function(_receipt, player)

    end

    local function processReceipt(receiptInfo)
        local playerProductKey = receiptInfo.PurchaseId
        local purchased = false
        local success, result, errorMessage
    
        success, errorMessage = pcall(function()
            purchased = purchaseHistoryStore:GetAsync(playerProductKey)
        end)
    
        if success and purchased then
            return Enum.ProductPurchaseDecision.PurchaseGranted
        elseif not success then
            error("Data store error:" .. errorMessage)
        end
    
        local purchaseSuccess, isPurchaseRecorded = pcall(function()
            return purchaseHistoryStore:UpdateAsync(playerProductKey, function(alreadyPurchased)
                if alreadyPurchased then
                    return true
                end
    
                local player = Players:GetPlayerByUserId(receiptInfo.PlayerId)
                if not player then
                    return nil
                end
    
                local handler = productFunctions[receiptInfo.ProductId]
                local isSuccess, isResult = pcall(handler, receiptInfo, player)
          
                if not isSuccess or not isResult then
                    error("Failed to process a product purchase for ProductId: " .. tostring(receiptInfo.ProductId) .. " Player: " .. tostring(player) .. " Error: " .. tostring(isResult))
                    return nil
                end
    
                return true
            end)
        end)
    
        if not purchaseSuccess then
            error("Failed to process receipt due to data store error.")
            return Enum.ProductPurchaseDecision.NotProcessedYet
        elseif isPurchaseRecorded == nil then
            return Enum.ProductPurchaseDecision.NotProcessedYet
        else
            return Enum.ProductPurchaseDecision.PurchaseGranted
        end
    end

    for _, player: Player in Players:GetPlayers() do
        task.spawn(function()
            local success, result = pcall(function()
                return MarketplaceService:UserOwnsGamePassAsync(player.UserId, 1)
            end)
        end)
    end
    Players.PlayerAdded:Connect(function(player: Player)
        local success, result = pcall(function()
            return MarketplaceService:UserOwnsGamePassAsync(player.UserId, 1)
        end)
    end)
    Players.PlayerRemoving:Connect(function(player: Player)  
    
    end)
    MarketplaceService.ProcessReceipt = processReceipt
end

Shop.PurchaseItem = PurchaseItem




return Shop