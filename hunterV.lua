-- HunterDLS Client | Premium iOS Liquid Glass ClickGUI + Card Caching + Config Persistence + Combat & Visuals Suite
-- Menu: RightShift | Search: Ctrl+F | Toggle: LMB | Inline Settings: RMB | Keybind: Click Bind Pill

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Stats = game:GetService("Stats")
local Workspace = game:GetService("Workspace")
local TextService = game:GetService("TextService")
local HttpService = game:GetService("HttpService")

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

-- ==========================================
-- 1. THEMES, FROSTED PALETTE, I18N & STATE
-- ==========================================
local Themes = {
	{ Name = "Hunter Blue", Short = "Blue", Accent = Color3.fromRGB(47, 128, 237), Bright = Color3.fromRGB(130, 195, 255), Dark = Color3.fromRGB(20, 44, 86), Glow = Color3.fromRGB(59, 130, 246) },
	{ Name = "iOS Ice", Short = "Ice", Accent = Color3.fromRGB(175, 205, 248), Bright = Color3.fromRGB(255, 255, 255), Dark = Color3.fromRGB(42, 52, 72), Glow = Color3.fromRGB(198, 218, 255) },
	{ Name = "Amethyst", Short = "Amethyst", Accent = Color3.fromRGB(139, 92, 246), Bright = Color3.fromRGB(198, 168, 255), Dark = Color3.fromRGB(45, 26, 86), Glow = Color3.fromRGB(154, 108, 255) },
	{ Name = "Emerald", Short = "Emerald", Accent = Color3.fromRGB(16, 185, 129), Bright = Color3.fromRGB(94, 242, 188), Dark = Color3.fromRGB(16, 58, 46), Glow = Color3.fromRGB(20, 200, 140) },
	{ Name = "Crimson", Short = "Crimson", Accent = Color3.fromRGB(244, 63, 94), Bright = Color3.fromRGB(255, 138, 158), Dark = Color3.fromRGB(76, 22, 38), Glow = Color3.fromRGB(250, 78, 108) },
	{ Name = "Sunset", Short = "Sunset", Accent = Color3.fromRGB(245, 158, 11), Bright = Color3.fromRGB(253, 214, 112), Dark = Color3.fromRGB(74, 46, 14), Glow = Color3.fromRGB(255, 175, 40) },
}

local Glass = {
	WindowBg = Color3.fromRGB(10, 14, 24),
	SidebarBg = Color3.fromRGB(13, 18, 30),
	CardBg = Color3.fromRGB(19, 26, 42),
	CardActiveBg = Color3.fromRGB(23, 33, 56),
	CardHoverBg = Color3.fromRGB(27, 36, 58),
	ControlBg = Color3.fromRGB(14, 19, 32),
	PillBg = Color3.fromRGB(28, 37, 58),
	SwitchOff = Color3.fromRGB(44, 53, 74),
	Border = Color3.fromRGB(255, 255, 255),
	TextPrimary = Color3.fromRGB(246, 248, 253),
	TextSecondary = Color3.fromRGB(164, 178, 204),
	TextMuted = Color3.fromRGB(112, 126, 154),
}

local function SanitizeConfigName(name)
	local s = tostring(name or "Player"):gsub("[^%w_%-]", "_")
	if #s == 0 then s = "Player" end
	return string.sub(s, 1, 32)
end

local CONFIG_USER_KEY = SanitizeConfigName(LocalPlayer.Name)
local CONFIG_USER_ID = tonumber(LocalPlayer.UserId) or 0
local CONFIG_FOLDER = "HunterDLS"
local CONFIG_FILE = string.format("HunterDLS_Config_%s_%d.json", CONFIG_USER_KEY, CONFIG_USER_ID)
local CONFIG_SHARED_FILE = "HunterDLS_SharedSync.json"
local CONFIG_LEGACY_FILE = "HunterDLS_Config.json"
local CONFIG_ATTR = string.format("HunterDLS_SavedConfig_%d", CONFIG_USER_ID)
local CONFIG_SHARED_ATTR = "HunterDLS_SharedSyncConfig"

local State = {
	Unloaded = false,
	MenuOpen = true,
	MenuKey = Enum.KeyCode.RightShift,
	Lang = "RU",
	ThemeIndex = 1,
	ActiveCategory = "Combat",
	SearchQuery = "",
	ListeningBindFor = nil,
	LockedTarget = nil,
	LockedAimPos = nil,
	LockedTargetPart = nil,
	LockedBot = nil,
	BotCache = {},
	BotHuntAngle = 0,
	BotKillMoving = false,
	TargetVelCache = {},
	AimSmoothedLook = nil,
	AimLastTarget = nil,
	AimCenter2D = Vector2.zero,
	PingMs = 0,
	PingSec = 0,
	SessionId = HttpService:GenerateGUID(false),
	ConfigDirty = false,
	IsLoadingConfig = false,
	LastSavedAt = 0,
	LastWriteSeq = 0,
	WriteSeq = 0,
	LastSyncedRaw = nil,
	DiskWritable = nil,
	LastSyncCheck = 0,
	PendingHudPositions = nil,
	LastShot = 0,
	ScaffoldLockY = nil,
	RingAngle = 0,
	RingVisible = false,
	HatAngle = 0,
	HatVisible = false,
	StrafeAngle = 0,
	MenuAnimId = 0,
	AutoSaveSerial = 0,
	ExpandedModules = {},
	NoClipSavedCollide = setmetatable({}, { __mode = "k" }),
	Connections = {},
	PlayerData = {},
	ActiveTweens = {},
	SlotTweens = {},
	GlassBorders = {},
	ESPObjects = {},
	RadarBlips = {},
	PlacedBlocks = {},
	AvatarCache = {},
	LastHealthMap = setmetatable({}, { __mode = "k" }),
	LocalChar = nil,
	LocalHum = nil,
	LocalRoot = nil,
	SavedLighting = nil,
	SavedFogEnd = nil,
	SavedClockTime = nil,
	SavedCamera = nil,
	SavedCameraFOV = nil,
	SavedWalkSpeed = nil,
	SavedAutoRotate = nil,
	SpinAngle = 0,
	SpinAppliedYaw = 0,
	SpinNormalYaw = 0,
	SpinJitterSign = 1,
	SpinJitterTimer = 0,
	FlyAttachment = nil,
	FlyVelocity = nil,
	FlyHumanoid = nil,
	TrailObj = nil,
	TrailAtt0 = nil,
	TrailAtt1 = nil,
	HitFlashAlpha = 0,
	CrosshairSpread = 0,
}

local I18n = {
	EN = {
		Categories = {
			Combat = "Combat",
			Bot = "Bot",
			Visuals = "Visuals",
			HUD = "HUD",
			Building = "Building",
			Movement = "Movement",
			Misc = "Misc",
			Settings = "Settings",
		},
		Search = "Search",
		SearchHeader = "Search",
		ThemePrefix = "Theme • ",
		CountHint = "RMB — settings",
		ModuleWord = { "module", "modules" },
		ResetDefault = "Reset to default",
		None = "None",
		Enabled = "Enabled",
		Disabled = "Disabled",
		NoSettings = "No extra settings",
		Cleared = "All placed blocks cleared",
		ResetDone = "Reset to defaults",
		ReservedBind = "Reserved for Menu toggle",
		ConfigSaved = "Config saved & synced (@" .. LocalPlayer.Name .. ")",
		ConfigSavedMemory = "Saved in memory only (disk blocked)",
		ConfigLoaded = "Config loaded & synced (@" .. LocalPlayer.Name .. ")",
		ConfigMissing = "No config for @" .. LocalPlayer.Name,
		ConfigWrongOwner = "Config locked to another user",
		ConfigResetAll = "All settings reset",
		ConfigCopied = "Config copied to clipboard",
		ConfigImported = "Config imported & synced",
		ConfigImportErr = "Clipboard has no valid config",
		ConfigClipUnsupported = "Clipboard API unavailable",
		Radar = "RADAR",
		Target = "Target",
	},
	RU = {
		Categories = {
			Combat = "Бой",
			Bot = "Боты",
			Visuals = "Визуал",
			HUD = "Интерфейс",
			Building = "Стройка",
			Movement = "Движение",
			Misc = "Разное",
			Settings = "Настройки",
		},
		Search = "Поиск",
		SearchHeader = "Поиск",
		ThemePrefix = "Тема • ",
		CountHint = "ПКМ — настройки",
		ModuleWord = { "модуль", "модуля", "модулей" },
		ResetDefault = "Сбросить по умолчанию",
		None = "Нет",
		Enabled = "Включено",
		Disabled = "Выключено",
		NoSettings = "Нет доп. настроек",
		Cleared = "Все блоки очищены",
		ResetDone = "Сброшено по умолчанию",
		ReservedBind = "Занято меню (RightShift)",
		ConfigSaved = "Конфиг сохранён и синхр. (@" .. LocalPlayer.Name .. ")",
		ConfigSavedMemory = "Сохранено в память (диск недоступен)",
		ConfigLoaded = "Конфиг загружен (@" .. LocalPlayer.Name .. ")",
		ConfigMissing = "Нет конфига для @" .. LocalPlayer.Name,
		ConfigWrongOwner = "Конфиг привязан к другому нику",
		ConfigResetAll = "Все настройки сброшены",
		ConfigCopied = "Конфиг скопирован в буфер",
		ConfigImported = "Конфиг импортирован и синхр.",
		ConfigImportErr = "В буфере нет валидного конфига",
		ConfigClipUnsupported = "Буфер обмена недоступен",
		Radar = "РАДАР",
		Target = "Цель",
	},
}

local function L()
	return I18n[State.Lang] or I18n.EN
end

local function Theme()
	return Themes[State.ThemeIndex]
end

local function Track(conn)
	if State.Unloaded then
		conn:Disconnect()
		return conn
	end
	table.insert(State.Connections, conn)
	return conn
end

local function DisconnectList(list)
	for i = #list, 1, -1 do
		local conn = list[i]
		list[i] = nil
		if conn and conn.Connected then
			conn:Disconnect()
		end
	end
end

local function Tween(obj, props, t, style, dir)
	if State.Unloaded or not obj or not obj.Parent then return nil end
	local info = TweenInfo.new(t or 0.18, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out)
	local tw = TweenService:Create(obj, info, props)
	State.ActiveTweens[tw] = true
	local conn
	conn = tw.Completed:Connect(function()
		State.ActiveTweens[tw] = nil
		if conn and conn.Connected then conn:Disconnect() end
	end)
	tw:Play()
	return tw
end

local function TweenSlot(slotKey, obj, props, t, style, dir)
	local prev = State.SlotTweens[slotKey]
	if prev then
		State.SlotTweens[slotKey] = nil
		State.ActiveTweens[prev] = nil
		pcall(function() prev:Cancel() end)
	end
	local tw = Tween(obj, props, t, style, dir)
	if tw then State.SlotTweens[slotKey] = tw end
	return tw
end

local function AddCorner(parent, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r or 10)
	c.Parent = parent
	return c
end

local function AddPadding(parent, top, left, right, bottom)
	local p = Instance.new("UIPadding")
	p.PaddingTop = UDim.new(0, top or 0)
	p.PaddingLeft = UDim.new(0, left or 0)
	p.PaddingRight = UDim.new(0, right or 0)
	p.PaddingBottom = UDim.new(0, bottom or 0)
	p.Parent = parent
	return p
end

local function PruneGlassBorders(scopeFilter)
	for i = #State.GlassBorders, 1, -1 do
		local gb = State.GlassBorders[i]
		if (scopeFilter and gb.Scope == scopeFilter) or not gb.Stroke or not gb.Stroke.Parent then
			table.remove(State.GlassBorders, i)
		end
	end
end

-- Deep frosted iOS Liquid Glass surface with controlled opacity for high contrast over bright scenes
local function ApplyLiquidGlass(parent, transparency, radius, isAccent, scope)
	parent.BackgroundTransparency = transparency or 0.16
	parent.BorderSizePixel = 0
	AddCorner(parent, radius or 14)

	local fillGrad = Instance.new("UIGradient")
	fillGrad.Rotation = 135
	fillGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
		ColorSequenceKeypoint.new(0.45, Color3.fromRGB(224, 232, 248)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(182, 195, 222)),
	})
	fillGrad.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.55, 0.08),
		NumberSequenceKeypoint.new(1, 0.02),
	})
	fillGrad.Parent = parent

	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 1
	stroke.Transparency = isAccent and 0.22 or 0.68
	stroke.Color = isAccent and Theme().Bright or Glass.Border
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Parent = parent

	local rimGrad = Instance.new("UIGradient")
	rimGrad.Rotation = 130
	rimGrad.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(0.35, 0.68),
		NumberSequenceKeypoint.new(0.72, 0.45),
		NumberSequenceKeypoint.new(1, 0.10),
	})
	rimGrad.Parent = stroke

	local topHighlight = Instance.new("Frame")
	topHighlight.Name = "SpecularRim"
	topHighlight.Size = UDim2.new(1, -20, 0, 1)
	topHighlight.Position = UDim2.fromOffset(10, 0)
	topHighlight.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	topHighlight.BackgroundTransparency = 0.32
	topHighlight.BorderSizePixel = 0
	topHighlight.ZIndex = parent.ZIndex + 1
	topHighlight.Parent = parent

	local rimSpecGrad = Instance.new("UIGradient")
	rimSpecGrad.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.22, 0.12),
		NumberSequenceKeypoint.new(0.78, 0.12),
		NumberSequenceKeypoint.new(1, 1),
	})
	rimSpecGrad.Parent = topHighlight

	local borderEntry = { Stroke = stroke, IsAccent = isAccent, Scope = scope or "persistent" }
	table.insert(State.GlassBorders, borderEntry)
	return stroke, borderEntry
end

local function CreateHexagonEmblem(parent, width, zIndex)
	local rectH = math.max(5, math.round(width / math.sqrt(3)))
	local boundH = math.round(width * 2 / math.sqrt(3))
	local holder = Instance.new("Frame")
	holder.Size = UDim2.fromOffset(width, boundH)
	holder.BackgroundTransparency = 1
	holder.ZIndex = zIndex
	holder.Parent = parent

	local parts = {}
	local th = Theme()
	for _, rot in ipairs({ 0, 60, -60 }) do
		local r = Instance.new("Frame")
		r.AnchorPoint = Vector2.new(0.5, 0.5)
		r.Position = UDim2.fromScale(0.5, 0.5)
		r.Size = UDim2.fromOffset(width, rectH)
		r.Rotation = rot
		r.BackgroundColor3 = th.Accent
		r.BorderSizePixel = 0
		r.ZIndex = zIndex
		r.Parent = holder
		AddCorner(r, (width >= 24) and 2 or 1)
		table.insert(parts, r)
	end

	local hLbl = Instance.new("TextLabel")
	hLbl.Size = UDim2.fromScale(1, 1)
	hLbl.BackgroundTransparency = 1
	hLbl.Font = Enum.Font.GothamBlack
	hLbl.TextSize = math.max(10, math.round(width * 0.62))
	hLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
	hLbl.Text = "H"
	hLbl.ZIndex = zIndex + 1
	hLbl.Parent = holder

	return {
		Holder = holder,
		SetColor = function(col)
			for _, p in ipairs(parts) do
				if p and p.Parent then Tween(p, { BackgroundColor3 = col }, 0.22) end
			end
		end,
	}
end

local function CreateChevronIcon(parent, zIndex, col)
	local wrap = Instance.new("Frame")
	wrap.AnchorPoint = Vector2.new(0.5, 0.5)
	wrap.Position = UDim2.fromScale(0.5, 0.5)
	wrap.Size = UDim2.fromOffset(10, 10)
	wrap.BackgroundTransparency = 1
	wrap.ZIndex = zIndex
	wrap.Parent = parent

	local leftBar = Instance.new("Frame")
	leftBar.AnchorPoint = Vector2.new(0.5, 0.5)
	leftBar.Position = UDim2.fromOffset(3, 5)
	leftBar.Size = UDim2.fromOffset(6, 1.8)
	leftBar.Rotation = 45
	leftBar.BackgroundColor3 = col or Glass.TextMuted
	leftBar.BorderSizePixel = 0
	leftBar.ZIndex = zIndex
	leftBar.Parent = wrap
	AddCorner(leftBar, 99)

	local rightBar = Instance.new("Frame")
	rightBar.AnchorPoint = Vector2.new(0.5, 0.5)
	rightBar.Position = UDim2.fromOffset(7, 5)
	rightBar.Size = UDim2.fromOffset(6, 1.8)
	rightBar.Rotation = -45
	rightBar.BackgroundColor3 = col or Glass.TextMuted
	rightBar.BorderSizePixel = 0
	rightBar.ZIndex = zIndex
	rightBar.Parent = wrap
	AddCorner(rightBar, 99)

	return {
		Wrap = wrap,
		SetState = function(rotated, color, instant)
			local rot = rotated and 180 or 0
			if instant then
				wrap.Rotation = rot
				leftBar.BackgroundColor3 = color
				rightBar.BackgroundColor3 = color
			else
				Tween(wrap, { Rotation = rot }, 0.22)
				Tween(leftBar, { BackgroundColor3 = color }, 0.18)
				Tween(rightBar, { BackgroundColor3 = color }, 0.18)
			end
		end,
	}
end

local function CreateVectorIcon(parent, catName, zIndex)
	local box = Instance.new("Frame")
	box.Position = UDim2.fromOffset(11, 10)
	box.Size = UDim2.fromOffset(14, 14)
	box.BackgroundTransparency = 1
	box.ZIndex = zIndex
	box.Parent = parent

	local elements = {}
	local function mkPart(pos, size, corner, strokeOnly, rot)
		local f = Instance.new("Frame")
		f.Position = pos
		f.Size = size
		f.Rotation = rot or 0
		f.BorderSizePixel = 0
		f.ZIndex = zIndex
		f.Parent = box
		if corner then AddCorner(f, corner) end
		if strokeOnly then
			f.BackgroundTransparency = 1
			local st = Instance.new("UIStroke")
			st.Thickness = 1.4
			st.Color = Glass.TextSecondary
			st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			st.Parent = f
			table.insert(elements, { Obj = st, Prop = "Color" })
		else
			f.BackgroundColor3 = Glass.TextSecondary
			table.insert(elements, { Obj = f, Prop = "BackgroundColor3" })
		end
	end

	if catName == "Combat" then
		mkPart(UDim2.fromOffset(1, 1), UDim2.fromOffset(12, 12), 99, true)
		mkPart(UDim2.fromOffset(5, 5), UDim2.fromOffset(4, 4), 99, false)
	elseif catName == "Bot" then
		mkPart(UDim2.fromOffset(6, 0), UDim2.fromOffset(2, 3), 99, false)
		mkPart(UDim2.fromOffset(1, 3), UDim2.fromOffset(12, 10), 3, true)
		mkPart(UDim2.fromOffset(4, 6), UDim2.fromOffset(2, 3), 99, false)
		mkPart(UDim2.fromOffset(8, 6), UDim2.fromOffset(2, 3), 99, false)
	elseif catName == "Visuals" then
		mkPart(UDim2.fromOffset(0, 3), UDim2.fromOffset(14, 8), 99, true)
		mkPart(UDim2.fromOffset(5, 5), UDim2.fromOffset(4, 4), 99, false)
	elseif catName == "HUD" then
		mkPart(UDim2.fromOffset(1, 1), UDim2.fromOffset(5, 5), 2, false)
		mkPart(UDim2.fromOffset(8, 1), UDim2.fromOffset(5, 5), 2, false)
		mkPart(UDim2.fromOffset(1, 8), UDim2.fromOffset(5, 5), 2, false)
		mkPart(UDim2.fromOffset(8, 8), UDim2.fromOffset(5, 5), 2, true)
	elseif catName == "Building" then
		mkPart(UDim2.fromOffset(2, 2), UDim2.fromOffset(10, 10), 2, true, 45)
		mkPart(UDim2.fromOffset(5, 5), UDim2.fromOffset(4, 4), 1, false, 45)
	elseif catName == "Movement" then
		mkPart(UDim2.fromOffset(1, 2), UDim2.fromOffset(12, 2), 99, false)
		mkPart(UDim2.fromOffset(3, 6), UDim2.fromOffset(10, 2), 99, false)
		mkPart(UDim2.fromOffset(5, 10), UDim2.fromOffset(8, 2), 99, false)
	elseif catName == "Misc" then
		mkPart(UDim2.fromOffset(1, 5), UDim2.fromOffset(3, 3), 99, false)
		mkPart(UDim2.fromOffset(6, 5), UDim2.fromOffset(3, 3), 99, false)
		mkPart(UDim2.fromOffset(11, 5), UDim2.fromOffset(3, 3), 99, false)
	elseif catName == "Settings" then
		mkPart(UDim2.fromOffset(1, 3), UDim2.fromOffset(12, 2), 99, false)
		mkPart(UDim2.fromOffset(8, 1), UDim2.fromOffset(4, 6), 99, false)
		mkPart(UDim2.fromOffset(1, 9), UDim2.fromOffset(12, 2), 99, false)
		mkPart(UDim2.fromOffset(3, 7), UDim2.fromOffset(4, 6), 99, false)
	end

	return {
		Box = box,
		SetColor = function(col, instant)
			for _, item in ipairs(elements) do
				if item.Obj and item.Obj.Parent then
					if instant then item.Obj[item.Prop] = col else Tween(item.Obj, { [item.Prop] = col }, 0.16) end
				end
			end
		end,
	}
end

local function GetGuiParent()
	local ok, core = pcall(function()
		return game:GetService("CoreGui")
	end)
	if ok and core then
		local probe = Instance.new("Folder")
		local can = pcall(function() probe.Parent = core end)
		probe:Destroy()
		if can then return core end
	end
	return LocalPlayer:WaitForChild("PlayerGui")
end

local ScreenGui
local ScheduleAutoSave

local function ClampToViewport(target, pos)
	if not ScreenGui then return pos end
	local vp = ScreenGui.AbsoluteSize
	local sz = target.AbsoluteSize
	if vp.X < 300 or vp.Y < 200 or sz.X <= 0 or sz.Y <= 0 then return pos end
	local anchor = target.AnchorPoint
	local minLeft, maxLeft = 4, math.max(4, vp.X - sz.X - 4)
	local minTop, maxTop = 4, math.max(4, vp.Y - sz.Y - 4)
	local rawLeft = pos.X.Scale * vp.X + pos.X.Offset - anchor.X * sz.X
	local rawTop = pos.Y.Scale * vp.Y + pos.Y.Offset - anchor.Y * sz.Y
	local clampedLeft = math.clamp(rawLeft, minLeft, maxLeft)
	local clampedTop = math.clamp(rawTop, minTop, maxTop)
	return UDim2.new(pos.X.Scale, pos.X.Offset + (clampedLeft - rawLeft), pos.Y.Scale, pos.Y.Offset + (clampedTop - rawTop))
end

local function MakeDraggable(handle, target, checkFn, isHudWidget)
	local dragging, dragStart, startPos = false, nil, nil
	Track(handle.InputBegan:Connect(function(input)
		if State.Unloaded then return end
		if checkFn and not checkFn() then return end
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = input.Position
			startPos = target.Position
		end
	end))
	Track(UserInputService.InputChanged:Connect(function(input)
		if State.Unloaded or not dragging then return end
		if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
			local d = input.Position - dragStart
			target.Position = ClampToViewport(target, UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y))
		end
	end))
	Track(UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			if dragging and isHudWidget and ScheduleAutoSave then
				ScheduleAutoSave(true)
			end
			dragging = false
		end
	end))
end

-- Cleanup previous artifacts
local GuiParent = GetGuiParent()
for _, name in ipairs({ "HunterV_Client", "HunterV_Blur", "HunterDLS_Client", "HunterDLS_Blur", "HunterDLS_ColorCorr" }) do
	local oldG = GuiParent:FindFirstChild(name)
	if oldG then oldG:Destroy() end
	local oldL = Lighting:FindFirstChild(name)
	if oldL then oldL:Destroy() end
end
for _, wName in ipairs({ "HunterV_Builds", "HunterV_World3D", "HunterDLS_Builds", "HunterDLS_World3D" }) do
	local oldW = Workspace:FindFirstChild(wName)
	if oldW then oldW:Destroy() end
end
pcall(function() RunService:UnbindFromRenderStep("HunterV_Aim") end)
pcall(function() RunService:UnbindFromRenderStep("HunterDLS_Aim") end)
pcall(function() RunService:UnbindFromRenderStep("HunterDLS_SpinVis") end)

local BuildFolder = Instance.new("Folder")
BuildFolder.Name = "HunterDLS_Builds"
BuildFolder.Parent = Workspace

local World3DFolder = Instance.new("Folder")
World3DFolder.Name = "HunterDLS_World3D"
World3DFolder.Parent = Workspace

Track(Workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
	Camera = Workspace.CurrentCamera
end))

-- ==========================================
-- 2. MODULES REGISTRY (COMBAT, VISUALS, HUD, BUILDING, MOVEMENT, MISC, SETTINGS)
-- ==========================================
local Modules, ModuleOrder = {}, {}

local function RegisterModule(def)
	def.Enabled = def.Default or false
	def.DefaultEnabled = def.Default or false
	def.DefaultKeybind = def.Keybind
	def.Settings = def.Settings or {}
	for _, s in ipairs(def.Settings) do
		s.DefaultValue = s.Value
	end
	Modules[def.Id] = def
	table.insert(ModuleOrder, def)
	return def
end

-- COMBAT
RegisterModule({
	Id = "AimAssist",
	Name = "AimAssist",
	Category = "Combat",
	Desc = "Smooth head lock inside FOV.",
	DescRu = "Плавное наведение в голову цели в радиусе FOV.",
	Default = false,
	Settings = {
		{ Key = "TargetPart", Label = "Target Bone", LabelRu = "Часть тела", Type = "Selector", Options = { "Head", "UpperTorso", "Nearest" }, Value = "Head" },
		{ Key = "Trigger", Label = "Activation", LabelRu = "Активация", Type = "Selector", Options = { "Always", "HoldRMB", "HoldLMB" }, Value = "Always" },
		{ Key = "AimOrigin", Label = "Aim Center", LabelRu = "Центр FOV", Type = "Selector", Options = { "Auto", "Center", "Mouse" }, Value = "Auto" },
		{ Key = "FOV", Label = "FOV Radius", LabelRu = "Радиус FOV", Type = "Slider", Min = 30, Max = 500, Value = 180, Dec = 0, Suf = " px" },
		{ Key = "Smoothness", Label = "Smoothness", LabelRu = "Плавность", Type = "Slider", Min = 1, Max = 15, Value = 2, Dec = 0, Suf = "" },
		{ Key = "Prediction", Label = "Prediction", LabelRu = "Упреждение", Type = "Slider", Min = 0, Max = 0.25, Value = 0.05, Dec = 2, Suf = " s" },
		{ Key = "PingSync", Label = "Target Ping & Vel Sync", LabelRu = "Синхронизация цели", Type = "Toggle", Value = true },
		{ Key = "StickyLock", Label = "Sticky Target Lock", LabelRu = "Фиксация цели", Type = "Toggle", Value = true },
		{ Key = "MaxDist", Label = "Max Distance", LabelRu = "Макс. дистанция", Type = "Slider", Min = 50, Max = 1500, Value = 500, Dec = 0, Suf = " m" },
		{ Key = "ShowFOV", Label = "Draw FOV Ring", LabelRu = "Круг FOV", Type = "Toggle", Value = true },
		{ Key = "FOVFill", Label = "FOV Glass Fill", LabelRu = "Заливка FOV", Type = "Toggle", Value = true },
		{ Key = "WallCheck", Label = "Visibility Check", LabelRu = "Проверка стен", Type = "Toggle", Value = false },
		{ Key = "TeamCheck", Label = "Ignore Teammates", LabelRu = "Игнор команды", Type = "Toggle", Value = true },
	},
})

RegisterModule({
	Id = "AutoShot",
	Name = "AutoShot",
	Category = "Combat",
	Desc = "Fires automatically when AimAssist locks on head.",
	DescRu = "Авто-выстрел при наводке AimAssist на голову.",
	Default = false,
	Settings = {
		{ Key = "RequireAim", Label = "Work With Aim", LabelRu = "Связка с Aim", Type = "Toggle", Value = true },
		{ Key = "OnCrosshair", Label = "Wait Alignment", LabelRu = "Ждать наводки", Type = "Toggle", Value = true },
		{ Key = "Tolerance", Label = "Aim Tolerance", LabelRu = "Точность (px)", Type = "Slider", Min = 6, Max = 80, Value = 26, Dec = 0, Suf = " px" },
		{ Key = "FireDelay", Label = "Fire Delay", LabelRu = "Задержка выстрела", Type = "Slider", Min = 0.03, Max = 0.50, Value = 0.08, Dec = 2, Suf = " s" },
		{ Key = "MaxDist", Label = "Max Range", LabelRu = "Макс. дальность", Type = "Slider", Min = 30, Max = 1000, Value = 450, Dec = 0, Suf = " m" },
		{ Key = "TeamCheck", Label = "Ignore Teammates", LabelRu = "Игнор команды", Type = "Toggle", Value = true },
	},
})

RegisterModule({
	Id = "TriggerBot",
	Name = "TriggerBot",
	Category = "Combat",
	Desc = "Fires instantly whenever crosshair hovers enemy.",
	DescRu = "Стреляет мгновенно при наведении прицела на врага.",
	Default = false,
	Settings = {
		{ Key = "MaxDist", Label = "Trigger Range", LabelRu = "Дальность", Type = "Slider", Min = 30, Max = 1000, Value = 350, Dec = 0, Suf = " m" },
		{ Key = "TeamCheck", Label = "Ignore Teammates", LabelRu = "Игнор команды", Type = "Toggle", Value = true },
	},
})

RegisterModule({
	Id = "TargetStrafe",
	Name = "TargetStrafe",
	Category = "Combat",
	Desc = "Orbits smoothly around your AimAssist target.",
	DescRu = "Плавный стрейф по кругу вокруг цели AimAssist.",
	Default = false,
	Settings = {
		{ Key = "Radius", Label = "Orbit Radius", LabelRu = "Радиус орбиты", Type = "Slider", Min = 5, Max = 20, Value = 10, Dec = 1, Suf = " st" },
		{ Key = "Speed", Label = "Strafe Speed", LabelRu = "Скорость стрейфа", Type = "Slider", Min = 16, Max = 75, Value = 36, Dec = 0, Suf = "" },
		{ Key = "OnlyJump", Label = "Only Hold Space", LabelRu = "Только с Space", Type = "Toggle", Value = false },
	},
})

RegisterModule({
	Id = "SpinBot",
	Name = "SpinBot",
	Category = "Combat",
	Desc = "Spins rapidly for other players while keeping your camera & controls normal.",
	DescRu = "Быстрое вращение для других игроков с нормальной камерой у себя.",
	Default = false,
	Settings = {
		{ Key = "Mode", Label = "Spin Pattern", LabelRu = "Режим", Type = "Selector", Options = { "Spin", "Jitter", "Random" }, Value = "Spin" },
		{ Key = "Speed", Label = "Spin Speed", LabelRu = "Скорость (°/с)", Type = "Slider", Min = 180, Max = 3600, Value = 1800, Dec = 0, Suf = " °/s" },
		{ Key = "HideLocal", Label = "Hide Local Spin", LabelRu = "Скрыть у себя", Type = "Toggle", Value = false },
		{ Key = "PauseOnFire", Label = "Pause On Attack", LabelRu = "Пауза при атаке", Type = "Toggle", Value = true },
		{ Key = "YawOffset", Label = "Base Yaw Offset", LabelRu = "Смещение угла", Type = "Slider", Min = -180, Max = 180, Value = 0, Dec = 0, Suf = "°" },
	},
})

-- BOT
RegisterModule({
	Id = "BotESP",
	Name = "BotESP",
	Category = "Bot",
	Desc = "Boxes, chams, skeleton, health bars & tracers for NPC bots.",
	DescRu = "ESP, боксы, чамсы, шкала HP и трейсеры для ботов.",
	Default = false,
	Settings = {
		{ Key = "BoxStyle", Label = "Box Style", LabelRu = "Стиль бокса", Type = "Selector", Options = { "Corner", "Full2D", "Box3D", "Off" }, Value = "Corner" },
		{ Key = "ColorMode", Label = "Color Mode", LabelRu = "Режим цвета", Type = "Selector", Options = { "Violet", "Theme", "Health" }, Value = "Violet" },
		{ Key = "BoxFill", Label = "Glass Box Fill", LabelRu = "Заливка бокса", Type = "Toggle", Value = true },
		{ Key = "Chams", Label = "Glass Chams", LabelRu = "Чамсы (Highlight)", Type = "Toggle", Value = true },
		{ Key = "HealthBar", Label = "Health Bar", LabelRu = "Шкала HP", Type = "Toggle", Value = true },
		{ Key = "Skeleton", Label = "Skeleton", LabelRu = "Скелет", Type = "Toggle", Value = false },
		{ Key = "InfoTag", Label = "Name & HP Tag", LabelRu = "Имя и HP", Type = "Toggle", Value = true },
		{ Key = "Tracers", Label = "Draw Tracers", LabelRu = "Трейсеры", Type = "Toggle", Value = false },
		{ Key = "IgnoreAlly", Label = "Ignore Ally Folder", LabelRu = "Игнор союзников", Type = "Toggle", Value = true },
		{ Key = "MaxDist", Label = "Max Distance", LabelRu = "Макс. дистанция", Type = "Slider", Min = 50, Max = 2000, Value = 1000, Dec = 0, Suf = " m" },
	},
})

RegisterModule({
	Id = "BotAim",
	Name = "BotAim",
	Category = "Bot",
	Desc = "Smooth head lock specifically for NPC bots inside FOV.",
	DescRu = "Плавная наводка в голову ботов в радиусе FOV.",
	Default = false,
	Settings = {
		{ Key = "TargetPart", Label = "Target Bone", LabelRu = "Часть тела", Type = "Selector", Options = { "Head", "UpperTorso", "Nearest" }, Value = "Head" },
		{ Key = "Trigger", Label = "Activation", LabelRu = "Активация", Type = "Selector", Options = { "Always", "HoldRMB", "HoldLMB" }, Value = "Always" },
		{ Key = "FOV", Label = "FOV Radius", LabelRu = "Радиус FOV", Type = "Slider", Min = 30, Max = 600, Value = 240, Dec = 0, Suf = " px" },
		{ Key = "Smoothness", Label = "Smoothness", LabelRu = "Плавность", Type = "Slider", Min = 1, Max = 15, Value = 2, Dec = 0, Suf = "" },
		{ Key = "Prediction", Label = "Prediction", LabelRu = "Упреждение", Type = "Slider", Min = 0, Max = 0.25, Value = 0.04, Dec = 2, Suf = " s" },
		{ Key = "MaxDist", Label = "Max Distance", LabelRu = "Макс. дистанция", Type = "Slider", Min = 50, Max = 1500, Value = 600, Dec = 0, Suf = " m" },
		{ Key = "ShowFOV", Label = "Draw FOV Ring", LabelRu = "Круг FOV", Type = "Toggle", Value = true },
		{ Key = "WallCheck", Label = "Visibility Check", LabelRu = "Проверка стен", Type = "Toggle", Value = false },
		{ Key = "IgnoreAlly", Label = "Ignore Ally Folder", LabelRu = "Игнор союзников", Type = "Toggle", Value = true },
		{ Key = "AutoFire", Label = "Auto Shoot Bot", LabelRu = "Авто-выстрел", Type = "Toggle", Value = false },
	},
})

RegisterModule({
	Id = "BotKill",
	Name = "BotKill",
	Category = "Bot",
	Desc = "Auto-hunts, targets & eliminates nearest living NPC bots.",
	DescRu = "Авто-килка: ищет ботов, наводится в голову и убивает.",
	Default = false,
	Settings = {
		{ Key = "MoveMode", Label = "Hunt Mode", LabelRu = "Режим охоты", Type = "Selector", Options = { "MoveTo", "Orbit", "AimOnly", "BehindStep" }, Value = "MoveTo" },
		{ Key = "TargetPart", Label = "Target Bone", LabelRu = "Часть тела", Type = "Selector", Options = { "Head", "UpperTorso" }, Value = "Head" },
		{ Key = "MaxRange", Label = "Search Range", LabelRu = "Дальность поиска", Type = "Slider", Min = 30, Max = 1500, Value = 500, Dec = 0, Suf = " m" },
		{ Key = "StopDist", Label = "Combat Dist", LabelRu = "Дистанция боя", Type = "Slider", Min = 4, Max = 120, Value = 18, Dec = 0, Suf = " st" },
		{ Key = "Smoothness", Label = "Aim Smooth", LabelRu = "Плавность аима", Type = "Slider", Min = 1, Max = 12, Value = 1, Dec = 0, Suf = "" },
		{ Key = "FireDelay", Label = "Attack Delay", LabelRu = "Задержка атаки", Type = "Slider", Min = 0.03, Max = 0.50, Value = 0.08, Dec = 2, Suf = " s" },
		{ Key = "WallCheck", Label = "Visibility Check", LabelRu = "Проверка стен", Type = "Toggle", Value = false },
		{ Key = "IgnoreAlly", Label = "Ignore Ally Folder", LabelRu = "Игнор союзников", Type = "Toggle", Value = true },
	},
})

RegisterModule({
	Id = "HitMarkers",
	Name = "HitMarkers",
	Category = "Combat",
	Desc = "Crosshair hit flash and floating damage numbers.",
	DescRu = "Хитмаркер при попадании и всплывающий урон.",
	Default = true,
	Settings = {
		{ Key = "DamagePopup", Label = "Damage Popups", LabelRu = "Цифры урона", Type = "Toggle", Value = true },
		{ Key = "CrossFlash", Label = "Hit Flash (X)", LabelRu = "Вспышка (X)", Type = "Toggle", Value = true },
		{ Key = "MaxDist", Label = "Max Distance", LabelRu = "Макс. дистанция", Type = "Slider", Min = 50, Max = 1200, Value = 450, Dec = 0, Suf = " m" },
	},
})

-- VISUALS
RegisterModule({
	Id = "PlayerESP",
	Name = "PlayerESP",
	Category = "Visuals",
	Desc = "Corner/3D boxes, skeleton, chams & glass tags.",
	DescRu = "Боксы, скелет, чамсы, шкала HP и теги игроков.",
	Default = false,
	Settings = {
		{ Key = "BoxStyle", Label = "Box Style", LabelRu = "Стиль бокса", Type = "Selector", Options = { "Corner", "Full2D", "Box3D", "Off" }, Value = "Corner" },
		{ Key = "ColorMode", Label = "Color Mode", LabelRu = "Режим цвета", Type = "Selector", Options = { "Theme", "Health", "Team" }, Value = "Theme" },
		{ Key = "BoxFill", Label = "Glass Box Fill", LabelRu = "Заливка бокса", Type = "Toggle", Value = true },
		{ Key = "HealthBar", Label = "Side Health Bar", LabelRu = "Шкала HP сбоку", Type = "Toggle", Value = true },
		{ Key = "Skeleton", Label = "Skeleton & Joints", LabelRu = "Скелет и суставы", Type = "Toggle", Value = true },
		{ Key = "Chams", Label = "Silhouette Chams", LabelRu = "Подсветка Chams", Type = "Toggle", Value = true },
		{ Key = "InfoTag", Label = "Glass Name Tag", LabelRu = "Стеклянный тег", Type = "Toggle", Value = true },
		{ Key = "TeamCheck", Label = "Hide Teammates", LabelRu = "Скрыть союзников", Type = "Toggle", Value = true },
		{ Key = "MaxDist", Label = "Render Distance", LabelRu = "Дистанция ESP", Type = "Slider", Min = 100, Max = 3000, Value = 1500, Dec = 0, Suf = " m" },
	},
})

RegisterModule({
	Id = "Target3DRing",
	Name = "Target3DRing",
	Category = "Visuals",
	Desc = "3D glowing ring orbiting your locked target.",
	DescRu = "3D голографическое кольцо вокруг цели.",
	Default = true,
	Settings = {
		{ Key = "Radius", Label = "Ring Radius", LabelRu = "Радиус кольца", Type = "Slider", Min = 2, Max = 8, Value = 3.2, Dec = 1, Suf = " st" },
		{ Key = "Speed", Label = "Orbit Speed", LabelRu = "Скорость вращения", Type = "Slider", Min = 1, Max = 8, Value = 2.5, Dec = 1, Suf = "" },
	},
})

RegisterModule({
	Id = "ChinaHat",
	Name = "ChinaHat",
	Category = "Visuals",
	Desc = "3D glowing halo ring hovering above your head.",
	DescRu = "Светящийся 3D нимб-конус над головой персонажа.",
	Default = false,
	Settings = {
		{ Key = "ColorMode", Label = "Color Mode", LabelRu = "Цвет", Type = "Selector", Options = { "Theme", "Rainbow" }, Value = "Theme" },
		{ Key = "Radius", Label = "Halo Radius", LabelRu = "Радиус", Type = "Slider", Min = 1.4, Max = 3.6, Value = 2.2, Dec = 1, Suf = " st" },
		{ Key = "Height", Label = "Offset Y", LabelRu = "Высота", Type = "Slider", Min = 0.6, Max = 2.0, Value = 1.0, Dec = 1, Suf = " st" },
		{ Key = "FirstPerson", Label = "Show In 1st Person", LabelRu = "От 1-го лица", Type = "Toggle", Value = false },
	},
})

RegisterModule({
	Id = "MotionTrail",
	Name = "MotionTrail",
	Category = "Visuals",
	Desc = "Glowing ribbon trail following your movement.",
	DescRu = "Светящийся шлейф за персонажем при движении.",
	Default = false,
	Settings = {
		{ Key = "Lifetime", Label = "Trail Length", LabelRu = "Длина шлейфа", Type = "Slider", Min = 0.2, Max = 1.5, Value = 0.6, Dec = 1, Suf = " s" },
		{ Key = "Rainbow", Label = "Rainbow Glow", LabelRu = "Радужный цвет", Type = "Toggle", Value = false },
	},
})

RegisterModule({
	Id = "JumpCircles",
	Name = "JumpCircles",
	Category = "Visuals",
	Desc = "Expanding glass neon rings on every jump.",
	DescRu = "Расходящиеся неоновые кольца под ногами при прыжке.",
	Default = false,
	Settings = {
		{ Key = "MaxRadius", Label = "Ring Size", LabelRu = "Размер кольца", Type = "Slider", Min = 4, Max = 14, Value = 8, Dec = 0, Suf = " st" },
	},
})

RegisterModule({
	Id = "CustomCrosshair",
	Name = "Crosshair",
	Category = "Visuals",
	Desc = "Tactical Liquid Glass crosshair with dynamic spread.",
	DescRu = "Кастомный тактический прицел с динамикой.",
	Default = false,
	Settings = {
		{ Key = "ColorMode", Label = "Color", LabelRu = "Цвет", Type = "Selector", Options = { "Theme", "White", "Green" }, Value = "Theme" },
		{ Key = "Length", Label = "Line Length", LabelRu = "Длина линий", Type = "Slider", Min = 4, Max = 20, Value = 8, Dec = 0, Suf = " px" },
		{ Key = "Gap", Label = "Center Gap", LabelRu = "Зазор", Type = "Slider", Min = 2, Max = 16, Value = 5, Dec = 0, Suf = " px" },
		{ Key = "Thickness", Label = "Thickness", LabelRu = "Толщина", Type = "Slider", Min = 1, Max = 4, Value = 2, Dec = 0, Suf = " px" },
		{ Key = "CenterDot", Label = "Center Dot", LabelRu = "Точка в центре", Type = "Toggle", Value = true },
		{ Key = "Dynamic", Label = "Dynamic Spread", LabelRu = "Динамический разброс", Type = "Toggle", Value = true },
	},
})

RegisterModule({
	Id = "Tracers",
	Name = "Tracers",
	Category = "Visuals",
	Desc = "Directional lines from screen to enemies.",
	DescRu = "Линии от экрана к ближайшим противникам.",
	Default = false,
	Settings = {
		{ Key = "Origin", Label = "Origin", LabelRu = "Точка старта", Type = "Selector", Options = { "Bottom", "Center", "Mouse" }, Value = "Bottom" },
		{ Key = "TeamCheck", Label = "Hide Teammates", LabelRu = "Скрыть союзников", Type = "Toggle", Value = true },
		{ Key = "MaxDist", Label = "Render Distance", LabelRu = "Дистанция линий", Type = "Slider", Min = 100, Max = 3000, Value = 1500, Dec = 0, Suf = " m" },
	},
})

RegisterModule({
	Id = "WorldAmbience",
	Name = "WorldTint",
	Category = "Visuals",
	Desc = "Custom time of day, saturation and color grade.",
	DescRu = "Настройка времени суток, насыщенности и оттенка мира.",
	Default = false,
	Settings = {
		{ Key = "Preset", Label = "Color Grade", LabelRu = "Пресет цвета", Type = "Selector", Options = { "Neutral", "CyberBlue", "NightViolet", "WarmSunset" }, Value = "CyberBlue" },
		{ Key = "ClockTime", Label = "Time Of Day", LabelRu = "Время суток", Type = "Slider", Min = 0, Max = 24, Value = 20, Dec = 1, Suf = " h" },
		{ Key = "Saturation", Label = "Saturation", LabelRu = "Насыщенность", Type = "Slider", Min = -0.6, Max = 0.8, Value = 0.2, Dec = 1, Suf = "" },
		{ Key = "Contrast", Label = "Contrast", LabelRu = "Контраст", Type = "Slider", Min = -0.2, Max = 0.5, Value = 0.1, Dec = 2, Suf = "" },
	},
})

RegisterModule({
	Id = "CameraFOV",
	Name = "CameraFOV",
	Category = "Visuals",
	Desc = "Overrides default camera field of view angle.",
	DescRu = "Изменяет угол обзора камеры (FOV).",
	Default = false,
	Settings = {
		{ Key = "FOV", Label = "Field of View", LabelRu = "Угол обзора", Type = "Slider", Min = 65, Max = 120, Value = 95, Dec = 0, Suf = "°" },
	},
})

RegisterModule({
	Id = "Fullbright",
	Name = "Fullbright",
	Category = "Visuals",
	Desc = "Maximizes brightness and disables dark shadows.",
	DescRu = "Максимальная яркость мира и отключение теней.",
	Default = false,
})

RegisterModule({
	Id = "NoFog",
	Name = "NoFog",
	Category = "Visuals",
	Desc = "Removes atmospheric fog for clear vision.",
	DescRu = "Убирает туман для чистой видимости вдаль.",
	Default = false,
})

RegisterModule({
	Id = "ThirdPerson",
	Name = "ThirdPerson",
	Category = "Visuals",
	Desc = "Unlocks third-person zoom in 1st-person games.",
	DescRu = "Разблокирует отдаление камеры от 3-го лица.",
	Default = false,
})

-- HUD
RegisterModule({
	Id = "WatermarkHUD",
	Name = "WatermarkHUD",
	Category = "HUD",
	Desc = "HunterDLS glass pill showing FPS and ping.",
	DescRu = "Плашка HunterDLS со сглаженным FPS и пингом.",
	Default = true,
})

RegisterModule({
	Id = "TargetHUD",
	Name = "TargetHUD",
	Category = "HUD",
	Desc = "Target avatar, name, distance & smooth HP bar.",
	DescRu = "Аватар, имя, дистанция и плавная шкала HP цели.",
	Default = true,
	Settings = {
		{ Key = "Mode", Label = "Target Source", LabelRu = "Источник цели", Type = "Selector", Options = { "AimLock", "Crosshair" }, Value = "AimLock" },
	},
})

RegisterModule({
	Id = "ArrayList",
	Name = "ArrayList",
	Category = "HUD",
	Desc = "Sorted list of active modules with accent bars.",
	DescRu = "Список активных модулей, отсортированный по длине.",
	Default = true,
})

RegisterModule({
	Id = "RadarHUD",
	Name = "RadarHUD",
	Category = "HUD",
	Desc = "Draggable 2D minimap showing nearby players.",
	DescRu = "Перетаскиваемый 2D радар игроков вокруг.",
	Default = true,
	Settings = {
		{ Key = "Range", Label = "Radar Range", LabelRu = "Радиус радара", Type = "Slider", Min = 60, Max = 500, Value = 180, Dec = 0, Suf = " m" },
	},
})

RegisterModule({
	Id = "CoordsHud",
	Name = "CoordsHud",
	Category = "HUD",
	Desc = "Shows X, Y, Z coordinates and facing direction.",
	DescRu = "Отображает координаты X, Y, Z и сторону света.",
	Default = true,
})

RegisterModule({
	Id = "KeyStrokes",
	Name = "KeyStrokes",
	Category = "HUD",
	Desc = "Animated WASD and mouse click visualizer.",
	DescRu = "Индикатор нажатий клавиш WASD и кнопок мыши.",
	Default = true,
})

RegisterModule({
	Id = "Notifications",
	Name = "Notifications",
	Category = "HUD",
	Desc = "Floating glass toast alerts for toggles.",
	DescRu = "Всплывающие стеклянные уведомления о статусе.",
	Default = true,
})

-- BUILDING
RegisterModule({
	Id = "Scaffold",
	Name = "Scaffold",
	Category = "Building",
	Desc = "Places bridge blocks automatically beneath feet.",
	DescRu = "Автоматически ставит блоки моста под ногами.",
	Default = false,
	Settings = {
		{ Key = "GridSize", Label = "Block Size", LabelRu = "Размер блока", Type = "Slider", Min = 2, Max = 8, Value = 4, Dec = 0, Suf = " st" },
		{ Key = "KeepY", Label = "Keep Y-Level", LabelRu = "Фиксировать Y", Type = "Toggle", Value = false },
		{ Key = "NeonEdge", Label = "Accent Glow Edge", LabelRu = "Светящаяся обводка", Type = "Toggle", Value = true },
	},
})

RegisterModule({
	Id = "AutoTower",
	Name = "AutoTower",
	Category = "Building",
	Desc = "Hold Space to rapidly build a tower upward.",
	DescRu = "Зажми Space для быстрого строительства вверх.",
	Default = false,
	Settings = {
		{ Key = "Speed", Label = "Tower Speed", LabelRu = "Скорость подъёма", Type = "Slider", Min = 20, Max = 80, Value = 45, Dec = 0, Suf = "" },
	},
})

RegisterModule({
	Id = "BlockReach",
	Name = "BlockReach",
	Category = "Building",
	Desc = "3D grid preview: LMB to place, X to remove.",
	DescRu = "3D превью сетки: ЛКМ — поставить, X — удалить.",
	Default = false,
	Settings = {
		{ Key = "Reach", Label = "Build Reach", LabelRu = "Дальность стройки", Type = "Slider", Min = 15, Max = 120, Value = 60, Dec = 0, Suf = " st" },
		{ Key = "GridSize", Label = "Grid Snap", LabelRu = "Шаг сетки", Type = "Slider", Min = 2, Max = 8, Value = 4, Dec = 0, Suf = " st" },
	},
})

RegisterModule({
	Id = "ClearBuilds",
	Name = "ClearBuilds",
	Category = "Building",
	Desc = "Clears all client-placed blocks immediately.",
	DescRu = "Удаляет все поставленные клиентом блоки.",
	Default = false,
	IsAction = true,
})

-- MOVEMENT
RegisterModule({
	Id = "Speed",
	Name = "Speed",
	Category = "Movement",
	Desc = "Increases movement speed with CFrame assist.",
	DescRu = "Увеличивает скорость бега с поддержкой CFrame.",
	Default = false,
	Settings = {
		{ Key = "WalkSpeed", Label = "WalkSpeed", LabelRu = "Скорость бега", Type = "Slider", Min = 16, Max = 140, Value = 42, Dec = 0, Suf = "" },
		{ Key = "Bypass", Label = "CFrame Assist", LabelRu = "CFrame ускорение", Type = "Toggle", Value = true },
	},
})

RegisterModule({
	Id = "Fly",
	Name = "Fly",
	Category = "Movement",
	Desc = "Omnidirectional flight with WASD, Space, Ctrl.",
	DescRu = "Свободный полёт на WASD, Space и LeftCtrl.",
	Default = false,
	Settings = {
		{ Key = "FlyMode", Label = "Physics Mode", LabelRu = "Режим физики", Type = "Selector", Options = { "LinearVel", "Velocity" }, Value = "LinearVel" },
		{ Key = "FlySpeed", Label = "Flight Speed", LabelRu = "Скорость полёта", Type = "Slider", Min = 20, Max = 200, Value = 65, Dec = 0, Suf = "" },
	},
})

RegisterModule({
	Id = "NoClip",
	Name = "NoClip",
	Category = "Movement",
	Desc = "Disables character collisions to pass walls.",
	DescRu = "Отключает коллизию персонажа для прохода стен.",
	Default = false,
})

RegisterModule({
	Id = "InfiniteJump",
	Name = "InfiniteJump",
	Category = "Movement",
	Desc = "Allows jumping repeatedly in mid-air.",
	DescRu = "Позволяет бесконечно прыгать в воздухе.",
	Default = false,
})

RegisterModule({
	Id = "AirDash",
	Name = "AirDash",
	Category = "Movement",
	Desc = "Press R for a quick forward velocity burst.",
	DescRu = "Нажми R для быстрого рывка вперёд.",
	Default = false,
	Keybind = Enum.KeyCode.R,
})

-- MISC & SETTINGS
RegisterModule({
	Id = "ClickTP",
	Name = "ClickTP",
	Category = "Misc",
	Desc = "Hold LeftCtrl and Left-Click to teleport.",
	DescRu = "Зажми LeftCtrl + ЛКМ для телепорта в точку.",
	Default = false,
})

RegisterModule({
	Id = "AntiAFK",
	Name = "AntiAFK",
	Category = "Misc",
	Desc = "Prevents idle kick timers automatically.",
	DescRu = "Автоматически предотвращает кик за АФК.",
	Default = true,
})

RegisterModule({
	Id = "ConfigManager",
	Name = "Config",
	Category = "Settings",
	Desc = "Auto-save, multi-account sync & transfer (@" .. LocalPlayer.Name .. ").",
	DescRu = "Автосохранение, синхронизация и перенос (@" .. LocalPlayer.Name .. ").",
	Default = false,
	HideToggle = true,
	Settings = {
		{ Key = "AutoSave", Label = "Auto-Save Changes", LabelRu = "Автосохранение", Type = "Toggle", Value = true },
		{ Key = "SharedSync", Label = "Sync Across Accounts", LabelRu = "Общая синхронизация", Type = "Toggle", Value = true },
		{ Key = "SaveNow", Label = "Save & Sync Now", LabelRu = "Сохранить и синхр.", Type = "Action", ActionId = "Save" },
		{ Key = "LoadNow", Label = "Load / Sync Config", LabelRu = "Загрузить / синхр.", Type = "Action", ActionId = "Load" },
		{ Key = "ExportClip", Label = "Copy Config Code", LabelRu = "Копировать конфиг", Type = "Action", ActionId = "Export" },
		{ Key = "ImportClip", Label = "Paste Config Code", LabelRu = "Вставить конфиг", Type = "Action", ActionId = "Import" },
		{ Key = "ResetAll", Label = "Reset Everything", LabelRu = "Сбросить всё до нуля", Type = "Action", ActionId = "ResetAll" },
	},
})

RegisterModule({
	Id = "LayoutMode",
	Name = "GUI Layout",
	Category = "Settings",
	Desc = "Customize language, columns and glass theme.",
	DescRu = "Язык интерфейса (RU/EN), колонки и тема стекла.",
	Default = false,
	HideToggle = true,
	Settings = {
		{ Key = "Language", Label = "Language / Язык", LabelRu = "Язык / Language", Type = "Selector", Options = { "RU", "EN" }, Value = "RU" },
		{ Key = "Columns", Label = "List Layout", LabelRu = "Сетка карточек", Type = "Selector", Options = { "2-Column", "1-Column" }, Value = "2-Column" },
		{ Key = "Theme", Label = "Glass Theme", LabelRu = "Тема стекла", Type = "Selector", Options = { "Blue", "Ice", "Amethyst", "Emerald", "Crimson", "Sunset" }, Value = "Blue" },
	},
})

RegisterModule({
	Id = "MenuBlur",
	Name = "MenuBlur",
	Category = "Settings",
	Desc = "Frosted depth blur behind the Liquid Glass GUI.",
	DescRu = "Размытие фона позади стеклянного меню.",
	Default = true,
	Settings = {
		{ Key = "BlurSize", Label = "Blur Strength", LabelRu = "Сила размытия", Type = "Slider", Min = 4, Max = 32, Value = 18, Dec = 0, Suf = "" },
	},
})

RegisterModule({
	Id = "LockHUD",
	Name = "LockHUD",
	Category = "Settings",
	Desc = "Locks all HUD widgets to prevent dragging.",
	DescRu = "Блокирует перемещение виджетов HUD.",
	Default = false,
})

RegisterModule({
	Id = "UnloadClient",
	Name = "Unload",
	Category = "Settings",
	Desc = "Cleanly unloads HunterDLS and restores defaults.",
	DescRu = "Полная выгрузка HunterDLS и очистка памяти.",
	Default = false,
	IsAction = true,
})

local function GetSetting(modId, key)
	local m = Modules[modId]
	if not m then return nil end
	for _, s in ipairs(m.Settings) do
		if s.Key == key then return s.Value end
	end
	return nil
end

-- ==========================================
-- 3. SCREENGUI, BLUR, COLOR CORRECTION & POOLS
-- ==========================================
local MenuBlur = Instance.new("BlurEffect")
MenuBlur.Name = "HunterDLS_Blur"
MenuBlur.Size = GetSetting("MenuBlur", "BlurSize") or 18
MenuBlur.Enabled = Modules.MenuBlur.Enabled
MenuBlur.Parent = Lighting

local WorldCC = Instance.new("ColorCorrectionEffect")
WorldCC.Name = "HunterDLS_ColorCorr"
WorldCC.Enabled = false
WorldCC.Parent = Lighting

ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "HunterDLS_Client"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = GuiParent

local VisualLayer = Instance.new("Frame")
VisualLayer.Name = "VisualLayer"
VisualLayer.Size = UDim2.fromScale(1, 1)
VisualLayer.BackgroundTransparency = 1
VisualLayer.BorderSizePixel = 0
VisualLayer.ZIndex = 1
VisualLayer.Parent = ScreenGui

-- 3D Target Ring Pool (24 segments)
local RingSegments = {}
for i = 1, 24 do
	local seg = Instance.new("Part")
	seg.Name = "HunterDLS_RingSeg"
	seg.Anchored = true
	seg.CanCollide = false
	seg.CanQuery = false
	seg.CanTouch = false
	seg.CastShadow = false
	seg.Material = Enum.Material.Neon
	seg.Size = Vector3.new(0.14, 0.14, 0.95)
	seg.Transparency = 1
	seg.Parent = World3DFolder
	RingSegments[i] = seg
end

local function Set3DRingVisible(vis)
	if State.RingVisible == vis then return end
	State.RingVisible = vis
	local tr = vis and 0.22 or 1
	for i = 1, 24 do
		RingSegments[i].Transparency = tr
	end
end

-- ChinaHat 3D Halo Pool (24 angled segments forming glowing halo cone)
local HatSegments = {}
for i = 1, 24 do
	local seg = Instance.new("Part")
	seg.Name = "HunterDLS_ChinaHat"
	seg.Anchored = true
	seg.CanCollide = false
	seg.CanQuery = false
	seg.CanTouch = false
	seg.CastShadow = false
	seg.Material = Enum.Material.Neon
	seg.Size = Vector3.new(0.18, 0.08, 0.65)
	seg.Transparency = 1
	seg.Parent = World3DFolder
	HatSegments[i] = seg
end

local function SetChinaHatVisible(vis)
	if State.HatVisible == vis then return end
	State.HatVisible = vis
	local tr = vis and 0.28 or 1
	for i = 1, 24 do
		HatSegments[i].Transparency = tr
	end
end

-- JumpCircles Pool (6 expanding neon SurfaceGui rings)
local JumpCirclePool = {}
for i = 1, 6 do
	local part = Instance.new("Part")
	part.Name = "HunterDLS_JumpCircle"
	part.Anchored = true
	part.CanCollide = false
	part.CanQuery = false
	part.CanTouch = false
	part.CastShadow = false
	part.Transparency = 1
	part.Size = Vector3.new(1, 0.05, 1)
	part.Parent = World3DFolder

	local sg = Instance.new("SurfaceGui")
	sg.Face = Enum.NormalId.Top
	sg.LightInfluence = 0
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = 32
	sg.Enabled = false
	sg.Parent = part

	local ring = Instance.new("Frame")
	ring.AnchorPoint = Vector2.new(0.5, 0.5)
	ring.Position = UDim2.fromScale(0.5, 0.5)
	ring.Size = UDim2.new(0.92, 0, 0.92, 0)
	ring.BackgroundTransparency = 1
	ring.Parent = sg
	AddCorner(ring, 999)

	local st = Instance.new("UIStroke")
	st.Thickness = 4
	st.Transparency = 0
	st.Color = Theme().Bright
	st.Parent = ring

	JumpCirclePool[i] = { Part = part, Gui = sg, Stroke = st, Active = false, Age = 0, MaxAge = 0.65, MaxR = 8, Origin = Vector3.zero }
end

local function SpawnJumpCircle(pos)
	if State.Unloaded or not Modules.JumpCircles.Enabled then return end
	local slot = JumpCirclePool[1]
	for _, jc in ipairs(JumpCirclePool) do
		if not jc.Active then slot = jc; break end
		if jc.Age > slot.Age then slot = jc end
	end
	slot.Active = true
	slot.Age = 0
	slot.MaxR = GetSetting("JumpCircles", "MaxRadius") or 8
	slot.Origin = pos
	slot.Part.Size = Vector3.new(1, 0.05, 1)
	slot.Part.Position = pos
	slot.Stroke.Color = Theme().Bright
	slot.Stroke.Transparency = 0.05
	slot.Gui.Enabled = true
end

-- Damage Popups Pool (8 pooled BillboardGuis)
local DamagePopupPool = {}
for i = 1, 8 do
	local bb = Instance.new("BillboardGui")
	bb.Name = "HunterDLS_DmgPopup"
	bb.Size = UDim2.fromOffset(70, 26)
	bb.AlwaysOnTop = true
	bb.Enabled = false
	bb.Parent = ScreenGui

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamBlack
	lbl.TextSize = 14
	lbl.TextColor3 = Color3.fromRGB(255, 108, 124)
	lbl.TextStrokeTransparency = 0.35
	lbl.Text = ""
	lbl.Parent = bb

	DamagePopupPool[i] = { Gui = bb, Label = lbl, Active = false, Age = 0, BaseOffset = Vector3.zero }
end

local function SpawnDamagePopup(adornee, amount)
	if State.Unloaded or not adornee then return end
	local slot = DamagePopupPool[1]
	for _, dp in ipairs(DamagePopupPool) do
		if not dp.Active then slot = dp; break end
		if dp.Age > slot.Age then slot = dp end
	end
	slot.Active = true
	slot.Age = 0
	slot.BaseOffset = Vector3.new((math.random() - 0.5) * 1.6, 1.5, (math.random() - 0.5) * 1.6)
	slot.Gui.Adornee = adornee
	slot.Gui.StudsOffset = slot.BaseOffset
	slot.Label.Text = "-" .. tostring(math.max(1, math.floor(amount + 0.5)))
	slot.Label.TextTransparency = 0
	slot.Label.TextStrokeTransparency = 0.35
	slot.Gui.Enabled = true
end

-- HitMarker 2D X Pool (4 rotated frames)
local HitMarkerLines = {}
for i = 1, 4 do
	local f = Instance.new("Frame")
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Size = UDim2.fromOffset(9, 2)
	f.Rotation = (i % 2 == 1) and 45 or -45
	f.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	f.BorderSizePixel = 0
	f.Visible = false
	f.ZIndex = 4
	f.Parent = VisualLayer
	AddCorner(f, 99)
	HitMarkerLines[i] = f
end

-- Custom Crosshair Pool (4 lines + center dot)
local CrosshairLines = {}
for i = 1, 4 do
	local f = Instance.new("Frame")
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.BorderSizePixel = 0
	f.Visible = false
	f.ZIndex = 4
	f.Parent = VisualLayer
	AddCorner(f, 99)
	CrosshairLines[i] = f
end
local CrosshairDot = Instance.new("Frame")
CrosshairDot.AnchorPoint = Vector2.new(0.5, 0.5)
CrosshairDot.Size = UDim2.fromOffset(3, 3)
CrosshairDot.BorderSizePixel = 0
CrosshairDot.Visible = false
CrosshairDot.ZIndex = 4
CrosshairDot.Parent = VisualLayer
AddCorner(CrosshairDot, 99)

-- ReachPreview
local ReachPreview = Instance.new("Part")
ReachPreview.Name = "HunterDLS_ReachPreview"
ReachPreview.Anchored = true
ReachPreview.CanCollide = false
ReachPreview.CanQuery = false
ReachPreview.CanTouch = false
ReachPreview.CastShadow = false
ReachPreview.Transparency = 1
ReachPreview.Material = Enum.Material.Neon
ReachPreview.Parent = World3DFolder

local ReachBox = Instance.new("SelectionBox")
ReachBox.Adornee = ReachPreview
ReachBox.LineThickness = 0.04
ReachBox.Visible = false
ReachBox.Parent = ReachPreview

local FOVCircle = Instance.new("Frame")
FOVCircle.Name = "HunterDLS_FOV"
FOVCircle.AnchorPoint = Vector2.new(0.5, 0.5)
FOVCircle.Position = UDim2.fromScale(0.5, 0.5)
local initFov = GetSetting("AimAssist", "FOV") or 180
FOVCircle.Size = UDim2.fromOffset(initFov * 2, initFov * 2)
FOVCircle.BackgroundColor3 = Theme().Accent
FOVCircle.BackgroundTransparency = GetSetting("AimAssist", "FOVFill") and 0.90 or 1
FOVCircle.BorderSizePixel = 0
FOVCircle.Visible = false
FOVCircle.ZIndex = 2
FOVCircle.Parent = ScreenGui
AddCorner(FOVCircle, 999)

local FOVGrad = Instance.new("UIGradient")
FOVGrad.Rotation = 45
FOVGrad.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.15),
	NumberSequenceKeypoint.new(0.5, 0.80),
	NumberSequenceKeypoint.new(1, 0.15),
})
FOVGrad.Parent = FOVCircle

local FOVStroke = Instance.new("UIStroke")
FOVStroke.Thickness = 1.4
FOVStroke.Color = Theme().Bright
FOVStroke.Transparency = 0.2
FOVStroke.Parent = FOVCircle

-- ==========================================
-- 4. TOAST NOTIFICATIONS
-- ==========================================
local ToastHolder = Instance.new("Frame")
ToastHolder.Name = "HunterDLS_Toasts"
ToastHolder.AnchorPoint = Vector2.new(1, 1)
ToastHolder.Position = UDim2.new(1, -18, 1, -18)
ToastHolder.Size = UDim2.fromOffset(264, 290)
ToastHolder.BackgroundTransparency = 1
ToastHolder.ClipsDescendants = true
ToastHolder.ZIndex = 30
ToastHolder.Parent = ScreenGui

local ToastLayout = Instance.new("UIListLayout")
ToastLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
ToastLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
ToastLayout.Padding = UDim.new(0, 6)
ToastLayout.Parent = ToastHolder

local ActiveToasts = {}

local function DismissToast(entry)
	if not entry or entry.Dismissed then return end
	entry.Dismissed = true
	local idx = table.find(ActiveToasts, entry)
	if idx then table.remove(ActiveToasts, idx) end
	local toast = entry.Frame
	if not toast or not toast.Parent then return end
	Tween(toast, { BackgroundTransparency = 1, Size = UDim2.fromOffset(238, 0) }, 0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
	Tween(entry.Title, { TextTransparency = 1 }, 0.15)
	Tween(entry.Sub, { TextTransparency = 1 }, 0.15)
	Tween(entry.Bar, { BackgroundTransparency = 1 }, 0.15)
	if entry.BorderEntry and entry.BorderEntry.Stroke then
		Tween(entry.BorderEntry.Stroke, { Transparency = 1 }, 0.15)
	end
	task.delay(0.22, function()
		if entry.BorderEntry then
			local bIdx = table.find(State.GlassBorders, entry.BorderEntry)
			if bIdx then table.remove(State.GlassBorders, bIdx) end
		end
		if toast and toast.Parent then toast:Destroy() end
	end)
end

local function PushNotification(title, sub, active)
	if State.Unloaded or not Modules.Notifications or not Modules.Notifications.Enabled then return end
	while #ActiveToasts >= 5 do
		DismissToast(ActiveToasts[1])
	end

	local th = Theme()
	local toast = Instance.new("Frame")
	toast.Size = UDim2.fromOffset(238, 0)
	toast.BackgroundColor3 = Glass.WindowBg
	toast.ClipsDescendants = true
	toast.ZIndex = 31
	toast.Parent = ToastHolder
	local _, borderEntry = ApplyLiquidGlass(toast, 0.16, 12, active, "toast")

	local bar = Instance.new("Frame")
	bar.Size = UDim2.new(0, 3, 1, -14)
	bar.Position = UDim2.fromOffset(9, 7)
	bar.BackgroundColor3 = active and th.Bright or Glass.TextMuted
	bar.BorderSizePixel = 0
	bar.ZIndex = 32
	bar.Parent = toast
	AddCorner(bar, 99)

	local t1 = Instance.new("TextLabel")
	t1.Position = UDim2.fromOffset(19, 6)
	t1.Size = UDim2.new(1, -26, 0, 16)
	t1.BackgroundTransparency = 1
	t1.Font = Enum.Font.GothamBold
	t1.TextSize = 12
	t1.TextColor3 = Glass.TextPrimary
	t1.TextXAlignment = Enum.TextXAlignment.Left
	t1.TextTruncate = Enum.TextTruncate.AtEnd
	t1.Text = title
	t1.ZIndex = 32
	t1.Parent = toast

	local t2 = Instance.new("TextLabel")
	t2.Position = UDim2.fromOffset(19, 22)
	t2.Size = UDim2.new(1, -26, 0, 14)
	t2.BackgroundTransparency = 1
	t2.Font = Enum.Font.Gotham
	t2.TextSize = 11
	t2.TextColor3 = Glass.TextSecondary
	t2.TextXAlignment = Enum.TextXAlignment.Left
	t2.TextTruncate = Enum.TextTruncate.AtEnd
	t2.Text = sub
	t2.ZIndex = 32
	t2.Parent = toast

	local entry = { Frame = toast, Title = t1, Sub = t2, Bar = bar, BorderEntry = borderEntry, Dismissed = false }
	table.insert(ActiveToasts, entry)
	Tween(toast, { Size = UDim2.fromOffset(238, 44) }, 0.22, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)

	task.delay(2.0, function()
		if not State.Unloaded then DismissToast(entry) end
	end)
end

-- ==========================================
-- 5. LIQUID GLASS HUD WIDGETS
-- ==========================================
local function CanDragHUD()
	return not Modules.LockHUD.Enabled
end

local WatermarkHUD = Instance.new("Frame")
WatermarkHUD.Name = "WatermarkHUD"
WatermarkHUD.Size = UDim2.fromOffset(248, 36)
WatermarkHUD.Position = UDim2.fromOffset(18, 18)
WatermarkHUD.BackgroundColor3 = Glass.WindowBg
WatermarkHUD.Visible = Modules.WatermarkHUD.Enabled
WatermarkHUD.ZIndex = 5
WatermarkHUD.Parent = ScreenGui
ApplyLiquidGlass(WatermarkHUD, 0.18, 12, true, "persistent")
MakeDraggable(WatermarkHUD, WatermarkHUD, CanDragHUD, true)

local WatermarkLogo = CreateHexagonEmblem(WatermarkHUD, 19, 6)
WatermarkLogo.Holder.AnchorPoint = Vector2.new(0, 0.5)
WatermarkLogo.Holder.Position = UDim2.new(0, 9, 0.5, 0)

local WatermarkText = Instance.new("TextLabel")
WatermarkText.Position = UDim2.fromOffset(35, 0)
WatermarkText.Size = UDim2.new(1, -44, 1, 0)
WatermarkText.BackgroundTransparency = 1
WatermarkText.RichText = true
WatermarkText.Font = Enum.Font.GothamBold
WatermarkText.TextSize = 11
WatermarkText.TextColor3 = Glass.TextPrimary
WatermarkText.TextXAlignment = Enum.TextXAlignment.Left
WatermarkText.Text = 'Hunter<font color="#82C3FF">DLS</font>  •  60 FPS  •  0 ms'
WatermarkText.ZIndex = 6
WatermarkText.Parent = WatermarkHUD

local lastWmLen = 0
local function UpdateWatermarkText(fps, ping)
	local th = Theme()
	local hex = string.format("#%02X%02X%02X", math.floor(th.Bright.R * 255), math.floor(th.Bright.G * 255), math.floor(th.Bright.B * 255))
	local plain = string.format("HunterDLS  •  %d FPS  •  %d ms", fps, ping)
	WatermarkText.Text = string.format('Hunter<font color="%s">DLS</font>  •  %d FPS  •  %d ms', hex, fps, ping)
	if #plain ~= lastWmLen then
		lastWmLen = #plain
		local sz = TextService:GetTextSize(plain, 11, Enum.Font.GothamBold, Vector2.new(600, 36))
		WatermarkHUD.Size = UDim2.fromOffset(math.max(204, math.ceil(sz.X) + 50), 36)
	end
end
UpdateWatermarkText(60, 0)

local TargetHUD = Instance.new("Frame")
TargetHUD.Name = "TargetHUD"
TargetHUD.AnchorPoint = Vector2.new(0.5, 0)
TargetHUD.Position = UDim2.new(0.5, 0, 0, 18)
TargetHUD.Size = UDim2.fromOffset(252, 56)
TargetHUD.BackgroundColor3 = Glass.WindowBg
TargetHUD.Visible = false
TargetHUD.ZIndex = 5
TargetHUD.Parent = ScreenGui
ApplyLiquidGlass(TargetHUD, 0.18, 14, true, "persistent")
MakeDraggable(TargetHUD, TargetHUD, CanDragHUD, true)

local TargetAvatar = Instance.new("ImageLabel")
TargetAvatar.Position = UDim2.fromOffset(10, 10)
TargetAvatar.Size = UDim2.fromOffset(36, 36)
TargetAvatar.BackgroundColor3 = Glass.PillBg
TargetAvatar.BackgroundTransparency = 0.25
TargetAvatar.BorderSizePixel = 0
TargetAvatar.ZIndex = 6
TargetAvatar.Parent = TargetHUD
AddCorner(TargetAvatar, 99)

local TargetNameLbl = Instance.new("TextLabel")
TargetNameLbl.Position = UDim2.fromOffset(54, 8)
TargetNameLbl.Size = UDim2.new(1, -64, 0, 16)
TargetNameLbl.BackgroundTransparency = 1
TargetNameLbl.Font = Enum.Font.GothamBold
TargetNameLbl.TextSize = 12
TargetNameLbl.TextColor3 = Glass.TextPrimary
TargetNameLbl.TextXAlignment = Enum.TextXAlignment.Left
TargetNameLbl.TextTruncate = Enum.TextTruncate.AtEnd
TargetNameLbl.Text = L().Target
TargetNameLbl.ZIndex = 6
TargetNameLbl.Parent = TargetHUD

local TargetSubLbl = Instance.new("TextLabel")
TargetSubLbl.Position = UDim2.fromOffset(54, 24)
TargetSubLbl.Size = UDim2.new(1, -64, 0, 12)
TargetSubLbl.BackgroundTransparency = 1
TargetSubLbl.Font = Enum.Font.GothamMedium
TargetSubLbl.TextSize = 10
TargetSubLbl.TextColor3 = Glass.TextSecondary
TargetSubLbl.TextXAlignment = Enum.TextXAlignment.Left
TargetSubLbl.Text = "100 / 100 HP  •  0m"
TargetSubLbl.ZIndex = 6
TargetSubLbl.Parent = TargetHUD

local TargetHPBg = Instance.new("Frame")
TargetHPBg.Position = UDim2.fromOffset(54, 41)
TargetHPBg.Size = UDim2.new(1, -66, 0, 6)
TargetHPBg.BackgroundColor3 = Glass.PillBg
TargetHPBg.BorderSizePixel = 0
TargetHPBg.ClipsDescendants = true
TargetHPBg.ZIndex = 6
TargetHPBg.Parent = TargetHUD
AddCorner(TargetHPBg, 99)

local TargetHPTrail = Instance.new("Frame")
TargetHPTrail.Size = UDim2.fromScale(1, 1)
TargetHPTrail.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
TargetHPTrail.BackgroundTransparency = 0.55
TargetHPTrail.BorderSizePixel = 0
TargetHPTrail.ZIndex = 7
TargetHPTrail.Parent = TargetHPBg
AddCorner(TargetHPTrail, 99)

local TargetHPFill = Instance.new("Frame")
TargetHPFill.Size = UDim2.fromScale(1, 1)
TargetHPFill.BackgroundColor3 = Theme().Bright
TargetHPFill.BorderSizePixel = 0
TargetHPFill.ZIndex = 8
TargetHPFill.Parent = TargetHPBg
AddCorner(TargetHPFill, 99)

local CoordsHUD = Instance.new("Frame")
CoordsHUD.Name = "CoordsHUD"
CoordsHUD.Size = UDim2.fromOffset(248, 32)
CoordsHUD.Position = UDim2.fromOffset(18, 60)
CoordsHUD.BackgroundColor3 = Glass.WindowBg
CoordsHUD.Visible = Modules.CoordsHud.Enabled
CoordsHUD.ZIndex = 5
CoordsHUD.Parent = ScreenGui
ApplyLiquidGlass(CoordsHUD, 0.20, 10, false, "persistent")
MakeDraggable(CoordsHUD, CoordsHUD, CanDragHUD, true)

local CoordsText = Instance.new("TextLabel")
CoordsText.Position = UDim2.fromOffset(12, 0)
CoordsText.Size = UDim2.new(1, -24, 1, 0)
CoordsText.BackgroundTransparency = 1
CoordsText.Font = Enum.Font.GothamMedium
CoordsText.TextSize = 11
CoordsText.TextColor3 = Glass.TextPrimary
CoordsText.TextXAlignment = Enum.TextXAlignment.Left
CoordsText.Text = "XYZ: 0, 0, 0  [N]"
CoordsText.ZIndex = 6
CoordsText.Parent = CoordsHUD

local KeyStrokesHUD = Instance.new("Frame")
KeyStrokesHUD.Name = "KeyStrokesHUD"
KeyStrokesHUD.Size = UDim2.fromOffset(132, 114)
KeyStrokesHUD.Position = UDim2.fromOffset(18, 100)
KeyStrokesHUD.BackgroundTransparency = 1
KeyStrokesHUD.Visible = Modules.KeyStrokes.Enabled
KeyStrokesHUD.ZIndex = 5
KeyStrokesHUD.Parent = ScreenGui
MakeDraggable(KeyStrokesHUD, KeyStrokesHUD, CanDragHUD, true)

local KeyCapFrames = {}
local function CreateKeyCap(id, label, pos, size)
	local cap = Instance.new("Frame")
	cap.Position = pos
	cap.Size = size
	cap.BackgroundColor3 = Glass.WindowBg
	cap.ZIndex = 5
	cap.Parent = KeyStrokesHUD
	local st = ApplyLiquidGlass(cap, 0.20, 9, false, "persistent")

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 11
	lbl.TextColor3 = Glass.TextPrimary
	lbl.Text = label
	lbl.ZIndex = 6
	lbl.Parent = cap

	KeyCapFrames[id] = { Frame = cap, Stroke = st, Label = lbl, Alpha = 0 }
end

CreateKeyCap("W", "W", UDim2.fromOffset(45, 0), UDim2.fromOffset(42, 36))
CreateKeyCap("A", "A", UDim2.fromOffset(0, 40), UDim2.fromOffset(42, 36))
CreateKeyCap("S", "S", UDim2.fromOffset(45, 40), UDim2.fromOffset(42, 36))
CreateKeyCap("D", "D", UDim2.fromOffset(90, 40), UDim2.fromOffset(42, 36))
CreateKeyCap("LMB", "LMB", UDim2.fromOffset(0, 80), UDim2.fromOffset(64, 34))
CreateKeyCap("RMB", "RMB", UDim2.fromOffset(68, 80), UDim2.fromOffset(64, 34))

local RadarHUD = Instance.new("Frame")
RadarHUD.Name = "RadarHUD"
RadarHUD.Size = UDim2.fromOffset(132, 152)
RadarHUD.Position = UDim2.fromOffset(18, 222)
RadarHUD.BackgroundColor3 = Glass.WindowBg
RadarHUD.Visible = Modules.RadarHUD.Enabled
RadarHUD.ZIndex = 5
RadarHUD.Parent = ScreenGui
ApplyLiquidGlass(RadarHUD, 0.20, 12, false, "persistent")
MakeDraggable(RadarHUD, RadarHUD, CanDragHUD, true)

local RadarLbl = Instance.new("TextLabel")
RadarLbl.Position = UDim2.fromOffset(10, 2)
RadarLbl.Size = UDim2.new(1, -20, 0, 18)
RadarLbl.BackgroundTransparency = 1
RadarLbl.Font = Enum.Font.GothamBold
RadarLbl.TextSize = 10
RadarLbl.TextColor3 = Glass.TextSecondary
RadarLbl.TextXAlignment = Enum.TextXAlignment.Left
RadarLbl.Text = L().Radar
RadarLbl.ZIndex = 6
RadarLbl.Parent = RadarHUD

local RadarBox = Instance.new("Frame")
RadarBox.Position = UDim2.fromOffset(6, 22)
RadarBox.Size = UDim2.new(1, -12, 1, -28)
RadarBox.BackgroundColor3 = Glass.CardBg
RadarBox.BackgroundTransparency = 0.40
RadarBox.BorderSizePixel = 0
RadarBox.ClipsDescendants = true
RadarBox.ZIndex = 6
RadarBox.Parent = RadarHUD
AddCorner(RadarBox, 8)

for _, cfg in ipairs({
	{ Size = UDim2.new(1, 0, 0, 1) },
	{ Size = UDim2.new(0, 1, 1, 0) },
}) do
	local line = Instance.new("Frame")
	line.AnchorPoint = Vector2.new(0.5, 0.5)
	line.Position = UDim2.fromScale(0.5, 0.5)
	line.Size = cfg.Size
	line.BackgroundColor3 = Glass.Border
	line.BackgroundTransparency = 0.85
	line.BorderSizePixel = 0
	line.ZIndex = 6
	line.Parent = RadarBox
end

local SelfRadarDot = Instance.new("Frame")
SelfRadarDot.AnchorPoint = Vector2.new(0.5, 0.5)
SelfRadarDot.Position = UDim2.fromScale(0.5, 0.5)
SelfRadarDot.Size = UDim2.fromOffset(6, 6)
SelfRadarDot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
SelfRadarDot.BorderSizePixel = 0
SelfRadarDot.ZIndex = 8
SelfRadarDot.Parent = RadarBox
AddCorner(SelfRadarDot, 99)

local ArrayListFrame = Instance.new("Frame")
ArrayListFrame.Name = "ArrayListHUD"
ArrayListFrame.AnchorPoint = Vector2.new(1, 0)
ArrayListFrame.Position = UDim2.new(1, -18, 0, 18)
ArrayListFrame.Size = UDim2.fromOffset(180, 28)
ArrayListFrame.BackgroundTransparency = 1
ArrayListFrame.Visible = Modules.ArrayList.Enabled
ArrayListFrame.ZIndex = 5
ArrayListFrame.Parent = ScreenGui
MakeDraggable(ArrayListFrame, ArrayListFrame, CanDragHUD, true)

local ArrayLayout = Instance.new("UIListLayout")
ArrayLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
ArrayLayout.SortOrder = Enum.SortOrder.LayoutOrder
ArrayLayout.Padding = UDim.new(0, 4)
ArrayLayout.Parent = ArrayListFrame

local ArrayPillPool = {}
local function GetArrayPill(index)
	local item = ArrayPillPool[index]
	if item then return item end
	local pill = Instance.new("Frame")
	pill.BackgroundColor3 = Glass.WindowBg
	pill.BackgroundTransparency = 0.18
	pill.BorderSizePixel = 0
	pill.ZIndex = 5
	pill.Parent = ArrayListFrame
	AddCorner(pill, 8)

	local st = Instance.new("UIStroke")
	st.Thickness = 1
	st.Color = Glass.Border
	st.Transparency = 0.65
	st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	st.Parent = pill

	local strip = Instance.new("Frame")
	strip.AnchorPoint = Vector2.new(1, 0.5)
	strip.Position = UDim2.new(1, -5, 0.5, 0)
	strip.Size = UDim2.fromOffset(3, 14)
	strip.BorderSizePixel = 0
	strip.ZIndex = 6
	strip.Parent = pill
	AddCorner(strip, 99)

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.new(1, -16, 1, 0)
	lbl.Position = UDim2.fromOffset(7, 0)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamBold
	lbl.TextSize = 11
	lbl.TextColor3 = Glass.TextPrimary
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.ZIndex = 6
	lbl.Parent = pill

	item = { Pill = pill, Strip = strip, Label = lbl }
	ArrayPillPool[index] = item
	return item
end

local function RefreshArrayList()
	ArrayListFrame.Visible = Modules.ArrayList.Enabled
	if not Modules.ArrayList.Enabled then
		for _, item in ipairs(ArrayPillPool) do item.Pill.Visible = false end
		return
	end

	local list = {}
	for _, mod in ipairs(ModuleOrder) do
		if mod.Enabled and mod.Category ~= "HUD" and mod.Category ~= "Settings" and not mod.IsAction then
			table.insert(list, mod.Name)
		end
	end
	table.sort(list, function(a, b)
		if #a == #b then return a < b end
		return #a > #b
	end)

	local th = Theme()
	local maxW = 64
	for i, name in ipairs(list) do
		local item = GetArrayPill(i)
		local sz = TextService:GetTextSize(name, 11, Enum.Font.GothamBold, Vector2.new(400, 24))
		local w = math.ceil(sz.X) + 22
		maxW = math.max(maxW, w)
		item.Pill.LayoutOrder = i
		item.Pill.Size = UDim2.fromOffset(w, 24)
		item.Pill.Visible = true
		item.Strip.BackgroundColor3 = th.Bright
		item.Label.Text = name
	end
	for i = #list + 1, #ArrayPillPool do
		ArrayPillPool[i].Pill.Visible = false
	end
	ArrayListFrame.Size = UDim2.fromOffset(maxW, math.max(24, #list * 28 - 4))
end

local HUDWidgets = {
	Watermark = WatermarkHUD,
	Target = TargetHUD,
	Coords = CoordsHUD,
	KeyStrokes = KeyStrokesHUD,
	Radar = RadarHUD,
	ArrayList = ArrayListFrame,
}

-- ==========================================
-- 6. PREMIUM FROSTED LIQUID GLASS CLICK GUI
-- ==========================================
local WindowHolder = Instance.new("Frame")
WindowHolder.Name = "HunterDLS_Holder"
WindowHolder.AnchorPoint = Vector2.new(0.5, 0.5)
WindowHolder.Position = UDim2.fromScale(0.5, 0.5)
WindowHolder.Size = UDim2.fromOffset(800, 512)
WindowHolder.BackgroundTransparency = 1
WindowHolder.ZIndex = 10
WindowHolder.Parent = ScreenGui

local MenuScale = Instance.new("UIScale")
MenuScale.Scale = 1
MenuScale.Parent = WindowHolder

-- Hidden parking frame for CardCache optimization (zero Destroy/recreate on category switch!)
local CardPark = Instance.new("Frame")
CardPark.Name = "CardPark"
CardPark.Size = UDim2.fromOffset(0, 0)
CardPark.Visible = false
CardPark.Parent = WindowHolder

local MainWindow = Instance.new("Frame")
MainWindow.Name = "HunterDLS_Main"
MainWindow.AnchorPoint = Vector2.new(0.5, 0.5)
MainWindow.Position = UDim2.fromScale(0.5, 0.5)
MainWindow.Size = UDim2.fromScale(1, 1)
MainWindow.BackgroundColor3 = Glass.WindowBg
MainWindow.ClipsDescendants = true
MainWindow.ZIndex = 10
MainWindow.Parent = WindowHolder
ApplyLiquidGlass(MainWindow, 0.14, 18, false, "persistent")

local MeshWashTop = Instance.new("Frame")
MeshWashTop.Size = UDim2.fromScale(1, 1)
MeshWashTop.BackgroundColor3 = Theme().Glow
MeshWashTop.BackgroundTransparency = 0
MeshWashTop.BorderSizePixel = 0
MeshWashTop.ZIndex = 10
MeshWashTop.Parent = MainWindow

local MeshGradTop = Instance.new("UIGradient")
MeshGradTop.Rotation = 135
MeshGradTop.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.82),
	NumberSequenceKeypoint.new(0.45, 0.94),
	NumberSequenceKeypoint.new(1, 1),
})
MeshGradTop.Parent = MeshWashTop

local MeshWashBottom = Instance.new("Frame")
MeshWashBottom.Size = UDim2.fromScale(1, 1)
MeshWashBottom.BackgroundColor3 = Theme().Bright
MeshWashBottom.BackgroundTransparency = 0
MeshWashBottom.BorderSizePixel = 0
MeshWashBottom.ZIndex = 10
MeshWashBottom.Parent = MainWindow

local MeshGradBottom = Instance.new("UIGradient")
MeshGradBottom.Rotation = 315
MeshGradBottom.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.90),
	NumberSequenceKeypoint.new(0.4, 0.98),
	NumberSequenceKeypoint.new(1, 1),
})
MeshGradBottom.Parent = MeshWashBottom

-- Left Floating Sidebar
local Sidebar = Instance.new("Frame")
Sidebar.Position = UDim2.fromOffset(10, 10)
Sidebar.Size = UDim2.new(0, 186, 1, -20)
Sidebar.BackgroundColor3 = Glass.SidebarBg
Sidebar.ZIndex = 11
Sidebar.Parent = MainWindow
ApplyLiquidGlass(Sidebar, 0.16, 14, false, "persistent")
MakeDraggable(Sidebar, WindowHolder)

local BrandHeader = Instance.new("Frame")
BrandHeader.Position = UDim2.fromOffset(14, 14)
BrandHeader.Size = UDim2.new(1, -28, 0, 34)
BrandHeader.BackgroundTransparency = 1
BrandHeader.ZIndex = 12
BrandHeader.Parent = Sidebar

local BrandHex = CreateHexagonEmblem(BrandHeader, 26, 13)
BrandHex.Holder.AnchorPoint = Vector2.new(0, 0.5)
BrandHex.Holder.Position = UDim2.new(0, 0, 0.5, 0)

local LogoTitle = Instance.new("TextLabel")
LogoTitle.Position = UDim2.fromOffset(34, 0)
LogoTitle.Size = UDim2.new(1, -34, 1, 0)
LogoTitle.BackgroundTransparency = 1
LogoTitle.RichText = true
LogoTitle.Font = Enum.Font.GothamBlack
LogoTitle.TextSize = 17
LogoTitle.TextColor3 = Glass.TextPrimary
LogoTitle.TextXAlignment = Enum.TextXAlignment.Left
LogoTitle.Text = 'Hunter<font color="#82C3FF">DLS</font>'
LogoTitle.ZIndex = 13
LogoTitle.Parent = BrandHeader

local NavHolder = Instance.new("Frame")
NavHolder.Position = UDim2.fromOffset(10, 62)
NavHolder.Size = UDim2.new(1, -20, 1, -124)
NavHolder.BackgroundTransparency = 1
NavHolder.ZIndex = 12
NavHolder.Parent = Sidebar

local NavActivePill = Instance.new("Frame")
NavActivePill.Position = UDim2.fromOffset(0, 0)
NavActivePill.Size = UDim2.new(1, 0, 0, 34)
NavActivePill.BackgroundColor3 = Theme().Dark
NavActivePill.ZIndex = 12
NavActivePill.Parent = NavHolder
ApplyLiquidGlass(NavActivePill, 0.14, 10, true, "persistent")

local NavActiveBar = Instance.new("Frame")
NavActiveBar.AnchorPoint = Vector2.new(0, 0.5)
NavActiveBar.Position = UDim2.new(0, 4, 0.5, 0)
NavActiveBar.Size = UDim2.fromOffset(3, 16)
NavActiveBar.BackgroundColor3 = Theme().Bright
NavActiveBar.BorderSizePixel = 0
NavActiveBar.ZIndex = 13
NavActiveBar.Parent = NavActivePill
AddCorner(NavActiveBar, 99)

local NavListFrame = Instance.new("Frame")
NavListFrame.Size = UDim2.fromScale(1, 1)
NavListFrame.BackgroundTransparency = 1
NavListFrame.ZIndex = 13
NavListFrame.Parent = NavHolder

local NavLayout = Instance.new("UIListLayout")
NavLayout.Padding = UDim.new(0, 4)
NavLayout.SortOrder = Enum.SortOrder.LayoutOrder
NavLayout.Parent = NavListFrame

local UserCard = Instance.new("Frame")
UserCard.AnchorPoint = Vector2.new(0, 1)
UserCard.Position = UDim2.new(0, 10, 1, -10)
UserCard.Size = UDim2.new(1, -20, 0, 46)
UserCard.BackgroundColor3 = Glass.CardBg
UserCard.ZIndex = 12
UserCard.Parent = Sidebar
ApplyLiquidGlass(UserCard, 0.18, 11, false, "persistent")

local AvatarBadge = Instance.new("Frame")
AvatarBadge.Position = UDim2.fromOffset(8, 8)
AvatarBadge.Size = UDim2.fromOffset(30, 30)
AvatarBadge.BackgroundColor3 = Theme().Dark
AvatarBadge.BorderSizePixel = 0
AvatarBadge.ZIndex = 13
AvatarBadge.Parent = UserCard
AddCorner(AvatarBadge, 99)

local AvatarMonogram = Instance.new("TextLabel")
AvatarMonogram.Size = UDim2.fromScale(1, 1)
AvatarMonogram.BackgroundTransparency = 1
AvatarMonogram.Font = Enum.Font.GothamBlack
AvatarMonogram.TextSize = 13
AvatarMonogram.TextColor3 = Theme().Bright
AvatarMonogram.Text = string.upper(string.sub(LocalPlayer.DisplayName, 1, 1))
AvatarMonogram.ZIndex = 13
AvatarMonogram.Parent = AvatarBadge

local AvatarImg = Instance.new("ImageLabel")
AvatarImg.Size = UDim2.fromScale(1, 1)
AvatarImg.BackgroundTransparency = 1
AvatarImg.BorderSizePixel = 0
AvatarImg.ZIndex = 14
AvatarImg.Parent = AvatarBadge
AddCorner(AvatarImg, 99)

local AvatarStatus = Instance.new("Frame")
AvatarStatus.AnchorPoint = Vector2.new(1, 1)
AvatarStatus.Position = UDim2.new(1, 1, 1, 1)
AvatarStatus.Size = UDim2.fromOffset(8, 8)
AvatarStatus.BackgroundColor3 = Color3.fromRGB(52, 211, 153)
AvatarStatus.BorderSizePixel = 0
AvatarStatus.ZIndex = 15
AvatarStatus.Parent = AvatarBadge
AddCorner(AvatarStatus, 99)
local avSt = Instance.new("UIStroke")
avSt.Thickness = 1.5
avSt.Color = Glass.CardBg
avSt.Parent = AvatarStatus

local avatarLoadedConn
avatarLoadedConn = Track(AvatarImg:GetPropertyChangedSignal("IsLoaded"):Connect(function()
	if AvatarImg.IsLoaded then
		AvatarMonogram.Visible = false
		if avatarLoadedConn and avatarLoadedConn.Connected then
			avatarLoadedConn:Disconnect()
		end
	end
end))

task.spawn(function()
	for _ = 1, 3 do
		local ok, img = pcall(function()
			return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
		end)
		if State.Unloaded then return end
		if ok and img and img ~= "" and AvatarImg and AvatarImg.Parent then
			State.AvatarCache[LocalPlayer.UserId] = img
			AvatarImg.Image = img
			if AvatarImg.IsLoaded then
				AvatarMonogram.Visible = false
			end
			break
		end
		task.wait(1.2)
	end
end)

local UserNameLbl = Instance.new("TextLabel")
UserNameLbl.Position = UDim2.fromOffset(44, 7)
UserNameLbl.Size = UDim2.new(1, -50, 0, 15)
UserNameLbl.BackgroundTransparency = 1
UserNameLbl.Font = Enum.Font.GothamBold
UserNameLbl.TextSize = 11
UserNameLbl.TextColor3 = Glass.TextPrimary
UserNameLbl.TextXAlignment = Enum.TextXAlignment.Left
UserNameLbl.TextTruncate = Enum.TextTruncate.AtEnd
UserNameLbl.Text = LocalPlayer.DisplayName
UserNameLbl.ZIndex = 13
UserNameLbl.Parent = UserCard

local ProfileSubLbl = Instance.new("TextLabel")
ProfileSubLbl.Position = UDim2.fromOffset(44, 23)
ProfileSubLbl.Size = UDim2.new(1, -50, 0, 13)
ProfileSubLbl.BackgroundTransparency = 1
ProfileSubLbl.Font = Enum.Font.Gotham
ProfileSubLbl.TextSize = 10
ProfileSubLbl.TextColor3 = Glass.TextMuted
ProfileSubLbl.TextXAlignment = Enum.TextXAlignment.Left
ProfileSubLbl.TextTruncate = Enum.TextTruncate.AtEnd
ProfileSubLbl.Text = "@" .. LocalPlayer.Name
ProfileSubLbl.ZIndex = 13
ProfileSubLbl.Parent = UserCard

-- Right Main Content Area
local MainArea = Instance.new("Frame")
MainArea.Position = UDim2.fromOffset(206, 0)
MainArea.Size = UDim2.new(1, -206, 1, 0)
MainArea.BackgroundTransparency = 1
MainArea.ZIndex = 11
MainArea.Parent = MainWindow

local TopHeader = Instance.new("Frame")
TopHeader.Size = UDim2.new(1, 0, 0, 74)
TopHeader.BackgroundTransparency = 1
TopHeader.ZIndex = 12
TopHeader.Parent = MainArea
MakeDraggable(TopHeader, WindowHolder)

local CategoryHeaderLbl = Instance.new("TextLabel")
CategoryHeaderLbl.Position = UDim2.fromOffset(14, 14)
CategoryHeaderLbl.Size = UDim2.fromOffset(210, 28)
CategoryHeaderLbl.BackgroundTransparency = 1
CategoryHeaderLbl.Font = Enum.Font.GothamBold
CategoryHeaderLbl.TextSize = 22
CategoryHeaderLbl.TextColor3 = Glass.TextPrimary
CategoryHeaderLbl.TextXAlignment = Enum.TextXAlignment.Left
CategoryHeaderLbl.TextTruncate = Enum.TextTruncate.AtEnd
CategoryHeaderLbl.Text = L().Categories.Combat
CategoryHeaderLbl.ZIndex = 12
CategoryHeaderLbl.Parent = TopHeader

local ModuleCountLbl = Instance.new("TextLabel")
ModuleCountLbl.Position = UDim2.fromOffset(14, 43)
ModuleCountLbl.Size = UDim2.fromOffset(235, 16)
ModuleCountLbl.BackgroundTransparency = 1
ModuleCountLbl.Font = Enum.Font.Gotham
ModuleCountLbl.TextSize = 11
ModuleCountLbl.TextColor3 = Glass.TextSecondary
ModuleCountLbl.TextXAlignment = Enum.TextXAlignment.Left
ModuleCountLbl.TextTruncate = Enum.TextTruncate.AtEnd
ModuleCountLbl.Text = ""
ModuleCountLbl.ZIndex = 12
ModuleCountLbl.Parent = TopHeader

local LangPill = Instance.new("TextButton")
LangPill.AnchorPoint = Vector2.new(1, 0.5)
LangPill.Position = UDim2.new(1, -296, 0.5, -2)
LangPill.Size = UDim2.fromOffset(44, 30)
LangPill.BackgroundColor3 = Glass.PillBg
LangPill.AutoButtonColor = false
LangPill.Font = Enum.Font.GothamBold
LangPill.TextSize = 11
LangPill.TextColor3 = Theme().Bright
LangPill.Text = State.Lang
LangPill.ZIndex = 12
LangPill.Parent = TopHeader
ApplyLiquidGlass(LangPill, 0.16, 99, false, "persistent")

local ThemePill = Instance.new("TextButton")
ThemePill.AnchorPoint = Vector2.new(1, 0.5)
ThemePill.Position = UDim2.new(1, -166, 0.5, -2)
ThemePill.Size = UDim2.fromOffset(124, 30)
ThemePill.BackgroundColor3 = Glass.PillBg
ThemePill.AutoButtonColor = false
ThemePill.Text = ""
ThemePill.ZIndex = 12
ThemePill.Parent = TopHeader
ApplyLiquidGlass(ThemePill, 0.16, 99, false, "persistent")

local ThemeDot = Instance.new("Frame")
ThemeDot.Position = UDim2.fromOffset(11, 11)
ThemeDot.Size = UDim2.fromOffset(8, 8)
ThemeDot.BackgroundColor3 = Theme().Bright
ThemeDot.BorderSizePixel = 0
ThemeDot.ZIndex = 13
ThemeDot.Parent = ThemePill
AddCorner(ThemeDot, 99)

local ThemePillText = Instance.new("TextLabel")
ThemePillText.Position = UDim2.fromOffset(24, 0)
ThemePillText.Size = UDim2.new(1, -30, 1, 0)
ThemePillText.BackgroundTransparency = 1
ThemePillText.Font = Enum.Font.GothamMedium
ThemePillText.TextSize = 11
ThemePillText.TextColor3 = Glass.TextPrimary
ThemePillText.TextXAlignment = Enum.TextXAlignment.Left
ThemePillText.TextTruncate = Enum.TextTruncate.AtEnd
ThemePillText.Text = L().ThemePrefix .. Theme().Short
ThemePillText.ZIndex = 13
ThemePillText.Parent = ThemePill

local SearchPill = Instance.new("Frame")
SearchPill.AnchorPoint = Vector2.new(1, 0.5)
SearchPill.Position = UDim2.new(1, -16, 0.5, -2)
SearchPill.Size = UDim2.fromOffset(144, 30)
SearchPill.BackgroundColor3 = Glass.PillBg
SearchPill.ZIndex = 12
SearchPill.Parent = TopHeader
local SearchStroke = ApplyLiquidGlass(SearchPill, 0.16, 99, false, "persistent")

-- Vector magnifying glass icon inside SearchPill
local SearchGlass = Instance.new("Frame")
SearchGlass.Position = UDim2.fromOffset(10, 9)
SearchGlass.Size = UDim2.fromOffset(9, 9)
SearchGlass.BackgroundTransparency = 1
SearchGlass.ZIndex = 13
SearchGlass.Parent = SearchPill
AddCorner(SearchGlass, 99)
local sgStroke = Instance.new("UIStroke")
sgStroke.Thickness = 1.4
sgStroke.Color = Glass.TextMuted
sgStroke.Parent = SearchGlass
local SearchHandle = Instance.new("Frame")
SearchHandle.Position = UDim2.fromOffset(17, 17)
SearchHandle.Size = UDim2.fromOffset(5, 1.5)
SearchHandle.Rotation = 45
SearchHandle.BackgroundColor3 = Glass.TextMuted
SearchHandle.BorderSizePixel = 0
SearchHandle.ZIndex = 13
SearchHandle.Parent = SearchPill
AddCorner(SearchHandle, 99)

local SearchBox = Instance.new("TextBox")
SearchBox.Position = UDim2.fromOffset(25, 0)
SearchBox.Size = UDim2.new(1, -68, 1, 0)
SearchBox.BackgroundTransparency = 1
SearchBox.Font = Enum.Font.Gotham
SearchBox.TextSize = 11
SearchBox.PlaceholderText = L().Search
SearchBox.PlaceholderColor3 = Glass.TextMuted
SearchBox.TextColor3 = Glass.TextPrimary
SearchBox.TextXAlignment = Enum.TextXAlignment.Left
SearchBox.ClearTextOnFocus = false
SearchBox.Text = ""
SearchBox.ZIndex = 13
SearchBox.Parent = SearchPill

local CtrlFBadge = Instance.new("TextLabel")
CtrlFBadge.AnchorPoint = Vector2.new(1, 0.5)
CtrlFBadge.Position = UDim2.new(1, -8, 0.5, 0)
CtrlFBadge.Size = UDim2.fromOffset(36, 16)
CtrlFBadge.BackgroundColor3 = Glass.CardBg
CtrlFBadge.BorderSizePixel = 0
CtrlFBadge.Font = Enum.Font.GothamBold
CtrlFBadge.TextSize = 9
CtrlFBadge.TextColor3 = Glass.TextMuted
CtrlFBadge.Text = "Ctrl F"
CtrlFBadge.ZIndex = 13
CtrlFBadge.Parent = SearchPill
AddCorner(CtrlFBadge, 4)

local CardsScroll = Instance.new("ScrollingFrame")
CardsScroll.Position = UDim2.fromOffset(12, 74)
CardsScroll.Size = UDim2.new(1, -24, 1, -86)
CardsScroll.BackgroundTransparency = 1
CardsScroll.BorderSizePixel = 0
CardsScroll.ScrollBarThickness = 3
CardsScroll.ScrollBarImageColor3 = Theme().Accent
CardsScroll.ScrollBarImageTransparency = 0.35
CardsScroll.VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar
CardsScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
CardsScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
CardsScroll.ClipsDescendants = true
CardsScroll.ZIndex = 12
CardsScroll.Parent = MainArea
AddPadding(CardsScroll, 2, 2, 8, 12)

local ColumnsContainer = Instance.new("Frame")
ColumnsContainer.Size = UDim2.new(1, 0, 0, 0)
ColumnsContainer.AutomaticSize = Enum.AutomaticSize.Y
ColumnsContainer.BackgroundTransparency = 1
ColumnsContainer.ZIndex = 12
ColumnsContainer.Parent = CardsScroll

local LeftCol = Instance.new("Frame")
LeftCol.Position = UDim2.fromOffset(0, 0)
LeftCol.Size = UDim2.new(0.5, -6, 0, 0)
LeftCol.AutomaticSize = Enum.AutomaticSize.Y
LeftCol.BackgroundTransparency = 1
LeftCol.ZIndex = 12
LeftCol.Parent = ColumnsContainer

local LeftLayout = Instance.new("UIListLayout")
LeftLayout.Padding = UDim.new(0, 10)
LeftLayout.SortOrder = Enum.SortOrder.LayoutOrder
LeftLayout.Parent = LeftCol

local RightCol = Instance.new("Frame")
RightCol.AnchorPoint = Vector2.new(1, 0)
RightCol.Position = UDim2.fromScale(1, 0)
RightCol.Size = UDim2.new(0.5, -6, 0, 0)
RightCol.AutomaticSize = Enum.AutomaticSize.Y
RightCol.BackgroundTransparency = 1
RightCol.ZIndex = 12
RightCol.Parent = ColumnsContainer

local RightLayout = Instance.new("UIListLayout")
RightLayout.Padding = UDim.new(0, 10)
RightLayout.SortOrder = Enum.SortOrder.LayoutOrder
RightLayout.Parent = RightCol

-- ==========================================
-- 7. CONFIG PERSISTENCE + CACHED CARD POOL + THEMING + I18N
-- ==========================================
local NavButtons, CardCache = {}, {}
local RenderCards, Unload, ApplyLanguage, ApplyTheme, ToggleModule, SyncRuntimeSetting

local CLIP_PREFIX = "HUNTERDLS_CFG:"

local function GetMemoryBank()
	local okEnv, env = false, nil
	if typeof(getgenv) == "function" then
		okEnv, env = pcall(getgenv)
	end
	local rootTbl = (okEnv and type(env) == "table" and env) or shared
	if type(rootTbl) ~= "table" then return nil end
	if type(rootTbl.HunterDLS_ConfigBank) ~= "table" then
		rootTbl.HunterDLS_ConfigBank = {}
	end
	return rootTbl.HunterDLS_ConfigBank
end

local function WriteDiskFile(relName, payload)
	if typeof(writefile) ~= "function" then
		State.DiskWritable = false
		return false
	end
	local tried = {}
	if typeof(makefolder) == "function" then
		local okF, isF = false, false
		if typeof(isfolder) == "function" then
			okF, isF = pcall(isfolder, CONFIG_FOLDER)
		end
		if not (okF and isF) then
			pcall(makefolder, CONFIG_FOLDER)
			if typeof(isfolder) == "function" then
				okF, isF = pcall(isfolder, CONFIG_FOLDER)
			else
				okF, isF = true, true
			end
		end
		if okF and isF then
			table.insert(tried, CONFIG_FOLDER .. "/" .. relName)
		end
	end
	table.insert(tried, relName)

	for _, path in ipairs(tried) do
		local okW = pcall(writefile, path, payload)
		if okW then
			if typeof(readfile) == "function" then
				local okR, verify = pcall(readfile, path)
				if okR and verify == payload then
					State.DiskWritable = true
					return true
				end
			else
				State.DiskWritable = true
				return true
			end
		end
	end
	State.DiskWritable = false
	return false
end

local function TryReadDisk(path)
	if typeof(readfile) ~= "function" then return nil end
	if typeof(isfile) == "function" then
		local okE, exists = pcall(isfile, path)
		if not okE or not exists then return nil end
	end
	local okR, data = pcall(readfile, path)
	if okR and type(data) == "string" and #data > 2 then
		return data
	end
	return nil
end

local function DecodeConfigPayload(raw)
	if type(raw) ~= "string" or #raw < 2 then return nil, nil end
	local clean = raw:match("^%s*(.-)%s*$") or raw
	if string.sub(clean, 1, #CLIP_PREFIX) == CLIP_PREFIX then
		clean = string.sub(clean, #CLIP_PREFIX + 1)
	end
	local okDec, cfg = pcall(function()
		return HttpService:JSONDecode(clean)
	end)
	if not okDec or type(cfg) ~= "table" then return nil, nil end
	if type(cfg.Modules) ~= "table" and type(cfg.HUD) ~= "table" and cfg.Lang == nil then
		return nil, nil
	end
	return cfg, clean
end

local function IsPersonalOwnerMatch(cfg)
	if type(cfg.OwnerUserId) == "number" and cfg.OwnerUserId ~= CONFIG_USER_ID then
		return false
	end
	if type(cfg.OwnerName) == "string" and cfg.OwnerName ~= "" and string.lower(cfg.OwnerName) ~= string.lower(LocalPlayer.Name) then
		return false
	end
	return true
end

local function IsNewerConfig(a, b)
	if not b then return true end
	local tA, tB = tonumber(a.SavedAt) or 0, tonumber(b.SavedAt) or 0
	if tA ~= tB then return tA > tB end
	local sA, sB = tonumber(a.WriteSeq) or 0, tonumber(b.WriteSeq) or 0
	return sA > sB
end

local function ValidateSettingValue(s, val)
	if s.Type == "Toggle" then
		if type(val) == "boolean" then return val end
	elseif s.Type == "Slider" then
		if type(val) == "number" and val == val then
			return math.clamp(val, s.Min, s.Max)
		end
	elseif s.Type == "Selector" then
		for _, opt in ipairs(s.Options or {}) do
			if opt == val then return val end
		end
	end
	return s.Value
end

local function SerializeConfig(overrideSavedAt, overrideSeq)
	local modsData = {}
	for _, mod in ipairs(ModuleOrder) do
		if not mod.IsAction then
			local settingsMap = {}
			for _, s in ipairs(mod.Settings) do
				settingsMap[s.Key] = s.Value
			end
			modsData[mod.Id] = {
				Enabled = mod.Enabled,
				Keybind = mod.Keybind and mod.Keybind.Name or "",
				Settings = settingsMap,
			}
		end
	end

	local hudData = {}
	for k, frame in pairs(HUDWidgets) do
		local p = frame.Position
		hudData[k] = { p.X.Scale, p.X.Offset, p.Y.Scale, p.Y.Offset }
	end

	State.WriteSeq += 1
	local nowTs = overrideSavedAt or math.max(os.time(), State.LastSavedAt or 0)
	return {
		Version = 3,
		SessionId = State.SessionId,
		OwnerName = LocalPlayer.Name,
		OwnerUserId = CONFIG_USER_ID,
		SavedAt = nowTs,
		WriteSeq = overrideSeq or State.WriteSeq,
		Lang = State.Lang,
		ThemeIndex = State.ThemeIndex,
		Modules = modsData,
		HUD = hudData,
	}
end

local function SaveConfig(silent, skipSharedWrite, overrideSavedAt, overrideSeq)
	if State.Unloaded then return false end
	local cfgObj = SerializeConfig(overrideSavedAt, overrideSeq)
	local ok, json = pcall(function()
		return HttpService:JSONEncode(cfgObj)
	end)
	if not ok or not json then return false end

	pcall(function()
		LocalPlayer:SetAttribute(CONFIG_ATTR, json)
	end)
	local bank = GetMemoryBank()
	if bank then
		bank[CONFIG_FILE] = json
	end
	local diskOk = WriteDiskFile(CONFIG_FILE, json)

	if not skipSharedWrite and GetSetting("ConfigManager", "SharedSync") then
		pcall(function()
			LocalPlayer:SetAttribute(CONFIG_SHARED_ATTR, json)
		end)
		if bank then
			bank[CONFIG_SHARED_FILE] = json
		end
		WriteDiskFile(CONFIG_SHARED_FILE, json)
	end

	State.LastSavedAt = cfgObj.SavedAt
	State.LastWriteSeq = cfgObj.WriteSeq
	State.LastSyncedRaw = json
	State.ConfigDirty = false

	if not silent then
		if typeof(writefile) == "function" and not diskOk then
			PushNotification("Config", L().ConfigSavedMemory, false)
		else
			PushNotification("Config", L().ConfigSaved, true)
		end
	end
	return true
end

ScheduleAutoSave = function(immediate)
	State.ConfigDirty = true
	if State.Unloaded or State.IsLoadingConfig or not GetSetting("ConfigManager", "AutoSave") then return end
	State.AutoSaveSerial += 1
	if immediate then
		SaveConfig(true)
		return
	end
	local serial = State.AutoSaveSerial
	task.delay(0.25, function()
		if not State.Unloaded and not State.IsLoadingConfig and State.AutoSaveSerial == serial and GetSetting("ConfigManager", "AutoSave") then
			SaveConfig(true)
		end
	end)
end

local function CollectCandidates(relName, attrName, requireOwner)
	local found = {}
	local bank = GetMemoryBank()
	local sources = {
		TryReadDisk(CONFIG_FOLDER .. "/" .. relName),
		TryReadDisk(relName),
		bank and bank[relName] or nil,
		attrName and LocalPlayer:GetAttribute(attrName) or nil,
	}
	for _, raw in ipairs(sources) do
		local cfg, cleanRaw = DecodeConfigPayload(raw)
		if cfg and (not requireOwner or IsPersonalOwnerMatch(cfg)) then
			table.insert(found, { Cfg = cfg, Raw = cleanRaw })
		end
	end
	return found
end

local function PickBestCandidate(respectCurrentSharedSetting)
	local personalList = CollectCandidates(CONFIG_FILE, CONFIG_ATTR, true)
	local bestPersonal = nil
	for _, item in ipairs(personalList) do
		if not bestPersonal or IsNewerConfig(item.Cfg, bestPersonal.Cfg) then
			bestPersonal = item
		end
	end

	local sharedOffInPersonal = bestPersonal
		and bestPersonal.Cfg.Modules
		and bestPersonal.Cfg.Modules.ConfigManager
		and bestPersonal.Cfg.Modules.ConfigManager.Settings
		and (bestPersonal.Cfg.Modules.ConfigManager.Settings.SharedSync == false)
	local allowShared = not sharedOffInPersonal
	if respectCurrentSharedSetting and GetSetting("ConfigManager", "SharedSync") == false then
		allowShared = false
	end

	local bestShared = nil
	if allowShared then
		local sharedList = CollectCandidates(CONFIG_SHARED_FILE, CONFIG_SHARED_ATTR, false)
		for _, item in ipairs(sharedList) do
			if not bestShared or IsNewerConfig(item.Cfg, bestShared.Cfg) then
				bestShared = item
			end
		end
	end

	if bestPersonal and bestShared then
		if IsNewerConfig(bestShared.Cfg, bestPersonal.Cfg) then
			return bestShared, true
		end
		return bestPersonal, false
	elseif bestPersonal then
		return bestPersonal, false
	elseif bestShared then
		return bestShared, true
	end

	local legacyList = CollectCandidates(CONFIG_LEGACY_FILE, nil, true)
	local bestLegacy = nil
	for _, item in ipairs(legacyList) do
		if not bestLegacy or IsNewerConfig(item.Cfg, bestLegacy.Cfg) then
			bestLegacy = item
		end
	end
	return bestLegacy, bestLegacy ~= nil
end

local function ApplyConfigTable(cfg, raw, silent, fromLiveSync)
	if State.Unloaded or type(cfg) ~= "table" then return false end
	State.IsLoadingConfig = true

	local okApply = pcall(function()
		if cfg.Lang == "RU" or cfg.Lang == "EN" then
			State.Lang = cfg.Lang
		elseif cfg.Modules and cfg.Modules.LayoutMode and cfg.Modules.LayoutMode.Settings then
			local lVal = cfg.Modules.LayoutMode.Settings.Language
			if lVal == "RU" or lVal == "EN" then State.Lang = lVal end
		end

		if type(cfg.ThemeIndex) == "number" and Themes[cfg.ThemeIndex] then
			State.ThemeIndex = cfg.ThemeIndex
		elseif cfg.Modules and cfg.Modules.LayoutMode and cfg.Modules.LayoutMode.Settings then
			local tShort = cfg.Modules.LayoutMode.Settings.Theme
			for idx, thEntry in ipairs(Themes) do
				if thEntry.Short == tShort then
					State.ThemeIndex = idx
					break
				end
			end
		end

		if type(cfg.HUD) == "table" then
			local vpReady = ScreenGui and ScreenGui.AbsoluteSize.X >= 300 and ScreenGui.AbsoluteSize.Y >= 200
			State.PendingHudPositions = (not vpReady) and {} or nil
			for k, arr in pairs(cfg.HUD) do
				local frame = HUDWidgets[k]
				if frame and type(arr) == "table" and #arr == 4
					and type(arr[1]) == "number" and type(arr[2]) == "number"
					and type(arr[3]) == "number" and type(arr[4]) == "number" then
					local rawPos = UDim2.new(arr[1], arr[2], arr[3], arr[4])
					if vpReady then
						frame.Position = ClampToViewport(frame, rawPos)
					else
						frame.Position = rawPos
						State.PendingHudPositions[k] = rawPos
					end
				end
			end
		end

		if type(cfg.Modules) == "table" then
			for modId, mCfg in pairs(cfg.Modules) do
				local mod = Modules[modId]
				if mod and type(mCfg) == "table" then
					if type(mCfg.Settings) == "table" then
						for _, s in ipairs(mod.Settings) do
							local savedV = mCfg.Settings[s.Key]
							if savedV ~= nil then
								s.Value = ValidateSettingValue(s, savedV)
							end
						end
					end
					if type(mCfg.Keybind) == "string" then
						if mCfg.Keybind ~= "" and Enum.KeyCode[mCfg.Keybind] then
							mod.Keybind = Enum.KeyCode[mCfg.Keybind]
						elseif mCfg.Keybind == "" then
							mod.Keybind = nil
						end
					elseif mCfg.Keybind == nil and cfg.Version and cfg.Version < 3 then
						mod.Keybind = nil
					end
					if type(mCfg.Enabled) == "boolean" and not mod.HideToggle and not mod.IsAction then
						ToggleModule(mod.Id, mCfg.Enabled, true)
					end
				end
			end
		end

		if Modules.LayoutMode then
			for _, s in ipairs(Modules.LayoutMode.Settings) do
				if s.Key == "Language" then s.Value = State.Lang end
				if s.Key == "Theme" then s.Value = Themes[State.ThemeIndex].Short end
			end
		end

		for _, mod in ipairs(ModuleOrder) do
			for _, s in ipairs(mod.Settings) do
				SyncRuntimeSetting(mod, s, true, true)
			end
		end
	end)

	State.IsLoadingConfig = false
	if not okApply then return false end

	for _, entry in pairs(CardCache) do
		for _, cb in ipairs(entry.SyncCallbacks) do cb() end
		if entry.BindBtn then
			local m = Modules[entry.ModId]
			local bt = (m and m.Keybind) and m.Keybind.Name or L().None
			entry.BindBtn.Text = bt
			local bsz = TextService:GetTextSize(bt, 9, Enum.Font.GothamMedium, Vector2.new(120, 18))
			entry.BindBtn.Size = UDim2.fromOffset(math.clamp(math.ceil(bsz.X) + 16, 44, 76), 19)
		end
	end

	ApplyLanguage()
	ApplyTheme()
	RefreshArrayList()

	State.LastSavedAt = cfg.SavedAt or os.time()
	State.LastWriteSeq = tonumber(cfg.WriteSeq) or 0
	State.WriteSeq = math.max(State.WriteSeq or 0, State.LastWriteSeq)
	State.LastSyncedRaw = raw
	State.ConfigDirty = false

	if fromLiveSync then
		SaveConfig(true, true, cfg.SavedAt, cfg.WriteSeq)
	end

	if not silent then
		PushNotification("Config", L().ConfigLoaded, true)
	end
	return true
end

local function LoadConfig(silent, respectSharedFlag)
	if State.Unloaded then return false end
	local best, wasFromSharedOrLegacy = PickBestCandidate(respectSharedFlag)
	if not best then
		if not silent then PushNotification("Config", L().ConfigMissing, false) end
		return false
	end
	return ApplyConfigTable(best.Cfg, best.Raw, silent, wasFromSharedOrLegacy)
end

local function ExportConfigToClipboard()
	local copyFn = (typeof(setclipboard) == "function" and setclipboard) or (typeof(toclipboard) == "function" and toclipboard)
	if not copyFn then
		PushNotification("Config", L().ConfigClipUnsupported, false)
		return false
	end
	local ok, json = pcall(function()
		return HttpService:JSONEncode(SerializeConfig())
	end)
	if not ok or not json then return false end
	local okCopy = pcall(copyFn, CLIP_PREFIX .. json)
	if okCopy then
		PushNotification("Config", L().ConfigCopied, true)
		return true
	end
	PushNotification("Config", L().ConfigClipUnsupported, false)
	return false
end

local function ImportConfigFromClipboard()
	if typeof(getclipboard) ~= "function" then
		PushNotification("Config", L().ConfigClipUnsupported, false)
		return false
	end
	local okRead, clipText = pcall(getclipboard)
	if not okRead or type(clipText) ~= "string" then
		PushNotification("Config", L().ConfigImportErr, false)
		return false
	end
	local cfg, cleanRaw = DecodeConfigPayload(clipText)
	if not cfg then
		PushNotification("Config", L().ConfigImportErr, false)
		return false
	end
	if ApplyConfigTable(cfg, cleanRaw, true, false) then
		SaveConfig(true)
		PushNotification("Config", L().ConfigImported, true)
		return true
	end
	PushNotification("Config", L().ConfigImportErr, false)
	return false
end

local function ResetAllConfig()
	State.IsLoadingConfig = true
	for _, mod in ipairs(ModuleOrder) do
		for _, s in ipairs(mod.Settings) do
			s.Value = s.DefaultValue
		end
		mod.Keybind = mod.DefaultKeybind
		if not mod.IsAction and not mod.HideToggle then
			ToggleModule(mod.Id, mod.DefaultEnabled, true)
		end
	end
	State.ThemeIndex = 1
	State.Lang = "RU"
	for _, mod in ipairs(ModuleOrder) do
		for _, s in ipairs(mod.Settings) do
			SyncRuntimeSetting(mod, s, true, true)
		end
	end
	State.IsLoadingConfig = false

	for _, entry in pairs(CardCache) do
		for _, cb in ipairs(entry.SyncCallbacks) do cb() end
		if entry.BindBtn then
			local m = Modules[entry.ModId]
			local bt = (m and m.Keybind) and m.Keybind.Name or L().None
			entry.BindBtn.Text = bt
			local bsz = TextService:GetTextSize(bt, 9, Enum.Font.GothamMedium, Vector2.new(120, 18))
			entry.BindBtn.Size = UDim2.fromOffset(math.clamp(math.ceil(bsz.X) + 16, 44, 76), 19)
		end
	end
	ApplyLanguage()
	ApplyTheme()
	RefreshArrayList()
	SaveConfig(true)
	PushNotification("Config", L().ConfigResetAll, true)
end

local function RestoreLighting()
	if State.SavedLighting then
		Lighting.Brightness = State.SavedLighting.Brightness
		Lighting.ClockTime = State.SavedLighting.ClockTime
		Lighting.GlobalShadows = State.SavedLighting.GlobalShadows
		Lighting.Ambient = State.SavedLighting.Ambient
		Lighting.OutdoorAmbient = State.SavedLighting.OutdoorAmbient
		State.SavedLighting = nil
	end
end

local function RestoreFog()
	if State.SavedFogEnd ~= nil then
		Lighting.FogEnd = State.SavedFogEnd
		State.SavedFogEnd = nil
	end
end

local function RestoreClockTime()
	if State.SavedClockTime ~= nil then
		Lighting.ClockTime = State.SavedClockTime
		State.SavedClockTime = nil
	end
end

local function RestoreCameraMode()
	if State.SavedCamera then
		LocalPlayer.CameraMode = State.SavedCamera.CameraMode
		LocalPlayer.CameraMaxZoomDistance = State.SavedCamera.CameraMaxZoomDistance
		State.SavedCamera = nil
	end
end

local function RestoreAutoRotate()
	local hum = State.LocalHum
	if hum and hum.Parent and State.SavedAutoRotate ~= nil then
		hum.AutoRotate = State.SavedAutoRotate
	end
	State.SavedAutoRotate = nil
end

local function GetHorizontalYaw(vec)
	if not vec then return nil end
	if vec.X * vec.X + vec.Z * vec.Z < 1e-6 then return nil end
	return math.atan2(-vec.X, -vec.Z)
end

local function LerpAngle(a, b, alpha)
	local diff = ((b - a + math.pi) % (math.pi * 2)) - math.pi
	return a + diff * alpha
end

local function ApplyRootYaw(root, yaw)
	root.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, yaw, 0)
	local av = root.AssemblyAngularVelocity
	if av.X ~= 0 or av.Y ~= 0 or av.Z ~= 0 then
		root.AssemblyAngularVelocity = Vector3.zero
	end
end

local function IsSpinUnsafe(hum)
	if not hum or not hum.Parent or hum.Health <= 0 or hum.Sit then return true end
	local st = hum:GetState()
	return st == Enum.HumanoidStateType.Climbing
		or st == Enum.HumanoidStateType.Dead
		or st == Enum.HumanoidStateType.Ragdoll
		or st == Enum.HumanoidStateType.FallingDown
end

local function IsSpinPaused(now)
	if not GetSetting("SpinBot", "PauseOnFire") then return false end
	if not State.MenuOpen and not UserInputService:GetFocusedTextBox() and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
		return true
	end
	return (now - State.LastShot) < 0.14
end

local function ComputeDesiredNormalYaw(hum, dt)
	local camYaw = Camera and GetHorizontalYaw(Camera.CFrame.LookVector) or nil
	local camDist = Camera and (Camera.CFrame.Position - Camera.Focus.Position).Magnitude or 99
	local firstPerson = camDist < 1.5
	local shiftLock = UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter
	local shooting = IsSpinPaused(os.clock())
	local aimLocked = Modules.AimAssist.Enabled and State.LockedTarget ~= nil

	if (firstPerson or shiftLock or shooting or aimLocked) and camYaw then
		State.SpinNormalYaw = camYaw
		return camYaw
	end

	local moveYaw = hum and GetHorizontalYaw(hum.MoveDirection) or nil
	if moveYaw then
		local alpha = math.clamp((dt or 0.016) * 18, 0.18, 1)
		State.SpinNormalYaw = LerpAngle(State.SpinNormalYaw, moveYaw, alpha)
	end
	return State.SpinNormalYaw
end

local function CleanupFlyConstraints()
	if State.FlyVelocity then
		pcall(function() State.FlyVelocity:Destroy() end)
		State.FlyVelocity = nil
	end
	if State.FlyAttachment then
		pcall(function() State.FlyAttachment:Destroy() end)
		State.FlyAttachment = nil
	end
	if State.FlyHumanoid and State.FlyHumanoid.Parent then
		State.FlyHumanoid.PlatformStand = false
	end
	State.FlyHumanoid = nil
end

local function CleanupTrail()
	if State.TrailObj then pcall(function() State.TrailObj:Destroy() end); State.TrailObj = nil end
	if State.TrailAtt0 then pcall(function() State.TrailAtt0:Destroy() end); State.TrailAtt0 = nil end
	if State.TrailAtt1 then pcall(function() State.TrailAtt1:Destroy() end); State.TrailAtt1 = nil end
end

local function RestoreNoClip()
	for part, orig in pairs(State.NoClipSavedCollide) do
		if part and part.Parent and part:IsA("BasePart") then
			part.CanCollide = orig
		end
		State.NoClipSavedCollide[part] = nil
	end
end

local function UpdateWorldAmbience()
	if not Modules.WorldAmbience.Enabled then
		WorldCC.Enabled = false
		RestoreClockTime()
		return
	end
	if State.SavedClockTime == nil then
		State.SavedClockTime = Lighting.ClockTime
	end
	Lighting.ClockTime = GetSetting("WorldAmbience", "ClockTime") or 20
	WorldCC.Enabled = true
	WorldCC.Saturation = GetSetting("WorldAmbience", "Saturation") or 0.2
	WorldCC.Contrast = GetSetting("WorldAmbience", "Contrast") or 0.1
	local preset = GetSetting("WorldAmbience", "Preset") or "CyberBlue"
	if preset == "CyberBlue" then
		WorldCC.TintColor = Color3.fromRGB(220, 236, 255)
	elseif preset == "NightViolet" then
		WorldCC.TintColor = Color3.fromRGB(234, 220, 255)
	elseif preset == "WarmSunset" then
		WorldCC.TintColor = Color3.fromRGB(255, 234, 214)
	else
		WorldCC.TintColor = Color3.fromRGB(255, 255, 255)
	end
end

ApplyTheme = function()
	if State.Unloaded then return end
	local th = Theme()
	local hex = string.format("#%02X%02X%02X", math.floor(th.Bright.R * 255), math.floor(th.Bright.G * 255), math.floor(th.Bright.B * 255))
	LogoTitle.Text = string.format('Hunter<font color="%s">DLS</font>', hex)
	BrandHex.SetColor(th.Accent)
	WatermarkLogo.SetColor(th.Accent)

	Tween(MeshWashTop, { BackgroundColor3 = th.Glow }, 0.24)
	Tween(MeshWashBottom, { BackgroundColor3 = th.Bright }, 0.24)
	Tween(ThemeDot, { BackgroundColor3 = th.Bright }, 0.20)
	Tween(LangPill, { TextColor3 = th.Bright }, 0.20)
	AvatarBadge.BackgroundColor3 = th.Dark
	AvatarMonogram.TextColor3 = th.Bright
	ThemePillText.Text = L().ThemePrefix .. th.Short
	CardsScroll.ScrollBarImageColor3 = th.Accent
	TargetHPFill.BackgroundColor3 = th.Bright
	FOVCircle.BackgroundColor3 = th.Accent
	FOVStroke.Color = th.Bright
	Tween(NavActivePill, { BackgroundColor3 = th.Dark }, 0.20)
	Tween(NavActiveBar, { BackgroundColor3 = th.Bright }, 0.20)

	PruneGlassBorders()
	for _, gb in ipairs(State.GlassBorders) do
		if gb.IsAccent and gb.Stroke and gb.Stroke.Parent then
			Tween(gb.Stroke, { Color = th.Bright }, 0.20)
		end
	end

	for cat, nav in pairs(NavButtons) do
		local active = (cat == State.ActiveCategory)
		nav.Icon.SetColor(active and th.Bright or Glass.TextSecondary)
		Tween(nav.Dot, { BackgroundColor3 = th.Bright }, 0.18)
	end

	for modId, vis in pairs(CardCache) do
		local mod = Modules[modId]
		if mod and vis.Card then
			vis.BorderEntry.IsAccent = mod.Enabled
			Tween(vis.Card, { BackgroundColor3 = mod.Enabled and Glass.CardActiveBg or Glass.CardBg }, 0.20)
			Tween(vis.Stroke, {
				Color = mod.Enabled and th.Bright or Glass.Border,
				Transparency = mod.Enabled and 0.22 or 0.72,
			}, 0.20)
			if vis.ActiveGlow then
				Tween(vis.ActiveGlow, { BackgroundColor3 = th.Bright, BackgroundTransparency = mod.Enabled and 0.15 or 1 }, 0.20)
			end
			if vis.SwitchBg then
				Tween(vis.SwitchBg, {
					BackgroundColor3 = mod.Enabled and th.Accent or Glass.SwitchOff,
				}, 0.20)
				if vis.SwitchGrad then
					vis.SwitchGrad.Enabled = mod.Enabled
					vis.SwitchGrad.Color = ColorSequence.new(th.Accent, th.Bright)
				end
				if vis.SwitchStroke then
					Tween(vis.SwitchStroke, { Color = mod.Enabled and th.Bright or Glass.Border, Transparency = mod.Enabled and 0.35 or 0.78 }, 0.20)
				end
			end
			if vis.BindBtn then
				vis.BindBtn.TextColor3 = (State.ListeningBindFor == modId) and th.Bright or Glass.TextSecondary
			end
			for _, updater in ipairs(vis.ThemeUpdaters) do
				updater(th)
			end
		end
	end

	if Modules.LayoutMode then
		for _, s in ipairs(Modules.LayoutMode.Settings) do
			if s.Key == "Theme" then s.Value = th.Short end
		end
	end

	RefreshArrayList()
end

local function GetSettingLabel(s)
	if State.Lang == "RU" and s.LabelRu then return s.LabelRu end
	return s.Label
end

local function GetModuleDesc(mod)
	if State.Lang == "RU" and mod.DescRu then return mod.DescRu end
	return mod.Desc
end

ApplyLanguage = function()
	if State.Unloaded then return end
	local loc = L()
	LangPill.Text = State.Lang
	SearchBox.PlaceholderText = loc.Search
	ThemePillText.Text = loc.ThemePrefix .. Theme().Short
	RadarLbl.Text = loc.Radar

	for catKey, nav in pairs(NavButtons) do
		nav.Label.Text = loc.Categories[catKey] or catKey
	end
	if Modules.LayoutMode then
		for _, s in ipairs(Modules.LayoutMode.Settings) do
			if s.Key == "Language" then s.Value = State.Lang end
		end
	end

	for modId, entry in pairs(CardCache) do
		local mod = Modules[modId]
		if mod then
			entry.DescLbl.Text = GetModuleDesc(mod)
			if entry.BindBtn and State.ListeningBindFor ~= modId then
				entry.BindBtn.Text = mod.Keybind and mod.Keybind.Name or loc.None
			end
			for _, langCb in ipairs(entry.LangUpdaters) do
				langCb()
			end
		end
	end

	RenderCards()
end

local function RefreshFOVCircle()
	local showPlayerFov = Modules.AimAssist and Modules.AimAssist.Enabled and GetSetting("AimAssist", "ShowFOV")
	local showBotFov = Modules.BotAim and Modules.BotAim.Enabled and GetSetting("BotAim", "ShowFOV")
	FOVCircle.Visible = (showPlayerFov or showBotFov) and true or false
	local rad = showPlayerFov and (GetSetting("AimAssist", "FOV") or 180) or (GetSetting("BotAim", "FOV") or 240)
	FOVCircle.Size = UDim2.fromOffset(rad * 2, rad * 2)
	FOVCircle.BackgroundTransparency = (showPlayerFov and GetSetting("AimAssist", "FOVFill")) and 0.90 or 1
end

ToggleModule = function(modId, forceState, silent)
	if State.Unloaded then return end
	local mod = Modules[modId]
	if not mod then return end
	local loc = L()

	if modId == "ClearBuilds" then
		for _, p in ipairs(State.PlacedBlocks) do
			if p and p.Parent then p:Destroy() end
		end
		table.clear(State.PlacedBlocks)
		for _, child in ipairs(BuildFolder:GetChildren()) do child:Destroy() end
		State.ScaffoldLockY = nil
		if not silent then PushNotification("ClearBuilds", loc.Cleared, true) end
		return
	elseif modId == "UnloadClient" then
		Unload()
		return
	end

	local nextState = (forceState ~= nil) and forceState or (not mod.Enabled)
	if mod.Enabled == nextState then return end
	mod.Enabled = nextState

	if modId == "AimAssist" then
		State.LockedTarget = nil
		State.LockedAimPos = nil
		State.LockedTargetPart = nil
		State.AimSmoothedLook = nil
		State.AimLastTarget = nil
		RefreshFOVCircle()
	elseif modId == "BotAim" then
		State.LockedBot = nil
		State.AimSmoothedLook = nil
		State.AimLastTarget = nil
		RefreshFOVCircle()
	elseif modId == "BotKill" and not mod.Enabled then
		State.LockedBot = nil
		if State.BotKillMoving and State.LocalHum and State.LocalHum.Parent and State.LocalRoot then
			pcall(function() State.LocalHum:MoveTo(State.LocalRoot.Position) end)
		end
		State.BotKillMoving = false
		State.AimSmoothedLook = nil
		State.AimLastTarget = nil
	elseif modId == "Target3DRing" and not mod.Enabled then
		Set3DRingVisible(false)
	elseif modId == "ChinaHat" and not mod.Enabled then
		SetChinaHatVisible(false)
	elseif modId == "MotionTrail" and not mod.Enabled then
		CleanupTrail()
	elseif modId == "WorldAmbience" then
		UpdateWorldAmbience()
	elseif modId == "CustomCrosshair" and not mod.Enabled then
		for i = 1, 4 do CrosshairLines[i].Visible = false end
		CrosshairDot.Visible = false
	elseif modId == "Scaffold" then
		State.ScaffoldLockY = nil
	elseif modId == "Fullbright" then
		if mod.Enabled then
			if not State.SavedLighting then
				State.SavedLighting = {
					Brightness = Lighting.Brightness,
					ClockTime = Lighting.ClockTime,
					GlobalShadows = Lighting.GlobalShadows,
					Ambient = Lighting.Ambient,
					OutdoorAmbient = Lighting.OutdoorAmbient,
				}
			end
			Lighting.Brightness = 2.5
			Lighting.ClockTime = 14
			Lighting.GlobalShadows = false
			Lighting.Ambient = Color3.fromRGB(165, 165, 165)
			Lighting.OutdoorAmbient = Color3.fromRGB(165, 165, 165)
		else
			RestoreLighting()
		end
	elseif modId == "NoFog" then
		if mod.Enabled then
			if State.SavedFogEnd == nil then State.SavedFogEnd = Lighting.FogEnd end
			Lighting.FogEnd = 100000
		else
			RestoreFog()
		end
	elseif modId == "ThirdPerson" then
		if mod.Enabled then
			if not State.SavedCamera then
				State.SavedCamera = {
					CameraMode = LocalPlayer.CameraMode,
					CameraMaxZoomDistance = LocalPlayer.CameraMaxZoomDistance,
				}
			end
			LocalPlayer.CameraMode = Enum.CameraMode.Classic
			LocalPlayer.CameraMaxZoomDistance = 400
		else
			RestoreCameraMode()
		end
	elseif modId == "CameraFOV" then
		if mod.Enabled then
			if Camera then
				if State.SavedCameraFOV == nil then State.SavedCameraFOV = Camera.FieldOfView end
				Camera.FieldOfView = GetSetting("CameraFOV", "FOV") or 95
			end
		else
			if Camera and State.SavedCameraFOV ~= nil then Camera.FieldOfView = State.SavedCameraFOV end
			State.SavedCameraFOV = nil
		end
	elseif modId == "Speed" then
		local hum = State.LocalHum
		if mod.Enabled then
			if hum and State.SavedWalkSpeed == nil then State.SavedWalkSpeed = hum.WalkSpeed end
		else
			if hum then hum.WalkSpeed = State.SavedWalkSpeed or 16 end
			State.SavedWalkSpeed = nil
		end
	elseif modId == "SpinBot" then
		local hum = State.LocalHum
		local root = State.LocalRoot
		if mod.Enabled then
			State.SpinJitterTimer = 0
			if root then
				State.SpinNormalYaw = GetHorizontalYaw(root.CFrame.LookVector) or 0
				State.SpinAngle = State.SpinNormalYaw
				State.SpinAppliedYaw = State.SpinNormalYaw
			end
			if hum and State.SavedAutoRotate == nil then
				State.SavedAutoRotate = hum.AutoRotate
			end
			if hum then hum.AutoRotate = false end
		else
			RestoreAutoRotate()
			if root and root.Parent and hum and not IsSpinUnsafe(hum) then
				ApplyRootYaw(root, State.SpinNormalYaw)
			end
		end
	elseif modId == "Fly" and not mod.Enabled then
		CleanupFlyConstraints()
	elseif modId == "NoClip" and not mod.Enabled then
		RestoreNoClip()
	elseif modId == "WatermarkHUD" then
		WatermarkHUD.Visible = mod.Enabled
	elseif modId == "TargetHUD" then
		if not mod.Enabled then TargetHUD.Visible = false end
	elseif modId == "CoordsHud" then
		CoordsHUD.Visible = mod.Enabled
	elseif modId == "KeyStrokes" then
		KeyStrokesHUD.Visible = mod.Enabled
	elseif modId == "RadarHUD" then
		RadarHUD.Visible = mod.Enabled
	elseif modId == "MenuBlur" then
		if State.MenuOpen and mod.Enabled then
			MenuBlur.Enabled = true
			TweenSlot("MenuBlur", MenuBlur, { Size = GetSetting("MenuBlur", "BlurSize") or 18 }, 0.2)
		else
			TweenSlot("MenuBlur", MenuBlur, { Size = 0 }, 0.16)
		end
	end

	local vis = CardCache[modId]
	local th = Theme()
	if vis and vis.Card then
		vis.BorderEntry.IsAccent = mod.Enabled
		Tween(vis.Card, { BackgroundColor3 = mod.Enabled and Glass.CardActiveBg or Glass.CardBg }, 0.18)
		Tween(vis.Stroke, {
			Color = mod.Enabled and th.Bright or Glass.Border,
			Transparency = mod.Enabled and 0.22 or 0.72,
		}, 0.18)
		if vis.ActiveGlow then
			Tween(vis.ActiveGlow, { BackgroundColor3 = th.Bright, BackgroundTransparency = mod.Enabled and 0.15 or 1 }, 0.18)
		end
		if vis.SwitchBg then
			Tween(vis.SwitchBg, { BackgroundColor3 = mod.Enabled and th.Accent or Glass.SwitchOff }, 0.18)
			if vis.SwitchGrad then
				vis.SwitchGrad.Enabled = mod.Enabled
				vis.SwitchGrad.Color = ColorSequence.new(th.Accent, th.Bright)
			end
			if vis.SwitchStroke then
				Tween(vis.SwitchStroke, { Color = mod.Enabled and th.Bright or Glass.Border, Transparency = mod.Enabled and 0.35 or 0.78 }, 0.18)
			end
			Tween(vis.Knob, {
				Position = mod.Enabled and UDim2.fromOffset(20, 2) or UDim2.fromOffset(2, 2),
			}, 0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		end
	end

	RefreshArrayList()
	if not silent then
		if modId ~= "Notifications" then
			PushNotification(mod.Name, mod.Enabled and loc.Enabled or loc.Disabled, mod.Enabled)
		end
		ScheduleAutoSave()
	end
end

SyncRuntimeSetting = function(mod, setting, skipSave, skipRender)
	if mod.Id == "AimAssist" or mod.Id == "BotAim" then
		RefreshFOVCircle()
	elseif mod.Id == "CameraFOV" and Modules.CameraFOV.Enabled and Camera then
		Camera.FieldOfView = setting.Value
	elseif mod.Id == "WorldAmbience" then
		UpdateWorldAmbience()
	elseif mod.Id == "MenuBlur" and setting.Key == "BlurSize" and State.MenuOpen and Modules.MenuBlur.Enabled then
		MenuBlur.Size = setting.Value
	elseif mod.Id == "LayoutMode" then
		if setting.Key == "Language" then
			State.Lang = setting.Value
			if not skipRender then ApplyLanguage() end
		elseif setting.Key == "Columns" then
			if not skipRender then RenderCards() end
		elseif setting.Key == "Theme" then
			for idx, thEntry in ipairs(Themes) do
				if thEntry.Short == setting.Value then
					State.ThemeIndex = idx
					if not skipRender then ApplyTheme() end
					break
				end
			end
		end
	elseif mod.Id == "ConfigManager" and setting.Key == "AutoSave" and setting.Value and not skipSave then
		SaveConfig(true)
		return
	end
	if not skipSave then
		ScheduleAutoSave(false)
	end
end

local function BuildInlineSettings(mod, bodyFrame, themeUpdaters, langUpdaters, syncCallbacks, onHeightChanged)
	local th = Theme()
	local loc = L()
	local bodyLayout = Instance.new("UIListLayout")
	bodyLayout.Padding = UDim.new(0, 8)
	bodyLayout.SortOrder = Enum.SortOrder.LayoutOrder
	bodyLayout.Parent = bodyFrame
	AddPadding(bodyFrame, 6, 14, 14, 12)

	local divider = Instance.new("Frame")
	divider.LayoutOrder = 0
	divider.Size = UDim2.new(1, 0, 0, 1)
	divider.BackgroundColor3 = Glass.Border
	divider.BackgroundTransparency = 0.85
	divider.BorderSizePixel = 0
	divider.ZIndex = 14
	divider.Parent = bodyFrame

	local dropdownExtra = 0

	local function ComputeBodyHeight()
		local h = 6 + 12 + 1 + 8
		for _, s in ipairs(mod.Settings) do
			if s.Type == "Slider" then
				h += 38 + 8
			elseif s.Type == "Selector" then
				h += 30 + 8
			elseif s.Type == "Toggle" then
				h += 24 + 8
			elseif s.Type == "Action" then
				h += 28 + 8
			end
		end
		if not mod.HideToggle then
			h += 30
		else
			h -= 8
		end
		return h + dropdownExtra
	end

	for idx, setting in ipairs(mod.Settings) do
		if setting.Type == "Slider" then
			local row = Instance.new("Frame")
			row.LayoutOrder = idx
			row.Size = UDim2.new(1, 0, 0, 38)
			row.BackgroundTransparency = 1
			row.ZIndex = 14
			row.Parent = bodyFrame

			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.new(0.68, 0, 0, 16)
			lbl.BackgroundTransparency = 1
			lbl.Font = Enum.Font.GothamMedium
			lbl.TextSize = 11
			lbl.TextColor3 = Glass.TextSecondary
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.TextTruncate = Enum.TextTruncate.AtEnd
			lbl.Text = GetSettingLabel(setting)
			lbl.ZIndex = 15
			lbl.Parent = row
			table.insert(langUpdaters, function() lbl.Text = GetSettingLabel(setting) end)

			local valLbl = Instance.new("TextLabel")
			valLbl.AnchorPoint = Vector2.new(1, 0)
			valLbl.Position = UDim2.fromScale(1, 0)
			valLbl.Size = UDim2.new(0.30, 0, 0, 16)
			valLbl.BackgroundTransparency = 1
			valLbl.Font = Enum.Font.GothamBold
			valLbl.TextSize = 11
			valLbl.TextColor3 = th.Bright
			valLbl.TextXAlignment = Enum.TextXAlignment.Right
			valLbl.ZIndex = 15
			valLbl.Parent = row

			local function Fmt(v)
				if setting.Dec and setting.Dec > 0 then
					return string.format("%." .. setting.Dec .. "f%s", v, setting.Suf or "")
				end
				return tostring(math.floor(v + 0.5)) .. (setting.Suf or "")
			end
			valLbl.Text = Fmt(setting.Value)

			local hitArea = Instance.new("Frame")
			hitArea.Position = UDim2.fromOffset(0, 18)
			hitArea.Size = UDim2.new(1, 0, 0, 18)
			hitArea.BackgroundTransparency = 1
			hitArea.ZIndex = 15
			hitArea.Parent = row

			local track = Instance.new("Frame")
			track.AnchorPoint = Vector2.new(0, 0.5)
			track.Position = UDim2.fromScale(0, 0.5)
			track.Size = UDim2.new(1, 0, 0, 4)
			track.BackgroundColor3 = Glass.PillBg
			track.BorderSizePixel = 0
			track.ZIndex = 15
			track.Parent = hitArea
			AddCorner(track, 99)

			local initRel = math.clamp((setting.Value - setting.Min) / math.max(setting.Max - setting.Min, 1e-6), 0, 1)
			local fill = Instance.new("Frame")
			fill.Size = UDim2.new(initRel, 0, 1, 0)
			fill.BackgroundColor3 = th.Accent
			fill.BorderSizePixel = 0
			fill.ZIndex = 16
			fill.Parent = track
			AddCorner(fill, 99)

			local thumb = Instance.new("Frame")
			thumb.AnchorPoint = Vector2.new(0.5, 0.5)
			thumb.Position = UDim2.fromScale(initRel, 0.5)
			thumb.Size = UDim2.fromOffset(12, 12)
			thumb.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			thumb.BorderSizePixel = 0
			thumb.ZIndex = 17
			thumb.Parent = track
			AddCorner(thumb, 99)

			table.insert(themeUpdaters, function(t)
				valLbl.TextColor3 = t.Bright
				fill.BackgroundColor3 = t.Accent
			end)

			local function SyncVisual(animate)
				local rel = math.clamp((setting.Value - setting.Min) / math.max(setting.Max - setting.Min, 1e-6), 0, 1)
				valLbl.Text = Fmt(setting.Value)
				if animate then
					Tween(fill, { Size = UDim2.new(rel, 0, 1, 0) }, 0.16)
					Tween(thumb, { Position = UDim2.fromScale(rel, 0.5) }, 0.16)
				else
					fill.Size = UDim2.new(rel, 0, 1, 0)
					thumb.Position = UDim2.fromScale(rel, 0.5)
				end
			end
			table.insert(syncCallbacks, function() SyncVisual(true) end)

			local dragging = false
			local function UpdateFromPos(pos)
				if not track.Parent then dragging = false; return end
				local w = math.max(track.AbsoluteSize.X, 1)
				local rel = math.clamp((pos.X - track.AbsolutePosition.X) / w, 0, 1)
				local raw = setting.Min + (setting.Max - setting.Min) * rel
				if setting.Dec and setting.Dec > 0 then
					local m = 10 ^ setting.Dec
					setting.Value = math.floor(raw * m + 0.5) / m
				else
					setting.Value = math.floor(raw + 0.5)
				end
				SyncVisual(false)
				SyncRuntimeSetting(mod, setting)
			end

			Track(hitArea.InputBegan:Connect(function(i)
				if State.Unloaded then return end
				if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
					dragging = true
					Tween(thumb, { Size = UDim2.fromOffset(15, 15) }, 0.1)
					UpdateFromPos(i.Position)
				end
			end))
			Track(UserInputService.InputChanged:Connect(function(i)
				if State.Unloaded or not dragging then return end
				if i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch then
					UpdateFromPos(i.Position)
				end
			end))
			Track(UserInputService.InputEnded:Connect(function(i)
				if dragging and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
					dragging = false
					Tween(thumb, { Size = UDim2.fromOffset(12, 12) }, 0.12)
					ScheduleAutoSave(true)
				end
			end))

		elseif setting.Type == "Selector" then
			local opts = setting.Options or {}
			local dropOpen = false
			local row = Instance.new("Frame")
			row.LayoutOrder = idx
			row.Size = UDim2.new(1, 0, 0, 30)
			row.BackgroundTransparency = 1
			row.ClipsDescendants = true
			row.ZIndex = 14
			row.Parent = bodyFrame

			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.new(0.46, 0, 0, 28)
			lbl.BackgroundTransparency = 1
			lbl.Font = Enum.Font.GothamMedium
			lbl.TextSize = 11
			lbl.TextColor3 = Glass.TextSecondary
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.TextTruncate = Enum.TextTruncate.AtEnd
			lbl.Text = GetSettingLabel(setting)
			lbl.ZIndex = 15
			lbl.Parent = row
			table.insert(langUpdaters, function() lbl.Text = GetSettingLabel(setting) end)

			local dropBtn = Instance.new("TextButton")
			dropBtn.AnchorPoint = Vector2.new(1, 0)
			dropBtn.Position = UDim2.fromScale(1, 0)
			dropBtn.Size = UDim2.new(0.52, 0, 0, 26)
			dropBtn.BackgroundColor3 = Glass.ControlBg
			dropBtn.BackgroundTransparency = 0.08
			dropBtn.AutoButtonColor = false
			dropBtn.Text = ""
			dropBtn.ZIndex = 15
			dropBtn.Parent = row
			AddCorner(dropBtn, 7)

			local dropSt = Instance.new("UIStroke")
			dropSt.Thickness = 1
			dropSt.Color = Glass.Border
			dropSt.Transparency = 0.72
			dropSt.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			dropSt.Parent = dropBtn

			local dropValLbl = Instance.new("TextLabel")
			dropValLbl.Position = UDim2.fromOffset(10, 0)
			dropValLbl.Size = UDim2.new(1, -26, 1, 0)
			dropValLbl.BackgroundTransparency = 1
			dropValLbl.Font = Enum.Font.GothamBold
			dropValLbl.TextSize = 10
			dropValLbl.TextColor3 = Glass.TextPrimary
			dropValLbl.TextXAlignment = Enum.TextXAlignment.Left
			dropValLbl.TextTruncate = Enum.TextTruncate.AtEnd
			dropValLbl.Text = tostring(setting.Value)
			dropValLbl.ZIndex = 16
			dropValLbl.Parent = dropBtn

			local dropChevronHolder = Instance.new("Frame")
			dropChevronHolder.AnchorPoint = Vector2.new(1, 0.5)
			dropChevronHolder.Position = UDim2.new(1, -7, 0.5, 0)
			dropChevronHolder.Size = UDim2.fromOffset(12, 12)
			dropChevronHolder.BackgroundTransparency = 1
			dropChevronHolder.ZIndex = 16
			dropChevronHolder.Parent = dropBtn
			local dropChevron = CreateChevronIcon(dropChevronHolder, 16, Glass.TextSecondary)

			local listBox = Instance.new("Frame")
			listBox.Position = UDim2.fromOffset(0, 30)
			listBox.Size = UDim2.new(1, 0, 0, #opts * 24 + 6)
			listBox.BackgroundColor3 = Glass.ControlBg
			listBox.BackgroundTransparency = 0.05
			listBox.BorderSizePixel = 0
			listBox.ZIndex = 15
			listBox.Parent = row
			AddCorner(listBox, 8)
			AddPadding(listBox, 3, 4, 4, 3)

			local listSt = Instance.new("UIStroke")
			listSt.Thickness = 1
			listSt.Color = Glass.Border
			listSt.Transparency = 0.76
			listSt.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			listSt.Parent = listBox

			local listLayout = Instance.new("UIListLayout")
			listLayout.Padding = UDim.new(0, 2)
			listLayout.SortOrder = Enum.SortOrder.LayoutOrder
			listLayout.Parent = listBox

			local optBtns = {}
			local function RefreshOptHighlight(curTh)
				dropValLbl.Text = tostring(setting.Value)
				for oIdx, optVal in ipairs(opts) do
					local ob = optBtns[oIdx]
					if ob and ob.Parent then
						local sel = (setting.Value == optVal)
						Tween(ob, {
							BackgroundColor3 = sel and curTh.Dark or Glass.ControlBg,
							BackgroundTransparency = sel and 0.10 or 1,
							TextColor3 = sel and curTh.Bright or Glass.TextSecondary,
						}, 0.12)
					end
				end
			end

			table.insert(themeUpdaters, function(t) RefreshOptHighlight(t) end)
			table.insert(syncCallbacks, function() RefreshOptHighlight(Theme()) end)

			local function SetDropdownOpen(open)
				if dropOpen == open then return end
				dropOpen = open
				local listH = #opts * 24 + 8
				dropdownExtra += (open and listH or -listH)
				dropChevron.SetState(open, open and Theme().Bright or Glass.TextSecondary, false)
				Tween(dropSt, { Color = open and Theme().Bright or Glass.Border, Transparency = open and 0.35 or 0.72 }, 0.16)
				Tween(row, { Size = UDim2.new(1, 0, 0, 30 + (open and listH or 0)) }, 0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
				onHeightChanged(ComputeBodyHeight())
			end

			for oIdx, optVal in ipairs(opts) do
				local ob = Instance.new("TextButton")
				ob.LayoutOrder = oIdx
				ob.Size = UDim2.new(1, 0, 0, 22)
				ob.BackgroundColor3 = (setting.Value == optVal) and th.Dark or Glass.ControlBg
				ob.BackgroundTransparency = (setting.Value == optVal) and 0.10 or 1
				ob.AutoButtonColor = false
				ob.Font = Enum.Font.GothamMedium
				ob.TextSize = 10
				ob.TextColor3 = (setting.Value == optVal) and th.Bright or Glass.TextSecondary
				ob.TextXAlignment = Enum.TextXAlignment.Left
				ob.Text = "  " .. tostring(optVal)
				ob.ZIndex = 16
				ob.Parent = listBox
				AddCorner(ob, 5)
				optBtns[oIdx] = ob

				Track(ob.MouseButton1Click:Connect(function()
					setting.Value = optVal
					RefreshOptHighlight(Theme())
					SetDropdownOpen(false)
					SyncRuntimeSetting(mod, setting)
				end))
			end

			Track(dropBtn.MouseButton1Click:Connect(function()
				SetDropdownOpen(not dropOpen)
			end))

		elseif setting.Type == "Toggle" then
			local row = Instance.new("Frame")
			row.LayoutOrder = idx
			row.Size = UDim2.new(1, 0, 0, 24)
			row.BackgroundTransparency = 1
			row.ZIndex = 14
			row.Parent = bodyFrame

			local lbl = Instance.new("TextLabel")
			lbl.Size = UDim2.new(1, -46, 1, 0)
			lbl.BackgroundTransparency = 1
			lbl.Font = Enum.Font.GothamMedium
			lbl.TextSize = 11
			lbl.TextColor3 = Glass.TextSecondary
			lbl.TextXAlignment = Enum.TextXAlignment.Left
			lbl.TextTruncate = Enum.TextTruncate.AtEnd
			lbl.Text = GetSettingLabel(setting)
			lbl.ZIndex = 15
			lbl.Parent = row
			table.insert(langUpdaters, function() lbl.Text = GetSettingLabel(setting) end)

			local sw = Instance.new("Frame")
			sw.AnchorPoint = Vector2.new(1, 0.5)
			sw.Position = UDim2.fromScale(1, 0.5)
			sw.Size = UDim2.fromOffset(36, 18)
			sw.BackgroundColor3 = setting.Value and th.Accent or Glass.SwitchOff
			sw.BorderSizePixel = 0
			sw.ZIndex = 15
			sw.Parent = row
			AddCorner(sw, 99)

			local swSt = Instance.new("UIStroke")
			swSt.Thickness = 1
			swSt.Color = setting.Value and th.Bright or Glass.Border
			swSt.Transparency = setting.Value and 0.40 or 0.78
			swSt.Parent = sw

			local kb = Instance.new("Frame")
			kb.Size = UDim2.fromOffset(14, 14)
			kb.Position = setting.Value and UDim2.fromOffset(20, 2) or UDim2.fromOffset(2, 2)
			kb.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			kb.BorderSizePixel = 0
			kb.ZIndex = 16
			kb.Parent = sw
			AddCorner(kb, 99)

			local function SyncToggle()
				local curT = Theme()
				Tween(sw, { BackgroundColor3 = setting.Value and curT.Accent or Glass.SwitchOff }, 0.16)
				Tween(swSt, { Color = setting.Value and curT.Bright or Glass.Border, Transparency = setting.Value and 0.40 or 0.78 }, 0.16)
				Tween(kb, { Position = setting.Value and UDim2.fromOffset(20, 2) or UDim2.fromOffset(2, 2) }, 0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			end
			table.insert(themeUpdaters, function(t)
				sw.BackgroundColor3 = setting.Value and t.Accent or Glass.SwitchOff
				swSt.Color = setting.Value and t.Bright or Glass.Border
			end)
			table.insert(syncCallbacks, SyncToggle)

			local hit = Instance.new("TextButton")
			hit.Size = UDim2.fromScale(1, 1)
			hit.BackgroundTransparency = 1
			hit.AutoButtonColor = false
			hit.Text = ""
			hit.ZIndex = 17
			hit.Parent = row

			Track(hit.MouseButton1Click:Connect(function()
				setting.Value = not setting.Value
				SyncToggle()
				SyncRuntimeSetting(mod, setting)
			end))

		elseif setting.Type == "Action" then
			local btn = Instance.new("TextButton")
			btn.LayoutOrder = idx
			btn.Size = UDim2.new(1, 0, 0, 28)
			btn.BackgroundColor3 = Glass.ControlBg
			btn.BackgroundTransparency = 0.08
			btn.AutoButtonColor = false
			btn.Font = Enum.Font.GothamBold
			btn.TextSize = 11
			btn.TextColor3 = th.Bright
			btn.Text = GetSettingLabel(setting)
			btn.ZIndex = 15
			btn.Parent = bodyFrame
			AddCorner(btn, 8)
			table.insert(langUpdaters, function() btn.Text = GetSettingLabel(setting) end)
			table.insert(themeUpdaters, function(t)
				btn.TextColor3 = (setting.ActionId == "ResetAll") and Color3.fromRGB(255, 130, 145) or t.Bright
			end)
			if setting.ActionId == "ResetAll" then
				btn.TextColor3 = Color3.fromRGB(255, 130, 145)
			end

			local bSt = Instance.new("UIStroke")
			bSt.Thickness = 1
			bSt.Color = Glass.Border
			bSt.Transparency = 0.72
			bSt.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			bSt.Parent = btn

			Track(btn.MouseEnter:Connect(function()
				Tween(btn, { BackgroundColor3 = Glass.CardHoverBg }, 0.12)
				Tween(bSt, { Color = Theme().Bright, Transparency = 0.38 }, 0.12)
			end))
			Track(btn.MouseLeave:Connect(function()
				Tween(btn, { BackgroundColor3 = Glass.ControlBg }, 0.12)
				Tween(bSt, { Color = Glass.Border, Transparency = 0.72 }, 0.12)
			end))
			Track(btn.MouseButton1Click:Connect(function()
				if setting.ActionId == "Save" then
					SaveConfig(false)
				elseif setting.ActionId == "Load" then
					LoadConfig(false, true)
				elseif setting.ActionId == "Export" then
					ExportConfigToClipboard()
				elseif setting.ActionId == "Import" then
					ImportConfigFromClipboard()
				elseif setting.ActionId == "ResetAll" then
					ResetAllConfig()
				end
			end))
		end
	end

	if not mod.HideToggle then
		local resetBtn = Instance.new("TextButton")
		resetBtn.LayoutOrder = #mod.Settings + 1
		resetBtn.Size = UDim2.new(1, 0, 0, 30)
		resetBtn.BackgroundColor3 = Glass.ControlBg
		resetBtn.BackgroundTransparency = 0.10
		resetBtn.AutoButtonColor = false
		resetBtn.Font = Enum.Font.GothamMedium
		resetBtn.TextSize = 11
		resetBtn.TextColor3 = Glass.TextPrimary
		resetBtn.Text = loc.ResetDefault
		resetBtn.ZIndex = 15
		resetBtn.Parent = bodyFrame
		AddCorner(resetBtn, 8)
		table.insert(langUpdaters, function() resetBtn.Text = L().ResetDefault end)

		local resetSt = Instance.new("UIStroke")
		resetSt.Thickness = 1
		resetSt.Color = Glass.Border
		resetSt.Transparency = 0.74
		resetSt.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		resetSt.Parent = resetBtn

		Track(resetBtn.MouseEnter:Connect(function()
			Tween(resetBtn, { BackgroundColor3 = Glass.CardHoverBg }, 0.12)
			Tween(resetSt, { Color = Theme().Bright, Transparency = 0.42 }, 0.12)
		end))
		Track(resetBtn.MouseLeave:Connect(function()
			Tween(resetBtn, { BackgroundColor3 = Glass.ControlBg }, 0.12)
			Tween(resetSt, { Color = Glass.Border, Transparency = 0.74 }, 0.12)
		end))
		Track(resetBtn.MouseButton1Click:Connect(function()
			for _, s in ipairs(mod.Settings) do
				s.Value = s.DefaultValue
				SyncRuntimeSetting(mod, s)
			end
			mod.Keybind = mod.DefaultKeybind
			for _, cb in ipairs(syncCallbacks) do cb() end
			local vis = CardCache[mod.Id]
			if vis and vis.BindBtn then
				vis.BindBtn.Text = mod.Keybind and mod.Keybind.Name or L().None
				vis.BindBtn.TextColor3 = Glass.TextSecondary
			end
			PushNotification(mod.Name, L().ResetDone, true)
			ScheduleAutoSave(true)
		end))
	end

	return ComputeBodyHeight
end

-- Build & cache each module card ONCE (O(1) visibility toggling on category switch & search!)
local HEADER_H = 76
local function EnsureCard(mod)
	if CardCache[mod.Id] then return CardCache[mod.Id] end
	local th = Theme()
	local loc = L()
	local hasSettings = (#mod.Settings > 0)
	local isExpanded = hasSettings and (State.ExpandedModules[mod.Id] == true)

	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, 0, 0, HEADER_H)
	card.BackgroundColor3 = mod.Enabled and Glass.CardActiveBg or Glass.CardBg
	card.ClipsDescendants = true
	card.ZIndex = 12
	card.Parent = CardPark
	local stroke, borderEntry = ApplyLiquidGlass(card, 0.18, 13, mod.Enabled, "card")

	-- Subtle active left accent bar
	local activeGlow = Instance.new("Frame")
	activeGlow.AnchorPoint = Vector2.new(0, 0.5)
	activeGlow.Position = UDim2.new(0, 0, 0, HEADER_H * 0.5)
	activeGlow.Size = UDim2.fromOffset(3, 30)
	activeGlow.BackgroundColor3 = th.Bright
	activeGlow.BackgroundTransparency = mod.Enabled and 0.15 or 1
	activeGlow.BorderSizePixel = 0
	activeGlow.ZIndex = 14
	activeGlow.Parent = card
	AddCorner(activeGlow, 99)

	local headerFrame = Instance.new("Frame")
	headerFrame.Size = UDim2.new(1, 0, 0, HEADER_H)
	headerFrame.BackgroundTransparency = 1
	headerFrame.ZIndex = 13
	headerFrame.Parent = card

	local cardHit = Instance.new("TextButton")
	cardHit.Size = UDim2.fromScale(1, 1)
	cardHit.BackgroundTransparency = 1
	cardHit.AutoButtonColor = false
	cardHit.Text = ""
	cardHit.ZIndex = 13
	cardHit.Parent = headerFrame

	local nameLbl = Instance.new("TextLabel")
	nameLbl.Position = UDim2.fromOffset(14, 11)
	nameLbl.Size = UDim2.new(1, -96, 0, 18)
	nameLbl.BackgroundTransparency = 1
	nameLbl.Font = Enum.Font.GothamBold
	nameLbl.TextSize = 13
	nameLbl.TextColor3 = Glass.TextPrimary
	nameLbl.TextXAlignment = Enum.TextXAlignment.Left
	nameLbl.TextTruncate = Enum.TextTruncate.AtEnd
	nameLbl.Text = mod.Name
	nameLbl.ZIndex = 14
	nameLbl.Parent = headerFrame

	local descLbl = Instance.new("TextLabel")
	descLbl.Position = UDim2.fromOffset(14, 31)
	descLbl.Size = UDim2.new(1, -92, 0, 34)
	descLbl.BackgroundTransparency = 1
	descLbl.Font = Enum.Font.Gotham
	descLbl.TextSize = 10
	descLbl.TextColor3 = Glass.TextSecondary
	descLbl.TextXAlignment = Enum.TextXAlignment.Left
	descLbl.TextYAlignment = Enum.TextYAlignment.Top
	descLbl.TextWrapped = true
	descLbl.TextTruncate = Enum.TextTruncate.AtEnd
	descLbl.Text = GetModuleDesc(mod)
	descLbl.ZIndex = 14
	descLbl.Parent = headerFrame

	local switchBg, switchGrad, switchStroke, knob
	if not mod.IsAction and not mod.HideToggle then
		switchBg = Instance.new("TextButton")
		switchBg.AnchorPoint = Vector2.new(1, 0)
		switchBg.Position = UDim2.new(1, hasSettings and -32 or -12, 0, 11)
		switchBg.Size = UDim2.fromOffset(38, 20)
		switchBg.BackgroundColor3 = mod.Enabled and th.Accent or Glass.SwitchOff
		switchBg.AutoButtonColor = false
		switchBg.Text = ""
		switchBg.ZIndex = 15
		switchBg.Parent = headerFrame
		AddCorner(switchBg, 99)

		switchGrad = Instance.new("UIGradient")
		switchGrad.Color = ColorSequence.new(th.Accent, th.Bright)
		switchGrad.Enabled = mod.Enabled
		switchGrad.Parent = switchBg

		switchStroke = Instance.new("UIStroke")
		switchStroke.Thickness = 1
		switchStroke.Color = mod.Enabled and th.Bright or Glass.Border
		switchStroke.Transparency = mod.Enabled and 0.35 or 0.78
		switchStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		switchStroke.Parent = switchBg

		knob = Instance.new("Frame")
		knob.Size = UDim2.fromOffset(16, 16)
		knob.Position = mod.Enabled and UDim2.fromOffset(20, 2) or UDim2.fromOffset(2, 2)
		knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		knob.BorderSizePixel = 0
		knob.ZIndex = 16
		knob.Parent = switchBg
		AddCorner(knob, 99)
	end

	local arrowBtn, chevron
	if hasSettings then
		arrowBtn = Instance.new("TextButton")
		arrowBtn.AnchorPoint = Vector2.new(1, 0)
		arrowBtn.Position = UDim2.new(1, -9, 0, 10)
		arrowBtn.Size = UDim2.fromOffset(20, 22)
		arrowBtn.BackgroundTransparency = 1
		arrowBtn.AutoButtonColor = false
		arrowBtn.Text = ""
		arrowBtn.ZIndex = 15
		arrowBtn.Parent = headerFrame
		chevron = CreateChevronIcon(arrowBtn, 16, isExpanded and th.Bright or Glass.TextMuted)
	end

	local bindBtn
	if not mod.IsAction and not mod.HideToggle then
		local bindText = mod.Keybind and mod.Keybind.Name or loc.None
		local bindSz = TextService:GetTextSize(bindText, 9, Enum.Font.GothamMedium, Vector2.new(120, 18))
		bindBtn = Instance.new("TextButton")
		bindBtn.AnchorPoint = Vector2.new(1, 1)
		bindBtn.Position = UDim2.new(1, -12, 1, -11)
		bindBtn.Size = UDim2.fromOffset(math.clamp(math.ceil(bindSz.X) + 16, 44, 76), 19)
		bindBtn.BackgroundColor3 = Glass.ControlBg
		bindBtn.BackgroundTransparency = 0.08
		bindBtn.AutoButtonColor = false
		bindBtn.Font = Enum.Font.GothamMedium
		bindBtn.TextSize = 9
		bindBtn.TextColor3 = Glass.TextSecondary
		bindBtn.TextTruncate = Enum.TextTruncate.AtEnd
		bindBtn.Text = bindText
		bindBtn.ZIndex = 15
		bindBtn.Parent = headerFrame
		AddCorner(bindBtn, 6)

		local bindSt = Instance.new("UIStroke")
		bindSt.Thickness = 1
		bindSt.Color = Glass.Border
		bindSt.Transparency = 0.72
		bindSt.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		bindSt.Parent = bindBtn

		Track(bindBtn.MouseButton1Click:Connect(function()
			local prevId = State.ListeningBindFor
			State.ListeningBindFor = (prevId == mod.Id) and nil or mod.Id
			if prevId and CardCache[prevId] and CardCache[prevId].BindBtn then
				local pm = Modules[prevId]
				CardCache[prevId].BindBtn.Text = (pm and pm.Keybind) and pm.Keybind.Name or L().None
				CardCache[prevId].BindBtn.TextColor3 = Glass.TextSecondary
			end
			if State.ListeningBindFor == mod.Id then
				bindBtn.Text = "..."
				bindBtn.TextColor3 = Theme().Bright
			else
				bindBtn.Text = mod.Keybind and mod.Keybind.Name or L().None
				bindBtn.TextColor3 = Glass.TextSecondary
			end
		end))
	end

	local themeUpdaters, langUpdaters, syncCallbacks = {}, {}, {}
	local currentBodyH = 0
	local settingsBody = nil
	local computeBodyH = nil

	local function SetExpanded(exp, instant)
		if not hasSettings then
			if exp then PushNotification(mod.Name, L().NoSettings, false) end
			return
		end
		isExpanded = exp
		State.ExpandedModules[mod.Id] = exp or nil

		if exp and not settingsBody then
			settingsBody = Instance.new("Frame")
			settingsBody.Position = UDim2.fromOffset(0, HEADER_H)
			settingsBody.Size = UDim2.new(1, 0, 0, 0)
			settingsBody.BackgroundTransparency = 1
			settingsBody.ClipsDescendants = true
			settingsBody.ZIndex = 14
			settingsBody.Parent = card

			computeBodyH = BuildInlineSettings(mod, settingsBody, themeUpdaters, langUpdaters, syncCallbacks, function(newBodyH)
				currentBodyH = newBodyH
				if isExpanded then
					TweenSlot("Card_" .. mod.Id, card, { Size = UDim2.new(1, 0, 0, HEADER_H + newBodyH) }, 0.22)
					TweenSlot("Body_" .. mod.Id, settingsBody, { Size = UDim2.new(1, 0, 0, newBodyH) }, 0.22)
				end
			end)
			currentBodyH = computeBodyH()
		end

		local targetH = exp and (HEADER_H + (computeBodyH and computeBodyH() or currentBodyH)) or HEADER_H
		local targetBodyH = exp and (computeBodyH and computeBodyH() or currentBodyH) or 0

		if instant then
			card.Size = UDim2.new(1, 0, 0, targetH)
			if settingsBody then settingsBody.Size = UDim2.new(1, 0, 0, targetBodyH) end
			if chevron then chevron.SetState(exp, exp and Theme().Bright or Glass.TextMuted, true) end
		else
			TweenSlot("Card_" .. mod.Id, card, { Size = UDim2.new(1, 0, 0, targetH) }, 0.26, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			if settingsBody then
				TweenSlot("Body_" .. mod.Id, settingsBody, { Size = UDim2.new(1, 0, 0, targetBodyH) }, 0.26, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
			end
			if chevron then chevron.SetState(exp, exp and Theme().Bright or Glass.TextMuted, false) end
		end
	end

	Track(card.MouseEnter:Connect(function()
		Tween(card, { BackgroundColor3 = Glass.CardHoverBg }, 0.14)
	end))
	Track(card.MouseLeave:Connect(function()
		Tween(card, { BackgroundColor3 = mod.Enabled and Glass.CardActiveBg or Glass.CardBg }, 0.14)
	end))

	Track(cardHit.MouseButton1Click:Connect(function()
		if mod.HideToggle then
			SetExpanded(not isExpanded, false)
		else
			ToggleModule(mod.Id)
		end
	end))
	Track(cardHit.MouseButton2Click:Connect(function()
		SetExpanded(not isExpanded, false)
	end))
	if switchBg then
		Track(switchBg.MouseButton1Click:Connect(function() ToggleModule(mod.Id) end))
		Track(switchBg.MouseButton2Click:Connect(function() SetExpanded(not isExpanded, false) end))
	end
	if arrowBtn then
		Track(arrowBtn.MouseButton1Click:Connect(function() SetExpanded(not isExpanded, false) end))
		Track(arrowBtn.MouseButton2Click:Connect(function() SetExpanded(not isExpanded, false) end))
	end

	local entry = {
		ModId = mod.Id,
		Card = card,
		Stroke = stroke,
		BorderEntry = borderEntry,
		ActiveGlow = activeGlow,
		DescLbl = descLbl,
		SwitchBg = switchBg,
		SwitchGrad = switchGrad,
		SwitchStroke = switchStroke,
		Knob = knob,
		BindBtn = bindBtn,
		ThemeUpdaters = themeUpdaters,
		LangUpdaters = langUpdaters,
		SyncCallbacks = syncCallbacks,
		SetExpanded = SetExpanded,
	}
	CardCache[mod.Id] = entry
	return entry
end

RenderCards = function()
	if State.Unloaded then return end

	for _, entry in pairs(CardCache) do
		entry.Card.Parent = CardPark
	end

	local oneCol = (GetSetting("LayoutMode", "Columns") == "1-Column")
	if oneCol then
		LeftCol.Size = UDim2.new(1, 0, 0, 0)
		RightCol.Visible = false
	else
		LeftCol.Size = UDim2.new(0.5, -6, 0, 0)
		RightCol.Visible = true
	end

	local query = string.lower(State.SearchQuery)
	local searching = (#query > 0)
	local list = {}

	for _, mod in ipairs(ModuleOrder) do
		if searching then
			local mName = string.lower(mod.Name)
			local mDescEn = string.lower(mod.Desc or "")
			local mDescRu = string.lower(mod.DescRu or "")
			if string.find(mName, query, 1, true) or string.find(mDescEn, query, 1, true) or string.find(mDescRu, query, 1, true) then
				table.insert(list, mod)
			end
		elseif mod.Category == State.ActiveCategory then
			table.insert(list, mod)
		end
	end

	local loc = L()
	CategoryHeaderLbl.Text = searching and loc.SearchHeader or (loc.Categories[State.ActiveCategory] or State.ActiveCategory)
	local n = #list
	local word
	if #loc.ModuleWord >= 3 then
		local m10, m100 = n % 10, n % 100
		if m10 == 1 and m100 ~= 11 then
			word = loc.ModuleWord[1]
		elseif m10 >= 2 and m10 <= 4 and (m100 < 12 or m100 > 14) then
			word = loc.ModuleWord[2]
		else
			word = loc.ModuleWord[3]
		end
	else
		word = (n == 1) and loc.ModuleWord[1] or loc.ModuleWord[2]
	end
	ModuleCountLbl.Text = string.format("%d %s  •  %s", n, word, loc.CountHint)
	CardsScroll.CanvasPosition = Vector2.zero

	for idx, mod in ipairs(list) do
		local entry = EnsureCard(mod)
		entry.Card.LayoutOrder = idx
		entry.Card.Parent = (oneCol or (idx % 2 == 1)) and LeftCol or RightCol
	end
end

local Categories = { "Combat", "Bot", "Visuals", "HUD", "Building", "Movement", "Misc", "Settings" }

local function SelectCategory(catName, instant)
	if State.Unloaded then return end
	State.ActiveCategory = catName
	State.SearchQuery = ""
	if SearchBox.Text ~= "" then SearchBox.Text = "" end

	local th = Theme()
	for idx, name in ipairs(Categories) do
		local nav = NavButtons[name]
		if nav then
			local active = (name == catName)
			if active then
				local targetY = (idx - 1) * 38
				if instant then
					NavActivePill.Position = UDim2.fromOffset(0, targetY)
				else
					TweenSlot("NavPill", NavActivePill, { Position = UDim2.fromOffset(0, targetY) }, 0.22, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
				end
			end
			nav.Icon.SetColor(active and th.Bright or Glass.TextSecondary, instant)
			if instant then
				nav.Label.TextColor3 = active and Glass.TextPrimary or Glass.TextSecondary
				nav.Dot.Visible = active
			else
				Tween(nav.Label, { TextColor3 = active and Glass.TextPrimary or Glass.TextSecondary }, 0.16)
				nav.Dot.Visible = active
			end
		end
	end

	RenderCards()
end

for idx, catName in ipairs(Categories) do
	local btn = Instance.new("TextButton")
	btn.LayoutOrder = idx
	btn.Size = UDim2.new(1, 0, 0, 34)
	btn.BackgroundTransparency = 1
	btn.AutoButtonColor = false
	btn.Text = ""
	btn.ZIndex = 13
	btn.Parent = NavListFrame
	AddCorner(btn, 10)

	local vecIcon = CreateVectorIcon(btn, catName, 14)

	local lbl = Instance.new("TextLabel")
	lbl.Position = UDim2.fromOffset(34, 0)
	lbl.Size = UDim2.new(1, -50, 1, 0)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamMedium
	lbl.TextSize = 12
	lbl.TextColor3 = Glass.TextSecondary
	lbl.TextXAlignment = Enum.TextXAlignment.Left
	lbl.TextTruncate = Enum.TextTruncate.AtEnd
	lbl.Text = L().Categories[catName] or catName
	lbl.ZIndex = 14
	lbl.Parent = btn

	local dot = Instance.new("Frame")
	dot.AnchorPoint = Vector2.new(1, 0.5)
	dot.Position = UDim2.new(1, -10, 0.5, 0)
	dot.Size = UDim2.fromOffset(5, 5)
	dot.BackgroundColor3 = Theme().Bright
	dot.BorderSizePixel = 0
	dot.Visible = false
	dot.ZIndex = 14
	dot.Parent = btn
	AddCorner(dot, 99)

	Track(btn.MouseEnter:Connect(function()
		if State.ActiveCategory ~= catName then Tween(lbl, { TextColor3 = Glass.TextPrimary }, 0.12) end
	end))
	Track(btn.MouseLeave:Connect(function()
		if State.ActiveCategory ~= catName then Tween(lbl, { TextColor3 = Glass.TextSecondary }, 0.12) end
	end))
	Track(btn.MouseButton1Click:Connect(function() SelectCategory(catName, false) end))

	NavButtons[catName] = { Button = btn, Icon = vecIcon, Label = lbl, Dot = dot }
end

Track(LangPill.MouseEnter:Connect(function() Tween(LangPill, { BackgroundColor3 = Glass.CardHoverBg }, 0.12) end))
Track(LangPill.MouseLeave:Connect(function() Tween(LangPill, { BackgroundColor3 = Glass.PillBg }, 0.12) end))
Track(LangPill.MouseButton1Click:Connect(function()
	State.Lang = (State.Lang == "RU") and "EN" or "RU"
	ApplyLanguage()
	ScheduleAutoSave()
end))

Track(ThemePill.MouseEnter:Connect(function() Tween(ThemePill, { BackgroundColor3 = Glass.CardHoverBg }, 0.12) end))
Track(ThemePill.MouseLeave:Connect(function() Tween(ThemePill, { BackgroundColor3 = Glass.PillBg }, 0.12) end))
Track(ThemePill.MouseButton1Click:Connect(function()
	State.ThemeIndex = (State.ThemeIndex % #Themes) + 1
	ApplyTheme()
	ScheduleAutoSave()
end))

Track(SearchBox.Focused:Connect(function()
	Tween(SearchStroke, { Color = Theme().Bright, Transparency = 0.22 }, 0.14)
	Tween(sgStroke, { Color = Theme().Bright }, 0.14)
	Tween(SearchHandle, { BackgroundColor3 = Theme().Bright }, 0.14)
end))
Track(SearchBox.FocusLost:Connect(function()
	Tween(SearchStroke, { Color = Glass.Border, Transparency = 0.68 }, 0.14)
	Tween(sgStroke, { Color = Glass.TextMuted }, 0.14)
	Tween(SearchHandle, { BackgroundColor3 = Glass.TextMuted }, 0.14)
end))
Track(SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
	State.SearchQuery = SearchBox.Text
	RenderCards()
end))

-- ==========================================
-- 8. TARGET DETECTION, HIT TRACKING, AIMASSIST & AUTOSHOT
-- ==========================================
local function IsTeammate(player)
	if LocalPlayer.Neutral or player.Neutral then return false end
	if not LocalPlayer.Team or not player.Team then return false end
	return LocalPlayer.Team == player.Team
end

local function HasActiveNeck(char, hum, head)
	local neck = head:FindFirstChild("Neck")
	local torso = char:FindFirstChild("Torso") or char:FindFirstChild("UpperTorso")
	if not neck and torso then neck = torso:FindFirstChild("Neck") end
	if neck then
		if neck:IsA("Motor6D") and not neck.Enabled then return false end
		if neck:IsA("JointInstance") then
			if not neck.Part0 or not neck.Part1 then return false end
			if not neck.Part0:IsDescendantOf(char) or not neck.Part1:IsDescendantOf(char) then return false end
		end
		return true
	end
	if hum.RequiresNeck then return false end
	return true
end

local function IsCharacterAlive(player, char)
	if not player or player == LocalPlayer or not player.Parent then return false end
	if not char or not char:IsDescendantOf(Workspace) then return false end
	if char:FindFirstChildOfClass("ForceField") then return false end
	if char:GetAttribute("Dead") or char:GetAttribute("IsDead") or char:GetAttribute("Ghost") then return false end

	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 or hum:GetState() == Enum.HumanoidStateType.Dead then return false end

	local head = char:FindFirstChild("Head")
	local root = char:FindFirstChild("HumanoidRootPart")
	if not head or not head:IsA("BasePart") or not root or not root:IsA("BasePart") then return false end

	local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso")
	if head.Transparency >= 0.95 and (not torso or not torso:IsA("BasePart") or torso.Transparency >= 0.95) then
		return false
	end

	if not HasActiveNeck(char, hum, head) then return false end
	return true
end

local function IsAllyBot(model)
	local p = model.Parent
	while p and p ~= Workspace do
		local ln = string.lower(p.Name)
		if ln == "ally" or ln == "friendly" or ln == "team" or ln == "teammates" then
			return true
		end
		if ln == "enemy" or ln == "enemies" then
			return false
		end
		p = p.Parent
	end
	return false
end

local function IsModelPotentialBot(model)
	if not model or not model:IsA("Model") then return false end
	if model == State.LocalChar then return false end
	if model:IsDescendantOf(BuildFolder) or model:IsDescendantOf(World3DFolder) then return false end
	if Camera and model:IsDescendantOf(Camera) then return false end
	if Players:GetPlayerFromCharacter(model) then return false end
	local lName = string.lower(model.Name)
	if string.find(lName, "viewmodel", 1, true) or string.find(lName, "firstperson", 1, true) then
		return false
	end
	if model:GetAttribute("_entity") == "HumanoidEntity" then return true end
	if model:FindFirstChildOfClass("Humanoid") then return true end
	return false
end

local function GetBotInfo(model, ignoreAlly)
	if not model or not model.Parent or not model:IsDescendantOf(Workspace) then return nil end
	if model == State.LocalChar or Players:GetPlayerFromCharacter(model) then return nil end
	if Camera and model:IsDescendantOf(Camera) then return nil end
	if ignoreAlly and IsAllyBot(model) then return nil end
	if model:FindFirstChildOfClass("ForceField") then return nil end
	if model:GetAttribute("Dead") or model:GetAttribute("IsDead") or model:GetAttribute("Ghost") then return nil end
	if model:GetAttribute("Alive") == false then return nil end

	local isEntityAttr = (model:GetAttribute("_entity") == "HumanoidEntity")
	local hum = model:FindFirstChildOfClass("Humanoid")
	if not isEntityAttr and not hum then return nil end

	local root = model:FindFirstChild("HumanoidRootPart") or model.PrimaryPart
	if not root or not root:IsA("BasePart") then return nil end
	local head = model:FindFirstChild("Head") or model:FindFirstChild("UpperTorso") or model:FindFirstChild("Torso") or root
	if not head or not head:IsA("BasePart") then return nil end

	local torso = model:FindFirstChild("UpperTorso") or model:FindFirstChild("Torso")
	if head ~= root and head.Transparency >= 0.95 and (not torso or not torso:IsA("BasePart") or torso.Transparency >= 0.95) then
		return nil
	end

	local hp, maxHp = 100, 100
	if hum then
		if hum.Health <= 0 or hum:GetState() == Enum.HumanoidStateType.Dead then return nil end
		hp = hum.Health
		maxHp = math.max(hum.MaxHealth, 1)
	else
		local attrHp = model:GetAttribute("Health") or model:GetAttribute("HP") or model:GetAttribute("health")
		local attrMax = model:GetAttribute("MaxHealth") or model:GetAttribute("MaxHP") or model:GetAttribute("maxHealth")
		if type(attrHp) == "number" then
			if attrHp <= 0 then return nil end
			hp = attrHp
			maxHp = (type(attrMax) == "number" and attrMax > 0) and attrMax or math.max(attrHp, 100)
		end
	end

	return root, head, hum, hp, maxHp
end

local function CleanupESP(entityKey)
	local d = State.ESPObjects[entityKey]
	if d then
		if d.Highlight then d.Highlight:Destroy() end
		if d.Tracer then d.Tracer:Destroy() end
		if d.Tag then d.Tag:Destroy() end
		if d.BoxFill then d.BoxFill:Destroy() end
		if d.HPBg then d.HPBg:Destroy() end
		if d.Bones then for _, line in ipairs(d.Bones) do line:Destroy() end end
		if d.Joints then for _, dot in ipairs(d.Joints) do dot:Destroy() end end
		if d.BoxEdges then for _, edge in ipairs(d.BoxEdges) do edge:Destroy() end end
		if d.Corners then for _, seg in ipairs(d.Corners) do seg:Destroy() end end
		State.ESPObjects[entityKey] = nil
	end
end

local function RegisterPotentialBot(desc)
	if State.Unloaded or not desc then return end
	if desc:IsA("Model") then
		if IsModelPotentialBot(desc) or (desc.Parent and (desc.Parent.Name == "HighlightHolder" or desc.Parent.Name == "Entities")) then
			State.BotCache[desc] = true
		end
	elseif (desc:IsA("Humanoid") or desc.Name == "HumanoidRootPart") and desc.Parent and desc.Parent:IsA("Model") then
		if IsModelPotentialBot(desc.Parent) then
			State.BotCache[desc.Parent] = true
		end
	end
end

for _, desc in ipairs(Workspace:GetDescendants()) do
	if desc:IsA("Model") and IsModelPotentialBot(desc) then
		State.BotCache[desc] = true
	end
end
Track(Workspace.DescendantAdded:Connect(RegisterPotentialBot))
Track(Workspace.DescendantRemoving:Connect(function(desc)
	if State.BotCache[desc] then
		State.BotCache[desc] = nil
		State.TargetVelCache[desc] = nil
		if State.LockedBot == desc then State.LockedBot = nil end
		CleanupESP(desc)
	end
end))

local function CleanupRadar(player)
	local b = State.RadarBlips[player]
	if b then b:Destroy(); State.RadarBlips[player] = nil end
end

local function ClearLockedIfPlayer(player, dropVelCache)
	if State.LockedTarget == player then
		State.LockedTarget = nil
		State.LockedAimPos = nil
		State.LockedTargetPart = nil
		State.AimSmoothedLook = nil
		State.AimLastTarget = nil
	end
	if dropVelCache then
		State.TargetVelCache[player] = nil
	end
end

local function CleanupPlayerData(player)
	local pData = State.PlayerData[player]
	if pData then
		DisconnectList(pData.CharConns)
		DisconnectList(pData.PlayerConns)
		State.PlayerData[player] = nil
	end
	ClearLockedIfPlayer(player, true)
	CleanupESP(player)
	CleanupRadar(player)
end

local function WatchCharacter(player, char)
	if State.Unloaded or not char then return end
	local pData = State.PlayerData[player]
	if not pData then return end
	DisconnectList(pData.CharConns)

	local hum = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 5)
	if State.Unloaded or not char.Parent or not hum then return end
	State.LastHealthMap[hum] = hum.Health

	table.insert(pData.CharConns, hum.Died:Connect(function()
		ClearLockedIfPlayer(player, true)
		CleanupESP(player)
		CleanupRadar(player)
	end))
	table.insert(pData.CharConns, hum.HealthChanged:Connect(function(hp)
		local prevHp = State.LastHealthMap[hum] or hp
		State.LastHealthMap[hum] = hp
		local dmg = prevHp - hp

		if dmg > 0.5 and Modules.HitMarkers.Enabled and not State.MenuOpen then
			local root = char:FindFirstChild("HumanoidRootPart")
			local dist = (State.LocalRoot and root) and (State.LocalRoot.Position - root.Position).Magnitude or 9999
			local nearTarget = (player == State.LockedTarget)
			if not nearTarget and Camera and root then
				local sp, on = Camera:WorldToViewportPoint(root.Position)
				if on and sp.Z > 0 and (Vector2.new(sp.X, sp.Y) - State.AimCenter2D).Magnitude <= 120 then
					nearTarget = true
				end
			end
			if nearTarget and dist <= (GetSetting("HitMarkers", "MaxDist") or 450) then
				if GetSetting("HitMarkers", "CrossFlash") then
					State.HitFlashAlpha = 1
					State.CrosshairSpread = math.min(State.CrosshairSpread + 7, 14)
				end
				if GetSetting("HitMarkers", "DamagePopup") then
					local head = char:FindFirstChild("Head") or root
					if head then SpawnDamagePopup(head, dmg) end
				end
			end
		end

		if hp <= 0 then
			ClearLockedIfPlayer(player, true)
			CleanupESP(player)
			CleanupRadar(player)
		end
	end))
end

local function WatchPlayer(player)
	if State.Unloaded then return end
	CleanupPlayerData(player)
	local pData = { PlayerConns = {}, CharConns = {} }
	State.PlayerData[player] = pData

	if player.Character then task.spawn(WatchCharacter, player, player.Character) end
	table.insert(pData.PlayerConns, player.CharacterAdded:Connect(function(c)
		State.TargetVelCache[player] = nil
		CleanupESP(player)
		CleanupRadar(player)
		WatchCharacter(player, c)
	end))
	table.insert(pData.PlayerConns, player.CharacterRemoving:Connect(function()
		ClearLockedIfPlayer(player, true)
		DisconnectList(pData.CharConns)
		CleanupESP(player)
		CleanupRadar(player)
	end))
end

for _, p in ipairs(Players:GetPlayers()) do
	if p ~= LocalPlayer then WatchPlayer(p) end
end
Track(Players.PlayerAdded:Connect(function(p)
	if p ~= LocalPlayer then WatchPlayer(p) end
end))
Track(Players.PlayerRemoving:Connect(function(p)
	if p == LocalPlayer then
		if not State.Unloaded and GetSetting("ConfigManager", "AutoSave") then
			SaveConfig(true)
		end
		return
	end
	CleanupPlayerData(p)
end))
Track(LocalPlayer.AncestryChanged:Connect(function(_, parent)
	if not parent and not State.Unloaded and GetSetting("ConfigManager", "AutoSave") then
		SaveConfig(true)
	end
end))

local localJumpConn = nil
local function BindLocalCharacter(char)
	if State.Unloaded then return end
	if localJumpConn and localJumpConn.Connected then localJumpConn:Disconnect(); localJumpConn = nil end
	RestoreAutoRotate()
	State.LocalChar = char
	State.LocalHum = nil
	State.LocalRoot = nil
	State.ScaffoldLockY = nil
	State.SpinJitterTimer = 0
	CleanupFlyConstraints()
	CleanupTrail()
	table.clear(State.NoClipSavedCollide)

	if not char then return end
	local hum = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 5)
	local root = char:FindFirstChild("HumanoidRootPart") or char:WaitForChild("HumanoidRootPart", 5)
	if State.Unloaded or char ~= LocalPlayer.Character then return end
	State.LocalHum = hum
	State.LocalRoot = root

	if hum then
		if Modules.Speed.Enabled then
			State.SavedWalkSpeed = hum.WalkSpeed
			hum.WalkSpeed = GetSetting("Speed", "WalkSpeed") or 42
		end
		if Modules.SpinBot.Enabled then
			State.SavedAutoRotate = hum.AutoRotate
			hum.AutoRotate = false
			if root then
				State.SpinNormalYaw = GetHorizontalYaw(root.CFrame.LookVector) or 0
				State.SpinAngle = State.SpinNormalYaw
				State.SpinAppliedYaw = State.SpinNormalYaw
			end
		end
		localJumpConn = hum.StateChanged:Connect(function(_, newState)
			if State.Unloaded then return end
			if (newState == Enum.HumanoidStateType.Jumping or newState == Enum.HumanoidStateType.Landed) and State.LocalRoot then
				SpawnJumpCircle(Vector3.new(State.LocalRoot.Position.X, State.LocalRoot.Position.Y - (hum.HipHeight + 0.9), State.LocalRoot.Position.Z))
			end
		end)
	end
end

if LocalPlayer.Character then task.spawn(BindLocalCharacter, LocalPlayer.Character) end
Track(LocalPlayer.CharacterAdded:Connect(BindLocalCharacter))
Track(LocalPlayer.CharacterRemoving:Connect(function()
	if localJumpConn and localJumpConn.Connected then localJumpConn:Disconnect(); localJumpConn = nil end
	RestoreAutoRotate()
	State.LocalChar = nil
	State.LocalHum = nil
	State.LocalRoot = nil
	CleanupFlyConstraints()
	CleanupTrail()
end))

local losRaycastParams = RaycastParams.new()
losRaycastParams.FilterType = Enum.RaycastFilterType.Exclude
local losIgnoreList = {}

local triggerRaycastParams = RaycastParams.new()
triggerRaycastParams.FilterType = Enum.RaycastFilterType.Exclude
local triggerExclude = { nil, World3DFolder }

local reachRaycastParams = RaycastParams.new()
reachRaycastParams.FilterType = Enum.RaycastFilterType.Exclude
local reachExclude = { nil, World3DFolder }

local clickTPRaycastParams = RaycastParams.new()
clickTPRaycastParams.FilterType = Enum.RaycastFilterType.Exclude
local clickTPExclude = { nil, World3DFolder }

local function HasLineOfSight(part, char, requireWallCheck)
	if not requireWallCheck then return true end
	if not Camera then return false end
	local origin = Camera.CFrame.Position
	table.clear(losIgnoreList)
	if State.LocalChar then table.insert(losIgnoreList, State.LocalChar) end
	table.insert(losIgnoreList, World3DFolder)

	for _ = 1, 5 do
		losRaycastParams.FilterDescendantsInstances = losIgnoreList
		local hit = Workspace:Raycast(origin, part.Position - origin, losRaycastParams)
		if not hit then return true end
		if hit.Instance:IsDescendantOf(char) then return true end
		local hitModel = hit.Instance:FindFirstAncestorOfClass("Model")
		if hitModel and (hitModel:GetAttribute("_entity") == "HumanoidEntity" or hitModel:FindFirstChildOfClass("Humanoid")) and (hit.Position - part.Position).Magnitude <= 4.5 then
			return true
		end
		if not hit.Instance.CanCollide or hit.Instance.Transparency >= 0.8 then
			table.insert(losIgnoreList, hit.Instance)
		else
			return false
		end
	end
	return false
end

local function FireWeapon(cooldown)
	local now = os.clock()
	if now - State.LastShot < (cooldown or 0.06) then return end
	State.LastShot = now

	if Modules.SpinBot.Enabled and GetSetting("SpinBot", "PauseOnFire") and State.LocalRoot and State.LocalRoot.Parent and not IsSpinUnsafe(State.LocalHum) then
		local camYaw = Camera and GetHorizontalYaw(Camera.CFrame.LookVector) or nil
		local alignYaw = camYaw or State.SpinNormalYaw
		State.SpinNormalYaw = alignYaw
		ApplyRootYaw(State.LocalRoot, alignYaw)
	end

	local char = State.LocalChar
	local tool = char and char:FindFirstChildOfClass("Tool")
	if tool then
		pcall(function() tool:Activate() end)
	end

	if typeof(mouse1click) == "function" then
		pcall(mouse1click)
	elseif not tool then
		pcall(function()
			local vim = game:GetService("VirtualInputManager")
			if Camera then
				local vp = Camera.ViewportSize
				vim:SendMouseButtonEvent(vp.X * 0.5, vp.Y * 0.5, 0, true, game, 1)
				task.defer(function()
					if not State.Unloaded then
						vim:SendMouseButtonEvent(vp.X * 0.5, vp.Y * 0.5, 0, false, game, 1)
					end
				end)
			end
		end)
	end
	State.CrosshairSpread = math.min(State.CrosshairSpread + 5, 14)
end

local function GetAimOrigin2D(vp)
	local mode = GetSetting("AimAssist", "AimOrigin") or "Auto"
	if mode == "Center" then
		return Vector2.new(vp.X * 0.5, vp.Y * 0.5)
	elseif mode == "Mouse" then
		return UserInputService:GetMouseLocation()
	end
	if UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter then
		return Vector2.new(vp.X * 0.5, vp.Y * 0.5)
	end
	return UserInputService:GetMouseLocation()
end

local function IsTriggerActive(trig)
	if trig == "HoldRMB" then
		return UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
	elseif trig == "HoldLMB" then
		return UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
	end
	return true
end

local function ResolveTargetPart(char, center2D, boneMode)
	boneMode = boneMode or GetSetting("AimAssist", "TargetPart") or "Head"
	local head = char:FindFirstChild("Head")
	local torso = char:FindFirstChild("UpperTorso") or char:FindFirstChild("Torso") or char:FindFirstChild("HumanoidRootPart") or char.PrimaryPart

	if boneMode == "UpperTorso" then
		return torso or head
	elseif boneMode == "Nearest" and head and torso and Camera then
		local sh, onH = Camera:WorldToViewportPoint(head.Position)
		local st, onT = Camera:WorldToViewportPoint(torso.Position)
		if onH and sh.Z > 0 and onT and st.Z > 0 then
			local dh = (Vector2.new(sh.X, sh.Y) - center2D).Magnitude
			local dt = (Vector2.new(st.X, st.Y) - center2D).Magnitude
			return (dt < dh) and torso or head
		elseif onT and st.Z > 0 then
			return torso
		end
		return head or torso
	end
	return head or torso
end

local function UpdateTargetMotion(player, char, aimPart, now)
	local refPart = (char and char:FindFirstChild("HumanoidRootPart")) or aimPart
	if not refPart or not refPart:IsA("BasePart") then
		State.TargetVelCache[player] = nil
		return Vector3.zero, now, Vector3.zero
	end

	local curPos = refPart.Position
	local rawVel = refPart.AssemblyLinearVelocity or Vector3.zero
	if rawVel.Magnitude < 0.2 and aimPart and aimPart:IsA("BasePart") and aimPart ~= refPart then
		local av = aimPart.AssemblyLinearVelocity
		if av and av.Magnitude > rawVel.Magnitude then
			rawVel = av
		end
	end

	local rec = State.TargetVelCache[player]
	if not rec or rec.Char ~= char then
		State.TargetVelCache[player] = {
			Char = char,
			LastPos = curPos,
			LastMoveTime = now,
			SnapshotTime = now,
			DeltaVel = rawVel,
			Velocity = rawVel,
		}
		return rawVel, now, rawVel
	end

	local delta = curPos - rec.LastPos
	local distMoved = delta.Magnitude
	if distMoved > 14 then
		rec.LastPos = curPos
		rec.LastMoveTime = now
		rec.SnapshotTime = now
		rec.DeltaVel = rawVel
		rec.Velocity = rawVel
	elseif distMoved >= 0.002 then
		local moveDt = math.max(now - rec.LastMoveTime, 0.008)
		local instVel = delta / moveDt
		if instVel.Magnitude > 180 then
			rec.DeltaVel = rawVel
			rec.Velocity = rawVel
		else
			local alpha = math.clamp(moveDt * 18, 0.14, 0.55)
			rec.DeltaVel = rec.DeltaVel:Lerp(instVel, alpha)
			if rawVel.Magnitude < 1.5 and rec.DeltaVel.Magnitude >= 1.5 then
				rec.Velocity = rec.DeltaVel
			else
				rec.Velocity = rec.DeltaVel:Lerp(rawVel, 0.30)
			end
		end
		rec.LastPos = curPos
		rec.LastMoveTime = now
		rec.SnapshotTime = now
	else
		local staleDt = now - rec.LastMoveTime
		if staleDt > 0.11 then
			local decay = math.clamp((staleDt - 0.11) * 14, 0.18, 0.85)
			rec.DeltaVel = rec.DeltaVel:Lerp(rawVel, decay)
			rec.Velocity = rec.DeltaVel:Lerp(rawVel, 0.45)
		end
	end

	return rec.Velocity, rec.SnapshotTime, rawVel
end

local function ComputePredictedAimPos(entityKey, char, aimPart, pred, pingSync, now)
	local synVel, snapTime, rawVel = UpdateTargetMotion(entityKey, char, aimPart, now)
	local pingLead = pingSync and math.clamp((State.PingSec or 0) * 0.5, 0, 0.22) or 0
	local snapLead = 0
	if pingSync and snapTime then
		local gap = now - snapTime
		if rawVel.Magnitude < 1.5 and synVel.Magnitude >= 1.5 and gap > 0.004 and gap <= 0.06 then
			snapLead = gap
		end
	end
	return aimPart.Position + synVel * ((pred or 0) + pingLead + snapLead)
end

local function EvaluateTarget(player, center2D, maxFov, now)
	if GetSetting("AimAssist", "TeamCheck") and IsTeammate(player) then return nil end
	local char = player.Character
	if not IsCharacterAlive(player, char) then return nil end
	local aimPart = ResolveTargetPart(char, center2D, GetSetting("AimAssist", "TargetPart") or "Head")
	if not aimPart or not aimPart:IsA("BasePart") then return nil end

	local aimPos = ComputePredictedAimPos(player, char, aimPart, GetSetting("AimAssist", "Prediction"), GetSetting("AimAssist", "PingSync"), now)
	if (aimPos - Camera.CFrame.Position).Magnitude > (GetSetting("AimAssist", "MaxDist") or 500) then return nil end

	local sp, onScreen = Camera:WorldToViewportPoint(aimPos)
	if not onScreen or sp.Z <= 0 then return nil end

	local screenPt = Vector2.new(sp.X, sp.Y)
	local d2D = (screenPt - center2D).Magnitude
	if d2D > maxFov then return nil end
	if not HasLineOfSight(aimPart, char, GetSetting("AimAssist", "WallCheck")) then return nil end
	return aimPos, d2D, screenPt, aimPart
end

local function AcquireTarget(center2D, now)
	local fov = GetSetting("AimAssist", "FOV") or 180
	local sticky = GetSetting("AimAssist", "StickyLock")
	local prevLocked = State.LockedTarget
	if sticky and prevLocked then
		local pos, _, sp, part = EvaluateTarget(prevLocked, center2D, fov * 1.45, now)
		if pos then return pos, prevLocked, sp, part end
		State.LockedTarget = nil
	end
	local bestPos, bestPlr, bestScreen, bestPart, shortest = nil, nil, nil, nil, fov
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LocalPlayer and not (sticky and p == prevLocked) then
			local pos, d2D, sp, part = EvaluateTarget(p, center2D, shortest, now)
			if pos and d2D < shortest then
				shortest, bestPos, bestPlr, bestScreen, bestPart = d2D, pos, p, sp, part
			end
		end
	end
	State.LockedTarget = bestPlr
	return bestPos, bestPlr, bestScreen, bestPart
end

local function EvaluateBotFOV(model, center2D, maxFov, maxDist, pred, wallCheck, ignoreAlly, boneMode, now)
	local bRoot = GetBotInfo(model, ignoreAlly)
	if not bRoot then return nil end
	local aimPart = ResolveTargetPart(model, center2D, boneMode)
	if not aimPart or not aimPart:IsA("BasePart") then return nil end

	local aimPos = ComputePredictedAimPos(model, model, aimPart, pred, true, now)
	if (aimPos - Camera.CFrame.Position).Magnitude > maxDist then return nil end

	local sp, onScreen = Camera:WorldToViewportPoint(aimPos)
	if not onScreen or sp.Z <= 0 then return nil end

	local screenPt = Vector2.new(sp.X, sp.Y)
	local d2D = (screenPt - center2D).Magnitude
	if d2D > maxFov then return nil end
	if not HasLineOfSight(aimPart, model, wallCheck) then return nil end
	return aimPos, d2D, screenPt, aimPart
end

local function AcquireBotFOVTarget(center2D, now)
	local fov = GetSetting("BotAim", "FOV") or 240
	local maxDist = GetSetting("BotAim", "MaxDist") or 600
	local pred = GetSetting("BotAim", "Prediction") or 0
	local wallCheck = GetSetting("BotAim", "WallCheck")
	local ignoreAlly = GetSetting("BotAim", "IgnoreAlly")
	local boneMode = GetSetting("BotAim", "TargetPart") or "Head"

	local prevLocked = State.LockedBot
	if prevLocked and State.BotCache[prevLocked] then
		local pos, _, sp, part = EvaluateBotFOV(prevLocked, center2D, fov * 1.4, maxDist, pred, wallCheck, ignoreAlly, boneMode, now)
		if pos then return pos, prevLocked, sp, part end
	end

	local bestPos, bestBot, bestScreen, bestPart, shortest = nil, nil, nil, nil, fov
	for model in pairs(State.BotCache) do
		local pos, d2D, sp, part = EvaluateBotFOV(model, center2D, shortest, maxDist, pred, wallCheck, ignoreAlly, boneMode, now)
		if pos and d2D < shortest then
			shortest, bestPos, bestBot, bestScreen, bestPart = d2D, pos, model, sp, part
		end
	end
	State.LockedBot = bestBot
	return bestPos, bestBot, bestScreen, bestPart
end

local function AcquireBotKillTarget(center2D, now)
	local maxRange = GetSetting("BotKill", "MaxRange") or 500
	local wallCheck = GetSetting("BotKill", "WallCheck")
	local ignoreAlly = GetSetting("BotKill", "IgnoreAlly")
	local boneMode = GetSetting("BotKill", "TargetPart") or "Head"
	local refPos = (State.LocalRoot and State.LocalRoot.Position) or Camera.CFrame.Position

	local bestPos, bestBot, bestScreen, bestPart, shortest = nil, nil, nil, nil, maxRange
	for model in pairs(State.BotCache) do
		local bRoot = GetBotInfo(model, ignoreAlly)
		if bRoot then
			local aimPart = ResolveTargetPart(model, center2D, boneMode)
			if aimPart and aimPart:IsA("BasePart") then
				local dist3D = (aimPart.Position - refPos).Magnitude
				if dist3D <= shortest and HasLineOfSight(aimPart, model, wallCheck) then
					local aimPos = ComputePredictedAimPos(model, model, aimPart, 0.03, true, now)
					local sp = Camera:WorldToViewportPoint(aimPos)
					shortest = dist3D
					bestPos = aimPos
					bestBot = model
					bestScreen = (sp.Z > 0) and Vector2.new(sp.X, sp.Y) or nil
					bestPart = aimPart
				end
			end
		end
	end
	State.LockedBot = bestBot
	return bestPos, bestBot, bestScreen, bestPart
end

RunService:BindToRenderStep("HunterDLS_Aim", Enum.RenderPriority.Last.Value + 10, function(dt)
	if State.Unloaded then return end
	if not Camera or not Camera.Parent then Camera = Workspace.CurrentCamera end
	if not Camera then return end

	local now = os.clock()
	local vp = Camera.ViewportSize
	local aimOrigin2D = GetAimOrigin2D(vp)
	State.AimCenter2D = aimOrigin2D
	if FOVCircle.Visible then
		FOVCircle.Position = UDim2.fromOffset(aimOrigin2D.X, aimOrigin2D.Y)
	end

	local lockedAimPos, lockedScreenPt = nil, nil
	local playerAimed = false

	if Modules.AimAssist.Enabled and not State.MenuOpen and IsTriggerActive(GetSetting("AimAssist", "Trigger") or "Always") then
		local aimPos, targetPlr, screenPt, aimPart = AcquireTarget(aimOrigin2D, now)
		if aimPos and targetPlr then
			playerAimed = true
			lockedAimPos = aimPos
			lockedScreenPt = screenPt
			State.LockedAimPos = aimPos
			State.LockedTargetPart = aimPart
			local camPos = Camera.CFrame.Position
			local goalLook = (aimPos - camPos).Unit
			local smooth = GetSetting("AimAssist", "Smoothness") or 1

			if not State.AimSmoothedLook or State.AimLastTarget ~= targetPlr then
				State.AimSmoothedLook = Camera.CFrame.LookVector
				State.AimLastTarget = targetPlr
			end

			if smooth <= 1 then
				State.AimSmoothedLook = goalLook
			else
				local alpha = math.clamp(1 - math.exp(-(dt or 0.016) * (28 / smooth)), 0.04, 1)
				State.AimSmoothedLook = State.AimSmoothedLook:Lerp(goalLook, alpha).Unit
			end
			Camera.CFrame = CFrame.lookAt(camPos, camPos + State.AimSmoothedLook)
		else
			State.LockedTarget = nil
		end
	else
		State.LockedTarget = nil
	end

	local botAimed = false
	if not playerAimed and not State.MenuOpen then
		local botPos, botModel, botScreen, botPart, smoothVal, shouldFire, fireDelay = nil, nil, nil, nil, 1, false, 0.08
		if Modules.BotKill.Enabled then
			botPos, botModel, botScreen, botPart = AcquireBotKillTarget(aimOrigin2D, now)
			smoothVal = GetSetting("BotKill", "Smoothness") or 1
			shouldFire = true
			fireDelay = GetSetting("BotKill", "FireDelay") or 0.08
		elseif Modules.BotAim.Enabled and IsTriggerActive(GetSetting("BotAim", "Trigger") or "Always") then
			botPos, botModel, botScreen, botPart = AcquireBotFOVTarget(aimOrigin2D, now)
			smoothVal = GetSetting("BotAim", "Smoothness") or 2
			shouldFire = GetSetting("BotAim", "AutoFire")
			fireDelay = 0.08
		else
			State.LockedBot = nil
		end

		if botPos and botModel then
			botAimed = true
			State.LockedAimPos = botPos
			State.LockedTargetPart = botPart
			local camPos = Camera.CFrame.Position
			local goalLook = (botPos - camPos).Unit

			if not State.AimSmoothedLook or State.AimLastTarget ~= botModel then
				State.AimSmoothedLook = Camera.CFrame.LookVector
				State.AimLastTarget = botModel
			end

			if smoothVal <= 1 then
				State.AimSmoothedLook = goalLook
			else
				local alpha = math.clamp(1 - math.exp(-(dt or 0.016) * (28 / smoothVal)), 0.05, 1)
				State.AimSmoothedLook = State.AimSmoothedLook:Lerp(goalLook, alpha).Unit
			end
			Camera.CFrame = CFrame.lookAt(camPos, camPos + State.AimSmoothedLook)

			if shouldFire and not UserInputService:GetFocusedTextBox() then
				local alignDist = botScreen and (botScreen - aimOrigin2D).Magnitude or math.huge
				if smoothVal <= 1 or (botScreen and alignDist <= 34) then
					FireWeapon(fireDelay)
				end
			end
		else
			State.LockedBot = nil
		end
	end

	if not playerAimed and not botAimed then
		State.LockedAimPos = nil
		State.LockedTargetPart = nil
		State.AimSmoothedLook = nil
		State.AimLastTarget = nil
	end

	if Modules.AutoShot.Enabled and not State.MenuOpen and not UserInputService:GetFocusedTextBox() then
		local fireDelay = GetSetting("AutoShot", "FireDelay") or 0.08
		if GetSetting("AutoShot", "RequireAim") then
			if Modules.AimAssist.Enabled and State.LockedTarget and lockedAimPos and lockedScreenPt then
				local tol = GetSetting("AutoShot", "Tolerance") or 26
				local distFromCenter = (lockedScreenPt - aimOrigin2D).Magnitude
				if (not GetSetting("AutoShot", "OnCrosshair")) or distFromCenter <= tol then
					FireWeapon(fireDelay)
				end
			end
		else
			local ray = Camera:ViewportPointToRay(aimOrigin2D.X, aimOrigin2D.Y)
			triggerExclude[1] = State.LocalChar
			triggerExclude[2] = World3DFolder
			triggerRaycastParams.FilterDescendantsInstances = triggerExclude
			local hit = Workspace:Raycast(ray.Origin, ray.Direction * (GetSetting("AutoShot", "MaxDist") or 450), triggerRaycastParams)
			if hit and hit.Instance then
				local model = hit.Instance:FindFirstAncestorOfClass("Model")
				local plr = model and Players:GetPlayerFromCharacter(model)
				if plr and IsCharacterAlive(plr, model) and not (GetSetting("AutoShot", "TeamCheck") and IsTeammate(plr)) then
					FireWeapon(fireDelay)
				end
			end
		end
	end

	if Modules.TriggerBot.Enabled and not State.MenuOpen and not UserInputService:GetFocusedTextBox() then
		local ray = Camera:ViewportPointToRay(aimOrigin2D.X, aimOrigin2D.Y)
		triggerExclude[1] = State.LocalChar
		triggerExclude[2] = World3DFolder
		triggerRaycastParams.FilterDescendantsInstances = triggerExclude
		local hit = Workspace:Raycast(ray.Origin, ray.Direction * (GetSetting("TriggerBot", "MaxDist") or 350), triggerRaycastParams)
		if hit and hit.Instance then
			local model = hit.Instance:FindFirstAncestorOfClass("Model")
			local plr = model and Players:GetPlayerFromCharacter(model)
			if plr and IsCharacterAlive(plr, model) and not (GetSetting("TriggerBot", "TeamCheck") and IsTeammate(plr)) then
				FireWeapon(0.06)
			end
		end
	end
end)

-- ==========================================
-- 9. UPGRADED LIQUID GLASS ESP
-- ==========================================
local R15_BONES = {
	{ "Head", "UpperTorso" }, { "UpperTorso", "LowerTorso" },
	{ "UpperTorso", "LeftUpperArm" }, { "LeftUpperArm", "LeftLowerArm" }, { "LeftLowerArm", "LeftHand" },
	{ "UpperTorso", "RightUpperArm" }, { "RightUpperArm", "RightLowerArm" }, { "RightLowerArm", "RightHand" },
	{ "LowerTorso", "LeftUpperLeg" }, { "LeftUpperLeg", "LeftLowerLeg" }, { "LeftLowerLeg", "LeftFoot" },
	{ "LowerTorso", "RightUpperLeg" }, { "RightUpperLeg", "RightLowerLeg" }, { "RightLowerLeg", "RightFoot" },
}
local R6_BONES = {
	{ "Head", "Torso" }, { "Torso", "Left Arm" }, { "Torso", "Right Arm" },
	{ "Torso", "Left Leg" }, { "Torso", "Right Leg" },
}
local BOX_EDGES = {
	{ 1, 2 }, { 2, 3 }, { 3, 4 }, { 4, 1 },
	{ 5, 6 }, { 6, 7 }, { 7, 8 }, { 8, 5 },
	{ 1, 5 }, { 2, 6 }, { 3, 7 }, { 4, 8 },
}
local BOX_CORNER_OFFSETS = {
	Vector3.new(-1.75, 2.75, -1.35), Vector3.new(1.75, 2.75, -1.35), Vector3.new(1.75, 2.75, 1.35), Vector3.new(-1.75, 2.75, 1.35),
	Vector3.new(-1.75, -2.85, -1.35), Vector3.new(1.75, -2.85, -1.35), Vector3.new(1.75, -2.85, 1.35), Vector3.new(-1.75, -2.85, 1.35),
}

local function Draw2DLine(lineFrame, p1, p2, color, thickness)
	local mid = (p1 + p2) * 0.5
	local delta = p2 - p1
	lineFrame.Visible = true
	lineFrame.BackgroundColor3 = color
	lineFrame.Position = UDim2.fromOffset(mid.X, mid.Y)
	lineFrame.Size = UDim2.fromOffset(delta.Magnitude, thickness or 1.5)
	lineFrame.Rotation = math.deg(math.atan2(delta.Y, delta.X))
end

local function HideESPData(data)
	if not data then return end
	if data.Highlight then data.Highlight.Enabled = false end
	if data.Tracer then data.Tracer.Visible = false end
	if data.Tag then data.Tag.Enabled = false end
	if data.BoxFill then data.BoxFill.Visible = false end
	if data.HPBg then data.HPBg.Visible = false end
	if data.Bones then for i = 1, #data.Bones do data.Bones[i].Visible = false end end
	if data.Joints then for i = 1, #data.Joints do data.Joints[i].Visible = false end end
	if data.BoxEdges then for i = 1, #data.BoxEdges do data.BoxEdges[i].Visible = false end end
	if data.Corners then for i = 1, #data.Corners do data.Corners[i].Visible = false end end
end

local function RenderEntityESP(entityKey, char, root, head, hpPct, hpColor, displayName, dist, col, espCfg, tracerCfg)
	if not espCfg.Active and not tracerCfg.Active then
		HideESPData(State.ESPObjects[entityKey])
		return
	end

	local data = State.ESPObjects[entityKey]
	if not data or data.Character ~= char then
		CleanupESP(entityKey)
		data = { Character = char, Bones = {}, Joints = {}, BoxEdges = {}, Corners = {}, ProjectedCorners = {} }
		State.ESPObjects[entityKey] = data
	end

	if espCfg.Active and espCfg.Chams then
		if not data.Highlight or not data.Highlight.Parent then
			local hl = Instance.new("Highlight")
			hl.Name = "HunterDLS_Highlight"
			hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
			hl.FillTransparency = 0.72
			hl.OutlineTransparency = 0.14
			hl.Parent = char
			data.Highlight = hl
		end
		data.Highlight.FillColor = col
		data.Highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
		data.Highlight.Enabled = true
	elseif data.Highlight then
		data.Highlight.Enabled = false
	end

	local boxStyle = espCfg.BoxStyle or "Corner"
	local minX, minY, maxX, maxY = math.huge, math.huge, -math.huge, -math.huge
	local anyCornerOn = false
	local allInFront = true

	if espCfg.Active and (boxStyle ~= "Off" or espCfg.HealthBar) then
		local cf = root.CFrame
		for i = 1, 8 do
			local sp, on = Camera:WorldToViewportPoint(cf:PointToWorldSpace(BOX_CORNER_OFFSETS[i]))
			if sp.Z > 0 then
				data.ProjectedCorners[i] = Vector2.new(sp.X, sp.Y)
				if on then anyCornerOn = true end
				minX = math.min(minX, sp.X)
				minY = math.min(minY, sp.Y)
				maxX = math.max(maxX, sp.X)
				maxY = math.max(maxY, sp.Y)
			else
				allInFront = false
			end
		end
	end

	local valid2DBox = espCfg.Active and anyCornerOn and allInFront and (maxX - minX > 4) and (maxY - minY > 6)

	if valid2DBox and (boxStyle == "Corner" or boxStyle == "Full2D") and espCfg.BoxFill then
		if not data.BoxFill then
			local bf = Instance.new("Frame")
			bf.BorderSizePixel = 0
			bf.BackgroundTransparency = 0.86
			bf.ZIndex = 2
			bf.Parent = VisualLayer
			AddCorner(bf, 4)

			local bGrad = Instance.new("UIGradient")
			bGrad.Rotation = 90
			bGrad.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0),
				NumberSequenceKeypoint.new(1, 0.55),
			})
			bGrad.Parent = bf

			local bStroke = Instance.new("UIStroke")
			bStroke.Thickness = 1
			bStroke.Transparency = 0.72
			bStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			bStroke.Parent = bf

			data.BoxFill = bf
			data.BoxFillStroke = bStroke
		end
		data.BoxFill.Visible = true
		data.BoxFill.Position = UDim2.fromOffset(minX, minY)
		data.BoxFill.Size = UDim2.fromOffset(maxX - minX, maxY - minY)
		data.BoxFill.BackgroundColor3 = col
		data.BoxFillStroke.Enabled = (boxStyle == "Full2D")
		data.BoxFillStroke.Color = col
		data.BoxFillStroke.Transparency = 0.22
	elseif data.BoxFill then
		data.BoxFill.Visible = false
	end

	local showCorner = valid2DBox and (boxStyle == "Corner")
	for i = 1, 8 do
		local seg = data.Corners[i]
		if not seg then
			seg = Instance.new("Frame")
			seg.BorderSizePixel = 0
			seg.BackgroundTransparency = 0.05
			seg.ZIndex = 4
			seg.Parent = VisualLayer
			AddCorner(seg, 2)
			data.Corners[i] = seg
		end
		if showCorner then
			local w = maxX - minX
			local h = maxY - minY
			local lenX = math.clamp(w * 0.26, 5, 18)
			local lenY = math.clamp(h * 0.20, 5, 22)
			local thick = 1.8
			seg.Visible = true
			seg.BackgroundColor3 = col
			if i == 1 then seg.Position = UDim2.fromOffset(minX, minY); seg.Size = UDim2.fromOffset(lenX, thick)
			elseif i == 2 then seg.Position = UDim2.fromOffset(minX, minY); seg.Size = UDim2.fromOffset(thick, lenY)
			elseif i == 3 then seg.Position = UDim2.fromOffset(maxX - lenX, minY); seg.Size = UDim2.fromOffset(lenX, thick)
			elseif i == 4 then seg.Position = UDim2.fromOffset(maxX - thick, minY); seg.Size = UDim2.fromOffset(thick, lenY)
			elseif i == 5 then seg.Position = UDim2.fromOffset(minX, maxY - thick); seg.Size = UDim2.fromOffset(lenX, thick)
			elseif i == 6 then seg.Position = UDim2.fromOffset(minX, maxY - lenY); seg.Size = UDim2.fromOffset(thick, lenY)
			elseif i == 7 then seg.Position = UDim2.fromOffset(maxX - lenX, maxY - thick); seg.Size = UDim2.fromOffset(lenX, thick)
			elseif i == 8 then seg.Position = UDim2.fromOffset(maxX - thick, maxY - lenY); seg.Size = UDim2.fromOffset(thick, lenY) end
		else
			seg.Visible = false
		end
	end

	local showBox3D = valid2DBox and (boxStyle == "Box3D")
	for i = 1, 12 do
		local edge = data.BoxEdges[i]
		if not edge then
			edge = Instance.new("Frame")
			edge.AnchorPoint = Vector2.new(0.5, 0.5)
			edge.BorderSizePixel = 0
			edge.BackgroundTransparency = 0.20
			edge.ZIndex = 3
			edge.Parent = VisualLayer
			data.BoxEdges[i] = edge
		end
		if showBox3D then
			local pair = BOX_EDGES[i]
			Draw2DLine(edge, data.ProjectedCorners[pair[1]], data.ProjectedCorners[pair[2]], col, 1.4)
		else
			edge.Visible = false
		end
	end

	if valid2DBox and espCfg.HealthBar then
		if not data.HPBg then
			local bg = Instance.new("Frame")
			bg.BackgroundColor3 = Glass.WindowBg
			bg.BackgroundTransparency = 0.20
			bg.BorderSizePixel = 0
			bg.ClipsDescendants = true
			bg.ZIndex = 4
			bg.Parent = VisualLayer
			AddCorner(bg, 99)

			local fill = Instance.new("Frame")
			fill.AnchorPoint = Vector2.new(0, 1)
			fill.Position = UDim2.fromScale(0, 1)
			fill.Size = UDim2.fromScale(1, 1)
			fill.BorderSizePixel = 0
			fill.ZIndex = 5
			fill.Parent = bg
			AddCorner(fill, 99)

			data.HPBg = bg
			data.HPFill = fill
		end
		data.HPBg.Visible = true
		data.HPBg.Position = UDim2.fromOffset(minX - 6, minY)
		data.HPBg.Size = UDim2.fromOffset(3, maxY - minY)
		data.HPFill.Size = UDim2.fromScale(1, hpPct)
		data.HPFill.BackgroundColor3 = hpColor
	elseif data.HPBg then
		data.HPBg.Visible = false
	end

	local showSkel = espCfg.Active and espCfg.Skeleton
	local boneList = char:FindFirstChild("UpperTorso") and R15_BONES or R6_BONES
	for i = 1, 14 do
		local line = data.Bones[i]
		if not line then
			line = Instance.new("Frame")
			line.AnchorPoint = Vector2.new(0.5, 0.5)
			line.BorderSizePixel = 0
			line.BackgroundTransparency = 0.08
			line.ZIndex = 3
			line.Parent = VisualLayer
			data.Bones[i] = line
		end
		local dot = data.Joints[i]
		if not dot then
			dot = Instance.new("Frame")
			dot.AnchorPoint = Vector2.new(0.5, 0.5)
			dot.Size = UDim2.fromOffset(3, 3)
			dot.BorderSizePixel = 0
			dot.BackgroundTransparency = 0.12
			dot.ZIndex = 4
			dot.Parent = VisualLayer
			AddCorner(dot, 99)
			data.Joints[i] = dot
		end

		local pair = showSkel and boneList[i] or nil
		if pair then
			local pA = char:FindFirstChild(pair[1])
			local pB = char:FindFirstChild(pair[2])
			if pA and pB and pA:IsA("BasePart") and pB:IsA("BasePart") then
				local sA, onA = Camera:WorldToViewportPoint(pA.Position)
				local sB, onB = Camera:WorldToViewportPoint(pB.Position)
				if onA and onB and sA.Z > 0 and sB.Z > 0 then
					Draw2DLine(line, Vector2.new(sA.X, sA.Y), Vector2.new(sB.X, sB.Y), col, 1.5)
					dot.Visible = true
					dot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					dot.Position = UDim2.fromOffset(sB.X, sB.Y)
				else
					line.Visible = false; dot.Visible = false
				end
			else
				line.Visible = false; dot.Visible = false
			end
		else
			line.Visible = false; dot.Visible = false
		end
	end

	if tracerCfg.Active then
		local rootScreen, onScreen = Camera:WorldToViewportPoint(root.Position)
		local botScreen = Camera:WorldToViewportPoint(root.Position - Vector3.new(0, 3, 0))
		if onScreen and rootScreen.Z > 0 then
			if not data.Tracer then
				local tr = Instance.new("Frame")
				tr.AnchorPoint = Vector2.new(0.5, 0.5)
				tr.BorderSizePixel = 0
				tr.BackgroundTransparency = 0.22
				tr.ZIndex = 3
				tr.Parent = VisualLayer
				data.Tracer = tr
			end
			local vp = Camera.ViewportSize
			local originMode = tracerCfg.OriginMode or "Bottom"
			local originPt
			if originMode == "Center" then
				originPt = Vector2.new(vp.X * 0.5, vp.Y * 0.5)
			elseif originMode == "Mouse" then
				originPt = UserInputService:GetMouseLocation()
			else
				originPt = Vector2.new(vp.X * 0.5, vp.Y)
			end
			local endY = (botScreen.Z > 0) and botScreen.Y or rootScreen.Y
			Draw2DLine(data.Tracer, originPt, Vector2.new(rootScreen.X, endY), col, 1.4)
		elseif data.Tracer then
			data.Tracer.Visible = false
		end
	elseif data.Tracer then
		data.Tracer.Visible = false
	end

	if espCfg.Active and espCfg.InfoTag and (head or root) then
		if not data.Tag then
			local bb = Instance.new("BillboardGui")
			bb.Name = "HunterDLS_InfoTag"
			bb.Size = UDim2.fromOffset(172, 34)
			bb.StudsOffset = Vector3.new(0, 2.85, 0)
			bb.AlwaysOnTop = true
			bb.Parent = ScreenGui

			local pill = Instance.new("Frame")
			pill.AnchorPoint = Vector2.new(0.5, 0.5)
			pill.Position = UDim2.fromScale(0.5, 0.5)
			pill.Size = UDim2.fromOffset(160, 28)
			pill.BackgroundColor3 = Glass.WindowBg
			pill.BackgroundTransparency = 0.20
			pill.BorderSizePixel = 0
			pill.Parent = bb
			AddCorner(pill, 8)

			local st = Instance.new("UIStroke")
			st.Thickness = 1
			st.Transparency = 0.42
			st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			st.Parent = pill

			local txt = Instance.new("TextLabel")
			txt.Position = UDim2.fromOffset(7, 2)
			txt.Size = UDim2.new(1, -14, 0, 15)
			txt.BackgroundTransparency = 1
			txt.Font = Enum.Font.GothamBold
			txt.TextSize = 10
			txt.TextColor3 = Glass.TextPrimary
			txt.TextTruncate = Enum.TextTruncate.AtEnd
			txt.Parent = pill

			local bg = Instance.new("Frame")
			bg.Position = UDim2.fromOffset(8, 19)
			bg.Size = UDim2.new(1, -16, 0, 4)
			bg.BackgroundColor3 = Glass.PillBg
			bg.BorderSizePixel = 0
			bg.ClipsDescendants = true
			bg.Parent = pill
			AddCorner(bg, 99)

			local fill = Instance.new("Frame")
			fill.Size = UDim2.fromScale(1, 1)
			fill.BorderSizePixel = 0
			fill.Parent = bg
			AddCorner(fill, 99)

			data.Tag = bb
			data.TagPill = pill
			data.TagStroke = st
			data.TagInfo = txt
			data.TagFill = fill
		end
		local labelStr = string.format("%s  •  %dm", displayName, dist)
		local sz = TextService:GetTextSize(labelStr, 10, Enum.Font.GothamBold, Vector2.new(240, 18))
		data.TagPill.Size = UDim2.fromOffset(math.clamp(math.ceil(sz.X) + 18, 76, 170), 28)
		data.TagStroke.Color = col
		data.Tag.Enabled = true
		data.Tag.Adornee = head or root
		data.TagInfo.Text = labelStr
		data.TagFill.Size = UDim2.fromScale(hpPct, 1)
		data.TagFill.BackgroundColor3 = hpColor
	elseif data.Tag then
		data.Tag.Enabled = false
	end
end

local function UpdateESP(player, myRootPos, th)
	if player == LocalPlayer or not Camera then return end
	local char = player.Character
	local alive = IsCharacterAlive(player, char)

	if not alive or (not Modules.PlayerESP.Enabled and not Modules.Tracers.Enabled) then
		HideESPData(State.ESPObjects[player])
		return
	end

	local hum = char:FindFirstChildOfClass("Humanoid")
	local root = char:FindFirstChild("HumanoidRootPart")
	local head = char:FindFirstChild("Head")
	local dist = myRootPos and math.floor((myRootPos - root.Position).Magnitude) or 0

	local espActive = Modules.PlayerESP.Enabled
		and not (GetSetting("PlayerESP", "TeamCheck") and IsTeammate(player))
		and dist <= (GetSetting("PlayerESP", "MaxDist") or 1500)

	local tracerActive = Modules.Tracers.Enabled
		and not (GetSetting("Tracers", "TeamCheck") and IsTeammate(player))
		and dist <= (GetSetting("Tracers", "MaxDist") or 1500)

	local hpPct = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
	local hpColor = Color3.fromHSV(hpPct * 0.33, 0.80, 0.98)
	local colorMode = GetSetting("PlayerESP", "ColorMode") or "Theme"
	local col
	if player == State.LockedTarget then
		col = Color3.fromRGB(244, 63, 94)
	elseif colorMode == "Health" then
		col = hpColor
	elseif colorMode == "Team" then
		col = IsTeammate(player) and Color3.fromRGB(52, 211, 153) or Color3.fromRGB(248, 113, 113)
	else
		col = IsTeammate(player) and Color3.fromRGB(52, 211, 153) or th.Bright
	end

	RenderEntityESP(player, char, root, head, hpPct, hpColor, player.DisplayName, dist, col, {
		Active = espActive,
		BoxStyle = GetSetting("PlayerESP", "BoxStyle") or "Corner",
		BoxFill = GetSetting("PlayerESP", "BoxFill"),
		Chams = GetSetting("PlayerESP", "Chams"),
		HealthBar = GetSetting("PlayerESP", "HealthBar"),
		Skeleton = GetSetting("PlayerESP", "Skeleton"),
		InfoTag = GetSetting("PlayerESP", "InfoTag"),
	}, {
		Active = tracerActive,
		OriginMode = GetSetting("Tracers", "Origin") or "Bottom",
	})
end

local botSeenPositions = {}
local botCandidates = {}
local function UpdateBotsESP(myRootPos, th)
	if not Modules.BotESP.Enabled or not Camera then
		for model in pairs(State.BotCache) do
			if State.ESPObjects[model] then
				HideESPData(State.ESPObjects[model])
			end
		end
		return
	end

	local ignoreAlly = GetSetting("BotESP", "IgnoreAlly")
	local maxDist = GetSetting("BotESP", "MaxDist") or 1000
	local boxStyle = GetSetting("BotESP", "BoxStyle") or "Corner"
	local boxFill = GetSetting("BotESP", "BoxFill")
	local chams = GetSetting("BotESP", "Chams")
	local healthBar = GetSetting("BotESP", "HealthBar")
	local skel = GetSetting("BotESP", "Skeleton")
	local infoTag = GetSetting("BotESP", "InfoTag")
	local tracers = GetSetting("BotESP", "Tracers")
	local colorMode = GetSetting("BotESP", "ColorMode") or "Violet"
	local tracerOrigin = GetSetting("Tracers", "Origin") or "Bottom"

	table.clear(botSeenPositions)
	table.clear(botCandidates)
	for model in pairs(State.BotCache) do
		local root, head, hum, hp, maxHp = GetBotInfo(model, ignoreAlly)
		if not root then
			HideESPData(State.ESPObjects[model])
		else
			table.insert(botCandidates, {
				Model = model,
				Root = root,
				Head = head,
				Hp = hp,
				MaxHp = maxHp,
				Score = ((model == State.LockedBot) and 2 or 0) + (hum and 1 or 0),
			})
		end
	end

	if #botCandidates > 1 then
		table.sort(botCandidates, function(a, b) return a.Score > b.Score end)
	end

	for _, item in ipairs(botCandidates) do
		local model, root, head, hp, maxHp = item.Model, item.Root, item.Head, item.Hp, item.MaxHp
		local pos = root.Position
		local isDup = false
		for i = 1, #botSeenPositions do
			if (botSeenPositions[i] - pos).Magnitude < 0.7 then
				isDup = true
				break
			end
		end
		local dist = myRootPos and math.floor((myRootPos - pos).Magnitude) or 0
		if isDup or dist > maxDist then
			HideESPData(State.ESPObjects[model])
		else
			table.insert(botSeenPositions, pos)
			local hpPct = math.clamp(hp / math.max(maxHp, 1), 0, 1)
			local hpColor = Color3.fromHSV(hpPct * 0.33, 0.80, 0.98)
			local col
			if model == State.LockedBot then
				col = Color3.fromRGB(244, 63, 94)
			elseif colorMode == "Health" then
				col = hpColor
			elseif colorMode == "Violet" then
				col = Color3.fromRGB(168, 130, 255)
			else
				col = th.Bright
			end
			RenderEntityESP(model, model, root, head, hpPct, hpColor, "[BOT] " .. model.Name, dist, col, {
				Active = true,
				BoxStyle = boxStyle,
				BoxFill = boxFill,
				Chams = chams,
				HealthBar = healthBar,
				Skeleton = skel,
				InfoTag = infoTag,
			}, {
				Active = tracers,
				OriginMode = tracerOrigin,
			})
		end
	end
end

-- ==========================================
-- 10. BUILDING & MOVEMENT (SPEED, FLY, NOCLIP, TARGETSTRAFE)
-- ==========================================
local function SnapToGrid(vec, g)
	return Vector3.new(math.floor(vec.X / g + 0.5) * g, math.floor(vec.Y / g + 0.5) * g, math.floor(vec.Z / g + 0.5) * g)
end

local function SpawnBlock(pos, size, neon)
	if State.Unloaded or not BuildFolder or not BuildFolder.Parent then return nil end
	for i = #State.PlacedBlocks, 1, -1 do
		local b = State.PlacedBlocks[i]
		if not b or not b.Parent then
			table.remove(State.PlacedBlocks, i)
		elseif (b.Position - pos).Magnitude < size * 0.65 then
			return b
		end
	end

	local th = Theme()
	local part = Instance.new("Part")
	part.Name = "HunterDLS_Block"
	part.Anchored = true
	part.CanCollide = true
	part.Size = Vector3.new(size, size, size)
	part.Position = pos
	part.Material = Enum.Material.SmoothPlastic
	part.Color = neon and th.Dark or Color3.fromRGB(32, 40, 56)
	part.Parent = BuildFolder

	if neon then
		local sb = Instance.new("SelectionBox")
		sb.Adornee = part
		sb.LineThickness = 0.03
		sb.Color3 = th.Bright
		sb.SurfaceTransparency = 1
		sb.Parent = part
	end

	table.insert(State.PlacedBlocks, part)
	if #State.PlacedBlocks > 350 then
		local old = table.remove(State.PlacedBlocks, 1)
		if old and old.Parent then old:Destroy() end
	end
	return part
end

local function GetReachTarget()
	if State.Unloaded or not Modules.BlockReach.Enabled or State.MenuOpen or not Camera then return nil end
	local reach = GetSetting("BlockReach", "Reach") or 60
	local grid = GetSetting("BlockReach", "GridSize") or 4
	local vp = Camera.ViewportSize
	local ray = Camera:ViewportPointToRay(vp.X * 0.5, vp.Y * 0.5)
	reachExclude[1] = State.LocalChar
	reachExclude[2] = World3DFolder
	reachRaycastParams.FilterDescendantsInstances = reachExclude
	local hit = Workspace:Raycast(ray.Origin, ray.Direction * reach, reachRaycastParams)
	if not hit then return nil end
	return SnapToGrid(hit.Position + hit.Normal * (grid * 0.5), grid), hit.Instance, grid
end

local lastDash = 0

Track(LocalPlayer.Idled:Connect(function()
	if State.Unloaded or not Modules.AntiAFK.Enabled then return end
	pcall(function()
		local vu = game:GetService("VirtualUser")
		local cf = Camera and Camera.CFrame or CFrame.identity
		vu:Button2Down(Vector2.new(0, 0), cf)
		task.wait(0.1)
		if not State.Unloaded then vu:Button2Up(Vector2.new(0, 0), cf) end
	end)
end))

Track(UserInputService.JumpRequest:Connect(function()
	if State.Unloaded or not Modules.InfiniteJump.Enabled then return end
	if UserInputService:GetFocusedTextBox() then return end
	local hum = State.LocalHum
	if hum and hum.Health > 0 then hum:ChangeState(Enum.HumanoidStateType.Jumping) end
end))

Track(RunService.Stepped:Connect(function()
	if State.Unloaded or not Modules.NoClip.Enabled then return end
	local char = State.LocalChar
	if char then
		for _, p in ipairs(char:GetDescendants()) do
			if p:IsA("BasePart") then
				if State.NoClipSavedCollide[p] == nil then State.NoClipSavedCollide[p] = p.CanCollide end
				if p.CanCollide then p.CanCollide = false end
			end
		end
	end
end))

Track(RunService.Heartbeat:Connect(function(dt)
	if State.Unloaded then return end
	local char = State.LocalChar
	local hum = State.LocalHum
	local root = State.LocalRoot
	if not char or not hum or not root or not root.Parent or hum.Health <= 0 then
		CleanupFlyConstraints()
		CleanupTrail()
		return
	end

	local safeDt = math.min(dt or 0.016, 0.05)

	if Modules.Speed.Enabled then
		local spd = GetSetting("Speed", "WalkSpeed") or 42
		hum.WalkSpeed = spd
		if GetSetting("Speed", "Bypass") and hum.MoveDirection.Magnitude > 0 then
			root.CFrame = root.CFrame + (hum.MoveDirection * math.max(spd - 16, 0) * safeDt)
		end
	end

	if Modules.Fly.Enabled and Camera then
		local mv = Vector3.zero
		if not UserInputService:GetFocusedTextBox() then
			if UserInputService:IsKeyDown(Enum.KeyCode.W) then mv += Camera.CFrame.LookVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.S) then mv -= Camera.CFrame.LookVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.A) then mv -= Camera.CFrame.RightVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.D) then mv += Camera.CFrame.RightVector end
			if UserInputService:IsKeyDown(Enum.KeyCode.Space) then mv += Vector3.yAxis end
			if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then mv -= Vector3.yAxis end
		end
		if mv.Magnitude > 0 then mv = mv.Unit end
		local flySpeed = GetSetting("Fly", "FlySpeed") or 65
		local flyMode = GetSetting("Fly", "FlyMode") or "LinearVel"

		if flyMode == "LinearVel" then
			if not State.FlyAttachment or State.FlyAttachment.Parent ~= root then
				CleanupFlyConstraints()
				local att = Instance.new("Attachment")
				att.Name = "HunterDLS_FlyAtt"
				att.Parent = root

				local lv = Instance.new("LinearVelocity")
				lv.Name = "HunterDLS_FlyVel"
				lv.Attachment0 = att
				lv.VelocityConstraintMode = Enum.VelocityConstraintMode.Vector
				lv.RelativeTo = Enum.ActuatorRelativeTo.World
				lv.MaxForce = math.huge
				lv.Parent = root

				State.FlyAttachment = att
				State.FlyVelocity = lv
			end
			State.FlyHumanoid = hum
			hum.PlatformStand = true
			State.FlyVelocity.VectorVelocity = mv * flySpeed
		else
			CleanupFlyConstraints()
			root.AssemblyLinearVelocity = mv * flySpeed
		end
	else
		CleanupFlyConstraints()
	end

	-- TargetStrafe (orbits around AimAssist locked target cleanly)
	if Modules.TargetStrafe.Enabled and not Modules.Fly.Enabled and not State.MenuOpen then
		local target = State.LockedTarget
		local tChar = target and target.Character
		local tRoot = tChar and tChar:FindFirstChild("HumanoidRootPart")
		local jumpOk = (not GetSetting("TargetStrafe", "OnlyJump")) or UserInputService:IsKeyDown(Enum.KeyCode.Space)
		if target and tRoot and IsCharacterAlive(target, tChar) and jumpOk then
			local rad = GetSetting("TargetStrafe", "Radius") or 10
			local spd = GetSetting("TargetStrafe", "Speed") or 36
			State.StrafeAngle = (State.StrafeAngle + safeDt * (spd / math.max(rad, 1))) % (math.pi * 2)
			local desiredX = tRoot.Position.X + math.cos(State.StrafeAngle) * rad
			local desiredZ = tRoot.Position.Z + math.sin(State.StrafeAngle) * rad
			local flatDelta = Vector3.new(desiredX - root.Position.X, 0, desiredZ - root.Position.Z)
			if flatDelta.Magnitude > 0.25 then
				local velXZ = flatDelta.Unit * spd
				root.AssemblyLinearVelocity = Vector3.new(velXZ.X, root.AssemblyLinearVelocity.Y, velXZ.Z)
			end
		end
	end

	-- BotKill hunting movement (MoveTo / Orbit / BehindStep / AimOnly)
	if Modules.BotKill.Enabled and not Modules.Fly.Enabled and not State.MenuOpen then
		local botModel = State.LockedBot
		local bRoot = botModel and GetBotInfo(botModel, GetSetting("BotKill", "IgnoreAlly")) or nil
		if bRoot then
			local moveMode = GetSetting("BotKill", "MoveMode") or "MoveTo"
			local stopDist = GetSetting("BotKill", "StopDist") or 18
			local dist3D = (bRoot.Position - root.Position).Magnitude
			if moveMode == "MoveTo" then
				if dist3D > stopDist then
					hum:MoveTo(bRoot.Position)
					State.BotKillMoving = true
				elseif State.BotKillMoving then
					hum:MoveTo(root.Position)
					State.BotKillMoving = false
				end
			elseif moveMode == "Orbit" then
				local rad = math.max(stopDist, 4)
				local spd = 34
				State.BotHuntAngle = (State.BotHuntAngle + safeDt * (spd / rad)) % (math.pi * 2)
				local dx = bRoot.Position.X + math.cos(State.BotHuntAngle) * rad
				local dz = bRoot.Position.Z + math.sin(State.BotHuntAngle) * rad
				local flat = Vector3.new(dx - root.Position.X, 0, dz - root.Position.Z)
				if flat.Magnitude > 0.3 then
					local velXZ = flat.Unit * spd
					root.AssemblyLinearVelocity = Vector3.new(velXZ.X, root.AssemblyLinearVelocity.Y, velXZ.Z)
				end
			elseif moveMode == "BehindStep" and dist3D > 4 then
				local goalPos = (bRoot.CFrame * CFrame.new(0, 0, math.min(stopDist, 8))).Position
				local delta = goalPos - root.Position
				local stepMax = 48 * safeDt
				if delta.Magnitude > 1.5 then
					local step = (delta.Magnitude > stepMax) and (delta.Unit * stepMax) or delta
					root.CFrame = root.CFrame + step
				end
			end
		elseif State.BotKillMoving then
			hum:MoveTo(root.Position)
			State.BotKillMoving = false
		end
	elseif State.BotKillMoving then
		hum:MoveTo(root.Position)
		State.BotKillMoving = false
	end

	-- MotionTrail management
	if Modules.MotionTrail.Enabled then
		if not State.TrailObj or State.TrailObj.Parent ~= root then
			CleanupTrail()
			local a0 = Instance.new("Attachment")
			a0.Name = "HunterDLS_Trail0"
			a0.Position = Vector3.new(0, -1.6, 0)
			a0.Parent = root

			local a1 = Instance.new("Attachment")
			a1.Name = "HunterDLS_Trail1"
			a1.Position = Vector3.new(0, -2.5, 0)
			a1.Parent = root

			local tr = Instance.new("Trail")
			tr.Name = "HunterDLS_Trail"
			tr.Attachment0 = a0
			tr.Attachment1 = a1
			tr.FaceCamera = true
			tr.LightEmission = 0.85
			tr.MinLength = 0.1
			tr.Transparency = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 0.25),
				NumberSequenceKeypoint.new(1, 1),
			})
			tr.WidthScale = NumberSequence.new({
				NumberSequenceKeypoint.new(0, 1),
				NumberSequenceKeypoint.new(1, 0.1),
			})
			tr.Parent = root

			State.TrailAtt0 = a0
			State.TrailAtt1 = a1
			State.TrailObj = tr
		end
		State.TrailObj.Lifetime = GetSetting("MotionTrail", "Lifetime") or 0.6
		if GetSetting("MotionTrail", "Rainbow") then
			local h = (os.clock() * 0.4) % 1
			State.TrailObj.Color = ColorSequence.new(Color3.fromHSV(h, 0.85, 1), Color3.fromHSV((h + 0.15) % 1, 0.85, 1))
		else
			local th = Theme()
			State.TrailObj.Color = ColorSequence.new(th.Bright, th.Accent)
		end
	elseif State.TrailObj then
		CleanupTrail()
	end

	if Modules.Scaffold.Enabled then
		local g = GetSetting("Scaffold", "GridSize") or 4
		local fy = root.Position.Y - (hum.HipHeight + 1 + g * 0.5)
		if GetSetting("Scaffold", "KeepY") then
			State.ScaffoldLockY = State.ScaffoldLockY or fy
			fy = State.ScaffoldLockY
		else
			State.ScaffoldLockY = nil
		end
		local off = hum.MoveDirection * (g * 0.45)
		SpawnBlock(SnapToGrid(Vector3.new(root.Position.X + off.X, fy, root.Position.Z + off.Z), g), g, GetSetting("Scaffold", "NeonEdge"))
	end

	if Modules.AutoTower.Enabled and not State.MenuOpen and not UserInputService:GetFocusedTextBox() and UserInputService:IsKeyDown(Enum.KeyCode.Space) then
		local tspd = GetSetting("AutoTower", "Speed") or 45
		root.AssemblyLinearVelocity = Vector3.new(root.AssemblyLinearVelocity.X, tspd, root.AssemblyLinearVelocity.Z)
		SpawnBlock(SnapToGrid(Vector3.new(root.Position.X, root.Position.Y - (hum.HipHeight + 3.0), root.Position.Z), 4), 4, true)
	end

	-- SpinBot: replicates fast character rotation to server/other clients while keeping camera & movement normal
	if Modules.SpinBot.Enabled then
		if IsSpinUnsafe(hum) then
			RestoreAutoRotate()
		else
			if State.SavedAutoRotate == nil then
				State.SavedAutoRotate = hum.AutoRotate
			end
			if hum.AutoRotate then
				hum.AutoRotate = false
			end
			local now = os.clock()
			if IsSpinPaused(now) then
				local nYaw = ComputeDesiredNormalYaw(hum, safeDt)
				State.SpinAppliedYaw = nYaw
				ApplyRootYaw(root, nYaw)
			else
				local mode = GetSetting("SpinBot", "Mode") or "Spin"
				local spd = GetSetting("SpinBot", "Speed") or 1800
				local offRad = math.rad(GetSetting("SpinBot", "YawOffset") or 0)
				if mode == "Spin" then
					State.SpinAngle = (State.SpinAngle + math.rad(spd) * safeDt) % (math.pi * 2)
					State.SpinAppliedYaw = State.SpinAngle + offRad
				elseif mode == "Jitter" then
					local interval = 1 / math.clamp(spd / 90, 6, 60)
					State.SpinJitterTimer += safeDt
					if State.SpinJitterTimer >= interval then
						State.SpinJitterTimer = 0
						State.SpinJitterSign = -State.SpinJitterSign
					end
					local base = (Camera and GetHorizontalYaw(Camera.CFrame.LookVector)) or State.SpinNormalYaw
					State.SpinAppliedYaw = base + math.pi + offRad + State.SpinJitterSign * math.rad(68)
				else
					local interval = 1 / math.clamp(spd / 100, 6, 60)
					State.SpinJitterTimer += safeDt
					if State.SpinJitterTimer >= interval then
						State.SpinJitterTimer = 0
						State.SpinAngle = math.random() * (math.pi * 2)
					end
					State.SpinAppliedYaw = State.SpinAngle + offRad
				end
				ApplyRootYaw(root, State.SpinAppliedYaw)
			end
		end
	elseif State.SavedAutoRotate ~= nil then
		RestoreAutoRotate()
	end
end))

-- Reinforce SpinBot orientation right before Physics step (so HideLocal pre-render never leaks normal angle into replication)
Track(RunService.Stepped:Connect(function()
	if State.Unloaded or not Modules.SpinBot.Enabled then return end
	local hum = State.LocalHum
	local root = State.LocalRoot
	if not root or not root.Parent or IsSpinUnsafe(hum) then return end
	if IsSpinPaused(os.clock()) then
		ApplyRootYaw(root, State.SpinNormalYaw)
	else
		ApplyRootYaw(root, State.SpinAppliedYaw)
	end
end))

-- Enforces SpinBot across RenderStepped (after camera scripts) or applies HideLocal visual orientation
RunService:BindToRenderStep("HunterDLS_SpinVis", Enum.RenderPriority.Last.Value + 20, function(dt)
	if State.Unloaded or not Modules.SpinBot.Enabled then return end
	local hum = State.LocalHum
	local root = State.LocalRoot
	if not root or not root.Parent or IsSpinUnsafe(hum) then return end
	if GetSetting("SpinBot", "HideLocal") or IsSpinPaused(os.clock()) then
		local nYaw = ComputeDesiredNormalYaw(hum, dt)
		ApplyRootYaw(root, nYaw)
	else
		ApplyRootYaw(root, State.SpinAppliedYaw)
	end
end)

-- ==========================================
-- 11. MENU ANIMATION, UNLOAD & RENDERSTEPPED
-- ==========================================
local function SetMenuOpen(open)
	if State.Unloaded or State.MenuOpen == open then return end
	State.MenuOpen = open
	State.MenuAnimId += 1
	local animId = State.MenuAnimId

	if not open then
		State.ListeningBindFor = nil
		if SearchBox:IsFocused() then SearchBox:ReleaseFocus() end
		local tw = TweenSlot("MenuScale", MenuScale, { Scale = 0.95 }, 0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		TweenSlot("MenuPos", MainWindow, { Position = UDim2.new(0.5, 0, 0.5, 8) }, 0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		TweenSlot("MenuBlur", MenuBlur, { Size = 0 }, 0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		if tw then
			local c
			c = tw.Completed:Connect(function()
				if c and c.Connected then c:Disconnect() end
				if not State.Unloaded and State.MenuAnimId == animId and not State.MenuOpen then
					WindowHolder.Visible = false
					MenuBlur.Enabled = false
				end
			end)
		else
			WindowHolder.Visible = false
			MenuBlur.Enabled = false
		end
	else
		MainWindow.Position = UDim2.new(0.5, 0, 0.5, 10)
		WindowHolder.Visible = true
		MenuScale.Scale = 0.95
		TweenSlot("MenuScale", MenuScale, { Scale = 1 }, 0.24, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
		TweenSlot("MenuPos", MainWindow, { Position = UDim2.fromScale(0.5, 0.5) }, 0.24, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
		if Modules.MenuBlur.Enabled then
			MenuBlur.Parent = Lighting
			MenuBlur.Enabled = true
			TweenSlot("MenuBlur", MenuBlur, { Size = GetSetting("MenuBlur", "BlurSize") or 18 }, 0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		else
			MenuBlur.Enabled = false
		end
	end
end

Unload = function()
	if State.Unloaded then return end
	if GetSetting("ConfigManager", "AutoSave") and (State.ConfigDirty or State.LastSavedAt == 0) then
		SaveConfig(true)
	end
	State.Unloaded = true

	pcall(function() RunService:UnbindFromRenderStep("HunterDLS_Aim") end)
	pcall(function() RunService:UnbindFromRenderStep("HunterDLS_SpinVis") end)

	RestoreLighting()
	RestoreFog()
	RestoreClockTime()
	RestoreCameraMode()
	RestoreAutoRotate()
	if Modules.SpinBot.Enabled and State.LocalRoot and State.LocalRoot.Parent and not IsSpinUnsafe(State.LocalHum) then
		ApplyRootYaw(State.LocalRoot, State.SpinNormalYaw)
	end
	if Camera and State.SavedCameraFOV ~= nil then Camera.FieldOfView = State.SavedCameraFOV end
	State.SavedCameraFOV = nil

	local hum = State.LocalHum
	if hum and State.SavedWalkSpeed ~= nil then hum.WalkSpeed = State.SavedWalkSpeed end
	State.SavedWalkSpeed = nil
	if State.BotKillMoving and hum and hum.Parent and State.LocalRoot then
		pcall(function() hum:MoveTo(State.LocalRoot.Position) end)
	end
	State.BotKillMoving = false
	State.LockedBot = nil

	CleanupFlyConstraints()
	CleanupTrail()
	RestoreNoClip()

	if localJumpConn and localJumpConn.Connected then localJumpConn:Disconnect(); localJumpConn = nil end

	for tw in pairs(State.ActiveTweens) do pcall(function() tw:Cancel() end) end
	table.clear(State.ActiveTweens)
	table.clear(State.SlotTweens)

	DisconnectList(State.Connections)

	for plr in pairs(State.PlayerData) do CleanupPlayerData(plr) end
	for plr in pairs(State.ESPObjects) do CleanupESP(plr) end
	for plr in pairs(State.RadarBlips) do CleanupRadar(plr) end

	table.clear(State.PlacedBlocks)
	table.clear(State.GlassBorders)
	table.clear(State.AvatarCache)
	table.clear(State.TargetVelCache)
	table.clear(State.BotCache)
	table.clear(CardCache)

	if WorldCC and WorldCC.Parent then WorldCC:Destroy() end
	if BuildFolder and BuildFolder.Parent then BuildFolder:Destroy() end
	if World3DFolder and World3DFolder.Parent then World3DFolder:Destroy() end
	if MenuBlur and MenuBlur.Parent then MenuBlur:Destroy() end
	if ScreenGui and ScreenGui.Parent then ScreenGui:Destroy() end
end

Track(UserInputService.InputBegan:Connect(function(input, gp)
	if State.Unloaded then return end

	if State.ListeningBindFor then
		local listenId = State.ListeningBindFor
		if input.UserInputType == Enum.UserInputType.Keyboard then
			local m = Modules[listenId]
			if m then
				if input.KeyCode == Enum.KeyCode.Escape or input.KeyCode == Enum.KeyCode.Backspace or input.KeyCode == Enum.KeyCode.Delete then
					m.Keybind = nil
				elseif input.KeyCode ~= State.MenuKey then
					m.Keybind = input.KeyCode
				else
					PushNotification("Keybind", L().ReservedBind, false)
				end
			end
			State.ListeningBindFor = nil
			local vis = CardCache[listenId]
			if vis and vis.BindBtn then
				local bt = (m and m.Keybind) and m.Keybind.Name or L().None
				vis.BindBtn.Text = bt
				vis.BindBtn.TextColor3 = Glass.TextSecondary
				local bsz = TextService:GetTextSize(bt, 9, Enum.Font.GothamMedium, Vector2.new(120, 18))
				vis.BindBtn.Size = UDim2.fromOffset(math.clamp(math.ceil(bsz.X) + 16, 44, 76), 19)
			end
			ScheduleAutoSave(true)
		elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
			State.ListeningBindFor = nil
			local m = Modules[listenId]
			local vis = CardCache[listenId]
			if vis and vis.BindBtn then
				vis.BindBtn.Text = (m and m.Keybind) and m.Keybind.Name or L().None
				vis.BindBtn.TextColor3 = Glass.TextSecondary
			end
		end
		return
	end

	if input.KeyCode == State.MenuKey then
		SetMenuOpen(not State.MenuOpen)
		return
	end

	if input.KeyCode == Enum.KeyCode.Escape and SearchBox:IsFocused() then
		SearchBox:ReleaseFocus()
		return
	end

	local ctrlDown = UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)
	if input.KeyCode == Enum.KeyCode.F and ctrlDown then
		local focused = UserInputService:GetFocusedTextBox()
		if focused and focused ~= SearchBox then return end
		if not State.MenuOpen then SetMenuOpen(true) end
		task.defer(function()
			if not State.Unloaded and SearchBox and SearchBox.Parent then SearchBox:CaptureFocus() end
		end)
		return
	end

	if gp or UserInputService:GetFocusedTextBox() then return end

	if input.UserInputType == Enum.UserInputType.Keyboard then
		for _, m in ipairs(ModuleOrder) do
			if m.Keybind == input.KeyCode then
				if m.Id == "AirDash" then
					if m.Enabled and os.clock() - lastDash >= 1.0 then
						lastDash = os.clock()
						local r = State.LocalRoot
						if r then r.AssemblyLinearVelocity = r.CFrame.LookVector * 85 + Vector3.new(0, 18, 0) end
					end
				else
					ToggleModule(m.Id)
				end
			end
		end
		if input.KeyCode == Enum.KeyCode.X and Modules.BlockReach.Enabled and not State.MenuOpen then
			local _, hit = GetReachTarget()
			if hit and hit:IsDescendantOf(BuildFolder) then hit:Destroy() end
		end
	end

	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		if Modules.ClickTP.Enabled and ctrlDown and Camera then
			local mPos = UserInputService:GetMouseLocation()
			local ray = Camera:ViewportPointToRay(mPos.X, mPos.Y)
			clickTPExclude[1] = State.LocalChar
			clickTPExclude[2] = World3DFolder
			clickTPRaycastParams.FilterDescendantsInstances = clickTPExclude
			local hit = Workspace:Raycast(ray.Origin, ray.Direction * 1000, clickTPRaycastParams)
			local r = State.LocalRoot
			if r and hit then r.CFrame = CFrame.new(hit.Position + Vector3.new(0, 3.2, 0)) end
		elseif Modules.BlockReach.Enabled and not State.MenuOpen then
			local pos, _, g = GetReachTarget()
			if pos then SpawnBlock(pos, g, true) end
		end
	end
end))

local Cardinals = { "N", "NE", "E", "SE", "S", "SW", "W", "NW" }
local fpsSmooth, hudTimer, lastTargetId, targetHPSmooth, targetHPTrail = 60, 0.15, nil, 1, 1

local function FindCrosshairTarget(center2D)
	if not Camera then return nil end
	local bestPlr, bestDist = nil, 140
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LocalPlayer then
			local c = p.Character
			local r = c and c:FindFirstChild("HumanoidRootPart")
			if IsCharacterAlive(p, c) and r then
				local sp, on = Camera:WorldToViewportPoint(r.Position)
				if on and sp.Z > 0 then
					local d = (Vector2.new(sp.X, sp.Y) - center2D).Magnitude
					if d < bestDist then bestDist, bestPlr = d, p end
				end
			end
		end
	end
	return bestPlr
end

Track(RunService.RenderStepped:Connect(function(dt)
	if State.Unloaded then return end
	if not Camera or not Camera.Parent then Camera = Workspace.CurrentCamera end
	local th = Theme()
	local myChar = State.LocalChar
	local myRoot = State.LocalRoot
	local myRootPos = myRoot and myRoot.Position or nil

	-- Keep MenuBlur alive if external game Lighting scripts disable/remove it
	if State.MenuOpen and Modules.MenuBlur.Enabled then
		if MenuBlur.Parent ~= Lighting then MenuBlur.Parent = Lighting end
		if not MenuBlur.Enabled then MenuBlur.Enabled = true end
	end

	if Modules.CameraFOV.Enabled and Camera then
		local desiredFov = GetSetting("CameraFOV", "FOV") or 95
		if math.abs(Camera.FieldOfView - desiredFov) > 0.1 then Camera.FieldOfView = desiredFov end
	end

	if Modules.WorldAmbience.Enabled then
		local desiredTime = GetSetting("WorldAmbience", "ClockTime") or 20
		if math.abs(Lighting.ClockTime - desiredTime) > 0.05 then
			Lighting.ClockTime = desiredTime
		end
	end

	-- Deferred HUD viewport clamping once ScreenGui resolves size + live background config sync
	if State.PendingHudPositions and ScreenGui and ScreenGui.AbsoluteSize.X >= 300 and ScreenGui.AbsoluteSize.Y >= 200 then
		for k, rawPos in pairs(State.PendingHudPositions) do
			local frame = HUDWidgets[k]
			if frame then
				frame.Position = ClampToViewport(frame, rawPos)
			end
		end
		State.PendingHudPositions = nil
	end

	local syncClock = os.clock()
	if (syncClock - State.LastSyncCheck) >= 2.5 then
		State.LastSyncCheck = syncClock
		if not State.IsLoadingConfig and GetSetting("ConfigManager", "AutoSave") then
			if State.ConfigDirty then
				SaveConfig(true)
			elseif GetSetting("ConfigManager", "SharedSync") then
				local bank = GetMemoryBank()
				local raw = nil
				if State.DiskWritable ~= false then
					raw = TryReadDisk(CONFIG_FOLDER .. "/" .. CONFIG_SHARED_FILE) or TryReadDisk(CONFIG_SHARED_FILE)
				end
				if not raw and bank then raw = bank[CONFIG_SHARED_FILE] end
				if not raw then raw = LocalPlayer:GetAttribute(CONFIG_SHARED_ATTR) end
				local remoteCfg, cleanRaw = DecodeConfigPayload(raw)
				if remoteCfg and cleanRaw ~= State.LastSyncedRaw and remoteCfg.SessionId ~= State.SessionId then
					local fakeCurrent = { SavedAt = State.LastSavedAt or 0, WriteSeq = State.LastWriteSeq or 0 }
					if IsNewerConfig(remoteCfg, fakeCurrent) then
						ApplyConfigTable(remoteCfg, cleanRaw, true, true)
					end
				end
			end
		end
	end

	-- 3D Target Ring (supports locked player or locked bot)
	local target = State.LockedTarget
	local tChar = target and target.Character
	local tRoot = (target and IsCharacterAlive(target, tChar)) and tChar:FindFirstChild("HumanoidRootPart") or nil
	if not tRoot and State.LockedBot then
		tRoot = GetBotInfo(State.LockedBot, false)
	end
	if Modules.Target3DRing.Enabled and tRoot then
		Set3DRingVisible(true)
		local spd = GetSetting("Target3DRing", "Speed") or 2.5
		local rad = GetSetting("Target3DRing", "Radius") or 3.2
		State.RingAngle = (State.RingAngle + dt * spd) % (math.pi * 2)
		local pulseY = math.sin(State.RingAngle * 2) * 1.4
		local center = tRoot.Position + Vector3.new(0, pulseY, 0)
		for i = 1, 24 do
			local a = State.RingAngle + (i / 24) * math.pi * 2
			local pos = center + Vector3.new(math.cos(a) * rad, 0, math.sin(a) * rad)
			RingSegments[i].Color = th.Bright
			RingSegments[i].CFrame = CFrame.lookAt(pos, center)
		end
	else
		Set3DRingVisible(false)
	end

	-- ChinaHat 3D Halo Cone
	local myHead = myChar and myChar:FindFirstChild("Head")
	local showHat = Modules.ChinaHat.Enabled and myHead and State.LocalHum and State.LocalHum.Health > 0 and Camera
	if showHat and not GetSetting("ChinaHat", "FirstPerson") then
		if (Camera.CFrame.Position - myHead.Position).Magnitude < 2.6 then
			showHat = false
		end
	end
	if showHat then
		SetChinaHatVisible(true)
		local rad = GetSetting("ChinaHat", "Radius") or 2.2
		local offY = GetSetting("ChinaHat", "Height") or 1.0
		local rainbow = (GetSetting("ChinaHat", "ColorMode") == "Rainbow")
		State.HatAngle = (State.HatAngle + dt * 1.5) % (math.pi * 2)
		local apex = myHead.Position + Vector3.new(0, offY + 0.55, 0)
		local ringCenter = myHead.Position + Vector3.new(0, offY, 0)
		local baseH = (os.clock() * 0.45) % 1
		for i = 1, 24 do
			local a = State.HatAngle + (i / 24) * math.pi * 2
			local rimPos = ringCenter + Vector3.new(math.cos(a) * (rad * 0.55), 0, math.sin(a) * (rad * 0.55))
			HatSegments[i].Color = rainbow and Color3.fromHSV((baseH + i / 24) % 1, 0.85, 1) or th.Bright
			HatSegments[i].CFrame = CFrame.lookAt(rimPos, apex)
		end
	else
		SetChinaHatVisible(false)
	end

	-- Update JumpCircles Pool
	for i = 1, 6 do
		local jc = JumpCirclePool[i]
		if jc.Active then
			jc.Age += dt
			local p = jc.Age / jc.MaxAge
			if p >= 1 then
				jc.Active = false
				jc.Gui.Enabled = false
			else
				local eased = 1 - (1 - p) ^ 3
				local curSize = 0.8 + (jc.MaxR - 0.8) * eased
				jc.Part.Size = Vector3.new(curSize, 0.05, curSize)
				jc.Part.Position = jc.Origin
				jc.Stroke.Color = th.Bright
				jc.Stroke.Transparency = math.clamp(p ^ 1.2, 0, 1)
			end
		end
	end

	-- Update Damage Popups Pool
	for i = 1, 8 do
		local dp = DamagePopupPool[i]
		if dp.Active then
			dp.Age += dt
			if dp.Age >= 0.72 or not dp.Gui.Adornee or not dp.Gui.Adornee.Parent then
				dp.Active = false
				dp.Gui.Enabled = false
			else
				local p = dp.Age / 0.72
				dp.Gui.StudsOffset = dp.BaseOffset + Vector3.new(0, p * 2.2, 0)
				dp.Label.TextTransparency = math.clamp((p - 0.35) / 0.65, 0, 1)
				dp.Label.TextStrokeTransparency = 0.35 + 0.65 * dp.Label.TextTransparency
			end
		end
	end

	-- Custom Crosshair & HitMarker Flash
	State.CrosshairSpread = math.max(0, State.CrosshairSpread - dt * 28)
	if State.HitFlashAlpha > 0 then
		State.HitFlashAlpha = math.max(0, State.HitFlashAlpha - dt * 4.5)
	end

	local cx = State.AimCenter2D
	if Camera and cx == Vector2.zero then
		local vp = Camera.ViewportSize
		cx = Vector2.new(vp.X * 0.5, vp.Y * 0.5)
	end

	if State.HitFlashAlpha > 0.01 and not State.MenuOpen then
		local off = 7 + (1 - State.HitFlashAlpha) * 4
		local offsets = { Vector2.new(-off, -off), Vector2.new(off, -off), Vector2.new(-off, off), Vector2.new(off, off) }
		for i = 1, 4 do
			local f = HitMarkerLines[i]
			f.Visible = true
			f.Position = UDim2.fromOffset(cx.X + offsets[i].X, cx.Y + offsets[i].Y)
			f.BackgroundTransparency = 1 - State.HitFlashAlpha
		end
	else
		for i = 1, 4 do HitMarkerLines[i].Visible = false end
	end

	if Modules.CustomCrosshair.Enabled and not State.MenuOpen then
		local len = GetSetting("CustomCrosshair", "Length") or 8
		local gap = GetSetting("CustomCrosshair", "Gap") or 5
		local thick = GetSetting("CustomCrosshair", "Thickness") or 2
		local dyn = GetSetting("CustomCrosshair", "Dynamic")
		local moveSpd = (myRoot and myRoot.AssemblyLinearVelocity) and Vector2.new(myRoot.AssemblyLinearVelocity.X, myRoot.AssemblyLinearVelocity.Z).Magnitude or 0
		local extraGap = dyn and (State.CrosshairSpread + math.min(moveSpd * 0.14, 6)) or 0
		local g = gap + extraGap
		local cmode = GetSetting("CustomCrosshair", "ColorMode")
		local cCol = (cmode == "White") and Color3.fromRGB(255, 255, 255) or ((cmode == "Green") and Color3.fromRGB(74, 222, 128) or th.Bright)

		-- Top, Bottom, Left, Right
		CrosshairLines[1].Visible = true; CrosshairLines[1].BackgroundColor3 = cCol; CrosshairLines[1].Size = UDim2.fromOffset(thick, len); CrosshairLines[1].Position = UDim2.fromOffset(cx.X, cx.Y - g - len * 0.5)
		CrosshairLines[2].Visible = true; CrosshairLines[2].BackgroundColor3 = cCol; CrosshairLines[2].Size = UDim2.fromOffset(thick, len); CrosshairLines[2].Position = UDim2.fromOffset(cx.X, cx.Y + g + len * 0.5)
		CrosshairLines[3].Visible = true; CrosshairLines[3].BackgroundColor3 = cCol; CrosshairLines[3].Size = UDim2.fromOffset(len, thick); CrosshairLines[3].Position = UDim2.fromOffset(cx.X - g - len * 0.5, cx.Y)
		CrosshairLines[4].Visible = true; CrosshairLines[4].BackgroundColor3 = cCol; CrosshairLines[4].Size = UDim2.fromOffset(len, thick); CrosshairLines[4].Position = UDim2.fromOffset(cx.X + g + len * 0.5, cx.Y)

		if GetSetting("CustomCrosshair", "CenterDot") then
			CrosshairDot.Visible = true
			CrosshairDot.BackgroundColor3 = cCol
			CrosshairDot.Size = UDim2.fromOffset(thick + 1, thick + 1)
			CrosshairDot.Position = UDim2.fromOffset(cx.X, cx.Y)
		else
			CrosshairDot.Visible = false
		end
	else
		for i = 1, 4 do CrosshairLines[i].Visible = false end
		CrosshairDot.Visible = false
	end

	-- TargetHUD (supports Player or Bot target)
	local hudTarget = target
	if Modules.TargetHUD.Enabled and (GetSetting("TargetHUD", "Mode") == "Crosshair") and not hudTarget and not State.LockedBot and Camera then
		local vp = Camera.ViewportSize
		hudTarget = FindCrosshairTarget(Vector2.new(vp.X * 0.5, vp.Y * 0.5))
	end
	local hChar = hudTarget and hudTarget.Character
	local hRoot = hChar and hChar:FindFirstChild("HumanoidRootPart")
	if Modules.TargetHUD.Enabled and hudTarget and IsCharacterAlive(hudTarget, hChar) and hRoot then
		TargetHUD.Visible = true
		local tHum = hChar:FindFirstChildOfClass("Humanoid")
		local dist = myRootPos and math.floor((hRoot.Position - myRootPos).Magnitude) or 0
		local hp = tHum and math.max(math.floor(tHum.Health + 0.5), 0) or 0
		local maxHp = tHum and math.max(math.floor(tHum.MaxHealth + 0.5), 1) or 100
		local hpGoal = math.clamp(hp / maxHp, 0, 1)
		targetHPSmooth = targetHPSmooth + (hpGoal - targetHPSmooth) * math.clamp(dt * 14, 0.08, 1)
		targetHPTrail = targetHPTrail + (hpGoal - targetHPTrail) * math.clamp(dt * 4, 0.03, 1)

		TargetNameLbl.Text = hudTarget.DisplayName
		TargetSubLbl.Text = string.format("%d / %d HP  •  %dm", hp, maxHp, dist)
		TargetHPFill.Size = UDim2.fromScale(targetHPSmooth, 1)
		TargetHPTrail.Size = UDim2.fromScale(math.max(targetHPSmooth, targetHPTrail), 1)

		if lastTargetId ~= hudTarget.UserId then
			lastTargetId = hudTarget.UserId
			targetHPSmooth = hpGoal
			targetHPTrail = hpGoal
			local cached = State.AvatarCache[hudTarget.UserId]
			if cached then
				TargetAvatar.Image = cached
				TargetAvatar.BackgroundTransparency = 1
			else
				TargetAvatar.Image = ""
				TargetAvatar.BackgroundTransparency = 0.25
				local uid = hudTarget.UserId
				task.spawn(function()
					local ok, img = pcall(function()
						return Players:GetUserThumbnailAsync(uid, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
					end)
					if not State.Unloaded and ok and img and img ~= "" then
						State.AvatarCache[uid] = img
						if lastTargetId == uid and TargetAvatar and TargetAvatar.Parent then
							TargetAvatar.Image = img
							TargetAvatar.BackgroundTransparency = 1
						end
					end
				end)
			end
		end
	elseif Modules.TargetHUD.Enabled and State.LockedBot then
		local bRoot, _, _, bHp, bMaxHp = GetBotInfo(State.LockedBot, false)
		if bRoot then
			TargetHUD.Visible = true
			local dist = myRootPos and math.floor((bRoot.Position - myRootPos).Magnitude) or 0
			local hp = math.max(math.floor(bHp + 0.5), 0)
			local maxHp = math.max(math.floor(bMaxHp + 0.5), 1)
			local hpGoal = math.clamp(hp / maxHp, 0, 1)
			if lastTargetId ~= State.LockedBot then
				lastTargetId = State.LockedBot
				targetHPSmooth = hpGoal
				targetHPTrail = hpGoal
				TargetAvatar.Image = ""
				TargetAvatar.BackgroundTransparency = 0.25
			else
				targetHPSmooth = targetHPSmooth + (hpGoal - targetHPSmooth) * math.clamp(dt * 14, 0.08, 1)
				targetHPTrail = targetHPTrail + (hpGoal - targetHPTrail) * math.clamp(dt * 4, 0.03, 1)
			end
			TargetNameLbl.Text = "[BOT] " .. State.LockedBot.Name
			TargetSubLbl.Text = string.format("%d / %d HP  •  %dm", hp, maxHp, dist)
			TargetHPFill.Size = UDim2.fromScale(targetHPSmooth, 1)
			TargetHPTrail.Size = UDim2.fromScale(math.max(targetHPSmooth, targetHPTrail), 1)
		else
			TargetHUD.Visible = false
		end
	else
		TargetHUD.Visible = false
	end

	-- BlockReach 3D preview
	local rPos, _, rGrid = GetReachTarget()
	if rPos then
		ReachPreview.Transparency = 0.72
		ReachPreview.Size = Vector3.new(rGrid, rGrid, rGrid)
		ReachPreview.CFrame = CFrame.new(rPos)
		ReachPreview.Color = th.Accent
		ReachBox.Color3 = th.Bright
		ReachBox.Visible = true
	else
		ReachPreview.Transparency = 1
		ReachBox.Visible = false
	end

	-- KeyStrokes
	if Modules.KeyStrokes.Enabled then
		local typing = UserInputService:GetFocusedTextBox() ~= nil
		local lerpAlpha = math.clamp(dt * 18, 0.12, 1)
		local function UpdateKeyCap(cap, pressed)
			local targetAlpha = (pressed and not typing) and 1 or 0
			cap.Alpha = cap.Alpha + (targetAlpha - cap.Alpha) * lerpAlpha
			cap.Frame.BackgroundColor3 = Glass.WindowBg:Lerp(th.Dark, cap.Alpha)
			cap.Stroke.Color = Glass.Border:Lerp(th.Bright, cap.Alpha)
			cap.Stroke.Transparency = 0.68 - (0.45 * cap.Alpha)
			cap.Label.TextColor3 = Glass.TextPrimary:Lerp(th.Bright, cap.Alpha)
		end

		UpdateKeyCap(KeyCapFrames.W, UserInputService:IsKeyDown(Enum.KeyCode.W))
		UpdateKeyCap(KeyCapFrames.A, UserInputService:IsKeyDown(Enum.KeyCode.A))
		UpdateKeyCap(KeyCapFrames.S, UserInputService:IsKeyDown(Enum.KeyCode.S))
		UpdateKeyCap(KeyCapFrames.D, UserInputService:IsKeyDown(Enum.KeyCode.D))
		UpdateKeyCap(KeyCapFrames.LMB, UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1))
		UpdateKeyCap(KeyCapFrames.RMB, UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2))
	end

	-- FPS, Ping, Coords
	if dt > 0 then fpsSmooth = fpsSmooth + ((1 / dt) - fpsSmooth) * 0.12 end
	hudTimer += dt
	if hudTimer >= 0.15 then
		hudTimer = 0
		local ping = State.PingMs or 0
		pcall(function() ping = math.max(0, math.floor(Stats.Network.ServerStatsItem["Data Ping"]:GetValue())) end)
		State.PingMs = ping
		State.PingSec = math.clamp(ping / 1000, 0, 0.5)
		if Modules.WatermarkHUD.Enabled then
			UpdateWatermarkText(math.floor(fpsSmooth + 0.5), ping)
		end
		if Modules.CoordsHud.Enabled and myRootPos and Camera then
			local look = Camera.CFrame.LookVector
			local ang = math.deg(math.atan2(look.X, -look.Z)) % 360
			CoordsText.Text = string.format(
				"XYZ: %d, %d, %d  [%s]",
				math.floor(myRootPos.X), math.floor(myRootPos.Y), math.floor(myRootPos.Z),
				Cardinals[(math.floor((ang + 22.5) / 45) % 8) + 1]
			)
		end
	end

	-- Radar + ESP
	local players = Players:GetPlayers()
	local radarOn = Modules.RadarHUD.Enabled and Camera ~= nil
	local rRange = radarOn and (GetSetting("RadarHUD", "Range") or 180) or 180
	local hx, hy, maxR = 0, 0, 0
	if radarOn then
		hx, hy = RadarBox.AbsoluteSize.X * 0.5, RadarBox.AbsoluteSize.Y * 0.5
		maxR = math.min(hx, hy) - 5
	end

	for i = 1, #players do
		local p = players[i]
		if p ~= LocalPlayer then
			if radarOn and maxR > 4 then
				local c = p.Character
				local r = c and c:FindFirstChild("HumanoidRootPart")
				if IsCharacterAlive(p, c) and r then
					local blip = State.RadarBlips[p]
					if not blip or not blip.Parent then
						blip = Instance.new("Frame")
						blip.AnchorPoint = Vector2.new(0.5, 0.5)
						blip.Size = UDim2.fromOffset(5, 5)
						blip.BorderSizePixel = 0
						blip.ZIndex = 7
						blip.Parent = RadarBox
						AddCorner(blip, 99)
						State.RadarBlips[p] = blip
					end
					local rel = Camera.CFrame:PointToObjectSpace(r.Position)
					local vec = Vector2.new((rel.X / rRange) * maxR, (rel.Z / rRange) * maxR)
					if vec.Magnitude > maxR then vec = vec.Unit * maxR end
					blip.Visible = true
					blip.BackgroundColor3 = (p == State.LockedTarget) and Color3.fromRGB(244, 63, 94) or (IsTeammate(p) and Color3.fromRGB(52, 211, 153) or th.Bright)
					blip.Position = UDim2.fromOffset(hx + vec.X, hy + vec.Y)
				elseif State.RadarBlips[p] then
					State.RadarBlips[p].Visible = false
				end
			elseif State.RadarBlips[p] then
				State.RadarBlips[p].Visible = false
			end

			UpdateESP(p, myRootPos, th)
		end
	end
	UpdateBotsESP(myRootPos, th)
end))

-- Auto-load saved/synced config silently on startup, and ensure initial config file is synced
if not LoadConfig(true) and GetSetting("ConfigManager", "AutoSave") then
	SaveConfig(true)
end
RefreshFOVCircle()
if Modules.MenuBlur.Enabled and State.MenuOpen then
	MenuBlur.Enabled = true
	MenuBlur.Size = GetSetting("MenuBlur", "BlurSize") or 18
else
	MenuBlur.Enabled = false
	MenuBlur.Size = 0
end
SelectCategory("Combat", true)
ApplyTheme()
RefreshArrayList()
