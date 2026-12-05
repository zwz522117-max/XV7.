-- by XV7 | Session-Locked Aim Build | Locked Head BillboardGui ESP + 1-Use / 1-Account / 30-Day Lock
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local HttpService = game:GetService("HttpService")

local function isEnvCompromised()
	if type(Players.GetPlayers) ~= "function" or type(HttpService.JSONEncode) ~= "function" then
		return true
	end
	return false
end

if isEnvCompromised() then return end

local function bxor8(a, b)
	local res = 0
	local bitVal = 1
	for _ = 1, 8 do
		local ba = a % 2
		local bb = b % 2
		if ba ~= bb then
			res = res + bitVal
		end
		a = (a - ba) / 2
		b = (b - bb) / 2
		bitVal = bitVal * 2
	end
	return res
end

local function xcryptBytes(bytesTbl, seed)
	if type(bytesTbl) ~= "table" then return "" end
	local kLen = 6
	local out = table.create(#bytesTbl)
	for i = 1, #bytesTbl do
		local k = (((seed or 73) + (i * 29) + ((i % kLen) * 19)) % 251) + 1
		out[i] = string.char(bxor8(bytesTbl[i], k))
	end
	local s = table.concat(out)
	table.clear(out)
	return s
end

local function makeCipherTable(str, seed)
	local t = {}
	local kLen = 6
	for i = 1, #str do
		local k = (((seed or 73) + (i * 29) + ((i % kLen) * 19)) % 251) + 1
		t[i] = bxor8(string.byte(str, i), k)
	end
	return t
end

local STR = {
	badKey   = { makeCipherTable("المفتاح غير صحيح.", 41), 41 },
	expired  = { makeCipherTable("انتهت مدة الشهر وتم حذف الكود.", 53), 53 },
	otherAcc = { makeCipherTable("هذا المفتاح مرتبط بحساب آخر.", 67), 67 },
	usedOnce = { makeCipherTable("تم استخدام هذا المفتاح مسبقاً ولا يمكن إعادة استخدامه.", 79), 79 },
	activated= { makeCipherTable("تم التفعيل لمدة شهر على هذا الحساب.", 83), 83 },
	titleMain= { makeCipherTable("XV7 SYSTEM | لوحة التحكم", 97), 97 },
	titleKey = { makeCipherTable("XV7 | التحقق", 101), 101 },
	phKey    = { makeCipherTable("أدخل المفتاح...", 109), 109 },
	confirm  = { makeCipherTable("تأكيد", 113), 113 },
	rights   = { makeCipherTable("حقوق XV7", 127), 127 },
	tabAim   = { makeCipherTable("إعدادات الايم", 131), 131 },
	tabExt   = { makeCipherTable("الإضافات والألوان", 137), 137 },
	aimOff   = { makeCipherTable("ايم لوك: مغلق ❌", 139), 139 },
	aimOn    = { makeCipherTable("ايم لوك: مفعل ✅", 149), 149 },
	aimLockD = { makeCipherTable("ايم لوك: مقفل 🔒", 211), 211 },
	pwrLight = { makeCipherTable("قوة الايم: خفيف", 151), 151 },
	pwrStrong= { makeCipherTable("قوة الايم: قوي 🔥", 157), 157 },
	rngLbl   = { makeCipherTable("نطاق الايم لوك (الأقصى 200):", 163), 163 },
	spdLbl   = { makeCipherTable("السرعة (35)", 167), 167 },
	jmpLbl   = { makeCipherTable("القفز (3x)", 173), 173 },
	espLbl   = { makeCipherTable("ESP + شريط صحة", 179), 179 },
	colAim   = { makeCipherTable("لون مدى الايم لوك", 181), 181 },
	colEsp   = { makeCipherTable("لون ESP", 191), 191 },
	onTag    = { makeCipherTable("مفعل ✅", 193), 193 },
	offTag   = { makeCipherTable("مطفأ ❌", 197), 197 },
}

local function T(keyName)
	local entry = STR[keyName]
	if not entry then return "" end
	return xcryptBytes(entry[1], entry[2])
end

local function normK(s)
	if type(s) ~= "string" then return "" end
	local out = {}
	for i = 1, #s do
		local ch = string.sub(s, i, i)
		if string.match(ch, "[A-Za-z0-9%-]") then
			table.insert(out, string.upper(ch))
		end
	end
	local res = table.concat(out)
	table.clear(out)
	return res
end

local ENC_KEYS = {}
local KEY_HASH_MAP = {}

local function fastTag(str)
	local h1, h2 = 2166136261, 16777619
	for i = 1, #str do
		local b = string.byte(str, i)
		h1 = bxor8(h1 % 256, b) + ((h1 * 16777619) % 4294967296)
		h2 = (h2 * 31 + b + i) % 4294967296
	end
	return tostring(h1) .. ":" .. tostring(h2)
end

local function regKey(rawKey)
	local k = normK(rawKey)
	if k == "" then return end
	local tag = fastTag(k)
	if KEY_HASH_MAP[tag] then return end
	local slot = #ENC_KEYS + 1
	local seed = ((slot * 37) % 200) + 19
	ENC_KEYS[slot] = { makeCipherTable(k, seed), seed }
	KEY_HASH_MAP[tag] = slot
end

local function verifyKey(rawKey)
	local k = normK(rawKey)
	if k == "" then return false, "" end
	local tag = fastTag(k)
	local slot = KEY_HASH_MAP[tag]
	if not slot or not ENC_KEYS[slot] then return false, "" end
	local plain = xcryptBytes(ENC_KEYS[slot][1], ENC_KEYS[slot][2])
	local ok = (plain == k)
	return ok, ok and k or ""
end

regKey("XV7-TEST-KEY1-0001")
regKey("XV7-TEST-KEY2-0002")
regKey("XV7-VIP1-MOON-2026")
regKey("XV7-C4G89K2L7M3P")
regKey("XV7-H9N2P5R8T4V6")
regKey("XV7-K3M7Q9S2W5X8")

local ALPH = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"
for idx = 1, 1004 do
	local parts = {}
	local seed = (idx * 7919) + 104729
	for p = 1, 3 do
		seed = (seed * 1664525 + 1013904223) % 4294967296
		local seg = {}
		for c = 1, 4 do
			local v = ((seed + (c * 31) + (p * 17) + idx) % #ALPH) + 1
			seg[c] = string.sub(ALPH, v, v)
		end
		parts[p] = table.concat(seg)
		table.clear(seg)
	end
	regKey("XV7-" .. table.concat(parts, "-"))
	table.clear(parts)
end

local function getLP()
	if Players.LocalPlayer then return Players.LocalPlayer end
	local t0 = os.clock()
	while not Players.LocalPlayer and (os.clock() - t0) < 15 do
		task.wait(0.05)
	end
	return Players.LocalPlayer
end

local LP = getLP()
if not LP then return end

local tBase = os.clock()
local function nowUnix()
	local ok1, v1 = pcall(function() return DateTime.now().UnixTimestamp end)
	if ok1 and type(v1) == "number" and v1 > 1700000000 then
		return math.floor(v1)
	end
	local ok2, v2 = pcall(function() return os.time() end)
	if ok2 and type(v2) == "number" and v2 > 1700000000 then
		return math.floor(v2)
	end
	return math.floor(1700000000 + (os.clock() - tBase))
end

local function getGuiParent()
	if type(gethui) == "function" then
		local okH, h = pcall(gethui)
		if okH and typeof(h) == "Instance" then
			return h
		end
	end
	local okC, cg = pcall(function() return CoreGui end)
	if okC and typeof(cg) == "Instance" then
		local okTest = pcall(function()
			local testF = Instance.new("Frame")
			testF.Parent = cg
			testF:Destroy()
		end)
		if okTest then return cg end
	end
	local okP, pg = pcall(function()
		return LP:FindFirstChildOfClass("PlayerGui") or LP:WaitForChild("PlayerGui", 8)
	end)
	if okP and typeof(pg) == "Instance" then
		return pg
	end
	return nil
end

local GP = getGuiParent()
if not GP then return end

local MONTH_SEC = 2592000
local STORE_FILE = "XV7_Key_Lock_Main.json"
local Store = { records = {} }
local activeKey = nil
local expired = false
local authenticated = false
local sessionGuard = nil
local conns, guis = {}, {}

local function trackC(c)
	if c then table.insert(conns, c) end
	return c
end

local function trackG(g)
	if g then table.insert(guis, g) end
	return g
end

local function loadStore()
	if type(isfile) == "function" and type(readfile) == "function" then
		pcall(function()
			if isfile(STORE_FILE) then
				local raw = readfile(STORE_FILE)
				if type(raw) == "string" and #raw > 2 then
					local dec = HttpService:JSONDecode(raw)
					if type(dec) == "table" and type(dec.records) == "table" then
						Store = dec
					end
				end
			end
		end)
	end
end

local function saveStore()
	if type(writefile) == "function" and type(Store) == "table" then
		pcall(function()
			writefile(STORE_FILE, HttpService:JSONEncode(Store))
		end)
	end
end

local function purgeKeyEverywhere(k)
	if type(k) ~= "string" or k == "" then return end
	if type(Store.records) == "table" then
		Store.records[k] = nil
	end
	local tag = fastTag(k)
	local slot = KEY_HASH_MAP[tag]
	if slot and ENC_KEYS[slot] then
		if type(ENC_KEYS[slot][1]) == "table" then table.clear(ENC_KEYS[slot][1]) end
		ENC_KEYS[slot] = nil
	end
	KEY_HASH_MAP[tag] = nil
	saveStore()
end

local function claimKey(raw, uid)
	local ok, k = verifyKey(raw)
	if not ok or k == "" then
		return false, T("badKey"), nil
	end

	local now = nowUnix()
	if type(Store.records) ~= "table" then
		Store.records = {}
	end
	local rec = Store.records[k]

	if type(rec) == "table" then
		if (rec.expiresAt or 0) <= now then
			purgeKeyEverywhere(k)
			return false, T("expired"), nil
		end
		if rec.ownerUserId ~= nil and rec.ownerUserId ~= uid then
			return false, T("otherAcc"), nil
		end
		if rec.usedOnce == true then
			return false, T("usedOnce"), nil
		end
	end

	Store.records[k] = {
		ownerUserId = uid,
		activatedAt = now,
		expiresAt = now + MONTH_SEC,
		usedOnce = true
	}
	saveStore()
	return true, T("activated"), k
end

local function destroyScriptAndPurge()
	if expired then return end
	expired = true
	authenticated = false
	sessionGuard = nil
	if activeKey then purgeKeyEverywhere(activeKey) end

	for _, c in ipairs(conns) do
		pcall(function() c:Disconnect() end)
	end
	table.clear(conns)

	for _, g in ipairs(guis) do
		pcall(function()
			if g and g.Parent then
				g.Enabled = false
				g:Destroy()
			end
		end)
	end
	table.clear(guis)

	for _, n in ipairs({"XV7_Unified_UI", "XV7_Key_UI", "XV7_ESP_Holder"}) do
		local ex = GP:FindFirstChild(n)
		if ex then pcall(function() ex:Destroy() end) end
	end

	for slot, item in pairs(ENC_KEYS) do
		if type(item) == "table" and type(item[1]) == "table" then
			table.clear(item[1])
		end
		ENC_KEYS[slot] = nil
	end
	table.clear(KEY_HASH_MAP)

	for _, item in pairs(STR) do
		if type(item) == "table" and type(item[1]) == "table" then
			table.clear(item[1])
		end
	end
	table.clear(STR)

	pcall(function()
		local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
		if hum then hum.WalkSpeed = 16 end
		if workspace.CurrentCamera then workspace.CurrentCamera.FieldOfView = 70 end
	end)
end

local function makeDrag(frame)
	local drag, sIn, sPos = false, nil, nil
	trackC(frame.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			drag, sIn, sPos = true, inp.Position, frame.Position
		end
	end))
	trackC(UserInputService.InputChanged:Connect(function(inp)
		if drag and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) and sIn and sPos then
			local d = inp.Position - sIn
			frame.Position = UDim2.new(sPos.X.Scale, sPos.X.Offset + d.X, sPos.Y.Scale, sPos.Y.Offset + d.Y)
		end
	end))
	trackC(UserInputService.InputEnded:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			drag = false
		end
	end))
end

loadStore()

local function startMain(expTs, claimedKey, guardToken)
	if expired or not claimedKey or not sessionGuard or guardToken ~= sessionGuard then return end
	authenticated = true
	activeKey = claimedKey

	local aimActive = false
	local aimTampered = false
	local S = {
		AimEnabled = false, AimMode = "light", FOV = 120, Range = 100, MaxRange = 200,
		SpeedEnabled = false, SpeedValue = 35, JumpEnabled = false,
		ESP = true, HealthBar = true, OnlyPlr = true,
		CircleColor = Color3.fromRGB(168, 85, 247), EspColor = Color3.fromRGB(216, 180, 254),
		HighlightColor = Color3.fromRGB(168, 85, 247),
		BgMain = Color3.fromRGB(15, 13, 22), BgTop = Color3.fromRGB(24, 18, 36),
		BgSide = Color3.fromRGB(20, 17, 30), BgCard = Color3.fromRGB(28, 24, 42),
		BgActive = Color3.fromRGB(126, 34, 206), TextMain = Color3.fromRGB(245, 242, 255),
		TextSub = Color3.fromRGB(185, 172, 210), Border = Color3.fromRGB(147, 51, 234)
	}
	local bWS, bJP, bJH, bUJP = nil, nil, nil, nil
	local function cam() return workspace.CurrentCamera end

	local function isAimIntegrityValid(fovCircle)
		if expired or not authenticated or guardToken ~= sessionGuard then return false end
		if type(S.Range) ~= "number" or S.Range < 10 or S.Range > 200 then return false end
		if S.AimMode ~= "light" and S.AimMode ~= "strong" then return false end
		if fovCircle and fovCircle.Parent == nil then return false end
		return true
	end

	local function capStats(h)
		if not h then return end
		if bWS == nil and type(h.WalkSpeed) == "number" and h.WalkSpeed > 0 then bWS = h.WalkSpeed end
		if bJP == nil and h.JumpPower ~= nil then bJP = h.JumpPower end
		if bJH == nil and h.JumpHeight ~= nil then bJH = h.JumpHeight end
		if bUJP == nil then bUJP = h.UseJumpPower end
	end

	local function syncSpeed(force)
		if expired or not authenticated then return end
		local h = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
		if not h then return end
		capStats(h)
		local tgt = S.SpeedEnabled and S.SpeedValue or ((bWS and bWS > 0) and bWS or 16)
		if force or math.abs(h.WalkSpeed - tgt) > 0.05 then
			pcall(function() h.WalkSpeed = tgt end)
		end
	end

	local function syncJump(force)
		if expired or not authenticated then return end
		local ch = LP.Character
		local h = ch and ch:FindFirstChildOfClass("Humanoid")
		if not ch or not h then return end
		capStats(h)
		local ok, sz = pcall(function() return ch:GetExtentsSize() end)
		local hgt = (ok and sz and sz.Y > 1) and sz.Y or math.max(5, (h.HipHeight or 2) * 3)
		local jh = math.clamp(hgt * 3, 12, 75)
		local g = workspace.Gravity > 0 and workspace.Gravity or 196.2
		local jp = math.clamp(math.sqrt(2 * g * jh), 45, 175)
		pcall(function()
			if S.JumpEnabled then
				if h.UseJumpPower then
					if force or math.abs((h.JumpPower or 0) - jp) > 1 then h.JumpPower = jp end
				else
					if h.JumpHeight ~= nil and (force or math.abs(h.JumpHeight - jh) > 0.5) then h.JumpHeight = jh end
					if force or math.abs((h.JumpPower or 0) - jp) > 1 then h.JumpPower = jp end
				end
			else
				if bUJP ~= nil and h.UseJumpPower ~= bUJP then h.UseJumpPower = bUJP end
				if h.UseJumpPower then
					if bJP and math.abs((h.JumpPower or 0) - bJP) > 0.5 then h.JumpPower = bJP end
				else
					if bJH and h.JumpHeight ~= nil and math.abs(h.JumpHeight - jh) > 0.2 then h.JumpHeight = jh end
					if bJP and math.abs((h.JumpPower or 0) - bJP) > 0.5 then h.JumpPower = bJP end
				end
			end
		end)
	end

	local function syncFov()
		if expired or not authenticated then return end
		local c = cam()
		if c and math.abs(c.FieldOfView - S.FOV) > 0.05 then
			pcall(function() c.FieldOfView = S.FOV end)
		end
	end

	trackC(LP.CharacterAdded:Connect(function(ch)
		if expired or not authenticated then return end
		bWS, bJP, bJH, bUJP = nil, nil, nil, nil
		local h = ch:FindFirstChildOfClass("Humanoid") or ch:WaitForChild("Humanoid", 5)
		if h then
			task.wait(0.2)
			if expired or not authenticated then return end
			capStats(h); syncSpeed(true); syncJump(true); syncFov()
		end
	end))

	for _, n in ipairs({"XV7_Unified_UI", "XV7_ESP_Holder"}) do
		local oldG = GP:FindFirstChild(n)
		if oldG then pcall(function() oldG:Destroy() end) end
	end

	local SG = Instance.new("ScreenGui")
	SG.Name = "XV7_Unified_UI"; SG.ResetOnSpawn = false; SG.DisplayOrder = 999
	SG.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; SG.Parent = GP
	trackG(SG)

	local EspHolder = Instance.new("ScreenGui")
	EspHolder.Name = "XV7_ESP_Holder"; EspHolder.ResetOnSpawn = false; EspHolder.DisplayOrder = 998
	EspHolder.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; EspHolder.Parent = GP
	trackG(EspHolder)

	local FOVC = Instance.new("Frame")
	FOVC.Name = "FOVCircle"; FOVC.AnchorPoint = Vector2.new(0.5, 0.5); FOVC.Position = UDim2.new(0.5, 0, 0.5, 0)
	FOVC.Size = UDim2.new(0, S.Range * 2, 0, S.Range * 2); FOVC.BackgroundTransparency = 1; FOVC.Visible = false; FOVC.ZIndex = 2; FOVC.Parent = SG
	Instance.new("UICorner", FOVC).CornerRadius = UDim.new(1, 0)
	local FOVS = Instance.new("UIStroke"); FOVS.Color = S.CircleColor; FOVS.Thickness = 1.6; FOVS.Transparency = 0.2; FOVS.Parent = FOVC

	local espBBs, espHls = {}, {}

	local function hpCol(r)
		r = math.clamp(r, 0, 1)
		if r > 0.5 then return Color3.fromRGB(250, 204, 21):Lerp(Color3.fromRGB(74, 222, 128), (r - 0.5) * 2) end
		return Color3.fromRGB(248, 113, 113):Lerp(Color3.fromRGB(250, 204, 21), r * 2)
	end

	local function targets()
		local list = {}
		for _, pl in ipairs(Players:GetPlayers()) do
			if pl ~= LP and pl.Character then
				table.insert(list, {K = "P_" .. tostring(pl.UserId), M = pl.Character, N = pl.DisplayName})
			end
		end
		if not S.OnlyPlr then
			for _, fn in ipairs({"Enemies", "NPCs", "Bots", "Targets", "Characters"}) do
				local f = workspace:FindFirstChild(fn)
				if f then
					for idx, o in ipairs(f:GetChildren()) do
						if o:IsA("Model") and o ~= LP.Character and o:FindFirstChildOfClass("Humanoid") then
							local okId, dbg = pcall(function() return o:GetDebugId() end)
							table.insert(list, {K = "M_" .. tostring((okId and dbg) or (o.Name .. "_" .. idx)), M = o, N = o.Name})
						end
					end
				end
			end
		end
		return list
	end

	local function applyEspCols()
		for _, item in pairs(espBBs) do
			if item and item.Label and item.Label.Parent then
				item.Label.TextColor3 = S.EspColor
			end
		end
	end

	local function buildBillboard(key, nameText)
		local ok, res = pcall(function()
			local bb = Instance.new("BillboardGui")
			bb.Name = "XV7_BB_" .. key
			bb.Size = UDim2.new(0, 160, 0, 32)
			bb.StudsOffsetWorldSpace = Vector3.new(0, 2.4, 0)
			bb.AlwaysOnTop = true
			bb.MaxDistance = 550
			bb.Parent = EspHolder

			local lbl = Instance.new("TextLabel")
			lbl.Name = "NameLbl"
			lbl.Size = UDim2.new(1, 0, 0, 18)
			lbl.Position = UDim2.new(0, 0, 0, 0)
			lbl.BackgroundTransparency = 1
			lbl.Font = Enum.Font.GothamBold
			lbl.TextSize = 13
			lbl.TextStrokeTransparency = 0.15
			lbl.TextColor3 = S.EspColor
			lbl.Text = nameText
			lbl.Parent = bb

			local bg = Instance.new("Frame")
			bg.Name = "HPBg"
			bg.Size = UDim2.new(0, 76, 0, 6)
			bg.Position = UDim2.new(0.5, -38, 0, 20)
			bg.BackgroundColor3 = Color3.fromRGB(15, 13, 22)
			bg.BackgroundTransparency = 0.25
			bg.BorderSizePixel = 0
			bg.Parent = bb
			Instance.new("UICorner", bg).CornerRadius = UDim.new(1, 0)

			local bs = Instance.new("UIStroke")
			bs.Color = Color3.fromRGB(0, 0, 0)
			bs.Thickness = 1
			bs.Transparency = 0.35
			bs.Parent = bg

			local fl = Instance.new("Frame")
			fl.Name = "HPFill"
			fl.Size = UDim2.new(1, 0, 1, 0)
			fl.BackgroundColor3 = Color3.fromRGB(74, 222, 128)
			fl.BorderSizePixel = 0
			fl.Parent = bg
			Instance.new("UICorner", fl).CornerRadius = UDim.new(1, 0)

			return {Gui = bb, Label = lbl, HPBg = bg, HPFill = fl}
		end)
		if ok and res then return res end
		return nil
	end

	local function updESP()
		if expired or not authenticated then return end
		local myR = LP.Character and (LP.Character:FindFirstChild("HumanoidRootPart") or LP.Character:FindFirstChild("Head"))
		local act = {}

		for _, e in ipairs(targets()) do
			act[e.K] = true
			local hum = e.M:FindFirstChildOfClass("Humanoid")
			local head = e.M:FindFirstChild("Head")
			local root = e.M:FindFirstChild("HumanoidRootPart") or head or e.M:FindFirstChildWhichIsA("BasePart")
			local adornee = (head and head:IsA("BasePart")) and head or root

			local item = espBBs[e.K]
			if not item or not item.Gui or not item.Gui.Parent then
				item = buildBillboard(e.K, tostring(e.N))
				if item then espBBs[e.K] = item end
			end

			local hl = espHls[e.K]
			if not hl then
				local okH, iH = pcall(function() return Instance.new("Highlight") end)
				if okH and iH then
					hl = iH; hl.Name = "XV7_HL"; pcall(function() hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop end)
					hl.FillColor = S.HighlightColor; hl.OutlineColor = S.HighlightColor; hl.FillTransparency = 0.55; hl.OutlineTransparency = 0.05
					espHls[e.K] = hl
				end
			end

			if item then
				item.Label.TextColor3 = S.EspColor
				if S.ESP and hum and hum.Health > 0 and adornee and root then
					local dist = myR and math.floor((myR.Position - root.Position).Magnitude) or 0
					item.Gui.Adornee = adornee
					item.Gui.Enabled = true
					item.Label.Text = string.format("%s [%d]", tostring(e.N), dist)
					if S.HealthBar then
						local mhp = (hum.MaxHealth and hum.MaxHealth > 0) and hum.MaxHealth or 100
						local r = math.clamp(hum.Health / mhp, 0, 1)
						item.HPBg.Visible = true
						item.HPFill.Size = UDim2.new(r, 0, 1, 0)
						item.HPFill.BackgroundColor3 = hpCol(r)
					else
						item.HPBg.Visible = false
					end
				else
					item.Gui.Enabled = false
				end
			end

			if hl then
				if S.ESP and hum and hum.Health > 0 and root then
					pcall(function() hl.Adornee = e.M; hl.Parent = EspHolder; hl.Enabled = true end)
				else
					pcall(function() hl.Enabled = false end)
				end
			end
		end

		for k, v in pairs(espBBs) do
			if not act[k] then
				pcall(function() if v.Gui then v.Gui:Destroy() end end)
				espBBs[k] = nil
			end
		end
		for k, v in pairs(espHls) do
			if not act[k] then
				pcall(function() v:Destroy() end)
				espHls[k] = nil
			end
		end
	end

	local MF = Instance.new("Frame"); MF.Name = "XV7_MainFrame"; MF.Size = UDim2.new(0, 480, 0, 305); MF.Position = UDim2.new(0.5, -240, 0.5, -152)
	MF.BackgroundColor3 = S.BgMain; MF.BorderSizePixel = 0; MF.Active = true; MF.ZIndex = 10; MF.Parent = SG
	Instance.new("UICorner", MF).CornerRadius = UDim.new(0, 12); makeDrag(MF)
	local MS = Instance.new("UIStroke"); MS.Color = S.Border; MS.Thickness = 1.6; MS.Parent = MF

	local RC = Instance.new("TextButton"); RC.Name = "XV7_ReopenCircle"; RC.Size = UDim2.new(0, 52, 0, 52); RC.Position = UDim2.new(0.05, 0, 0.25, 0)
	RC.BackgroundColor3 = S.BgTop; RC.Text = "XV7"; RC.TextColor3 = S.TextMain; RC.Font = Enum.Font.GothamBold; RC.TextSize = 13
	RC.BorderSizePixel = 0; RC.Visible = false; RC.Active = true; RC.ZIndex = 20; RC.Parent = SG
	Instance.new("UICorner", RC).CornerRadius = UDim.new(1, 0); makeDrag(RC)
	local RS = Instance.new("UIStroke"); RS.Color = S.Border; RS.Thickness = 2; RS.Parent = RC

	local TB = Instance.new("Frame"); TB.Size = UDim2.new(1, 0, 0, 40); TB.BackgroundColor3 = S.BgTop; TB.BorderSizePixel = 0; TB.ZIndex = 12; TB.Parent = MF
	Instance.new("UICorner", TB).CornerRadius = UDim.new(0, 12)
	local TL = Instance.new("TextLabel"); TL.Size = UDim2.new(1, -60, 1, 0); TL.Position = UDim2.new(0, 14, 0, 0); TL.BackgroundTransparency = 1
	TL.Text = T("titleMain"); TL.TextColor3 = S.TextMain; TL.Font = Enum.Font.GothamBold; TL.TextSize = 14
	TL.TextXAlignment = Enum.TextXAlignment.Left; TL.ZIndex = 14; TL.Parent = TB

	local CB = Instance.new("TextButton"); CB.Size = UDim2.new(0, 28, 0, 28); CB.Position = UDim2.new(1, -36, 0.5, -14); CB.BackgroundColor3 = S.BgActive
	CB.Text = "X"; CB.TextColor3 = S.TextMain; CB.Font = Enum.Font.GothamBold; CB.TextSize = 13; CB.BorderSizePixel = 0; CB.ZIndex = 16; CB.Parent = TB
	Instance.new("UICorner", CB).CornerRadius = UDim.new(0, 6)

	local TabB = Instance.new("Frame"); TabB.Size = UDim2.new(0, 138, 1, -74); TabB.Position = UDim2.new(0, 10, 0, 48); TabB.BackgroundColor3 = S.BgSide
	TabB.BorderSizePixel = 0; TabB.ZIndex = 12; TabB.Parent = MF; Instance.new("UICorner", TabB).CornerRadius = UDim.new(0, 8)

	local AimT = Instance.new("TextButton"); AimT.Size = UDim2.new(1, -14, 0, 36); AimT.Position = UDim2.new(0, 7, 0, 10); AimT.BackgroundColor3 = S.BgActive
	AimT.Text = T("tabAim"); AimT.TextColor3 = S.TextMain; AimT.Font = Enum.Font.GothamBold; AimT.TextSize = 12; AimT.BorderSizePixel = 0; AimT.ZIndex = 15; AimT.Parent = TabB
	Instance.new("UICorner", AimT).CornerRadius = UDim.new(0, 6)

	local ExtT = Instance.new("TextButton"); ExtT.Size = UDim2.new(1, -14, 0, 36); ExtT.Position = UDim2.new(0, 7, 0, 54); ExtT.BackgroundColor3 = S.BgCard
	ExtT.Text = T("tabExt"); ExtT.TextColor3 = S.TextSub; ExtT.Font = Enum.Font.GothamBold; ExtT.TextSize = 12; ExtT.BorderSizePixel = 0; ExtT.ZIndex = 15; ExtT.Parent = TabB
	Instance.new("UICorner", ExtT).CornerRadius = UDim.new(0, 6)

	local CF = Instance.new("Frame"); CF.Size = UDim2.new(1, -166, 1, -74); CF.Position = UDim2.new(0, 156, 0, 48); CF.BackgroundColor3 = S.BgSide
	CF.BorderSizePixel = 0; CF.ZIndex = 12; CF.Parent = MF; Instance.new("UICorner", CF).CornerRadius = UDim.new(0, 8)

	local WM = Instance.new("TextLabel"); WM.Size = UDim2.new(0, 160, 0, 18); WM.Position = UDim2.new(1, -172, 1, -21); WM.BackgroundTransparency = 1
	WM.Text = T("rights"); WM.TextColor3 = S.CircleColor; WM.Font = Enum.Font.GothamBold; WM.TextSize = 11; WM.TextXAlignment = Enum.TextXAlignment.Right; WM.ZIndex = 15; WM.Parent = MF

	local AP = Instance.new("Frame"); AP.Size = UDim2.new(1, 0, 1, 0); AP.BackgroundTransparency = 1; AP.Visible = true; AP.ZIndex = 13; AP.Parent = CF

	local TglA = Instance.new("TextButton"); TglA.Size = UDim2.new(1, -20, 0, 36); TglA.Position = UDim2.new(0, 10, 0, 12); TglA.BackgroundColor3 = S.BgCard
	TglA.Text = T("aimOff"); TglA.TextColor3 = S.TextMain; TglA.Font = Enum.Font.GothamBold; TglA.TextSize = 13; TglA.BorderSizePixel = 0; TglA.ZIndex = 15; TglA.Parent = AP
	Instance.new("UICorner", TglA).CornerRadius = UDim.new(0, 7)

	local ModeB = Instance.new("TextButton"); ModeB.Size = UDim2.new(1, -20, 0, 36); ModeB.Position = UDim2.new(0, 10, 0, 54); ModeB.BackgroundColor3 = Color3.fromRGB(42, 22, 66)
	ModeB.Text = T("pwrLight"); ModeB.TextColor3 = S.TextMain; ModeB.Font = Enum.Font.GothamBold; ModeB.TextSize = 13; ModeB.BorderSizePixel = 0; ModeB.ZIndex = 15; ModeB.Parent = AP
	Instance.new("UICorner", ModeB).CornerRadius = UDim.new(0, 7)

	local RB = Instance.new("Frame"); RB.Size = UDim2.new(1, -20, 0, 68); RB.Position = UDim2.new(0, 10, 0, 96); RB.BackgroundColor3 = S.BgCard; RB.BorderSizePixel = 0; RB.ZIndex = 14; RB.Parent = AP
	Instance.new("UICorner", RB).CornerRadius = UDim.new(0, 7)
	local RL = Instance.new("TextLabel"); RL.Size = UDim2.new(1, -76, 0, 24); RL.Position = UDim2.new(0, 10, 0, 4); RL.BackgroundTransparency = 1
	RL.Text = T("rngLbl"); RL.TextColor3 = S.TextMain; RL.Font = Enum.Font.GothamBold; RL.TextSize = 12; RL.TextXAlignment = Enum.TextXAlignment.Left; RL.ZIndex = 15; RL.Parent = RB
	local RI = Instance.new("TextBox"); RI.Size = UDim2.new(0, 52, 0, 22); RI.Position = UDim2.new(1, -62, 0, 5); RI.BackgroundColor3 = S.BgMain
	RI.Text = tostring(S.Range); RI.TextColor3 = S.CircleColor; RI.Font = Enum.Font.GothamBold; RI.TextSize = 12; RI.ClearTextOnFocus = false; RI.BorderSizePixel = 0; RI.ZIndex = 16; RI.Parent = RB
	Instance.new("UICorner", RI).CornerRadius = UDim.new(0, 6)
	local RT = Instance.new("TextButton"); RT.Size = UDim2.new(1, -20, 0, 10); RT.Position = UDim2.new(0, 10, 0, 44); RT.BackgroundColor3 = S.BgMain
	RT.Text = ""; RT.AutoButtonColor = false; RT.BorderSizePixel = 0; RT.ZIndex = 15; RT.Parent = RB; Instance.new("UICorner", RT).CornerRadius = UDim.new(1, 0)
	local RF = Instance.new("Frame"); RF.Size = UDim2.new(S.Range / S.MaxRange, 0, 1, 0); RF.BackgroundColor3 = S.CircleColor; RF.BorderSizePixel = 0; RF.ZIndex = 16; RF.Parent = RT
	Instance.new("UICorner", RF).CornerRadius = UDim.new(1, 0)

	local function lockAimForSession()
		aimTampered = true
		aimActive = false
		S.AimEnabled = false
		FOVC.Visible = false
		TglA.Text = T("aimLockD")
		TglA.BackgroundColor3 = Color3.fromRGB(58, 18, 28)
	end

	local function setAimState(enabled)
		if aimTampered then
			lockAimForSession()
			return
		end
		if not isAimIntegrityValid(FOVC) then
			lockAimForSession()
			return
		end
		aimActive = (enabled == true)
		S.AimEnabled = aimActive
		if aimActive then
			TglA.Text = T("aimOn")
			TglA.BackgroundColor3 = S.BgActive
			FOVC.Visible = true
		else
			TglA.Text = T("aimOff")
			TglA.BackgroundColor3 = S.BgCard
			FOVC.Visible = false
		end
	end

	local function updR(v)
		local n = tonumber(v)
		if not n then
			RI.Text = tostring(S.Range)
			return
		end
		n = math.clamp(math.floor(n), 10, S.MaxRange)
		S.Range = n
		RI.Text = tostring(n)
		RF.Size = UDim2.new(n / S.MaxRange, 0, 1, 0)
		FOVC.Size = UDim2.new(0, n * 2, 0, n * 2)
	end

	local dragR = false
	trackC(RT.InputBegan:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
			dragR = true; updR(math.clamp((inp.Position.X - RT.AbsolutePosition.X) / math.max(1, RT.AbsoluteSize.X), 0, 1) * S.MaxRange)
		end
	end))
	trackC(UserInputService.InputEnded:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then dragR = false end
	end))
	trackC(UserInputService.InputChanged:Connect(function(inp)
		if dragR and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
			updR(math.clamp((inp.Position.X - RT.AbsolutePosition.X) / math.max(1, RT.AbsoluteSize.X), 0, 1) * S.MaxRange)
		end
	end))
	trackC(RI.FocusLost:Connect(function() updR(RI.Text) end))

	local EP = Instance.new("Frame"); EP.Size = UDim2.new(1, 0, 1, 0); EP.BackgroundTransparency = 1; EP.Visible = false; EP.ZIndex = 13; EP.Parent = CF

	local function mkTgl(y, strKey, init, cb)
		local b = Instance.new("TextButton"); b.Size = UDim2.new(1, -20, 0, 28); b.Position = UDim2.new(0, 10, 0, y); b.TextColor3 = S.TextMain
		b.Font = Enum.Font.GothamBold; b.TextSize = 12; b.BorderSizePixel = 0; b.ZIndex = 15; b.Parent = EP; Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
		local st = init
		local function p()
			b.Text = T(strKey) .. ": " .. (st and T("onTag") or T("offTag"))
			b.BackgroundColor3 = st and S.BgActive or S.BgCard
		end
		p(); trackC(b.MouseButton1Click:Connect(function() st = not st; p(); cb(st) end))
	end

	mkTgl(6, "spdLbl", S.SpeedEnabled, function(v) S.SpeedEnabled = v; syncSpeed(true) end)
	mkTgl(37, "jmpLbl", S.JumpEnabled, function(v) S.JumpEnabled = v; syncJump(true) end)
	mkTgl(68, "espLbl", S.ESP, function(v) S.ESP = v; S.HealthBar = v end)

	local function mkCol(y, titleKey, cb)
		local box = Instance.new("Frame"); box.Size = UDim2.new(1, -20, 0, 44); box.Position = UDim2.new(0, 10, 0, y); box.BackgroundColor3 = S.BgCard
		box.BorderSizePixel = 0; box.ZIndex = 14; box.Parent = EP; Instance.new("UICorner", box).CornerRadius = UDim.new(0, 7)
		local l = Instance.new("TextLabel"); l.Size = UDim2.new(1, -10, 0, 15); l.Position = UDim2.new(0, 5, 0, 2); l.BackgroundTransparency = 1
		l.Text = T(titleKey); l.TextColor3 = S.TextSub; l.Font = Enum.Font.GothamBold; l.TextSize = 11; l.TextXAlignment = Enum.TextXAlignment.Right; l.ZIndex = 15; l.Parent = box
		local cols = {Color3.fromRGB(168, 85, 247), Color3.fromRGB(236, 72, 153), Color3.fromRGB(34, 211, 238), Color3.fromRGB(248, 113, 113), Color3.fromRGB(74, 222, 128), Color3.fromRGB(250, 204, 21)}
		for i, col in ipairs(cols) do
			local sw = Instance.new("TextButton"); sw.Size = UDim2.new(0, 38, 0, 18); sw.Position = UDim2.new(0, 8 + ((i - 1) * 44), 0, 21); sw.BackgroundColor3 = col
			sw.Text = ""; sw.BorderSizePixel = 0; sw.ZIndex = 16; sw.Parent = box; Instance.new("UICorner", sw).CornerRadius = UDim.new(0, 5)
			trackC(sw.MouseButton1Click:Connect(function() cb(col) end))
		end
	end

	mkCol(103, "colAim", function(col)
		S.CircleColor = col; FOVS.Color = col; RF.BackgroundColor3 = col; RI.TextColor3 = col; WM.TextColor3 = col; RS.Color = col
	end)
	mkCol(153, "colEsp", function(col) S.EspColor = col; applyEspCols() end)

	trackC(AimT.MouseButton1Click:Connect(function()
		AP.Visible = true; EP.Visible = false; AimT.BackgroundColor3 = S.BgActive; AimT.TextColor3 = S.TextMain; ExtT.BackgroundColor3 = S.BgCard; ExtT.TextColor3 = S.TextSub
	end))
	trackC(ExtT.MouseButton1Click:Connect(function()
		AP.Visible = false; EP.Visible = true; ExtT.BackgroundColor3 = S.BgActive; ExtT.TextColor3 = S.TextMain; AimT.BackgroundColor3 = S.BgCard; AimT.TextColor3 = S.TextSub
	end))
	trackC(CB.MouseButton1Click:Connect(function() MF.Visible = false; RC.Visible = true end))
	trackC(RC.MouseButton1Click:Connect(function() MF.Visible = true; RC.Visible = false end))
	trackC(UserInputService.InputBegan:Connect(function(inp, gpe)
		if not gpe and (inp.KeyCode == Enum.KeyCode.Insert or inp.KeyCode == Enum.KeyCode.RightShift) then
			local nv = not MF.Visible; MF.Visible = nv; RC.Visible = not nv
		end
	end))
	trackC(TglA.MouseButton1Click:Connect(function()
		if aimTampered then
			lockAimForSession()
			return
		end
		setAimState(not aimActive)
	end))
	trackC(ModeB.MouseButton1Click:Connect(function()
		if S.AimMode == "light" then
			S.AimMode = "strong"
			ModeB.Text = T("pwrStrong")
		else
			S.AimMode = "light"
			ModeB.Text = T("pwrLight")
		end
	end))

	local function closestHead()
		local c = cam(); if not c then return nil end
		local best, bestD = nil, S.Range
		local ctr = Vector2.new(c.ViewportSize.X / 2, c.ViewportSize.Y / 2)
		for _, pl in ipairs(Players:GetPlayers()) do
			if pl ~= LP and pl.Character then
				local hd = pl.Character:FindFirstChild("Head")
				local hm = pl.Character:FindFirstChildOfClass("Humanoid")
				if hd and hm and hm.Health > 0 then
					local sp, on = c:WorldToViewportPoint(hd.Position)
					if on and sp.Z > 0 then
						local d = (Vector2.new(sp.X, sp.Y) - ctr).Magnitude
						if d <= bestD then bestD = d; best = hd end
					end
				end
			end
		end
		return best
	end

	trackC(RunService.Heartbeat:Connect(function()
		if expired or not authenticated or guardToken ~= sessionGuard then return end
		if expTs and expTs > 0 and nowUnix() >= expTs then destroyScriptAndPurge() end
	end))

	trackC(RunService.RenderStepped:Connect(function()
		if expired or not authenticated or guardToken ~= sessionGuard then return end
		if expTs and expTs > 0 and nowUnix() >= expTs then destroyScriptAndPurge(); return end
		local c = cam()
		syncFov(); syncSpeed(false); syncJump(false); updESP()

		if aimTampered or not isAimIntegrityValid(FOVC) then
			lockAimForSession()
			return
		end

		if S.AimEnabled ~= aimActive then
			lockAimForSession()
			return
		end

		if aimActive and c then
			local tg = closestHead()
			if tg then
				c.CFrame = c.CFrame:Lerp(CFrame.new(c.CFrame.Position, tg.Position), (S.AimMode == "strong") and 0.85 or 0.12)
			end
		end
	end))
end

local oldK = GP:FindFirstChild("XV7_Key_UI")
if oldK then pcall(function() oldK:Destroy() end) end
local oldMain = GP:FindFirstChild("XV7_Unified_UI")
if oldMain then pcall(function() oldMain:Destroy() end) end

local KG = Instance.new("ScreenGui"); KG.Name = "XV7_Key_UI"; KG.ResetOnSpawn = false; KG.DisplayOrder = 1000
KG.ZIndexBehavior = Enum.ZIndexBehavior.Sibling; KG.Parent = GP; trackG(KG)

local KC = Instance.new("Frame"); KC.Size = UDim2.new(0, 350, 0, 185); KC.Position = UDim2.new(0.5, -175, 0.5, -92)
KC.BackgroundColor3 = Color3.fromRGB(15, 13, 22); KC.BorderSizePixel = 0; KC.Active = true; KC.ZIndex = 10; KC.Parent = KG
Instance.new("UICorner", KC).CornerRadius = UDim.new(0, 12); makeDrag(KC)
local KS = Instance.new("UIStroke"); KS.Color = Color3.fromRGB(147, 51, 234); KS.Thickness = 1.6; KS.Parent = KC

local KH = Instance.new("TextLabel"); KH.Size = UDim2.new(1, -24, 0, 28); KH.Position = UDim2.new(0, 12, 0, 10); KH.BackgroundTransparency = 1
KH.Text = T("titleKey"); KH.TextColor3 = Color3.fromRGB(245, 242, 255); KH.Font = Enum.Font.GothamBold; KH.TextSize = 13; KH.ZIndex = 12; KH.Parent = KC

local KI = Instance.new("TextBox"); KI.Size = UDim2.new(1, -28, 0, 36); KI.Position = UDim2.new(0, 14, 0, 44); KI.BackgroundColor3 = Color3.fromRGB(28, 24, 42)
KI.PlaceholderText = T("phKey"); KI.PlaceholderColor3 = Color3.fromRGB(150, 135, 175); KI.Text = ""; KI.TextColor3 = Color3.fromRGB(216, 180, 254)
KI.Font = Enum.Font.GothamBold; KI.TextSize = 13; KI.ClearTextOnFocus = false; KI.BorderSizePixel = 0; KI.ZIndex = 14; KI.Parent = KC
Instance.new("UICorner", KI).CornerRadius = UDim.new(0, 8)

local SB = Instance.new("TextButton"); SB.Size = UDim2.new(1, -28, 0, 34); SB.Position = UDim2.new(0, 14, 0, 86); SB.BackgroundColor3 = Color3.fromRGB(126, 34, 206)
SB.Text = T("confirm"); SB.TextColor3 = Color3.fromRGB(245, 242, 255); SB.Font = Enum.Font.GothamBold; SB.TextSize = 12; SB.BorderSizePixel = 0; SB.ZIndex = 15; SB.Parent = KC
Instance.new("UICorner", SB).CornerRadius = UDim.new(0, 8)

local SL = Instance.new("TextLabel"); SL.Size = UDim2.new(1, -28, 0, 24); SL.Position = UDim2.new(0, 14, 0, 124); SL.BackgroundTransparency = 1
SL.TextWrapped = true; SL.Text = ""; SL.TextColor3 = Color3.fromRGB(185, 172, 210); SL.Font = Enum.Font.GothamBold; SL.TextSize = 11; SL.ZIndex = 13; SL.Parent = KC

local FL = Instance.new("TextLabel"); FL.Size = UDim2.new(1, -20, 0, 18); FL.Position = UDim2.new(0, 10, 1, -22); FL.BackgroundTransparency = 1
FL.Text = T("rights"); FL.TextColor3 = Color3.fromRGB(168, 85, 247); FL.Font = Enum.Font.GothamBold; FL.TextSize = 11; FL.TextXAlignment = Enum.TextXAlignment.Right; FL.ZIndex = 13; FL.Parent = KC

local function submitK()
	if expired then return end
	local ok, msg, ck = claimKey(KI.Text, LP.UserId)
	if ok and ck then
		SL.Text = msg; SL.TextColor3 = Color3.fromRGB(74, 222, 128); task.wait(0.2)
		if KG and KG.Parent then KG:Destroy() end
		local rec = Store.records[ck]
		sessionGuard = tostring(nowUnix()) .. "_" .. tostring(LP.UserId) .. "_" .. tostring(#ENC_KEYS)
		startMain(rec and rec.expiresAt or (nowUnix() + MONTH_SEC), ck, sessionGuard)
	else
		SL.Text = msg; SL.TextColor3 = Color3.fromRGB(248, 113, 113)
	end
end

trackC(SB.MouseButton1Click:Connect(submitK))
trackC(KI.FocusLost:Connect(function(ep) if ep then submitK() end end))

local XV7_Legacy_Store = {
	records = {}
}
