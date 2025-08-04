local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")

local Packages = ReplicatedStorage:WaitForChild("Packages")

local React = require(Packages:WaitForChild("react"))
local ReactRoblox = require(Packages:WaitForChild("react-roblox"))
local ReactSpring = require(Packages:WaitForChild("react-spring"))

local function getPlayerHeadshot(userId: number): string
	local success, result = pcall(function()
		return Players:GetUserThumbnailAsync(userId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420)
	end)

	if success then
		return result --, warn(result)
	else
		return "rbxassetid://753015086" --, warn("unsuccesful getting player image.")
	end
end

return function(props)
    return React.createElement("Frame", {
        BackgroundColor3 = Color3.fromRGB(29, 29, 29),
        BackgroundTransparency = 0.3,
    }, {
        ImageLabel = React.createElement("ImageLabel", {
            Image = getPlayerHeadshot(props.userId),
            
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
        }, {
            UICorner = React.createElement("UICorner", {
                CornerRadius = UDim.new(0.05, 0),
            }),
            UIStroke = React.createElement("UIStroke", {
                Thickness = 4,
                Color = Color3.fromRGB(46, 154, 255),
            }),
        }),
    })
end

