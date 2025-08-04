local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Packages = ReplicatedStorage:WaitForChild("Packages")

local React = require(Packages:WaitForChild("react"))
local ReactRoblox = require(Packages:WaitForChild("react-roblox"))
local ReactSpring = require(Packages:WaitForChild("react-spring"))

local FONT_ID: number = 12187368625




local Font: Font = Font.fromId(FONT_ID, Enum.FontWeight.Bold, Enum.FontStyle.Italic) :: Font




return function(props)
    local equippedItems = next(props.equipped) or {
        Default = true,
    }
    
    return React.createElement("Frame", {
        BackgroundTransparency = props.color ~= nil and 0 or 0.3,
        BackgroundColor3 = Color3.fromRGB(29, 29, 29),
        LayoutOrder = props.layoutOrder,
    }, {
        UICorner = React.createElement("UICorner", {
            CornerRadius = UDim.new(0.15, 0),
        }),
        UIStroke = React.createElement("UIStroke", {
            Enabled = equippedItems[props.name] ~= nil,

            Thickness = 2,
            Color = Color3.fromRGB(255, 255, 255),
        }),

        TextLabel = React.createElement("TextLabel", {
            Text = props.displayName or "No Name",
            FontFace = Font,

            BackgroundTransparency = 1,
            Size = UDim2.fromScale(0.85, 0.857),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            TextColor3 = Color3.fromRGB(255, 255, 255),

            TextScaled = true,
        }),

        ImageButton = React.createElement("ImageButton", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            ImageTransparency = 1,

            [React.Event.Activated] = function()
                props.callback(props.buttonName)
            end,
        }),
    })
end
