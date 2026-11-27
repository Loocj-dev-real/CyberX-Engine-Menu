--!strict
--[=[
	Client/Init.client.luau
	Điểm vào LocalScript chạy trong StarterPlayerScripts.
]=]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CyberX = ReplicatedStorage:WaitForChild("CyberX")
local UI = CyberX:WaitForChild("UI")
local App = require(UI:WaitForChild("App"))

App.Bootstrap()
