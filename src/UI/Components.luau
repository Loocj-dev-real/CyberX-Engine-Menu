--!strict
-- UI/Components.luau — Bộ UI Component tối giản sắc nét (không emoji rác, không bloat).

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local CyberX = ReplicatedStorage:WaitForChild("CyberX")
local Shared = CyberX:WaitForChild("Shared")
local Engine = CyberX:WaitForChild("Engine")

local Types = require(Shared:WaitForChild("Types"))
local Utils = require(Shared:WaitForChild("Utils"))
local React = require(Engine:WaitForChild("MiniReact"))

type ThemePalette = Types.ThemePalette
type KeybindMode = Types.KeybindMode
type KeybindSetting = Types.KeybindSetting
type ToastItem = Types.ToastItem
type ToastKind = Types.ToastKind
type EngineConfig = Types.EngineConfig

local e = React.createElement
local useState = React.useState
local useEffect = React.useEffect
local useRef = React.useRef
local Event = React.Event
local Change = React.Change

local Components = {}
local TWEEN_FAST = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

function Components.SectionHeader(props: { title: string, theme: ThemePalette, layoutOrder: number })
	return e("Frame", {
		Size = UDim2.new(1, 0, 0, 22),
		BackgroundTransparency = 1,
		LayoutOrder = props.layoutOrder,
	},
		e("TextLabel", {
			Size = UDim2.new(1, 0, 1, 0),
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamBold,
			Text = string.upper(props.title),
			TextSize = 10,
			TextColor3 = props.theme.TextMuted,
			TextXAlignment = Enum.TextXAlignment.Left,
		})
	)
end

function Components.ToggleRow(props: { label: string, value: boolean, onChange: (boolean) -> (), theme: ThemePalette, layoutOrder: number })
	local trackRef = useRef(nil :: Frame?)
	local knobRef = useRef(nil :: Frame?)

	useEffect(function()
		if trackRef.current then
			TweenService:Create(trackRef.current, TWEEN_FAST, {
				BackgroundColor3 = if props.value then props.theme.Accent else props.theme.BgInput,
			}):Play()
		end
		if knobRef.current then
			TweenService:Create(knobRef.current, TWEEN_FAST, {
				Position = if props.value then UDim2.new(1, -15, 0.5, -6) else UDim2.fromOffset(3, 3),
			}):Play()
		end
		return nil
	end, { props.value, props.theme.Accent, props.theme.BgInput })

	return e("TextButton", {
		Size = UDim2.new(1, 0, 0, 36),
		BackgroundColor3 = props.theme.BgControl,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		LayoutOrder = props.layoutOrder,
		[Event.Activated] = function()
			props.onChange(not props.value)
		end,
	},
		e("UICorner", { CornerRadius = UDim.new(0, 6) }),
		e("UIStroke", { Color = props.theme.Border, Thickness = 1 }),
		e("TextLabel", {
			Size = UDim2.new(1, -56, 1, 0),
			Position = UDim2.fromOffset(12, 0),
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamMedium,
			Text = props.label,
			TextSize = 12,
			TextColor3 = props.theme.TextPrimary,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}),
		e("Frame", {
			ref = trackRef,
			Size = UDim2.fromOffset(36, 18),
			Position = UDim2.new(1, -46, 0.5, -9),
			BackgroundColor3 = if props.value then props.theme.Accent else props.theme.BgInput,
			BorderSizePixel = 0,
		},
			e("UICorner", { CornerRadius = UDim.new(1, 0) }),
			e("Frame", {
				ref = knobRef,
				Size = UDim2.fromOffset(12, 12),
				Position = if props.value then UDim2.new(1, -15, 0.5, -6) else UDim2.fromOffset(3, 3),
				BackgroundColor3 = Color3.new(1, 1, 1),
				BorderSizePixel = 0,
			}, e("UICorner", { CornerRadius = UDim.new(1, 0) }))
		)
	)
end

function Components.SliderRow(props: {
	label: string,
	value: number,
	min: number,
	max: number,
	step: number,
	decimals: number,
	suffix: string,
	onChange: (number) -> (),
	theme: ThemePalette,
	layoutOrder: number,
})
	local dragging, setDragging = useState(false)
	local trackRef = useRef(nil :: TextButton?)
	local boxRef = useRef(nil :: TextBox?)
	local fmt = "%." .. tostring(props.decimals) .. "f"
	local displayText = string.format(fmt, props.value) .. props.suffix
	local latestRef = useRef({ props = props, fmt = fmt })
	latestRef.current.props = props
	latestRef.current.fmt = fmt

	local function applyX(posX: number)
		local tr = trackRef.current
		if not tr or tr.AbsoluteSize.X <= 0 then
			return
		end
		local cur = latestRef.current
		local p = cur.props
		local ratio = math.clamp((posX - tr.AbsolutePosition.X) / tr.AbsoluteSize.X, 0, 1)
		local raw = p.min + (p.max - p.min) * ratio
		local snapped = math.round(raw / p.step) * p.step
		local clamped = math.clamp(tonumber(string.format(cur.fmt, snapped)) or p.min, p.min, p.max)
		if clamped == 0 then
			clamped = 0
		end
		if clamped ~= p.value then
			p.onChange(clamped)
		end
	end

	useEffect(function()
		if not dragging then
			return nil
		end
		local c1 = UserInputService.InputChanged:Connect(function(inp: InputObject)
			if inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch then
				applyX(inp.Position.X)
			end
		end)
		local c2 = UserInputService.InputEnded:Connect(function(inp: InputObject)
			if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
				setDragging(false)
			end
		end)
		return function()
			c1:Disconnect()
			c2:Disconnect()
		end
	end, { dragging })

	local ratio = math.clamp((props.value - props.min) / math.max(props.max - props.min, 0.0001), 0, 1)

	return e("Frame", {
		Size = UDim2.new(1, 0, 0, 48),
		BackgroundColor3 = props.theme.BgControl,
		BorderSizePixel = 0,
		LayoutOrder = props.layoutOrder,
	},
		e("UICorner", { CornerRadius = UDim.new(0, 6) }),
		e("UIStroke", { Color = props.theme.Border, Thickness = 1 }),
		e("TextLabel", {
			Size = UDim2.new(1, -96, 0, 22),
			Position = UDim2.fromOffset(12, 4),
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamMedium,
			Text = props.label,
			TextSize = 12,
			TextColor3 = props.theme.TextPrimary,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}),
		e("TextBox", {
			ref = boxRef,
			Size = UDim2.fromOffset(70, 18),
			Position = UDim2.new(1, -80, 0, 6),
			BackgroundColor3 = props.theme.BgInput,
			BorderSizePixel = 0,
			Font = Enum.Font.Code,
			Text = displayText,
			TextSize = 11,
			TextColor3 = props.theme.Accent,
			ClearTextOnFocus = true,
			[Event.FocusLost] = function()
				local box = boxRef.current
				if not box then
					return
				end
				local clean = string.gsub(box.Text, "[^%d%.%-]", "")
				local num = tonumber(clean)
				if num and num == num then
					local clamped = math.clamp(num, props.min, props.max)
					local rounded = math.clamp(tonumber(string.format(fmt, clamped)) or props.min, props.min, props.max)
					if rounded == 0 then
						rounded = 0
					end
					box.Text = string.format(fmt, rounded) .. props.suffix
					if rounded ~= props.value then
						props.onChange(rounded)
					end
				else
					box.Text = displayText
				end
			end,
		}, e("UICorner", { CornerRadius = UDim.new(0, 4) })),
		e("TextButton", {
			ref = trackRef,
			Size = UDim2.new(1, -24, 0, 6),
			Position = UDim2.fromOffset(12, 33),
			BackgroundColor3 = props.theme.BgInput,
			BorderSizePixel = 0,
			Text = "",
			AutoButtonColor = false,
			[Event.InputBegan] = function(a: any, b: any)
				local inp: InputObject? = if typeof(b) == "Instance" and (b :: Instance):IsA("InputObject")
					then (b :: InputObject)
					elseif typeof(a) == "Instance" and (a :: Instance):IsA("InputObject")
					then (a :: InputObject)
					else nil
				if inp and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then
					setDragging(true)
					applyX(inp.Position.X)
				end
			end,
		},
			e("UICorner", { CornerRadius = UDim.new(1, 0) }),
			e("Frame", {
				Size = UDim2.fromScale(ratio, 1),
				BackgroundColor3 = props.theme.Accent,
				BorderSizePixel = 0,
			}, e("UICorner", { CornerRadius = UDim.new(1, 0) }))
		)
	)
end

function Components.DropdownRow(props: {
	label: string,
	value: string,
	options: { string },
	onChange: (string) -> (),
	theme: ThemePalette,
	layoutOrder: number,
})
	local open, setOpen = useState(false)
	local children: { any } = {
		e("UICorner", { key = "cr", CornerRadius = UDim.new(0, 6) }),
		e("UIStroke", { key = "st", Color = props.theme.Border, Thickness = 1 }),
		e("TextButton", {
			key = "hdr",
			Size = UDim2.new(1, 0, 0, 36),
			BackgroundTransparency = 1,
			Text = "",
			[Event.Activated] = function()
				setOpen(not open)
			end,
		},
			e("TextLabel", {
				Size = UDim2.new(0.55, 0, 1, 0),
				Position = UDim2.fromOffset(12, 0),
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamMedium,
				Text = props.label,
				TextSize = 12,
				TextColor3 = props.theme.TextPrimary,
				TextXAlignment = Enum.TextXAlignment.Left,
			}),
			e("TextLabel", {
				Size = UDim2.new(0.4, -12, 1, 0),
				Position = UDim2.new(0.6, 0, 0, 0),
				BackgroundTransparency = 1,
				Font = Enum.Font.Code,
				Text = props.value .. (if open then "  [-]" else "  [+]"),
				TextSize = 11,
				TextColor3 = props.theme.Accent,
				TextXAlignment = Enum.TextXAlignment.Right,
			})
		),
	}

	if open then
		local optBtns: { any } = {
			e("UIListLayout", { key = "l", Padding = UDim.new(0, 3) }),
			e("UIPadding", { key = "p", PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8) }),
		}
		for idx, opt in ipairs(props.options) do
			local active = (opt == props.value)
			table.insert(optBtns, e("TextButton", {
				key = "opt_" .. opt,
				Size = UDim2.new(1, 0, 0, 26),
				BackgroundColor3 = if active then props.theme.AccentSoft else props.theme.BgInput,
				BorderSizePixel = 0,
				AutoButtonColor = false,
				Font = Enum.Font.GothamMedium,
				Text = opt,
				TextSize = 11,
				TextColor3 = if active then props.theme.Accent else props.theme.TextSecondary,
				LayoutOrder = idx,
				[Event.Activated] = function()
					props.onChange(opt)
					setOpen(false)
				end,
			}, e("UICorner", { CornerRadius = UDim.new(0, 4) })))
		end
		table.insert(children, e("Frame", {
			key = "opts",
			Position = UDim2.fromOffset(0, 36),
			Size = UDim2.new(1, 0, 0, #props.options * 29 + 8),
			BackgroundTransparency = 1,
		}, optBtns))
	end

	return e("Frame", {
		Size = UDim2.new(1, 0, 0, if open then (36 + #props.options * 29 + 8) else 36),
		BackgroundColor3 = props.theme.BgControl,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		LayoutOrder = props.layoutOrder,
	}, children)
end

function Components.KeybindRow(props: {
	label: string,
	value: KeybindSetting,
	coreEngine: any,
	onChange: (KeybindSetting) -> (),
	theme: ThemePalette,
	layoutOrder: number,
})
	local listening, setListening = useState(false)

	useEffect(function()
		props.coreEngine.IsCapturingKeybind = listening
		if not listening then
			return nil
		end
		local conn = UserInputService.InputBegan:Connect(function(inp: InputObject)
			local chosen: string? = nil
			if inp.UserInputType == Enum.UserInputType.Keyboard then
				if inp.KeyCode == Enum.KeyCode.Escape then
					setListening(false)
					return
				elseif inp.KeyCode == Enum.KeyCode.Backspace then
					chosen = "None"
				else
					chosen = inp.KeyCode.Name
				end
			elseif inp.UserInputType == Enum.UserInputType.MouseButton2 or inp.UserInputType == Enum.UserInputType.MouseButton3 then
				chosen = inp.UserInputType.Name
			end
			if chosen ~= nil then
				props.onChange({ Key = chosen, Mode = props.value.Mode })
				setListening(false)
			end
		end)
		return function()
			conn:Disconnect()
			props.coreEngine.IsCapturingKeybind = false
		end
	end, { listening, props.value.Mode })

	return e("Frame", {
		Size = UDim2.new(1, 0, 0, 36),
		BackgroundColor3 = props.theme.BgControl,
		BorderSizePixel = 0,
		LayoutOrder = props.layoutOrder,
	},
		e("UICorner", { CornerRadius = UDim.new(0, 6) }),
		e("UIStroke", { Color = props.theme.Border, Thickness = 1 }),
		e("TextLabel", {
			Size = UDim2.new(1, -158, 1, 0),
			Position = UDim2.fromOffset(12, 0),
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamMedium,
			Text = props.label,
			TextSize = 12,
			TextColor3 = props.theme.TextPrimary,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}),
		e("TextButton", {
			Size = UDim2.fromOffset(56, 22),
			Position = UDim2.new(1, -140, 0.5, -11),
			BackgroundColor3 = props.theme.BgInput,
			BorderSizePixel = 0,
			Font = Enum.Font.Code,
			Text = props.value.Mode,
			TextSize = 10,
			TextColor3 = props.theme.TextSecondary,
			[Event.Activated] = function()
				local nextMode: KeybindMode = if props.value.Mode == "Hold" then "Toggle" else "Hold"
				props.onChange({ Key = props.value.Key, Mode = nextMode })
			end,
		}, e("UICorner", { CornerRadius = UDim.new(0, 4) })),
		e("TextButton", {
			Size = UDim2.fromOffset(70, 22),
			Position = UDim2.new(1, -78, 0.5, -11),
			BackgroundColor3 = if listening then props.theme.AccentSoft else props.theme.BgInput,
			BorderSizePixel = 0,
			Font = Enum.Font.Code,
			Text = if listening then "..." else Utils.FormatKey(props.value.Key),
			TextSize = 11,
			TextColor3 = props.theme.Accent,
			[Event.Activated] = function()
				setListening(not listening)
			end,
		}, e("UICorner", { CornerRadius = UDim.new(0, 4) }))
	)
end

function Components.ToastCenter(props: { toasts: { ToastItem }, theme: ThemePalette })
	local items: { any } = {
		e("UIListLayout", {
			key = "lay",
			VerticalAlignment = Enum.VerticalAlignment.Bottom,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			Padding = UDim.new(0, 6),
		}),
	}
	for _, t in ipairs(props.toasts) do
		local barColor = if t.Kind == "Success" then props.theme.Success
			elseif t.Kind == "Warning" then props.theme.Warning
			elseif t.Kind == "Error" then props.theme.Danger
			else props.theme.Accent
		table.insert(items, e("Frame", {
			key = "toast_" .. tostring(t.Id),
			Size = UDim2.fromOffset(270, 48),
			BackgroundColor3 = props.theme.BgSurface,
			BackgroundTransparency = 0.05,
			BorderSizePixel = 0,
		},
			e("UICorner", { CornerRadius = UDim.new(0, 6) }),
			e("UIStroke", { Color = props.theme.Border, Thickness = 1 }),
			e("Frame", {
				Size = UDim2.new(0, 3, 1, -12),
				Position = UDim2.fromOffset(6, 6),
				BackgroundColor3 = barColor,
				BorderSizePixel = 0,
			}, e("UICorner", { CornerRadius = UDim.new(1, 0) })),
			e("TextLabel", {
				Size = UDim2.new(1, -24, 0, 18),
				Position = UDim2.fromOffset(16, 6),
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamBold,
				Text = t.Title,
				TextSize = 11,
				TextColor3 = props.theme.TextPrimary,
				TextXAlignment = Enum.TextXAlignment.Left,
			}),
			e("TextLabel", {
				Size = UDim2.new(1, -24, 0, 16),
				Position = UDim2.fromOffset(16, 24),
				BackgroundTransparency = 1,
				Font = Enum.Font.Gotham,
				Text = t.Message,
				TextSize = 10,
				TextColor3 = props.theme.TextSecondary,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
			})
		))
	end
	return e("Frame", {
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -16, 1, -16),
		Size = UDim2.fromOffset(280, 300),
		BackgroundTransparency = 1,
		ZIndex = 60,
	}, items)
end

function Components.ActionButton(props: {
	label: string,
	onClick: () -> (),
	theme: ThemePalette,
	tone: ("Default" | "Accent" | "Danger")?,
	size: UDim2?,
	layoutOrder: number?,
})
	local hovered, setHovered = useState(false)
	local tone = props.tone or "Default"
	local bg = if tone == "Accent" then props.theme.Accent
		elseif tone == "Danger" then (if hovered then props.theme.Danger else Color3.fromRGB(36, 18, 22))
		elseif hovered then props.theme.BgHover
		else props.theme.BgControl
	local border = if tone == "Accent" then props.theme.Accent
		elseif tone == "Danger" then props.theme.Danger
		else props.theme.Border
	local textColor = if tone == "Accent" or (tone == "Danger" and hovered) then Color3.new(1, 1, 1)
		elseif tone == "Danger" then props.theme.Danger
		else props.theme.TextPrimary

	return e("TextButton", {
		Size = props.size or UDim2.new(1, 0, 0, 34),
		BackgroundColor3 = bg,
		BackgroundTransparency = if tone == "Accent" and hovered then 0.12 else 0,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Font = Enum.Font.GothamBold,
		Text = props.label,
		TextSize = 11,
		TextColor3 = textColor,
		LayoutOrder = props.layoutOrder or 1,
		[Event.MouseEnter] = function() setHovered(true) end,
		[Event.MouseLeave] = function() setHovered(false) end,
		[Event.Activated] = props.onClick,
	},
		e("UICorner", { CornerRadius = UDim.new(0, 6) }),
		e("UIStroke", { Color = border, Thickness = 1, Transparency = if tone == "Danger" and not hovered then 0.45 else 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border })
	)
end

function Components.ConfigPanel(props: {
	coreEngine: any,
	config: EngineConfig,
	onApplyConfig: (EngineConfig) -> (),
	onNotify: (string, string, ToastKind) -> (),
	onUnload: (() -> ())?,
	theme: ThemePalette,
})
	local selected, setSelected = useState(props.coreEngine.ConfigManager:GetActiveProfileName())
	local jsonText, setJsonText = useState(function()
		return props.coreEngine.ConfigManager:ExportJson()
	end)

	local function profileBtn(label: string, order: number, tone: ("Default" | "Accent")?, onClick: () -> ())
		return e(Components.ActionButton, {
			key = "btn_" .. label, label = label, tone = tone, size = UDim2.new(0.25, -5, 0, 30), layoutOrder = order, theme = props.theme, onClick = onClick,
		})
	end

	return e("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1 },
		e("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
		e(Components.SectionHeader, { title = "Profile Management", theme = props.theme, layoutOrder = 1 }),
		e(Components.DropdownRow, {
			label = "Active Profile", value = selected, options = { "Default", "Legit", "Rage", "Custom" },
			onChange = function(v: string) setSelected(v) end, theme = props.theme, layoutOrder = 2,
		}),
		e("Frame", { Size = UDim2.new(1, 0, 0, 32), BackgroundTransparency = 1, LayoutOrder = 3 },
			e("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }),
			profileBtn("Save", 1, "Accent", function()
				props.coreEngine.ConfigManager:SetConfig(props.config)
				local ok, msg = props.coreEngine.ConfigManager:SaveProfile(selected)
				props.onNotify("Config", msg, if ok then "Success" else "Error")
			end),
			profileBtn("Load", 2, nil, function()
				local loaded, msg = props.coreEngine.ConfigManager:LoadProfile(selected)
				props.onApplyConfig(loaded)
				setJsonText(props.coreEngine.ConfigManager:ExportJson())
				props.onNotify("Config", msg, "Info")
			end),
			profileBtn("Export", 3, nil, function()
				props.coreEngine.ConfigManager:SetConfig(props.config)
				local out = props.coreEngine.ConfigManager:ExportJson()
				setJsonText(out)
				local copied = Utils.TryClipboard(out)
				props.onNotify("Export", if copied then "Đã copy JSON vào Clipboard" else "Đã xuất JSON vào ô bên dưới", "Success")
			end),
			profileBtn("Import", 4, nil, function()
				local ok, nextCfg, msg = props.coreEngine.ConfigManager:ImportJson(jsonText)
				if ok and nextCfg then
					props.onApplyConfig(nextCfg)
					props.onNotify("Import", msg, "Success")
				else
					props.onNotify("Import", msg, "Error")
				end
			end)
		),
		e(Components.SectionHeader, { title = "JSON Data", theme = props.theme, layoutOrder = 4 }),
		e("TextBox", {
			Size = UDim2.new(1, 0, 0, 110), BackgroundColor3 = props.theme.BgInput, BorderSizePixel = 0,
			Font = Enum.Font.Code, Text = jsonText, TextSize = 10, TextColor3 = props.theme.TextSecondary,
			TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top,
			TextWrapped = true, MultiLine = true, ClearTextOnFocus = false, LayoutOrder = 5,
			[Change.Text] = function(box: TextBox) setJsonText(box.Text) end,
		},
			e("UICorner", { CornerRadius = UDim.new(0, 6) }),
			e("UIStroke", { Color = props.theme.Border, Thickness = 1 }),
			e("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8), PaddingTop = UDim.new(0, 6) })
		),
		if props.onUnload then e(Components.ActionButton, {
			key = "btn_Unload", label = "Unload Script (Dọn sạch)", tone = "Danger", onClick = props.onUnload, theme = props.theme, layoutOrder = 6,
		}) else nil
	)
end

return Components
