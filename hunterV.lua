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
while not LocalPlayer do
	task.wait()
	LocalPlayer = Players.LocalPlayer
end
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

local Cfg, UI, Restore, Spin, TargetSys, Esp = {}, { NavButtons = {}, CardCache = {} }, {}, {}, {}, {}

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

do
local function SanitizeConfigName(name)
	local s = tostring(name or "Player"):gsub("[^%w_%-]", "_")
	if #s == 0 then s = "Player" end
	return string.sub(s, 1, 32)
end

Cfg.UserKey = SanitizeConfigName(LocalPlayer.Name)
Cfg.UserId = tonumber(LocalPlayer.UserId) or 0
Cfg.Folder = "HunterDLS"
Cfg.File = string.format("HunterDLS_Config_%s_%d.json", Cfg.UserKey, Cfg.UserId)
Cfg.SharedFile = "HunterDLS_SharedSync.json"
Cfg.LegacyFile = "HunterDLS_Config.json"
Cfg.Attr = string.format("HunterDLS_SavedConfig_%d", Cfg.UserId)
Cfg.SharedAttr = "HunterDLS_SharedSyncConfig"
Cfg.CloudUrl = "https://hunterdls-cfg.ryyeeuruu.workers.dev"
end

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
	LastCloudRaw = nil,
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
	Friends = {},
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
		ConfigCloudSaved = "Saved to Cloudflare (@" .. LocalPlayer.Name .. ")",
		ConfigCloudLoaded = "Loaded from Cloudflare (@" .. LocalPlayer.Name .. ")",
		ConfigCloudMissing = "No cloud config for @" .. LocalPlayer.Name,
		ConfigCloudErr = "Cloudflare sync error",
		ConfigLoaded = "Config loaded & synced (@" .. LocalPlayer.Name .. ")",
		ConfigMissing = "No config for @" .. LocalPlayer.Name,
		ConfigWrongOwner = "Config locked to another user",
		ConfigResetAll = "All settings reset",
		ConfigCopied = "Config copied to clipboard",
		ConfigCodeBoxReady = "Code placed in box — press Ctrl+C",
		ConfigPastePrompt = "Paste code (Ctrl+V) in box and click again",
		ConfigImported = "Config imported (@" .. LocalPlayer.Name .. ")",
		ConfigImportErr = "Clipboard / box has no valid config",
		ConfigClipUnsupported = "Clipboard API unavailable",
		Radar = "RADAR",
		Target = "Target",
		FriendAdded = "Added friend: ",
		FriendRemoved = "Removed friend: ",
		FriendCleared = "Friends list cleared",
		FriendNotFound = "Player / nick not found",
		FriendEmpty = "Empty",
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
		ConfigCloudSaved = "Сохранено в Cloudflare (@" .. LocalPlayer.Name .. ")",
		ConfigCloudLoaded = "Загружено из Cloudflare (@" .. LocalPlayer.Name .. ")",
		ConfigCloudMissing = "Нет конфига в облаке (@" .. LocalPlayer.Name .. ")",
		ConfigCloudErr = "Ошибка связи с Cloudflare",
		ConfigLoaded = "Конфиг загружен (@" .. LocalPlayer.Name .. ")",
		ConfigMissing = "Нет конфига для @" .. LocalPlayer.Name,
		ConfigWrongOwner = "Конфиг привязан к другому нику",
		ConfigResetAll = "Все настройки сброшены",
		ConfigCopied = "Конфиг скопирован в буфер",
		ConfigCodeBoxReady = "Код в поле выше — нажми Ctrl+C",
		ConfigPastePrompt = "Вставь код (Ctrl+V) в поле и нажми снова",
		ConfigImported = "Конфиг импортирован (@" .. LocalPlayer.Name .. ")",
		ConfigImportErr = "Нет валидного кода конфига",
		ConfigClipUnsupported = "Буфер обмена недоступен",
		Radar = "РАДАР",
		Target = "Цель",
		FriendAdded = "Друг добавлен: ",
		FriendRemoved = "Друг удалён: ",
		FriendCleared = "Список друзей очищен",
		FriendNotFound = "Игрок / ник не найден",
		FriendEmpty = "Список пуст",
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

local function ClampToViewport(target, pos)
	if not UI.ScreenGui then return pos end
	local vp = UI.ScreenGui.AbsoluteSize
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
			if dragging and isHudWidget and Cfg.ScheduleAutoSave then
				Cfg.ScheduleAutoSave(true)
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

RegisterModule({
	Id = "Friends",
	Name = "Friends",
	Category = "Combat",
	Desc = "Ignores friends in Aim/AutoShot/Trigger & highlights them green in ESP.",
	DescRu = "Игнорирует друзей в Aim/AutoShot/Trigger и подсвечивает зелёным в ESP.",
	Default = true,
	Settings = {
		{ Key = "MiddleClick", Label = "Middle-Click Toggle", LabelRu = "СКМ (Колёсико) на игрока", Type = "Toggle", Value = true },
		{ Key = "HighlightESP", Label = "Green Friend ESP", LabelRu = "Подсветка друзей (ESP)", Type = "Toggle", Value = true },
		{ Key = "FriendNick", Label = "Friend Nickname", LabelRu = "Ник друга", Type = "TextBox", Value = "", Placeholder = "Nick (or empty = crosshair)...", PlaceholderRu = "Ник (или пусто = под прицелом)...", SkipSave = true },
		{ Key = "AddFriendBtn", Label = "Add Friend", LabelRu = "Добавить друга", Type = "Action", ActionId = "AddFriend" },
		{ Key = "RemoveFriendBtn", Label = "Remove Friend", LabelRu = "Удалить друга", Type = "Action", ActionId = "RemoveFriend" },
		{ Key = "ClearFriendsBtn", Label = "Clear Friends", LabelRu = "Очистить список", Type = "Action", ActionId = "ClearFriends" },
		{ Key = "FriendListInfo", Label = "Friends", LabelRu = "Друзья", Type = "Info", Value = "", SkipSave = true },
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
	Desc = "Per-nick auto-save, sync & clipboard transfer (@" .. LocalPlayer.Name .. ").",
	DescRu = "Привязка к нику, автосохранение и перенос (@" .. LocalPlayer.Name .. ").",
	Default = false,
	HideToggle = true,
	Settings = {
		{ Key = "AutoSave", Label = "Auto-Save Changes", LabelRu = "Автосохранение", Type = "Toggle", Value = true },
		{ Key = "CloudSync", Label = "Cloudflare Sync (@Nick)", LabelRu = "Облако Cloudflare (@Ник)", Type = "Toggle", Value = true },
		{ Key = "SharedSync", Label = "Sync Across Accounts", LabelRu = "Общая синхронизация", Type = "Toggle", Value = false },
		{ Key = "NickLock", Label = "Lock Import To Nick", LabelRu = "Импорт только свой ник", Type = "Toggle", Value = false },
		{ Key = "ConfigCode", Label = "Config Code", LabelRu = "Код конфига", Type = "TextBox", Value = "", Placeholder = "Paste code (Ctrl+V) here...", PlaceholderRu = "Вставь код (Ctrl+V) сюда...", SkipSave = true },
		{ Key = "SaveNow", Label = "Save Config Now", LabelRu = "Сохранить конфиг", Type = "Action", ActionId = "Save" },
		{ Key = "LoadNow", Label = "Load Config Now", LabelRu = "Загрузить конфиг", Type = "Action", ActionId = "Load" },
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
do
UI.MenuBlur = Instance.new("BlurEffect")
UI.MenuBlur.Name = "HunterDLS_Blur"
UI.MenuBlur.Size = GetSetting("MenuBlur", "BlurSize") or 18
UI.MenuBlur.Enabled = Modules.MenuBlur.Enabled
UI.MenuBlur.Parent = Lighting

UI.WorldCC = Instance.new("ColorCorrectionEffect")
UI.WorldCC.Name = "HunterDLS_ColorCorr"
UI.WorldCC.Enabled = false
UI.WorldCC.Parent = Lighting

UI.ScreenGui = Instance.new("ScreenGui")
UI.ScreenGui.Name = "HunterDLS_Client"
UI.ScreenGui.ResetOnSpawn = false
UI.ScreenGui.IgnoreGuiInset = true
UI.ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
UI.ScreenGui.Parent = GuiParent

UI.VisualLayer = Instance.new("Frame")
UI.VisualLayer.Name = "VisualLayer"
UI.VisualLayer.Size = UDim2.fromScale(1, 1)
UI.VisualLayer.BackgroundTransparency = 1
UI.VisualLayer.BorderSizePixel = 0
UI.VisualLayer.ZIndex = 1
UI.VisualLayer.Parent = UI.ScreenGui

-- 3D Target Ring Pool (24 segments)
UI.RingSegments = {}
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
	UI.RingSegments[i] = seg
end

function UI.Set3DRingVisible(vis)
	if State.RingVisible == vis then return end
	State.RingVisible = vis
	local tr = vis and 0.22 or 1
	for i = 1, 24 do
		UI.RingSegments[i].Transparency = tr
	end
end

-- ChinaHat 3D Halo Pool (24 angled segments forming glowing halo cone)
UI.HatSegments = {}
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
	UI.HatSegments[i] = seg
end

function UI.SetChinaHatVisible(vis)
	if State.HatVisible == vis then return end
	State.HatVisible = vis
	local tr = vis and 0.28 or 1
	for i = 1, 24 do
		UI.HatSegments[i].Transparency = tr
	end
end

-- JumpCircles Pool (6 expanding neon SurfaceGui rings)
UI.JumpCirclePool = {}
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

	UI.JumpCirclePool[i] = { Part = part, Gui = sg, Stroke = st, Active = false, Age = 0, MaxAge = 0.65, MaxR = 8, Origin = Vector3.zero }
end

function UI.SpawnJumpCircle(pos)
	if State.Unloaded or not Modules.JumpCircles.Enabled then return end
	local slot = UI.JumpCirclePool[1]
	for _, jc in ipairs(UI.JumpCirclePool) do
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
UI.DamagePopupPool = {}
for i = 1, 8 do
	local bb = Instance.new("BillboardGui")
	bb.Name = "HunterDLS_DmgPopup"
	bb.Size = UDim2.fromOffset(70, 26)
	bb.AlwaysOnTop = true
	bb.Enabled = false
	bb.Parent = UI.ScreenGui

	local lbl = Instance.new("TextLabel")
	lbl.Size = UDim2.fromScale(1, 1)
	lbl.BackgroundTransparency = 1
	lbl.Font = Enum.Font.GothamBlack
	lbl.TextSize = 14
	lbl.TextColor3 = Color3.fromRGB(255, 108, 124)
	lbl.TextStrokeTransparency = 0.35
	lbl.Text = ""
	lbl.Parent = bb

	UI.DamagePopupPool[i] = { Gui = bb, Label = lbl, Active = false, Age = 0, BaseOffset = Vector3.zero }
end

function UI.SpawnDamagePopup(adornee, amount)
	if State.Unloaded or not adornee then return end
	local slot = UI.DamagePopupPool[1]
	for _, dp in ipairs(UI.DamagePopupPool) do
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
UI.HitMarkerLines = {}
for i = 1, 4 do
	local f = Instance.new("Frame")
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.Size = UDim2.fromOffset(9, 2)
	f.Rotation = (i % 2 == 1) and 45 or -45
	f.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	f.BorderSizePixel = 0
	f.Visible = false
	f.ZIndex = 4
	f.Parent = UI.VisualLayer
	AddCorner(f, 99)
	UI.HitMarkerLines[i] = f
end

-- Custom Crosshair Pool (4 lines + center dot)
UI.CrosshairLines = {}
for i = 1, 4 do
	local f = Instance.new("Frame")
	f.AnchorPoint = Vector2.new(0.5, 0.5)
	f.BorderSizePixel = 0
	f.Visible = false
	f.ZIndex = 4
	f.Parent = UI.VisualLayer
	AddCorner(f, 99)
	UI.CrosshairLines[i] = f
end
UI.CrosshairDot = Instance.new("Frame")
UI.CrosshairDot.AnchorPoint = Vector2.new(0.5, 0.5)
UI.CrosshairDot.Size = UDim2.fromOffset(3, 3)
UI.CrosshairDot.BorderSizePixel = 0
UI.CrosshairDot.Visible = false
UI.CrosshairDot.ZIndex = 4
UI.CrosshairDot.Parent = UI.VisualLayer
AddCorner(UI.CrosshairDot, 99)

-- ReachPreview
UI.ReachPreview = Instance.new("Part")
UI.ReachPreview.Name = "HunterDLS_ReachPreview"
UI.ReachPreview.Anchored = true
UI.ReachPreview.CanCollide = false
UI.ReachPreview.CanQuery = false
UI.ReachPreview.CanTouch = false
UI.ReachPreview.CastShadow = false
UI.ReachPreview.Transparency = 1
UI.ReachPreview.Material = Enum.Material.Neon
UI.ReachPreview.Parent = World3DFolder

UI.ReachBox = Instance.new("SelectionBox")
UI.ReachBox.Adornee = UI.ReachPreview
UI.ReachBox.LineThickness = 0.04
UI.ReachBox.Visible = false
UI.ReachBox.Parent = UI.ReachPreview

UI.FOVCircle = Instance.new("Frame")
UI.FOVCircle.Name = "HunterDLS_FOV"
UI.FOVCircle.AnchorPoint = Vector2.new(0.5, 0.5)
UI.FOVCircle.Position = UDim2.fromScale(0.5, 0.5)
local initFov = GetSetting("AimAssist", "FOV") or 180
UI.FOVCircle.Size = UDim2.fromOffset(initFov * 2, initFov * 2)
UI.FOVCircle.BackgroundColor3 = Theme().Accent
UI.FOVCircle.BackgroundTransparency = GetSetting("AimAssist", "FOVFill") and 0.90 or 1
UI.FOVCircle.BorderSizePixel = 0
UI.FOVCircle.Visible = false
UI.FOVCircle.ZIndex = 2
UI.FOVCircle.Parent = UI.ScreenGui
AddCorner(UI.FOVCircle, 999)

local FOVGrad = Instance.new("UIGradient")
FOVGrad.Rotation = 45
FOVGrad.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.15),
	NumberSequenceKeypoint.new(0.5, 0.80),
	NumberSequenceKeypoint.new(1, 0.15),
})
FOVGrad.Parent = UI.FOVCircle

UI.FOVStroke = Instance.new("UIStroke")
UI.FOVStroke.Thickness = 1.4
UI.FOVStroke.Color = Theme().Bright
UI.FOVStroke.Transparency = 0.2
UI.FOVStroke.Parent = UI.FOVCircle
end

-- ==========================================
-- 4. TOAST NOTIFICATIONS
-- ==========================================
do
UI.ToastHolder = Instance.new("Frame")
UI.ToastHolder.Name = "HunterDLS_Toasts"
UI.ToastHolder.AnchorPoint = Vector2.new(1, 1)
UI.ToastHolder.Position = UDim2.new(1, -18, 1, -18)
UI.ToastHolder.Size = UDim2.fromOffset(264, 290)
UI.ToastHolder.BackgroundTransparency = 1
UI.ToastHolder.ClipsDescendants = true
UI.ToastHolder.ZIndex = 30
UI.ToastHolder.Parent = UI.ScreenGui

local ToastLayout = Instance.new("UIListLayout")
ToastLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
ToastLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
ToastLayout.Padding = UDim.new(0, 6)
ToastLayout.Parent = UI.ToastHolder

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

function UI.PushNotification(title, sub, active, forceShow)
	if State.Unloaded then return end
	if not forceShow and (not Modules.Notifications or not Modules.Notifications.Enabled) then return end
	while #ActiveToasts >= 5 do
		DismissToast(ActiveToasts[1])
	end

	local th = Theme()
	local toast = Instance.new("Frame")
	toast.Size = UDim2.fromOffset(238, 0)
	toast.BackgroundColor3 = Glass.WindowBg
	toast.ClipsDescendants = true
	toast.ZIndex = 31
	toast.Parent = UI.ToastHolder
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
end

-- ==========================================
-- 5. LIQUID GLASS HUD WIDGETS
-- ==========================================
local function CanDragHUD()
	return not Modules.LockHUD.Enabled
end

do
UI.WatermarkHUD = Instance.new("Frame")
UI.WatermarkHUD.Name = "WatermarkHUD"
UI.WatermarkHUD.Size = UDim2.fromOffset(248, 36)
UI.WatermarkHUD.Position = UDim2.fromOffset(18, 18)
UI.WatermarkHUD.BackgroundColor3 = Glass.WindowBg
UI.WatermarkHUD.Visible = Modules.WatermarkHUD.Enabled
UI.WatermarkHUD.ZIndex = 5
UI.WatermarkHUD.Parent = UI.ScreenGui
ApplyLiquidGlass(UI.WatermarkHUD, 0.18, 12, true, "persistent")
MakeDraggable(UI.WatermarkHUD, UI.WatermarkHUD, CanDragHUD, true)

UI.WatermarkLogo = CreateHexagonEmblem(UI.WatermarkHUD, 19, 6)
UI.WatermarkLogo.Holder.AnchorPoint = Vector2.new(0, 0.5)
UI.WatermarkLogo.Holder.Position = UDim2.new(0, 9, 0.5, 0)

UI.WatermarkText = Instance.new("TextLabel")
UI.WatermarkText.Position = UDim2.fromOffset(35, 0)
UI.WatermarkText.Size = UDim2.new(1, -44, 1, 0)
UI.WatermarkText.BackgroundTransparency = 1
UI.WatermarkText.RichText = true
UI.WatermarkText.Font = Enum.Font.GothamBold
UI.WatermarkText.TextSize = 11
UI.WatermarkText.TextColor3 = Glass.TextPrimary
UI.WatermarkText.TextXAlignment = Enum.TextXAlignment.Left
UI.WatermarkText.Text = 'Hunter<font color="#82C3FF">DLS</font>  •  60 FPS  •  0 ms'
UI.WatermarkText.ZIndex = 6
UI.WatermarkText.Parent = UI.WatermarkHUD

local lastWmLen = 0
function UI.UpdateWatermarkText(fps, ping)
	local th = Theme()
	local hex = string.format("#%02X%02X%02X", math.floor(th.Bright.R * 255), math.floor(th.Bright.G * 255), math.floor(th.Bright.B * 255))
	local plain = string.format("HunterDLS  •  %d FPS  •  %d ms", fps, ping)
	UI.WatermarkText.Text = string.format('Hunter<font color="%s">DLS</font>  •  %d FPS  •  %d ms', hex, fps, ping)
	if #plain ~= lastWmLen then
		lastWmLen = #plain
		local sz = TextService:GetTextSize(plain, 11, Enum.Font.GothamBold, Vector2.new(600, 36))
		UI.WatermarkHUD.Size = UDim2.fromOffset(math.max(204, math.ceil(sz.X) + 50), 36)
	end
end
UI.UpdateWatermarkText(60, 0)

UI.TargetHUD = Instance.new("Frame")
UI.TargetHUD.Name = "TargetHUD"
UI.TargetHUD.AnchorPoint = Vector2.new(0.5, 0)
UI.TargetHUD.Position = UDim2.new(0.5, 0, 0, 18)
UI.TargetHUD.Size = UDim2.fromOffset(252, 56)
UI.TargetHUD.BackgroundColor3 = Glass.WindowBg
UI.TargetHUD.Visible = false
UI.TargetHUD.ZIndex = 5
UI.TargetHUD.Parent = UI.ScreenGui
ApplyLiquidGlass(UI.TargetHUD, 0.18, 14, true, "persistent")
MakeDraggable(UI.TargetHUD, UI.TargetHUD, CanDragHUD, true)

UI.TargetAvatar = Instance.new("ImageLabel")
UI.TargetAvatar.Position = UDim2.fromOffset(10, 10)
UI.TargetAvatar.Size = UDim2.fromOffset(36, 36)
UI.TargetAvatar.BackgroundColor3 = Glass.PillBg
UI.TargetAvatar.BackgroundTransparency = 0.25
UI.TargetAvatar.BorderSizePixel = 0
UI.TargetAvatar.ZIndex = 6
UI.TargetAvatar.Parent = UI.TargetHUD
AddCorner(UI.TargetAvatar, 99)

UI.TargetNameLbl = Instance.new("TextLabel")
UI.TargetNameLbl.Position = UDim2.fromOffset(54, 8)
UI.TargetNameLbl.Size = UDim2.new(1, -64, 0, 16)
UI.TargetNameLbl.BackgroundTransparency = 1
UI.TargetNameLbl.Font = Enum.Font.GothamBold
UI.TargetNameLbl.TextSize = 12
UI.TargetNameLbl.TextColor3 = Glass.TextPrimary
UI.TargetNameLbl.TextXAlignment = Enum.TextXAlignment.Left
UI.TargetNameLbl.TextTruncate = Enum.TextTruncate.AtEnd
UI.TargetNameLbl.Text = L().Target
UI.TargetNameLbl.ZIndex = 6
UI.TargetNameLbl.Parent = UI.TargetHUD

UI.TargetSubLbl = Instance.new("TextLabel")
UI.TargetSubLbl.Position = UDim2.fromOffset(54, 24)
UI.TargetSubLbl.Size = UDim2.new(1, -64, 0, 12)
UI.TargetSubLbl.BackgroundTransparency = 1
UI.TargetSubLbl.Font = Enum.Font.GothamMedium
UI.TargetSubLbl.TextSize = 10
UI.TargetSubLbl.TextColor3 = Glass.TextSecondary
UI.TargetSubLbl.TextXAlignment = Enum.TextXAlignment.Left
UI.TargetSubLbl.Text = "100 / 100 HP  •  0m"
UI.TargetSubLbl.ZIndex = 6
UI.TargetSubLbl.Parent = UI.TargetHUD

local TargetHPBg = Instance.new("Frame")
TargetHPBg.Position = UDim2.fromOffset(54, 41)
TargetHPBg.Size = UDim2.new(1, -66, 0, 6)
TargetHPBg.BackgroundColor3 = Glass.PillBg
TargetHPBg.BorderSizePixel = 0
TargetHPBg.ClipsDescendants = true
TargetHPBg.ZIndex = 6
TargetHPBg.Parent = UI.TargetHUD
AddCorner(TargetHPBg, 99)

UI.TargetHPTrail = Instance.new("Frame")
UI.TargetHPTrail.Size = UDim2.fromScale(1, 1)
UI.TargetHPTrail.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
UI.TargetHPTrail.BackgroundTransparency = 0.55
UI.TargetHPTrail.BorderSizePixel = 0
UI.TargetHPTrail.ZIndex = 7
UI.TargetHPTrail.Parent = TargetHPBg
AddCorner(UI.TargetHPTrail, 99)

UI.TargetHPFill = Instance.new("Frame")
UI.TargetHPFill.Size = UDim2.fromScale(1, 1)
UI.TargetHPFill.BackgroundColor3 = Theme().Bright
UI.TargetHPFill.BorderSizePixel = 0
UI.TargetHPFill.ZIndex = 8
UI.TargetHPFill.Parent = TargetHPBg
AddCorner(UI.TargetHPFill, 99)

UI.CoordsHUD = Instance.new("Frame")
UI.CoordsHUD.Name = "CoordsHUD"
UI.CoordsHUD.Size = UDim2.fromOffset(248, 32)
UI.CoordsHUD.Position = UDim2.fromOffset(18, 60)
UI.CoordsHUD.BackgroundColor3 = Glass.WindowBg
UI.CoordsHUD.Visible = Modules.CoordsHud.Enabled
UI.CoordsHUD.ZIndex = 5
UI.CoordsHUD.Parent = UI.ScreenGui
ApplyLiquidGlass(UI.CoordsHUD, 0.20, 10, false, "persistent")
MakeDraggable(UI.CoordsHUD, UI.CoordsHUD, CanDragHUD, true)

UI.CoordsText = Instance.new("TextLabel")
UI.CoordsText.Position = UDim2.fromOffset(12, 0)
UI.CoordsText.Size = UDim2.new(1, -24, 1, 0)
UI.CoordsText.BackgroundTransparency = 1
UI.CoordsText.Font = Enum.Font.GothamMedium
UI.CoordsText.TextSize = 11
UI.CoordsText.TextColor3 = Glass.TextPrimary
UI.CoordsText.TextXAlignment = Enum.TextXAlignment.Left
UI.CoordsText.Text = "XYZ: 0, 0, 0  [N]"
UI.CoordsText.ZIndex = 6
UI.CoordsText.Parent = UI.CoordsHUD

UI.KeyStrokesHUD = Instance.new("Frame")
UI.KeyStrokesHUD.Name = "KeyStrokesHUD"
UI.KeyStrokesHUD.Size = UDim2.fromOffset(132, 114)
UI.KeyStrokesHUD.Position = UDim2.fromOffset(18, 100)
UI.KeyStrokesHUD.BackgroundTransparency = 1
UI.KeyStrokesHUD.Visible = Modules.KeyStrokes.Enabled
UI.KeyStrokesHUD.ZIndex = 5
UI.KeyStrokesHUD.Parent = UI.ScreenGui
MakeDraggable(UI.KeyStrokesHUD, UI.KeyStrokesHUD, CanDragHUD, true)

UI.KeyCapFrames = {}
local function CreateKeyCap(id, label, pos, size)
	local cap = Instance.new("Frame")
	cap.Position = pos
	cap.Size = size
	cap.BackgroundColor3 = Glass.WindowBg
	cap.ZIndex = 5
	cap.Parent = UI.KeyStrokesHUD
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

	UI.KeyCapFrames[id] = { Frame = cap, Stroke = st, Label = lbl, Alpha = 0 }
end

CreateKeyCap("W", "W", UDim2.fromOffset(45, 0), UDim2.fromOffset(42, 36))
CreateKeyCap("A", "A", UDim2.fromOffset(0, 40), UDim2.fromOffset(42, 36))
CreateKeyCap("S", "S", UDim2.fromOffset(45, 40), UDim2.fromOffset(42, 36))
CreateKeyCap("D", "D", UDim2.fromOffset(90, 40), UDim2.fromOffset(42, 36))
CreateKeyCap("LMB", "LMB", UDim2.fromOffset(0, 80), UDim2.fromOffset(64, 34))
CreateKeyCap("RMB", "RMB", UDim2.fromOffset(68, 80), UDim2.fromOffset(64, 34))

UI.RadarHUD = Instance.new("Frame")
UI.RadarHUD.Name = "RadarHUD"
UI.RadarHUD.Size = UDim2.fromOffset(132, 152)
UI.RadarHUD.Position = UDim2.fromOffset(18, 222)
UI.RadarHUD.BackgroundColor3 = Glass.WindowBg
UI.RadarHUD.Visible = Modules.RadarHUD.Enabled
UI.RadarHUD.ZIndex = 5
UI.RadarHUD.Parent = UI.ScreenGui
ApplyLiquidGlass(UI.RadarHUD, 0.20, 12, false, "persistent")
MakeDraggable(UI.RadarHUD, UI.RadarHUD, CanDragHUD, true)

UI.RadarLbl = Instance.new("TextLabel")
UI.RadarLbl.Position = UDim2.fromOffset(10, 2)
UI.RadarLbl.Size = UDim2.new(1, -20, 0, 18)
UI.RadarLbl.BackgroundTransparency = 1
UI.RadarLbl.Font = Enum.Font.GothamBold
UI.RadarLbl.TextSize = 10
UI.RadarLbl.TextColor3 = Glass.TextSecondary
UI.RadarLbl.TextXAlignment = Enum.TextXAlignment.Left
UI.RadarLbl.Text = L().Radar
UI.RadarLbl.ZIndex = 6
UI.RadarLbl.Parent = UI.RadarHUD

UI.RadarBox = Instance.new("Frame")
UI.RadarBox.Position = UDim2.fromOffset(6, 22)
UI.RadarBox.Size = UDim2.new(1, -12, 1, -28)
UI.RadarBox.BackgroundColor3 = Glass.CardBg
UI.RadarBox.BackgroundTransparency = 0.40
UI.RadarBox.BorderSizePixel = 0
UI.RadarBox.ClipsDescendants = true
UI.RadarBox.ZIndex = 6
UI.RadarBox.Parent = UI.RadarHUD
AddCorner(UI.RadarBox, 8)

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
	line.Parent = UI.RadarBox
end

local SelfRadarDot = Instance.new("Frame")
SelfRadarDot.AnchorPoint = Vector2.new(0.5, 0.5)
SelfRadarDot.Position = UDim2.fromScale(0.5, 0.5)
SelfRadarDot.Size = UDim2.fromOffset(6, 6)
SelfRadarDot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
SelfRadarDot.BorderSizePixel = 0
SelfRadarDot.ZIndex = 8
SelfRadarDot.Parent = UI.RadarBox
AddCorner(SelfRadarDot, 99)

UI.ArrayListFrame = Instance.new("Frame")
UI.ArrayListFrame.Name = "ArrayListHUD"
UI.ArrayListFrame.AnchorPoint = Vector2.new(1, 0)
UI.ArrayListFrame.Position = UDim2.new(1, -18, 0, 18)
UI.ArrayListFrame.Size = UDim2.fromOffset(180, 28)
UI.ArrayListFrame.BackgroundTransparency = 1
UI.ArrayListFrame.Visible = Modules.ArrayList.Enabled
UI.ArrayListFrame.ZIndex = 5
UI.ArrayListFrame.Parent = UI.ScreenGui
MakeDraggable(UI.ArrayListFrame, UI.ArrayListFrame, CanDragHUD, true)

local ArrayLayout = Instance.new("UIListLayout")
ArrayLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
ArrayLayout.SortOrder = Enum.SortOrder.LayoutOrder
ArrayLayout.Padding = UDim.new(0, 4)
ArrayLayout.Parent = UI.ArrayListFrame

local ArrayPillPool = {}
local function GetArrayPill(index)
	local item = ArrayPillPool[index]
	if item then return item end
	local pill = Instance.new("Frame")
	pill.BackgroundColor3 = Glass.WindowBg
	pill.BackgroundTransparency = 0.18
	pill.BorderSizePixel = 0
	pill.ZIndex = 5
	pill.Parent = UI.ArrayListFrame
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

function UI.RefreshArrayList()
	UI.ArrayListFrame.Visible = Modules.ArrayList.Enabled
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
	UI.ArrayListFrame.Size = UDim2.fromOffset(maxW, math.max(24, #list * 28 - 4))
end

UI.HUDWidgets = {
	Watermark = UI.WatermarkHUD,
	Target = UI.TargetHUD,
	Coords = UI.CoordsHUD,
	KeyStrokes = UI.KeyStrokesHUD,
	Radar = UI.RadarHUD,
	ArrayList = UI.ArrayListFrame,
}
end

-- ==========================================
-- 6. PREMIUM FROSTED LIQUID GLASS CLICK GUI
-- ==========================================
do
UI.WindowHolder = Instance.new("Frame")
UI.WindowHolder.Name = "HunterDLS_Holder"
UI.WindowHolder.AnchorPoint = Vector2.new(0.5, 0.5)
UI.WindowHolder.Position = UDim2.fromScale(0.5, 0.5)
UI.WindowHolder.Size = UDim2.fromOffset(800, 512)
UI.WindowHolder.BackgroundTransparency = 1
UI.WindowHolder.ZIndex = 10
UI.WindowHolder.Parent = UI.ScreenGui

UI.MenuScale = Instance.new("UIScale")
UI.MenuScale.Scale = 1
UI.MenuScale.Parent = UI.WindowHolder

-- Hidden parking frame for CardCache optimization (zero Destroy/recreate on category switch!)
UI.CardPark = Instance.new("Frame")
UI.CardPark.Name = "CardPark"
UI.CardPark.Size = UDim2.fromOffset(0, 0)
UI.CardPark.Visible = false
UI.CardPark.Parent = UI.WindowHolder

UI.MainWindow = Instance.new("Frame")
UI.MainWindow.Name = "HunterDLS_Main"
UI.MainWindow.AnchorPoint = Vector2.new(0.5, 0.5)
UI.MainWindow.Position = UDim2.fromScale(0.5, 0.5)
UI.MainWindow.Size = UDim2.fromScale(1, 1)
UI.MainWindow.BackgroundColor3 = Glass.WindowBg
UI.MainWindow.ClipsDescendants = true
UI.MainWindow.ZIndex = 10
UI.MainWindow.Parent = UI.WindowHolder
ApplyLiquidGlass(UI.MainWindow, 0.14, 18, false, "persistent")

UI.MeshWashTop = Instance.new("Frame")
UI.MeshWashTop.Size = UDim2.fromScale(1, 1)
UI.MeshWashTop.BackgroundColor3 = Theme().Glow
UI.MeshWashTop.BackgroundTransparency = 0
UI.MeshWashTop.BorderSizePixel = 0
UI.MeshWashTop.ZIndex = 10
UI.MeshWashTop.Parent = UI.MainWindow

local MeshGradTop = Instance.new("UIGradient")
MeshGradTop.Rotation = 135
MeshGradTop.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.82),
	NumberSequenceKeypoint.new(0.45, 0.94),
	NumberSequenceKeypoint.new(1, 1),
})
MeshGradTop.Parent = UI.MeshWashTop

UI.MeshWashBottom = Instance.new("Frame")
UI.MeshWashBottom.Size = UDim2.fromScale(1, 1)
UI.MeshWashBottom.BackgroundColor3 = Theme().Bright
UI.MeshWashBottom.BackgroundTransparency = 0
UI.MeshWashBottom.BorderSizePixel = 0
UI.MeshWashBottom.ZIndex = 10
UI.MeshWashBottom.Parent = UI.MainWindow

local MeshGradBottom = Instance.new("UIGradient")
MeshGradBottom.Rotation = 315
MeshGradBottom.Transparency = NumberSequence.new({
	NumberSequenceKeypoint.new(0, 0.90),
	NumberSequenceKeypoint.new(0.4, 0.98),
	NumberSequenceKeypoint.new(1, 1),
})
MeshGradBottom.Parent = UI.MeshWashBottom

-- Left Floating Sidebar
local Sidebar = Instance.new("Frame")
Sidebar.Position = UDim2.fromOffset(10, 10)
Sidebar.Size = UDim2.new(0, 186, 1, -20)
Sidebar.BackgroundColor3 = Glass.SidebarBg
Sidebar.ZIndex = 11
Sidebar.Parent = UI.MainWindow
ApplyLiquidGlass(Sidebar, 0.16, 14, false, "persistent")
MakeDraggable(Sidebar, UI.WindowHolder)

local BrandHeader = Instance.new("Frame")
BrandHeader.Position = UDim2.fromOffset(14, 14)
BrandHeader.Size = UDim2.new(1, -28, 0, 34)
BrandHeader.BackgroundTransparency = 1
BrandHeader.ZIndex = 12
BrandHeader.Parent = Sidebar

UI.BrandHex = CreateHexagonEmblem(BrandHeader, 26, 13)
UI.BrandHex.Holder.AnchorPoint = Vector2.new(0, 0.5)
UI.BrandHex.Holder.Position = UDim2.new(0, 0, 0.5, 0)

UI.LogoTitle = Instance.new("TextLabel")
UI.LogoTitle.Position = UDim2.fromOffset(34, 0)
UI.LogoTitle.Size = UDim2.new(1, -34, 1, 0)
UI.LogoTitle.BackgroundTransparency = 1
UI.LogoTitle.RichText = true
UI.LogoTitle.Font = Enum.Font.GothamBlack
UI.LogoTitle.TextSize = 17
UI.LogoTitle.TextColor3 = Glass.TextPrimary
UI.LogoTitle.TextXAlignment = Enum.TextXAlignment.Left
UI.LogoTitle.Text = 'Hunter<font color="#82C3FF">DLS</font>'
UI.LogoTitle.ZIndex = 13
UI.LogoTitle.Parent = BrandHeader

local NavHolder = Instance.new("Frame")
NavHolder.Position = UDim2.fromOffset(10, 62)
NavHolder.Size = UDim2.new(1, -20, 1, -124)
NavHolder.BackgroundTransparency = 1
NavHolder.ZIndex = 12
NavHolder.Parent = Sidebar

UI.NavActivePill = Instance.new("Frame")
UI.NavActivePill.Position = UDim2.fromOffset(0, 0)
UI.NavActivePill.Size = UDim2.new(1, 0, 0, 34)
UI.NavActivePill.BackgroundColor3 = Theme().Dark
UI.NavActivePill.ZIndex = 12
UI.NavActivePill.Parent = NavHolder
ApplyLiquidGlass(UI.NavActivePill, 0.14, 10, true, "persistent")

UI.NavActiveBar = Instance.new("Frame")
UI.NavActiveBar.AnchorPoint = Vector2.new(0, 0.5)
UI.NavActiveBar.Position = UDim2.new(0, 4, 0.5, 0)
UI.NavActiveBar.Size = UDim2.fromOffset(3, 16)
UI.NavActiveBar.BackgroundColor3 = Theme().Bright
UI.NavActiveBar.BorderSizePixel = 0
UI.NavActiveBar.ZIndex = 13
UI.NavActiveBar.Parent = UI.NavActivePill
AddCorner(UI.NavActiveBar, 99)

UI.NavListFrame = Instance.new("Frame")
UI.NavListFrame.Size = UDim2.fromScale(1, 1)
UI.NavListFrame.BackgroundTransparency = 1
UI.NavListFrame.ZIndex = 13
UI.NavListFrame.Parent = NavHolder

local NavLayout = Instance.new("UIListLayout")
NavLayout.Padding = UDim.new(0, 4)
NavLayout.SortOrder = Enum.SortOrder.LayoutOrder
NavLayout.Parent = UI.NavListFrame

local UserCard = Instance.new("Frame")
UserCard.AnchorPoint = Vector2.new(0, 1)
UserCard.Position = UDim2.new(0, 10, 1, -10)
UserCard.Size = UDim2.new(1, -20, 0, 46)
UserCard.BackgroundColor3 = Glass.CardBg
UserCard.ZIndex = 12
UserCard.Parent = Sidebar
ApplyLiquidGlass(UserCard, 0.18, 11, false, "persistent")

UI.AvatarBadge = Instance.new("Frame")
UI.AvatarBadge.Position = UDim2.fromOffset(8, 8)
UI.AvatarBadge.Size = UDim2.fromOffset(30, 30)
UI.AvatarBadge.BackgroundColor3 = Theme().Dark
UI.AvatarBadge.BorderSizePixel = 0
UI.AvatarBadge.ZIndex = 13
UI.AvatarBadge.Parent = UserCard
AddCorner(UI.AvatarBadge, 99)

UI.AvatarMonogram = Instance.new("TextLabel")
UI.AvatarMonogram.Size = UDim2.fromScale(1, 1)
UI.AvatarMonogram.BackgroundTransparency = 1
UI.AvatarMonogram.Font = Enum.Font.GothamBlack
UI.AvatarMonogram.TextSize = 13
UI.AvatarMonogram.TextColor3 = Theme().Bright
UI.AvatarMonogram.Text = string.upper(string.sub(LocalPlayer.DisplayName, 1, 1))
UI.AvatarMonogram.ZIndex = 13
UI.AvatarMonogram.Parent = UI.AvatarBadge

UI.AvatarImg = Instance.new("ImageLabel")
UI.AvatarImg.Size = UDim2.fromScale(1, 1)
UI.AvatarImg.BackgroundTransparency = 1
UI.AvatarImg.BorderSizePixel = 0
UI.AvatarImg.ZIndex = 14
UI.AvatarImg.Parent = UI.AvatarBadge
AddCorner(UI.AvatarImg, 99)

local AvatarStatus = Instance.new("Frame")
AvatarStatus.AnchorPoint = Vector2.new(1, 1)
AvatarStatus.Position = UDim2.new(1, 1, 1, 1)
AvatarStatus.Size = UDim2.fromOffset(8, 8)
AvatarStatus.BackgroundColor3 = Color3.fromRGB(52, 211, 153)
AvatarStatus.BorderSizePixel = 0
AvatarStatus.ZIndex = 15
AvatarStatus.Parent = UI.AvatarBadge
AddCorner(AvatarStatus, 99)
local avSt = Instance.new("UIStroke")
avSt.Thickness = 1.5
avSt.Color = Glass.CardBg
avSt.Parent = AvatarStatus

local avatarLoadedConn
avatarLoadedConn = Track(UI.AvatarImg:GetPropertyChangedSignal("IsLoaded"):Connect(function()
	if UI.AvatarImg.IsLoaded then
		UI.AvatarMonogram.Visible = false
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
		if ok and img and img ~= "" and UI.AvatarImg and UI.AvatarImg.Parent then
			State.AvatarCache[LocalPlayer.UserId] = img
			UI.AvatarImg.Image = img
			if UI.AvatarImg.IsLoaded then
				UI.AvatarMonogram.Visible = false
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
MainArea.Parent = UI.MainWindow

local TopHeader = Instance.new("Frame")
TopHeader.Size = UDim2.new(1, 0, 0, 74)
TopHeader.BackgroundTransparency = 1
TopHeader.ZIndex = 12
TopHeader.Parent = MainArea
MakeDraggable(TopHeader, UI.WindowHolder)

UI.CategoryHeaderLbl = Instance.new("TextLabel")
UI.CategoryHeaderLbl.Position = UDim2.fromOffset(14, 14)
UI.CategoryHeaderLbl.Size = UDim2.fromOffset(210, 28)
UI.CategoryHeaderLbl.BackgroundTransparency = 1
UI.CategoryHeaderLbl.Font = Enum.Font.GothamBold
UI.CategoryHeaderLbl.TextSize = 22
UI.CategoryHeaderLbl.TextColor3 = Glass.TextPrimary
UI.CategoryHeaderLbl.TextXAlignment = Enum.TextXAlignment.Left
UI.CategoryHeaderLbl.TextTruncate = Enum.TextTruncate.AtEnd
UI.CategoryHeaderLbl.Text = L().Categories.Combat
UI.CategoryHeaderLbl.ZIndex = 12
UI.CategoryHeaderLbl.Parent = TopHeader

UI.ModuleCountLbl = Instance.new("TextLabel")
UI.ModuleCountLbl.Position = UDim2.fromOffset(14, 43)
UI.ModuleCountLbl.Size = UDim2.fromOffset(235, 16)
UI.ModuleCountLbl.BackgroundTransparency = 1
UI.ModuleCountLbl.Font = Enum.Font.Gotham
UI.ModuleCountLbl.TextSize = 11
UI.ModuleCountLbl.TextColor3 = Glass.TextSecondary
UI.ModuleCountLbl.TextXAlignment = Enum.TextXAlignment.Left
UI.ModuleCountLbl.TextTruncate = Enum.TextTruncate.AtEnd
UI.ModuleCountLbl.Text = ""
UI.ModuleCountLbl.ZIndex = 12
UI.ModuleCountLbl.Parent = TopHeader

UI.LangPill = Instance.new("TextButton")
UI.LangPill.AnchorPoint = Vector2.new(1, 0.5)
UI.LangPill.Position = UDim2.new(1, -296, 0.5, -2)
UI.LangPill.Size = UDim2.fromOffset(44, 30)
UI.LangPill.BackgroundColor3 = Glass.PillBg
UI.LangPill.AutoButtonColor = false
UI.LangPill.Font = Enum.Font.GothamBold
UI.LangPill.TextSize = 11
UI.LangPill.TextColor3 = Theme().Bright
UI.LangPill.Text = State.Lang
UI.LangPill.ZIndex = 12
UI.LangPill.Parent = TopHeader
ApplyLiquidGlass(UI.LangPill, 0.16, 99, false, "persistent")

UI.ThemePill = Instance.new("TextButton")
UI.ThemePill.AnchorPoint = Vector2.new(1, 0.5)
UI.ThemePill.Position = UDim2.new(1, -166, 0.5, -2)
UI.ThemePill.Size = UDim2.fromOffset(124, 30)
UI.ThemePill.BackgroundColor3 = Glass.PillBg
UI.ThemePill.AutoButtonColor = false
UI.ThemePill.Text = ""
UI.ThemePill.ZIndex = 12
UI.ThemePill.Parent = TopHeader
ApplyLiquidGlass(UI.ThemePill, 0.16, 99, false, "persistent")

UI.ThemeDot = Instance.new("Frame")
UI.ThemeDot.Position = UDim2.fromOffset(11, 11)
UI.ThemeDot.Size = UDim2.fromOffset(8, 8)
UI.ThemeDot.BackgroundColor3 = Theme().Bright
UI.ThemeDot.BorderSizePixel = 0
UI.ThemeDot.ZIndex = 13
UI.ThemeDot.Parent = UI.ThemePill
AddCorner(UI.ThemeDot, 99)

UI.ThemePillText = Instance.new("TextLabel")
UI.ThemePillText.Position = UDim2.fromOffset(24, 0)
UI.ThemePillText.Size = UDim2.new(1, -30, 1, 0)
UI.ThemePillText.BackgroundTransparency = 1
UI.ThemePillText.Font = Enum.Font.GothamMedium
UI.ThemePillText.TextSize = 11
UI.ThemePillText.TextColor3 = Glass.TextPrimary
UI.ThemePillText.TextXAlignment = Enum.TextXAlignment.Left
UI.ThemePillText.TextTruncate = Enum.TextTruncate.AtEnd
UI.ThemePillText.Text = L().ThemePrefix .. Theme().Short
UI.ThemePillText.ZIndex = 13
UI.ThemePillText.Parent = UI.ThemePill

local SearchPill = Instance.new("Frame")
SearchPill.AnchorPoint = Vector2.new(1, 0.5)
SearchPill.Position = UDim2.new(1, -16, 0.5, -2)
SearchPill.Size = UDim2.fromOffset(144, 30)
SearchPill.BackgroundColor3 = Glass.PillBg
SearchPill.ZIndex = 12
SearchPill.Parent = TopHeader
UI.SearchStroke = ApplyLiquidGlass(SearchPill, 0.16, 99, false, "persistent")

-- Vector magnifying glass icon inside SearchPill
local SearchGlass = Instance.new("Frame")
SearchGlass.Position = UDim2.fromOffset(10, 9)
SearchGlass.Size = UDim2.fromOffset(9, 9)
SearchGlass.BackgroundTransparency = 1
SearchGlass.ZIndex = 13
SearchGlass.Parent = SearchPill
AddCorner(SearchGlass, 99)
UI.SgStroke = Instance.new("UIStroke")
UI.SgStroke.Thickness = 1.4
UI.SgStroke.Color = Glass.TextMuted
UI.SgStroke.Parent = SearchGlass
UI.SearchHandle = Instance.new("Frame")
UI.SearchHandle.Position = UDim2.fromOffset(17, 17)
UI.SearchHandle.Size = UDim2.fromOffset(5, 1.5)
UI.SearchHandle.Rotation = 45
UI.SearchHandle.BackgroundColor3 = Glass.TextMuted
UI.SearchHandle.BorderSizePixel = 0
UI.SearchHandle.ZIndex = 13
UI.SearchHandle.Parent = SearchPill
AddCorner(UI.SearchHandle, 99)

UI.SearchBox = Instance.new("TextBox")
UI.SearchBox.Position = UDim2.fromOffset(25, 0)
UI.SearchBox.Size = UDim2.new(1, -68, 1, 0)
UI.SearchBox.BackgroundTransparency = 1
UI.SearchBox.Font = Enum.Font.Gotham
UI.SearchBox.TextSize = 11
UI.SearchBox.PlaceholderText = L().Search
UI.SearchBox.PlaceholderColor3 = Glass.TextMuted
UI.SearchBox.TextColor3 = Glass.TextPrimary
UI.SearchBox.TextXAlignment = Enum.TextXAlignment.Left
UI.SearchBox.ClearTextOnFocus = false
UI.SearchBox.Text = ""
UI.SearchBox.ZIndex = 13
UI.SearchBox.Parent = SearchPill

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

UI.CardsScroll = Instance.new("ScrollingFrame")
UI.CardsScroll.Position = UDim2.fromOffset(12, 74)
UI.CardsScroll.Size = UDim2.new(1, -24, 1, -86)
UI.CardsScroll.BackgroundTransparency = 1
UI.CardsScroll.BorderSizePixel = 0
UI.CardsScroll.ScrollBarThickness = 3
UI.CardsScroll.ScrollBarImageColor3 = Theme().Accent
UI.CardsScroll.ScrollBarImageTransparency = 0.35
UI.CardsScroll.VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar
UI.CardsScroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
UI.CardsScroll.CanvasSize = UDim2.new(0, 0, 0, 0)
UI.CardsScroll.ClipsDescendants = true
UI.CardsScroll.ZIndex = 12
UI.CardsScroll.Parent = MainArea
AddPadding(UI.CardsScroll, 2, 2, 8, 12)

local ColumnsContainer = Instance.new("Frame")
ColumnsContainer.Size = UDim2.new(1, 0, 0, 0)
ColumnsContainer.AutomaticSize = Enum.AutomaticSize.Y
ColumnsContainer.BackgroundTransparency = 1
ColumnsContainer.ZIndex = 12
ColumnsContainer.Parent = UI.CardsScroll

UI.LeftCol = Instance.new("Frame")
UI.LeftCol.Position = UDim2.fromOffset(0, 0)
UI.LeftCol.Size = UDim2.new(0.5, -6, 0, 0)
UI.LeftCol.AutomaticSize = Enum.AutomaticSize.Y
UI.LeftCol.BackgroundTransparency = 1
UI.LeftCol.ZIndex = 12
UI.LeftCol.Parent = ColumnsContainer

local LeftLayout = Instance.new("UIListLayout")
LeftLayout.Padding = UDim.new(0, 10)
LeftLayout.SortOrder = Enum.SortOrder.LayoutOrder
LeftLayout.Parent = UI.LeftCol

UI.RightCol = Instance.new("Frame")
UI.RightCol.AnchorPoint = Vector2.new(1, 0)
UI.RightCol.Position = UDim2.fromScale(1, 0)
UI.RightCol.Size = UDim2.new(0.5, -6, 0, 0)
UI.RightCol.AutomaticSize = Enum.AutomaticSize.Y
UI.RightCol.BackgroundTransparency = 1
UI.RightCol.ZIndex = 12
UI.RightCol.Parent = ColumnsContainer

local RightLayout = Instance.new("UIListLayout")
RightLayout.Padding = UDim.new(0, 10)
RightLayout.SortOrder = Enum.SortOrder.LayoutOrder
RightLayout.Parent = UI.RightCol
end

-- ==========================================
-- 7. CONFIG PERSISTENCE + CACHED CARD POOL + THEMING + I18N
-- ==========================================
Cfg.ClipPrefix = "HUNTERDLS_CFG:"

function Cfg.GetMemoryBank()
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

function Cfg.WriteDiskFile(relName, payload)
	if typeof(writefile) ~= "function" then
		State.DiskWritable = false
		return false
	end
	local tried = {}
	local canUseFolder = false
	if typeof(makefolder) == "function" then
		local okF, isF = false, false
		if typeof(isfolder) == "function" then
			okF, isF = pcall(isfolder, Cfg.Folder)
		end
		if not (okF and isF) then
			pcall(makefolder, Cfg.Folder)
			if typeof(isfolder) == "function" then
				okF, isF = pcall(isfolder, Cfg.Folder)
			else
				okF, isF = true, true
			end
		end
		canUseFolder = (okF and isF)
	elseif typeof(isfolder) == "function" then
		local okF, isF = pcall(isfolder, Cfg.Folder)
		canUseFolder = (okF and isF)
	else
		canUseFolder = true
	end
	if canUseFolder then
		table.insert(tried, Cfg.Folder .. "/" .. relName)
	end
	table.insert(tried, relName)

	for _, path in ipairs(tried) do
		local okW = pcall(writefile, path, payload)
		if okW then
			if typeof(readfile) == "function" then
				local okR, verify = pcall(readfile, path)
				if okR and type(verify) == "string" and #verify > 2 then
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

function Cfg.TryReadDisk(path)
	if typeof(readfile) ~= "function" then return nil end
	if typeof(isfile) == "function" then
		local okE, exists = pcall(isfile, path)
		if okE and not exists then return nil end
	end
	local okR, data = pcall(readfile, path)
	if okR and type(data) == "string" and #data > 2 then
		return data
	end
	return nil
end

function Cfg.DecodeConfigPayload(raw)
	if type(raw) ~= "string" or #raw < 2 then return nil, nil end
	local clean = raw:match("^%s*(.-)%s*$") or raw
	local prefixPos = string.find(clean, Cfg.ClipPrefix, 1, true)
	if prefixPos then
		clean = string.sub(clean, prefixPos + #Cfg.ClipPrefix)
		clean = clean:match("^%s*(.-)%s*$") or clean
	end
	local okDec, cfg = pcall(function()
		return HttpService:JSONDecode(clean)
	end)
	if not okDec or type(cfg) ~= "table" then
		local braceJson = clean:match("(%b{})")
		if braceJson then
			clean = braceJson
			okDec, cfg = pcall(function()
				return HttpService:JSONDecode(clean)
			end)
		end
	end
	if not okDec or type(cfg) ~= "table" then return nil, nil end
	if type(cfg.Modules) ~= "table" and type(cfg.HUD) ~= "table" and cfg.Lang == nil then
		return nil, nil
	end
	return cfg, clean
end

function Cfg.IsPersonalOwnerMatch(cfg)
	if type(cfg) ~= "table" then return false end
	local hasUserId = (type(cfg.OwnerUserId) == "number" and cfg.OwnerUserId > 0)
	local hasName = (type(cfg.OwnerName) == "string" and cfg.OwnerName ~= "")
	if not hasUserId and not hasName then
		return false
	end
	if hasUserId and Cfg.UserId > 0 and cfg.OwnerUserId ~= Cfg.UserId then
		return false
	end
	if hasName and string.lower(cfg.OwnerName) ~= string.lower(LocalPlayer.Name) then
		return false
	end
	return true
end

function Cfg.IsNewerConfig(a, b)
	if not b then return true end
	local tA, tB = tonumber(a.SavedAt) or 0, tonumber(b.SavedAt) or 0
	if tA ~= tB then return tA > tB end
	local sA, sB = tonumber(a.WriteSeq) or 0, tonumber(b.WriteSeq) or 0
	return sA > sB
end

function Cfg.ValidateSettingValue(s, val)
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

function Cfg.SerializeConfig(overrideSavedAt, overrideSeq)
	local modsData = {}
	for _, mod in ipairs(ModuleOrder) do
		if not mod.IsAction then
			local settingsMap = {}
			for _, s in ipairs(mod.Settings) do
				if not s.SkipSave and s.Type ~= "Action" then
					settingsMap[s.Key] = s.Value
				end
			end
			modsData[mod.Id] = {
				Enabled = mod.Enabled,
				Keybind = mod.Keybind and mod.Keybind.Name or "",
				Settings = settingsMap,
			}
		end
	end

	local hudData = {}
	for k, frame in pairs(UI.HUDWidgets) do
		local p = frame.Position
		hudData[k] = { p.X.Scale, p.X.Offset, p.Y.Scale, p.Y.Offset }
	end

	local friendsList = {}
	for _, displayNick in pairs(State.Friends) do
		if type(displayNick) == "string" and displayNick ~= "" then
			table.insert(friendsList, displayNick)
		end
	end
	table.sort(friendsList, function(a, b) return string.lower(a) < string.lower(b) end)

	State.WriteSeq += 1
	local nowTs = overrideSavedAt or math.max(os.time(), State.LastSavedAt or 0)
	return {
		Version = 3,
		SessionId = State.SessionId,
		OwnerName = LocalPlayer.Name,
		OwnerUserId = Cfg.UserId,
		SavedAt = nowTs,
		WriteSeq = overrideSeq or State.WriteSeq,
		Lang = State.Lang,
		ThemeIndex = State.ThemeIndex,
		Modules = modsData,
		HUD = hudData,
		Friends = friendsList,
	}
end

function Cfg.GetHttpRequester()
	if typeof(request) == "function" then return request end
	if typeof(http_request) == "function" then return http_request end
	if type(http) == "table" and typeof(http.request) == "function" then return http.request end
	if type(syn) == "table" and typeof(syn.request) == "function" then return syn.request end
	if type(fluxus) == "table" and typeof(fluxus.request) == "function" then return fluxus.request end
	return nil
end

function Cfg.HttpJson(method, path, bodyTable)
	local url = Cfg.CloudUrl .. path
	local reqFn = Cfg.GetHttpRequester()
	local bodyStr = nil
	if bodyTable ~= nil then
		local okEnc, encoded = pcall(function()
			return HttpService:JSONEncode(bodyTable)
		end)
		if not okEnc or not encoded then return false, 0, nil end
		bodyStr = encoded
	end

	local statusCode, rawBody = 0, nil
	if reqFn then
		local okReq, res = pcall(reqFn, {
			Url = url,
			Method = method,
			Headers = {
				["Content-Type"] = "application/json",
				["X-Hunter-Client"] = "HunterDLS-v1",
			},
			Body = bodyStr,
		})
		if okReq and type(res) == "table" then
			statusCode = tonumber(res.StatusCode or res.status_code or res.Status) or 0
			rawBody = res.Body or res.body
		end
	elseif method == "GET" then
		local okGet, res = pcall(function()
			return game:HttpGet(url)
		end)
		if okGet and type(res) == "string" then
			statusCode = 200
			rawBody = res
		end
	else
		return false, 0, nil
	end

	if type(rawBody) ~= "string" or #rawBody < 2 then
		return false, statusCode, nil
	end
	local okDec, decoded = pcall(function()
		return HttpService:JSONDecode(rawBody)
	end)
	if not okDec or type(decoded) ~= "table" then
		return false, statusCode, nil
	end
	return (statusCode >= 200 and statusCode < 300 and decoded.ok == true), statusCode, decoded
end

function Cfg.SaveCloud(json, cfgObj, silent)
	if State.Unloaded or type(json) ~= "string" then return false end
	if json == State.LastCloudRaw then
		if not silent then
			UI.PushNotification("Cloud", L().ConfigCloudSaved, true, true)
		end
		return true
	end
	local ok, _, resp = Cfg.HttpJson("POST", "/config", {
		ownerName = LocalPlayer.Name,
		ownerUserId = Cfg.UserId,
		savedAt = cfgObj and cfgObj.SavedAt or os.time(),
		writeSeq = cfgObj and cfgObj.WriteSeq or (State.WriteSeq or 1),
		payload = json,
	})
	if State.Unloaded then return false end
	if ok and resp then
		State.LastCloudRaw = json
		if not silent then
			UI.PushNotification("Cloud", L().ConfigCloudSaved, true, true)
		end
		return true
	end
	if not silent then
		UI.PushNotification("Cloud", L().ConfigCloudErr, false, true)
	end
	return false
end

function Cfg.LoadCloud(silent, onlyIfNewer, uploadIfMissing)
	if State.Unloaded then return false end
	local qName = HttpService:UrlEncode(tostring(LocalPlayer.Name or ""))
	local qUrl = string.format("/config?name=%s&uid=%d&t=%d", qName, Cfg.UserId, os.time())
	local ok, statusCode, resp = Cfg.HttpJson("GET", qUrl, nil)
	if State.Unloaded then return false end

	if not ok or not resp or type(resp.payload) ~= "string" then
		if statusCode == 404 then
			if uploadIfMissing and GetSetting("ConfigManager", "AutoSave") then
				Cfg.Save(true)
			elseif not silent then
				local best, wasFromSharedOrLegacy = Cfg.PickBestCandidate(true)
				if best and Cfg.ApplyTable(best.Cfg, best.Raw, false, wasFromSharedOrLegacy) then
					return true
				end
				UI.PushNotification("Cloud", L().ConfigCloudMissing, false, true)
			end
			return false
		end
		if not silent then
			local best, wasFromSharedOrLegacy = Cfg.PickBestCandidate(true)
			if best and Cfg.ApplyTable(best.Cfg, best.Raw, false, wasFromSharedOrLegacy) then
				return true
			end
			UI.PushNotification("Cloud", L().ConfigCloudErr, false, true)
		end
		return false
	end

	local cfg, cleanRaw = Cfg.DecodeConfigPayload(resp.payload)
	if not cfg then
		if not silent then UI.PushNotification("Cloud", L().ConfigImportErr, false, true) end
		return false
	end

	if onlyIfNewer then
		local curMeta = { SavedAt = State.LastSavedAt or 0, WriteSeq = State.LastWriteSeq or 0 }
		if not Cfg.IsNewerConfig(cfg, curMeta) then
			State.LastCloudRaw = cleanRaw
			return true
		end
	end

	State.LastCloudRaw = cleanRaw
	local applied = Cfg.ApplyTable(cfg, cleanRaw, true, false)
	if applied then
		Cfg.Save(true, true, cfg.SavedAt, cfg.WriteSeq, true)
		if not silent then
			UI.PushNotification("Cloud", L().ConfigCloudLoaded, true, true)
		end
		return true
	end
	return false
end

function Cfg.Save(silent, skipSharedWrite, overrideSavedAt, overrideSeq, skipCloud)
	if State.Unloaded then return false end
	local cfgObj = Cfg.SerializeConfig(overrideSavedAt, overrideSeq)
	local ok, json = pcall(function()
		return HttpService:JSONEncode(cfgObj)
	end)
	if not ok or not json then return false end

	pcall(function()
		LocalPlayer:SetAttribute(Cfg.Attr, json)
	end)
	local bank = Cfg.GetMemoryBank()
	if bank then
		bank[Cfg.File] = json
	end
	local diskOk = Cfg.WriteDiskFile(Cfg.File, json)

	if not skipSharedWrite and GetSetting("ConfigManager", "SharedSync") then
		pcall(function()
			LocalPlayer:SetAttribute(Cfg.SharedAttr, json)
		end)
		if bank then
			bank[Cfg.SharedFile] = json
		end
		Cfg.WriteDiskFile(Cfg.SharedFile, json)
	end

	State.LastSavedAt = cfgObj.SavedAt
	State.LastWriteSeq = cfgObj.WriteSeq
	State.LastSyncedRaw = json
	State.ConfigDirty = false

	local useCloud = (not skipCloud) and GetSetting("ConfigManager", "CloudSync")
	if useCloud then
		task.spawn(function()
			Cfg.SaveCloud(json, cfgObj, silent)
		end)
	end

	if not silent then
		if useCloud then
			if diskOk then
				UI.PushNotification("Config", L().ConfigSaved, true, true)
			end
		elseif not diskOk then
			UI.PushNotification("Config", L().ConfigSavedMemory, false, true)
		else
			UI.PushNotification("Config", L().ConfigSaved, true, true)
		end
	end
	return true
end

Cfg.ScheduleAutoSave = function(immediate)
	State.ConfigDirty = true
	if State.Unloaded or State.IsLoadingConfig or not GetSetting("ConfigManager", "AutoSave") then return end
	State.AutoSaveSerial += 1
	if immediate then
		Cfg.Save(true)
		return
	end
	local serial = State.AutoSaveSerial
	task.delay(0.25, function()
		if not State.Unloaded and not State.IsLoadingConfig and State.AutoSaveSerial == serial and GetSetting("ConfigManager", "AutoSave") then
			Cfg.Save(true)
		end
	end)
end

function Cfg.CollectCandidates(relName, attrName, requireOwner)
	local found = {}
	local bank = Cfg.GetMemoryBank()
	local sources = {
		Cfg.TryReadDisk(Cfg.Folder .. "/" .. relName),
		Cfg.TryReadDisk(relName),
		bank and bank[relName] or nil,
		attrName and LocalPlayer:GetAttribute(attrName) or nil,
	}
	for _, raw in ipairs(sources) do
		local cfg, cleanRaw = Cfg.DecodeConfigPayload(raw)
		if cfg and (not requireOwner or Cfg.IsPersonalOwnerMatch(cfg)) then
			table.insert(found, { Cfg = cfg, Raw = cleanRaw })
		end
	end
	return found
end

function Cfg.PickBestCandidate(respectCurrentSharedSetting)
	local personalList = Cfg.CollectCandidates(Cfg.File, Cfg.Attr, true)
	local bestPersonal = nil
	for _, item in ipairs(personalList) do
		if not bestPersonal or Cfg.IsNewerConfig(item.Cfg, bestPersonal.Cfg) then
			bestPersonal = item
		end
	end

	local sharedInPersonal = bestPersonal
		and bestPersonal.Cfg.Modules
		and bestPersonal.Cfg.Modules.ConfigManager
		and bestPersonal.Cfg.Modules.ConfigManager.Settings
		and bestPersonal.Cfg.Modules.ConfigManager.Settings.SharedSync
	local allowShared = (GetSetting("ConfigManager", "SharedSync") == true)
	if not respectCurrentSharedSetting and type(sharedInPersonal) == "boolean" then
		allowShared = sharedInPersonal
	end

	local bestShared = nil
	if allowShared then
		local sharedList = Cfg.CollectCandidates(Cfg.SharedFile, Cfg.SharedAttr, false)
		for _, item in ipairs(sharedList) do
			if not bestShared or Cfg.IsNewerConfig(item.Cfg, bestShared.Cfg) then
				bestShared = item
			end
		end
	end

	if bestPersonal and bestShared then
		if Cfg.IsNewerConfig(bestShared.Cfg, bestPersonal.Cfg) then
			return bestShared, true
		end
		return bestPersonal, false
	elseif bestPersonal then
		return bestPersonal, false
	elseif bestShared then
		return bestShared, true
	end

	local legacyList = Cfg.CollectCandidates(Cfg.LegacyFile, nil, true)
	local bestLegacy = nil
	for _, item in ipairs(legacyList) do
		if not bestLegacy or Cfg.IsNewerConfig(item.Cfg, bestLegacy.Cfg) then
			bestLegacy = item
		end
	end
	return bestLegacy, bestLegacy ~= nil
end

function Cfg.ApplyTable(cfg, raw, silent, fromLiveSync)
	if State.Unloaded or type(cfg) ~= "table" then return false end
	State.IsLoadingConfig = true

	local okApply, applyErr = pcall(function()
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
			local vpReady = UI.ScreenGui and UI.ScreenGui.AbsoluteSize.X >= 300 and UI.ScreenGui.AbsoluteSize.Y >= 200
			State.PendingHudPositions = (not vpReady) and {} or nil
			for k, arr in pairs(cfg.HUD) do
				local frame = UI.HUDWidgets[k]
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
								s.Value = Cfg.ValidateSettingValue(s, savedV)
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
						UI.ToggleModule(mod.Id, mCfg.Enabled, true)
					end
				end
			end
		end

		if type(cfg.Friends) == "table" then
			table.clear(State.Friends)
			for k, v in pairs(cfg.Friends) do
				local nick = (type(v) == "string" and v ~= "") and v or (type(k) == "string" and k or nil)
				if nick then
					local clean = nick:match("^%s*(.-)%s*$") or nick
					if clean ~= "" then
						State.Friends[string.lower(clean)] = clean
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
				UI.SyncRuntimeSetting(mod, s, true, true)
			end
		end
	end)

	State.IsLoadingConfig = false
	if not okApply then
		warn("[HunterDLS Config] Apply error:", applyErr)
		return false
	end

	if TargetSys.RefreshFriendsUI then TargetSys.RefreshFriendsUI() end

	for _, entry in pairs(UI.CardCache) do
		for _, cb in ipairs(entry.SyncCallbacks) do cb() end
		if entry.BindBtn then
			local m = Modules[entry.ModId]
			local bt = (m and m.Keybind) and m.Keybind.Name or L().None
			entry.BindBtn.Text = bt
			local bsz = TextService:GetTextSize(bt, 9, Enum.Font.GothamMedium, Vector2.new(120, 18))
			entry.BindBtn.Size = UDim2.fromOffset(math.clamp(math.ceil(bsz.X) + 16, 44, 76), 19)
		end
	end

	UI.ApplyLanguage()
	UI.ApplyTheme()
	UI.RefreshArrayList()

	State.LastSavedAt = cfg.SavedAt or os.time()
	State.LastWriteSeq = tonumber(cfg.WriteSeq) or 0
	State.WriteSeq = math.max(State.WriteSeq or 0, State.LastWriteSeq)
	State.LastSyncedRaw = raw
	State.ConfigDirty = false

	if fromLiveSync then
		Cfg.Save(true, true, cfg.SavedAt, cfg.WriteSeq, true)
	end

	if not silent then
		UI.PushNotification("Config", L().ConfigLoaded, true, true)
	end
	return true
end

function Cfg.Load(silent, respectSharedFlag)
	if State.Unloaded then return false end
	if not silent and GetSetting("ConfigManager", "CloudSync") then
		task.spawn(function()
			Cfg.LoadCloud(false, false, false)
		end)
		return true
	end
	local best, wasFromSharedOrLegacy = Cfg.PickBestCandidate(respectSharedFlag)
	if not best then
		if not silent then UI.PushNotification("Config", L().ConfigMissing, false, true) end
		return false
	end
	return Cfg.ApplyTable(best.Cfg, best.Raw, silent, wasFromSharedOrLegacy)
end

function Cfg.GetClipboardWriter()
	if typeof(setclipboard) == "function" then return setclipboard end
	if typeof(toclipboard) == "function" then return toclipboard end
	if typeof(setrbxclipboard) == "function" then return setrbxclipboard end
	if type(syn) == "table" and typeof(syn.write_clipboard) == "function" then return syn.write_clipboard end
	if type(Clipboard) == "table" and typeof(Clipboard.set) == "function" then return Clipboard.set end
	return nil
end

function Cfg.GetClipboardReader()
	if typeof(getclipboard) == "function" then return getclipboard end
	if typeof(readclipboard) == "function" then return readclipboard end
	if typeof(get_clipboard) == "function" then return get_clipboard end
	if typeof(getrbxclipboard) == "function" then return getrbxclipboard end
	if type(syn) == "table" and typeof(syn.read_clipboard) == "function" then return syn.read_clipboard end
	if type(Clipboard) == "table" and typeof(Clipboard.get) == "function" then return Clipboard.get end
	return nil
end

function Cfg.GetCodeSetting()
	local m = Modules.ConfigManager
	if not m then return nil end
	for _, s in ipairs(m.Settings) do
		if s.Key == "ConfigCode" then return s end
	end
	return nil
end

function Cfg.SetCodeBoxText(text, selectAll)
	local s = Cfg.GetCodeSetting()
	if not s then return end
	s.Value = text or ""
	s._userEdited = false
	if s._box and s._box.Parent then
		s._settingProgrammatic = true
		s._box.Text = s.Value
		s._settingProgrammatic = false
		if selectAll and #s.Value > 0 then
			pcall(function()
				s._box:CaptureFocus()
				s._box.SelectionStart = 1
				s._box.CursorPosition = #s.Value + 1
			end)
		end
	end
end

function Cfg.ExportClipboard()
	local ok, json = pcall(function()
		return HttpService:JSONEncode(Cfg.SerializeConfig())
	end)
	if not ok or not json then return false end
	local payload = Cfg.ClipPrefix .. json
	local copyFn = Cfg.GetClipboardWriter()
	local okCopy = copyFn and pcall(copyFn, payload) or false
	Cfg.SetCodeBoxText(payload, not okCopy)
	if okCopy then
		UI.PushNotification("Config", L().ConfigCopied, true, true)
		return true
	end
	UI.PushNotification("Config", L().ConfigCodeBoxReady, true, true)
	return true
end

function Cfg.ImportClipboard()
	local codeSetting = Cfg.GetCodeSetting()
	local boxText = codeSetting and tostring(codeSetting.Value or "") or ""
	local readFn = Cfg.GetClipboardReader()
	local cfg, cleanRaw = nil, nil

	if codeSetting and codeSetting._userEdited and #boxText > 2 then
		cfg, cleanRaw = Cfg.DecodeConfigPayload(boxText)
	end

	if not cfg and readFn then
		local okRead, clipText = pcall(readFn)
		if okRead and type(clipText) == "string" then
			cfg, cleanRaw = Cfg.DecodeConfigPayload(clipText)
		end
	end

	if not cfg and #boxText > 2 then
		cfg, cleanRaw = Cfg.DecodeConfigPayload(boxText)
	end

	if not cfg then
		if not readFn and #boxText <= 2 then
			if codeSetting and codeSetting._box and codeSetting._box.Parent then
				pcall(function() codeSetting._box:CaptureFocus() end)
			end
			UI.PushNotification("Config", L().ConfigPastePrompt, false, true)
		else
			UI.PushNotification("Config", L().ConfigImportErr, false, true)
		end
		return false
	end

	if GetSetting("ConfigManager", "NickLock") and not Cfg.IsPersonalOwnerMatch(cfg) then
		UI.PushNotification("Config", L().ConfigWrongOwner, false, true)
		return false
	end

	if Cfg.ApplyTable(cfg, cleanRaw, true, false) then
		if codeSetting then codeSetting._userEdited = false end
		Cfg.Save(true)
		UI.PushNotification("Config", L().ConfigImported, true, true)
		return true
	end
	UI.PushNotification("Config", L().ConfigImportErr, false, true)
	return false
end

function Cfg.ResetAll()
	State.IsLoadingConfig = true
	for _, mod in ipairs(ModuleOrder) do
		for _, s in ipairs(mod.Settings) do
			s.Value = s.DefaultValue
			s._userEdited = false
		end
		mod.Keybind = mod.DefaultKeybind
		if not mod.IsAction and not mod.HideToggle then
			UI.ToggleModule(mod.Id, mod.DefaultEnabled, true)
		end
	end
	State.ThemeIndex = 1
	State.Lang = "RU"
	table.clear(State.Friends)
	if TargetSys.RefreshFriendsUI then TargetSys.RefreshFriendsUI() end
	for _, mod in ipairs(ModuleOrder) do
		for _, s in ipairs(mod.Settings) do
			UI.SyncRuntimeSetting(mod, s, true, true)
		end
	end
	State.IsLoadingConfig = false

	if TargetSys.RefreshFriendsUI then TargetSys.RefreshFriendsUI() end

	for _, entry in pairs(UI.CardCache) do
		for _, cb in ipairs(entry.SyncCallbacks) do cb() end
		if entry.BindBtn then
			local m = Modules[entry.ModId]
			local bt = (m and m.Keybind) and m.Keybind.Name or L().None
			entry.BindBtn.Text = bt
			local bsz = TextService:GetTextSize(bt, 9, Enum.Font.GothamMedium, Vector2.new(120, 18))
			entry.BindBtn.Size = UDim2.fromOffset(math.clamp(math.ceil(bsz.X) + 16, 44, 76), 19)
		end
	end
	UI.ApplyLanguage()
	UI.ApplyTheme()
	UI.RefreshArrayList()
	Cfg.Save(true)
	UI.PushNotification("Config", L().ConfigResetAll, true, true)
end

function Restore.Lighting()
	if State.SavedLighting then
		Lighting.Brightness = State.SavedLighting.Brightness
		Lighting.ClockTime = State.SavedLighting.ClockTime
		Lighting.GlobalShadows = State.SavedLighting.GlobalShadows
		Lighting.Ambient = State.SavedLighting.Ambient
		Lighting.OutdoorAmbient = State.SavedLighting.OutdoorAmbient
		State.SavedLighting = nil
	end
end

function Restore.Fog()
	if State.SavedFogEnd ~= nil then
		Lighting.FogEnd = State.SavedFogEnd
		State.SavedFogEnd = nil
	end
end

function Restore.ClockTime()
	if State.SavedClockTime ~= nil then
		Lighting.ClockTime = State.SavedClockTime
		State.SavedClockTime = nil
	end
end

function Restore.CameraMode()
	if State.SavedCamera then
		LocalPlayer.CameraMode = State.SavedCamera.CameraMode
		LocalPlayer.CameraMaxZoomDistance = State.SavedCamera.CameraMaxZoomDistance
		State.SavedCamera = nil
	end
end

function Spin.RestoreAutoRotate()
	local hum = State.LocalHum
	if hum and hum.Parent and State.SavedAutoRotate ~= nil then
		hum.AutoRotate = State.SavedAutoRotate
	end
	State.SavedAutoRotate = nil
end

function Spin.GetHorizontalYaw(vec)
	if not vec then return nil end
	if vec.X * vec.X + vec.Z * vec.Z < 1e-6 then return nil end
	return math.atan2(-vec.X, -vec.Z)
end

function Spin.LerpAngle(a, b, alpha)
	local diff = ((b - a + math.pi) % (math.pi * 2)) - math.pi
	return a + diff * alpha
end

function Spin.ApplyRootYaw(root, yaw)
	root.CFrame = CFrame.new(root.Position) * CFrame.Angles(0, yaw, 0)
	local av = root.AssemblyAngularVelocity
	if av.X ~= 0 or av.Y ~= 0 or av.Z ~= 0 then
		root.AssemblyAngularVelocity = Vector3.zero
	end
end

function Spin.IsUnsafe(hum)
	if not hum or not hum.Parent or hum.Health <= 0 or hum.Sit then return true end
	local st = hum:GetState()
	return st == Enum.HumanoidStateType.Climbing
		or st == Enum.HumanoidStateType.Dead
		or st == Enum.HumanoidStateType.Ragdoll
		or st == Enum.HumanoidStateType.FallingDown
end

function Spin.IsPaused(now)
	if not GetSetting("SpinBot", "PauseOnFire") then return false end
	if not State.MenuOpen and not UserInputService:GetFocusedTextBox() and UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
		return true
	end
	return (now - State.LastShot) < 0.14
end

function Spin.ComputeNormalYaw(hum, dt)
	local camYaw = Camera and Spin.GetHorizontalYaw(Camera.CFrame.LookVector) or nil
	local camDist = Camera and (Camera.CFrame.Position - Camera.Focus.Position).Magnitude or 99
	local firstPerson = camDist < 1.5
	local shiftLock = UserInputService.MouseBehavior == Enum.MouseBehavior.LockCenter
	local shooting = Spin.IsPaused(os.clock())
	local aimLocked = Modules.AimAssist.Enabled and State.LockedTarget ~= nil

	if (firstPerson or shiftLock or shooting or aimLocked) and camYaw then
		State.SpinNormalYaw = camYaw
		return camYaw
	end

	local moveYaw = hum and Spin.GetHorizontalYaw(hum.MoveDirection) or nil
	if moveYaw then
		local alpha = math.clamp((dt or 0.016) * 18, 0.18, 1)
		State.SpinNormalYaw = Spin.LerpAngle(State.SpinNormalYaw, moveYaw, alpha)
	end
	return State.SpinNormalYaw
end

function Restore.FlyConstraints()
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

function Restore.Trail()
	if State.TrailObj then pcall(function() State.TrailObj:Destroy() end); State.TrailObj = nil end
	if State.TrailAtt0 then pcall(function() State.TrailAtt0:Destroy() end); State.TrailAtt0 = nil end
	if State.TrailAtt1 then pcall(function() State.TrailAtt1:Destroy() end); State.TrailAtt1 = nil end
end

function Restore.NoClip()
	for part, orig in pairs(State.NoClipSavedCollide) do
		if part and part.Parent and part:IsA("BasePart") then
			part.CanCollide = orig
		end
		State.NoClipSavedCollide[part] = nil
	end
end

function Restore.WorldAmbience()
	if not Modules.WorldAmbience.Enabled then
		UI.WorldCC.Enabled = false
		Restore.ClockTime()
		return
	end
	if State.SavedClockTime == nil then
		State.SavedClockTime = Lighting.ClockTime
	end
	Lighting.ClockTime = GetSetting("WorldAmbience", "ClockTime") or 20
	UI.WorldCC.Enabled = true
	UI.WorldCC.Saturation = GetSetting("WorldAmbience", "Saturation") or 0.2
	UI.WorldCC.Contrast = GetSetting("WorldAmbience", "Contrast") or 0.1
	local preset = GetSetting("WorldAmbience", "Preset") or "CyberBlue"
	if preset == "CyberBlue" then
		UI.WorldCC.TintColor = Color3.fromRGB(220, 236, 255)
	elseif preset == "NightViolet" then
		UI.WorldCC.TintColor = Color3.fromRGB(234, 220, 255)
	elseif preset == "WarmSunset" then
		UI.WorldCC.TintColor = Color3.fromRGB(255, 234, 214)
	else
		UI.WorldCC.TintColor = Color3.fromRGB(255, 255, 255)
	end
end

UI.ApplyTheme = function()
	if State.Unloaded then return end
	local th = Theme()
	local hex = string.format("#%02X%02X%02X", math.floor(th.Bright.R * 255), math.floor(th.Bright.G * 255), math.floor(th.Bright.B * 255))
	UI.LogoTitle.Text = string.format('Hunter<font color="%s">DLS</font>', hex)
	UI.BrandHex.SetColor(th.Accent)
	UI.WatermarkLogo.SetColor(th.Accent)

	Tween(UI.MeshWashTop, { BackgroundColor3 = th.Glow }, 0.24)
	Tween(UI.MeshWashBottom, { BackgroundColor3 = th.Bright }, 0.24)
	Tween(UI.ThemeDot, { BackgroundColor3 = th.Bright }, 0.20)
	Tween(UI.LangPill, { TextColor3 = th.Bright }, 0.20)
	UI.AvatarBadge.BackgroundColor3 = th.Dark
	UI.AvatarMonogram.TextColor3 = th.Bright
	UI.ThemePillText.Text = L().ThemePrefix .. th.Short
	UI.CardsScroll.ScrollBarImageColor3 = th.Accent
	UI.TargetHPFill.BackgroundColor3 = th.Bright
	UI.FOVCircle.BackgroundColor3 = th.Accent
	UI.FOVStroke.Color = th.Bright
	Tween(UI.NavActivePill, { BackgroundColor3 = th.Dark }, 0.20)
	Tween(UI.NavActiveBar, { BackgroundColor3 = th.Bright }, 0.20)

	PruneGlassBorders()
	for _, gb in ipairs(State.GlassBorders) do
		if gb.IsAccent and gb.Stroke and gb.Stroke.Parent then
			Tween(gb.Stroke, { Color = th.Bright }, 0.20)
		end
	end

	for cat, nav in pairs(UI.NavButtons) do
		local active = (cat == State.ActiveCategory)
		nav.Icon.SetColor(active and th.Bright or Glass.TextSecondary)
		Tween(nav.Dot, { BackgroundColor3 = th.Bright }, 0.18)
	end

	for modId, vis in pairs(UI.CardCache) do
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

	UI.RefreshArrayList()
end

function UI.GetSettingLabel(s)
	if State.Lang == "RU" and s.LabelRu then return s.LabelRu end
	return s.Label
end

function UI.GetModuleDesc(mod)
	if State.Lang == "RU" and mod.DescRu then return mod.DescRu end
	return mod.Desc
end

UI.ApplyLanguage = function()
	if State.Unloaded then return end
	local loc = L()
	UI.LangPill.Text = State.Lang
	UI.SearchBox.PlaceholderText = loc.Search
	UI.ThemePillText.Text = loc.ThemePrefix .. Theme().Short
	UI.RadarLbl.Text = loc.Radar

	for catKey, nav in pairs(UI.NavButtons) do
		nav.Label.Text = loc.Categories[catKey] or catKey
	end
	if Modules.LayoutMode then
		for _, s in ipairs(Modules.LayoutMode.Settings) do
			if s.Key == "Language" then s.Value = State.Lang end
		end
	end

	for modId, entry in pairs(UI.CardCache) do
		local mod = Modules[modId]
		if mod then
			entry.DescLbl.Text = UI.GetModuleDesc(mod)
			if entry.BindBtn and State.ListeningBindFor ~= modId then
				entry.BindBtn.Text = mod.Keybind and mod.Keybind.Name or loc.None
			end
			for _, langCb in ipairs(entry.LangUpdaters) do
				langCb()
			end
		end
	end

	UI.RenderCards()
end

function UI.RefreshFOVCircle()
	local showPlayerFov = Modules.AimAssist and Modules.AimAssist.Enabled and GetSetting("AimAssist", "ShowFOV")
	local showBotFov = Modules.BotAim and Modules.BotAim.Enabled and GetSetting("BotAim", "ShowFOV")
	UI.FOVCircle.Visible = (showPlayerFov or showBotFov) and true or false
	local rad = showPlayerFov and (GetSetting("AimAssist", "FOV") or 180) or (GetSetting("BotAim", "FOV") or 240)
	UI.FOVCircle.Size = UDim2.fromOffset(rad * 2, rad * 2)
	UI.FOVCircle.BackgroundTransparency = (showPlayerFov and GetSetting("AimAssist", "FOVFill")) and 0.90 or 1
end

UI.ToggleModule = function(modId, forceState, silent)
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
		if not silent then UI.PushNotification("ClearBuilds", loc.Cleared, true) end
		return
	elseif modId == "UnloadClient" then
		UI.Unload()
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
		UI.RefreshFOVCircle()
	elseif modId == "BotAim" then
		State.LockedBot = nil
		State.AimSmoothedLook = nil
		State.AimLastTarget = nil
		UI.RefreshFOVCircle()
	elseif modId == "BotKill" and not mod.Enabled then
		State.LockedBot = nil
		if State.BotKillMoving and State.LocalHum and State.LocalHum.Parent and State.LocalRoot then
			pcall(function() State.LocalHum:MoveTo(State.LocalRoot.Position) end)
		end
		State.BotKillMoving = false
		State.AimSmoothedLook = nil
		State.AimLastTarget = nil
	elseif modId == "Target3DRing" and not mod.Enabled then
		UI.Set3DRingVisible(false)
	elseif modId == "ChinaHat" and not mod.Enabled then
		UI.SetChinaHatVisible(false)
	elseif modId == "MotionTrail" and not mod.Enabled then
		Restore.Trail()
	elseif modId == "WorldAmbience" then
		Restore.WorldAmbience()
	elseif modId == "CustomCrosshair" and not mod.Enabled then
		for i = 1, 4 do UI.CrosshairLines[i].Visible = false end
		UI.CrosshairDot.Visible = false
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
			Restore.Lighting()
		end
	elseif modId == "NoFog" then
		if mod.Enabled then
			if State.SavedFogEnd == nil then State.SavedFogEnd = Lighting.FogEnd end
			Lighting.FogEnd = 100000
		else
			Restore.Fog()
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
			Restore.CameraMode()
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
				State.SpinNormalYaw = Spin.GetHorizontalYaw(root.CFrame.LookVector) or 0
				State.SpinAngle = State.SpinNormalYaw
				State.SpinAppliedYaw = State.SpinNormalYaw
			end
			if hum and State.SavedAutoRotate == nil then
				State.SavedAutoRotate = hum.AutoRotate
			end
			if hum then hum.AutoRotate = false end
		else
			Spin.RestoreAutoRotate()
			if root and root.Parent and hum and not Spin.IsUnsafe(hum) then
				Spin.ApplyRootYaw(root, State.SpinNormalYaw)
			end
		end
	elseif modId == "Fly" and not mod.Enabled then
		Restore.FlyConstraints()
	elseif modId == "NoClip" and not mod.Enabled then
		Restore.NoClip()
	elseif modId == "WatermarkHUD" then
		UI.WatermarkHUD.Visible = mod.Enabled
	elseif modId == "TargetHUD" then
		if not mod.Enabled then UI.TargetHUD.Visible = false end
	elseif modId == "CoordsHud" then
		UI.CoordsHUD.Visible = mod.Enabled
	elseif modId == "KeyStrokes" then
		UI.KeyStrokesHUD.Visible = mod.Enabled
	elseif modId == "RadarHUD" then
		UI.RadarHUD.Visible = mod.Enabled
	elseif modId == "MenuBlur" then
		if State.MenuOpen and mod.Enabled then
			UI.MenuBlur.Enabled = true
			TweenSlot("MenuBlur", UI.MenuBlur, { Size = GetSetting("MenuBlur", "BlurSize") or 18 }, 0.2)
		else
			TweenSlot("MenuBlur", UI.MenuBlur, { Size = 0 }, 0.16)
		end
	end

	local vis = UI.CardCache[modId]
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

	UI.RefreshArrayList()
	if not silent then
		if modId ~= "Notifications" then
			UI.PushNotification(mod.Name, mod.Enabled and loc.Enabled or loc.Disabled, mod.Enabled)
		end
		Cfg.ScheduleAutoSave()
	end
end

UI.SyncRuntimeSetting = function(mod, setting, skipSave, skipRender)
	if mod.Id == "AimAssist" or mod.Id == "BotAim" then
		UI.RefreshFOVCircle()
	elseif mod.Id == "CameraFOV" and Modules.CameraFOV.Enabled and Camera then
		Camera.FieldOfView = setting.Value
	elseif mod.Id == "WorldAmbience" then
		Restore.WorldAmbience()
	elseif mod.Id == "MenuBlur" and setting.Key == "BlurSize" and State.MenuOpen and Modules.MenuBlur.Enabled then
		UI.MenuBlur.Size = setting.Value
	elseif mod.Id == "LayoutMode" then
		if setting.Key == "Language" then
			State.Lang = setting.Value
			if not skipRender then UI.ApplyLanguage() end
		elseif setting.Key == "Columns" then
			if not skipRender then UI.RenderCards() end
		elseif setting.Key == "Theme" then
			for idx, thEntry in ipairs(Themes) do
				if thEntry.Short == setting.Value then
					State.ThemeIndex = idx
					if not skipRender then UI.ApplyTheme() end
					break
				end
			end
		end
	elseif mod.Id == "ConfigManager" and setting.Key == "AutoSave" and setting.Value and not skipSave then
		Cfg.Save(true)
		return
	end
	if not skipSave then
		Cfg.ScheduleAutoSave(false)
	end
end

function UI.BuildInlineSettings(mod, bodyFrame, themeUpdaters, langUpdaters, syncCallbacks, onHeightChanged)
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
			elseif s.Type == "TextBox" then
				h += 30 + 8
			elseif s.Type == "Info" then
				h += 22 + 8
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
			lbl.Text = UI.GetSettingLabel(setting)
			lbl.ZIndex = 15
			lbl.Parent = row
			table.insert(langUpdaters, function() lbl.Text = UI.GetSettingLabel(setting) end)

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
				UI.SyncRuntimeSetting(mod, setting)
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
					Cfg.ScheduleAutoSave(true)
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
			lbl.Text = UI.GetSettingLabel(setting)
			lbl.ZIndex = 15
			lbl.Parent = row
			table.insert(langUpdaters, function() lbl.Text = UI.GetSettingLabel(setting) end)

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
					UI.SyncRuntimeSetting(mod, setting)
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
			lbl.Text = UI.GetSettingLabel(setting)
			lbl.ZIndex = 15
			lbl.Parent = row
			table.insert(langUpdaters, function() lbl.Text = UI.GetSettingLabel(setting) end)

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
				UI.SyncRuntimeSetting(mod, setting)
			end))

		elseif setting.Type == "TextBox" then
			local boxWrap = Instance.new("Frame")
			boxWrap.LayoutOrder = idx
			boxWrap.Size = UDim2.new(1, 0, 0, 30)
			boxWrap.BackgroundColor3 = Glass.ControlBg
			boxWrap.BackgroundTransparency = 0.08
			boxWrap.ClipsDescendants = true
			boxWrap.ZIndex = 14
			boxWrap.Parent = bodyFrame
			AddCorner(boxWrap, 8)

			local boxSt = Instance.new("UIStroke")
			boxSt.Thickness = 1
			boxSt.Color = Glass.Border
			boxSt.Transparency = 0.72
			boxSt.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			boxSt.Parent = boxWrap

			local tb = Instance.new("TextBox")
			tb.Position = UDim2.fromOffset(10, 0)
			tb.Size = UDim2.new(1, -20, 1, 0)
			tb.BackgroundTransparency = 1
			tb.ClearTextOnFocus = false
			tb.Font = Enum.Font.Code
			tb.TextSize = 10
			tb.TextColor3 = Glass.TextPrimary
			tb.PlaceholderColor3 = Glass.TextMuted
			tb.TextXAlignment = Enum.TextXAlignment.Left
			tb.Text = tostring(setting.Value or "")
			tb.PlaceholderText = (State.Lang == "RU" and setting.PlaceholderRu) or setting.Placeholder or ""
			tb.ZIndex = 15
			tb.Parent = boxWrap
			setting._box = tb

			table.insert(langUpdaters, function()
				tb.PlaceholderText = (State.Lang == "RU" and setting.PlaceholderRu) or setting.Placeholder or ""
			end)
			table.insert(syncCallbacks, function()
				setting._settingProgrammatic = true
				tb.Text = tostring(setting.Value or "")
				setting._settingProgrammatic = false
			end)

			Track(tb.Focused:Connect(function()
				Tween(boxSt, { Color = Theme().Bright, Transparency = 0.35 }, 0.12)
			end))
			Track(tb.FocusLost:Connect(function()
				Tween(boxSt, { Color = Glass.Border, Transparency = 0.72 }, 0.12)
			end))
			Track(tb:GetPropertyChangedSignal("Text"):Connect(function()
				if setting._settingProgrammatic then return end
				setting.Value = tb.Text
				setting._userEdited = true
			end))

		elseif setting.Type == "Info" then
			local infoLbl = Instance.new("TextLabel")
			infoLbl.LayoutOrder = idx
			infoLbl.Size = UDim2.new(1, 0, 0, 22)
			infoLbl.BackgroundTransparency = 1
			infoLbl.Font = Enum.Font.GothamMedium
			infoLbl.TextSize = 10
			infoLbl.TextColor3 = Glass.TextSecondary
			infoLbl.TextXAlignment = Enum.TextXAlignment.Left
			infoLbl.TextTruncate = Enum.TextTruncate.AtEnd
			infoLbl.ZIndex = 15
			infoLbl.Parent = bodyFrame

			local function SyncInfo()
				local prefix = UI.GetSettingLabel(setting)
				if mod.Id == "Friends" and TargetSys.GetFriendsDisplayText then
					infoLbl.Text = prefix .. ": " .. TargetSys.GetFriendsDisplayText()
				else
					infoLbl.Text = prefix .. ": " .. tostring(setting.Value or "")
				end
			end
			SyncInfo()
			table.insert(langUpdaters, SyncInfo)
			table.insert(syncCallbacks, SyncInfo)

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
			btn.Text = UI.GetSettingLabel(setting)
			btn.ZIndex = 15
			btn.Parent = bodyFrame
			AddCorner(btn, 8)
			table.insert(langUpdaters, function() btn.Text = UI.GetSettingLabel(setting) end)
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
					Cfg.Save(false)
				elseif setting.ActionId == "Load" then
					Cfg.Load(false, true)
				elseif setting.ActionId == "Export" then
					Cfg.ExportClipboard()
				elseif setting.ActionId == "Import" then
					Cfg.ImportClipboard()
				elseif setting.ActionId == "ResetAll" then
					Cfg.ResetAll()
				elseif setting.ActionId == "AddFriend" then
					TargetSys.AddFriendFromUI()
				elseif setting.ActionId == "RemoveFriend" then
					TargetSys.RemoveFriendFromUI()
				elseif setting.ActionId == "ClearFriends" then
					TargetSys.ClearFriends()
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
				UI.SyncRuntimeSetting(mod, s)
			end
			mod.Keybind = mod.DefaultKeybind
			for _, cb in ipairs(syncCallbacks) do cb() end
			local vis = UI.CardCache[mod.Id]
			if vis and vis.BindBtn then
				vis.BindBtn.Text = mod.Keybind and mod.Keybind.Name or L().None
				vis.BindBtn.TextColor3 = Glass.TextSecondary
			end
			UI.PushNotification(mod.Name, L().ResetDone, true)
			Cfg.ScheduleAutoSave(true)
		end))
	end

	return ComputeBodyHeight
end

-- Build & cache each module card ONCE (O(1) visibility toggling on category switch & search!)
UI.HEADER_H = 76
function UI.EnsureCard(mod)
	if UI.CardCache[mod.Id] then return UI.CardCache[mod.Id] end
	local th = Theme()
	local loc = L()
	local hasSettings = (#mod.Settings > 0)
	local isExpanded = hasSettings and (State.ExpandedModules[mod.Id] == true)

	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, 0, 0, UI.HEADER_H)
	card.BackgroundColor3 = mod.Enabled and Glass.CardActiveBg or Glass.CardBg
	card.ClipsDescendants = true
	card.ZIndex = 12
	card.Parent = UI.CardPark
	local stroke, borderEntry = ApplyLiquidGlass(card, 0.18, 13, mod.Enabled, "card")

	-- Subtle active left accent bar
	local activeGlow = Instance.new("Frame")
	activeGlow.AnchorPoint = Vector2.new(0, 0.5)
	activeGlow.Position = UDim2.new(0, 0, 0, UI.HEADER_H * 0.5)
	activeGlow.Size = UDim2.fromOffset(3, 30)
	activeGlow.BackgroundColor3 = th.Bright
	activeGlow.BackgroundTransparency = mod.Enabled and 0.15 or 1
	activeGlow.BorderSizePixel = 0
	activeGlow.ZIndex = 14
	activeGlow.Parent = card
	AddCorner(activeGlow, 99)

	local headerFrame = Instance.new("Frame")
	headerFrame.Size = UDim2.new(1, 0, 0, UI.HEADER_H)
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
	descLbl.Text = UI.GetModuleDesc(mod)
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
			if prevId and UI.CardCache[prevId] and UI.CardCache[prevId].BindBtn then
				local pm = Modules[prevId]
				UI.CardCache[prevId].BindBtn.Text = (pm and pm.Keybind) and pm.Keybind.Name or L().None
				UI.CardCache[prevId].BindBtn.TextColor3 = Glass.TextSecondary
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
			if exp then UI.PushNotification(mod.Name, L().NoSettings, false) end
			return
		end
		isExpanded = exp
		State.ExpandedModules[mod.Id] = exp or nil

		if exp and not settingsBody then
			settingsBody = Instance.new("Frame")
			settingsBody.Position = UDim2.fromOffset(0, UI.HEADER_H)
			settingsBody.Size = UDim2.new(1, 0, 0, 0)
			settingsBody.BackgroundTransparency = 1
			settingsBody.ClipsDescendants = true
			settingsBody.ZIndex = 14
			settingsBody.Parent = card

			computeBodyH = UI.BuildInlineSettings(mod, settingsBody, themeUpdaters, langUpdaters, syncCallbacks, function(newBodyH)
				currentBodyH = newBodyH
				if isExpanded then
					TweenSlot("Card_" .. mod.Id, card, { Size = UDim2.new(1, 0, 0, UI.HEADER_H + newBodyH) }, 0.22)
					TweenSlot("Body_" .. mod.Id, settingsBody, { Size = UDim2.new(1, 0, 0, newBodyH) }, 0.22)
				end
			end)
			currentBodyH = computeBodyH()
		end

		local targetH = exp and (UI.HEADER_H + (computeBodyH and computeBodyH() or currentBodyH)) or UI.HEADER_H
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
			UI.ToggleModule(mod.Id)
		end
	end))
	Track(cardHit.MouseButton2Click:Connect(function()
		SetExpanded(not isExpanded, false)
	end))
	if switchBg then
		Track(switchBg.MouseButton1Click:Connect(function() UI.ToggleModule(mod.Id) end))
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
	UI.CardCache[mod.Id] = entry
	return entry
end

UI.RenderCards = function()
	if State.Unloaded then return end

	if TargetSys.RefreshFriendsUI then TargetSys.RefreshFriendsUI() end

	for _, entry in pairs(UI.CardCache) do
		entry.Card.Parent = UI.CardPark
	end

	local oneCol = (GetSetting("LayoutMode", "Columns") == "1-Column")
	if oneCol then
		UI.LeftCol.Size = UDim2.new(1, 0, 0, 0)
		UI.RightCol.Visible = false
	else
		UI.LeftCol.Size = UDim2.new(0.5, -6, 0, 0)
		UI.RightCol.Visible = true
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
	UI.CategoryHeaderLbl.Text = searching and loc.SearchHeader or (loc.Categories[State.ActiveCategory] or State.ActiveCategory)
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
	UI.ModuleCountLbl.Text = string.format("%d %s  •  %s", n, word, loc.CountHint)
	UI.CardsScroll.CanvasPosition = Vector2.zero

	for idx, mod in ipairs(list) do
		local entry = UI.EnsureCard(mod)
		entry.Card.LayoutOrder = idx
		entry.Card.Parent = (oneCol or (idx % 2 == 1)) and UI.LeftCol or UI.RightCol
	end
end

UI.Categories = { "Combat", "Bot", "Visuals", "HUD", "Building", "Movement", "Misc", "Settings" }

function UI.SelectCategory(catName, instant)
	if State.Unloaded then return end
	State.ActiveCategory = catName
	State.SearchQuery = ""
	if UI.SearchBox.Text ~= "" then UI.SearchBox.Text = "" end

	local th = Theme()
	for idx, name in ipairs(UI.Categories) do
		local nav = UI.NavButtons[name]
		if nav then
			local active = (name == catName)
			if active then
				local targetY = (idx - 1) * 38
				if instant then
					UI.NavActivePill.Position = UDim2.fromOffset(0, targetY)
				else
					TweenSlot("NavPill", UI.NavActivePill, { Position = UDim2.fromOffset(0, targetY) }, 0.22, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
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

	UI.RenderCards()
end

for idx, catName in ipairs(UI.Categories) do
	local btn = Instance.new("TextButton")
	btn.LayoutOrder = idx
	btn.Size = UDim2.new(1, 0, 0, 34)
	btn.BackgroundTransparency = 1
	btn.AutoButtonColor = false
	btn.Text = ""
	btn.ZIndex = 13
	btn.Parent = UI.NavListFrame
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
	Track(btn.MouseButton1Click:Connect(function() UI.SelectCategory(catName, false) end))

	UI.NavButtons[catName] = { Button = btn, Icon = vecIcon, Label = lbl, Dot = dot }
end

Track(UI.LangPill.MouseEnter:Connect(function() Tween(UI.LangPill, { BackgroundColor3 = Glass.CardHoverBg }, 0.12) end))
Track(UI.LangPill.MouseLeave:Connect(function() Tween(UI.LangPill, { BackgroundColor3 = Glass.PillBg }, 0.12) end))
Track(UI.LangPill.MouseButton1Click:Connect(function()
	State.Lang = (State.Lang == "RU") and "EN" or "RU"
	UI.ApplyLanguage()
	Cfg.ScheduleAutoSave()
end))

Track(UI.ThemePill.MouseEnter:Connect(function() Tween(UI.ThemePill, { BackgroundColor3 = Glass.CardHoverBg }, 0.12) end))
Track(UI.ThemePill.MouseLeave:Connect(function() Tween(UI.ThemePill, { BackgroundColor3 = Glass.PillBg }, 0.12) end))
Track(UI.ThemePill.MouseButton1Click:Connect(function()
	State.ThemeIndex = (State.ThemeIndex % #Themes) + 1
	UI.ApplyTheme()
	Cfg.ScheduleAutoSave()
end))

Track(UI.SearchBox.Focused:Connect(function()
	Tween(UI.SearchStroke, { Color = Theme().Bright, Transparency = 0.22 }, 0.14)
	Tween(UI.SgStroke, { Color = Theme().Bright }, 0.14)
	Tween(UI.SearchHandle, { BackgroundColor3 = Theme().Bright }, 0.14)
end))
Track(UI.SearchBox.FocusLost:Connect(function()
	Tween(UI.SearchStroke, { Color = Glass.Border, Transparency = 0.68 }, 0.14)
	Tween(UI.SgStroke, { Color = Glass.TextMuted }, 0.14)
	Tween(UI.SearchHandle, { BackgroundColor3 = Glass.TextMuted }, 0.14)
end))
Track(UI.SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
	State.SearchQuery = UI.SearchBox.Text
	UI.RenderCards()
end))

-- ==========================================
-- 8. TARGET DETECTION, HIT TRACKING, AIMASSIST & AUTOSHOT
-- ==========================================
function TargetSys.IsTeammate(player)
	if LocalPlayer.Neutral or player.Neutral then return false end
	if not LocalPlayer.Team or not player.Team then return false end
	return LocalPlayer.Team == player.Team
end

function TargetSys.IsFriend(player)
	if not player or not Modules.Friends or not Modules.Friends.Enabled then return false end
	if State.Friends[string.lower(player.Name)] ~= nil then return true end
	return false
end

function TargetSys.GetFriendsDisplayText()
	local names = {}
	for _, disp in pairs(State.Friends) do
		if type(disp) == "string" and disp ~= "" then
			table.insert(names, disp)
		end
	end
	if #names == 0 then
		return L().FriendEmpty
	end
	table.sort(names, function(a, b) return string.lower(a) < string.lower(b) end)
	return table.concat(names, ", ")
end

function TargetSys.RefreshFriendsUI()
	local entry = UI.CardCache["Friends"]
	if entry and entry.SyncCallbacks then
		for _, cb in ipairs(entry.SyncCallbacks) do cb() end
	end
end

function TargetSys.GetFriendNickSetting()
	local m = Modules.Friends
	if not m then return nil end
	for _, s in ipairs(m.Settings) do
		if s.Key == "FriendNick" then return s end
	end
	return nil
end

function TargetSys.ResolveOnlineNick(query)
	local clean = tostring(query or ""):match("^%s*@?(.-)%s*$") or ""
	if clean == "" then return "" end
	local ql = string.lower(clean)
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LocalPlayer and string.lower(p.Name) == ql then
			return p.Name
		end
	end
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LocalPlayer and (string.sub(string.lower(p.Name), 1, #ql) == ql or string.sub(string.lower(p.DisplayName), 1, #ql) == ql) then
			return p.Name
		end
	end
	return clean
end

function TargetSys.AddFriend(name, silent)
	local resolved = TargetSys.ResolveOnlineNick(name)
	if resolved == "" then
		if not silent then UI.PushNotification("Friends", L().FriendNotFound, false, true) end
		return false
	end
	State.Friends[string.lower(resolved)] = resolved
	if State.LockedTarget and string.lower(State.LockedTarget.Name) == string.lower(resolved) then
		State.LockedTarget = nil
		State.LockedAimPos = nil
		State.LockedTargetPart = nil
	end
	TargetSys.RefreshFriendsUI()
	Cfg.ScheduleAutoSave(true)
	if not silent then UI.PushNotification("Friends", L().FriendAdded .. resolved, true, true) end
	return true
end

function TargetSys.RemoveFriend(name, silent)
	local clean = tostring(name or ""):match("^%s*@?(.-)%s*$") or ""
	if clean == "" then
		if not silent then UI.PushNotification("Friends", L().FriendNotFound, false, true) end
		return false
	end
	local ql = string.lower(clean)
	local removedDisp = nil
	if State.Friends[ql] then
		removedDisp = State.Friends[ql]
		State.Friends[ql] = nil
	else
		for k, v in pairs(State.Friends) do
			if string.sub(k, 1, #ql) == ql then
				removedDisp = v
				State.Friends[k] = nil
				break
			end
		end
	end
	if not removedDisp then
		if not silent then UI.PushNotification("Friends", L().FriendNotFound, false, true) end
		return false
	end
	TargetSys.RefreshFriendsUI()
	Cfg.ScheduleAutoSave(true)
	if not silent then UI.PushNotification("Friends", L().FriendRemoved .. removedDisp, false, true) end
	return true
end

function TargetSys.ClearFriends()
	table.clear(State.Friends)
	TargetSys.RefreshFriendsUI()
	Cfg.ScheduleAutoSave(true)
	UI.PushNotification("Friends", L().FriendCleared, true, true)
end

function TargetSys.ToggleFriend(player)
	if not player or player == LocalPlayer then return end
	local key = string.lower(player.Name)
	if State.Friends[key] then
		TargetSys.RemoveFriend(player.Name)
	else
		TargetSys.AddFriend(player.Name)
	end
end

function TargetSys.AddFriendFromUI()
	local s = TargetSys.GetFriendNickSetting()
	local txt = s and tostring(s.Value or ""):match("^%s*(.-)%s*$") or ""
	if txt == "" and Camera then
		local vp = Camera.ViewportSize
		local tgt = State.LockedTarget or TargetSys.FindCrosshairTarget(Vector2.new(vp.X * 0.5, vp.Y * 0.5))
		if tgt then txt = tgt.Name end
	end
	if TargetSys.AddFriend(txt) and s then
		s.Value = ""
		if s._box and s._box.Parent then
			s._settingProgrammatic = true
			s._box.Text = ""
			s._settingProgrammatic = false
		end
	end
end

function TargetSys.RemoveFriendFromUI()
	local s = TargetSys.GetFriendNickSetting()
	local txt = s and tostring(s.Value or ""):match("^%s*(.-)%s*$") or ""
	if txt == "" and Camera then
		local vp = Camera.ViewportSize
		local tgt = TargetSys.FindCrosshairTarget(Vector2.new(vp.X * 0.5, vp.Y * 0.5))
		if tgt then txt = tgt.Name end
	end
	if TargetSys.RemoveFriend(txt) and s then
		s.Value = ""
		if s._box and s._box.Parent then
			s._settingProgrammatic = true
			s._box.Text = ""
			s._settingProgrammatic = false
		end
	end
end

function TargetSys.HasActiveNeck(char, hum, head)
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

function TargetSys.IsCharacterAlive(player, char)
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

	if not TargetSys.HasActiveNeck(char, hum, head) then return false end
	return true
end

function TargetSys.IsAllyBot(model)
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

function TargetSys.IsModelPotentialBot(model)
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

function TargetSys.GetBotInfo(model, ignoreAlly)
	if not model or not model.Parent or not model:IsDescendantOf(Workspace) then return nil end
	if model == State.LocalChar or Players:GetPlayerFromCharacter(model) then return nil end
	if Camera and model:IsDescendantOf(Camera) then return nil end
	if ignoreAlly and TargetSys.IsAllyBot(model) then return nil end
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

function TargetSys.CleanupESP(entityKey)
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

function TargetSys.RegisterPotentialBot(desc)
	if State.Unloaded or not desc then return end
	if desc:IsA("Model") then
		if TargetSys.IsModelPotentialBot(desc) or (desc.Parent and (desc.Parent.Name == "HighlightHolder" or desc.Parent.Name == "Entities")) then
			State.BotCache[desc] = true
		end
	elseif (desc:IsA("Humanoid") or desc.Name == "HumanoidRootPart") and desc.Parent and desc.Parent:IsA("Model") then
		if TargetSys.IsModelPotentialBot(desc.Parent) then
			State.BotCache[desc.Parent] = true
		end
	end
end

for _, desc in ipairs(Workspace:GetDescendants()) do
	if desc:IsA("Model") and TargetSys.IsModelPotentialBot(desc) then
		State.BotCache[desc] = true
	end
end
Track(Workspace.DescendantAdded:Connect(TargetSys.RegisterPotentialBot))
Track(Workspace.DescendantRemoving:Connect(function(desc)
	if State.BotCache[desc] then
		State.BotCache[desc] = nil
		State.TargetVelCache[desc] = nil
		if State.LockedBot == desc then State.LockedBot = nil end
		TargetSys.CleanupESP(desc)
	end
end))

function TargetSys.CleanupRadar(player)
	local b = State.RadarBlips[player]
	if b then b:Destroy(); State.RadarBlips[player] = nil end
end

function TargetSys.ClearLockedIfPlayer(player, dropVelCache)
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

function TargetSys.CleanupPlayerData(player)
	local pData = State.PlayerData[player]
	if pData then
		DisconnectList(pData.CharConns)
		DisconnectList(pData.PlayerConns)
		State.PlayerData[player] = nil
	end
	TargetSys.ClearLockedIfPlayer(player, true)
	TargetSys.CleanupESP(player)
	TargetSys.CleanupRadar(player)
end

function TargetSys.WatchCharacter(player, char)
	if State.Unloaded or not char then return end
	local pData = State.PlayerData[player]
	if not pData then return end
	DisconnectList(pData.CharConns)

	local hum = char:FindFirstChildOfClass("Humanoid") or char:WaitForChild("Humanoid", 5)
	if State.Unloaded or not char.Parent or not hum then return end
	State.LastHealthMap[hum] = hum.Health

	table.insert(pData.CharConns, hum.Died:Connect(function()
		TargetSys.ClearLockedIfPlayer(player, true)
		TargetSys.CleanupESP(player)
		TargetSys.CleanupRadar(player)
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
					if head then UI.SpawnDamagePopup(head, dmg) end
				end
			end
		end

		if hp <= 0 then
			TargetSys.ClearLockedIfPlayer(player, true)
			TargetSys.CleanupESP(player)
			TargetSys.CleanupRadar(player)
		end
	end))
end

function TargetSys.WatchPlayer(player)
	if State.Unloaded then return end
	TargetSys.CleanupPlayerData(player)
	local pData = { PlayerConns = {}, CharConns = {} }
	State.PlayerData[player] = pData

	if player.Character then task.spawn(TargetSys.WatchCharacter, player, player.Character) end
	table.insert(pData.PlayerConns, player.CharacterAdded:Connect(function(c)
		State.TargetVelCache[player] = nil
		TargetSys.CleanupESP(player)
		TargetSys.CleanupRadar(player)
		TargetSys.WatchCharacter(player, c)
	end))
	table.insert(pData.PlayerConns, player.CharacterRemoving:Connect(function()
		TargetSys.ClearLockedIfPlayer(player, true)
		DisconnectList(pData.CharConns)
		TargetSys.CleanupESP(player)
		TargetSys.CleanupRadar(player)
	end))
end

for _, p in ipairs(Players:GetPlayers()) do
	if p ~= LocalPlayer then TargetSys.WatchPlayer(p) end
end
Track(Players.PlayerAdded:Connect(function(p)
	if p ~= LocalPlayer then TargetSys.WatchPlayer(p) end
end))
Track(Players.PlayerRemoving:Connect(function(p)
	if p == LocalPlayer then
		if not State.Unloaded and GetSetting("ConfigManager", "AutoSave") then
			Cfg.Save(true)
		end
		return
	end
	TargetSys.CleanupPlayerData(p)
end))
Track(LocalPlayer.AncestryChanged:Connect(function(_, parent)
	if not parent and not State.Unloaded and GetSetting("ConfigManager", "AutoSave") then
		Cfg.Save(true)
	end
end))

local localJumpConn = nil
function TargetSys.BindLocalCharacter(char)
	if State.Unloaded then return end
	if localJumpConn and localJumpConn.Connected then localJumpConn:Disconnect(); localJumpConn = nil end
	Spin.RestoreAutoRotate()
	State.LocalChar = char
	State.LocalHum = nil
	State.LocalRoot = nil
	State.ScaffoldLockY = nil
	State.SpinJitterTimer = 0
	Restore.FlyConstraints()
	Restore.Trail()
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
				State.SpinNormalYaw = Spin.GetHorizontalYaw(root.CFrame.LookVector) or 0
				State.SpinAngle = State.SpinNormalYaw
				State.SpinAppliedYaw = State.SpinNormalYaw
			end
		end
		localJumpConn = hum.StateChanged:Connect(function(_, newState)
			if State.Unloaded then return end
			if (newState == Enum.HumanoidStateType.Jumping or newState == Enum.HumanoidStateType.Landed) and State.LocalRoot then
				UI.SpawnJumpCircle(Vector3.new(State.LocalRoot.Position.X, State.LocalRoot.Position.Y - (hum.HipHeight + 0.9), State.LocalRoot.Position.Z))
			end
		end)
	end
end

if LocalPlayer.Character then task.spawn(TargetSys.BindLocalCharacter, LocalPlayer.Character) end
Track(LocalPlayer.CharacterAdded:Connect(TargetSys.BindLocalCharacter))
Track(LocalPlayer.CharacterRemoving:Connect(function()
	if localJumpConn and localJumpConn.Connected then localJumpConn:Disconnect(); localJumpConn = nil end
	Spin.RestoreAutoRotate()
	State.LocalChar = nil
	State.LocalHum = nil
	State.LocalRoot = nil
	Restore.FlyConstraints()
	Restore.Trail()
end))

TargetSys.LosRaycastParams = RaycastParams.new()
TargetSys.LosRaycastParams.FilterType = Enum.RaycastFilterType.Exclude
TargetSys.LosIgnoreList = {}

TargetSys.TriggerRaycastParams = RaycastParams.new()
TargetSys.TriggerRaycastParams.FilterType = Enum.RaycastFilterType.Exclude
TargetSys.TriggerExclude = { nil, World3DFolder }

TargetSys.ReachRaycastParams = RaycastParams.new()
TargetSys.ReachRaycastParams.FilterType = Enum.RaycastFilterType.Exclude
TargetSys.ReachExclude = { nil, World3DFolder }

TargetSys.ClickTPRaycastParams = RaycastParams.new()
TargetSys.ClickTPRaycastParams.FilterType = Enum.RaycastFilterType.Exclude
TargetSys.ClickTPExclude = { nil, World3DFolder }

function TargetSys.HasLineOfSight(part, char, requireWallCheck)
	if not requireWallCheck then return true end
	if not Camera then return false end
	local origin = Camera.CFrame.Position
	table.clear(TargetSys.LosIgnoreList)
	if State.LocalChar then table.insert(TargetSys.LosIgnoreList, State.LocalChar) end
	table.insert(TargetSys.LosIgnoreList, World3DFolder)

	for _ = 1, 5 do
		TargetSys.LosRaycastParams.FilterDescendantsInstances = TargetSys.LosIgnoreList
		local hit = Workspace:Raycast(origin, part.Position - origin, TargetSys.LosRaycastParams)
		if not hit then return true end
		if hit.Instance:IsDescendantOf(char) then return true end
		local hitModel = hit.Instance:FindFirstAncestorOfClass("Model")
		if hitModel and (hitModel:GetAttribute("_entity") == "HumanoidEntity" or hitModel:FindFirstChildOfClass("Humanoid")) and (hit.Position - part.Position).Magnitude <= 4.5 then
			return true
		end
		if not hit.Instance.CanCollide or hit.Instance.Transparency >= 0.8 then
			table.insert(TargetSys.LosIgnoreList, hit.Instance)
		else
			return false
		end
	end
	return false
end

function TargetSys.FireWeapon(cooldown)
	local now = os.clock()
	if now - State.LastShot < (cooldown or 0.06) then return end
	State.LastShot = now

	if Modules.SpinBot.Enabled and GetSetting("SpinBot", "PauseOnFire") and State.LocalRoot and State.LocalRoot.Parent and not Spin.IsUnsafe(State.LocalHum) then
		local camYaw = Camera and Spin.GetHorizontalYaw(Camera.CFrame.LookVector) or nil
		local alignYaw = camYaw or State.SpinNormalYaw
		State.SpinNormalYaw = alignYaw
		Spin.ApplyRootYaw(State.LocalRoot, alignYaw)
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

function TargetSys.GetAimOrigin2D(vp)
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

function TargetSys.IsTriggerActive(trig)
	if trig == "HoldRMB" then
		return UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2)
	elseif trig == "HoldLMB" then
		return UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1)
	end
	return true
end

function TargetSys.ResolveTargetPart(char, center2D, boneMode)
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

function TargetSys.UpdateTargetMotion(player, char, aimPart, now)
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

function TargetSys.ComputePredictedAimPos(entityKey, char, aimPart, pred, pingSync, now)
	local synVel, snapTime, rawVel = TargetSys.UpdateTargetMotion(entityKey, char, aimPart, now)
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

function TargetSys.EvaluateTarget(player, center2D, maxFov, now)
	if TargetSys.IsFriend(player) then return nil end
	if GetSetting("AimAssist", "TeamCheck") and TargetSys.IsTeammate(player) then return nil end
	local char = player.Character
	if not TargetSys.IsCharacterAlive(player, char) then return nil end
	local aimPart = TargetSys.ResolveTargetPart(char, center2D, GetSetting("AimAssist", "TargetPart") or "Head")
	if not aimPart or not aimPart:IsA("BasePart") then return nil end

	local aimPos = TargetSys.ComputePredictedAimPos(player, char, aimPart, GetSetting("AimAssist", "Prediction"), GetSetting("AimAssist", "PingSync"), now)
	if (aimPos - Camera.CFrame.Position).Magnitude > (GetSetting("AimAssist", "MaxDist") or 500) then return nil end

	local sp, onScreen = Camera:WorldToViewportPoint(aimPos)
	if not onScreen or sp.Z <= 0 then return nil end

	local screenPt = Vector2.new(sp.X, sp.Y)
	local d2D = (screenPt - center2D).Magnitude
	if d2D > maxFov then return nil end
	if not TargetSys.HasLineOfSight(aimPart, char, GetSetting("AimAssist", "WallCheck")) then return nil end
	return aimPos, d2D, screenPt, aimPart
end

function TargetSys.AcquireTarget(center2D, now)
	local fov = GetSetting("AimAssist", "FOV") or 180
	local sticky = GetSetting("AimAssist", "StickyLock")
	local prevLocked = State.LockedTarget
	if sticky and prevLocked then
		local pos, _, sp, part = TargetSys.EvaluateTarget(prevLocked, center2D, fov * 1.45, now)
		if pos then return pos, prevLocked, sp, part end
		State.LockedTarget = nil
	end
	local bestPos, bestPlr, bestScreen, bestPart, shortest = nil, nil, nil, nil, fov
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LocalPlayer and not (sticky and p == prevLocked) then
			local pos, d2D, sp, part = TargetSys.EvaluateTarget(p, center2D, shortest, now)
			if pos and d2D < shortest then
				shortest, bestPos, bestPlr, bestScreen, bestPart = d2D, pos, p, sp, part
			end
		end
	end
	State.LockedTarget = bestPlr
	return bestPos, bestPlr, bestScreen, bestPart
end

function TargetSys.EvaluateBotFOV(model, center2D, maxFov, maxDist, pred, wallCheck, ignoreAlly, boneMode, now)
	local bRoot = TargetSys.GetBotInfo(model, ignoreAlly)
	if not bRoot then return nil end
	local aimPart = TargetSys.ResolveTargetPart(model, center2D, boneMode)
	if not aimPart or not aimPart:IsA("BasePart") then return nil end

	local aimPos = TargetSys.ComputePredictedAimPos(model, model, aimPart, pred, true, now)
	if (aimPos - Camera.CFrame.Position).Magnitude > maxDist then return nil end

	local sp, onScreen = Camera:WorldToViewportPoint(aimPos)
	if not onScreen or sp.Z <= 0 then return nil end

	local screenPt = Vector2.new(sp.X, sp.Y)
	local d2D = (screenPt - center2D).Magnitude
	if d2D > maxFov then return nil end
	if not TargetSys.HasLineOfSight(aimPart, model, wallCheck) then return nil end
	return aimPos, d2D, screenPt, aimPart
end

function TargetSys.AcquireBotFOVTarget(center2D, now)
	local fov = GetSetting("BotAim", "FOV") or 240
	local maxDist = GetSetting("BotAim", "MaxDist") or 600
	local pred = GetSetting("BotAim", "Prediction") or 0
	local wallCheck = GetSetting("BotAim", "WallCheck")
	local ignoreAlly = GetSetting("BotAim", "IgnoreAlly")
	local boneMode = GetSetting("BotAim", "TargetPart") or "Head"

	local prevLocked = State.LockedBot
	if prevLocked and State.BotCache[prevLocked] then
		local pos, _, sp, part = TargetSys.EvaluateBotFOV(prevLocked, center2D, fov * 1.4, maxDist, pred, wallCheck, ignoreAlly, boneMode, now)
		if pos then return pos, prevLocked, sp, part end
	end

	local bestPos, bestBot, bestScreen, bestPart, shortest = nil, nil, nil, nil, fov
	for model in pairs(State.BotCache) do
		local pos, d2D, sp, part = TargetSys.EvaluateBotFOV(model, center2D, shortest, maxDist, pred, wallCheck, ignoreAlly, boneMode, now)
		if pos and d2D < shortest then
			shortest, bestPos, bestBot, bestScreen, bestPart = d2D, pos, model, sp, part
		end
	end
	State.LockedBot = bestBot
	return bestPos, bestBot, bestScreen, bestPart
end

function TargetSys.AcquireBotKillTarget(center2D, now)
	local maxRange = GetSetting("BotKill", "MaxRange") or 500
	local wallCheck = GetSetting("BotKill", "WallCheck")
	local ignoreAlly = GetSetting("BotKill", "IgnoreAlly")
	local boneMode = GetSetting("BotKill", "TargetPart") or "Head"
	local refPos = (State.LocalRoot and State.LocalRoot.Position) or Camera.CFrame.Position

	local bestPos, bestBot, bestScreen, bestPart, shortest = nil, nil, nil, nil, maxRange
	for model in pairs(State.BotCache) do
		local bRoot = TargetSys.GetBotInfo(model, ignoreAlly)
		if bRoot then
			local aimPart = TargetSys.ResolveTargetPart(model, center2D, boneMode)
			if aimPart and aimPart:IsA("BasePart") then
				local dist3D = (aimPart.Position - refPos).Magnitude
				if dist3D <= shortest and TargetSys.HasLineOfSight(aimPart, model, wallCheck) then
					local aimPos = TargetSys.ComputePredictedAimPos(model, model, aimPart, 0.03, true, now)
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
	local aimOrigin2D = TargetSys.GetAimOrigin2D(vp)
	State.AimCenter2D = aimOrigin2D
	if UI.FOVCircle.Visible then
		UI.FOVCircle.Position = UDim2.fromOffset(aimOrigin2D.X, aimOrigin2D.Y)
	end

	local lockedAimPos, lockedScreenPt = nil, nil
	local playerAimed = false

	if Modules.AimAssist.Enabled and not State.MenuOpen and TargetSys.IsTriggerActive(GetSetting("AimAssist", "Trigger") or "Always") then
		local aimPos, targetPlr, screenPt, aimPart = TargetSys.AcquireTarget(aimOrigin2D, now)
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
			botPos, botModel, botScreen, botPart = TargetSys.AcquireBotKillTarget(aimOrigin2D, now)
			smoothVal = GetSetting("BotKill", "Smoothness") or 1
			shouldFire = true
			fireDelay = GetSetting("BotKill", "FireDelay") or 0.08
		elseif Modules.BotAim.Enabled and TargetSys.IsTriggerActive(GetSetting("BotAim", "Trigger") or "Always") then
			botPos, botModel, botScreen, botPart = TargetSys.AcquireBotFOVTarget(aimOrigin2D, now)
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
					TargetSys.FireWeapon(fireDelay)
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
					TargetSys.FireWeapon(fireDelay)
				end
			end
		else
			local ray = Camera:ViewportPointToRay(aimOrigin2D.X, aimOrigin2D.Y)
			TargetSys.TriggerExclude[1] = State.LocalChar
			TargetSys.TriggerExclude[2] = World3DFolder
			TargetSys.TriggerRaycastParams.FilterDescendantsInstances = TargetSys.TriggerExclude
			local hit = Workspace:Raycast(ray.Origin, ray.Direction * (GetSetting("AutoShot", "MaxDist") or 450), TargetSys.TriggerRaycastParams)
			if hit and hit.Instance then
				local model = hit.Instance:FindFirstAncestorOfClass("Model")
				local plr = model and Players:GetPlayerFromCharacter(model)
				if plr and TargetSys.IsCharacterAlive(plr, model) and not TargetSys.IsFriend(plr) and not (GetSetting("AutoShot", "TeamCheck") and TargetSys.IsTeammate(plr)) then
					TargetSys.FireWeapon(fireDelay)
				end
			end
		end
	end

	if Modules.TriggerBot.Enabled and not State.MenuOpen and not UserInputService:GetFocusedTextBox() then
		local ray = Camera:ViewportPointToRay(aimOrigin2D.X, aimOrigin2D.Y)
		TargetSys.TriggerExclude[1] = State.LocalChar
		TargetSys.TriggerExclude[2] = World3DFolder
		TargetSys.TriggerRaycastParams.FilterDescendantsInstances = TargetSys.TriggerExclude
		local hit = Workspace:Raycast(ray.Origin, ray.Direction * (GetSetting("TriggerBot", "MaxDist") or 350), TargetSys.TriggerRaycastParams)
		if hit and hit.Instance then
			local model = hit.Instance:FindFirstAncestorOfClass("Model")
			local plr = model and Players:GetPlayerFromCharacter(model)
			if plr and TargetSys.IsCharacterAlive(plr, model) and not TargetSys.IsFriend(plr) and not (GetSetting("TriggerBot", "TeamCheck") and TargetSys.IsTeammate(plr)) then
				TargetSys.FireWeapon(0.06)
			end
		end
	end
end)

-- ==========================================
-- 9. UPGRADED LIQUID GLASS ESP
-- ==========================================
Esp.R15_BONES = {
	{ "Head", "UpperTorso" }, { "UpperTorso", "LowerTorso" },
	{ "UpperTorso", "LeftUpperArm" }, { "LeftUpperArm", "LeftLowerArm" }, { "LeftLowerArm", "LeftHand" },
	{ "UpperTorso", "RightUpperArm" }, { "RightUpperArm", "RightLowerArm" }, { "RightLowerArm", "RightHand" },
	{ "LowerTorso", "LeftUpperLeg" }, { "LeftUpperLeg", "LeftLowerLeg" }, { "LeftLowerLeg", "LeftFoot" },
	{ "LowerTorso", "RightUpperLeg" }, { "RightUpperLeg", "RightLowerLeg" }, { "RightLowerLeg", "RightFoot" },
}
Esp.R6_BONES = {
	{ "Head", "Torso" }, { "Torso", "Left Arm" }, { "Torso", "Right Arm" },
	{ "Torso", "Left Leg" }, { "Torso", "Right Leg" },
}
Esp.BOX_EDGES = {
	{ 1, 2 }, { 2, 3 }, { 3, 4 }, { 4, 1 },
	{ 5, 6 }, { 6, 7 }, { 7, 8 }, { 8, 5 },
	{ 1, 5 }, { 2, 6 }, { 3, 7 }, { 4, 8 },
}
Esp.BOX_CORNER_OFFSETS = {
	Vector3.new(-1.75, 2.75, -1.35), Vector3.new(1.75, 2.75, -1.35), Vector3.new(1.75, 2.75, 1.35), Vector3.new(-1.75, 2.75, 1.35),
	Vector3.new(-1.75, -2.85, -1.35), Vector3.new(1.75, -2.85, -1.35), Vector3.new(1.75, -2.85, 1.35), Vector3.new(-1.75, -2.85, 1.35),
}

function Esp.Draw2DLine(lineFrame, p1, p2, color, thickness)
	local mid = (p1 + p2) * 0.5
	local delta = p2 - p1
	lineFrame.Visible = true
	lineFrame.BackgroundColor3 = color
	lineFrame.Position = UDim2.fromOffset(mid.X, mid.Y)
	lineFrame.Size = UDim2.fromOffset(delta.Magnitude, thickness or 1.5)
	lineFrame.Rotation = math.deg(math.atan2(delta.Y, delta.X))
end

function Esp.HideESPData(data)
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

function Esp.RenderEntityESP(entityKey, char, root, head, hpPct, hpColor, displayName, dist, col, espCfg, tracerCfg)
	if not espCfg.Active and not tracerCfg.Active then
		Esp.HideESPData(State.ESPObjects[entityKey])
		return
	end

	local data = State.ESPObjects[entityKey]
	if not data or data.Character ~= char then
		TargetSys.CleanupESP(entityKey)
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
			local sp, on = Camera:WorldToViewportPoint(cf:PointToWorldSpace(Esp.BOX_CORNER_OFFSETS[i]))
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
			bf.Parent = UI.VisualLayer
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
			seg.Parent = UI.VisualLayer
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
			edge.Parent = UI.VisualLayer
			data.BoxEdges[i] = edge
		end
		if showBox3D then
			local pair = Esp.BOX_EDGES[i]
			Esp.Draw2DLine(edge, data.ProjectedCorners[pair[1]], data.ProjectedCorners[pair[2]], col, 1.4)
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
			bg.Parent = UI.VisualLayer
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
	local boneList = char:FindFirstChild("UpperTorso") and Esp.R15_BONES or Esp.R6_BONES
	for i = 1, 14 do
		local line = data.Bones[i]
		if not line then
			line = Instance.new("Frame")
			line.AnchorPoint = Vector2.new(0.5, 0.5)
			line.BorderSizePixel = 0
			line.BackgroundTransparency = 0.08
			line.ZIndex = 3
			line.Parent = UI.VisualLayer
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
			dot.Parent = UI.VisualLayer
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
					Esp.Draw2DLine(line, Vector2.new(sA.X, sA.Y), Vector2.new(sB.X, sB.Y), col, 1.5)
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
				tr.Parent = UI.VisualLayer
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
			Esp.Draw2DLine(data.Tracer, originPt, Vector2.new(rootScreen.X, endY), col, 1.4)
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
			bb.Parent = UI.ScreenGui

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

function Esp.UpdateESP(player, myRootPos, th)
	if player == LocalPlayer or not Camera then return end
	local char = player.Character
	local alive = TargetSys.IsCharacterAlive(player, char)

	if not alive or (not Modules.PlayerESP.Enabled and not Modules.Tracers.Enabled) then
		Esp.HideESPData(State.ESPObjects[player])
		return
	end

	local hum = char:FindFirstChildOfClass("Humanoid")
	local root = char:FindFirstChild("HumanoidRootPart")
	local head = char:FindFirstChild("Head")
	local dist = myRootPos and math.floor((myRootPos - root.Position).Magnitude) or 0

	local isFriend = TargetSys.IsFriend(player)
	local friendHighlight = isFriend and GetSetting("Friends", "HighlightESP")

	local espActive = Modules.PlayerESP.Enabled
		and (friendHighlight or not (GetSetting("PlayerESP", "TeamCheck") and TargetSys.IsTeammate(player)))
		and dist <= (GetSetting("PlayerESP", "MaxDist") or 1500)

	local tracerActive = Modules.Tracers.Enabled
		and (friendHighlight or not (GetSetting("Tracers", "TeamCheck") and TargetSys.IsTeammate(player)))
		and dist <= (GetSetting("Tracers", "MaxDist") or 1500)

	local hpPct = math.clamp(hum.Health / math.max(hum.MaxHealth, 1), 0, 1)
	local hpColor = Color3.fromHSV(hpPct * 0.33, 0.80, 0.98)
	local colorMode = GetSetting("PlayerESP", "ColorMode") or "Theme"
	local col
	if friendHighlight then
		col = Color3.fromRGB(52, 211, 153)
	elseif player == State.LockedTarget then
		col = Color3.fromRGB(244, 63, 94)
	elseif colorMode == "Health" then
		col = hpColor
	elseif colorMode == "Team" then
		col = TargetSys.IsTeammate(player) and Color3.fromRGB(52, 211, 153) or Color3.fromRGB(248, 113, 113)
	else
		col = TargetSys.IsTeammate(player) and Color3.fromRGB(52, 211, 153) or th.Bright
	end

	local tagName = friendHighlight and ("[FRIEND] " .. player.DisplayName) or player.DisplayName
	Esp.RenderEntityESP(player, char, root, head, hpPct, hpColor, tagName, dist, col, {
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

Esp.BotSeenPositions = {}
Esp.BotCandidates = {}
function Esp.UpdateBotsESP(myRootPos, th)
	if not Modules.BotESP.Enabled or not Camera then
		for model in pairs(State.BotCache) do
			if State.ESPObjects[model] then
				Esp.HideESPData(State.ESPObjects[model])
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

	table.clear(Esp.BotSeenPositions)
	table.clear(Esp.BotCandidates)
	for model in pairs(State.BotCache) do
		local root, head, hum, hp, maxHp = TargetSys.GetBotInfo(model, ignoreAlly)
		if not root then
			Esp.HideESPData(State.ESPObjects[model])
		else
			table.insert(Esp.BotCandidates, {
				Model = model,
				Root = root,
				Head = head,
				Hp = hp,
				MaxHp = maxHp,
				Score = ((model == State.LockedBot) and 2 or 0) + (hum and 1 or 0),
			})
		end
	end

	if #Esp.BotCandidates > 1 then
		table.sort(Esp.BotCandidates, function(a, b) return a.Score > b.Score end)
	end

	for _, item in ipairs(Esp.BotCandidates) do
		local model, root, head, hp, maxHp = item.Model, item.Root, item.Head, item.Hp, item.MaxHp
		local pos = root.Position
		local isDup = false
		for i = 1, #Esp.BotSeenPositions do
			if (Esp.BotSeenPositions[i] - pos).Magnitude < 0.7 then
				isDup = true
				break
			end
		end
		local dist = myRootPos and math.floor((myRootPos - pos).Magnitude) or 0
		if isDup or dist > maxDist then
			Esp.HideESPData(State.ESPObjects[model])
		else
			table.insert(Esp.BotSeenPositions, pos)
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
			Esp.RenderEntityESP(model, model, root, head, hpPct, hpColor, "[BOT] " .. model.Name, dist, col, {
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
function TargetSys.SnapToGrid(vec, g)
	return Vector3.new(math.floor(vec.X / g + 0.5) * g, math.floor(vec.Y / g + 0.5) * g, math.floor(vec.Z / g + 0.5) * g)
end

function TargetSys.SpawnBlock(pos, size, neon)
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

function TargetSys.GetReachTarget()
	if State.Unloaded or not Modules.BlockReach.Enabled or State.MenuOpen or not Camera then return nil end
	local reach = GetSetting("BlockReach", "Reach") or 60
	local grid = GetSetting("BlockReach", "GridSize") or 4
	local vp = Camera.ViewportSize
	local ray = Camera:ViewportPointToRay(vp.X * 0.5, vp.Y * 0.5)
	TargetSys.ReachExclude[1] = State.LocalChar
	TargetSys.ReachExclude[2] = World3DFolder
	TargetSys.ReachRaycastParams.FilterDescendantsInstances = TargetSys.ReachExclude
	local hit = Workspace:Raycast(ray.Origin, ray.Direction * reach, TargetSys.ReachRaycastParams)
	if not hit then return nil end
	return TargetSys.SnapToGrid(hit.Position + hit.Normal * (grid * 0.5), grid), hit.Instance, grid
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
		Restore.FlyConstraints()
		Restore.Trail()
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
				Restore.FlyConstraints()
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
			Restore.FlyConstraints()
			root.AssemblyLinearVelocity = mv * flySpeed
		end
	else
		Restore.FlyConstraints()
	end

	-- TargetStrafe (orbits around AimAssist locked target cleanly)
	if Modules.TargetStrafe.Enabled and not Modules.Fly.Enabled and not State.MenuOpen then
		local target = State.LockedTarget
		local tChar = target and target.Character
		local tRoot = tChar and tChar:FindFirstChild("HumanoidRootPart")
		local jumpOk = (not GetSetting("TargetStrafe", "OnlyJump")) or UserInputService:IsKeyDown(Enum.KeyCode.Space)
		if target and tRoot and TargetSys.IsCharacterAlive(target, tChar) and jumpOk then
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
		local bRoot = botModel and TargetSys.GetBotInfo(botModel, GetSetting("BotKill", "IgnoreAlly")) or nil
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
			Restore.Trail()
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
		Restore.Trail()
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
		TargetSys.SpawnBlock(TargetSys.SnapToGrid(Vector3.new(root.Position.X + off.X, fy, root.Position.Z + off.Z), g), g, GetSetting("Scaffold", "NeonEdge"))
	end

	if Modules.AutoTower.Enabled and not State.MenuOpen and not UserInputService:GetFocusedTextBox() and UserInputService:IsKeyDown(Enum.KeyCode.Space) then
		local tspd = GetSetting("AutoTower", "Speed") or 45
		root.AssemblyLinearVelocity = Vector3.new(root.AssemblyLinearVelocity.X, tspd, root.AssemblyLinearVelocity.Z)
		TargetSys.SpawnBlock(TargetSys.SnapToGrid(Vector3.new(root.Position.X, root.Position.Y - (hum.HipHeight + 3.0), root.Position.Z), 4), 4, true)
	end

	-- SpinBot: replicates fast character rotation to server/other clients while keeping camera & movement normal
	if Modules.SpinBot.Enabled then
		if Spin.IsUnsafe(hum) then
			Spin.RestoreAutoRotate()
		else
			if State.SavedAutoRotate == nil then
				State.SavedAutoRotate = hum.AutoRotate
			end
			if hum.AutoRotate then
				hum.AutoRotate = false
			end
			local now = os.clock()
			if Spin.IsPaused(now) then
				local nYaw = Spin.ComputeNormalYaw(hum, safeDt)
				State.SpinAppliedYaw = nYaw
				Spin.ApplyRootYaw(root, nYaw)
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
					local base = (Camera and Spin.GetHorizontalYaw(Camera.CFrame.LookVector)) or State.SpinNormalYaw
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
				Spin.ApplyRootYaw(root, State.SpinAppliedYaw)
			end
		end
	elseif State.SavedAutoRotate ~= nil then
		Spin.RestoreAutoRotate()
	end
end))

-- Reinforce SpinBot orientation right before Physics step (so HideLocal pre-render never leaks normal angle into replication)
Track(RunService.Stepped:Connect(function()
	if State.Unloaded or not Modules.SpinBot.Enabled then return end
	local hum = State.LocalHum
	local root = State.LocalRoot
	if not root or not root.Parent or Spin.IsUnsafe(hum) then return end
	if Spin.IsPaused(os.clock()) then
		Spin.ApplyRootYaw(root, State.SpinNormalYaw)
	else
		Spin.ApplyRootYaw(root, State.SpinAppliedYaw)
	end
end))

-- Enforces SpinBot across RenderStepped (after camera scripts) or applies HideLocal visual orientation
RunService:BindToRenderStep("HunterDLS_SpinVis", Enum.RenderPriority.Last.Value + 20, function(dt)
	if State.Unloaded or not Modules.SpinBot.Enabled then return end
	local hum = State.LocalHum
	local root = State.LocalRoot
	if not root or not root.Parent or Spin.IsUnsafe(hum) then return end
	if GetSetting("SpinBot", "HideLocal") or Spin.IsPaused(os.clock()) then
		local nYaw = Spin.ComputeNormalYaw(hum, dt)
		Spin.ApplyRootYaw(root, nYaw)
	else
		Spin.ApplyRootYaw(root, State.SpinAppliedYaw)
	end
end)

-- ==========================================
-- 11. MENU ANIMATION, UNLOAD & RENDERSTEPPED
-- ==========================================
function UI.SetMenuOpen(open)
	if State.Unloaded or State.MenuOpen == open then return end
	State.MenuOpen = open
	State.MenuAnimId += 1
	local animId = State.MenuAnimId

	if not open then
		State.ListeningBindFor = nil
		if UI.SearchBox:IsFocused() then UI.SearchBox:ReleaseFocus() end
		local tw = TweenSlot("MenuScale", UI.MenuScale, { Scale = 0.95 }, 0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		TweenSlot("MenuPos", UI.MainWindow, { Position = UDim2.new(0.5, 0, 0.5, 8) }, 0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		TweenSlot("MenuBlur", UI.MenuBlur, { Size = 0 }, 0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
		if tw then
			local c
			c = tw.Completed:Connect(function()
				if c and c.Connected then c:Disconnect() end
				if not State.Unloaded and State.MenuAnimId == animId and not State.MenuOpen then
					UI.WindowHolder.Visible = false
					UI.MenuBlur.Enabled = false
				end
			end)
		else
			UI.WindowHolder.Visible = false
			UI.MenuBlur.Enabled = false
		end
	else
		UI.MainWindow.Position = UDim2.new(0.5, 0, 0.5, 10)
		UI.WindowHolder.Visible = true
		UI.MenuScale.Scale = 0.95
		TweenSlot("MenuScale", UI.MenuScale, { Scale = 1 }, 0.24, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
		TweenSlot("MenuPos", UI.MainWindow, { Position = UDim2.fromScale(0.5, 0.5) }, 0.24, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
		if Modules.MenuBlur.Enabled then
			UI.MenuBlur.Parent = Lighting
			UI.MenuBlur.Enabled = true
			TweenSlot("MenuBlur", UI.MenuBlur, { Size = GetSetting("MenuBlur", "BlurSize") or 18 }, 0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
		else
			UI.MenuBlur.Enabled = false
		end
	end
end

UI.Unload = function()
	if State.Unloaded then return end
	if GetSetting("ConfigManager", "AutoSave") and (State.ConfigDirty or State.LastSavedAt == 0) then
		Cfg.Save(true)
	end
	State.Unloaded = true

	pcall(function() RunService:UnbindFromRenderStep("HunterDLS_Aim") end)
	pcall(function() RunService:UnbindFromRenderStep("HunterDLS_SpinVis") end)

	Restore.Lighting()
	Restore.Fog()
	Restore.ClockTime()
	Restore.CameraMode()
	Spin.RestoreAutoRotate()
	if Modules.SpinBot.Enabled and State.LocalRoot and State.LocalRoot.Parent and not Spin.IsUnsafe(State.LocalHum) then
		Spin.ApplyRootYaw(State.LocalRoot, State.SpinNormalYaw)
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

	Restore.FlyConstraints()
	Restore.Trail()
	Restore.NoClip()

	if localJumpConn and localJumpConn.Connected then localJumpConn:Disconnect(); localJumpConn = nil end

	for tw in pairs(State.ActiveTweens) do pcall(function() tw:Cancel() end) end
	table.clear(State.ActiveTweens)
	table.clear(State.SlotTweens)

	DisconnectList(State.Connections)

	for plr in pairs(State.PlayerData) do TargetSys.CleanupPlayerData(plr) end
	for plr in pairs(State.ESPObjects) do TargetSys.CleanupESP(plr) end
	for plr in pairs(State.RadarBlips) do TargetSys.CleanupRadar(plr) end

	table.clear(State.PlacedBlocks)
	table.clear(State.GlassBorders)
	table.clear(State.AvatarCache)
	table.clear(State.TargetVelCache)
	table.clear(State.BotCache)
	table.clear(UI.CardCache)

	if UI.WorldCC and UI.WorldCC.Parent then UI.WorldCC:Destroy() end
	if BuildFolder and BuildFolder.Parent then BuildFolder:Destroy() end
	if World3DFolder and World3DFolder.Parent then World3DFolder:Destroy() end
	if UI.MenuBlur and UI.MenuBlur.Parent then UI.MenuBlur:Destroy() end
	if UI.ScreenGui and UI.ScreenGui.Parent then UI.ScreenGui:Destroy() end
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
					UI.PushNotification("Keybind", L().ReservedBind, false)
				end
			end
			State.ListeningBindFor = nil
			local vis = UI.CardCache[listenId]
			if vis and vis.BindBtn then
				local bt = (m and m.Keybind) and m.Keybind.Name or L().None
				vis.BindBtn.Text = bt
				vis.BindBtn.TextColor3 = Glass.TextSecondary
				local bsz = TextService:GetTextSize(bt, 9, Enum.Font.GothamMedium, Vector2.new(120, 18))
				vis.BindBtn.Size = UDim2.fromOffset(math.clamp(math.ceil(bsz.X) + 16, 44, 76), 19)
			end
			Cfg.ScheduleAutoSave(true)
		elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
			State.ListeningBindFor = nil
			local m = Modules[listenId]
			local vis = UI.CardCache[listenId]
			if vis and vis.BindBtn then
				vis.BindBtn.Text = (m and m.Keybind) and m.Keybind.Name or L().None
				vis.BindBtn.TextColor3 = Glass.TextSecondary
			end
		end
		return
	end

	if input.KeyCode == State.MenuKey then
		UI.SetMenuOpen(not State.MenuOpen)
		return
	end

	if input.KeyCode == Enum.KeyCode.Escape and UI.SearchBox:IsFocused() then
		UI.SearchBox:ReleaseFocus()
		return
	end

	local ctrlDown = UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)
	if input.KeyCode == Enum.KeyCode.F and ctrlDown then
		local focused = UserInputService:GetFocusedTextBox()
		if focused and focused ~= UI.SearchBox then return end
		if not State.MenuOpen then UI.SetMenuOpen(true) end
		task.defer(function()
			if not State.Unloaded and UI.SearchBox and UI.SearchBox.Parent then UI.SearchBox:CaptureFocus() end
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
					UI.ToggleModule(m.Id)
				end
			end
		end
		if input.KeyCode == Enum.KeyCode.X and Modules.BlockReach.Enabled and not State.MenuOpen then
			local _, hit = TargetSys.GetReachTarget()
			if hit and hit:IsDescendantOf(BuildFolder) then hit:Destroy() end
		end
	end

	if input.UserInputType == Enum.UserInputType.MouseButton1 then
		if Modules.ClickTP.Enabled and ctrlDown and Camera then
			local mPos = UserInputService:GetMouseLocation()
			local ray = Camera:ViewportPointToRay(mPos.X, mPos.Y)
			TargetSys.ClickTPExclude[1] = State.LocalChar
			TargetSys.ClickTPExclude[2] = World3DFolder
			TargetSys.ClickTPRaycastParams.FilterDescendantsInstances = TargetSys.ClickTPExclude
			local hit = Workspace:Raycast(ray.Origin, ray.Direction * 1000, TargetSys.ClickTPRaycastParams)
			local r = State.LocalRoot
			if r and hit then r.CFrame = CFrame.new(hit.Position + Vector3.new(0, 3.2, 0)) end
		elseif Modules.BlockReach.Enabled and not State.MenuOpen then
			local pos, _, g = TargetSys.GetReachTarget()
			if pos then TargetSys.SpawnBlock(pos, g, true) end
		end
	end

	if input.UserInputType == Enum.UserInputType.MouseButton3 then
		if Modules.Friends and Modules.Friends.Enabled and GetSetting("Friends", "MiddleClick") and not State.MenuOpen and Camera then
			local mPos = UserInputService:GetMouseLocation()
			local tgt = TargetSys.FindCrosshairTarget(mPos)
			if tgt then
				TargetSys.ToggleFriend(tgt)
			end
		end
	end
end))

local Cardinals = { "N", "NE", "E", "SE", "S", "SW", "W", "NW" }
local fpsSmooth, hudTimer, lastTargetId, targetHPSmooth, targetHPTrail = 60, 0.15, nil, 1, 1

function TargetSys.FindCrosshairTarget(center2D)
	if not Camera then return nil end
	local bestPlr, bestDist = nil, 140
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= LocalPlayer then
			local c = p.Character
			local r = c and c:FindFirstChild("HumanoidRootPart")
			if TargetSys.IsCharacterAlive(p, c) and r then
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
		if UI.MenuBlur.Parent ~= Lighting then UI.MenuBlur.Parent = Lighting end
		if not UI.MenuBlur.Enabled then UI.MenuBlur.Enabled = true end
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
	if State.PendingHudPositions and UI.ScreenGui and UI.ScreenGui.AbsoluteSize.X >= 300 and UI.ScreenGui.AbsoluteSize.Y >= 200 then
		for k, rawPos in pairs(State.PendingHudPositions) do
			local frame = UI.HUDWidgets[k]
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
				Cfg.Save(true)
			elseif GetSetting("ConfigManager", "SharedSync") then
				local bank = Cfg.GetMemoryBank()
				local raw = nil
				if State.DiskWritable ~= false then
					raw = Cfg.TryReadDisk(Cfg.Folder .. "/" .. Cfg.SharedFile) or Cfg.TryReadDisk(Cfg.SharedFile)
				end
				if not raw and bank then raw = bank[Cfg.SharedFile] end
				if not raw then raw = LocalPlayer:GetAttribute(Cfg.SharedAttr) end
				local remoteCfg, cleanRaw = Cfg.DecodeConfigPayload(raw)
				if remoteCfg and cleanRaw ~= State.LastSyncedRaw and remoteCfg.SessionId ~= State.SessionId then
					local fakeCurrent = { SavedAt = State.LastSavedAt or 0, WriteSeq = State.LastWriteSeq or 0 }
					if Cfg.IsNewerConfig(remoteCfg, fakeCurrent) then
						Cfg.ApplyTable(remoteCfg, cleanRaw, true, true)
					end
				end
			end
		end
	end

	-- 3D Target Ring (supports locked player or locked bot)
	local target = State.LockedTarget
	local tChar = target and target.Character
	local tRoot = (target and TargetSys.IsCharacterAlive(target, tChar)) and tChar:FindFirstChild("HumanoidRootPart") or nil
	if not tRoot and State.LockedBot then
		tRoot = TargetSys.GetBotInfo(State.LockedBot, false)
	end
	if Modules.Target3DRing.Enabled and tRoot then
		UI.Set3DRingVisible(true)
		local spd = GetSetting("Target3DRing", "Speed") or 2.5
		local rad = GetSetting("Target3DRing", "Radius") or 3.2
		State.RingAngle = (State.RingAngle + dt * spd) % (math.pi * 2)
		local pulseY = math.sin(State.RingAngle * 2) * 1.4
		local center = tRoot.Position + Vector3.new(0, pulseY, 0)
		for i = 1, 24 do
			local a = State.RingAngle + (i / 24) * math.pi * 2
			local pos = center + Vector3.new(math.cos(a) * rad, 0, math.sin(a) * rad)
			UI.RingSegments[i].Color = th.Bright
			UI.RingSegments[i].CFrame = CFrame.lookAt(pos, center)
		end
	else
		UI.Set3DRingVisible(false)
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
		UI.SetChinaHatVisible(true)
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
			UI.HatSegments[i].Color = rainbow and Color3.fromHSV((baseH + i / 24) % 1, 0.85, 1) or th.Bright
			UI.HatSegments[i].CFrame = CFrame.lookAt(rimPos, apex)
		end
	else
		UI.SetChinaHatVisible(false)
	end

	-- Update JumpCircles Pool
	for i = 1, 6 do
		local jc = UI.JumpCirclePool[i]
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
		local dp = UI.DamagePopupPool[i]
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
			local f = UI.HitMarkerLines[i]
			f.Visible = true
			f.Position = UDim2.fromOffset(cx.X + offsets[i].X, cx.Y + offsets[i].Y)
			f.BackgroundTransparency = 1 - State.HitFlashAlpha
		end
	else
		for i = 1, 4 do UI.HitMarkerLines[i].Visible = false end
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
		UI.CrosshairLines[1].Visible = true; UI.CrosshairLines[1].BackgroundColor3 = cCol; UI.CrosshairLines[1].Size = UDim2.fromOffset(thick, len); UI.CrosshairLines[1].Position = UDim2.fromOffset(cx.X, cx.Y - g - len * 0.5)
		UI.CrosshairLines[2].Visible = true; UI.CrosshairLines[2].BackgroundColor3 = cCol; UI.CrosshairLines[2].Size = UDim2.fromOffset(thick, len); UI.CrosshairLines[2].Position = UDim2.fromOffset(cx.X, cx.Y + g + len * 0.5)
		UI.CrosshairLines[3].Visible = true; UI.CrosshairLines[3].BackgroundColor3 = cCol; UI.CrosshairLines[3].Size = UDim2.fromOffset(len, thick); UI.CrosshairLines[3].Position = UDim2.fromOffset(cx.X - g - len * 0.5, cx.Y)
		UI.CrosshairLines[4].Visible = true; UI.CrosshairLines[4].BackgroundColor3 = cCol; UI.CrosshairLines[4].Size = UDim2.fromOffset(len, thick); UI.CrosshairLines[4].Position = UDim2.fromOffset(cx.X + g + len * 0.5, cx.Y)

		if GetSetting("CustomCrosshair", "CenterDot") then
			UI.CrosshairDot.Visible = true
			UI.CrosshairDot.BackgroundColor3 = cCol
			UI.CrosshairDot.Size = UDim2.fromOffset(thick + 1, thick + 1)
			UI.CrosshairDot.Position = UDim2.fromOffset(cx.X, cx.Y)
		else
			UI.CrosshairDot.Visible = false
		end
	else
		for i = 1, 4 do UI.CrosshairLines[i].Visible = false end
		UI.CrosshairDot.Visible = false
	end

	-- TargetHUD (supports Player or Bot target)
	local hudTarget = target
	if Modules.TargetHUD.Enabled and (GetSetting("TargetHUD", "Mode") == "Crosshair") and not hudTarget and not State.LockedBot and Camera then
		local vp = Camera.ViewportSize
		hudTarget = TargetSys.FindCrosshairTarget(Vector2.new(vp.X * 0.5, vp.Y * 0.5))
	end
	local hChar = hudTarget and hudTarget.Character
	local hRoot = hChar and hChar:FindFirstChild("HumanoidRootPart")
	if Modules.TargetHUD.Enabled and hudTarget and TargetSys.IsCharacterAlive(hudTarget, hChar) and hRoot then
		UI.TargetHUD.Visible = true
		local tHum = hChar:FindFirstChildOfClass("Humanoid")
		local dist = myRootPos and math.floor((hRoot.Position - myRootPos).Magnitude) or 0
		local hp = tHum and math.max(math.floor(tHum.Health + 0.5), 0) or 0
		local maxHp = tHum and math.max(math.floor(tHum.MaxHealth + 0.5), 1) or 100
		local hpGoal = math.clamp(hp / maxHp, 0, 1)
		targetHPSmooth = targetHPSmooth + (hpGoal - targetHPSmooth) * math.clamp(dt * 14, 0.08, 1)
		targetHPTrail = targetHPTrail + (hpGoal - targetHPTrail) * math.clamp(dt * 4, 0.03, 1)

		UI.TargetNameLbl.Text = hudTarget.DisplayName
		UI.TargetSubLbl.Text = string.format("%d / %d HP  •  %dm", hp, maxHp, dist)
		UI.TargetHPFill.Size = UDim2.fromScale(targetHPSmooth, 1)
		UI.TargetHPTrail.Size = UDim2.fromScale(math.max(targetHPSmooth, targetHPTrail), 1)

		if lastTargetId ~= hudTarget.UserId then
			lastTargetId = hudTarget.UserId
			targetHPSmooth = hpGoal
			targetHPTrail = hpGoal
			local cached = State.AvatarCache[hudTarget.UserId]
			if cached then
				UI.TargetAvatar.Image = cached
				UI.TargetAvatar.BackgroundTransparency = 1
			else
				UI.TargetAvatar.Image = ""
				UI.TargetAvatar.BackgroundTransparency = 0.25
				local uid = hudTarget.UserId
				task.spawn(function()
					local ok, img = pcall(function()
						return Players:GetUserThumbnailAsync(uid, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
					end)
					if not State.Unloaded and ok and img and img ~= "" then
						State.AvatarCache[uid] = img
						if lastTargetId == uid and UI.TargetAvatar and UI.TargetAvatar.Parent then
							UI.TargetAvatar.Image = img
							UI.TargetAvatar.BackgroundTransparency = 1
						end
					end
				end)
			end
		end
	elseif Modules.TargetHUD.Enabled and State.LockedBot then
		local bRoot, _, _, bHp, bMaxHp = TargetSys.GetBotInfo(State.LockedBot, false)
		if bRoot then
			UI.TargetHUD.Visible = true
			local dist = myRootPos and math.floor((bRoot.Position - myRootPos).Magnitude) or 0
			local hp = math.max(math.floor(bHp + 0.5), 0)
			local maxHp = math.max(math.floor(bMaxHp + 0.5), 1)
			local hpGoal = math.clamp(hp / maxHp, 0, 1)
			if lastTargetId ~= State.LockedBot then
				lastTargetId = State.LockedBot
				targetHPSmooth = hpGoal
				targetHPTrail = hpGoal
				UI.TargetAvatar.Image = ""
				UI.TargetAvatar.BackgroundTransparency = 0.25
			else
				targetHPSmooth = targetHPSmooth + (hpGoal - targetHPSmooth) * math.clamp(dt * 14, 0.08, 1)
				targetHPTrail = targetHPTrail + (hpGoal - targetHPTrail) * math.clamp(dt * 4, 0.03, 1)
			end
			UI.TargetNameLbl.Text = "[BOT] " .. State.LockedBot.Name
			UI.TargetSubLbl.Text = string.format("%d / %d HP  •  %dm", hp, maxHp, dist)
			UI.TargetHPFill.Size = UDim2.fromScale(targetHPSmooth, 1)
			UI.TargetHPTrail.Size = UDim2.fromScale(math.max(targetHPSmooth, targetHPTrail), 1)
		else
			UI.TargetHUD.Visible = false
		end
	else
		UI.TargetHUD.Visible = false
	end

	-- BlockReach 3D preview
	local rPos, _, rGrid = TargetSys.GetReachTarget()
	if rPos then
		UI.ReachPreview.Transparency = 0.72
		UI.ReachPreview.Size = Vector3.new(rGrid, rGrid, rGrid)
		UI.ReachPreview.CFrame = CFrame.new(rPos)
		UI.ReachPreview.Color = th.Accent
		UI.ReachBox.Color3 = th.Bright
		UI.ReachBox.Visible = true
	else
		UI.ReachPreview.Transparency = 1
		UI.ReachBox.Visible = false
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

		UpdateKeyCap(UI.KeyCapFrames.W, UserInputService:IsKeyDown(Enum.KeyCode.W))
		UpdateKeyCap(UI.KeyCapFrames.A, UserInputService:IsKeyDown(Enum.KeyCode.A))
		UpdateKeyCap(UI.KeyCapFrames.S, UserInputService:IsKeyDown(Enum.KeyCode.S))
		UpdateKeyCap(UI.KeyCapFrames.D, UserInputService:IsKeyDown(Enum.KeyCode.D))
		UpdateKeyCap(UI.KeyCapFrames.LMB, UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1))
		UpdateKeyCap(UI.KeyCapFrames.RMB, UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2))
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
			UI.UpdateWatermarkText(math.floor(fpsSmooth + 0.5), ping)
		end
		if Modules.CoordsHud.Enabled and myRootPos and Camera then
			local look = Camera.CFrame.LookVector
			local ang = math.deg(math.atan2(look.X, -look.Z)) % 360
			UI.CoordsText.Text = string.format(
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
		hx, hy = UI.RadarBox.AbsoluteSize.X * 0.5, UI.RadarBox.AbsoluteSize.Y * 0.5
		maxR = math.min(hx, hy) - 5
	end

	for i = 1, #players do
		local p = players[i]
		if p ~= LocalPlayer then
			if radarOn and maxR > 4 then
				local c = p.Character
				local r = c and c:FindFirstChild("HumanoidRootPart")
				if TargetSys.IsCharacterAlive(p, c) and r then
					local blip = State.RadarBlips[p]
					if not blip or not blip.Parent then
						blip = Instance.new("Frame")
						blip.AnchorPoint = Vector2.new(0.5, 0.5)
						blip.Size = UDim2.fromOffset(5, 5)
						blip.BorderSizePixel = 0
						blip.ZIndex = 7
						blip.Parent = UI.RadarBox
						AddCorner(blip, 99)
						State.RadarBlips[p] = blip
					end
					local rel = Camera.CFrame:PointToObjectSpace(r.Position)
					local vec = Vector2.new((rel.X / rRange) * maxR, (rel.Z / rRange) * maxR)
					if vec.Magnitude > maxR then vec = vec.Unit * maxR end
					blip.Visible = true
					blip.BackgroundColor3 = TargetSys.IsFriend(p) and Color3.fromRGB(52, 211, 153) or ((p == State.LockedTarget) and Color3.fromRGB(244, 63, 94) or (TargetSys.IsTeammate(p) and Color3.fromRGB(52, 211, 153) or th.Bright))
					blip.Position = UDim2.fromOffset(hx + vec.X, hy + vec.Y)
				elseif State.RadarBlips[p] then
					State.RadarBlips[p].Visible = false
				end
			elseif State.RadarBlips[p] then
				State.RadarBlips[p].Visible = false
			end

			Esp.UpdateESP(p, myRootPos, th)
		end
	end
	Esp.UpdateBotsESP(myRootPos, th)
end))

-- Auto-load saved/synced config silently on startup, then sync with Cloudflare per @Nick
local loadedLocalOnStart = Cfg.Load(true)
if GetSetting("ConfigManager", "CloudSync") then
	task.spawn(function()
		Cfg.LoadCloud(true, loadedLocalOnStart, true)
	end)
elseif not loadedLocalOnStart and GetSetting("ConfigManager", "AutoSave") then
	Cfg.Save(true)
end
UI.RefreshFOVCircle()
if Modules.MenuBlur.Enabled and State.MenuOpen then
	UI.MenuBlur.Enabled = true
	UI.MenuBlur.Size = GetSetting("MenuBlur", "BlurSize") or 18
else
	UI.MenuBlur.Enabled = false
	UI.MenuBlur.Size = 0
end
UI.SelectCategory("Combat", true)
UI.ApplyTheme()
UI.RefreshArrayList()
