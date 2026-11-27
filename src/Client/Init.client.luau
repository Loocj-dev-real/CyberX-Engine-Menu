--!strict
-- Client/Init.client.luau — Điểm vào LocalScript.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local App = require(ReplicatedStorage:WaitForChild("CyberX"):WaitForChild("UI"):WaitForChild("App"))

App.Bootstrap()
