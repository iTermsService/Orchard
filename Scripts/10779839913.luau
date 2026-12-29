if game.GameId ~= 10779839913 then return end
if not game:IsLoaded() then game.Loaded:Wait() end


local HttpService = game:GetService("HttpService")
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
	game:HttpGet(
		"https://raw.githubusercontent.com/iTermsService/Orchard/refs/heads/main/API/Win32.luau"
	)
)()

local Configs = ReplicatedStorage:WaitForChild("Configs")
local Calculations = require(Configs:WaitForChild("Calculations"))
local ChikaraChampionSlots = require(Configs:WaitForChild("ChikaraChampionSlots"))
local Places = require(Configs:WaitForChild("Places"))
local WeeklyQuestsConfig = require(Configs:WaitForChild("WeeklyQuests"))

local Client = ReplicatedStorage:WaitForChild("Client")
local Controllers = Client:WaitForChild("Controllers")
local Interface = Client:WaitForChild("Game"):WaitForChild("Interface")
local AutoRejoinController = require(Controllers:WaitForChild("AutoRejoinController"))
local TrainingGuideController = require(Controllers:WaitForChild("TrainingGuideController"))
local AuraHandler = require(Interface:WaitForChild("AuraHandler"))
local BattlePass = require(Interface:WaitForChild("BattlePass"))
local CategoryModule = require(Interface:WaitForChild("CategoryModule"))
local ChampionsClient = require(Interface:WaitForChild("ChampionsClient"))
local ClassClient = require(Interface:WaitForChild("ClassClient"))
local DialogueModule = require(Interface:WaitForChild("DialogueModule"))
local NotifModule = require(Interface:WaitForChild("NotifModule"))
local PlayerDataClient = require(Interface:WaitForChild("PlayerDataClient"))
local SpecialsClient = require(Interface:WaitForChild("SpecialsClient"))
local StatModuleClient = require(Interface:WaitForChild("StatModuleClient"))
local StoreModule = require(Interface:WaitForChild("StoreModule"))
local WeeklyQuests = require(Interface:WaitForChild("WeeklyQuests"))

local Dictionaries = ReplicatedStorage:WaitForChild("Dictionaries")
local Auras = require(Dictionaries:WaitForChild("Auras"))
local Champions = require(Dictionaries:WaitForChild("Champions"))
local Classes = require(Dictionaries:WaitForChild("Classes"))
local Quests = require(Dictionaries:WaitForChild("Quests"))
local SpecialsFolder = Dictionaries:WaitForChild("Specials")
local Fruit = require(SpecialsFolder:WaitForChild("Fruit"))
local Stats = require(Dictionaries:WaitForChild("Stats"))
local Marketplace = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("Marketplace"))
local RSPackage = ReplicatedStorage:WaitForChild("RSPackage")
local ProductsPasses = require(RSPackage:WaitForChild("Modules"):WaitForChild("ProductsPasses"))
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

local QUEST_NPCS: { string } = {
	"Boom",
	"Giovanni",
	"Sword Master",
	"Ghoul",
	"Hermit",
	"Deko",
	"Armino",
	"Tanjiron",
	"Deko Mastering",
	"Doh",
	"Orochi",
	"Uzoi",
	"Tanjiron (Cloud)",
	"Inozuki",
	"Wan",
	"Yaku"
}

local SPECIAL_MASTERS: { [string]: { key: string, id: string } } = {
	Tanjiron = { key = "BreathStyles", id = "1" },
	["Deko Mastering"] = { key = "Quirk", id = "1" },
	Doh = { key = "Stand", id = "5" }
}

local CLASS_STATS = { "Strength", "Sword", "Durability", "Chakra", "Agility", "Speed" }

local CRATE_COOLDOWN = 3.75
local CRATE_SETTLE = 4.1
local FRUIT_REMOVE_COST = 50

local EXCLUSIVE_WORKERS = { "TrainStat", "AutoQuest", "AutoDaily", "AutoWeekly", "AutoClass" }

local COLOR_LABEL = "#E2E8F0"
local COLOR_VALUE = "#FFFFFF"
local COLOR_SECONDARY = "#94A3B8"
local COLOR_MUTED = "#6E7681"
local COLOR_SUCCESS = "#4ADE80"
local COLOR_ACTIVE = "#38BDF8"
local COLOR_AVAILABLE = "#FACC15"
local COLOR_YEN = "#FFDF94"
local COLOR_CHIKARA = "#FF90EB"
local COLOR_SPIRIT = "#C8FF8C"
local COLOR_DANGER = "#F87171"

local SPECIAL_COST = 5000
local SHOP_COOLDOWN = 2.1
local AURA_COOLDOWN = 3.1

local SPECIAL_CATEGORIES: { { label: string, key: string, update: string } } = {
	{ label = "Stands", key = "Stand", update = "UpdateStands" },
	{ label = "Kagune", key = "Kagune", update = "UpdateKagunes" },
	{ label = "Quirks", key = "Quirk", update = "UpdateQuirks" },
	{ label = "Grimoires", key = "Grimoire", update = "UpdateGrimoires" },
	{ label = "Breathing Styles", key = "BreathStyles", update = "UpdateBreaths" },
	{ label = "Kekkei Genkai", key = "Bloodlines", update = "UpdateBloodines" },
	{ label = "Armament Full Control Art", key = "Arnament", update = "UpdateArnaments" },
	{ label = "Ignition Abilities", key = "Pyrokinesis", update = "UpdatePyrokinesis" },
	{ label = "Cursed Techniques", key = "CursedTechniques", update = "UpdateTechnique" },
	{ label = "Nen", key = "Nen", update = "UpdateNen" },
	{ label = "Magic", key = "MagicRelease", update = "UpdateMagicRelease" }
}

local SPECIAL_NAMES: { [string]: { [string]: string } } = {
	Stand = {
		["Hierophant Lime"] = "Hierophant Green",
		["Magician's Crimson"] = "Magician's Red",
		["Purple Smog"] = "Purple Haze",
		["Killer King"] = "Killer Queen",
		["Celestial Diamond"] = "Star Platinum",
		["Time Crusader"] = "The World",
		["Celestial Diamond Over Heaven"] = "Star Platinum Over Heaven",
		["Guardian's Arm"] = "Tusk ACT4",
		["Crafted in Heaven"] = "Made in Heaven",
		["Lord Crimson"] = "King Crimson"
	},
	Kagune = {
		["Eye Patch"] = "Ken Kaneki's Rinkaku",
		["Jason"] = "Yakumo Oomori's Rinkaku",
		["Centipede"] = "Centipede Kakuja",
		["One Eye"] = "One-Eyed Owl",
		["Blue Steel"] = "Tatara's Kakuja"
	},
	Quirk = {
		["Belly Laser"] = "Navel Laser",
		["Cremation"] = "Blueflame",
		["Half-Hot Half-Cold"] = "Half-Cold Half-Hot",
		["One For Everything"] = "One For All",
		["Hell Flame"] = "Hellflame"
	},
	Grimoire = {
		["Water Grimoire"] = "Water Magic",
		["Wind Grimoire"] = "Wind Magic",
		["Demon Grimoire"] = "Anti Magic"
	},
	BreathStyles = {
		["Water Style"] = "Water Breathing",
		["Thunder Style"] = "Thunder Breathing",
		["Wind Style"] = "Wind Breathing",
		["Sound Style"] = "Sound Breathing",
		["Flame Style"] = "Flame Breathing",
		["Moon Style"] = "Moon Breathing"
	},
	Bloodlines = {
		["Copy Eyes"] = "Sharingan",
		["White Eyes"] = "Byakugan",
		["Itachu's Copy Eyes"] = "Itachi's Mangekyo Sharingan",
		["Ripple Eyes"] = "Rinnegan"
	},
	Arnament = {
		["Support Arnament"] = "ALfheim Magic",
		["Vecta Sword"] = "Emperor Vector",
		["Black Swordsman Armament"] = "Elucidator & Dark Repulser",
		["Time Sword"] = "Time Piercing Sword"
	},
	Pyrokinesis = {
		["Electricity"] = "Haumea's Electricity",
		["Radiation"] = "Radioactive Flames",
		["Devil's Flame"] = "Devil's Footprints"
	},
	CursedTechniques = {
		["Straw Doll"] = "Straw Doll Technique",
		["Ratio"] = "Ratio Technique",
		["Volcano"] = "Disaster Flames"
	},
	Nen = {
		["Hisoka"] = "Bungee Gum",
		["Kelloa"] = "Godspeed",
		["Gon"] = "Jajanken",
		["Buddha"] = "100-Type Guanyin Bodhisattva"
	},
	MagicRelease = {
		["Ice Maker"] = "Ice-Make",
		["Fire Dragon Slayer"] = "Fire Dragon Slayer Magic",
		["Lightning Dragon Slayer"] = "Lightning Dragon Slayer Magic"
	}
}

local CAPSULE_BOARDS: { { label: string, id: number } } = {
	{ label = "Chikara (5K)", id = 1 },
	{ label = "Chikara (10K)", id = 3 },
	{ label = "Spirit (20K)", id = 2 },
	{ label = "Spirit (25M)", id = 4 },
	{ label = "Spirit (3T)", id = 5 }
}

local AURA_CHESTS: { { label: string, key: string, isBody: boolean } } = {
	{ label = "Christmas (Sword)", key = "Christmas", isBody = false },
	{ label = "Gold (Sword)", key = "Gold", isBody = false },
	{ label = "Dark (Body)", key = "Dark", isBody = true },
	{ label = "Electric (Sword)", key = "Electric", isBody = false },
	{ label = "Sayan (Body)", key = "Sayan", isBody = true },
	{ label = "Burning (Sword)", key = "Burning", isBody = false }
}

local CHAMPION_NAMES: { [string]: string } = {
	["1"] = "Levi",
	["2"] = "Sakura",
	["3"] = "Piccolo",
	["4"] = "All Might",
	["5"] = "Killua",
	["6"] = "Sanji",
	["7"] = "Jotaro",
	["8"] = "Luffy",
	["9"] = "Kaneki",
	["10"] = "Deku",
	["11"] = "Yami",
	["12"] = "Jiraiya",
	["13"] = "Vegeta",
	["14"] = "Naruto",
	["15"] = "Boros",
	["16"] = "Tanjiro",
	["17"] = "Ichigo (Hollow Mask)",
	["18"] = "Goku (SSJB)",
	["19"] = "Madara",
	["20"] = "Shanks",
	["21"] = "Kirito (Aincrad)",
	["22"] = "Endeavor",
	["23"] = "Sasuke",
	["24"] = "Itachi",
	["25"] = "Genos",
	["26"] = "Asta",
	["27"] = "Meliodas",
	["28"] = "Gon",
	["29"] = "Asuna",
	["30"] = "Escanor (The One)",
	["31"] = "Shinra",
	["32"] = "Mihawk",
	["33"] = "Kakashi",
	["34"] = "Eren",
	["35"] = "Marco",
	["36"] = "Uraraka",
	["37"] = "Rock Lee",
	["38"] = "Zenitsu",
	["39"] = "Bakugo",
	["40"] = "Rengoku",
	["41"] = "Bercouli",
	["42"] = "Eugeo",
	["43"] = "Akaza",
	["45"] = "Aizawa",
	["46"] = "Pain",
	["47"] = "Vegeta (UE)",
	["48"] = "Nezuko",
	["49"] = "Gilgamesh",
	["50"] = "Giorno",
	["51"] = "Majin Buu",
	["52"] = "Mirio",
	["53"] = "Hawks",
	["54"] = "Goku Black (SSJR)",
	["56"] = "Shinobu",
	["57"] = "Giyu",
	["58"] = "Itadori",
	["59"] = "Yoriichi",
	["60"] = "Goku (Drip)",
	["61"] = "Gojo",
	["62"] = "Deku (OFA 100%)",
	["63"] = "Naruto (KCM)",
	["64"] = "Broly (FPSSJ)",
	["65"] = "Goku (MUI)",
	["66"] = "Luffy (Snakeman)",
	["67"] = "Rimuru (Demon Lord)",
	["68"] = "Aizen",
	["69"] = "Eren (S4)",
	["70"] = "Uzui",
	["71"] = "Gyutaro",
	["72"] = "Natsu",
	["73"] = "Nicholas the Renegade",
	["74"] = "Cha Hae-In",
	["75"] = "Baek Yoonho",
	["76"] = "Beru",
	["77"] = "Sung Jinwoo",
	["78"] = "Igris",
	["79"] = "Baran",
	["80"] = "Tanjiro (Mask)",
	["81"] = "Inosuke",
	["82"] = "Kokushibo",
	["83"] = "All For One"
}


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

type QuestStage = {
	Type: string,
	Title: string?,
	Boss: string?,
	Special: string?,
	NPCName: string?,
	Details: {
		Stats: { string }?,
		Goal: { number }?
	}?
}

type NPCQuest = {
	npc: string,
	status: string,
	stageNum: number,
	totalStages: number,
	stageData: QuestStage?,
	progress: { number }?,
	readyToTurnIn: boolean,
	canComplete: boolean
}

type TimedQuest = {
	Id: string,
	Type: string,
	Stats: { string }?,
	Goal: { number },
	Current: { number },
	Finished: boolean
}

type WeeklyState = {
	Ends: number,
	Quests: { [string]: TimedQuest }
}

type DragonOrb = {
	model: Model,
	clickPart: BasePart,
	clickDetector: ClickDetector
}

type NPCProgress = {
	Stage: number,
	Progress: { number },
	Finished: boolean
}

type ClassEntry = {
	Name: string,
	YenPerMin: number,
	Price: number,
	Requirements: { [string]: number }?
}

type FruitItem = {
	Name: string,
	Rarity: number?,
	RarityColor: Color3?,
	ShopOnly: boolean?
}

type CrateTarget = {
	model: Instance,
	clickBox: BasePart,
	clickDetector: ClickDetector
}

type FruitTarget = {
	id: string,
	name: string,
	model: Model,
	clickBox: BasePart,
	clickDetector: ClickDetector
}

type SpecialEntry = {
	id: string,
	rarity: number,
	name: string,
	color: Color3?
}

type CapsuleEntry = {
	id: string,
	rarity: number,
	name: string,
	color: Color3?
}

type AuraEntry = {
	id: string,
	rarity: number,
	chance: number,
	name: string,
	color: Color3?,
	isBody: boolean
}

type InfoLabelSetter = (text: string) -> ()
type ValueControl<T> = { Value: T }

type WatermarkSelection = {
	Time: boolean?,
	Elapsed: boolean?
}


local SetTrainingInfo: InfoLabelSetter?
local SetUpgradeInfo: InfoLabelSetter?
local SetQuestInfo: InfoLabelSetter?
local SetClassInfo: InfoLabelSetter?
local SetCrateInfo: InfoLabelSetter?
local SetFruitInfo: InfoLabelSetter?
local SetSpecialInfo: InfoLabelSetter?
local SetCapsuleInfo: InfoLabelSetter?
local SetAuraInfo: InfoLabelSetter?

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
		task.spawn(
			pcall,
			Players.LocalPlayer.RequestStreamAroundAsync,
			Players.LocalPlayer,
			position
		)
	end
end

local function AnchorAt(maid, root: BasePart, humanoid: Humanoid, position: Vector3): boolean
	local attachment = root:FindFirstChild("RootAttachment")
		or root:FindFirstChild("RootRigAttachment")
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
	return "#" .. color:ToHex():upper()
end

local function EscapeRichText(text: string): string
	return (text:gsub("[&<>]", {
		["&"] = "&amp;",
		["<"] = "&lt;",
		[">"] = "&gt;"
	}))
end

local function FormatRichLine(title: string, valueHtml: string): string
	return string.format(
		'<font color="%s">%s:</font> %s',
		COLOR_LABEL,
		EscapeRichText(title),
		valueHtml
	)
end

local function FormatInfoLine(title: string, value: string?, color: Color3?): string
	local text = EscapeRichText(value or "None")
	if
		value
		and typeof(color) == "Color3"
		and color.R == 0
		and color.G == 0
		and color.B == 0
	then
		return FormatRichLine(
			title,
			string.format(
				'<stroke color="#FFFFFF" thickness="1"><font color="#000000">%s</font></stroke>',
				text
			)
		)
	end

	local hex = if value then FormatColor(color) else COLOR_SECONDARY
	return FormatRichLine(title, string.format('<font color="%s">%s</font>', hex, text))
end

local titleLabels: { TextLabel } = {}

local function StyleTitleLabel(label: TextLabel, title: string): ()
	label.RichText = false
	label.Text = string.upper(title)
	label.FontFace = Font.new(label.FontFace.Family, Enum.FontWeight.Bold)
	label.TextColor3 = Library.AccentColor

	local entry = Library.RegistryMap[label]
	if entry then
		entry.Properties.TextColor3 = "AccentColor"
	else
		Library:AddToRegistry(label, { TextColor3 = "AccentColor" })
	end

	if not table.find(titleLabels, label) then
		table.insert(titleLabels, label)
	end
end

local function RestyleTitleLabels(): ()
	Elevate()
	for _, label in titleLabels do
		if label.Parent then
			label.FontFace = Font.new(label.FontFace.Family, Enum.FontWeight.Bold)
		end
	end
end

local baseSetFont = Library.SetFont
if type(baseSetFont) == "function" then
	Library.SetFont = function(self, font)
		local ok = baseSetFont(self, font)
		if ok then
			RestyleTitleLabels()
		end
		return ok
	end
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
				StyleTitleLabel(child, title)
				break
			end
		end
	end
end

local function AddSubheader(groupbox, title: string): ()
	Elevate()

	local label = groupbox:AddLabel("", false).TextLabel
	StyleTitleLabel(label, title)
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


local function GetChampionName(id: string?, champion: Champion?): string?
	if id and CHAMPION_NAMES[id] then
		return CHAMPION_NAMES[id]
	end
	return champion and champion.Name
end

local function GetBestChampionForTraining(
	stat: string,
	hasZone: boolean
): (Champion?, number?, number, string?)
	local data = PlayerDataClient.Data
	local inventory = data and data.Champions
	if type(inventory) ~= "table" then
		return nil, nil, 0, nil
	end

	local includeSword = stat == "Durability" and hasZone
	local bestChampion, bestIndex, bestId
	local bestScore, bestCoefficient = 0, 0

	for index, entry in inventory do
		local rawId = type(entry) == "table" and entry[1]
		local id = if rawId ~= nil then tostring(rawId) else nil
		local champion = id and Champions.Items[id]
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
			bestChampion, bestIndex, bestId = champion, index, id
			bestScore, bestCoefficient = score, coefficient
		end
	end

	return bestChampion, bestIndex, bestScore, bestId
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

local function SyncCurrencyUI(currency: string): ()
	local data = PlayerDataClient.Data
	if type(data) ~= "table" then return end

	local balanceText = ShortNumber.abr(data[currency])
	local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local main = playerGui and playerGui:FindFirstChild("Main")
	local category = main and main:FindFirstChild("Category")
	local frames = category and category:FindFirstChild("Frames")
	local statsFrame = frames and frames:FindFirstChild("Stats")
	local container = statsFrame and statsFrame:FindFirstChild("Container")
	local details = container and container:FindFirstChild("PlayerDetails")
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
	elseif currency == "Chikara" then
		pcall(CategoryModule.UpdateChikara)
	elseif currency == "SpiritShards" then
		pcall(CategoryModule.UpdateSpiritShards)
	end
end

local function SyncUpgradeUI(stat: string, multiplier: number, currency: string): ()
	local dict = Stats[stat]
	if not dict then return end

	SyncCurrencyUI(currency)

	local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local main = playerGui and playerGui:FindFirstChild("Main")
	local category = main and main:FindFirstChild("Category")
	local frames = category and category:FindFirstChild("Frames")
	local statsFrame = frames and frames:FindFirstChild("Stats")
	local container = statsFrame and statsFrame:FindFirstChild("Container")
	local statList = container and container:FindFirstChild("Stats")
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

local dailyQuests: { [string]: TimedQuest } = {}
local weeklyQuests: WeeklyState = { Ends = 0, Quests = {} }
local npcProgress: { [string]: NPCProgress } = {}
local claimingDaily = false
local claimingWeekly = false

local function GetDailyList(): Instance?
	local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local main = playerGui and playerGui:FindFirstChild("Main")
	local category = main and main:FindFirstChild("Category")
	local frames = category and category:FindFirstChild("Frames")
	local daily = frames and frames:FindFirstChild("DailyQuests")
	local container = daily and daily:FindFirstChild("Container")
	return container and container:FindFirstChild("List")
end

local function SyncDailyClaimUI(id: string): ()
	local list = GetDailyList()
	local row = list and list:FindFirstChild(id)
	if row then
		local desc = row:FindFirstChild("Desc")
		if desc and desc:IsA("TextLabel") then
			desc.Text = "Daily Quest completed."
		end

		local bars = row:FindFirstChild("Bars")
		if bars then
			for _, child in bars:GetChildren() do
				local progress = child:FindFirstChild("Progress")
				if progress and progress:IsA("TextLabel") then
					progress.Text = "Completed"
				end

				local bar = child:FindFirstChild("Bar")
				if bar and bar:IsA("GuiObject") then
					bar.Size = UDim2.fromScale(1, 1)
				end
			end
		end

		local awardsFrame = row:FindFirstChild("Awards")
		if awardsFrame then
			local awardsLabel = awardsFrame:FindFirstChild("Awards")
			if awardsLabel and awardsLabel:IsA("GuiObject") then
				awardsLabel.Visible = false
			end

			local receive = awardsFrame:FindFirstChild("Receive")
			if receive and receive:IsA("TextButton") then
				receive.Visible = true
				receive.BackgroundColor3 = Color3.fromRGB(0, 170, 0)
				receive.Text = "Finished"
			end
		end
	end

	local data = PlayerDataClient.Data
	local classEntry = data and Classes.Classes[tostring(data.Class or "1")]
	local questDict = classEntry and classEntry.DailyQuests and classEntry.DailyQuests[id]
	if questDict and type(questDict.Awards) == "table" then
		for awardName, awardValue in questDict.Awards do
			if type(awardValue) == "number" then
				pcall(
					NotifModule.Notify,
					string.format("+ %s %s", ShortNumber.abr(awardValue), tostring(awardName))
				)
			end

			if awardName == "Yen" or awardName == "Chikara" then
				SyncCurrencyUI(awardName)
			elseif awardName == "XP" then
				pcall(BattlePass.Update, BattlePass)
			end
		end
	end
end

local function SyncWeeklyClaimUI(id: string, questData: TimedQuest): ()
	pcall(WeeklyQuests.Update, { [id] = questData })
	pcall(NotifModule.Notify, "+ " .. tostring(WeeklyQuestsConfig.XP) .. " XP")
	pcall(BattlePass.Update, BattlePass)
end

local function UpdateDailyQuest(id: string, update: any): ()
	if type(update) ~= "table" then return end

	local data = PlayerDataClient.Data
	local dailyData = data and data.DailyQuests
	local savedQuests = type(dailyData) == "table" and dailyData.Quests
	local saved = type(savedQuests) == "table" and savedQuests[id] or nil
	local existing = dailyQuests[id]

	local questType = if type(update.Type) == "string"
		then update.Type
		elseif existing then existing.Type
		elseif type(saved) == "table" and type(saved.Type) == "string" then saved.Type
		else ""
	local stats = if type(update.Stats) == "table"
		then update.Stats
		elseif existing then existing.Stats
		elseif type(saved) == "table" and type(saved.Stats) == "table" then saved.Stats
		else nil
	local goal = if type(update.Goal) == "table"
		then table.clone(update.Goal)
		elseif existing then table.clone(existing.Goal)
		elseif type(saved) == "table" and type(saved.Goal) == "table" then table.clone(saved.Goal)
		else {}
	local current = if type(update.Current) == "table"
		then table.clone(update.Current)
		elseif existing then table.clone(existing.Current)
		elseif type(saved) == "table" and type(saved.Current) == "table"
			then table.clone(saved.Current)
		else {}

	if existing then
		for idx, val in existing.Current do
			local numOld = tonumber(val) or 0
			local numNew = tonumber(current[idx]) or 0
			if numOld > numNew then
				current[idx] = numOld
			end
		end
	end

	local finished = update.Finished == true or (existing ~= nil and existing.Finished)

	dailyQuests[id] = {
		Id = id,
		Type = questType,
		Stats = stats,
		Goal = goal,
		Current = current,
		Finished = finished
	}
end

local function SyncDailyQuests(): ()
	local data = PlayerDataClient.Data
	local savedDaily = data and data.DailyQuests
	local quests = type(savedDaily) == "table" and savedDaily.Quests
	if type(quests) ~= "table" then return end

	local listFrame = GetDailyList()

	for id, q in quests do
		if type(q) ~= "table" then continue end
		local existing = dailyQuests[id]
		local current = if type(q.Current) == "table" then table.clone(q.Current) else {}
		if existing then
			for idx, val in existing.Current do
				local numOld = tonumber(val) or 0
				local numNew = tonumber(current[idx]) or 0
				if numOld > numNew then
					current[idx] = numOld
				end
			end
		end

		local entry: TimedQuest = {
			Id = id,
			Type = if type(q.Type) == "string" then q.Type else "",
			Stats = if type(q.Stats) == "table" then q.Stats else nil,
			Goal = if type(q.Goal) == "table" then table.clone(q.Goal) else {},
			Current = current,
			Finished = q.Finished == true or (existing ~= nil and existing.Finished)
		}

		local row = listFrame and listFrame:FindFirstChild(id)
		if row then
			local awards = row:FindFirstChild("Awards")
			local receive = awards and awards:FindFirstChild("Receive")
			if
				receive
				and receive:IsA("TextButton")
				and receive.Visible
				and receive.Text == "Finished"
			then
				entry.Finished = true
			end

			local bars = row:FindFirstChild("Bars")
			if bars then
				if entry.Type == "Stat" or entry.Type == "Increment" then
					local statsList = entry.Stats
					if statsList then
						for idx, statName in statsList do
							local barFrame = bars:FindFirstChild(statName)
							local bar = barFrame and barFrame:FindFirstChild("Bar")
							local progress = barFrame and barFrame:FindFirstChild("Progress")
							local goalVal = tonumber(entry.Goal[idx]) or 1
							local scaled = 0
							if progress and progress:IsA("TextLabel")
								and progress.Text == "Completed"
							then
								scaled = goalVal
							elseif bar and bar:IsA("GuiObject") then
								scaled = math.round(math.clamp(bar.Size.X.Scale, 0, 1) * goalVal)
							end

							if scaled > (tonumber(entry.Current[idx]) or 0) then
								entry.Current[idx] = scaled
							end
						end
					end
				else
					local barFrame = bars:FindFirstChild("ProgressBar")
					local bar = barFrame and barFrame:FindFirstChild("Bar")
					local progress = barFrame and barFrame:FindFirstChild("Progress")
					local goalVal = tonumber(entry.Goal[1]) or 1
					local scaled = 0
					if progress and progress:IsA("TextLabel")
						and progress.Text == "Completed"
					then
						scaled = goalVal
					elseif bar and bar:IsA("GuiObject") then
						scaled = math.round(math.clamp(bar.Size.X.Scale, 0, 1) * goalVal)
					end

					if scaled > (tonumber(entry.Current[1]) or 0) then
						entry.Current[1] = scaled
					end
				end
			end
		end

		dailyQuests[id] = entry
	end
end

local function IsQuestComplete(
	questType: string,
	statsList: { string }?,
	goalList: { number }?,
	currentList: { number }?
): boolean
	if type(goalList) ~= "table" or #goalList == 0 then
		return false
	end

	if questType == "Stat" or questType == "Increment" then
		local count = if statsList and #statsList > 0 then #statsList else #goalList
		for idx = 1, count do
			local goal = tonumber(goalList[idx]) or 0
			local cur = tonumber(currentList and currentList[idx]) or 0
			if cur < goal then
				return false
			end
		end
		return true
	end

	return (tonumber(currentList and currentList[1]) or 0) >= (tonumber(goalList[1]) or 0)
end

local function IsTrainableQuest(questType: string, statsList: { string }?): boolean
	if questType ~= "Stat" and questType ~= "Increment" then
		return false
	end
	if type(statsList) ~= "table" or #statsList == 0 then
		return false
	end

	for _, statName in statsList do
		if STAT_COOLDOWNS[statName] == nil then
			return false
		end
	end

	return true
end

local function IsDragonOrbQuest(id: string, quest: TimedQuest): boolean
	if quest.Type ~= "HiddenObject" then return false end

	local data = PlayerDataClient.Data
	local classEntry = data and Classes.Classes[tostring(data.Class or "1")]
	local questDict = classEntry and classEntry.DailyQuests and classEntry.DailyQuests[id]
	return questDict ~= nil
		and type(questDict.Object) == "table"
		and questDict.Object.Name == "Dragon Orb"
end

local function GetDragonOrbs(): { DragonOrb }
	local orbs: { DragonOrb } = {}
	local mouseIgnore = Workspace:FindFirstChild("MouseIgnore")
	if not mouseIgnore then return orbs end

	for _, child in mouseIgnore:GetChildren() do
		if child:IsA("Model") and child.Name == "Model" then
			local clickPart = child:FindFirstChild("ClickPart")
			local clickDetector = clickPart and clickPart:FindFirstChildOfClass("ClickDetector")
			if clickPart and clickPart:IsA("BasePart") and clickDetector then
				table.insert(orbs, {
					model = child,
					clickPart = clickPart,
					clickDetector = clickDetector
				})
			end
		end
	end

	return orbs
end

local function ClaimDragonOrb(isActive: () -> boolean): boolean
	if type(fireclickdetector) ~= "function" then return false end

	local orbs = GetDragonOrbs()
	if #orbs == 0 then return false end

	local character = Players.LocalPlayer.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if root and root:IsA("BasePart") then
		table.sort(orbs, function(a: DragonOrb, b: DragonOrb): boolean
			local distA = (a.clickPart.Position - root.Position).Magnitude
			local distB = (b.clickPart.Position - root.Position).Magnitude
			return distA < distB
		end)
	end

	local chosen = orbs[1]
	if not chosen or not chosen.model.Parent or not chosen.clickDetector.Parent then
		return false
	end

	fireclickdetector(chosen.clickDetector, 0)
	local deadline = os.clock() + 0.5
	while chosen.model.Parent and os.clock() < deadline and isActive() do
		task.wait(0.05)
	end

	return chosen.model.Parent == nil
end

local function GetQuestNPCs(): { string }
	local npcs = Workspace:FindFirstChild("NPCs")
	if not npcs then return {} end

	local list: { string } = {}
	for _, npcName in QUEST_NPCS do
		if npcs:FindFirstChild(npcName) then
			table.insert(list, npcName)
		end
	end

	return list
end

local function GetQuestTargets(): { string }
	local values = { "Auto" }
	for _, npcName in GetQuestNPCs() do
		table.insert(values, npcName)
	end

	return values
end

local function CountStages(npcTable: { [any]: any }): number
	local count = 0
	for k, v in npcTable do
		if type(v) == "table" and tonumber(k) ~= nil then
			count += 1
		end
	end

	return count
end

local function GetNPCQuests(): { NPCQuest }
	local items: { NPCQuest } = {}
	local data = PlayerDataClient.Data
	local savedQuests = data and data.Quests
	if type(savedQuests) ~= "table" then
		return items
	end

	for _, npcName in GetQuestNPCs() do
		local npcTable = Quests.Quests[npcName]
		if type(npcTable) ~= "table" then continue end

		local totalStages = CountStages(npcTable)
		local rawSaved = savedQuests[npcName]
		local snapshot = npcProgress[npcName]
		local status = "Locked"
		local stageNum = 0
		local stageData: QuestStage? = nil
		local progress: { number }? = nil
		local readyToTurnIn = false
		local canComplete = false

		if type(rawSaved) == "table" or snapshot then
			local rawStage = if type(rawSaved) == "table" then tonumber(rawSaved[1]) or 1 else 1
			if snapshot and snapshot.Stage >= rawStage then
				stageNum = snapshot.Stage
				progress = snapshot.Progress
				readyToTurnIn = snapshot.Finished
					or (type(rawSaved) == "table" and rawStage == snapshot.Stage
						and rawSaved[3] == true)
			elseif type(rawSaved) == "table" then
				stageNum = rawStage
				progress = if type(rawSaved[2]) == "table" then rawSaved[2] else nil
				readyToTurnIn = rawSaved[3] == true
			end

			if stageNum > totalStages then
				status = "Completed"
			else
				status = "Active"
				stageData = npcTable[tostring(stageNum)] :: QuestStage?
				canComplete = readyToTurnIn
					or (stageData ~= nil
						and IsTrainableQuest(stageData.Type, stageData.Details
							and stageData.Details.Stats))
			end
		else
			local reqLocked = false
			local req = npcTable.Requirements
			if type(req) == "table" and type(req.FinishQuest) == "table" then
				local reqNPC = req.FinishQuest[1]
				local reqStage = tonumber(req.FinishQuest[2]) or 0
				local reqSaved = savedQuests[reqNPC]
				if type(reqSaved) ~= "table" or (tonumber(reqSaved[1]) or 1) <= reqStage then
					reqLocked = true
				end
			end

			local master = SPECIAL_MASTERS[npcName]
			local mastered = false
			if master then
				local masterList = data.Mastering and data.Mastering[master.key]
				if type(masterList) == "table" and table.find(masterList, master.id) then
					mastered = true
				end
				if not mastered and tostring(data[master.key]) ~= master.id then
					reqLocked = true
				end
			end

			if mastered then
				status = "Completed"
			elseif reqLocked then
				status = "Locked"
			else
				status = "Available"
				stageData = npcTable["1"] :: QuestStage?
				canComplete = stageData ~= nil
					and IsTrainableQuest(stageData.Type, stageData.Details
						and stageData.Details.Stats)
			end
		end

		table.insert(items, {
			npc = npcName,
			status = status,
			stageNum = stageNum,
			totalStages = totalStages,
			stageData = stageData,
			progress = progress,
			readyToTurnIn = readyToTurnIn,
			canComplete = canComplete
		})
	end

	return items
end

local function ClaimDailyQuests(): number
	if claimingDaily then return 0 end
	claimingDaily = true

	local claimed = 0
	local okRun, err = pcall(function()
		SyncDailyQuests()

		local data = PlayerDataClient.Data
		local dailyData = data and data.DailyQuests
		local savedQuests = type(dailyData) == "table" and dailyData.Quests

		for id, q in dailyQuests do
			if Library.Unloaded then break end
			if q.Finished or not IsQuestComplete(q.Type, q.Stats, q.Goal, q.Current) then
				continue
			end

			local ok, ret = pcall(
				GeneralFunction.InvokeServer,
				GeneralFunction,
				"FinishDailyQuest",
				id
			)
			if ok and ret == 1 then
				q.Finished = true
				if type(savedQuests) == "table" and type(savedQuests[id]) == "table" then
					savedQuests[id].Finished = true
				end
				SyncDailyClaimUI(id)
				claimed += 1
			end
		end
	end)

	claimingDaily = false
	if not okRun then
		warn(err)
	end

	return claimed
end

local function ClaimWeeklyQuests(): number
	if claimingWeekly then return 0 end
	claimingWeekly = true

	local claimed = 0
	local okRun, err = pcall(function()
		for id, q in weeklyQuests.Quests do
			if Library.Unloaded then break end
			if q.Finished or not IsQuestComplete(q.Type, q.Stats, q.Goal, q.Current) then
				continue
			end

			local ok, ret = pcall(
				GeneralFunction.InvokeServer,
				GeneralFunction,
				"FinishWeeklyQuest",
				id
			)
			if ok and ret == 1 then
				q.Finished = true
				SyncWeeklyClaimUI(id, q)
				claimed += 1
			end
		end
	end)

	claimingWeekly = false
	if not okRun then
		warn(err)
	end

	return claimed
end

local function GetClassState(): (ClassEntry?, ClassEntry?, string?)
	local data = PlayerDataClient.Data
	if type(data) ~= "table" then
		return nil, nil, nil
	end

	local currentId = tonumber(data.Class) or 1
	local currentClass = Classes.Classes[tostring(currentId)]
	local nextId = tostring(currentId + 1)
	local nextClass = Classes.Classes[nextId]
	return currentClass, nextClass, if nextClass then nextId else nil
end

local function GetUnmetClassStats(classEntry: ClassEntry): ({ string }, boolean)
	local unmet: { string } = {}
	local blocked = false
	local data = PlayerDataClient.Data
	local stats = type(data) == "table" and data.Stats
	local reqs = classEntry.Requirements
	if type(reqs) ~= "table" then
		return unmet, blocked
	end

	for statName, reqVal in reqs do
		local entry = type(stats) == "table" and stats[statName]
		local curVal = if type(entry) == "table" then tonumber(entry[1]) or 0 else 0
		if curVal < (tonumber(reqVal) or 0) then
			if STAT_COOLDOWNS[statName] ~= nil then
				table.insert(unmet, statName)
			else
				blocked = true
			end
		end
	end

	if #unmet > 1 then
		local hasDurZone = false
		if table.find(unmet, "Durability") ~= nil then
			local durZone = TrainingGuideController.BestZones().Durability
			hasDurZone = durZone ~= nil and not durZone.locked
		end

		table.sort(unmet, function(a: string, b: string): boolean
			local ia = if a == "Durability" and hasDurZone then 1.9 else STAT_COOLDOWNS[a] or 0.54
			local ib = if b == "Durability" and hasDurZone then 1.9 else STAT_COOLDOWNS[b] or 0.54
			if ia ~= ib then return ia > ib end
			return a < b
		end)
	end

	return unmet, blocked
end

local function SyncClassUI(classId: string): ()
	local cells = ClassClient.ClassCells
	local cell = cells and cells[classId]
	local view = cell and cell:FindFirstChild("View")
	if view and view:IsA("TextButton") then
		view.Text = "Achieved"
	end

	local nextCell = cells and cells[tostring((tonumber(classId) or 0) + 1)]
	if nextCell then
		local lock = nextCell:FindFirstChild("Lock")
		if lock and lock:IsA("GuiObject") then
			lock.Visible = false
		end

		local nextView = nextCell:FindFirstChild("View")
		if nextView and nextView:IsA("GuiObject") then
			nextView.Visible = true
		end
	end

	local achievedClass = Classes.Classes[classId]
	local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local main = playerGui and playerGui:FindFirstChild("Main")
	local category = main and main:FindFirstChild("Category")
	local frames = category and category:FindFirstChild("Frames")
	local classesFrame = frames and frames:FindFirstChild("Classes")
	local classesContainer = classesFrame and classesFrame:FindFirstChild("Container")
	local details = classesContainer and classesContainer:FindFirstChild("Details")
	local classText = details and details:FindFirstChild("ClassText")
	if
		achievedClass
		and classText
		and classText:IsA("TextLabel")
		and classText.Text == achievedClass.Name
	then
		local buy = details:FindFirstChild("Buy")
		local buyLabel = buy and buy:FindFirstChild("TextLabel")
		if buyLabel and buyLabel:IsA("TextLabel") then
			buyLabel.Text = "Achieved"
		end
	end

	SyncCurrencyUI("Yen")

	local data = PlayerDataClient.Data
	local currentId = tostring(type(data) == "table" and data.Class or classId)
	local currentClass = Classes.Classes[currentId]
	local statsFrame = frames and frames:FindFirstChild("Stats")
	local statsContainer = statsFrame and statsFrame:FindFirstChild("Container")
	local playerDetails = statsContainer and statsContainer:FindFirstChild("PlayerDetails")
	local perMin = playerDetails and playerDetails:FindFirstChild("PerMinute")
	local perMinValue = perMin and perMin:FindFirstChild("Value")
	if currentClass and perMinValue and perMinValue:IsA("TextLabel") then
		perMinValue.Text = ShortNumber.abr(currentClass.YenPerMin)
	end

	pcall(StoreModule.ScaleYen, currentId)
end

local function UpgradeClass(nextId: string, nextClass: ClassEntry): boolean
	local data = PlayerDataClient.Data
	if type(data) ~= "table" then return false end
	if (tonumber(data.Yen) or 0) < (tonumber(nextClass.Price) or 0) then
		return false
	end

	local ok, result = pcall(GeneralFunction.InvokeServer, GeneralFunction, "Class", nextId)
	if Library.Unloaded or not ok or type(result) ~= "table" or result[1] ~= "C" then
		return false
	end

	PlayerDataClient.Data.Yen = result[2]
	PlayerDataClient.Data.Class = nextId
	SyncClassUI(nextId)
	return true
end

local fruitSignaturesBuilt = false
local fruitExactLookup: { [string]: string } = {}
local fruitMeshLookup: { [string]: string } = {}
local lastCrateClaim = 0

local function GetFruitNames(): { string }
	local ids: { string } = {}
	for id, item in Fruit.Items do
		if type(item) == "table" and type(item.Name) == "string" and not item.ShopOnly then
			table.insert(ids, tostring(id))
		end
	end
	table.sort(ids, function(a: string, b: string): boolean
		return (tonumber(a) or math.huge) < (tonumber(b) or math.huge)
	end)

	local names: { string } = {}
	for _, id in ids do
		local item = Fruit.Items[id] :: FruitItem?
		if item then
			table.insert(names, item.Name)
		end
	end
	return names
end

local function GetChikaraCrates(): { CrateTarget }
	local crates: { CrateTarget } = {}
	local mouseIgnore = Workspace:FindFirstChild("MouseIgnore")
	if not mouseIgnore then return crates end

	for _, child in mouseIgnore:GetChildren() do
		if child.Name ~= "ChikaraCrate" then continue end
		local clickBox = child:FindFirstChild("ClickBox")
			or (if child:IsA("Model") then child.PrimaryPart else nil)
		if not clickBox or not clickBox:IsA("BasePart") then continue end
		local clickDetector = clickBox:FindFirstChildOfClass("ClickDetector")
		if not clickDetector then continue end

		table.insert(crates, {
			model = child,
			clickBox = clickBox,
			clickDetector = clickDetector
		})
	end

	return crates
end

local function GetModelMeshKeys(model: Model): (string?, string?)
	local exactEntries: { string } = {}
	local meshEntries: { string } = {}

	for _, descendant in model:GetDescendants() do
		if not descendant:IsA("MeshPart") then continue end
		local color = descendant.Color
		local exactKey = string.format(
			"%s@%d,%d,%d",
			descendant.MeshId,
			math.round(color.R * 255),
			math.round(color.G * 255),
			math.round(color.B * 255)
		)
		table.insert(exactEntries, exactKey)
		table.insert(meshEntries, descendant.MeshId)
	end

	if #meshEntries == 0 then
		return nil, nil
	end

	table.sort(exactEntries)
	table.sort(meshEntries)
	return table.concat(exactEntries, "|"), table.concat(meshEntries, "|")
end

local function BuildFruitSignatures(): ()
	if fruitSignaturesBuilt then return end
	fruitSignaturesBuilt = true

	local fruitsFolder = RSPackage:FindFirstChild("Fruits")
	if not fruitsFolder then return end

	for id, item in Fruit.Items do
		if type(item) ~= "table" or type(item.Name) ~= "string" or item.ShopOnly then
			continue
		end

		local model = fruitsFolder:FindFirstChild(item.Name)
		if not model or not model:IsA("Model") then continue end

		local exactKey, meshKey = GetModelMeshKeys(model)
		local idStr = tostring(id)
		if exactKey then
			fruitExactLookup[exactKey] = idStr
		end
		if meshKey and not fruitMeshLookup[meshKey] then
			fruitMeshLookup[meshKey] = idStr
		end
	end
end

local function FindModelClickTarget(model: Model): (BasePart?, ClickDetector?)
	local preferred = model:FindFirstChild("ClickBox") or model.PrimaryPart
	if preferred and preferred:IsA("BasePart") then
		local detector = preferred:FindFirstChildOfClass("ClickDetector")
		if detector then
			return preferred, detector
		end
	end

	for _, child in model:GetChildren() do
		if child:IsA("BasePart") then
			local detector = child:FindFirstChildOfClass("ClickDetector")
			if detector then
				return child, detector
			end
		end
	end

	return nil, nil
end

local function ScanContainerForFruit(container: Instance?): FruitTarget?
	if not container then return nil end

	for _, child in container:GetChildren() do
		if not child:IsA("Model") then continue end
		if child.Name == "ChikaraCrate" or child:FindFirstChild("ClickPart") then
			continue
		end

		local clickBox, detector = FindModelClickTarget(child)
		if not clickBox or not detector then continue end

		local lookup = Fruit.IDLookUp and Fruit.IDLookUp[child.Name]
		local fruitId: string? = if lookup and not lookup.ShopOnly
			then tostring(lookup.ID)
			else nil
		if not fruitId then
			local exactKey, meshKey = GetModelMeshKeys(child)
			fruitId = (exactKey and fruitExactLookup[exactKey])
				or (meshKey and fruitMeshLookup[meshKey])
		end

		local item = fruitId and Fruit.Items[fruitId] :: FruitItem?
		if fruitId and item and not item.ShopOnly then
			return {
				id = fruitId,
				name = item.Name,
				model = child,
				clickBox = clickBox,
				clickDetector = detector
			}
		end
	end

	return nil
end

local function GetWorldDevilFruit(): FruitTarget?
	BuildFruitSignatures()

	local target = ScanContainerForFruit(Workspace:FindFirstChild("MiscModels"))
	if target then return target end

	target = ScanContainerForFruit(Workspace:FindFirstChild("MouseIgnore"))
	if target then return target end

	return ScanContainerForFruit(Workspace)
end

local function CanClaimDevilFruit(fruitId: string, fruitName: string): boolean
	local selectedOption = Options.SelectedFruits
	local selected = selectedOption and selectedOption.Value
	if type(selected) ~= "table" or not selected[fruitName] then
		return false
	end

	local data = PlayerDataClient.Data
	if type(data) ~= "table" then return false end

	local equippedId = tostring(data.Fruit or "0")
	if equippedId == fruitId then
		return false
	end

	if equippedId ~= "0" and Fruit.Items[equippedId] then
		return (tonumber(data.Chikara) or 0) >= FRUIT_REMOVE_COST
	end

	return true
end

local function SyncFruitUI(): ()
	pcall(SpecialsClient.UpdateFruits)
	SyncCurrencyUI("Chikara")
end

local specialDictCache: { [string]: any } = {}
local purchasedChampionSlots = 0

local function GetSpecialCategory(label: string?): { label: string, key: string, update: string }?
	if type(label) ~= "string" then return nil end

	for _, entry in SPECIAL_CATEGORIES do
		if entry.label == label then
			return entry
		end
	end

	return nil
end

local function GetSpecialLabels(): { string }
	local labels: { string } = {}
	for _, entry in SPECIAL_CATEGORIES do
		table.insert(labels, entry.label)
	end
	return labels
end

local function GetSpecialDict(key: string): any
	if not specialDictCache[key] then
		specialDictCache[key] = require(SpecialsFolder:WaitForChild(key))
	end
	return specialDictCache[key]
end

local function GetSpecialName(key: string, gameName: string): string
	local overrides = SPECIAL_NAMES[key]
	if overrides and overrides[gameName] then
		return overrides[gameName]
	end
	return gameName
end

local function GetSpecialItem(dict: any, id: string): any
	local items = dict and dict.Items
	if type(items) ~= "table" then return nil end
	return items[id] or items[tonumber(id)]
end

local function GetSpecialEntries(key: string): { SpecialEntry }
	local dict = GetSpecialDict(key)
	local items = dict and dict.Items
	local entries: { SpecialEntry } = {}
	if type(items) ~= "table" then return entries end

	for id, item in items do
		if type(item) == "table" and type(item.Name) == "string" and not item.ShopOnly then
			table.insert(entries, {
				id = tostring(id),
				rarity = tonumber(item.Rarity) or 0,
				name = GetSpecialName(key, item.Name),
				color = item.RarityColor
			})
		end
	end

	table.sort(entries, function(a: SpecialEntry, b: SpecialEntry): boolean
		if a.rarity ~= b.rarity then return a.rarity > b.rarity end
		return (tonumber(a.id) or math.huge) < (tonumber(b.id) or math.huge)
	end)

	return entries
end

local function GetSpecialTargetNames(label: string?): { string }
	local category = GetSpecialCategory(label)
	if not category then return {} end

	local names: { string } = {}
	for _, entry in GetSpecialEntries(category.key) do
		table.insert(names, entry.name)
	end
	return names
end

local function GetSpecialRollCost(key: string): number
	local data = PlayerDataClient.Data
	if key == "Quirk" and type(data) == "table" and data.FirstQuirk == true then
		return 0
	end
	return SPECIAL_COST
end

local function SyncSpecialUI(updateMethod: string): ()
	local updater = SpecialsClient[updateMethod]
	if type(updater) == "function" then
		pcall(updater)
	end
	SyncCurrencyUI("Chikara")
end

local function GetCapsuleBoardId(label: string?): number?
	if type(label) ~= "string" then return nil end

	for _, board in CAPSULE_BOARDS do
		if board.label == label then
			return board.id
		end
	end

	return nil
end

local function GetCapsuleLabels(): { string }
	local labels: { string } = {}
	for _, board in CAPSULE_BOARDS do
		table.insert(labels, board.label)
	end
	return labels
end

local function GetCapsuleEntries(boardId: number?): { CapsuleEntry }
	local entries: { CapsuleEntry } = {}
	if not boardId then return entries end

	local pool = Champions["Items" .. tostring(boardId)]
	if type(pool) ~= "table" then return entries end

	for id, item in pool do
		local idStr = tostring(id)
		local fullItem = Champions.Items and Champions.Items[idStr] :: Champion?
		local name = GetChampionName(idStr, fullItem)
		if name then
			table.insert(entries, {
				id = idStr,
				rarity = tonumber(type(item) == "table" and item.Rarity) or 0,
				name = name,
				color = fullItem and fullItem.RarityColor
			})
		end
	end

	table.sort(entries, function(a: CapsuleEntry, b: CapsuleEntry): boolean
		if a.rarity ~= b.rarity then return a.rarity > b.rarity end
		return (tonumber(a.id) or math.huge) < (tonumber(b.id) or math.huge)
	end)

	return entries
end

local function GetCapsuleTargetNames(label: string?): { string }
	local names: { string } = {}
	for _, entry in GetCapsuleEntries(GetCapsuleBoardId(label)) do
		table.insert(names, entry.name)
	end
	return names
end

local function GetChampionCapacity(): number
	local passSlots = if Marketplace.playerOwnsGamepass(Players.LocalPlayer, "eightChampionSlots")
		then 8
		else 0
	return 4
		+ purchasedChampionSlots
		+ passSlots
		+ ChikaraChampionSlots.Count(PlayerDataClient.Data)
end

local function SyncCapsuleUI(amount: number, rolledId: string?, autoSold: boolean): ()
	if amount == 1 and rolledId and not autoSold then
		local data = PlayerDataClient.Data
		local count = if type(data) == "table" and type(data.Champions) == "table"
			then #data.Champions
			else 0
		pcall(ChampionsClient.AddCell, rolledId, count)
	elseif amount == 10 then
		pcall(ChampionsClient.Refresh)
	end

	SyncCurrencyUI("Chikara")
	SyncCurrencyUI("SpiritShards")
end

local function GetAuraChest(label: string?): { label: string, key: string, isBody: boolean }?
	if type(label) ~= "string" then return nil end

	for _, chest in AURA_CHESTS do
		if chest.label == label then
			return chest
		end
	end

	return nil
end

local function GetAuraChestLabels(): { string }
	local labels: { string } = {}
	for _, chest in AURA_CHESTS do
		table.insert(labels, chest.label)
	end
	return labels
end

local function GetAuraChestPrice(key: string): number
	local auraProducts = ProductsPasses and ProductsPasses.Aura
	local entry = type(auraProducts) == "table" and auraProducts[key]
	if type(entry) == "table" and type(entry.Price) == "number" then
		return entry.Price
	end
	return 5000
end

local function GetAuraEntries(chestKey: string): { AuraEntry }
	local entries: { AuraEntry } = {}
	local pool = Auras[chestKey]
	local total = tonumber(Auras["Total" .. chestKey]) or 0
	if type(pool) ~= "table" or total <= 0 then
		return entries
	end

	for _, raw in pool do
		if type(raw) ~= "table" or raw.Id == nil then continue end
		local idStr = tostring(raw.Id)
		local auraData = Auras.Aura and Auras.Aura[idStr]
		if type(auraData) ~= "table" or type(auraData.Name) ~= "string" then
			continue
		end

		local rarity = tonumber(raw.Rarity) or 0
		table.insert(entries, {
			id = idStr,
			rarity = rarity,
			chance = math.floor((rarity / total) * 10000) / 100,
			name = auraData.Name,
			color = auraData.Color,
			isBody = auraData.BodyAura == true
		})
	end

	table.sort(entries, function(a: AuraEntry, b: AuraEntry): boolean
		if a.rarity ~= b.rarity then return a.rarity > b.rarity end
		return (tonumber(a.id) or math.huge) < (tonumber(b.id) or math.huge)
	end)

	return entries
end

local function GetAuraTargetNames(label: string?): { string }
	local chest = GetAuraChest(label)
	if not chest then return {} end

	local names: { string } = {}
	for _, entry in GetAuraEntries(chest.key) do
		table.insert(names, entry.name)
	end
	return names
end

local function IsAuraOwned(auraId: string): boolean
	local data = PlayerDataClient.Data
	local owned = type(data) == "table" and data.Aura
	if type(owned) ~= "table" then return false end

	for _, value in owned do
		if tostring(value) == auraId then
			return true
		end
	end

	return false
end

local function GetMissingAuraTargets(
	chestKey: string,
	selected: { [string]: boolean }?
): { [string]: boolean }
	local entries = GetAuraEntries(chestKey)
	local missing: { [string]: boolean } = {}
	local hasSelection = false

	if type(selected) == "table" then
		for _, entry in entries do
			if selected[entry.name] then
				hasSelection = true
				if not IsAuraOwned(entry.id) then
					missing[entry.id] = true
				end
			end
		end
	end

	if not hasSelection then
		for _, entry in entries do
			if not IsAuraOwned(entry.id) then
				missing[entry.id] = true
			end
		end
	end

	return missing
end

local function SyncAuraUI(auraId: string?): ()
	SyncCurrencyUI("Chikara")
	if not auraId then return end

	local data = PlayerDataClient.Data
	if type(data) == "table" and type(data.Aura) == "table" and not IsAuraOwned(auraId) then
		table.insert(data.Aura, auraId)
	end

	local playerGui = Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
	local main = playerGui and playerGui:FindFirstChild("Main")
	local category = main and main:FindFirstChild("Category")
	local frames = category and category:FindFirstChild("Frames")
	local auraFrame = frames and frames:FindFirstChild("Aura")
	local container = auraFrame and auraFrame:FindFirstChild("Container")
	local list = container and container:FindFirstChild("List")
	if not (list and list:FindFirstChild(auraId)) then
		pcall(AuraHandler.new, auraId)
	end
end


local function UpdateTrainingInfo(): ()
	if not SetTrainingInfo then return end

	local stat = Options.Stat.Value
	local zone = TrainingGuideController.BestZones()[stat]

	if zone and zone.locked then
		zone = nil
	end

	local champion, _, _, championId = GetBestChampionForTraining(stat, zone ~= nil)
	local zoneLine = FormatInfoLine(
		"Zone",
		zone and zone.areaName,
		zone and TrainingGuideController.ColourOf(stat)
	)
	local championLine = FormatInfoLine(
		"Champion",
		GetChampionName(championId, champion),
		champion and champion.RarityColor
	)
	SetTrainingInfo(zoneLine .. "\n" .. championLine)
end

local function UpdateUpgradeInfo(): ()
	if not SetUpgradeInfo then return end

	local selected = Options.UpgradeStats.Value
	local lines: { string } = {}

	for _, stat in UPGRADE_STATS do
		if not selected[stat] then continue end
		local info = GetStatUpgradeInfo(stat)
		if not info then continue end

		local multText = "x" .. ShortNumber.abr(info.multiplier)
		local costText = string.format("%s %s", ShortNumber.abr(info.cost), info.currencyLabel)
		local valueHtml = if info.atCap
			then string.format(
				'<font color="%s">%s</font> <font color="%s">MAX</font>',
				COLOR_VALUE,
				EscapeRichText(multText),
				COLOR_SUCCESS
			)
			else string.format(
				'<font color="%s">%s</font> <font color="%s">(%s)</font>',
				if info.canAfford then COLOR_SUCCESS else COLOR_VALUE,
				EscapeRichText(multText),
				if info.canAfford then COLOR_SECONDARY else COLOR_MUTED,
				EscapeRichText(costText)
			)
		table.insert(lines, FormatRichLine(stat, valueHtml))
	end

	SetUpgradeInfo(
		if #lines > 0 then table.concat(lines, "\n") else FormatInfoLine("Upgrades", nil)
	)
end

local function FormatStageProgress(
	npcName: string,
	stageData: QuestStage?,
	progress: { number }?
): string
	if not stageData or not stageData.Details then return "" end

	local details = stageData.Details
	local qType = stageData.Type

	if qType == "Stat" or qType == "Increment" then
		local statsList = details.Stats or {}
		local goalList = details.Goal or {}
		local parts: { string } = {}

		for idx, statName in statsList do
			local cur = tonumber(progress and progress[idx]) or 0
			local goal = tonumber(goalList[idx]) or 0
			local curText = EscapeRichText(ShortNumber.abr(cur))
			local goalText = EscapeRichText(ShortNumber.abr(goal))
			local singleSword = npcName == "Sword Master" and #statsList == 1
			local countColor = if cur >= goal then COLOR_SUCCESS else COLOR_VALUE
			local body: string

			if singleSword then
				body = string.format(
					'<font color="%s">%s/%s</font>',
					countColor,
					curText,
					goalText
				)
			else
				local hex = FormatColor(TrainingGuideController.ColourOf(statName))
				body = string.format(
					'<font color="%s">%s</font> <font color="%s">%s/%s</font>',
					hex,
					EscapeRichText(statName),
					countColor,
					curText,
					goalText
				)
			end

			table.insert(parts, body)
		end

		if #parts > 1 then
			return "\n" .. table.concat(parts, "\n")
		end
		return parts[1] or ""
	end

	local cur = tonumber(progress and progress[1]) or 0
	local goal = tonumber(details.Goal and details.Goal[1]) or 0
	local curText = EscapeRichText(ShortNumber.abr(cur))
	local goalText = EscapeRichText(ShortNumber.abr(goal))

	if qType == "SpecialKill" then
		local specialName = if stageData.Special == "Breathing Technique"
			then "Sword Style"
			else tostring(stageData.Special or "Special")
		return string.format(
			'<font color="%s">%s/%s</font> <font color="%s">%s Kills</font>',
			COLOR_VALUE,
			curText,
			goalText,
			COLOR_SECONDARY,
			EscapeRichText(specialName)
		)
	elseif qType == "Sword Kill" then
		return string.format(
			'<font color="%s">%s/%s</font> <font color="%s">Sword Kills</font>',
			COLOR_VALUE,
			curText,
			goalText,
			COLOR_SECONDARY
		)
	elseif qType == "Kill" then
		return string.format(
			'<font color="%s">%s/%s</font> <font color="%s">Player Kills</font>',
			COLOR_VALUE,
			curText,
			goalText,
			COLOR_SECONDARY
		)
	elseif qType == "Boss" then
		local bossLabel = if stageData.Boss and stageData.Boss ~= "Any"
			then tostring(stageData.Boss)
			else "Boss Kills"
		return string.format(
			'<font color="%s">%s/%s</font> <font color="%s">%s</font>',
			COLOR_VALUE,
			curText,
			goalText,
			COLOR_SECONDARY,
			EscapeRichText(bossLabel)
		)
	elseif qType == "OpenChampion" then
		local label = if goal == 1 then "Champion Roll" else "Champion Rolls"
		return string.format(
			'<font color="%s">%s/%s</font> <font color="%s">%s</font>',
			COLOR_VALUE,
			curText,
			goalText,
			COLOR_SECONDARY,
			label
		)
	elseif qType == "VisitTrainingArea" then
		local statsList = details.Stats or {}
		local goalList = details.Goal or {}
		local done = 0
		for idx = 1, #statsList do
			local val = tonumber(progress and progress[idx]) or 0
			if val >= (tonumber(goalList[idx]) or 1) then
				done += 1
			end
		end
		return string.format(
			'<font color="%s">%d/%d</font> <font color="%s">Training Areas</font>',
			COLOR_VALUE,
			done,
			#statsList,
			COLOR_SECONDARY
		)
	elseif qType == "TalkTo" then
		return string.format(
			'<font color="%s">Talk to</font> <font color="%s">%s</font>',
			COLOR_SECONDARY,
			COLOR_VALUE,
			EscapeRichText(tostring(stageData.NPCName or ""))
		)
	end

	return string.format(
		'<font color="%s">%s</font> <font color="%s">(%s/%s)</font>',
		COLOR_VALUE,
		EscapeRichText(tostring(stageData.Title or "")),
		COLOR_SECONDARY,
		curText,
		goalText
	)
end

local function UpdateQuestInfo(): ()
	if not SetQuestInfo then return end

	local selected = Options.QuestTarget.Value
	local turnInLines: { string } = {}
	local activeLines: { string } = {}
	local availableLines: { string } = {}
	local lines: { string } = {}
	local totalNPCs = 0
	local allCompleted = true

	for _, item in GetNPCQuests() do
		totalNPCs += 1
		if item.status ~= "Completed" then
			allCompleted = false
		end

		if selected == "Auto" then
			if item.status == "Completed" or item.status == "Locked" then
				continue
			end
		elseif item.npc ~= selected then
			continue
		end

		if item.status == "Completed" then
			table.insert(
				lines,
				string.format(
					'<font color="%s">%s:</font> <font color="%s">Completed</font>',
					COLOR_MUTED,
					EscapeRichText(item.npc),
					COLOR_SUCCESS
				)
			)
		elseif item.status == "Locked" then
			table.insert(
				lines,
				string.format(
					'<font color="%s">%s:</font> <font color="%s">Locked</font>',
					COLOR_MUTED,
					EscapeRichText(item.npc),
					COLOR_MUTED
				)
			)
		elseif item.status == "Available" then
			table.insert(
				availableLines,
				FormatRichLine(
					item.npc,
					string.format('<font color="%s">Not Started</font>', COLOR_AVAILABLE)
				)
			)
		elseif item.readyToTurnIn then
			table.insert(
				turnInLines,
				FormatRichLine(
					item.npc,
					string.format(
						'<font color="%s">Turn In</font> <font color="%s">(%d/%d)</font>',
						COLOR_SUCCESS,
						COLOR_SECONDARY,
						item.stageNum,
						item.totalStages
					)
				)
			)
		else
			table.insert(
				activeLines,
				FormatRichLine(
					item.npc,
					string.format(
						'<font color="%s">%d/%d</font>',
						COLOR_ACTIVE,
						item.stageNum,
						item.totalStages
					)
				)
			)
			if selected ~= "Auto" then
				local progressText = FormatStageProgress(item.npc, item.stageData, item.progress)
				local progressLine = if string.sub(progressText, 1, 1) == "\n"
					then string.format(
						'<font color="%s">Progress:</font>%s',
						COLOR_LABEL,
						progressText
					)
					else FormatRichLine("Progress", progressText)
				table.insert(activeLines, progressLine)
			end
		end

		if selected ~= "Auto" then
			break
		end
	end

	for _, line in turnInLines do
		table.insert(lines, line)
	end
	for _, line in activeLines do
		table.insert(lines, line)
	end
	for _, line in availableLines do
		table.insert(lines, line)
	end

	if #lines == 0 then
		if selected == "Auto" and totalNPCs > 0 and allCompleted then
			SetQuestInfo(FormatRichLine(
				"Quests",
				string.format('<font color="%s">All Completed</font>', COLOR_SUCCESS)
			))
		else
			SetQuestInfo(FormatInfoLine("Quests", nil))
		end
		return
	end

	SetQuestInfo(table.concat(lines, "\n"))
end

local function FormatPercent(current: number, target: number): string
	if target <= 0 then return "100.0%" end
	return string.format("%.1f%%", math.clamp((current / target) * 100, 0, 100))
end

local function UpdateClassInfo(): ()
	if not SetClassInfo then return end

	local data = PlayerDataClient.Data
	if type(data) ~= "table" then
		SetClassInfo(FormatInfoLine("Current", nil))
		return
	end

	local currentClass, nextClass = GetClassState()
	local lines = { FormatInfoLine("Current", currentClass and currentClass.Name) }
	if not nextClass then
		table.insert(
			lines,
			FormatRichLine(
				"Next",
				string.format('<font color="%s">Max Class Reached</font>', COLOR_SUCCESS)
			)
		)
		SetClassInfo(table.concat(lines, "\n"))
		return
	end

	table.insert(lines, FormatInfoLine("Next", nextClass.Name))

	local curIncome = EscapeRichText(ShortNumber.abr(currentClass and currentClass.YenPerMin or 0))
	local nextIncome = EscapeRichText(ShortNumber.abr(nextClass.YenPerMin or 0))
	local incomeHtml = string.format(
		'<font color="%s">%s -&gt; %s</font> <font color="%s">Yen/Min</font>',
		COLOR_VALUE,
		curIncome,
		nextIncome,
		COLOR_YEN
	)
	table.insert(lines, FormatRichLine("Income", incomeHtml))

	local stats = data.Stats
	local reqs = nextClass.Requirements
	if type(reqs) == "table" then
		for _, statName in CLASS_STATS do
			local reqVal = reqs[statName]
			if not reqVal then continue end

			local entry = type(stats) == "table" and stats[statName]
			local curVal = if type(entry) == "table" then tonumber(entry[1]) or 0 else 0
			local met = curVal >= reqVal
			local statHex = FormatColor(TrainingGuideController.ColourOf(statName))
			local curText = EscapeRichText(ShortNumber.abr(curVal))
			local reqText = EscapeRichText(ShortNumber.abr(reqVal))
			local line = string.format(
				'<font color="%s">%s:</font> <font color="%s">%s/%s</font> '
					.. '<font color="%s">(%s)</font>',
				statHex,
				EscapeRichText(statName),
				if met then COLOR_SUCCESS else COLOR_VALUE,
				curText,
				reqText,
				if met then COLOR_SECONDARY else COLOR_MUTED,
				FormatPercent(curVal, reqVal)
			)
			table.insert(lines, line)
		end
	end

	local price = tonumber(nextClass.Price) or 0
	local yen = tonumber(data.Yen) or 0
	local affordable = yen >= price
	local yenLine = string.format(
		'<font color="%s">Yen:</font> <font color="%s">%s/%s</font> '
			.. '<font color="%s">(%s)</font>',
		COLOR_YEN,
		if affordable then COLOR_SUCCESS else COLOR_VALUE,
		EscapeRichText(ShortNumber.abr(yen)),
		EscapeRichText(ShortNumber.abr(price)),
		if affordable then COLOR_SECONDARY else COLOR_MUTED,
		FormatPercent(yen, price)
	)
	table.insert(lines, yenLine)

	SetClassInfo(table.concat(lines, "\n"))
end

local function UpdateCrateInfo(): ()
	if not SetCrateInfo then return end

	local crateCount = #GetChikaraCrates()
	local cratesLine = FormatRichLine(
		"Chikara Crates",
		string.format(
			'<font color="%s">%d</font>',
			if crateCount > 0 then COLOR_CHIKARA else COLOR_SECONDARY,
			crateCount
		)
	)
	SetCrateInfo(cratesLine)
end

local function UpdateFruitInfo(): ()
	if not SetFruitInfo then return end

	local worldFruit = GetWorldDevilFruit()
	local worldItem = (worldFruit and Fruit.Items[worldFruit.id]) :: FruitItem?
	local data = PlayerDataClient.Data
	local equippedId = if type(data) == "table" then tostring(data.Fruit or "0") else "0"
	local equippedItem = Fruit.Items[equippedId] :: FruitItem?

	local worldLine = FormatInfoLine(
		"Devil Fruit",
		worldFruit and worldFruit.name,
		worldItem and worldItem.RarityColor
	)
	local equippedLine = FormatInfoLine(
		"Equipped Fruit",
		equippedItem and equippedItem.Name,
		equippedItem and equippedItem.RarityColor
	)
	SetFruitInfo(worldLine .. "\n" .. equippedLine)
end

local function UpdateSpecialInfo(): ()
	if not SetSpecialInfo then return end

	local category = GetSpecialCategory(
		Options.SelectedSpecialType and Options.SelectedSpecialType.Value
	)
	if not category then
		SetSpecialInfo(FormatInfoLine("Equipped", nil))
		return
	end

	local data = PlayerDataClient.Data
	local equippedId = if type(data) == "table" then tostring(data[category.key] or "0") else "0"
	local equippedItem = if equippedId ~= "0"
		then GetSpecialItem(GetSpecialDict(category.key), equippedId)
		else nil
	local equippedName = if type(equippedItem) == "table" and type(equippedItem.Name) == "string"
		then GetSpecialName(category.key, equippedItem.Name)
		else nil
	local equippedLine = FormatInfoLine(
		"Equipped",
		equippedName,
		if type(equippedItem) == "table" then equippedItem.RarityColor else nil
	)

	local cost = GetSpecialRollCost(category.key)
	local chikara = if type(data) == "table" then tonumber(data.Chikara) or 0 else 0
	local costHtml = if cost == 0
		then string.format('<font color="%s">FREE</font>', COLOR_SUCCESS)
		else string.format(
			'<font color="%s">%s Chikara</font>',
			if chikara >= cost then COLOR_CHIKARA else COLOR_MUTED,
			EscapeRichText(ShortNumber.abr(cost))
		)
	SetSpecialInfo(equippedLine .. "\n" .. FormatRichLine("Cost", costHtml))
end

local function UpdateCapsuleInfo(): ()
	if not SetCapsuleInfo then return end

	local boardId = GetCapsuleBoardId(Options.SelectedCapsule and Options.SelectedCapsule.Value)
	local currencyInfo = boardId and Champions.Currency and Champions.Currency[boardId]
	if not currencyInfo then
		SetCapsuleInfo(FormatInfoLine("Cost", nil))
		return
	end

	local currencyKey = tostring(currencyInfo[1] or "Chikara")
	local currencyLabel = tostring(currencyInfo[3] or currencyKey)
	local amount = if Options.CapsuleAmount and Options.CapsuleAmount.Value == "10" then 10 else 1
	local totalCost = (tonumber(currencyInfo[2]) or 0) * amount
	local data = PlayerDataClient.Data
	local balance = if type(data) == "table" then tonumber(data[currencyKey]) or 0 else 0
	local currencyColor = if currencyKey == "SpiritShards" then COLOR_SPIRIT else COLOR_CHIKARA
	local costHtml = string.format(
		'<font color="%s">%s %s</font>',
		if balance >= totalCost then currencyColor else COLOR_MUTED,
		EscapeRichText(ShortNumber.abr(totalCost)),
		EscapeRichText(currencyLabel)
	)

	local usedSlots = if type(data) == "table" and type(data.Champions) == "table"
		then #data.Champions
		else 0
	local maxSlots = GetChampionCapacity()
	local slotsHtml = string.format(
		'<font color="%s">%d / %d</font>',
		if usedSlots >= maxSlots then COLOR_DANGER else COLOR_VALUE,
		usedSlots,
		maxSlots
	)

	SetCapsuleInfo(
		FormatRichLine("Cost", costHtml) .. "\n" .. FormatRichLine("Slots", slotsHtml)
	)
end

local function UpdateAuraInfo(): ()
	if not SetAuraInfo then return end

	local chest = GetAuraChest(Options.SelectedAuraChest and Options.SelectedAuraChest.Value)
	if not chest then
		SetAuraInfo(FormatInfoLine("Chest", nil))
		return
	end

	local entries = GetAuraEntries(chest.key)
	local ownedCount = 0
	for _, entry in entries do
		if IsAuraOwned(entry.id) then
			ownedCount += 1
		end
	end

	local price = GetAuraChestPrice(chest.key)
	local data = PlayerDataClient.Data
	local chikara = if type(data) == "table" then tonumber(data.Chikara) or 0 else 0
	local lines = {
		FormatRichLine(
			"Type",
			string.format(
				'<font color="%s">%s</font>',
				COLOR_VALUE,
				if chest.isBody then "Body Aura" else "Sword Aura"
			)
		),
		FormatRichLine(
			"Owned",
			string.format(
				'<font color="%s">%d/%d</font>',
				if ownedCount >= #entries and #entries > 0 then COLOR_SUCCESS else COLOR_VALUE,
				ownedCount,
				#entries
			)
		),
		FormatRichLine(
			"Cost",
			string.format(
				'<font color="%s">%s Chikara</font>',
				if chikara >= price then COLOR_CHIKARA else COLOR_MUTED,
				EscapeRichText(ShortNumber.abr(price))
			)
		)
	}

	for _, entry in entries do
		local owned = IsAuraOwned(entry.id)
		local nameHex = FormatColor(entry.color)
		local valueHtml = if owned
			then string.format('<font color="%s">Owned</font>', COLOR_SUCCESS)
			else string.format('<font color="%s">%.2f%%</font>', COLOR_SECONDARY, entry.chance)
		table.insert(
			lines,
			string.format(
				'<font color="%s">%s:</font> %s',
				nameHex,
				EscapeRichText(entry.name),
				valueHtml
			)
		)
	end

	SetAuraInfo(table.concat(lines, "\n"))
end


local origin: CFrame? = nil
local activeCharacterMaid: any = nil
local claimingCollectible = false

local function CaptureOrigin(maid, root: BasePart, isCollectible: boolean?): ()
	if origin then return end
	origin = root.CFrame

	maid.Origin = function()
		-- Clear constraints before restoring CFrame (Maid cleanup order is arbitrary).
		maid.AnchorPos = nil
		maid.AnchorOri = nil

		if claimingCollectible and not isCollectible then
			return
		end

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

local function RestoreOrigin(maid): ()
	maid.Sword = nil
	maid.Origin = nil
end

local function ReleaseActiveWorkerMovement(): ()
	local worker = activeCharacterMaid
	if not worker then return end
	worker.AnchorPos = nil
	worker.AnchorOri = nil
	worker.Sword = nil
end

local function FinishCollectibleClaim(maid): ()
	if not claimingCollectible then return end
	claimingCollectible = false

	if maid.Origin ~= nil then
		maid.Origin = nil
		return
	end

	if activeCharacterMaid == nil and origin ~= nil then
		local target = origin
		origin = nil
		local character = Players.LocalPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if humanoid and humanoid.Health > 0 and root and root:IsA("BasePart") then
			RequestStream(target.Position, true)
			MoveRoot(root, humanoid, target)
		end
	end
end

local function LeaveZone(maid, root: BasePart, humanoid: Humanoid): ()
	local wasAnchored = maid.AnchorPos ~= nil or maid.AnchorOri ~= nil
	maid.AnchorPos = nil
	maid.AnchorOri = nil

	if IsInDurabilityZone(root.Position) or (wasAnchored and origin ~= nil) then
		CaptureOrigin(maid, root)
		local safe = GetSafeCFrame(origin)
		if safe then
			RequestStream(safe.Position, true)
			MoveRoot(root, humanoid, safe)
		end
	end
end

local function StepTraining(
	maid,
	root: BasePart,
	humanoid: Humanoid,
	stat: string,
	allowZone: boolean,
	dualSword: boolean
): ()
	if stat == "Sword" then
		LeaveZone(maid, root, humanoid)
		SetSword(maid, true)
		EnsureChampion("Sword", false)
		TrainStat("Sword")
		return
	end

	if stat == "Durability" then
		local zone = if allowZone then TrainingGuideController.BestZones().Durability else nil
		if zone and zone.locked then
			zone = nil
		end

		if zone then
			CaptureOrigin(maid, root)
			if not AnchorAt(maid, root, humanoid, zone.position) then return end

			if dualSword then
				SetSword(maid, true)
				EnsureChampion("Durability", true)
				TrainStat("Sword")
			else
				SetSword(maid, false)
				EnsureChampion("Durability", false)
			end
			return
		end

		LeaveZone(maid, root, humanoid)
		SetSword(maid, false)
		EnsureChampion("Durability", false)
		TrainStat("Durability")
		return
	end

	SetSword(maid, false)
	local zone = if allowZone then TrainingGuideController.BestZones()[stat] else nil
	if zone and zone.locked then
		zone = nil
	end

	if zone then
		CaptureOrigin(maid, root)
		if not AnchorAt(maid, root, humanoid, zone.position) then return end
	else
		LeaveZone(maid, root, humanoid)
	end

	EnsureChampion(stat, false)
	TrainStat(stat)
end

local function InteractNPC(
	maid,
	root: BasePart,
	humanoid: Humanoid,
	npcName: string,
	isActive: () -> boolean
): boolean
	if type(fireclickdetector) ~= "function" then return false end

	local npcs = Workspace:FindFirstChild("NPCs")
	local npcModel = npcs and npcs:FindFirstChild(npcName)
	local clickBox = npcModel and npcModel:FindFirstChild("ClickBox")
	local clickDetector = clickBox and clickBox:FindFirstChildOfClass("ClickDetector")
	if not clickBox or not clickBox:IsA("BasePart") or not clickDetector then
		return false
	end

	CaptureOrigin(maid, root)
	maid.AnchorPos = nil
	maid.AnchorOri = nil
	RequestStream(clickBox.Position, true)
	MoveRoot(root, humanoid, clickBox.CFrame)
	task.wait(0.15)

	if not isActive() or not clickDetector.Parent then
		return false
	end

	fireclickdetector(clickDetector)
	task.wait(0.4)
	pcall(DialogueModule.DisconnectButtons)
	pcall(DialogueModule.ReturnFull)
	return true
end

local function StepQuest(
	maid,
	root: BasePart,
	humanoid: Humanoid,
	questType: string,
	statsList: { string }?,
	goalList: { number }?,
	currentList: { number }?
): boolean
	if type(statsList) ~= "table" or type(goalList) ~= "table" then
		return false
	end

	local incompleteStats: { string } = {}
	local incompleteSet: { [string]: boolean } = {}

	for idx, statName in statsList do
		local goal = tonumber(goalList[idx]) or 0
		local cur = tonumber(currentList and currentList[idx]) or 0
		if cur < goal and STAT_COOLDOWNS[statName] ~= nil then
			table.insert(incompleteStats, statName)
			incompleteSet[statName] = true
		end
	end

	if #incompleteStats == 0 then
		return false
	end

	if questType == "Increment" then
		if incompleteSet.Durability and incompleteSet.Sword then
			local durZone = TrainingGuideController.BestZones().Durability
			if durZone and not durZone.locked then
				CaptureOrigin(maid, root)
				if not AnchorAt(maid, root, humanoid, durZone.position) then
					return true
				end
				SetSword(maid, true)
				EnsureChampion("Durability", true)
				TrainStat("Sword")
				return true
			end

			StepTraining(maid, root, humanoid, "Sword", false, false)
			return true
		end

		if incompleteSet.Durability then
			LeaveZone(maid, root, humanoid)
			SetSword(maid, false)
			EnsureChampion("Durability", false)
			TrainStat("Durability")
			return true
		end

		StepTraining(maid, root, humanoid, incompleteStats[1], true, false)
		return true
	end

	local targetStat = incompleteStats[1]
	StepTraining(maid, root, humanoid, targetStat, true, targetStat == "Durability")
	return true
end

local function StopOtherWorkers(active: string): ()
	Elevate()
	for _, name in EXCLUSIVE_WORKERS do
		if name ~= active and Toggles[name] and Toggles[name].Value then
			Toggles[name]:SetValue(false)
		end
	end
end

local function WatchCharacter(maid, isExclusive: boolean?): ()
	if isExclusive ~= false then
		activeCharacterMaid = maid
		maid.ActiveSlot = function()
			if activeCharacterMaid == maid then
				activeCharacterMaid = nil
			end
		end
	end

	local lastCharacter = Players.LocalPlayer.Character
	maid.Character = Library:OnCharacter(function(character, CharacterMaid, humanoid)
		local function OnReset(): ()
			origin = nil
			maid.AnchorPos = nil
			maid.AnchorOri = nil
			maid.Sword = nil
			maid.Origin = nil
		end

		if lastCharacter and lastCharacter ~= character then
			OnReset()
		end
		lastCharacter = character

		if humanoid then
			CharacterMaid.Died = humanoid.Died:Connect(OnReset)
		end
	end)
end


local Trainer = Library.Maid.new()

local function AutoTrain(isEnabled: boolean): ()
	Trainer:DoCleaning()
	if not claimingCollectible then
		origin = nil
	end
	if not isEnabled then return end

	StopOtherWorkers("TrainStat")
	WatchCharacter(Trainer)

	Trainer.Loop = Library:Loop(nil, function()
		if claimingCollectible then return end

		local character = Players.LocalPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if not humanoid or humanoid.Health <= 0 or not root or not root:IsA("BasePart") then
			return
		end

		local stat = Options.Stat.Value
		StepTraining(Trainer, root, humanoid, stat, true, stat == "Durability")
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


local QuestRunner = Library.Maid.new()
local questSession = 0

local function AutoQuest(isEnabled: boolean): ()
	QuestRunner:DoCleaning()
	questSession += 1
	if not claimingCollectible then
		origin = nil
	end
	if not isEnabled then return end

	local mySession = questSession
	local function IsActive(): boolean
		return not Library.Unloaded and questSession == mySession
	end

	StopOtherWorkers("AutoQuest")
	WatchCharacter(QuestRunner)

	QuestRunner.Loop = Library:Loop(0.05, function()
		if not IsActive() or claimingCollectible then return end

		local character = Players.LocalPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if not humanoid or humanoid.Health <= 0 or not root or not root:IsA("BasePart") then
			return
		end

		local selected = Options.QuestTarget.Value
		local npcs = Workspace:FindFirstChild("NPCs")
		local chosen: NPCQuest? = nil

		for _, item in GetNPCQuests() do
			if selected == "Auto" then
				if item.status ~= "Completed" and item.status ~= "Locked" and item.canComplete then
					if item.readyToTurnIn or item.status == "Available" then
						local npcModel = npcs and npcs:FindFirstChild(item.npc)
						local clickBox = npcModel and npcModel:FindFirstChild("ClickBox")
						if clickBox and clickBox:FindFirstChildOfClass("ClickDetector") then
							chosen = item
							break
						end
					else
						chosen = item
						break
					end
				end
			elseif item.npc == selected then
				chosen = item
				break
			end
		end

		if not chosen or chosen.status == "Completed" or chosen.status == "Locked" then
			RestoreOrigin(QuestRunner)
			task.wait(0.45)
			return
		end

		if chosen.status == "Available" or chosen.readyToTurnIn then
			InteractNPC(QuestRunner, root, humanoid, chosen.npc, IsActive)
			if IsActive() then
				UpdateQuestInfo()
				task.wait(0.45)
			end
			return
		end

		local stage = chosen.stageData
		if stage and IsTrainableQuest(stage.Type, stage.Details and stage.Details.Stats) then
			StepQuest(
				QuestRunner,
				root,
				humanoid,
				stage.Type,
				stage.Details and stage.Details.Stats,
				stage.Details and stage.Details.Goal,
				chosen.progress
			)
			return
		end

		RestoreOrigin(QuestRunner)
		task.wait(0.45)
	end)
end


local DailyRunner = Library.Maid.new()
local dailySession = 0

local function AutoDaily(isEnabled: boolean): ()
	DailyRunner:DoCleaning()
	dailySession += 1
	if not claimingCollectible then
		origin = nil
	end
	if not isEnabled then return end

	local mySession = dailySession
	local function IsActive(): boolean
		return not Library.Unloaded and dailySession == mySession
	end

	StopOtherWorkers("AutoDaily")
	WatchCharacter(DailyRunner)

	DailyRunner.Loop = Library:Loop(0.05, function()
		if not IsActive() or claimingCollectible then return end

		ClaimDailyQuests()
		SyncDailyQuests()
		if not IsActive() then return end

		local ids: { string } = {}
		for id in dailyQuests do
			table.insert(ids, id)
		end
		table.sort(ids, function(a: string, b: string): boolean
			return (tonumber(a) or 0) < (tonumber(b) or 0)
		end)

		local progressed = false
		for _, id in ids do
			local q = dailyQuests[id]
			if
				not q.Finished
				and not IsQuestComplete(q.Type, q.Stats, q.Goal, q.Current)
				and IsDragonOrbQuest(id, q)
			then
				if ClaimDragonOrb(IsActive) then
					if IsActive() then
						task.wait(0.15)
						if IsActive() then
							ClaimDailyQuests()
							UpdateQuestInfo()
						end
					end
					progressed = true
					break
				end
			end
		end

		if not progressed and IsActive() then
			local character = Players.LocalPlayer.Character
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			local root = character and character:FindFirstChild("HumanoidRootPart")
			if humanoid and humanoid.Health > 0 and root and root:IsA("BasePart") then
				for _, id in ids do
					local q = dailyQuests[id]
					if
						not q.Finished
						and not IsQuestComplete(q.Type, q.Stats, q.Goal, q.Current)
						and IsTrainableQuest(q.Type, q.Stats)
					then
						if StepQuest(
							DailyRunner,
							root,
							humanoid,
							q.Type,
							q.Stats,
							q.Goal,
							q.Current
						) then
							progressed = true
							break
						end
					end
				end
			end
		end

		if not progressed and IsActive() then
			RestoreOrigin(DailyRunner)
			task.wait(0.45)
		end
	end)
end


local WeeklyRunner = Library.Maid.new()
local weeklySession = 0

local function AutoWeekly(isEnabled: boolean): ()
	WeeklyRunner:DoCleaning()
	weeklySession += 1
	if not claimingCollectible then
		origin = nil
	end
	if not isEnabled then return end

	local mySession = weeklySession
	local function IsActive(): boolean
		return not Library.Unloaded and weeklySession == mySession
	end

	StopOtherWorkers("AutoWeekly")
	WatchCharacter(WeeklyRunner)

	WeeklyRunner.Loop = Library:Loop(0.05, function()
		if not IsActive() or claimingCollectible then return end

		ClaimWeeklyQuests()
		if not IsActive() then return end

		local ids: { string } = {}
		for id in weeklyQuests.Quests do
			table.insert(ids, id)
		end
		table.sort(ids, function(a: string, b: string): boolean
			return (tonumber(a) or 0) < (tonumber(b) or 0)
		end)

		local progressed = false
		local character = Players.LocalPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if humanoid and humanoid.Health > 0 and root and root:IsA("BasePart") then
			for _, id in ids do
				local q = weeklyQuests.Quests[id]
				if
					not q.Finished
					and IsTrainableQuest(q.Type, q.Stats)
					and not IsQuestComplete(q.Type, q.Stats, q.Goal, q.Current)
				then
					if StepQuest(
						WeeklyRunner,
						root,
						humanoid,
						q.Type,
						q.Stats,
						q.Goal,
						q.Current
					) then
						progressed = true
						break
					end
				end
			end
		end

		if not progressed and IsActive() then
			RestoreOrigin(WeeklyRunner)
			task.wait(0.45)
		end
	end)
end


local ClassRunner = Library.Maid.new()
local classSession = 0

local function AutoClass(isEnabled: boolean): ()
	ClassRunner:DoCleaning()
	classSession += 1
	if not claimingCollectible then
		origin = nil
	end
	if not isEnabled then return end

	local mySession = classSession
	local function IsActive(): boolean
		return not Library.Unloaded and classSession == mySession
	end

	StopOtherWorkers("AutoClass")
	WatchCharacter(ClassRunner)

	ClassRunner.Loop = Library:Loop(0.05, function()
		if not IsActive() or claimingCollectible then return end

		local _, nextClass, nextId = GetClassState()
		if not nextClass or not nextId then
			RestoreOrigin(ClassRunner)
			task.wait(0.45)
			return
		end

		local unmet, blocked = GetUnmetClassStats(nextClass)
		if #unmet == 0 then
			RestoreOrigin(ClassRunner)
			if blocked then
				task.wait(0.45)
				return
			end

			if UpgradeClass(nextId, nextClass) then
				if IsActive() then
					UpdateClassInfo()
				end
			elseif IsActive() then
				task.wait(0.35)
			end
			return
		end

		local character = Players.LocalPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if not humanoid or humanoid.Health <= 0 or not root or not root:IsA("BasePart") then
			return
		end

		local targetStat = unmet[1]
		local dualSword = targetStat == "Durability" and table.find(unmet, "Sword") ~= nil
		StepTraining(ClassRunner, root, humanoid, targetStat, true, dualSword)
	end)
end


local CollectibleRunner = Library.Maid.new()
local collectibleSession = 0

local function ClaimWorldTarget(
	target: CrateTarget | FruitTarget,
	isFruit: boolean,
	isActive: () -> boolean
): boolean
	if type(fireclickdetector) ~= "function" then return false end
	if not target.model.Parent or not target.clickBox.Parent or not target.clickDetector.Parent then
		return false
	end

	local character = Players.LocalPlayer.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not humanoid or humanoid.Health <= 0 or not root or not root:IsA("BasePart") then
		return false
	end

	local toggle = if isFruit then Toggles.AutoClaimFruits else Toggles.AutoClaimCrates
	ReleaseActiveWorkerMovement()
	RequestStream(target.clickBox.Position, true)

	local now = os.clock()
	local settleDeadline = if isFruit
		then now + 0.35
		else math.max(now + 0.35, lastCrateClaim + CRATE_SETTLE)

	while os.clock() < settleDeadline do
		if not isActive() or not toggle or not toggle.Value then return false end
		if
			not target.model.Parent
			or not target.clickBox.Parent
			or not target.clickDetector.Parent
		then
			return false
		end

		character = Players.LocalPlayer.Character
		humanoid = character and character:FindFirstChildOfClass("Humanoid")
		root = character and character:FindFirstChild("HumanoidRootPart")
		if not humanoid or humanoid.Health <= 0 or not root or not root:IsA("BasePart") then
			return false
		end

		MoveRoot(root, humanoid, CFrame.new(target.clickBox.Position + Vector3.new(0, 3, 0)))
		task.wait(0.05)
	end

	if not isActive() or not toggle or not toggle.Value then return false end
	if not target.model.Parent or not target.clickDetector.Parent then
		return false
	end

	if isFruit then
		local fruit = target :: FruitTarget
		if not CanClaimDevilFruit(fruit.id, fruit.name) then
			return false
		end

		local data = PlayerDataClient.Data
		local equippedId = if type(data) == "table" then tostring(data.Fruit or "0") else "0"
		if equippedId ~= "0" and Fruit.Items[equippedId] then
			local ok, removed = pcall(GeneralFunction.InvokeServer, GeneralFunction, "RDF")
			if not isActive() or not ok or not removed then
				return false
			end
			SyncFruitUI()
			if tostring(PlayerDataClient.Data.Fruit or "0") ~= "0" then
				return false
			end
			if not target.model.Parent or not target.clickDetector.Parent then
				return false
			end
		end
	else
		lastCrateClaim = os.clock()
	end

	fireclickdetector(target.clickDetector, 0)
	local deadline = os.clock() + 0.65
	while target.model.Parent and os.clock() < deadline and isActive() do
		task.wait(0.05)
	end

	if isFruit then
		SyncFruitUI()
	end

	return target.model.Parent == nil
end

local function SyncCollectibleWorker(): ()
	local cratesOn = Toggles.AutoClaimCrates ~= nil and Toggles.AutoClaimCrates.Value
	local fruitsOn = Toggles.AutoClaimFruits ~= nil and Toggles.AutoClaimFruits.Value
	if not cratesOn and not fruitsOn then
		collectibleSession += 1
		FinishCollectibleClaim(CollectibleRunner)
		CollectibleRunner:DoCleaning()
		return
	end

	if CollectibleRunner.Loop ~= nil then return end

	collectibleSession += 1
	local mySession = collectibleSession
	local function IsActive(): boolean
		return not Library.Unloaded and collectibleSession == mySession
	end

	WatchCharacter(CollectibleRunner, false)
	CollectibleRunner.ClaimCleanup = function()
		FinishCollectibleClaim(CollectibleRunner)
	end

	CollectibleRunner.Loop = Library:Loop(0.1, function()
		if not IsActive() then return end

		local character = Players.LocalPlayer.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local root = character and character:FindFirstChild("HumanoidRootPart")
		if not humanoid or humanoid.Health <= 0 or not root or not root:IsA("BasePart") then
			FinishCollectibleClaim(CollectibleRunner)
			return
		end

		local target: (CrateTarget | FruitTarget)? = nil
		local isFruit = false

		if Toggles.AutoClaimFruits and Toggles.AutoClaimFruits.Value then
			local worldFruit = GetWorldDevilFruit()
			if worldFruit and CanClaimDevilFruit(worldFruit.id, worldFruit.name) then
				target = worldFruit
				isFruit = true
			end
		end

		if
			not target
			and Toggles.AutoClaimCrates
			and Toggles.AutoClaimCrates.Value
			and os.clock() - lastCrateClaim >= CRATE_COOLDOWN
		then
			local crates = GetChikaraCrates()
			if #crates > 1 then
				table.sort(crates, function(a: CrateTarget, b: CrateTarget): boolean
					local distA = (a.clickBox.Position - root.Position).Magnitude
					local distB = (b.clickBox.Position - root.Position).Magnitude
					return distA < distB
				end)
			end
			target = crates[1]
		end

		if target then
			if not claimingCollectible then
				claimingCollectible = true
				if not origin then
					CaptureOrigin(CollectibleRunner, root, true)
				end
			end
			ClaimWorldTarget(target, isFruit, IsActive)
			if IsActive() then
				if isFruit then
					UpdateFruitInfo()
				else
					UpdateCrateInfo()
				end
			end
			return
		end

		FinishCollectibleClaim(CollectibleRunner)
		task.wait(0.1)
	end)
end


local ShopRunner = Library.Maid.new()
local shopSession = 0
local nextShopInvoke = 0

local function BuildTargetIdSet(
	entries: { SpecialEntry } | { CapsuleEntry },
	selected: { [string]: boolean }?
): { [string]: boolean }
	local targetIds: { [string]: boolean } = {}
	if type(selected) ~= "table" then return targetIds end

	for _, entry in entries do
		if selected[entry.name] then
			targetIds[entry.id] = true
		end
	end

	return targetIds
end

local function InvokeShopGacha(
	mySession: number,
	toggle: ValueControl<boolean>?,
	action: string,
	arg: any
): (boolean, any, any)
	while
		not Library.Unloaded
		and shopSession == mySession
		and toggle ~= nil
		and toggle.Value
		and os.clock() < nextShopInvoke
	do
		task.wait(0.05)
	end

	if Library.Unloaded or shopSession ~= mySession or not toggle or not toggle.Value then
		return false, nil, nil
	end

	local ok, result, _, extra = pcall(GeneralFunction.InvokeServer, GeneralFunction, action, arg)
	nextShopInvoke = os.clock() + SHOP_COOLDOWN
	if not ok then
		return false, nil, nil
	end
	return true, result, extra
end

local function StepSpecialRoll(mySession: number): boolean
	local category = GetSpecialCategory(
		Options.SelectedSpecialType and Options.SelectedSpecialType.Value
	)
	local toggle = Toggles.AutoRollSpecial
	if not category or not toggle then
		if toggle and toggle.Value then
			Elevate()
			toggle:SetValue(false)
		end
		return false
	end

	local targetIds = BuildTargetIdSet(
		GetSpecialEntries(category.key),
		Options.SelectedSpecialTargets and Options.SelectedSpecialTargets.Value
	)
	local data = PlayerDataClient.Data
	local equippedId = if type(data) == "table" then tostring(data[category.key] or "0") else "0"
	if not next(targetIds) or targetIds[equippedId] then
		Elevate()
		toggle:SetValue(false)
		UpdateSpecialInfo()
		return false
	end

	local cost = GetSpecialRollCost(category.key)
	if (if type(data) == "table" then tonumber(data.Chikara) or 0 else 0) < cost then
		Elevate()
		toggle:SetValue(false)
		UpdateSpecialInfo()
		return false
	end

	local ok, result = InvokeShopGacha(mySession, toggle, "SOb", category.key)
	if Library.Unloaded or shopSession ~= mySession then return false end
	if not ok or result == nil or result == false then return true end
	if result == "A" then
		Elevate()
		toggle:SetValue(false)
		UpdateSpecialInfo()
		return false
	end

	local rolledId = tostring(if type(result) == "table" then result[1] else result)
	if category.key == "Quirk" and type(data) == "table" then
		data.FirstQuirk = false
	end

	SyncSpecialUI(category.update)
	if targetIds[rolledId] and toggle.Value then
		Elevate()
		toggle:SetValue(false)
	end
	UpdateSpecialInfo()
	return true
end

local function StepCapsuleOpen(mySession: number): boolean
	local boardId = GetCapsuleBoardId(Options.SelectedCapsule and Options.SelectedCapsule.Value)
	local currencyInfo = boardId and Champions.Currency and Champions.Currency[boardId]
	local toggle = Toggles.AutoOpenCapsule
	if not boardId or not currencyInfo or not toggle then
		if toggle and toggle.Value then
			Elevate()
			toggle:SetValue(false)
		end
		return false
	end

	local amount = if Options.CapsuleAmount and Options.CapsuleAmount.Value == "10" then 10 else 1
	local currencyKey = tostring(currencyInfo[1] or "Chikara")
	local totalCost = (tonumber(currencyInfo[2]) or 0) * amount
	local data = PlayerDataClient.Data
	local balance = if type(data) == "table" then tonumber(data[currencyKey]) or 0 else 0
	local usedSlots = if type(data) == "table" and type(data.Champions) == "table"
		then #data.Champions
		else 0

	if balance < totalCost or usedSlots >= GetChampionCapacity() then
		Elevate()
		toggle:SetValue(false)
		UpdateCapsuleInfo()
		return false
	end

	local action = if amount == 10 then "ChObMany" else "ChOb"
	local ok, result, extra = InvokeShopGacha(mySession, toggle, action, boardId)
	if Library.Unloaded or shopSession ~= mySession then return false end
	if not ok or result == nil then return true end
	if result == "A" or result == "B" then
		Elevate()
		toggle:SetValue(false)
		UpdateCapsuleInfo()
		return false
	end

	local targetIds = BuildTargetIdSet(
		GetCapsuleEntries(boardId),
		Options.SelectedCapsuleTargets and Options.SelectedCapsuleTargets.Value
	)
	local shouldStop = false

	if type(result) == "table" and amount == 1 then
		local rolledId = tostring(result[1])
		SyncCapsuleUI(1, rolledId, type(extra) == "number")
		shouldStop = targetIds[rolledId] == true
	elseif type(result) == "table" and type(result.results) == "table" then
		for _, entry in result.results do
			if type(entry) == "table" and targetIds[tostring(entry[1])] then
				shouldStop = true
				break
			end
		end
		SyncCapsuleUI(10, nil, false)
		if result.full == true then
			shouldStop = true
		end
	end

	if shouldStop and toggle.Value then
		Elevate()
		toggle:SetValue(false)
	end
	UpdateCapsuleInfo()
	return true
end

local function SyncShopWorker(): ()
	local rollOn = Toggles.AutoRollSpecial ~= nil and Toggles.AutoRollSpecial.Value
	local capsuleOn = Toggles.AutoOpenCapsule ~= nil and Toggles.AutoOpenCapsule.Value
	if not rollOn and not capsuleOn then
		shopSession += 1
		ShopRunner:DoCleaning()
		return
	end

	if ShopRunner.Loop ~= nil then return end

	shopSession += 1
	local mySession = shopSession

	ShopRunner.Loop = Library:Loop(0.1, function()
		if Library.Unloaded or shopSession ~= mySession then return end

		if Toggles.AutoRollSpecial and Toggles.AutoRollSpecial.Value then
			StepSpecialRoll(mySession)
		end
		if Library.Unloaded or shopSession ~= mySession then return end

		if Toggles.AutoOpenCapsule and Toggles.AutoOpenCapsule.Value then
			StepCapsuleOpen(mySession)
		end
	end)
end


local AuraRunner = Library.Maid.new()
local auraSession = 0
local nextAuraInvoke = 0

local function AutoOpenAura(isEnabled: boolean): ()
	AuraRunner:DoCleaning()
	auraSession += 1
	if not isEnabled then return end

	local mySession = auraSession
	local function IsActive(): boolean
		return not Library.Unloaded and auraSession == mySession
	end

	AuraRunner.Loop = Library:Loop(0.1, function()
		if not IsActive() then return end

		local toggle = Toggles.AutoOpenAura
		local chest = GetAuraChest(Options.SelectedAuraChest and Options.SelectedAuraChest.Value)
		if not chest or not toggle or not toggle.Value then
			if toggle and toggle.Value then
				Elevate()
				toggle:SetValue(false)
			end
			return
		end

		local missing = GetMissingAuraTargets(
			chest.key,
			Options.SelectedAuraTargets and Options.SelectedAuraTargets.Value
		)
		local price = GetAuraChestPrice(chest.key)
		local data = PlayerDataClient.Data
		local chikara = if type(data) == "table" then tonumber(data.Chikara) or 0 else 0
		if not next(missing) or chikara < price then
			Elevate()
			toggle:SetValue(false)
			UpdateAuraInfo()
			return
		end

		while IsActive() and toggle.Value and os.clock() < nextAuraInvoke do
			task.wait(0.05)
		end
		if not IsActive() or not toggle.Value then return end

		local ok, errCode, auraId, alreadyOwned = pcall(
			GeneralFunction.InvokeServer,
			GeneralFunction,
			"OpenAura",
			chest.key
		)
		nextAuraInvoke = os.clock() + AURA_COOLDOWN
		if not IsActive() or not ok then return end

		if errCode then
			Elevate()
			toggle:SetValue(false)
			SyncAuraUI(nil)
			UpdateAuraInfo()
			return
		end

		if not alreadyOwned and auraId ~= nil then
			SyncAuraUI(tostring(auraId))
		else
			SyncAuraUI(nil)
		end

		UpdateAuraInfo()
		local remaining = GetMissingAuraTargets(
			chest.key,
			Options.SelectedAuraTargets and Options.SelectedAuraTargets.Value
		)
		if not next(remaining) and toggle.Value then
			Elevate()
			toggle:SetValue(false)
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
	Shop = Window:AddTab("Shop"),
	Settings = Window:AddTab("Settings")
}


do
	local Training = Tabs.Main:AddLeftGroupbox("TRAIN STATS")

	Training:AddDropdown("Stat", {
		Values = { "Strength", "Durability", "Chakra", "Sword", "Agility", "Speed" },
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
	AddSubheader(Training, "MULTIPLIER UPGRADES")

	Training:AddDropdown("UpgradeStats", {
		Values = UPGRADE_STATS,
		AllowNull = true,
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
end


do
	local Quests = Tabs.Main:AddRightGroupbox("QUESTS")

	Quests:AddDropdown("QuestTarget", {
		Values = GetQuestTargets(),
		Callback = UpdateQuestInfo,
		Default = "Auto"
	})

	Quests:AddToggle("AutoQuest", {
		Text = "Auto Quests",
		Callback = AutoQuest
	})

	Quests:AddBlank(3)
	SetQuestInfo = CreateInfoLabel(Quests)

	Quests:AddDivider()
	AddSubheader(Quests, "DAILY / WEEKLY QUESTS")

	Quests:AddToggle("AutoDaily", {
		Text = "Auto Daily Quests",
		Callback = AutoDaily
	})

	Quests:AddToggle("AutoWeekly", {
		Text = "Auto Weekly Quests",
		Callback = AutoWeekly
	})
end


do
	local Classes = Tabs.Main:AddLeftGroupbox("CLASS PROGRESSION")

	SetClassInfo = CreateInfoLabel(Classes)
	Classes:AddBlank(3)

	Classes:AddToggle("AutoClass", {
		Text = "Auto Next Class",
		Callback = AutoClass
	})
end


do
	local Collectibles = Tabs.Main:AddRightGroupbox("CHIKARA CRATES")

	SetCrateInfo = CreateInfoLabel(Collectibles)
	Collectibles:AddBlank(3)

	Collectibles:AddToggle("AutoClaimCrates", {
		Text = "Auto Claim Crates",
		Callback = SyncCollectibleWorker
	})

	Collectibles:AddDivider()
	AddSubheader(Collectibles, "DEVIL FRUITS")

	SetFruitInfo = CreateInfoLabel(Collectibles)
	Collectibles:AddBlank(3)

	Collectibles:AddDropdown("SelectedFruits", {
		Values = GetFruitNames(),
		AllowNull = true,
		Multi = true,
		Searchable = true,
		Callback = UpdateFruitInfo
	})

	Collectibles:AddToggle("AutoClaimFruits", {
		Text = "Auto Claim Fruits",
		Callback = SyncCollectibleWorker
	})
end


do
	local Specials = Tabs.Shop:AddLeftGroupbox("SPECIALS")

	Specials:AddDropdown("SelectedSpecialType", {
		Values = GetSpecialLabels(),
		Default = "Stands",
		Callback = function(value)
			if Options.SelectedSpecialTargets then
				Options.SelectedSpecialTargets:SetValues(GetSpecialTargetNames(value))
			end
			UpdateSpecialInfo()
		end
	})

	Specials:AddDropdown("SelectedSpecialTargets", {
		Values = GetSpecialTargetNames("Stands"),
		AllowNull = true,
		Multi = true,
		Searchable = true,
		Callback = UpdateSpecialInfo
	})

	Specials:AddToggle("AutoRollSpecial", {
		Text = "Auto Roll",
		Callback = SyncShopWorker
	})

	Specials:AddBlank(3)
	SetSpecialInfo = CreateInfoLabel(Specials)
end


do
	local Capsules = Tabs.Shop:AddRightGroupbox("CHAMPION CAPSULES")

	Capsules:AddDropdown("SelectedCapsule", {
		Values = GetCapsuleLabels(),
		Default = "Chikara (5K)",
		Callback = function(value)
			if Options.SelectedCapsuleTargets then
				Options.SelectedCapsuleTargets:SetValues(GetCapsuleTargetNames(value))
			end
			UpdateCapsuleInfo()
		end
	})

	Capsules:AddSegmented("CapsuleAmount", {
		Values = { "1", "10" },
		Default = "1",
		Text = "Amount",
		Callback = UpdateCapsuleInfo
	})

	Capsules:AddDropdown("SelectedCapsuleTargets", {
		Values = GetCapsuleTargetNames("Chikara (5K)"),
		AllowNull = true,
		Multi = true,
		Searchable = true,
		Callback = UpdateCapsuleInfo
	})

	Capsules:AddToggle("AutoOpenCapsule", {
		Text = "Auto Open",
		Callback = SyncShopWorker
	})

	Capsules:AddBlank(3)
	SetCapsuleInfo = CreateInfoLabel(Capsules)
end


do
	local AuraChests = Tabs.Shop:AddLeftGroupbox("AURA CHESTS")

	AuraChests:AddDropdown("SelectedAuraChest", {
		Values = GetAuraChestLabels(),
		Default = "Christmas (Sword)",
		Callback = function(value)
			if Options.SelectedAuraTargets then
				Options.SelectedAuraTargets:SetValues(GetAuraTargetNames(value))
			end
			UpdateAuraInfo()
		end
	})

	AuraChests:AddDropdown("SelectedAuraTargets", {
		Values = GetAuraTargetNames("Christmas (Sword)"),
		AllowNull = true,
		Multi = true,
		Searchable = true,
		Callback = UpdateAuraInfo
	})

	AuraChests:AddToggle("AutoOpenAura", {
		Text = "Auto Open",
		Callback = AutoOpenAura
	})

	AuraChests:AddBlank(3)
	SetAuraInfo = CreateInfoLabel(AuraChests)
end


ThemeManager:SetLibrary(Library)
ThemeManager:SetFolder("Orchard")
ThemeManager:ApplyToTab(Tabs.Settings)

do
	local Credits = Tabs.Settings:AddRightGroupbox("CREDITS")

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
		Multi = true,
		Callback = UpdateWatermark
	})

	WatermarkSettings:AddButton("Reset Watermark Position", function()
		Library:ResetWatermarkPosition()
	end)

	WatermarkSettings:SetupDependencies({
		{ ShowWatermark, true }
	})
end


SaveManager:SetFolder("Orchard")
SaveManager:SetLibrary(Library)
SaveManager:IgnoreThemeSettings()
do
	local baseImport = SaveManager.Import
	function SaveManager:Import(json)
		if type(json) == "string" then
			local ok, decoded = pcall(HttpService.JSONDecode, HttpService, json)
			if ok and type(decoded) == "table" and type(decoded.objects) == "table" then
				Elevate()
				for _, option in decoded.objects do
					if
						type(option) == "table"
						and (
							option.idx == "SelectedSpecialType"
							or option.idx == "SelectedCapsule"
							or option.idx == "SelectedAuraChest"
						)
						and Options[option.idx]
					then
						Options[option.idx]:SetValue(option.value)
					end
				end
			end
		end
		return baseImport(self, json)
	end
end
SaveManager:BuildConfigSection(Tabs.Settings)
for _, tab in Tabs do
	StyleGroupboxTitles(tab)
end
SaveManager:LoadAutoloadConfig()
RestyleTitleLabels()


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

Library:Spawn(function()
	local ok, fetched = pcall(GeneralFunction.InvokeServer, GeneralFunction, "GetWeeklyQuests")
	if
		not Library.Unloaded
		and ok
		and type(fetched) == "table"
		and type(fetched.Quests) == "table"
	then
		weeklyQuests = {
			Ends = tonumber(fetched.Ends) or 0,
			Quests = fetched.Quests
		}
		UpdateQuestInfo()
	end
end)

Library:Spawn(function()
	local ok, fetched = pcall(GeneralFunction.InvokeServer, GeneralFunction, "GetSlotNumber")
	if not Library.Unloaded and ok and type(fetched) == "number" then
		purchasedChampionSlots = fetched
		UpdateCapsuleInfo()
	end
end)

Maid:GiveTask(GeneralEvent.OnClientEvent:Connect(function(eventName: string, payload: any)
	if eventName == "UpdateAllWeeklyQuests" then
		if type(payload) == "table" and type(payload.Quests) == "table" then
			weeklyQuests = {
				Ends = tonumber(payload.Ends) or weeklyQuests.Ends,
				Quests = payload.Quests
			}
			UpdateQuestInfo()
		end
	elseif eventName == "WQUpdate" and type(payload) == "table" then
		for id, q in payload do
			weeklyQuests.Quests[id] = q
		end
		UpdateQuestInfo()
	elseif eventName == "UpdateAllDailyQuests" then
		table.clear(dailyQuests)
		if type(payload) == "table" and type(payload.Quests) == "table" then
			for id, q in payload.Quests do
				UpdateDailyQuest(id, q)
			end
		end
		SyncDailyQuests()
		UpdateQuestInfo()
	elseif eventName == "DQUpdate" and type(payload) == "table" then
		for id, q in payload do
			UpdateDailyQuest(id, q)
		end
		UpdateQuestInfo()
	elseif eventName == "Specific" and type(payload) == "table" then
		local changed = false
		if type(payload.Daily) == "table" then
			for id, q in payload.Daily do
				UpdateDailyQuest(id, q)
			end
			changed = true
		end

		if type(payload.Quest) == "table" and type(payload.Quest.NPCTbl) == "table" then
			for npcName, q in payload.Quest.NPCTbl do
				if type(q) == "table" then
					npcProgress[npcName] = {
						Stage = tonumber(q[1]) or 1,
						Progress = if type(q[2]) == "table" then table.clone(q[2]) else {},
						Finished = q[3] == true
					}
					changed = true
				end
			end
		end

		if type(payload.QTurnIn) == "table" then
			local turnIn = payload.QTurnIn
			if type(turnIn.NPCName) == "string" then
				if type(turnIn.Data) == "table" then
					npcProgress[turnIn.NPCName] = {
						Stage = tonumber(turnIn.Data[1]) or 1,
						Progress = if type(turnIn.Data[2]) == "table"
							then table.clone(turnIn.Data[2])
							else {},
						Finished = turnIn.Data[3] == true
					}
				else
					npcProgress[turnIn.NPCName] = nil
				end
				changed = true
			end
		end

		if type(payload.EndQuestWithoutNextQuest) == "table" then
			local ended = payload.EndQuestWithoutNextQuest
			if type(ended.NPCName) == "string" then
				npcProgress[ended.NPCName] = nil
				changed = true
			end
		end

		if changed then
			UpdateQuestInfo()
		end
		if payload.Chikara ~= nil then
			UpdateCrateInfo()
			UpdateSpecialInfo()
			UpdateCapsuleInfo()
			UpdateAuraInfo()
		end
		if payload.Fruit ~= nil then
			UpdateFruitInfo()
		end
		if payload.SpiritShards ~= nil then
			UpdateCapsuleInfo()
		end
		if payload.Aura ~= nil then
			UpdateAuraInfo()
		end
	elseif eventName == "ProductBought" and type(payload) == "number" then
		purchasedChampionSlots = payload
		UpdateCapsuleInfo()
	elseif
		eventName == "Notify"
		and payload == "You are collecting Chikara shards too quickly."
	then
		lastCrateClaim = os.clock()
	elseif eventName == "QUpdate" and type(payload) == "table" then
		if type(payload.NPCTbl) == "table" then
			for npcName, q in payload.NPCTbl do
				if type(q) == "table" then
					npcProgress[npcName] = {
						Stage = tonumber(q[1]) or 1,
						Progress = if type(q[2]) == "table" then table.clone(q[2]) else {},
						Finished = q[3] == true
					}
				end
			end
		end
		UpdateQuestInfo()
	elseif eventName == "QRemove" and type(payload) == "table" then
		if type(payload.NPCName) == "string" then
			npcProgress[payload.NPCName] = nil
		end
		UpdateQuestInfo()
	elseif
		(eventName == "QAdded" or eventName == "QAddedFromPause")
		and type(payload) == "table"
	then
		if type(payload.NameData) == "string" then
			npcProgress[payload.NameData] = nil
		end
		UpdateQuestInfo()
	elseif eventName == "QBegin" then
		table.clear(npcProgress)
		UpdateQuestInfo()
	end
end))

Library:Spawn(function()
	local npcs = Workspace:FindFirstChild("NPCs")
	if not npcs then return end

	local function SyncQuestTargets(): ()
		Elevate()
		local values = GetQuestTargets()
		local dropdown = Options.QuestTarget
		if dropdown then
			dropdown:SetValues(values)
			if not table.find(values, dropdown.Value) then
				dropdown:SetValue("Auto")
			end
		end
		UpdateQuestInfo()
	end

	Maid:GiveTask(npcs.ChildAdded:Connect(SyncQuestTargets))
	Maid:GiveTask(npcs.ChildRemoved:Connect(SyncQuestTargets))
end)


Library:Loop(0.4, function()
	UpdateTrainingInfo()
	UpdateUpgradeInfo()
	UpdateQuestInfo()
	UpdateClassInfo()
	UpdateCrateInfo()
	UpdateFruitInfo()
	UpdateSpecialInfo()
	UpdateCapsuleInfo()
	UpdateAuraInfo()
end)

Library:Loop(1.5, function()
	local claimed = ClaimDailyQuests() + ClaimWeeklyQuests()
	if claimed > 0 and not Library.Unloaded then
		UpdateQuestInfo()
	end
end)

SyncDailyQuests()
UpdateQuestInfo()
UpdateClassInfo()
UpdateCrateInfo()
UpdateFruitInfo()
UpdateSpecialInfo()
UpdateCapsuleInfo()
UpdateAuraInfo()
UpdateWatermark()
