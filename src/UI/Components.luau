--!strict
--[=[
	UI/Components.luau
	Bộ React-Lua Component tái sử dụng phong cách Rayfield / Fluent UI / Orion / Sirius.
]=]

local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CyberXFolder = ReplicatedStorage:WaitForChild("CyberX")
local SharedFolder = CyberXFolder:WaitForChild("Shared")
local Types = require(SharedFolder:WaitForChild("Types"))

export type PropsTable = Types.PropsTable
export type RefObject<T> = Types.RefObject<T>
export type RefCallback = Types.RefCallback
export type RefValue = Types.RefValue
export type CleanupFn = Types.CleanupFn
export type EffectCallback = Types.EffectCallback
export type EventMarker = Types.EventMarker
export type ChangeMarker = Types.ChangeMarker
export type FragmentSymbol = Types.FragmentSymbol
export type RefSymbol = Types.RefSymbol
export type ReactElement = Types.ReactElement
export type MountHandle = Types.MountHandle
export type MiniReactAPI = Types.MiniReactAPI

export type ThemeId = Types.ThemeId
export type KeybindMode = Types.KeybindMode
export type ToastKind = Types.ToastKind
export type TabId = Types.TabId
export type ProfileName = Types.ProfileName
export type FOVPositionMode = Types.FOVPositionMode
export type TargetPartMode = Types.TargetPartMode
export type TargetPriorityMode = Types.TargetPriorityMode
export type HitboxPartMode = Types.HitboxPartMode
export type TracerOriginMode = Types.TracerOriginMode
export type ChamsDepthMode = Types.ChamsDepthMode
export type KeybindSetting = Types.KeybindSetting
export type ThemePalette = Types.ThemePalette
export type EngineConfig = Types.EngineConfig
export type ToastItem = Types.ToastItem
export type PerformanceMetrics = Types.PerformanceMetrics
export type FastConnection = Types.FastConnection
export type FastSignal<T...> = Types.FastSignal<T...>
export type EventBus = Types.EventBus
export type ConfigManager = Types.ConfigManager
export type PerformanceMonitor = Types.PerformanceMonitor
export type CoreEngine = Types.CoreEngine
export type LockedTargetSnapshot = Types.LockedTargetSnapshot
export type CombatState = Types.CombatState
export type CombatEngine = Types.CombatEngine
export type TelemetryEngine = Types.TelemetryEngine


local EngineFolder = CyberXFolder:WaitForChild("Engine")
local MiniReact = require(EngineFolder:WaitForChild("MiniReact"))
local Core = require(EngineFolder:WaitForChild("Core"))
local React = MiniReact

local FeatureCatalog = require(script.Parent:WaitForChild("FeatureCatalog"))
type TabMeta = FeatureCatalog.TabMeta

local math_clamp = math.clamp
local math_floor = math.floor
local math_max = math.max
local math_min = math.min
local string_format = string.format
local string_lower = string.lower
local string_find = string.find
local string_gsub = string.gsub
local table_insert = table.insert
local task_defer = task.defer
local task_delay = task.delay
local os_clock = os.clock
local ipairs = ipairs
local tonumber = tonumber
local tostring = tostring
local pcall = pcall

local createElement = React.createElement
local useState = React.useState
local useEffect = React.useEffect
local useRef = React.useRef
local useMemo = React.useMemo
local useCallback = React.useCallback
local Event = React.Event
local Change = React.Change
local Fragment = React.Fragment

local TWEEN_FAST = TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local TWEEN_SMOOTH = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local TWEEN_SLIDER = TweenInfo.new(0.07, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local TWEEN_TOAST = TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local TWEEN_WINDOW = TweenInfo.new(0.24, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

local function playTween(instance: Instance, info: TweenInfo, goals: { [string]: any }): Tween
	local tween = TweenService:Create(instance, info, goals)
	tween:Play()
	return tween
end

local function StatusBadge(props: {
	text: string,
	color: Color3,
	textColor: Color3?,
	layoutOrder: number?,
}): ReactElement
	return createElement("Frame", {
		AutomaticSize = Enum.AutomaticSize.X,
		Size = UDim2.fromOffset(0, 18),
		BackgroundColor3 = props.color,
		BackgroundTransparency = 0.82,
		BorderSizePixel = 0,
		LayoutOrder = props.layoutOrder or 1,
	},
		createElement("UICorner", { CornerRadius = UDim.new(0, 5) }),
		createElement("UIStroke", {
			Color = props.color,
			Thickness = 1,
			Transparency = 0.55,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		}),
		createElement("UIPadding", {
			PaddingLeft = UDim.new(0, 6),
			PaddingRight = UDim.new(0, 6),
		}),
		createElement("TextLabel", {
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.new(0, 0, 1, 0),
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamBold,
			Text = props.text,
			TextSize = 10,
			TextColor3 = props.textColor or props.color,
		})
	)
end

local function SectionHeader(props: {
	title: string,
	theme: ThemePalette,
	layoutOrder: number,
}): ReactElement
	return createElement("Frame", {
		Size = UDim2.new(1, 0, 0, 24),
		BackgroundTransparency = 1,
		LayoutOrder = props.layoutOrder,
	},
		createElement("Frame", {
			AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 0, 0.5, 0),
			Size = UDim2.fromOffset(3, 13),
			BackgroundColor3 = props.theme.Accent,
			BorderSizePixel = 0,
		},
			createElement("UICorner", { CornerRadius = UDim.new(1, 0) })
		),
		createElement("TextLabel", {
			Position = UDim2.fromOffset(10, 0),
			Size = UDim2.new(1, -10, 1, 0),
			BackgroundTransparency = 1,
			Font = Enum.Font.GothamBold,
			Text = string.upper(props.title),
			TextSize = 11,
			TextColor3 = props.theme.TextSecondary,
			TextXAlignment = Enum.TextXAlignment.Left,
		})
	)
end

local function ActionButton(props: {
	text: string,
	onClick: () -> (),
	theme: ThemePalette,
	variant: ("Primary" | "Secondary" | "Danger")?,
	size: UDim2?,
	layoutOrder: number?,
}): ReactElement
	local hovered, setHovered = useState(false)
	local variant = props.variant or "Secondary"

	local bgColor = props.theme.BgCard
	local borderColor = props.theme.BorderSubtle
	local textColor = props.theme.TextPrimary

	if variant == "Primary" then
		bgColor = if hovered then props.theme.AccentHover else props.theme.Accent
		borderColor = props.theme.AccentHover
		textColor = Color3.new(1, 1, 1)
	elseif variant == "Danger" then
		bgColor = if hovered then props.theme.Danger else Color3.fromRGB(58, 22, 26)
		borderColor = props.theme.Danger
		textColor = if hovered then Color3.new(1, 1, 1) else props.theme.Danger
	else
		bgColor = if hovered then props.theme.BgCardHover else props.theme.BgSurface
	end

	return createElement("TextButton", {
		Size = props.size or UDim2.fromOffset(120, 30),
		BackgroundColor3 = bgColor,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Font = Enum.Font.GothamBold,
		Text = props.text,
		TextSize = 11,
		TextColor3 = textColor,
		LayoutOrder = props.layoutOrder or 1,
		[Event.MouseEnter] = function()
			setHovered(true)
		end,
		[Event.MouseLeave] = function()
			setHovered(false)
		end,
		[Event.Activated] = function()
			props.onClick()
		end,
	},
		createElement("UICorner", { CornerRadius = UDim.new(0, 7) }),
		createElement("UIStroke", {
			Color = borderColor,
			Thickness = 1,
			Transparency = 0.35,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		})
	)
end

-- Component 1: ToggleSwitch
local function ToggleSwitch(props: {
	label: string,
	description: string?,
	value: boolean,
	onChanged: (newValue: boolean) -> (),
	theme: ThemePalette,
	badge: string?,
	tabTag: string?,
	layoutOrder: number?,
}): ReactElement
	local hovered, setHovered = useState(false)
	local trackRef = useRef(nil :: Frame?)
	local thumbRef = useRef(nil :: Frame?)
	local initialTrackColorRef = useRef(if props.value then props.theme.Accent else props.theme.BgInput)
	local initialThumbPosRef = useRef(if props.value then UDim2.new(1, -19, 0.5, 0) else UDim2.new(0, 3, 0.5, 0))
	local initialThumbColorRef = useRef(if props.value then Color3.new(1, 1, 1) else props.theme.TextSecondary)

	useEffect(function()
		local track = trackRef.current
		local thumb = thumbRef.current
		if track ~= nil and thumb ~= nil then
			local targetTrackColor = if props.value then props.theme.Accent else props.theme.BgInput
			local targetThumbPos = if props.value then UDim2.new(1, -19, 0.5, 0) else UDim2.new(0, 3, 0.5, 0)
			local targetThumbColor = if props.value then Color3.new(1, 1, 1) else props.theme.TextSecondary

			playTween(track, TWEEN_SMOOTH, { BackgroundColor3 = targetTrackColor })
			playTween(thumb, TWEEN_SMOOTH, {
				Position = targetThumbPos,
				BackgroundColor3 = targetThumbColor,
			})
		end
		return nil
	end, { props.value, props.theme.Id })

	return createElement("TextButton", {
		Size = UDim2.new(1, 0, 0, if props.description ~= nil and props.description ~= "" then 56 else 44),
		BackgroundColor3 = if hovered then props.theme.BgCardHover else props.theme.BgCard,
		BackgroundTransparency = 0.12,
		BorderSizePixel = 0,
		AutoButtonColor = false,
		Text = "",
		LayoutOrder = props.layoutOrder or 1,
		[Event.MouseEnter] = function()
			setHovered(true)
		end,
		[Event.MouseLeave] = function()
			setHovered(false)
		end,
		[Event.Activated] = function()
			props.onChanged(not props.value)
		end,
	},
		createElement("UICorner", { CornerRadius = UDim.new(0, 9) }),
		createElement("UIStroke", {
			Color = if props.value then props.theme.Accent else props.theme.BorderSubtle,
			Thickness = 1,
			Transparency = if props.value then 0.55 else 0.25,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		}),
		createElement("UIPadding", {
			PaddingLeft = UDim.new(0, 12),
			PaddingRight = UDim.new(0, 12),
			PaddingTop = UDim.new(0, 8),
			PaddingBottom = UDim.new(0, 8),
		}),
		createElement("Frame", {
			Size = UDim2.new(1, -60, 1, 0),
			BackgroundTransparency = 1,
		},
			createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 3),
			}),
			createElement("Frame", {
				Size = UDim2.new(1, 0, 0, 18),
				BackgroundTransparency = 1,
				LayoutOrder = 1,
			},
				createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					SortOrder = Enum.SortOrder.LayoutOrder,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					Padding = UDim.new(0, 6),
				}),
				createElement("TextLabel", {
					AutomaticSize = Enum.AutomaticSize.X,
					Size = UDim2.new(0, 0, 1, 0),
					BackgroundTransparency = 1,
					Font = Enum.Font.GothamMedium,
					Text = props.label,
					TextSize = 13,
					TextColor3 = props.theme.TextPrimary,
					TextXAlignment = Enum.TextXAlignment.Left,
					LayoutOrder = 1,
				}),
				if props.badge ~= nil
					then createElement(StatusBadge, {
						text = props.badge,
						color = props.theme.Accent,
						layoutOrder = 2,
					})
					else nil,
				if props.tabTag ~= nil
					then createElement(StatusBadge, {
						text = props.tabTag,
						color = props.theme.TextMuted,
						textColor = props.theme.TextSecondary,
						layoutOrder = 3,
					})
					else nil
			),
			if props.description ~= nil and props.description ~= ""
				then createElement("TextLabel", {
					Size = UDim2.new(1, 0, 0, 14),
					BackgroundTransparency = 1,
					Font = Enum.Font.Gotham,
					Text = props.description,
					TextSize = 11,
					TextColor3 = props.theme.TextMuted,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
					LayoutOrder = 2,
				})
				else nil
		),
		createElement("Frame", {
			ref = trackRef,
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			Size = UDim2.fromOffset(44, 22),
			BackgroundColor3 = initialTrackColorRef.current,
			BorderSizePixel = 0,
		},
			createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
			createElement("UIStroke", {
				Color = if props.value then props.theme.AccentHover else props.theme.Border,
				Thickness = 1,
				Transparency = 0.35,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			}),
			createElement("Frame", {
				ref = thumbRef,
				AnchorPoint = Vector2.new(0, 0.5),
				Position = initialThumbPosRef.current,
				Size = UDim2.fromOffset(16, 16),
				BackgroundColor3 = initialThumbColorRef.current,
				BorderSizePixel = 0,
			},
				createElement("UICorner", { CornerRadius = UDim.new(1, 0) })
			)
		)
	)
end

-- Component 2: ProSlider (Kéo mượt + Click nhập số trực tiếp)
local function snapSliderValue(raw: number, minVal: number, maxVal: number, stepVal: number, decimals: number): number
	local clamped = math_clamp(raw, minVal, maxVal)
	local snapped = minVal + math_floor((clamped - minVal) / stepVal + 0.5) * stepVal
	snapped = math_clamp(snapped, minVal, maxVal)
	local mult = 10 ^ decimals
	return math_floor(snapped * mult + 0.5) / mult
end

local function formatSliderText(val: number, decimals: number, suffix: string): string
	local fmt = string_format("%%.%df%s", decimals, suffix)
	return string_format(fmt, val)
end

local function ProSlider(props: {
	label: string,
	description: string?,
	value: number,
	min: number,
	max: number,
	step: number?,
	decimals: number?,
	suffix: string?,
	onChanged: (newValue: number) -> (),
	theme: ThemePalette,
	tabTag: string?,
	layoutOrder: number?,
}): ReactElement
	local stepVal = props.step or 1
	local decimals = props.decimals or 0
	local suffix = props.suffix or ""

	local hovered, setHovered = useState(false)
	local isDragging, setIsDragging = useState(false)
	local isEditing, setIsEditing = useState(false)
	local editText, setEditText = useState("")

	local trackRef = useRef(nil :: Frame?)
	local fillRef = useRef(nil :: Frame?)
	local knobRef = useRef(nil :: Frame?)
	local inputBoxRef = useRef(nil :: TextBox?)

	local latestPropsRef = useRef(props)
	latestPropsRef.current = props

	local ratio = if props.max > props.min
		then math_clamp((props.value - props.min) / (props.max - props.min), 0, 1)
		else 0
	local initialRatioRef = useRef(ratio)

	useEffect(function()
		local fill = fillRef.current
		local knob = knobRef.current
		if fill ~= nil and knob ~= nil then
			playTween(fill, TWEEN_SLIDER, { Size = UDim2.new(ratio, 0, 1, 0) })
			playTween(knob, TWEEN_SLIDER, { Position = UDim2.new(ratio, 0, 0.5, 0) })
		end
		return nil
	end, { ratio })

	useEffect(function()
		if isEditing then
			local box = inputBoxRef.current
			if box ~= nil then
				task_defer(function()
					if inputBoxRef.current ~= nil then
						inputBoxRef.current:CaptureFocus()
						inputBoxRef.current.SelectionStart = 1
						inputBoxRef.current.CursorPosition = #inputBoxRef.current.Text + 1
					end
				end)
			end
		end
		return nil
	end, { isEditing })

	useEffect(function()
		if not isDragging then
			return nil
		end

		local function updateFromScreenX(screenX: number)
			local track = trackRef.current
			if track == nil then
				return
			end
			local absX = track.AbsolutePosition.X
			local absWidth = math_max(track.AbsoluteSize.X, 1)
			local alpha = math_clamp((screenX - absX) / absWidth, 0, 1)
			local p = latestPropsRef.current
			local rawVal = p.min + alpha * (p.max - p.min)
			local nextVal = snapSliderValue(rawVal, p.min, p.max, p.step or 1, p.decimals or 0)
			if nextVal ~= p.value then
				p.onChanged(nextVal)
			end
		end

		local connChanged = UserInputService.InputChanged:Connect(function(input: InputObject)
			if input.UserInputType == Enum.UserInputType.MouseMovement
				or input.UserInputType == Enum.UserInputType.Touch then
				updateFromScreenX(input.Position.X)
			end
		end)

		local connEnded = UserInputService.InputEnded:Connect(function(input: InputObject)
			if input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch then
				setIsDragging(false)
			end
		end)

		local connFocusLost = UserInputService.WindowFocusReleased:Connect(function()
			setIsDragging(false)
		end)

		return function()
			connChanged:Disconnect()
			connEnded:Disconnect()
			connFocusLost:Disconnect()
		end
	end, { isDragging })

	local hasDesc = props.description ~= nil and props.description ~= ""

	return createElement("Frame", {
		Size = UDim2.new(1, 0, 0, if hasDesc then 74 else 60),
		BackgroundColor3 = if hovered or isDragging then props.theme.BgCardHover else props.theme.BgCard,
		BackgroundTransparency = 0.12,
		BorderSizePixel = 0,
		LayoutOrder = props.layoutOrder or 1,
		[Event.MouseEnter] = function()
			setHovered(true)
		end,
		[Event.MouseLeave] = function()
			setHovered(false)
		end,
	},
		createElement("UICorner", { CornerRadius = UDim.new(0, 9) }),
		createElement("UIStroke", {
			Color = if isDragging then props.theme.Accent else props.theme.BorderSubtle,
			Thickness = 1,
			Transparency = if isDragging then 0.35 else 0.25,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		}),
		createElement("UIPadding", {
			PaddingLeft = UDim.new(0, 12),
			PaddingRight = UDim.new(0, 12),
			PaddingTop = UDim.new(0, 8),
			PaddingBottom = UDim.new(0, 10),
		}),
		createElement("Frame", {
			Size = UDim2.new(1, 0, 0, 22),
			BackgroundTransparency = 1,
		},
			createElement("Frame", {
				Size = UDim2.new(1, -92, 1, 0),
				BackgroundTransparency = 1,
			},
				createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					SortOrder = Enum.SortOrder.LayoutOrder,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					Padding = UDim.new(0, 6),
				}),
				createElement("TextLabel", {
					AutomaticSize = Enum.AutomaticSize.X,
					Size = UDim2.new(0, 0, 1, 0),
					BackgroundTransparency = 1,
					Font = Enum.Font.GothamMedium,
					Text = props.label,
					TextSize = 13,
					TextColor3 = props.theme.TextPrimary,
					TextXAlignment = Enum.TextXAlignment.Left,
					LayoutOrder = 1,
				}),
				if props.tabTag ~= nil
					then createElement(StatusBadge, {
						text = props.tabTag,
						color = props.theme.TextMuted,
						textColor = props.theme.TextSecondary,
						layoutOrder = 2,
					})
					else nil
			),
			if isEditing
				then createElement("TextBox", {
					key = "val_edit",
					ref = inputBoxRef,
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, 0, 0.5, 0),
					Size = UDim2.fromOffset(82, 22),
					BackgroundColor3 = props.theme.BgInput,
					BorderSizePixel = 0,
					Font = Enum.Font.Code,
					Text = editText,
					TextSize = 12,
					TextColor3 = props.theme.AccentHover,
					ClearTextOnFocus = false,
					[Change.Text] = function(box: TextBox)
						setEditText(box.Text)
					end,
					[Event.FocusLost] = function(_box: TextBox, _enterPressed: boolean)
						local rawText = if inputBoxRef.current ~= nil then inputBoxRef.current.Text else editText
						local parsed = tonumber(rawText)
						if parsed ~= nil then
							local snapped = snapSliderValue(parsed, props.min, props.max, stepVal, decimals)
							props.onChanged(snapped)
						end
						setIsEditing(false)
					end,
				},
					createElement("UICorner", { CornerRadius = UDim.new(0, 6) }),
					createElement("UIStroke", {
						Color = props.theme.Accent,
						Thickness = 1,
						ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
					})
				)
				else createElement("TextButton", {
					key = "val_btn",
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, 0, 0.5, 0),
					Size = UDim2.fromOffset(82, 22),
					BackgroundColor3 = props.theme.BgInput,
					BorderSizePixel = 0,
					AutoButtonColor = false,
					Font = Enum.Font.Code,
					Text = formatSliderText(props.value, decimals, suffix),
					TextSize = 12,
					TextColor3 = props.theme.AccentHover,
					[Event.Activated] = function()
						setEditText(tostring(props.value))
						setIsEditing(true)
					end,
				},
					createElement("UICorner", { CornerRadius = UDim.new(0, 6) }),
					createElement("UIStroke", {
						Color = props.theme.BorderSubtle,
						Thickness = 1,
						ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
					})
				)
		),
		if hasDesc
			then createElement("TextLabel", {
				Position = UDim2.fromOffset(0, 23),
				Size = UDim2.new(1, 0, 0, 14),
				BackgroundTransparency = 1,
				Font = Enum.Font.Gotham,
				Text = props.description,
				TextSize = 11,
				TextColor3 = props.theme.TextMuted,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
			})
			else nil,
		createElement("Frame", {
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 0, 1, 0),
			Size = UDim2.new(1, 0, 0, 18),
			BackgroundTransparency = 1,
			Active = true,
			[Event.InputBegan] = function(_rbx: Instance, input: InputObject)
				if input.UserInputType == Enum.UserInputType.MouseButton1
					or input.UserInputType == Enum.UserInputType.Touch then
					local track = trackRef.current
					if track ~= nil then
						local absX = track.AbsolutePosition.X
						local absWidth = math_max(track.AbsoluteSize.X, 1)
						local alpha = math_clamp((input.Position.X - absX) / absWidth, 0, 1)
						local rawVal = props.min + alpha * (props.max - props.min)
						local snapped = snapSliderValue(rawVal, props.min, props.max, stepVal, decimals)
						if snapped ~= props.value then
							props.onChanged(snapped)
						end
					end
					setIsDragging(true)
				end
			end,
		},
			createElement("Frame", {
				ref = trackRef,
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 0, 0.5, 0),
				Size = UDim2.new(1, 0, 0, 6),
				BackgroundColor3 = props.theme.BgInput,
				BorderSizePixel = 0,
			},
				createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
				createElement("Frame", {
					ref = fillRef,
					Size = UDim2.new(initialRatioRef.current, 0, 1, 0),
					BackgroundColor3 = props.theme.Accent,
					BorderSizePixel = 0,
				},
					createElement("UICorner", { CornerRadius = UDim.new(1, 0) })
				),
				createElement("Frame", {
					ref = knobRef,
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.new(initialRatioRef.current, 0, 0.5, 0),
					Size = UDim2.fromOffset(if isDragging then 16 else 14, if isDragging then 16 else 14),
					BackgroundColor3 = Color3.new(1, 1, 1),
					BorderSizePixel = 0,
					ZIndex = 2,
				},
					createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
					createElement("UIStroke", {
						Color = props.theme.Accent,
						Thickness = 2,
						ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
					})
				)
			)
		)
	)
end

-- Component 3: Dropdown (Accordion nội tuyến không xung đột ZIndex)
local function Dropdown(props: {
	label: string,
	description: string?,
	options: { string },
	value: string,
	onChanged: (selected: string) -> (),
	theme: ThemePalette,
	badge: string?,
	tabTag: string?,
	layoutOrder: number?,
}): ReactElement
	local isOpen, setIsOpen = useState(false)
	local hovered, setHovered = useState(false)
	local chevronRef = useRef(nil :: TextLabel?)

	useEffect(function()
		local chevron = chevronRef.current
		if chevron ~= nil then
			playTween(chevron, TWEEN_FAST, { Rotation = if isOpen then 180 else 0 })
		end
		return nil
	end, { isOpen })

	local headerHeight = if props.description ~= nil and props.description ~= "" then 56 else 44
	local optionItemHeight = 30
	local listContentHeight = #props.options * optionItemHeight + math_max(#props.options - 1, 0) * 4 + 12
	local maxListHeight = math_min(listContentHeight, 162)
	local totalHeight = if isOpen then headerHeight + maxListHeight + 6 else headerHeight

	local optionChildren: { ReactElement } = {
		createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 4),
		}),
		createElement("UIPadding", {
			PaddingTop = UDim.new(0, 6),
			PaddingBottom = UDim.new(0, 6),
			PaddingLeft = UDim.new(0, 6),
			PaddingRight = UDim.new(0, 6),
		}),
	}

	for idx, optionText in ipairs(props.options) do
		local isSelected = optionText == props.value
		table_insert(optionChildren, createElement("TextButton", {
			key = "opt_" .. tostring(idx) .. "_" .. optionText,
			Size = UDim2.new(1, 0, 0, optionItemHeight),
			BackgroundColor3 = if isSelected then props.theme.AccentSoft else props.theme.BgSurface,
			BackgroundTransparency = if isSelected then 0.2 else 0.15,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Text = "",
			LayoutOrder = idx,
			[Event.Activated] = function()
				props.onChanged(optionText)
				setIsOpen(false)
			end,
		},
			createElement("UICorner", { CornerRadius = UDim.new(0, 6) }),
			if isSelected
				then createElement("UIStroke", {
					Color = props.theme.Accent,
					Thickness = 1,
					Transparency = 0.35,
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				})
				else nil,
			createElement("UIPadding", {
				PaddingLeft = UDim.new(0, 10),
				PaddingRight = UDim.new(0, 10),
			}),
			createElement("TextLabel", {
				Size = UDim2.new(1, -22, 1, 0),
				BackgroundTransparency = 1,
				Font = if isSelected then Enum.Font.GothamBold else Enum.Font.Gotham,
				Text = optionText,
				TextSize = 12,
				TextColor3 = if isSelected then props.theme.TextPrimary else props.theme.TextSecondary,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
			}),
			createElement("TextLabel", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, 0, 0.5, 0),
				Size = UDim2.fromOffset(18, 18),
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamBold,
				Text = if isSelected then "✓" else "",
				TextSize = 12,
				TextColor3 = props.theme.AccentHover,
			})
		))
	end

	return createElement("Frame", {
		Size = UDim2.new(1, 0, 0, totalHeight),
		BackgroundColor3 = if hovered and not isOpen then props.theme.BgCardHover else props.theme.BgCard,
		BackgroundTransparency = 0.12,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		LayoutOrder = props.layoutOrder or 1,
	},
		createElement("UICorner", { CornerRadius = UDim.new(0, 9) }),
		createElement("UIStroke", {
			Color = if isOpen then props.theme.Accent else props.theme.BorderSubtle,
			Thickness = 1,
			Transparency = if isOpen then 0.4 else 0.25,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		}),
		createElement("TextButton", {
			Size = UDim2.new(1, 0, 0, headerHeight),
			BackgroundTransparency = 1,
			AutoButtonColor = false,
			Text = "",
			[Event.MouseEnter] = function()
				setHovered(true)
			end,
			[Event.MouseLeave] = function()
				setHovered(false)
			end,
			[Event.Activated] = function()
				setIsOpen(function(prev)
					return not prev
				end)
			end,
		},
			createElement("UIPadding", {
				PaddingLeft = UDim.new(0, 12),
				PaddingRight = UDim.new(0, 12),
			}),
			createElement("Frame", {
				Size = UDim2.new(1, -166, 1, 0),
				BackgroundTransparency = 1,
			},
				createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					SortOrder = Enum.SortOrder.LayoutOrder,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					Padding = UDim.new(0, 3),
				}),
				createElement("Frame", {
					Size = UDim2.new(1, 0, 0, 18),
					BackgroundTransparency = 1,
					LayoutOrder = 1,
				},
					createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Horizontal,
						SortOrder = Enum.SortOrder.LayoutOrder,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						Padding = UDim.new(0, 6),
					}),
					createElement("TextLabel", {
						AutomaticSize = Enum.AutomaticSize.X,
						Size = UDim2.new(0, 0, 1, 0),
						BackgroundTransparency = 1,
						Font = Enum.Font.GothamMedium,
						Text = props.label,
						TextSize = 13,
						TextColor3 = props.theme.TextPrimary,
						TextXAlignment = Enum.TextXAlignment.Left,
						LayoutOrder = 1,
					}),
					if props.badge ~= nil
						then createElement(StatusBadge, {
							text = props.badge,
							color = props.theme.Accent,
							layoutOrder = 2,
						})
						else nil,
					if props.tabTag ~= nil
						then createElement(StatusBadge, {
							text = props.tabTag,
							color = props.theme.TextMuted,
							textColor = props.theme.TextSecondary,
							layoutOrder = 3,
						})
						else nil
				),
				if props.description ~= nil and props.description ~= ""
					then createElement("TextLabel", {
						Size = UDim2.new(1, 0, 0, 14),
						BackgroundTransparency = 1,
						Font = Enum.Font.Gotham,
						Text = props.description,
						TextSize = 11,
						TextColor3 = props.theme.TextMuted,
						TextXAlignment = Enum.TextXAlignment.Left,
						TextTruncate = Enum.TextTruncate.AtEnd,
						LayoutOrder = 2,
					})
					else nil
			),
			createElement("Frame", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, 0, 0.5, 0),
				Size = UDim2.fromOffset(156, 26),
				BackgroundColor3 = props.theme.BgInput,
				BorderSizePixel = 0,
			},
				createElement("UICorner", { CornerRadius = UDim.new(0, 7) }),
				createElement("UIStroke", {
					Color = if isOpen then props.theme.Accent else props.theme.BorderSubtle,
					Thickness = 1,
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				}),
				createElement("UIPadding", {
					PaddingLeft = UDim.new(0, 9),
					PaddingRight = UDim.new(0, 8),
				}),
				createElement("TextLabel", {
					Size = UDim2.new(1, -18, 1, 0),
					BackgroundTransparency = 1,
					Font = Enum.Font.GothamMedium,
					Text = props.value,
					TextSize = 11,
					TextColor3 = props.theme.TextPrimary,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
				}),
				createElement("TextLabel", {
					ref = chevronRef,
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, 0, 0.5, 0),
					Size = UDim2.fromOffset(14, 14),
					BackgroundTransparency = 1,
					Font = Enum.Font.GothamBold,
					Text = "▾",
					TextSize = 12,
					TextColor3 = props.theme.AccentHover,
				})
			)
		),
		if isOpen
			then createElement("ScrollingFrame", {
				Position = UDim2.new(0, 8, 0, headerHeight),
				Size = UDim2.new(1, -16, 0, maxListHeight),
				BackgroundColor3 = props.theme.BgInput,
				BackgroundTransparency = 0.15,
				BorderSizePixel = 0,
				CanvasSize = UDim2.fromOffset(0, 0),
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				ScrollBarThickness = 3,
				ScrollBarImageColor3 = props.theme.Accent,
				ScrollingDirection = Enum.ScrollingDirection.Y,
			},
				createElement("UICorner", { CornerRadius = UDim.new(0, 7) }),
				createElement(Fragment, nil, optionChildren)
			)
			else nil
	)
end

-- Component 4: KeybindPicker
local function KeybindPicker(props: {
	label: string,
	description: string?,
	keyName: string,
	mode: KeybindMode,
	isActive: boolean?,
	onKeyChanged: (newKey: string) -> (),
	onModeChanged: (newMode: KeybindMode) -> (),
	onListeningChanged: ((listening: boolean) -> ())?,
	theme: ThemePalette,
	tabTag: string?,
	layoutOrder: number?,
}): ReactElement
	local isListening, setIsListening = useState(false)
	local hovered, setHovered = useState(false)

	local latestPropsRef = useRef(props)
	latestPropsRef.current = props

	useEffect(function()
		if latestPropsRef.current.onListeningChanged ~= nil then
			latestPropsRef.current.onListeningChanged(isListening)
		end
		if not isListening then
			return nil
		end

		local armed = false
		task_defer(function()
			armed = true
		end)

		local conn = UserInputService.InputBegan:Connect(function(input: InputObject)
			if not armed then
				return
			end
			if UserInputService:GetFocusedTextBox() ~= nil then
				return
			end

			local p = latestPropsRef.current
			if input.UserInputType == Enum.UserInputType.Keyboard then
				if input.KeyCode == Enum.KeyCode.Escape then
					setIsListening(false)
					return
				elseif input.KeyCode == Enum.KeyCode.Backspace or input.KeyCode == Enum.KeyCode.Delete then
					p.onKeyChanged("None")
					setIsListening(false)
					return
				elseif input.KeyCode ~= Enum.KeyCode.Unknown then
					p.onKeyChanged(input.KeyCode.Name)
					setIsListening(false)
					return
				end
			elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
				p.onKeyChanged("MouseButton2")
				setIsListening(false)
				return
			elseif input.UserInputType == Enum.UserInputType.MouseButton3 then
				p.onKeyChanged("MouseButton3")
				setIsListening(false)
				return
			end
		end)

		return function()
			conn:Disconnect()
			if latestPropsRef.current.onListeningChanged ~= nil then
				latestPropsRef.current.onListeningChanged(false)
			end
		end
	end, { isListening })

	local hasDesc = props.description ~= nil and props.description ~= ""

	return createElement("Frame", {
		Size = UDim2.new(1, 0, 0, if hasDesc then 56 else 44),
		BackgroundColor3 = if hovered then props.theme.BgCardHover else props.theme.BgCard,
		BackgroundTransparency = 0.12,
		BorderSizePixel = 0,
		LayoutOrder = props.layoutOrder or 1,
		[Event.MouseEnter] = function()
			setHovered(true)
		end,
		[Event.MouseLeave] = function()
			setHovered(false)
		end,
	},
		createElement("UICorner", { CornerRadius = UDim.new(0, 9) }),
		createElement("UIStroke", {
			Color = if isListening or props.isActive then props.theme.Accent else props.theme.BorderSubtle,
			Thickness = 1,
			Transparency = if isListening or props.isActive then 0.3 else 0.25,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		}),
		createElement("UIPadding", {
			PaddingLeft = UDim.new(0, 12),
			PaddingRight = UDim.new(0, 12),
		}),
		createElement("Frame", {
			Size = UDim2.new(1, -182, 1, 0),
			BackgroundTransparency = 1,
		},
			createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				Padding = UDim.new(0, 3),
			}),
			createElement("Frame", {
				Size = UDim2.new(1, 0, 0, 18),
				BackgroundTransparency = 1,
				LayoutOrder = 1,
			},
				createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					SortOrder = Enum.SortOrder.LayoutOrder,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					Padding = UDim.new(0, 6),
				}),
				if props.isActive
					then createElement("Frame", {
						Size = UDim2.fromOffset(7, 7),
						BackgroundColor3 = props.theme.Success,
						BorderSizePixel = 0,
						LayoutOrder = 0,
					},
						createElement("UICorner", { CornerRadius = UDim.new(1, 0) })
					)
					else nil,
				createElement("TextLabel", {
					AutomaticSize = Enum.AutomaticSize.X,
					Size = UDim2.new(0, 0, 1, 0),
					BackgroundTransparency = 1,
					Font = Enum.Font.GothamMedium,
					Text = props.label,
					TextSize = 13,
					TextColor3 = props.theme.TextPrimary,
					TextXAlignment = Enum.TextXAlignment.Left,
					LayoutOrder = 1,
				}),
				if props.tabTag ~= nil
					then createElement(StatusBadge, {
						text = props.tabTag,
						color = props.theme.TextMuted,
						textColor = props.theme.TextSecondary,
						layoutOrder = 2,
					})
					else nil
			),
			if hasDesc
				then createElement("TextLabel", {
					Size = UDim2.new(1, 0, 0, 14),
					BackgroundTransparency = 1,
					Font = Enum.Font.Gotham,
					Text = props.description,
					TextSize = 11,
					TextColor3 = props.theme.TextMuted,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
					LayoutOrder = 2,
				})
				else nil
		),
		createElement("Frame", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			Size = UDim2.fromOffset(174, 26),
			BackgroundTransparency = 1,
		},
			createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Right,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 6),
			}),
			createElement("TextButton", {
				Size = UDim2.fromOffset(56, 26),
				BackgroundColor3 = if props.mode == "Toggle" then props.theme.AccentSoft else props.theme.BgInput,
				BorderSizePixel = 0,
				AutoButtonColor = false,
				Font = Enum.Font.GothamBold,
				Text = props.mode,
				TextSize = 11,
				TextColor3 = if props.mode == "Toggle" then props.theme.AccentHover else props.theme.TextSecondary,
				LayoutOrder = 1,
				[Event.Activated] = function()
					local nextMode: KeybindMode = if props.mode == "Hold" then "Toggle" else "Hold"
					props.onModeChanged(nextMode)
				end,
			},
				createElement("UICorner", { CornerRadius = UDim.new(0, 6) }),
				createElement("UIStroke", {
					Color = if props.mode == "Toggle" then props.theme.Accent else props.theme.BorderSubtle,
					Thickness = 1,
					Transparency = 0.3,
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				})
			),
			createElement("TextButton", {
				Size = UDim2.fromOffset(112, 26),
				BackgroundColor3 = if isListening then props.theme.AccentSoft else props.theme.BgInput,
				BorderSizePixel = 0,
				AutoButtonColor = false,
				Font = Enum.Font.Code,
				Text = if isListening then "Nhấn phím..." else Core.FormatKeyDisplay(props.keyName),
				TextSize = 11,
				TextColor3 = if isListening then props.theme.AccentHover else props.theme.TextPrimary,
				TextTruncate = Enum.TextTruncate.AtEnd,
				LayoutOrder = 2,
				[Event.Activated] = function()
					setIsListening(function(prev)
						return not prev
					end)
				end,
			},
				createElement("UICorner", { CornerRadius = UDim.new(0, 6) }),
				createElement("UIStroke", {
					Color = if isListening then props.theme.Accent else props.theme.BorderSubtle,
					Thickness = 1,
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				})
			)
		)
	)
end

-- Component 5: NotificationToast & NotificationCenter
local function getToastColor(kind: ToastKind, theme: ThemePalette): Color3
	if kind == "Success" then
		return theme.Success
	elseif kind == "Warning" then
		return theme.Warning
	elseif kind == "Error" then
		return theme.Danger
	end
	return theme.Accent
end

local function getToastIcon(kind: ToastKind): string
	if kind == "Success" then
		return "✓"
	elseif kind == "Warning" then
		return "!"
	elseif kind == "Error" then
		return "✕"
	end
	return "i"
end

local function NotificationToast(props: {
	item: ToastItem,
	theme: ThemePalette,
	onDismiss: (id: string) -> (),
	layoutOrder: number,
}): ReactElement
	local containerRef = useRef(nil :: Frame?)
	local progressRef = useRef(nil :: Frame?)
	local accentColor = getToastColor(props.item.kind, props.theme)

	useEffect(function()
		local card = containerRef.current
		local bar = progressRef.current
		local alive = true

		if card ~= nil then
			card.Position = UDim2.new(0, 340, 0, 0)
			playTween(card, TWEEN_TOAST, { Position = UDim2.new(0, 0, 0, 0) })
		end

		if bar ~= nil then
			bar.Size = UDim2.new(1, 0, 1, 0)
			local countdownInfo = TweenInfo.new(props.item.duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out)
			playTween(bar, countdownInfo, { Size = UDim2.new(0, 0, 1, 0) })
		end

		task_delay(math_max(props.item.duration - 0.18, 0.2), function()
			if not alive then
				return
			end
			if containerRef.current ~= nil then
				playTween(containerRef.current, TWEEN_FAST, { Position = UDim2.new(0, 360, 0, 0) })
			end
		end)

		task_delay(props.item.duration, function()
			if alive then
				props.onDismiss(props.item.id)
			end
		end)

		return function()
			alive = false
		end
	end, { props.item.id })

	return createElement("Frame", {
		Size = UDim2.fromOffset(312, 68),
		BackgroundTransparency = 1,
		ClipsDescendants = false,
		LayoutOrder = props.layoutOrder,
	},
		createElement("Frame", {
			ref = containerRef,
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = props.theme.BgBase,
			BackgroundTransparency = 0.06,
			BorderSizePixel = 0,
			ClipsDescendants = true,
		},
			createElement("UICorner", { CornerRadius = UDim.new(0, 10) }),
			createElement("UIStroke", {
				Color = accentColor,
				Thickness = 1,
				Transparency = 0.45,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			}),
			createElement("Frame", {
				Size = UDim2.new(0, 4, 1, 0),
				BackgroundColor3 = accentColor,
				BorderSizePixel = 0,
			}),
			createElement("Frame", {
				Position = UDim2.fromOffset(14, 14),
				Size = UDim2.fromOffset(26, 26),
				BackgroundColor3 = accentColor,
				BackgroundTransparency = 0.82,
				BorderSizePixel = 0,
			},
				createElement("UICorner", { CornerRadius = UDim.new(1, 0) }),
				createElement("TextLabel", {
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					Font = Enum.Font.GothamBold,
					Text = getToastIcon(props.item.kind),
					TextSize = 13,
					TextColor3 = accentColor,
				})
			),
			createElement("Frame", {
				Position = UDim2.fromOffset(48, 10),
				Size = UDim2.new(1, -82, 1, -18),
				BackgroundTransparency = 1,
			},
				createElement("TextLabel", {
					Size = UDim2.new(1, 0, 0, 16),
					BackgroundTransparency = 1,
					Font = Enum.Font.GothamBold,
					Text = props.item.title,
					TextSize = 12,
					TextColor3 = props.theme.TextPrimary,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
				}),
				createElement("TextLabel", {
					Position = UDim2.fromOffset(0, 18),
					Size = UDim2.new(1, 0, 0, 26),
					BackgroundTransparency = 1,
					Font = Enum.Font.Gotham,
					Text = props.item.message,
					TextSize = 11,
					TextColor3 = props.theme.TextSecondary,
					TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Top,
				})
			),
			createElement("TextButton", {
				AnchorPoint = Vector2.new(1, 0),
				Position = UDim2.new(1, -8, 0, 8),
				Size = UDim2.fromOffset(20, 20),
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamBold,
				Text = "✕",
				TextSize = 11,
				TextColor3 = props.theme.TextMuted,
				[Event.Activated] = function()
					props.onDismiss(props.item.id)
				end,
			}),
			createElement("Frame", {
				AnchorPoint = Vector2.new(0, 1),
				Position = UDim2.new(0, 0, 1, 0),
				Size = UDim2.new(1, 0, 0, 3),
				BackgroundColor3 = props.theme.BgCard,
				BorderSizePixel = 0,
			},
				createElement("Frame", {
					ref = progressRef,
					Size = UDim2.fromScale(1, 1),
					BackgroundColor3 = accentColor,
					BorderSizePixel = 0,
				})
			)
		)
	)
end

local function NotificationCenter(props: {
	toasts: { ToastItem },
	onDismiss: (id: string) -> (),
	theme: ThemePalette,
}): ReactElement
	local children: { ReactElement } = {
		createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Right,
			VerticalAlignment = Enum.VerticalAlignment.Bottom,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 8),
		}),
	}

	for idx, toast in ipairs(props.toasts) do
		table_insert(children, createElement(NotificationToast, {
			key = toast.id,
			item = toast,
			theme = props.theme,
			onDismiss = props.onDismiss,
			layoutOrder = idx,
		}))
	end

	return createElement("Frame", {
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -18, 1, -18),
		Size = UDim2.fromOffset(320, 420),
		BackgroundTransparency = 1,
		ZIndex = 50,
	}, createElement(Fragment, nil, children))
end

-- Component 6: ConfigProfileManager (Tab 4 - Chọn Profile Default/Legit/Rage, Save, Load, Reset, Export JSON)
export type ConfigTabDraft = {
	selectedProfile: string,
	customProfileInput: string,
	jsonBuffer: string,
	showJsonBox: boolean,
}

local function ConfigProfileManager(props: {
	config: EngineConfig,
	configManager: ConfigManager,
	draftState: ConfigTabDraft,
	onLoadConfig: (nextCfg: EngineConfig) -> (),
	onResetConfig: () -> (),
	onNotify: (title: string, message: string, kind: ToastKind) -> (),
	theme: ThemePalette,
}): ReactElement
	local selectedProfile, setSelectedProfile = useState(function(): string
		return if props.draftState.selectedProfile ~= ""
			then props.draftState.selectedProfile
			else props.configManager:GetActiveProfileName()
	end)
	local profiles, setProfiles = useState(function(): { ProfileRecord }
		return props.configManager:ListProfiles()
	end)
	local customProfileInput, setCustomProfileInput = useState(props.draftState.customProfileInput)
	local jsonBuffer, setJsonBuffer = useState(props.draftState.jsonBuffer)
	local showJsonBox, setShowJsonBox = useState(props.draftState.showJsonBox)
	local confirmReset, setConfirmReset = useState(false)

	local jsonBoxRef = useRef(nil :: TextBox?)

	useEffect(function()
		props.draftState.selectedProfile = selectedProfile
		props.draftState.customProfileInput = customProfileInput
		props.draftState.jsonBuffer = jsonBuffer
		props.draftState.showJsonBox = showJsonBox
		return nil
	end, { selectedProfile, customProfileInput, jsonBuffer, showJsonBox })

	useEffect(function()
		if not confirmReset then
			return nil
		end
		local active = true
		task_delay(3, function()
			if active then
				setConfirmReset(false)
			end
		end)
		return function()
			active = false
		end
	end, { confirmReset })

	local function refreshProfilesList()
		setProfiles(props.configManager:ListProfiles())
	end

	local function handleSaveSelected()
		local ok = props.configManager:SaveProfile(selectedProfile, props.config)
		refreshProfilesList()
		if ok then
			props.onNotify("Đã lưu Profile", "Đã lưu cấu hình hiện tại vào Profile '" .. selectedProfile .. "'.", "Success")
		else
			props.onNotify("Lỗi lưu Profile", "Không thể ghi cấu hình cho '" .. selectedProfile .. "'.", "Error")
		end
	end

	local function handleLoadSelected()
		local ok, loadedCfg = props.configManager:LoadProfile(selectedProfile)
		if ok and loadedCfg ~= nil then
			props.onLoadConfig(loadedCfg)
			refreshProfilesList()
			props.onNotify("Đã nạp Profile", "Đang áp dụng Profile '" .. selectedProfile .. "'.", "Success")
		else
			props.onNotify("Không tìm thấy Profile", "Profile '" .. selectedProfile .. "' chưa tồn tại.", "Warning")
		end
	end

	local function handleSaveCustomProfile()
		local trimmed = string_gsub(customProfileInput, "^%s*(.-)%s*$", "%1")
		if trimmed == "" then
			props.onNotify("Thiếu tên Profile", "Vui lòng nhập tên Profile trước khi lưu.", "Warning")
			return
		end
		props.configManager:SaveProfile(trimmed, props.config)
		setSelectedProfile(trimmed)
		refreshProfilesList()
		props.onNotify("Đã lưu Profile Mới", "Cấu hình '" .. trimmed .. "' đã được lưu thành công.", "Success")
	end

	local function handleExportCopyJson()
		local ok, encoded = props.configManager:ExportJSON(props.config)
		if not ok then
			props.onNotify("Lỗi xuất JSON", "Không thể mã hóa cấu hình hiện tại.", "Error")
			return
		end

		setJsonBuffer(encoded)
		setShowJsonBox(true)

		local copied = Core.TryCopyToClipboard(encoded)
		if copied then
			props.onNotify("Đã sao chép JSON", "Toàn bộ Config JSON đã nằm trong Clipboard.", "Success")
		else
			task_defer(function()
				local box = jsonBoxRef.current
				if box ~= nil then
					box:CaptureFocus()
					box.SelectionStart = 1
					box.CursorPosition = #encoded + 1
				end
			end)
			props.onNotify(
				"Export JSON Box (Roblox Studio)",
				"Đã mở & chọn sẵn JSON — Nhấn Ctrl+C để sao chép.",
				"Info"
			)
		end
	end

	local function handleImportJson()
		local trimmed = string_gsub(jsonBuffer, "^%s*(.-)%s*$", "%1")
		if trimmed == "" then
			props.onNotify("JSON trống", "Hãy dán chuỗi JSON cấu hình vào hộp bên dưới trước.", "Warning")
			return
		end
		local ok, decodedCfg, errMsg = props.configManager:ImportJSON(trimmed)
		if ok and decodedCfg ~= nil then
			props.onLoadConfig(decodedCfg)
			props.onNotify("Nạp JSON thành công", "Đã áp dụng toàn bộ thông số từ chuỗi JSON.", "Success")
		else
			props.onNotify("JSON không hợp lệ", errMsg or "Không thể đọc dữ liệu JSON.", "Error")
		end
	end

	-- Hàng chọn nhanh 3 Profile chính: Default / Legit / Rage
	local presetNames = { "Default", "Legit", "Rage" }
	local quickPresetButtons: { ReactElement } = {
		createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 6),
		}),
	}

	for idx, pName in ipairs(presetNames) do
		local isChosen = selectedProfile == pName
		table_insert(quickPresetButtons, createElement("TextButton", {
			key = "qprof_" .. pName,
			Size = UDim2.new(0.3333, -4, 0, 32),
			BackgroundColor3 = if isChosen then props.theme.AccentSoft else props.theme.BgCard,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Font = if isChosen then Enum.Font.GothamBold else Enum.Font.GothamMedium,
			Text = (if isChosen then "● " else "") .. pName,
			TextSize = 12,
			TextColor3 = if isChosen then props.theme.AccentHover else props.theme.TextPrimary,
			LayoutOrder = idx,
			[Event.Activated] = function()
				setSelectedProfile(pName)
			end,
		},
			createElement("UICorner", { CornerRadius = UDim.new(0, 7) }),
			createElement("UIStroke", {
				Color = if isChosen then props.theme.Accent else props.theme.BorderSubtle,
				Thickness = if isChosen then 1.5 else 1,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			})
		))
	end

	local profileRows: { ReactElement } = {
		createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 6),
		}),
	}

	for idx, rec in ipairs(profiles) do
		local isSelectedRow = rec.name == selectedProfile
		local themeMeta = Core.THEME_PRESETS[rec.config.Theme] or Core.THEME_PRESETS.FluentViolet

		table_insert(profileRows, createElement("Frame", {
			key = "prof_row_" .. rec.name,
			Size = UDim2.new(1, 0, 0, 44),
			BackgroundColor3 = if isSelectedRow then props.theme.AccentSoft else props.theme.BgCard,
			BackgroundTransparency = 0.12,
			BorderSizePixel = 0,
			LayoutOrder = idx,
		},
			createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
			createElement("UIStroke", {
				Color = if isSelectedRow then props.theme.Accent else props.theme.BorderSubtle,
				Thickness = 1,
				Transparency = if isSelectedRow then 0.25 else 0.3,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			}),
			createElement("UIPadding", {
				PaddingLeft = UDim.new(0, 10),
				PaddingRight = UDim.new(0, 10),
			}),
			createElement("TextButton", {
				Size = UDim2.new(1, -138, 1, 0),
				BackgroundTransparency = 1,
				Text = "",
				[Event.Activated] = function()
					setSelectedProfile(rec.name)
				end,
			},
				createElement("TextLabel", {
					Position = UDim2.fromOffset(0, 6),
					Size = UDim2.new(1, 0, 0, 16),
					BackgroundTransparency = 1,
					Font = Enum.Font.GothamBold,
					Text = rec.name .. (if rec.builtIn then " (Preset)" else " (Tùy chỉnh)"),
					TextSize = 12,
					TextColor3 = props.theme.TextPrimary,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
				}),
				createElement("TextLabel", {
					Position = UDim2.fromOffset(0, 23),
					Size = UDim2.new(1, 0, 0, 14),
					BackgroundTransparency = 1,
					Font = Enum.Font.Gotham,
					Text = "Cập nhật: " .. rec.updatedAt .. " • Theme " .. themeMeta.Name,
					TextSize = 10,
					TextColor3 = props.theme.TextMuted,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextTruncate = Enum.TextTruncate.AtEnd,
				})
			),
			createElement("Frame", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, 0, 0.5, 0),
				Size = UDim2.fromOffset(132, 26),
				BackgroundTransparency = 1,
			},
				createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Horizontal,
					HorizontalAlignment = Enum.HorizontalAlignment.Right,
					VerticalAlignment = Enum.VerticalAlignment.Center,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, 6),
				}),
				createElement(ActionButton, {
					text = "Load",
					variant = "Primary",
					size = UDim2.fromOffset(58, 24),
					layoutOrder = 1,
					theme = props.theme,
					onClick = function()
						setSelectedProfile(rec.name)
						local ok, loadedCfg = props.configManager:LoadProfile(rec.name)
						if ok and loadedCfg ~= nil then
							props.onLoadConfig(loadedCfg)
						else
							props.onLoadConfig(Core.CloneConfig(rec.config))
						end
						props.onNotify("Đã nạp Profile", "Đang áp dụng cấu hình '" .. rec.name .. "'.", "Success")
					end,
				}),
				if not rec.builtIn
					then createElement(ActionButton, {
						text = "Xóa",
						variant = "Danger",
						size = UDim2.fromOffset(48, 24),
						layoutOrder = 2,
						theme = props.theme,
						onClick = function()
							props.configManager:DeleteCustomProfile(rec.name)
							refreshProfilesList()
							if selectedProfile == rec.name then
								setSelectedProfile("Default")
							end
							props.onNotify("Đã xóa Profile", "Đã gỡ bỏ profile '" .. rec.name .. "'.", "Warning")
						end,
					})
					else nil
			)
		))
	end

	return createElement("Frame", {
		AutomaticSize = Enum.AutomaticSize.Y,
		Size = UDim2.new(1, 0, 0, 0),
		BackgroundTransparency = 1,
	},
		createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 10),
		}),
		createElement(SectionHeader, {
			title = "Chọn Profile (Default / Legit / Rage) & Thao Tác Nhanh",
			theme = props.theme,
			layoutOrder = 1,
		}),
		createElement("Frame", {
			Size = UDim2.new(1, 0, 0, 34),
			BackgroundTransparency = 1,
			LayoutOrder = 2,
		}, createElement(Fragment, nil, quickPresetButtons)),
		createElement("Frame", {
			Size = UDim2.new(1, 0, 0, 34),
			BackgroundTransparency = 1,
			LayoutOrder = 3,
		},
			createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 8),
			}),
			createElement(ActionButton, {
				text = "Save (" .. selectedProfile .. ")",
				variant = "Primary",
				size = UDim2.fromOffset(132, 32),
				layoutOrder = 1,
				theme = props.theme,
				onClick = handleSaveSelected,
			}),
			createElement(ActionButton, {
				text = "Load (" .. selectedProfile .. ")",
				variant = "Secondary",
				size = UDim2.fromOffset(132, 32),
				layoutOrder = 2,
				theme = props.theme,
				onClick = handleLoadSelected,
			}),
			createElement(ActionButton, {
				text = if confirmReset then "Nhấn lại Reset!" else "Reset Default",
				variant = "Danger",
				size = UDim2.fromOffset(124, 32),
				layoutOrder = 3,
				theme = props.theme,
				onClick = function()
					if confirmReset then
						setConfirmReset(false)
						props.onResetConfig()
						setSelectedProfile("Default")
						refreshProfilesList()
						props.onNotify("Đã Reset Default", "Toàn bộ thiết lập đã khôi phục về mặc định.", "Warning")
					else
						setConfirmReset(true)
					end
				end,
			})
		),
		createElement("Frame", {
			Size = UDim2.new(1, 0, 0, 46),
			BackgroundColor3 = props.theme.BgCard,
			BackgroundTransparency = 0.12,
			BorderSizePixel = 0,
			LayoutOrder = 4,
		},
			createElement("UICorner", { CornerRadius = UDim.new(0, 9) }),
			createElement("UIStroke", {
				Color = props.theme.BorderSubtle,
				Thickness = 1,
				Transparency = 0.25,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			}),
			createElement("UIPadding", {
				PaddingLeft = UDim.new(0, 10),
				PaddingRight = UDim.new(0, 10),
			}),
			createElement("TextBox", {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 0, 0.5, 0),
				Size = UDim2.new(1, -126, 0, 30),
				BackgroundColor3 = props.theme.BgInput,
				BorderSizePixel = 0,
				Font = Enum.Font.Gotham,
				PlaceholderText = "Nhập tên Profile mới để lưu...",
				PlaceholderColor3 = props.theme.TextMuted,
				Text = customProfileInput,
				TextSize = 12,
				TextColor3 = props.theme.TextPrimary,
				TextXAlignment = Enum.TextXAlignment.Left,
				ClearTextOnFocus = false,
				[Change.Text] = function(box: TextBox)
					setCustomProfileInput(box.Text)
				end,
			},
				createElement("UICorner", { CornerRadius = UDim.new(0, 7) }),
				createElement("UIPadding", { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10) }),
				createElement("UIStroke", {
					Color = props.theme.BorderSubtle,
					Thickness = 1,
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				})
			),
			createElement("Frame", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, 0, 0.5, 0),
				Size = UDim2.fromOffset(118, 30),
				BackgroundTransparency = 1,
			},
				createElement(ActionButton, {
					text = "Lưu Profile Mới",
					variant = "Primary",
					size = UDim2.fromScale(1, 1),
					theme = props.theme,
					onClick = handleSaveCustomProfile,
				})
			)
		),
		createElement("Frame", {
			AutomaticSize = Enum.AutomaticSize.Y,
			Size = UDim2.new(1, 0, 0, 0),
			BackgroundTransparency = 1,
			LayoutOrder = 5,
		}, createElement(Fragment, nil, profileRows)),
		createElement(SectionHeader, {
			title = "Export / Import JSON Box",
			theme = props.theme,
			layoutOrder = 6,
		}),
		createElement("Frame", {
			Size = UDim2.new(1, 0, 0, 34),
			BackgroundTransparency = 1,
			LayoutOrder = 7,
		},
			createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 8),
			}),
			createElement(ActionButton, {
				text = "Export JSON Box",
				variant = "Primary",
				size = UDim2.fromOffset(140, 32),
				layoutOrder = 1,
				theme = props.theme,
				onClick = handleExportCopyJson,
			}),
			createElement(ActionButton, {
				text = if showJsonBox then "Ẩn Hộp JSON" else "Mở Hộp Import JSON",
				variant = "Secondary",
				size = UDim2.fromOffset(146, 32),
				layoutOrder = 2,
				theme = props.theme,
				onClick = function()
					if not showJsonBox and jsonBuffer == "" then
						local ok, encoded = props.configManager:ExportJSON(props.config)
						if ok then
							setJsonBuffer(encoded)
						end
					end
					setShowJsonBox(function(prev)
						return not prev
					end)
				end,
			})
		),
		if showJsonBox
			then createElement("Frame", {
				key = "json_box_container",
				Size = UDim2.new(1, 0, 0, 134),
				BackgroundColor3 = props.theme.BgCard,
				BackgroundTransparency = 0.08,
				BorderSizePixel = 0,
				LayoutOrder = 8,
			},
				createElement("UICorner", { CornerRadius = UDim.new(0, 9) }),
				createElement("UIStroke", {
					Color = props.theme.Accent,
					Thickness = 1,
					Transparency = 0.45,
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				}),
				createElement("UIPadding", {
					PaddingTop = UDim.new(0, 8),
					PaddingBottom = UDim.new(0, 8),
					PaddingLeft = UDim.new(0, 10),
					PaddingRight = UDim.new(0, 10),
				}),
				createElement("TextBox", {
					ref = jsonBoxRef,
					Size = UDim2.new(1, 0, 1, -36),
					BackgroundColor3 = props.theme.BgInput,
					BorderSizePixel = 0,
					Font = Enum.Font.Code,
					MultiLine = true,
					TextWrapped = true,
					ClearTextOnFocus = false,
					PlaceholderText = "Chuỗi JSON cấu hình sẽ xuất hiện tại đây...",
					PlaceholderColor3 = props.theme.TextMuted,
					Text = jsonBuffer,
					TextSize = 10,
					TextColor3 = props.theme.TextSecondary,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Top,
					[Change.Text] = function(box: TextBox)
						setJsonBuffer(box.Text)
					end,
				},
					createElement("UICorner", { CornerRadius = UDim.new(0, 6) }),
					createElement("UIPadding", {
						PaddingTop = UDim.new(0, 6),
						PaddingBottom = UDim.new(0, 6),
						PaddingLeft = UDim.new(0, 8),
						PaddingRight = UDim.new(0, 8),
					})
				),
				createElement("Frame", {
					AnchorPoint = Vector2.new(0, 1),
					Position = UDim2.new(0, 0, 1, 0),
					Size = UDim2.new(1, 0, 0, 28),
					BackgroundTransparency = 1,
				},
					createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Horizontal,
						HorizontalAlignment = Enum.HorizontalAlignment.Right,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0, 6),
					}),
					createElement(ActionButton, {
						text = "Chọn tất cả (Ctrl+C)",
						variant = "Secondary",
						size = UDim2.fromOffset(136, 26),
						layoutOrder = 1,
						theme = props.theme,
						onClick = function()
							local box = jsonBoxRef.current
							if box ~= nil then
								box:CaptureFocus()
								box.SelectionStart = 1
								box.CursorPosition = #box.Text + 1
							end
						end,
					}),
					createElement(ActionButton, {
						text = "Áp dụng JSON",
						variant = "Primary",
						size = UDim2.fromOffset(112, 26),
						layoutOrder = 2,
						theme = props.theme,
						onClick = handleImportJson,
					})
				)
			)
			else nil
	)
end

-- Sidebar bên trái: Logo CYBER X v4.0 PRO + Search Bar đa Tab + 5 Tab Buttons
local function Sidebar(props: {
	activeTab: TabId,
	onSelectTab: (tab: TabId) -> (),
	searchQuery: string,
	onSearchChanged: (query: string) -> (),
	tabBadges: { [string]: string? },
	theme: ThemePalette,
}): ReactElement
	local tabButtons: { ReactElement } = {
		createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 5),
		}),
	}

	for idx, tab in ipairs(TAB_LIST) do
		local isSelected = props.activeTab == tab.id and props.searchQuery == ""
		local badgeText = props.tabBadges[tab.id]

		table_insert(tabButtons, createElement("TextButton", {
			key = "tab_" .. tab.id,
			Size = UDim2.new(1, 0, 0, 36),
			BackgroundColor3 = if isSelected then props.theme.AccentSoft else props.theme.BgSurface,
			BackgroundTransparency = if isSelected then 0.15 else 0.75,
			BorderSizePixel = 0,
			AutoButtonColor = false,
			Text = "",
			LayoutOrder = idx,
			[Event.Activated] = function()
				if props.searchQuery ~= "" then
					props.onSearchChanged("")
				end
				props.onSelectTab(tab.id)
			end,
		},
			createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
			if isSelected
				then createElement("UIStroke", {
					Color = props.theme.Accent,
					Thickness = 1,
					Transparency = 0.45,
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				})
				else nil,
			if isSelected
				then createElement("Frame", {
					AnchorPoint = Vector2.new(0, 0.5),
					Position = UDim2.new(0, 3, 0.5, 0),
					Size = UDim2.fromOffset(3, 18),
					BackgroundColor3 = props.theme.Accent,
					BorderSizePixel = 0,
				},
					createElement("UICorner", { CornerRadius = UDim.new(1, 0) })
				)
				else nil,
			createElement("TextLabel", {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 11, 0.5, 0),
				Size = UDim2.fromOffset(18, 18),
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamBold,
				Text = tab.icon,
				TextSize = 13,
				TextColor3 = if isSelected then props.theme.AccentHover else props.theme.TextMuted,
			}),
			createElement("TextLabel", {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 32, 0.5, 0),
				Size = UDim2.new(1, -72, 0, 18),
				BackgroundTransparency = 1,
				Font = if isSelected then Enum.Font.GothamBold else Enum.Font.GothamMedium,
				Text = tab.label,
				TextSize = 11,
				TextColor3 = if isSelected then props.theme.TextPrimary else props.theme.TextSecondary,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
			}),
			if badgeText ~= nil
				then createElement("Frame", {
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -6, 0.5, 0),
					AutomaticSize = Enum.AutomaticSize.X,
					Size = UDim2.fromOffset(0, 16),
					BackgroundColor3 = if isSelected then props.theme.Accent else props.theme.BgCard,
					BackgroundTransparency = if isSelected then 0.2 else 0.1,
					BorderSizePixel = 0,
				},
					createElement("UICorner", { CornerRadius = UDim.new(0, 5) }),
					createElement("UIPadding", {
						PaddingLeft = UDim.new(0, 5),
						PaddingRight = UDim.new(0, 5),
					}),
					createElement("TextLabel", {
						AutomaticSize = Enum.AutomaticSize.X,
						Size = UDim2.new(0, 0, 1, 0),
						BackgroundTransparency = 1,
						Font = Enum.Font.Code,
						Text = badgeText,
						TextSize = 9,
						TextColor3 = if isSelected then Color3.new(1, 1, 1) else props.theme.TextSecondary,
					})
				)
				else nil
		))
	end

	return createElement("Frame", {
		Size = UDim2.new(0, 192, 1, 0),
		BackgroundColor3 = props.theme.BgSidebar,
		BackgroundTransparency = 0.08,
		BorderSizePixel = 0,
	},
		createElement("UIPadding", {
			PaddingTop = UDim.new(0, 12),
			PaddingBottom = UDim.new(0, 10),
			PaddingLeft = UDim.new(0, 10),
			PaddingRight = UDim.new(0, 10),
		}),
		createElement("Frame", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, 10, 0, -12),
			Size = UDim2.new(0, 1, 1, 22),
			BackgroundColor3 = props.theme.BorderSubtle,
			BackgroundTransparency = 0.25,
			BorderSizePixel = 0,
		}),
		createElement("Frame", {
			Size = UDim2.new(1, 0, 0, 48),
			BackgroundTransparency = 1,
		},
			createElement("Frame", {
				Position = UDim2.fromOffset(2, 4),
				Size = UDim2.fromOffset(32, 32),
				BackgroundColor3 = props.theme.Accent,
				BorderSizePixel = 0,
			},
				createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
				createElement("UIGradient", {
					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, props.theme.AccentHover),
						ColorSequenceKeypoint.new(1, props.theme.Accent),
					}),
					Rotation = 45,
				}),
				createElement("TextLabel", {
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					Font = Enum.Font.GothamBlack,
					Text = "CX",
					TextSize = 14,
					TextColor3 = Color3.new(1, 1, 1),
				})
			),
			createElement("TextLabel", {
				Position = UDim2.fromOffset(42, 3),
				Size = UDim2.new(1, -42, 0, 18),
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamBlack,
				Text = "CYBER X",
				TextSize = 15,
				TextColor3 = props.theme.TextPrimary,
				TextXAlignment = Enum.TextXAlignment.Left,
			}),
			createElement("Frame", {
				Position = UDim2.fromOffset(42, 22),
				AutomaticSize = Enum.AutomaticSize.X,
				Size = UDim2.fromOffset(0, 15),
				BackgroundColor3 = props.theme.AccentSoft,
				BorderSizePixel = 0,
			},
				createElement("UICorner", { CornerRadius = UDim.new(0, 4) }),
				createElement("UIPadding", { PaddingLeft = UDim.new(0, 5), PaddingRight = UDim.new(0, 5) }),
				createElement("TextLabel", {
					AutomaticSize = Enum.AutomaticSize.X,
					Size = UDim2.new(0, 0, 1, 0),
					BackgroundTransparency = 1,
					Font = Enum.Font.Code,
					Text = "v4.0 ULTRA PRO",
					TextSize = 9,
					TextColor3 = props.theme.AccentHover,
				})
			)
		),
		createElement("Frame", {
			Position = UDim2.fromOffset(0, 54),
			Size = UDim2.new(1, 0, 0, 30),
			BackgroundColor3 = props.theme.BgInput,
			BorderSizePixel = 0,
		},
			createElement("UICorner", { CornerRadius = UDim.new(0, 7) }),
			createElement("UIStroke", {
				Color = if props.searchQuery ~= "" then props.theme.Accent else props.theme.BorderSubtle,
				Thickness = 1,
				Transparency = if props.searchQuery ~= "" then 0.25 else 0.3,
				ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			}),
			createElement("TextLabel", {
				Position = UDim2.fromOffset(8, 0),
				Size = UDim2.new(0, 16, 1, 0),
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamBold,
				Text = "⌕",
				TextSize = 13,
				TextColor3 = if props.searchQuery ~= "" then props.theme.AccentHover else props.theme.TextMuted,
			}),
			createElement("TextBox", {
				Position = UDim2.fromOffset(26, 0),
				Size = UDim2.new(1, -48, 1, 0),
				BackgroundTransparency = 1,
				Font = Enum.Font.Gotham,
				PlaceholderText = "Tìm tính năng...",
				PlaceholderColor3 = props.theme.TextMuted,
				Text = props.searchQuery,
				TextSize = 11,
				TextColor3 = props.theme.TextPrimary,
				TextXAlignment = Enum.TextXAlignment.Left,
				ClearTextOnFocus = false,
				[Change.Text] = function(box: TextBox)
					props.onSearchChanged(box.Text)
				end,
			}),
			if props.searchQuery ~= ""
				then createElement("TextButton", {
					key = "search_clear_btn",
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -5, 0.5, 0),
					Size = UDim2.fromOffset(18, 18),
					BackgroundTransparency = 1,
					Font = Enum.Font.GothamBold,
					Text = "✕",
					TextSize = 10,
					TextColor3 = props.theme.TextMuted,
					[Event.Activated] = function()
						props.onSearchChanged("")
					end,
				})
				else nil
		),
		createElement("ScrollingFrame", {
			Position = UDim2.fromOffset(0, 94),
			Size = UDim2.new(1, 0, 1, -132),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			CanvasSize = UDim2.fromOffset(0, 0),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ScrollBarThickness = 2,
			ScrollBarImageColor3 = props.theme.Accent,
		}, createElement(Fragment, nil, tabButtons)),
		createElement("Frame", {
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 0, 1, 0),
			Size = UDim2.new(1, 0, 0, 32),
			BackgroundColor3 = props.theme.BgCard,
			BackgroundTransparency = 0.25,
			BorderSizePixel = 0,
		},
			createElement("UICorner", { CornerRadius = UDim.new(0, 7) }),
			createElement("UIPadding", { PaddingLeft = UDim.new(0, 8), PaddingRight = UDim.new(0, 8) }),
			createElement("Frame", {
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.new(0, 0, 0.5, 0),
				Size = UDim2.fromOffset(8, 8),
				BackgroundColor3 = props.theme.Success,
				BorderSizePixel = 0,
			},
				createElement("UICorner", { CornerRadius = UDim.new(1, 0) })
			),
			createElement("TextLabel", {
				Position = UDim2.fromOffset(14, 0),
				Size = UDim2.new(1, -14, 1, 0),
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamMedium,
				Text = LocalPlayer.Name,
				TextSize = 11,
				TextColor3 = props.theme.TextSecondary,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
			})
		)
	)
end

-- Top Header: Tên Tab + Telemetry Real-time + Đổi Theme nhanh + Thu gọn / Đóng
local function TopHeader(props: {
	title: string,
	subtitle: string,
	showTelemetry: boolean,
	fpsRef: RefObject<TextLabel?>,
	msRef: RefObject<TextLabel?>,
	pingRef: RefObject<TextLabel?>,
	memRef: RefObject<TextLabel?>,
	isMinimized: boolean,
	onToggleMinimize: () -> (),
	onCloseMenu: () -> (),
	onCycleTheme: () -> (),
	onDragStart: (input: InputObject) -> (),
	theme: ThemePalette,
}): ReactElement
	local headerRef = useRef(nil :: Frame?)

	return createElement("Frame", {
		ref = headerRef,
		Size = UDim2.new(1, 0, 0, 48),
		BackgroundColor3 = props.theme.BgSurface,
		BackgroundTransparency = 0.14,
		BorderSizePixel = 0,
		Active = true,
		[Event.InputBegan] = function(_rbx: Instance, input: InputObject)
			if input.UserInputType == Enum.UserInputType.MouseButton1
				or input.UserInputType == Enum.UserInputType.Touch then
				local hdr = headerRef.current
				if hdr ~= nil and input.Position.X >= (hdr.AbsolutePosition.X + hdr.AbsoluteSize.X - 106) then
					return
				end
				props.onDragStart(input)
			end
		end,
	},
		createElement("Frame", {
			AnchorPoint = Vector2.new(0, 1),
			Position = UDim2.new(0, 0, 1, 0),
			Size = UDim2.new(1, 0, 0, 1),
			BackgroundColor3 = props.theme.BorderSubtle,
			BackgroundTransparency = 0.25,
			BorderSizePixel = 0,
		}),
		createElement("UIPadding", {
			PaddingLeft = UDim.new(0, 14),
			PaddingRight = UDim.new(0, 10),
		}),
		createElement("Frame", {
			Size = UDim2.new(0, 152, 1, 0),
			BackgroundTransparency = 1,
		},
			createElement("TextLabel", {
				Position = UDim2.fromOffset(0, 7),
				Size = UDim2.new(1, 0, 0, 18),
				BackgroundTransparency = 1,
				Font = Enum.Font.GothamBold,
				Text = props.title,
				TextSize = 14,
				TextColor3 = props.theme.TextPrimary,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
			}),
			createElement("TextLabel", {
				Position = UDim2.fromOffset(0, 26),
				Size = UDim2.new(1, 0, 0, 13),
				BackgroundTransparency = 1,
				Font = Enum.Font.Gotham,
				Text = props.subtitle,
				TextSize = 10,
				TextColor3 = props.theme.TextMuted,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextTruncate = Enum.TextTruncate.AtEnd,
			})
		),
		createElement("Frame", {
			AnchorPoint = Vector2.new(1, 0.5),
			Position = UDim2.new(1, 0, 0.5, 0),
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.fromOffset(0, 30),
			BackgroundTransparency = 1,
		},
			createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				HorizontalAlignment = Enum.HorizontalAlignment.Right,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				SortOrder = Enum.SortOrder.LayoutOrder,
				Padding = UDim.new(0, 6),
			}),
			if props.showTelemetry
				then createElement("Frame", {
					key = "telemetry_pill",
					AutomaticSize = Enum.AutomaticSize.X,
					Size = UDim2.fromOffset(0, 26),
					BackgroundColor3 = props.theme.BgInput,
					BackgroundTransparency = 0.1,
					BorderSizePixel = 0,
					LayoutOrder = 1,
				},
					createElement("UICorner", { CornerRadius = UDim.new(0, 7) }),
					createElement("UIStroke", {
						Color = props.theme.BorderSubtle,
						Thickness = 1,
						ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
					}),
					createElement("UIPadding", { PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6) }),
					createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Horizontal,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0, 5),
					}),
					createElement("TextLabel", {
						ref = props.fpsRef,
						AutomaticSize = Enum.AutomaticSize.X,
						Size = UDim2.new(0, 0, 1, 0),
						BackgroundTransparency = 1,
						Font = Enum.Font.Code,
						Text = "60 FPS",
						TextSize = 10,
						TextColor3 = props.theme.Success,
						LayoutOrder = 1,
					}),
					createElement("TextLabel", {
						ref = props.msRef,
						AutomaticSize = Enum.AutomaticSize.X,
						Size = UDim2.new(0, 0, 1, 0),
						BackgroundTransparency = 1,
						Font = Enum.Font.Code,
						Text = "16.7ms",
						TextSize = 10,
						TextColor3 = props.theme.TextSecondary,
						LayoutOrder = 2,
					}),
					createElement("TextLabel", {
						ref = props.pingRef,
						AutomaticSize = Enum.AutomaticSize.X,
						Size = UDim2.new(0, 0, 1, 0),
						BackgroundTransparency = 1,
						Font = Enum.Font.Code,
						Text = "0ms",
						TextSize = 10,
						TextColor3 = props.theme.TextSecondary,
						LayoutOrder = 3,
					}),
					createElement("TextLabel", {
						ref = props.memRef,
						AutomaticSize = Enum.AutomaticSize.X,
						Size = UDim2.new(0, 0, 1, 0),
						BackgroundTransparency = 1,
						Font = Enum.Font.Code,
						Text = "0MB",
						TextSize = 10,
						TextColor3 = props.theme.TextMuted,
						LayoutOrder = 4,
					})
				)
				else nil,
			createElement("TextButton", {
				Size = UDim2.fromOffset(28, 26),
				BackgroundColor3 = props.theme.BgCard,
				BorderSizePixel = 0,
				AutoButtonColor = false,
				Text = "",
				LayoutOrder = 2,
				[Event.Activated] = function()
					props.onCycleTheme()
				end,
			},
				createElement("UICorner", { CornerRadius = UDim.new(0, 7) }),
				createElement("UIStroke", {
					Color = props.theme.Accent,
					Thickness = 1,
					Transparency = 0.35,
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				}),
				createElement("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromOffset(12, 12),
					BackgroundColor3 = props.theme.Accent,
					BorderSizePixel = 0,
				},
					createElement("UICorner", { CornerRadius = UDim.new(1, 0) })
				)
			),
			createElement("TextButton", {
				Size = UDim2.fromOffset(26, 26),
				BackgroundColor3 = props.theme.BgCard,
				BorderSizePixel = 0,
				AutoButtonColor = false,
				Font = Enum.Font.GothamBold,
				Text = if props.isMinimized then "+" else "—",
				TextSize = 12,
				TextColor3 = props.theme.TextSecondary,
				LayoutOrder = 3,
				[Event.Activated] = function()
					props.onToggleMinimize()
				end,
			},
				createElement("UICorner", { CornerRadius = UDim.new(0, 7) }),
				createElement("UIStroke", {
					Color = props.theme.BorderSubtle,
					Thickness = 1,
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				})
			),
			createElement("TextButton", {
				Size = UDim2.fromOffset(26, 26),
				BackgroundColor3 = props.theme.BgCard,
				BorderSizePixel = 0,
				AutoButtonColor = false,
				Font = Enum.Font.GothamBold,
				Text = "✕",
				TextSize = 11,
				TextColor3 = props.theme.Danger,
				LayoutOrder = 4,
				[Event.Activated] = function()
					props.onCloseMenu()
				end,
			},
				createElement("UICorner", { CornerRadius = UDim.new(0, 7) }),
				createElement("UIStroke", {
					Color = props.theme.Danger,
					Thickness = 1,
					Transparency = 0.45,
					ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
				})
			)
		)
	)
end

return {
	TWEEN_FAST = TWEEN_FAST,
	TWEEN_SMOOTH = TWEEN_SMOOTH,
	TWEEN_SLIDER = TWEEN_SLIDER,
	TWEEN_TOAST = TWEEN_TOAST,
	TWEEN_WINDOW = TWEEN_WINDOW,
	playTween = playTween,
	StatusBadge = StatusBadge,
	SectionHeader = SectionHeader,
	ActionButton = ActionButton,
	ToggleSwitch = ToggleSwitch,
	ProSlider = ProSlider,
	Dropdown = Dropdown,
	KeybindPicker = KeybindPicker,
	NotificationToast = NotificationToast,
	NotificationCenter = NotificationCenter,
	ConfigProfileManager = ConfigProfileManager,
	Sidebar = Sidebar,
	TopHeader = TopHeader,
}
