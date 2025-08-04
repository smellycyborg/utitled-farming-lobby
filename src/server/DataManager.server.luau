local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Modules = ReplicatedStorage:WaitForChild("Modules")

local Data = require(Modules:WaitForChild("Data"))

Data.InitServer()
Data.StartServer()