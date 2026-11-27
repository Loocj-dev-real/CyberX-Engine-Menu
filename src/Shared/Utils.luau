--!strict
-- Shared/Utils.luau — Tiện ích dùng chung (tránh lặp lại ở các module).

local Players = game:GetService("Players")
local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")

local Utils = {}

function Utils.GetLocalPlayer(): Player
	local lp = Players.LocalPlayer
	while lp == nil do
		Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
		lp = Players.LocalPlayer
	end
	return lp :: Player
end

function Utils.GetSafeGuiParent(localPlayer: Player): Instance
	local ok, coreGui = pcall(function()
		local cg = game:GetService("CoreGui")
		local _ = cg.Name
		return cg
	end)
	if ok and coreGui ~= nil then
		return coreGui
	end
	return localPlayer:WaitForChild("PlayerGui")
end

function Utils.GetGlobalFn(name: string): ((...any) -> ...any)?
	local okEnv, env = pcall(getfenv, 0)
	if okEnv and type(env) == "table" then
		local fn = (env :: any)[name]
		if type(fn) == "function" then
			return fn
		end
	end
	if type(_G) == "table" then
		local fn = (_G :: any)[name]
		if type(fn) == "function" then
			return fn
		end
	end
	local getgenvFn = if okEnv and type(env) == "table" then (env :: any).getgenv else nil
	if type(getgenvFn) == "function" then
		local okG, genv = pcall(getgenvFn)
		if okG and type(genv) == "table" and type((genv :: any)[name]) == "function" then
			return (genv :: any)[name]
		end
	end
	return nil
end

function Utils.TryClipboard(text: string): boolean
	local fn = Utils.GetGlobalFn("setclipboard") or Utils.GetGlobalFn("toclipboard")
	if fn == nil then
		return false
	end
	return pcall(fn, text)
end

function Utils.FormatKey(keyName: string): string
	if keyName == "" or keyName == "None" then
		return "None"
	elseif keyName == "MouseButton1" then
		return "LMB"
	elseif keyName == "MouseButton2" then
		return "RMB"
	elseif keyName == "MouseButton3" then
		return "MMB"
	elseif keyName == "RightControl" then
		return "RCtrl"
	elseif keyName == "LeftControl" then
		return "LCtrl"
	elseif keyName == "RightShift" then
		return "RShift"
	elseif keyName == "LeftShift" then
		return "LShift"
	end
	return keyName
end

function Utils.MatchesInput(input: InputObject, keyName: string): boolean
	if keyName == "" or keyName == "None" then
		return false
	end
	if keyName == "MouseButton1" or keyName == "MouseButton2" or keyName == "MouseButton3" then
		return input.UserInputType.Name == keyName
	end
	return input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode.Name == keyName
end

function Utils.IsInputActive(keyName: string): boolean
	if keyName == "" or keyName == "None" then
		return false
	end
	if keyName == "MouseButton1" or keyName == "MouseButton2" or keyName == "MouseButton3" then
		local ut = (Enum.UserInputType :: any)[keyName]
		return ut ~= nil and UserInputService:IsMouseButtonPressed(ut)
	end
	local kc = (Enum.KeyCode :: any)[keyName]
	return kc ~= nil and UserInputService:IsKeyDown(kc)
end

function Utils.ClampToScreen(pos: Vector2, size: Vector2, viewport: Vector2): Vector2
	local insetTop, _ = GuiService:GetGuiInset()
	local minY = insetTop.Y + 6
	local maxX = math.max(8, viewport.X - size.X - 8)
	local maxY = math.max(minY, viewport.Y - size.Y - 8)
	return Vector2.new(math.clamp(pos.X, 8, maxX), math.clamp(pos.Y, minY, maxY))
end

return Utils
