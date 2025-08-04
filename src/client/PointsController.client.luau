local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TouchInputService = game:GetService("TouchInputService")
local Workspace = game:GetService("Workspace")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Classes = ReplicatedStorage:WaitForChild("Classes")
local Components = ReplicatedStorage:WaitForChild("Components")
local Modules = ReplicatedStorage:WaitForChild("Modules")


local React = require(Packages:WaitForChild("react"))
local ReactRoblox = require(Packages:WaitForChild("react-roblox"))
local ReactSpring = require(Packages:WaitForChild("react-spring"))
local PointsModule = require(Modules:WaitForChild("Points"))




local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")




local PrevPoints: number = 0
local Points: number = 0



local FONT_ID: number = 12187368625




local Font: Font = Font.fromId(FONT_ID, Enum.FontWeight.Bold, Enum.FontStyle.Italic) :: Font




local ScreenGui: ScreenGui = Instance.new("ScreenGui", playerGui) :: ScreenGui
ScreenGui.Name = "Points"
ScreenGui.ResetOnSpawn = false




local function pointsComponent(props)
    local points, setPoints = React.useState(0)

    local styles, api = ReactSpring.useSpring(function()
        return {
            pointsSize = 1,
            streakSize = 1,
            config = { tension = 180, friction = 12 },
        }
    end)

    React.useEffect(function()
        local cancelled = false

        task.spawn(function()
            for i = props.prevPoints, props.points do
                if cancelled then
                    return 
                end

                setPoints(i)

                RunService.PreSimulation:Wait()
            end

            return function()
                cancelled = true
            end
        end)

        if not cancelled then
            api.start({
                pointsSize = 1.1,
                from = { pointsSize = 1, },
                config = { tension = 180, friction = 12 },
            })
        end
    end, { props.points })

    return React.createElement("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
    }, {
        MiddleHolder = React.createElement("Frame", {
            Size = UDim2.fromScale(1, 0.1),
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.fromScale(0.875, 0.5),
            BackgroundTransparency = 1,
            Active = false,
            Selectable = false,
        }, {
            PointsHolder = React.createElement("Frame", {
                Size = UDim2.fromScale(0.1, 0.5),
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.fromScale(0, 0.5),
                BackgroundTransparency = 1,
                LayoutOrder = 2,
            }, {
                PointsLabel = React.createElement("TextLabel", {
                    Text = `<font color="#80BFE0"><i>Aura:</i></font>   <font color="#FFFFFF">{props.points}</font>`,

                    Size = UDim2.fromScale(1, 1),
                    AnchorPoint = Vector2.new(0.5, 0),
                    Position = UDim2.fromScale(0.5, 0.05),

                    BackgroundTransparency = 1,
                    TextScaled = true,
                    RichText = true,
                    FontFace = Font,
                }, {
                    UIScale = React.createElement("UIScale", {
                        Scale = styles.pointsSize,
                    }),
                    UIStroke = React.createElement("UIStroke", {
                        Thickness = 2,
                    }),

                    UIGradient = React.createElement("UIGradient", {
                        Rotation = 90,
                        Color = ColorSequence.new({
                            ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                            ColorSequenceKeypoint.new(0.5, Color3.fromRGB(200, 200, 200)),
                            ColorSequenceKeypoint.new(0.8, Color3.fromRGB(50, 156, 255)),
                            ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 95, 180)),
                        }),
                    })
                })
            }),
        }),
    })
end




local root = ReactRoblox.createRoot(ScreenGui)

function updateRoot(prevPoints: number, points: number)

    root:render(React.createElement(pointsComponent, {
        prevPoints = prevPoints,
        points = points,
    }))
end
updateRoot(PrevPoints, Points)




PointsModule.ClientObserver.OnClientEvent:Connect(function(prevPoints, updatedPoints)
    PrevPoints = prevPoints
    Points = updatedPoints
    updateRoot(PrevPoints, Points)
end)

-- player:WaitForChild("PointsConfig"):GetAttributeChangedSignal("Points"):Connect(function(...: any)
--     Points = player:WaitForChild("PointsConfig"):GetAttribute("Points")
--     updateRoot(PrevPoints, Points)
-- end)

RunService.PreSimulation:Connect(function(a0: number)  
    if player:FindFirstChild("PointsConfig") then
        return
    end

    local pointsConfig = player:FindFirstChild("PointsConfig")
    if pointsConfig then
        local newPoints = pointsConfig:GetAttribute("Points")
        if newPoints and Points ~= newPoints then
            Points = newPoints
            updateRoot(PrevPoints, Points)
        end
    end
end)
