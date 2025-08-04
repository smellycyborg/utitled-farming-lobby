local HttpService = game:GetService("HttpService")
local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TouchInputService = game:GetService("TouchInputService")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Classes = ReplicatedStorage:WaitForChild("Classes")
local Components = ReplicatedStorage:WaitForChild("Components")
local Config = ReplicatedStorage:WaitForChild("Config")
local Modules = ReplicatedStorage:WaitForChild("Modules")
local Boats = ReplicatedStorage:WaitForChild("Boats")
local Auras = ReplicatedStorage:WaitForChild("Auras")

local React = require(Packages:WaitForChild("react"))
local ReactRoblox = require(Packages:WaitForChild("react-roblox"))
local ReactSpring = require(Packages:WaitForChild("react-spring"))
local Shop = require(Modules:WaitForChild("Shop"))
local PlayerItems = require(Modules:WaitForChild("PlayerItems"))
local AnimationModule = require(Modules:WaitForChild("Animation"))
local SetWeldAura = require(Modules:WaitForChild("SetWeldAura"))
local GamepassIds = require(Config:WaitForChild("GamepassIds"))
local BoatsConfig = require(Config:WaitForChild("Boats"))
local EmotesConfig = require(Config:WaitForChild("Emotes"))
local ShopItems = require(Config:WaitForChild("ShopItems"))
local WorldItemComponent = require(Components:WaitForChild("WorldItemComponent"))
local ShopComponent = require(Components:WaitForChild("ShopComponent"))
local BottomBar = require(Components:WaitForChild("BottomBar"))




local BOAT_SELECTED: string = "FlowerPower"
local EMOTE_SELECTED: string = "Reaper"

local MIN_PITCH = -math.rad(90)
local MAX_PITCH = math.rad(90)
local ROTATION_SENSITIVITY = 0.005
local JOYSTICK_SENSITIVITY = 0.03



local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local WorldShopItems: Folder = Workspace:WaitForChild("WorldShopItems")

local CurrentScreen: string = "None"
local cloneKey: string = ""
 
local playerCharacterClone: Model? = nil :: Model?



local BoatClones = Instance.new("Folder", ReplicatedStorage)
BoatClones.Name = "BoatClones"


local PlayersItems = {}
local Equipped = {}

local dragging = false
local lastInputPosition: Vector2?
local yaw = 0
local pitch = 0




local ScreenGui: ScreenGui = Instance.new("ScreenGui", playerGui) :: ScreenGui
ScreenGui.Name = "Shop"
ScreenGui.ResetOnSpawn = false




local function setAllPlayersTransparency(transparency: number)
	for _, player in pairs(Players:GetPlayers()) do
		local character = player.Character
		if not character then
			continue
		end

		for _, descendant in ipairs(character:GetDescendants()) do
			if descendant:IsA("BasePart") and descendant.Name ~= "HumanoidRootPart" then
				descendant.Transparency = transparency
			elseif descendant:IsA("Decal") then
				descendant.Transparency = transparency
			end
		end
	end
end





local function shopComponent(props)
    local currentItemsType, setCurrentCustom = React.useState("Emotes")

    local boatSelected, setBoatSelected = React.useState(BOAT_SELECTED)
    local emoteSelected, setEmoteSelected = React.useState(EMOTE_SELECTED)

    local function renderBoatSelected(boatName: string)
        setBoatSelected(boatName)
        for _, model in workspace:GetChildren() do
            if model:GetAttribute("Boat") == true then
                model.Parent = ReplicatedStorage.DisplayModels
            end
        end
        local boatClone = ReplicatedStorage.DisplayModels:FindFirstChild(boatName)
        if boatClone then
            boatClone:PivotTo(Workspace.BoatsModelPart.CFrame)
            boatClone.Parent = workspace
        end
    end

    local function purchaseItem(itemName: string)
        Shop.PurchaseItem:FireServer(itemName)
    end

    local function categoryCallback(categoryName: string)
        if categoryName ~= "Emotes" then
            for _, model in Workspace.WorldShopItems.EmoteCharacters:GetChildren() do
                for _, part in model:GetDescendants() do
                    if part:IsA("BasePart") and not string.find(part.Name, "Prompt") and part.Name ~= "HumanoidRootPart" or part:IsA("Decal") then
                        part.Transparency = 0
                    end
                end
            end
        end

        if categoryName ~= "Boats" then
            for _, model in workspace:GetChildren() do
                if model:GetAttribute("Boat") == true then
                    model.Parent = ReplicatedStorage.DisplayModels
                end
            end
            
            for _, model in Workspace.WorldShopItems.BoatModels:GetChildren() do
                for _, part in model:GetDescendants() do
                    if part:IsA("BasePart") and not string.find(part.Name, "Prompt") then
                        part.Transparency = 0
                    end
                end
            end
        else
            local boatClone = ReplicatedStorage.DisplayModels:FindFirstChild(boatSelected)
            if boatClone then
                boatClone:PivotTo(Workspace.BoatsModelPart.CFrame)
                boatClone.Parent = workspace
            end
        end

        if categoryName == "Emotes" then
            setAllPlayersTransparency(1)
            for _, model in Workspace.WorldShopItems.EmoteCharacters:GetChildren() do
                for _, part in model:GetDescendants() do
                    if part:IsA("BasePart") and not string.find(part.Name, "Prompt") or part:IsA("Decal") then
                        part.Transparency = 1
                    end
                end
            end
            Workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable
            Workspace.CurrentCamera.CFrame = Workspace.EmotesCameraPart.CFrame

            if playerCharacterClone then
                playerCharacterClone:PivotTo(Workspace.EmotesModelPart.CFrame)
                playerCharacterClone.Parent = workspace
            end
        elseif categoryName == "Boats" then
            setAllPlayersTransparency(1)
            for _, model in Workspace.WorldShopItems.BoatModels:GetChildren() do
                for _, part in model:GetDescendants() do
                    if part:IsA("BasePart") and not string.find(part.Name, "Prompt") then
                        part.Transparency = 1
                    end
                end
            end
            Workspace.CurrentCamera.CameraType = Enum.CameraType.Scriptable
            Workspace.CurrentCamera.CFrame = Workspace.BoatsCameraPart.CFrame
        else
            setAllPlayersTransparency(0)
            Workspace.CurrentCamera.CameraType = Enum.CameraType.Custom
            Workspace.CurrentCamera.CameraSubject = player.Character or player.CharacterAdded:Wait()

            if playerCharacterClone and playerCharacterClone.Parent ~= ReplicatedStorage then
                playerCharacterClone.Parent = ReplicatedStorage
            end

            -- Todo parent boat to replicated
        end

        CurrentScreen = categoryName
        updateRoot(CurrentScreen, Equipped, PlayersItems)
    end

    local function customCallback(name: string)
        setCurrentCustom(name)
    end

    local function equipButtonActivated(name: string)
        PlayerItems.EquipItem:FireServer(name)
    end

    local function emotesCallback(emoteName: string)
        AnimationModule.PlayAnimation:Fire(emoteName, cloneKey)
        setEmoteSelected(emoteName)
    end

    local function moveCharacter()
        if player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
            player.Character:FindFirstChild("HumanoidRootPart"):PivotTo(workspace.LobbyPart.CFrame)
        end
    end

    local worldItemComponents = {}
    for _, part in WorldShopItems:GetChildren() do
        local itemName: string = part.Name :: string
        local itemInfo = ShopItems[itemName]
        if typeof(itemInfo) ~= "table" then
            continue
        end

        local categoryType = itemInfo.categoryType
        if typeof(categoryType) ~= "string" then
            continue
        end

        local callback = function(name: string)
            
        end

        worldItemComponents[#worldItemComponents+1] = React.createElement(WorldItemComponent, {
            adornee = part,
            itemName = itemName,
            callback = callback,
        })
    end

    return React.createElement("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Active = false,
        Selectable = false,
    }, {
        Shop = React.createElement(ShopComponent, {
            categoryCallback = categoryCallback,
            emotesCallback = emotesCallback,
            customCallback = customCallback,
            purchaseItem = purchaseItem,
            renderBoatSelected = renderBoatSelected,
            setEmoteSelected = setEmoteSelected,
            equipButtonActivated = equipButtonActivated,
            boatSelected = boatSelected,
            emoteSelected = emoteSelected,
            currentScreen = props.currentScreen,
            currentItemsType = currentItemsType,
            playerItems = props.playerItems,
            equipped = props.equipped,
        }),

        BottomBar = React.createElement(BottomBar, {
            categoryCallback = categoryCallback,
            currentScreen = props.currentScreen,
            moveCharacter = moveCharacter,
        }),
    }, worldItemComponents)
end



local root = ReactRoblox.createRoot(ScreenGui)

function updateRoot(currentScreen: string, equipped: {[string]: string}, playerItems: {[string]: {[string]: boolean}})

    root:render(React.createElement(shopComponent, {
        currentScreen = currentScreen,
        equipped = equipped,
        playerItems = playerItems,
    }))
end
updateRoot(CurrentScreen, Equipped, PlayersItems)




Shop.InitClient()

PlayerItems.UpdateEquipped.OnClientEvent:Connect(function(equipped)
    Equipped = equipped
    updateRoot(CurrentScreen, Equipped, PlayersItems)
end)

PlayerItems.UpdatePlayerItems.OnClientEvent:Connect(function(playerItems)
    PlayerItems = playerItems
    updateRoot(CurrentScreen, Equipped, PlayersItems)
end)

task.spawn(function()
    local aurasSpawned = {}
    for _, model: Model in ReplicatedStorage:WaitForChild("DisplayModels"):GetChildren() do
        model:SetAttribute("Boat", true )
    end
    for _, model: Model in Boats:GetChildren() do
        local clone = model:Clone()
        clone:SetAttribute("Boat", true)

        if model:GetAttribute("TierTwo") == true then
            clone:ScaleTo(0.5)
        end

        clone.Parent = BoatClones
    end

    for _, model in Workspace:WaitForChild("WorldShopItems"):WaitForChild("EmoteCharacters"):GetChildren() do
        if not ShopItems[model.Name] then
            continue
        end

        model:WaitForChild("Head")

        local auraType = model:GetAttribute("Aura")

        local aura = Auras:WaitForChild(auraType)
        if not aura:FindFirstChild("Head") then
            aura:WaitForChild("Head")
        end 

        if not aura then
            error("Shouldn't be no aura")
        end

        SetWeldAura(model, aura:Clone())

        local key = HttpService:GenerateGUID() 
        model:SetAttribute("Key", key)

        AnimationModule.LoadCharacter(model, key)
        AnimationModule.PlayAnimation:Fire(model.Name, key)

        local part = Instance.new("Part")
        part.Name = model.Name .. "PromptHolder"
        part.Anchored = true
        part.Transparency = 1
        part.Position = model:GetBoundingBox().Position
        part.Parent = model

        local prompt = Instance.new("ProximityPrompt")
        prompt.Name = model.Name .. "Prompt"
        prompt.RequiresLineOfSight = false
        prompt.ActionText = "Buy " .. utf8.char(0xE002) .. ShopItems[model.Name].robuxPrice
        prompt.ObjectText = EmotesConfig[model.Name].displayName

        prompt.Triggered:Connect(function(_a0: Player)
            MarketplaceService:PromptGamePassPurchase(player, GamepassIds[model.Name])
        end)

        prompt.Parent = part
    end
end)



playerCharacterClone = ReplicatedStorage:WaitForChild("Characters"):WaitForChild("Reaper"):Clone()
if playerCharacterClone then
    local rootPart = playerCharacterClone:FindFirstChild("HumanoidRootPart")
    if not rootPart then
        return
    end

    for _, part in playerCharacterClone:GetDescendants() do
        if part:IsA("BasePart") then
            part.CanCollide = false
            part.Massless = true
        end
    end

    rootPart.Anchored = true

    cloneKey = HttpService:GenerateGUID() 
    playerCharacterClone:SetAttribute("Key", cloneKey)
    playerCharacterClone.Parent = ReplicatedStorage

    AnimationModule.LoadCharacter(playerCharacterClone, cloneKey)
    AnimationModule.PlayAnimation:Fire(EMOTE_SELECTED, cloneKey)
end

for _, model in Workspace:WaitForChild("WorldShopItems")
:WaitForChild("BoatModels")
:GetChildren() do
    local part = Instance.new("Part")
    part.Name = model.Name .. "PromptHolder"
    part.Anchored = true
    part.Transparency = 1
    part.Position = model:GetBoundingBox().Position
    part.Parent = model

    local prompt = Instance.new("ProximityPrompt")
    prompt.Name = model.Name .. "Prompt"
    prompt.RequiresLineOfSight = false
    prompt.ActionText = "Buy " .. utf8.char(0xE002) .. ShopItems[model.Name].robuxPrice
    prompt.ObjectText = BoatsConfig[model.Name].displayName

    prompt.Triggered:Connect(function(_a0: Player)
        MarketplaceService:PromptGamePassPurchase(player, GamepassIds[model.Name])
    end)

    prompt.Parent = part
end



UserInputService.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton2 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		lastInputPosition = input.Position
	end
end)

UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton2 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = false
		lastInputPosition = nil
	end
end)

UserInputService.InputChanged:Connect(function(input)
	if dragging then
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			if lastInputPosition then
				local delta = input.Position - lastInputPosition
				yaw -= delta.X * ROTATION_SENSITIVITY
				pitch = math.clamp(pitch - delta.Y * ROTATION_SENSITIVITY, MIN_PITCH, MAX_PITCH)
			end
			lastInputPosition = input.Position
		end
	end

	if input.UserInputType == Enum.UserInputType.Gamepad1 and input.KeyCode == Enum.KeyCode.Thumbstick2 then
		local delta = input.Position
		yaw -= delta.X * JOYSTICK_SENSITIVITY
		pitch = math.clamp(pitch - delta.Y * JOYSTICK_SENSITIVITY, MIN_PITCH, MAX_PITCH)
	end
end)

RunService.RenderStepped:Connect(function()
    if CurrentScreen ~= "Boats" then
        return
    end

    for _, model in workspace:GetChildren() do
        if model:GetAttribute("Boat") == true then
            local position = model:GetBoundingBox().Position
            model:PivotTo(CFrame.new(position) * CFrame.Angles(0, -yaw, 0) * CFrame.Angles(-pitch, 0, 0))
        end
    end
end)

