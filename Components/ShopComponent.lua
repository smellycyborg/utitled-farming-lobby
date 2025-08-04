local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Packages = ReplicatedStorage:WaitForChild("Packages")
local Config = ReplicatedStorage:WaitForChild("Config")
local Components = ReplicatedStorage:WaitForChild("Components")

local React = require(Packages:WaitForChild("react"))
local ReactRoblox = require(Packages:WaitForChild("react-roblox"))
local ReactSpring = require(Packages:WaitForChild("react-spring"))

local Emotes = require(Config:WaitForChild("Emotes"))
local Boats = require(Config:WaitForChild("Boats"))
local ShopItems = require(Config:WaitForChild("ShopItems"))
local GamepassIds = require(Config:WaitForChild("GamepassIds"))
local GridItemComponent = require(Components:WaitForChild("GridItemComponent"))
local GridButtonComponent = require(Components:WaitForChild("GridButtonComponent"))

local categoryTypes = {
    [1] = "Gamepasses",
    [2] = "Emotes",
    [3] = "Boats",
}

local customTypes = {
    [1] = "Emotes",
    [2] = "Boats",
}



local FONT_ID: number = 12187368625




local Font: Font = Font.fromId(FONT_ID, Enum.FontWeight.Bold, Enum.FontStyle.Italic) :: Font





return function(props)
    local playerItems = next(props.playerItems) or {
        Boats = {
            Default = {
                displayName = "Basic Boat",
            }
        },
        Emotes = {
            Default = {
                displayName = "Basic Emote"
            }
        }
    }
    local currentItemsType = props.currentItemsType or "Emotes"

    local categoryButtons = {}
    local emoteButtons = {}
    local boatButtons = {}
    local customButtons = {}
    local itemComponents = {}

    for index, categoryName in categoryTypes do
        local color = Color3.fromRGB(255, 114, 114)

        local shouldStroke = props.currentScreen == categoryName 
        or categoryName == "Gamepasses" and props.currentScreen == "Shop"
        or categoryName == "Gamepasses" and props.currentScreen == "Back"

        categoryButtons[#categoryButtons+1] = React.createElement(GridButtonComponent, {
            color = color,
            buttonName = categoryName,
            layoutOrder = index,
            callback = props.categoryCallback,
            shouldStroke = shouldStroke,
        })
    end

    emoteButtons[#emoteButtons+1] = React.createElement(GridButtonComponent, {
        buttonName = "Back",
        layoutOrder = 0,
        color = Color3.fromRGB(255, 114, 114),
        callback = props.categoryCallback,
    })
    for emoteName, emoteInfo in Emotes do
        if emoteName == "Blazer" then
            continue
        end

        local shouldStroke = props.emoteSelected == emoteName

        emoteButtons[#emoteButtons+1] = React.createElement(GridButtonComponent, {
            buttonName = emoteName,
            layoutOrder = emoteInfo.layoutOrder,
            callback = props.emotesCallback,
            shouldStroke = shouldStroke,
        })
    end

    for boatName, boatInfo in Boats do
        if boatName == "Common" then
            continue
        end

        local shouldStroke = props.boatSelected == boatName

        boatButtons[#boatButtons+1] = React.createElement(GridButtonComponent, {
            buttonName = boatName,
            displayName = boatInfo.displayName,
            layoutOrder = boatInfo.layoutOrder,
            callback = props.renderBoatSelected,
            shouldStroke = shouldStroke,
        })
    end

    for index, customName in customTypes do
        local shouldStroke = currentItemsType == customName
        customButtons[#customButtons+1] = React.createElement(GridButtonComponent, {
            buttonName = customName,
            layoutOrder = index,
            callback = props.customCallback,
            strokeEnabled = currentItemsType == customName,
            shouldStroke = shouldStroke,
        })
    end

    for itemName, itemInfo in playerItems[currentItemsType] do
        itemComponents[#itemComponents+1] = React.createElement(GridItemComponent, {
            displayName = itemInfo.displayName,
            name = itemName,
            equipped = props.equipped,
            callback = props.equipButtonActivated,
        })
    end

    return React.createElement("Frame", {
        Size = UDim2.fromScale(1, 1),
        BackgroundTransparency = 1,
    }, {
        BoatsHolder = React.createElement("Frame", {
            Visible = props.currentScreen == "Boats",

            LayoutOrder = 1,
            Size = UDim2.fromScale(0.9, 0.9),
            BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
        }, {
            UIListLayout = React.createElement("UIListLayout", {
                FillDirection = Enum.FillDirection.Vertical,
                VerticalAlignment = Enum.VerticalAlignment.Top,
                HorizontalAlignment = Enum.HorizontalAlignment.Center,
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, 0),
            }),

            TopBar = React.createElement("Frame", {
                Size = UDim2.fromScale(1, 0.75),
                BackgroundTransparency = 1,
            }, {
                UIListLayout = React.createElement("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal,
                    VerticalAlignment = Enum.VerticalAlignment.Top,
                    HorizontalAlignment = Enum.HorizontalAlignment.Center,
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Padding = UDim.new(0, 0),
                }),
                BoatListHolder = React.createElement("Frame", {
                    LayoutOrder = 1,
                    Size = UDim2.fromScale(0.2, 1),
                    BackgroundTransparency = 1,
                }, {
                    UIGridLayout = React.createElement("UIGridLayout", {
                        CellSize = UDim2.fromScale(0.9, 0.1),
                        SortOrder = Enum.SortOrder.LayoutOrder,
                    }),
                }, boatButtons),

                BoatViewHolder = React.createElement("Frame", {
                    LayoutOrder = 2,
                    Size = UDim2.fromScale(0.7, 1),
                    BackgroundTransparency = 1,
                }, {
                    BoatViewModel = React.createElement("ViewportFrame", {
                        BackgroundTransparency = 1,
                    }),
                })
            }),

            BottomBar = React.createElement("Frame", {
                Size = UDim2.fromScale(0.4, 0.25),
                BackgroundTransparency = 1,
                LayoutOrder = 2,
            }, {
                UIListLayout = React.createElement("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal,
                    VerticalAlignment = Enum.VerticalAlignment.Top,
                    HorizontalAlignment = Enum.HorizontalAlignment.Center,
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Padding = UDim.new(0, 0),
                }),

                BuyButtonHolder = React.createElement("Frame", {
                    LayoutOrder = 1,
                    Size = UDim2.fromScale(0.25, 0.8),
                    BackgroundTransparency = 1,
                   
                }, {
                    BuyLabelBackground = React.createElement("Frame", {
                        Visible = ShopItems[props.boatSelected] and ShopItems[props.boatSelected].pointsPrice ~= 0,
                        Size = UDim2.fromScale(1, 1),
                        BackgroundColor3 = Color3.fromRGB(33, 158, 188),
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        Position = UDim2.fromScale(0.5, 0.5),
                    }, {
                        UICorner = React.createElement("UICorner", {
                            CornerRadius = UDim.new(0.15, 0),
                        }),

                        BuyLabel = React.createElement("TextLabel", {
                            BackgroundTransparency = 1,
                            Size = UDim2.fromScale(0.9, 0.9),
                            Text = "Aura "..  if ShopItems[props.boatSelected] then ShopItems[props.boatSelected].pointsPrice else "",
                            TextScaled = true,
                            TextColor3 =Color3.fromRGB(255, 255, 255),
                            AnchorPoint = Vector2.new(0.5, 0.5),
                            Position = UDim2.fromScale(0.5, 0.5),
                            FontFace = Font,
                        }),

                        BuyButton = React.createElement("ImageButton", {
                            Size = UDim2.fromScale(1, 1),
                            BackgroundTransparency = 1,

                            [React.Event.Activated] = function()
                                props.purchaseItem(props.boatSelected)
                            end,
                        })
                    }),
                }),

                PurchaseButtonHolder = React.createElement("Frame", {
                    Size = UDim2.fromScale(0.4, 0.8),
                    BackgroundTransparency = 1,
                    LayoutOrder = 2,
                }, {
                    PurchaseLabelBackground = React.createElement("Frame", {
                        Size = UDim2.fromScale(0.6, 0.9),
                        BackgroundColor3 = Color3.fromRGB(153, 217, 140),
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        Position = UDim2.fromScale(0.5, 0.5),
                    }, {
                        UICorner = React.createElement("UICorner", {
                            CornerRadius = UDim.new(0.15, 0),
                        }),

                        PurchaseLabel = React.createElement("TextLabel", {
                            BackgroundTransparency = 1,
                            Size = UDim2.fromScale(0.9, 0.9),
                            Text = utf8.char(0xE002) .. if ShopItems[props.boatSelected] then ShopItems[props.boatSelected].robuxPrice else "",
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
                                MarketplaceService:PromptGamePassPurchase(Players.LocalPlayer, GamepassIds[props.boatSelected])
                            end,
                        })
                    }),
                }),

                LeaveButtonHolder = React.createElement("Frame", {
                    LayoutOrder = 0,
                    Size = UDim2.fromScale(0.175, 0.8),
                    BackgroundTransparency = 1,
                }, {
                    LeaveButtonBackground = React.createElement("Frame", {
                        Size = UDim2.fromScale(0.9, 0.9),
                        BackgroundColor3 = Color3.fromRGB(255, 114, 114),
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        Position = UDim2.fromScale(0.5, 0.5),
                    }, {
                        UICorner = React.createElement("UICorner", {
                            CornerRadius = UDim.new(0.2, 0),
                        }),

                        LeaveLabel = React.createElement("TextLabel", {
                            BackgroundTransparency = 1,
                            Size = UDim2.fromScale(0.9, 0.9),
                            Text = "Back",
                            TextScaled = true,
                            TextColor3 =Color3.fromRGB(255, 255, 255),
                            AnchorPoint = Vector2.new(0.5, 0.5),
                            Position = UDim2.fromScale(0.5, 0.5),
                            FontFace = Font,
                        }),

                        LeaveButton = React.createElement("ImageButton", {
                            Size = UDim2.fromScale(1, 1),
                            BackgroundTransparency = 1,

                            [React.Event.Activated] = function()
                                props.categoryCallback("Back")
                            end,
                        })
                    }),
                })
            })
        }),

        CustomHolder = React.createElement("Frame", {
            Visible = props.currentScreen == "Custom",

            BackgroundTransparency = 1,
            Size = UDim2.fromScale(0.7, 0.9),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
        },{
            UIListLayout = React.createElement("UIListLayout", {
                FillDirection = Enum.FillDirection.Vertical,
                VerticalAlignment = Enum.VerticalAlignment.Top,
                HorizontalAlignment = Enum.HorizontalAlignment.Center,
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, 0),
            }),

            CustomBackground = React.createElement("Frame", {
                LayoutOrder = 1,
                BackgroundColor3 = Color3.fromRGB(29, 29, 29),
                BackgroundTransparency = 0.3,
                Size = UDim2.fromScale(0.8, 0.6),
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5),
            }, {
                UICorner = React.createElement("UICorner", {
                    CornerRadius = UDim.new(0.02, 0),
                }),

                HolderFrame = React.createElement("Frame", {
                    Size = UDim2.fromScale(0.95, 0.95),
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromScale(0.5, 0.5),
                    BackgroundTransparency = 1,
                }, {
                    UIListLayout = React.createElement("UIListLayout", {
                        FillDirection = Enum.FillDirection.Horizontal,
                        VerticalAlignment = Enum.VerticalAlignment.Top,
                        HorizontalAlignment = Enum.HorizontalAlignment.Center,
                        SortOrder = Enum.SortOrder.LayoutOrder,
                        Padding = UDim.new(0, 0),
                    }),

                    ButtonsListHolder = React.createElement("Frame", {
                        LayoutOrder = 1,
                        Size = UDim2.fromScale(0.2, 0.9),
                        BackgroundTransparency = 1,
                    }, {
                        UIGridLayout = React.createElement("UIGridLayout", {
                            CellSize = UDim2.fromScale(0.9, 0.25),
                            CellPadding = UDim2.fromScale(0.01, 0.01),
                        }),
                    }, customButtons),

                    ItemsOwnedHolder = React.createElement("Frame", {
                        LayoutOrder = 2,
                        Size = UDim2.fromScale(0.8, 0.9),
                        BackgroundTransparency = 1,
                    }, {
                        UIGridLayout = React.createElement("UIGridLayout", {
                            CellSize = UDim2.fromScale(0.2, 0.2),
                            CellPadding = UDim2.fromScale(0.02, 0.01),
                        }),
                    }, itemComponents)
                }),
            }),

            LeaveButtonHolder = React.createElement("Frame", {
                LayoutOrder = 2,
                Size = UDim2.fromScale(0.175, 0.125),
                BackgroundTransparency = 1,
            }, {
                LeaveButtonBackground = React.createElement("Frame", {
                    Size = UDim2.fromScale(0.9, 0.9),
                    BackgroundColor3 = Color3.fromRGB(255, 114, 114),
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromScale(0.5, 0.5),
                }, {
                    UICorner = React.createElement("UICorner", {
                        CornerRadius = UDim.new(0.2, 0),
                    }),

                    LeaveLabel = React.createElement("TextLabel", {
                        BackgroundTransparency = 1,
                        Size = UDim2.fromScale(0.9, 0.9),
                        Text = "X",
                        TextScaled = true,
                        TextColor3 =Color3.fromRGB(255, 255, 255),
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        Position = UDim2.fromScale(0.5, 0.5),
                        FontFace = Font,
                    }),

                    LeaveButton = React.createElement("ImageButton", {
                        Size = UDim2.fromScale(1, 1),
                        BackgroundTransparency = 1,

                        [React.Event.Activated] = function()
                            props.categoryCallback("None")
                        end,
                    })
                }),
            }),
        }),


        Holder = React.createElement("Frame", {
            Visible = props.currentScreen ~= "Boats" 
            and props.currentScreen ~= "Settings"
            and props.currentScreen ~= "Custom",

            BackgroundTransparency = 1,
            Size = UDim2.fromScale(0.7, 0.75),
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
        }, {
            UIListLayout = React.createElement("UIListLayout", {
                FillDirection = Enum.FillDirection.Vertical,
                VerticalAlignment = Enum.VerticalAlignment.Top,
                HorizontalAlignment = Enum.HorizontalAlignment.Center,
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0.1, 0),
            }),

            NavBarHodler = React.createElement("Frame", {
                Visible = props.currentScreen ~= "Boats" and props.currentScreen ~= "None" and props.currentScreen ~= "Emotes",
                Size = UDim2.fromScale(0.9, 0.125),
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5),
                BackgroundTransparency = 1,
            }, {
                UIListLayout = React.createElement("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal,
                    VerticalAlignment = Enum.VerticalAlignment.Top,
                    HorizontalAlignment = Enum.HorizontalAlignment.Center,
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Padding = UDim.new(0.1, 0),
                }),

                CategoryButtonsHolder = React.createElement("Frame", {
                    LayoutOrder = 1,
                    Size = UDim2.fromScale(0.85, 1),
                    BackgroundTransparency = 1,
                }, {
                    UIGridLayout = React.createElement("UIGridLayout", {
                        CellSize = UDim2.fromScale(0.2, 0.9),
                        CellPadding = UDim2.fromScale(0.02, 0.9),
                    }),
                }, categoryButtons),

                CloseButtonHolder = React.createElement("Frame", {
                    LayoutOrder = 2,
                    Size = UDim2.fromScale(0.1, 1),
                    BackgroundTransparency = 1,
                }, {
                    CloseButtonBackground = React.createElement("Frame", {
                        Size = UDim2.fromScale(0.75, 1),
                        Position = UDim2.fromScale(0.25, 0),
                        BackgroundColor3 = Color3.fromRGB(255, 114, 114),
                    }, {
                        UICorner = React.createElement("UICorner", {
                            CornerRadius = UDim.new(0.15, 0),
                        }),

                        CloseButtonLabel = React.createElement("TextLabel", {
                            FontFace = Font,

                            Size = UDim2.fromScale(0.9, 0.9),
                            BackgroundTransparency = 1,
                            Text = "X",
                            TextColor3 = Color3.fromRGB(255, 255, 255),
                            AnchorPoint = Vector2.new(0.5, 0.5),
                            Position = UDim2.fromScale(0.5, 0.5),
                            TextScaled = true,
                        }),

                        CloseButton = React.createElement("ImageButton", {
                            Size = UDim2.fromScale(1, 1),
                            BackgroundTransparency = 1,
                            ImageTransparency = 1,
                            
                            [React.Event.Activated] = function()
                                props.categoryCallback("None")
                            end
                        })
                    })
                }),
            }),

            ShopsHolder = React.createElement("Frame", {
                LayoutOrder = 2,
                Size = UDim2.fromScale(1, 0.9),
                BackgroundTransparency = 1,
            }, {
                GamepassHolder = React.createElement("Frame", {
                    Visible = props.currentScreen == "Gamepasses" 
                    or props.currentScreen == "Shop" 
                    or props.currentScreen == "Back",

                    Size = UDim2.fromScale(1, 0.9),
                    BackgroundTransparency = 1,
                }, {
                    GamepassScrollingFrame = React.createElement("ScrollingFrame", {
                        Size = UDim2.fromScale(1, 0.9),
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        Position = UDim2.fromScale(0.5, 0.5),
                        BackgroundTransparency = 1,
                    }, {
                        UIListLayout = React.createElement("UIListLayout", {
                            FillDirection = Enum.FillDirection.Vertical,
                            VerticalAlignment = Enum.VerticalAlignment.Top,
                            HorizontalAlignment = Enum.HorizontalAlignment.Center,
                            SortOrder = Enum.SortOrder.LayoutOrder,
                            Padding = UDim.new(0.1, 0),
                        }),

                        DragonReaperBundleHolder = React.createElement("Frame", {
                            Size = UDim2.fromScale(0.9, 0.4),
                            BackgroundTransparency = 0,
                            BackgroundColor3 = Color3.fromRGB(255, 142, 37),
                        }, {
                            UIListLayout = React.createElement("UIListLayout", {
                                FillDirection = Enum.FillDirection.Horizontal,
                                VerticalAlignment = Enum.VerticalAlignment.Top,
                                HorizontalAlignment = Enum.HorizontalAlignment.Center,
                                SortOrder = Enum.SortOrder.LayoutOrder,
                                Padding = UDim.new(0.1, 0),
                            }),
                            UICorner = React.createElement("UICorner", {
                                CornerRadius = UDim.new(0.075, 0),
                            }),
                            UIGradient = React.createElement("UIGradient", {
                                Rotation = 90,
                                Color = ColorSequence.new({
                                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                                    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(200, 200, 200)),
                                    ColorSequenceKeypoint.new(0.8, Color3.fromRGB(255, 81, 50)),
                                    ColorSequenceKeypoint.new(1, Color3.fromRGB(180, 20, 20)),
                                }),
                            }),

                            BundleImageHolder = React.createElement("Frame", {
                                BackgroundTransparency = 1,
                                Size = UDim2.fromScale(0.5, 0.9),
                            }, {
                                BundleImageLabel = React.createElement("ImageLabel", {
                                    BackgroundTransparency = 1,
                                    Size = UDim2.fromScale(0.9, 0.9),
                                    AnchorPoint = Vector2.new(0.5, 0.5),
                                    Position = UDim2.fromScale(0.5, 0.5),
                                    Image = "rbxassetid://87000081446774",
                                    ScaleType = Enum.ScaleType.Fit,
                                })
                            }),

                            InfoAndButtonsHolder = React.createElement("Frame", {
                                BackgroundTransparency = 1,
                                Size = UDim2.fromScale(0.5, 0.9),
                            }, {
                                UIListLayout = React.createElement("UIListLayout", {
                                    FillDirection = Enum.FillDirection.Vertical,
                                    VerticalAlignment = Enum.VerticalAlignment.Top,
                                    HorizontalAlignment = Enum.HorizontalAlignment.Center,
                                    SortOrder = Enum.SortOrder.LayoutOrder,
                                    Padding = UDim.new(0.1, 0),
                                }),

                                NameLabel = React.createElement("TextLabel", {
                                    BackgroundTransparency = 1,
                                    Size = UDim2.fromScale(0.9, 0.4),
                                    Text = "China's Dragon Bundle",
                                    TextScaled = true,
                                    TextColor3 =Color3.fromRGB(255, 255, 255),
                                    AnchorPoint = Vector2.new(0.5, 0.5),
                                    Position = UDim2.fromScale(0.5, 0.5),
                                    FontFace = Font,
                                }),
                                PurchaseLabelBackground = React.createElement("Frame", {
                                    LayoutOrder = 2,
                                    Size = UDim2.fromScale(0.6, 0.4),
                                    BackgroundColor3 = Color3.fromRGB(153, 217, 140),
                                    AnchorPoint = Vector2.new(0.5, 0.5),
                                    Position = UDim2.fromScale(0.5, 0.5),
                                }, {
                                    UICorner = React.createElement("UICorner", {
                                        CornerRadius = UDim.new(0.15, 0),
                                    }),

                                    PurchaseLabel = React.createElement("TextLabel", {
                                        BackgroundTransparency = 1,
                                        Size = UDim2.fromScale(0.9, 0.9),
                                        Text = utf8.char(0xE002) .. if ShopItems["ChinasDragonBundle"] then ShopItems["ChinasDragonBundle"].robuxPrice else "",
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
                                            MarketplaceService:PromptGamePassPurchase(Players.LocalPlayer, 1335410625)
                                        end,
                                    })
                                }),
                            })
                        })
                    })
                }),

                EmotesHolder = React.createElement("Frame", {
                    Size = UDim2.fromScale(0.9, 0.9),
                    BackgroundTransparency = 1,
                }, {
                    EmotesListHolder = React.createElement("Frame", {
                        Visible = props.currentScreen == "Emotes",

                        AnchorPoint = Vector2.new(0.5, 0),
                        Position = UDim2.fromScale(0.5, 1),
                        Size = UDim2.fromScale(0.9, 0.25),
                        BackgroundTransparency = 1,
                    }, {
                        UIGridLayout = React.createElement("UIGridLayout", {
                            CellSize = UDim2.fromScale(0.125, 0.85),
                            SortOrder = Enum.SortOrder.LayoutOrder,
                        }),
                    }, emoteButtons),
                }),

                ButtonsHolder = React.createElement("Frame", {
                    Visible = props.currentScreen == "Emotes",
                    Size = UDim2.fromScale(0.4, 0.8),
                    BackgroundTransparency = 1,
                    AnchorPoint = Vector2.new(0, 0.5),
                    Position = UDim2.fromScale(0.7, 0.5),
                }, {
                    UIListLayout = React.createElement("UIListLayout", {
                        FillDirection = Enum.FillDirection.Vertical,
                        VerticalAlignment = Enum.VerticalAlignment.Top,
                        HorizontalAlignment = Enum.HorizontalAlignment.Center,
                        SortOrder = Enum.SortOrder.LayoutOrder,
                        Padding = UDim.new(0.1, 0),
                    }),

                    BuyButtonHolder = React.createElement("Frame", {
                        Visible = props.currentScreen == "Emotes",

                        LayoutOrder = 1,
                        Size = UDim2.fromScale(0.6, 0.225),
                        BackgroundTransparency = 1,
                        AnchorPoint = Vector2.new(0, 0.5),
                        Position = UDim2.fromScale(0.7, 0.5),
                    }, {
                        BuyLabelBackground = React.createElement("Frame", {
                            Visible = ShopItems[props.emoteSelected] and ShopItems[props.emoteSelected].pointsPrice ~= 0,
                            Size = UDim2.fromScale(1, 1),
                            BackgroundColor3 = Color3.fromRGB(33, 158, 188),
                            AnchorPoint = Vector2.new(0.5, 0.5),
                            Position = UDim2.fromScale(0.5, 0.5),
                        }, {
                            UICorner = React.createElement("UICorner", {
                                CornerRadius = UDim.new(0.15, 0),
                            }),

                            BuyLabel = React.createElement("TextLabel", {
                                BackgroundTransparency = 1,
                                Size = UDim2.fromScale(0.9, 0.9),
                                Text = "Aura "..  if ShopItems[props.emoteSelected] then ShopItems[props.emoteSelected].pointsPrice else "",
                                TextScaled = true,
                                TextColor3 =Color3.fromRGB(255, 255, 255),
                                AnchorPoint = Vector2.new(0.5, 0.5),
                                Position = UDim2.fromScale(0.5, 0.5),
                                FontFace = Font,
                            }),

                            BuyButton = React.createElement("ImageButton", {
                                Size = UDim2.fromScale(1, 1),
                                BackgroundTransparency = 1,

                                [React.Event.Activated] = function()
                                    MarketplaceService:PromptGamePassPurchase(Players.LocalPlayer, GamepassIds[props.emoteSelected])
                                end,
                            })
                        }),
                    }),

                    PurchaseLabelBackground = React.createElement("Frame", {
                        LayoutOrder = 2,
                        Size = UDim2.fromScale(0.6, 0.225),
                        BackgroundColor3 = Color3.fromRGB(153, 217, 140),
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        Position = UDim2.fromScale(0.5, 0.5),
                    }, {
                        UICorner = React.createElement("UICorner", {
                            CornerRadius = UDim.new(0.15, 0),
                        }),

                        PurchaseLabel = React.createElement("TextLabel", {
                            BackgroundTransparency = 1,
                            Size = UDim2.fromScale(0.9, 0.9),
                            Text = utf8.char(0xE002) .. if ShopItems[props.emoteSelected] then ShopItems[props.emoteSelected].robuxPrice else "",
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
                                MarketplaceService:PromptGamePassPurchase(Players.LocalPlayer, GamepassIds[props.emoteSelected])
                            end,
                        })
                    }),
                }),
            }),
        })
    })
end
