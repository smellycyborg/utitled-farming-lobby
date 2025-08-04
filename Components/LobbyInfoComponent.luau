local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Components = ReplicatedStorage:WaitForChild("Components")

local React = require(Packages:WaitForChild("react"))
local ReactRoblox = require(Packages:WaitForChild("react-roblox"))
local ReactSpring = require(Packages:WaitForChild("react-spring"))
local PlayerHeadshot = require(Components:WaitForChild("PlayerHeadshot"))



local FONT_ID: number = 12187368625




local Font: Font = Font.fromId(FONT_ID, Enum.FontWeight.Bold, Enum.FontStyle.Italic) :: Font




local function getDictLength(dict)
    local count = 0
    for _ in pairs(dict) do
        count += 1
    end
    return count
end

local function formatTime(seconds: number): string
    local minutes = math.floor(seconds / 60)
    local remainingSeconds = seconds % 60

    return string.format("%02d:%02d", minutes, remainingSeconds)
end




return function(props)
    local lobbyCount = getDictLength(props.lobby)
    local lobbyTimeLeftText = lobbyCount < 1 and "Waiting for players.." 
    or `{formatTime(props.timeLeft)}`

    local playerComponents = {}
    for userId, _boolean in props.lobby do
        playerComponents[#playerComponents+1] = React.createElement(PlayerHeadshot, {
            userId = userId,
        })
    end

    return React.createElement("SurfaceGui", {
        Adornee = props.adornee,
        Face = "Right",
    }, {
        Holder = React.createElement("Frame", {
            Size = UDim2.fromScale(0.95, 0.95),
            BackgroundTransparency = 0.3,
            BackgroundColor3 = Color3.fromRGB(29, 29, 29),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
        }, {
            UICorner = React.createElement("UICorner", {
                CornerRadius = UDim.new(0.025, 0),
            }),
            UIListLayout = React.createElement("UIListLayout", {
                FillDirection = Enum.FillDirection.Vertical,
                VerticalAlignment = Enum.VerticalAlignment.Top,
                HorizontalAlignment = Enum.HorizontalAlignment.Center,
                SortOrder = Enum.SortOrder.LayoutOrder,
            }),

            TopBar = React.createElement("Frame", {
                LayoutOrder = 1,
                Size = UDim2.fromScale(0.92, 0.2),
                BackgroundTransparency = 1,
            }, {
                UIListLayout = React.createElement("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal,
                    VerticalAlignment = Enum.VerticalAlignment.Top,
                    HorizontalAlignment = Enum.HorizontalAlignment.Center,
                    SortOrder = Enum.SortOrder.LayoutOrder,
                }),

                LobbyCountLabel = React.createElement("TextLabel", {
                    Text = `{getDictLength(props.lobby)}/{props.maxCount}`,
                    FontFace = Font,

                    BackgroundTransparency = 1,
                    LayoutOrder = 1,
                    Size = UDim2.fromScale(0.16, 0.9),
                    TextScaled = true,
                    TextColor3 = Color3.fromRGB(46, 154, 255),
                    TextXAlignment = Enum.TextXAlignment.Left,
                }),

                LobbyTimeLeftLabel = React.createElement("TextLabel", {
                    Text = lobbyTimeLeftText,
                    FontFace = Font,

                    BackgroundTransparency = 1,
                    LayoutOrder = 2,
                    Size = UDim2.fromScale(0.72, 0.9),
                    TextScaled = true,
                    TextColor3 = Color3.fromRGB(46, 154, 255),
                })
            }),

            MiddleBar = React.createElement("Frame", {
                LayoutOrder = 2,
                Size = UDim2.fromScale(0.92, 0.7),
                BackgroundTransparency = 1,
            }, {
                UIGridLayout = React.createElement("UIGridLayout", {
                    CellSize = UDim2.fromScale(0.34, 0.34),
                    HorizontalAlignment = Enum.HorizontalAlignment.Center,
                }),
            }, playerComponents),

            BottomBar = React.createElement("Frame", {
                LayoutOrder = 3,
                Size = UDim2.fromScale(0.92, 0.1),
                BackgroundTransparency = 1,
            })
        })
    })
end
