local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Packages = ReplicatedStorage.Packages
local Classes = ReplicatedStorage.Classes

local Lobby = require(Classes.Lobby)

Lobby.InitLobbies(Workspace:WaitForChild("Lobbies"))