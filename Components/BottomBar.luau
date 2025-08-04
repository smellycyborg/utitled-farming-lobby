local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Components = ReplicatedStorage:WaitForChild("Components")

local React = require(Packages:WaitForChild("react"))
local ReactRoblox = require(Packages:WaitForChild("react-roblox"))
local ReactSpring = require(Packages:WaitForChild("react-spring"))
local GridButton = require(Components:WaitForChild("GridButtonComponent"))

local navigationButtons = {
    [2] = "Shop", 
    -- [3] = "Settings", 
    [1] = "Custom",
}

local FONT_ID: number = 12187368625




local Font: Font = Font.fromId(FONT_ID, Enum.FontWeight.Bold, Enum.FontStyle.Italic) :: Font


return function(props)
    local navButtons = {}
    for index, name in navigationButtons do
        navButtons[#navButtons+1] = React.createElement(GridButton, {
            buttonName = name,
            layoutOrder = index,
            callback = props.categoryCallback,
        })
    end

    return React.createElement("Frame", {
        Visible = props.currentScreen == "None",

        Size = UDim2.fromScale(1, 0.25),
        Position = UDim2.fromScale(0.5, 0.75),
        AnchorPoint = Vector2.new(0.5, 0),
        BackgroundTransparency = 1,
    }, {
        UIListLayout = React.createElement("UIListLayout", {
            FillDirection = Enum.FillDirection.Vertical,
            VerticalAlignment = Enum.VerticalAlignment.Top,
            HorizontalAlignment = Enum.HorizontalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0.1, 0),
        }),

        PlayHolder = React.createElement("Frame", {
            LayoutOrder = 1,
            Size = UDim2.fromScale(0.1, 0.3),
            BackgroundTransparency = 0,
            BackgroundColor3 = Color3.fromRGB(13, 190, 66),
        }, {
            UICorner = React.createElement("UICorner", {
                CornerRadius = UDim.new(0.15, 0),
            }),

            PurchaseLabel = React.createElement("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(0.9, 0.9),
                Text = "Play",
                TextScaled = true,
                TextColor3 =Color3.fromRGB(255, 255, 255),
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5),
                FontFace = Font,
            }),

            PurchaseButton = React.createElement("ImageButton", {
                Size = UDim2.fromScale(1, 1),
                BackgroundTransparency = 1,

                [React.Event.Activated] = function()
                    props.moveCharacter()
                end,
            })
        }),

        NavHolder = React.createElement("Frame", {
            LayoutOrder = 2,
            Size = UDim2.fromScale(0.3, 0.6),
            BackgroundTransparency = 1,
            Position = UDim2.fromScale(0.5, 0),
            AnchorPoint = Vector2.new(0.5, 0),
        }, {
            UIGridLayout = React.createElement("UIGridLayout", {
                CellSize = UDim2.fromScale(0.185, 0.9),
                CellPadding = UDim2.fromScale(0.02, 0),
                HorizontalAlignment = Enum.HorizontalAlignment.Center,
            }),
        }, navButtons)
    })
end
