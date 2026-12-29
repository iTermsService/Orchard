if game.GameId ~= 10779839913 then return end
if not game:IsLoaded() then game.Loaded:Wait() end


local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TextService = game:GetService("TextService")
local Workspace = game:GetService("Workspace")

local ROOT =
	"https://raw.githubusercontent.com/SlamminPig/6FootScripts/refs/heads/main/Utilities/Linoria/"
local Library = loadstring(game:HttpGet(ROOT .. "Library.lua"))()
local ThemeManager = loadstring(game:HttpGet(ROOT .. "ThemeManager.lua"))()
local SaveManager = loadstring(game:HttpGet(ROOT .. "SaveManager.lua"))()
local Win32 = loadstring(
	game:HttpGet("https://raw.githubusercontent.com/iTermsService/Orchard/refs/heads/main/API/Win32.luau")
)()

local Configs = ReplicatedStorage:WaitForChild("Configs")
local Calculations = require(Configs:WaitForChild("Calculations"))
local Places = require(Configs:WaitForChild("Places"))

local Client = ReplicatedStorage:WaitForChild("Client")
local Controllers = Client:WaitForChild("Controllers")
local Interface = Client:WaitForChild("Game"):WaitForChild("Interface")
local AutoRejoinController = require(Controllers:WaitForChild("AutoRejoinController"))
local TrainingGuideController = require(Controllers:WaitForChild("TrainingGuideController"))
local CategoryModule = require(Interface:WaitForChild("CategoryModule"))
local PlayerDataClient = require(Interface:WaitForChild("PlayerDataClient"))
local StatModuleClient = require(Interface:WaitForChild("StatModuleClient"))

local Dictionaries = ReplicatedStorage:WaitForChild("Dictionaries")
local Champions = require(Dictionaries:WaitForChild("Champions"))
local Stats = require(Dictionaries:WaitForChild("Stats"))
local Marketplace = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("Marketplace"))
local RSPackage = ReplicatedStorage:WaitForChild("RSPackage")
local ShortNumber = require(RSPackage:WaitForChild("Modules"):WaitForChild("ShortNumber"))
local Events = RSPackage:WaitForChild("Events")
local GeneralEvent = Events:WaitForChild("GeneralEvent") :: RemoteEvent
local GeneralFunction = Events:WaitForChild("GeneralFunction") :: RemoteFunction
local StatFunction = Events:WaitForChild("StatFunction") :: RemoteFunction


local ERROR_CALL_NOT_IMPLEMENTED = 120
local ERROR_TIMEOUT = 1460

local STAT_COOLDOWNS: { [string]: number } = {
	Strength = 0.54,
	Durability = 0.54,
	Chakra = 0.88,
	Sword = 0.54,
	Agility = 1.54,
	Speed = 1.84
}

local UPGRADE_STATS = { "Strength", "Durability", "Chakra", "Sword", "Agility", "Speed", "Slayer" }


type Champion = {
	Name: string,
	RarityColor: Color3?
}

type StatUpgradeInfo = {
	stat: string,
	multiplier: number,
	cost: number,
	currency: string,
	currencyLabel: string,
	atCap: boolean,
	canAfford: boolean
}

type InfoLabelSetter = (text: string) -> ()
type ValueControl<T> = { Value: T }

type WatermarkSelection = {
	Time: boolean?,
	Elapsed: boolean?
}


local SetTrainingInfo: InfoLabelSetter?
local SetUpgradeInfo: InfoLabelSetter?

local ShowWatermark: ValueControl<boolean>
local WatermarkInfo: ValueControl<WatermarkSelection>


local function Elevate(): ()
	if setthreadidentity then
		pcall(setthreadidentity, 8)
	end
end

local function NotImplemented(): boolean
	Win32.SetLastError(ERROR_CALL_NOT_IMPLEMENTED)
	Library:Notify(string.format("Error %d: ERROR_CALL_NOT_IMPLEMENTED", Win32.GetLastError()))
	return false
end

local function GetServer(): string
	local serverMode = ReplicatedStorage:GetAttribute("ServerMode")
	if serverMode == nil then
		local deadline = Win32.GetTickCount64() + 10000
		repeat
			task.wait(0.1)
			serverMode = ReplicatedStorage:GetAttribute("ServerMode")
		until serverMode ~= nil or Win32.GetTickCount64() >= deadline

		if serverMode == nil then
			Win32.SetLastError(ERROR_TIMEOUT)
			return "Unknown"
		end
	end

	return if serverMode == "Fresh" then "Fresh Start" else tostring(serverMode)
end

local function MoveRoot(root: BasePart, humanoid: Humanoid, target: CFrame): ()
	if humanoid.Sit then
		humanoid.Sit = false
	end
	root.CFrame = target
	root.AssemblyLinearVelocity = Vector3.zero
	root.AssemblyAngularVelocity = Vector3.zero
end

local lastStreamPos: Vector3? = nil

local function RequestStream(position: Vector3, force: boolean?): ()
	if
		force
		or not lastStreamPos
		or (position - lastStreamPos).Magnitude > 64
		or Library:Every("RequestStream", 1)
	then
		lastStreamPos = position
		task.spawn(pcall, Players.LocalPlayer.RequestStreamAroundAsync, Players.LocalPlayer, position)
	end
end

local function AnchorAt(maid, root: BasePart, humanoid: Humanoid, position: Vector3): boolean
	local attachment = root:FindFirstChild("RootAttachment") or root:FindFirstChild("RootRigAttachment")
	if not attachment or not attachment:IsA("Attachment") then
		maid.AnchorPos = nil
		maid.AnchorOri = nil
		return false
	end

	RequestStream(position, false)

	local desired = CFrame.new(position)
	local pos = maid.AnchorPos :: AlignPosition?
	local ori = maid.AnchorOri :: AlignOrientation?
	local valid = pos ~= nil and pos.Parent == root and pos.Attachment0 == attachment
		and ori ~= nil and ori.Parent == root and ori.Attachment0 == attachment

	if not valid then
		maid.AnchorPos = nil
		maid.AnchorOri = nil
		MoveRoot(root, humanoid, desired)

		local alignPos = Instance.new("AlignPosition")
		alignPos.Mode = Enum.PositionAlignmentMode.OneAttachment
		alignPos.Attachment0 = attachment
		alignPos.RigidityEnabled = true
		alignPos.Position = position
		alignPos.Parent = root
		maid.AnchorPos = alignPos

		local alignOri = Instance.new("AlignOrientation")
		alignOri.Mode = Enum.OrientationAlignmentMode.OneAttachment
		alignOri.Attachment0 = attachment
		alignOri.RigidityEnabled = true
		alignOri.CFrame = desired
		alignOri.Parent = root
		maid.AnchorOri = alignOri
		return true
	end

	if (root.Position - position).Magnitude > 4 then
		MoveRoot(root, humanoid, desired)
	end

	local activePos = pos :: AlignPosition
	local activeOri = ori :: AlignOrientation
	activePos.Position = position
	activeOri.CFrame = desired
	return true
end


local function FormatColor(color: Color3?): string
	if typeof(color) ~= "Color3" then return "#FFFFFF" end
	if color.R == 0 and color.G == 0 and color.B == 0 then return "#CBD5E1" end

	if 0.299 * color.R + 0.587 * color.G + 0.114 * color.B < 0.38 then
		local h, s, v = color:ToHSV()
		color = Color3.fromHSV(h, math.min(s, 0.85), math.max(v, 0.88))
	end

	return "#" .. color:ToHex():upper()
end

local function EscapeRichText(text: string): string
	return (text:gsub("[&<>]", {
		["&"] = "&amp;",
		["<"] = "&lt;",
		[">"] = "&gt;"
	}))
end

local function FormatInfoLine(title: string, value: string?, color: Color3?): string
	local hex = if value then FormatColor(color) else "#8B949E"
	return string.format(
		'<font color="#8B949E">%s:</font> <font color="%s">%s</font>',
		EscapeRichText(title),
		hex,
		EscapeRichText(value or "None")
	)
end

local function StyleGroupboxTitles(tab): ()
	Elevate()

	for title, groupbox in tab.Groupboxes do
		local container = groupbox.Container
		local parent = container and container.Parent
		if not parent then continue end

		-- The title and the collapse marker share the same parent.
		for _, child in parent:GetChildren() do
			if child:IsA("TextLabel") and child.Text == title then
				child.RichText = true
				child.Text = string.format(
					'<font color="#94A3B8"><b>%s</b></font>',
					EscapeRichText(string.upper(title))
				)
				break
			end
		end
	end
end

local function CreateInfoLabel(groupbox): InfoLabelSetter
	Elevate()

	local label = groupbox:AddLabel("", true).TextLabel
	label.RichText = true

	local params = Instance.new("GetTextBoundsParams")
	params.RichText = true

	local lastWidth = 0
	local measureVersion = 0

	return function(text: string)
		Elevate()

		local width = label.AbsoluteSize.X
		if label.Text == text and width == lastWidth then return end

		label.Text = text
		lastWidth = width
		if width <= 0 then return end

		measureVersion += 1
		local currentVersion = measureVersion

		params.Text = text
		params.Font = label.FontFace
		params.Size = label.TextSize
		params.Width = width

		local ok, bounds = pcall(TextService.GetTextBoundsAsync, TextService, params)
		Elevate()
		if currentVersion ~= measureVersion or not label.Parent then return end

		local height = if ok then bounds.Y else label.TextBounds.Y
		label.Size = UDim2.new(1, -4, 0, math.max(15, height))
		groupbox:Resize()
	end
end


local function GetBestChampionForTraining(
	stat: string,
	hasZone: boolean
): (Champion?, number?, number)
	local data = PlayerDataClient.Data
	local inventory = data and data.Champions
	if type(inventory) ~= "table" then
		return nil, nil, 0
	end

	local includeSword = stat == "Durability" and hasZone
	local bestChampion, bestIndex
	local bestScore, bestCoefficient = 0, 0

	for index, entry in inventory do
		local id = type(entry) == "table" and entry[1]
		local champion = id and Champions.Items[tostring(id)]
		local trainer = champion and champion.Abilities and champion.Abilities.AutoTrainer
		if type(trainer) ~= "table" then
			continue
		end

		local coefficient = tonumber(trainer[stat]) or 0
		if coefficient <= 0 then
			continue
		end

		local score = coefficient
		if includeSword then
			score += tonumber(trainer.Sword) or 0
		end

		-- Equal combined scores favor the stronger Durability bonus.
		if score > bestScore or (score == bestScore and coefficient > bestCoefficient) then
			bestChampion, bestIndex = champion, index
			bestScore, bestCoefficient = score, coefficient
		end
	end

	return bestChampion, bestIndex, bestScore
end

local function IsInDurabilityZone(position: Vector3): boolean
	local folder = ReplicatedStorage:FindFirstChild("TrainingZones")
	if not folder then return false end

	for _, child in folder:GetChildren() do
		if child:GetAttribute("Stat") ~= "Durability" then continue end
		local zonePos = child:GetAttribute("Position")
		local reach = (tonumber(child:GetAttribute("Reach")) or 20) + 5
		if typeof(zonePos) == "Vector3" and (position - zonePos).Magnitude <= reach then
			return true
		end
	end

	return false
end

local function GetSafeCFrame(fallback: CFrame?): CFrame?
	if fallback and not IsInDurabilityZone(fallback.Position) then
		return fallback
	end

	local spawns = Workspace:FindFirstChild("Spawns")
	if not spawns then return nil end

	for _, child in spawns:GetChildren() do
		if child:IsA("SpawnLocation") and child.Enabled then
			local candidate = child.CFrame + Vector3.new(0, 4, 0)
			if not IsInDurabilityZone(candidate.Position) then
				return candidate
			end
		end
	end

	return nil
end

local swordNeedsEquip = false

local function SetSword(maid, equipped: boolean): ()
	if not equipped then
		maid.Sword = nil
		swordNeedsEquip = false
		return
	end

	if not maid.Sword or swordNeedsEquip then
		swordNeedsEquip = false
		local ok = pcall(GeneralEvent.FireServer, GeneralEvent, "SE", true)
		if ok and not maid.Sword then
			maid.Sword = function()
				local character = Players.LocalPlayer.Character
				local humanoid = character and character:FindFirstChildOfClass("Humanoid")
				if humanoid and humanoid.Health > 0 then
					pcall(GeneralEvent.FireServer, GeneralEvent, "SE", false)
				end
			end
		end
	end
end

local function EnsureChampion(stat: string, hasZone: boolean): ()
	local _, slot, score = GetBestChampionForTraining(stat, hasZone)
	if not slot or score <= 0 then return end

	local data = PlayerDataClient.Data
	local equipped = data and data.EquippedChampion
	if type(equipped) == "table" and tonumber(equipped[2]) == slot then
		return
	end

	if not Library:Every("SummonChamp", 5.1) then return end
	pcall(GeneralFunction.InvokeServer, GeneralFunction, "SummonChamp", slot)
end

local function TrainStat(stat: string): ()
	if not Library:Every("Stat:" .. stat, STAT_COOLDOWNS[stat] or 0.54) then
		return
	end

	local ok, result = pcall(StatFunction.InvokeServer, StatFunction, "Stat", stat)
	if ok and result ~= nil and result ~= false then
		pcall(StatModuleClient.SuccessReturned, stat, result)
	elseif stat == "Sword" then
		swordNeedsEquip = true
	end
end

local function GetStatUpgradeInfo(stat: string): StatUpgradeInfo?
	local data = PlayerDataClient.Data
	local stats = data and data.Stats
	local entry = stats and stats[stat]
	local dict = Stats[stat]
	if type(entry) ~= "table" or not dict then
		return nil
	end

	local multiplier = tonumber(entry[2]) or 1
	local currency = dict.Currency or "Yen"
	local currencyLabel = dict.DisplayName or currency
	local cost = multiplier * 100
	local balance = tonumber(data[currency]) or 0
	local atCap = multiplier >= Calculations.MultiplierCap
		and not Marketplace.playerOwnsGamepass(Players.LocalPlayer, "noLimit")
	local canAfford = not atCap and balance >= cost

	return {
		stat = stat,
		multiplier = multiplier,
		cost = cost,
		currency = currency,
		currencyLabel = currencyLabel,
		atCap = atCap,
		canAfford = canAfford
	}
end

local function SyncUpgradeUI(stat: string, multiplier: number, currency: string): ()
	local dict = Stats[stat]
	if not dict then return end

	local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local main = playerGui and playerGui:FindFirstChild("Main")
	local category = main and main:FindFirstChild("Category")
	local frames = category and category:FindFirstChild("Frames")
	local statsFrame = frames and frames:FindFirstChild("Stats")
	local container = statsFrame and statsFrame:FindFirstChild("Container")
	if not container then return end

	local balanceText = ShortNumber.abr(PlayerDataClient.Data[currency])
	local details = container:FindFirstChild("PlayerDetails")
	local currencyFrame = details and details:FindFirstChild(currency)
	local detailLabel = currencyFrame and currencyFrame:FindFirstChild("TextLabel")
	if detailLabel and detailLabel:IsA("TextLabel") then
		detailLabel.Text = balanceText
	end

	if currency == "Yen" then
		local hudCurrency = main and main:FindFirstChild("CurrencyFrame")
		local hudYen = hudCurrency and hudCurrency:FindFirstChild("Yen")
		local hudLabel = hudYen and hudYen:FindFirstChild("TextLabel")
		if hudLabel and hudLabel:IsA("TextLabel") then
			hudLabel.Text = balanceText
		end
	elseif currency == "SpiritShards" then
		pcall(CategoryModule.UpdateSpiritShards)
	end

	local statList = container:FindFirstChild("Stats")
	local row = statList and statList:FindFirstChild(stat)
	if not row then return end

	local current = row:FindFirstChild("Current")
	local multLabel = current and current:FindFirstChild("Multiplier")
	if multLabel and multLabel:IsA("TextLabel") then
		multLabel.Text = "x" .. ShortNumber.abr(multiplier)
	end

	local upgradeButton = row:FindFirstChild("Upgrade")
	if upgradeButton and (upgradeButton:IsA("TextButton") or upgradeButton:IsA("TextLabel")) then
		local uncapped = multiplier < Calculations.MultiplierCap
			or Marketplace.playerOwnsGamepass(Players.LocalPlayer, "noLimit")
		if uncapped then
			upgradeButton.Text = string.format(
				"Upgrade [%s %s]",
				ShortNumber.abr(multiplier * 100),
				dict.DisplayName or currency
			)
		else
			upgradeButton.Text = "MAX"
		end
	end
end

local function UpgradeStat(stat: string): boolean
	local info = GetStatUpgradeInfo(stat)
	if not info or not info.canAfford then return false end

	local ok, result = pcall(GeneralFunction.InvokeServer, GeneralFunction, "Upgrade", stat)
	if not ok or type(result) ~= "table" or result[1] == nil then
		return false
	end

	PlayerDataClient.Data.Stats[stat][2] = result[1]
	PlayerDataClient.Data[info.currency] = result[2]
	SyncUpgradeUI(stat, result[1], info.currency)
	return true
end


local function UpdateTrainingInfo(): ()
	if not SetTrainingInfo then return end

	local stat = Options.Stat.Value
	local zone = TrainingGuideController.BestZones()[stat]

	if zone and zone.locked then
		zone = nil
	end

	local champion = GetBestChampionForTraining(stat, zone ~= nil)
	local zoneText = zone
		and string.format("%s (x%s)", zone.areaName, ShortNumber.abr(zone.multiply))

	local zoneLine = FormatInfoLine(
		"Zone",
		zoneText,
		zone and TrainingGuideController.ColourOf(stat)
	)
	local championLine = FormatInfoLine(
		"Champion",
		champion and champion.Name,
		champion and champion.RarityColor
	)
	SetTrainingInfo(zoneLine .. "\n" .. championLine)
end

local function UpdateUpgradeInfo(): ()
	if not SetUpgradeInfo then return end

	local selected = Options.UpgradeStats.Value
	local lines = {}

	for _, stat in UPGRADE_STATS do
		if not selected[stat] then continue end
		local info = GetStatUpgradeInfo(stat)
		if not info then continue end

		local value = if info.atCap
			then string.format("x%s (MAX)", ShortNumber.abr(info.multiplier))
			else string.format(
				"x%s (%s %s)",
				ShortNumber.abr(info.multiplier),
				ShortNumber.abr(info.cost),
				info.currencyLabel
			)
		local color = if info.atCap or info.canAfford
			then Color3.fromRGB(107, 203, 119)
			else Color3.fromRGB(203, 213, 225)
		table.insert(lines, FormatInfoLine(stat, value, color))
	end

	SetUpgradeInfo(if #lines > 0 then table.concat(lines, "\n") else FormatInfoLine("Upgrades", nil))
end


local Trainer = Library.Maid.new()
local origin: CFrame? = nil

local function CaptureOrigin(root: BasePart): ()
	if origin then return end
	origin = root.CFrame

	Trainer.Origin = function()
		-- Clear constraints before restoring CFrame (Maid Pass 2 order is arbitrary).
		Trainer.AnchorPos = nil
		Trainer.AnchorOri = nil

		local target = origin
		origin = nil
		if not target then return end

		local character = Players.LocalPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local currentRoot = character and character:FindFirstChild("HumanoidRootPart")
		if humanoid and humanoid.Health > 0 and currentRoot and currentRoot:IsA("BasePart") then
			RequestStream(target.Position, true)
			MoveRoot(currentRoot, humanoid, target)
		end
	end
end

local function LeaveZone(root: BasePart, humanoid: Humanoid): ()
	local wasAnchored = Trainer.AnchorPos ~= nil or Trainer.AnchorOri ~= nil
	Trainer.AnchorPos = nil
	Trainer.AnchorOri = nil

	if IsInDurabilityZone(root.Position) or (wasAnchored and origin ~= nil) then
		CaptureOrigin(root)
		local safe = GetSafeCFrame(origin)
		if safe then
			RequestStream(safe.Position, true)
			MoveRoot(root, humanoid, safe)
		end
	end
end

local function AutoTrain(isEnabled: boolean): ()
	Trainer:DoCleaning()
	origin = nil
	if not isEnabled then return end

	local lastCharacter = Players.LocalPlayer.Character
	Trainer.Character = Library:OnCharacter(function(character, CharacterMaid, humanoid)
		local function OnReset(): ()
			origin = nil
			Trainer.AnchorPos = nil
			Trainer.AnchorOri = nil
			Trainer.Sword = nil
		end

		if lastCharacter and lastCharacter ~= character then
			OnReset()
		end
		lastCharacter = character

		if humanoid then
			CharacterMaid.Died = humanoid.Died:Connect(OnReset)
		end
	end)

	Trainer.Loop = Library:Loop(nil, function()
		local character = Players.LocalPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if not humanoid or humanoid.Health <= 0 or not root or not root:IsA("BasePart") then
			return
		end

		local stat = Options.Stat.Value
		local zone = TrainingGuideController.BestZones()[stat]

		if zone and zone.locked then
			zone = nil
		end

		if zone then
			CaptureOrigin(root)
			if not AnchorAt(Trainer, root, humanoid, zone.position) then return end
		else
			LeaveZone(root, humanoid)
		end

		local activeStat = if stat == "Durability" and zone then "Sword" else stat
		SetSword(Trainer, activeStat == "Sword")
		EnsureChampion(stat, zone ~= nil)
		TrainStat(activeStat)
	end)
end


local Upgrader = Library.Maid.new()

local function GetCheapestUpgrade(selected: { [string]: boolean }): string?
	local bestStat: string? = nil
	local bestCost = math.huge

	for _, stat in UPGRADE_STATS do
		if not selected[stat] then continue end
		local info = GetStatUpgradeInfo(stat)
		if info and info.canAfford and info.cost < bestCost then
			bestStat = stat
			bestCost = info.cost
		end
	end

	return bestStat
end

local function AutoUpgrade(isEnabled: boolean): ()
	Upgrader:DoCleaning()
	if not isEnabled then return end

	Upgrader.Loop = Library:Loop(0.15, function()
		local stat = GetCheapestUpgrade(Options.UpgradeStats.Value)
		if stat and UpgradeStat(stat) then
			UpdateUpgradeInfo()
		end
	end)
end


local function UpdateWatermark(): ()
	if not ShowWatermark.Value then
		Library:SetWatermarkVisibility(false)
		return
	end

	local selectedValues = WatermarkInfo.Value
	local watermark = { "Orchard" }

	if selectedValues.Time then
		table.insert(watermark, "{time}")
	end

	if selectedValues.Elapsed then
		table.insert(watermark, "{elapsed}")
	end

	Library:SetWatermark(table.concat(watermark, " | "))
end


local windowFooter = string.format("%s | %s", GetServer(), Places.getDisplayName() or "Unknown")
Elevate()

local Window = Library:CreateWindow({
	Title = "[🎟️NEW PASSES] OG Anime Fighting Simulator",
	Center = true,
	Footer = windowFooter,
	AutoShow = true,
	KeybindNotify = false
})

local Tabs = {
	Main = Window:AddTab("Main"),
	Settings = Window:AddTab("Settings")
}


local Training = Tabs.Main:AddLeftGroupbox("TRAIN STATS")

Training:AddDropdown("Stat", {
	Values = { "Strength", "Durability", "Chakra", "Sword", "Agility", "Speed" },
	Text = "Select a Stat",
	Callback = UpdateTrainingInfo,
	Default = "Strength"
})

Training:AddToggle("TrainStat", {
	Text = "Auto Train",
	Callback = AutoTrain
})

Training:AddBlank(3)
SetTrainingInfo = CreateInfoLabel(Training)

Training:AddDivider()

Training:AddDropdown("UpgradeStats", {
	Values = UPGRADE_STATS,
	AllowNull = true,
	Text = "Upgrade Stats",
	Multi = true,
	Callback = UpdateUpgradeInfo,
	Default = { "Strength" }
})

Training:AddToggle("UpgradeStat", {
	Text = "Auto Upgrade",
	Callback = AutoUpgrade
})

Training:AddBlank(3)
SetUpgradeInfo = CreateInfoLabel(Training)


ThemeManager:SetLibrary(Library)
ThemeManager:SetFolder("Orchard")
ThemeManager:ApplyToTab(Tabs.Settings)

local Credits = Tabs.Settings:AddRightGroupbox("Credits")

Credits:AddLabel("Inori - UI Library")
Credits:AddLabel("Wally - UI Library")
Credits:AddLabel("Stefanuk - UI Library")
Credits:AddLabel("mstudio45 - UI Library")
Credits:AddLabel("6F4H - UI Library")
Credits:AddLabel("Lunarbine - Scripting")

Credits:AddButton("Discord Server", NotImplemented)
Credits:AddButton("Copy Script", NotImplemented):AddButton("Unload Script", function()
	Library:Unload()
end)

Library:AddMenuKeybind(Credits, {
	Text = "Menu Bind",
	Default = "RightAlt"
})

ShowWatermark = Credits:AddToggle("ShowWatermark", {
	Text = "Show Watermark",
	Default = false,
	Callback = UpdateWatermark
})

local WatermarkSettings = Credits:AddDependencyBox()

WatermarkInfo = WatermarkSettings:AddDropdown("WatermarkInfo", {
	Values = { "Time", "Elapsed" },
	AllowNull = true,
	Text = "Watermark Info",
	Multi = true,
	Callback = UpdateWatermark
})

WatermarkSettings:AddButton("Reset Watermark Position", function()
	Library:ResetWatermarkPosition()
end)

WatermarkSettings:SetupDependencies({
	{ ShowWatermark, true }
})


SaveManager:SetFolder("Orchard")
SaveManager:SetLibrary(Library)
SaveManager:IgnoreThemeSettings()
SaveManager:BuildConfigSection(Tabs.Settings)
for _, tab in Tabs do
	StyleGroupboxTitles(tab)
end
SaveManager:LoadAutoloadConfig()


local Maid = Library.Maid.new()

Library:Spawn(function()
	local connection = getconnections(Players.LocalPlayer.Idled)[1]
	if connection and connection.Enabled then
		connection:Disable()

		Maid:GiveTask(function()
			if not connection.Enabled then
				connection:Enable()
			end
		end)
	end
end)

Library:Spawn(function()
	local ping = debug.getupvalue(AutoRejoinController.Start, 3)
	if ping == nil or isfunctionhooked(ping) then
		return
	end

	local original
	original = hookfunction(ping, function(...)
		local previous = debug.getupvalue(original, 2)
		debug.setupvalue(original, 2, os.clock())
		local result = table.pack(pcall(original, ...))
		debug.setupvalue(original, 2, previous)

		if not result[1] then
			error(result[2], 0)
		end
		return table.unpack(result, 2, result.n)
	end)

	Maid:GiveTask(function()
		if isfunctionhooked(ping) then
			restorefunction(ping)
		end
	end)
end)

Library:OnCharacter(function(character, CharacterMaid)
	CharacterMaid:GiveTask(RunService.PreSimulation:Connect(function()
		if not character:FindFirstChild("HumanoidRootPart") then
			return
		end

		for _, child in character:GetChildren() do
			if not child:IsA("BasePart") or not child.CanCollide then
				continue
			end

			if not CharacterMaid[child] then
				CharacterMaid[child] = function()
					child.CanCollide = true
				end
			end

			child.CanCollide = false
		end
	end))
end)


Library:Loop(0.4, function()
	UpdateTrainingInfo()
	UpdateUpgradeInfo()
end)
UpdateWatermark()
