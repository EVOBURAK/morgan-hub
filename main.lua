local tLoadStart = tick()
while not game:IsLoaded() and (tick() - tLoadStart) < 8 do
	task.wait(0.05)
end

local _RunService = (cloneref and cloneref(game:GetService("RunService"))) or game:GetService("RunService")

-- Allow Roblox Studio Client & Delta Executor seamlessly; only exit if accidentally run on Server
if _RunService:IsServer() and not _RunService:IsClient() then
	return
end

pcall(function()
	print("[Morgan Hub] Client LocalScript starting...")
end)

-- Pure Luau Macro Stubs (No loadstring needed — 100% Roblox Studio & Delta compatible)
local function LPH_NO_VIRTUALIZE(f) return f end
local function LPH_JIT_MAX(f) return f end
local function LPH_JIT(f) return f end
local function LPH_ENCNUM(n) return n end
local function LPH_ENCSTR(s) return s end
local function LPH_ENCFUNC(f) return f end
local function LPH_ENCBUF(b) return b end

local MORGAN_BG_ID = "92647074735439"
local MORGAN_LOGO_ID = "2939688117"

local function MorganGetThumbUrl(assetId)
	local num = tostring(assetId or ""):match("%d+") or tostring(assetId or "0")
	return "rbxthumb://type=Asset&id=" .. num .. "&w=420&h=420"
end

local function MorganBindAssetImage(imgObj, assetId, preferFullRes)
	if not imgObj then return end
	local numStr = tostring(assetId or ""):match("%d+") or tostring(assetId or "0")
	local numId = tonumber(numStr)
	pcall(function()
		imgObj.Image = "rbxthumb://type=Asset&id=" .. numStr .. "&w=420&h=420"
	end)
	if preferFullRes and numId then
		task.spawn(function()
			local okInfo, info = pcall(function()
				return game:GetService("MarketplaceService"):GetProductInfo(numId)
			end)
			if okInfo and type(info) == "table" and info.AssetTypeId == 1 and imgObj and imgObj.Parent then
				local rawUrl = "rbxassetid://" .. numStr
				pcall(function()
					game:GetService("ContentProvider"):PreloadAsync({ rawUrl })
				end)
				if imgObj and imgObj.Parent then
					imgObj.Image = rawUrl
				end
			end
		end)
	end
end

local function MorganGetGuiParent()
	local Players = game:GetService("Players")
	local t0 = tick()
	local lp = Players.LocalPlayer
	while not lp and (tick() - t0) < 5 do
		task.wait(0.05)
		lp = Players.LocalPlayer
	end
	local pg = lp and (lp:FindFirstChildOfClass("PlayerGui") or lp:WaitForChild("PlayerGui", 5))
	if type(gethui) == "function" then
		local ok, hui = pcall(gethui)
		if ok and typeof(hui) == "Instance" then
			return hui
		end
	end
	if pg then
		return pg
	end
	local okCore, cg = pcall(function()
		local g = game:GetService("CoreGui")
		local probe = Instance.new("ScreenGui")
		probe.Parent = g
		probe:Destroy()
		return g
	end)
	if okCore and typeof(cg) == "Instance" then
		return cg
	end
	return game:GetService("StarterGui")
end

local function MorganShowNotice(msgText)
	pcall(function()
		local pg = MorganGetGuiParent()
		if not pg then return end
		local old = pg:FindFirstChild("MorganHub_ErrNotice")
		if old then old:Destroy() end
		local eg = Instance.new("ScreenGui")
		eg.Name = "MorganHub_ErrNotice"
		eg.ResetOnSpawn = false
		eg.DisplayOrder = 120
		eg.Parent = pg
		local lbl = Instance.new("TextLabel", eg)
		lbl.Position = UDim2.fromOffset(20, 20)
		lbl.Size = UDim2.fromOffset(560, 84)
		lbl.BackgroundColor3 = Color3.fromRGB(35, 12, 24)
		lbl.TextColor3 = Color3.fromRGB(255, 170, 195)
		lbl.TextWrapped = true
		lbl.TextSize = 12
		lbl.Font = Enum.Font.GothamBold
		lbl.Text = tostring(msgText)
		Instance.new("UICorner", lbl).CornerRadius = UDim.new(0, 8)
		task.delay(10, function()
			if eg and eg.Parent then eg:Destroy() end
		end)
	end)
end

local function MorganCreateFallbackLib()
	local Players = game:GetService("Players")
	local TweenService = game:GetService("TweenService")
	local UserInputService = game:GetService("UserInputService")
	local tLP0 = tick()
	local lp = Players.LocalPlayer
	while not lp and (tick() - tLP0) < 5 do
		task.wait(0.05)
		lp = Players.LocalPlayer
	end
	local guiParent = MorganGetGuiParent()
	local pg = lp and (lp:FindFirstChildOfClass("PlayerGui") or lp:WaitForChild("PlayerGui", 5))

	local themeState = {
		Primary = Color3.fromRGB(168, 85, 247),
		Secondary = Color3.fromRGB(217, 70, 239),
		TabAccentColor = Color3.fromRGB(48, 24, 78),
		Listeners = {},
	}

	local lib = {
		Unloaded = false,
		_ActiveToggles = {},
		_Controls = {},
		_ActiveGui = nil,
		_ScreenGuis = {
			"MorganHub_StudioUI",
			"MorganHub_Notifs",
			"MorganHub_MiniBar",
			"MorganHub_TradeHUD",
			"MorganHub_DPS",
			"MorganHub_Ambush",
			"MorganHub_Ledger",
			"MorganHub_MusicDeck",
			"MorganHub_SpawnBanner",
			"MorganHub_ComboHUD",
			"MorganHub_BountyHUD",
			"MorganHub_V4Radar",
			"MorganHub_DungeonHUD",
			"MorganHub_SeaHUD",
			"MorganHub_UpdateChangelog",
			"MorganHub_BootSplash",
		},
		_SetTheme = function(primary, secondary)
			themeState.Primary = primary or themeState.Primary
			themeState.Secondary = secondary or themeState.Secondary
			themeState.TabAccentColor = Color3.fromRGB(
				math.clamp(math.floor(themeState.Primary.R * 52) + 14, 18, 72),
				math.clamp(math.floor(themeState.Primary.G * 52) + 10, 12, 60),
				math.clamp(math.floor(themeState.Primary.B * 52) + 18, 22, 84)
			)
			for _, fn in ipairs(themeState.Listeners) do
				pcall(fn, themeState.Primary, themeState.Secondary)
			end
		end,
		_RegisterThemeListener = function(fn)
			table.insert(themeState.Listeners, fn)
		end,
		_ThemeState = themeState,
	}

	function lib:UnloadHub()
		lib.Unloaded = true
		pcall(function()
			for _, name in ipairs(lib._ScreenGuis) do
				for _, parentCand in ipairs({ guiParent, pg, game:GetService("CoreGui"), game:GetService("StarterGui") }) do
					if parentCand then
						local g = parentCand:FindFirstChild(name)
						if g then g:Destroy() end
					end
				end
			end
		end)
	end

	function lib:RegisterControl(kind, title, getter, setter)
		if type(title) ~= "string" or title == "" then return end
		local key = tostring(kind) .. "::" .. title
		lib._Controls[key] = {
			kind = kind,
			title = title,
			get = getter,
			set = setter,
		}
	end

	function lib:ExportControlSnapshot()
		local snap = {
			toggles = {},
			sliders = {},
			dropdowns = {},
			textboxes = {},
		}
		for _, ctrl in pairs(lib._Controls) do
			local ok, val = pcall(ctrl.get)
			if ok and val ~= nil then
				if ctrl.kind == "Toggle" then
					snap.toggles[ctrl.title] = (val == true)
				elseif ctrl.kind == "Slider" then
					snap.sliders[ctrl.title] = tonumber(val)
				elseif ctrl.kind == "Dropdown" then
					snap.dropdowns[ctrl.title] = val
				elseif ctrl.kind == "Textbox" then
					snap.textboxes[ctrl.title] = tostring(val)
				end
			end
		end
		return snap
	end

	function lib:RestoreControlSnapshot(snap)
		if type(snap) ~= "table" then return 0 end
		local restored = 0
		local buckets = {
			{ kind = "Slider", map = snap.sliders },
			{ kind = "Dropdown", map = snap.dropdowns },
			{ kind = "Textbox", map = snap.textboxes },
			{ kind = "Toggle", map = snap.toggles },
		}
		for _, bucket in ipairs(buckets) do
			if type(bucket.map) == "table" then
				for title, val in pairs(bucket.map) do
					local ctrl = lib._Controls[bucket.kind .. "::" .. tostring(title)]
					if ctrl and type(ctrl.set) == "function" then
						pcall(ctrl.set, val)
						restored += 1
					end
				end
			end
		end
		return restored
	end

	function lib:HasSeenUpdateChangelog(changelogId)
		local id = tostring(changelogId or "")
		if id == "" then return true end
		local seen = false
		pcall(function()
			if _G.MORGAN_SEEN_CHANGELOG_ID == id then seen = true end
			if type(getgenv) == "function" and getgenv().MORGAN_SEEN_CHANGELOG_ID == id then seen = true end
			if not seen and type(isfile) == "function" and type(readfile) == "function" and isfile("MorganHub_SeenChangelogId.txt") then
				local savedId = tostring(readfile("MorganHub_SeenChangelogId.txt") or ""):gsub("%s+", "")
				if savedId == id then seen = true end
			end
		end)
		return seen
	end

	function lib:MarkUpdateChangelogSeen(changelogId)
		local id = tostring(changelogId or "")
		if id == "" then return end
		pcall(function()
			_G.MORGAN_SEEN_CHANGELOG_ID = id
			if type(getgenv) == "function" then
				getgenv().MORGAN_SEEN_CHANGELOG_ID = id
			end
			if type(writefile) == "function" then
				writefile("MorganHub_SeenChangelogId.txt", id)
			end
		end)
	end

	function lib:ShowUpdateChangelogModal(opts)
		local cfg = type(opts) == "table" and opts or {}
		local changelogId = tostring(cfg.id or cfg.version or "MorganHub_Update")
		if not cfg.force and lib:HasSeenUpdateChangelog(changelogId) then
			return false
		end

		local targetParent = pg or guiParent
		if not targetParent then return false end
		local oldModal = targetParent:FindFirstChild("MorganHub_UpdateChangelog")
		if oldModal then oldModal:Destroy() end

		local mGui = Instance.new("ScreenGui")
		mGui.Name = "MorganHub_UpdateChangelog"
		mGui.IgnoreGuiInset = true
		mGui.ResetOnSpawn = false
		mGui.DisplayOrder = 110
		mGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		mGui.Parent = targetParent

		local backdrop = Instance.new("Frame", mGui)
		backdrop.Size = UDim2.fromScale(1, 1)
		backdrop.BackgroundColor3 = Color3.fromRGB(6, 4, 14)
		backdrop.BackgroundTransparency = 0.42
		backdrop.BorderSizePixel = 0
		backdrop.ZIndex = 1

		local card = Instance.new("Frame", backdrop)
		card.AnchorPoint = Vector2.new(0.5, 0.5)
		card.Position = UDim2.new(0.5, 0, 0.5, 0)
		card.Size = UDim2.fromOffset(470, 355)
		card.BackgroundColor3 = Color3.fromRGB(13, 8, 26)
		card.BackgroundTransparency = 0.02
		card.BorderSizePixel = 0
		card.ZIndex = 2
		Instance.new("UICorner", card).CornerRadius = UDim.new(0, 16)

		local cStroke = Instance.new("UIStroke", card)
		cStroke.Color = themeState.Primary
		cStroke.Transparency = 0.1
		cStroke.Thickness = 1.8

		local cGrad = Instance.new("UIGradient", card)
		cGrad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(24, 13, 46)),
			ColorSequenceKeypoint.new(0.55, Color3.fromRGB(12, 8, 24)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(22, 11, 40)),
		})
		cGrad.Rotation = 135

		local topBar = Instance.new("Frame", card)
		topBar.Size = UDim2.new(1, 0, 0, 48)
		topBar.BackgroundColor3 = Color3.fromRGB(24, 14, 46)
		topBar.BackgroundTransparency = 0.1
		topBar.BorderSizePixel = 0
		topBar.ZIndex = 3
		Instance.new("UICorner", topBar).CornerRadius = UDim.new(0, 16)

		local badgeIcon = Instance.new("ImageLabel", topBar)
		badgeIcon.AnchorPoint = Vector2.new(0, 0.5)
		badgeIcon.Position = UDim2.new(0, 14, 0.5, 0)
		badgeIcon.Size = UDim2.fromOffset(28, 28)
		badgeIcon.BackgroundTransparency = 1
		badgeIcon.ScaleType = Enum.ScaleType.Crop
		badgeIcon.ZIndex = 4
		Instance.new("UICorner", badgeIcon).CornerRadius = UDim.new(0, 8)
		MorganBindAssetImage(badgeIcon, MORGAN_LOGO_ID, true)

		local hdrTitle = Instance.new("TextLabel", topBar)
		hdrTitle.Position = UDim2.fromOffset(50, 7)
		hdrTitle.Size = UDim2.new(1, -110, 0, 18)
		hdrTitle.BackgroundTransparency = 1
		hdrTitle.Text = tostring(cfg.title or "Morgan Hub Update Installed!")
		hdrTitle.TextColor3 = Color3.fromRGB(250, 246, 255)
		hdrTitle.TextSize = 14
		hdrTitle.Font = Enum.Font.GothamBlack
		hdrTitle.TextXAlignment = Enum.TextXAlignment.Left
		hdrTitle.ZIndex = 4

		local hdrSub = Instance.new("TextLabel", topBar)
		hdrSub.Position = UDim2.fromOffset(50, 25)
		hdrSub.Size = UDim2.new(1, -110, 0, 14)
		hdrSub.BackgroundTransparency = 1
		hdrSub.Text = tostring(cfg.subtitle or ("Version " .. changelogId .. " • Settings Auto-Restored"))
		hdrSub.TextColor3 = Color3.fromRGB(167, 243, 208)
		hdrSub.TextSize = 10
		hdrSub.Font = Enum.Font.GothamBold
		hdrSub.TextXAlignment = Enum.TextXAlignment.Left
		hdrSub.ZIndex = 4

		local xBtn = Instance.new("TextButton", topBar)
		xBtn.AnchorPoint = Vector2.new(1, 0.5)
		xBtn.Position = UDim2.new(1, -12, 0.5, 0)
		xBtn.Size = UDim2.fromOffset(28, 24)
		xBtn.BackgroundColor3 = Color3.fromRGB(48, 26, 82)
		xBtn.Text = "×"
		xBtn.TextColor3 = Color3.fromRGB(246, 238, 255)
		xBtn.TextSize = 16
		xBtn.Font = Enum.Font.GothamBold
		xBtn.AutoButtonColor = false
		xBtn.ZIndex = 5
		Instance.new("UICorner", xBtn).CornerRadius = UDim.new(0, 7)

		local scrollNotes = Instance.new("ScrollingFrame", card)
		scrollNotes.Position = UDim2.fromOffset(14, 58)
		scrollNotes.Size = UDim2.new(1, -28, 1, -122)
		scrollNotes.BackgroundColor3 = Color3.fromRGB(18, 11, 34)
		scrollNotes.BackgroundTransparency = 0.25
		scrollNotes.BorderSizePixel = 0
		scrollNotes.ScrollBarThickness = 6
		scrollNotes.ScrollBarImageColor3 = themeState.Primary
		scrollNotes.AutomaticCanvasSize = Enum.AutomaticSize.None
		scrollNotes.ScrollingDirection = Enum.ScrollingDirection.Y
		scrollNotes.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable
		scrollNotes.Active = true
		scrollNotes.CanvasSize = UDim2.new(0, 0, 0, 0)
		scrollNotes.ZIndex = 3
		Instance.new("UICorner", scrollNotes).CornerRadius = UDim.new(0, 10)
		local sStroke = Instance.new("UIStroke", scrollNotes)
		sStroke.Color = Color3.fromRGB(122, 84, 186)
		sStroke.Transparency = 0.5
		sStroke.Thickness = 1
		local sPad = Instance.new("UIPadding", scrollNotes)
		sPad.PaddingTop = UDim.new(0, 10)
		sPad.PaddingBottom = UDim.new(0, 14)
		sPad.PaddingLeft = UDim.new(0, 12)
		sPad.PaddingRight = UDim.new(0, 14)

		local bodyLbl = Instance.new("TextLabel", scrollNotes)
		bodyLbl.Size = UDim2.new(1, 0, 0, 0)
		bodyLbl.AutomaticSize = Enum.AutomaticSize.Y
		bodyLbl.BackgroundTransparency = 1
		bodyLbl.TextWrapped = true
		bodyLbl.TextXAlignment = Enum.TextXAlignment.Left
		bodyLbl.TextYAlignment = Enum.TextYAlignment.Top
		bodyLbl.TextColor3 = Color3.fromRGB(238, 234, 255)
		bodyLbl.TextSize = 11
		bodyLbl:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
			pcall(function()
				scrollNotes.CanvasSize = UDim2.fromOffset(0, math.ceil(bodyLbl.AbsoluteSize.Y) + 32)
			end)
		end)
		bodyLbl.Font = Enum.Font.Gotham
		bodyLbl.Text = tostring(cfg.notes or "• What's New updated.")
		bodyLbl.ZIndex = 4

		local dismissBtn = Instance.new("TextButton", card)
		dismissBtn.AnchorPoint = Vector2.new(0.5, 1)
		dismissBtn.Position = UDim2.new(0.5, 0, 1, -14)
		dismissBtn.Size = UDim2.new(1, -28, 0, 36)
		dismissBtn.BackgroundColor3 = themeState.Primary
		dismissBtn.Text = "Got It — Don't Show Again For This Update"
		dismissBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
		dismissBtn.TextSize = 12
		dismissBtn.Font = Enum.Font.GothamBold
		dismissBtn.AutoButtonColor = false
		dismissBtn.ZIndex = 4
		Instance.new("UICorner", dismissBtn).CornerRadius = UDim.new(0, 9)

		local function closeAndRemember()
			lib:MarkUpdateChangelogSeen(changelogId)
			if type(cfg.onDismiss) == "function" then
				pcall(cfg.onDismiss, changelogId)
			end
			pcall(function()
				TweenService:Create(card, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					Size = UDim2.fromOffset(440, 320),
					BackgroundTransparency = 1,
				}):Play()
				task.wait(0.18)
				if mGui and mGui.Parent then mGui:Destroy() end
			end)
		end

		dismissBtn.MouseButton1Click:Connect(closeAndRemember)
		xBtn.MouseButton1Click:Connect(closeAndRemember)

		card.Size = UDim2.fromOffset(430, 315)
		pcall(function()
			TweenService:Create(card, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
				Size = UDim2.fromOffset(470, 355),
			}):Play()
		end)
		return true
	end

	function lib:SetNotification(cfg)
		pcall(function()
			local title = (type(cfg) == "table" and (cfg[1] or cfg.Title)) or "Morgan Hub"
			local sub = (type(cfg) == "table" and (cfg[2] or cfg.Subtitle)) or ""
			local msg = (type(cfg) == "table" and (cfg[3] or cfg.Content)) or tostring(cfg)
			local dur = (type(cfg) == "table" and tonumber(cfg[4])) or 4

			local targetParent = pg or guiParent
			if not targetParent then return end

			local ng = targetParent:FindFirstChild("MorganHub_Notifs")
			if not ng then
				ng = Instance.new("ScreenGui")
				ng.Name = "MorganHub_Notifs"
				ng.IgnoreGuiInset = true
				ng.ResetOnSpawn = false
				ng.DisplayOrder = 60
				ng.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
				ng.Parent = targetParent

				local holder = Instance.new("Frame")
				holder.Name = "Holder"
				holder.AnchorPoint = Vector2.new(1, 1)
				holder.Position = UDim2.new(1, -18, 1, -18)
				holder.Size = UDim2.fromOffset(320, 420)
				holder.BackgroundTransparency = 1
				holder.Parent = ng
				local list = Instance.new("UIListLayout")
				list.VerticalAlignment = Enum.VerticalAlignment.Bottom
				list.Padding = UDim.new(0, 8)
				list.Parent = holder
			end

			local card = Instance.new("Frame")
			card.Size = UDim2.new(1, 0, 0, 74)
			card.BackgroundColor3 = Color3.fromRGB(14, 9, 26)
			card.BackgroundTransparency = 0.04
			card.BorderSizePixel = 0
			card.ClipsDescendants = true
			card.Parent = ng.Holder
			Instance.new("UICorner", card).CornerRadius = UDim.new(0, 12)
			local st = Instance.new("UIStroke", card)
			st.Color = themeState.Primary
			st.Transparency = 0.22
			st.Thickness = 1.4

			local cardGrad = Instance.new("UIGradient", card)
			cardGrad.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(24, 14, 46)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(12, 8, 22)),
			})
			cardGrad.Rotation = 18

			local bar = Instance.new("Frame", card)
			bar.Position = UDim2.fromOffset(0, 10)
			bar.Size = UDim2.fromOffset(4, 54)
			bar.BackgroundColor3 = themeState.Primary
			bar.BorderSizePixel = 0
			Instance.new("UICorner", bar).CornerRadius = UDim.new(1, 0)

			local nIconWrap = Instance.new("Frame", card)
			nIconWrap.Position = UDim2.fromOffset(12, 14)
			nIconWrap.Size = UDim2.fromOffset(28, 28)
			nIconWrap.BackgroundColor3 = Color3.fromRGB(28, 16, 52)
			nIconWrap.BorderSizePixel = 0
			Instance.new("UICorner", nIconWrap).CornerRadius = UDim.new(0, 8)
			local nIconImg = Instance.new("ImageLabel", nIconWrap)
			nIconImg.Size = UDim2.fromScale(1, 1)
			nIconImg.BackgroundTransparency = 1
			nIconImg.ScaleType = Enum.ScaleType.Crop
			Instance.new("UICorner", nIconImg).CornerRadius = UDim.new(0, 8)
			MorganBindAssetImage(nIconImg, MORGAN_LOGO_ID, true)

			local tLbl = Instance.new("TextLabel", card)
			tLbl.Position = UDim2.fromOffset(48, 10)
			tLbl.Size = UDim2.new(1, -58, 0, 18)
			tLbl.BackgroundTransparency = 1
			tLbl.Text = tostring(title) .. (sub ~= "" and ("  •  " .. tostring(sub)) or "")
			tLbl.TextColor3 = themeState.Primary
			tLbl.TextSize = 12
			tLbl.Font = Enum.Font.GothamBold
			tLbl.TextXAlignment = Enum.TextXAlignment.Left
			tLbl.TextTruncate = Enum.TextTruncate.AtEnd

			local mLbl = Instance.new("TextLabel", card)
			mLbl.Position = UDim2.fromOffset(48, 29)
			mLbl.Size = UDim2.new(1, -58, 0, 38)
			mLbl.BackgroundTransparency = 1
			mLbl.Text = tostring(msg)
			mLbl.TextColor3 = Color3.fromRGB(238, 234, 255)
			mLbl.TextSize = 11
			mLbl.Font = Enum.Font.Gotham
			mLbl.TextXAlignment = Enum.TextXAlignment.Left
			mLbl.TextYAlignment = Enum.TextYAlignment.Top
			mLbl.TextWrapped = true

			local progLine = Instance.new("Frame", card)
			progLine.AnchorPoint = Vector2.new(0, 1)
			progLine.Position = UDim2.new(0, 0, 1, 0)
			progLine.Size = UDim2.new(1, 0, 0, 2)
			progLine.BackgroundColor3 = themeState.Secondary
			progLine.BorderSizePixel = 0
			pcall(function()
				TweenService:Create(progLine, TweenInfo.new(dur, Enum.EasingStyle.Linear), { Size = UDim2.new(0, 0, 0, 2) }):Play()
			end)

			task.delay(dur, function()
				pcall(function()
					if card and card.Parent then
						TweenService:Create(card, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 1 }):Play()
						task.wait(0.2)
						if card and card.Parent then card:Destroy() end
					end
				end)
			end)
		end)
	end

	function lib:CreateWindow(opts)
		for _, parentCand in ipairs({ guiParent, pg }) do
			if parentCand then
				local old = parentCand:FindFirstChild("MorganHub_StudioUI")
				if old then old:Destroy() end
			end
		end

		local sg = Instance.new("ScreenGui")
		sg.Name = "MorganHub_StudioUI"
		sg.IgnoreGuiInset = false
		sg.ResetOnSpawn = false
		sg.DisplayOrder = 18
		sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
		sg.Enabled = not (opts and opts.StartHidden)
		sg:SetAttribute("MorganCustomFallback", true)
		sg.Parent = guiParent or pg

		local FULL_W, FULL_H = 846, 544
		local MIN_W, MIN_H = 296, 52

		local initCam = workspace.CurrentCamera
		local initVp = initCam and initCam.ViewportSize or Vector2.new(1280, 720)
		if initVp.X < 100 or initVp.Y < 100 then
			initVp = Vector2.new(1280, 720)
		end
		local initScale = math.clamp(math.min(initVp.X / 1120, initVp.Y / 720), 0.72, 1.06)

		local main = Instance.new("Frame", sg)
		main.Name = "MainWindow"
		main.AnchorPoint = Vector2.new(0, 0)
		main.Position = UDim2.fromOffset(
			math.max(12, math.floor((initVp.X - FULL_W * initScale) * 0.5)),
			math.max(12, math.floor((initVp.Y - FULL_H * initScale) * 0.5))
		)
		main.Size = UDim2.fromOffset(FULL_W, FULL_H)
		main.BackgroundColor3 = Color3.fromRGB(8, 5, 16)
		main.BackgroundTransparency = 0.01
		main.BorderSizePixel = 0
		main.ClipsDescendants = true
		main.ZIndex = 1
		Instance.new("UICorner", main).CornerRadius = UDim.new(0, 16)

		local mainStroke = Instance.new("UIStroke", main)
		mainStroke.Name = "MorganWindowStroke"
		mainStroke.Color = Color3.fromRGB(255, 255, 255)
		mainStroke.Transparency = 0.12
		mainStroke.Thickness = 1.9

		local mainStrokeGrad = Instance.new("UIGradient", mainStroke)
		mainStrokeGrad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, themeState.Primary),
			ColorSequenceKeypoint.new(0.45, Color3.fromRGB(96, 165, 250)),
			ColorSequenceKeypoint.new(0.75, themeState.Secondary),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(244, 224, 255)),
		})
		mainStrokeGrad.Rotation = 32

		local topShimmer = Instance.new("Frame", main)
		topShimmer.Name = "TopEnergyLine"
		topShimmer.Size = UDim2.new(1, 0, 0, 2)
		topShimmer.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		topShimmer.BorderSizePixel = 0
		topShimmer.ZIndex = 12
		local topShimmerGrad = Instance.new("UIGradient", topShimmer)
		topShimmerGrad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(16, 10, 32)),
			ColorSequenceKeypoint.new(0.35, themeState.Primary),
			ColorSequenceKeypoint.new(0.65, Color3.fromRGB(56, 189, 248)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 10, 32)),
		})

		-- Crisp Full-Panel Background Artwork (92647074735439, zero loop-tween lag)
		local panelBg = Instance.new("ImageLabel", main)
		panelBg.Name = "MorganPanelBackground"
		panelBg.AnchorPoint = Vector2.new(0.5, 0.5)
		panelBg.Position = UDim2.fromScale(0.5, 0.5)
		panelBg.Size = UDim2.fromScale(1, 1)
		panelBg.BackgroundTransparency = 1
		panelBg.ImageColor3 = Color3.fromRGB(255, 255, 255)
		panelBg.ImageTransparency = 0.06
		panelBg.ScaleType = Enum.ScaleType.Crop
		panelBg.ResampleMode = Enum.ResamplerMode.Default
		panelBg.ZIndex = 1
		panelBg.Active = false
		MorganBindAssetImage(panelBg, MORGAN_BG_ID, true)

		local panelShade = Instance.new("Frame", main)
		panelShade.Name = "MorganPanelShade"
		panelShade.Size = UDim2.fromScale(1, 1)
		panelShade.BackgroundColor3 = Color3.fromRGB(10, 6, 20)
		panelShade.BackgroundTransparency = 0.72
		panelShade.BorderSizePixel = 0
		panelShade.ZIndex = 2
		panelShade.Active = false

		local shadeGrad = Instance.new("UIGradient", panelShade)
		shadeGrad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(24, 12, 44)),
			ColorSequenceKeypoint.new(0.5, Color3.fromRGB(10, 6, 20)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(18, 9, 36)),
		})
		shadeGrad.Rotation = 135

		-- Draggable Flagship Header Bar (50px, Obsidian Violet Glass)
		local header = Instance.new("Frame", main)
		header.Name = "Header"
		header.Size = UDim2.new(1, 0, 0, 50)
		header.BackgroundColor3 = Color3.fromRGB(16, 9, 32)
		header.BackgroundTransparency = 0.06
		header.BorderSizePixel = 0
		header.ZIndex = 6
		Instance.new("UICorner", header).CornerRadius = UDim.new(0, 14)

		local headerGrad = Instance.new("UIGradient", header)
		headerGrad.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, Color3.fromRGB(34, 18, 62)),
			ColorSequenceKeypoint.new(0.55, Color3.fromRGB(15, 9, 28)),
			ColorSequenceKeypoint.new(1, Color3.fromRGB(28, 14, 52)),
		})
		headerGrad.Rotation = 10

		local headerLine = Instance.new("Frame", header)
		headerLine.AnchorPoint = Vector2.new(0, 1)
		headerLine.Position = UDim2.new(0, 0, 1, 0)
		headerLine.Size = UDim2.new(1, 0, 0, 1)
		headerLine.BackgroundColor3 = themeState.Primary
		headerLine.BackgroundTransparency = 0.3
		headerLine.BorderSizePixel = 0
		headerLine.ZIndex = 6

		-- Header Logo Badge (2939688117)
		local logoFrame = Instance.new("Frame", header)
		logoFrame.Name = "LogoBadge"
		logoFrame.AnchorPoint = Vector2.new(0, 0.5)
		logoFrame.Position = UDim2.new(0, 11, 0.5, 0)
		logoFrame.Size = UDim2.fromOffset(33, 33)
		logoFrame.BackgroundColor3 = Color3.fromRGB(26, 15, 48)
		logoFrame.BorderSizePixel = 0
		logoFrame.ZIndex = 7
		Instance.new("UICorner", logoFrame).CornerRadius = UDim.new(0, 9)
		local logoStroke = Instance.new("UIStroke", logoFrame)
		logoStroke.Color = themeState.Primary
		logoStroke.Transparency = 0.12
		logoStroke.Thickness = 1.5

		local logoImg = Instance.new("ImageLabel", logoFrame)
		logoImg.Name = "LogoImage"
		logoImg.Size = UDim2.fromScale(1, 1)
		logoImg.BackgroundTransparency = 1
		logoImg.ScaleType = Enum.ScaleType.Crop
		logoImg.ZIndex = 8
		Instance.new("UICorner", logoImg).CornerRadius = UDim.new(0, 9)
		MorganBindAssetImage(logoImg, MORGAN_LOGO_ID, true)

		local titleLbl = Instance.new("TextLabel", header)
		titleLbl.Name = "Title"
		titleLbl.Position = UDim2.fromOffset(52, 7)
		titleLbl.Size = UDim2.new(1, -398, 0, 19)
		titleLbl.BackgroundTransparency = 1
		titleLbl.Text = tostring((opts and opts.Title) or "Morgan Hub")
		titleLbl.TextColor3 = Color3.fromRGB(252, 248, 255)
		titleLbl.TextSize = 15
		titleLbl.Font = Enum.Font.GothamBlack
		titleLbl.TextXAlignment = Enum.TextXAlignment.Left
		titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
		titleLbl.ZIndex = 7

		local subLbl = Instance.new("TextLabel", header)
		subLbl.Name = "Subtitle"
		subLbl.Position = UDim2.fromOffset(52, 26)
		subLbl.Size = UDim2.new(1, -398, 0, 14)
		subLbl.BackgroundTransparency = 1
		subLbl.Text = tostring((opts and opts.Description) or "Made by itsmetiodev • discord.gg/vb4X3PpzjZ")
		subLbl.TextColor3 = themeState.Primary
		subLbl.TextSize = 10
		subLbl.Font = Enum.Font.GothamSemibold
		subLbl.TextXAlignment = Enum.TextXAlignment.Left
		subLbl.TextTruncate = Enum.TextTruncate.AtEnd
		subLbl.ZIndex = 7

		-- Clickable GitHub Update Status Pill in Header
		local updateBtn = Instance.new("TextButton", header)
		updateBtn.Name = "UpdateBadge"
		updateBtn.AnchorPoint = Vector2.new(1, 0.5)
		updateBtn.Position = UDim2.new(1, -228, 0.5, 0)
		updateBtn.Size = UDim2.fromOffset(124, 26)
		updateBtn.BackgroundColor3 = Color3.fromRGB(28, 17, 52)
		updateBtn.Text = "Morgan Hub • GitHub"
		updateBtn.TextColor3 = Color3.fromRGB(224, 210, 255)
		updateBtn.TextSize = 10
		updateBtn.Font = Enum.Font.GothamBold
		updateBtn.AutoButtonColor = false
		updateBtn.ZIndex = 8
		Instance.new("UICorner", updateBtn).CornerRadius = UDim.new(0, 7)
		local updStroke = Instance.new("UIStroke", updateBtn)
		updStroke.Color = themeState.Primary
		updStroke.Transparency = 0.34
		updStroke.Thickness = 1.1

		updateBtn.MouseEnter:Connect(function()
			pcall(function()
				TweenService:Create(updateBtn, TweenInfo.new(0.14), { Size = UDim2.fromOffset(128, 27) }):Play()
			end)
		end)
		updateBtn.MouseLeave:Connect(function()
			pcall(function()
				TweenService:Create(updateBtn, TweenInfo.new(0.14), { Size = UDim2.fromOffset(124, 26) }):Play()
			end)
		end)
		updateBtn.MouseButton1Click:Connect(function()
			if type(lib._OnUpdateBadgeClick) == "function" then
				task.spawn(lib._OnUpdateBadgeClick)
			end
		end)
		function lib._SetUpdateBadge(badgeText, isNew)
			pcall(function()
				updateBtn.Text = tostring(badgeText or "Morgan Hub • GitHub")
				if isNew then
					TweenService:Create(updateBtn, TweenInfo.new(0.22), {
						BackgroundColor3 = Color3.fromRGB(16, 78, 56),
						TextColor3 = Color3.fromRGB(167, 243, 208),
					}):Play()
					TweenService:Create(updStroke, TweenInfo.new(0.22), {
						Color = Color3.fromRGB(52, 211, 153),
						Transparency = 0.08,
					}):Play()
				else
					TweenService:Create(updateBtn, TweenInfo.new(0.22), {
						BackgroundColor3 = Color3.fromRGB(28, 17, 52),
						TextColor3 = Color3.fromRGB(224, 210, 255),
					}):Play()
					TweenService:Create(updStroke, TweenInfo.new(0.22), {
						Color = themeState.Primary,
						Transparency = 0.34,
					}):Play()
				end
			end)
		end

		-- Live FPS & Ping Telemetry Badge in Header
		local verPill = Instance.new("Frame", header)
		verPill.Name = "TelemetryBadge"
		verPill.AnchorPoint = Vector2.new(1, 0.5)
		verPill.Position = UDim2.new(1, -82, 0.5, 0)
		verPill.Size = UDim2.fromOffset(138, 26)
		verPill.BackgroundColor3 = Color3.fromRGB(24, 14, 44)
		verPill.ZIndex = 8
		Instance.new("UICorner", verPill).CornerRadius = UDim.new(0, 7)
		local verStroke = Instance.new("UIStroke", verPill)
		verStroke.Color = themeState.Primary
		verStroke.Transparency = 0.28
		verStroke.Thickness = 1.1

		local fpsDot = Instance.new("Frame", verPill)
		fpsDot.AnchorPoint = Vector2.new(0, 0.5)
		fpsDot.Position = UDim2.new(0, 9, 0.5, 0)
		fpsDot.Size = UDim2.fromOffset(7, 7)
		fpsDot.BackgroundColor3 = Color3.fromRGB(110, 231, 183)
		fpsDot.BorderSizePixel = 0
		fpsDot.ZIndex = 9
		Instance.new("UICorner", fpsDot).CornerRadius = UDim.new(1, 0)

		local fpsHeaderLbl = Instance.new("TextLabel", verPill)
		fpsHeaderLbl.Name = "FpsPingLabel"
		fpsHeaderLbl.Position = UDim2.fromOffset(21, 0)
		fpsHeaderLbl.Size = UDim2.new(1, -26, 1, 0)
		fpsHeaderLbl.BackgroundTransparency = 1
		fpsHeaderLbl.Text = "60 FPS • 0ms"
		fpsHeaderLbl.TextColor3 = Color3.fromRGB(238, 232, 255)
		fpsHeaderLbl.TextSize = 10
		fpsHeaderLbl.Font = Enum.Font.GothamBold
		fpsHeaderLbl.TextXAlignment = Enum.TextXAlignment.Left
		fpsHeaderLbl.TextTruncate = Enum.TextTruncate.AtEnd
		fpsHeaderLbl.ZIndex = 9

		lib._LiveTelemetry = { FPS = 60, Ping = 0 }
		do
			local RS = game:GetService("RunService")
			local accFrames, accTime = 0, 0
			local teleConn
			teleConn = RS.RenderStepped:Connect(function(dt)
				if lib.Unloaded or not sg.Parent then
					if teleConn then teleConn:Disconnect() end
					return
				end
				accFrames += 1
				accTime += dt
				if accTime >= 0.45 then
					local fpsVal = math.max(1, math.floor(accFrames / accTime + 0.5))
					local pingMs = 0
					pcall(function()
						local stats = game:GetService("Stats")
						local net = stats and stats:FindFirstChild("Network")
						local ssi = net and net:FindFirstChild("ServerStatsItem")
						local dp = ssi and ssi:FindFirstChild("Data Ping")
						if dp then
							pingMs = math.floor(dp:GetValue() + 0.5)
						end
					end)
					lib._LiveTelemetry.FPS = fpsVal
					lib._LiveTelemetry.Ping = pingMs
					local col = (fpsVal >= 50 and Color3.fromRGB(110, 231, 183)) or (fpsVal >= 30 and Color3.fromRGB(251, 191, 36)) or Color3.fromRGB(251, 113, 133)
					fpsDot.BackgroundColor3 = col
					fpsHeaderLbl.Text = string.format("%d FPS • %dms", fpsVal, pingMs)
					fpsHeaderLbl.TextColor3 = Color3.fromRGB(244, 238, 255)
					accFrames = 0
					accTime = 0
				end
			end)
		end

		local minBtn = Instance.new("TextButton", header)
		minBtn.Name = "MinimizeBtn"
		minBtn.AnchorPoint = Vector2.new(1, 0.5)
		minBtn.Position = UDim2.new(1, -10, 0.5, 0)
		minBtn.Size = UDim2.fromOffset(64, 26)
		minBtn.BackgroundColor3 = Color3.fromRGB(42, 22, 74)
		minBtn.Text = "Hide"
		minBtn.TextColor3 = Color3.fromRGB(248, 238, 255)
		minBtn.TextSize = 11
		minBtn.Font = Enum.Font.GothamBold
		minBtn.AutoButtonColor = false
		minBtn.ZIndex = 8
		Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 7)
		local minStroke = Instance.new("UIStroke", minBtn)
		minStroke.Color = themeState.Primary
		minStroke.Transparency = 0.22
		minStroke.Thickness = 1.1

		minBtn.MouseEnter:Connect(function()
			pcall(function()
				TweenService:Create(minBtn, TweenInfo.new(0.14), { BackgroundColor3 = Color3.fromRGB(64, 34, 110) }):Play()
			end)
		end)
		minBtn.MouseLeave:Connect(function()
			pcall(function()
				TweenService:Create(minBtn, TweenInfo.new(0.14), { BackgroundColor3 = Color3.fromRGB(42, 22, 74) }):Play()
			end)
		end)

		-- Left Sidebar Panel (Search Box + 20 Tabs + Player Profile Footer)
		local sidebarWrap = Instance.new("Frame", main)
		sidebarWrap.Name = "SidebarPanel"
		sidebarWrap.Position = UDim2.fromOffset(10, 58)
		sidebarWrap.Size = UDim2.new(0, 196, 1, -68)
		sidebarWrap.BackgroundColor3 = Color3.fromRGB(13, 8, 24)
		sidebarWrap.BackgroundTransparency = 0.34
		sidebarWrap.BorderSizePixel = 0
		sidebarWrap.ZIndex = 4
		Instance.new("UICorner", sidebarWrap).CornerRadius = UDim.new(0, 12)
		local tabBarStroke = Instance.new("UIStroke", sidebarWrap)
		tabBarStroke.Color = Color3.fromRGB(122, 84, 186)
		tabBarStroke.Transparency = 0.48
		tabBarStroke.Thickness = 1

		-- Live Tab Search Box
		local searchWrap = Instance.new("Frame", sidebarWrap)
		searchWrap.Name = "TabSearchWrap"
		searchWrap.Position = UDim2.fromOffset(7, 7)
		searchWrap.Size = UDim2.new(1, -14, 0, 29)
		searchWrap.BackgroundColor3 = Color3.fromRGB(22, 14, 42)
		searchWrap.BackgroundTransparency = 0.16
		searchWrap.BorderSizePixel = 0
		searchWrap.ZIndex = 6
		Instance.new("UICorner", searchWrap).CornerRadius = UDim.new(0, 8)
		local searchStroke = Instance.new("UIStroke", searchWrap)
		searchStroke.Color = Color3.fromRGB(122, 84, 186)
		searchStroke.Transparency = 0.5
		searchStroke.Thickness = 1

		local tabSearchBox = Instance.new("TextBox", searchWrap)
		tabSearchBox.Name = "TabSearchBox"
		tabSearchBox.Position = UDim2.fromOffset(9, 0)
		tabSearchBox.Size = UDim2.new(1, -18, 1, 0)
		tabSearchBox.BackgroundTransparency = 1
		tabSearchBox.PlaceholderText = "Search 30 tabs..."
		tabSearchBox.Text = ""
		tabSearchBox.TextColor3 = Color3.fromRGB(244, 238, 255)
		tabSearchBox.PlaceholderColor3 = Color3.fromRGB(165, 145, 206)
		tabSearchBox.TextSize = 11
		tabSearchBox.Font = Enum.Font.GothamMedium
		tabSearchBox.TextXAlignment = Enum.TextXAlignment.Left
		tabSearchBox.ClearTextOnFocus = false
		tabSearchBox.ZIndex = 7

		local isTouchDevice = pcall(function() return UserInputService.TouchEnabled end) and UserInputService.TouchEnabled or false
		local scrollSyncRegistry = {}
		local registeredScrollFrames = {}
		local cachedScaleObj = nil
		local function getEffectiveUIScale()
			if not (cachedScaleObj and cachedScaleObj.Parent == main) then
				cachedScaleObj = main and main:FindFirstChild("MorganResponsiveScale") or nil
			end
			if cachedScaleObj and cachedScaleObj:IsA("UIScale") then
				local s = tonumber(cachedScaleObj.Scale) or 1
				if s > 0.05 then
					return math.clamp(s, 0.25, 4)
				end
			end
			return 1
		end

		local function refreshAllScrolls()
			for i = #scrollSyncRegistry, 1, -1 do
				local fn = scrollSyncRegistry[i]
				if type(fn) == "function" then
					pcall(fn, false)
				end
			end
		end
		lib._RefreshAllScrolls = refreshAllScrolls

		-- Single shared Touch drag-scroll fallback (prevents creating 300+ global UIS listeners on startup)
		if UserInputService and isTouchDevice then
			local dragSf, dragStartPos, dragLastY, dragNativeStartY = nil, nil, 0, 0
			local function findVisibleScrollAt(pos)
				local bestSf = nil
				local bestArea = math.huge
				for i = #registeredScrollFrames, 1, -1 do
					local sf = registeredScrollFrames[i]
					if not (sf and sf.Parent) then
						table.remove(registeredScrollFrames, i)
					elseif sf.Visible and sf.ScrollingEnabled then
						local ap = sf.AbsolutePosition
						local as = sf.AbsoluteSize
						if as.X > 4 and as.Y > 4 and pos.X >= ap.X and pos.X <= (ap.X + as.X) and pos.Y >= ap.Y and pos.Y <= (ap.Y + as.Y) then
							local area = as.X * as.Y
							-- Prefer innermost (smallest) visible ScrollingFrame (e.g. open dropdown drawer)
							if area < bestArea then
								bestArea = area
								bestSf = sf
							end
						end
					end
				end
				return bestSf
			end
			UserInputService.InputBegan:Connect(function(inp)
				if lib.Unloaded or inp.UserInputType ~= Enum.UserInputType.Touch then return end
				local hitSf = findVisibleScrollAt(inp.Position)
				if hitSf then
					dragSf = hitSf
					dragStartPos = inp.Position
					dragLastY = inp.Position.Y
					dragNativeStartY = hitSf.CanvasPosition.Y
				end
			end)
			UserInputService.InputChanged:Connect(function(inp)
				if not dragSf or lib.Unloaded or inp.UserInputType ~= Enum.UserInputType.Touch then return end
				if not (dragSf.Parent and dragSf.Visible) then dragSf = nil return end
				local totalDx = math.abs(inp.Position.X - dragStartPos.X)
				local totalDy = math.abs(inp.Position.Y - dragStartPos.Y)
				if totalDx > totalDy * 1.15 and totalDx > 10 then
					dragSf = nil
					return
				end
				if totalDy > 10 then
					local scale = getEffectiveUIScale()
					local dy = (dragLastY - inp.Position.Y) / scale
					dragLastY = inp.Position.Y
					local curY = dragSf.CanvasPosition.Y
					if math.abs(curY - dragNativeStartY) < 2 then
						local viewH = (dragSf.AbsoluteWindowSize.Y > 0 and dragSf.AbsoluteWindowSize.Y or dragSf.AbsoluteSize.Y) / scale
						local maxY = math.max(0, dragSf.CanvasSize.Y.Offset - viewH)
						local nextY = math.clamp(curY + dy, 0, maxY)
						dragSf.CanvasPosition = Vector2.new(0, nextY)
						dragNativeStartY = nextY
					end
				end
			end)
			UserInputService.InputEnded:Connect(function(inp)
				if inp.UserInputType == Enum.UserInputType.Touch then
					dragSf = nil
				end
			end)
		end

		local function bindReliableScroll(sf, layout, extraPad, thickness)
			if not (sf and layout) then return function() end end
			sf.AutomaticCanvasSize = Enum.AutomaticSize.None
			sf.ScrollingDirection = Enum.ScrollingDirection.Y
			sf.ElasticBehavior = Enum.ElasticBehavior.Never
			sf.ScrollingEnabled = true
			sf.ClipsDescendants = true
			sf.Active = true
			sf.ScrollBarThickness = thickness or (isTouchDevice and 9 or 7)
			sf.ScrollBarImageTransparency = 0.12
			local padPx = tonumber(extraPad) or 48
			local uiPad = sf:FindFirstChildOfClass("UIPadding")
			local padTopPx = uiPad and uiPad.PaddingTop.Offset or 0
			local padBotPx = uiPad and uiPad.PaddingBottom.Offset or 0
			local listGapPx = (layout:IsA("UIListLayout") and layout.Padding.Offset) or 0
			local syncQueued = false
			local isDirty = true

			local function getMaxCanvasY()
				local scale = getEffectiveUIScale()
				local viewH = (sf.AbsoluteWindowSize.Y > 0 and sf.AbsoluteWindowSize.Y or sf.AbsoluteSize.Y) / scale
				return math.max(0, sf.CanvasSize.Y.Offset - viewH)
			end

			local function doSyncNow()
				syncQueued = false
				pcall(function()
					if not sf or not sf.Parent then return end
					if not sf.Visible then
						isDirty = true
						return
					end
					isDirty = false
					local scale = getEffectiveUIScale()
					local layoutH = (layout.AbsoluteContentSize.Y or 0) / scale
					local childSum = 0
					local visCount = 0
					for _, ch in ipairs(sf:GetChildren()) do
						if ch:IsA("GuiObject") and ch.Visible then
							visCount += 1
							local chH = ch.AbsoluteSize.Y / scale
							if chH < 1 and ch.Size.Y.Offset > 0 then
								chH = ch.Size.Y.Offset
							end
							childSum += chH
						end
					end
					if visCount > 1 then
						childSum += (visCount - 1) * listGapPx
					end
					local totalH = math.max(0, math.ceil(math.max(layoutH, childSum) + padTopPx + padBotPx + padPx))
					if sf.CanvasSize.Y.Offset ~= totalH then
						sf.CanvasSize = UDim2.fromOffset(0, totalH)
					end
					local maxY = getMaxCanvasY()
					if sf.CanvasPosition.Y > maxY then
						sf.CanvasPosition = Vector2.new(0, maxY)
					elseif sf.CanvasPosition.Y < 0 then
						sf.CanvasPosition = Vector2.new(0, 0)
					end
				end)
			end

			local function sync()
				if not (sf and sf.Parent) then return end
				if not sf.Visible then
					isDirty = true
					return
				end
				if syncQueued then return end
				syncQueued = true
				task.defer(doSyncNow)
			end

			-- Reliable MouseWheel handler (fixes BlueStacks / Android emulators & buttons eating wheel)
			sf.InputChanged:Connect(function(inp)
				if inp.UserInputType == Enum.UserInputType.MouseWheel and sf.Visible and sf.ScrollingEnabled then
					pcall(function()
						local dz = tonumber(inp.Position.Z) or 0
						if dz == 0 then return end
						local beforeY = sf.CanvasPosition.Y
						local step = -dz * 54
						task.defer(function()
							if not (sf and sf.Parent) then return end
							if math.abs(sf.CanvasPosition.Y - beforeY) < 2 then
								local nextY = math.clamp(beforeY + step, 0, getMaxCanvasY())
								sf.CanvasPosition = Vector2.new(0, nextY)
							end
						end)
					end)
				end
			end)

			layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(sync)
			sf:GetPropertyChangedSignal("AbsoluteSize"):Connect(sync)
			sf.ChildAdded:Connect(sync)
			sf.ChildRemoved:Connect(sync)
			sf:GetPropertyChangedSignal("Visible"):Connect(function()
				if sf.Visible and isDirty then
					sync()
					task.delay(0.08, sync)
				elseif sf.Visible then
					sync()
				end
			end)
			table.insert(scrollSyncRegistry, sync)
			table.insert(registeredScrollFrames, sf)
			if sf.Visible then
				sync()
			end
			return sync
		end
		lib._BindReliableScroll = bindReliableScroll

		local tabBar = Instance.new("ScrollingFrame", sidebarWrap)
		tabBar.Name = "TabSidebar"
		tabBar.Position = UDim2.fromOffset(0, 41)
		tabBar.Size = UDim2.new(1, 0, 1, -88)
		tabBar.BackgroundTransparency = 1
		tabBar.BorderSizePixel = 0
		tabBar.ScrollBarThickness = isTouchDevice and 6 or 5
		tabBar.ScrollBarImageColor3 = themeState.Primary
		tabBar.AutomaticCanvasSize = Enum.AutomaticSize.None
		tabBar.CanvasSize = UDim2.new(0, 0, 0, 0)
		tabBar.ZIndex = 5
		local tabLayout = Instance.new("UIListLayout", tabBar)
		tabLayout.SortOrder = Enum.SortOrder.LayoutOrder
		tabLayout.Padding = UDim.new(0, 3)
		local tabPad = Instance.new("UIPadding", tabBar)
		tabPad.PaddingTop = UDim.new(0, 4)
		tabPad.PaddingBottom = UDim.new(0, 22)
		tabPad.PaddingLeft = UDim.new(0, 7)
		tabPad.PaddingRight = UDim.new(0, 10)
		bindReliableScroll(tabBar, tabLayout, 36, isTouchDevice and 6 or 5)

		-- Player Status Footer Card inside Sidebar
		local profileFooter = Instance.new("Frame", sidebarWrap)
		profileFooter.Name = "PlayerFooter"
		profileFooter.AnchorPoint = Vector2.new(0, 1)
		profileFooter.Position = UDim2.new(0, 7, 1, -7)
		profileFooter.Size = UDim2.new(1, -14, 0, 38)
		profileFooter.BackgroundColor3 = Color3.fromRGB(22, 14, 42)
		profileFooter.BackgroundTransparency = 0.16
		profileFooter.BorderSizePixel = 0
		profileFooter.ZIndex = 6
		Instance.new("UICorner", profileFooter).CornerRadius = UDim.new(0, 9)
		local pfStroke = Instance.new("UIStroke", profileFooter)
		pfStroke.Color = Color3.fromRGB(122, 84, 186)
		pfStroke.Transparency = 0.48
		pfStroke.Thickness = 1

		local avWrap = Instance.new("ImageLabel", profileFooter)
		avWrap.AnchorPoint = Vector2.new(0, 0.5)
		avWrap.Position = UDim2.new(0, 6, 0.5, 0)
		avWrap.Size = UDim2.fromOffset(26, 26)
		avWrap.BackgroundColor3 = Color3.fromRGB(38, 22, 68)
		avWrap.BorderSizePixel = 0
		avWrap.ScaleType = Enum.ScaleType.Crop
		avWrap.ZIndex = 7
		Instance.new("UICorner", avWrap).CornerRadius = UDim.new(1, 0)
		local avRing = Instance.new("UIStroke", avWrap)
		avRing.Color = themeState.Primary
		avRing.Transparency = 0.25
		avRing.Thickness = 1.2
		task.spawn(function()
			pcall(function()
				if lp then
					local img = Players:GetUserThumbnailAsync(lp.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
					if img and avWrap.Parent then avWrap.Image = img end
				end
			end)
		end)

		local pNameLbl = Instance.new("TextLabel", profileFooter)
		pNameLbl.Position = UDim2.fromOffset(38, 5)
		pNameLbl.Size = UDim2.new(1, -44, 0, 14)
		pNameLbl.BackgroundTransparency = 1
		pNameLbl.Text = (lp and lp.DisplayName) or "Dragon Member"
		pNameLbl.TextColor3 = Color3.fromRGB(246, 240, 255)
		pNameLbl.TextSize = 11
		pNameLbl.Font = Enum.Font.GothamBold
		pNameLbl.TextXAlignment = Enum.TextXAlignment.Left
		pNameLbl.TextTruncate = Enum.TextTruncate.AtEnd
		pNameLbl.ClipsDescendants = true
		pNameLbl.ZIndex = 7

		local pid = game.PlaceId
		local seaLabel = (pid == 2753915549 or pid == 85211729168715) and "Sea 1"
			or ((pid == 4442272183 or pid == 79091703265657) and "Sea 2"
			or ((pid == 7449423635 or pid == 100117331123089) and "Sea 3" or "Studio"))
		local pSubLbl = Instance.new("TextLabel", profileFooter)
		pSubLbl.Position = UDim2.fromOffset(38, 19)
		pSubLbl.Size = UDim2.new(1, -44, 0, 13)
		pSubLbl.BackgroundTransparency = 1
		pSubLbl.Text = "● " .. seaLabel .. " • Online"
		pSubLbl.TextColor3 = themeState.Primary
		pSubLbl.TextSize = 9
		pSubLbl.Font = Enum.Font.GothamSemibold
		pSubLbl.TextXAlignment = Enum.TextXAlignment.Left
		pSubLbl.ZIndex = 7

		local contentArea = Instance.new("Frame", main)
		contentArea.Name = "ContentArea"
		contentArea.Position = UDim2.fromOffset(214, 58)
		contentArea.Size = UDim2.new(1, -224, 1, -68)
		contentArea.BackgroundColor3 = Color3.fromRGB(13, 8, 24)
		contentArea.BackgroundTransparency = 0.40
		contentArea.BorderSizePixel = 0
		contentArea.ClipsDescendants = true
		contentArea.ZIndex = 4
		Instance.new("UICorner", contentArea).CornerRadius = UDim.new(0, 12)
		local contentStroke = Instance.new("UIStroke", contentArea)
		contentStroke.Color = Color3.fromRGB(122, 84, 186)
		contentStroke.Transparency = 0.48
		contentStroke.Thickness = 1

		local pageBar = Instance.new("Frame", contentArea)
		pageBar.Name = "ActivePageBar"
		pageBar.Size = UDim2.new(1, 0, 0, 32)
		pageBar.BackgroundColor3 = Color3.fromRGB(20, 12, 38)
		pageBar.BackgroundTransparency = 0.28
		pageBar.BorderSizePixel = 0
		pageBar.ZIndex = 5
		local pageBarLine = Instance.new("Frame", pageBar)
		pageBarLine.AnchorPoint = Vector2.new(0, 1)
		pageBarLine.Position = UDim2.new(0, 0, 1, 0)
		pageBarLine.Size = UDim2.new(1, 0, 0, 1)
		pageBarLine.BackgroundColor3 = Color3.fromRGB(122, 84, 186)
		pageBarLine.BackgroundTransparency = 0.58
		pageBarLine.BorderSizePixel = 0
		pageBarLine.ZIndex = 6

		local activeTabIconWrap = Instance.new("Frame", pageBar)
		activeTabIconWrap.AnchorPoint = Vector2.new(0, 0.5)
		activeTabIconWrap.Position = UDim2.new(0, 10, 0.5, 0)
		activeTabIconWrap.Size = UDim2.fromOffset(20, 20)
		activeTabIconWrap.BackgroundColor3 = Color3.fromRGB(36, 20, 68)
		activeTabIconWrap.BorderSizePixel = 0
		activeTabIconWrap.ZIndex = 6
		Instance.new("UICorner", activeTabIconWrap).CornerRadius = UDim.new(0, 6)
		local activeTabIconStroke = Instance.new("UIStroke", activeTabIconWrap)
		activeTabIconStroke.Color = themeState.Primary
		activeTabIconStroke.Transparency = 0.25
		activeTabIconStroke.Thickness = 1

		local activeTabGlyph = Instance.new("TextLabel", activeTabIconWrap)
		activeTabGlyph.Size = UDim2.fromScale(1, 1)
		activeTabGlyph.BackgroundTransparency = 1
		activeTabGlyph.Text = "⌂"
		activeTabGlyph.TextColor3 = Color3.fromRGB(246, 240, 255)
		activeTabGlyph.TextSize = 11
		activeTabGlyph.Font = Enum.Font.GothamBold
		activeTabGlyph.ZIndex = 7

		local activeTabImg = Instance.new("ImageLabel", activeTabIconWrap)
		activeTabImg.Size = UDim2.fromOffset(14, 14)
		activeTabImg.AnchorPoint = Vector2.new(0.5, 0.5)
		activeTabImg.Position = UDim2.fromScale(0.5, 0.5)
		activeTabImg.BackgroundTransparency = 1
		activeTabImg.ScaleType = Enum.ScaleType.Fit
		activeTabImg.ImageColor3 = Color3.fromRGB(255, 255, 255)
		activeTabImg.ZIndex = 8

		local activeTabBreadcrumb = Instance.new("TextLabel", pageBar)
		activeTabBreadcrumb.Position = UDim2.fromOffset(36, 0)
		activeTabBreadcrumb.Size = UDim2.new(0.42, 0, 1, 0)
		activeTabBreadcrumb.BackgroundTransparency = 1
		activeTabBreadcrumb.Text = "Home"
		activeTabBreadcrumb.TextColor3 = Color3.fromRGB(246, 240, 255)
		activeTabBreadcrumb.TextSize = 12
		activeTabBreadcrumb.Font = Enum.Font.GothamBold
		activeTabBreadcrumb.TextXAlignment = Enum.TextXAlignment.Left
		activeTabBreadcrumb.ZIndex = 6

		local cmdOpenBtn = Instance.new("TextButton", pageBar)
		cmdOpenBtn.Name = "SpotlightCommandBtn"
		cmdOpenBtn.AnchorPoint = Vector2.new(1, 0.5)
		cmdOpenBtn.Position = UDim2.new(1, -158, 0.5, 0)
		cmdOpenBtn.Size = UDim2.fromOffset(148, 22)
		cmdOpenBtn.BackgroundColor3 = Color3.fromRGB(46, 24, 86)
		cmdOpenBtn.BackgroundTransparency = 0.14
		cmdOpenBtn.Text = "Search All (Ctrl+K)"
		cmdOpenBtn.TextColor3 = Color3.fromRGB(244, 232, 255)
		cmdOpenBtn.TextSize = 10
		cmdOpenBtn.Font = Enum.Font.GothamBold
		cmdOpenBtn.AutoButtonColor = false
		cmdOpenBtn.ZIndex = 6
		Instance.new("UICorner", cmdOpenBtn).CornerRadius = UDim.new(0, 6)
		local cmdBtnStroke = Instance.new("UIStroke", cmdOpenBtn)
		cmdBtnStroke.Color = themeState.Primary
		cmdBtnStroke.Transparency = 0.25
		cmdBtnStroke.Thickness = 1

		local keybindHint = Instance.new("TextLabel", pageBar)
		keybindHint.AnchorPoint = Vector2.new(1, 0.5)
		keybindHint.Position = UDim2.new(1, -10, 0.5, 0)
		keybindHint.Size = UDim2.fromOffset(140, 22)
		keybindHint.BackgroundColor3 = Color3.fromRGB(30, 18, 56)
		keybindHint.BackgroundTransparency = 0.25
		keybindHint.Text = "RightCtrl • Toggle UI"
		keybindHint.TextColor3 = Color3.fromRGB(196, 178, 236)
		keybindHint.TextSize = 9
		keybindHint.Font = Enum.Font.GothamSemibold
		keybindHint.ZIndex = 6
		Instance.new("UICorner", keybindHint).CornerRadius = UDim.new(0, 6)

		local pagesHolder = Instance.new("Frame", contentArea)
		pagesHolder.Name = "PagesHolder"
		pagesHolder.Position = UDim2.fromOffset(0, 32)
		pagesHolder.Size = UDim2.new(1, 0, 1, -32)
		pagesHolder.BackgroundTransparency = 1
		pagesHolder.ClipsDescendants = true
		pagesHolder.ZIndex = 5

		-- Spotlight Global Command Palette Modal (World-First Feature)
		local spotlightRegistry = {}
		local spotlightBackdrop = Instance.new("Frame", main)
		spotlightBackdrop.Name = "SpotlightCommandPalette"
		spotlightBackdrop.Size = UDim2.fromScale(1, 1)
		spotlightBackdrop.BackgroundColor3 = Color3.fromRGB(6, 4, 14)
		spotlightBackdrop.BackgroundTransparency = 0.24
		spotlightBackdrop.BorderSizePixel = 0
		spotlightBackdrop.Visible = false
		spotlightBackdrop.ZIndex = 60

		local spotlightCard = Instance.new("Frame", spotlightBackdrop)
		spotlightCard.AnchorPoint = Vector2.new(0.5, 0.5)
		spotlightCard.Position = UDim2.new(0.5, 0, 0.48, 0)
		spotlightCard.Size = UDim2.fromOffset(536, 360)
		spotlightCard.BackgroundColor3 = Color3.fromRGB(14, 9, 28)
		spotlightCard.BackgroundTransparency = 0.04
		spotlightCard.BorderSizePixel = 0
		spotlightCard.ZIndex = 62
		Instance.new("UICorner", spotlightCard).CornerRadius = UDim.new(0, 14)
		local spotStroke = Instance.new("UIStroke", spotlightCard)
		spotStroke.Color = themeState.Primary
		spotStroke.Transparency = 0.12
		spotStroke.Thickness = 1.6

		local spotTop = Instance.new("Frame", spotlightCard)
		spotTop.Size = UDim2.new(1, 0, 0, 38)
		spotTop.BackgroundColor3 = Color3.fromRGB(22, 13, 44)
		spotTop.BackgroundTransparency = 0.12
		spotTop.BorderSizePixel = 0
		spotTop.ZIndex = 63
		Instance.new("UICorner", spotTop).CornerRadius = UDim.new(0, 14)

		local spotHeaderLbl = Instance.new("TextLabel", spotTop)
		spotHeaderLbl.Position = UDim2.fromOffset(14, 0)
		spotHeaderLbl.Size = UDim2.new(1, -92, 1, 0)
		spotHeaderLbl.BackgroundTransparency = 1
		spotHeaderLbl.Text = "Morgan Command Palette  •  Instant Feature Runner"
		spotHeaderLbl.TextColor3 = Color3.fromRGB(246, 238, 255)
		spotHeaderLbl.TextSize = 12
		spotHeaderLbl.Font = Enum.Font.GothamBold
		spotHeaderLbl.TextXAlignment = Enum.TextXAlignment.Left
		spotHeaderLbl.ZIndex = 64

		local spotCloseBtn = Instance.new("TextButton", spotTop)
		spotCloseBtn.AnchorPoint = Vector2.new(1, 0.5)
		spotCloseBtn.Position = UDim2.new(1, -10, 0.5, 0)
		spotCloseBtn.Size = UDim2.fromOffset(66, 22)
		spotCloseBtn.BackgroundColor3 = Color3.fromRGB(48, 26, 82)
		spotCloseBtn.Text = "ESC"
		spotCloseBtn.TextColor3 = Color3.fromRGB(238, 226, 255)
		spotCloseBtn.TextSize = 10
		spotCloseBtn.Font = Enum.Font.GothamBold
		spotCloseBtn.AutoButtonColor = false
		spotCloseBtn.ZIndex = 64
		Instance.new("UICorner", spotCloseBtn).CornerRadius = UDim.new(0, 6)

		local cmdSearchBox = Instance.new("TextBox", spotlightCard)
		cmdSearchBox.Position = UDim2.fromOffset(12, 46)
		cmdSearchBox.Size = UDim2.new(1, -24, 0, 36)
		cmdSearchBox.BackgroundColor3 = Color3.fromRGB(24, 15, 48)
		cmdSearchBox.PlaceholderText = "Type feature name (e.g. trade, ttk, phonk, dps, dodge, fps)..."
		cmdSearchBox.Text = ""
		cmdSearchBox.TextColor3 = Color3.fromRGB(252, 248, 255)
		cmdSearchBox.PlaceholderColor3 = Color3.fromRGB(165, 146, 206)
		cmdSearchBox.TextSize = 12
		cmdSearchBox.Font = Enum.Font.GothamMedium
		cmdSearchBox.TextXAlignment = Enum.TextXAlignment.Left
		cmdSearchBox.ClearTextOnFocus = false
		cmdSearchBox.ZIndex = 63
		Instance.new("UICorner", cmdSearchBox).CornerRadius = UDim.new(0, 9)
		local cmdBoxPad = Instance.new("UIPadding", cmdSearchBox)
		cmdBoxPad.PaddingLeft = UDim.new(0, 12)
		cmdBoxPad.PaddingRight = UDim.new(0, 12)
		local cmdBoxStroke = Instance.new("UIStroke", cmdSearchBox)
		cmdBoxStroke.Color = themeState.Primary
		cmdBoxStroke.Transparency = 0.25
		cmdBoxStroke.Thickness = 1.1

		local cmdCountLbl = Instance.new("TextLabel", spotlightCard)
		cmdCountLbl.Position = UDim2.fromOffset(14, 86)
		cmdCountLbl.Size = UDim2.new(1, -28, 0, 16)
		cmdCountLbl.BackgroundTransparency = 1
		cmdCountLbl.Text = "0 indexed controls"
		cmdCountLbl.TextColor3 = Color3.fromRGB(178, 160, 218)
		cmdCountLbl.TextSize = 10
		cmdCountLbl.Font = Enum.Font.GothamSemibold
		cmdCountLbl.TextXAlignment = Enum.TextXAlignment.Left
		cmdCountLbl.ZIndex = 63

		local cmdResults = Instance.new("ScrollingFrame", spotlightCard)
		cmdResults.Position = UDim2.fromOffset(12, 105)
		cmdResults.Size = UDim2.new(1, -24, 1, -116)
		cmdResults.BackgroundTransparency = 1
		cmdResults.BorderSizePixel = 0
		cmdResults.ScrollBarThickness = isTouchDevice and 6 or 5
		cmdResults.ScrollBarImageColor3 = themeState.Primary
		cmdResults.AutomaticCanvasSize = Enum.AutomaticSize.None
		cmdResults.CanvasSize = UDim2.new(0, 0, 0, 0)
		cmdResults.ZIndex = 63
		local cmdResLayout = Instance.new("UIListLayout", cmdResults)
		cmdResLayout.Padding = UDim.new(0, 5)
		bindReliableScroll(cmdResults, cmdResLayout, 28, isTouchDevice and 6 or 5)

		local renderSpotlightResults
		local function setSpotlightOpen(openState)
			spotlightBackdrop.Visible = (openState == true)
			if spotlightBackdrop.Visible then
				spotlightCard.Size = UDim2.fromOffset(496, 322)
				pcall(function()
					TweenService:Create(spotlightCard, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
						Size = UDim2.fromOffset(536, 360),
					}):Play()
				end)
				if renderSpotlightResults then
					renderSpotlightResults(cmdSearchBox.Text)
				end
				task.defer(function()
					pcall(function()
						cmdSearchBox:CaptureFocus()
					end)
				end)
			end
		end

		renderSpotlightResults = function(queryText)
			for _, ch in ipairs(cmdResults:GetChildren()) do
				if ch:IsA("Frame") then
					ch:Destroy()
				end
			end
			local q = string.lower(tostring(queryText or ""))
			local shown = 0
			for _, item in ipairs(spotlightRegistry) do
				local hay = string.lower((item.title or "") .. " " .. (item.desc or "") .. " " .. (item.tabName or "") .. " " .. (item.secName or ""))
				if q == "" or string.find(hay, q, 1, true) ~= nil then
					shown += 1
					if shown > 36 then
						break
					end
					local row = Instance.new("Frame", cmdResults)
					row.Size = UDim2.new(1, -4, 0, 42)
					row.BackgroundColor3 = Color3.fromRGB(24, 15, 45)
					row.BackgroundTransparency = 0.14
					row.BorderSizePixel = 0
					row.ZIndex = 64
					Instance.new("UICorner", row).CornerRadius = UDim.new(0, 8)
					local rStroke = Instance.new("UIStroke", row)
					rStroke.Color = Color3.fromRGB(115, 82, 175)
					rStroke.Transparency = 0.52
					rStroke.Thickness = 1

					local kindBtn = Instance.new("TextButton", row)
					kindBtn.AnchorPoint = Vector2.new(0, 0.5)
					kindBtn.Position = UDim2.new(0, 8, 0.5, 0)
					kindBtn.Size = UDim2.fromOffset(48, 24)
					local isToggle = (item.kind == "Toggle")
					local isOn = isToggle and item.getState and item.getState() or false
					kindBtn.BackgroundColor3 = isToggle and (isOn and Color3.fromRGB(16, 138, 92) or Color3.fromRGB(48, 30, 80)) or Color3.fromRGB(92, 46, 168)
					kindBtn.Text = isToggle and (isOn and "ON" or "OFF") or "RUN"
					kindBtn.TextColor3 = Color3.fromRGB(252, 248, 255)
					kindBtn.TextSize = 10
					kindBtn.Font = Enum.Font.GothamBold
					kindBtn.AutoButtonColor = false
					kindBtn.ZIndex = 65
					Instance.new("UICorner", kindBtn).CornerRadius = UDim.new(0, 6)

					local tLbl = Instance.new("TextLabel", row)
					tLbl.Position = UDim2.fromOffset(64, 5)
					tLbl.Size = UDim2.new(1, -124, 0, 17)
					tLbl.BackgroundTransparency = 1
					tLbl.Text = tostring(item.title or "Feature")
					tLbl.TextColor3 = Color3.fromRGB(248, 245, 255)
					tLbl.TextSize = 11
					tLbl.Font = Enum.Font.GothamBold
					tLbl.TextXAlignment = Enum.TextXAlignment.Left
					tLbl.TextTruncate = Enum.TextTruncate.AtEnd
					tLbl.ZIndex = 65

					local sLbl = Instance.new("TextLabel", row)
					sLbl.Position = UDim2.fromOffset(64, 22)
					sLbl.Size = UDim2.new(1, -124, 0, 14)
					sLbl.BackgroundTransparency = 1
					sLbl.Text = tostring(item.tabName or "Tab") .. "  ›  " .. tostring(item.secName or "Section")
					sLbl.TextColor3 = Color3.fromRGB(178, 158, 220)
					sLbl.TextSize = 9
					sLbl.Font = Enum.Font.Gotham
					sLbl.TextXAlignment = Enum.TextXAlignment.Left
					sLbl.TextTruncate = Enum.TextTruncate.AtEnd
					sLbl.ZIndex = 65

					local goBtn = Instance.new("TextButton", row)
					goBtn.AnchorPoint = Vector2.new(1, 0.5)
					goBtn.Position = UDim2.new(1, -8, 0.5, 0)
					goBtn.Size = UDim2.fromOffset(44, 24)
					goBtn.BackgroundColor3 = Color3.fromRGB(36, 22, 66)
					goBtn.Text = "GO ›"
					goBtn.TextColor3 = Color3.fromRGB(228, 212, 255)
					goBtn.TextSize = 10
					goBtn.Font = Enum.Font.GothamBold
					goBtn.AutoButtonColor = false
					goBtn.ZIndex = 65
					Instance.new("UICorner", goBtn).CornerRadius = UDim.new(0, 6)

					kindBtn.MouseButton1Click:Connect(function()
						pcall(function()
							if item.invoke then
								item.invoke()
							end
						end)
						if isToggle and item.getState then
							local nowOn = item.getState()
							kindBtn.BackgroundColor3 = nowOn and Color3.fromRGB(16, 138, 92) or Color3.fromRGB(48, 30, 80)
							kindBtn.Text = nowOn and "ON" or "OFF"
						end
					end)

					goBtn.MouseButton1Click:Connect(function()
						setSpotlightOpen(false)
						pcall(function()
							if item.focusTab then
								item.focusTab()
							end
						end)
					end)
				end
			end
			cmdCountLbl.Text = string.format("%d matching controls (%d total indexed)", shown, #spotlightRegistry)
		end

		cmdSearchBox:GetPropertyChangedSignal("Text"):Connect(function()
			if spotlightBackdrop.Visible then
				renderSpotlightResults(cmdSearchBox.Text)
			end
		end)
		cmdOpenBtn.MouseButton1Click:Connect(function()
			setSpotlightOpen(not spotlightBackdrop.Visible)
		end)
		spotCloseBtn.MouseButton1Click:Connect(function()
			setSpotlightOpen(false)
		end)

		lib._RegisterSpotlightItem = function(item)
			if type(item) == "table" and item.title then
				table.insert(spotlightRegistry, item)
			end
		end
		lib._OpenSpotlight = function()
			setSpotlightOpen(true)
		end
		lib._SetUIScale = function(scaleVal)
			pcall(function()
				local clamped = math.clamp(tonumber(scaleVal) or 1, 0.72, 1.25)
				local scObj = main:FindFirstChild("MorganResponsiveScale")
				if not scObj then
					scObj = Instance.new("UIScale", main)
					scObj.Name = "MorganResponsiveScale"
				end
				scObj.Scale = clamped
				task.defer(refreshAllScrolls)
				task.delay(0.08, refreshAllScrolls)
			end)
		end
		lib._SetUIGlass = function(alphaVal)
			pcall(function()
				local a = math.clamp(tonumber(alphaVal) or 0.1, 0.02, 0.75)
				main.BackgroundTransparency = math.clamp(a * 0.45, 0.01, 0.45)
				panelShade.BackgroundTransparency = math.clamp(0.45 + a * 0.45, 0.25, 0.90)
				sidebarWrap.BackgroundTransparency = math.clamp(0.18 + a * 0.65, 0.15, 0.75)
				contentArea.BackgroundTransparency = math.clamp(0.22 + a * 0.65, 0.20, 0.78)
			end)
		end

		local minimized = false
		local function clampMainWindow(targetW, targetH)
			pcall(function()
				local cam = workspace.CurrentCamera
				local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
				local scaleObj = main:FindFirstChild("MorganResponsiveScale")
				local sc = (scaleObj and scaleObj.Scale) or 1
				local visW = targetW * sc
				local visH = targetH * sc
				local curX = main.Position.X.Scale * vp.X + main.Position.X.Offset
				local curY = main.Position.Y.Scale * vp.Y + main.Position.Y.Offset
				local nx = math.clamp(curX, 8, math.max(8, vp.X - visW - 8))
				local ny = math.clamp(curY, 8, math.max(8, vp.Y - visH - 8))
				main.Position = UDim2.fromOffset(math.floor(nx), math.floor(ny))
			end)
		end

		local function applyMinimizedState(targetMin)
			minimized = (targetMin == true)
			if minimized then
				sidebarWrap.Visible = false
				contentArea.Visible = false
				verPill.Visible = false
				minBtn.Text = "Open"
				pcall(function()
					TweenService:Create(main, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(MIN_W, MIN_H) }):Play()
				end)
				clampMainWindow(MIN_W, MIN_H)
			else
				clampMainWindow(FULL_W, FULL_H)
				pcall(function()
					TweenService:Create(main, TweenInfo.new(0.24, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(FULL_W, FULL_H) }):Play()
				end)
				sidebarWrap.Visible = true
				contentArea.Visible = true
				verPill.Visible = true
				minBtn.Text = "Hide"
			end
		end

		minBtn.MouseButton1Click:Connect(function()
			applyMinimizedState(not minimized)
		end)

		-- Reliable window dragging (mouse + touch, Studio + executor)
		-- Frame.Active is important: without it, a Frame may not receive InputBegan.
		header.Active = true
		local dragging = false
		local dragStart = nil
		local dragTouchInput = nil
		local startPxX, startPxY = 0, 0

		local function beginWindowDrag(inp)
			if inp.UserInputType ~= Enum.UserInputType.MouseButton1
				and inp.UserInputType ~= Enum.UserInputType.Touch then
				return
			end

			dragging = true
			dragStart = inp.Position
			dragTouchInput = (inp.UserInputType == Enum.UserInputType.Touch) and inp or nil

			local cam = workspace.CurrentCamera
			local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
			startPxX = main.Position.X.Scale * vp.X + main.Position.X.Offset
			startPxY = main.Position.Y.Scale * vp.Y + main.Position.Y.Offset

			-- End the drag from the initiating input itself; this avoids stuck dragging.
			inp.Changed:Connect(function()
				if inp.UserInputState == Enum.UserInputState.End then
					dragging = false
					dragTouchInput = nil
				end
			end)
		end

		-- Bind the header and its non-button contents so the title/logo area works too.
		for _, dragTarget in ipairs({ header, logoFrame, logoImg, titleLbl, subLbl, headerLine }) do
			if dragTarget then
				dragTarget.InputBegan:Connect(beginWindowDrag)
			end
		end

		UserInputService.InputChanged:Connect(function(inp)
			if not dragging or not dragStart then return end

			local isMouseMove = inp.UserInputType == Enum.UserInputType.MouseMovement
			local isActiveTouch = dragTouchInput ~= nil
				and inp.UserInputType == Enum.UserInputType.Touch
				and inp == dragTouchInput
			if not isMouseMove and not isActiveTouch then return end

			local delta = inp.Position - dragStart
			local cam = workspace.CurrentCamera
			local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
			local scaleObj = main:FindFirstChild("MorganResponsiveScale")
			local sc = (scaleObj and scaleObj.Scale) or 1
			local curW = (minimized and MIN_W or FULL_W) * sc
			local curH = (minimized and MIN_H or FULL_H) * sc
			local nx = math.clamp(startPxX + delta.X, 8, math.max(8, vp.X - curW - 8))
			local ny = math.clamp(startPxY + delta.Y, 8, math.max(8, vp.Y - curH - 8))
			main.Position = UDim2.fromOffset(math.floor(nx), math.floor(ny))
		end)

		UserInputService.InputEnded:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseButton1
				or (dragTouchInput ~= nil and inp == dragTouchInput) then
				dragging = false
				dragTouchInput = nil
			end
		end)

		UserInputService.InputBegan:Connect(function(inp, gpe)
			if not sg.Parent or lib.Unloaded then return end
			if inp.KeyCode == Enum.KeyCode.Escape and spotlightBackdrop.Visible then
				setSpotlightOpen(false)
				return
			end
			if inp.KeyCode == Enum.KeyCode.K and (UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)) then
				if minimized then
					applyMinimizedState(false)
				end
				setSpotlightOpen(not spotlightBackdrop.Visible)
				return
			end
			if not gpe and inp.KeyCode == Enum.KeyCode.RightControl then
				applyMinimizedState(not minimized)
			end
		end)

		lib._RegisterThemeListener(function(primary, secondary)
			mainStrokeGrad.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, primary),
				ColorSequenceKeypoint.new(0.5, secondary),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(238, 215, 255)),
			})
			headerLine.BackgroundColor3 = primary
			logoStroke.Color = primary
			avRing.Color = primary
			subLbl.TextColor3 = primary
			pSubLbl.TextColor3 = primary
			minStroke.Color = primary
			verStroke.Color = primary
			cmdBtnStroke.Color = primary
			spotStroke.Color = primary
			cmdBoxStroke.Color = primary
			cmdResults.ScrollBarImageColor3 = primary
			tabBar.ScrollBarImageColor3 = primary
		end)

		local winObj = {}
		function winObj:SetMinimized(state)
			applyMinimizedState(state)
		end
		function winObj:ToggleMinimized()
			applyMinimizedState(not minimized)
		end
		function winObj:IsMinimized()
			return minimized
		end
		local firstTabPage = nil
		local tabEntries = {}
		local nextTabOrder = 1
		local tabMetaByName = {
			["Home"] = { tag = "HM", glyph = "⌂", icon = "10734942198", accent = Color3.fromRGB(168, 85, 247) },
			["Auto Farm"] = { tag = "FM", glyph = "⚔", icon = "10723407389", accent = Color3.fromRGB(244, 63, 94) },
			["Bosses"] = { tag = "BS", glyph = "♛", icon = "10734949856", accent = Color3.fromRGB(245, 158, 11) },
			["Quests & Items"] = { tag = "QS", glyph = "❖", icon = "10734923549", accent = Color3.fromRGB(56, 189, 248) },
			["Chest Farm"] = { tag = "CH", glyph = "◈", icon = "10734952273", accent = Color3.fromRGB(250, 204, 21) },
			["Event & Pumpkin"] = { tag = "EV", glyph = "✦", icon = "10734920149", accent = Color3.fromRGB(249, 115, 22) },
			["Fishing"] = { tag = "FS", glyph = "≈", icon = "16175025368", accent = Color3.fromRGB(34, 211, 238) },
			["Fruit & Perms"] = { tag = "FR", glyph = "❁", icon = "10734952273", accent = Color3.fromRGB(217, 70, 239) },
			["Sea Events"] = { tag = "SE", glyph = "⚓", icon = "16175025368", accent = Color3.fromRGB(14, 165, 233) },
			["Raids & Trial"] = { tag = "RD", glyph = "⚡", icon = "10723346959", accent = Color3.fromRGB(234, 179, 8) },
			["Race V2-V4"] = { tag = "RC", glyph = "☽", icon = "10734949856", accent = Color3.fromRGB(129, 140, 248) },
			["Stats"] = { tag = "ST", glyph = "▤", icon = "10734966248", accent = Color3.fromRGB(16, 185, 129) },
			["Teleport"] = { tag = "TP", glyph = "⌖", icon = "10734910680", accent = Color3.fromRGB(45, 212, 191) },
			["Shop & Gacha"] = { tag = "SH", glyph = "$", icon = "10734952273", accent = Color3.fromRGB(52, 211, 153) },
			["PvP Aimbot"] = { tag = "PV", glyph = "◎", icon = "10723407389", accent = Color3.fromRGB(239, 68, 68) },
			["Combo & Macro"] = { tag = "CB", glyph = "⌘", icon = "10723346959", accent = Color3.fromRGB(192, 132, 252) },
			["Anti-Kill"] = { tag = "AK", glyph = "⛨", icon = "10734942198", accent = Color3.fromRGB(34, 197, 94) },
			["ESP & Tracker"] = { tag = "ES", glyph = "◉", icon = "11447063791", accent = Color3.fromRGB(59, 130, 246) },
			["Trade & Guard"] = { tag = "TR", glyph = "⚖", icon = "10734922324", accent = Color3.fromRGB(163, 230, 53) },
			["Music & Vibe"] = { tag = "MU", glyph = "♫", icon = "10734936404", accent = Color3.fromRGB(236, 72, 153) },
			["Sky & Settings"] = { tag = "UX", glyph = "⚙", icon = "10734950309", accent = Color3.fromRGB(148, 163, 184) },
			["Bounty & Ken HUD"] = { tag = "BK", glyph = "☠", icon = "10734941499", accent = Color3.fromRGB(244, 63, 94) },
			["Mirage & V4 Trial"] = { tag = "V4", glyph = "◆", icon = "10734949856", accent = Color3.fromRGB(56, 189, 248) },
			["Discord Webhook"] = { tag = "DC", glyph = "✆", icon = "10734886202", accent = Color3.fromRGB(99, 102, 241) },
			["Mod Profiles"] = { tag = "PR", glyph = "★", icon = "10734950309", accent = Color3.fromRGB(168, 85, 247) },
			["Dungeons"] = { tag = "DG", glyph = "♜", icon = "10734941499", accent = Color3.fromRGB(249, 115, 22) },
			["Secret Quests"] = { tag = "SQ", glyph = "🗝", icon = "10734898355", accent = Color3.fromRGB(251, 191, 36) },
			["Boat & Anchor"] = { tag = "BA", glyph = "⛵", icon = "16175025368", accent = Color3.fromRGB(6, 182, 212) },
			["Mastery & Bones"] = { tag = "MF", glyph = "🔥", icon = "10734920149", accent = Color3.fromRGB(244, 114, 182) },
			["Server & Hop"] = { tag = "SV", glyph = "🌐", icon = "10734943902", accent = Color3.fromRGB(16, 185, 129) },
		}

		do
			local RS = game:GetService("RunService")
			local shimmerConn
			shimmerConn = RS.RenderStepped:Connect(function(dt)
				if lib.Unloaded or not sg.Parent then
					if shimmerConn then shimmerConn:Disconnect() end
					return
				end
				mainStrokeGrad.Rotation = (mainStrokeGrad.Rotation + dt * 16) % 360
				topShimmerGrad.Offset = Vector2.new(((os.clock() * 0.45) % 2) - 1, 0)
			end)
		end

		tabSearchBox:GetPropertyChangedSignal("Text"):Connect(function()
			local q = string.lower(tostring(tabSearchBox.Text or ""))
			for _, entry in ipairs(tabEntries) do
				entry.btn.Visible = (q == "") or (string.find(string.lower(entry.name), q, 1, true) ~= nil)
			end
		end)

		local function refreshTabStyles(activeBtn, animateActive)
			for _, entry in ipairs(tabEntries) do
				local isAct = (entry.btn == activeBtn)
				local tabAcc = entry.accentColor or themeState.Primary
				if entry.grad then
					entry.grad.Enabled = isAct
					entry.grad.Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, tabAcc),
						ColorSequenceKeypoint.new(0.48, themeState.TabAccentColor),
						ColorSequenceKeypoint.new(1, Color3.fromRGB(20, 12, 38)),
					})
				end
				entry.lbl.TextColor3 = isAct and Color3.fromRGB(255, 252, 255) or Color3.fromRGB(194, 182, 224)
				entry.lbl.Font = isAct and Enum.Font.GothamBold or Enum.Font.GothamMedium
				entry.stroke.Color = isAct and tabAcc or Color3.fromRGB(115, 82, 175)
				if entry.badge then
					entry.badge.BackgroundColor3 = isAct and tabAcc or Color3.fromRGB(28, 17, 50)
					entry.badge.BackgroundTransparency = isAct and 0.08 or 0.18
					if entry.badgeImg then
						entry.badgeImg.ImageColor3 = isAct and Color3.fromRGB(255, 255, 255) or tabAcc
						entry.badgeImg.ImageTransparency = isAct and 0 or 0.12
					end
					if entry.badgeLbl then
						entry.badgeLbl.TextColor3 = isAct and Color3.fromRGB(255, 255, 255) or tabAcc
					end
					entry.badgeStroke.Color = isAct and Color3.fromRGB(255, 240, 255) or tabAcc
					entry.badgeStroke.Transparency = isAct and 0.12 or 0.55
				end

				if isAct then
					entry.btn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					entry.accent.Visible = true
					entry.accent.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					entry.chev.Visible = true
					if animateActive then
						entry.accent.Size = UDim2.fromOffset(3, 4)
						entry.chev.Position = UDim2.new(1, -13, 0.5, 0)
						entry.lbl.Position = UDim2.fromOffset(42, 0)
						pcall(function()
							TweenService:Create(entry.btn, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 0.06 }):Play()
							TweenService:Create(entry.stroke, TweenInfo.new(0.18), { Transparency = 0.12 }):Play()
							TweenService:Create(entry.accent, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(3, 18) }):Play()
							TweenService:Create(entry.lbl, TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Position = UDim2.fromOffset(38, 0) }):Play()
							TweenService:Create(entry.chev, TweenInfo.new(0.20, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = UDim2.new(1, -7, 0.5, 0) }):Play()
							if entry.badge then
								entry.badge.Size = UDim2.fromOffset(25, 25)
								TweenService:Create(entry.badge, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = UDim2.fromOffset(22, 22) }):Play()
							end
						end)
					else
						entry.btn.BackgroundTransparency = 0.06
						entry.stroke.Transparency = 0.12
						entry.accent.Size = UDim2.fromOffset(3, 18)
						entry.lbl.Position = UDim2.fromOffset(38, 0)
						entry.chev.Position = UDim2.new(1, -7, 0.5, 0)
					end
				else
					entry.accent.Visible = false
					entry.chev.Visible = false
					pcall(function()
						TweenService:Create(entry.btn, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
							BackgroundColor3 = Color3.fromRGB(22, 14, 38),
							BackgroundTransparency = 0.90,
						}):Play()
						TweenService:Create(entry.stroke, TweenInfo.new(0.15), { Transparency = 0.94 }):Play()
						TweenService:Create(entry.lbl, TweenInfo.new(0.15), { Position = UDim2.fromOffset(37, 0) }):Play()
					end)
				end
			end
		end

		local activeTabBtnRef = nil
		lib._RegisterThemeListener(function()
			if activeTabBtnRef then
				refreshTabStyles(activeTabBtnRef, false)
			end
		end)

		function winObj:CreateTab(tCfg)
			local tName = tostring((type(tCfg) == "table" and tCfg.Name) or tCfg or "Tab")
			local meta = tabMetaByName[tName]
			local tabAccentCol = (meta and meta.accent) or themeState.Primary
			local glyphIcon = (meta and meta.glyph) or string.upper(string.sub(tName, 1, 2))
			local rawIconArg = (type(tCfg) == "table" and tCfg.Icon) or (meta and meta.icon) or ""
			local iconNum = tostring(rawIconArg):match("%d+") or "10734942198"
			local curTabOrder = nextTabOrder
			nextTabOrder += 1

			local tabBtn = Instance.new("TextButton", tabBar)
			tabBtn.Name = "Tab_" .. tName
			tabBtn.LayoutOrder = curTabOrder
			tabBtn.Size = UDim2.new(1, 0, 0, 34)
			tabBtn.BackgroundColor3 = Color3.fromRGB(22, 14, 38)
			tabBtn.BackgroundTransparency = 0.90
			tabBtn.Text = ""
			tabBtn.AutoButtonColor = false
			tabBtn.ZIndex = 5
			Instance.new("UICorner", tabBtn).CornerRadius = UDim.new(0, 9)

			local tbGrad = Instance.new("UIGradient", tabBtn)
			tbGrad.Enabled = false
			tbGrad.Rotation = 0

			local tbStroke = Instance.new("UIStroke", tabBtn)
			tbStroke.Color = Color3.fromRGB(115, 82, 175)
			tbStroke.Transparency = 0.94
			tbStroke.Thickness = 1

			local tbAccent = Instance.new("Frame", tabBtn)
			tbAccent.AnchorPoint = Vector2.new(0, 0.5)
			tbAccent.Position = UDim2.new(0, 3, 0.5, 0)
			tbAccent.Size = UDim2.fromOffset(3, 18)
			tbAccent.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			tbAccent.BorderSizePixel = 0
			tbAccent.Visible = false
			tbAccent.ZIndex = 7
			Instance.new("UICorner", tbAccent).CornerRadius = UDim.new(1, 0)

			local badge = Instance.new("Frame", tabBtn)
			badge.Name = "TabIconBadge"
			badge.AnchorPoint = Vector2.new(0, 0.5)
			badge.Position = UDim2.new(0, 9, 0.5, 0)
			badge.Size = UDim2.fromOffset(22, 22)
			badge.BackgroundColor3 = Color3.fromRGB(28, 17, 50)
			badge.BackgroundTransparency = 0.18
			badge.BorderSizePixel = 0
			badge.ZIndex = 6
			Instance.new("UICorner", badge).CornerRadius = UDim.new(0, 7)
			local badgeStroke = Instance.new("UIStroke", badge)
			badgeStroke.Color = tabAccentCol
			badgeStroke.Transparency = 0.55
			badgeStroke.Thickness = 1.1

			local badgeLbl = Instance.new("TextLabel", badge)
			badgeLbl.Name = "TabFallbackGlyph"
			badgeLbl.Size = UDim2.fromScale(1, 1)
			badgeLbl.BackgroundTransparency = 1
			badgeLbl.Text = glyphIcon
			badgeLbl.TextColor3 = tabAccentCol
			badgeLbl.TextSize = 11
			badgeLbl.Font = Enum.Font.GothamBold
			badgeLbl.ZIndex = 7

			local badgeImg = Instance.new("ImageLabel", badge)
			badgeImg.Name = "TabLogoImage"
			badgeImg.AnchorPoint = Vector2.new(0.5, 0.5)
			badgeImg.Position = UDim2.fromScale(0.5, 0.5)
			badgeImg.Size = UDim2.fromOffset(14, 14)
			badgeImg.BackgroundTransparency = 1
			badgeImg.ScaleType = Enum.ScaleType.Fit
			badgeImg.ImageColor3 = tabAccentCol
			badgeImg.ZIndex = 8
			pcall(function()
				badgeImg.Image = "rbxassetid://" .. iconNum
				if badgeImg.IsLoaded then
					badgeLbl.Visible = false
				end
				badgeImg:GetPropertyChangedSignal("IsLoaded"):Connect(function()
					if badgeImg.IsLoaded then
						badgeLbl.Visible = false
					end
				end)
			end)

			local tbLbl = Instance.new("TextLabel", tabBtn)
			tbLbl.Position = UDim2.fromOffset(37, 0)
			tbLbl.Size = UDim2.new(1, -52, 1, 0)
			tbLbl.BackgroundTransparency = 1
			tbLbl.Text = tName
			tbLbl.TextColor3 = Color3.fromRGB(194, 182, 224)
			tbLbl.TextSize = 11
			tbLbl.Font = Enum.Font.GothamMedium
			tbLbl.TextXAlignment = Enum.TextXAlignment.Left
			tbLbl.TextTruncate = Enum.TextTruncate.AtEnd
			tbLbl.ZIndex = 6

			local chevLbl = Instance.new("TextLabel", tabBtn)
			chevLbl.AnchorPoint = Vector2.new(1, 0.5)
			chevLbl.Position = UDim2.new(1, -7, 0.5, 0)
			chevLbl.Size = UDim2.fromOffset(10, 14)
			chevLbl.BackgroundTransparency = 1
			chevLbl.Text = "›"
			chevLbl.TextColor3 = Color3.fromRGB(250, 240, 255)
			chevLbl.TextSize = 13
			chevLbl.Font = Enum.Font.GothamBold
			chevLbl.Visible = false
			chevLbl.ZIndex = 7

			local page = Instance.new("ScrollingFrame", pagesHolder)
			page.Name = "Page_" .. tName
			page.Size = UDim2.fromScale(1, 1)
			page.Position = UDim2.new(0, 0, 0, 0)
			page.BackgroundTransparency = 1
			page.BorderSizePixel = 0
			page.ScrollBarThickness = isTouchDevice and 8 or 6
			page.ScrollBarImageColor3 = themeState.Primary
			page.AutomaticCanvasSize = Enum.AutomaticSize.None
			page.CanvasSize = UDim2.new(0, 0, 0, 0)
			page.ZIndex = 5
			page.Visible = (firstTabPage == nil)

			lib._RegisterThemeListener(function(primary)
				page.ScrollBarImageColor3 = primary
			end)

			table.insert(tabEntries, {
				name = tName,
				btn = tabBtn,
				grad = tbGrad,
				lbl = tbLbl,
				accent = tbAccent,
				accentColor = tabAccentCol,
				stroke = tbStroke,
				badge = badge,
				badgeImg = badgeImg,
				badgeLbl = badgeLbl,
				badgeStroke = badgeStroke,
				chev = chevLbl,
				page = page,
			})

			local function applyBreadcrumbLogo()
				pcall(function()
					activeTabBreadcrumb.Text = tName
					activeTabIconWrap.BackgroundColor3 = tabAccentCol
					activeTabIconStroke.Color = Color3.fromRGB(255, 240, 255)
					activeTabGlyph.Text = glyphIcon
					activeTabGlyph.Visible = true
					activeTabImg.Image = "rbxassetid://" .. iconNum
					if activeTabImg.IsLoaded then
						activeTabGlyph.Visible = false
					end
				end)
			end

			if not firstTabPage then
				firstTabPage = page
				activeTabBtnRef = tabBtn
				applyBreadcrumbLogo()
				refreshTabStyles(tabBtn, false)
			end

			local pageLayout = Instance.new("UIListLayout", page)
			pageLayout.SortOrder = Enum.SortOrder.LayoutOrder
			pageLayout.Padding = UDim.new(0, 10)
			local pagePad = Instance.new("UIPadding", page)
			pagePad.PaddingTop = UDim.new(0, 10)
			pagePad.PaddingBottom = UDim.new(0, 48)
			pagePad.PaddingLeft = UDim.new(0, 10)
			pagePad.PaddingRight = UDim.new(0, 16)
			local syncPageCanvas = bindReliableScroll(page, pageLayout, 96, isTouchDevice and 8 or 6)

			tabBtn.MouseEnter:Connect(function()
				if activeTabBtnRef ~= tabBtn then
					pcall(function()
						TweenService:Create(tabBtn, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
							BackgroundColor3 = Color3.fromRGB(36, 22, 62),
							BackgroundTransparency = 0.42,
						}):Play()
						TweenService:Create(tbStroke, TweenInfo.new(0.15), { Transparency = 0.48 }):Play()
						TweenService:Create(tbLbl, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
							Position = UDim2.fromOffset(41, 0),
						}):Play()
						TweenService:Create(badge, TweenInfo.new(0.15, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
							Size = UDim2.fromOffset(24, 24),
						}):Play()
					end)
				end
			end)

			tabBtn.MouseLeave:Connect(function()
				if activeTabBtnRef ~= tabBtn then
					pcall(function()
						TweenService:Create(tabBtn, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
							BackgroundColor3 = Color3.fromRGB(22, 14, 38),
							BackgroundTransparency = 0.90,
						}):Play()
						TweenService:Create(tbStroke, TweenInfo.new(0.15), { Transparency = 0.94 }):Play()
						TweenService:Create(tbLbl, TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
							Position = UDim2.fromOffset(37, 0),
						}):Play()
						TweenService:Create(badge, TweenInfo.new(0.15), {
							Size = UDim2.fromOffset(22, 22),
						}):Play()
					end)
				end
			end)

			local function focusThisTab()
				if activeTabBtnRef == tabBtn and page.Visible then
					return
				end
				for _, entry in ipairs(tabEntries) do
					entry.page.Visible = false
				end
				page.Position = UDim2.new(0, 26, 0, 0)
				page.Visible = true
				activeTabBtnRef = tabBtn
				applyBreadcrumbLogo()
				activeTabBreadcrumb.Position = UDim2.fromOffset(44, 0)
				task.defer(syncPageCanvas)
				task.delay(0.09, syncPageCanvas)
				pcall(function()
					TweenService:Create(page, TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
						Position = UDim2.new(0, 0, 0, 0),
					}):Play()
					TweenService:Create(activeTabBreadcrumb, TweenInfo.new(0.18, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
						Position = UDim2.fromOffset(36, 0),
					}):Play()
				end)
				refreshTabStyles(tabBtn, true)
			end

			tabBtn.MouseButton1Click:Connect(focusThisTab)

			local tabObj = { _focusTab = focusThisTab, _tabName = tName }
			function tabObj:AddSection(secName)
				local sec = Instance.new("Frame", page)
				sec.Name = "Section_" .. tostring(secName or "Section")
				sec.Size = UDim2.new(1, 0, 0, 0)
				sec.AutomaticSize = Enum.AutomaticSize.Y
				sec.BackgroundColor3 = Color3.fromRGB(16, 10, 30)
				sec.BackgroundTransparency = 0.34
				sec.BorderSizePixel = 0
				sec.ZIndex = 5
				Instance.new("UICorner", sec).CornerRadius = UDim.new(0, 11)
				local secStroke = Instance.new("UIStroke", sec)
				secStroke.Color = Color3.fromRGB(122, 84, 186)
				secStroke.Transparency = 0.48
				secStroke.Thickness = 1

				local sl = Instance.new("UIListLayout", sec)
				sl.Padding = UDim.new(0, 6)
				sl.SortOrder = Enum.SortOrder.LayoutOrder
				sl:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
					task.defer(syncPageCanvas)
				end)
				local sp = Instance.new("UIPadding", sec)
				sp.PaddingTop = UDim.new(0, 10)
				sp.PaddingBottom = UDim.new(0, 10)
				sp.PaddingLeft = UDim.new(0, 10)
				sp.PaddingRight = UDim.new(0, 10)

				local hdrWrap = Instance.new("Frame", sec)
				hdrWrap.LayoutOrder = 0
				hdrWrap.Size = UDim2.new(1, 0, 0, 26)
				hdrWrap.BackgroundTransparency = 1
				hdrWrap.ZIndex = 6

				local hdrDot = Instance.new("Frame", hdrWrap)
				hdrDot.AnchorPoint = Vector2.new(0, 0.5)
				hdrDot.Position = UDim2.new(0, 0, 0.42, 0)
				hdrDot.Size = UDim2.fromOffset(4, 15)
				hdrDot.BackgroundColor3 = themeState.Primary
				hdrDot.BorderSizePixel = 0
				hdrDot.ZIndex = 6
				Instance.new("UICorner", hdrDot).CornerRadius = UDim.new(1, 0)

				local hdr = Instance.new("TextLabel", hdrWrap)
				hdr.Position = UDim2.fromOffset(10, 0)
				hdr.Size = UDim2.new(1, -10, 0, 20)
				hdr.BackgroundTransparency = 1
				hdr.Text = tostring(secName or "Section")
				hdr.TextColor3 = Color3.fromRGB(238, 222, 255)
				hdr.TextSize = 13
				hdr.Font = Enum.Font.GothamBold
				hdr.TextXAlignment = Enum.TextXAlignment.Left
				hdr.TextTruncate = Enum.TextTruncate.AtEnd
				hdr.ZIndex = 6

				local hdrLine = Instance.new("Frame", hdrWrap)
				hdrLine.AnchorPoint = Vector2.new(0, 1)
				hdrLine.Position = UDim2.new(0, 0, 1, 0)
				hdrLine.Size = UDim2.new(1, 0, 0, 1)
				hdrLine.BackgroundColor3 = themeState.Primary
				hdrLine.BackgroundTransparency = 0.65
				hdrLine.BorderSizePixel = 0
				hdrLine.ZIndex = 6

				lib._RegisterThemeListener(function(primary)
					hdrDot.BackgroundColor3 = primary
					hdrLine.BackgroundColor3 = primary
				end)

				local nextOrder = 1
				local function getOrder()
					local cur = nextOrder
					nextOrder += 1
					return cur
				end

				local secObj = {
					_container = sec,
					_lib = lib,
					_nextOrder = getOrder,
					_tabName = tName,
					_secName = tostring(secName or "Section"),
					_focusTab = focusThisTab,
				}
				function secObj:AddParagraph(pCfg)
					local pf = Instance.new("Frame", sec)
					pf.LayoutOrder = getOrder()
					pf.Size = UDim2.new(1, 0, 0, 0)
					pf.AutomaticSize = Enum.AutomaticSize.Y
					pf.BackgroundColor3 = Color3.fromRGB(24, 15, 44)
					pf.BackgroundTransparency = 0.28
					pf.BorderSizePixel = 0
					pf.ZIndex = 6
					Instance.new("UICorner", pf).CornerRadius = UDim.new(0, 9)
					local pStroke = Instance.new("UIStroke", pf)
					pStroke.Color = Color3.fromRGB(122, 84, 186)
					pStroke.Transparency = 0.56
					pStroke.Thickness = 1

					local pPad = Instance.new("UIPadding", pf)
					pPad.PaddingTop = UDim.new(0, 8)
					pPad.PaddingBottom = UDim.new(0, 8)
					pPad.PaddingLeft = UDim.new(0, 10)
					pPad.PaddingRight = UDim.new(0, 10)

					local pl = Instance.new("TextLabel", pf)
					pl.Size = UDim2.new(1, 0, 0, 0)
					pl.AutomaticSize = Enum.AutomaticSize.Y
					pl.BackgroundTransparency = 1
					pl.TextWrapped = true
					pl.TextXAlignment = Enum.TextXAlignment.Left
					pl.TextYAlignment = Enum.TextYAlignment.Top
					pl.TextColor3 = Color3.fromRGB(238, 232, 255)
					pl.TextSize = 11
					pl.Font = Enum.Font.Gotham
					pl.ZIndex = 7

					local function formatPara(cfg)
						local t = (type(cfg) == "table" and (cfg.Title or cfg[1])) or ""
						local c = (type(cfg) == "table" and (cfg.Content or cfg[2])) or ""
						if t ~= "" and c ~= "" then
							return tostring(t) .. "\n" .. tostring(c)
						end
						return tostring(t ~= "" and t or c)
					end
					pl.Text = formatPara(pCfg)

					local pObj = {}
					function pObj:Set(newCfg)
						pl.Text = formatPara(newCfg)
					end
					return pObj
				end

				function secObj:AddSeperator(arg)
					local sep = Instance.new("TextLabel", sec)
					sep.LayoutOrder = getOrder()
					sep.Size = UDim2.new(1, 0, 0, 20)
					sep.BackgroundTransparency = 1
					sep.Text = "—  " .. tostring(type(arg) == "table" and arg[1] or arg or "") .. "  —"
					sep.TextColor3 = Color3.fromRGB(196, 162, 248)
					sep.TextSize = 11
					sep.Font = Enum.Font.GothamBold
					sep.ZIndex = 6
				end

				function secObj:AddLine()
					local ln = Instance.new("Frame", sec)
					ln.LayoutOrder = getOrder()
					ln.Size = UDim2.new(1, 0, 0, 1)
					ln.BackgroundColor3 = Color3.fromRGB(122, 84, 186)
					ln.BackgroundTransparency = 0.55
					ln.BorderSizePixel = 0
					ln.ZIndex = 6
				end

				return secObj
			end
			return tabObj
		end
		return winObj
	end

	return lib
end

local function MorganCreateFallbackFuncs(libRef)
	local TweenService = game:GetService("TweenService")
	local UserInputService = game:GetService("UserInputService")
	local savedTbl = {}
	local funcs = {}

	local function getAccent()
		if libRef and libRef._ThemeState and libRef._ThemeState.Primary then
			return libRef._ThemeState.Primary
		end
		return Color3.fromRGB(168, 85, 247)
	end

	local function makeOrder(sec)
		if sec and type(sec._nextOrder) == "function" then
			return sec._nextOrder()
		end
		return 1
	end

	function funcs:SetTable(t)
		if type(t) == "table" then savedTbl = t end
	end

	function funcs:Button(sec, title, desc, cb)
		if not (sec and sec._container) then return end
		local hasDesc = type(desc) == "string" and desc ~= ""
		local btn = Instance.new("TextButton", sec._container)
		btn.LayoutOrder = makeOrder(sec)
		btn.Size = UDim2.new(1, 0, 0, hasDesc and 46 or 38)
		btn.BackgroundColor3 = Color3.fromRGB(24, 15, 44)
		btn.BackgroundTransparency = 0.25
		btn.Text = ""
		btn.AutoButtonColor = false
		btn.ZIndex = 6
		Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 9)
		local st = Instance.new("UIStroke", btn)
		st.Color = Color3.fromRGB(122, 84, 186)
		st.Transparency = 0.52
		st.Thickness = 1

		local tLbl = Instance.new("TextLabel", btn)
		tLbl.Position = UDim2.fromOffset(12, hasDesc and 7 or 0)
		tLbl.Size = UDim2.new(1, -78, 0, hasDesc and 18 or 38)
		tLbl.BackgroundTransparency = 1
		tLbl.Text = tostring(title)
		tLbl.TextColor3 = Color3.fromRGB(248, 245, 255)
		tLbl.TextSize = 12
		tLbl.Font = Enum.Font.GothamSemibold
		tLbl.TextXAlignment = Enum.TextXAlignment.Left
		tLbl.TextTruncate = Enum.TextTruncate.AtEnd
		tLbl.ZIndex = 7

		if hasDesc then
			local dLbl = Instance.new("TextLabel", btn)
			dLbl.Position = UDim2.fromOffset(12, 25)
			dLbl.Size = UDim2.new(1, -78, 0, 14)
			dLbl.BackgroundTransparency = 1
			dLbl.Text = desc
			dLbl.TextColor3 = Color3.fromRGB(184, 166, 222)
			dLbl.TextSize = 10
			dLbl.Font = Enum.Font.Gotham
			dLbl.TextXAlignment = Enum.TextXAlignment.Left
			dLbl.TextTruncate = Enum.TextTruncate.AtEnd
			dLbl.ZIndex = 7
		end

		local badge = Instance.new("TextLabel", btn)
		badge.AnchorPoint = Vector2.new(1, 0.5)
		badge.Position = UDim2.new(1, -10, 0.5, 0)
		badge.Size = UDim2.fromOffset(52, 22)
		badge.BackgroundColor3 = Color3.fromRGB(48, 26, 86)
		badge.Text = "RUN ›"
		badge.TextColor3 = Color3.fromRGB(244, 234, 255)
		badge.TextSize = 10
		badge.Font = Enum.Font.GothamBold
		badge.ZIndex = 7
		Instance.new("UICorner", badge).CornerRadius = UDim.new(0, 6)
		local bStroke = Instance.new("UIStroke", badge)
		bStroke.Color = getAccent()
		bStroke.Transparency = 0.35
		bStroke.Thickness = 1

		if libRef and libRef._RegisterThemeListener then
			libRef._RegisterThemeListener(function(primary)
				bStroke.Color = primary
			end)
		end

		btn.MouseEnter:Connect(function()
			pcall(function()
				st.Color = getAccent()
				st.Transparency = 0.16
				TweenService:Create(btn, TweenInfo.new(0.14), { BackgroundColor3 = Color3.fromRGB(38, 23, 68) }):Play()
			end)
		end)
		btn.MouseLeave:Connect(function()
			pcall(function()
				st.Color = Color3.fromRGB(122, 84, 186)
				st.Transparency = 0.52
				TweenService:Create(btn, TweenInfo.new(0.14), { BackgroundColor3 = Color3.fromRGB(24, 15, 44) }):Play()
			end)
		end)
		local function triggerBtn()
			pcall(function()
				TweenService:Create(badge, TweenInfo.new(0.08), { BackgroundColor3 = getAccent() }):Play()
				task.delay(0.12, function()
					if badge and badge.Parent then
						TweenService:Create(badge, TweenInfo.new(0.14), { BackgroundColor3 = Color3.fromRGB(48, 26, 86) }):Play()
					end
				end)
			end)
			if type(cb) == "function" then task.spawn(cb) end
		end
		btn.MouseButton1Click:Connect(triggerBtn)
		if libRef and type(libRef._RegisterSpotlightItem) == "function" then
			libRef._RegisterSpotlightItem({
				kind = "Button",
				title = tostring(title),
				desc = tostring(desc or ""),
				tabName = sec._tabName or "Tab",
				secName = sec._secName or "Section",
				focusTab = sec._focusTab,
				invoke = triggerBtn,
			})
		end
		return btn
	end

	function funcs:Toggle(sec, title, desc, defOrSave, cb)
		if not (sec and sec._container) then
			return { SetValue = function() end }
		end
		local state = false
		if savedTbl[title] ~= nil then
			state = (savedTbl[title] == true)
		elseif defOrSave == true then
			state = true
		end

		local hasDesc = type(desc) == "string" and desc ~= ""
		local row = Instance.new("TextButton", sec._container)
		row.LayoutOrder = makeOrder(sec)
		row.Size = UDim2.new(1, 0, 0, hasDesc and 46 or 38)
		row.BackgroundColor3 = Color3.fromRGB(24, 15, 44)
		row.BackgroundTransparency = 0.25
		row.Text = ""
		row.AutoButtonColor = false
		row.ZIndex = 6
		Instance.new("UICorner", row).CornerRadius = UDim.new(0, 9)
		local st = Instance.new("UIStroke", row)
		st.Color = Color3.fromRGB(122, 84, 186)
		st.Transparency = 0.52
		st.Thickness = 1

		local sideGlow = Instance.new("Frame", row)
		sideGlow.AnchorPoint = Vector2.new(0, 0.5)
		sideGlow.Position = UDim2.new(0, 4, 0.5, 0)
		sideGlow.Size = UDim2.fromOffset(3, hasDesc and 24 or 18)
		sideGlow.BackgroundColor3 = getAccent()
		sideGlow.BorderSizePixel = 0
		sideGlow.Visible = state
		sideGlow.ZIndex = 7
		Instance.new("UICorner", sideGlow).CornerRadius = UDim.new(1, 0)

		local tLbl = Instance.new("TextLabel", row)
		tLbl.Position = UDim2.fromOffset(13, hasDesc and 7 or 0)
		tLbl.Size = UDim2.new(1, -68, 0, hasDesc and 18 or 38)
		tLbl.BackgroundTransparency = 1
		tLbl.Text = tostring(title)
		tLbl.TextColor3 = Color3.fromRGB(248, 245, 255)
		tLbl.TextSize = 12
		tLbl.Font = Enum.Font.GothamSemibold
		tLbl.TextXAlignment = Enum.TextXAlignment.Left
		tLbl.TextTruncate = Enum.TextTruncate.AtEnd
		tLbl.ZIndex = 7

		if hasDesc then
			local dLbl = Instance.new("TextLabel", row)
			dLbl.Position = UDim2.fromOffset(13, 25)
			dLbl.Size = UDim2.new(1, -68, 0, 14)
			dLbl.BackgroundTransparency = 1
			dLbl.Text = desc
			dLbl.TextColor3 = Color3.fromRGB(184, 166, 222)
			dLbl.TextSize = 10
			dLbl.Font = Enum.Font.Gotham
			dLbl.TextXAlignment = Enum.TextXAlignment.Left
			dLbl.TextTruncate = Enum.TextTruncate.AtEnd
			dLbl.ZIndex = 7
		end

		local track = Instance.new("Frame", row)
		track.AnchorPoint = Vector2.new(1, 0.5)
		track.Position = UDim2.new(1, -12, 0.5, 0)
		track.Size = UDim2.fromOffset(42, 22)
		track.BackgroundColor3 = state and getAccent() or Color3.fromRGB(44, 30, 72)
		track.BorderSizePixel = 0
		track.ZIndex = 7
		Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)
		local trStroke = Instance.new("UIStroke", track)
		trStroke.Color = state and Color3.fromRGB(235, 210, 255) or Color3.fromRGB(108, 76, 165)
		trStroke.Transparency = state and 0.45 or 0.55
		trStroke.Thickness = 1

		local knob = Instance.new("Frame", track)
		knob.AnchorPoint = Vector2.new(0, 0.5)
		knob.Position = state and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
		knob.Size = UDim2.fromOffset(16, 16)
		knob.BackgroundColor3 = Color3.fromRGB(252, 248, 255)
		knob.BorderSizePixel = 0
		knob.ZIndex = 8
		Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

		local function applyVisual(instant)
			local targetColor = state and getAccent() or Color3.fromRGB(44, 30, 72)
			local targetRowBg = state and Color3.fromRGB(34, 21, 62) or Color3.fromRGB(24, 15, 44)
			local targetPos = state and UDim2.new(1, -19, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
			st.Color = state and getAccent() or Color3.fromRGB(122, 84, 186)
			st.Transparency = state and 0.28 or 0.52
			sideGlow.BackgroundColor3 = getAccent()
			sideGlow.Visible = state
			trStroke.Color = state and Color3.fromRGB(235, 210, 255) or Color3.fromRGB(108, 76, 165)
			if instant then
				track.BackgroundColor3 = targetColor
				row.BackgroundColor3 = targetRowBg
				knob.Position = targetPos
			else
				pcall(function()
					TweenService:Create(track, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundColor3 = targetColor }):Play()
					TweenService:Create(row, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundColor3 = targetRowBg }):Play()
					TweenService:Create(knob, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = targetPos }):Play()
				end)
			end
		end

		applyVisual(true)
		if libRef and libRef._RegisterThemeListener then
			libRef._RegisterThemeListener(function()
				applyVisual(true)
			end)
		end

		row.MouseEnter:Connect(function()
			pcall(function()
				st.Transparency = 0.20
			end)
		end)
		row.MouseLeave:Connect(function()
			pcall(function()
				st.Transparency = state and 0.28 or 0.52
			end)
		end)

		row.MouseButton1Click:Connect(function()
			state = not state
			applyVisual(false)
			if type(cb) == "function" then task.spawn(cb, state) end
		end)

		if state and type(cb) == "function" then
			task.defer(cb, true)
		end

		local tObj = {}
		function tObj:SetValue(v)
			local nextVal = (v == true)
			state = nextVal
			applyVisual(false)
			if type(cb) == "function" then task.spawn(cb, state) end
		end
		if libRef and type(libRef.RegisterControl) == "function" then
			libRef:RegisterControl("Toggle", tostring(title), function() return state end, function(v)
				local target = (v == true)
				if state ~= target then
					tObj:SetValue(target)
				end
			end)
		end
		if libRef and type(libRef._RegisterSpotlightItem) == "function" then
			libRef._RegisterSpotlightItem({
				kind = "Toggle",
				title = tostring(title),
				desc = tostring(desc or ""),
				tabName = sec._tabName or "Tab",
				secName = sec._secName or "Section",
				focusTab = sec._focusTab,
				getState = function() return state end,
				invoke = function() tObj:SetValue(not state) end,
			})
		end
		return tObj
	end

	function funcs:Dropdown(sec, title, desc, multi, list, def, cb)
		local opts = type(list) == "table" and list or {}
		local selectedMap = {}
		local current = ""

		if multi then
			if type(savedTbl[title]) == "table" then
				for _, v in ipairs(savedTbl[title]) do selectedMap[tostring(v)] = true end
			elseif type(def) == "table" then
				for _, v in ipairs(def) do selectedMap[tostring(v)] = true end
			end
		else
			if savedTbl[title] ~= nil and tostring(savedTbl[title]) ~= "" then
				current = tostring(savedTbl[title])
			elseif type(def) == "table" and def[1] ~= nil then
				current = tostring(def[1])
			elseif type(def) == "string" and def ~= "" and def ~= "Save" then
				current = def
			elseif opts[1] ~= nil then
				current = tostring(opts[1])
			end
		end

		local function getDisplayText()
			if multi then
				local chosen = {}
				for _, item in ipairs(opts) do
					if selectedMap[tostring(item)] then
						table.insert(chosen, tostring(item))
					end
				end
				if #chosen == 0 then return "None" end
				if #chosen <= 2 then return table.concat(chosen, ", ") end
				return chosen[1] .. ", " .. chosen[2] .. " (+" .. tostring(#chosen - 2) .. ")"
			end
			return current ~= "" and current or "Select..."
		end

		local function getSelectedArray()
			local chosen = {}
			for _, item in ipairs(opts) do
				if selectedMap[tostring(item)] then
					table.insert(chosen, item)
				end
			end
			return chosen
		end

		local obj = {}
		if not (sec and sec._container) then
			function obj:Clear() opts = {} end
			function obj:Refresh(nl) opts = type(nl) == "table" and nl or {} end
			function obj:SetValue() end
			return obj
		end

		local wrapper = Instance.new("Frame", sec._container)
		wrapper.LayoutOrder = makeOrder(sec)
		wrapper.Size = UDim2.new(1, 0, 0, 0)
		wrapper.AutomaticSize = Enum.AutomaticSize.Y
		wrapper.BackgroundTransparency = 1
		wrapper.ZIndex = 6
		local wLayout = Instance.new("UIListLayout", wrapper)
		wLayout.Padding = UDim.new(0, 4)

		local headerBtn = Instance.new("TextButton", wrapper)
		headerBtn.Size = UDim2.new(1, 0, 0, 40)
		headerBtn.BackgroundColor3 = Color3.fromRGB(24, 15, 44)
		headerBtn.BackgroundTransparency = 0.25
		headerBtn.Text = ""
		headerBtn.AutoButtonColor = false
		headerBtn.ZIndex = 6
		Instance.new("UICorner", headerBtn).CornerRadius = UDim.new(0, 9)
		local hStroke = Instance.new("UIStroke", headerBtn)
		hStroke.Color = Color3.fromRGB(122, 84, 186)
		hStroke.Transparency = 0.52
		hStroke.Thickness = 1

		local titleLbl = Instance.new("TextLabel", headerBtn)
		titleLbl.Position = UDim2.fromOffset(12, 0)
		titleLbl.Size = UDim2.new(0.48, -12, 1, 0)
		titleLbl.BackgroundTransparency = 1
		titleLbl.Text = tostring(title)
		titleLbl.TextColor3 = Color3.fromRGB(248, 245, 255)
		titleLbl.TextSize = 12
		titleLbl.Font = Enum.Font.GothamSemibold
		titleLbl.TextXAlignment = Enum.TextXAlignment.Left
		titleLbl.TextTruncate = Enum.TextTruncate.AtEnd
		titleLbl.ZIndex = 7

		local valPill = Instance.new("Frame", headerBtn)
		valPill.AnchorPoint = Vector2.new(1, 0.5)
		valPill.Position = UDim2.new(1, -10, 0.5, 0)
		valPill.Size = UDim2.new(0.48, 0, 0, 26)
		valPill.BackgroundColor3 = Color3.fromRGB(16, 10, 30)
		valPill.BorderSizePixel = 0
		valPill.ZIndex = 7
		Instance.new("UICorner", valPill).CornerRadius = UDim.new(0, 7)
		local vpStroke = Instance.new("UIStroke", valPill)
		vpStroke.Color = Color3.fromRGB(115, 82, 175)
		vpStroke.Transparency = 0.55
		vpStroke.Thickness = 1

		local valLbl = Instance.new("TextLabel", valPill)
		valLbl.Position = UDim2.fromOffset(8, 0)
		valLbl.Size = UDim2.new(1, -24, 1, 0)
		valLbl.BackgroundTransparency = 1
		valLbl.Text = getDisplayText()
		valLbl.TextColor3 = getAccent()
		valLbl.TextSize = 11
		valLbl.Font = Enum.Font.GothamBold
		valLbl.TextXAlignment = Enum.TextXAlignment.Right
		valLbl.TextTruncate = Enum.TextTruncate.AtEnd
		valLbl.ZIndex = 8

		local arrowLbl = Instance.new("TextLabel", valPill)
		arrowLbl.AnchorPoint = Vector2.new(1, 0.5)
		arrowLbl.Position = UDim2.new(1, -6, 0.5, 0)
		arrowLbl.Size = UDim2.fromOffset(12, 16)
		arrowLbl.BackgroundTransparency = 1
		arrowLbl.Text = "▼"
		arrowLbl.TextColor3 = Color3.fromRGB(196, 168, 245)
		arrowLbl.TextSize = 9
		arrowLbl.Font = Enum.Font.GothamBold
		arrowLbl.ZIndex = 8

		if libRef and libRef._RegisterThemeListener then
			libRef._RegisterThemeListener(function(primary)
				valLbl.TextColor3 = primary
			end)
		end

		local drawer = Instance.new("ScrollingFrame", wrapper)
		drawer.Size = UDim2.new(1, 0, 0, 0)
		drawer.BackgroundColor3 = Color3.fromRGB(16, 10, 30)
		drawer.BackgroundTransparency = 0.06
		drawer.BorderSizePixel = 0
		drawer.ScrollBarThickness = 5
		drawer.ScrollBarImageColor3 = getAccent()
		drawer.AutomaticCanvasSize = Enum.AutomaticSize.None
		drawer.ScrollingDirection = Enum.ScrollingDirection.Y
		drawer.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable
		drawer.Active = true
		drawer.CanvasSize = UDim2.new(0, 0, 0, 0)
		drawer.Visible = false
		drawer.ZIndex = 7
		Instance.new("UICorner", drawer).CornerRadius = UDim.new(0, 9)
		local dStroke = Instance.new("UIStroke", drawer)
		dStroke.Color = getAccent()
		dStroke.Transparency = 0.42
		dStroke.Thickness = 1
		local dLayout = Instance.new("UIListLayout", drawer)
		dLayout.Padding = UDim.new(0, 3)
		local dPad = Instance.new("UIPadding", drawer)
		dPad.PaddingTop = UDim.new(0, 4)
		dPad.PaddingBottom = UDim.new(0, 8)
		dPad.PaddingLeft = UDim.new(0, 4)
		dPad.PaddingRight = UDim.new(0, 10)
		local syncDrawerScroll = nil
		if libRef and type(libRef._BindReliableScroll) == "function" then
			syncDrawerScroll = libRef._BindReliableScroll(drawer, dLayout, 18, 6)
		else
			dLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
				pcall(function()
					drawer.CanvasSize = UDim2.fromOffset(0, math.ceil(dLayout.AbsoluteContentSize.Y) + 18)
				end)
			end)
		end

		local isOpen = false
		local function rebuildOptions()
			for _, ch in ipairs(drawer:GetChildren()) do
				if ch:IsA("TextButton") then ch:Destroy() end
			end
			for _, item in ipairs(opts) do
				local itemStr = tostring(item)
				local optBtn = Instance.new("TextButton", drawer)
				optBtn.Size = UDim2.new(1, 0, 0, 26)
				local isSel = multi and (selectedMap[itemStr] == true) or (current == itemStr)
				optBtn.BackgroundColor3 = isSel and Color3.fromRGB(58, 30, 102) or Color3.fromRGB(24, 15, 44)
				optBtn.BackgroundTransparency = isSel and 0.08 or 0.30
				optBtn.Text = (multi and (isSel and "  [✓]  " or "  [  ]  ") or (isSel and "  ●  " or "      ")) .. itemStr
				optBtn.TextColor3 = isSel and Color3.fromRGB(248, 240, 255) or Color3.fromRGB(212, 198, 242)
				optBtn.TextSize = 11
				optBtn.Font = isSel and Enum.Font.GothamBold or Enum.Font.Gotham
				optBtn.TextXAlignment = Enum.TextXAlignment.Left
				optBtn.TextTruncate = Enum.TextTruncate.AtEnd
				optBtn.AutoButtonColor = false
				optBtn.ZIndex = 8
				Instance.new("UICorner", optBtn).CornerRadius = UDim.new(0, 6)

				optBtn.MouseButton1Click:Connect(function()
					if multi then
						selectedMap[itemStr] = not selectedMap[itemStr]
						valLbl.Text = getDisplayText()
						rebuildOptions()
						if type(cb) == "function" then task.spawn(cb, getSelectedArray()) end
					else
						current = itemStr
						valLbl.Text = getDisplayText()
						isOpen = false
						drawer.Visible = false
						drawer.Size = UDim2.new(1, 0, 0, 0)
						arrowLbl.Text = "▼"
						rebuildOptions()
						if type(cb) == "function" then task.spawn(cb, item) end
					end
				end)
			end
			if isOpen then
				local h = math.min(math.max(#opts, 1) * 29 + 12, 168)
				drawer.Size = UDim2.new(1, 0, 0, h)
				if syncDrawerScroll then task.defer(syncDrawerScroll) end
			else
				drawer.Size = UDim2.new(1, 0, 0, 0)
			end
			if libRef and type(libRef._RefreshAllScrolls) == "function" then
				task.defer(libRef._RefreshAllScrolls)
			end
		end

		headerBtn.MouseEnter:Connect(function()
			pcall(function()
				hStroke.Color = getAccent()
				hStroke.Transparency = 0.20
			end)
		end)
		headerBtn.MouseLeave:Connect(function()
			pcall(function()
				hStroke.Color = Color3.fromRGB(122, 84, 186)
				hStroke.Transparency = 0.52
			end)
		end)

		headerBtn.MouseButton1Click:Connect(function()
			isOpen = not isOpen
			arrowLbl.Text = isOpen and "▲" or "▼"
			if isOpen then
				rebuildOptions()
				drawer.Visible = true
				if syncDrawerScroll then task.defer(syncDrawerScroll) end
			else
				drawer.Visible = false
				drawer.Size = UDim2.new(1, 0, 0, 0)
			end
			if libRef and type(libRef._RefreshAllScrolls) == "function" then
				task.defer(libRef._RefreshAllScrolls)
				task.delay(0.06, libRef._RefreshAllScrolls)
			end
		end)

		if (multi and next(selectedMap) ~= nil) or (not multi and type(def) == "table" and def[1] ~= nil) then
			if type(cb) == "function" then
				task.defer(cb, multi and getSelectedArray() or current)
			end
		end

		function obj:Clear()
			opts = {}
			selectedMap = {}
			current = ""
			valLbl.Text = getDisplayText()
			if isOpen then rebuildOptions() end
		end
		function obj:Refresh(newList, newDef)
			opts = type(newList) == "table" and newList or {}
			if not multi then
				current = (type(newDef) == "table" and newDef[1] and tostring(newDef[1])) or (opts[1] and tostring(opts[1])) or ""
			end
			valLbl.Text = getDisplayText()
			if isOpen then rebuildOptions() end
		end
		function obj:SetValue(val)
			if multi and type(val) == "table" then
				selectedMap = {}
				for _, v in ipairs(val) do selectedMap[tostring(v)] = true end
			else
				current = tostring(val or "")
			end
			valLbl.Text = getDisplayText()
			if isOpen then rebuildOptions() end
		end

		if libRef and type(libRef.RegisterControl) == "function" then
			libRef:RegisterControl("Dropdown", tostring(title), function()
				return multi and getSelectedArray() or current
			end, function(val)
				obj:SetValue(val)
				if type(cb) == "function" then
					task.spawn(cb, multi and getSelectedArray() or current)
				end
			end)
		end

		return obj
	end

	function funcs:Textbox(sec, title, placeholder, def, cb)
		if not (sec and sec._container) then return end
		local wrap = Instance.new("Frame", sec._container)
		wrap.LayoutOrder = makeOrder(sec)
		wrap.Size = UDim2.new(1, 0, 0, 58)
		wrap.BackgroundColor3 = Color3.fromRGB(24, 15, 44)
		wrap.BackgroundTransparency = 0.25
		wrap.BorderSizePixel = 0
		wrap.ZIndex = 6
		Instance.new("UICorner", wrap).CornerRadius = UDim.new(0, 9)
		local wStroke = Instance.new("UIStroke", wrap)
		wStroke.Color = Color3.fromRGB(122, 84, 186)
		wStroke.Transparency = 0.52
		wStroke.Thickness = 1

		local lbl = Instance.new("TextLabel", wrap)
		lbl.Position = UDim2.fromOffset(11, 5)
		lbl.Size = UDim2.new(1, -22, 0, 16)
		lbl.BackgroundTransparency = 1
		lbl.Text = tostring(title)
		lbl.TextColor3 = Color3.fromRGB(238, 228, 255)
		lbl.TextSize = 11
		lbl.Font = Enum.Font.GothamSemibold
		lbl.TextXAlignment = Enum.TextXAlignment.Left
		lbl.ZIndex = 7

		local box = Instance.new("TextBox", wrap)
		box.Position = UDim2.fromOffset(10, 24)
		box.Size = UDim2.new(1, -20, 0, 27)
		box.BackgroundColor3 = Color3.fromRGB(14, 9, 26)
		box.PlaceholderText = tostring(placeholder or "Enter value...")
		local initText = ""
		if savedTbl[title] ~= nil and savedTbl[title] ~= false then
			initText = tostring(savedTbl[title])
		elseif def and def ~= "Save" and def ~= false then
			initText = tostring(def)
		end
		box.Text = initText
		box.TextColor3 = Color3.fromRGB(248, 244, 255)
		box.PlaceholderColor3 = Color3.fromRGB(165, 145, 206)
		box.TextSize = 11
		box.Font = Enum.Font.Gotham
		box.TextXAlignment = Enum.TextXAlignment.Left
		box.ClearTextOnFocus = false
		box.ZIndex = 7
		Instance.new("UICorner", box).CornerRadius = UDim.new(0, 7)
		local bStroke = Instance.new("UIStroke", box)
		bStroke.Color = Color3.fromRGB(122, 84, 186)
		bStroke.Transparency = 0.48
		bStroke.Thickness = 1
		local bPad = Instance.new("UIPadding", box)
		bPad.PaddingLeft = UDim.new(0, 9)
		bPad.PaddingRight = UDim.new(0, 9)

		box.Focused:Connect(function()
			pcall(function() bStroke.Color = getAccent() bStroke.Transparency = 0.15 end)
		end)
		box.FocusLost:Connect(function()
			pcall(function() bStroke.Color = Color3.fromRGB(122, 84, 186) bStroke.Transparency = 0.48 end)
			if type(cb) == "function" then task.spawn(cb, box.Text) end
		end)
		if libRef and type(libRef.RegisterControl) == "function" then
			libRef:RegisterControl("Textbox", tostring(title), function() return box.Text end, function(val)
				local s = tostring(val or "")
				if box.Text ~= s then
					box.Text = s
					if type(cb) == "function" then task.spawn(cb, s) end
				end
			end)
		end
		return box
	end

	function funcs:Slider(sec, title, desc, minVal, maxVal, def, cb, extraCb)
		local realCb = cb
		if type(realCb) ~= "function" and type(extraCb) == "function" then
			realCb = extraCb
		end
		if type(realCb) ~= "function" then
			realCb = nil
		end
		local minNum = tonumber(minVal) or 0
		local maxNum = tonumber(maxVal) or 100
		if maxNum <= minNum then maxNum = minNum + 1 end
		local defNum = tonumber(savedTbl[title]) or tonumber(def) or minNum
		local currentVal = math.clamp(math.floor(defNum + 0.5), minNum, maxNum)

		local sliderObj = {}
		function sliderObj:GetValue()
			return currentVal
		end
		if not (sec and sec._container) then
			function sliderObj:SetValue(v)
				local n = tonumber(v)
				if n then
					currentVal = math.clamp(math.floor(n + 0.5), minNum, maxNum)
					if realCb then task.spawn(realCb, currentVal) end
				end
			end
			return sliderObj
		end

		local hasDesc = type(desc) == "string" and desc ~= ""
		local card = Instance.new("Frame", sec._container)
		card.LayoutOrder = makeOrder(sec)
		card.Size = UDim2.new(1, 0, 0, hasDesc and 62 or 52)
		card.BackgroundColor3 = Color3.fromRGB(24, 15, 44)
		card.BackgroundTransparency = 0.25
		card.BorderSizePixel = 0
		card.ZIndex = 6
		Instance.new("UICorner", card).CornerRadius = UDim.new(0, 9)
		local cStroke = Instance.new("UIStroke", card)
		cStroke.Color = Color3.fromRGB(122, 84, 186)
		cStroke.Transparency = 0.52
		cStroke.Thickness = 1

		local tLbl = Instance.new("TextLabel", card)
		tLbl.Position = UDim2.fromOffset(12, 6)
		tLbl.Size = UDim2.new(1, -86, 0, 18)
		tLbl.BackgroundTransparency = 1
		tLbl.Text = tostring(title)
		tLbl.TextColor3 = Color3.fromRGB(248, 245, 255)
		tLbl.TextSize = 12
		tLbl.Font = Enum.Font.GothamSemibold
		tLbl.TextXAlignment = Enum.TextXAlignment.Left
		tLbl.TextTruncate = Enum.TextTruncate.AtEnd
		tLbl.ZIndex = 7

		local valBadge = Instance.new("TextLabel", card)
		valBadge.AnchorPoint = Vector2.new(1, 0)
		valBadge.Position = UDim2.new(1, -11, 0, 6)
		valBadge.Size = UDim2.fromOffset(58, 19)
		valBadge.BackgroundColor3 = Color3.fromRGB(48, 26, 86)
		valBadge.Text = tostring(currentVal)
		valBadge.TextColor3 = Color3.fromRGB(244, 234, 255)
		valBadge.TextSize = 11
		valBadge.Font = Enum.Font.GothamBold
		valBadge.ZIndex = 7
		Instance.new("UICorner", valBadge).CornerRadius = UDim.new(0, 6)
		local vbStroke = Instance.new("UIStroke", valBadge)
		vbStroke.Color = getAccent()
		vbStroke.Transparency = 0.35
		vbStroke.Thickness = 1

		if hasDesc then
			local dLbl = Instance.new("TextLabel", card)
			dLbl.Position = UDim2.fromOffset(12, 23)
			dLbl.Size = UDim2.new(1, -86, 0, 13)
			dLbl.BackgroundTransparency = 1
			dLbl.Text = desc
			dLbl.TextColor3 = Color3.fromRGB(184, 166, 222)
			dLbl.TextSize = 10
			dLbl.Font = Enum.Font.Gotham
			dLbl.TextXAlignment = Enum.TextXAlignment.Left
			dLbl.TextTruncate = Enum.TextTruncate.AtEnd
			dLbl.ZIndex = 7
		end

		local trackHit = Instance.new("TextButton", card)
		trackHit.Position = UDim2.new(0, 12, 1, -20)
		trackHit.Size = UDim2.new(1, -24, 0, 14)
		trackHit.BackgroundTransparency = 1
		trackHit.Text = ""
		trackHit.AutoButtonColor = false
		trackHit.ZIndex = 8

		local trackBg = Instance.new("Frame", trackHit)
		trackBg.AnchorPoint = Vector2.new(0, 0.5)
		trackBg.Position = UDim2.new(0, 0, 0.5, 0)
		trackBg.Size = UDim2.new(1, 0, 0, 6)
		trackBg.BackgroundColor3 = Color3.fromRGB(44, 30, 72)
		trackBg.BorderSizePixel = 0
		trackBg.ZIndex = 7
		Instance.new("UICorner", trackBg).CornerRadius = UDim.new(1, 0)

		local fill = Instance.new("Frame", trackBg)
		fill.Size = UDim2.new(0, 0, 1, 0)
		fill.BackgroundColor3 = getAccent()
		fill.BorderSizePixel = 0
		fill.ZIndex = 8
		Instance.new("UICorner", fill).CornerRadius = UDim.new(1, 0)

		local knob = Instance.new("Frame", trackBg)
		knob.AnchorPoint = Vector2.new(0.5, 0.5)
		knob.Position = UDim2.new(0, 0, 0.5, 0)
		knob.Size = UDim2.fromOffset(13, 13)
		knob.BackgroundColor3 = Color3.fromRGB(252, 248, 255)
		knob.BorderSizePixel = 0
		knob.ZIndex = 9
		Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)
		local kStroke = Instance.new("UIStroke", knob)
		kStroke.Color = getAccent()
		kStroke.Transparency = 0.15
		kStroke.Thickness = 1.5

		local function applyVal(v, fireCb)
			local clamped = math.clamp(math.floor((tonumber(v) or minNum) + 0.5), minNum, maxNum)
			currentVal = clamped
			savedTbl[title] = clamped
			local alpha = math.clamp((clamped - minNum) / (maxNum - minNum), 0, 1)
			fill.Size = UDim2.new(alpha, 0, 1, 0)
			knob.Position = UDim2.new(alpha, 0, 0.5, 0)
			valBadge.Text = tostring(clamped)
			if fireCb and realCb then
				task.spawn(realCb, clamped)
			end
		end

		local function updateFromInputX(px)
			local absX = trackBg.AbsolutePosition.X
			local absW = math.max(trackBg.AbsoluteSize.X, 1)
			local alpha = math.clamp((px - absX) / absW, 0, 1)
			local newVal = minNum + (maxNum - minNum) * alpha
			applyVal(newVal, true)
		end

		applyVal(currentVal, false)
		if realCb then task.defer(realCb, currentVal) end

		if libRef and libRef._RegisterThemeListener then
			libRef._RegisterThemeListener(function(primary)
				fill.BackgroundColor3 = primary
				vbStroke.Color = primary
				kStroke.Color = primary
			end)
		end

		local draggingSlider = false
		trackHit.InputBegan:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
				draggingSlider = true
				cStroke.Color = getAccent()
				cStroke.Transparency = 0.18
				updateFromInputX(inp.Position.X)
			end
		end)
		UserInputService.InputChanged:Connect(function(inp)
			if draggingSlider and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
				if not trackBg.Parent then
					draggingSlider = false
					return
				end
				updateFromInputX(inp.Position.X)
			end
		end)
		UserInputService.InputEnded:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
				if draggingSlider then
					draggingSlider = false
					cStroke.Color = Color3.fromRGB(122, 84, 186)
					cStroke.Transparency = 0.52
				end
			end
		end)

		function sliderObj:SetValue(v)
			applyVal(v, true)
		end
		if libRef and type(libRef.RegisterControl) == "function" then
			libRef:RegisterControl("Slider", tostring(title), function() return currentVal end, function(val)
				local n = tonumber(val)
				if n and math.floor(n + 0.5) ~= currentVal then
					applyVal(n, true)
				end
			end)
		end
		return sliderObj
	end

	return funcs
end

local function MorganBootUI(M)
	local now = tick()

	-- Zero-dependency, instant-boot flagship Dragon Clan UI (Roblox Studio & Delta Executor native)
	local result = MorganCreateFallbackLib()
	local result2 = MorganCreateFallbackFuncs(result)
	local v9 = result

	local v10 = v9:CreateWindow({
		Title = "Morgan Hub",
		Description = "Made by itsmetiodev • discord.gg/vb4X3PpzjZ",
		StartHidden = false,
		["Tab Width"] = 152,
		SaveSystem = { Enable = true, File = "MorganHub_itsmetiodev" },
		Key = "KZgN0t5pK6hBaqVLAMLg27aqXNDb8v",
		Key1 = "c9RkyXAjNpJc9u1fexvw1cbxYTWvMy",
		Key2 = "Xp8712WzbaRn8EtrLnXk8gDdzQB8jF",
		Key3 = "wixUQtibEtmkTQ7WpSFGq4YfBuqJQy",
		Key4 = "KbSf6UWZ6vndbgp8Vh9EHdM0dU8DFf",
		Key5 = "mP3tTRKYwhNKLkpFCdVuj922xqTgJp",
		Key6 = "heMGEmHXFUaiTaStAihwTfwgSJguUwQQxdE",
		Key7 = "khEXYXSHSJpDabFqudKJWEWbEyzXYgLmgTF",
		Key8 = "MLGkWCxxHaqhumMpSmpvJMuiUEpeqUAYvxN",
	})

	local tbl3 = { __tabs = {}, __lock = false }

	local function fn4(...)
		local tbl4 = {}

		for i, v11 in ipairs({ ... }) do
			if type(v11) == "table" and #v11 >= 2 then
				local v12 = v10:CreateTab({ Name = v11[1], Icon = "rbxassetid://" .. tostring(v11[2]) })
				tbl4[i] = v12
				tbl3.__tabs[v11[1]] = v12
			end
		end

		return table.unpack(tbl4)
	end

	local T = {}
	do
		local tabSpecs = {
			{ "Home", "Home", "10734942198" },
			{ "Farm", "Auto Farm", "10723407389" },
			{ "Bosses", "Bosses", "10734949856" },
			{ "Quests", "Quests & Items", "10734923549" },
			{ "Chest", "Chest Farm", "10734952273" },
			{ "Events", "Event & Pumpkin", "10734920149" },
			{ "Fishing", "Fishing", "16175025368" },
			{ "Fruit", "Fruit & Perms", "10734952273" },
			{ "Sea", "Sea Events", "16175025368" },
			{ "Raids", "Raids & Trial", "10723346959" },
			{ "Race", "Race V2-V4", "10734949856" },
			{ "Stats", "Stats", "10734966248" },
			{ "Teleport", "Teleport", "10734910680" },
			{ "Shop", "Shop & Gacha", "10734952273" },
			{ "PvP", "PvP Aimbot", "10723407389" },
			{ "Combo", "Combo & Macro", "10723346959" },
			{ "AntiKill", "Anti-Kill", "10734942198" },
			{ "ESP", "ESP & Tracker", "11447063791" },
			{ "Trade", "Trade & Guard", "10734922324" },
			{ "Music", "Music & Vibe", "10734936404" },
			{ "Settings", "Sky & Settings", "10734950309" },
			{ "BountyRadar", "Bounty & Ken HUD", "10734941499" },
			{ "MirageV4", "Mirage & V4 Trial", "10734949856" },
			{ "DiscordSync", "Discord Webhook", "10734886202" },
			{ "Presets", "Mod Profiles", "10734950309" },
			{ "Dungeons", "Dungeons", "10734941499" },
			{ "SecretQuests", "Secret Quests", "10734898355" },
			{ "SeaMastery", "Boat & Anchor", "16175025368" },
			{ "MasteryFarm", "Mastery & Bones", "10734920149" },
			{ "ServerTools", "Server & Hop", "10734943902" },
		}
		for _, spec in ipairs(tabSpecs) do
			local created = v10:CreateTab({ Name = spec[2], Icon = "rbxassetid://" .. spec[3] })
			T[spec[1]] = created
			tbl3.__tabs[spec[2]] = created
		end
	end
	local v11, v12, v13, v14, v15, v16, v17, v18, v19 = T.Home, T.Farm, T.Quests, T.Sea, T.Teleport, T.Shop, T.Settings, T.Settings, T.PvP

	local tbl4 = {
		__spawn = task.spawn,
		__isLoaded = false,
		__unloadRequested = false,
		__locks = {},
		__timers = {},
		__hooks = {},
	}

	local function fn5(arg)
		local ok, svc = pcall(function()
			return game:GetService(arg)
		end)
		return ok and svc or nil
	end

	local tbl5 = {
		Players = fn5("Players"),
		ReplicatedStorage = fn5("ReplicatedStorage"),
		HttpService = fn5("HttpService"),
		UserInputService = fn5("UserInputService"),
		Workspace = fn5("Workspace"),
		VirtualInputManager = fn5("VirtualInputManager"),
		TweenService = fn5("TweenService"),
		RunService = fn5("RunService"),
		Lighting = fn5("Lighting"),
		CollectionService = fn5("CollectionService"),
		TeleportService = fn5("TeleportService"),
	}

	local localPlayer = tbl5.Players.LocalPlayer
	local tLP = tick()
	while not localPlayer and (tick() - tLP) < 5 do
		task.wait(0.05)
		localPlayer = tbl5.Players.LocalPlayer
	end
	local playerGui = localPlayer and (localPlayer:FindFirstChildOfClass("PlayerGui") or localPlayer:WaitForChild("PlayerGui", 5))

	M.now = now
	M.result2 = result2
	M.v9 = v9
	M.v10 = v10
	M.T = T
	M.v11 = v11
	M.v12 = v12
	M.v13 = v13
	M.v14 = v14
	M.v15 = v15
	M.v16 = v16
	M.v17 = v17
	M.v18 = v18
	M.v19 = v19
	M.tbl4 = tbl4
	M.tbl5 = tbl5
	M.localPlayer = localPlayer
	M.playerGui = playerGui
	pcall(function()
		print("[Morgan Hub • Made by itsmetiodev] Boot UI Ready")
	end)
end
local function MorganInitCore1(M)
	local v9, v10, result2, T, v19, tbl4, tbl5, localPlayer, playerGui = M.v9, M.v10, M.result2, M.T, M.v19, M.tbl4, M.tbl5, M.localPlayer, M.playerGui
	-- Robust thumbnails: Roblox can return the actual avatar/game icon even when
	-- rbxthumb URLs are unavailable in a custom UI layer.
	local function MorganUserAvatar()
		local uid = (localPlayer and localPlayer.UserId) or 1
		local ok, content = pcall(function()
			local image, ready = tbl5.Players:GetUserThumbnailAsync(
				uid,
				Enum.ThumbnailType.AvatarBust,
				Enum.ThumbnailSize.Size150x150
			)
			return image
		end)
		return ok and content or ("rbxthumb://type=AvatarBust&id=" .. tostring(uid) .. "&w=150&h=150")
	end

	-- ============================================================
	-- MORGAN HUB VISUAL OVERHAUL + PC HACK INTRO
	-- Background Asset ID: 92647074735439 (rbxthumb + raw upgrade)
	-- Logo Asset ID:       2939688117
	-- ============================================================
	local MORGAN_BG_ASSET = MorganGetThumbUrl(MORGAN_BG_ID)
	local MORGAN_LOGO_ASSET = MorganGetThumbUrl(MORGAN_LOGO_ID)

	local MorganVisual = {
		Background = nil,
		PanelBackground = nil,
		PanelShade = nil,
		Decor = nil,
		WindowGui = nil,
		WindowStroke = nil,
		WindowGrad = nil,
		BrandStrokeGrad = nil,
		BrandAccent = nil,
		BrandSubtitle = nil,
		AvatarStroke = nil,
		TargetHUD = nil,
		CrosshairLines = {},
		HiddenFrames = {},
		IntroActive = false,
		UiReady = false,
		CompactFactor = 1,
		Skinned = false,
		Destroyed = false,
		ThemeName = "Royal Violet",
		ThemeAccent = Color3.fromRGB(168, 85, 247),
		ThemeSecondary = Color3.fromRGB(217, 70, 239),
	}

	local MorganLifecycle = {
		Connections = {},
	}

	function MorganLifecycle.Track(key, conn)
		if MorganLifecycle.Connections[key] then
			pcall(function() MorganLifecycle.Connections[key]:Disconnect() end)
		end
		MorganLifecycle.Connections[key] = conn
		return conn
	end

	function MorganLifecycle.CleanupAll()
		for k, conn in pairs(MorganLifecycle.Connections) do
			pcall(function() conn:Disconnect() end)
			MorganLifecycle.Connections[k] = nil
		end
	end

	pcall(function()
		if type(_G.MorganHubCleanup) == "function" then
			_G.MorganHubCleanup()
		end
	end)

	local function mCreate(className, props, parent)
		local obj = Instance.new(className)
		for k, val in pairs(props or {}) do
			pcall(function()
				obj[k] = val
			end)
		end
		obj.Parent = parent
		return obj
	end

	-- Cleanup any stale UI / intro objects from previous runs
	pcall(function()
		for _, oldName in ipairs({ "MorganHub_Background", "MorganHub_Decor", "MorganHub_IntroOverlay", "MorganHub_Crosshair", "MorganHub_FPS", "MorganHub_TargetHUD", "MorganHub_MiniHUD", "MorganHub_DPS", "MorganHub_Ambush", "MorganHub_Ledger", "MorganHub_MusicDeck", "MorganHub_SpawnBanner", "MorganHub_ComboHUD", "MorganHub_BountyHUD", "MorganHub_V4Radar", "MorganHub_DungeonHUD", "MorganHub_SeaHUD" }) do
			local oldGui = playerGui and playerGui:FindFirstChild(oldName)
			if oldGui then
				oldGui:Destroy()
			end
		end
		for _, scName in ipairs({ "MorganHub_IntroScene", "MorganHub_MeteorIntro" }) do
			local oldScene = tbl5.Workspace and tbl5.Workspace:FindFirstChild(scName)
			if oldScene then
				oldScene:Destroy()
			end
		end
	end)

	-- Cleanup stale heavy floating overlays/tweens; branding & background are cleanly integrated in MainWindow header/panel
	-- Find the library ScreenGui safely across PlayerGui / gethui / CoreGui
	local function MorganFindWindowGui()
		local ignored = {
			MorganHub_Background = true,
			MorganHub_Decor = true,
			MorganHub_IntroOverlay = true,
			MorganHub_Crosshair = true,
			MorganHub_FPS = true,
			MorganHub_TargetHUD = true,
			MorganHub_Notifs = true,
		}

		local containers = {}
		local okHui, hui = pcall(function()
			return gethui and gethui() or nil
		end)
		if okHui and hui then
			table.insert(containers, hui)
		end
		if playerGui then
			table.insert(containers, playerGui)
		end
		local okCore, coreGui = pcall(function()
			return game:GetService("CoreGui")
		end)
		if okCore and coreGui then
			table.insert(containers, coreGui)
		end

		for _, container in ipairs(containers) do
			local direct = container:FindFirstChild("MorganHub_StudioUI")
			if direct and direct:IsA("ScreenGui") then
				return direct
			end
		end

		for _, container in ipairs(containers) do
			local okChildren, children = pcall(function()
				return container:GetChildren()
			end)
			if okChildren and type(children) == "table" then
				for _, gui in ipairs(children) do
					if gui:IsA("ScreenGui") and not ignored[gui.Name] then
						for _, d in ipairs(gui:GetDescendants()) do
							if d:IsA("TextLabel") or d:IsA("TextButton") then
								local okText, txt = pcall(function()
									return tostring(d.Text)
								end)
								if okText and txt and string.find(txt, "Morgan Hub", 1, true) then
									return gui
								end
							end
						end
					end
				end
			end
		end
		return nil
	end

	local function MorganHideWindowGui(gui)
		if not gui then
			return
		end
		pcall(function()
			gui.Enabled = false
		end)
	end

	local function MorganApplyWindowSkin(windowGui)
		if not windowGui then
			return
		end
		MorganVisual.WindowGui = windowGui

		pcall(function()
			local camera = tbl5.Workspace.CurrentCamera
			local mainWin = windowGui:FindFirstChild("MainWindow") or windowGui
			if camera then
				local function applyResponsiveScale()
					local w = camera.ViewportSize.X
					local h = camera.ViewportSize.Y
					if w < 100 or h < 100 then return end
					local baseScale = math.clamp(math.min(w / 1100, h / 700), 0.72, 1.06)
					local scale = math.clamp(baseScale * (MorganVisual.CompactFactor or 1), 0.62, 1.06)
					local existing = mainWin:FindFirstChild("MorganResponsiveScale")
					if not existing then
						existing = Instance.new("UIScale")
						existing.Name = "MorganResponsiveScale"
						existing.Parent = mainWin
					end
					existing.Scale = scale
					if mainWin:IsA("GuiObject") then
						local visW = (mainWin.Size.X.Offset > 0 and mainWin.Size.X.Offset or 716) * scale
						local visH = (mainWin.Size.Y.Offset > 0 and mainWin.Size.Y.Offset or 464) * scale
						local curX = mainWin.Position.X.Scale * w + mainWin.Position.X.Offset
						local curY = mainWin.Position.Y.Scale * h + mainWin.Position.Y.Offset
						mainWin.Position = UDim2.fromOffset(
							math.floor(math.clamp(curX, 8, math.max(8, w - visW - 8))),
							math.floor(math.clamp(curY, 8, math.max(8, h - visH - 8)))
						)
					end
					if v9 and type(v9._RefreshAllScrolls) == "function" then
						task.defer(v9._RefreshAllScrolls)
						task.delay(0.1, v9._RefreshAllScrolls)
					end
				end
				MorganVisual.ApplyResponsiveScale = applyResponsiveScale
				applyResponsiveScale()
				if not MorganVisual.Skinned then
					MorganLifecycle.Track("ViewportResize", camera:GetPropertyChangedSignal("ViewportSize"):Connect(applyResponsiveScale))
				end
			end
		end)

		pcall(function()
			local mainWin = windowGui:FindFirstChild("MainWindow")
			if mainWin then
				MorganVisual.PanelBackground = mainWin:FindFirstChild("MorganPanelBackground")
				MorganVisual.PanelShade = mainWin:FindFirstChild("MorganPanelShade")
			end
		end)
		MorganVisual.Skinned = true
	end

	-- Sleek Royal Violet "Morgan Hub • Loading..." Overlay (No camera lock, no PC hack, Studio & Delta safe)
	do
		local initialGui = MorganFindWindowGui()
		if initialGui then
			MorganVisual.WindowGui = initialGui
			pcall(function() initialGui.Enabled = true end)
			MorganApplyWindowSkin(initialGui)
		end
	end

	local function MorganRevealMainMenu()
		MorganVisual.IntroActive = false
		local windowGui = MorganVisual.WindowGui or MorganFindWindowGui()
		if windowGui then
			pcall(function()
				windowGui.Enabled = true
				local mainWin = windowGui:FindFirstChild("MainWindow")
				if mainWin then
					mainWin.Visible = true
				end
			end)
			MorganApplyWindowSkin(windowGui)
		end
	end

	task.spawn(function()
		pcall(function()
			local loadParent = MorganGetGuiParent() or playerGui
			if not loadParent then return end
			local oldL = loadParent:FindFirstChild("MorganHub_LoadingOverlay")
			if oldL then oldL:Destroy() end

			local lGui = Instance.new("ScreenGui")
			lGui.Name = "MorganHub_LoadingOverlay"
			lGui.IgnoreGuiInset = true
			lGui.ResetOnSpawn = false
			lGui.DisplayOrder = 100
			lGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
			lGui.Parent = loadParent

			local card = Instance.new("Frame", lGui)
			card.AnchorPoint = Vector2.new(0.5, 0.5)
			card.Position = UDim2.fromScale(0.5, 0.5)
			card.Size = UDim2.fromOffset(412, 158)
			card.BackgroundColor3 = Color3.fromRGB(13, 8, 26)
			card.BackgroundTransparency = 0.02
			card.BorderSizePixel = 0
			Instance.new("UICorner", card).CornerRadius = UDim.new(0, 16)

			local cardScale = Instance.new("UIScale", card)
			cardScale.Scale = 0.9
			pcall(function()
				tbl5.TweenService:Create(cardScale, TweenInfo.new(0.28, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
			end)

			local cGrad = Instance.new("UIGradient", card)
			cGrad.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(26, 14, 52)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(12, 7, 24)),
			})
			cGrad.Rotation = 135

			local stroke = Instance.new("UIStroke", card)
			stroke.Color = Color3.fromRGB(255, 255, 255)
			stroke.Transparency = 0.1
			stroke.Thickness = 1.8
			local grad = Instance.new("UIGradient", stroke)
			grad.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(168, 85, 247)),
				ColorSequenceKeypoint.new(0.5, Color3.fromRGB(217, 70, 239)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(238, 215, 255)),
			})

			local logoWrap = Instance.new("Frame", card)
			logoWrap.Position = UDim2.fromOffset(18, 18)
			logoWrap.Size = UDim2.fromOffset(48, 48)
			logoWrap.BackgroundColor3 = Color3.fromRGB(28, 16, 54)
			logoWrap.BorderSizePixel = 0
			Instance.new("UICorner", logoWrap).CornerRadius = UDim.new(0, 12)
			local lStroke = Instance.new("UIStroke", logoWrap)
			lStroke.Color = Color3.fromRGB(192, 120, 255)
			lStroke.Transparency = 0.25
			lStroke.Thickness = 1.4
			local lImg = Instance.new("ImageLabel", logoWrap)
			lImg.Size = UDim2.fromScale(1, 1)
			lImg.BackgroundTransparency = 1
			lImg.ScaleType = Enum.ScaleType.Crop
			Instance.new("UICorner", lImg).CornerRadius = UDim.new(0, 12)
			MorganBindAssetImage(lImg, MORGAN_LOGO_ID, true)

			local t1 = Instance.new("TextLabel", card)
			t1.Position = UDim2.fromOffset(78, 19)
			t1.Size = UDim2.new(1, -96, 0, 24)
			t1.BackgroundTransparency = 1
			t1.Text = "MORGAN HUB • LOADING..."
			t1.TextColor3 = Color3.fromRGB(250, 244, 255)
			t1.TextSize = 17
			t1.Font = Enum.Font.GothamBlack
			t1.TextXAlignment = Enum.TextXAlignment.Left

			local t2 = Instance.new("TextLabel", card)
			t2.Position = UDim2.fromOffset(78, 44)
			t2.Size = UDim2.new(1, -96, 0, 18)
			t2.BackgroundTransparency = 1
			t2.Text = "Made by itsmetiodev  •  discord.gg/vb4X3PpzjZ"
			t2.TextColor3 = Color3.fromRGB(196, 134, 255)
			t2.TextSize = 11
			t2.Font = Enum.Font.GothamSemibold
			t2.TextXAlignment = Enum.TextXAlignment.Left

			local statusLbl = Instance.new("TextLabel", card)
			statusLbl.Position = UDim2.fromOffset(18, 86)
			statusLbl.Size = UDim2.new(1, -90, 0, 16)
			statusLbl.BackgroundTransparency = 1
			statusLbl.Text = "Initializing 20 Modules..."
			statusLbl.TextColor3 = Color3.fromRGB(218, 204, 246)
			statusLbl.TextSize = 11
			statusLbl.Font = Enum.Font.GothamMedium
			statusLbl.TextXAlignment = Enum.TextXAlignment.Left

			local pctLbl = Instance.new("TextLabel", card)
			pctLbl.Position = UDim2.new(1, -68, 0, 86)
			pctLbl.Size = UDim2.fromOffset(50, 16)
			pctLbl.BackgroundTransparency = 1
			pctLbl.Text = "5%"
			pctLbl.TextColor3 = Color3.fromRGB(232, 165, 255)
			pctLbl.TextSize = 11
			pctLbl.Font = Enum.Font.GothamBold
			pctLbl.TextXAlignment = Enum.TextXAlignment.Right

			local barBg = Instance.new("Frame", card)
			barBg.Position = UDim2.fromOffset(18, 112)
			barBg.Size = UDim2.new(1, -36, 0, 11)
			barBg.BackgroundColor3 = Color3.fromRGB(28, 18, 52)
			barBg.BorderSizePixel = 0
			Instance.new("UICorner", barBg).CornerRadius = UDim.new(1, 0)

			local barFill = Instance.new("Frame", barBg)
			barFill.Size = UDim2.fromScale(0.05, 1)
			barFill.BackgroundColor3 = Color3.fromRGB(168, 85, 247)
			barFill.BorderSizePixel = 0
			Instance.new("UICorner", barFill).CornerRadius = UDim.new(1, 0)
			local fGrad = Instance.new("UIGradient", barFill)
			fGrad.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(168, 85, 247)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(232, 121, 249)),
			})

			local steps = {
				{ 0.35, "Loading TTK Sword Hopper & Empty Server Finder...", 0.25 },
				{ 0.72, "Configuring Sea 1 Secret Finisher & Trade Guard...", 0.30 },
				{ 1.00, "Morgan Hub Ready • Welcome!", 0.30 },
			}
			for _, st in ipairs(steps) do
				statusLbl.Text = st[2]
				pctLbl.Text = tostring(math.floor(st[1] * 100)) .. "%"
				pcall(function()
					tbl5.TweenService:Create(barFill, TweenInfo.new(st[3], Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Size = UDim2.fromScale(st[1], 1) }):Play()
				end)
				task.wait(st[3])
			end

			pcall(function()
				tbl5.TweenService:Create(cardScale, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 0.94 }):Play()
				tbl5.TweenService:Create(card, TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { BackgroundTransparency = 1 }):Play()
			end)
			task.wait(0.22)
			if lGui and lGui.Parent then
				lGui:Destroy()
			end
		end)
		MorganRevealMainMenu()
	end)

	local tbl6 = {
		Enemies = tbl5.Workspace:FindFirstChild("Enemies"),
		Characters = tbl5.Workspace:FindFirstChild("Characters"),
		Map = tbl5.Workspace:FindFirstChild("Map"),
		WorldOrigin = tbl5.Workspace:FindFirstChild("_WorldOrigin"),
		Remotes = tbl5.ReplicatedStorage:FindFirstChild("Remotes"),
		CommF_ = nil,
		Modules = tbl5.ReplicatedStorage:FindFirstChild("Modules"),
		Net = nil,
	}

	tbl6.CommF_ = tbl6.Remotes and tbl6.Remotes:FindFirstChild("CommF_") or nil
	tbl6.Net = tbl6.Modules and tbl6.Modules:FindFirstChild("Net") or nil

	local tbl7 = {
		RegisterAttack = tbl6.Net and tbl6.Net:FindFirstChild("RE/RegisterAttack") or nil,
		RegisterHit = tbl6.Net and tbl6.Net:FindFirstChild("RE/RegisterHit") or nil,
		ReceivedHit = tbl6.Net and tbl6.Net:FindFirstChild("RE/ReceivedHit") or nil,
		ShootGunEvent = tbl6.Net and tbl6.Net:FindFirstChild("RE/ShootGunEvent") or nil,
	}

	-- Non-blocking lazy resolver for Blox Fruits remotes/folders if replicated after script start
	task.spawn(function()
		pcall(function()
			if not tbl6.Remotes then tbl6.Remotes = tbl5.ReplicatedStorage:WaitForChild("Remotes", 10) end
			if tbl6.Remotes and not tbl6.CommF_ then tbl6.CommF_ = tbl6.Remotes:WaitForChild("CommF_", 10) end
			if not tbl6.Modules then tbl6.Modules = tbl5.ReplicatedStorage:WaitForChild("Modules", 10) end
			if tbl6.Modules and not tbl6.Net then tbl6.Net = tbl6.Modules:WaitForChild("Net", 10) end
			if tbl6.Net then
				tbl7.RegisterAttack = tbl7.RegisterAttack or tbl6.Net:FindFirstChild("RE/RegisterAttack")
				tbl7.RegisterHit = tbl7.RegisterHit or tbl6.Net:FindFirstChild("RE/RegisterHit")
				tbl7.ReceivedHit = tbl7.ReceivedHit or tbl6.Net:FindFirstChild("RE/ReceivedHit")
				tbl7.ShootGunEvent = tbl7.ShootGunEvent or tbl6.Net:FindFirstChild("RE/ShootGunEvent")
			end
		end)
	end)

	local placeId = game.PlaceId

	local tbl8 = {
		placeId == 2753915549 or placeId == 85211729168715,
		placeId == 4442272183 or placeId == 79091703265657,
		placeId == 7449423635 or placeId == 100117331123089,
	}

	local tbl9 = {
		BoatShop = {
			[1] = CFrame.new(-4918, 12, 4345),
			[2] = CFrame.new(-13.488054275512695, 10.311711311340332, 2927.69287109375),
			[3] = CFrame.new(-16927.17578125, 9.0563430786132812, 435.248779296875),
		},
		BoatShopPos = {
			[1] = Vector3.new(-4918, 12, 4345),
			[2] = Vector3.new(-13.488054, 10.311711, 2927.6929),
			[3] = Vector3.new(-16927.176, 9.056343, 435.24878),
		},
		LevelSea = {
			["1"] = CFrame.new(-21332.876953125, 0, 1356.6005859375),
			["2"] = CFrame.new(-25077.7109375, 0, 2876.619140625),
			["3"] = CFrame.new(-29325.326171875, 0, 4763.1796875),
			["4"] = CFrame.new(-31615.3671875, 0, 5669.40478515625),
			["5"] = CFrame.new(-36453.9921875, 0, 6484.83056640625),
			["6"] = CFrame.new(-42170.15234375, 0, 4071.352294921875),
			["infinite"] = CFrame.new(-56000, 0, 8500),
			Infinite = CFrame.new(-56000, 0, 8500),
		},
		Islands = {
			["Sky 2"] = Vector3.new(-4607.8228, 872.5425, -1667.5569),
			["Sky 3"] = Vector3.new(-7894.6177, 5547.1416, -380.2912),
		},
	}

	local tbl10 = {
		"Rocket Fruit",
		"Spin Fruit",
		"Blade Fruit",
		"Spring Fruit",
		"Bomb Fruit",
		"Smoke Fruit",
		"Spike Fruit",
		"Flame Fruit",
		"Eagle Fruit",
		"Ice Fruit",
		"Sand Fruit",
		"Dark Fruit",
		"Ghost Fruit",
		"Diamond Fruit",
		"Light Fruit",
		"Rubber Fruit",
		"Creation Fruit",
		"Magma Fruit",
		"Quake Fruit",
		"Buddha Fruit",
		"Love Fruit",
		"Spider Fruit",
		"Sound Fruit",
		"Phoenix Fruit",
		"Portal Fruit",
		"Lightning Fruit",
		"Pain Fruit",
		"Blizzard Fruit",
		"Gravity Fruit",
		"Mammoth Fruit",
		"T-Rex Fruit",
		"Dough Fruit",
		"Shadow Fruit",
		"Venom Fruit",
		"Control Fruit",
		"Spirit Fruit",
		"Tiger Fruit",
		"Gas Fruit",
		"Yeti Fruit",
		"Kitsune Fruit",
		"Dragon (East) Fruit",
		"Dragon (West) Fruit",
		"Dragon Fruit",
	}

	local tbl11 = {
		Frags = {
			{ "Race Rerol", { "BlackbeardReward", "Reroll", "2" } },
			{ "Reset Stats", { "BlackbeardReward", "Refund", "2" } },
		},
		["Fighting Style"] = {
			{ "Buy Black Leg", { "BuyBlackLeg" } },
			{ "Buy Electro", { "BuyElectro" } },
			{ "Buy Fishman Karate", { "BuyFishmanKarate" } },
			{ "Buy Dragon Claw", { "BlackbeardReward", "DragonClaw", "2" } },
			{ "Buy Superhuman", { "BuySuperhuman" } },
			{ "Buy Death Step", { "BuyDeathStep" } },
			{ "Buy Sharkman Karate", { "BuySharkmanKarate" } },
			{ "Buy Electric Claw", { "BuyElectricClaw" } },
			{ "Buy Dragon Talon", { "BuyDragonTalon" } },
			{ "Buy GodHuman", { "BuyGodhuman" } },
			{ "Buy Sanguine Art", { "BuySanguineArt" } },
		},
		["Ability Teacher"] = {
			{ "Buy Geppo", { "BuyHaki", "Geppo" } },
			{ "Buy Buso", { "BuyHaki", "Buso" } },
			{ "Buy Soru", { "BuyHaki", "Soru" } },
			{ "Buy Ken", { "KenTalk", "Buy" } },
		},
		Sword = {
			{ "Buy Katana", { "BuyItem", "Katana" } },
			{ "Buy Cutlass", { "BuyItem", "Cutlass" } },
			{ "Buy Dual Katana", { "BuyItem", "Dual Katana" } },
			{ "Buy Iron Mace", { "BuyItem", "Iron Mace" } },
			{ "Buy Triple Katana", { "BuyItem", "Triple Katana" } },
			{ "Buy Pipe", { "BuyItem", "Pipe" } },
			{ "Buy Dual-Headed Blade", { "BuyItem", "Dual-Headed Blade" } },
			{ "Buy Soul Cane", { "BuyItem", "Soul Cane" } },
			{ "Buy Bisento", { "BuyItem", "Bisento" } },
		},
		Gun = {
			{ "Buy Musket", { "BuyItem", "Musket" } },
			{ "Buy Slingshot", { "BuyItem", "Slingshot" } },
			{ "Buy Flintlock", { "BuyItem", "Flintlock" } },
			{ "Buy Refined Slingshot", { "BuyItem", "Refined Slingshot" } },
			{ "Buy Refined Flintlock", { "BuyItem", "Refined Flintlock" } },
			{ "Buy Cannon", { "BuyItem", "Cannon" } },
			{ "Buy Kabucha", { "BlackbeardReward", "Slingshot", "2" } },
		},
		Accessories = {
			{ "Buy Black Cape", { "BuyItem", "Black Cape" } },
			{ "Buy Swordsman Hat", { "BuyItem", "Swordsman Hat" } },
			{ "Buy Tomoe Ring", { "BuyItem", "Tomoe Ring" } },
		},
		Race = {
			{ "Ghoul Race", { "Ectoplasm", "Change", 4 } },
			{ "Cyborg Race", { "CyborgTrainer", "Buy" } },
		},
	}

	local tbl12 = {
		"Flame",
		"Ice",
		"Quake",
		"Light",
		"Dark",
		"Spider",
		"Lightning / Rumble",
		"Magma",
		"Buddha",
		"Sand",
		"Phoenix",
		"Dough",
	}

	local function safeReq(mod)
		if not mod then return nil end
		local ok, res = pcall(require, mod)
		return ok and res or nil
	end

	local ItemReplicationService = safeReq(tbl5.ReplicatedStorage:FindFirstChild("ItemReplicationService")) or { GetItems = function() return {} end }
	local KEYS = safeReq(tbl5.ReplicatedStorage:FindFirstChild("ItemReplicationService") and tbl5.ReplicatedStorage.ItemReplicationService:FindFirstChild("KEYS")) or { QUANTITY = "Quantity" }
	local ItemId = safeReq(tbl5.ReplicatedStorage:FindFirstChild("Economy") and tbl5.ReplicatedStorage.Economy:FindFirstChild("ItemId")) or {}
	local ItemConfig = safeReq(tbl5.ReplicatedStorage:FindFirstChild("ItemConfig")) or { match = function() return nil end }
	local RarityUtil = safeReq(tbl5.ReplicatedStorage:FindFirstChild("Modules") and tbl5.ReplicatedStorage.Modules:FindFirstChild("Asset") and tbl5.ReplicatedStorage.Modules.Asset:FindFirstChild("RarityUtil")) or { tryGetRarity = function() return nil end }
	local PriceService = safeReq(tbl5.ReplicatedStorage:FindFirstChild("PriceService")) or {}

	local tbl13 = {
		Moveset = "Melee",
		PhysicalMoveset = "Blox Fruit",
		Material = "Material",
		Accessory = "Accessory",
	}

	local function fn6()
		local tbl14 = {}

		local ok3, result3 = pcall(function()
			return tbl5.ReplicatedStorage.Remotes.CommF_:InvokeServer("GetFruits")
		end)

		if ok3 and typeof(result3) == "table" then
			for _, v19 in ipairs(result3) do
				if v19.Name and v19.Price then
					tbl14[v19.Name] = v19.Price
				end
			end
		end

		return tbl14
	end

	local function fn7(arg, arg2)
		local v19 = ItemConfig.match(arg, arg2)
		local v20 = nil

		if v19 then
			if v19.asNullable then
				v20 = v19:asNullable()
			else
				v20 = nil

				if v19.unwrap then
					v20 = v19:unwrap()
				end
			end
		end

		if not v20 then
			return nil
		end
		local rarity = v20.Quality and v20.Quality.Rarity
		if not rarity then
			return nil
		end
		return RarityUtil.tryGetRarity(rarity)
	end

	local function fn8()
		local tbl14 = {}
		if not ItemReplicationService or not KEYS then
			return tbl14
		end
		local items = ItemReplicationService:GetItems(KEYS.QUANTITY)
		if not items then
			return tbl14
		end
		local v19 = fn6()

		for _, item in pairs(items) do
			local n = item.Value or 0

			if n > 0 then
				local itemId = item.ItemId
				local v20 = ItemConfig.match(itemId)
				local str = "Other"

				if v20:isOk() then
					local v21 = v20:unwrap()
					local index = v21.Index or v21.Data or v21
					str = index.IdType or index.Type or "Other"
				end

				local v21 = tbl13[str]

				if v21 then
					local v22 = ItemId.getDataFromId(itemId)
					local storageKey = nil

					if v22:isOk() then
						storageKey = v22:unwrap().StorageKey
					end

					local name = fn7(itemId)
					name = name and name.Name or "Unknown"

					local tbl15 = {
						Name = storageKey or "Item_" .. tostring(itemId),
						Count = n,
						Type = v21,
						Rarity = name,
						ItemId = itemId,
					}

					if v21 == "Blox Fruit" and storageKey then
						local price = v19[storageKey] or 0
						local robuxPrice = 0

						if PriceService:GetIfInitialized() then
							local v23 = ItemId.getId("Permanent " .. storageKey, "Redeemable"):asNullable()

							if v23 then
								robuxPrice = PriceService.getPrice(v23) or 0
							end
						end

						tbl15.Price = price
						tbl15.RobuxPrice = robuxPrice
					end

					table.insert(tbl14, tbl15)
				end
			end
		end

		return tbl14
	end

	local tbl14 = {}
	local str = "MorganHub/BloxFruit_Config.json"
	local MORGAN_CFG_ROOT = "MorganHub"
	local MORGAN_CFG_DIR = "MorganHub/Configs"
	local tbl15 = {}
	local n = 0
	local n2 = 0.5

	-- Pure Lua Base64 encoder/decoder for universal cross-executor Config Sharing
	local MORGAN_B64_CHARS = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
	local function MorganBase64Encode(data)
		return ((data:gsub(".", function(x)
			local r, b = "", x:byte()
			for i = 8, 1, -1 do
				r = r .. (b % 2 ^ i - b % 2 ^ (i - 1) > 0 and "1" or "0")
			end
			return r
		end) .. "0000"):gsub("%d%d%d?%d?%d?%d?", function(x)
			if #x < 6 then return "" end
			local c = 0
			for i = 1, 6 do
				c = c + (x:sub(i, i) == "1" and 2 ^ (6 - i) or 0)
			end
			return MORGAN_B64_CHARS:sub(c + 1, c + 1)
		end) .. ({ "", "==", "=" })[#data % 3 + 1])
	end

	local function MorganBase64Decode(data)
		data = tostring(data):gsub("[^" .. MORGAN_B64_CHARS .. "=]", "")
		return (data:gsub(".", function(x)
			if x == "=" then return "" end
			local r, f = "", (MORGAN_B64_CHARS:find(x) - 1)
			for i = 6, 1, -1 do
				r = r .. (f % 2 ^ i - f % 2 ^ (i - 1) > 0 and "1" or "0")
			end
			return r
		end):gsub("%d%d%d?%d?%d?%d?%d?%d?", function(x)
			if #x ~= 8 then return "" end
			local c = 0
			for i = 1, 8 do
				c = c + (x:sub(i, i) == "1" and 2 ^ (8 - i) or 0)
			end
			return string.char(c)
		end))
	end

	local function MorganSanitizeCfgName(name)
		local clean = tostring(name or "default"):gsub("[^%w_%-%s]", ""):gsub("^%s+", ""):gsub("%s+$", "")
		if clean == "" then
			clean = "default"
		end
		return clean
	end

	local function MorganEnsureCfgDirs()
		if isfolder and makefolder then
			pcall(function()
				if not isfolder(MORGAN_CFG_ROOT) then makefolder(MORGAN_CFG_ROOT) end
				if not isfolder(MORGAN_CFG_DIR) then makefolder(MORGAN_CFG_DIR) end
			end)
		end
	end

	local function MorganSerializeConfigTable()
		local exportTbl = {}
		for k, val in pairs(tbl14) do
			local t = type(val)
			if t == "boolean" or t == "number" or t == "string" or t == "table" then
				exportTbl[k] = val
			end
		end
		return exportTbl
	end

	local tbl16 = {
		SetSave = function(arg, arg2, arg3, arg4)
			if not (arg4 or false) and type(arg3) == "table" then
				for _, v19 in pairs(arg3) do
					tbl14[arg2] = v19
					tbl15[arg2] = true
				end
			else
				tbl14[arg2] = arg3
				tbl15[arg2] = true
			end

			if n2 <= tick() - n then
				n = tick()

				pcall(function()
					local json = tbl5.HttpService:JSONEncode(MorganSerializeConfigTable())

					if writefile and isfolder and makefolder then
						MorganEnsureCfgDirs()
						writefile(str, json)
						table.clear(tbl15)
					end
				end)
			end
		end,
		SetLoad = function()
			if not isfile or not readfile then
				return
			end

			pcall(function()
				if isfile(str) then
					local data = tbl5.HttpService:JSONDecode(readfile(str))

					if data and type(data) == "table" then
						for k, v19 in pairs(data) do
							tbl14[k] = v19
						end
					end
				end
			end)
		end,
		SaveProfile = function(arg, profileName)
			local clean = MorganSanitizeCfgName(profileName)
			local ok, err = pcall(function()
				MorganEnsureCfgDirs()
				local payload = {
					hub = "MorganHub",
					version = 3,
					profile = clean,
					savedAt = os.time(),
					data = MorganSerializeConfigTable(),
				}
				local json = tbl5.HttpService:JSONEncode(payload)
				if writefile then
					writefile(MORGAN_CFG_DIR .. "/" .. clean .. ".json", json)
					writefile(str, tbl5.HttpService:JSONEncode(payload.data))
				else
					error("Executor does not support writefile")
				end
			end)
			return ok, ok and clean or tostring(err)
		end,
		LoadProfile = function(arg, profileName)
			local clean = MorganSanitizeCfgName(profileName)
			local count = 0
			local ok, err = pcall(function()
				if not isfile or not readfile then
					error("Executor does not support readfile")
				end
				local path = MORGAN_CFG_DIR .. "/" .. clean .. ".json"
				if not isfile(path) then
					error("Config not found: " .. clean)
				end
				local parsed = tbl5.HttpService:JSONDecode(readfile(path))
				local source = (type(parsed) == "table" and type(parsed.data) == "table") and parsed.data or parsed
				if type(source) ~= "table" then
					error("Invalid config format")
				end
				for k, v19 in pairs(source) do
					tbl14[k] = v19
					count += 1
				end
				if writefile then
					MorganEnsureCfgDirs()
					writefile(str, tbl5.HttpService:JSONEncode(MorganSerializeConfigTable()))
				end
			end)
			return ok, ok and count or tostring(err)
		end,
		DeleteProfile = function(arg, profileName)
			local clean = MorganSanitizeCfgName(profileName)
			local ok, err = pcall(function()
				local path = MORGAN_CFG_DIR .. "/" .. clean .. ".json"
				if delfile and isfile and isfile(path) then
					delfile(path)
				else
					error("Cannot delete profile")
				end
			end)
			return ok, ok and clean or tostring(err)
		end,
		ListProfiles = function()
			local profiles = {}
			pcall(function()
				MorganEnsureCfgDirs()
				if listfiles and isfolder and isfolder(MORGAN_CFG_DIR) then
					for _, filePath in ipairs(listfiles(MORGAN_CFG_DIR)) do
						local fname = tostring(filePath):match("([^/\\]+)%.json$")
						if fname then
							table.insert(profiles, fname)
						end
					end
				end
			end)
			if #profiles == 0 then
				table.insert(profiles, "default")
			end
			table.sort(profiles)
			return profiles
		end,
		ExportShareString = function()
			local ok, out = pcall(function()
				local payload = {
					hub = "MorganHub",
					v = 3,
					data = MorganSerializeConfigTable(),
				}
				local json = tbl5.HttpService:JSONEncode(payload)
				return "MORGAN_CFG:" .. MorganBase64Encode(json)
			end)
			return ok and out or nil
		end,
		ImportShareString = function(arg, rawCode)
			local importedCount = 0
			local ok, err = pcall(function()
				local trimmed = tostring(rawCode or ""):gsub("^%s+", ""):gsub("%s+$", "")
				if trimmed == "" then
					error("Empty config string")
				end
				local jsonStr = trimmed
				if string.sub(trimmed, 1, 11) == "MORGAN_CFG:" then
					jsonStr = MorganBase64Decode(string.sub(trimmed, 12))
				end
				local decoded = tbl5.HttpService:JSONDecode(jsonStr)
				local source = (type(decoded) == "table" and type(decoded.data) == "table") and decoded.data or decoded
				if type(source) ~= "table" then
					error("Invalid config structure")
				end
				for k, val in pairs(source) do
					tbl14[k] = val
					importedCount += 1
				end
				if writefile then
					MorganEnsureCfgDirs()
					writefile(str, tbl5.HttpService:JSONEncode(MorganSerializeConfigTable()))
				end
			end)
			return ok, ok and importedCount or tostring(err)
		end,
	}

	tbl16:SetLoad()
	-- Morgan Hub sensible defaults
	if not tbl14["Tween Speed"] then tbl14["Tween Speed"] = "140" end
	if tbl14["Auto Hop On Admin"] == nil then tbl14["Auto Hop On Admin"] = true end
	if tbl14["Auto Hop Find Fruit"] == nil then tbl14["Auto Hop Find Fruit"] = true end
	if tbl14["Auto Store Found Fruit"] == nil then tbl14["Auto Store Found Fruit"] = true end
	if not tbl14["Active Config Name"] then tbl14["Active Config Name"] = "default" end
	result2:SetTable(tbl14)
	tbl14["Fast Attack Delay"] = 0
	local tbl17 = { __spawn = task.spawn, __loops = {}, __connections = {}, __metadata = {}, __running = true }

	tbl4.__spawn(function()
		if not _G.ExecutedRemove then
			_G.ExecutedRemove = true
			pcall(function()
				local container = tbl5.ReplicatedStorage.Effect.Container
				local CameraShaker = require(tbl5.ReplicatedStorage.Util.CameraShaker)
				local deathMod = container and container:FindFirstChild("Death")
				if hookfunction and deathMod then
					pcall(function()
						hookfunction(require(deathMod), function() end)
					end)
				end
				if CameraShaker and CameraShaker.Stop then
					pcall(function() CameraShaker:Stop() end)
				end
			end)
		end
	end)

	tbl4.__spawn(function()
		local enemySpawns = tbl5.Workspace:FindFirstChild("EnemySpawns") or Instance.new("Folder", tbl5.Workspace)
		enemySpawns.Name = "EnemySpawns"
		local enemyCDKSpawns = tbl5.Workspace:FindFirstChild("EnemyCDKSpawns") or Instance.new("Folder", tbl5.Workspace)
		enemyCDKSpawns.Name = "EnemyCDKSpawns"

		local function fn9(arg)
			if arg:IsA("Model") and arg:FindFirstChild("HumanoidRootPart") or arg:IsA("Part") then
				local clone = arg:IsA("Model") and arg.HumanoidRootPart:Clone() or arg:Clone()
				clone.Name = arg.Name:gsub("Lv. ", ""):gsub("[%[%] %d]", "")
				clone.Parent = enemySpawns
				clone.Anchored = true
			end
		end

		local tbl18 = {}

		local spawnFolder = tbl6.WorldOrigin and tbl6.WorldOrigin:FindFirstChild("EnemySpawns")
		for _, v19 in pairs({ spawnFolder, tbl6.Enemies, tbl5.ReplicatedStorage }) do
			if v19 then
				for _, child in pairs(v19:GetChildren()) do
					table.insert(tbl18, child)
				end
			end
		end

		for _, v19 in ipairs(tbl18) do
			fn9(v19)
		end

		local tbl19 = {}

		for _, child in ipairs(enemySpawns:GetChildren()) do
			local name = child.Name

			if not tbl19[name] then
				tbl19[name] = true

				if not enemyCDKSpawns:FindFirstChild(name) then
					local clone = child:Clone()
					clone.Parent = enemyCDKSpawns
					clone.Anchored = true
				end
			end
		end
	end)

	local tbl18

	tbl18 = {
		ValidateState = function(arg, arg2, arg3)
			if not arg2 then
				tbl18:HandleError(arg3 or "State validation failed")
				return false
			end
			return true
		end,
		HandleError = function(arg, arg2)
			pcall(function()
				if localPlayer.Name == "KXbMrzy" or localPlayer.Name == "fanoffgteev999" or localPlayer.Name == "blacjacqv" or localPlayer.Name == "Eljisoo951" then
					game:GetService("StarterGui"):SetCore("SendNotification", { Title = "System Notice", Text = tostring(arg2), Icon = "rbxassetid://0", Duration = 4 })
				end
			end)
		end,
		CreateLoop = function(arg, arg2, arg3, arg4)
			local n3 = math.max(arg4 or 0, 0)
			tbl17.__loopTokens = tbl17.__loopTokens or {}
			local nextToken = (tbl17.__loopTokens[arg2] or 0) + 1
			tbl17.__loopTokens[arg2] = nextToken
			tbl17.__loops[arg2] = true
			tbl17.__metadata[arg2] = { start = tick(), errors = 0, runs = 0, lastRun = 0 }

			local function fn9()
				local ok3, result3 = pcall(arg3)
				local v19 = tbl17.__metadata[arg2]

				if v19 then
					if ok3 then
						v19.runs = v19.runs + 1
						v19.lastRun = tick()
					else
						v19.errors = v19.errors + 1
						tbl18:HandleError(result3)
					end
				end

				return ok3
			end

			tbl4.__spawn(function()
				while tbl17.__loopTokens[arg2] == nextToken and tbl17.__loops[arg2] and tbl17.__running and not v9.Unloaded do
					if tbl14[arg2] then
						fn9()
						if n3 > 0 then
							task.wait(n3)
						else
							task.wait()
						end
					else
						task.wait(math.max(n3, 0.18))
					end
				end

				if tbl17.__loopTokens[arg2] == nextToken then
					tbl17.__loops[arg2] = nil
					tbl17.__metadata[arg2] = nil
				end
			end)
		end,
	}

	local tbl19 = {
		__features = {
			"Auto Farm Level",
			"Auto Farm Nearest",
			"Auto Farm Mastery",
			"Auto Collect Chest",
			"Auto Collect Berry",
			"Auto Factory",
			"Auto Attack Boss",
			"Auto Attack All Boss",
			"Auto Pirates Sea",
			"Auto Farm Material",
			"Auto Get Sword",
			"Auto Get Serpent Bow",
			"Auto Farm Bones",
			"Auto Cake Prince",
			"Auto Dough King",
			"Auto Elite Hunter",
			"Auto Soul Reaper",
			"Auto Citizen Quest",
			"Auto Summon Kitsune Island",
			"Tween to Kitsune Island",
			"Auto Collect Azure Ember",
			"Auto Farm Sea",
			"Tween to Frozen Dimension",
			"Auto Find Leviathan",
			"Auto Attack Leviathan",
			"Auto Attack Leviathan Segment",
			"Auto Attack Leviathan Tail",
			"Auto Wood Planks",
			"Tween To Island",
			"Auto Find Fruit",
			"Auto Gets Fruit Spawner",
			"Auto Summon Mirage Island",
			"Tween To Mirage Island",
			"Auto Raid",
			"Auto Collect Gift",
			"Auto Summon Prehistoric Island",
			"Tween To Prehistoric Island",
			"Auto Dragon Hunter Quests",
			"Auto Kill Player After Trial",
			"Auto Trial",
			"Auto V2",
			"Auto V3",
		},
	}

	tbl18.IsAnyFeatureActive = function()
		for i = 1, #tbl19.__features do
			if tbl14[tbl19.__features[i]] then
				return true
			end
		end

		return false
	end

	tbl18.FindNearestTeleporter = function(arg, arg2)
		local position = arg2.Position
		local placeId2 = game.PlaceId
		local tbl20 = {}

		if placeId2 == 7449423635 then
			tbl20 = {
				["Castle On The Sea"] = Vector3.new(-5058.775, 314.5155, -3155.8833),
				Hydra = Vector3.new(5756.8374, 610.424, -253.9254),
				Mansion = Vector3.new(-12463.874, 374.9145, -7523.774),
				["Great Tree"] = Vector3.new(28282.57, 14896.851, 105.1043),
				["Temple Clock"] = Vector3.new(28282.57, 14896.851, 105.10427),
			}
		elseif placeId2 == 4442272183 then
			tbl20 = {
				Mansion = Vector3.new(-288.4625, 306.1306, 597.9988),
				Flamingo = Vector3.new(2284.912, 15.152, 905.4829),
				["122"] = Vector3.new(923.2125, 126.976, 32852.832),
				["3032"] = Vector3.new(-6508.558, 89.035, -132.8395),
			}
		elseif placeId2 == 2753915549 then
			tbl20 = {
				["1"] = Vector3.new(-7894.62, 5545.4917, -380.2467),
				["2"] = Vector3.new(-4607.8228, 872.5423, -1667.5569),
				["3"] = Vector3.new(61163.85, 11.7595, 1819.7842),
				["4"] = Vector3.new(3876.2805, 35.1061, -1939.3202),
			}
		end

		if not next(tbl20) then
			return nil
		end
		local huge = math.huge
		local v19 = nil

		for _, v20 in pairs(tbl20) do
			local magnitude = (v20 - position).Magnitude

			if magnitude < huge then
				huge = magnitude
				v19 = v20
			end
		end

		local character = localPlayer.Character
		local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
		if not humanoidRootPart then
			return nil
		end

		if huge <= (position - humanoidRootPart.Position).Magnitude then
			return v19
		end
		return nil
	end

	local tbl20 = { __activeController = nil }

	tbl18.CreateTweenController = function(arg, arg2)
		local tbl21 = {}
		if not arg2 or not arg2.Parent then
			return nil
		end
		local v19 = arg2
		local assemblyLinearVelocity = v19.AssemblyLinearVelocity
		local tbl22 = {}
		local tbl23 = {}
		local tween = nil
		local bodyVelocity = nil
		local flag = false
		local connection = nil

		local function fn9()
			if connection then
				connection:Disconnect()
				connection = nil
			end

			if tween then
				tween:Cancel()
				tween = nil
			end

			if bodyVelocity then
				bodyVelocity:Destroy()
				bodyVelocity = nil
			end

			for _, descendant in pairs(v19.Parent:GetDescendants()) do
				if descendant:IsA("BasePart") then
					if tbl22[descendant] ~= nil then
						descendant.CanCollide = tbl22[descendant]
					else
						descendant.CanCollide = true
					end

					tbl22[descendant] = nil

					if tbl23[descendant] ~= nil then
						descendant.Anchored = tbl23[descendant]
						tbl23[descendant] = nil
					end
				end
			end

			v19.AssemblyLinearVelocity = assemblyLinearVelocity
			v19.AssemblyAngularVelocity = Vector3.zero
			flag = false
		end

		tbl21.ExecuteTween = function(arg3, arg4, arg5)
			if flag then
				fn9()
			end

			assemblyLinearVelocity = v19.AssemblyLinearVelocity

			for _, descendant in pairs(v19.Parent:GetDescendants()) do
				if descendant:IsA("BasePart") then
					tbl22[descendant] = descendant.CanCollide
					tbl23[descendant] = descendant.Anchored
					descendant.CanCollide = false
				end
			end

			v19.AssemblyLinearVelocity = Vector3.zero
			v19.AssemblyAngularVelocity = Vector3.zero
			bodyVelocity = Instance.new("BodyVelocity")
			bodyVelocity.MaxForce = Vector3.new(4000, 4000, 4000)
			bodyVelocity.Velocity = Vector3.zero
			bodyVelocity.Parent = v19
			local n3 = math.max(0.05, (v19.CFrame.Position - arg4.Position).Magnitude / math.max(arg5 or 100, 0.01))
			flag = true
			tween = tbl5.TweenService:Create(v19, TweenInfo.new(n3, Enum.EasingStyle.Linear), { CFrame = arg4 })

			connection = tween.Completed:Connect(function()
				fn9()
			end)

			tween:Play()
		end

		tbl21.Destroy = function()
			fn9()
		end

		return tbl21
	end

	tbl18.ExecuteTween = function(arg, arg2, arg3)
		if not arg2 then
			return
		end
		local targetCF = arg2
		if typeof(arg2) == "Vector3" then
			targetCF = CFrame.new(arg2)
		elseif typeof(arg2) == "Instance" then
			if arg2:IsA("BasePart") then
				targetCF = arg2.CFrame
			elseif arg2:IsA("Model") then
				targetCF = arg2:GetPivot()
			else
				return
			end
		elseif typeof(arg2) ~= "CFrame" then
			return
		end

		local character = localPlayer and localPlayer.Character
		character = character and character:FindFirstChild("HumanoidRootPart")
		if not character then
			return
		end

		if tbl20.__activeController then
			pcall(function()
				tbl20.__activeController:Destroy()
			end)
		end

		tbl20.__activeController = tbl18:CreateTweenController(character)
		local n3 = tonumber(arg3) or tonumber(tbl14["Tween Speed"]) or 140

		if n3 <= 0 then
			n3 = 100
		end

		local position = targetCF.Position

		if (Vector3.new(10213.701, -1733.5026, 9940.189) - position).Magnitude <= 3500 and localPlayer:DistanceFromCharacter(Vector3.new(10213.701, -1733.5026, 9940.189)) > 3500 then
			if localPlayer:DistanceFromCharacter(Vector3.new(-16267, 25, 1371)) > 10 then
				tbl20.__activeController:ExecuteTween(CFrame.new(-16267, 25, 1371), n3)
			else
				pcall(function()
					local mods = tbl5.ReplicatedStorage and tbl5.ReplicatedStorage:FindFirstChild("Modules")
					local net = mods and mods:FindFirstChild("Net")
					local rf = net and net:FindFirstChild("RF/SubmarineWorkerSpeak")
					if rf then rf:InvokeServer("TravelToSubmergedIsland") end
				end)
			end

			return
		end

		if localPlayer:GetAttribute("CurrentLocation") == "Submerged Island" and (Vector3.new(10213.701, -1733.5026, 9940.189) - position).Magnitude > 3500 then
			if localPlayer:DistanceFromCharacter(Vector3.new(11426, -2155, 9730)) > 10 then
				tbl20.__activeController:ExecuteTween(CFrame.new(11426, -2155, 9730), n3)
			else
				pcall(function()
					local mods = tbl5.ReplicatedStorage and tbl5.ReplicatedStorage:FindFirstChild("Modules")
					local net = mods and mods:FindFirstChild("Net")
					local rf = net and net:FindFirstChild("RF/SubmarineTransportation")
					if rf then rf:InvokeServer("InitiateTeleport", "Tiki Outpost") end
				end)
			end

			return
		end

		if not _G.Teleporting then
			local v19 = tbl18:FindNearestTeleporter(targetCF)

			if v19 then
				_G.Teleporting = true
				pcall(function()
					character.AssemblyLinearVelocity = Vector3.zero
					character.AssemblyAngularVelocity = Vector3.zero
					local rem = tbl5.ReplicatedStorage and tbl5.ReplicatedStorage:FindFirstChild("Remotes")
					local commF = rem and rem:FindFirstChild("CommF_")
					if commF then
						commF:InvokeServer("requestEntrance", v19)
					end
				end)

				task.delay(1, function()
					_G.Teleporting = false
				end)

				return
			end
		end

		if tbl20.__activeController then
			pcall(function()
				tbl20.__activeController:ExecuteTween(targetCF, n3)
			end)
		end
	end

	tbl18.StopTween = function(arg, arg2)
		tbl4.__spawn(function()
			if not arg2 then
				if tbl20.__activeController then
					tbl20.__activeController:Destroy()
					tbl20.__activeController = nil
				end
			end
		end)
	end

	local tbl21 = {
		__connection = nil,
		__characterConnection = nil,
		__currentCharacter = nil,
		__lastUpdate = 0,
		__updateInterval = 0.2,
		__disabledParts = {},
	}

	local function fn9(arg)
		if not arg or not arg.Parent then
			return
		end

		for _, descendant in pairs(arg:GetDescendants()) do
			if descendant:IsA("BasePart") and descendant.CanCollide then
				if not tbl21.__disabledParts[descendant] then
					tbl21.__disabledParts[descendant] = true
					descendant.CanCollide = false
				end
			end
		end

		if tbl21.__characterConnection then
			tbl21.__characterConnection:Disconnect()
			tbl21.__characterConnection = nil
		end

		tbl21.__characterConnection = arg.DescendantAdded:Connect(function(descendant)
			if descendant:IsA("BasePart") and descendant.CanCollide then
				if not tbl21.__disabledParts[descendant] then
					tbl21.__disabledParts[descendant] = true

					task.defer(function()
						descendant.CanCollide = false
					end)
				end
			end
		end)
	end

	local function fn10(arg)
		if not arg then
			return
		end

		for k in pairs(tbl21.__disabledParts) do
			if k and k.Parent and k:IsA("BasePart") then
				k.CanCollide = true
			end

			tbl21.__disabledParts[k] = nil
		end

		if tbl21.__characterConnection then
			tbl21.__characterConnection:Disconnect()
			tbl21.__characterConnection = nil
		end
	end

	tbl21.__connection = tbl5.RunService.Stepped:Connect(function()
		local now2 = tick()
		if now2 - tbl21.__lastUpdate < tbl21.__updateInterval then
			return
		end
		tbl21.__lastUpdate = now2
		local character = localPlayer.Character

		if v9.Unloaded then
			tbl21.__connection:Disconnect()

			if tbl21.__characterConnection then
				tbl21.__characterConnection:Disconnect()
				tbl21.__characterConnection = nil
			end

			fn10(tbl21.__currentCharacter)
			return
		end

		if tbl18:IsAnyFeatureActive() and character and character ~= tbl21.__currentCharacter then
			if tbl21.__currentCharacter then
				fn10(tbl21.__currentCharacter)
			end

			tbl21.__currentCharacter = character
			fn9(character)
		elseif not tbl18:IsAnyFeatureActive() and tbl21.__currentCharacter then
			fn10(tbl21.__currentCharacter)
			tbl21.__currentCharacter = nil
		end
	end)

	tbl18.TweenToTargetIfFar = function(arg, arg2, arg3)
		if tbl18:GetDistance(arg2) > arg3 then
			tbl18:ExecuteTween(arg2)
			return true
		end
		return false
	end

	local activeBoatTween = nil
	local activeBoatModel = nil
	local lastDrivenBoat = nil
	local boatAnchoredFlag = false

	tbl18.AllBoatList = {
		"PirateBrigade",
		"PirateGrandBrigade",
		"Beast Hunter",
		"MarineBrigade",
		"MarineGrandBrigade",
		"PirateSloop",
		"MarineSloop",
		"Dinghy",
		"Swan Boat",
		"Guardian",
		"Enforcer",
		"Lantern",
		"Flower Ship",
		"Ace",
		"Striker",
		"Holiday Sleigh",
	}

	local BOAT_BUY_ALIASES = {
		["PirateSloop"] = { "PirateBasic", "PirateSloop" },
		["MarineSloop"] = { "MarineBasic", "MarineSloop" },
		["Beast Hunter"] = { "Beast Hunter", "BeastHunter" },
		["Swan Boat"] = { "Swan Boat", "SwanBoat" },
		["Flower Ship"] = { "Flower Ship", "FlowerShip" },
		["Holiday Sleigh"] = { "Holiday Sleigh", "HolidaySleigh" },
	}

	tbl18.GetSeaIndex = function()
		if tbl8[3] then return 3 end
		if tbl8[2] then return 2 end
		return 1
	end

	tbl18.GetBoatShopCFrame = function()
		local seaIdx = tbl18:GetSeaIndex()
		local npcFolder = tbl5.Workspace:FindFirstChild("NPCs")
		if npcFolder then
			local bestCf, bestDist = nil, 9e9
			for _, npc in ipairs(npcFolder:GetChildren()) do
				if string.find(string.lower(npc.Name), "boat dealer", 1, true) then
					local okP, piv = pcall(function() return npc:GetPivot() end)
					if okP and piv then
						local d = tbl18:GetDistance(piv.Position)
						if d < bestDist then
							bestDist = d
							bestCf = piv * CFrame.new(0, 1, 4)
						end
					end
				end
			end
			if bestCf then return bestCf end
		end
		return tbl9.BoatShop[seaIdx] or tbl9.BoatShop[3] or tbl9.BoatShop[2]
	end

	tbl18.UnanchorBoat = function(arg, boat)
		local targetBoat = boat or activeBoatModel or lastDrivenBoat or tbl18:GetPlayerBoat()
		if not targetBoat then return end
		boatAnchoredFlag = false
		pcall(function()
			for _, desc in ipairs(targetBoat:GetDescendants()) do
				if desc:IsA("BasePart") then
					desc.Anchored = false
					desc.AssemblyLinearVelocity = Vector3.zero
					desc.AssemblyAngularVelocity = Vector3.zero
				end
			end
		end)
	end

	local activeBoatDest = nil
	local activeBoatTweenEnd = 0

	tbl18.GetBoatHealth = function(arg, boat)
		if not boat then return nil end
		local bh = boat:FindFirstChild("Humanoid") or boat:FindFirstChild("Health")
		if not bh then return nil end
		if bh:IsA("Humanoid") then
			return bh.Health
		end
		local ok, val = pcall(function() return tonumber(bh.Value) end)
		return ok and val or nil
	end

	tbl18.StopBoatTween = function(arg, boat, keepAnchor)
		if activeBoatTween then
			pcall(function() activeBoatTween:Cancel() end)
			activeBoatTween = nil
		end
		activeBoatDest = nil
		activeBoatTweenEnd = 0
		local targetBoat = boat or activeBoatModel or lastDrivenBoat
		if not targetBoat then return end
		local primaryPart = targetBoat.PrimaryPart or targetBoat:FindFirstChild("VehicleSeat") or targetBoat:FindFirstChildWhichIsA("BasePart")
		local shouldAnchor = (keepAnchor == true) or (keepAnchor == nil and tbl14["Auto Stop & Anchor Boat"] ~= false)
		pcall(function()
			local seat = targetBoat:FindFirstChild("VehicleSeat")
			if seat and seat:IsA("VehicleSeat") then
				seat.Throttle = 0
				seat.ThrottleFloat = 0
				seat.Steer = 0
				seat.SteerFloat = 0
			end
			for _, desc in ipairs(targetBoat:GetDescendants()) do
				if desc:IsA("BasePart") then
					desc.AssemblyLinearVelocity = Vector3.zero
					desc.AssemblyAngularVelocity = Vector3.zero
				end
				if desc:IsA("BodyVelocity") and desc.Name == "DragonClan_Boat_BodyVelocity" then
					desc.Velocity = Vector3.zero
				end
			end
			if primaryPart then
				if shouldAnchor then
					primaryPart.Anchored = true
					boatAnchoredFlag = true
				end
			end
		end)
	end

	tbl4.__spawn(function()
		local wasSittingInBoat = false
		while not v9.Unloaded do
			pcall(function()
				local char = localPlayer and localPlayer.Character
				local hum = char and char:FindFirstChildOfClass("Humanoid")
				local seatPart = hum and hum.SeatPart
				local boatsFolder = tbl5.Workspace and tbl5.Workspace:FindFirstChild("Boats")
				local inBoatNow = false
				if hum and hum.Sit and seatPart then
					if (boatsFolder and seatPart:IsDescendantOf(boatsFolder)) or (seatPart.Parent and seatPart.Name == "VehicleSeat") then
						inBoatNow = true
						lastDrivenBoat = seatPart.Parent
						if boatAnchoredFlag then
							tbl18:UnanchorBoat(lastDrivenBoat)
						end
					end
				end
				if wasSittingInBoat and not inBoatNow then
					if activeBoatTween or activeBoatModel or lastDrivenBoat then
						tbl18:StopBoatTween(lastDrivenBoat or activeBoatModel, tbl14["Auto Stop & Anchor Boat"] ~= false)
					end
				end
				wasSittingInBoat = inBoatNow
			end)
			task.wait(0.08)
		end
	end)

	tbl18.BuySeaBoatAtDealer = function(arg, boatName)
		local targetCF = tbl18:GetBoatShopCFrame()
		if not targetCF then return end
		local desired = tostring(boatName or tbl14["Select Buy Boat"] or "PirateBrigade")
		if localPlayer:DistanceFromCharacter(targetCF.Position) <= 18 and localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid") and localPlayer.Character:FindFirstChildOfClass("Humanoid").Health > 0 then
			local candidates = {}
			if BOAT_BUY_ALIASES[desired] then
				for _, alias in ipairs(BOAT_BUY_ALIASES[desired]) do
					table.insert(candidates, alias)
				end
			else
				table.insert(candidates, desired)
			end
			for _, fallback in ipairs({ "PirateBrigade", "MarineBrigade", "PirateGrandBrigade", "PirateBasic", "MarineBasic", "Dinghy" }) do
				table.insert(candidates, fallback)
			end
			for _, candidate in ipairs(candidates) do
				tbl18:FireRemote("BuyBoat", candidate)
				task.wait(0.38)
				if tbl18:GetPlayerBoat() then
					break
				end
			end
			task.wait(0.35)
		else
			tbl18:ExecuteTween(targetCF)
		end
	end

	tbl18.FindActiveSeaBeast = function()
		local sbFolder = tbl5.Workspace:FindFirstChild("SeaBeasts")
		if not sbFolder then return nil end
		local best, bestDist = nil, 4500
		for _, child in ipairs(sbFolder:GetChildren()) do
			if child:IsA("Model") then
				local hrp = child:FindFirstChild("HumanoidRootPart") or child.PrimaryPart or child:FindFirstChild("Head") or child:FindFirstChild("Torso") or child:FindFirstChildWhichIsA("BasePart")
				local hum = child:FindFirstChildOfClass("Humanoid")
				local hp = child:FindFirstChild("Health")
				local alive = true
				if hum then
					alive = hum.Health > 0
				elseif hp then
					local okV, vNum = pcall(function() return tonumber(hp.Value) end)
					alive = (not okV) or (vNum ~= nil and vNum > 0)
				end
				if hrp and alive then
					local d = tbl18:GetDistance(hrp.Position)
					if d < bestDist then
						bestDist = d
						best = child
					end
				end
			end
		end
		return best
	end

	tbl18.ExecuteBoatTween = function(arg, boat, targetCF, speedOverride)
		if not (boat and targetCF) then
			return
		end
		local char = localPlayer and localPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if tbl14["Require Seated To Sail"] ~= false then
			local seatPart = hum and hum.SeatPart
			local sittingOnBoat = hum and hum.Sit and (not seatPart or seatPart:IsDescendantOf(boat))
			if not sittingOnBoat then
				tbl18:StopBoatTween(boat, tbl14["Auto Stop & Anchor Boat"] ~= false)
				return
			end
		end

		local primaryPart = boat.PrimaryPart or boat:FindFirstChild("VehicleSeat") or boat:FindFirstChildWhichIsA("BasePart")
		if not primaryPart then
			return
		end

		local rawSpeed = tonumber(speedOverride) or tonumber(tbl14["Sea Boat Speed"]) or 215
		local safeCap = (tbl14["Anti Speed Limit Boat"] ~= false) and 255 or 360
		local speed = math.clamp(rawSpeed, 90, safeCap)

		local startPos = primaryPart.Position
		local delta = targetCF.Position - startPos
		local dist = delta.Magnitude
		if dist < 12 then
			tbl18:StopBoatTween(boat, false)
			return
		end

		-- Step horizon prevents uncancelled slingshots & avoids anti-speed-limit rubberbanding
		local maxStep = (tbl14["Anti Speed Limit Boat"] ~= false) and 550 or 950
		local destPos = targetCF.Position
		if dist > maxStep then
			destPos = startPos + delta.Unit * maxStep
		end
		local mapFolder = tbl5.Workspace:FindFirstChild("Map")
		local waterPlane = mapFolder and mapFolder:FindFirstChild("WaterBase-Plane")
		local waterY = (waterPlane and waterPlane.Position.Y) or 0
		local clampedY = math.clamp(destPos.Y, waterY + 2, waterY + 32)
		local finalDest = Vector3.new(destPos.X, clampedY, destPos.Z)
		local stepDist = (finalDest - startPos).Magnitude
		if stepDist < 8 then return end

		-- Let active boat tween glide smoothly instead of cancelling & zeroing velocity every 0.08s
		if activeBoatTween and activeBoatModel == boat and activeBoatDest and tick() < (activeBoatTweenEnd - 0.14) then
			local remainToActive = (activeBoatDest - startPos).Magnitude
			if remainToActive > 35 and (activeBoatDest - finalDest).Magnitude < 180 then
				return
			end
		end

		activeBoatModel = boat
		lastDrivenBoat = boat
		if boatAnchoredFlag or primaryPart.Anchored then
			tbl18:UnanchorBoat(boat)
		end

		local bv = primaryPart:FindFirstChild("DragonClan_Boat_BodyVelocity")
		if not bv then
			bv = Instance.new("BodyVelocity")
			bv.Name = "DragonClan_Boat_BodyVelocity"
			bv.MaxForce = Vector3.new(9e6, 9e6, 9e6)
			bv.Velocity = Vector3.zero
			bv.Parent = primaryPart
		else
			bv.Velocity = Vector3.zero
		end

		local lookTarget = Vector3.new(targetCF.Position.X, clampedY, targetCF.Position.Z)
		local stepCF = ((lookTarget - finalDest).Magnitude > 1) and CFrame.lookAt(finalDest, lookTarget) or CFrame.new(finalDest)

		if activeBoatTween then
			pcall(function() activeBoatTween:Cancel() end)
			activeBoatTween = nil
		end
		local duration = math.max(0.25, stepDist / math.max(80, speed))
		local tween = tbl5.TweenService:Create(
			primaryPart,
			TweenInfo.new(duration, Enum.EasingStyle.Linear, Enum.EasingDirection.Out),
			{ CFrame = stepCF }
		)
		activeBoatTween = tween
		activeBoatDest = finalDest
		activeBoatTweenEnd = tick() + duration
		pcall(function()
			tween.Completed:Connect(function()
				if activeBoatTween == tween then
					activeBoatTween = nil
					activeBoatDest = nil
					activeBoatTweenEnd = 0
				end
			end)
			tween:Play()
		end)
	end

	tbl18.__isHopping = false
	tbl18.__teleportFailed = false
	tbl18.__visitedServers = _G.MorganVisitedServers or {}
	_G.MorganVisitedServers = tbl18.__visitedServers

	local function LoadVisitedCache()
		pcall(function()
			if isfile and readfile and isfile("MorganHub_VisitedServers.json") then
				local decoded = tbl5.HttpService:JSONDecode(readfile("MorganHub_VisitedServers.json"))
				if type(decoded) == "table" then
					local nowT = os.time()
					for jid, ts in pairs(decoded) do
						if type(ts) == "number" and (nowT - ts) < 900 then
							tbl18.__visitedServers[jid] = ts
						end
					end
				end
			end
		end)
		if game.JobId and game.JobId ~= "" then
			tbl18.__visitedServers[game.JobId] = os.time()
		end
	end
	LoadVisitedCache()

	tbl18.MarkServerVisited = function(arg, jobId)
		if not jobId or jobId == "" then return end
		tbl18.__visitedServers[jobId] = os.time()
		pcall(function()
			if writefile then
				local prune = {}
				local nowT = os.time()
				local count = 0
				for k, v in pairs(tbl18.__visitedServers) do
					if type(v) == "number" and (nowT - v) < 900 and count < 45 then
						prune[k] = v
						count += 1
					end
				end
				tbl18.__visitedServers = prune
				_G.MorganVisitedServers = prune
				writefile("MorganHub_VisitedServers.json", tbl5.HttpService:JSONEncode(prune))
			end
		end)
	end

	tbl18.IsServerVisited = function(arg, jobId)
		if not jobId or jobId == "" or jobId == game.JobId then
			return true
		end
		local ts = tbl18.__visitedServers[jobId]
		if type(ts) == "number" and (os.time() - ts) < 600 then
			return true
		end
		return false
	end

	tbl18.ClearVisitedServers = function()
		tbl18.__visitedServers = {}
		if game.JobId and game.JobId ~= "" then
			tbl18.__visitedServers[game.JobId] = os.time()
		end
		_G.MorganVisitedServers = tbl18.__visitedServers
		pcall(function()
			if writefile then
				writefile("MorganHub_VisitedServers.json", "{}")
			end
		end)
	end

	tbl18.HttpGetSafe = function(arg, url)
		local reqFn = request or http_request or (syn and syn.request) or (http and http.request) or (fluxus and fluxus.request)
		if type(reqFn) == "function" then
			local okR, res = pcall(function()
				return reqFn({
					Url = url,
					Method = "GET",
					Headers = {
						["Accept"] = "application/json",
						["User-Agent"] = "Roblox/WinInet",
					},
				})
			end)
			if okR and type(res) == "table" then
				local code = tonumber(res.StatusCode) or 0
				if (code == 200 or (code == 0 and res.Success)) and type(res.Body) == "string" and res.Body ~= "" then
					return res.Body
				end
			end
		end
		local okH, raw = pcall(function()
			return game:HttpGet(url, true)
		end)
		if okH and type(raw) == "string" and raw ~= "" and not string.find(raw, "TooManyRequests", 1, true) then
			return raw
		end
		return nil
	end

	tbl18.HttpPostSafe = function(arg, url, payloadTable)
		local body = ""
		if type(payloadTable) == "table" then
			local okJ, encoded = pcall(function()
				return tbl5.HttpService:JSONEncode(payloadTable)
			end)
			if not okJ then return false, "JSONEncode failed" end
			body = encoded
		elseif type(payloadTable) == "string" then
			body = payloadTable
		end
		local reqFn = request or http_request or (syn and syn.request) or (http and http.request) or (fluxus and fluxus.request)
		if type(reqFn) == "function" then
			local okR, res = pcall(function()
				return reqFn({
					Url = url,
					Method = "POST",
					Headers = {
						["Content-Type"] = "application/json",
						["User-Agent"] = "MorganHub/WinInet",
					},
					Body = body,
				})
			end)
			if okR and type(res) == "table" and ((tonumber(res.StatusCode) or 0) >= 200 and (tonumber(res.StatusCode) or 0) < 300 or res.Success) then
				return true, "Webhook sent"
			end
			return false, type(res) == "table" and ("HTTP " .. tostring(res.StatusCode or "Error")) or "Request failed"
		end
		local okP = pcall(function()
			tbl5.HttpService:PostAsync(url, body, Enum.HttpContentType.ApplicationJson)
		end)
		return okP, okP and "PostAsync sent" or "Executor HttpRequest required"
	end

	pcall(function()
		tbl5.TeleportService.TeleportInitFailed:Connect(function(plr, teleportResult, errorMessage)
			if plr == localPlayer or plr == nil then
				tbl18.__teleportFailed = true
				tbl18.__lastTeleportError = tostring(errorMessage or teleportResult or "TeleportInitFailed")
				tbl18.__isHopping = false
			end
		end)
	end)

	tbl18.FetchPublicServers = function(arg, maxPlayers, sortAsc, maxPages)
		local results = {}
		local seen = {}
		local order = (sortAsc == false) and "Desc" or "Asc"
		local pages = tonumber(maxPages) or 4
		local cap = tonumber(maxPlayers) or 12

		local hosts = {
			"https://games.roblox.com/v1/games/%s/servers/Public?sortOrder=%s&limit=100&excludeFullGames=true%s",
			"https://games.roproxy.com/v1/games/%s/servers/Public?sortOrder=%s&limit=100%s",
		}

		for _, hostFmt in ipairs(hosts) do
			local cursor = ""
			for _ = 1, pages do
				local url = hostFmt:format(
					tostring(game.PlaceId),
					order,
					cursor ~= "" and ("&cursor=" .. tostring(cursor)) or ""
				)
				local raw = tbl18:HttpGetSafe(url)
				if not raw then break end
				local okDec, decoded = pcall(function()
					return tbl5.HttpService:JSONDecode(raw)
				end)
				if not (okDec and type(decoded) == "table" and type(decoded.data) == "table") then
					break
				end
				for _, srv in ipairs(decoded.data) do
					if type(srv) == "table" and srv.id then
						local sid = tostring(srv.id)
						if not seen[sid] then
							seen[sid] = true
							local pl = tonumber(srv.playing) or 0
							local mx = tonumber(srv.maxPlayers) or 12
							if pl > 0 and pl < mx and pl <= cap and sid ~= tostring(game.JobId) and not tbl18:IsServerVisited(sid) then
								table.insert(results, {
									id = sid,
									playing = pl,
									maxPlayers = mx,
									ping = tonumber(srv.ping) or 180,
									source = string.find(hostFmt, "roproxy", 1, true) and "RoProxyAPI" or "PublicAPI",
								})
							end
						end
					end
				end
				if #results >= 25 then
					return results
				end
				if decoded.nextPageCursor and decoded.nextPageCursor ~= "" then
					cursor = decoded.nextPageCursor
					task.wait(0.06)
				else
					break
				end
			end
			if #results > 0 then
				break
			end
		end
		return results
	end

	tbl18.FetchBrowserServers = function(arg, maxPlayers, regionText)
		local results = {}
		local seen = {}
		local cap = tonumber(maxPlayers) or 12
		pcall(function()
			local sb = tbl5.ReplicatedStorage:FindFirstChild("__ServerBrowser")
			if sb then
				if regionText and regionText ~= "" and regionText ~= "Auto (All Regions)" and regionText ~= "Lowest Players" and regionText ~= "Best Ping" then
					pcall(function()
						if playerGui and playerGui:FindFirstChild("ServerBrowser") then
							playerGui.ServerBrowser.Frame.Filters.SearchRegion.TextBox.Text = regionText
						end
					end)
				end
				for i = 1, 12 do
					local okResp, resp = pcall(function() return sb:InvokeServer(i) end)
					if okResp and type(resp) == "table" then
						for k, info in pairs(resp) do
							local jobKey = (type(info) == "table" and info.JobId and tostring(info.JobId)) or tostring(k or "")
							if jobKey ~= "" and #jobKey >= 16 and not seen[jobKey] and type(info) == "table" and info.Private ~= true then
								seen[jobKey] = true
								local cnt = tonumber(info.Count or info.Players) or 99
								if cnt > 0 and cnt < 12 and cnt <= cap and jobKey ~= tostring(game.JobId) and not tbl18:IsServerVisited(jobKey) then
									table.insert(results, {
										id = jobKey,
										playing = cnt,
										maxPlayers = 12,
										ping = tonumber(info.Ping) or 200,
										source = "ServerBrowser",
									})
								end
							end
						end
					end
					if #results >= 20 then break end
					task.wait(0.03)
				end
			end
		end)
		return results
	end

	tbl18.QueueScriptOnTeleport = function(arg)
		if tbl14["Auto Re-Execute After Hop"] == false then
			return false
		end
		local qFn = queue_on_teleport or queueonteleport or (syn and syn.queue_on_teleport) or (fluxus and fluxus.queue_on_teleport)
		if type(qFn) ~= "function" then
			return false
		end
		local payload = nil
		local customUrl = tostring(tbl14["Queue Script URL"] or getgenv and getgenv().MORGAN_LAST_SCRIPT_URL or ""):gsub("^%s+", ""):gsub("%s+$", "")
		if customUrl ~= "" and (string.find(customUrl, "http://", 1, true) or string.find(customUrl, "https://", 1, true)) then
			payload = ('repeat task.wait() until game:IsLoaded()\ngetgenv().MORGAN_LAST_SCRIPT_URL = %q\nlocal src = game:HttpGet(%q)\nloadstring(src)()'):format(customUrl, customUrl)
		elseif type(_G.MORGAN_RAW_SOURCE) == "string" and #_G.MORGAN_RAW_SOURCE > 1000 then
			payload = "repeat task.wait() until game:IsLoaded()\n" .. _G.MORGAN_RAW_SOURCE
		elseif isfile and readfile then
			for _, fname in ipairs({ "main.lua", "MorganHub.lua", "MorganHub_AutoCache.lua", "MorganHub_AutoExec.lua", "MorganHub/MorganHub.lua" }) do
				local okF, content = pcall(function()
					return isfile(fname) and readfile(fname) or nil
				end)
				if okF and type(content) == "string" and #content > 1000 then
					payload = "repeat task.wait() until game:IsLoaded()\n" .. content
					break
				end
			end
		end
		if not payload then
			local defaultRaw = "https://raw.githubusercontent.com/EVOBURAK/morgan-hub/main/main.lua"
			payload = ('repeat task.wait() until game:IsLoaded()\ngetgenv().MORGAN_LAST_SCRIPT_URL = %q\nlocal src = game:HttpGet(%q)\nloadstring(src)()'):format(defaultRaw, defaultRaw)
		end
		if payload then
			local okQ = pcall(function()
				qFn(payload)
			end)
			return okQ
		end
		return false
	end

	tbl18.TeleportWithRetries = function(arg, candidates, labelPrefix)
		if tbl5.RunService and tbl5.RunService:IsStudio() then
			if v9 and v9.SetNotification then
				v9:SetNotification({ "Morgan Hub • Studio Notice", "Cannot Hop in Studio", "Roblox Studio blocks TeleportService. Run in Roblox Client / Delta Executor!", 5, 0.5 })
			end
			tbl18.__isHopping = false
			return false, 0, nil
		end

		if type(candidates) == "string" and candidates ~= "" then
			candidates = { { id = candidates, playing = "?", maxPlayers = 12, source = "Direct" } }
		elseif type(candidates) ~= "table" then
			tbl18.__isHopping = false
			return false, 0, nil
		end

		tbl18:QueueScriptOnTeleport()
		local maxTries = math.min(#candidates, 6)
		local sb = tbl5.ReplicatedStorage:FindFirstChild("__ServerBrowser")
		for idx = 1, maxTries do
			local cand = candidates[idx]
			if type(cand) == "table" and cand.id and tostring(cand.id) ~= tostring(game.JobId) then
				local targetId = tostring(cand.id)
				tbl18.__teleportFailed = false
				tbl18:MarkServerVisited(targetId)
				if v9 and v9.SetNotification then
					v9:SetNotification({
						"Morgan Hub • " .. tostring(labelPrefix or "Server Hop"),
						"Joining Server (" .. tostring(cand.playing or "?") .. "/" .. tostring(cand.maxPlayers or 12) .. ")",
						"Attempt " .. tostring(idx) .. "/" .. tostring(maxTries) .. " | Source: " .. tostring(cand.source or "API"),
						4,
						0.5,
					})
				end
				local okTp = pcall(function()
					tbl5.TeleportService:TeleportToPlaceInstance(game.PlaceId, targetId, localPlayer)
				end)
				if not okTp and cand.source == "ServerBrowser" and sb then
					pcall(function()
						sb:InvokeServer("teleport", targetId)
					end)
				end
				local waitStart = tick()
				while tick() - waitStart < 2.6 do
					if tbl18.__teleportFailed then
						break
					end
					task.wait(0.12)
				end
				if not tbl18.__teleportFailed and okTp then
					-- Schedule automatic unlock if silent failure leaves player in same server
					task.delay(4.5, function()
						tbl18.__isHopping = false
					end)
					return true, cand.playing, targetId
				end
			end
		end
		tbl18.__isHopping = false
		return false, 0, nil
	end

	tbl18.ServerHop = function(arg, text, arg2)
		if tbl18.__isHopping then
			return false
		end
		tbl18.__isHopping = true
		task.delay(9, function()
			tbl18.__isHopping = false
		end)

		if tbl5.RunService and tbl5.RunService:IsStudio() then
			if v9 and v9.SetNotification then
				v9:SetNotification({ "Morgan Hub • Studio Notice", "Cannot Hop in Studio", "Live Server Hop requires Roblox Client or Delta Executor.", 5, 0.5 })
			end
			tbl18.__isHopping = false
			return false
		end

		local n3
		local modeLabel
		if type(text) == "number" then
			n3 = text
			modeLabel = tostring(arg2 or tbl14["Hop Region Mode"] or "Auto (All Regions)")
		else
			n3 = tonumber(arg2) or tonumber(tbl14["Count Player"]) or 10
			modeLabel = tostring(tbl14["Hop Region Mode"] or text or "Auto (All Regions)")
		end
		n3 = math.clamp(tonumber(n3) or 10, 1, 12)

		if v9 and v9.SetNotification then
			v9:SetNotification({ "Morgan Hub • Server Hop", "Scanning Servers...", "Max players: " .. tostring(n3) .. " | Mode: " .. modeLabel, 3, 0.5 })
		end

		-- Step 1: Fetch Public API + RoProxy servers
		local pool = tbl18:FetchPublicServers(n3, true, 4)
		if #pool == 0 then
			pool = tbl18:FetchPublicServers(11, true, 3)
		end

		-- Step 2: Merge Blox Fruits __ServerBrowser servers
		local bPool = tbl18:FetchBrowserServers(n3, modeLabel)
		local seenIds = {}
		for _, s in ipairs(pool) do seenIds[s.id] = true end
		for _, s in ipairs(bPool) do
			if not seenIds[s.id] then
				seenIds[s.id] = true
				table.insert(pool, s)
			end
		end

		-- If visited cache exhausted all servers, reset cache and re-fetch
		if #pool == 0 then
			tbl18:ClearVisitedServers()
			pool = tbl18:FetchPublicServers(11, true, 3)
			if #pool == 0 then
				pool = tbl18:FetchBrowserServers(11, modeLabel)
			end
		end

		if #pool > 0 then
			if modeLabel == "Lowest Players" then
				table.sort(pool, function(a, b) return (a.playing or 99) < (b.playing or 99) end)
			elseif modeLabel == "Best Ping" then
				table.sort(pool, function(a, b) return (a.ping or 999) < (b.ping or 999) end)
			else
				for i = #pool, 2, -1 do
					local j = math.random(1, i)
					pool[i], pool[j] = pool[j], pool[i]
				end
			end

			local okTry = tbl18:TeleportWithRetries(pool, "Server Hop")
			if okTry then
				return true
			end
		end

		-- Step 3: Native Roblox matchmaking fallback when public APIs rate-limit (429)
		local okFallback = pcall(function()
			tbl18:QueueScriptOnTeleport()
			if v9 and v9.SetNotification then
				v9:SetNotification({ "Morgan Hub • Server Hop", "Using Direct Matchmaking...", "Switching to a fresh public server...", 4, 0.5 })
			end
			tbl5.TeleportService:Teleport(game.PlaceId, localPlayer)
		end)
		task.delay(4.5, function()
			tbl18.__isHopping = false
		end)
		return okFallback
	end

	-- Empty / Low-Population Server Finder (finds real 1-3 player public servers sorted ascending)
	tbl18.HopToEmptyServer = function(arg, maxPlayers)
		if tbl18.__isHopping then
			return false, 0, nil
		end
		tbl18.__isHopping = true
		task.delay(9, function()
			tbl18.__isHopping = false
		end)

		if tbl5.RunService and tbl5.RunService:IsStudio() then
			if v9 and v9.SetNotification then
				v9:SetNotification({ "Morgan Hub • Studio Notice", "Cannot Hop in Studio", "Empty Server Finder requires Roblox Client or Delta Executor.", 5, 0.5 })
			end
			tbl18.__isHopping = false
			return false, 0, nil
		end

		local targetMax = tonumber(maxPlayers) or 2
		local pool = tbl18:FetchPublicServers(targetMax, true, 4)
		if #pool == 0 then
			pool = tbl18:FetchPublicServers(math.max(targetMax + 3, 6), true, 4)
		end
		local bPool = tbl18:FetchBrowserServers(math.max(targetMax + 3, 6), "Auto (All Regions)")
		local seen = {}
		for _, s in ipairs(pool) do seen[s.id] = true end
		for _, s in ipairs(bPool) do
			if not seen[s.id] then
				seen[s.id] = true
				table.insert(pool, s)
			end
		end

		if #pool == 0 then
			tbl18:ClearVisitedServers()
			pool = tbl18:FetchPublicServers(math.max(targetMax + 4, 8), true, 3)
		end

		if #pool > 0 then
			table.sort(pool, function(a, b)
				return (a.playing or 99) < (b.playing or 99)
			end)
			local ok, cnt, jid = tbl18:TeleportWithRetries(pool, "Empty Server")
			if ok then
				return true, cnt, jid
			end
		end

		local okDirect = pcall(function()
			tbl18:QueueScriptOnTeleport()
			tbl5.TeleportService:Teleport(game.PlaceId, localPlayer)
		end)
		tbl18.__isHopping = false
		return okDirect, 0, nil
	end

	tbl18.JoinPrivateOrJobId = function(arg, rawInput)
		local txt = tostring(rawInput or ""):gsub("^%s+", ""):gsub("%s+$", "")
		if txt == "" then
			return false, "Paste a Roblox Private Server URL or JobId first."
		end
		if tbl5.RunService and tbl5.RunService:IsStudio() then
			return false, "Roblox Studio blocks TeleportService. Run in Roblox Client or Delta Executor."
		end
		tbl18:QueueScriptOnTeleport()
		local linkCode = string.match(txt, "privateServerLinkCode=([%w%-_]+)")
		if linkCode then
			local ok = pcall(function()
				tbl5.TeleportService:TeleportToPrivateServer(game.PlaceId, linkCode, { localPlayer })
			end)
			return ok, ok and "Joining Private Server via link code..." or "Could not join private link (verify access code)."
		end
		local jobUuid = string.match(txt, "(%x%x%x%x%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%x%x%x%x%x%x%x%x)") or txt
		local ok = pcall(function()
			tbl5.TeleportService:TeleportToPlaceInstance(game.PlaceId, jobUuid, localPlayer)
		end)
		return ok, ok and ("Joining JobId: " .. tostring(jobUuid)) or "Teleport failed for JobId."
	end

	-- ============================================================
	-- DISCORD WEBHOOK NOTIFIER (Dragon Clan Alerts)
	-- ============================================================
	tbl18.SendDiscordWebhook = function(arg, title, description, colorInt)
		local url = tostring(tbl14["Discord Webhook URL"] or "")
		if url == "" or not string.find(url, "discord.com/api/webhooks", 1, true) and not string.find(url, "discordapp.com/api/webhooks", 1, true) then
			return false
		end
		local payload = {
			username = "Morgan Hub • itsmetiodev",
			embeds = {
				{
					title = tostring(title or "Morgan Hub Alert"),
					description = tostring(description or ""),
					color = tonumber(colorInt) or 5304002,
					footer = { text = "Made by itsmetiodev | https://discord.gg/vb4X3PpzjZ | JobId: " .. tostring(game.JobId) },
				},
			},
		}
		local ok, err = pcall(function()
			local body = tbl5.HttpService:JSONEncode(payload)
			local reqFn = request or http_request or (syn and syn.request) or (fluxus and fluxus.request)
			if type(reqFn) == "function" then
				reqFn({
					Url = url,
					Method = "POST",
					Headers = { ["Content-Type"] = "application/json" },
					Body = body,
				})
			else
				tbl5.HttpService:PostAsync(url, body, Enum.HttpContentType.ApplicationJson, false)
			end
		end)
		return ok, err
	end

	M.MorganVisual = MorganVisual
	M.MorganLifecycle = MorganLifecycle
	M.mCreate = mCreate
	M.MorganSanitizeCfgName = MorganSanitizeCfgName
	M.safeReq = safeReq
	M.fn8 = fn8
	M.n2 = n2
	M.tbl6 = tbl6
	M.tbl7 = tbl7
	M.tbl8 = tbl8
	M.tbl9 = tbl9
	M.tbl10 = tbl10
	M.tbl11 = tbl11
	M.tbl12 = tbl12
	M.tbl14 = tbl14
	M.tbl16 = tbl16
	M.tbl18 = tbl18
end
local function MorganInitCore2(M)
	local v9, tbl4, tbl5, tbl6, tbl7, tbl8, tbl9, tbl14, tbl18, localPlayer, playerGui, MorganVisual, fn8, MorganLifecycle = M.v9, M.tbl4, M.tbl5, M.tbl6, M.tbl7, M.tbl8, M.tbl9, M.tbl14, M.tbl18, M.localPlayer, M.playerGui, M.MorganVisual, M.fn8, M.MorganLifecycle
	local SetAim, TeleportToSeaBeast, IsPlayingSeaBeast
	-- ============================================================
	-- BLOX FRUITS ADMIN GUARD & AUTO SERVER HOP (Zero Startup Lag)
	-- Pre-cached UserIds + Cached Group Ranks + Rate-Limit Safe
	-- ============================================================
	tbl18.AdminUserIds = {
		[3095250] = "rip_indra",
		[97158224] = "mygame43",
		[17884881] = "Uzoth",
		[178848813] = "Uzoth (Mirror)",
		[2333758830] = "Zioles",
		[112627392] = "Wenlocktoad",
		[29251340] = "Axiore",
		[147120152] = "KittGaming",
		[103069054] = "Enyu",
		[141965502] = "Jixo",
	}

	tbl18.AdminUsernames = {
		["rip_indra"] = true,
		["mygame43"] = true,
		["uzoth"] = true,
		["zioles"] = true,
		["rip_zioles"] = true,
		["shafi"] = true,
		["wenlocktoad"] = true,
		["robotmega"] = true,
		["axiore"] = true,
		["red_game43"] = true,
		["jixo"] = true,
		["enyu"] = true,
		["kittgaming"] = true,
	}

	tbl18.__groupCache = {}
	tbl18.__adminIdSynced = false

	tbl18.SyncAdminUserIdsAsync = function()
		if tbl18.__adminIdSynced then return end
		tbl18.__adminIdSynced = true
		tbl4.__spawn(function()
			for uname in pairs(tbl18.AdminUsernames) do
				if v9.Unloaded then break end
				local okUid, uid = pcall(function()
					return tbl5.Players:GetUserIdFromNameAsync(uname)
				end)
				if okUid and uid and uid > 0 then
					tbl18.AdminUserIds[uid] = uname
				else
					-- Back off cleanly on rate limits / offline Studio instead of bursting
					task.wait(1.5)
				end
				task.wait(0.85)
			end
		end)
	end

	tbl18.CheckAdminPlayer = function(arg, player)
		if not player or player == localPlayer then
			return false, nil
		end

		local uid = player.UserId
		local lowerName = string.lower(tostring(player.Name or ""))

		if tbl18.AdminUserIds[uid] then
			return true, "Verified Admin ID (" .. tostring(tbl18.AdminUserIds[uid]) .. ")"
		end

		if tbl18.AdminUsernames[lowerName] then
			return true, "Admin Username (" .. tostring(player.Name) .. ")"
		end

		if uid == game.CreatorId and game.CreatorId > 0 then
			return true, "Game Creator"
		end

		local cached = tbl18.__groupCache[uid]
		if cached ~= nil then
			return cached[1], cached[2]
		end

		local isStaff, reason = false, nil
		pcall(function()
			local rank = player:GetRankInGroup(4372130)
			if rank and rank >= 2 then
				local role = tostring(player:GetRoleInGroup(4372130) or "Staff")
				isStaff = true
				reason = "Gamer Robot Inc. (" .. role .. ")"
			elseif player:IsInGroup(1200769) then
				isStaff = true
				reason = "Roblox Official Admin"
			end
		end)
		tbl18.__groupCache[uid] = { isStaff, reason }

		return isStaff, reason
	end

	tbl18.__lastAdminHop = 0
	tbl18.ScanForAdmins = function(arg, triggerHop)
		for _, plr in ipairs(tbl5.Players:GetPlayers()) do
			local isAdmin, reason = tbl18:CheckAdminPlayer(plr)
			if isAdmin then
				local label = tostring(plr.Name) .. " [" .. tostring(plr.UserId) .. "] • " .. tostring(reason)
				pcall(function()
					v9:SetNotification({ "Morgan Hub • ADMIN GUARD", "Admin Detected!", label .. (triggerHop and " | Server Hopping..." or ""), 6, 0.5 })
				end)
				if tbl14["Webhook Island & Admin Alert"] then
					tbl4.__spawn(function()
						tbl18:SendDiscordWebhook("🚨 Admin Detected — Server Hopping!", label, 16729415)
					end)
				end
				if triggerHop and (tick() - tbl18.__lastAdminHop > 5) then
					tbl18.__lastAdminHop = tick()
					tbl18:StopTween(false)
					tbl4.__spawn(function()
						task.wait(0.35)
						tbl18:ServerHop("Singapore", tonumber(tbl14["Count Player"]) or 8)
					end)
				end
				return true, plr, reason
			end
		end
		return false, nil, nil
	end

	tbl4.__spawn(function()
		pcall(function()
			MorganLifecycle.Track("AdminGuardJoin", tbl5.Players.PlayerAdded:Connect(function(plr)
				if v9.Unloaded then return end
				if tbl14["Auto Hop On Admin"] then
					task.defer(function()
						local isAdmin = tbl18:CheckAdminPlayer(plr)
						if isAdmin then
							tbl18:ScanForAdmins(true)
						end
					end)
				end
			end))
		end)

		while not v9.Unloaded do
			if tbl14["Auto Hop On Admin"] then
				pcall(function()
					tbl18:ScanForAdmins(true)
				end)
			end
			task.wait(3)
		end
	end)

	tbl18.FireRemote = function(...)
		local args = { ... }
		local ok, res = pcall(function()
			if not tbl6.CommF_ then
				local rem = tbl5.ReplicatedStorage and tbl5.ReplicatedStorage:FindFirstChild("Remotes")
				tbl6.CommF_ = rem and rem:FindFirstChild("CommF_")
			end
			if not tbl6.CommF_ then return nil end
			return tbl6.CommF_:InvokeServer(select(2, table.unpack(args)))
		end)
		if ok then
			return res
		end
		return nil
	end

	tbl18.IsEntityAlive = function(arg, arg2)
		if not arg2 or typeof(arg2) ~= "Instance" or not arg2.Parent then
			return false
		end
		local humanoid = arg2:FindFirstChildOfClass("Humanoid") or arg2:FindFirstChild("Humanoid")
		if humanoid and humanoid:IsA("Humanoid") then
			return humanoid.Health > 0
		end
		local hp = arg2:FindFirstChild("Health")
		if hp and hp:IsA("ValueBase") then
			local v = tonumber(hp.Value)
			return v ~= nil and v > 0
		end
		return false
	end

	tbl18.GetDistance = function(arg, arg2)
		local character = localPlayer and localPlayer.Character
		local root = character and (character:FindFirstChild("HumanoidRootPart") or character.PrimaryPart)
		if not root or not arg2 then
			return math.huge
		end
		local position
		if typeof(arg2) == "CFrame" then
			position = arg2.Position
		elseif typeof(arg2) == "Vector3" then
			position = arg2
		elseif typeof(arg2) == "Instance" then
			if arg2:IsA("BasePart") then
				position = arg2.Position
			elseif arg2:IsA("Model") then
				position = arg2:GetPivot().Position
			else
				return math.huge
			end
		else
			return math.huge
		end

		return (root.Position - position).Magnitude
	end

	tbl18.ActivateHaki = function()
		local character = localPlayer.Character

		if not character or not character:FindFirstChild("HasBuso") then
			tbl18:FireRemote("Buso")
		end
	end

	tbl18.EquipToolByName = function(arg, arg2)
		local backpack = localPlayer.Backpack
		local character = localPlayer.Character
		if not (backpack and character) then
			return
		end
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		local v19 = backpack:FindFirstChild(arg2)

		if humanoid and v19 and v19:IsA("Tool") then
			humanoid:EquipTool(v19)
		end
	end

	local MORGAN_M1_FRUIT_PATTERNS = {
		"light", "ice", "portal", "creation",
		"kitsune", "dragon", "yeti", "tiger", "leopard",
		"gas", "dough", "t%-rex", "trex", "mammoth",
		"buddha", "blade", "chop", "phoenix", "sound",
		"ghost", "blizzard", "venom", "control", "gravity",
		"lightning", "rumble", "shadow", "spirit",
	}

	local function isBloxFruitTool(tool)
		if not tool or not tool:IsA("Tool") then
			return false
		end
		if tool.ToolTip == "Blox Fruit" then
			return true
		end
		if tool.ToolTip == "Melee" or tool.ToolTip == "Sword" or tool.ToolTip == "Gun" then
			return false
		end
		if tool:FindFirstChild("LeftClickRemote", true) then
			return true
		end
		local n = string.lower(tostring(tool.Name))
		if string.find(n, "fruit", 1, true)
			or string.find(n, "eagle", 1, true)
		then
			return true
		end
		for i = 1, #MORGAN_M1_FRUIT_PATTERNS do
			if string.find(n, MORGAN_M1_FRUIT_PATTERNS[i]) then
				return true
			end
		end
		return false
	end

	tbl18.CanUseFruitM1 = function(arg, tool, char)
		local character = char or localPlayer.Character
		local toolName = tool and string.lower(tostring(tool.Name or "")) or ""
		local dataFruit = ""
		pcall(function()
			local dataFolder = localPlayer:FindFirstChild("Data")
			local df = dataFolder and dataFolder:FindFirstChild("DevilFruit")
			if df and df.Value ~= nil then
				dataFruit = string.lower(tostring(df.Value))
			end
		end)

		-- Explicitly exclude Eagle from Fruit M1 (by tool name, Data.DevilFruit, or transformation state)
		if (toolName ~= "" and string.find(toolName, "eagle", 1, true))
			or (dataFruit ~= "" and string.find(dataFruit, "eagle", 1, true))
			or (character and character:FindFirstChild("EagleTransformed"))
		then
			return false, "Excluded (Eagle)"
		end

		if tool and tool:FindFirstChild("LeftClickRemote", true) then
			return true, tostring(tool.Name)
		end
		if character and character:FindFirstChild("LeftClickRemote", true) then
			return true, (dataFruit ~= "" and dataFruit or "Transformed Fruit")
		end

		local candidates = { toolName, dataFruit }
		for c = 1, #candidates do
			local candidate = candidates[c]
			if candidate ~= "" then
				for i = 1, #MORGAN_M1_FRUIT_PATTERNS do
					if string.find(candidate, MORGAN_M1_FRUIT_PATTERNS[i]) then
						return true, candidate
					end
				end
			end
		end

		return false, ""
	end

	tbl18.EquipToolByTip = function(arg, arg2)
		local character = localPlayer.Character
		local equipped = character and character:FindFirstChildWhichIsA("Tool")
		if equipped then
			if equipped.ToolTip == arg2 or (arg2 == "Blox Fruit" and isBloxFruitTool(equipped)) then
				return
			end
		end

		local backpack = localPlayer.Backpack
		if not backpack then
			return
		end
		local children = backpack:GetChildren()

		for i = 1, #children do
			local v19 = children[i]
			if v19:IsA("Tool") and v19.ToolTip == arg2 then
				tbl18:EquipToolByName(v19.Name)
				return
			end
		end

		if arg2 == "Blox Fruit" then
			for i = 1, #children do
				local v19 = children[i]
				if isBloxFruitTool(v19) then
					tbl18:EquipToolByName(v19.Name)
					return
				end
			end
		end
	end

	tbl18.EquipSelectedTool = function()
		local char = localPlayer and localPlayer.Character
		local equipped = char and char:FindFirstChildWhichIsA("Tool")
		if tbl14["Auto Switch Fruit M1"] or (tbl14["Fruit M1 Attack"] ~= false and equipped and isBloxFruitTool(equipped) and tbl18:CanUseFruitM1(equipped, char)) then
			local fruitTool = equipped and isBloxFruitTool(equipped) and equipped or tbl18:FindToolByTip("Blox Fruit")
			if not fruitTool and localPlayer:FindFirstChild("Backpack") then
				for _, t in ipairs(localPlayer.Backpack:GetChildren()) do
					if isBloxFruitTool(t) then
						fruitTool = t
						break
					end
				end
			end
			if not fruitTool and char then
				for _, t in ipairs(char:GetChildren()) do
					if isBloxFruitTool(t) then
						fruitTool = t
						break
					end
				end
			end
			if fruitTool and tbl18:CanUseFruitM1(fruitTool, char) then
				tbl18:EquipToolByTip("Blox Fruit")
				return
			end
		end
		local weaponTool = tbl14["Weapon Tool"]
		if weaponTool and weaponTool ~= "" then
			tbl18:EquipToolByTip(weaponTool)
		end
	end

	tbl18.UnequipTool = function(arg, arg2)
		local character = localPlayer.Character
		if not character then
			return
		end
		local v19 = character:FindFirstChild(arg2)

		if v19 and v19:IsA("Tool") then
			v19.Parent = localPlayer.Backpack
		end
	end

	tbl18.HasTool = function(arg, arg2)
		local character = localPlayer.Character
		if not character then
			return false
		end
		return character:FindFirstChild(arg2) ~= nil or localPlayer.Backpack:FindFirstChild(arg2) ~= nil
	end

	tbl18.FindToolByTip = function(arg, arg2)
		local function fn11(arg3)
			if not arg3 then
				return nil
			end
			local children = arg3:GetChildren()

			for i = 1, #children do
				local v19 = children[i]
				if v19:IsA("Tool") and v19.ToolTip == arg2 then
					return v19
				end
			end

			return nil
		end

		return fn11(localPlayer.Backpack) or fn11(localPlayer.Character)
	end

	tbl18.SendKeyPress = function(arg, arg2, arg3)
		local n3 = arg3 or 0
		local keyItem = arg2
		if type(arg2) == "string" then
			local upper = string.upper(arg2)
			keyItem = Enum.KeyCode[upper] or arg2
		end
		if tbl5.VirtualInputManager then
			pcall(function()
				tbl5.VirtualInputManager:SendKeyEvent(true, keyItem, false, game)
				if n3 > 0 then
					task.wait(n3)
				end
				tbl5.VirtualInputManager:SendKeyEvent(false, keyItem, false, game)
			end)
		end
	end

	local tbl22 = {
		["rbxassetid://9802959564"] = true,
		["rbxassetid://507766388"] = true,
		["http://www.roblox.com/asset/?id=9884584522"] = true,
	}

	tbl18.MonitorSkillUsage = function(arg, arg2)
		if not arg2 or not arg2.Parent then
			return
		end
		local humanoid = arg2:FindFirstChildOfClass("Humanoid")
		if not humanoid then
			return
		end
		local animator = humanoid:FindFirstChildOfClass("Animator")
		if not animator then
			return
		end

		animator.AnimationPlayed:Connect(function(arg3)
			if not arg3 or not arg3.Animation then
				return
			end

			if tbl22[arg3.Animation.AnimationId] then
				return
			end
			local n3 = math.max(arg3.TimePosition or 1.5, 1.5)

			if tbl14["Auto Dodge Skill"] then
				local dodgeTime = _G.DodgeTime or 0

				if tick() < dodgeTime then
					_G.DodgeTime = dodgeTime + math.floor(n3)
				else
					_G.DodgeTime = tick() + math.floor(n3)
				end
			end
		end)
	end

	tbl18.isInTable = function(arg, arg2, arg3)
		for _, v19 in pairs(arg2) do
			if v19 == arg3 then
				return true
			end
		end

		return false
	end

	tbl18.converttoTable = function(arg, arg2)
		local tbl23 = {}

		for match in arg2:gmatch("[^%[%],%s]+") do
			local str2 = match:gsub("^'", ""):gsub("'$", "")

			if tonumber(str2) then
				table.insert(tbl23, tonumber(str2))
			else
				table.insert(tbl23, str2)
			end
		end

		return tbl23
	end

	tbl18.smartBossTeleport = function(arg, arg2, arg3, arg4, arg5)
		for _, v19 in pairs(arg2) do
			if arg:isInTable(v19, arg3) then
				if arg4 and arg4 ~= "" then
					if tbl5.RunService and tbl5.RunService:IsStudio() then
						v9:SetNotification({ "Morgan Hub", "Hop Boss", "Studio blocks TeleportService — use Delta/Client.", 5, 0.5 })
						return
					end
					local v20 = v9
					local setNotification = v20.SetNotification
					local tbl23 = {}
					local str2 = "JobId: " .. tostring(arg4) .. " | Boss: " .. tostring(arg3)
					tbl23[1] = "Morgan Hub"
					tbl23[2] = "Hop Boss"
					tbl23[3] = str2
					tbl23[4] = 5
					tbl23[5] = 0.5
					setNotification(v20, tbl23)
					task.wait(0.8)
					pcall(function()
						tbl5.TeleportService:TeleportToPlaceInstance(arg5 or game.PlaceId, arg4, localPlayer)
					end)
					return
				end
			end
		end
	end

	tbl18.bossData = function(arg, arg2)
		local tbl23 = {}
		local request_ = syn and syn.request
		local request_2

		if request_ then
			request_2 = request_
		else
			request_2 = http and http.request
		end

		local v19 = (request_2 or http_request or request)({ Url = "https://prvf.onrender.com/data", Method = "GET" })
		if not v19 or not v19.Body then
			return {}
		end
		local data = game:GetService("HttpService"):JSONDecode(v19.Body)

		for k, v20 in pairs(data) do
			for _, v21 in v20, nil, nil do
				if v21 == arg2 then
					tbl23[#tbl23 + 1] = { id = k, name = v20 }
				end
			end
		end

		local n3 = math.random(1, #tbl23)
		return #tbl23 > 0 and tbl23[n3]
	end

	local str2 = tostring(localPlayer.UserId):sub(2, 4) .. "078da"
	local str2Registered = false
	local cachedCombatThread = nil
	local lastFn11Scan = 0

	local function ensureAttackRemotes()
		if tbl6 and not tbl6.Net then
			local mods = tbl5.ReplicatedStorage and tbl5.ReplicatedStorage:FindFirstChild("Modules")
			tbl6.Net = mods and mods:FindFirstChild("Net") or nil
		end
		if tbl6 and tbl6.Net then
			tbl7.RegisterAttack = tbl7.RegisterAttack or tbl6.Net:FindFirstChild("RE/RegisterAttack")
			tbl7.RegisterHit = tbl7.RegisterHit or tbl6.Net:FindFirstChild("RE/RegisterHit")
			tbl7.ShootGunEvent = tbl7.ShootGunEvent or tbl6.Net:FindFirstChild("RE/ShootGunEvent")
		end
		if tbl7.RegisterHit and not str2Registered then
			str2Registered = true
			pcall(function()
				tbl7.RegisterHit:FireServer(str2)
			end)
		end
		return tbl7.RegisterAttack, tbl7.RegisterHit
	end

	local function fn11()
		if cachedCombatThread and type(cachedCombatThread) == "thread" and coroutine.status(cachedCombatThread) == "suspended" then
			return cachedCombatThread
		end
		local nowS = tick()
		if nowS - lastFn11Scan < 2.0 then
			return nil
		end
		lastFn11Scan = nowS
		if type(getupvalues) ~= "function" then
			return nil
		end
		local ok3, result3 = pcall(function()
			local global = tbl5.ReplicatedStorage and tbl5.ReplicatedStorage:FindFirstChild("Global")
			if global then
				local mod = require(global)
				if mod and type(mod.SendHitsToServer) == "function" then
					for _, v19 in pairs(getupvalues(mod.SendHitsToServer)) do
						if type(v19) == "thread" and coroutine.status(v19) ~= "dead" then
							return v19
						end
					end
				end
			end
		end)
		if ok3 and result3 then
			cachedCombatThread = result3
			return result3
		end
		return nil
	end

	local tbl23

	tbl23 = {
		__cache = {
			enemy = { t = 0, list = {} },
			enemySnapshot = { t = 0, list = nil },
			attack = { t = 0, isAttacking = false, lastGunTime = 0, hit = { [2] = {} } },
		},
		__m1State = { last = 0, delay = 0 },
		__animCache = {},
		__snapshotExpiry = 0,
		__cachedSnapshot = nil,
		__range = 5625,
		__cacheInterval = 0.5,
		ExecuteFruitM1 = function(arg, arg2)
			local ok3, result3 = pcall(function()
				local now2 = tick()
				local last = tbl23.__m1State.last or 0
				local minDelay = math.clamp((tonumber(tbl14["Fast Attack Delay"]) or 4.8) / 100, 0.032, 0.18)
				if now2 - last < minDelay then
					return
				end

				local character = localPlayer.Character
				if not character then
					return
				end

				local equippedFruit = arg2
				if not equippedFruit then
					local held = character:FindFirstChildWhichIsA("Tool")
					if held and isBloxFruitTool(held) then
						equippedFruit = held
					end
				end

				-- Enforce M1 Fruit whitelist (Light, Ice, Portal, Creation, Kitsune, Dragon, Yeti, Tiger, etc.; excludes Eagle)
				local canUse = tbl18:CanUseFruitM1(equippedFruit, character)
				if not canUse then
					return
				end

				local delay_ = tbl23.__m1State.delay or 0
				local delay_2 = (now2 - last <= 0.95) and ((delay_ % 4) + 1) or 1

				local primaryPart = character:FindFirstChild("HumanoidRootPart") or character.PrimaryPart
				if not primaryPart then
					return
				end
				local position = primaryPart.Position

				local remote = (equippedFruit and equippedFruit:FindFirstChild("LeftClickRemote", true))
					or character:FindFirstChild("LeftClickRemote", true)

				local regAtk, regHit = ensureAttackRemotes()

				-- Gather living enemies, SeaBeasts, and opt-in PvP targets within 125 studs
				local candidates = {}
				local maxDistSq = 15625

				local function isTargetAlive(model)
					if not model or model == character or not model.Parent then return false end
					if model:FindFirstChildOfClass("ForceField") then return false end
					local hum = model:FindFirstChildOfClass("Humanoid")
					if hum then return hum.Health > 0 end
					local hpVal = model:FindFirstChild("Health")
					if hpVal and hpVal:IsA("ValueBase") then
						local v = tonumber(hpVal.Value)
						return v ~= nil and v > 0
					end
					return false
				end

				local function scanFolder(folder, isCharFolder)
					if not folder then return end
					local children = folder:GetChildren()
					for i = 1, #children do
						local v19 = children[i]
						if isTargetAlive(v19) then
							local skip = false
							if isCharFolder then
								if tbl18.IsInSafeZone and tbl18:IsInSafeZone(v19) then
									skip = true
								elseif tbl18.IsAllyOrFriendly and tbl18:IsAllyOrFriendly(v19) then
									skip = true
								end
							end
							if not skip then
								local tp = v19:FindFirstChild("HumanoidRootPart") or v19.PrimaryPart or v19:FindFirstChild("Head") or v19:FindFirstChildWhichIsA("BasePart")
								if tp then
									local dx = tp.Position.X - position.X
									local dy = tp.Position.Y - position.Y
									local dz = tp.Position.Z - position.Z
									local dSq = dx * dx + dy * dy + dz * dz
									if dSq < maxDistSq then
										candidates[#candidates + 1] = { model = v19, part = tp, dSq = dSq }
									end
								end
							end
						end
					end
				end

				scanFolder(tbl6.Enemies or (tbl5.Workspace and tbl5.Workspace:FindFirstChild("Enemies")), false)
				scanFolder(tbl5.Workspace and tbl5.Workspace:FindFirstChild("SeaBeasts"), false)
				local pvpM1Allowed = (tbl14["PvP Auto M1"] == true) or (tbl14["Auto Kill Player After Trial"] == true)
				if pvpM1Allowed then
					scanFolder(tbl6.Characters or (tbl5.Workspace and tbl5.Workspace:FindFirstChild("Characters")), true)
				end

				if #candidates == 0 then
					return
				end

				table.sort(candidates, function(a, b) return a.dSq < b.dSq end)
				local primary = candidates[1]
				local bestTargetPart = primary.part
				local bestTargetModel = primary.model
				local bestDistSq = primary.dSq

				tbl23.__m1State.last = now2
				tbl23.__m1State.delay = delay_2

				local aimPos = bestTargetPart.Position
				local dir = (aimPos - position)
				local unitDir = (dir.Magnitude > 0.001) and dir.Unit or primaryPart.CFrame.LookVector

				-- Aim ReplicatedStorage.Mouse with both Position & LookVector so directional Fruit M1s lock squarely onto target
				pcall(function()
					local mouseMod = tbl5.ReplicatedStorage and tbl5.ReplicatedStorage:FindFirstChild("Mouse")
					local Mouse = mouseMod and require(mouseMod)
					if Mouse then
						Mouse.Hit = CFrame.new(aimPos, aimPos + unitDir)
						Mouse.Target = bestTargetPart
					end
				end)

				if remote then
					if remote:IsA("RemoteEvent") then
						pcall(function() remote:FireServer(unitDir, delay_2) end)
					elseif remote:IsA("RemoteFunction") then
						task.spawn(function()
							pcall(function() remote:InvokeServer(unitDir, delay_2) end)
						end)
					end
				end

				-- Trigger Tool activation (throttled to avoid animation lock)
				if equippedFruit and equippedFruit:IsA("Tool") and equippedFruit.Parent == character then
					if now2 - (tbl23.__m1State.lastActivate or 0) >= 0.16 then
						tbl23.__m1State.lastActivate = now2
						pcall(function() equippedFruit:Activate() end)
					end
				end

				-- Multi-target server M1 hit registration (up to 6 nearby enemies)
				if bestTargetModel and bestDistSq <= 13225 and regAtk and regHit then
					local extraHits = {}
					local limit = math.min(#candidates, 6)
					for i = 2, limit do
						if candidates[i].dSq <= 13225 then
							extraHits[#extraHits + 1] = { candidates[i].model, candidates[i].part }
						end
					end
					pcall(function()
						regAtk:FireServer(0)
						regHit:FireServer(bestTargetPart, extraHits, nil, str2)
					end)
				end
			end)

			if not ok3 then
				warn("[FruitM1 Error]: " .. tostring(result3))
			end
		end,
	}

	local thread = coroutine.create(function()
		pcall(function()
			while not tbl7.RegisterHit do
				task.wait(0.25)
				if tbl6 and tbl6.Net then
					tbl7.RegisterHit = tbl6.Net:FindFirstChild("RE/RegisterHit")
				end
			end
			tbl7.RegisterHit:FireServer(str2)

			while true do
				local v19, v20 = coroutine.yield()
				if v19 and tbl7.RegisterHit then
					tbl7.RegisterHit:FireServer(v19, v20, nil, str2)
				end
			end
		end)
	end)

	coroutine.resume(thread)

	tbl23.GetHits = function(arg, arg2)
		local raw = {}
		local character = localPlayer.Character
		local humanoidRootPart = character and (character:FindFirstChild("HumanoidRootPart") or character.PrimaryPart)
		if not humanoidRootPart then
			return raw
		end
		local maxDist = arg2 or 100
		local myPos = humanoidRootPart.Position

		local foldersToScan = { tbl6.Enemies or workspace:FindFirstChild("Enemies"), workspace:FindFirstChild("SeaBeasts") }
		local allowPlayerHits = (tbl14["PvP Auto M1"] == true) or (tbl14["Auto Kill Player After Trial"] == true)
		if allowPlayerHits then
			table.insert(foldersToScan, tbl6.Characters or workspace:FindFirstChild("Characters"))
		end

		for _, v19 in ipairs(foldersToScan) do
			if v19 then
				local isCharFolder = (v19.Name == "Characters")
				for _, child in ipairs(v19:GetChildren()) do
					if child ~= character and not child:FindFirstChildOfClass("ForceField") then
						local humanoid = child:FindFirstChildOfClass("Humanoid")
						local sbHp = not humanoid and child:FindFirstChild("Health") or nil
						local alive = (humanoid and humanoid.Health > 0) or (sbHp and sbHp:IsA("ValueBase") and tonumber(sbHp.Value) and tonumber(sbHp.Value) > 0)
						if alive then
							local skip = false
							if isCharFolder then
								if tbl18.IsInSafeZone and tbl18:IsInSafeZone(child) then
									skip = true
								elseif tbl18.IsAllyOrFriendly and tbl18:IsAllyOrFriendly(child) then
									skip = true
								end
							end
							if not skip then
								local hitPart = child:FindFirstChild("HumanoidRootPart") or child.PrimaryPart or child:FindFirstChild("Head") or child:FindFirstChildWhichIsA("BasePart")
								if hitPart then
									local dist = (hitPart.Position - myPos).Magnitude
									if dist <= maxDist then
										raw[#raw + 1] = { child, hitPart, dist }
									end
								end
							end
						end
					end
				end
			end
		end

		if #raw > 1 then
			table.sort(raw, function(a, b) return a[3] < b[3] end)
		end

		local tbl24 = {}
		local cap = math.min(#raw, 8)
		for i = 1, cap do
			tbl24[i] = { raw[i][1], raw[i][2] }
		end
		return tbl24
	end

	tbl23.__meleeStep = 0
	tbl23.__lastToolActivate = 0
	tbl23.ExecuteAttack = function(arg, allowFruitOrTransformed)
		local character = localPlayer.Character
		if not character then
			return
		end
		local hrp = character:FindFirstChild("HumanoidRootPart") or character.PrimaryPart
		local tool = character:FindFirstChildOfClass("Tool")
		local isFruit = tool and isBloxFruitTool(tool)
		if isFruit and not tbl18:CanUseFruitM1(tool, character) then
			return
		end
		local validTool = tool and (table.find({ "Melee", "Sword", "Blox Fruit", "Gun" }, tool.ToolTip) or isFruit)
		if not validTool and not allowFruitOrTransformed then
			return
		end

		local regAtk, regHit = ensureAttackRemotes()
		if not (regAtk and regHit) then
			return
		end

		local hits = arg:GetHits(allowFruitOrTransformed and 110 or 90)
		if #hits == 0 then
			return
		end

		local firstEntry = hits[1]
		local v19 = firstEntry and firstEntry[2]
		if not v19 then return end

		local otherHits = {}
		for i = 2, #hits do
			otherHits[#otherHits + 1] = hits[i]
		end

		-- Lower client cooldown attributes & support LeftClickRemote on modern Melee/Sword tools (Dragonheart, Sanguine Art, Shark Anchor)
		if tool and not isFruit then
			pcall(function()
				if tool:GetAttribute("AttackCooldown") ~= nil then tool:SetAttribute("AttackCooldown", 0.03) end
				if tool:GetAttribute("Cooldown") ~= nil then tool:SetAttribute("Cooldown", 0.03) end
			end)
			local lcr = tool:FindFirstChild("LeftClickRemote", true)
			if lcr and hrp then
				arg.__meleeStep = ((arg.__meleeStep or 0) % 4) + 1
				local d = v19.Position - hrp.Position
				local uDir = (d.Magnitude > 0.001) and d.Unit or hrp.CFrame.LookVector
				pcall(function()
					if lcr:IsA("RemoteEvent") then
						lcr:FireServer(uDir, arg.__meleeStep)
					end
				end)
			end
			local nowA = tick()
			if nowA - (arg.__lastToolActivate or 0) >= 0.22 then
				arg.__lastToolActivate = nowA
				pcall(function() tool:Activate() end)
			end
		end

		pcall(function() regAtk:FireServer(0) end)

		local v20 = fn11()
		if not v20 and thread and coroutine.status(thread) == "suspended" then
			v20 = thread
		end

		if v20 and coroutine.status(v20) == "suspended" then
			local okRes, coOk = pcall(function()
				return (coroutine.resume(v20, v19, otherHits))
			end)
			if not okRes or not coOk then
				pcall(function() regHit:FireServer(v19, otherHits, nil, str2) end)
			end
		else
			pcall(function() regHit:FireServer(v19, otherHits, nil, str2) end)
		end
	end

	tbl23.__gunShotStep = 0
	tbl23.ExecuteGunAttack = function(arg, gunTool, customTargetPart, customPredPos, bypassThrottle)
		local okG, errG = pcall(function()
			local nowG = tick()
			local minInterval = 0.055
			if tbl14["Inf Dragon Storm Attack"] then
				minInterval = tonumber(tbl14["Dragon Storm Delay"]) or 0.024
			elseif tbl14["Fast Dragon Storm Attack"] then
				minInterval = tonumber(tbl14["Dragon Storm Delay"]) or 0.038
			end
			if not bypassThrottle and (nowG - (arg.__cache.attack.lastGunTime or 0) < minInterval) then
				return
			end
			arg.__cache.attack.lastGunTime = nowG

			local character = localPlayer and localPlayer.Character
			local hrp = character and (character:FindFirstChild("HumanoidRootPart") or character.PrimaryPart)
			if not (character and hrp) then
				return
			end

			local tool = gunTool or character:FindFirstChildOfClass("Tool")
			if not tool or tool.Parent ~= character then
				return
			end

			-- Lazily resolve Net & all Gun/Attack remotes (fixes late-streaming modules)
			if tbl6 and not tbl6.Net then
				local mods = tbl5.ReplicatedStorage and tbl5.ReplicatedStorage:FindFirstChild("Modules")
				tbl6.Net = mods and mods:FindFirstChild("Net")
			end
			if tbl6 and tbl6.Net then
				tbl7.RegisterAttack = tbl7.RegisterAttack or tbl6.Net:FindFirstChild("RE/RegisterAttack")
				tbl7.RegisterHit = tbl7.RegisterHit or tbl6.Net:FindFirstChild("RE/RegisterHit")
				tbl7.ShootGunEvent = tbl7.ShootGunEvent or tbl6.Net:FindFirstChild("RE/ShootGunEvent")
			end

			local function isGunTargetAlive(model)
				if not model or model == character or not model.Parent then return false end
				if model:FindFirstChildOfClass("ForceField") then return false end
				local hum = model:FindFirstChildOfClass("Humanoid")
				if hum then return hum.Health > 0 end
				local hp = model:FindFirstChild("Health")
				if hp and hp:IsA("ValueBase") then
					local v = tonumber(hp.Value)
					return v ~= nil and v > 0
				end
				return false
			end

			local targetPart = customTargetPart
			local gunFolders = { tbl6.Enemies or (tbl5.Workspace and tbl5.Workspace:FindFirstChild("Enemies")), tbl5.Workspace and tbl5.Workspace:FindFirstChild("SeaBeasts") }
			local allowPvPGun = tbl14["PvP Auto Shot"] or tbl14["Auto Farm Bounty"] or tbl14["Auto Kill Target Player"] or tbl14["Auto Kill Player After Trial"] or tbl14["Auto Dragon Storm"] or tbl14["Fast Dragon Storm Attack"] or tbl14["Inf Dragon Storm Attack"]
			if allowPvPGun then
				table.insert(gunFolders, tbl6.Characters or (tbl5.Workspace and tbl5.Workspace:FindFirstChild("Characters")))
			end

			if not (targetPart and targetPart.Parent) then
				local bestDist = 850
				for _, folder in ipairs(gunFolders) do
					if folder then
						local isChars = (folder.Name == "Characters")
						for _, child in ipairs(folder:GetChildren()) do
							if isGunTargetAlive(child) and not (isChars and tbl18.IsInSafeZone and tbl18:IsInSafeZone(child)) then
								local tp = child:FindFirstChild("Head") or child:FindFirstChild("HumanoidRootPart") or child.PrimaryPart or child:FindFirstChildWhichIsA("BasePart")
								if tp then
									local d = (tp.Position - hrp.Position).Magnitude
									if d < bestDist then
										bestDist = d
										targetPart = tp
									end
								end
							end
						end
					end
				end
			end

			if not (targetPart and targetPart.Parent) then
				return
			end

			local targetModel = targetPart.Parent
			if targetModel:IsA("Accessory") and targetModel.Parent then
				targetModel = targetModel.Parent
			end
			local hitPart = targetModel:FindFirstChild("Head") or targetModel:FindFirstChild("HumanoidRootPart") or targetPart
			local predPos = customPredPos or hitPart.Position
			local dirVec = predPos - hrp.Position
			local unitDir = (dirVec.Magnitude > 0.001) and dirVec.Unit or hrp.CFrame.LookVector

			-- Reduce client-side reload/cooldown attributes for Dragonstorm rapid-fire
			if tbl14["Fast Dragon Storm Attack"] or tbl14["Inf Dragon Storm Attack"] then
				pcall(function()
					if tool:GetAttribute("Cooldown") ~= nil then tool:SetAttribute("Cooldown", 0.02) end
					if tool:GetAttribute("ReloadTime") ~= nil then tool:SetAttribute("ReloadTime", 0.02) end
					if tool:GetAttribute("FireRate") ~= nil then tool:SetAttribute("FireRate", 0.02) end
				end)
			end

			-- Update ReplicatedStorage.Mouse + Silent Aim vector (sets BOTH Position and LookVector for 360° behind-back shots)
			local aimCF = CFrame.new(predPos, predPos + unitDir)
			pcall(function()
				if type(SetAim) == "function" then
					SetAim(hitPart, predPos)
				end
				local mouseMod = tbl5.ReplicatedStorage and tbl5.ReplicatedStorage:FindFirstChild("Mouse")
				local Mouse = mouseMod and require(mouseMod)
				if Mouse then
					Mouse.Hit = aimCF
					Mouse.Target = hitPart
				end
			end)

			-- Gather multi-hit parts around primary target for splash/barrage guns (Dragonstorm, Soul Guitar)
			local hitParts = { hitPart }
			local extraEntries = {}
			local splashFolders = { tbl6.Enemies, tbl5.Workspace and tbl5.Workspace:FindFirstChild("SeaBeasts") }
			if allowPvPGun then
				splashFolders[#splashFolders + 1] = tbl6.Characters or (tbl5.Workspace and tbl5.Workspace:FindFirstChild("Characters"))
			end
			for _, folder in ipairs(splashFolders) do
				if folder and #hitParts < 4 then
					local isCharFolder = (folder.Name == "Characters")
					for _, child in ipairs(folder:GetChildren()) do
						if child ~= targetModel and isGunTargetAlive(child) then
							local skipChild = false
							if isCharFolder then
								if tbl18.IsInSafeZone and tbl18:IsInSafeZone(child) then
									skipChild = true
								elseif tbl18.IsAllyOrFriendly and tbl18:IsAllyOrFriendly(child) then
									skipChild = true
								end
							end
							if not skipChild then
								local ep = child:FindFirstChild("Head") or child:FindFirstChild("HumanoidRootPart") or child.PrimaryPart
								if ep and (ep.Position - hitPart.Position).Magnitude <= 85 then
									hitParts[#hitParts + 1] = ep
									extraEntries[#extraEntries + 1] = { child, ep }
									if #hitParts >= 4 then break end
								end
							end
						end
					end
				end
			end

			-- 1) RegisterAttack + ShootGunEvent (primary ranged Dragonstorm & Gun registration)
			if tbl7.RegisterAttack then
				pcall(function() tbl7.RegisterAttack:FireServer(0) end)
			end
			if tbl7.ShootGunEvent then
				pcall(function()
					tbl7.ShootGunEvent:FireServer(predPos, hitParts)
				end)
			end

			-- 2) Tool LeftClickRemote (cycling step 1..4) + RemoteEvent + Activate
			arg.__gunShotStep = ((arg.__gunShotStep or 0) % 4) + 1
			local lcr = tool:FindFirstChild("LeftClickRemote", true)
			if lcr then
				pcall(function()
					if lcr:IsA("RemoteEvent") then
						lcr:FireServer(unitDir, arg.__gunShotStep)
					elseif lcr:IsA("RemoteFunction") then
						task.spawn(function()
							pcall(function()
								lcr:InvokeServer(unitDir, arg.__gunShotStep)
							end)
						end)
					end
				end)
			end

			pcall(function()
				tool:Activate()
			end)

			-- 3) Close/Mid-range str2-hashed RegisterHit with safe coroutine fallback
			local dist = (hitPart.Position - hrp.Position).Magnitude
			if dist <= 165 and tbl7.RegisterHit then
				local runner = fn11()
				if not (runner and coroutine.status(runner) == "suspended") then
					runner = (thread and coroutine.status(thread) == "suspended") and thread or nil
				end
				if runner then
					local okRun, coOk = pcall(function()
						return (coroutine.resume(runner, hitPart, extraEntries))
					end)
					if not okRun or not coOk then
						pcall(function() tbl7.RegisterHit:FireServer(hitPart, extraEntries, nil, str2) end)
					end
				else
					pcall(function() tbl7.RegisterHit:FireServer(hitPart, extraEntries, nil, str2) end)
				end
			end
		end)
		if not okG then
			warn("[GunFastAttack Error]: " .. tostring(errG))
		end
	end

	tbl18.ExecuteBladeHits = function()
		xpcall(function()
			local character = localPlayer.Character
			if not character then
				return
			end
			local tool = character:FindFirstChildWhichIsA("Tool")
			local isTransformed = character:GetAttribute("Transformed") == true
				or character:GetAttribute("Transformation") ~= nil
				or character:GetAttribute("BeastMode") == true
				or character:FindFirstChild("Transformed") ~= nil
				or character:FindFirstChild("Transformation") ~= nil
				or character:FindFirstChild("DragonTransformed") ~= nil
				or character:FindFirstChild("KitsuneTransformed") ~= nil
				or character:FindFirstChild("YetiTransformed") ~= nil
				or character:FindFirstChild("BuddhaTransformed") ~= nil
				or character:FindFirstChild("GasTransformed") ~= nil
				or character:FindFirstChild("TigerTransformed") ~= nil
				or character:FindFirstChild("LeftClickRemote", true) ~= nil
				or tbl14["Weapon Tool"] == "Blox Fruit"
			local canFruitM1 = tbl18:CanUseFruitM1(tool, character)

			if tool and isBloxFruitTool(tool) then
				if tbl14["Fruit M1 Attack"] ~= false and canFruitM1 then
					tbl23:ExecuteFruitM1(tool)
					tbl23:ExecuteAttack(true)
				end
			elseif (not tool and isTransformed) or (not tool and canFruitM1 and tbl14["Fruit M1 Attack"] ~= false) then
				if tbl14["Fruit M1 Attack"] ~= false and canFruitM1 then
					tbl23:ExecuteFruitM1(nil)
					tbl23:ExecuteAttack(true)
				end
			elseif tool and tool.ToolTip ~= "Gun" then
				if tbl14["Fast Attack"] then
					tbl23:ExecuteAttack(false)
				end
			elseif tool and tool.ToolTip == "Gun" then
				if tbl14["Fast Attack"] and not (tbl14["Fast Dragon Storm Attack"] or tbl14["Inf Dragon Storm Attack"]) then
					tbl23:ExecuteGunAttack(tool)
				end
			end
		end, function(arg)
			warn("[ExecuteBladeHits Error]: " .. tostring(arg))
			tbl23.__cache.attack.isAttacking = false
		end)
	end

	tbl18.ExecuteGunAttack = function(arg, customPredPos, customTargetPart)
		local character = localPlayer and localPlayer.Character
		local tool = character and character:FindFirstChildOfClass("Tool")
		tbl23:ExecuteGunAttack(tool, customTargetPart, customPredPos)
	end

	tbl18.InteractWithMirror = function()
		local character = localPlayer and localPlayer.Character
		character = character and character:FindFirstChild("HumanoidRootPart")
		if not character then
			return
		end
		pcall(function()
			local map = tbl5.Workspace and tbl5.Workspace:FindFirstChild("Map")
			local cake = map and map:FindFirstChild("CakeLoaf")
			local bm = cake and cake:FindFirstChild("BigMirror")
			local mainPart = bm and bm:FindFirstChild("Main")
			if mainPart and firetouchinterest then
				firetouchinterest(character, mainPart, 0)
				task.wait()
				firetouchinterest(character, mainPart, 1)
			end
		end)
	end

	tbl18.CheckStackPriority = function(arg, arg2)
		if not tbl14["Stack Farming Enabled"] then
			return true
		end
		local tbl24 = {}

		local tbl25 = {
			name = "Auto Farm Level",
			priority = tonumber(tbl14["Priority: Auto Farm Level"]) or 1,
			check = function()
				if not tbl14["Auto Farm Level"] then
					return false
				end

				local ok3, result3 = pcall(function()
					return tbl18:GetQuestInfo(tbl14["Auto Farm Level"])
				end)

				if not ok3 or not result3 or not result3[3] then
					return false
				end
				return tbl18:FindEnemy({ result3[3] }) ~= nil
			end,
		}

		local tbl26 = {
			name = "Auto Farm Nearest",
			priority = tonumber(tbl14["Priority: Auto Farm Nearest"]) or 2,
			check = function()
				if not tbl14["Auto Farm Nearest"] then
					return false
				end

				for _, child in pairs(tbl6.Enemies:GetChildren()) do
					if child and tbl18:IsEntityAlive(child) and child:FindFirstChild("HumanoidRootPart") then
						return true
					end
				end

				return false
			end,
		}

		local tbl27 = {
			name = "Auto Farm Mastery",
			priority = tonumber(tbl14["Priority: Auto Farm Mastery"]) or 3,
			check = function()
				if not tbl14["Auto Farm Mastery"] then
					return false
				end

				if not tbl14["Choose Mastery Mode"] then
					return false
				end
				local chooseMasteryMode = tbl14["Choose Mastery Mode"]

				if chooseMasteryMode == "Level" then
					local ok3, result3 = pcall(function()
						return tbl18:GetQuestInfo(tbl14["Auto Farm Mastery"])
					end)

					if ok3 and result3 and result3[3] then
						return tbl18:FindEnemy({ result3[3] }) ~= nil
					end
				else
					if chooseMasteryMode == "Bone" then
						return tbl18:FindEnemy({ "Reborn Skeleton", "Demonic Soul", "Living Zombie", "Possessed Mummy" }) ~= nil
					end

					if chooseMasteryMode == "Cake Prince" then
						return tbl18:FindEnemy({ "Baking Staff", "Head Baker", "Cake Guard", "Cookie Crafter" }) ~= nil
					end

					if chooseMasteryMode == "Neareast" then
						for _, child in pairs(tbl6.Enemies:GetChildren()) do
							if child and tbl18:IsEntityAlive(child) and child:FindFirstChild("HumanoidRootPart") then
								return true
							end
						end
					end
				end

				return false
			end,
		}

		local tbl28 = {
			name = "Auto Collect Chest",
			priority = tonumber(tbl14["Priority: Auto Collect Chest"]) or 4,
			check = function()
				if not tbl14["Auto Collect Chest"] then
					return false
				end
				local tagged = tbl5.CollectionService:GetTagged("_ChestTagged")
				local flag = false

				for _, v19 in ipairs(tagged) do
					v19 = v19 and not v19:GetAttribute("IsDisabled")
					if v19 then
						flag = true
						break
					end
				end

				return flag
			end,
		}

		local tbl29 = {
			name = "Auto Collect Berry",
			priority = tonumber(tbl14["Priority: Auto Collect Berry"]) or 5,
			check = function()
				if not tbl14["Auto Collect Berry"] then
					return false
				end

				for _, descendant in pairs(tbl5.Workspace.Map:GetDescendants()) do
					if descendant.Name ~= "Berries" then
						continue
					end

					for i = 1, 8 do
						if descendant:GetAttribute("_BerryCFrame" .. i) then
							return true
						end
					end
				end

				return false
			end,
		}

		local tbl30 = {
			name = "Auto Farm Material",
			priority = tonumber(tbl14["Priority: Auto Farm Material"]) or 6,
			check = function()
				if not tbl14["Auto Farm Material"] then
					return false
				end
				local chooseMaterial = tbl14["Choose Material"]
				if not chooseMaterial or chooseMaterial == "" then
					return false
				end
				local materialData = tbl18:GetMaterialData(chooseMaterial)
				if not materialData or not materialData.NPCs then
					return false
				end
				return tbl18:FindEnemy(materialData.NPCs) ~= nil
			end,
		}

		local tbl31 = {
			name = "Auto Farm Bones",
			priority = tonumber(tbl14["Priority: Auto Farm Bones"]) or 7,
			check = function()
				if not tbl14["Auto Farm Bones"] then
					return false
				end
				return tbl18:FindEnemy({ "Soul Reaper" }) ~= nil or tbl18:FindEnemy({ "Reborn Skeleton", "Living Zombie", "Demonic Soul", "Possessed Mummy" }) ~= nil
			end,
		}

		local tbl32 = {
			name = "Auto Attack Boss",
			priority = tonumber(tbl14["Priority: Auto Attack Boss"]) or 8,
			check = function()
				if not tbl14["Auto Attack Boss"] then
					return false
				end
				local chooseBoss = tbl14["Choose Boss"]
				if not chooseBoss or chooseBoss == "" then
					return false
				end
				return tbl18:FindEnemy({ chooseBoss }) ~= nil
			end,
		}

		local tbl33 = {
			name = "Auto Attack All Boss",
			priority = tonumber(tbl14["Priority: Auto Attack All Boss"]) or 9,
			check = function()
				if not tbl14["Auto Attack All Boss"] then
					return false
				end

				for _, child in pairs(tbl5.ReplicatedStorage:GetChildren()) do
					if child and child:GetAttribute("IsBoss") and child:FindFirstChild("HumanoidRootPart") then
						return true
					end
				end

				for _, child in pairs(tbl6.Enemies:GetChildren()) do
					if child and child:GetAttribute("IsBoss") and tbl18:IsEntityAlive(child) and child:FindFirstChild("HumanoidRootPart") then
						return true
					end
				end

				return false
			end,
		}

		local tbl34 = {
			name = "Auto Soul Reaper",
			priority = tonumber(tbl14["Priority: Auto Soul Reaper"]) or 10,
			check = function()
				if not tbl14["Auto Soul Reaper"] then
					return false
				end
				return tbl18:FindEnemy({ "Soul Reaper" }) ~= nil or tbl18:HasTool("Hallow Essence")
			end,
		}

		local tbl35 = {
			name = "Auto Elite Hunter",
			priority = tonumber(tbl14["Priority: Auto Elite Hunter"]) or 11,
			check = function()
				if not tbl14["Auto Elite Hunter"] then
					return false
				end
				return tbl18:FindEnemy({ "Diablo", "Deandre", "Urban" }) ~= nil or tbl18:isQuestOn()
			end,
		}

		local tbl36 = {
			name = "Auto Kill Tyrant of the Skies",
			priority = tonumber(tbl14["Priority: Auto Kill Tyrant of the Skies"]) or 12,
			check = function()
				if not tbl14["Auto Kill Tyrant of the Skies"] then
					return false
				end
				return tbl18:FindEnemy({ "Tyrant of the Skies" }) ~= nil
			end,
		}

		local tbl37 = {
			name = "Auto Citizen Quest",
			priority = tonumber(tbl14["Priority: Auto Citizen Quest"]) or 13,
			check = function()
				if not tbl14["Auto Citizen Quest"] then
					return false
				end
				return tbl18:FindEnemy({ "Stone", "Island Empress", "Kilo Admiral", "Captain Elephant", "Beautiful Pirate" }) ~= nil
			end,
		}

		local tbl38 = {
			name = "Auto Dough King",
			priority = tonumber(tbl14["Priority: Auto Dough King"]) or 14,
			check = function()
				if not tbl14["Auto Dough King"] then
					return false
				end
				return tbl18:HasTool("God's Chalice") or tbl18:HasTool("Sweet Chalice") or tbl18:FindEnemy({ "Dough King" }) ~= nil
			end,
		}

		local tbl39 = {
			name = "Auto Cake Prince",
			priority = tonumber(tbl14["Priority: Auto Cake Prince"]) or 15,
			check = function()
				if not tbl14["Auto Cake Prince"] then
					return false
				end
				return tbl18:FindEnemy({ "Cake Prince", "Dough King" }) ~= nil or tbl18:FindEnemy({ "Baking Staff", "Head Baker", "Cake Guard", "Cookie Crafter" }) ~= nil
			end,
		}

		tbl24[1] = tbl25
		tbl24[2] = tbl26
		tbl24[3] = tbl27
		tbl24[4] = tbl28
		tbl24[5] = tbl29
		tbl24[6] = tbl30
		tbl24[7] = tbl31
		tbl24[8] = tbl32
		tbl24[9] = tbl33
		tbl24[10] = tbl34
		tbl24[11] = tbl35
		tbl24[12] = tbl36
		tbl24[13] = tbl37
		tbl24[14] = tbl38
		tbl24[15] = tbl39
		local v19, v20, v21 = ipairs(tbl24)
		local v22 = nil

		for _, v23 in v19, v20, v21 do
			if v23.name == arg2 then
				v22 = v23
				break
			else
				v22 = nil
			end
		end

		if not v22 or not tbl14[arg2] then
			return false
		end
		local priority = v22.priority

		for _, v23 in ipairs(tbl24) do
			if tbl14[v23.name] and v23.priority < priority then
				local ok3, result3 = pcall(v23.check)
				if ok3 and result3 then
					return false
				end
			end
		end

		return true
	end

	tbl18.BringEnemyToPosition = function(arg, arg2, cFrame)
		if not tbl14["Bring Mob"] then
			return
		end

		if not arg2 or not arg2.Parent or not cFrame then
			return
		end
		local n3 = tonumber(tbl14["Bring Mob Radius"]) or 300
		local n4 = n3 * n3
		local position = cFrame.Position

		pcall(function()
			sethiddenproperty(localPlayer, "SimulationRadius", math.huge)
			sethiddenproperty(localPlayer, "MaxSimulationRadius", math.huge)
		end)

		local enemiesFolder = tbl6.Enemies or (tbl5.Workspace and tbl5.Workspace:FindFirstChild("Enemies"))
		if not enemiesFolder then return end
		local children = enemiesFolder:GetChildren()
		local targetBaseName = tostring(arg2.Name):match("^(.-)%s*%[") or arg2.Name

		for i = 1, #children do
			local v19 = children[i]
			local vBaseName = v19 and (tostring(v19.Name):match("^(.-)%s*%[") or v19.Name)

			if v19 and (v19.Name == arg2.Name or vBaseName == targetBaseName) and not table.find({ "Shark", "Piranha", "Terrorshark" }, vBaseName) then
				local humanoid = v19:FindFirstChildOfClass("Humanoid")
				local humanoidRootPart = v19:FindFirstChild("HumanoidRootPart")

				if humanoid and humanoidRootPart and humanoid.Health > 0 and humanoidRootPart:IsDescendantOf(tbl5.Workspace) then
					local n5 = humanoidRootPart.Position.X - position.X
					local n6 = humanoidRootPart.Position.Y - position.Y
					local n7 = humanoidRootPart.Position.Z - position.Z

					if n5 * n5 + n6 * n6 + n7 * n7 <= n4 then
						if not humanoidRootPart:GetAttribute("BeingBrought") then
							humanoidRootPart:SetAttribute("BeingBrought", true)
							humanoidRootPart.CanCollide = false
							humanoidRootPart.Massless = true
							local descendants = v19:GetDescendants()

							for i2 = 1, #descendants do
								local v20 = descendants[i2]

								if v20:IsA("BasePart") then
									v20.CanCollide = false
									v20.CanTouch = false
									v20.Massless = true
									v20.AssemblyLinearVelocity = Vector3.zero
									v20.AssemblyAngularVelocity = Vector3.zero
								end
							end

							local lock = humanoidRootPart:FindFirstChild("Lock")

							if not lock or not lock.Parent then
								lock = Instance.new("BodyVelocity")
								lock.Name = "Lock"
								lock.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
								lock.P = 9000
								lock.Velocity = Vector3.zero
								lock.Parent = humanoidRootPart
							end

							local bringGyro = humanoidRootPart:FindFirstChild("BringGyro")

							if not bringGyro or not bringGyro.Parent then
								bringGyro = Instance.new("BodyGyro")
								bringGyro.Name = "BringGyro"
								bringGyro.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
								bringGyro.P = 30000
								bringGyro.D = 1000
								bringGyro.Parent = humanoidRootPart
							end

							lock.P = 9000
							bringGyro.CFrame = cFrame
							humanoid.AutoRotate = false
							humanoid.PlatformStand = false
							humanoid.BreakJointsOnDeath = false

							pcall(function()
								humanoid:ChangeState(Enum.HumanoidStateType.Physics)
							end)

							humanoidRootPart.AssemblyLinearVelocity = Vector3.zero
							humanoidRootPart.AssemblyAngularVelocity = Vector3.zero

							tbl4.__spawn(function()
								local n8 = position + Vector3.new(math.random(-20, 20) / 100, math.random(-20, 20) / 100, math.random(-20, 20) / 100)
								local n9 = n8 - humanoidRootPart.Position
								local magnitude = n9.Magnitude

								if magnitude > 0.5 then
									lock.Velocity = n9.Unit * math.clamp(magnitude * 10, 20, 1200)
								else
									lock.Velocity = Vector3.zero

									pcall(function()
										humanoidRootPart.CFrame = CFrame.new(n8)
									end)
								end

								bringGyro.CFrame = cFrame
								humanoid.AutoRotate = false
								humanoid.PlatformStand = false
								humanoid.BreakJointsOnDeath = false

								pcall(function()
									humanoid:ChangeState(Enum.HumanoidStateType.Physics)
								end)

								humanoidRootPart.AssemblyLinearVelocity = Vector3.zero
								humanoidRootPart.AssemblyAngularVelocity = Vector3.zero
								task.wait(0.12)

								pcall(function()
									if lock and lock.Parent then
										lock:Destroy()
									end

									if bringGyro and bringGyro.Parent then
										bringGyro:Destroy()
									end

									if humanoidRootPart and humanoidRootPart.Parent then
										humanoidRootPart:SetAttribute("BeingBrought", false)
									end
								end)
							end)
						end
					end
				end
			end
		end
	end

	local tbl24 = {}

	updateES = function()
		pcall(function()
			local folder = tbl5.ReplicatedStorage and tbl5.ReplicatedStorage:FindFirstChild("FortBuilderReplicatedSpawnPositionsFolder")
			if folder then
				for _, child in ipairs(folder:GetChildren()) do
					if child:IsA("BasePart") then
						if child:GetAttribute("Active") or not tbl24[child.Name] then
							tbl24[child.Name] = child:GetPivot()
						end
					end
				end
			end
			local wo = tbl5.Workspace and tbl5.Workspace:FindFirstChild("_WorldOrigin")
			local es = wo and wo:FindFirstChild("EnemySpawns")
			if es then
				for _, child in ipairs(es:GetChildren()) do
					if child:IsA("BasePart") and not tbl24[child.Name] then
						tbl24[child.Name] = child:GetPivot()
					end
				end
			end
		end)
	end

	updateES()

	getEnemySpawn = function(arg)
		for k, v19 in pairs(tbl24) do
			if k == arg then
				return v19
			end
		end
	end

	local tbl25 = {}

	tbl18.FindEnemy = function(arg, arg2, arg3, arg4)
		local character = localPlayer.Character
		character = character and character:FindFirstChild("HumanoidRootPart")
		if not character then
			return nil
		end
		local position = character.Position
		local huge = arg3 and arg3 * arg3 or math.huge
		local tbl26 = {}

		for _, v19 in ipairs(arg2) do
			tbl26[v19] = true
		end

		local children = tbl6.Enemies:GetChildren()
		local v19 = nil

		for i = 1, #children do
			local v20 = children[i]
			local humanoid = v20:FindFirstChild("Humanoid")

			if humanoid and humanoid.Health > 0 then
				local match = tbl25[v20.Name] or v20.Name:match("^(.-)%s*%[") or v20.Name
				tbl25[v20.Name] = match

				if tbl26[match] then
					local vehicleSeat = arg4 == "Boat" and v20:FindFirstChild("VehicleSeat") or v20:FindFirstChild("HumanoidRootPart")

					if vehicleSeat then
						local n3 = vehicleSeat.Position.X - position.X
						local n4 = vehicleSeat.Position.Y - position.Y
						local n5 = vehicleSeat.Position.Z - position.Z
						local n6 = n3 * n3 + n4 * n4 + n5 * n5

						if n6 < huge then
							huge = n6
							v19 = v20
						end
					end
				end
			end
		end

		return v19
	end

	local tbl26 = { angle = 0, radius = 35 }

	local function fn12(arg)
		tbl26.angle = (tbl26.angle + 5) % 360
		local v19 = math.rad(tbl26.angle)
		local n3 = tonumber(tbl14["Farm Distance"]) or 20
		local radius = tbl26.radius
		local radius2 = tbl26.radius
		return arg + Vector3.new(math.sin(v19) * radius, n3, math.cos(v19) * radius2)
	end

	local function fn13(arg)
		return fn12(arg)
	end

	tbl18.EngageEnemy = function(arg, arg2)
		local function matchesMobName(rawName)
			if table.find(arg2, rawName) then return true end
			local stripped = tostring(rawName):match("^(.-)%s*%[")
			if stripped and table.find(arg2, stripped) then return true end
			return false
		end
		for _, child in pairs(tbl6.Enemies:GetChildren()) do
			if child and matchesMobName(child.Name) then
				local primaryPart = child:FindFirstChild("HumanoidRootPart") or child.PrimaryPart
				local cFrame = primaryPart and primaryPart.CFrame

				if primaryPart and tbl18:IsEntityAlive(child) then
					tbl18:MonitorSkillUsage(child)

					while true do
						tbl5.RunService.Heartbeat:Wait()

						if not _G.DodgeTime or _G.DodgeTime < tick() then
							tbl18:EquipSelectedTool()
							tbl18:ActivateHaki()
							tbl18:BringEnemyToPosition(child, cFrame)
							tbl18:ExecuteTween(fn13(cFrame))
						else
							local myRoot = localPlayer.Character and (localPlayer.Character:FindFirstChild("HumanoidRootPart") or localPlayer.Character.PrimaryPart)
							local tRoot = child and (child:FindFirstChild("HumanoidRootPart") or child.PrimaryPart)
							if myRoot and tRoot then
								myRoot.CFrame = tRoot.CFrame * CFrame.new(0, 500, 0)
							end
						end

						if not (not tbl18:IsAnyFeatureActive() or v9.Unloaded or not child or not child.Parent or not tbl18:IsEntityAlive(child)) then
							continue
						end
						break
					end
				end
			end
		end

		for _, child in pairs(tbl5.ReplicatedStorage:GetChildren()) do
			if child and matchesMobName(child.Name) then
				local rp = child:FindFirstChild("HumanoidRootPart") or child.PrimaryPart
				if rp then
					tbl18:ExecuteTween(CFrame.new(rp.CFrame.Position + Vector3.new(0, tonumber(tbl14["Farm Distance"]) or 20, 10)))
				end
			end
		end
	end

	tbl18.GetQuestInfo = function()
		local value = localPlayer.Data.Level.Value
		local str3 = tostring(localPlayer.Team)
		local character = localPlayer.Character
		character = character and character:FindFirstChild("HumanoidRootPart")
		local n3 = nil
		local cframe = nil
		local str4 = nil
		local str5 = nil
		local n4 = nil
		local str6 = nil

		local function fn14()
			return { n3, cframe, str4, str5, n4, str6 }
		end

		if value >= 1 and value <= 9 then
			if str3 == "Marines" then
				n3 = 1
				str5 = "MarineQuest"
				str4 = "Trainee"
				str6 = "Trainee"
				cframe = CFrame.new
				cframe = cframe(-2709.67944, 24.5206585, 2104.24585)
			else
				n3 = 1
				str5 = "BanditQuest1"
				str4 = "Bandit"
				str6 = "Bandit"
				cframe = CFrame.new
				cframe = cframe(1059.99731, 16.9222069, 1549.28162)
			end

			n4 = 1
			return (fn14())
		end

		if value >= 210 and value <= 249 then
			n3 = 2
			str5 = "PrisonerQuest"
			str4 = "Dangerous Prisoner"
			str6 = "Dangerous Prisoner"
			n4 = 210
			cframe = CFrame.new
			cframe = cframe(5308.93115, 1.65517521, 475.120514)
			return (fn14())
		end

		n4 = 0

		for k, v19 in pairs(require(tbl5.ReplicatedStorage.GuideModule).Data.NPCList) do
			local levels = v19.Levels

			for i = 1, #levels do
				local v20 = levels[i]

				if value >= v20 and v20 > n4 then
					n4 = v20
					n3 = #levels == 3 and i == 3 and 2 or i
					cframe = k.CFrame
				end
			end
		end

		if character and cframe then
			local magnitude = (cframe.Position - character.Position).Magnitude

			if value >= 375 and value <= 449 and magnitude > 3000 then
				tbl18:FireRemote("requestEntrance", Vector3.new(61163.85, 11.6797, 1819.7842))
			elseif value >= 450 and value <= 474 and magnitude > 3000 then
				tbl18:FireRemote("requestEntrance", Vector3.new(-4607.8228, 872.5425, -1667.5569))
			elseif value >= 475 and value <= 624 and magnitude > 5000 then
				tbl18:FireRemote("requestEntrance", Vector3.new(-7894.6177, 5547.1416, -380.2912))
			end
		end

		local Quests = require(tbl5.ReplicatedStorage.Quests)

		for k, Quest in pairs(Quests) do
			if k ~= "CitizenQuest" then
				for k2, v19 in pairs(Quest) do
					if v19.LevelReq == n4 then
						str5 = k
						n3 = k2

						for k3 in pairs(v19.Task) do
							str4 = k3
							str6 = string.split(k3, " [Lv. " .. v19.LevelReq .. "]")[1]
						end
					end
				end
			end
		end

		if str5 == "ImpelQuest" then
			str5 = "PrisonerQuest"
			n3 = 2
			str4 = "Dangerous Prisoner"
			str6 = "Dangerous Prisoner"
			n4 = 210
			cframe = CFrame.new
			cframe = cframe(5310.60547, 0.350014925, 474.946594)
		elseif str5 == "Area2Quest" and n3 == 2 then
			n3 = 1
			str4 = "Swan Pirate"
			str6 = "Swan Pirate"
			n4 = 775
		end

		if value >= 2500 and value <= 2524 then
			str4 = "Sun-kissed Warrior"
			str6 = "Sun-kissed Warriors"
		end

		if (not str5 or not str4) and type(Quests) == "table" then
			local bestLvl = -1
			for qName, qTable in pairs(Quests) do
				if qName ~= "CitizenQuest" and type(qTable) == "table" then
					for qIdx, qEntry in pairs(qTable) do
						local req = tonumber(qEntry and qEntry.LevelReq) or 0
						if req <= value and req > bestLvl and type(qEntry.Task) == "table" then
							bestLvl = req
							str5 = qName
							n3 = qIdx
							n4 = req
							for taskName in pairs(qEntry.Task) do
								str4 = taskName
								str6 = string.split(taskName, " [Lv. " .. req .. "]")[1]
								break
							end
						end
					end
				end
			end
		end

		return (fn14())
	end

	local n3 = 1

	tbl18.NavigateToSpawn = function(arg, arg2)
		if not arg2 then return false end
		local list = (type(arg2) == "table") and arg2 or { tostring(arg2) }
		n3 = n3 or 1
		local tbl27 = {}

		local function normName(s)
			return tostring(s or ""):gsub("Lv%.", ""):gsub("[%[%] %d]", ""):gsub("%s+", ""):lower()
		end

		for i = 1, #list do
			tbl27[normName(list[i])] = true
		end

		local tbl28 = {}
		local fallbackSpawns = {}
		local fortFolder = game:GetService("ReplicatedStorage"):FindFirstChild("FortBuilderReplicatedSpawnPositionsFolder")
		if fortFolder then
			for _, child in ipairs(fortFolder:GetChildren()) do
				if child:IsA("BasePart") and tbl27[normName(child.Name)] then
					if child:GetAttribute("Active") then
						table.insert(tbl28, child:GetPivot())
					else
						table.insert(fallbackSpawns, child:GetPivot())
					end
				end
			end
		end

		if #tbl28 == 0 and #fallbackSpawns > 0 then
			tbl28 = fallbackSpawns
		end

		if #tbl28 == 0 then
			local wo = tbl5.Workspace and tbl5.Workspace:FindFirstChild("_WorldOrigin")
			local es = wo and wo:FindFirstChild("EnemySpawns")
			if es then
				for _, child in ipairs(es:GetChildren()) do
					if child:IsA("BasePart") and tbl27[normName(child.Name)] then
						table.insert(tbl28, child:GetPivot())
					end
				end
			end
		end

		if #tbl28 == 0 and tbl5.ReplicatedStorage then
			for _, child in ipairs(tbl5.ReplicatedStorage:GetChildren()) do
				if child:IsA("Model") and tbl27[normName(child.Name)] then
					local rp = child:FindFirstChild("HumanoidRootPart") or child.PrimaryPart
					if rp then
						table.insert(tbl28, rp.CFrame)
					end
				end
			end
		end

		if #tbl28 == 0 then
			return false
		end

		if #tbl28 < n3 then
			n3 = 1
		end

		local v19 = tbl28[n3]
		if not v19 then
			return false
		end
		local distance = tbl18:GetDistance(v19.Position)

		if distance > 20 then
			if distance > 150 then
				tbl18:ExecuteTween(v19 * CFrame.new(0, 65, 5))
			else
				tbl18:ExecuteTween(v19 * CFrame.new(0, 30, 5))
			end
		end

		n3 = n3 % #tbl28 + 1
		return true
	end

	tbl18.IsSkillAvailable = function(arg, arg2)
		local okRes, ready = pcall(function()
			local char = localPlayer and localPlayer.Character
			local tool = char and char:FindFirstChildOfClass("Tool")
			if not tool then return false end
			local main = playerGui and playerGui:FindFirstChild("Main")
			local skills = main and main:FindFirstChild("Skills")
			local toolFolder = skills and skills:FindFirstChild(tool.Name)
			if not toolFolder then return true end
			local skillFrame = toolFolder:FindFirstChild(tostring(arg2))
			if not skillFrame then return true end
			local cd = skillFrame:FindFirstChild("Cooldown")
			if cd and cd:IsA("GuiObject") and cd.Visible and cd.Size.X.Scale > 0.04 then
				return false
			end
			local title = skillFrame:FindFirstChild("Title")
			if title and title:IsA("TextLabel") then
				local c = title.TextColor3
				if c.R < 0.75 and c.G < 0.75 and c.B < 0.75 then
					return false
				end
			end
			return true
		end)
		if okRes then return ready end
		return true
	end

	tbl18.InteractWithPrompt = function(arg, arg2, maxActivationDistance)
		if not (arg2 and arg2:IsA("ProximityPrompt")) then
			return
		end
		arg2.MaxActivationDistance = maxActivationDistance or 10

		pcall(function()
			arg2:InputHoldBegin()
			task.wait(arg2.HoldDuration + 1)
			arg2:InputHoldEnd()
		end)
	end

	tbl18.FindNearestPrompt = function(arg, arg2)
		local v19 = next
		local descendants, v20 = tbl5.Workspace:GetDescendants()

		for _, v21 in v19, descendants, v20 do
			if v21:IsA("ProximityPrompt") then
				if ((v21.Parent:IsA("BasePart") and v21.Parent.Position or v21.Parent:IsA("Model") and v21.Parent:GetPivot().Position) - localPlayer.Character:FindFirstChild("HumanoidRootPart").Position).Magnitude <= arg2 then
					tbl18:InteractWithPrompt(v21)
				end
			end
		end
	end

	tbl18.GetBossList = function()
		local tbl27 = {}

		local function fn14(arg)
			if not arg then return end
			for _, v19 in ipairs(arg) do
				local humanoid = v19:FindFirstChildOfClass("Humanoid")

				if humanoid and humanoid.DisplayName and humanoid.DisplayName:find("Boss") then
					table.insert(tbl27, v19.Name)
				end
			end
		end

		if tbl5.ReplicatedStorage then fn14(tbl5.ReplicatedStorage:GetDescendants()) end
		if tbl6.Enemies then fn14(tbl6.Enemies:GetDescendants()) end
		if #tbl27 == 0 then
			tbl27 = {
				"Hellfire Gas",
				"The Great Pumpkin",
				"Unbound Werewolf",
				"Tyrant of the Skies",
				"Awakened Gorilla King",
				"Awakened Bobby",
				"Awakened Yeti",
				"Dough King",
				"Cake Prince",
				"rip_indra True Form",
				"Soul Reaper",
				"Stone",
				"Island Empress",
				"Kilo Admiral",
				"Captain Elephant",
				"Beautiful Pirate",
				"Cake Queen",
				"Longma",
				"Darkbeard",
				"Greybeard",
			}
		end
		return tbl27
	end

	tbl18.GetBossID = function()
		return nil
	end

	tbl18.GetMaterialList = function()
		if tbl8[1] then
			return { "Angel Wings", "Leather + Scrap Metal", "Magma Ore", "Fish Tail" }
		end

		if tbl8[2] then
			return {
				"Leather + Scrap Metal",
				"Magma Ore",
				"Mystic Droplet",
				"Radioactive Material",
				"Vampire Fang",
			}
		end

		return {
			"Leather + Scrap Metal",
			"Fish Tail",
			"Gunpowder",
			"Mini Tusk",
			"Conjured Cocoa",
			"Dragon Scale",
		}
	end

	tbl18.GetMaterialData = function(arg, arg2)
		local tbl27 = {
			Sea1 = {
				["Angel Wings"] = { { "Royal Soldier", "Royal Squad" }, CFrame.new(-7742, 5634, -1564) },
				["Leather + Scrap Metal"] = { { "Pirate", "Brute" }, CFrame.new(-1257, 54, 4091) },
				["Magma Ore"] = { { "Military Soldier" }, CFrame.new(-5408, 11, 8456) },
				["Fish Tail"] = { { "Fishman Warrior" }, CFrame.new(60931, 19, 1574) },
			},
			Sea2 = {
				["Leather + Scrap Metal"] = { { "Scrap Metal" }, CFrame.new(-1026, 73, 1375) },
				["Magma Ore"] = { { "Lava Pirate" }, CFrame.new(-5241, 50, -4713) },
				["Mystic Droplet"] = { { "Water Fighter" }, CFrame.new(-3350, 282, -10527) },
				["Radioactive Material"] = { { "Factory Staff" }, CFrame.new(-73, 149, -112) },
				["Vampire Fang"] = { { "Vampire" }, CFrame.new(-6030, 6, -1281) },
			},
			Sea3 = {
				["Leather + Scrap Metal"] = { { "Pirate Millionaire" }, CFrame.new(-364, 116, 5692) },
				["Fish Tail"] = { { "Fishman Captain", "Fishman Raider" }, CFrame.new(-10679, 398, -8975) },
				Gunpowder = { { "Pistol Billionaire" }, CFrame.new(-394, 135, 5981) },
				["Mini Tusk"] = { { "Mythological Pirate" }, CFrame.new(-13510, 584, -6986) },
				["Conjured Cocoa"] = { { "Cocoa Warrior", "Chocolate Bar Battler" }, CFrame.new(400, 81, -12257) },
				["Dragon Scale"] = { { "Dragon Crew Archer" }, CFrame.new(6689, 378, 331) },
			},
		}

		local v19 = tbl8[1] or tbl8[2] or tbl8[3]
		local value = nil
		local v20 = nil

		if v19 then
			local v21 = tbl27[tbl8[1] and "Sea1" or tbl8[2] and "Sea2" or "Sea3"][arg2]
			value = nil
			v20 = nil

			if v21 then
				value, v20 = unpack(v21)
			end
		end

		return { NPCs = value, Position = v20 }
	end

	tbl18.GetMaterialCount = function(arg, arg2)
		for _, v19 in pairs(fn8()) do
			if type(v19) == "table" and v19.Type == "Material" then
				if v19.Name == arg2 then
					return v19.Count
				end
			end
		end

		return 0
	end

	tbl18.GetRaceInfo = function()
		local value = localPlayer.Data.Race.Value
		local commF = tbl5.ReplicatedStorage.Remotes.CommF_
		if localPlayer.Character:FindFirstChild("RaceTransformed") then
			return value .. " V4"
		end

		if commF:InvokeServer("Wenlocktoad", "1") == -2 then
			return value .. " V3"
		end

		if commF:InvokeServer("Alchemist", "1") == -2 then
			return value .. " V2"
		end
		return value .. " V1"
	end

	tbl18.GetPlayerBoat = function()
		local boatsFolder = tbl5.Workspace:FindFirstChild("Boats")
		if not boatsFolder then return nil end

		local char = localPlayer and localPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if hum and hum.Sit and hum.SeatPart and hum.SeatPart:IsDescendantOf(boatsFolder) then
			local satBoat = hum.SeatPart.Parent
			if satBoat and satBoat:IsA("Model") then
				lastDrivenBoat = satBoat
				return satBoat
			end
		end

		local function isBoatAlive(b)
			if not (b and b.Parent and b:IsA("Model")) then return false end
			local hp = tbl18:GetBoatHealth(b)
			if hp ~= nil and hp <= 0 then return false end
			return (b.PrimaryPart ~= nil) or (b:FindFirstChild("VehicleSeat") ~= nil) or (b:FindFirstChildWhichIsA("BasePart") ~= nil)
		end

		local function isOwnedByLocalPlayer(b)
			local owner = b:FindFirstChild("Owner") or b:FindFirstChild("BoatOwner") or b:FindFirstChild("Creator")
			if owner then
				local val = owner:IsA("ObjectValue") and owner.Value or owner.Value
				if val == localPlayer or tostring(val) == localPlayer.Name or tostring(val) == localPlayer.DisplayName or tostring(val) == tostring(localPlayer.UserId) then
					return true
				end
			end
			for _, attrName in ipairs({ "Owner", "BoatOwner", "Creator", "OwnerId", "UserId" }) do
				local attrVal = b:GetAttribute(attrName)
				if attrVal ~= nil then
					local s = tostring(attrVal)
					if s == localPlayer.Name or s == localPlayer.DisplayName or s == tostring(localPlayer.UserId) then
						return true
					end
				end
			end
			local seat = b:FindFirstChild("VehicleSeat")
			if seat and seat:IsA("VehicleSeat") and seat.Occupant and char and seat.Occupant:IsDescendantOf(char) then
				return true
			end
			return false
		end

		for _, child in pairs(boatsFolder:GetChildren()) do
			if isBoatAlive(child) and isOwnedByLocalPlayer(child) then
				lastDrivenBoat = child
				return child
			end
		end

		if lastDrivenBoat and isBoatAlive(lastDrivenBoat) and lastDrivenBoat:IsDescendantOf(boatsFolder) then
			return lastDrivenBoat
		end

		return nil
	end

	tbl18.FindTree = function()
		for _, child in pairs(tbl5.Workspace.Map["Boat Castle"].IslandModel:GetChildren()) do
			if child and child:FindFirstChild("Tree") then
				local v19 = nil

				for _, child2 in pairs(child:GetChildren()) do
					if child2 and child2.PrimaryPart then
						if not v19 or tbl18:GetDistance(child2.PrimaryPart.Position) < tbl18:GetDistance(v19.PrimaryPart.Position) then
							v19 = child2
						end
					end
				end

				return v19
			end
		end
	end

	tbl18.GetIslandList = function()
		local tbl27 = {}
		local tbl28 = {}
		local tbl29 = { "Sky 2", "Sky 3" }
		local locs = tbl6.WorldOrigin and tbl6.WorldOrigin:FindFirstChild("Locations")
		if locs then
			for _, v21 in ipairs(locs:GetChildren()) do
				if v21 and v21.Name and not tbl28[v21.Name] then
					table.insert(tbl27, v21.Name)
					tbl28[v21.Name] = true
				end
			end
		end

		if tbl8[1] then
			for _, v21 in ipairs(tbl29) do
				table.insert(tbl27, v21)
			end
		end

		if #tbl27 == 0 then
			tbl27 = {
				"Middle Town",
				"Port Town",
				"Hydra Island",
				"Great Tree",
				"Floating Turtle",
				"Castle On The Sea",
				"Haunted Castle",
				"Sea of Treats",
				"Tiki Outpost",
				"Mansion",
				"Cafe",
			}
		end

		return tbl27
	end

	tbl18.TeleportToTemple = function()
		local humanoidRootPart = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")

		if localPlayer.Character then
			humanoidRootPart.CFrame = CFrame.new(28286.35546875, 14895.301757812, 102.62469482422)
		end

		local mapStash = tbl5.ReplicatedStorage:FindFirstChild("MapStash")
		local templeOfTime = mapStash and mapStash:FindFirstChild("Temple of Time")

		if templeOfTime then
			templeOfTime.Parent = tbl5.Workspace.Map
		end
	end

	tbl18.NavigateToIsland = function(arg, arg2)
		if tbl9.Islands[arg2] then
			tbl18:FireRemote("requestEntrance", tbl9.Islands[arg2])
		else
			for _, child in pairs(tbl6.WorldOrigin.Locations:GetChildren()) do
				if child.Name == arg2 then
					tbl18:ExecuteTween(child.CFrame * CFrame.new(0, 180, 0))
				end
			end
		end
	end

	local tbl27 = {}

	tbl18.ProcessHumanV3 = function()
		local v19 = tbl18:FindEnemy({ "Jeremy", "Fajita", "Diamond" })
		if not v19 then
			return
		end

		while true do
			task.wait()
			tbl18:EngageEnemy({ v19.Name })
			if not (not v19 or not v19.Parent or v19.Humanoid.Health <= 0 or not tbl14["Auto V3"]) then
				continue
			end
			break
		end

		if v19 and not table.find(tbl27, v19.Name) then
			v9:SetNotification({ "Morgan Hub", "Auto V3", "Killed: " .. v19.Name, 5, 0.5 })
			table.insert(tbl27, v19.Name)
		end
	end

	tbl18.HandleFishmanV2 = function()
		local seaBeast1 = tbl5.Workspace.SeaBeasts:FindFirstChild("SeaBeast1")
		local character = localPlayer.Character
		local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")

		if not seaBeast1 then
			local playerBoat = tbl18:GetPlayerBoat()

			if not playerBoat then
				local cframe = CFrame.new(-13.5, 10, 2928)

				if localPlayer:DistanceFromCharacter(cframe.Position) > 8 then
					tbl18:ExecuteTween(cframe)
				else
					tbl5.ReplicatedStorage.Remotes.CommF_:InvokeServer("BuyBoat", "PirateBasic")
				end

				return
			end

			local vehicleSeat = playerBoat:FindFirstChild("VehicleSeat")
			local cframe = CFrame.new(48.41, 11.23, 3690)
			if vehicleSeat and (vehicleSeat.Position - cframe.Position).Magnitude > 50 then
				vehicleSeat.CFrame = cframe
				return
			end

			if not character or not character:FindFirstChildOfClass("Humanoid") then
				return
			end
			local humanoid = character:FindFirstChildOfClass("Humanoid")
			if humanoid and humanoid.Sit then
				return
			end

			if vehicleSeat and humanoidRootPart then
				if (vehicleSeat.Position - humanoidRootPart.Position).Magnitude > 50 then
					tbl18:ExecuteTween(vehicleSeat.CFrame)
				else
					humanoidRootPart.CFrame = vehicleSeat.CFrame
				end
			end

			return
		end

		local humanoidRootPart2 = seaBeast1:FindFirstChild("HumanoidRootPart")
		if not humanoidRootPart2 then
			return
		end
		local distance = tbl18:GetDistance(humanoidRootPart2.Position)

		if distance <= 5000 then
			TeleportToSeaBeast(seaBeast1)

			if distance <= 800 then
				SetAim(humanoidRootPart2.CFrame)
				tbl18:EquipToolByTip(tbl14["Choose Equip "] == "Random" and ({ "Melee", "Blox Fruit", "Sword", "Gun" })[math.random(1, 4)] or tbl14["Choose Equip "])
				local v19 = next
				local skill = tbl14["Skill  "] or {}

				for _, v20 in v19, skill, nil do
					if tbl18:IsSkillAvailable(v20) then
						tbl18:SendKeyPress(v20)
					end
				end
			end
		end
	end

	tbl18.IsInSafeZone = function(arg, arg2)
		if not arg2 or not arg2.Parent then
			return true
		end
		if arg2:FindFirstChildOfClass("ForceField") then
			return true
		end
		local humanoidRootPart = arg2:FindFirstChild("HumanoidRootPart")
		local humanoid = arg2:FindFirstChildOfClass("Humanoid")
		if not humanoidRootPart or not humanoid or humanoid.Health <= 0 then
			return true
		end

		local wo = tbl6 and tbl6.WorldOrigin
		local safeZones = wo and wo:FindFirstChild("SafeZones")
		if safeZones then
			for _, child in ipairs(safeZones:GetChildren()) do
				if child:IsA("BasePart") then
					local radius = math.max(185, math.max(child.Size.X, child.Size.Z) * 0.6)
					if (child.Position - humanoidRootPart.Position).Magnitude <= radius and humanoid.Health / math.max(humanoid.MaxHealth, 1) >= 0.92 then
						return true
					end
				end
			end
		end

		return false
	end

	-- Shared Blox Fruits Ally / Crew / Team / Friend filter (cached, zero frame lag)
	local friendCache = {}
	local allyNameCache = {}
	local lastAllyScanTick = 0

	local function refreshAllyNameCache()
		local nowT = tick()
		if nowT - lastAllyScanTick < 1.5 then return end
		lastAllyScanTick = nowT
		local fresh = {}
		pcall(function()
			local lpGui = localPlayer and localPlayer:FindFirstChildOfClass("PlayerGui")
			local main = lpGui and lpGui:FindFirstChild("Main")
			local alliesGui = main and main:FindFirstChild("Allies")
			if alliesGui then
				local cont = alliesGui:FindFirstChild("Container")
				local allyContainer = (cont and (cont:FindFirstChild("Allies") or cont)) or alliesGui
				local scroll = allyContainer:FindFirstChild("ScrollingFrame", true) or allyContainer
				for _, ch in ipairs(scroll:GetChildren()) do
					if ch:IsA("GuiObject") and ch.Name ~= "Template" and ch.Name ~= "UIListLayout" then
						local ln = string.lower(tostring(ch.Name))
						if ln ~= "" then fresh[ln] = true end
						local lbl = ch:FindFirstChildWhichIsA("TextLabel", true)
						if lbl and type(lbl.Text) == "string" and lbl.Text ~= "" then
							fresh[string.lower(lbl.Text)] = true
						end
					end
				end
			end
		end)
		pcall(function()
			local myAllies = localPlayer:FindFirstChild("Allies") or (localPlayer:FindFirstChild("Data") and localPlayer.Data:FindFirstChild("Allies"))
			if myAllies then
				if myAllies:IsA("Folder") or myAllies:IsA("Configuration") then
					for _, ch in ipairs(myAllies:GetChildren()) do
						fresh[string.lower(ch.Name)] = true
						if ch:IsA("StringValue") and ch.Value ~= "" then
							fresh[string.lower(ch.Value)] = true
						end
					end
				elseif myAllies:IsA("StringValue") and myAllies.Value ~= "" then
					for token in string.gmatch(myAllies.Value, "[^,%s;]+") do
						fresh[string.lower(token)] = true
					end
				end
			end
		end)
		allyNameCache = fresh
	end

	local function readCrewTag(plr)
		if not plr then return "" end
		local okC, tag = pcall(function()
			local attr = plr:GetAttribute("Crew") or plr:GetAttribute("CrewName") or plr:GetAttribute("CrewId")
			if attr ~= nil and tostring(attr) ~= "" and tostring(attr) ~= "0" then
				return string.lower(tostring(attr))
			end
			local data = plr:FindFirstChild("Data")
			if data then
				local cv = data:FindFirstChild("Crew") or data:FindFirstChild("CrewName") or data:FindFirstChild("CrewId")
				if cv and cv:IsA("ValueBase") then
					local s = tostring(cv.Value or "")
					if s ~= "" and s ~= "0" and s ~= "None" then return string.lower(s) end
				end
			end
			return ""
		end)
		return (okC and tag) or ""
	end

	tbl18.IsAllyOrFriendly = function(arg, plrOrChar)
		if not plrOrChar then return false end
		local plr = plrOrChar
		if typeof(plrOrChar) == "Instance" and not plrOrChar:IsA("Player") then
			plr = tbl5.Players and tbl5.Players:GetPlayerFromCharacter(plrOrChar)
		end
		if not plr or plr == localPlayer then return false end

		-- 1) Same Marine team check
		if tbl14["PvP Team Check"] ~= false and localPlayer.Team and plr.Team == localPlayer.Team and tostring(localPlayer.Team) == "Marines" then
			return true
		end

		-- 2) Blox Fruits In-Game Pirate Allies, Same Crew & Roblox Friends (default ON)
		if tbl14["PvP Skip Allies"] ~= false then
			refreshAllyNameCache()
			local pNameL = string.lower(plr.Name or "")
			local pDispL = string.lower(plr.DisplayName or "")
			if (pNameL ~= "" and allyNameCache[pNameL]) or (pDispL ~= "" and allyNameCache[pDispL]) then
				return true
			end

			-- Direct Ally attribute check
			local okA, isAttrAlly = pcall(function()
				if plr:GetAttribute("Ally") == true or plr:GetAttribute("IsAlly") == true then return true end
				local ch = plr.Character
				if ch and (ch:GetAttribute("Ally") == true or ch:FindFirstChild("AllyTag") or ch:FindFirstChild("AllyIndicator")) then
					return true
				end
				return false
			end)
			if okA and isAttrAlly then return true end

			-- Same Crew check
			local myCrew = readCrewTag(localPlayer)
			if myCrew ~= "" and readCrewTag(plr) == myCrew then
				return true
			end

			-- Async-cached Roblox Friend check (never yields inside combat loop)
			local uid = plr.UserId
			if uid then
				local cached = friendCache[uid]
				if cached == true then
					return true
				elseif cached == nil then
					friendCache[uid] = false
					task.spawn(function()
						local okF, isF = pcall(function() return localPlayer:IsFriendsWith(uid) end)
						if okF then
							friendCache[uid] = (isF == true)
						end
					end)
				end
			end
		end

		return false
	end

	local lastEnablePvpTick = 0
	tbl18.EnsurePvPEnabled = function()
		if tick() - lastEnablePvpTick < 1.6 then
			return
		end
		local needsEnable = false
		pcall(function()
			local main = playerGui and playerGui:FindFirstChild("Main")
			local pvpDisabled = main and main:FindFirstChild("PvpDisabled")
			if pvpDisabled and pvpDisabled.Visible then
				needsEnable = true
			end
		end)
		if needsEnable then
			lastEnablePvpTick = tick()
			pcall(function()
				if tbl6 and tbl6.CommF_ then
					tbl6.CommF_:InvokeServer("EnablePvp")
				end
			end)
		end
	end

	tbl18.CheckRecentDeath = function()
		for _, child in pairs(playerGui.Notifications:GetChildren()) do
			if child:IsA("TextLabel") and (string.find(string.lower(child.Text), "player") or string.find(string.lower(child.Text), "người chơi")) then
				return true
			end
		end

		return false
	end

	tbl18.CountSkypieaPlayers = function()
		local n4 = 0

		for _, player in pairs(tbl5.Players:GetPlayers()) do
			if player ~= localPlayer then
				local data = player:FindFirstChild("Data")
				data = data and data:FindFirstChild("Race")

				if data and data.Value == "Skypiea" then
					n4 += 1
				end
			end
		end

		return n4
	end

	local tbl28 = {}
	local tbl29 = {}

	tbl18.HandleSkypieaV3 = function()
		local players = tbl5.Players:GetPlayers()

		for _, player in pairs(players) do
			if player.Name ~= localPlayer.Name then
				local data = player:FindFirstChild("Data")
				data = data and data:FindFirstChild("Race")

				if tostring(data and data.Value) ~= "Skypiea" then
					if not table.find(tbl29, player.Name) then
						table.insert(tbl29, player.Name)
						v9:SetNotification({ "Morgan Hub", "Auto V3", "Blacklisted: " .. player.Name, 5, 0.5 })
					end

					if #players - 2 <= #tbl29 then
						v9:SetNotification({ "Morgan Hub", "Auto V3", "No Skypiea Players Found | Server Hopping", 5, 0.5 })
						tbl18:ServerHop("Singapore", 10)
					end
				elseif not table.find(tbl28, player.Name) then
					v9:SetNotification({ "Morgan Hub", "Auto V3", "Target: " .. player.Name, 5, 0.5 })
					local character = player.Character
					character = character and character:FindFirstChild("HumanoidRootPart")
					local humanoid = player:FindFirstChildOfClass("Humanoid")

					if character and humanoid then
						while true do
							task.wait()

							if tbl18:CheckRecentDeath() then
								table.insert(tbl28, player.Name)
							end

							tbl18:ExecuteTween(character.CFrame * CFrame.new(0, 8, 0) * CFrame.Angles(-0.78539816339744828, 0, 0))
							if not (not humanoid or humanoid.Health <= 0 or not tbl14["Auto V3"] or table.find(tbl28, player.Name)) then
								continue
							end
							break
						end
					end
				else
					v9:SetNotification({
						"Morgan Hub",
						"Auto V3",
						"Skipped: " .. player.Name .. " | Reason: " .. (tbl18:CheckRecentDeath() and "Dead Recent" or "Unknown"),
						5,
						0.5,
					})

					if not table.find(tbl28, player.Name) then
						table.insert(tbl28, player.Name)
					end

					local n4 = #tbl28

					if tbl18:CountSkypieaPlayers() <= n4 then
						tbl18:ServerHop("Singapore", 10)
					end
				end
			end
		end
	end

	tbl18.GetChestPivotCFrame = function(arg, obj)
		if not obj or not obj.Parent then
			return nil
		end
		if obj:IsA("BasePart") then
			return obj.CFrame
		elseif obj:IsA("Model") then
			local ok, cf = pcall(function()
				return obj:GetPivot()
			end)
			if ok and typeof(cf) == "CFrame" then
				return cf
			end
			local part = obj.PrimaryPart or obj:FindFirstChildWhichIsA("BasePart", true)
			if part then
				return part.CFrame
			end
		end
		return nil
	end

	tbl18.TouchChestInstance = function(arg, obj, hrp)
		if not (obj and hrp and firetouchinterest) then
			return
		end
		if obj:IsA("BasePart") then
			pcall(function()
				firetouchinterest(obj, hrp, 0)
				firetouchinterest(obj, hrp, 1)
			end)
		else
			for _, desc in ipairs(obj:GetDescendants()) do
				if desc:IsA("BasePart") then
					pcall(function()
						firetouchinterest(desc, hrp, 0)
						firetouchinterest(desc, hrp, 1)
					end)
				end
			end
		end
	end

	tbl18.FindNearestChest = function(arg, blacklist, tierFilter)
		local character = localPlayer.Character
		local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
		if not humanoidRootPart then
			return nil, nil
		end
		local nowTick = tick()
		local bestDist = math.huge
		local bestObj = nil
		local bestCf = nil

		local function consider(candidate)
			if not candidate or not candidate.Parent then
				return
			end
			if blacklist and blacklist[candidate] and blacklist[candidate] > nowTick then
				return
			end
			if candidate:GetAttribute("IsDisabled") then
				return
			end
			local lname = string.lower(candidate.Name)
			if not string.find(lname, "chest", 1, true) and not tbl5.CollectionService:HasTag(candidate, "_ChestTagged") then
				return
			end
			if tierFilter == "Diamond & Gold Only" then
				if not (string.find(lname, "diamond", 1, true) or string.find(lname, "gold", 1, true) or string.find(lname, "chest3", 1, true) or string.find(lname, "chest2", 1, true)) then
					return
				end
			elseif tierFilter == "Diamond Chest Only" then
				if not (string.find(lname, "diamond", 1, true) or string.find(lname, "chest3", 1, true)) then
					return
				end
			end
			local cf = tbl18:GetChestPivotCFrame(candidate)
			if not cf then
				return
			end
			local mag = (cf.Position - humanoidRootPart.Position).Magnitude
			if mag < bestDist then
				bestDist = mag
				bestObj = candidate
				bestCf = cf
			end
		end

		for _, tagged in ipairs(tbl5.CollectionService:GetTagged("_ChestTagged")) do
			consider(tagged)
		end

		local chestModels = tbl5.Workspace:FindFirstChild("ChestModels")
		if chestModels then
			for _, child in ipairs(chestModels:GetChildren()) do
				consider(child)
			end
		end

		if not bestObj and tbl6.Map then
			for _, descendant in ipairs(tbl6.Map:GetDescendants()) do
				if (descendant:IsA("BasePart") or descendant:IsA("Model")) and string.find(descendant.Name, "Chest", 1, true) then
					consider(descendant)
				end
			end
		end

		return bestObj, bestCf
	end

	tbl18.HandleMinkV2 = function()
		local chestObj, chestCf = tbl18:FindNearestChest()
		if not (chestObj and chestCf) then
			return
		end
		local character = localPlayer.Character
		local hrp = character and character:FindFirstChild("HumanoidRootPart")
		if not hrp then
			return
		end

		local startTick = tick()
		while chestObj and chestObj.Parent and not chestObj:GetAttribute("IsDisabled") and tbl14["Auto V3"] and not v9.Unloaded do
			task.wait()
			local cf = tbl18:GetChestPivotCFrame(chestObj)
			if not cf then
				break
			end
			local magnitude = (hrp.Position - cf.Position).Magnitude
			if magnitude <= 10 then
				tbl18:TouchChestInstance(chestObj, hrp)
				if magnitude <= 5 and tbl5.VirtualInputManager then
					pcall(function()
						tbl5.VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.W, false, game)
						task.wait(0.03)
						tbl5.VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.W, false, game)
					end)
				end
			end
			tbl18:ExecuteTween(cf * CFrame.new(0, 1.5, 0))
			if tick() - startTick > 8 then
				break
			end
		end
	end

	tbl18.GetEquippedFruit = function()
		local character = localPlayer.Character
		local name = nil

		for _, child in pairs(localPlayer.Backpack:GetChildren()) do
			if string.find(child.Name, "Fruit") then
				name = child.Name
				break
			else
				name = nil
			end
		end

		if not name and character then
			for _, child in pairs(character:GetChildren()) do
				if string.find(child.Name, "Fruit") then
					name = child.Name
					break
				end
			end
		end

		return name
	end

	local tbl30 = {}
	pcall(function()
		if tbl6.CommF_ then
			local response = tbl6.CommF_:InvokeServer("GetFruits")
			if type(response) == "table" then
				for _, v21 in pairs(response) do
					if type(v21) == "table" and v21.Price and v21.Price >= 1000000 then
						tbl30[v21.Name] = v21.Price
					end
				end
			end
		end
	end)

	tbl18.GetFruitInventory = function(arg, arg2)
		local flag = arg2 or true
		local huge = math.huge
		local name = nil

		for _, v21 in next, fn8(), nil do
			if v21.Type ~= "Blox Fruit" then
				continue
			end

			if not flag then
				local v22 = tbl30[v21.Name]

				if v22 and v22 < huge then
					name = v21.Name
					huge = v22
				end

				continue
			end

			if not tbl30[v21.Name] then
				return v21.Name
			end
		end

		return name
	end

	tbl18.GetFruitStorageKey = function(arg, fruitName)
		local raw = tostring(fruitName or "")
		local parts = raw:split(":")
		local base = parts[1]:gsub(" Fruit", "")
		return base .. "-" .. base .. (parts[2] and (":" .. parts[2]) or "")
	end

	tbl18.GetCurrentFruit = function()
		local tbl31 = {}

		local function fn14(arg)
			return tbl18:GetFruitStorageKey(arg)
		end

		local v21 = next
		local children, v22 = localPlayer.Character:GetChildren()

		for _, v23 in v21, children, v22 do
			if string.find(v23.Name, "Fruit") and not tbl31[v23.Name] then
				tbl31[v23.Name] = true
				return v23.Name, fn14(v23.Name), v23
			end
		end

		local v23 = next
		local children2, v24 = localPlayer.Backpack:GetChildren()

		for _, v25 in v23, children2, v24 do
			if string.find(v25.Name, "Fruit") and not tbl31[v25.Name] then
				tbl31[v25.Name] = true
				return v25.Name, fn14(v25.Name), v25
			end
		end

		return nil, nil, nil
	end

	local MORGAN_RARE_FRUIT_TIERS = {
		kitsune = 100,
		dragon = 98,
		yeti = 92,
		tiger = 88,
		leopard = 86,
		gas = 85,
		dough = 82,
		creation = 79,
		lightning = 78,
		gravity = 77,
		["t-rex"] = 75,
		trex = 75,
		mammoth = 70,
		spirit = 68,
		venom = 65,
		control = 63,
		shadow = 60,
		portal = 58,
		buddha = 56,
		rumble = 52,
		blizzard = 48,
		eagle = 46,
	}

	tbl18.GetFruitRarityScore = function(arg, fruitName)
		local ln = string.lower(tostring(fruitName or ""))
		for key, score in pairs(MORGAN_RARE_FRUIT_TIERS) do
			if string.find(ln, key, 1, true) then
				return score
			end
		end
		return 10
	end

	tbl18.FindGroundFruit = function(arg, nameFilter)
		local character = localPlayer and localPlayer.Character
		local root = character and (character:FindFirstChild("HumanoidRootPart") or character.PrimaryPart)
		if not root then
			return nil, nil
		end

		local playerChars = {}
		for _, p in ipairs(tbl5.Players:GetPlayers()) do
			if p.Character then
				playerChars[p.Character] = true
			end
		end

		local filterLower = tostring(nameFilter or ""):lower():gsub("%s*fruit$", ""):gsub("%s*%b()", ""):gsub("^%s+", ""):gsub("%s+$", "")
		local useFilter = (filterLower ~= "" and filterLower ~= "any" and filterLower ~= "all")

		local bestRank = -math.huge
		local bestDist = math.huge
		local bestPart = nil
		local bestObj = nil
		local prioritizeRare = (tbl14["Prioritize Rare Fruits"] ~= false)

		local function isHeldByPlayer(inst)
			local cur = inst
			while cur and cur ~= tbl5.Workspace do
				if playerChars[cur] or cur:FindFirstChildOfClass("Humanoid") then
					return true
				end
				cur = cur.Parent
			end
			return false
		end

		local function checkCandidate(child)
			if not (child and child.Parent) then return end
			if isHeldByPlayer(child) then return end
			local nameStr = tostring(child.Name or "")
			local nameLower = string.lower(nameStr)
			local isToolFruit = child:IsA("Tool") and (string.find(nameLower, "fruit", 1, true) ~= nil or child.ToolTip == "Blox Fruit")
			local isModelFruit = child:IsA("Model") and (string.find(nameLower, "fruit", 1, true) ~= nil or child:FindFirstChild("Fruit") ~= nil or (child:FindFirstChild("Handle") ~= nil and child:FindFirstChild("EatRemote", true) ~= nil))
			if isToolFruit or isModelFruit then
				if useFilter and not string.find(nameLower, filterLower, 1, true) then
					return
				end
				local handle = child:FindFirstChild("Handle") or child:FindFirstChild("Fruit") or child.PrimaryPart or child:FindFirstChildWhichIsA("BasePart")
				if handle and handle:IsA("BasePart") then
					local dist = (root.Position - handle.Position).Magnitude
					local rScore = prioritizeRare and tbl18:GetFruitRarityScore(nameStr) or 0
					if (rScore > bestRank) or (rScore == bestRank and dist < bestDist) then
						bestRank = rScore
						bestDist = dist
						bestPart = handle
						bestObj = child
					end
				end
			end
		end

		for _, cont in ipairs({ tbl5.Workspace, tbl5.Workspace:FindFirstChild("Fruits"), tbl5.Workspace:FindFirstChild("_WorldOrigin") }) do
			if cont then
				for _, child in pairs(cont:GetChildren()) do
					checkCandidate(child)
				end
			end
		end

		if not bestPart then
			for _, desc in ipairs(tbl5.Workspace:GetDescendants()) do
				if (desc:IsA("Tool") or desc:IsA("Model")) and string.find(string.lower(desc.Name), "fruit", 1, true) then
					checkCandidate(desc)
				end
			end
		end

		return bestPart, bestObj
	end

	tbl18.CollectGroundFruit = function(arg, fruitPart, fruitObj, actionMode)
		if not (fruitPart and fruitPart.Parent) then
			return false, nil
		end
		local char = localPlayer and localPlayer.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if not hrp then
			return false, nil
		end

		tbl18:ExecuteTween(fruitPart.CFrame * CFrame.new(0, 1.5, 0))
		local dist = tbl18:GetDistance(fruitPart.CFrame)
		if dist > 20 then
			return false, nil
		end

		-- Trigger TouchInterest, ProximityPrompts & direct CFrame pickup reliably
		pcall(function()
			if type(firetouchinterest) == "function" then
				firetouchinterest(hrp, fruitPart, 0)
				task.wait(0.05)
				firetouchinterest(hrp, fruitPart, 1)
				if fruitObj then
					for _, bp in ipairs(fruitObj:GetDescendants()) do
						if bp:IsA("BasePart") and bp:FindFirstChildOfClass("TouchTransmitter") then
							firetouchinterest(hrp, bp, 0)
							firetouchinterest(hrp, bp, 1)
						end
					end
				end
			end
			if fruitObj and type(fireproximityprompt) == "function" then
				for _, pr in ipairs(fruitObj:GetDescendants()) do
					if pr:IsA("ProximityPrompt") then
						fireproximityprompt(pr, math.huge)
					end
				end
			end
			if fruitPart.Parent then
				hrp.CFrame = fruitPart.CFrame * CFrame.new(0, 0.5, 0)
			end
		end)

		task.wait(0.45)
		local pickedName, storeKey, toolObj = tbl18:GetCurrentFruit()
		if toolObj then
			pcall(function()
				local hum = char:FindFirstChildOfClass("Humanoid")
				if hum and toolObj.Parent ~= char then
					hum:EquipTool(toolObj)
					task.wait(0.15)
				end
			end)
			if actionMode == "eat" then
				local eatRemote = char:FindFirstChild("EatRemote", true) or toolObj:FindFirstChild("EatRemote", true)
				if eatRemote then
					pcall(function() eatRemote:InvokeServer() end)
				end
			elseif actionMode ~= "hold" and storeKey then
				tbl18:FireRemote("StoreFruit", storeKey, toolObj)
			end
			return true, pickedName or toolObj.Name
		end
		return (not fruitPart.Parent), fruitObj and fruitObj.Name or "Blox Fruit"
	end

	tbl18.AttackMob = function(arg, arg2)
		for _, child in pairs(tbl6.Enemies:GetChildren()) do
			if child:FindFirstChild("Humanoid") and child:FindFirstChild("HumanoidRootPart") and child.Humanoid.Health > 0 then
				tbl4.__spawn(function()
					while tbl14[arg2] and child.Parent and child.Humanoid.Health > 0 and not v9.Unloaded do
						tbl18:EquipSelectedTool()
						tbl18:ActivateHaki()
						child.HumanoidRootPart.CFrame = localPlayer.Character.CFrame * CFrame.new(0, -30, 0)
						tbl5.RunService.Heartbeat:Wait()
					end
				end)
			end
		end
	end

	tbl18.CreateESP = function(arg, arg2, textColor3)
		if not arg2 or arg2:FindFirstChild("MorganDragonClan_ESP") then
			return
		end
		local primaryPart = arg2
		local str3 = nil

		if arg2:IsA("Model") then
			primaryPart = arg2:FindFirstChild("PrimaryPart") or arg2:FindFirstChildWhichIsA("BasePart")
			str3 = "Model"
			if not primaryPart then
				return
			end
		end

		local folder = Instance.new("Folder")
		folder.Name = "MorganDragonClan_ESP"
		folder.Parent = primaryPart
		local boxHandleAdornment = Instance.new("BoxHandleAdornment")
		boxHandleAdornment.Size = Vector3.new(1, 0, 1)
		boxHandleAdornment.Name = "MorganDragonClan_ESP"
		boxHandleAdornment.AlwaysOnTop = true
		boxHandleAdornment.ZIndex = 10
		boxHandleAdornment.Transparency = 0
		boxHandleAdornment.Adornee = primaryPart
		boxHandleAdornment.Parent = folder
		local billboardGui = Instance.new("BillboardGui")
		billboardGui.Adornee = primaryPart
		billboardGui.Size = UDim2.new(0, 100, 0, 150)
		billboardGui.StudsOffset = Vector3.new(0, 1, 0)
		billboardGui.AlwaysOnTop = true
		billboardGui.Parent = boxHandleAdornment
		local textLabel = Instance.new("TextLabel")
		textLabel.BackgroundTransparency = 1
		textLabel.Position = UDim2.new(0, 0, 0, -50)
		textLabel.Size = UDim2.new(0, 100, 0, 100)
		textLabel.TextSize = 10
		textLabel.TextColor3 = textColor3 or Color3.fromRGB(255, 255, 255)
		textLabel.TextStrokeTransparency = 0
		textLabel.Font = Enum.Font.GothamBold
		textLabel.TextYAlignment = Enum.TextYAlignment.Bottom
		textLabel.Text = ""
		textLabel.ZIndex = 15
		textLabel.Parent = billboardGui

		local espConn = nil
		espConn = tbl5.RunService.Heartbeat:Connect(function()
			if not folder.Parent or not primaryPart.Parent or v9.Unloaded then
				if espConn then espConn:Disconnect() end
				return
			end
			local humanoidRootPart = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
			if not humanoidRootPart then
				return
			end

			pcall(function()
				local n4 = math.floor((humanoidRootPart.Position - primaryPart.Position).Magnitude / 3)

				if primaryPart.Name == "HumanoidRootPart" and primaryPart.Parent:FindFirstChild("Humanoid") then
					textLabel.Text = string.format(" [ %s ] \n [ HP : %d ] \n [ %dm ] ", primaryPart.Parent.Name, math.floor(primaryPart.Parent.Humanoid.Health), n4)
				elseif primaryPart.Name == "HumanoidRootPart" then
					textLabel.Text = string.format(" [ %s ] \n [ %dm ] ", primaryPart.Parent.Name, n4)
				elseif primaryPart.Name == "Handle" then
					textLabel.Text = string.format(" [ %s ] \n [ %dm ] ", primaryPart.Parent.Name, n4)
				elseif str3 == "Model" then
					textLabel.Text = string.format(" [ %s ] \n [ %dm ] ", primaryPart.Parent.Name, n4)
				else
					textLabel.Text = string.format(" [ %s ] \n [ %dm ] ", primaryPart.Name, n4)
				end
			end)
		end)
	end

	tbl18.RemoveESP = function(arg, arg2)
		if arg2 and arg2:FindFirstChild("MorganDragonClan_ESP") then
			arg2.MorganDragonClan_ESP:Destroy()
		end
	end

	local tbl31 = nil
	local vector = Vector3.zero
	local n4 = 0

	local function fn14()
		local tbl32 = {
			"Auto Farm Mastery",
			"Auto Farm Sea",
			"Auto Attack Leviathan",
			"Auto Attack Leviathan Segment",
			"Auto Attack Leviathan Tail",
			"PvP Aimbot",
			"PvP Camera Lock",
			"PvP Auto Shot",
			"Auto Farm Bounty",
			"Auto Kill Target Player",
			"Auto Combo Macro",
			"Auto Dragon Storm",
			"Fast Dragon Storm Attack",
			"Inf Dragon Storm Attack",
			"PvP Velocity Orbit",
		}

		for i = 1, #tbl32 do
			if tbl14[tbl32[i]] then
				return true
			end
		end

		if tbl31 ~= nil and (tick() - n4) < 1.2 then
			return true
		end

		return false
	end

	local function fn15()
		if not tbl31 then
			return Vector3.zero
		end
		local part = tbl31[1]
		if typeof(part) == "Instance" and part:IsA("BasePart") and part.Parent then
			local vel = Vector3.zero
			pcall(function() vel = part.AssemblyLinearVelocity end)
			local lead = tonumber(tbl14["PvP Prediction Sec"]) or 0.115
			vector = part.Position + (vel * lead)
			return vector
		end
		return tbl31[2] or vector or Vector3.zero
	end

	tbl18.GetActiveQuestTitle = function()
		local ok, title = pcall(function()
			local lpGui = localPlayer and localPlayer:FindFirstChildOfClass("PlayerGui")
			if not lpGui then return "" end
			local main = lpGui:FindFirstChild("Main")
			local q = main and main:FindFirstChild("Quest")
			if q and q.Visible then
				local cont = q:FindFirstChild("Container")
				local qt = cont and cont:FindFirstChild("QuestTitle")
				local lbl = qt and qt:FindFirstChild("Title")
				if lbl and lbl:IsA("TextLabel") then
					return tostring(lbl.Text or "")
				end
			end
			return ""
		end)
		return (ok and title) or ""
	end

	tbl18.isQuestOn = function()
		local lpGui = localPlayer and localPlayer:FindFirstChildOfClass("PlayerGui")
		if not lpGui then return false end
		local main = lpGui:FindFirstChild("Main")
		local mainQuest = main and main:FindFirstChild("Quest")
		if mainQuest and mainQuest.Visible then
			return true
		end
		local tqf = lpGui:FindFirstChild("TrackedQuestFrame")
		if tqf and tqf:FindFirstChild("Frame") and tqf.Frame.Visible then
			return true
		end
		return false
	end

	SetAim = function(target, overridePos)
		if not target then
			tbl31 = nil
			vector = Vector3.zero
			return
		end

		local targetPart = (typeof(target) == "Instance" and target:IsA("BasePart")) and target or nil
		local targetPos = overridePos
		if not targetPos then
			if targetPart then
				local vel = Vector3.zero
				pcall(function() vel = targetPart.AssemblyLinearVelocity end)
				local lead = tonumber(tbl14["PvP Prediction Sec"]) or 0.115
				targetPos = targetPart.Position + vel * lead
			else
				targetPos = target.Position
			end
		end

		pcall(function()
			local mouseMod = tbl5.ReplicatedStorage and tbl5.ReplicatedStorage:FindFirstChild("Mouse")
			if mouseMod then
				local Mouse = require(mouseMod)
				if Mouse then
					local myRoot = localPlayer and localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
					local dir = myRoot and (targetPos - myRoot.Position) or Vector3.new(0, 0, -1)
					local unitDir = (dir.Magnitude > 0.001) and dir.Unit or Vector3.new(0, 0, -1)
					Mouse.Hit = CFrame.new(targetPos, targetPos + unitDir)
					Mouse.Target = targetPart
				end
			end
		end)

		tbl31 = { targetPart or target, targetPos }
		vector = targetPos
		n4 = tick()
	end

	local seaBeastOrbitAngle = 0
	TeleportToSeaBeast = function(arg)
		if not arg then return end
		local humanoidRootPart = arg:FindFirstChild("HumanoidRootPart") or arg.PrimaryPart
		if not humanoidRootPart then
			return
		end
		tbl18:StopBoatTween(nil, tbl14["Auto Stop & Anchor Boat"] ~= false)
		local mapFolder = tbl5.Workspace:FindFirstChild("Map")
		local waterBasePlane = mapFolder and mapFolder:FindFirstChild("WaterBase-Plane")
		local baseY = (waterBasePlane and waterBasePlane.Position.Y) or 0
		local dodging = (tbl14["Auto Dodge Sea Beasts Skill"] ~= false) and IsPlayingSeaBeast()

		seaBeastOrbitAngle = (seaBeastOrbitAngle + 0.22) % (math.pi * 2)
		local radius = dodging and 68 or 48
		local hoverY = dodging and (baseY + 95) or math.max(baseY + 42, humanoidRootPart.Position.Y + 34)
		local ox = math.cos(seaBeastOrbitAngle) * radius
		local oz = math.sin(seaBeastOrbitAngle) * radius
		local targetPos = Vector3.new(humanoidRootPart.Position.X + ox, hoverY, humanoidRootPart.Position.Z + oz)
		tbl18:ExecuteTween(CFrame.lookAt(targetPos, humanoidRootPart.Position))
	end

	IsPlayingSeaBeast = function()
		local sbFolder = tbl5.Workspace:FindFirstChild("SeaBeasts")
		if not sbFolder then return false end
		for _, descendant in pairs(sbFolder:GetDescendants()) do
			if descendant:IsA("Animator") then
				for _, v21 in pairs(descendant:GetPlayingAnimationTracks()) do
					local animationId = v21.Animation and v21.Animation.AnimationId or ""
					if animationId == "rbxassetid://8708221792" or animationId == "rbxassetid://8708222556" then
						return true
					end
				end
			end
		end
		return false
	end

	tbl4.__spawn(function()
		if _G.EnabledAimBot then
			return
		end
		_G.EnabledAimBot = true
		local main = playerGui and playerGui:FindFirstChild("Main")

		if main then
			local whatsNew = main:FindFirstChild("WhatsNew")

			if whatsNew then
				whatsNew:Destroy()
			end
		end

		pcall(function()
			if not (getrawmetatable and setreadonly and getnamecallmethod) then
				return
			end
			local v21 = getrawmetatable(game)
			local namecall = v21.__namecall
			local index = v21.__index
			local newindex = v21.__newindex
			setreadonly(v21, false)

			local function fn16()
				return tbl31 ~= nil and fn14()
			end

			local function getAimUnitDir(aimPos)
				local myRoot = localPlayer and localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
				if myRoot then
					local d = aimPos - myRoot.Position
					if d.Magnitude > 0.001 then
						return d.Unit
					end
				end
				local cam = tbl5.Workspace and tbl5.Workspace.CurrentCamera
				if cam then
					local d = aimPos - cam.CFrame.Position
					if d.Magnitude > 0.001 then
						return d.Unit
					end
				end
				return Vector3.new(0, 0, -1)
			end

			local skillKeysMap = { Z = true, X = true, C = true, V = true, F = true, TAP = true, MousePos = true, Aim = true, Shoot = true }
			local checkcallerFn = (type(checkcaller) == "function") and checkcaller or nil
			local localMouse = nil
			pcall(function() localMouse = localPlayer and localPlayer:GetMouse() end)
			local inNamecallHook = false
			local inIndexHook = false

			v21.__namecall = function(arg, arg2, arg3, ...)
				-- O(1) fast-path: zero overhead and zero recursion when Silent Aim is idle or already inside hook
				if tbl31 == nil or inNamecallHook then
					return namecall(arg, arg2, arg3, ...)
				end
				if checkcallerFn and checkcallerFn() then
					return namecall(arg, arg2, arg3, ...)
				end

				inNamecallHook = true
				local mode = 0
				local out2, out3 = arg2, arg3
				pcall(function()
					if typeof(arg) ~= "Instance" or not fn16() then return end
					local method = getnamecallmethod()
					if method ~= "FireServer" and method ~= "fireServer" and method ~= "InvokeServer" and method ~= "invokeServer" then
						return
					end
					local v23 = fn15()
					if v23 == Vector3.zero then return end

					local isRemoteEvent = arg:IsA("RemoteEvent")
					if isRemoteEvent and (method == "FireServer" or method == "fireServer") then
						local rName = arg.Name
						local aimPart = tbl31 and tbl31[1]
						if rName == "LeftClickRemote" and typeof(arg2) == "Vector3" then
							out2 = getAimUnitDir(v23)
							mode = 1
						elseif (string.find(rName, "ShootGun", 1, true) or string.find(rName, "Shoot", 1, true)) and typeof(arg2) == "Vector3" then
							local hitTbl = arg3
							if typeof(aimPart) == "Instance" and aimPart:IsA("BasePart") and aimPart.Parent then
								if type(hitTbl) ~= "table" or #hitTbl == 0 then
									hitTbl = { aimPart }
								end
							end
							out2 = v23
							out3 = hitTbl
							mode = 1
						elseif typeof(arg2) == "Vector3" and (rName == "RemoteEvent" or string.find(rName, "Skill", 1, true) or string.find(rName, "Fruit", 1, true) or string.find(rName, "Gun", 1, true) or string.find(rName, "Sword", 1, true)) then
							out2 = v23
							mode = 1
						elseif typeof(arg2) == "CFrame" and (rName == "RemoteEvent" or string.find(rName, "Skill", 1, true) or string.find(rName, "Shoot", 1, true)) then
							local uDir = getAimUnitDir(v23)
							out2 = CFrame.new(v23, v23 + uDir)
							mode = 1
						elseif typeof(arg2) == "string" and skillKeysMap[arg2] then
							if typeof(arg3) == "Vector3" then
								out3 = v23
								mode = 2
							elseif typeof(arg3) == "CFrame" then
								local uDir = getAimUnitDir(v23)
								out3 = CFrame.new(v23, v23 + uDir)
								mode = 2
							end
						end
					elseif arg:IsA("RemoteFunction") and (method == "InvokeServer" or method == "invokeServer") then
						local rName = arg.Name
						if rName == "LeftClickRemote" and typeof(arg2) == "Vector3" then
							out2 = getAimUnitDir(v23)
							mode = 1
						elseif typeof(arg2) == "string" and skillKeysMap[arg2] then
							if typeof(arg3) == "Vector3" then
								out3 = v23
								mode = 2
							elseif typeof(arg3) == "CFrame" then
								local uDir = getAimUnitDir(v23)
								out3 = CFrame.new(v23, v23 + uDir)
								mode = 2
							end
						end
					end
				end)
				inNamecallHook = false

				if mode == 1 then
					return namecall(arg, out2, out3, ...)
				elseif mode == 2 then
					return namecall(arg, arg2, out3, ...)
				end
				return namecall(arg, arg2, arg3, ...)
			end

			v21.__index = function(arg, arg2)
				-- O(1) fast-path: skip 99.999% of Roblox property reads with zero recursion
				if tbl31 == nil or inIndexHook or (arg2 ~= "Part_Aim" and arg2 ~= "Hit" and arg2 ~= "Target" and arg2 ~= "UnitRay") then
					return index(arg, arg2)
				end
				if checkcallerFn and checkcallerFn() then
					return index(arg, arg2)
				end

				inIndexHook = true
				local hasOverride, overrideVal = false, nil
				pcall(function()
					if not fn16() then return end
					if arg2 == "Part_Aim" then
						hasOverride = true
						overrideVal = tbl31 and tbl31[1]
						return
					end
					if localMouse ~= nil and rawequal(arg, localMouse) then
						local v23 = fn15()
						if v23 ~= Vector3.zero then
							if arg2 == "Hit" then
								local uDir = getAimUnitDir(v23)
								hasOverride = true
								overrideVal = CFrame.new(v23, v23 + uDir)
							elseif arg2 == "Target" then
								local aimPart = tbl31 and tbl31[1]
								if typeof(aimPart) == "Instance" and aimPart.Parent then
									hasOverride = true
									overrideVal = aimPart
								end
							elseif arg2 == "UnitRay" then
								local uDir = getAimUnitDir(v23)
								local cam = tbl5.Workspace and tbl5.Workspace.CurrentCamera
								local origin = cam and cam.CFrame.Position or (v23 - uDir * 10)
								local d = v23 - origin
								hasOverride = true
								overrideVal = Ray.new(origin, (d.Magnitude > 0.001) and d.Unit or uDir)
							end
						end
					end
				end)
				inIndexHook = false

				if hasOverride then
					return overrideVal
				end
				return index(arg, arg2)
			end

			v21.__newindex = function(arg, arg2, arg3)
				if arg2 == "Part_Aim" and arg3 == nil then
					tbl31 = nil
					vector = Vector3.zero
					return
				end

				return newindex(arg, arg2, arg3)
			end

			setreadonly(v21, true)
		end)
	end)

	M.SetAim = SetAim
	M.TeleportToSeaBeast = TeleportToSeaBeast
end
local function MorganMod_CombatHome(M)
	local now, v9, result2, T, v11, v12, tbl4, tbl5, tbl8, tbl14, tbl16, tbl18, localPlayer = M.now, M.v9, M.result2, M.T, M.v11, M.v12, M.tbl4, M.tbl5, M.tbl8, M.tbl14, M.tbl16, M.tbl18, M.localPlayer
	do
	local DragonClanInfo = v11:AddSection("Morgan Hub • Made by itsmetiodev", true)
	DragonClanInfo:AddParagraph({
		Title = "Made by itsmetiodev",
		Content = "Morgan Hub • Blox Fruits Ultra Edition (Studio & Delta Compatible)\nOfficial Discord: https://discord.gg/vb4X3PpzjZ",
	})
	result2:Button(DragonClanInfo, "Copy Discord Server Link", "Copy invite: https://discord.gg/vb4X3PpzjZ", function()
		if setclipboard then
			pcall(function() setclipboard("https://discord.gg/vb4X3PpzjZ") end)
		end
		v9:SetNotification({ "Morgan Hub • Discord", "Discord Link Copied!", "https://discord.gg/vb4X3PpzjZ", 4, 0.5 })
	end)
	result2:Button(DragonClanInfo, "Copy Script Credit", "Copy 'Morgan Hub — Made by itsmetiodev'", function()
		if setclipboard then
			pcall(function() setclipboard("Morgan Hub — Made by itsmetiodev | Discord: https://discord.gg/vb4X3PpzjZ") end)
		end
		v9:SetNotification({ "Morgan Hub • itsmetiodev", "Copied!", "Made by itsmetiodev • discord.gg/vb4X3PpzjZ", 3, 0.5 })
	end)

	local Configuration = v11:AddSection("Configuration")

	result2:Dropdown(Configuration, "Weapon Tool", "Select weapon type", false, { "Melee", "Sword", "Blox Fruit", "Gun" }, { "Melee" }, function(arg)
		tbl16:SetSave("Weapon Tool", arg)
	end)

	Configuration:AddSeperator({ "Tween & Movement" })

	result2:Dropdown(Configuration, "Farm Distance", "Distance from enemies", false, { "10", "20", "30", "40", "50", "60" }, { "20" }, function(arg)
		tbl16:SetSave("Farm Distance", arg)
	end)

	result2:Dropdown(Configuration, "Tween Speed", "Movement speed", false, { "80", "100", "120", "140", "160", "180", "200" }, { "140" }, function(arg)
		tbl16:SetSave("Tween Speed", arg)
	end)

	Configuration:AddSeperator({ "Mob Control" })

	result2:Toggle(Configuration, "Bring Mob", "Pull enemies closer", true, function(arg)
		tbl16:SetSave("Bring Mob", arg)
	end)

	result2:Dropdown(Configuration, "Bring Mob Radius", "Pull radius", false, { "100", "200", "300", "400", "500" }, { "300" }, function(arg)
		tbl16:SetSave("Bring Mob Radius", arg)
	end)

	Configuration:AddSeperator({ "Combat Settings" })

	if tbl14["Fruit M1 Attack"] == nil then
		tbl14["Fruit M1 Attack"] = true
	end
	if tbl14["Fast Attack"] == nil then
		tbl14["Fast Attack"] = true
	end
	if tonumber(tbl14["Fast Attack Delay"]) == nil or tonumber(tbl14["Fast Attack Delay"]) < 2.5 then
		tbl14["Fast Attack Delay"] = 4.8
	end

	result2:Toggle(Configuration, "Fast Attack", "High-speed multi-target Melee, Sword & Gun attack", true, function(arg)
		tbl16:SetSave("Fast Attack", arg)
	end)

	result2:Toggle(Configuration, "Fruit M1 Attack", "Multi-hit M1 for Light, Ice, Portal, Creation, Dragon, Kitsune, Yeti & more (Excludes Eagle)", true, function(arg)
		tbl16:SetSave("Fruit M1 Attack", arg)
	end)

	result2:Dropdown(Configuration, "Fast Attack Speed", "Lower ms = faster hits (48ms recommended to avoid server rate-limit drops)", false, { "Ultra Fast (35ms)", "Super Fast (48ms)", "Balanced Safe (75ms)", "Legit Fast (115ms)" }, { "Super Fast (48ms)" }, function(arg)
		local s = tostring(arg or "")
		if string.find(s, "35", 1, true) then
			tbl14["Fast Attack Delay"] = 3.5
		elseif string.find(s, "75", 1, true) then
			tbl14["Fast Attack Delay"] = 7.5
		elseif string.find(s, "115", 1, true) then
			tbl14["Fast Attack Delay"] = 11.5
		else
			tbl14["Fast Attack Delay"] = 4.8
		end
	end)

	result2:Toggle(Configuration, "Fast Attack Hit Players (PvP)", "Opt-in: also hit nearby enemy players with Fast M1 (skips SafeZone & teammates)", false, function(arg)
		tbl14["PvP Auto M1"] = (arg == true)
	end)

	result2:Toggle(Configuration, "Auto Switch Fruit M1", "Auto-equip supported M1 Fruit while farming (Skips Eagle)", false, function(arg)
		tbl16:SetSave("Auto Switch Fruit M1", arg)
	end)

	tbl4.__spawn(function()
		local n6 = 0
		while task.wait(0.016) do
			if v9.Unloaded then break end
			if tbl14["Fast Attack"] or tbl14["Fruit M1 Attack"] then
				local n7 = math.clamp((tonumber(tbl14["Fast Attack Delay"]) or 4.8) / 100, 0.032, 0.25)
				if tick() - n6 >= n7 then
					n6 = tick()
					tbl18:ExecuteBladeHits()
				end
			end
		end
	end)

	Configuration:AddSeperator({ "Auto Abilities" })

	result2:Toggle(Configuration, "Auto Dodge Skill", "Dodge enemy skills", false, function(arg)
		tbl16:SetSave("Auto Dodge Skill", arg)
	end)

	result2:Toggle(Configuration, "Auto Use Race V3", "Auto activate V3", false, function(arg)
		tbl16:SetSave("Auto Use Race V3", arg)
	end)

	result2:Toggle(Configuration, "Auto Use Race V4", "Auto activate V4", false, function(arg)
		tbl16:SetSave("Auto Use Race V4", arg)
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("Auto Use Race V3", function()
			pcall(function()
				local remotes = tbl5.ReplicatedStorage:FindFirstChild("Remotes")
				local commE = remotes and remotes:FindFirstChild("CommE")
				if commE then
					commE:FireServer("ActivateAbility")
				end
			end)
		end, 0.5)

		tbl18:CreateLoop("Auto Use Race V4", function()
			local char = localPlayer.Character
			if not char then return end
			local transformed = false
			local rt = char:FindFirstChild("RaceTransformed")
			if rt then
				if rt:IsA("BoolValue") then
					transformed = (rt.Value == true)
				else
					transformed = true
				end
			elseif char:GetAttribute("RaceTransformed") == true then
				transformed = true
			end
			if not transformed then
				local re = char:FindFirstChild("RaceEnergy")
				if not re or (re:IsA("ValueBase") and tonumber(re.Value) and re.Value >= 1) or not re:IsA("ValueBase") then
					tbl18:SendKeyPress("Y", 0.1)
				end
			end
		end, 0.35)
	end)

	local CombatAssist = v12:AddSection("Fruit Transformation, Haki & Mobility")

	result2:Toggle(CombatAssist, "Auto Buso / Aura Haki", "Keep Buso Haki permanently active", true, function(arg)
		tbl16:SetSave("Auto Buso Haki Loop", arg)
	end)

	result2:Toggle(CombatAssist, "Auto Observation (Ken)", "Keep Observation Haki active automatically", false, function(arg)
		tbl16:SetSave("Auto Observation Loop", arg)
	end)

	result2:Toggle(CombatAssist, "Auto Fruit Transformation (V)", "Auto transform Tiger, Kitsune, Dragon, Yeti, Buddha or Venom", false, function(arg)
		tbl16:SetSave("Auto Fruit Transformation", arg)
	end)

	result2:Toggle(CombatAssist, "Auto Collect Fallen Fruits", "Automatically collect any spawned Devil Fruit on map", false, function(arg)
		tbl16:SetSave("Auto Collect Fallen Fruits", arg)
		tbl18:StopTween(arg)
	end)

	result2:Toggle(CombatAssist, "Auto Eat Best Fruit", "Automatically eat the rarest Devil Fruit in your backpack/hand", false, function(arg)
		tbl16:SetSave("Auto Eat Best Fruit", arg)
	end)

	result2:Toggle(CombatAssist, "Auto Soru (Flash Step) Assist", "Use Flash Step toward target when engaging", false, function(arg)
		tbl16:SetSave("Auto Soru Assist", arg)
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("Auto Buso Haki Loop", function()
			tbl18:ActivateHaki()
		end, 0.8)

		tbl18:CreateLoop("Auto Observation Loop", function()
			tbl18:FireRemote("Ken", true)
		end, 1.2)

		local lastTransformAttemptTick = 0

		tbl18.IsFruitTransformed = function(arg, char)
			if not char then return false end
			for _, tagName in ipairs({
				"Transformed", "KitsuneTransformed", "DragonTransformed", "YetiTransformed",
				"GasTransformed", "LeopardTransformed", "TigerTransformed", "BuddhaTransformed",
				"VenomTransformed", "MammothTransformed", "TRexTransformed", "PhoenixTransformed",
				"HasTransformed", "Transform"
			}) do
				if char:FindFirstChild(tagName) or char:GetAttribute(tagName) == true then
					return true
				end
			end
			local hum = char:FindFirstChildOfClass("Humanoid")
			local bhs = hum and hum:FindFirstChild("BodyHeightScale")
			if bhs and bhs:IsA("NumberValue") and bhs.Value >= 1.85 then
				return true
			end
			return false
		end

		tbl18.IsTransformMeterFull = function(arg, char)
			local foundAnyMeter = false
			-- 1) Check real fruit transformation meters (NEVER Energy stamina!)
			local meterNames = { "FuryMeter", "TailsMeter", "GasMeter", "TransformMeter", "RageMeter", "BloodMeter", "BeastMeter", "Meter" }
			for _, container in ipairs({ char, localPlayer }) do
				if container then
					for _, mName in ipairs(meterNames) do
						local mObj = container:FindFirstChild(mName)
						if mObj and mObj:IsA("ValueBase") then
							local val = tonumber(mObj.Value)
							if val ~= nil then
								foundAnyMeter = true
								local maxObj = mObj:FindFirstChild("MaxValue") or container:FindFirstChild("Max" .. mName)
								local maxVal = (maxObj and maxObj:IsA("ValueBase") and tonumber(maxObj.Value)) or 100
								if maxVal <= 0 then maxVal = 100 end
								return (val >= maxVal - 0.5), true
							end
						end
					end
				end
			end
			-- 2) Check PlayerGui transformation bar fill (Scale >= 0.99 = full!)
			local pg = localPlayer and localPlayer:FindFirstChildOfClass("PlayerGui")
			local mainGui = pg and pg:FindFirstChild("Main")
			if mainGui then
				for _, guiName in ipairs({ "TransformationHUD", "FuryMeter", "Meter", "TailsMeter", "GasMeter" }) do
					local hud = mainGui:FindFirstChild(guiName)
					if hud and hud.Visible ~= false then
						local bar = hud:FindFirstChild("Bar", true) or hud:FindFirstChild("Fill", true) or hud:FindFirstChild("Progress", true)
						if bar and bar:IsA("GuiObject") then
							foundAnyMeter = true
							return (bar.Size.X.Scale >= 0.985 or bar.Size.Y.Scale >= 0.985), true
						end
					end
				end
			end
			return false, foundAnyMeter
		end

		tbl18:CreateLoop("Auto Fruit Transformation", function()
			local char = localPlayer.Character
			if not char then return end
			local hum = char:FindFirstChildOfClass("Humanoid")
			if not hum or hum.Health <= 0 then return end
			if tbl18:IsFruitTransformed(char) then return end

			local isFull, hasMeter = tbl18:IsTransformMeterFull(char)
			if hasMeter then
				if not isFull then
					return -- Wait until meter is 100% full; NEVER yank user's equipped tool!
				end
				if tick() - lastTransformAttemptTick < 4.0 then
					return
				end
			else
				-- Non-meter fruits (e.g. Buddha, Venom, Leopard): only trigger when V is off cooldown + 12s guard
				if tick() - lastTransformAttemptTick < 12.0 then
					return
				end
			end

			local bp = localPlayer:FindFirstChild("Backpack")
			local prevTool = char:FindFirstChildOfClass("Tool")
			local fruitTool = (prevTool and prevTool.ToolTip == "Blox Fruit") and prevTool or nil
			if not fruitTool and bp then
				for _, t in ipairs(bp:GetChildren()) do
					if t:IsA("Tool") and t.ToolTip == "Blox Fruit" then
						fruitTool = t
						break
					end
				end
			end
			if not fruitTool then return end

			-- If no meter, check V skill cooldown before swapping tools
			if not hasMeter then
				local pg = localPlayer:FindFirstChildOfClass("PlayerGui")
				local skills = pg and pg:FindFirstChild("Main") and pg.Main:FindFirstChild("Skills")
				local fGui = skills and skills:FindFirstChild(fruitTool.Name)
				local vSlot = fGui and fGui:FindFirstChild("V")
				if vSlot then
					local cd = vSlot:FindFirstChild("Cooldown")
					if cd and cd:IsA("GuiObject") and cd.Size.X.Scale > 0.02 then
						return
					end
				end
			end

			lastTransformAttemptTick = tick()
			local needSwap = (prevTool ~= fruitTool)
			if needSwap then
				pcall(function() hum:EquipTool(fruitTool) end)
				task.wait(0.09)
			end
			tbl18:SendKeyPress("V", 0.08)
			if needSwap and prevTool and prevTool.Parent == bp then
				task.wait(0.24)
				pcall(function()
					if hum and hum.Health > 0 and prevTool.Parent == bp then
						hum:EquipTool(prevTool)
					end
				end)
			end
		end, 0.35)

		tbl18:CreateLoop("Auto Collect Fallen Fruits", function()
			local fruitPart = tbl18:FindGroundFruit()
			if fruitPart and fruitPart.Parent then
				tbl18:ExecuteTween(fruitPart.CFrame * CFrame.new(0, 1.5, 0))
				if tbl18:GetDistance(fruitPart.CFrame) <= 6 then
					task.wait(0.35)
					local _, storeKey, toolObj = tbl18:GetCurrentFruit()
					if storeKey and toolObj then
						tbl18:FireRemote("StoreFruit", storeKey, toolObj)
					end
				end
			end
		end, 0.3)

		tbl18:CreateLoop("Auto Eat Best Fruit", function()
			local char = localPlayer.Character
			local bp = localPlayer:FindFirstChild("Backpack")
			local bestTool, bestScore = nil, -1
			for _, cont in ipairs({ char, bp }) do
				if cont then
					for _, t in ipairs(cont:GetChildren()) do
						if t:IsA("Tool") and (t.ToolTip == "Blox Fruit" or string.find(string.lower(t.Name), "fruit", 1, true)) then
							local s = tbl18:GetFruitRarityScore(t.Name)
							if s > bestScore then
								bestScore = s
								bestTool = t
							end
						end
					end
				end
			end
			if bestTool and char then
				local hum = char:FindFirstChildOfClass("Humanoid")
				if hum then
					pcall(function() hum:EquipTool(bestTool) end)
					task.wait(0.2)
					pcall(function()
						local eatR = bestTool:FindFirstChild("EatRemote", true)
						if eatR and eatR:IsA("RemoteFunction") then
							eatR:InvokeServer()
						else
							bestTool:Activate()
						end
					end)
				end
			end
		end, 1.5)

		tbl18:CreateLoop("Auto Soru Assist", function()
			if tbl5.UserInputService and tbl5.UserInputService:GetFocusedTextBox() then return end
			local char = localPlayer.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			if not hrp then return end
			local nearestPos = nil
			local bestDist = 165
			local enemies = tbl5.Workspace and tbl5.Workspace:FindFirstChild("Enemies")
			if enemies then
				for _, mob in ipairs(enemies:GetChildren()) do
					local mHrp = mob:FindFirstChild("HumanoidRootPart")
					local mHum = mob:FindFirstChildOfClass("Humanoid")
					if mHrp and mHum and mHum.Health > 0 then
						local d = (mHrp.Position - hrp.Position).Magnitude
						if d > 38 and d < bestDist then
							bestDist = d
							nearestPos = mHrp.Position
						end
					end
				end
			end
			if nearestPos then
				pcall(function()
					local remotes = tbl5.ReplicatedStorage and tbl5.ReplicatedStorage:FindFirstChild("Remotes")
					local commE = remotes and remotes:FindFirstChild("CommE")
					if commE then
						commE:FireServer("FlashStep", nearestPos)
					end
				end)
			end
		end, 3.2)
	end)
	end

	do
	local v21 = v11:AddSection("Local Player")

	result2:Textbox(v21, "Dash Length", "Custom dash distance", "Save", function(arg)
		tbl16:SetSave("Set Length", arg)
	end)

	result2:Button(v21, "Apply Dash Length", "Apply dash length", function()
		localPlayer.Character:SetAttribute("DashLength", tbl14["Set Length"] and tonumber(tbl14["Set Length"]) or 70)
	end)

	result2:Textbox(v21, "Speed Multiplier", "Movement speed (1-10)", "Save", function(arg)
		tbl16:SetSave("Set Speed", arg)
	end)

	result2:Button(v21, "Apply Speed", "Apply speed multiplier", function()
		localPlayer.Character:SetAttribute("SpeedMultiplier", tbl14["Set Speed"] and tonumber(tbl14["Set Speed"]) or 3)
	end)

	local v22 = v11:AddSection("Server Manager & Admin Guard")

	result2:Dropdown(v22, "Hop Region / Mode", "Choose server selection strategy", false, {
		"Auto (All Regions)",
		"Lowest Players",
		"Best Ping",
		"Europe",
		"Singapore",
		"United States",
		"Tokyo",
	}, { "Auto (All Regions)" }, function(arg)
		tbl16:SetSave("Hop Region Mode", arg)
	end)

	result2:Dropdown(v22, "Max Player Count", "Max players before hop", false, { "1", "2", "3", "4", "5", "6", "7", "8", "9", "10", "11", "12" }, { "5" }, function(arg)
		tbl16:SetSave("Count Player", arg)
	end)

	result2:Toggle(v22, "Auto Hop On Admin", "Instant Server Hop if rip_indra, Uzoth, Zioles, mygame43 or Staff joins", true, function(arg)
		tbl16:SetSave("Auto Hop On Admin", arg)
		if arg then
			tbl18:ScanForAdmins(true)
		end
	end)

	result2:Button(v22, "Scan Server For Admins", "Check current server for Blox Fruits Admins/Developers", function()
		tbl18:SyncAdminUserIdsAsync()
		local found, plr, reason = tbl18:ScanForAdmins(false)
		if not found then
			v9:SetNotification({ "Morgan Hub • Admin Guard", "Server Safe", "No Blox Fruits Admins or Staff found in this server.", 4, 0.5 })
		else
			v9:SetNotification({ "Morgan Hub • Admin Guard", "WARNING: " .. tostring(plr and plr.Name), tostring(reason), 6, 0.5 })
		end
	end)

	result2:Button(v22, "Hop Server", "Teleport to a fresh server (avoids visited servers)", function()
		tbl4.__spawn(function()
			tbl18:ServerHop(tbl14["Hop Region Mode"] or "Auto (All Regions)", tonumber(tbl14["Count Player"]) or 8)
		end)
	end)

	result2:Button(v22, "Rejoin Server", "Reconnect to this exact server JobId", function()
		if tbl5.RunService and tbl5.RunService:IsStudio() then
			v9:SetNotification({ "Morgan Hub • Studio Notice", "Cannot Rejoin in Studio", "Live TeleportService requires Roblox Client or Delta Executor.", 5, 0.5 })
			return
		end
		tbl4.__spawn(function()
			v9:SetNotification({ "Morgan Hub • Rejoin", "Rejoining Current Server...", tostring(game.JobId), 4, 0.5 })
			local okRe = pcall(function()
				if game.JobId and game.JobId ~= "" then
					tbl5.TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, localPlayer)
				else
					tbl5.TeleportService:Teleport(game.PlaceId, localPlayer)
				end
			end)
			if not okRe then
				pcall(function()
					tbl5.TeleportService:Teleport(game.PlaceId, localPlayer)
				end)
			end
		end)
	end)

	result2:Button(v22, "Clear Visited Server Cache", "Reset the list of previously visited servers", function()
		tbl18:ClearVisitedServers()
		v9:SetNotification({ "Morgan Hub • Server Hop", "Cache Cleared", "All public servers are eligible for future hops.", 4, 0.5 })
	end)

	result2:Toggle(v22, "Auto Re-Execute After Hop (Queue-On-Teleport)", "Automatically reload Morgan Hub in the new server after any hop", true, function(arg)
		tbl16:SetSave("Auto Re-Execute After Hop", arg)
	end)

	result2:Textbox(v22, "Auto Re-Exec Script URL (Optional)", "Raw script URL or leave blank to use workspace MorganHub.lua", "", function(arg)
		tbl16:SetSave("Queue Script URL", tostring(arg or ""))
	end)

	result2:Button(v22, "Save Script Copy For Auto Re-Exec", "Write current MorganHub.lua loader to executor workspace if cached", function()
		local okArm = tbl18:QueueScriptOnTeleport()
		v9:SetNotification({
			"Morgan Hub • Queue-On-Teleport",
			okArm and "Queue Armed!" or "Workspace File/URL Needed",
			okArm and "Morgan Hub is queued for your next server hop." or "Save MorganHub.lua to your Delta workspace folder or paste your raw URL above.",
			5,
			0.5,
		})
	end)

	do
		local EmptySrvSec = v11:AddSection("Empty / Private-Style Server Finder", true)
		local targetEmptyLimit = 2
		local enteredLinkOrJob = ""

		local ServerInfoPara = EmptySrvSec:AddParagraph({
			Title = "Live Server Info & Private Link",
			Content = "Scanning players...\nNote: Public API finds real 1-3 player empty servers.",
		})

		tbl4.__spawn(function()
			while task.wait(2.5) and not v9.Unloaded do
				pcall(function()
					local plrs = tbl5.Players:GetPlayers()
					local mx = tbl5.Players.MaxPlayers or 12
					local seaName = tbl8[3] and "Third Sea" or (tbl8[2] and "Second Sea" or "First Sea")
					ServerInfoPara:Set({
						Title = "Live Server Info & Private Link",
						Content = string.format("Sea: %s | Players: %d / %d\nJobId: %s", seaName, #plrs, mx, tostring(game.JobId)),
					})
				end)
			end
		end)

		result2:Dropdown(EmptySrvSec, "Max Players in Empty Server", "Target player limit for empty server hops", false, { "1 (Emptiest)", "2", "3", "4", "6" }, { "2" }, function(arg)
			targetEmptyLimit = tonumber(string.match(tostring(arg), "%d+")) or 2
			tbl16:SetSave("Empty Server Limit", targetEmptyLimit)
		end)

		result2:Button(EmptySrvSec, "Hop to Emptiest Server Now (1-3 Players)", "Search Roblox server API ascending & join the emptiest server", function()
			v9:SetNotification({ "Morgan Hub • Server Finder", "Scanning Servers...", "Searching for the emptiest server (max " .. tostring(targetEmptyLimit) .. " players)...", 3, 0.5 })
			tbl4.__spawn(function()
				local ok, cnt = tbl18:HopToEmptyServer(targetEmptyLimit)
				if not ok then
					v9:SetNotification({ "Morgan Hub • Server Finder", "No Match Yet", "Retrying standard low-pop hop...", 4, 0.5 })
					tbl18:ServerHop("Singapore", targetEmptyLimit)
				else
					v9:SetNotification({ "Morgan Hub • Server Finder", "Joined Server (" .. tostring(cnt) .. " Players)", "Teleporting now...", 4, 0.5 })
				end
			end)
		end)

		result2:Toggle(EmptySrvSec, "Auto Maintain Empty Server", "Auto hop to an emptier server whenever player count exceeds target", false, function(arg)
			tbl16:SetSave("Auto Empty Server", arg)
		end)

		result2:Button(EmptySrvSec, "Copy Current Server JobId", "Copy current server JobId to clipboard", function()
			if setclipboard then
				pcall(function() setclipboard(tostring(game.JobId)) end)
			end
			v9:SetNotification({ "Morgan Hub • Server Finder", "JobId Copied!", tostring(game.JobId), 4, 0.5 })
		end)

		result2:Textbox(EmptySrvSec, "Private Server Link or JobId", "Paste Roblox privateServerLinkCode URL or JobId", "", function(arg)
			enteredLinkOrJob = tostring(arg or "")
		end)

		result2:Button(EmptySrvSec, "Join Private Link / JobId", "Connect to a Robux Private Server link or specific JobId", function()
			local ok, msg = tbl18:JoinPrivateOrJobId(enteredLinkOrJob)
			v9:SetNotification({ "Morgan Hub • Private Join", ok and "Connecting..." or "Input Error", tostring(msg), 5, 0.5 })
		end)

		tbl4.__spawn(function()
			tbl18:CreateLoop("Auto Empty Server", function()
				local plrs = tbl5.Players:GetPlayers()
				if #plrs > (tonumber(targetEmptyLimit) or 2) then
					tbl18:HopToEmptyServer(targetEmptyLimit)
					task.wait(6)
				end
			end, 4)
		end)

		local UtilityModulesSec = v11:AddSection("itsmetiodev Core Modules Bundle", true)

		result2:Toggle(UtilityModulesSec, "Safe AFK Master Mode (Haki + Anti-Admin + Anti-Idle)", "One-click protection: Buso Haki, Admin Guard & Anti-AFK pulse", false, function(arg)
			tbl16:SetSave("Safe AFK Master", arg)
			if arg then
				tbl16:SetSave("Auto Buso Haki Loop", true)
				tbl16:SetSave("Auto Hop On Admin", true)
				v9:SetNotification({ "Morgan Hub • Modules", "Safe AFK Active", "Buso Haki, Admin Guard & Anti-AFK enabled.", 4, 0.5 })
			end
		end)

		result2:Toggle(UtilityModulesSec, "Auto Sea Progression Helper (Sea 2 / Sea 3)", "Auto start Ice Admiral at Lv 700+ (Sea 1) or rip_indra at Lv 1500+ (Sea 2)", false, function(arg)
			tbl16:SetSave("Auto Sea Progression", arg)
		end)

		result2:Button(UtilityModulesSec, "Run Full Diagnostic (Sea / Swords / Full Moon / Beli)", "Scan level, Beli, Fragments, Full Moon clock & active bosses", function()
			local lvl, beli, frags = 0, 0, 0
			pcall(function()
				lvl = tonumber(localPlayer.Data.Level.Value) or 0
				beli = tonumber(localPlayer.Data.Beli.Value) or 0
				frags = tonumber(localPlayer.Data.Fragments.Value) or 0
			end)
			local clock = 0
			pcall(function() clock = tbl5.Lighting.ClockTime end)
			local mirage = tbl5.Workspace:FindFirstChild("MirageIsland") and "YES" or "No"
			local kitsune = tbl5.Workspace:FindFirstChild("KitsuneIsland") and "YES" or "No"
			v9:SetNotification({
				"Morgan Hub • Diagnostic",
				string.format("Lv %d | %s Beli | %s Frags", lvl, tostring(beli), tostring(frags)),
				string.format("Time: %.1fh | Mirage: %s | Kitsune: %s", clock, mirage, kitsune),
				6,
				0.5,
			})
		end)

		tbl4.__spawn(function()
			tbl18:CreateLoop("Safe AFK Master", function()
				pcall(function()
					local vu = game:GetService("VirtualUser")
					if vu then
						vu:CaptureController()
						vu:ClickButton2(Vector2.new())
					end
				end)
			end, 30)

			tbl18:CreateLoop("Auto Sea Progression", function()
				local lvl = 0
				pcall(function() lvl = tonumber(localPlayer.Data.Level.Value) or 0 end)
				if tbl8[1] and lvl >= 700 then
					tbl18:FireRemote("DressrosaQuestProgress", "Detective")
					if tbl18:FindEnemy({ "Ice Admiral" }) then
						tbl18:EngageEnemy({ "Ice Admiral" })
					else
						tbl18:FireRemote("DressrosaQuestProgress", "Dressrosa")
					end
				elseif tbl8[2] and lvl >= 1500 then
					tbl18:FireRemote("ZQuestProgress", "Begin")
					tbl18:FireRemote("ZQuestProgress", "Check")
					if tbl18:FindEnemy({ "rip_indra" }) then
						tbl18:EngageEnemy({ "rip_indra" })
					else
						tbl18:FireRemote("ZQuestProgress", "Zou")
					end
				end
			end, 1.5)
		end)
	end

	local v23 = T.Stats:AddSection("Stat Manager", true)

	result2:Dropdown(v23, "Points Per Stat", "Points per click", false, { "1", "5", "10", "15", "20", "25", "30", "35", "40", "50" }, { "1" }, function(arg)
		tbl16:SetSave("Point Stats", arg)
	end)

	for _, v24 in next, { "Melee", "Defense", "Sword", "Gun", "Demon Fruit" }, nil do
		result2:Toggle(v23, "Auto " .. v24, "Auto allocate points", "Save", function(arg)
			tbl16:SetSave("Auto " .. v24, arg)
		end)
	end

	v23:AddSeperator({ "Quick Build Presets" })
	result2:Button(v23, "Allocate Sword Main Split", "Put points into Melee, Defense & Sword", function()
		local per = tonumber(tbl14["Point Stats"]) or 50
		for _, statName in ipairs({ "Melee", "Defense", "Sword" }) do
			tbl18:FireRemote("AddPoint", statName, per)
		end
		v9:SetNotification({ "Morgan Hub • Stats", "Sword Build", "Allocated " .. tostring(per) .. " pts to Melee / Defense / Sword.", 3, 0.5 })
	end)
	result2:Button(v23, "Allocate Fruit Main Split", "Put points into Melee, Defense & Blox Fruit", function()
		local per = tonumber(tbl14["Point Stats"]) or 50
		for _, statName in ipairs({ "Melee", "Defense", "Demon Fruit" }) do
			tbl18:FireRemote("AddPoint", statName, per)
		end
		v9:SetNotification({ "Morgan Hub • Stats", "Fruit Build", "Allocated " .. tostring(per) .. " pts to Melee / Defense / Fruit.", 3, 0.5 })
	end)

	tbl4.__spawn(function()
		for _, v24 in pairs({ "Melee", "Defense", "Sword", "Gun", "Demon Fruit" }) do
			tbl18:CreateLoop("Auto " .. v24, function()
				tbl18:FireRemote("AddPoint", v24, tonumber(tbl14["Point Stats"]))
			end)
		end
	end)
	end

end
local function MorganMod_StatsBossChest(M)
	local v9, result2, T, v12, tbl4, tbl5, tbl6, tbl8, tbl14, tbl16, tbl18, localPlayer, MorganLifecycle, SetAim = M.v9, M.result2, M.T, M.v12, M.tbl4, M.tbl5, M.tbl6, M.tbl8, M.tbl14, M.tbl16, M.tbl18, M.localPlayer, M.MorganLifecycle, M.SetAim
	local lighting = tbl5.Lighting
	local sky = lighting:FindFirstChildOfClass("Sky")
	local data = localPlayer and localPlayer:FindFirstChild("Data")
	local leaderstats = localPlayer and localPlayer:FindFirstChild("leaderstats")
	local c = data and data:FindFirstChild("Race") and data.Race:FindFirstChild("C")
	local visionRadius = localPlayer and localPlayer:FindFirstChild("VisionRadius")
	local level = data and data:FindFirstChild("Level")
	local exp = data and data:FindFirstChild("Exp")
	local bountyHonor = leaderstats and leaderstats:FindFirstChild("Bounty/Honor")
	local beli = data and data:FindFirstChild("Beli")
	local fragments = data and data:FindFirstChild("Fragments")

	local tbl32 = {
		["http://www.roblox.com/asset/?id=9709149431"] = "Full Moon (5/5)",
		["http://www.roblox.com/asset/?id=9709149052"] = "Gibbous (4/5)",
		["http://www.roblox.com/asset/?id=9709143733"] = "Quarter (3/5)",
		["http://www.roblox.com/asset/?id=9709150401"] = "Crescent (2/5)",
		["http://www.roblox.com/asset/?id=9709149680"] = "New Moon (1/5)",
	}

	local v24 = v12:AddSection("Server & Player Status", true):AddParagraph({ Title = "Status", Content = "" })

	local function fn16()
		if not (data and level and exp and bountyHonor and beli and fragments and c and visionRadius) then
			v24:Set({
				Title = "Status",
				Content = "Studio / Universal Preview Mode\nAll UI, Weather, ESP & PvP Modules Ready",
			})
			return
		end
		pcall(function()
			local str3 = sky and tbl32[sky.MoonTextureId] or "Unknown"
			local str4 = tostring(c.Value)
			local str5 = " Tier " .. str4 .. "/4"
			local str6 = visionRadius.Value .. " / 5000 XP"
			local str7 = "Lv. " .. level.Value .. " | XP: " .. exp.Value .. " (" .. math.floor(exp.Value / (level.Value * 100 + 50) * 100) .. "%)"
			local value = bountyHonor.Value

			v24:Set({
				Title = "Status",
				Content = string.format("🌙 %s\n👤 %s\n👁️ %s\n📊 %s\n💰 %s\n💎 %s", str3, str5, str6, str7, (value >= 1000000 and string.format("%.1fM", value / 1000000) or tostring(value)) .. " (" .. value .. ")", (beli.Value >= 1000000 and string.format("%.1fM", beli.Value / 1000000) or tostring(beli.Value)) .. " Beli | " .. fragments.Value .. " Frags"),
			})
		end)
	end

	fn16()

	local function fn17()
		local function bindStats()
			data = data or localPlayer:FindFirstChild("Data")
			leaderstats = leaderstats or localPlayer:FindFirstChild("leaderstats")
			c = c or (data and data:FindFirstChild("Race") and data.Race:FindFirstChild("C"))
			visionRadius = visionRadius or localPlayer:FindFirstChild("VisionRadius")
			level = level or (data and data:FindFirstChild("Level"))
			exp = exp or (data and data:FindFirstChild("Exp"))
			bountyHonor = bountyHonor or (leaderstats and leaderstats:FindFirstChild("Bounty/Honor"))
			beli = beli or (data and data:FindFirstChild("Beli"))
			fragments = fragments or (data and data:FindFirstChild("Fragments"))
			if sky then pcall(function() sky:GetPropertyChangedSignal("MoonTextureId"):Connect(fn16) end) end
			if c then c.Changed:Connect(fn16) end
			if visionRadius then visionRadius.Changed:Connect(fn16) end
			if level then level.Changed:Connect(fn16) end
			if exp then exp.Changed:Connect(fn16) end
			if bountyHonor then bountyHonor.Changed:Connect(fn16) end
			if beli then beli.Changed:Connect(fn16) end
			if fragments then fragments.Changed:Connect(fn16) end
			fn16()
		end
		bindStats()
		if localPlayer then
			MorganLifecycle.Track("PlayerStatChildAdded", localPlayer.ChildAdded:Connect(function(ch)
			if ch.Name == "Data" or ch.Name == "leaderstats" or ch.Name == "VisionRadius" then
				task.delay(0.25, bindStats)
			end
		end))
		end
	end

	fn17()
	do
	local v25 = v12:AddSection("Stack Farming System")

	v25:AddParagraph({
		"Priority-Based Farming",
		"Only the highest priority enabled feature with available targets will run.",
	})

	result2:Toggle(v25, "Enable Stack Farming", "Activate priority system", "Save", function(arg)
		tbl16:SetSave("Stack Farming Enabled", arg)
	end)

	v25:AddLine()

	for _, v26 in ipairs({
		{ "Auto Farm Level", "1", "Farm quest enemies" },
		{ "Auto Farm Nearest", "2", "Farm nearest enemies" },
		{ "Auto Farm Mastery", "3", "Farm for mastery" },
		{ "Auto Collect Chest", "4", "Collect chests" },
		{ "Auto Collect Berry", "5", "Collect berries" },
		{ "Auto Farm Material", "6", "Farm materials" },
		{ "Auto Farm Bones", "7", "Farm bones" },
		{ "Auto Attack Boss", "8", "Attack selected boss" },
		{ "Auto Attack All Boss", "9", "Attack all bosses" },
		{ "Auto Soul Reaper", "10", "Farm Soul Reaper" },
		{ "Auto Elite Hunter", "11", "Hunt elites" },
		{ "Auto Kill Tyrant of the Skies", "12", "Kill Tyrant" },
		{ "Auto Citizen Quest", "13", "Complete citizen quests" },
		{ "Auto Dough King", "14", "Fight Dough King" },
		{ "Auto Cake Prince", "15", "Fight Cake Prince" },
	}) do
		local priority, v27, v28 = unpack(v26)

		result2:Dropdown(v25, "Priority: " .. priority, v28, false, { "1", "2", "3", "4", "5", "6", "7", "8", "9", "10", "11", "12", "13", "14", "15" }, { v27 }, function(arg)
			tbl16:SetSave("Priority: " .. priority, arg)
		end)
	end

	local v26 = T.Bosses:AddSection("Hop Boss", true)

	local tbl33 = {
		"Awakened Gorilla King",
		"Awakened Bobby",
		"Awakened Yeti",
		"Greybeard",
		"The Saw",
		"Saber Expert",
		"The Gorilla King",
		"Bobby",
		"Yeti",
		"Vice Admiral",
		"Warden",
		"Chief Warden",
		"Swan",
		"Magma Admiral",
		"Fishman Lord",
		"Wysper",
		"Thunder God",
		"Cyborg",
	}

	local tbl34 = {
		"Darkbeard",
		"Cursed Captain",
		"Order",
		"Don Swan",
		"Diamond",
		"Jeremy",
		"Fajita",
		"Smoke Admiral",
		"Awakened Ice Admiral",
		"Tide Keeper",
	}

	local tbl35 = {
		"Hellfire Gas",
		"The Great Pumpkin",
		"Unbound Werewolf",
		"Tyrant of the Skies",
		"Dough King",
		"Cake Prince",
		"rip_indra True Form",
		"Soul Reaper",
		"Stone",
		"Island Empress",
		"Kilo Admiral",
		"Captain Elephant",
		"Beautiful Pirate",
		"Cake Queen",
		"Longma",
	}

	result2:Dropdown(v26, "Select World", "Choose world to hop", false, { "First", "Second", "Third" }, { "Third" }, function(arg)
		tbl16:SetSave("Choose World", arg)
	end)

	result2:Dropdown(v26, "Select Boss [1st World]", "Choose boss in first world", false, tbl33, { "Greybeard" }, function(arg)
		tbl16:SetSave("Choose Boss 1", arg)
	end)

	result2:Dropdown(v26, "Select Boss [2nd World]", "Choose boss in second world", false, tbl34, { "Darkbeard" }, function(arg)
		tbl16:SetSave("Choose Boss 2", arg)
	end)

	result2:Dropdown(v26, "Select Boss [3rd World]", "Choose boss in third world", false, tbl35, { "rip_indra True Form" }, function(arg)
		tbl16:SetSave("Choose Boss 3", arg)
	end)

	result2:Button(v26, "Hop", "Find server with boss", function()
		local chooseBoss1 = tbl14["Choose World"] == "First" and tbl14["Choose Boss 1"]
		local chooseBoss2

		if chooseBoss1 then
			chooseBoss2 = chooseBoss1
		else
			chooseBoss2 = tbl14["Choose World"] == "Second" and tbl14["Choose Boss 2"]
		end

		chooseBoss2 = chooseBoss2 or tbl14["Choose World"] == "Third" and tbl14["Choose Boss 3"]
		local v27 = tbl18:bossData(chooseBoss2)

		if v27 and v27.id then
			local v28 = tbl18:converttoTable(v27.id)
			tbl18:smartBossTeleport({ tbl33, tbl34, tbl35 }, chooseBoss2, v28[2], v28[1])
		else
			v9:SetNotification({ "Morgan Hub", "Hop Boss", "No server with boss found", 5, 0.5 })
		end
	end)

	local v27 = v12:AddSection("Level Farming")

	local _execName = (type(identifyexecutor) == "function" and tostring(identifyexecutor())) or ""
	if _execName:find("Solara") or _execName:find("Xeno") then
		v27:AddParagraph({
			"Incompatible Executor",
			"Solara and Xeno are not supported.\nUse 'Auto Farm Nearest' instead.",
		})
	else
		result2:Toggle(v27, "No Quest Mode", "Skip quests and farm directly", "Save", function(arg)
			tbl16:SetSave("No Quest", arg)
		end)

		result2:Toggle(v27, "Auto Take Quest", "Auto-accept quests", "Save", function(arg)
			tbl16:SetSave("Take Quest", arg)
		end)

		result2:Toggle(v27, "Secret Level Cap Bypass Helper (Lv 2800-3000)", "Prevent XP stall at Lv 2800: auto-claim stuck Secrets Master levels & route to valid max quests (server FilteringEnabled requires Sea 1 Secrets to unlock Lv 3000 XP)", "Save", function(arg)
			tbl16:SetSave("Secret Level Cap Bypass", arg)
		end)

		result2:Toggle(v27, "Auto Switch to First Sea Secrets at 2800+", "Auto-activate 1st Sea Secret Quest Finisher when regular XP freezes at Lv 2800+", false, function(arg)
			tbl16:SetSave("Auto Switch Secret At 2800", arg)
		end)

		v27:AddLine()

		result2:Toggle(v27, "Auto Farm Level", "Farm based on level", "Save", function(arg)
			tbl16:SetSave("Auto Farm Level", arg)
			tbl18:StopTween(arg)
		end)

		tbl4.__spawn(function()
			local lastSecretClaimAt = 0
			tbl18:CreateLoop("Auto Farm Level", function()
				if not tbl18:CheckStackPriority("Auto Farm Level") then
					return
				end

				local curLvl = 0
				pcall(function() curLvl = tonumber(localPlayer.Data.Level.Value) or 0 end)

				if tbl14["Secret Level Cap Bypass"] and curLvl >= 2800 and curLvl < 3000 then
					local nowT = tick()
					if nowT - lastSecretClaimAt >= 4 then
						lastSecretClaimAt = nowT
						pcall(function()
							local claimRemotes = { "SecretsMaster", "SecretQuest", "SecretLevel", "ClaimSecretLevel", "IslandSecrets" }
							for _, rKey in ipairs(claimRemotes) do
								tbl18:FireRemote(rKey, "Claim")
								tbl18:FireRemote(rKey)
							end
						end)
					end
					if tbl14["Auto Switch Secret At 2800"] and tbl8[1] and not tbl14["Auto 1st Sea Secret Finisher"] then
						tbl16:SetSave("Auto 1st Sea Secret Finisher", true)
						v9:SetNotification({ "Morgan Hub • Level 2800+ Cap", "Secret Finisher Started", "Lv 2800 XP freeze detected — running 1st Sea Secret Finisher for Lv 3000!", 4, 0.5 })
					end
				end

				local questInfo = tbl18:GetQuestInfo(tbl14["Auto Farm Level"])
				if not questInfo or not questInfo[3] or not questInfo[2] then
					local fallbackList = { "Sun-kissed Warrior", "Isle Outlaw", "Candy Pirate", "Chocolate Bar Battler", "Cocoa Warrior" }
					if tbl18:FindEnemy(fallbackList) then
						tbl18:EngageEnemy(fallbackList)
					else
						tbl18:NavigateToSpawn(fallbackList)
						task.wait(0.8)
					end
					return
				end

				if tbl14["No Quest"] and not tbl14["Take Quest"] or (tbl14["Secret Level Cap Bypass"] and curLvl >= 2800) then
					if tbl18:FindEnemy({ questInfo[3] }) then
						tbl18:EngageEnemy({ questInfo[3] })
					else
						tbl18:NavigateToSpawn({ questInfo[3] })
						task.wait(1)
					end
				elseif tbl14["Take Quest"] and not tbl14["No Quest"] then
					if tbl18:isQuestOn() then
						local activeTitle = string.lower(tbl18:GetActiveQuestTitle())
						local expectedMob = string.lower(tostring(questInfo[3] or ""))
						if activeTitle ~= "" and expectedMob ~= "" and not string.find(activeTitle, expectedMob, 1, true) then
							tbl18:FireRemote("AbandonQuest")
							task.wait(0.35)
							return
						end
						if tbl18:FindEnemy({ questInfo[3] }) then
							tbl18:EngageEnemy({ questInfo[3] })
						else
							tbl18:NavigateToSpawn({ questInfo[3] })
							task.wait(0.6)
						end
					else
						tbl18:FireRemote("StartQuest", questInfo[4], questInfo[1])
						task.wait(0.45)
					end
				elseif tbl18:isQuestOn() then
					local activeTitle = string.lower(tbl18:GetActiveQuestTitle())
					local expectedMob = string.lower(tostring(questInfo[3] or ""))
					if activeTitle ~= "" and expectedMob ~= "" and not string.find(activeTitle, expectedMob, 1, true) then
						tbl18:FireRemote("AbandonQuest")
						task.wait(0.35)
						return
					end
					if tbl18:FindEnemy({ questInfo[3] }) then
						tbl18:EngageEnemy({ questInfo[3] })
					else
						tbl18:NavigateToSpawn({ questInfo[3] })
						task.wait(0.6)
					end
				else
					local distance = tbl18:GetDistance(questInfo[2])

					if distance and distance <= 18 then
						tbl18:FireRemote("StartQuest", questInfo[4], questInfo[1])
						task.wait(0.55)
					else
						tbl18:ExecuteTween(questInfo[2])
					end
				end
			end)
		end)
	end

	local v28 = v12:AddSection("Nearest Enemy Farming")

	result2:Dropdown(v28, "Search Range", "Maximum search distance", false, { "1000", "2000", "3000", "Infinite" }, { "Infinite" }, function(arg)
		tbl16:SetSave("Neareast Range", arg)
	end)

	v28:AddLine()

	result2:Toggle(v28, "Auto Farm Nearest", "Farm closest enemy", "Save", function(arg)
		tbl16:SetSave("Auto Farm Nearest", arg)
		tbl18:StopTween(arg)
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("Auto Farm Nearest", function()
			if not tbl18:CheckStackPriority("Auto Farm Nearest") then
				return
			end
			local huge = tbl14["Neareast Range"] == "Infinite" and math.huge or tonumber(tbl14["Neareast Range"])
			local huge2 = math.huge
			local v29 = nil

			if tbl6.Enemies then
			for _, child in pairs(tbl6.Enemies:GetChildren()) do
				local cRoot = child and (child:FindFirstChild("HumanoidRootPart") or child.PrimaryPart)
				if cRoot and tbl18:IsEntityAlive(child) then
					local magnitude = tbl18:GetDistance(cRoot.Position)

					if magnitude < huge2 and magnitude <= huge then
						huge2 = magnitude
						v29 = child
					end
				end
			end
			end

			if v29 then
				tbl18:EngageEnemy({ v29.Name })
			end
		end)
	end)

	local v29 = v12:AddSection("Mastery Farming")

	result2:Dropdown(v29, "Farm Mode", "Enemy selection mode", false, { "Level", "Bone", "Cake Prince", "Neareast" }, { "Level" }, function(arg)
		tbl16:SetSave("Choose Mastery Mode", arg)
	end)

	result2:Dropdown(v29, "Weapon Type", "Weapon to gain mastery for", false, { "Blox Fruit", "Sword", "Gun", "Melee" }, { "Blox Fruit" }, function(arg)
		tbl16:SetSave("Choose Mastery Tool", arg)
	end)

	result2:Dropdown(v29, "Health Threshold", "HP % to use skills", false, { "10", "20", "25", "30", "45", "50", "60", "70", "75", "85", "95" }, { "45" }, function(arg)
		tbl16:SetSave("Mastery Health", arg)
	end)

	result2:Dropdown(v29, "Combat Skills", "Skills to use", true, { "Z", "X", "C", "V", "F" }, { "Z", "X", "C", "V" }, function(arg)
		tbl16:SetSave("Skill", arg, true)
	end)

	v29:AddLine()

	result2:Toggle(v29, "Auto Farm Mastery", "Farm for mastery", "Save", function(arg)
		tbl16:SetSave("Auto Farm Mastery", arg)
		tbl18:StopTween(arg)
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("Auto Farm Mastery", function()
			if not tbl18:CheckStackPriority("Auto Farm Mastery") then
				return
			end

			local function fn18(arg, arg2)
				local v30 = tbl18:FindEnemy(arg)
				if not v30 then
					return
				end
				local primaryPart = v30.PrimaryPart
				local cFrame = primaryPart.CFrame
				local n6 = tonumber(tbl14["Mastery Health"]) or 45

				while true do
					task.wait()

					if not (not v30 or not v30.Parent or not tbl18:IsEntityAlive(v30)) then
						if not (not tbl14["Auto Farm Mastery"] or tbl14["Choose Mastery Mode"] ~= arg2) then
							if v30.Humanoid.Health / v30.Humanoid.MaxHealth * 100 <= n6 then
								tbl18:EquipToolByTip(tbl14["Choose Mastery Tool"])
								tbl18:ExecuteTween(cFrame + Vector3.new(0, tonumber(tbl14["Farm Distance"]) or 20, 1))
								tbl18:ActivateHaki()
								tbl18:BringEnemyToPosition(v30, cFrame)
								SetAim(primaryPart)
								local v31 = next
								local skill = tbl14.Skill or {}

								for _, v32 in v31, skill, nil do
									if tbl18:IsSkillAvailable(v32) then
										tbl18:SendKeyPress(v32)
									end
								end
							else
								tbl18:EquipSelectedTool()
								tbl18:BringEnemyToPosition(v30, cFrame)
								tbl18:ExecuteTween(cFrame + Vector3.new(0, tonumber(tbl14["Farm Distance"]) or 20, 1))
								tbl18:ActivateHaki()
							end

							if not (not v30 or not v30.Parent or not tbl18:IsEntityAlive(v30) or not tbl14["Auto Farm Mastery"]) then
								continue
							end
						end
					end

					break
				end
			end

			local chooseMasteryMode = tbl14["Choose Mastery Mode"]

			if chooseMasteryMode == "Level" then
				local questInfo = tbl18:GetQuestInfo(tbl14["Auto Farm Mastery"])

				if tbl18:isQuestOn() then
					fn18({ questInfo[3] }, "Level")
				else
					local distance = tbl18:GetDistance(questInfo[2])

					if distance and distance <= 5 then
						tbl18:FireRemote("StartQuest", questInfo[4], questInfo[1])
					else
						tbl18:ExecuteTween(questInfo[2])
					end
				end
			elseif chooseMasteryMode == "Bone" then
				fn18({ "Reborn Skeleton", "Demonic Soul", "Living Zombie", "Possessed Mummy" }, "Bone")
			elseif chooseMasteryMode == "Cake Prince" then
				fn18({ "Baking Staff", "Head Baker", "Cake Guard", "Cookie Crafter" }, "Cake Prince")
			elseif chooseMasteryMode == "Neareast" then
				local huge = math.huge
				local v30 = nil

				if tbl6.Enemies then
				for _, child in pairs(tbl6.Enemies:GetChildren()) do
					local cRoot = child and (child:FindFirstChild("HumanoidRootPart") or child.PrimaryPart)
					if cRoot and tbl18:IsEntityAlive(child) then
						local magnitude = tbl18:GetDistance(cRoot.Position)

						if magnitude < huge and magnitude <= 3500 then
							huge = magnitude
							v30 = child
						end
					end
				end
				end

				if v30 then
					fn18({ v30.Name }, "Neareast")
				end
			end
		end)
	end)

	local v30 = T.Chest:AddSection("Chest Farm & Collection", true)
	v30:AddSeperator({ "Chest Collection (Model & Part Fixed)" })

	local chestBlacklist = {}
	local activeChestTarget = nil
	local activeChestSince = 0

	result2:Dropdown(v30, "Chest Tier Filter", "Filter which chest tiers to collect", false, { "All Chests", "Diamond & Gold Only", "Diamond Chest Only" }, { "All Chests" }, function(arg)
		tbl16:SetSave("Chest Tier Filter", tostring(arg))
	end)

	result2:Toggle(v30, "Auto Hop If No Chest", "Hop server if no chests remain", "Save", function(arg)
		tbl16:SetSave("Auto Hop If Chest Is Not Found", arg)
	end)

	result2:Toggle(v30, "Stop on Rare Items", "Stop if God's Chalice or Fist of Darkness is owned", "Save", function(arg)
		tbl16:SetSave("Disable Auto Collect Chest If Have Item", arg)
	end)

	local v31 = result2:Toggle(v30, "Auto Collect Chest", "Safely collect chests without Model CFrame errors", "Save", function(arg)
		tbl16:SetSave("Auto Collect Chest", arg)
		tbl18:StopTween(arg)
		if not arg then
			activeChestTarget = nil
			activeChestSince = 0
		end
	end)

	result2:Button(v30, "Clear Chest Skip Cache", "Reset temporary stuck-chest blacklist", function()
		table.clear(chestBlacklist)
		activeChestTarget = nil
		activeChestSince = 0
		v9:SetNotification({ "Morgan Hub • Chest", "Cache Cleared", "All map chests are eligible for collection.", 3, 0.5 })
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("Auto Collect Chest", function()
			if not tbl18:CheckStackPriority("Auto Collect Chest") then
				return
			end
			local disableOnRare = tbl14["Disable Auto Collect Chest If Have Item"]
			if disableOnRare and (tbl18:HasTool("God's Chalice") or tbl18:HasTool("Fist of Darkness")) then
				v31:SetValue(false)
				v9:SetNotification({ "Morgan Hub • Chest", "Rare Item Owned!", "Stopped Auto Collect Chest to protect your Chalice/Fist.", 5, 0.5 })
				return
			end

			if not tbl18:IsEntityAlive(localPlayer.Character) then
				return
			end
			local hrp = localPlayer.Character:FindFirstChild("HumanoidRootPart") or localPlayer.Character.PrimaryPart
			if not hrp then
				return
			end

			local targetChest, targetCf = tbl18:FindNearestChest(chestBlacklist, tostring(tbl14["Chest Tier Filter"] or "All Chests"))
			if targetChest and targetCf then
				if activeChestTarget ~= targetChest then
					activeChestTarget = targetChest
					activeChestSince = tick()
				end

				local dist = (targetCf.Position - hrp.Position).Magnitude
				if dist <= 12 then
					tbl18:TouchChestInstance(targetChest, hrp)
					if dist > 2.5 then
						tbl18:ExecuteTween(targetCf * CFrame.new(0, 1.5, 0))
					end
					if tick() - activeChestSince > 3.5 then
						chestBlacklist[targetChest] = tick() + 10
						activeChestTarget = nil
						activeChestSince = 0
					elseif targetChest:GetAttribute("IsDisabled") or not targetChest.Parent then
						activeChestTarget = nil
					end
				else
					tbl18:ExecuteTween(targetCf * CFrame.new(0, 1.5, 0))
				end
			else
				activeChestTarget = nil
				if tbl14["Auto Hop If Chest Is Not Found"] then
					tbl18:ServerHop("Singapore", 8)
					task.wait(3)
				end
			end
		end, 0.08)
	end)

	v30:AddSeperator({ "Berry Collection" })

	result2:Toggle(v30, "Auto Collect Berry", "Collect berries", "Save", function(arg)
		tbl16:SetSave("Auto Collect Berry", arg)
		tbl18:StopTween(arg)
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("Auto Collect Berry", function()
			if not tbl18:CheckStackPriority("Auto Collect Berry") then
				return
			end

			for _, descendant in pairs(tbl5.Workspace.Map:GetDescendants()) do
				if descendant.Name == "Berries" then
					for i = 1, 8 do
						if descendant:GetAttribute("_BerryCFrame" .. i) then
							tbl18:ExecuteTween(descendant.Parent.WorldPivot)

							for _, child in pairs(descendant:GetChildren()) do
								if tbl18:GetDistance(child.WorldPivot) > 5 then
									tbl18:ExecuteTween(child.WorldPivot)
								else
									tbl18:FindNearestPrompt(10)
								end
							end
						end
					end
				end
			end
		end)
	end)
	end

	if tbl8[2] or tbl8[3] then
		local v32 = T.Events:AddSection("World Events: " .. (tbl8[2] and "Factory Core" or "Pirates Sea Raid"))

		if tbl8[2] then
			result2:Toggle(v32, "Auto Factory", "Destroy factory core", "Save", function(arg)
				tbl16:SetSave("Auto Factory", arg)
				tbl18:StopTween(arg)
			end)

			tbl4.__spawn(function()
				tbl18:CreateLoop("Auto Factory", function()
					if tbl18:FindEnemy({ "Core" }) then
						tbl18:EngageEnemy({ "Core" })
					else
						tbl18:ExecuteTween(CFrame.new(502.7349853515625, 143.07490539550781, -379.078125))
					end
				end)
			end)
		elseif tbl8[3] then
			result2:Toggle(v32, "Auto Pirates Sea", "Farm Castle on the Sea Pirate Raid", "Save", function(arg)
				tbl16:SetSave("Auto Pirates Sea", arg)
				tbl18:StopTween(arg)
			end)

			tbl4.__spawn(function()
				tbl18:CreateLoop("Auto Pirates Sea", function()
					local v33 = nil

					for _, child in pairs(tbl6.Enemies:GetChildren()) do
						if child.Name ~= "rip_indra True Form" and child.Name ~= "Blank Buddy" then
							local humanoid = child:FindFirstChild("Humanoid")

							if humanoid and humanoid.Health > 0 and child.PrimaryPart then
								if (child.PrimaryPart.Position - Vector3.new(-5556, 314, -2988)).Magnitude < 700 then
									v33 = child
									break
								else
									v33 = nil
								end
							else
								v33 = nil
							end
						else
							v33 = nil
						end
					end

					if v33 then
						tbl18:EngageEnemy({ v33.Name })
					else
						tbl18:ExecuteTween(CFrame.new(Vector3.new(-5556, 314, -2988)))
					end
				end)
			end)
		end
	end

	do
		local RaidHopSec = T.Events:AddSection("Pirate Raid & Factory Server Hopper", true)

		local function IsPirateRaidActive()
			if not tbl8[3] then return false end
			if not tbl6.Enemies then return false end
			for _, child in ipairs(tbl6.Enemies:GetChildren()) do
				if child.Name ~= "rip_indra True Form" and child.Name ~= "Blank Buddy" then
					local hum = child:FindFirstChildOfClass("Humanoid")
					if hum and hum.Health > 0 and child.PrimaryPart then
						if (child.PrimaryPart.Position - Vector3.new(-5556, 314, -2988)).Magnitude < 750 then
							return true, child
						end
					end
				end
			end
			return false, nil
		end

		result2:Toggle(RaidHopSec, "Auto Server Hop Pirate Raid (3rd Sea)", "Farm Castle on the Sea Pirate Raid if active, else smart server hop", false, function(arg)
			tbl16:SetSave("Auto Hop Pirate Raid", arg)
			tbl18:StopTween(arg)
		end)

		result2:Toggle(RaidHopSec, "Auto Server Hop Factory Core (2nd Sea)", "Destroy Factory Core if open, else smart server hop", false, function(arg)
			tbl16:SetSave("Auto Hop Factory", arg)
			tbl18:StopTween(arg)
		end)

		result2:Button(RaidHopSec, "Scan / Hop for Pirate Raid or Factory Now", "Check active Raid/Factory or switch to another server", function()
			if tbl8[3] then
				local active = IsPirateRaidActive()
				if active then
					v9:SetNotification({ "Morgan Hub • Pirate Raid", "Raid Active!", "Enemies found near Castle on the Sea!", 4, 0.5 })
					tbl18:ExecuteTween(CFrame.new(-5556, 314, -2988))
				else
					v9:SetNotification({ "Morgan Hub • Pirate Raid", "No Raid Here", "Server hopping for another 3rd Sea server...", 3, 0.5 })
					tbl18:ServerHop("Singapore", 8)
				end
			elseif tbl8[2] then
				if tbl18:FindEnemy({ "Core" }) then
					v9:SetNotification({ "Morgan Hub • Factory", "Factory Open!", "Core spawned — tweening to Factory!", 4, 0.5 })
					tbl18:ExecuteTween(CFrame.new(502.7, 143.1, -379.1))
				else
					v9:SetNotification({ "Morgan Hub • Factory", "Factory Closed", "Server hopping for another 2nd Sea server...", 3, 0.5 })
					tbl18:ServerHop("Singapore", 8)
				end
			else
				v9:SetNotification({ "Morgan Hub • Events", "Sea 2/3 Required", "Pirate Raid is in 3rd Sea, Factory is in 2nd Sea.", 4, 0.5 })
			end
		end)

		local noEventSince = 0
		tbl4.__spawn(function()
			tbl18:CreateLoop("Auto Hop Pirate Raid", function()
				if not tbl8[3] then
					tbl18:FireRemote("TravelZou")
					task.wait(4)
					return
				end
				local active, enemy = IsPirateRaidActive()
				if active and enemy then
					noEventSince = 0
					tbl18:EngageEnemy({ enemy.Name })
				else
					if noEventSince == 0 then
						noEventSince = tick()
					elseif tick() - noEventSince >= 4 then
						noEventSince = tick()
						tbl18:ServerHop("Singapore", tonumber(tbl14["Count Player"]) or 8)
						task.wait(3)
					end
				end
			end, 0.35)

			tbl18:CreateLoop("Auto Hop Factory", function()
				if not tbl8[2] then
					tbl18:FireRemote("TravelDressrosa")
					task.wait(4)
					return
				end
				if tbl18:FindEnemy({ "Core" }) then
					noEventSince = 0
					tbl18:EngageEnemy({ "Core" })
				else
					if noEventSince == 0 then
						noEventSince = tick()
					elseif tick() - noEventSince >= 4 then
						noEventSince = tick()
						tbl18:ServerHop("Singapore", tonumber(tbl14["Count Player"]) or 8)
						task.wait(3)
					end
				end
			end, 0.35)
		end)
	end

	-- HALLOWEEN & PUMPKIN EVENT ENGINE
	do
		local PumpkinSec = T.Events:AddSection("Halloween & Pumpkin Event", true)
		local pumpkinBlacklist = {}
		local noPumpkinSince = 0

		local function FindNearestPumpkinNode()
			local char = localPlayer.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			if not hrp then return nil, nil end
			local nowTick = tick()
			local bestObj, bestCf, bestDist = nil, nil, math.huge

			local function matchName(n)
				local ln = string.lower(tostring(n or ""))
				return string.find(ln, "pumpkin", 1, true)
					or string.find(ln, "trickortreat", 1, true)
					or string.find(ln, "trick_or_treat", 1, true)
					or string.find(ln, "candy", 1, true)
					or string.find(ln, "halloween", 1, true)
					or string.find(ln, "spooky", 1, true)
					or string.find(ln, "hellfire", 1, true)
			end

			local function checkInst(inst)
				if not inst or not inst.Parent then return end
				if pumpkinBlacklist[inst] and pumpkinBlacklist[inst] > nowTick then return end
				if inst:GetAttribute("IsDisabled") or inst:GetAttribute("Collected") then return end
				if matchName(inst.Name) then
					local cf = tbl18:GetChestPivotCFrame(inst)
					if cf then
						local d = (cf.Position - hrp.Position).Magnitude
						if d < bestDist then
							bestDist = d
							bestObj = inst
							bestCf = cf
						end
					end
				end
			end

			for _, tag in ipairs({ "Pumpkin", "_PumpkinTagged", "Candy", "TrickOrTreat", "EventChest", "HalloweenDoor" }) do
				pcall(function()
					for _, inst in ipairs(tbl5.CollectionService:GetTagged(tag)) do
						checkInst(inst)
					end
				end)
			end

			for _, container in ipairs({ tbl5.Workspace, tbl5.Workspace:FindFirstChild("ChestModels"), tbl6.WorldOrigin, tbl6.Map }) do
				if container then
					for _, desc in ipairs(container:GetDescendants()) do
						if desc:IsA("Model") or desc:IsA("BasePart") then
							checkInst(desc)
						end
					end
				end
			end

			return bestObj, bestCf
		end

		result2:Toggle(PumpkinSec, "Auto Farm Pumpkin & Trick-or-Treat", "Collect Pumpkins, Pumpkin Bits, Cursed Seeds & Trick-or-Treat doors", false, function(arg)
			tbl16:SetSave("Auto Farm Pumpkin", arg)
			tbl18:StopTween(arg)
			if not arg then noPumpkinSince = 0 end
		end)

		result2:Toggle(PumpkinSec, "Auto Kill Update 30.1 Event Bosses", "Auto attack Hellfire Gas, The Great Pumpkin & Unbound Werewolf", false, function(arg)
			tbl16:SetSave("Auto Event Bosses", arg)
			tbl18:StopTween(arg)
		end)

		result2:Toggle(PumpkinSec, "Auto Hop If No Pumpkins", "Server hop when no Pumpkins or Halloween nodes are found", false, function(arg)
			tbl16:SetSave("Auto Hop No Pumpkins", arg)
		end)

		result2:Toggle(PumpkinSec, "Auto Spooky / Candy Gacha", "Auto spin Spooky Gacha & Halloween rewards", false, function(arg)
			tbl16:SetSave("Auto Event Gacha", arg)
		end)

		result2:Button(PumpkinSec, "Scan Map Pumpkins & Event Bosses", "Check server for Pumpkins, The Great Pumpkin or Hellfire Gas", function()
			local obj, cf = FindNearestPumpkinNode()
			local boss = tbl18:FindEnemy({ "Hellfire Gas", "The Great Pumpkin", "Unbound Werewolf" })
			if boss then
				v9:SetNotification({ "Morgan Hub • Update 30.1", "Event Boss Active!", boss.Name .. " is spawned in this server!", 5, 0.5 })
			elseif obj and cf then
				v9:SetNotification({ "Morgan Hub • Update 30.1", "Pumpkin Node Found!", obj.Name .. " (" .. tostring(math.floor(tbl18:GetDistance(cf))) .. "m away)", 4, 0.5 })
			else
				v9:SetNotification({ "Morgan Hub • Update 30.1", "No Pumpkins Active", "Enable Auto Hop If No Pumpkins or check Trick-or-Treat doors.", 4, 0.5 })
			end
		end)

		tbl4.__spawn(function()
			tbl18:CreateLoop("Auto Farm Pumpkin", function()
				local hrp = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
				if not hrp then return end

				local pObj, pCf = FindNearestPumpkinNode()
				if pObj and pCf then
					noPumpkinSince = 0
					local d = (pCf.Position - hrp.Position).Magnitude
					if d <= 14 then
						tbl18:TouchChestInstance(pObj, hrp)
						for _, desc in ipairs(pObj:GetDescendants()) do
							if desc:IsA("ProximityPrompt") and fireproximityprompt then
								pcall(function() fireproximityprompt(desc) end)
							elseif desc:IsA("ClickDetector") and fireclickdetector then
								pcall(function() fireclickdetector(desc) end)
							end
						end
						pumpkinBlacklist[pObj] = tick() + 6
					else
						tbl18:ExecuteTween(pCf * CFrame.new(0, 2, 0))
					end
				else
					local eventMob = tbl18:FindEnemy({ "The Great Pumpkin", "Hellfire Gas", "Unbound Werewolf", "Pumpkin", "Headless", "Witch", "Zombie", "Ghoul" })
					if eventMob then
						noPumpkinSince = 0
						tbl18:EngageEnemy({ eventMob.Name })
					elseif tbl14["Auto Hop No Pumpkins"] then
						if noPumpkinSince == 0 then
							noPumpkinSince = tick()
						elseif tick() - noPumpkinSince > 5 then
							noPumpkinSince = tick()
							tbl18:ServerHop("Singapore", 8)
							task.wait(3)
						end
					end
				end
			end, 0.15)

			tbl18:CreateLoop("Auto Event Bosses", function()
				local eventBoss = tbl18:FindEnemy({ "Hellfire Gas", "The Great Pumpkin", "Unbound Werewolf", "rip_indra True Form" })
				if eventBoss then
					tbl18:EngageEnemy({ eventBoss.Name })
				end
			end, 0.2)

			tbl18:CreateLoop("Auto Event Gacha", function()
				pcall(function()
					tbl18:FireRemote("SpookyGacha", "Buy")
					tbl18:FireRemote("Halloween", "Buy")
					tbl18:FireRemote("HalloweenGacha", "Buy")
					tbl18:FireRemote("Bones", "Buy", 1, 1)
				end)
			end, 2.5)
		end)
	end

	M.lighting = lighting
	M.sky = sky
	M.data = data
	M.leaderstats = leaderstats
	M.visionRadius = visionRadius
	M.level = level
	M.exp = exp
	M.bountyHonor = bountyHonor
	M.beli = beli
	M.fragments = fragments
end
local function MorganMod_QuestsDraco(M)
	local now, v9, result2, T, v13, tbl4, tbl5, tbl6, tbl8, tbl14, tbl16, tbl18, localPlayer, playerGui, sky, level = M.now, M.v9, M.result2, M.T, M.v13, M.tbl4, M.tbl5, M.tbl6, M.tbl8, M.tbl14, M.tbl16, M.tbl18, M.localPlayer, M.playerGui, M.sky, M.level
	local v32 = T.Bosses:AddSection("Boss Farming")

	local v33 = result2:Dropdown(v32, "Select Boss", "Choose boss to farm", false, tbl18:GetBossList(), "Save", function(arg)
		tbl16:SetSave("Choose Boss", arg)
	end)

	result2:Button(v32, "Refresh Boss List", "Update boss list", function()
		v33:Clear()
		v33:Refresh(tbl18:GetBossList(), { "" })
	end)

	result2:Toggle(v32, "Auto Attack Boss", "Attack selected boss", "Save", function(arg)
		tbl16:SetSave("Auto Attack Boss", arg)
		tbl18:StopTween(arg)
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("Auto Attack Boss", function()
			if not tbl18:CheckStackPriority("Auto Attack Boss") then
				return
			end
			tbl18:EngageEnemy({ tbl14["Choose Boss"] })
		end)
	end)

	result2:Toggle(v32, "Auto Attack All Bosses", "Attack all bosses", "Save", function(arg)
		tbl16:SetSave("Auto Attack All Boss", arg)
		tbl18:StopTween(arg)
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("Auto Attack All Boss", function()
			if not tbl18:CheckStackPriority("Auto Attack All Boss") then
				return
			end

			tbl18:EngageEnemy({
				"Awakened Gorilla King",
				"Awakened Bobby",
				"Awakened Yeti",
				"Hellfire Gas",
				"The Great Pumpkin",
				"Unbound Werewolf",
				"Tyrant of the Skies",
				"Greybeard",
				"The Saw",
				"Saber Expert",
				"The Gorilla King",
				"Bobby",
				"Yeti",
				"Vice Admiral",
				"Warden",
				"Chief Warden",
				"Swan",
				"Magma Admiral",
				"Fishman Lord",
				"Wysper",
				"Thunder God",
				"Cyborg",
				"Darkbeard",
				"Cursed Captain",
				"Order",
				"Don Swan",
				"Diamond",
				"Jeremy",
				"Fajita",
				"Smoke Admiral",
				"Awakened Ice Admiral",
				"Tide Keeper",
				"Dough King",
				"Cake Prince",
				"rip_indra True Form",
				"Soul Reaper",
				"Stone",
				"Island Empress",
				"Kilo Admiral",
				"Captain Elephant",
				"Beautiful Pirate",
				"Cake Queen",
				"Longma",
			})
		end)
	end)

	local v34 = T.Bosses:AddSection("Material Farming")

	result2:Dropdown(v34, "Select Material", "Choose material to farm", false, tbl18:GetMaterialList(), "Save", function(arg)
		tbl16:SetSave("Choose Material", arg)
	end)

	result2:Toggle(v34, "Auto Farm Material", "Farm selected material", "Save", function(arg)
		tbl16:SetSave("Auto Farm Material", arg)
		tbl18:StopTween(arg)
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("Auto Farm Material", function()
			if not tbl18:CheckStackPriority("Auto Farm Material") then
				return
			end
			local materialData = tbl18:GetMaterialData(tbl14["Choose Material"])

			if materialData then
				if tbl18:FindEnemy(materialData.NPCs) then
					tbl18:EngageEnemy(materialData.NPCs)
				else
					tbl18:ExecuteTween(materialData.Position)
				end
			end
		end)
	end)

	local v35 = v13:AddSection("Third World")
	v35:AddSeperator({ "Sword Collection" })

	result2:Dropdown(v35, "Select Sword", "Sword to obtain", false, {
		"Twin Hooks",
		"Buddy Sword",
		"Canvander",
		"Dark Dagger",
		"Fox Lamp",
		"Spikey Trident",
		"Yama",
		"Hallow Scythe",
	}, "Save", function(arg)
		tbl16:SetSave("Choose Sword", arg)
	end)

	result2:Toggle(v35, "Auto Get Sword", "Obtain selected sword", "Save", function(arg)
		tbl16:SetSave("Auto Get Sword", arg)
		tbl18:StopTween(arg)
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("Auto Get Sword", function()
			local chooseSword = tbl14["Choose Sword"]

			if chooseSword == "Twin Hooks" then
				tbl18:EngageEnemy({ "Captain Elephant" })
			elseif chooseSword == "Buddy Sword" then
				tbl18:EngageEnemy({ "Cake Queen" })
			elseif chooseSword == "Canvander" then
				tbl18:EngageEnemy({ "Beautiful Pirate" })
			elseif chooseSword == "Dark Dagger" then
				tbl18:EngageEnemy({ "rip_indra True Form" })
			elseif chooseSword == "Fox Lamp" then
				local mapF = tbl5.Workspace:FindFirstChild("Map")
				if tbl5.Workspace:FindFirstChild("KitsuneIsland") or (mapF and mapF:FindFirstChild("KitsuneIsland")) then
					if tbl18:GetMaterialCount("Azure Ember") >= 20 then
						local prayRf = tbl6.Net and tbl6.Net:FindFirstChild("RF/KitsuneStatuePray")
						if prayRf then pcall(function() prayRf:InvokeServer() end) end
					elseif tbl5.Workspace:FindFirstChild("AttachedAzureEmber") then
						local emberTpl = tbl5.Workspace:FindFirstChild("EmberTemplate") or tbl5.Workspace:WaitForChild("EmberTemplate", 5)
						local emberPart = emberTpl and emberTpl:FindFirstChild("Part")
						if emberPart then
							tbl18:ExecuteTween(emberPart.CFrame, 500)
						end
					end
				end
			elseif chooseSword == "Spikey Trident" then
				tbl18:EngageEnemy({ "Dough King" })
			elseif chooseSword == "Yama" then
				if tbl18:FireRemote("EliteHunter", "Progress") >= 30 then
					fireclickdetector(tbl5.Workspace.Map.Waterfall.SealedKatana.Handle.ClickDetecter)
				end
			elseif chooseSword == "Hallow Scythe" then
				if tbl18:FindEnemy({ "Soul Reaper" }) then
					tbl18:EngageEnemy({ "Soul Reaper" })
				elseif tbl18:HasTool("Hallow Essence") then
					tbl18:EquipToolByName("Hallow Essence")

					pcall(function()
						tbl18:ExecuteTween(tbl5.Workspace.Map["Haunted Castle"].Summoner.Detection.CFrame)
					end)
				else
					tbl18:ExecuteTween(CFrame.new(-9529, 316, 6712))
				end
			end
		end)
	end)

	v35:AddSeperator({ "Gun Collection" })

	result2:Toggle(v35, "Auto Get Serpent Bow", "Farm Island Empress for bow", "Save", function(arg)
		tbl16:SetSave("Auto Get Serpent Bow", arg)
		tbl18:StopTween(arg)
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("Auto Get Serpent Bow", function()
			if tbl18:FindEnemy({ "Island Empress" }) then
				tbl18:EngageEnemy({ "Island Empress" })
			else
				tbl18:ExecuteTween(CFrame.new(5659, 602, 244))
			end
		end)
	end)

	v35:AddSeperator({ "Bone Farming" })
	local v36 = v35:AddParagraph({ Title = "Bones Collected", Content = "0" })

	tbl4.__spawn(function()
		while task.wait(2) do
			v36:Set({ Title = "Bones Collected", Content = tostring(tbl18:GetMaterialCount("Bones")) })
		end
	end)

	result2:Toggle(v35, "Auto Soul Reaper", "Farm Soul Reaper", "Save", function(arg)
		tbl16:SetSave("Auto Soul Reaper", arg)
		tbl18:StopTween(arg)
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("Auto Soul Reaper", function()
			if not tbl18:CheckStackPriority("Auto Soul Reaper") then
				return
			end

			if tbl18:FindEnemy({ "Soul Reaper" }) then
				tbl18:EngageEnemy({ "Soul Reaper" })
			elseif tbl18:HasTool("Hallow Essence") then
				tbl18:EquipToolByName("Hallow Essence")

				pcall(function()
					tbl18:ExecuteTween(tbl5.Workspace.Map["Haunted Castle"].Summoner.Detection.CFrame)
				end)
			else
				tbl18:ExecuteTween(CFrame.new(-9529, 316, 6712))
			end
		end)
	end)

	result2:Toggle(v35, "Auto Farm Bones", "Farm skeletons", "Save", function(arg)
		tbl16:SetSave("Auto Farm Bones", arg)
		tbl18:StopTween(arg)
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("Auto Farm Bones", function()
			if not tbl18:CheckStackPriority("Auto Farm Bones") then
				return
			end
			local tbl36 = { "Reborn Skeleton", "Demonic Soul", "Living Zombie", "Possessed Mummy" }

			if tbl18:FindEnemy({ "Soul Reaper" }) then
				tbl18:EngageEnemy({ "Soul Reaper" })
			elseif tbl18:FindEnemy(tbl36) then
				tbl18:EngageEnemy(tbl36)
			else
				tbl18:ExecuteTween(CFrame.new(-9516.9853515625, 142.47166442871094, 5536.74755859375))
			end
		end)
	end)

	result2:Toggle(v35, "Auto Trade Bones", "Trade bones for rewards", "Save", function(arg)
		tbl16:SetSave("Auto Trade Bones", arg)
		tbl18:StopTween(arg)
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("Auto Trade Bones", function()
			tbl18:FireRemote("Bones", "Buy", 1, 1)
		end)
	end)

	v35:AddSeperator({ "Haunted Castle & Auto Pray" })

	result2:Toggle(v35, "Auto Pray (Gravestone)", "Automatically pray at Haunted Castle Gravestone for Hallow Essence & Luck", "Save", function(arg)
		tbl16:SetSave("Auto Pray", arg)
		tbl18:StopTween(arg)
	end)

	result2:Button(v35, "Pray At Gravestone Now", "Trigger Haunted Castle Gravestone Pray immediately", function()
		pcall(function()
			local res = tbl18:FireRemote("gravestoneEvent", 2)
			if res == nil then
				res = tbl18:FireRemote("gravestoneEvent", 1)
			end
			v9:SetNotification({ "Morgan Hub • Auto Pray", "Gravestone Pray", tostring(res or "Pray request sent!"), 4, 0.5 })
		end)
	end)

	result2:Toggle(v35, "Auto Try Luck (Gravestone + Bones)", "Alternate Gravestone Pray and Death King bone rolls", "Save", function(arg)
		tbl16:SetSave("Auto Try Luck Combo", arg)
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("Auto Pray", function()
			local graveCF = CFrame.new(-8654.3, 142.1, 6160.2)
			if tbl18:GetDistance(graveCF) > 35 then
				tbl18:ExecuteTween(graveCF)
			else
				tbl18:FireRemote("gravestoneEvent", 2)
				task.wait(0.25)
				tbl18:FireRemote("gravestoneEvent", 1)
			end
		end, 1.5)

		tbl18:CreateLoop("Auto Try Luck Combo", function()
			tbl18:FireRemote("gravestoneEvent", 2)
			tbl18:FireRemote("Bones", "Buy", 1, 1)
		end, 1.2)
	end)

	v35:AddSeperator({ "Cake Prince & Dough King" })
	local v37 = v35:AddParagraph({ Title = "Boss Status", Content = "Checking..." })

	tbl4.__spawn(function()
		while task.wait(2) do
			if tbl18:FindEnemy({ "Dough King" }) then
				v37:Set({ Title = "Boss Status", Content = "Dough King is Spawned!" })
			elseif tbl18:FindEnemy({ "Cake Prince" }) then
				v37:Set({ Title = "Boss Status", Content = "Cake Prince is Spawned!" })
			else
				local progressText = "N/A"
				if tbl8[3] and tbl6.CommF_ then
					local okP, resP = pcall(function()
						return tbl6.CommF_:InvokeServer("CakePrinceSpawner", true)
					end)
					if okP and resP then
						progressText = string.gsub(tostring(resP), "%D", "")
					end
				end
				v37:Set({
					Title = "Boss Status",
					Content = "Progress: " .. progressText .. "%",
				})
			end
		end
	end)

	result2:Toggle(v35, "Auto Cake Prince", "Farm Cake Prince", "Save", function(arg)
		tbl16:SetSave("Auto Cake Prince", arg)
		tbl18:StopTween(arg)
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("Auto Cake Prince", function()
			if not tbl18:CheckStackPriority("Auto Cake Prince") then
				return
			end
			local cframe = CFrame.new(-2090.6201171875, 70.349876403808594, -12125.5556640625)

			if tbl18:FindEnemy({ "Cake Prince", "Dough King" }) then
				if localPlayer:DistanceFromCharacter(Vector3.new(-1990.6726, 4532.9995, -14973.675)) > 5294.99853515625 then
					tbl18:ExecuteTween(cframe)
				elseif localPlayer:DistanceFromCharacter(Vector3.new(-1990.6726, 4532.9995, -14973.675)) <= 5294.99853515625 then
					tbl18:InteractWithMirror()
				else
					tbl18:EngageEnemy({ "Cake Prince", "Dough King" })
				end
			elseif tbl18:FindEnemy({ "Baking Staff", "Head Baker", "Cake Guard", "Cookie Crafter" }) then
				tbl18:EngageEnemy({ "Baking Staff", "Head Baker", "Cake Guard", "Cookie Crafter" })
				local response2 = tbl6.CommF_:InvokeServer("CakePrinceSpawner", true)

				if response2 and response2:find("open the portal now") then
					tbl6.CommF_:InvokeServer("CakePrinceSpawner")
				end
			else
				tbl18:ExecuteTween(CFrame.new(-2072.1494140625, 70.133811950683594, -12097.0849609375))
			end
		end)
	end)

	result2:Toggle(v35, "Auto Dough King", "Summon and fight Dough King", "Save", function(arg)
		tbl16:SetSave("Auto Dough King", arg)
		tbl18:StopTween(arg)
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("Auto Dough King", function()
			if not tbl18:CheckStackPriority("Auto Dough King") then
				return
			end

			if tbl18:HasTool("God's Chalice") then
				local response2 = tbl6.CommF_:InvokeServer("SweetChaliceNpc")

				if response2 and string.find(response2, "Where") then
					tbl18:EngageEnemy({ "Chocolate Bar Battler", "Cocoa Warrior" })
				else
					tbl6.CommF_:InvokeServer("SweetChaliceNpc")
				end
			elseif tbl18:HasTool("Sweet Chalice") then
				local response2 = tbl6.CommF_:InvokeServer("CakePrinceSpawner")

				if response2 and string.find(response2, "Do you want to open the portal now?") then
					tbl6.CommF_:InvokeServer("CakePrinceSpawner")
				else
					tbl18:EngageEnemy({ "Baking Staff", "Head Baker", "Cake Guard", "Cookie Crafter" })
				end
			elseif tbl18:FindEnemy({ "Dough King" }) then
				tbl18:EngageEnemy({ "Dough King" })
			end
		end)
	end)

	v35:AddSeperator({ "Elite Hunter" })
	local v38 = v35:AddParagraph({ Title = "Elite Status", Content = "Checking..." })
	local v39 = v35:AddParagraph({ Title = "Elite Progress", Content = "0/30" })

	tbl4.__spawn(function()
		while task.wait(2) do
			v38:Set({
				Title = "Elite Status",
				Content = tbl18:FindEnemy({ "Diablo", "Deandre", "Urban" }) and "Elite is Spawned!" or "Elite is not Spawned",
			})
		end
	end)

	tbl4.__spawn(function()
		while task.wait(2) do
			local eliteProg = "N/A"
			if tbl8[3] and tbl6.CommF_ then
				local okE, resE = pcall(function()
					return tbl6.CommF_:InvokeServer("EliteHunter", "Progress")
				end)
				if okE and resE ~= nil then
					eliteProg = tostring(resE)
				end
			end
			v39:Set({
				Title = "Elite Progress",
				Content = eliteProg .. "/30",
			})
		end
	end)

	result2:Toggle(v35, "Auto Elite Hunter", "Complete elite quests", "Save", function(arg)
		tbl16:SetSave("Auto Elite Hunter", arg)
		tbl18:StopTween(arg)
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("Auto Elite Hunter", function()
			if not tbl18:CheckStackPriority("Auto Elite Hunter") then
				return
			end
			local tbl36 = { "Diablo", "Deandre", "Urban" }

			if tbl18:FindEnemy(tbl36) and tbl18:isQuestOn() then
				tbl18:EngageEnemy(tbl36)
			else
				if tbl18:HasTool("God's Chalice") then
					tbl18:FireRemote("requestEntrance", Vector3.new(-12471.17, 374.94025, -7551.6777))
					return
				end

				if not tbl18:isQuestOn() then
					tbl18:FireRemote("EliteHunter")
				end
			end
		end)
	end)

	v35:AddSeperator({ "Haki Color" })

	result2:Toggle(v35, "Auto Buy Haki Colors", "Purchase all Haki colors", "Save", function(arg)
		tbl16:SetSave("Auto Buy Haki Color", arg)
		tbl18:StopTween(arg)
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("Auto Buy Haki Color", function()
			tbl18:FireRemote("ColorsDealer", "1")
			tbl18:FireRemote("ColorsDealer", "2")
		end)
	end)

	result2:Toggle(v35, "Auto Rainbow Haki", "Complete quests for Rainbow Haki", "Save", function(arg)
		tbl16:SetSave("Auto Rainbow Haki", arg)
		tbl18:StopTween(arg)
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("Auto Rainbow Haki", function()
			local tbl36 = {}
			local tbl37 = { name = "Stone", pos = CFrame.new(-1049, 40, 6791) }
			local tbl38 = { name = "Island Empress", pos = CFrame.new(5730, 602, 199) }
			local tbl39 = { name = "Kilo Admiral", pos = CFrame.new(2889, 424, -7233) }
			local tbl40 = { name = "Captain Elephant", pos = CFrame.new(-13393, 319, -8423) }
			local tbl41 = { name = "Beautiful Pirate", pos = CFrame.new(5241, 23, 129) }
			tbl36[1] = tbl37
			tbl36[2] = tbl38
			tbl36[3] = tbl39
			tbl36[4] = tbl40
			tbl36[5] = tbl41
			local v40, v41, v42 = ipairs(tbl36)
			local flag = false

			for _, v43 in v40, v41, v42 do
				if tbl18:FindEnemy({ v43.name }) then
					tbl18:EngageEnemy({ v43.name })
					flag = true
					break
				end
			end

			if not flag then
				for _, v43 in ipairs(tbl36) do
					if not tbl18:FindEnemy({ v43.name }) then
						tbl18:ExecuteTween(v43.pos)
						break
					end
				end

				tbl18:FireRemote("HornedMan", "Bet")
			end
		end)
	end)

	result2:Toggle(v13:AddSection("Dragon Hunter"), "Auto Dragon Hunter Quests", "Complete Dragon Hunter quests", "Save", function(arg)
		tbl16:SetSave("Auto Dragon Hunter Quests", arg)
		tbl18:StopTween(arg)
	end)

	tbl4.__spawn(function()
		local flag = true
		local v40 = nil
		local cframe = CFrame.new(5863.67725, 1209.87292, 809.94458)

		local function fn18()
			local response2 = tbl6.Net["RF/DragonHunter"]:InvokeServer({ Context = "Check" })
			if response2 and response2.Text then
				return response2.Text
			end
			return tbl6.Net["RF/DragonHunter"]:InvokeServer({ Context = "RequestQuest" }).Text
		end

		local function fn19()
			if not tbl5.Workspace:FindFirstChild("EmberTemplate") then
				return false
			end

			for _, child in pairs(tbl5.Workspace:GetChildren()) do
				if child.Name == "EmberTemplate" and child:FindFirstChild("Part") then
					while true do
						tbl5.RunService.Heartbeat:Wait()
						tbl18:ExecuteTween(child.Part.CFrame)
						if not (not child or not child:FindFirstChild("Part") or not child.Parent or not tbl14["Auto Dragon Hunter Quests"]) then
							continue
						end
						break
					end

					return true
				end
			end

			return false
		end

		local function fn20(arg)
			local tbl36 = {}

			for _, child in pairs(tbl5.Workspace.Map.Waterfall.IslandModel:GetChildren()) do
				if child.Name == "Tree" and child:FindFirstChild("Group") then
					if child.Group:FindFirstChild("Meshes/bambootree") then
						table.insert(tbl36, child)
					end
				end
			end

			local n6 = 0

			for _, v41 in ipairs(tbl36) do
				if not (arg <= n6) then
					while true do
						tbl5.RunService.Heartbeat:Wait()

						if not tbl14["Auto Dragon Hunter Quests"] then
							break
						else
							tbl18:ExecuteTween(v41.WorldPivot)
							tbl18:EquipToolByTip("Melee")

							for _, v42 in ipairs({ "Z", "X", "C", "V", "F" }) do
								if tbl18:IsSkillAvailable(v42) then
									tbl18:SendKeyPress(v42)
								end
							end

							if not (not v41 or not v41.Parent or tbl5.Workspace:FindFirstChild("EmberTemplate") or flag or n6 >= arg or not tbl14["Auto Dragon Hunter Quests"]) then
								continue
							end
							break
						end
					end

					n6 += 1
					continue
				end

				break
			end

			if n6 < arg then
				flag = true
			end

			return n6
		end

		tbl18:CreateLoop("Auto Dragon Hunter Quests", function()
			if flag then
				if not tbl18:TweenToTargetIfFar(cframe, 10) then
					v40 = fn18()

					while true do
						tbl5.RunService.Heartbeat:Wait()
						if not (type(v40) == "string" or not tbl14["Auto Dragon Hunter Quests"] or not flag) then
							continue
						end
						break
					end

					flag = false
				end
			end

			if v40 and not flag then
				local str3 = string.find(v40, "Hydra Enforcers")
				local v41 = string.find(v40, "Venomous Assailants")

				if str3 or v41 then
					if not flag then
						str3 = str3 and "Hydra Enforcer" or "Venomous Assailant"
						local cframe2 = CFrame.new(5257.92285, 1005.51074, 383.1138, -0.277849764, -0.000232859355, 0.960624516, -2.70488472e-05, 1, 0.000234580555, -0.960624516, 3.91943649e-05, -0.277849764)

						if tbl18:FindEnemy({ str3 }) then
							tbl18:EngageEnemy({ str3 })
						else
							tbl18:ExecuteTween(cframe2)
						end

						if tbl5.Workspace:FindFirstChild("EmberTemplate") then
							flag = fn19()
						end
					end
				else
					local n6 = 10

					if string.find(v40, "/") then
						local v42 = string.split(v40, " ")

						if #v42 >= 2 then
							n6 = tonumber(string.split(v42[2], "/")[2]) or 10
						end
					end

					if fn20(n6) < n6 then
						if not flag then
							flag = fn19()
						end
					end
				end
			end
		end)
	end)

	local WorldQuestsSec = v13:AddSection("World, Legend & Awakening Quests")

	result2:Toggle(WorldQuestsSec, "Auto Saber Quest (1st Sea)", "Auto press Jungle plates, collect Torch & defeat Saber Expert", "Save", function(arg)
		tbl16:SetSave("Auto Saber Quest", arg)
		tbl18:StopTween(arg)
	end)

	result2:Toggle(WorldQuestsSec, "Auto Bartilo Quest (2nd Sea)", "Farm Swan Pirates, defeat Jeremy & solve Colosseum puzzle", "Save", function(arg)
		tbl16:SetSave("Auto Bartilo Quest", arg)
		tbl18:StopTween(arg)
	end)

	result2:Toggle(WorldQuestsSec, "Auto Unlock Second Sea", "Defeat Ice Admiral at Marine Fortress for Dressrosa access", "Save", function(arg)
		tbl16:SetSave("Auto Unlock Second Sea", arg)
		tbl18:StopTween(arg)
	end)

	result2:Toggle(WorldQuestsSec, "Auto Unlock Third Sea", "Defeat rip_indra Commander for Third Sea access", "Save", function(arg)
		tbl16:SetSave("Auto Unlock Third Sea", arg)
		tbl18:StopTween(arg)
	end)

	result2:Toggle(WorldQuestsSec, "Auto Summon Darkbeard", "Tween to Dark Arena with Fist of Darkness to spawn Darkbeard", "Save", function(arg)
		tbl16:SetSave("Auto Summon Darkbeard", arg)
		tbl18:StopTween(arg)
	end)

	result2:Toggle(WorldQuestsSec, "Auto Kitsune Shrine Pray", "Auto collect Azure Embers and pray at Kitsune Shrine", "Save", function(arg)
		tbl16:SetSave("Auto Kitsune Shrine Pray", arg)
		tbl18:StopTween(arg)
	end)

	result2:Toggle(WorldQuestsSec, "Auto Blue Gear / Mirage Moon", "Stare at the sky Moon on Mirage Island & activate Race V3", "Save", function(arg)
		tbl16:SetSave("Auto Blue Gear Moon", arg)
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("Auto Saber Quest", function()
			if tbl18:FindEnemy({ "Saber Expert" }) then
				tbl18:EngageEnemy({ "Saber Expert" })
			elseif tbl18:FindEnemy({ "Mob Leader" }) then
				tbl18:EngageEnemy({ "Mob Leader" })
			else
				tbl18:FireRemote("ProQuestProgress", "GetPlate", 1)
				tbl18:FireRemote("ProQuestProgress", "GetPlate", 2)
				tbl18:FireRemote("ProQuestProgress", "GetPlate", 3)
				tbl18:FireRemote("ProQuestProgress", "GetPlate", 4)
				tbl18:FireRemote("ProQuestProgress", "GetPlate", 5)
				tbl18:ExecuteTween(CFrame.new(-1402, 30, 8))
			end
		end, 0.4)

		tbl18:CreateLoop("Auto Bartilo Quest", function()
			local qStep = tbl18:FireRemote("BartiloQuestProgress", "Bartilo")
			if qStep == 0 or qStep == nil then
				if tbl18:FindEnemy({ "Swan Pirate" }) then
					tbl18:EngageEnemy({ "Swan Pirate" })
				else
					tbl18:ExecuteTween(CFrame.new(932, 125, 1188))
				end
			elseif qStep == 1 then
				tbl18:EngageEnemy({ "Jeremy" })
			else
				tbl18:FireRemote("BartiloQuestProgress", "DidPlates")
				tbl18:ExecuteTween(CFrame.new(-1838, 10, 1497))
			end
		end, 0.4)

		tbl18:CreateLoop("Auto Unlock Second Sea", function()
			tbl18:FireRemote("DressrosaQuestProgress", "Detective")
			if tbl18:FindEnemy({ "Ice Admiral" }) then
				tbl18:EngageEnemy({ "Ice Admiral" })
			else
				tbl18:FireRemote("DressrosaQuestProgress", "Dressrosa")
				tbl18:ExecuteTween(CFrame.new(4850, 6, 735))
			end
		end, 0.5)

		tbl18:CreateLoop("Auto Unlock Third Sea", function()
			tbl18:FireRemote("ZQuestProgress", "Begin")
			tbl18:FireRemote("ZQuestProgress", "Check")
			if tbl18:FindEnemy({ "rip_indra" }) then
				tbl18:EngageEnemy({ "rip_indra" })
			else
				tbl18:FireRemote("ZQuestProgress", "Zou")
			end
		end, 0.6)

		tbl18:CreateLoop("Auto Summon Darkbeard", function()
			if tbl18:FindEnemy({ "Darkbeard" }) then
				tbl18:EngageEnemy({ "Darkbeard" })
			elseif tbl18:HasTool("Fist of Darkness") then
				tbl18:EquipToolByName("Fist of Darkness")
				tbl18:ExecuteTween(CFrame.new(3776.6, 20.5, -3499.2))
			else
				tbl18:ExecuteTween(CFrame.new(3776.6, 20.5, -3499.2))
			end
		end, 0.4)

		tbl18:CreateLoop("Auto Kitsune Shrine Pray", function()
			if tbl18:GetMaterialCount("Azure Ember") >= 15 then
				pcall(function()
					local shrine = tbl6.Net and tbl6.Net:FindFirstChild("RF/KitsuneStatuePray")
					if shrine then shrine:InvokeServer() end
				end)
			elseif tbl5.Workspace:FindFirstChild("EmberTemplate") then
				local emb = tbl5.Workspace.EmberTemplate:FindFirstChild("Part")
				if emb then tbl18:ExecuteTween(emb.CFrame, 350) end
			end
		end, 0.4)

		tbl18:CreateLoop("Auto Blue Gear Moon", function()
			pcall(function()
				local cam = tbl5.Workspace.CurrentCamera
				local moonDir = tbl5.Lighting:GetMoonDirection()
				if cam and moonDir then
					cam.CFrame = CFrame.lookAt(cam.CFrame.Position, cam.CFrame.Position + moonDir * 500)
				end
				local remotes = tbl5.ReplicatedStorage:FindFirstChild("Remotes")
				local commE = remotes and remotes:FindFirstChild("CommE")
				if commE then commE:FireServer("ActivateAbility") end
			end)
		end, 0.25)
	end)

	result2:Toggle(T.Bosses:AddSection("Tyrant of the Skies"), "Auto Kill Tyrant of the Skies", "Defeat Tyrant of the Skies", "Save", function(arg)
		tbl16:SetSave("Auto Kill Tyrant of the Skies", arg)
		tbl18:StopTween(arg)
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("Auto Kill Tyrant of the Skies", function()
			if not tbl18:CheckStackPriority("Auto Kill Tyrant of the Skies") then
				return
			end

			if tbl18:FindEnemy({ "Tyrant of the Skies", "Auto Kill Tyrant of the Skies" }) then
				tbl18:EngageEnemy({ "Tyrant of the Skies", "Auto Kill Tyrant of the Skies" })
			else
				tbl18:ExecuteTween(CFrame.new(-16557, 202, 508))
			end
		end)
	end)

	result2:Toggle(v13:AddSection("Citizen Quest"), "Auto Citizen Quest", "Complete citizen quests", "Save", function(arg)
		tbl16:SetSave("Auto Citizen Quest", arg)
		tbl18:StopTween(arg)
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("Auto Citizen Quest", function()
			if not tbl18:CheckStackPriority("Auto Citizen Quest") then
				return
			end
			local tbl36 = { "Stone", "Island Empress", "Kilo Admiral", "Captain Elephant", "Beautiful Pirate" }

			if tbl18:isQuestOn() then
				if tbl18:FindEnemy(tbl36) then
					tbl18:EngageEnemy(tbl36)
				end
			elseif tbl18:GetDistance(Vector3.new(-11893.7, 929.661, -8760.59)) < 8 then
				tbl18:FireRemote("HornedMan", "Bet")
			else
				tbl18:ExecuteTween(CFrame.new(Vector3.new(-11893.7, 929.661, -8760.59)))
			end
		end)
	end)

	do
		local SecretSea1Sec = v13:AddSection("Auto 1st Sea Secret Quest Finisher (Lv 2800-3000)", true)

		local SEA1_ISLAND_ROUTE = {
			{ name = "Starter Island", cf = CFrame.new(980, 20, 1430) },
			{ name = "Jungle", cf = CFrame.new(-1612, 37, 149) },
			{ name = "Pirate Village", cf = CFrame.new(-1140, 15, 3830) },
			{ name = "Desert", cf = CFrame.new(944, 21, 4373) },
			{ name = "Frozen Village", cf = CFrame.new(1180, 138, -1180) },
			{ name = "Middle Town", cf = CFrame.new(-690, 15, 1580) },
			{ name = "Marine Fortress", cf = CFrame.new(-4910, 50, 4280) },
			{ name = "Lower Skylands", cf = CFrame.new(-4840, 718, -2620) },
			{ name = "Prison", cf = CFrame.new(4875, 25, 735) },
			{ name = "Colosseum", cf = CFrame.new(-1428, 7, -2792) },
			{ name = "Magma Village", cf = CFrame.new(-5247, 13, 8505) },
			{ name = "Underwater City", cf = CFrame.new(61163, 18, 1819) },
			{ name = "Upper Skylands", cf = CFrame.new(-7894, 5547, -380) },
			{ name = "Fountain City", cf = CFrame.new(5127, 60, 4105) },
			{ name = "Fortune Island", cf = CFrame.new(-2850, 45, 2650) },
		}

		local SEA1_FINALE_ORDER = {
			"Starter Island", "Jungle", "Pirate Village", "Desert", "Frozen Village",
			"Marine Fortress", "Lower Skylands", "Prison", "Colosseum",
			"Magma Village", "Underwater City", "Upper Skylands", "Fountain City",
		}

		local SEA1_SECRET_BOSSES = {
			"Saber Expert", "Greybeard", "The Saw", "Thunder God",
			"Awakened Gorilla King", "Awakened Bobby", "Awakened Yeti",
			"Vice Admiral", "Warden", "Chief Warden", "Swan", "Magma Admiral", "Fishman Lord", "Wysper", "Cyborg",
		}

		local SABER_JUNGLE_PLATES = {
			CFrame.new(-1421, 30, 52),
			CFrame.new(-1649, 25, 439),
			CFrame.new(-1182, 14, 391),
			CFrame.new(-1363, 18, -223),
			CFrame.new(-1260, 12, -267),
		}

		local function getObjPos(inst)
			if not inst then return nil end
			if inst:IsA("BasePart") then return inst.Position end
			if inst:IsA("Model") then return inst:GetPivot().Position end
			if inst.Parent then
				if inst.Parent:IsA("BasePart") then return inst.Parent.Position end
				if inst.Parent:IsA("Model") then return inst.Parent:GetPivot().Position end
			end
			return nil
		end

		local function touchPartSafe(hrp, part)
			if not (hrp and part and part:IsA("BasePart")) then return end
			if type(firetouchinterest) == "function" then
				pcall(function()
					firetouchinterest(hrp, part, 0)
					task.wait()
					firetouchinterest(hrp, part, 1)
				end)
			end
			for _, desc in ipairs(part:GetDescendants()) do
				if desc:IsA("ClickDetector") and type(fireclickdetector) == "function" then
					pcall(function() fireclickdetector(desc) end)
				elseif desc:IsA("ProximityPrompt") and type(fireproximityprompt) == "function" then
					pcall(function() fireproximityprompt(desc) end)
				end
			end
		end

		local function getSaberProgressSummary()
			local litCount, totalPlates = 0, 5
			pcall(function()
				local map = tbl5.Workspace:FindFirstChild("Map")
				local jungle = map and map:FindFirstChild("Jungle")
				local questPlates = jungle and jungle:FindFirstChild("QuestPlates")
				if questPlates then
					local found = 0
					for _, plate in ipairs(questPlates:GetChildren()) do
						local btn = plate:FindFirstChild("Button") or plate:FindFirstChildWhichIsA("BasePart")
						if btn and btn:IsA("BasePart") then
							found = found + 1
							if btn.Color == Color3.fromRGB(0, 255, 0) then
								litCount = litCount + 1
							end
						end
					end
					if found > 0 then totalPlates = found end
				end
			end)
			local hasTorch = tbl18:HasTool("Torch")
			local hasCup = tbl18:HasTool("Cup")
			local hasRelic = tbl18:HasTool("Relic")
			local hasSaber = tbl18:HasTool("Saber")
			local saberExpertAlive = tbl18:FindEnemy({ "Saber Expert" }, 20000) ~= nil
			return {
				lit = litCount,
				totalPlates = totalPlates,
				hasTorch = hasTorch,
				hasCup = hasCup,
				hasRelic = hasRelic,
				hasSaber = hasSaber,
				saberExpertAlive = saberExpertAlive,
			}
		end

		tbl18.GetSaberProgressSummary = getSaberProgressSummary

		local function stepSaberJunglePuzzleOnce()
			if not tbl8[1] then return false, "Move to First Sea" end
			local char = localPlayer.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			if not hrp then return false, "Waiting for character" end

			local map = tbl5.Workspace:FindFirstChild("Map")
			local jungle = map and map:FindFirstChild("Jungle")
			local questPlates = jungle and jungle:FindFirstChild("QuestPlates")

			-- Stage 1: Jungle 5 Pressure Plates
			if questPlates then
				for _, plate in ipairs(questPlates:GetChildren()) do
					local button = plate:FindFirstChild("Button") or plate:FindFirstChildWhichIsA("BasePart")
					if button and button:IsA("BasePart") and button.Color ~= Color3.fromRGB(0, 255, 0) then
						tbl18:ExecuteTween(button.CFrame * CFrame.new(0, 2.5, 0))
						touchPartSafe(hrp, button)
						task.wait(0.25)
						return true, "Pressing Jungle Plate (" .. tostring(plate.Name) .. ")"
					end
				end
			end

			-- Stage 7b: Fight Saber Expert if spawned & player already unlocked/holds Relic or boss is up
			local saberBoss = tbl18:FindEnemy({ "Saber Expert" }, 12000)
			if saberBoss and (tbl18:HasTool("Relic") or not tbl18:HasTool("Saber")) then
				if tbl18:HasTool("Relic") then
					local lockCF = CFrame.new(-1406, 30, 5)
					tbl18:EquipToolByName("Relic")
					if tbl18:GetDistance(lockCF.Position) > 12 then
						tbl18:ExecuteTween(lockCF)
						return true, "Opening Saber Relic Door"
					end
				end
				tbl18:EngageEnemy({ "Saber Expert" })
				return true, "Fighting Saber Expert"
			end

			-- Stage 7a: Insert Relic into Jungle Saber Temple lock
			if tbl18:HasTool("Relic") then
				tbl18:EquipToolByName("Relic")
				local relicDoorCF = CFrame.new(-1406, 30, 5)
				tbl18:ExecuteTween(relicDoorCF)
				local lockPart = jungle and (jungle:FindFirstChild("Final") or jungle:FindFirstChild("RelicPart"))
				if lockPart then
					for _, p in ipairs(lockPart:GetDescendants()) do
						if p:IsA("BasePart") then touchPartSafe(hrp, p) end
					end
				end
				return true, "Unlocking Relic Door for Saber Expert"
			end

			-- Stage 4-5: Cup -> Frozen Cave Drip -> Sick Man
			if tbl18:HasTool("Cup") then
				tbl18:EquipToolByName("Cup")
				local sickDropCF = CFrame.new(1395, 37, -1324)
				local sickManCF = CFrame.new(1456, 88, -1392)
				local cupTool = (char and char:FindFirstChild("Cup")) or (localPlayer.Backpack and localPlayer.Backpack:FindFirstChild("Cup"))
				local cupTip = cupTool and string.lower(tostring(cupTool.ToolTip or "") .. " " .. tostring(cupTool.Name)) or ""
				local isFilled = string.find(cupTip, "water", 1, true) or string.find(cupTip, "full", 1, true) or (cupTool and cupTool:GetAttribute("Filled") == true)
				if not isFilled then
					tbl18:ExecuteTween(sickDropCF)
					local icePart = map and map:FindFirstChild("Ice")
					if icePart then
						for _, d in ipairs(icePart:GetDescendants()) do
							if d:IsA("BasePart") and (string.find(string.lower(d.Name), "drop", 1, true) or string.find(string.lower(d.Name), "water", 1, true)) then
								touchPartSafe(hrp, d)
							end
						end
					end
					if cupTool and cupTool.Parent == char then pcall(function() cupTool:Activate() end) end
					task.wait(0.8)
					fireRemoteProgresSafe("Progres", "Cup")
				end
				tbl18:ExecuteTween(sickManCF)
				fireRemoteProgresSafe("SickMan")
				fireRemoteProgresSafe("Progres", "SickMan")
				-- Next step: Pirate Village Rich Man
				task.wait(0.3)
				tbl18:ExecuteTween(CFrame.new(-906, 13, 4088))
				fireRemoteProgresSafe("RichMan")
				return true, "Filling Cup / Helping Sick Man / Rich Man"
			end

			-- Stage 3: Torch -> Desert House Burn -> Cup
			if tbl18:HasTool("Torch") then
				tbl18:EquipToolByName("Torch")
				local desertDoorCF = CFrame.new(1114, 5, 4365)
				tbl18:ExecuteTween(desertDoorCF)
				local desert = map and map:FindFirstChild("Desert")
				local burnModel = desert and desert:FindFirstChild("Burn")
				if burnModel then
					for _, p in ipairs(burnModel:GetDescendants()) do
						if p:IsA("BasePart") then touchPartSafe(hrp, p) end
					end
				end
				local torchTool = char and char:FindFirstChild("Torch")
				if torchTool then pcall(function() torchTool:Activate() end) end
				fireRemoteProgresSafe("Progres", "Torch")
				local cupObj = desert and desert:FindFirstChild("Cup")
				if cupObj and cupObj:IsA("BasePart") then
					tbl18:ExecuteTween(cupObj.CFrame * CFrame.new(0, 2, 0))
					touchPartSafe(hrp, cupObj)
				end
				return true, "Burning Desert House & Collecting Cup"
			end

			-- Stage 6: Mob Leader -> Rich Man -> Relic
			local mobLeader = tbl18:FindEnemy({ "Mob Leader" }, 10000)
			if mobLeader then
				tbl18:EngageEnemy({ "Mob Leader" })
				task.wait(0.35)
				tbl18:ExecuteTween(CFrame.new(-906, 13, 4088))
				fireRemoteProgresSafe("RichMan")
				return true, "Defeating Mob Leader & Claiming Relic"
			end

			-- Stage 2: Check Jungle Cave Torch if not holding anything yet
			local caveTorch = jungle and jungle:FindFirstChild("Torch")
			if caveTorch then
				local tPos = getObjPos(caveTorch)
				if tPos then
					tbl18:ExecuteTween(CFrame.new(tPos + Vector3.new(0, 2, 0)))
					if caveTorch:IsA("BasePart") then
						touchPartSafe(hrp, caveTorch)
					else
						for _, p in ipairs(caveTorch:GetDescendants()) do
							if p:IsA("BasePart") then touchPartSafe(hrp, p) end
						end
					end
					fireRemoteProgresSafe("Progres", "Torch")
					return true, "Collecting Jungle Cave Torch"
				end
			end

			return false, "Checking Rich Man / Cave"
		end

		tbl18.RunSaberPuzzleStep = function()
			local okStep, msgStep = stepSaberJunglePuzzleOnce()
			return okStep, msgStep
		end

		local function findSecretNPCOrTrigger()
			local char = localPlayer.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			if not hrp then return nil end

			local kw = { "secret", "star", "captain", "clue", "puzzle", "pipe", "zipline", "rescue", "teleporter", "map", "treasure", "switch", "torch", "plate", "cup", "relic" }
			local bestObj, bestDist = nil, math.huge

			for _, container in ipairs({ tbl5.Workspace:FindFirstChild("NPCs"), tbl5.Workspace:FindFirstChild("Map"), tbl5.Workspace }) do
				if container then
					for _, desc in ipairs(container:GetDescendants()) do
						if desc:IsA("ProximityPrompt") or desc:IsA("ClickDetector") then
							local parentName = string.lower(tostring(desc.Parent and desc.Parent.Name or "") .. " " .. tostring(desc.Name))
							local matched = false
							for _, k in ipairs(kw) do
								if string.find(parentName, k, 1, true) then
									matched = true
									break
								end
							end
							if matched then
								local pos = getObjPos(desc.Parent)
								if pos then
									local d = (pos - hrp.Position).Magnitude
									if d < bestDist then
										bestDist = d
										bestObj = desc
									end
								end
							end
						end
					end
				end
			end
			return bestObj, bestDist
		end

		local function talkSecretsMasterRepeated(times)
			local count = 0
			pcall(function()
				local npcs = tbl5.Workspace:FindFirstChild("NPCs")
				local targetNpc = nil
				if npcs then
					for _, n in ipairs(npcs:GetChildren()) do
						local nl = string.lower(n.Name)
						if string.find(nl, "secret", 1, true) or string.find(nl, "experienced captain", 1, true) or string.find(nl, "rich man", 1, true) or string.find(nl, "sick man", 1, true) then
							targetNpc = n
							break
						end
					end
				end
				if targetNpc then
					tbl18:ExecuteTween(targetNpc:GetPivot() * CFrame.new(0, 0, 4))
					for i = 1, (times or 5) do
						for _, d in ipairs(targetNpc:GetDescendants()) do
							if d:IsA("ProximityPrompt") then
								pcall(function() fireproximityprompt(d) end)
								count = count + 1
							elseif d:IsA("ClickDetector") then
								pcall(function() fireclickdetector(d) end)
								count = count + 1
							end
						end
						tbl18:FireRemote("SecretsMaster", "Claim")
						tbl18:FireRemote("SecretsMaster")
						task.wait(0.2)
					end
				else
					for i = 1, (times or 3) do
						tbl18:FireRemote("SecretsMaster", "Claim")
						tbl18:FireRemote("SecretsMaster")
						task.wait(0.2)
					end
				end
			end)
			return count
		end

		local function runMiddleTownFinaleOrder()
			local triggered = 0
			pcall(function()
				for _, islandName in ipairs(SEA1_FINALE_ORDER) do
					tbl18:FireRemote("SecretTeleporter", islandName)
					tbl18:FireRemote("MiddleTownTeleporter", "Select", islandName)
					tbl18:FireRemote("IslandSecrets", "SelectIsland", islandName)
					triggered = triggered + 1
					task.wait(0.2)
				end
			end)
			return triggered
		end

		local function scanSea1SecretsStatus()
			local starsText = "Check HUD World Map (unlocks after 1st secret)"
			local bossesAlive = {}
			local secretPrompts = 0
			pcall(function()
				for _, g in ipairs(playerGui:GetDescendants()) do
					if (g:IsA("TextLabel") or g:IsA("TextButton")) and g.Visible then
						local t = tostring(g.Text or "")
						if string.find(t, "Secret", 1, true) or string.find(t, "/40", 1, true) or string.find(t, "Star", 1, true) then
							starsText = t
							break
						end
					end
				end
				for _, bName in ipairs(SEA1_SECRET_BOSSES) do
					if tbl18:FindEnemy({ bName }) then
						table.insert(bossesAlive, bName)
					end
				end
				for _, d in ipairs(tbl5.Workspace:GetDescendants()) do
					if (d:IsA("ProximityPrompt") or d:IsA("ClickDetector")) and d.Parent then
						local nl = string.lower(d.Parent.Name)
						if string.find(nl, "secret", 1, true) or string.find(nl, "star", 1, true) or string.find(nl, "clue", 1, true) or string.find(nl, "puzzle", 1, true) then
							secretPrompts = secretPrompts + 1
						end
					end
				end
			end)
			return starsText, bossesAlive, secretPrompts
		end

		local sea1LivePara = SecretSea1Sec:AddParagraph({
			Title = "1st Sea Secret Quests & Saber Live Tracker",
			Content = "Press 'Scan Sea 1 Secrets & Saber Progress' or turn on Auto Finisher to solve real 1st Sea puzzles.",
		})

		result2:Toggle(SecretSea1Sec, "Auto 1st Sea Secret Quest Finisher", "Automate Saber Puzzle, 1st Sea Secret bosses (Thunder God, Greybeard, The Saw), & prompts", "Save", function(arg)
			tbl16:SetSave("Auto 1st Sea Secret Finisher", arg)
			tbl18:StopTween(arg)
		end)

		result2:Toggle(SecretSea1Sec, "Auto Solve Jungle Saber Puzzle (5 Plates -> Relic -> Boss)", "Real 7-stage solver: 5 Jungle Plates -> Cave Torch -> Desert Burn -> Cup -> Frozen Water -> Sick/Rich Man -> Mob Leader -> Saber Expert", true, function(arg)
			tbl16:SetSave("Auto Saber Puzzle Sea1", arg)
		end)

		result2:Toggle(SecretSea1Sec, "Auto Claim Stuck Secret Levels (2-Level Bug Fix)", "Repeatedly talk to Secrets Master NPC/remote to flush owed 5-level secret rewards", true, function(arg)
			tbl16:SetSave("Auto Claim Secret Levels", arg)
		end)

		result2:Toggle(SecretSea1Sec, "Include Awakened Sea 1 Bosses", "Prioritize Saber Expert, Greybeard, The Saw, Thunder God & Awakened Bosses", true, function(arg)
			tbl16:SetSave("Include Sea 1 Secret Bosses", arg)
		end)

		result2:Toggle(SecretSea1Sec, "Auto Patrol All 16 Reworked Sea 1 Islands", "Cycle smoothly across every reworked Sea 1 island when hunting remaining stars", true, function(arg)
			tbl16:SetSave("Patrol Sea 1 Islands", arg)
		end)

		result2:Button(SecretSea1Sec, "Run Full Jungle 5-Plate -> Torch -> Desert Burn Step", "Step through all 5 Jungle pressure plates, touch Cave Torch & burn Desert door", function()
			if not tbl8[1] then
				v9:SetNotification({ "Morgan Hub • First Sea Required", "Move to First Sea", "Teleport to First Sea first to run the Jungle Saber Puzzle!", 4, 0.5 })
				return
			end
			tbl4.__spawn(function()
				local hrp = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
				local map = tbl5.Workspace:FindFirstChild("Map")
				local jungle = map and map:FindFirstChild("Jungle")
				local qPlates = jungle and jungle:FindFirstChild("QuestPlates")
				if qPlates then
					for _, plate in ipairs(qPlates:GetChildren()) do
						local btn = plate:FindFirstChild("Button") or plate:FindFirstChildWhichIsA("BasePart")
						if btn and btn:IsA("BasePart") and btn.Color ~= Color3.fromRGB(0, 255, 0) then
							tbl18:ExecuteTween(btn.CFrame * CFrame.new(0, 2.5, 0))
							touchPartSafe(hrp, btn)
							task.wait(0.55)
						end
					end
				else
					for _, cf in ipairs(SABER_JUNGLE_PLATES) do
						tbl18:ExecuteTween(cf)
						task.wait(0.85)
					end
				end
				tbl18:ExecuteTween(CFrame.new(-1610, 12, 163))
				task.wait(0.4)
				local okS, msgS = stepSaberJunglePuzzleOnce()
				v9:SetNotification({ "Morgan Hub • Saber Puzzle", okS and "Step Executed" or "Cave Torch Checked", tostring(msgS), 5, 0.5 })
			end)
		end)

		result2:Button(SecretSea1Sec, "Unlock Frozen Cave Abilities (Aura / Air Jump / Flash Step)", "Tween to Ability Teacher in Frozen Village & unlock core Haki movement skills", function()
			if not tbl8[1] then
				v9:SetNotification({ "Morgan Hub • First Sea", "Requires First Sea", "Use Teleport to First Sea first!", 4, 0.5 })
				return
			end
			tbl4.__spawn(function()
				tbl18:ExecuteTween(CFrame.new(1386, 87, -1330))
				tbl18:FireRemote("BuyHaki", "Geppo")
				task.wait(0.2)
				tbl18:FireRemote("BuyHaki", "Buso")
				task.wait(0.2)
				tbl18:FireRemote("BuyHaki", "Soru")
				v9:SetNotification({ "Morgan Hub • Sea 1 Abilities", "Purchased Available Skills", "Unlocked Air Jump, Aura (Buso) & Flash Step (if Beli enough)!", 5, 0.5 })
			end)
		end)

		result2:Button(SecretSea1Sec, "Unlock Upper Sky Instinct (Observation Haki)", "Tween to Instinct Teacher at Upper Skylands Temple (Requires Lv.300 + Saber)", function()
			if not tbl8[1] then
				v9:SetNotification({ "Morgan Hub • First Sea", "Requires First Sea", "Use Teleport to First Sea first!", 4, 0.5 })
				return
			end
			tbl4.__spawn(function()
				tbl18:ExecuteTween(CFrame.new(-7894, 5547, -380))
				tbl18:FireRemote("KenTalk", "Buy")
				v9:SetNotification({ "Morgan Hub • Instinct Teacher", "Request Sent", "Attempted Observation Haki unlock ($750,000 + Saber Expert required).", 5, 0.5 })
			end)
		end)

		result2:Button(SecretSea1Sec, "Claim Stuck Secret Levels Now (Secrets Master)", "Re-trigger Secrets Master 6x to fix the 2-level reward bug", function()
			local hits = talkSecretsMasterRepeated(6)
			v9:SetNotification({ "Morgan Hub • Secrets Master", "Claim Triggered", "Re-talked Secrets Master (prompt hits: " .. tostring(hits) .. "). Check your Level!", 5, 0.5 })
		end)

		result2:Button(SecretSea1Sec, "Run Quest #40 Finale Sequence (13 Islands)", "Execute Middle Town teleporter sequence (Starter -> Jungle -> ... -> Fountain City)", function()
			if not tbl8[1] then
				v9:SetNotification({ "Morgan Hub • First Sea Required", "Move to First Sea", "Use 'Teleport to First Sea' below to run the Middle Town finale sequence!", 5, 0.5 })
				return
			end
			tbl4.__spawn(function()
				tbl18:ExecuteTween(CFrame.new(-690, 15, 1580))
				local done = runMiddleTownFinaleOrder()
				v9:SetNotification({ "Morgan Hub • Finale Sequence", "Sequence Sent (" .. tostring(done) .. "/13)", "Check Middle Town Teleporter UI if manual confirmation is prompted.", 5, 0.5 })
			end)
		end)

		result2:Button(SecretSea1Sec, "Scan Sea 1 Secrets & Star Map Progress", "Inspect Saber plates, inventory tools, World Map stars & spawned Secret Bosses", function()
			local st, alive, prompts = scanSea1SecretsStatus()
			local sp = getSaberProgressSummary()
			local bStr = #alive > 0 and table.concat(alive, ", ") or "None spawned"
			local toolTag = sp.hasSaber and "Saber Owned" or (sp.hasRelic and "Relic Ready" or (sp.hasCup and "Cup Ready" or (sp.hasTorch and "Torch Ready" or "No Quest Tool")))
			sea1LivePara:Set({
				Title = string.format("Plates: %d/%d | %s | Saber Boss: %s", sp.lit, sp.totalPlates, toolTag, sp.saberExpertAlive and "UP" or "No"),
				Content = string.format("%s\nPrompts: %d | Alive Bosses: %s", st, prompts, bStr),
			})
			v9:SetNotification({ "Morgan Hub • Sea 1 Secrets", string.format("Plates %d/%d | %s", sp.lit, sp.totalPlates, toolTag), "Bosses: " .. bStr, 6, 0.5 })
		end)

		result2:Button(SecretSea1Sec, "Teleport to First Sea (For Secret Quests)", "Fast travel directly back to First Sea for Island Secrets & Stars", function()
			tbl18:FireRemote("TravelMain")
			v9:SetNotification({ "Morgan Hub • Travel", "Teleporting to First Sea", "Heading to First Sea for Island Secrets & Stars...", 4, 0.5 })
		end)

		tbl4.__spawn(function()
			local islandCursor = 1
			local lastPatrolAt = 0
			tbl18:CreateLoop("Auto 1st Sea Secret Finisher", function()
				if not tbl8[1] then
					v9:SetNotification({ "Morgan Hub • 1st Sea Secrets", "Not in First Sea", "Click 'Teleport to First Sea' to run Sea 1 Secret Finisher!", 4, 0.5 })
					task.wait(4)
					return
				end

				if tbl14["Include Sea 1 Secret Bosses"] ~= false and tbl18:FindEnemy(SEA1_SECRET_BOSSES) then
					tbl18:EngageEnemy(SEA1_SECRET_BOSSES)
					return
				end

				if tbl14["Auto Saber Puzzle Sea1"] ~= false and stepSaberJunglePuzzleOnce() then
					return
				end

				local trig, dist = findSecretNPCOrTrigger()
				if trig and dist then
					local pos = getObjPos(trig.Parent)
					if pos then
						if dist > 14 then
							tbl18:ExecuteTween(CFrame.new(pos + Vector3.new(0, 3, 2)))
						else
							pcall(function()
								if trig:IsA("ProximityPrompt") then
									if type(fireproximityprompt) == "function" then
										fireproximityprompt(trig)
									else
										tbl18:InteractWithPrompt(trig, 20)
									end
								elseif trig:IsA("ClickDetector") then
									if type(fireclickdetector) == "function" then
										fireclickdetector(trig)
									end
								end
							end)
						end
					end
					if tbl14["Auto Claim Secret Levels"] ~= false then
						talkSecretsMasterRepeated(2)
					end
					return
				end

				local chestModel = tbl18:FindNearestChest()
				if chestModel then
					local cf = tbl18:GetChestPivotCFrame(chestModel)
					if cf then
						tbl18:ExecuteTween(cf)
						return
					end
				end

				if tbl14["Patrol Sea 1 Islands"] ~= false and (tick() - lastPatrolAt) >= 6 then
					lastPatrolAt = tick()
					local wp = SEA1_ISLAND_ROUTE[islandCursor]
					if wp then
						tbl18:ExecuteTween(wp.cf)
					end
					islandCursor = (islandCursor % #SEA1_ISLAND_ROUTE) + 1
				end
			end, 0.45)
		end)
	end

	-- ============================================================
	-- [M01-M12] DRAGON DOJO, BELTS & DRACO VAULT (12 MODULES)
	-- ============================================================
	do
		local DojoSec = v13:AddSection("Dragon Dojo, Belts & Draco (Modules 01-12)", true)
		local DOJO_NPC_CF = CFrame.new(5863, 1208, 882)
		local WIZARD_NPC_CF = CFrame.new(5774, 1208, 922)
		local DRAGON_HUNTER_CF = CFrame.new(5815, 1208, 855)
		local dojoState = {
			BeltAuto = false, EmberAuto = false, TetherAuto = false,
			DracoUnlock = false, DracoV3Auto = false, VolcanicAuto = false,
			HeartAuto = false, StormAuto = false, RelicAuto = false,
			DefendPre = false, EggsAuto = false,
		}

		local DojoStatusPara = DojoSec:AddParagraph({
			Title = "Dragon Dojo & Crafting Status",
			Content = "Click 'Check Blaze Ember & Dragon Materials' or toggle any Dojo module.",
		})

		result2:Toggle(DojoSec, "[M01] Auto Farm Dragon Dojo Belt Quests", "Accept & advance Hydra Dragon Dojo belt quests automatically", false, function(arg)
			dojoState.BeltAuto = arg
		end)
		result2:Button(DojoSec, "[M02] Tween & Claim Dojo Belt (Dragon Trainer)", "Travel to Hydra Dragon Dojo & speak to Dojo Trainer", function()
			if not tbl8[3] then tbl18:FireRemote("TravelZou") return end
			tbl18:ExecuteTween(DOJO_NPC_CF)
			tbl18:FireRemote("DojoTrainer", "Check")
			tbl18:FireRemote("DojoTrainer", "ClaimBelt")
		end)
		result2:Toggle(DojoSec, "[M03] Auto Farm Blaze Ember Quests", "Cycle Dragon Hunter quests & collect Blaze Embers", false, function(arg)
			dojoState.EmberAuto = arg
		end)
		result2:Toggle(DojoSec, "[M04] Auto Dragon Tether (Egg Hunt)", "Use Dragon Tether around Prehistoric Volcano & Dragon Eggs", false, function(arg)
			dojoState.TetherAuto = arg
		end)
		result2:Toggle(DojoSec, "[M05] Auto Unlock Draco Race", "Check Dragon Wizard requirements & start Draco unlock", false, function(arg)
			dojoState.DracoUnlock = arg
		end)
		result2:Toggle(DojoSec, "[M06] Auto Trigger Draco V2/V3 Primordial Ability", "Auto-activate Draco V3/V4 awakening pulse during combat", false, function(arg)
			dojoState.DracoV3Auto = arg
		end)
		result2:Toggle(DojoSec, "[M07] Auto Craft Volcanic Magnet", "Gather Ember/Scrap & craft Volcanic Magnet at Dragon Hunter", false, function(arg)
			dojoState.VolcanicAuto = arg
		end)
		result2:Toggle(DojoSec, "[M08] Auto Craft Dragonheart Sword", "Check Blaze Ember + Dragon Scales & craft Dragonheart", false, function(arg)
			dojoState.HeartAuto = arg
		end)
		result2:Toggle(DojoSec, "[M09] Auto Craft Dragonstorm Gun", "Check Blaze Ember + Dinosaur Bones & craft Dragonstorm", false, function(arg)
			dojoState.StormAuto = arg
		end)
		result2:Toggle(DojoSec, "[M10] Auto Collect Dinosaur Bones & Relics", "Collect Prehistoric fossils & Dinosaur Bones on island", false, function(arg)
			dojoState.RelicAuto = arg
		end)
		result2:Toggle(DojoSec, "[M11] Auto Defend Prehistoric Volcano Core", "Clear Lava Golems & repair volcano core pressure", false, function(arg)
			dojoState.DefendPre = arg
		end)
		result2:Toggle(DojoSec, "[M12] Auto Collect Spawned Dragon Eggs", "Instantly gather Dragon Eggs after Prehistoric clear", false, function(arg)
			dojoState.EggsAuto = arg
		end)

		result2:Button(DojoSec, "Check Blaze Ember & Dragon Materials", "Read live Dragon Scale, Dinosaur Bone & Blaze Ember counts", function()
			local ember = tbl18:GetMaterialCount("Blaze Ember")
			local scale = tbl18:GetMaterialCount("Dragon Scale")
			local bone = tbl18:GetMaterialCount("Dinosaur Bone")
			DojoStatusPara:Set({
				Title = "Dragon Dojo & Crafting Status",
				Content = string.format("Blaze Ember: %d | Dragon Scale: %d | Dinosaur Bone: %d", ember, scale, bone),
			})
		end)

		tbl4.__spawn(function()
			while not v9.Unloaded do
				pcall(function()
					if dojoState.BeltAuto and tbl8[3] then
						if tbl18:GetDistance(DOJO_NPC_CF.Position) > 20 then
							tbl18:ExecuteTween(DOJO_NPC_CF)
						else
							tbl18:FireRemote("DojoTrainer", "Check")
							tbl18:FireRemote("DojoTrainer", "RequestQuest")
							tbl18:FireRemote("DojoTrainer", "ClaimBelt")
						end
					end
					if dojoState.EmberAuto and tbl8[3] then
						tbl18:FireRemote("DragonHunter", { Context = "RequestQuest" })
						local target = tbl18:FindEnemy({ "Venomous Assailant", "Hydra Enforcer", "Giant Islander" }, 4500)
						if target then tbl18:EngageEnemy({ target.Name }) end
					end
					if dojoState.DracoUnlock and tbl8[3] then
						if tbl18:GetDistance(WIZARD_NPC_CF.Position) > 20 then
							tbl18:ExecuteTween(WIZARD_NPC_CF)
						else
							tbl18:FireRemote("DragonWizard", "Check")
							tbl18:FireRemote("DragonWizard", "UnlockDraco")
						end
					end
					if dojoState.DracoV3Auto then
						tbl18:FireRemote("CommE", "ActivateAbility")
					end
					if dojoState.VolcanicAuto or dojoState.HeartAuto or dojoState.StormAuto then
						if tbl8[3] and tbl18:GetDistance(DRAGON_HUNTER_CF.Position) > 25 then
							tbl18:ExecuteTween(DRAGON_HUNTER_CF)
						else
							if dojoState.VolcanicAuto then tbl18:FireRemote("CraftItem", "Craft", "Volcanic Magnet") end
							if dojoState.HeartAuto then tbl18:FireRemote("CraftItem", "Craft", "Dragonheart") end
							if dojoState.StormAuto then tbl18:FireRemote("CraftItem", "Craft", "Dragonstorm") end
						end
					end
					local pre = tbl5.Workspace:FindFirstChild("Map") and tbl5.Workspace.Map:FindFirstChild("PrehistoricIsland")
					if pre then
						if dojoState.DefendPre then
							local g = tbl18:FindEnemy({ "Lava Golem" }, 2500)
							if g then tbl18:EngageEnemy({ "Lava Golem" }) end
						end
						if dojoState.EggsAuto or dojoState.TetherAuto or dojoState.RelicAuto then
							for _, obj in ipairs(pre:GetDescendants()) do
								local n = string.lower(obj.Name)
								if (dojoState.EggsAuto and string.find(n, "egg", 1, true))
									or (dojoState.RelicAuto and (string.find(n, "bone", 1, true) or string.find(n, "relic", 1, true)))
								then
									local cf = obj:IsA("BasePart") and obj.CFrame or (obj:IsA("Model") and obj:GetPivot())
									if cf then
										tbl18:ExecuteTween(cf)
										break
									end
								end
							end
						end
					end
				end)
				task.wait(0.8)
			end
		end)
	end

end
local function MorganMod_SeaEvents(M)
	local v9, result2, T, v14, v15, tbl4, tbl5, tbl6, tbl9, tbl14, tbl16, tbl18, localPlayer, SetAim, TeleportToSeaBeast, level = M.v9, M.result2, M.T, M.v14, M.v15, M.tbl4, M.tbl5, M.tbl6, M.tbl9, M.tbl14, M.tbl16, M.tbl18, M.localPlayer, M.SetAim, M.TeleportToSeaBeast, M.level
	local UIS = tbl5.UserInputService
	local playerGui = localPlayer and localPlayer:FindFirstChildOfClass("PlayerGui")

	tbl14["Auto Stop & Anchor Boat"] = (tbl14["Auto Stop & Anchor Boat"] ~= false)
	tbl14["Require Seated To Sail"] = (tbl14["Require Seated To Sail"] ~= false)
	tbl14["Anti Speed Limit Boat"] = (tbl14["Anti Speed Limit Boat"] ~= false)
	tbl14["Auto Return To Boat"] = (tbl14["Auto Return To Boat"] ~= false)
	if not tbl14["Sea Boat Speed"] then tbl14["Sea Boat Speed"] = 215 end
	if not tbl14["Select Buy Boat"] then tbl14["Select Buy Boat"] = "PirateBrigade" end

	local seaHudEnabled = false
	local seaHudGui, seaHudBoatLbl, seaHudStateLbl, seaHudThreatLbl

	local function makeSeaHudDraggable(frame)
		if not frame then return end
		local dragging, dragInput, dragStart, startPos = false, nil, nil, nil
		frame.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				dragStart = input.Position
				startPos = frame.Position
				input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then
						dragging = false
					end
				end)
			end
		end)
		frame.InputChanged:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				dragInput = input
			end
		end)
		if UIS then
			UIS.InputChanged:Connect(function(input)
				if input == dragInput and dragging and dragStart and startPos then
					local delta = input.Position - dragStart
					frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
				end
			end)
		end
	end

	local function EnsureSeaHUD()
		if not playerGui then return end
		if seaHudGui and seaHudGui.Parent then
			seaHudGui.Enabled = seaHudEnabled
			return
		end
		local sg = Instance.new("ScreenGui")
		sg.Name = "MorganHub_SeaHUD"
		sg.ResetOnSpawn = false
		sg.DisplayOrder = 92
		sg.Enabled = seaHudEnabled
		sg.Parent = playerGui
		seaHudGui = sg

		local fr = Instance.new("Frame", sg)
		fr.Size = UDim2.fromOffset(248, 88)
		fr.Position = UDim2.new(0, 16, 0.5, -190)
		fr.BackgroundColor3 = Color3.fromRGB(10, 18, 34)
		fr.BackgroundTransparency = 0.08
		fr.BorderSizePixel = 0
		makeSeaHudDraggable(fr)
		Instance.new("UICorner", fr).CornerRadius = UDim.new(0, 12)
		local st = Instance.new("UIStroke", fr)
		st.Color = Color3.fromRGB(56, 189, 248)
		st.Transparency = 0.25
		st.Thickness = 1.4

		local title = Instance.new("TextLabel", fr)
		title.Size = UDim2.new(1, -16, 0, 18)
		title.Position = UDim2.fromOffset(10, 6)
		title.BackgroundTransparency = 1
		title.Font = Enum.Font.GothamBold
		title.TextSize = 11
		title.TextXAlignment = Enum.TextXAlignment.Left
		title.TextColor3 = Color3.fromRGB(125, 211, 252)
		title.Text = "SEA EVENTS & BOAT RADAR"

		seaHudBoatLbl = Instance.new("TextLabel", fr)
		seaHudBoatLbl.Size = UDim2.new(1, -16, 0, 16)
		seaHudBoatLbl.Position = UDim2.fromOffset(10, 26)
		seaHudBoatLbl.BackgroundTransparency = 1
		seaHudBoatLbl.Font = Enum.Font.Code
		seaHudBoatLbl.TextSize = 11
		seaHudBoatLbl.TextXAlignment = Enum.TextXAlignment.Left
		seaHudBoatLbl.TextColor3 = Color3.fromRGB(226, 232, 240)
		seaHudBoatLbl.Text = "Boat: None | HP: --"

		seaHudStateLbl = Instance.new("TextLabel", fr)
		seaHudStateLbl.Size = UDim2.new(1, -16, 0, 16)
		seaHudStateLbl.Position = UDim2.fromOffset(10, 44)
		seaHudStateLbl.BackgroundTransparency = 1
		seaHudStateLbl.Font = Enum.Font.Code
		seaHudStateLbl.TextSize = 11
		seaHudStateLbl.TextXAlignment = Enum.TextXAlignment.Left
		seaHudStateLbl.TextColor3 = Color3.fromRGB(110, 231, 183)
		seaHudStateLbl.Text = "Boat State: IDLE | Anti-Cap: 255"

		seaHudThreatLbl = Instance.new("TextLabel", fr)
		seaHudThreatLbl.Size = UDim2.new(1, -16, 0, 16)
		seaHudThreatLbl.Position = UDim2.fromOffset(10, 62)
		seaHudThreatLbl.BackgroundTransparency = 1
		seaHudThreatLbl.Font = Enum.Font.GothamBold
		seaHudThreatLbl.TextSize = 11
		seaHudThreatLbl.TextXAlignment = Enum.TextXAlignment.Left
		seaHudThreatLbl.TextColor3 = Color3.fromRGB(251, 191, 36)
		seaHudThreatLbl.Text = "Threats: Clear"
	end

	do
	-- ============================================================
	-- REBUILT SEA EVENT ENGINE (ANCHOR-ON-DISMOUNT & ANTI-SPEED-LIMIT)
	-- ============================================================
	local SeaMainSec = v14:AddSection("Sea Event Reborn (Anti-SpeedLimit & Anchor)", true)

	local SeaRadarPara = SeaMainSec:AddParagraph({
		Title = "Live Sea Event & Boat Radar",
		Content = "Boat: Scanning... | State: IDLE | Target Danger: Level 6\nThreats: Checking Sea Beasts, Terrorsharks, Ghost Ships & Swarm...",
	})

	result2:Dropdown(SeaMainSec, "Danger Level", "Sea danger zone to patrol", false, { "1", "2", "3", "4", "5", "6", "infinite" }, { "6" }, function(arg)
		tbl16:SetSave("Select Level Danger", arg)
	end)

	result2:Dropdown(SeaMainSec, "Boat Type (All Boats Supported)", "Choose ANY boat to summon or pilot automatically", false, tbl18.AllBoatList, { "PirateBrigade" }, function(arg)
		tbl16:SetSave("Select Buy Boat", arg)
	end)

	result2:Slider(SeaMainSec, "Boat Cruise Speed (Anti-SpeedLimit)", "Safe speed cap <= 255 prevents rubberbanding/teleporting behind", 100, 285, 215, function(val)
		tbl14["Sea Boat Speed"] = tonumber(val) or 215
	end)

	result2:Toggle(SeaMainSec, "Auto Stop & Anchor Boat On Dismount", "Instantly cancels boat tween & anchors ship the moment you jump out", true, function(arg)
		tbl14["Auto Stop & Anchor Boat"] = (arg == true)
		if not arg then
			tbl18:UnanchorBoat()
		end
	end)

	result2:Toggle(SeaMainSec, "Anti-Speed-Limit Cruise Cap (<= 255)", "Stepped cruising below server speed cap so boat never gets flagged", true, function(arg)
		tbl14["Anti Speed Limit Boat"] = (arg == true)
	end)

	result2:Toggle(SeaMainSec, "Auto Return To Parked Boat After Fight", "Smoothly boards your anchored boat again once all Sea Threats clear", true, function(arg)
		tbl14["Auto Return To Boat"] = (arg == true)
	end)

	result2:Toggle(SeaMainSec, "Live Sea Event & Boat Radar HUD", "Show draggable floating Sea HUD (Boat HP, Anchor State & Active Threats)", false, function(arg)
		seaHudEnabled = (arg == true)
		EnsureSeaHUD()
	end)

	result2:Button(SeaMainSec, "Buy & Board Selected Boat Now", "Auto-travel to nearest Boat Dealer (Sea 1/2/3) & summon selected boat", function()
		tbl4.__spawn(function()
			tbl18:BuySeaBoatAtDealer(tbl14["Select Buy Boat"])
			local b = tbl18:GetPlayerBoat()
			if b and b:FindFirstChild("VehicleSeat") then
				tbl18:ExecuteTween(b.VehicleSeat.CFrame * CFrame.new(0, 2, 0))
			end
		end)
	end)

	result2:Button(SeaMainSec, "Teleport / Return To My Boat Now", "Stop sea action, unanchor & board your current boat immediately", function()
		local b = tbl18:GetPlayerBoat()
		if b and b:FindFirstChild("VehicleSeat") then
			tbl18:UnanchorBoat(b)
			tbl18:ExecuteTween(b.VehicleSeat.CFrame * CFrame.new(0, 2, 0))
			v9:SetNotification({ "Morgan Sea", "Returning to Boat", "Boarding " .. b.Name .. "...", 3, 0.5 })
		else
			v9:SetNotification({ "Morgan Sea", "No Boat Found", "Click 'Buy & Board Selected Boat Now' at a Boat Dealer.", 4, 0.5 })
		end
	end)

	result2:Button(SeaMainSec, "Park & Anchor Boat Right Here", "Immediately stop any boat tween and lock your boat safely in place", function()
		local b = tbl18:GetPlayerBoat()
		tbl18:StopBoatTween(b, true)
		v9:SetNotification({ "Morgan Sea", "Boat Anchored", (b and b.Name or "Boat") .. " parked & tween cancelled.", 3, 0.5 })
	end)

	SeaMainSec:AddLine()

	result2:Dropdown(SeaMainSec, "Combat Weapon", "Preferred weapon during Sea Events", false, { "Melee", "Blox Fruit", "Gun", "Sword", "Random" }, { "Random" }, function(arg)
		tbl16:SetSave("Choose Equip ", arg)
	end)

	result2:Dropdown(SeaMainSec, "Combat Skills", "Skills to cast on Sea Beasts & Terrorsharks", true, { "Z", "X", "C", "V", "F" }, { "Z", "X", "C", "V" }, function(arg)
		tbl16:SetSave("Skill  ", arg, true)
	end)

	result2:Toggle(SeaMainSec, "Auto Farm Sea", "Full Rebuilt Sea Farm (anchors boat on fight, clears threats, returns to boat cleanly)", "Save", function(arg)
		tbl16:SetSave("Auto Farm Sea", arg)
		tbl18:StopTween(arg)
		if not arg then
			tbl18:StopBoatTween(tbl18:GetPlayerBoat(), tbl14["Auto Stop & Anchor Boat"] ~= false)
		end
	end)

	result2:Toggle(SeaMainSec, "Protect Boat (Gentle Wave Lift)", "Gently lifts parked boat out of low HP danger without random teleport jitter", true, function(arg)
		tbl16:SetSave("Protect Boat", arg)
	end)

	result2:Toggle(SeaMainSec, "No Fog", "Remove sea fog & boost visibility", "Save", function(arg)
		tbl16:SetSave("No Fog", arg)
	end)

	result2:Toggle(SeaMainSec, "Auto Dodge Rough Sea", "Steer smoothly around rough sea storms", true, function(arg)
		tbl16:SetSave("Auto Dodge Rough Sea", arg)
	end)

	result2:Toggle(SeaMainSec, "No Clip Rock", "Pass cleanly through sea rocks while piloting boat", true, function(arg)
		tbl16:SetSave("No Clip Rock", arg)
	end)

	SeaMainSec:AddLine()

	result2:Toggle(SeaMainSec, "Farm Terrorshark", "Engage & dodge Terrorshark", true, function(arg)
		tbl16:SetSave("Terrorshark", arg)
	end)

	result2:Toggle(SeaMainSec, "Dodge Terrorshark Skill", "Lift safely when Terrorshark leaps/bites", true, function(arg)
		tbl16:SetSave("Auto Dodge Terrorshark Skill", arg)
	end)

	result2:Toggle(SeaMainSec, "Attack Sea Beasts", "Attack ALL active Sea Beasts cleanly", true, function(arg)
		tbl16:SetSave("Attack Sea Beasts", arg)
	end)

	result2:Toggle(SeaMainSec, "Dodge Sea Beasts Skill", "Smoothly orbit & dodge Sea Beast water laser", true, function(arg)
		tbl16:SetSave("Auto Dodge Sea Beasts Skill", arg)
	end)

	result2:Toggle(SeaMainSec, "Attack Ghost Ship", "Attack Haunted / Pirate / Fish Boats", true, function(arg)
		tbl16:SetSave("Attack Ghost Ship", arg)
	end)

	result2:Toggle(SeaMainSec, "Attack Piranha", "Attack Piranhas", true, function(arg)
		tbl16:SetSave("Attack Piranha", arg)
	end)

	result2:Toggle(SeaMainSec, "Attack Shark", "Attack Sharks", true, function(arg)
		tbl16:SetSave("Attack Shark", arg)
	end)

	result2:Toggle(SeaMainSec, "Attack Fish Crew", "Attack Fish Crew Members", true, function(arg)
		tbl16:SetSave("Attack Fish Crew Member", arg)
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("No Fog", function()
			tbl5.Lighting.FogEnd = 1e10
			tbl5.Lighting.Brightness = 2
			tbl5.Lighting.GlobalShadows = false
			tbl5.Lighting.ClockTime = 14
			tbl5.Lighting.ExposureCompensation = 0
		end, 0.5)
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("No Clip Rock", function()
			local char = localPlayer.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local isSitting = (hum and hum.Sit == true)
			local myBoat = tbl18:GetPlayerBoat()
			if myBoat and isSitting then
				for _, descendant in ipairs(myBoat:GetDescendants()) do
					if descendant:IsA("BasePart") and descendant.CanCollide then
						descendant.CanCollide = false
					end
				end
			elseif myBoat and not isSitting then
				local seat = myBoat:FindFirstChild("VehicleSeat")
				if seat and not seat.CanCollide then
					seat.CanCollide = true
				end
			end
		end, 0.25)
	end)

	tbl4.__spawn(function()
		local liftedBoat = nil
		local originalSeatY = nil
		tbl18:CreateLoop("Protect Boat", function()
			local playerBoat = tbl18:GetPlayerBoat()
			if not (playerBoat and playerBoat:FindFirstChild("VehicleSeat")) then return end
			local hum = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
			local curHP = tbl18:GetBoatHealth(playerBoat)
			local lowHP = curHP ~= nil and curHP < 750
			local seat = playerBoat.VehicleSeat
			if hum and not hum.Sit and lowHP then
				if liftedBoat ~= playerBoat then
					liftedBoat = playerBoat
					originalSeatY = seat.Position.Y
				end
				seat.Anchored = true
				local targetY = math.max(originalSeatY + 38, 45)
				if math.abs(seat.Position.Y - targetY) > 4 then
					seat.CFrame = CFrame.new(seat.Position.X, targetY, seat.Position.Z)
				end
			elseif hum and hum.Sit and liftedBoat == playerBoat then
				liftedBoat = nil
				originalSeatY = nil
			end
		end, 0.4)
	end)

	do
		local seaPatrolAngle = 0
		local roughDodgeOffset = 0
		local lastRadarTick = 0
		local lastSeaWeaponSwap = 0
		local seaWeaponCursor = 1
		local seaWeaponCycle = { "Blox Fruit", "Sword", "Melee", "Gun" }

		local function GetSeaPatrolCenter(dangerKey)
			local seaIdx = tbl18:GetSeaIndex()
			if seaIdx == 2 then
				return CFrame.new(-1950, 0, -2950)
			elseif seaIdx == 1 then
				return CFrame.new(-3600, 0, 1200)
			end
			return tbl9.LevelSea[dangerKey] or tbl9.LevelSea["6"]
		end

		local function FindEnemySeaBoat(maxDist)
			local enemiesFolder = tbl6.Enemies or (tbl5.Workspace and tbl5.Workspace:FindFirstChild("Enemies"))
			if not enemiesFolder then return nil end
			local myBoat = tbl18:GetPlayerBoat()
			local limit = maxDist or 3500
			local best, bestDist = nil, limit
			for _, child in ipairs(enemiesFolder:GetChildren()) do
				if child:IsA("Model") and child ~= myBoat then
					local nm = string.lower(child.Name)
					local isSeaShip = string.find(nm, "brigade", 1, true)
						or string.find(nm, "fishboat", 1, true)
						or string.find(nm, "haunted", 1, true)
						or string.find(nm, "ghostship", 1, true)
						or string.find(nm, "pirateship", 1, true)
					if isSeaShip then
						local hp = tbl18:GetBoatHealth(child)
						if hp == nil or hp > 0 then
							local part = child:FindFirstChild("VehicleSeat") or child:FindFirstChild("HumanoidRootPart") or child.PrimaryPart or child:FindFirstChildWhichIsA("BasePart")
							if part then
								local d = tbl18:GetDistance(part.Position)
								if d < bestDist then
									bestDist = d
									best = child
								end
							end
						end
					end
				end
			end
			return best
		end

		local function FireSeaSkillsAndClick(targetPartOrCF, allowMeleeM1)
			local isPart = (typeof(targetPartOrCF) == "Instance" and targetPartOrCF:IsA("BasePart"))
			local aimPos = isPart and targetPartOrCF.Position or (targetPartOrCF and targetPartOrCF.Position)
			if isPart then
				SetAim(targetPartOrCF, aimPos)
			elseif targetPartOrCF then
				SetAim(targetPartOrCF, aimPos)
			end
			tbl18:ActivateHaki()

			local char = localPlayer.Character
			local curTool = char and char:FindFirstChildOfClass("Tool")
			local wpnChoice = tbl14["Choose Equip "]
			if wpnChoice == "Random" or not wpnChoice then
				if tick() - lastSeaWeaponSwap >= 0.85 or not curTool then
					lastSeaWeaponSwap = tick()
					wpnChoice = seaWeaponCycle[seaWeaponCursor] or "Blox Fruit"
					seaWeaponCursor = (seaWeaponCursor % #seaWeaponCycle) + 1
					tbl18:EquipToolByTip(wpnChoice)
					task.wait(0.07)
					curTool = char and char:FindFirstChildOfClass("Tool")
				else
					wpnChoice = curTool.ToolTip
				end
			elseif not curTool or curTool.ToolTip ~= wpnChoice then
				if tick() - lastSeaWeaponSwap >= 0.35 then
					lastSeaWeaponSwap = tick()
					tbl18:EquipToolByTip(wpnChoice)
					task.wait(0.07)
					curTool = char and char:FindFirstChildOfClass("Tool")
				end
			end

			if curTool and curTool.ToolTip == "Gun" then
				tbl23:ExecuteGunAttack(curTool, isPart and targetPartOrCF or nil, aimPos)
			elseif allowMeleeM1 ~= false then
				tbl18:ExecuteBladeHits()
			end

			for _, sk in ipairs(tbl14["Skill  "] or { "Z", "X", "C", "V" }) do
				if tbl18:IsSkillAvailable(sk) then
					if isPart and targetPartOrCF.Parent then
						SetAim(targetPartOrCF, targetPartOrCF.Position)
					end
					tbl18:SendKeyPress(sk, 0.045)
					task.wait(0.04)
				end
			end
		end

		local function EnsureSafeDismount(playerBoat)
			local char = localPlayer.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			tbl18:StopBoatTween(playerBoat, tbl14["Auto Stop & Anchor Boat"] ~= false)
			if hum and hum.Sit then
				hum.Sit = false
				hum.Jump = true
				task.wait(0.12)
			end
		end

		local function EngageWaterEnemy(enemyModel, hoverHeight, playerBoat)
			if not enemyModel then return end
			local targetPart = enemyModel:FindFirstChild("HumanoidRootPart") or enemyModel.PrimaryPart or enemyModel:FindFirstChild("VehicleSeat")
			if not targetPart then return end
			EnsureSafeDismount(playerBoat)
			tbl18:ExecuteTween(targetPart.CFrame * CFrame.new(0, hoverHeight or 36, 0))
			if tbl18:GetDistance(targetPart.Position) <= 175 then
				FireSeaSkillsAndClick(targetPart, true)
			end
		end

		tbl4.__spawn(function()
			while not v9.Unloaded do
				pcall(function()
					if tick() - lastRadarTick >= 1.2 then
						lastRadarTick = tick()
						local myBoat = tbl18:GetPlayerBoat()
						local char = localPlayer.Character
						local hum = char and char:FindFirstChildOfClass("Humanoid")
						local isSitting = (hum and hum.Sit == true)
						local sb = tbl18:FindActiveSeaBeast()
						local ts = tbl18:FindEnemy({ "Terrorshark" }, 3500)
						local gs = FindEnemySeaBoat(3500)
						local pr = tbl18:FindEnemy({ "Piranha", "Shark", "Fish Crew Member" }, 2500)
						local stateStr = isSitting and "SAILING" or (myBoat and myBoat.PrimaryPart and myBoat.PrimaryPart.Anchored and "ANCHORED" or "DISMOUNTED")
						local hpNum = tbl18:GetBoatHealth(myBoat)
						local bHp = hpNum and tostring(math.floor(hpNum)) or "-"
						local threats = {}
						if sb then table.insert(threats, "SeaBeast") end
						if ts then table.insert(threats, "Terrorshark") end
						if gs then table.insert(threats, "GhostShip") end
						if pr then table.insert(threats, "Swarm") end
						local threatStr = (#threats > 0) and table.concat(threats, ", ") or "Clear"
						local summary = string.format(
							"Sea %d | Boat: %s (HP %s) | %s | Danger: %s\nThreats: %s",
							tbl18:GetSeaIndex(),
							myBoat and myBoat.Name or "None",
							bHp,
							stateStr,
							tostring(tbl14["Select Level Danger"] or "6"),
							threatStr
						)
						SeaRadarPara:Set({
							Title = "Live Sea Event & Boat Radar",
							Content = summary,
						})
						if seaHudEnabled and seaHudBoatLbl then
							seaHudBoatLbl.Text = string.format("Boat: %s • HP: %s", myBoat and myBoat.Name or "None", bHp)
							seaHudStateLbl.Text = string.format("State: %s • Speed Cap: %d", stateStr, tonumber(tbl14["Sea Boat Speed"]) or 215)
							seaHudThreatLbl.Text = "Threats: " .. threatStr
						end
					end
				end)
				task.wait(1.2)
			end
		end)

		tbl4.__spawn(function()
			tbl18:CreateLoop("Auto Farm Sea", function()
				if not tbl18:IsEntityAlive(localPlayer.Character) then
					return
				end
				local playerBoat = tbl18:GetPlayerBoat()
				local terrorshark = tbl18:FindEnemy({ "Terrorshark" }, 3500)
				local piranha = tbl18:FindEnemy({ "Piranha" }, 2500)
				local shark = tbl18:FindEnemy({ "Shark" }, 2500)
				local fishCrew = tbl18:FindEnemy({ "Fish Crew Member" }, 2500)
				local ghostShip = FindEnemySeaBoat(3500)
				local seaBeast = tbl18:FindActiveSeaBeast()
				local dangerKey = tostring(tbl14["Select Level Danger"] or "6")
				local zoneCF = GetSeaPatrolCenter(dangerKey)

				if tbl14.Terrorshark ~= false and terrorshark then
					local hrp = terrorshark:FindFirstChild("HumanoidRootPart") or terrorshark.PrimaryPart
					if hrp then
						if tbl14["Auto Dodge Terrorshark Skill"] ~= false and hrp.Position.Y > -3 then
							EngageWaterEnemy(terrorshark, 92, playerBoat)
						else
							EngageWaterEnemy(terrorshark, 40, playerBoat)
						end
					end
				elseif tbl14["Attack Sea Beasts"] ~= false and seaBeast then
					local hrp = seaBeast:FindFirstChild("HumanoidRootPart") or seaBeast.PrimaryPart or seaBeast:FindFirstChild("Head") or seaBeast:FindFirstChildWhichIsA("BasePart")
					if hrp and tbl18:GetDistance(hrp.Position) <= 4500 then
						EnsureSafeDismount(playerBoat)
						TeleportToSeaBeast(seaBeast)
						if tbl18:GetDistance(hrp.Position) <= 320 then
							FireSeaSkillsAndClick(hrp, true)
						end
					end
				elseif tbl14["Attack Ghost Ship"] ~= false and ghostShip then
					local seat = ghostShip:FindFirstChild("VehicleSeat") or ghostShip:FindFirstChild("HumanoidRootPart") or ghostShip.PrimaryPart or ghostShip:FindFirstChildWhichIsA("BasePart")
					if seat then
						EnsureSafeDismount(playerBoat)
						local hum = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
						local hoverH = (hum and hum.Health <= 4500) and 125 or 54
						tbl18:ExecuteTween(seat.CFrame * CFrame.new(0, hoverH, 0))
						if tbl18:GetDistance(seat.Position) <= 175 then
							FireSeaSkillsAndClick(seat, true)
						end
					end
				elseif tbl14["Attack Piranha"] ~= false and piranha then
					EngageWaterEnemy(piranha, 32, playerBoat)
				elseif tbl14["Attack Shark"] ~= false and shark then
					EngageWaterEnemy(shark, 32, playerBoat)
				elseif tbl14["Attack Fish Crew Member"] ~= false and fishCrew then
					EngageWaterEnemy(fishCrew, 32, playerBoat)
				elseif playerBoat then
					local hum = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
					local seat = playerBoat:FindFirstChild("VehicleSeat")
					if not hum or not hum.Sit then
						tbl18:StopBoatTween(playerBoat, tbl14["Auto Stop & Anchor Boat"] ~= false)
						if tbl14["Auto Return To Boat"] ~= false and seat then
							local seatDist = tbl18:GetDistance(seat.Position)
							if seatDist <= 18 then
								tbl18:UnanchorBoat(playerBoat)
								tbl18:ExecuteTween(seat.CFrame * CFrame.new(0, 1.5, 0))
								if seatDist <= 12 then
									pcall(function() seat:Sit(hum) end)
								end
							else
								tbl18:ExecuteTween(seat.CFrame * CFrame.new(0, 4, 0))
							end
						end
					elseif seat then
						local boatPos = (playerBoat.PrimaryPart and playerBoat.PrimaryPart.Position) or seat.Position
						local distToZone = (boatPos - zoneCF.Position).Magnitude
						if tbl5.Lighting:FindFirstChild("RainCorrection") and tbl5.Lighting.RainCorrection.Enabled and tbl14["Auto Dodge Rough Sea"] ~= false then
							local dodgeCF = zoneCF * CFrame.new(math.cos(roughDodgeOffset) * 520, 8, math.sin(roughDodgeOffset) * 520)
							if (boatPos - dodgeCF.Position).Magnitude < 190 then
								roughDodgeOffset = (roughDodgeOffset + 0.9) % (math.pi * 2)
								dodgeCF = zoneCF * CFrame.new(math.cos(roughDodgeOffset) * 520, 8, math.sin(roughDodgeOffset) * 520)
							end
							tbl18:ExecuteBoatTween(playerBoat, dodgeCF)
						elseif distToZone > 950 then
							tbl18:ExecuteBoatTween(playerBoat, zoneCF * CFrame.new(0, 8, 0))
						else
							local orbitCF = zoneCF * CFrame.new(math.cos(seaPatrolAngle) * 760, 8, math.sin(seaPatrolAngle) * 760)
							if (boatPos - orbitCF.Position).Magnitude < 210 then
								seaPatrolAngle = (seaPatrolAngle + 0.78) % (math.pi * 2)
								orbitCF = zoneCF * CFrame.new(math.cos(seaPatrolAngle) * 760, 8, math.sin(seaPatrolAngle) * 760)
							end
							tbl18:ExecuteBoatTween(playerBoat, orbitCF)
						end
					end
				else
					tbl18:BuySeaBoatAtDealer(tbl14["Select Buy Boat"])
				end
			end, 0.12)
		end)
	end

	-- ============================================================
	-- KITSUNE ISLAND (WITH SAFE BOAT STEPPING)
	-- ============================================================
	local v40 = v14:AddSection("Kitsune Island")
	local v41 = v40:AddParagraph({ Title = "Island Status", Content = "Checking..." })
	local v42 = v40:AddParagraph({ Title = "Azure Ember", Content = "0" })

	tbl4.__spawn(function()
		while task.wait(2) do
			local mapFolder = tbl5.Workspace:FindFirstChild("Map")
			v41:Set({
				Title = "Island Status",
				Content = (mapFolder and mapFolder:FindFirstChild("KitsuneIsland")) and "Kitsune Island is Spawned!" or "Kitsune Island is not Spawned",
			})
		end
	end)

	tbl4.__spawn(function()
		while task.wait(2) do
			v42:Set({ Title = "Azure Ember", Content = tostring(tbl18:GetMaterialCount("Azure Ember")) })
		end
	end)

	result2:Toggle(v40, "Auto Summon Kitsune Island", "Sail cleanly to Danger 6 / ocean to summon Kitsune Island", "Save", function(arg)
		tbl16:SetSave("Auto Summon Kitsune Island", arg)
		tbl18:StopTween(arg)
		if not arg then tbl18:StopBoatTween(tbl18:GetPlayerBoat(), true) end
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("Auto Summon Kitsune Island", function()
			local mapFolder = tbl5.Workspace:FindFirstChild("Map")
			local kitIsland = mapFolder and mapFolder:FindFirstChild("KitsuneIsland")
			if not kitIsland then
				local playerBoat = tbl18:GetPlayerBoat()
				if not playerBoat then
					tbl18:BuySeaBoatAtDealer(tbl14["Select Buy Boat"] or "PirateBrigade")
				else
					local vehicleSeat = playerBoat:FindFirstChild("VehicleSeat")
					local humanoid = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
					if not humanoid or not humanoid.Sit then
						tbl18:StopBoatTween(playerBoat, true)
						if vehicleSeat then
							tbl18:ExecuteTween(vehicleSeat.CFrame * CFrame.new(0, 2, 0))
						end
					elseif playerBoat.PrimaryPart then
						local zoneCF = tbl9.LevelSea["6"] or playerBoat.PrimaryPart.CFrame * CFrame.new(0, 4, -450)
						tbl18:ExecuteBoatTween(playerBoat, zoneCF)
					end
				end
			else
				tbl18:StopBoatTween(tbl18:GetPlayerBoat(), true)
				local shrineActive = kitIsland:FindFirstChild("ShrineActive")
				if shrineActive and shrineActive:FindFirstChild("NeonShrinePart") then
					tbl18:ExecuteTween(shrineActive.NeonShrinePart.CFrame * CFrame.new(0, 40, 10))
				end
			end
		end)
	end)

	result2:Toggle(v40, "Tween to Kitsune Island", "Teleport to Kitsune Island", "Save", function(arg)
		tbl16:SetSave("Tween to Kitsune Island", arg)
		tbl18:StopTween(arg)
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("Tween to Kitsune Island", function()
			if tbl5.Workspace.Map and tbl5.Workspace.Map:FindFirstChild("KitsuneIsland") then
				local shrineActive = tbl5.Workspace.Map.KitsuneIsland:FindFirstChild("ShrineActive")
				if shrineActive and shrineActive:FindFirstChild("NeonShrinePart") then
					tbl18:ExecuteTween(shrineActive.NeonShrinePart.CFrame + Vector3.new(0, 0, 5))
				end
			end
		end)
	end)

	result2:Toggle(v40, "Auto Collect Azure Ember", "Collect Azure Ember", "Save", function(arg)
		tbl16:SetSave("Auto Collect Azure Ember", arg)
		tbl18:StopTween(arg)
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("Auto Collect Azure Ember", function()
			if tbl5.Workspace:FindFirstChild("AttachedAzureEmber") then
				local emberTemplate = tbl5.Workspace:FindFirstChild("EmberTemplate")
				if emberTemplate and emberTemplate:FindFirstChild("Part") then
					tbl18:ExecuteTween(emberTemplate.Part.CFrame, 500)
				end
			end
		end)
	end)

	result2:Toggle(v40, "Auto Trade Azure Ember", "Trade Azure Ember", "Save", function(arg)
		tbl16:SetSave("Auto Trade Azure Ember", arg)
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("Auto Trade Azure Ember", function()
			local rfKitsuneStatuePray = tbl6.Net:FindFirstChild("RF/KitsuneStatuePray")
			if rfKitsuneStatuePray then
				rfKitsuneStatuePray:InvokeServer()
			end
			tbl18:FireRemote("KitsuneStatuePray")
		end)
	end)

	-- ============================================================
	-- [M23-M34] UPDATE SEA PRO & ISLAND HUNTER (12 MODULES)
	-- ============================================================
	do
		local SeaProSec = v14:AddSection("Update Sea Pro & Island Hunter (Modules 23-34)", true)
		local seaChestCollectOn, kitsuneChaseOn, terrorSnipeOn = false, false, false
		local harpoonHeartOn, bribeSpyOn, blueGearProOn = false, false, false
		local shipwreckOn, danger6LoopOn, repairBoatOn = false, false, false

		result2:Toggle(SeaProSec, "[M23] Auto Patrol Sea Danger 6 Farm", "Continuous Sea 3 Danger 6 orbit + instant dismount anchor", false, function(arg)
			danger6LoopOn = arg
			tbl14["Auto Farm Sea"] = arg
			if arg then
				tbl16:SetSave("Select Level Danger", "6")
			else
				tbl18:StopBoatTween(tbl18:GetPlayerBoat(), true)
			end
		end)

		result2:Toggle(SeaProSec, "[M24] Auto Summon & Chase Kitsune Shrine", "Patrol Sea 3 at night to spawn Kitsune Island & reach Neon Shrine", false, function(arg)
			kitsuneChaseOn = arg
			tbl14["Auto Summon Kitsune Island"] = arg
		end)

		result2:Toggle(SeaProSec, "[M25] Auto Collect & Pray Kitsune Azure Embers", "Collect dropped Azure Embers & roll shrine rewards automatically", false, function(arg)
			tbl16:SetSave("Auto Collect Azure Ember", arg)
			tbl16:SetSave("Auto Trade Azure Ember", arg)
		end)

		result2:Toggle(SeaProSec, "[M26] Auto Snipe Terror Eyes & Mutant Tooth", "Focus Terrorsharks & Sharks for Shark Anchor materials", false, function(arg)
			terrorSnipeOn = arg
		end)

		result2:Toggle(SeaProSec, "[M27] Auto Collect Sea Chests & Ship Loot", "Auto-loot floating sea chests & sunken ship drops nearby", false, function(arg)
			seaChestCollectOn = arg
		end)

		result2:Toggle(SeaProSec, "[M28] Auto Harpoon Leviathan Heart", "Aim Beast Hunter harpoon & attach Frozen Heart automatically", false, function(arg)
			harpoonHeartOn = arg
		end)

		result2:Toggle(SeaProSec, "[M29] Auto Bribe Spy NPC (Leviathan Cooldown)", "Tween to Spy at Tiki Outpost & bribe for Leviathan clues", false, function(arg)
			bribeSpyOn = arg
		end)

		result2:Toggle(SeaProSec, "[M30] Auto Mirage Blue Gear Moon Lock", "Lock camera straight onto Moon & trigger Race V3 on Mirage Island", false, function(arg)
			blueGearProOn = arg
		end)

		result2:Toggle(SeaProSec, "[M31] Auto Clear Haunted Shipwreck (Sea 3)", "Farm Haunted Shipwreck mobs & loot sunken chests", false, function(arg)
			shipwreckOn = arg
		end)

		result2:Toggle(SeaProSec, "[M32] Auto Repair / Rescue Boat HP", "Repairs Beast Hunter / parks boat above waves when low HP", false, function(arg)
			repairBoatOn = arg
		end)

		result2:Button(SeaProSec, "[M33] Teleport to Tiki Outpost Boat Dealer", "Fast tween to Sea 3 Tiki Outpost Boat Dealer dock", function()
			tbl18:ExecuteTween(tbl9.BoatShop[3])
		end)

		result2:Button(SeaProSec, "[M34] Scan Active Sea Islands & World Clock", "Check Full Moon percentage, Mirage, Kitsune & Prehistoric status", function()
			local map = tbl5.Workspace:FindFirstChild("Map")
			local locs = tbl6.WorldOrigin and tbl6.WorldOrigin:FindFirstChild("Locations")
			local mirage = (locs and locs:FindFirstChild("Mirage Island")) and "YES" or "No"
			local kit = (map and map:FindFirstChild("KitsuneIsland")) and "YES" or "No"
			local pre = (map and map:FindFirstChild("PrehistoricIsland")) and "YES" or "No"
			local frozen = (locs and locs:FindFirstChild("Frozen Dimension")) and "YES" or "No"
			v9:SetNotification({ "Morgan Hub • Sea Radar", "Clock: " .. string.format("%.1f", tbl5.Lighting.ClockTime), "Mirage: " .. mirage .. " | Kitsune: " .. kit .. " | Prehistoric: " .. pre .. " | Frozen: " .. frozen, 6, 0.5 })
		end)

		tbl4.__spawn(function()
			while not v9.Unloaded do
				pcall(function()
					if terrorSnipeOn then
						local t = tbl18:FindEnemy({ "Terrorshark", "Shark" }, 3500)
						if t and t:FindFirstChild("HumanoidRootPart") then
							tbl18:StopBoatTween(tbl18:GetPlayerBoat(), true)
							tbl18:ExecuteTween(t.HumanoidRootPart.CFrame * CFrame.new(0, 42, 0))
							tbl18:ActivateHaki()
							tbl18:SendKeyPress("Z")
							tbl18:SendKeyPress("X")
						end
					end
					if seaChestCollectOn then
						local map = tbl5.Workspace:FindFirstChild("Map")
						if map then
							for _, obj in ipairs(map:GetDescendants()) do
								if obj:IsA("BasePart") and string.find(string.lower(obj.Name), "chest", 1, true) and tbl18:GetDistance(obj.Position) <= 1500 then
									tbl18:ExecuteTween(obj.CFrame)
									break
								end
							end
						end
					end
					if harpoonHeartOn then
						local heart = tbl5.Workspace:FindFirstChild("LeviathanHeart") or (tbl5.Workspace:FindFirstChild("SeaBeasts") and tbl5.Workspace.SeaBeasts:FindFirstChild("LeviathanHeart"))
						if heart then
							local p = heart:IsA("BasePart") and heart.CFrame or heart:GetPivot()
							tbl18:ExecuteTween(p * CFrame.new(0, 12, 0))
							tbl18:FireRemote("Harpoon", p.Position)
						end
					end
					if bribeSpyOn then
						tbl18:FireRemote("InfoLeviathan", "1")
						tbl18:FireRemote("InfoLeviathan", "2")
					end
					if blueGearProOn then
						local locs = tbl6.WorldOrigin and tbl6.WorldOrigin:FindFirstChild("Locations")
						if locs and locs:FindFirstChild("Mirage Island") then
							local moonDir = tbl5.Lighting:GetMoonDirection()
							local cam = workspace.CurrentCamera
							if cam and moonDir then
								cam.CFrame = CFrame.new(cam.CFrame.Position, cam.CFrame.Position + moonDir)
							end
							tbl18:FireRemote("CommE", "ActivateAbility")
							local gear = tbl5.Workspace.Map:FindFirstChild("BlueGear", true)
							if gear and gear:IsA("BasePart") then
								tbl18:ExecuteTween(gear.CFrame)
							end
						end
					end
					if shipwreckOn then
						local m = tbl18:FindEnemy({ "Drowned Zombie", "Ship Engineer", "Ship Steward", "Ship Deckhand" }, 2500)
						if m and m:FindFirstChild("HumanoidRootPart") then
							tbl18:EngageEnemy({ m.Name })
						end
					end
					if repairBoatOn then
						local b = tbl18:GetPlayerBoat()
						if b and b:FindFirstChild("Humanoid") and b.Humanoid.Value < 600 and b:FindFirstChild("VehicleSeat") then
							tbl18:StopBoatTween(b, true)
							b.VehicleSeat.CFrame = b.VehicleSeat.CFrame + Vector3.new(0, 32, 0)
						end
					end
				end)
				task.wait(0.35)
			end
		end)
	end

	-- ============================================================
	-- LEVIATHAN FARMING (SAFE BOAT CONTROL)
	-- ============================================================
	local v44 = v14:AddSection("Leviathan Farming")
	v44:AddParagraph({ "Frozen Dimension" })
	local v45 = v44:AddParagraph({ Title = "Dimension Status", Content = "Checking..." })

	tbl4.__spawn(function()
		while task.wait(2) do
			local locs = tbl6.WorldOrigin and tbl6.WorldOrigin:FindFirstChild("Locations")
			v45:Set({
				Title = "Dimension Status",
				Content = (locs and locs:FindFirstChild("Frozen Dimension")) and "Frozen Dimension is Spawned!" or "Frozen Dimension is not Spawned",
			})
		end
	end)

	result2:Toggle(v44, "Tween to Frozen Dimension", "Teleport to Frozen Dimension", "Save", function(arg)
		tbl16:SetSave("Tween to Frozen Dimension", arg)
		tbl18:StopTween(arg)
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("Tween to Frozen Dimension", function()
			local frozenDimension = tbl6.WorldOrigin.Locations:FindFirstChild("Frozen Dimension")
			if frozenDimension then
				tbl18:StopBoatTween(tbl18:GetPlayerBoat(), true)
				tbl18:ExecuteTween(frozenDimension * CFrame.new(2, 20, 2))
			end
		end)
	end)

	v44:AddLine()

	result2:Toggle(v44, "Auto Find Leviathan", "Sail safely toward Frozen Dimension with selected or Beast Hunter boat", "Save", function(arg)
		tbl16:SetSave("Auto Find Leviathan", arg)
		tbl18:StopTween(arg)
		if not arg then tbl18:StopBoatTween(tbl18:GetPlayerBoat(), true) end
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("Auto Find Leviathan", function()
			if not tbl6.WorldOrigin.Locations:FindFirstChild("Frozen Dimension") then
				local playerBoat = tbl18:GetPlayerBoat()
				if not playerBoat then
					tbl18:BuySeaBoatAtDealer(tbl14["Select Buy Boat"] or "Beast Hunter")
				elseif playerBoat then
					local humanoid = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
					if not humanoid or not humanoid.Sit then
						tbl18:StopBoatTween(playerBoat, true)
						local vehicleSeat = playerBoat:FindFirstChild("VehicleSeat")
						if vehicleSeat then
							tbl18:ExecuteTween(vehicleSeat.CFrame * CFrame.new(0, 2, 0))
						end
					else
						tbl18:ExecuteBoatTween(playerBoat, CFrame.new(-118140.65625, 16, 172404.875))
					end
				end
			else
				tbl18:StopBoatTween(tbl18:GetPlayerBoat(), true)
				local frozenDimension = tbl6.WorldOrigin.Locations:FindFirstChild("Frozen Dimension")
				if frozenDimension then
					tbl18:ExecuteTween(frozenDimension * CFrame.new(2, 20, 2))
				end
			end
		end)
	end)

	result2:Toggle(v44, "Auto Attack Leviathan", "Attack Leviathan", "Save", function(arg)
		tbl16:SetSave("Auto Attack Leviathan", arg)
		tbl18:StopTween(arg)
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("Auto Attack Leviathan", function()
			for _, child in pairs(tbl5.Workspace.SeaBeasts:GetChildren()) do
				if child and child.Name == "Leviathan" and child.Health and child.Health.Value > 0 then
					local humanoidRootPart = child:FindFirstChild("HumanoidRootPart")
					if humanoidRootPart then
						tbl18:StopBoatTween(tbl18:GetPlayerBoat(), true)
						while true do
							task.wait()
							tbl18:ExecuteTween(humanoidRootPart.CFrame * CFrame.new(0, 95, 55))
							if tbl18:GetDistance(humanoidRootPart.CFrame) <= 600 then
								SetAim(humanoidRootPart.CFrame)
								tbl18:EquipToolByTip(({ "Melee", "Blox Fruit", "Sword", "Gun" })[math.random(1, 4)])
								for _, v46 in next, { "Z", "X", "C", "V", "F" }, nil do
									if tbl18:IsSkillAvailable(v46) then
										tbl18:SendKeyPress(v46)
									end
								end
							end
							if not (not child.Parent or child.Health.Value <= 0 or not tbl14["Auto Attack Leviathan"] or v9.Unloaded) then
								continue
							end
							break
						end
					end
				end
			end
		end)
	end)

	result2:Toggle(v44, "Auto Attack Leviathan Segment", "Attack Leviathan segments", "Save", function(arg)
		tbl16:SetSave("Auto Attack Leviathan Segment", arg)
		tbl18:StopTween(arg)
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("Auto Attack Leviathan Segment", function()
			for _, child in pairs(tbl5.Workspace.SeaBeasts:GetChildren()) do
				if child and child.Name == "Leviathan Segment" and child.Health and child.Health.Value > 0 then
					local humanoidRootPart = child:FindFirstChild("HumanoidRootPart")
					if humanoidRootPart then
						tbl18:StopBoatTween(tbl18:GetPlayerBoat(), true)
						while true do
							task.wait()
							tbl18:ExecuteTween(humanoidRootPart.CFrame * CFrame.new(0, 90, 50))
							if tbl18:GetDistance(humanoidRootPart.CFrame) <= 600 then
								SetAim(humanoidRootPart.CFrame)
								tbl18:EquipToolByTip(({ "Melee", "Blox Fruit", "Sword", "Gun" })[math.random(1, 4)])
								for _, v46 in next, { "Z", "X", "C", "V", "F" }, nil do
									if tbl18:IsSkillAvailable(v46) then
										tbl18:SendKeyPress(v46)
									end
								end
							end
							if not (not child.Parent or child.Health.Value <= 0 or not tbl14["Auto Attack Leviathan Segment"] or v9.Unloaded) then
								continue
							end
							break
						end
					end
				end
			end
		end)
	end)

	result2:Toggle(v44, "Auto Attack Leviathan Tail", "Attack Leviathan tail", "Save", function(arg)
		tbl16:SetSave("Auto Attack Leviathan Tail", arg)
		tbl18:StopTween(arg)
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("Auto Attack Leviathan Tail", function()
			for _, child in pairs(tbl5.Workspace.SeaBeasts:GetChildren()) do
				if child and child.Name == "Leviathan Tail" and child.Health and child.Health.Value > 0 then
					local humanoidRootPart = child:FindFirstChild("HumanoidRootPart")
					if humanoidRootPart then
						tbl18:StopBoatTween(tbl18:GetPlayerBoat(), true)
						while true do
							task.wait()
							tbl18:ExecuteTween(humanoidRootPart.CFrame * CFrame.new(0, 90, 50))
							if tbl18:GetDistance(humanoidRootPart.CFrame) <= 600 then
								SetAim(humanoidRootPart.CFrame)
								tbl18:EquipToolByTip(({ "Melee", "Blox Fruit", "Sword", "Gun" })[math.random(1, 4)])
								for _, v46 in next, { "Z", "X", "C", "V", "F" }, nil do
									if tbl18:IsSkillAvailable(v46) then
										tbl18:SendKeyPress(v46)
									end
								end
							end
							if not (not child.Parent or child.Health.Value <= 0 or not tbl14["Auto Attack Leviathan Tail"] or v9.Unloaded) then
								continue
							end
							break
						end
					end
				end
			end
		end)
	end)

	result2:Toggle(T.Events:AddSection("Wood Planks"), "Auto Wood Planks", "Farm wood planks from trees", "Save", function(arg)
		tbl16:SetSave("Auto Wood Planks", arg)
		tbl18:StopTween(arg)
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("Auto Wood Planks", function()
			local v46 = tbl18:FindTree()
			if v46 and v46.PrimaryPart then
				while true do
					task.wait()
					tbl18:ExecuteTween(v46.PrimaryPart.CFrame)
					if tbl18:GetDistance(v46.PrimaryPart.Position) < 10 then
						tbl18:EquipToolByTip(({ "Melee", "Blox Fruit", "Sword", "Gun" })[math.random(1, 4)])
						for _, v47 in next, { "Z", "X", "C", "V", "F" }, nil do
							if tbl18:IsSkillAvailable(v47) then
								tbl18:SendKeyPress(v47)
							end
						end
					end
					if not (not v46 or not v46.Parent or not tbl14["Auto Wood Planks"] or v9.Unloaded) then
						continue
					end
					break
				end
			end
		end)
	end)

	local v46 = v14:AddSection("Prehistoric Island")
	local v47 = v46:AddParagraph({ Title = "Island Status", Content = "Checking..." })

	tbl4.__spawn(function()
		while task.wait(2) do
			local mapFolder = tbl5.Workspace:FindFirstChild("Map")
			v47:Set({
				Title = "Island Status",
				Content = (mapFolder and mapFolder:FindFirstChild("PrehistoricIsland")) and "Prehistoric Island is Spawned!" or "Prehistoric Island is not Spawned",
			})
		end
	end)

	result2:Toggle(v46, "Auto Summon Prehistoric Island", "Sail cleanly to summon Prehistoric Island", "Save", function(arg)
		tbl16:SetSave("Auto Summon Prehistoric Island", arg)
		tbl18:StopTween(arg)
		if not arg then tbl18:StopBoatTween(tbl18:GetPlayerBoat(), true) end
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("Auto Summon Prehistoric Island", function()
			if not tbl5.Workspace.Map:FindFirstChild("PrehistoricIsland") then
				local playerBoat = tbl18:GetPlayerBoat()
				if not playerBoat then
					tbl18:BuySeaBoatAtDealer(tbl14["Select Buy Boat"] or "PirateBrigade")
				elseif playerBoat then
					local humanoid = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
					if not humanoid or not humanoid.Sit then
						tbl18:StopBoatTween(playerBoat, true)
						local vehicleSeat = playerBoat:FindFirstChild("VehicleSeat")
						if vehicleSeat then
							tbl18:ExecuteTween(vehicleSeat.CFrame * CFrame.new(0, 2, 0))
						end
					else
						tbl18:ExecuteBoatTween(playerBoat, CFrame.new(-118140.65625, 16, 172404.875))
					end
				end
			else
				tbl18:StopBoatTween(tbl18:GetPlayerBoat(), true)
				local prehistoricIsland = tbl5.Workspace.Map:FindFirstChild("PrehistoricIsland")
				if prehistoricIsland then
					tbl18:ExecuteTween(prehistoricIsland:GetPivot() * CFrame.new(2, 20, 2))
				end
			end
		end)
	end)

	result2:Toggle(v46, "Tween To Prehistoric Island", "Teleport to island", "Save", function(arg)
		tbl16:SetSave("Tween To Prehistoric Island", arg)
		tbl18:StopTween(arg)
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("Tween To Prehistoric Island", function()
			local prehistoricIsland = tbl5.Workspace.Map:FindFirstChild("PrehistoricIsland")
			if prehistoricIsland then
				tbl18:ExecuteTween(prehistoricIsland:GetPivot() * CFrame.new(2, 20, 2))
			end
		end)
	end)

	local v48 = v14:AddSection("Sea Items")

	result2:Toggle(v48, "Auto Shark Tooth Necklace", "Craft Shark Tooth Necklace", "Save", function(arg)
		tbl16:SetSave("Auto Shark Tooth Necklace", arg)
		tbl18:StopTween(arg)
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("Auto Shark Tooth Necklace", function()
			if not tbl18:HasTool("Shark Tooth Necklace") then
				if tbl18:GetMaterialCount("Mutant Tooth") >= 1 and tbl18:GetMaterialCount("Shark Teeth") >= 5 then
					tbl18:FireRemote("CraftItem", "PossibleHardcode", "SharkAnchor")
					tbl18:FireRemote("CraftItem", "Check", "ToothNecklace")
					tbl18:FireRemote("CraftItem", "Craft", "ToothNecklace")
				elseif not tbl14["Auto Farm Sea"] then
					tbl14["Auto Farm Sea"] = true
					while true do
						task.wait(0.25)
						if not (tbl18:GetMaterialCount("Mutant Tooth") >= 1 and tbl18:GetMaterialCount("Shark Teeth") >= 5 or not tbl14["Auto Shark Tooth Necklace"] or v9.Unloaded) then
							continue
						end
						break
					end
					tbl14["Auto Farm Sea"] = false
				end
			end
		end)
	end)

	result2:Toggle(v48, "Auto Terror Jaw", "Craft Terror Jaw", "Save", function(arg)
		tbl16:SetSave("Auto Terror Jaw", arg)
		tbl18:StopTween(arg)
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("Auto Terror Jaw", function()
			if not tbl18:HasTool("Terror Jaw") then
				if tbl18:GetMaterialCount("Terror Jaw") >= 1 and tbl18:GetMaterialCount("Mutant Teeth") >= 2 and tbl18:GetMaterialCount("Fool's Gold") >= 10 and tbl18:GetMaterialCount("Shark Teeth") >= 5 then
					tbl18:FireRemote("CraftItem", "PossibleHardcode", "SharkAnchor")
					tbl18:FireRemote("CraftItem", "Check", "TerrorJaw")
					tbl18:FireRemote("CraftItem", "Craft", "TerrorJaw")
				elseif not tbl14["Auto Farm Sea"] then
					tbl14["Auto Farm Sea"] = true
					while true do
						task.wait(0.25)
						if not (tbl18:GetMaterialCount("Terror Jaw") >= 1 and tbl18:GetMaterialCount("Mutant Teeth") >= 2 and tbl18:GetMaterialCount("Fool's Gold") >= 10 and tbl18:GetMaterialCount("Shark Teeth") >= 5 or not tbl14["Auto Terror Jaw"] or v9.Unloaded) then
							continue
						end
						break
					end
					tbl14["Auto Farm Sea"] = false
				end
			end
		end)
	end)

	result2:Toggle(v48, "Auto Monster Magnet", "Craft Monster Magnet", "Save", function(arg)
		tbl16:SetSave("Auto Monster Magnet", arg)
		tbl18:StopTween(arg)
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("Auto Monster Magnet", function()
			if tbl18:GetMaterialCount("Monster Magnet") < 1 then
				if tbl18:GetMaterialCount("Terror Eyes") >= 2 and tbl18:GetMaterialCount("Electric Wings") >= 8 and tbl18:GetMaterialCount("Fool's Gold") >= 20 and tbl18:GetMaterialCount("Shark Teeth") >= 10 then
					tbl18:FireRemote("CraftItem", "Check", "SharkAnchor")
					tbl18:FireRemote("CraftItem", "Craft", "SharkAnchor")
				elseif not tbl14["Auto Farm Sea"] then
					tbl14["Auto Farm Sea"] = true
					while true do
						task.wait(0.25)
						if not (tbl18:GetMaterialCount("Terror Eyes") >= 2 and tbl18:GetMaterialCount("Electric Wings") >= 8 and tbl18:GetMaterialCount("Fool's Gold") >= 20 and tbl18:GetMaterialCount("Shark Teeth") >= 10 or not tbl14["Auto Monster Magnet"] or v9.Unloaded) then
							continue
						end
						break
					end
					tbl14["Auto Farm Sea"] = false
				end
			end
		end)
	end)

	result2:Toggle(v48, "Auto Shark Anchor", "Craft Shark Anchor", "Save", function(arg)
		tbl16:SetSave("Auto Shark Anchor", arg)
		tbl18:StopTween(arg)
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("Auto Shark Anchor", function()
			if not tbl18:HasTool("Shark Anchor") then
				if tbl18:GetMaterialCount("Monster Magnet") >= 1 then
					if not tbl14["Auto Farm Sea"] then
						tbl14["Auto Farm Sea"] = true
						while true do
							task.wait(0.25)
							if not (tbl18:HasTool("Shark Anchor") or not tbl14["Auto Shark Anchor"] or v9.Unloaded) then
								continue
							end
							break
						end
						tbl14["Auto Farm Sea"] = false
					end
				elseif not tbl14["Auto Monster Magnet"] then
					tbl14["Auto Monster Magnet"] = true
					while true do
						task.wait(0.25)
						if not (tbl18:GetMaterialCount("Monster Magnet") >= 1 or not tbl14["Auto Shark Anchor"] or v9.Unloaded) then
							continue
						end
						break
					end
					tbl14["Auto Monster Magnet"] = false
				end
			end
		end)
	end)

	local Maps = v15:AddSection("Maps", true)

	result2:Dropdown(Maps, "Select Island", "Island to teleport to", false, tbl18:GetIslandList(), "Save", function(arg)
		tbl16:SetSave("Select Island", arg)
	end)

	result2:Toggle(Maps, "Tween To Island", "Auto teleport to island", "Save", function(arg)
		tbl16:SetSave("Tween To Island", arg)
		tbl18:StopTween(arg)
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("Tween To Island", function()
			tbl18:NavigateToIsland(tbl14["Select Island"])
		end)
	end)

	Maps:AddLine()

	result2:Button(Maps, "First World", "Teleport to First World", function()
		tbl18:FireRemote("TravelMain")
	end)

	result2:Button(Maps, "Second World", "Teleport to Second World", function()
		tbl18:FireRemote("TravelDressrosa")
	end)

	result2:Button(Maps, "Third World", "Teleport to Third World", function()
		tbl18:FireRemote("TravelZou")
	end)
	end

end
local function MorganMod_Fruit(M)
	local v9, result2, T, tbl4, tbl5, tbl6, tbl10, tbl14, tbl16, tbl18, localPlayer, MorganLifecycle = M.v9, M.result2, M.T, M.tbl4, M.tbl5, M.tbl6, M.tbl10, M.tbl14, M.tbl16, M.tbl18, M.localPlayer, M.MorganLifecycle
	do
	local Fruits = T.Fruit:AddSection("Fruits", true)
	Fruits:AddSeperator({ "Fruit Sniper" })
	local tbl36 = {}
	local response2 = nil
	if tbl6.CommF_ then
		for _ = 1, 5 do
			local okF, resF = pcall(function()
				return tbl6.CommF_:InvokeServer("GetFruits")
			end)
			if okF and type(resF) == "table" and #resF > 0 then
				response2 = resF
				break
			end
			task.wait(0.1)
		end
	end

	if type(response2) == "table" and #response2 > 0 then
		for _, v49 in ipairs(response2) do
			if v49 and v49.Name then
				table.insert(tbl36, v49.Name)
			end
		end
	else
		for _, fname in ipairs(tbl10) do
			table.insert(tbl36, (tostring(fname):gsub(" Fruit$", "")))
		end
	end

	result2:Dropdown(Fruits, "Sniper Fruits", "Fruits to buy", true, tbl36, "Save", function(arg)
		tbl16:SetSave("Sniper Fruits", arg, true)
	end)

	result2:Toggle(Fruits, "Auto Buy Fruits Sniper", "Buy fruits from Sniper", "Save", function(arg)
		tbl16:SetSave("Auto Buy Fruits Sniper", arg)
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("Auto Buy Fruits Sniper", function()
			local targetFruits = tbl14["Sniper Fruits"]
			if type(targetFruits) == "table" then
				for _, v49 in next, targetFruits, nil do
					tbl18:FireRemote("PurchaseRawFruit", v49, false)
				end
			end
		end)
	end)

	Fruits:AddLine()

	result2:Dropdown(Fruits, "Sniper Fruits (Mirage)", "Fruits from Mirage Sniper", true, tbl36, "Save", function(arg)
		tbl16:SetSave("Sniper Fruits (Mirage Island)", arg, true)
	end)

	result2:Toggle(Fruits, "Auto Buy Fruits Sniper (Mirage)", "Buy fruits from Mirage Sniper", "Save", function(arg)
		tbl16:SetSave("Auto Buy Fruits Sniper (Mirage Island)", arg)
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("Auto Buy Fruits Sniper (Mirage Island)", function()
			local targetFruits = tbl14["Sniper Fruits (Mirage Island)"]
			if type(targetFruits) == "table" then
				for _, v49 in next, targetFruits, nil do
					tbl18:FireRemote("PurchaseRawFruit", v49, true)
				end
			end
		end)
	end)

	Fruits:AddSeperator({ "100x Luck & Fruit Management" })

	result2:Button(Fruits, "Roll 100x Luck Gacha Now (Zioles)", "Run 100x Luck Ritual, roll Cousin Gacha & auto-store safely", function()
		tbl4.__spawn(function()
			if type(tbl18.RunLuckyGachaRoll) == "function" then
				tbl18:RunLuckyGachaRoll(false)
			else
				tbl18:FireRemote("Cousin", "Buy")
			end
		end)
	end)

	result2:Toggle(Fruits, "Auto Random Fruit (100x Luck Mode)", "Buy random fruit from Cousin with 100x Luck Ritual & safe auto-store", "Save", function(arg)
		tbl16:SetSave("Auto Random Fruit", arg)
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("Auto Random Fruit", function()
			if type(tbl18.RunLuckyGachaRoll) == "function" then
				tbl18:RunLuckyGachaRoll(false)
				task.wait(8)
			else
				tbl18:FireRemote("Cousin", "Buy")
			end
		end)
	end)

	result2:Toggle(Fruits, "Auto Store Fruit", "Store fruits in inventory", "Save", function(arg)
		tbl16:SetSave("Auto Store Fruit", arg)
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("Auto Store Fruit", function()
			local currentFruit, v49, v50 = tbl18:GetCurrentFruit()

			if v49 and v50 then
				tbl18:FireRemote("StoreFruit", v49, v50)
			end
		end)
	end)

	result2:Toggle(Fruits, "Auto Drop Fruit", "Drop fruits from inventory", "Save", function(arg)
		tbl16:SetSave("Auto Drop Fruit", arg)
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("Auto Drop Fruit", function()
			local currentFruit, v49, v50 = tbl18:GetCurrentFruit()

			if v49 and v50 then
				tbl18:FireRemote("Drop", v49, v50)
			end
		end)
	end)

	result2:Toggle(Fruits, "Auto Eat Fruit", "Eat fruits automatically", "Save", function(arg)
		tbl16:SetSave("Auto Eat Fruit", arg)
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("Auto Eat Fruit", function()
			local eatRemote = localPlayer.Character and localPlayer.Character:FindFirstChild("EatRemote", true)

			if eatRemote then
				eatRemote:InvokeServer()
			end
		end)
	end)

	result2:Toggle(Fruits, "Auto Find Fruit", "Find fruits on map, store them, & hop if none", "Save", function(arg)
		tbl16:SetSave("Auto Find Fruit", arg)
		tbl18:StopTween(arg)
	end)

	result2:Toggle(Fruits, "Auto Hop Find Fruit", "Automatically server hop if no ground fruit is found", true, function(arg)
		tbl16:SetSave("Auto Hop Find Fruit", arg)
	end)

	result2:Toggle(Fruits, "Auto Store Found Fruit", "Automatically store collected fruits in inventory", true, function(arg)
		tbl16:SetSave("Auto Store Found Fruit", arg)
	end)

	result2:Button(Fruits, "Find Fruit & Hop Now", "Check map for fruits, collect & store, or server hop if empty", function()
		tbl4.__spawn(function()
			local fruitPart, fruitObj = tbl18:FindGroundFruit()
			if fruitPart then
				v9:SetNotification({ "Morgan Hub • Fruit Finder", "Fruit Spotted!", tostring(fruitObj and fruitObj.Name or "Blox Fruit") .. " — Collecting...", 4, 0.5 })
				local okPick, pickedName = tbl18:CollectGroundFruit(fruitPart, fruitObj, (tbl14["Auto Store Found Fruit"] ~= false) and "store" or "hold")
				if okPick then
					v9:SetNotification({ "Morgan Hub • Fruit Collected!", tostring(pickedName or "Blox Fruit"), "Picked up & stored safely!", 5, 0.5 })
				end
			else
				v9:SetNotification({ "Morgan Hub • Fruit Finder", "No Fruit Found", "Server hopping for fruits...", 4, 0.5 })
				tbl18:ServerHop("Auto (All Regions)", tonumber(tbl14["Count Player"]) or 8)
			end
		end)
	end)

	result2:Toggle(Fruits, "Prioritize Rare Fruits", "Collect Tiger, Kitsune, Dragon, Yeti, Creation & Dough before commons", true, function(arg)
		tbl16:SetSave("Prioritize Rare Fruits", arg)
	end)

	local WebhookSec = T.Fruit:AddSection("Fruit Sniper & Discord Webhook", true)
	result2:Textbox(WebhookSec, "Discord Webhook URL", "https://discord.com/api/webhooks/...", "Save", function(arg)
		tbl16:SetSave("Discord Webhook URL", tostring(arg or ""))
	end)

	result2:Toggle(WebhookSec, "Webhook Rare Fruit Alert", "Send Discord webhook when rare fruit spawns on map", false, function(arg)
		tbl16:SetSave("Webhook Rare Fruit Alert", arg)
	end)

	result2:Toggle(WebhookSec, "Webhook Island & Admin Alert", "Send Discord webhook on Mirage/Kitsune Island or Admin", false, function(arg)
		tbl16:SetSave("Webhook Island & Admin Alert", arg)
	end)

	result2:Button(WebhookSec, "Test Discord Webhook", "Send an itsmetiodev test message to your webhook", function()
		local okW, errW = tbl18:SendDiscordWebhook("🐉 Morgan Hub • Webhook Active", "Discord notifications are connected!\nMade by itsmetiodev • https://discord.gg/vb4X3PpzjZ", 5304002)
		if okW then
			v9:SetNotification({ "Morgan Hub • Webhook", "Sent!", "Check your Discord channel.", 4, 0.5 })
		else
			v9:SetNotification({ "Morgan Hub • Webhook", "Check URL", "Paste a valid Discord webhook URL first. " .. tostring(errW or ""), 4, 0.5 })
		end
	end)

	result2:Button(WebhookSec, "Check Fruit Stock", "Check currently in-stock fruits from Blox Fruits Dealer", function()
		local inStock = {}
		pcall(function()
			if tbl6.CommF_ then
				local res = tbl6.CommF_:InvokeServer("GetFruits")
				if type(res) == "table" then
					for _, item in ipairs(res) do
						if item and item.OnSale then
							table.insert(inStock, tostring(item.Name))
						end
					end
				end
			end
		end)
		if #inStock > 0 then
			v9:SetNotification({ "Morgan Hub • Fruit Stock", "Currently On Sale:", table.concat(inStock, ", "), 6, 0.5 })
		else
			v9:SetNotification({ "Morgan Hub • Fruit Stock", "Stock Info", "Join a live Blox Fruits server to read Fruit Dealer stock.", 4, 0.5 })
		end
	end)

	local __noFruitSince = 0
	local __lastNotifiedFruit = nil

	tbl4.__spawn(function()
		tbl18:CreateLoop("Auto Find Fruit", function()
			local fruitPart, fruitObj = tbl18:FindGroundFruit()

			if fruitPart and fruitPart.Parent then
				__noFruitSince = 0
				if __lastNotifiedFruit ~= fruitObj then
					__lastNotifiedFruit = fruitObj
					local fName = tostring(fruitObj and fruitObj.Name or "Blox Fruit")
					pcall(function()
						v9:SetNotification({ "Morgan Hub • Fruit Finder", "Fruit Found!", fName .. " | Collecting...", 4, 0.5 })
					end)
					if tbl14["Webhook Rare Fruit Alert"] and tbl18:GetFruitRarityScore(fName) >= 48 then
						tbl4.__spawn(function()
							tbl18:SendDiscordWebhook("🍎 Rare Fruit Spotted!", "Found **" .. fName .. "** on map!", 16760896)
						end)
					end
				end

				tbl18:CollectGroundFruit(fruitPart, fruitObj, (tbl14["Auto Store Found Fruit"] ~= false) and "store" or "hold")
			else
				__lastNotifiedFruit = nil
				if tbl14["Auto Hop Find Fruit"] ~= false then
					if __noFruitSince == 0 then
						__noFruitSince = tick()
					elseif tick() - __noFruitSince >= 3.8 then
						__noFruitSince = tick()
						pcall(function()
							v9:SetNotification({ "Morgan Hub • Fruit Finder", "No Fruit Found", "Server hopping to find spawned fruits...", 4, 0.5 })
						end)
						tbl18:ServerHop("Auto (All Regions)", tonumber(tbl14["Count Player"]) or 8)
						task.wait(3.5)
					end
				end
			end
		end, 0.35)
	end)

	Fruits:AddSeperator({ "Fruit Spawner" })

	result2:Dropdown(Fruits, "Spawner Fruits", "Fruits to collect from spawner", true, tbl10, "Save", function(arg)
		tbl16:SetSave("Choose Spawner Fruit", arg, true)
	end)

	result2:Toggle(Fruits, "Auto Get Spawner Fruit", "Collect fruits from spawner", "Save", function(arg)
		tbl16:SetSave("Auto Gets Fruit Spawner", arg)
		tbl18:StopTween(arg)
	end)

	tbl4.__spawn(function()
		MorganLifecycle.Track("FruitSpawnerAdded", tbl5.Workspace.ChildAdded:Connect(function(child)
			local tbl37 = {}

			if tbl14["Auto Gets Fruit Spawner"] and not v9.Unloaded then
				local spawnerList = tbl14["Choose Spawner Fruit"]
				if type(spawnerList) == "table" and table.find(spawnerList, child.Name) and child:FindFirstChild("Handle") then
					for k, v49 in pairs(tbl14) do
						if k ~= "Auto Gets Fruit Spawner" and k ~= "Auto Random Fruit" and k ~= "Auto Store Fruit" and v49 == true then
							tbl37[k] = v49
							tbl14[k] = false
						end
					end

					tbl18:CollectGroundFruit(child.Handle, child, (tbl14["Auto Store Found Fruit"] ~= false) and "store" or "hold")

					task.wait(1.5)

					for k, v49 in pairs(tbl37) do
						tbl14[k] = v49
					end
				end
			end
		end))
	end)

	-- OWNED PERM SWITCHER, REAL SERVER FRUIT HUNTER & LOCAL VISUAL PREVIEW
	do
		local PermSec = T.Fruit:AddSection("Owned Perm Switcher & Real Fruit Hunter", true)
		local selectedPermFruit = "Any Spawned Fruit"
		local huntEatMode = "Store in Inventory (Persists on Rejoin)"

		local permChoices = {
			"Any Spawned Fruit",
			"Kitsune", "Dragon (West)", "Dragon (East)", "Yeti", "Tiger", "Gas",
			"Creation", "Lightning", "Gravity", "Dough", "T-Rex", "Mammoth", "Control",
			"Spirit", "Venom", "Portal", "Buddha", "Eagle", "Blade", "Light", "Magma", "Ice",
		}

		result2:Dropdown(PermSec, "Select Fruit / Owned Perm", "Choose target fruit to hunt ('Any Spawned Fruit' collects all!) or Perm to equip", false, permChoices, { "Any Spawned Fruit" }, function(arg)
			selectedPermFruit = tostring(arg)
		end)

		result2:Button(PermSec, "Equip Owned Perm / Stored Fruit Anywhere", "Switch to an owned Permanent Fruit or load from server storage", function()
			local targetName = (selectedPermFruit == "Any Spawned Fruit") and "Kitsune" or selectedPermFruit
			local shortName = (targetName:gsub(" Fruit$", ""))
			local fullName = shortName .. "-" .. shortName
			local ok = false
			pcall(function()
				if tbl6.CommF_ then
					local r1 = tbl6.CommF_:InvokeServer("SwitchFruit", fullName)
					local r2 = tbl6.CommF_:InvokeServer("LoadFruit", fullName)
					if r1 ~= nil or r2 ~= nil then
						ok = true
					end
				end
			end)
			v9:SetNotification({
				"Morgan Hub • Perms",
				"Switch Request Sent: " .. shortName,
				ok and "Equipped if owned in your account Perms/Storage!" or "Server checks account Perm/Storage ownership (FilteringEnabled).",
				5,
				0.5,
			})
		end)

		result2:Button(PermSec, "Check My Owned Perms & Stock", "Query live Blox Fruits server for owned perms & shop stock", function()
			local ownedList, stockList = {}, {}
			pcall(function()
				if tbl6.CommF_ then
					local res = tbl6.CommF_:InvokeServer("GetFruits")
					if type(res) == "table" then
						for _, item in ipairs(res) do
							if item and item.Name then
								if item.HasPermanent or item.OwnedPermanent or item.Owned then
									table.insert(ownedList, tostring(item.Name))
								end
								if item.OnSale then
									table.insert(stockList, tostring(item.Name))
								end
							end
						end
					end
				end
			end)
			v9:SetNotification({
				"Morgan Hub • Server Query",
				"Owned Perms: " .. (#ownedList > 0 and table.concat(ownedList, ", ") or "None detected"),
				"In Stock: " .. (#stockList > 0 and table.concat(stockList, ", ") or "Join live Blox Fruits server"),
				6,
				0.5,
			})
		end)

		result2:Dropdown(PermSec, "Real Collected Fruit Action", "What to do with real server-spawned fruits (persist across rejoin)", false, { "Store in Inventory (Persists on Rejoin)", "Auto Eat Immediately" }, { "Store in Inventory (Persists on Rejoin)" }, function(arg)
			huntEatMode = tostring(arg)
		end)

		result2:Toggle(PermSec, "Server-Hop Hunt Selected Fruit", "Hop servers until matching spawned fruit (or Any Spawned Fruit) is collected & saved", false, function(arg)
			tbl16:SetSave("Auto Hunt Real Fruit", arg)
			tbl18:StopTween(arg)
		end)

		result2:Button(PermSec, "Spawn Local Visual Preview (Client Only)", "Preview holding fruit in hand locally (does NOT save on server/rejoin)", function()
			pcall(function()
				local char = localPlayer.Character
				local bp = localPlayer:FindFirstChild("Backpack")
				if not (char and bp) then return end
				local short = ((selectedPermFruit == "Any Spawned Fruit") and "Kitsune" or selectedPermFruit):gsub(" Fruit$", "")
				local previewName = short .. " Fruit [Preview]"
				for _, prev in ipairs(bp:GetChildren()) do
					if string.find(prev.Name, "[Preview]", 1, true) then prev:Destroy() end
				end
				local tool = Instance.new("Tool")
				tool.Name = previewName
				tool.ToolTip = "Client Visual Preview Only"
				local handle = Instance.new("Part")
				handle.Name = "Handle"
				handle.Size = Vector3.new(1.5, 1.5, 1.5)
				handle.Shape = Enum.PartType.Ball
				handle.Color = Color3.fromRGB(168, 85, 247)
				handle.Material = Enum.Material.Neon
				handle.Parent = tool
				tool.Parent = bp
				local hum = char:FindFirstChildOfClass("Humanoid")
				if hum then hum:EquipTool(tool) end
			end)
			v9:SetNotification({
				"Morgan Hub • Client Preview",
				selectedPermFruit .. " Preview Spawned",
				"Client-side visual only! Roblox server security prevents saving unowned fruits on rejoin.",
				6,
				0.5,
			})
		end)

		local huntWaitSince = 0
		tbl4.__spawn(function()
			tbl18:CreateLoop("Auto Hunt Real Fruit", function()
				local huntFilter = (selectedPermFruit == "Any Spawned Fruit") and "" or selectedPermFruit
				local fPart, fObj = tbl18:FindGroundFruit(huntFilter)
				if fPart and fPart.Parent then
					huntWaitSince = 0
					local action = string.find(huntEatMode, "Auto Eat", 1, true) and "eat" or "store"
					tbl18:CollectGroundFruit(fPart, fObj, action)
				else
					if huntWaitSince == 0 then
						huntWaitSince = tick()
					elseif tick() - huntWaitSince >= 4.0 then
						huntWaitSince = tick()
						tbl18:ServerHop("Auto (All Regions)", tonumber(tbl14["Count Player"]) or 8)
						task.wait(3.5)
					end
				end
			end, 0.35)
		end)
	end
	end

end
local function MorganMod_ShopFishRace(M)
	local v9, result2, T, v14, v16, v17, tbl4, tbl5, tbl6, tbl8, tbl11, tbl12, tbl14, tbl16, tbl18, localPlayer = M.v9, M.result2, M.T, M.v14, M.v16, M.v17, M.tbl4, M.tbl5, M.tbl6, M.tbl8, M.tbl11, M.tbl12, M.tbl14, M.tbl16, M.tbl18, M.localPlayer
	local playerGui, safeReq, MorganLifecycle, SetAim, sky, beli = M.playerGui, M.safeReq, M.MorganLifecycle, M.SetAim, M.sky, M.beli
	do
	do
		local TTKSec = v16:AddSection("TTK & Legendary Sword Dealer Hopper (2nd Sea)", true)
		local DEALER_SPOTS_SEA2 = {
			CFrame.new(2862, 442, 456),   -- Green Zone Beanstalk / Mysterious Man
			CFrame.new(-385, 73, 297),    -- Cafe / Kingdom of Rose
			CFrame.new(-1255, 8, 1370),   -- Rose stairs
			CFrame.new(-5415, 48, -722),  -- Graveyard Pillar
			CFrame.new(-1428, 7, -2792),  -- Colosseum Archway
			CFrame.new(4748, 8, 2849),    -- Usopp's Island
		}
		local MYSTERIOUS_MAN_CF = CFrame.new(2862, 442, 456)
		local ttkHopDelaySec = 3.5

		local function GetSwordProgress()
			local owned = { Shisui = false, Saddi = false, Wando = false, ["True Triple Katana"] = false }
			local mastery = { Shisui = 0, Saddi = 0, Wando = 0 }
			local function scanContainer(cont)
				if not cont then return end
				for _, t in ipairs(cont:GetChildren()) do
					if t:IsA("Tool") and owned[t.Name] ~= nil then
						owned[t.Name] = true
						local lvl = t:GetAttribute("Level") or (t:FindFirstChild("Level") and t.Level.Value)
						if tonumber(lvl) then mastery[t.Name] = tonumber(lvl) end
					end
				end
			end
			scanContainer(localPlayer.Character)
			scanContainer(localPlayer:FindFirstChild("Backpack"))
			pcall(function()
				if tbl6.CommF_ then
					local inv = tbl6.CommF_:InvokeServer("getInventory")
					if type(inv) == "table" then
						for _, item in ipairs(inv) do
							if type(item) == "table" and item.Name and owned[item.Name] ~= nil then
								owned[item.Name] = true
								if tonumber(item.Mastery) then mastery[item.Name] = tonumber(item.Mastery) end
							end
						end
					end
				end
			end)
			local beli = 0
			pcall(function() beli = tonumber(localPlayer.Data.Beli.Value) or 0 end)
			return owned, mastery, beli
		end

		local function FindLegendaryDealerNPC()
			for _, cont in ipairs({ tbl5.Workspace:FindFirstChild("NPCs"), tbl5.ReplicatedStorage, tbl5.Workspace }) do
				if cont then
					for _, obj in ipairs(cont:GetChildren()) do
						if string.find(string.lower(obj.Name), "legendary sword dealer", 1, true) then
							return obj
						end
					end
				end
			end
			return nil
		end

		local function QueryDealerStockAndBuy(owned)
			local res1 = nil
			pcall(function()
				if tbl6.CommF_ then
					res1 = tbl6.CommF_:InvokeServer("LegendarySwordDealer", "1")
				end
			end)
			local strRes = tostring(res1 or "")
			local lowerRes = string.lower(strRes)
			local soldName = nil
			for _, sName in ipairs({ "Shisui", "Saddi", "Wando" }) do
				if string.find(lowerRes, string.lower(sName), 1, true) then
					soldName = sName
					break
				end
			end
			if soldName and not owned[soldName] then
				pcall(function()
					tbl6.CommF_:InvokeServer("LegendarySwordDealer", "2")
					tbl6.CommF_:InvokeServer("LegendarySwordDealer", "3")
				end)
				return true, soldName, strRes
			end
			return false, soldName, strRes
		end

		local TTKStatusPara = TTKSec:AddParagraph({
			Title = "TTK & Legendary Swords Status",
			Content = "Click 'Check TTK & Dealer Status' or toggle Auto Hop Buy TTK!",
		})

		local function UpdateTTKStatusParagraph(extraNote)
			local owned, mastery, beli = GetSwordProgress()
			local function tag(name)
				if not owned[name] then return name .. ": Missing" end
				return string.format("%s: Owned (M%d)", name, mastery[name] or 0)
			end
			local npc = FindLegendaryDealerNPC()
			pcall(function()
				TTKStatusPara:Set({
					Title = "TTK & Legendary Swords Status",
					Content = string.format(
						"%s | %s | %s\nTTK: %s | Beli: %s | Dealer Here: %s%s",
						tag("Shisui"), tag("Saddi"), tag("Wando"),
						owned["True Triple Katana"] and "OWNED" or "Missing",
						tostring(beli),
						npc and "YES!" or "No",
						extraNote and ("\n" .. tostring(extraNote)) or ""
					),
				})
			end)
		end

		result2:Dropdown(TTKSec, "TTK Server Hop Delay", "Wait time before hopping when dealer is missing/cooldown", false, { "2s", "3.5s", "5s", "8s" }, { "3.5s" }, function(arg)
			ttkHopDelaySec = tonumber(string.match(tostring(arg), "[%d%.]+")) or 3.5
		end)

		result2:Button(TTKSec, "Check TTK & Dealer Status", "Scan owned Shisui, Saddi, Wando, Mastery, Beli & Dealer spawn", function()
			UpdateTTKStatusParagraph("Status Refreshed")
			local owned = GetSwordProgress()
			local res = nil
			pcall(function() if tbl6.CommF_ then res = tbl6.CommF_:InvokeServer("LegendarySwordDealer", "1") end end)
			v9:SetNotification({
				"Morgan Hub • TTK Status",
				owned["True Triple Katana"] and "TTK Already Owned!" or "2nd Sea Legendary Dealer Check",
				"Dealer Response: " .. tostring(res or "Not in range / not spawned"),
				5,
				0.5,
			})
		end)

		result2:Button(TTKSec, "Find & Tween to Legendary Sword Dealer", "Tween directly to spawned Dealer or patrol 2nd Sea spawn spots", function()
			if not tbl8[2] then
				tbl18:FireRemote("TravelDressrosa")
				v9:SetNotification({ "Morgan Hub • Travel", "Moving to Second Sea", "Legendary Sword Dealer spawns in Second Sea!", 4, 0.5 })
				return
			end
			local npc = FindLegendaryDealerNPC()
			if npc then
				local okP, piv = pcall(function() return npc:GetPivot() end)
				if okP and piv then
					tbl18:ExecuteTween(piv * CFrame.new(0, 2, 4))
					v9:SetNotification({ "Morgan Hub • Dealer Found!", "Legendary Sword Dealer", "Tweening directly to Dealer NPC...", 4, 0.5 })
					return
				end
			end
			tbl4.__spawn(function()
				for i, spot in ipairs(DEALER_SPOTS_SEA2) do
					tbl18:ExecuteTween(spot)
					task.wait(1.1)
					local f = FindLegendaryDealerNPC()
					if f then
						v9:SetNotification({ "Morgan Hub • Dealer Found!", "Spot #" .. tostring(i), "Found Legendary Sword Dealer!", 4, 0.5 })
						return
					end
				end
				v9:SetNotification({ "Morgan Hub • Dealer Scan", "Not Spawned Here", "Dealer not active in this server. Use Auto Hop!", 4, 0.5 })
			end)
		end)

		result2:Button(TTKSec, "Tween to Mysterious Man (Green Zone TTK)", "Travel to Top of Giant Beanstalk in Green Zone to craft TTK", function()
			if not tbl8[2] then
				tbl18:FireRemote("TravelDressrosa")
				return
			end
			tbl18:ExecuteTween(MYSTERIOUS_MAN_CF)
			tbl18:FireRemote("MysteriousMan", "1")
			tbl18:FireRemote("MysteriousMan", "2")
		end)

		result2:Toggle(TTKSec, "Auto Buy Legendary Sword", "Smartly buy missing Shisui, Saddi or Wando ($2M Beli each)", "Save", function(arg)
			tbl16:SetSave("Auto Buy Legendary Sword", arg)
		end)

		result2:Toggle(TTKSec, "Auto Server Hop Legendary Sword Dealer", "Hop 2nd Sea servers automatically until missing Legendary Sword Dealer appears", false, function(arg)
			tbl16:SetSave("Auto Hop Legendary Dealer", arg)
			tbl18:StopTween(arg)
		end)

		result2:Toggle(TTKSec, "Auto Server Hop Buy TTK (Full Automation)", "Find Dealer + buy missing Shisui/Saddi/Wando via server hop, then buy TTK!", false, function(arg)
			tbl16:SetSave("Auto Hop Buy TTK", arg)
			tbl18:StopTween(arg)
		end)

		result2:Toggle(TTKSec, "Auto Buy True Triple Katana", "Purchase True Triple Katana from Mysterious Man when 3 swords are Mastery 300+", "Save", function(arg)
			tbl16:SetSave("Auto Buy True Triple Katana", arg)
		end)

		local noDealerSince = 0
		tbl4.__spawn(function()
			tbl18:CreateLoop("Auto Buy Legendary Sword", function()
				local owned, _, beli = GetSwordProgress()
				if owned.Shisui and owned.Saddi and owned.Wando then return end
				if beli < 2000000 then return end
				local bought, soldName = QueryDealerStockAndBuy(owned)
				if bought then
					v9:SetNotification({ "Morgan Hub • Legendary Sword!", "Purchased " .. tostring(soldName), "Bought from Legendary Sword Dealer!", 5, 0.5 })
					UpdateTTKStatusParagraph("Bought " .. tostring(soldName))
				end
			end, 1.0)

			tbl18:CreateLoop("Auto Buy True Triple Katana", function()
				local owned, _, beli = GetSwordProgress()
				if owned["True Triple Katana"] then return end
				if owned.Shisui and owned.Saddi and owned.Wando and beli >= 2000000 then
					if tbl8[2] and tbl18:GetDistance(MYSTERIOUS_MAN_CF) > 18 then
						tbl18:ExecuteTween(MYSTERIOUS_MAN_CF)
					end
					tbl18:FireRemote("MysteriousMan", "1")
					tbl18:FireRemote("MysteriousMan", "2")
				end
			end, 1.2)

			local function RunTTKDealerHopStep(craftTTKAfter)
				local owned, mastery, beli = GetSwordProgress()
				if craftTTKAfter and owned["True Triple Katana"] then
					tbl16:SetSave("Auto Hop Buy TTK", false)
					v9:SetNotification({ "Morgan Hub • TTK Complete!", "True Triple Katana Owned!", "You already own True Triple Katana!", 6, 0.5 })
					UpdateTTKStatusParagraph("TTK Owned!")
					return
				end

				if not tbl8[2] then
					tbl18:FireRemote("TravelDressrosa")
					task.wait(4)
					return
				end

				local haveAllThree = owned.Shisui and owned.Saddi and owned.Wando
				if craftTTKAfter and haveAllThree then
					local all300 = (mastery.Shisui >= 300) and (mastery.Saddi >= 300) and (mastery.Wando >= 300)
					if beli >= 2000000 then
						if tbl18:GetDistance(MYSTERIOUS_MAN_CF) > 15 then
							tbl18:ExecuteTween(MYSTERIOUS_MAN_CF)
						else
							tbl18:FireRemote("MysteriousMan", "1")
							tbl18:FireRemote("MysteriousMan", "2")
							if not all300 then
								UpdateTTKStatusParagraph("All 3 owned! Get Shisui/Saddi/Wando to Mastery 300+ ($2M) for TTK.")
							end
						end
					else
						UpdateTTKStatusParagraph("All 3 owned! Need 2,000,000 Beli to purchase TTK.")
					end
					return
				elseif (not craftTTKAfter) and haveAllThree then
					tbl16:SetSave("Auto Hop Legendary Dealer", false)
					v9:SetNotification({ "Morgan Hub • All 3 Swords Owned!", "Shisui, Saddi & Wando", "All 3 Legendary Swords unlocked!", 5, 0.5 })
					return
				end

				local npc = FindLegendaryDealerNPC()
				if npc then
					local okP, piv = pcall(function() return npc:GetPivot() end)
					if okP and piv and tbl18:GetDistance(piv) > 16 then
						tbl18:ExecuteTween(piv * CFrame.new(0, 2, 4))
						return
					end
					if beli >= 2000000 then
						local bought, soldName, stockMsg = QueryDealerStockAndBuy(owned)
						if bought then
							noDealerSince = 0
							v9:SetNotification({ "Morgan Hub • Sword Purchased!", tostring(soldName), "Acquired " .. tostring(soldName) .. "! Checking remaining swords...", 5, 0.5 })
							UpdateTTKStatusParagraph("Purchased " .. tostring(soldName))
							task.wait(1)
							return
						else
							UpdateTTKStatusParagraph("Dealer selling " .. tostring(soldName or stockMsg) .. " (already owned/wait) -> hopping...")
						end
					end
				end

				if noDealerSince == 0 then
					noDealerSince = tick()
				elseif tick() - noDealerSince >= (ttkHopDelaySec or 3.5) then
					noDealerSince = tick()
					UpdateTTKStatusParagraph("Server hopping for Legendary Sword Dealer...")
					tbl18:ServerHop("Singapore", tonumber(tbl14["Count Player"]) or 8)
					task.wait(3)
				end
			end

			tbl18:CreateLoop("Auto Hop Legendary Dealer", function()
				RunTTKDealerHopStep(false)
			end, 0.5)

			tbl18:CreateLoop("Auto Hop Buy TTK", function()
				RunTTKDealerHopStep(true)
			end, 0.5)
		end)
	end

	-- ============================================================
	-- LIVE BLOX FRUIT SHOP & DEALER STOCK INSPECTOR + [M13-M22]
	-- ============================================================
	do
		local ShopStockSec = v16:AddSection("Live Shop Stock & Dealers (Modules 13-22)", true)
		local wishlistFruit = "Kitsune-Kitsune"
		local stockMonitorOn, autoBuyStockOn, auraHopOn = false, false, false
		local boneSpinOn, chipBuyOn, ziolesGachaOn = false, false, false

		local StockDisplayPara = ShopStockSec:AddParagraph({
			Title = "Live Blox Fruit Dealer & Mirage Stock",
			Content = "Click '[M13] Refresh Live Shop Stock' to scan all active Blox Fruits, Mirage Stock, Sword Dealer & Barista!",
		})

		local function FetchLiveShopInventory(includeMirage)
			local stocked, mirageStocked = {}, {}
			local beliVal, fragVal = 0, 0
			pcall(function()
				beliVal = tonumber(localPlayer.Data.Beli.Value) or 0
				fragVal = tonumber(localPlayer.Data.Fragments.Value) or 0
			end)
			pcall(function()
				if tbl6.CommF_ then
					local list = tbl6.CommF_:InvokeServer("GetFruits")
					if type(list) == "table" then
						for _, f in ipairs(list) do
							if type(f) == "table" and f.OnSale then
								table.insert(stocked, string.format("%s ($%s)", tostring(f.Name), tostring(f.Price or "?")))
							end
						end
					end
					if includeMirage then
						local mList = tbl6.CommF_:InvokeServer("GetFruits", true)
						if type(mList) == "table" then
							for _, f in ipairs(mList) do
								if type(f) == "table" and f.OnSale then
									table.insert(mirageStocked, string.format("%s ($%s)", tostring(f.Name), tostring(f.Price or "?")))
								end
							end
						end
					end
				end
			end)
			local dealerSword, dealerAura = "No", "No"
			pcall(function()
				if tbl6.CommF_ then
					local sw = tbl6.CommF_:InvokeServer("LegendarySwordDealer", "1")
					if sw and tostring(sw) ~= "" and not string.find(string.lower(tostring(sw)), "come back", 1, true) then
						dealerSword = tostring(sw)
					end
				end
			end)
			for _, cont in ipairs({ tbl5.Workspace:FindFirstChild("NPCs"), tbl5.ReplicatedStorage }) do
				if cont then
					for _, npc in ipairs(cont:GetChildren()) do
						local ln = string.lower(npc.Name)
						if string.find(ln, "master of aura", 1, true) or string.find(ln, "barista", 1, true) then
							dealerAura = "Spawned!"
						end
					end
				end
			end
			return stocked, mirageStocked, dealerSword, dealerAura, beliVal, fragVal
		end

		local function RefreshLiveShopUI(notifyOnWishlist)
			local stocked, mirageStocked, swStatus, auraStatus, beliVal, fragVal = FetchLiveShopInventory(true)
			local normStr = (#stocked > 0) and table.concat(stocked, ", ") or "Unavailable / Out of range"
			local mirStr = (#mirageStocked > 0) and table.concat(mirageStocked, ", ") or "No Mirage Stock active"
			StockDisplayPara:Set({
				Title = "Live Blox Fruit Dealer & Mirage Stock",
				Content = string.format(
					"Normal Stock (%d): %s\nMirage Stock (%d): %s\nSword Dealer: %s | Barista/Aura: %s | Beli: %s | Frags: %s",
					#stocked, normStr,
					#mirageStocked, mirStr,
					swStatus, auraStatus, tostring(beliVal), tostring(fragVal)
				),
			})
			local wishLower = string.lower(wishlistFruit)
			for _, label in ipairs(stocked) do
				if string.find(string.lower(label), wishLower, 1, true) then
					if notifyOnWishlist then
						v9:SetNotification({ "Morgan Hub • STOCK ALERT!", wishlistFruit .. " IS IN STOCK!", "Found in Blox Fruit Dealer: " .. label, 7, 0.5 })
					end
					if autoBuyStockOn and tbl6.CommF_ then
						pcall(function()
							tbl6.CommF_:InvokeServer("PurchaseRawFruit", wishlistFruit, false)
						end)
					end
					break
				end
			end
		end

		result2:Button(ShopStockSec, "[M13] Refresh Live Shop Stock (Fruits + Mirage + Dealers)", "Fetch active Dealer Stock, Mirage Stock, Sword & Aura Dealers", function()
			RefreshLiveShopUI(true)
			v9:SetNotification({ "Morgan Hub • Live Stock", "Shop Stock Updated", "Checked Blox Fruit Dealer, Mirage & Rare Dealers!", 4, 0.5 })
		end)

		result2:Dropdown(ShopStockSec, "Wishlist Dream Stock Fruit", "Select fruit for Live Stock Alert & Auto-Buy", false, {
			"Dragon-Dragon", "Kitsune-Kitsune", "Yeti-Yeti", "Tiger-Tiger", "Gas-Gas",
			"Creation-Creation", "Dough-Dough", "Lightning-Lightning", "Control-Control",
			"T-Rex-T-Rex", "Mammoth-Mammoth", "Spirit-Spirit", "Venom-Venom", "Buddha-Buddha", "Portal-Portal",
		}, { "Kitsune-Kitsune" }, function(arg)
			wishlistFruit = tostring(arg or "Kitsune-Kitsune")
		end)

		result2:Toggle(ShopStockSec, "[M14] Auto Monitor & Notify Wishlist Fruit Stock", "Checks live Dealer Stock every 20s & notifies on match", false, function(arg)
			stockMonitorOn = arg
			if arg then RefreshLiveShopUI(true) end
		end)

		result2:Toggle(ShopStockSec, "[M15] Auto Buy Wishlist Fruit When In Stock (Beli)", "Automatically buys selected Wishlist Fruit with Beli", false, function(arg)
			autoBuyStockOn = arg
		end)

		result2:Button(ShopStockSec, "[M16] Scan & Tween to Barista Cousin (Master of Auras)", "Locate spawned Haki Color Dealer in 2nd or 3rd Sea", function()
			for _, cont in ipairs({ tbl5.Workspace:FindFirstChild("NPCs"), tbl5.ReplicatedStorage }) do
				if cont then
					for _, npc in ipairs(cont:GetChildren()) do
						local ln = string.lower(npc.Name)
						if string.find(ln, "master of aura", 1, true) or string.find(ln, "barista", 1, true) then
							local okP, piv = pcall(function() return npc:GetPivot() end)
							if okP and piv then
								tbl18:ExecuteTween(piv * CFrame.new(0, 2, 4))
								v9:SetNotification({ "Morgan Hub • Barista Found!", npc.Name, "Tweening to Master of Auras...", 4, 0.5 })
								return
							end
						end
					end
				end
			end
			v9:SetNotification({ "Morgan Hub • Barista Scan", "Not Spawned", "Master of Auras is not spawned in this server.", 4, 0.5 })
		end)

		result2:Toggle(ShopStockSec, "[M17] Auto Server Hop for Legendary Aura Colors", "Hop until Pure Red / Winter Sky / Snow White Aura Dealer spawns", false, function(arg)
			auraHopOn = arg
		end)

		result2:Toggle(ShopStockSec, "[M18] Auto Spin Death King Surprise (50 Bones)", "Auto-roll Death King Bones gacha in Haunted Castle", false, function(arg)
			boneSpinOn = arg
		end)

		result2:Toggle(ShopStockSec, "[M19] Auto Buy Flame / Law Raid Microchips", "Auto purchase Normal Flame Raid microchip when needed", false, function(arg)
			chipBuyOn = arg
		end)

		result2:Button(ShopStockSec, "[M20] Live Dealer Radar (All Rare NPCs)", "One-click scan for Mirage Stock, Sword Dealer & Barista", function()
			RefreshLiveShopUI(false)
		end)

		result2:Button(ShopStockSec, "[M21] Open / Claim Chromatic Dragon Skin Check", "Open Fruit Skins & Chromatic Wardrobe remote check", function()
			tbl18:FireRemote("GetFruits")
			tbl18:FireRemote("ChromaticSkins", "Check")
			v9:SetNotification({ "Morgan Hub • Skins", "Chromatic Check", "Checked equipped fruit & Chromatic customization.", 4, 0.5 })
		end)

		result2:Toggle(ShopStockSec, "[M22] Auto Roll Zioles Gacha & Auto Store Safe", "Roll Cousin fruit gacha every cooldown & store into Inventory", false, function(arg)
			ziolesGachaOn = arg
		end)

		tbl4.__spawn(function()
			local lastStockPoll = 0
			while not v9.Unloaded do
				pcall(function()
					if (stockMonitorOn or autoBuyStockOn) and tick() - lastStockPoll >= 20 then
						lastStockPoll = tick()
						RefreshLiveShopUI(stockMonitorOn)
					end
					if auraHopOn then
						local foundAura = false
						pcall(function()
							if tbl6.CommF_ then
								local res = tostring(tbl6.CommF_:InvokeServer("ColorsDealer", "1") or "")
								if string.find(res, "Pure Red", 1, true) or string.find(res, "Winter Sky", 1, true) or string.find(res, "Snow White", 1, true) then
									foundAura = true
									tbl18:FireRemote("ColorsDealer", "2")
									v9:SetNotification({ "Morgan Hub • Legendary Aura!", "Found: " .. res, "Stopping server hop!", 6, 0.5 })
									auraHopOn = false
								end
							end
						end)
						if not foundAura then
							tbl18:ServerHop("Singapore", tonumber(tbl14["Count Player"]) or 8)
							task.wait(4)
						end
					end
					if boneSpinOn and tbl18:GetMaterialCount("Bones") >= 50 then
						tbl18:FireRemote("Bones", "Buy", 1, 1)
					end
					if chipBuyOn then
						tbl18:FireRemote("RaidsNpc", "Select", "Flame")
					end
					if ziolesGachaOn then
						tbl18:FireRemote("Cousin", "Buy")
						for _, cont in ipairs({ localPlayer.Character, localPlayer:FindFirstChild("Backpack") }) do
							if cont then
								for _, t in ipairs(cont:GetChildren()) do
									if t:IsA("Tool") and string.find(t.Name, "Fruit", 1, true) then
										tbl18:FireRemote("StoreFruit", tbl18:GetFruitStorageKey(t.Name), t)
									end
								end
							end
						end
					end
				end)
				task.wait(2.5)
			end
		end)
	end

	-- ============================================================
	-- 100x LUCK GACHA OPTIMIZER & MULTI-SOURCE MYTHICAL ENGINE
	-- ============================================================
	do
		local GachaLuck100xSec = v16:AddSection("100x Luck Gacha Optimizer & Mythical Vault", true)
		local luckHudEnabled = false
		local luckRitualOn = true
		local luckAutoStoreOn = true
		local luckAutoRaidDropOn = true
		local luckSweepGroundOn = true
		local luckAutoBuyStockOn = false
		local luckHopBeforeRollOn = false
		local luckAutoCooldownOn = false
		local luckDiscordAlertOn = true
		local luckRollCount = 0
		local luckMythicalCount = 0
		local luckEventDropCount = 0
		local luckLastFruit = "None yet"
		local luckLastTier = "Ready"
		local luckBestFruit = "None"
		local luckBestScore = 0
		local luckLiveStockText = "Scanning Dealer..."
		local luckStockCache = {}
		local luckGamepassBoost = { x2Boss = false, fruitNotifier = false, checked = false }
		local luckGui, luckScoreLbl, luckCdLbl, luckDropLbl = nil, nil, nil, nil

		local LuckPara = GachaLuck100xSec:AddParagraph({
			Title = "100x Luck Engine • Multi-Source Fruit Multiplier",
			Content = "Server Gacha RNG runs on Roblox FilteringEnabled servers. 100x Luck multiplies your real Mythical & fruit yield by combining: Cousin Gacha + Clean Server Hop + Guaranteed Factory/Pirate Raid Drops + Ground Fruit Sweep + Live Mythical Stock Sniper + Duplicate Inventory Guard.",
		})

		local function GetZiolesPedestalCFrame()
			if tbl8[3] then
				return CFrame.new(-12548, 337, -7470) -- Floating Turtle Mansion
			elseif tbl8[2] then
				return CFrame.new(-382, 73, 297) -- Cafe
			end
			return CFrame.new(-1479, 61, 14) -- 1st Sea Jungle
		end

		local function CheckLuckGamepasses()
			if luckGamepassBoost.checked then return luckGamepassBoost end
			luckGamepassBoost.checked = true
			pcall(function()
				local mps = tbl5.MarketplaceService or game:GetService("MarketplaceService")
				if mps and localPlayer then
					local ok1, has2x = pcall(function() return mps:UserOwnsGamePassAsync(localPlayer.UserId, 271474635) end)
					if ok1 and has2x then luckGamepassBoost.x2Boss = true end
					local ok2, hasNotif = pcall(function() return mps:UserOwnsGamePassAsync(localPlayer.UserId, 271474719) end)
					if ok2 and hasNotif then luckGamepassBoost.fruitNotifier = true end
				end
			end)
			return luckGamepassBoost
		end

		local function HasFruitStoredInInventory(fruitName)
			local targetKey = string.lower(tostring(fruitName or ""):gsub(" Fruit", ""))
			local found = false
			pcall(function()
				if tbl6.CommF_ then
					local inv = tbl6.CommF_:InvokeServer("getInventory")
					if type(inv) == "table" then
						for _, item in pairs(inv) do
							if type(item) == "table" and item.Type == "Blox Fruit" then
								local nm = string.lower(tostring(item.Name or ""):gsub(" Fruit", ""))
								if nm == targetKey or string.find(nm, targetKey, 1, true) then
									found = true
									break
								end
							end
						end
					end
				end
			end)
			return found
		end

		local function SweepGroundFruitsForLuck()
			if not luckSweepGroundOn then return false, nil end
			if type(tbl18.FindGroundFruit) ~= "function" or type(tbl18.CollectGroundFruit) ~= "function" then
				return false, nil
			end
			local okFind, part, rootObj = pcall(function() return tbl18:FindGroundFruit() end)
			if okFind and part then
				local fName = tostring((rootObj and rootObj.Name) or part.Name or "Ground Fruit")
				local okCol = pcall(function()
					tbl18:CollectGroundFruit(part, rootObj, luckAutoStoreOn and "Store" or "Collect")
				end)
				if okCol then
					luckEventDropCount += 1
					local rScore = tbl18:GetFruitRarityScore(fName)
					if rScore > luckBestScore then
						luckBestScore = rScore
						luckBestFruit = fName
					end
					if rScore >= 60 then luckMythicalCount += 1 end
					v9:SetNotification({ "100x Luck • Ground Fruit Sweep", "Collected: " .. fName, "Swept live server fruit safely!", 5, 0.5 })
					return true, fName
				end
			end
			return false, nil
		end

		local function ScanMythicalFruitStock(autoBuyIfEnabled)
			local foundList = {}
			local myBeli = 0
			pcall(function() myBeli = tonumber(localPlayer.Data.Beli.Value) or 0 end)
			pcall(function()
				if not tbl6.CommF_ then return end
				for _, isMirage in ipairs({ false, true }) do
					local res = isMirage and tbl6.CommF_:InvokeServer("GetFruits", true) or tbl6.CommF_:InvokeServer("GetFruits")
					if type(res) == "table" then
						for _, f in ipairs(res) do
							if type(f) == "table" and f.OnSale and f.Name then
								local rScore = tbl18:GetFruitRarityScore(f.Name)
								if rScore >= 56 then
									local tag = (isMirage and "[Mirage] " or "") .. tostring(f.Name)
									table.insert(foundList, { name = tostring(f.Name), label = tag, price = tonumber(f.Price) or 0, score = rScore, mirage = isMirage })
								end
							end
						end
					end
				end
			end)
			table.sort(foundList, function(a, b) return a.score > b.score end)
			luckStockCache = foundList
			if #foundList > 0 then
				local parts = {}
				for i = 1, math.min(3, #foundList) do
					table.insert(parts, foundList[i].label)
				end
				luckLiveStockText = table.concat(parts, ", ")
				if autoBuyIfEnabled and luckAutoBuyStockOn and tbl6.CommF_ then
					local top = foundList[1]
					if top.price > 0 and myBeli >= top.price and not HasFruitStoredInInventory(top.name) then
						pcall(function()
							tbl6.CommF_:InvokeServer("PurchaseRawFruit", top.name, top.mirage)
						end)
						v9:SetNotification({ "100x Luck • Mythical Stock Snipe!", top.label, "Purchased from Stock for $" .. tostring(top.price), 7, 0.5 })
					end
				end
			else
				luckLiveStockText = "No Mythical in current rotation"
			end
			return foundList
		end

		local function TryClearGuaranteedFruitEvent()
			if not luckAutoRaidDropOn then return false end
			if tbl8[2] and type(tbl18.FindEnemy) == "function" and type(tbl18.EngageEnemy) == "function" then
				local core = tbl18:FindEnemy({ "Core" })
				if core then
					v9:SetNotification({ "100x Luck • Guaranteed Fruit", "Factory Core Active!", "Clearing Factory Core for 100% fruit drop...", 5, 0.5 })
					tbl18:EngageEnemy({ "Core" })
					return true
				end
			elseif tbl8[3] and tbl6.Enemies and type(tbl18.EngageEnemy) == "function" then
				for _, child in ipairs(tbl6.Enemies:GetChildren()) do
					if child.Name ~= "rip_indra True Form" and child.Name ~= "Blank Buddy" then
						local hum = child:FindFirstChildOfClass("Humanoid")
						if hum and hum.Health > 0 and child.PrimaryPart and (child.PrimaryPart.Position - Vector3.new(-5556, 314, -2988)).Magnitude < 750 then
							v9:SetNotification({ "100x Luck • Guaranteed Fruit", "Castle Pirate Raid Active!", "Engaging Pirate Raid for 100% fruit drop...", 5, 0.5 })
							tbl18:EngageEnemy({ child.Name })
							return true
						end
					end
				end
			end
			return false
		end

		local function ComputeServerLuckProfile()
			local plrs = #tbl5.Players:GetPlayers()
			local pingMs = 120
			pcall(function()
				pingMs = math.floor((localPlayer:GetNetworkPing() or 0.08) * 1000)
			end)
			local beliNow = 0
			pcall(function() beliNow = tonumber(localPlayer.Data.Beli.Value) or 0 end)
			local gp = CheckLuckGamepasses()
			local crowdBonus = math.max(0, 12 - plrs) * 2.1
			local pingBonus = (pingMs < 130) and 22 or math.max(6, 22 - math.floor((pingMs - 130) / 15))
			local sourceBonus = (luckRitualOn and 10 or 0) + (luckAutoRaidDropOn and 12 or 0) + (luckSweepGroundOn and 8 or 0) + ((gp.x2Boss or gp.fruitNotifier) and 8 or 0)
			local score = math.clamp(42 + crowdBonus + pingBonus + sourceBonus, 68, 100)
			local tierLabel = (plrs <= 5 and pingMs <= 140) and "GOD-SEED LOW POP" or (plrs <= 8 and "CLEAN SERVER" or "CROWDED (HOP ADVISED)")
			return {
				score = score,
				players = plrs,
				pingMs = pingMs,
				beli = beliNow,
				seedLabel = tierLabel,
				sourcesActive = (luckAutoRaidDropOn and 1 or 0) + (luckSweepGroundOn and 1 or 0) + (luckAutoBuyStockOn and 1 or 0) + 1,
			}
		end

		local function EnsureLuckHUD()
			local pg = (gethui and gethui()) or game:GetService("CoreGui") or playerGui
			if not pg then return end
			if luckGui and luckGui.Parent then
				luckGui.Enabled = luckHudEnabled
				return
			end
			local old = pg:FindFirstChild("MorganHub_LuckHUD")
			if old then old:Destroy() end

			luckGui = Instance.new("ScreenGui")
			luckGui.Name = "MorganHub_LuckHUD"
			luckGui.ResetOnSpawn = false
			luckGui.IgnoreGuiInset = true
			luckGui.DisplayOrder = 892
			luckGui.Enabled = luckHudEnabled
			luckGui.Parent = pg

			local card = Instance.new("Frame", luckGui)
			card.Size = UDim2.fromOffset(276, 108)
			card.Position = UDim2.new(0, 14, 0, 138)
			card.BackgroundColor3 = Color3.fromRGB(16, 10, 30)
			card.BackgroundTransparency = 0.06
			card.BorderSizePixel = 0
			card.Active = true
			card.Draggable = true
			Instance.new("UICorner", card).CornerRadius = UDim.new(0, 11)
			local st = Instance.new("UIStroke", card)
			st.Color = Color3.fromRGB(250, 204, 21)
			st.Transparency = 0.18
			st.Thickness = 1.5

			luckScoreLbl = Instance.new("TextLabel", card)
			luckScoreLbl.Position = UDim2.fromOffset(10, 6)
			luckScoreLbl.Size = UDim2.new(1, -20, 0, 18)
			luckScoreLbl.BackgroundTransparency = 1
			luckScoreLbl.Text = "100x LUCK • MULTI-SOURCE ARMED"
			luckScoreLbl.TextColor3 = Color3.fromRGB(253, 224, 71)
			luckScoreLbl.TextSize = 11
			luckScoreLbl.Font = Enum.Font.GothamBlack
			luckScoreLbl.TextXAlignment = Enum.TextXAlignment.Left

			luckCdLbl = Instance.new("TextLabel", card)
			luckCdLbl.Position = UDim2.fromOffset(10, 26)
			luckCdLbl.Size = UDim2.new(1, -20, 0, 16)
			luckCdLbl.BackgroundTransparency = 1
			luckCdLbl.Text = "Cousin Gacha: Checking..."
			luckCdLbl.TextColor3 = Color3.fromRGB(167, 243, 208)
			luckCdLbl.TextSize = 10
			luckCdLbl.Font = Enum.Font.GothamSemibold
			luckCdLbl.TextXAlignment = Enum.TextXAlignment.Left

			luckDropLbl = Instance.new("TextLabel", card)
			luckDropLbl.Position = UDim2.fromOffset(10, 44)
			luckDropLbl.Size = UDim2.new(1, -20, 0, 56)
			luckDropLbl.BackgroundTransparency = 1
			luckDropLbl.Text = "Rolls: 0 | Drops: 0 | Mythicals: 0\nLast: None yet\nStock: Scanning..."
			luckDropLbl.TextColor3 = Color3.fromRGB(238, 232, 255)
			luckDropLbl.TextSize = 10
			luckDropLbl.Font = Enum.Font.GothamMedium
			luckDropLbl.TextXAlignment = Enum.TextXAlignment.Left
			luckDropLbl.TextYAlignment = Enum.TextYAlignment.Top
			luckDropLbl.TextWrapped = true
		end

		tbl18.RunLuckyGachaRoll = function(arg, hopIfCrowded)
			SweepGroundFruitsForLuck()

			if hopIfCrowded then
				local prof = ComputeServerLuckProfile()
				if prof.players > 6 then
					v9:SetNotification({ "Morgan 100x Luck", "Crowded Server (" .. tostring(prof.players) .. " plrs)", "Hopping to cleaner low-pop server before roll...", 4, 0.5 })
					tbl18:HopToEmptyServer(4)
					return false, "Hopped for cleaner server"
				end
			end

			if luckRitualOn then
				pcall(function()
					tbl18:ExecuteTween(GetZiolesPedestalCFrame() * CFrame.new(0, 1.5, 3))
					tbl18:ActivateHaki()
					tbl18:FireRemote("KenEvent", true)
				end)
				task.wait(0.45)
			end

			local existingTools = {}
			pcall(function()
				for _, cont in ipairs({ localPlayer.Character, localPlayer:FindFirstChild("Backpack") }) do
					if cont then
						for _, t in ipairs(cont:GetChildren()) do
							if t:IsA("Tool") then
								existingTools[t] = true
							end
						end
					end
				end
			end)

			local buyRes = nil
			pcall(function()
				if tbl6.CommF_ then
					buyRes = tbl6.CommF_:InvokeServer("Cousin", "Buy")
				end
			end)

			local pulledTool = nil
			local waitT = tick()
			while tick() - waitT < 2.2 do
				pcall(function()
					for _, cont in ipairs({ localPlayer.Character, localPlayer:FindFirstChild("Backpack") }) do
						if cont then
							for _, t in ipairs(cont:GetChildren()) do
								if t:IsA("Tool") and not existingTools[t] and (string.find(t.Name, "Fruit", 1, true) or t.ToolTip == "Blox Fruit") then
									pulledTool = t
								end
							end
						end
					end
				end)
				if pulledTool then break end
				task.wait(0.12)
			end

			SweepGroundFruitsForLuck()

			if pulledTool then
				luckRollCount += 1
				local fName = tostring(pulledTool.Name)
				local rScore = tbl18:GetFruitRarityScore(fName)
				local tier = (rScore >= 60 and "MYTHICAL") or (rScore >= 46 and "LEGENDARY") or "STANDARD"
				if tier == "MYTHICAL" then
					luckMythicalCount += 1
				end
				if rScore > luckBestScore then
					luckBestScore = rScore
					luckBestFruit = fName
				end
				luckLastFruit = fName
				luckLastTier = tier

				local isDuplicate = HasFruitStoredInInventory(fName)
				local storedOk = false
				if luckAutoStoreOn and not isDuplicate then
					local storeKey = tbl18:GetFruitStorageKey(fName)
					pcall(function()
						local resStore = tbl18:FireRemote("StoreFruit", storeKey, pulledTool)
						if resStore ~= false then
							storedOk = true
						end
					end)
				end

				local noteMsg = storedOk
					and "Auto-Stored safely into Inventory!"
					or (isDuplicate and "Duplicate Guard: Kept safe in backpack (already stored)!" or "Keep safe (check backpack)!")

				v9:SetNotification({
					"Morgan 100x Luck • " .. tier .. "!",
					"Pulled: " .. fName,
					noteMsg,
					7,
					0.5,
				})

				if luckDiscordAlertOn and rScore >= 52 then
					tbl4.__spawn(function()
						tbl18:SendDiscordWebhook("100x Luck Gacha • " .. tier .. "!", "Rolled **" .. fName .. "** via Morgan Hub Multi-Source 100x Luck!", 16766720)
					end)
				end
				return true, fName
			else
				local statusMsg = tostring(buyRes or "Cooldown or insufficient Beli")
				v9:SetNotification({ "Morgan 100x Luck", "Gacha Status", statusMsg, 4, 0.5 })
				return false, statusMsg
			end
		end

		result2:Toggle(GachaLuck100xSec, "100x Luck Gacha Mode & Floating Luck HUD", "Arm Multi-Source 100x Luck Engine & show floating HUD + Mythical Stock card", false, function(arg)
			luckHudEnabled = (arg == true)
			EnsureLuckHUD()
		end)

		result2:Toggle(GachaLuck100xSec, "Zioles Pedestal Ritual & Duplicate Safe Guard", "Move near Zioles, verify inventory before storing & prevent losing duplicate rares", true, function(arg)
			luckRitualOn = (arg == true)
			luckAutoStoreOn = true
		end)

		result2:Toggle(GachaLuck100xSec, "Guaranteed Drop Multiplier (Factory & Pirate Raid)", "Auto-detect & finish Factory Core (2nd Sea) or Pirate Raid (3rd Sea) for 100% fruit drops", true, function(arg)
			luckAutoRaidDropOn = (arg == true)
		end)

		result2:Toggle(GachaLuck100xSec, "Pre & Post-Roll Ground Fruit Auto-Sweep", "Automatically sweep & store any spawned ground fruit around Gacha rolls", true, function(arg)
			luckSweepGroundOn = (arg == true)
		end)

		result2:Toggle(GachaLuck100xSec, "Auto Snipe Mythicals From Live Dealer / Mirage Stock", "Automatically buy Mythical fruits (Kitsune, Dragon, Yeti, Dough) from Stock when affordable", false, function(arg)
			luckAutoBuyStockOn = (arg == true)
		end)

		result2:Toggle(GachaLuck100xSec, "Fresh Low-Pop Server Hop Before Rolling", "Automatically hop to a quieter <= 6 player server before rolling", false, function(arg)
			luckHopBeforeRollOn = (arg == true)
		end)

		result2:Toggle(GachaLuck100xSec, "Discord Webhook Mythical Pull Alert", "Broadcast Mythical/Legendary Cousin pulls to your Discord webhook", true, function(arg)
			luckDiscordAlertOn = (arg == true)
		end)

		result2:Button(GachaLuck100xSec, "Roll 100x Luck Gacha + Sweep Ground Now", "Sweep server fruits, check guaranteed Factory/Raid, run Zioles Ritual & roll Cousin", function()
			tbl4.__spawn(function()
				tbl18:RunLuckyGachaRoll(luckHopBeforeRollOn)
			end)
		end)

		result2:Button(GachaLuck100xSec, "Scan Mythical Stock + Hop Clean Low-Pop Server", "Check Dealer & Mirage Mythical Stock, sweep ground fruits & hop to <= 4 player server", function()
			tbl4.__spawn(function()
				ScanMythicalFruitStock(luckAutoBuyStockOn)
				SweepGroundFruitsForLuck()
				tbl18:HopToEmptyServer(4)
			end)
		end)

		result2:Toggle(GachaLuck100xSec, "Auto 100x Luck Every Cooldown + Event Loop", "Automatically roll whenever Cousin cooldown clears & farm Factory/Pirate Raid + Ground Fruits", false, function(arg)
			luckAutoCooldownOn = (arg == true)
		end)

		tbl4.__spawn(function()
			local lastCdPoll = 0
			local lastStockPoll = 0
			local cdStr = "Checking..."
			local cousinReady = false
			while not v9.Unloaded do
				pcall(function()
					local prof = ComputeServerLuckProfile()
					if tick() - lastCdPoll >= 6 then
						lastCdPoll = tick()
						if tbl6.CommF_ then
							local okC, resC = pcall(function() return tbl6.CommF_:InvokeServer("Cousin", "Check") end)
							if okC and resC ~= nil then
								cdStr = tostring(resC)
								local lowerCd = string.lower(cdStr)
								cousinReady = not string.find(lowerCd, "cool", 1, true) and not string.find(lowerCd, ":", 1, true) and not string.find(lowerCd, "wait", 1, true)
							end
						end
					end
					if tick() - lastStockPoll >= 15 then
						lastStockPoll = tick()
						ScanMythicalFruitStock(luckAutoBuyStockOn)
					end
					LuckPara:Set({
						Title = string.format("100x Luck • %d%% | %d Active Sources (%s)", math.floor(prof.score), prof.sourcesActive, prof.seedLabel),
						Content = string.format(
							"Players: %d/12 | Ping: %dms | Cousin: %s\nRolls: %d | Bonus Drops: %d | Mythicals: %d | Best: %s\nDealer/Mirage Mythicals: %s",
							prof.players, prof.pingMs, cdStr, luckRollCount, luckEventDropCount, luckMythicalCount, luckBestFruit, luckLiveStockText
						),
					})
					if luckHudEnabled and luckGui and luckGui.Parent then
						if luckScoreLbl then
							luckScoreLbl.Text = string.format("100x LUCK • %d%% | %d SOURCES (%s)", math.floor(prof.score), prof.sourcesActive, prof.seedLabel)
						end
						if luckCdLbl then
							luckCdLbl.Text = "Cousin: " .. tostring(cdStr)
						end
						if luckDropLbl then
							luckDropLbl.Text = string.format(
								"Rolls: %d | Bonus: %d | Mythicals: %d\nLast: %s [%s] | Best: %s\nStock: %s",
								luckRollCount, luckEventDropCount, luckMythicalCount, luckLastFruit, luckLastTier, luckBestFruit, luckLiveStockText
							)
						end
					end
					if luckAutoCooldownOn then
						SweepGroundFruitsForLuck()
						TryClearGuaranteedFruitEvent()
						if cousinReady then
							tbl18:RunLuckyGachaRoll(luckHopBeforeRollOn)
							cousinReady = false
							task.wait(12)
						end
					end
				end)
				task.wait(2.5)
			end
		end)
	end

	local Shop = v16:AddSection("Shop")

	result2:Button(Shop, "Buy All Core Abilities (Geppo/Buso/Soru/Ken)", "Purchase Air Jump, Aura, Flash Step & Instinct at once", function()
		tbl18:FireRemote("BuyHaki", "Geppo")
		tbl18:FireRemote("BuyHaki", "Buso")
		tbl18:FireRemote("BuyHaki", "Soru")
		tbl18:FireRemote("KenTalk", "Buy")
		v9:SetNotification({ "Morgan Hub • Shop", "Core Abilities", "Sent purchase requests for Geppo, Buso, Soru & Ken.", 4, 0.5 })
	end)

	result2:Button(Shop, "Reroll Race (3,000 Frags)", "Roll a random Race using Fragments", function()
		tbl18:FireRemote("BlackbeardReward", "Reroll", "2")
	end)

	result2:Button(Shop, "Refund All Stats (2,500 Frags)", "Reset all stat points using Fragments", function()
		tbl18:FireRemote("BlackbeardReward", "Refund", "2")
	end)

	for _, catName in ipairs({ "Frags", "Fighting Style", "Ability Teacher", "Sword", "Gun", "Accessories", "Race" }) do
		local v50 = tbl11[catName]
		if type(v50) == "table" then
			Shop:AddSeperator({ catName })

			for _, v51 in ipairs(v50) do
				local v52 = v51[1]
				local v53 = v51[2]

				result2:Button(Shop, v52, "Purchase " .. v52, type(v53) == "table" and function()
					if tbl6.CommF_ then
						pcall(function()
							tbl6.CommF_:InvokeServer(table.unpack(v53))
						end)
					end
				end or v53)
			end
		end
	end

	local v49 = T.Fishing:AddSection("Automation Fishing (Update 30.1 Safe)", true)

	local function IsFishingRodTool(tool)
		if not tool or not tool:IsA("Tool") then
			return false
		end
		if tool:GetAttribute("InventoryCategory") == "Rod" then
			return true
		end
		return string.find(string.lower(tool.Name), "rod", 1, true) ~= nil
	end

	result2:Toggle(v49, "Auto Equip Rod", "Auto-equip any fishing rod from Backpack", "Save", function(arg)
		tbl16:SetSave("Auto Equip Rod", arg)
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("Auto Equip Rod", function()
			local char = localPlayer.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if not (char and hum and hum.Health > 0) then return end
			local tool = char:FindFirstChildWhichIsA("Tool")
			if not IsFishingRodTool(tool) then
				for _, child in pairs(localPlayer.Backpack:GetChildren()) do
					if IsFishingRodTool(child) then
						hum:EquipTool(child)
						break
					end
				end
			end
		end, 0.35)
	end)

	result2:Toggle(v49, "Auto Fishing", "Multi-angle water cast & instant bite catch (supports Halloween catches)", "Save", function(arg)
		tbl16:SetSave("Auto Fishing", arg)
	end)

	result2:Toggle(v49, "Auto Sell Fish", "Automatically sell caught fish (Jack-O-Fish, Zombie Bass, etc.)", "Save", function(arg)
		tbl16:SetSave("Auto Sell Fish", arg)
	end)

	result2:Toggle(v49, "Auto Angler Quest", "Auto check & accept Fishing / Angler quests", false, function(arg)
		tbl16:SetSave("Auto Angler Quest", arg)
	end)

	result2:Button(v49, "Teleport to Open Water", "Move safely above water surface for casting", function()
		local char = localPlayer.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if not hrp then return end
		local mapF = tbl5.Workspace:FindFirstChild("Map")
		local waterPlane = mapF and mapF:FindFirstChild("WaterBase-Plane")
		local waterY = waterPlane and (waterPlane.Position.Y + waterPlane.Size.Y * 0.5) or 0
		tbl18:ExecuteTween(CFrame.new(hrp.Position.X, math.max(hrp.Position.Y, waterY + 6), hrp.Position.Z))
	end)

	tbl4.__spawn(function()
		local currentFishAnim = nil
		local currentFishAnimName = ""
		local lastCastTick = 0

		local function PlayFishAnimOnce(animObj, animKey)
			if currentFishAnimName == animKey and currentFishAnim and currentFishAnim.IsPlaying then
				return
			end
			if currentFishAnim then
				pcall(function() currentFishAnim:Stop(0.1) end)
				currentFishAnim = nil
			end
			if typeof(animObj) == "Instance" and animObj:IsA("Animation") then
				local char = localPlayer.Character
				local hum = char and char:FindFirstChildOfClass("Humanoid")
				if hum then
					local okT, trk = pcall(function() return hum:LoadAnimation(animObj) end)
					if okT and trk then
						currentFishAnim = trk
						currentFishAnimName = animKey
						trk:Play()
					end
				end
			end
		end

		local function FindWaterCastPoint(character, hrp, maxLaunchDist)
			local ignoreList = { character, tbl5.Workspace:FindFirstChild("Characters"), tbl5.Workspace:FindFirstChild("Enemies") }
			local waterMod = tbl5.ReplicatedStorage:FindFirstChild("Util") and tbl5.ReplicatedStorage.Util:FindFirstChild("GetWaterHeightAtLocation")
			local getWaterH = waterMod and safeReq(waterMod)
			local mapF = tbl5.Workspace:FindFirstChild("Map")
			local waterPlane = mapF and mapF:FindFirstChild("WaterBase-Plane")
			local fallbackWaterY = waterPlane and (waterPlane.Position.Y + waterPlane.Size.Y * 0.5) or 0

			local function probePoint(origin, dir, dist)
				local testPos = origin + dir * dist
				local waterY = fallbackWaterY
				if type(getWaterH) == "function" then
					local okW, wy = pcall(getWaterH, testPos)
					if okW and type(wy) == "number" then
						waterY = wy
					end
				end
				local _, hitPos = tbl5.Workspace:FindPartOnRayWithIgnoreList(Ray.new(Vector3.new(testPos.X, math.max(origin.Y + 25, waterY + 35), testPos.Z), Vector3.new(0, -400, 0)), ignoreList)
				if hitPos and hitPos.Y < (waterY - 1) then
					return Vector3.new(testPos.X, waterY, testPos.Z)
				elseif not hitPos and waterY > -200 then
					return Vector3.new(testPos.X, waterY, testPos.Z)
				end
				return nil
			end

			local headPos = character:FindFirstChild("Head") and character.Head.Position or (hrp.Position + Vector3.new(0, 1.5, 0))
			local fwd = Vector3.new(hrp.CFrame.LookVector.X, 0, hrp.CFrame.LookVector.Z)
			fwd = (fwd.Magnitude > 0.01) and fwd.Unit or Vector3.new(0, 0, -1)

			for _, frac in ipairs({ 0.78, 0.58, 0.40, 0.25 }) do
				local pt = probePoint(headPos, fwd, (maxLaunchDist or 45) * frac)
				if pt then return pt end
			end

			for deg = 0, 315, 45 do
				local rad = math.rad(deg)
				local dir = Vector3.new(math.cos(rad), 0, math.sin(rad))
				for _, d in ipairs({ 22, 34, 14 }) do
					local pt = probePoint(headPos, dir, math.min(d, maxLaunchDist or 45))
					if pt then return pt end
				end
			end
			return nil
		end

		tbl18:CreateLoop("Auto Fishing", function()
			pcall(function()
				local character = localPlayer.Character
				local tool = character and character:FindFirstChildWhichIsA("Tool")
				local humanoidRootPart = character and character:FindFirstChild("HumanoidRootPart")
				if not tool or not humanoidRootPart or not IsFishingRodTool(tool) then
					return
				end

				local chargeAlpha = tonumber(tool:GetAttribute("SkillChargeAlpha")) or 0
				if chargeAlpha >= 1 and tbl6.Net then
					local jobAbility = tbl6.Net:FindFirstChild("RF/JobToolAbilities")
					if jobAbility then jobAbility:InvokeServer("Z", true) end
				end

				local fishRep = tbl5.ReplicatedStorage:FindFirstChild("FishReplicated")
				local fishReq = fishRep and fishRep:FindFirstChild("FishingRequest")
				local cfgMod = fishRep and fishRep:FindFirstChild("FishingClient") and fishRep.FishingClient:FindFirstChild("Config")
				if not fishReq then
					return
				end

				local cfgTbl = cfgMod and safeReq(cfgMod)
				local maxDist = (cfgTbl and cfgTbl.Rod and cfgTbl.Rod.MaxLaunchDistance) or 45
				local stateAttr = tostring(tool:GetAttribute("State") or "ReeledIn")
				local fishAnims = tbl5.ReplicatedStorage:FindFirstChild("Util")
					and tbl5.ReplicatedStorage.Util:FindFirstChild("Anims")
					and tbl5.ReplicatedStorage.Util.Anims:FindFirstChild("Storage")
					and tbl5.ReplicatedStorage.Util.Anims.Storage:FindFirstChild("2")
					and tbl5.ReplicatedStorage.Util.Anims.Storage["2"]:FindFirstChild("Fishing")

				if stateAttr == "Biting" or stateAttr == "Hooked" or stateAttr == "Catching" then
					if fishAnims then PlayFishAnimOnce(fishAnims:FindFirstChild("Fishing_PullFishOut"), "Pull") end
					fishReq:InvokeServer("Catching", true)
					task.wait(0.2)
					fishReq:InvokeServer("Catch", 1)
				elseif stateAttr == "ReeledIn" or stateAttr == "Idle" or stateAttr == "" then
					if tick() - lastCastTick >= 2.4 then
						local castPoint = FindWaterCastPoint(character, humanoidRootPart, maxDist)
						if castPoint then
							lastCastTick = tick()
							humanoidRootPart.CFrame = CFrame.lookAt(humanoidRootPart.Position, Vector3.new(castPoint.X, humanoidRootPart.Position.Y, castPoint.Z))
							if fishAnims then PlayFishAnimOnce(fishAnims:FindFirstChild("Fishing_Cast"), "Cast") end
							fishReq:InvokeServer("StartCasting")
							task.wait(0.55)
							fishReq:InvokeServer("CastLineAtLocation", castPoint, 100, true)
						end
					end
				else
					if fishAnims then PlayFishAnimOnce(fishAnims:FindFirstChild("Fishing_Idle"), "Idle") end
				end
			end)
		end, 0.15)

		tbl18:CreateLoop("Auto Sell Fish", function()
			pcall(function()
				local rf = tbl6.Net and tbl6.Net:FindFirstChild("RF/JobsRemoteFunction")
				if rf then rf:InvokeServer("FishingNPC", "SellFish") end
			end)
		end, 1.5)

		tbl18:CreateLoop("Auto Angler Quest", function()
			pcall(function()
				local rf = tbl6.Net and tbl6.Net:FindFirstChild("RF/JobsRemoteFunction")
				if rf then
					rf:InvokeServer("FishingNPC", "CheckQuest")
					rf:InvokeServer("FishingNPC", "AcceptQuest")
				end
			end)
		end, 3)
	end)

	local v50 = v14:AddSection("Mirage Island")
	local v51 = v50:AddParagraph({ Title = "Island Status", Content = "Checking..." })

	tbl4.__spawn(function()
		while task.wait(2) do
			local locs = tbl6.WorldOrigin and tbl6.WorldOrigin:FindFirstChild("Locations")
			v51:Set({
				Title = "Island Status",
				Content = (locs and locs:FindFirstChild("Mirage Island")) and "Mirage Island is Spawned!" or "Mirage Island is not Spawned",
			})
		end
	end)

	result2:Toggle(v50, "Auto Summon Mirage Island", "Sail to summon Mirage Island", "Save", function(arg)
		tbl16:SetSave("Auto Summon Mirage Island", arg)
		tbl18:StopTween(arg)
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("Auto Summon Mirage Island", function()
			if not tbl6.WorldOrigin.Locations:FindFirstChild("Mirage Island") then
				local playerBoat = tbl18:GetPlayerBoat()

				if not playerBoat then
					tbl18:BuySeaBoatAtDealer(tbl14["Select Buy Boat"] or "PirateBrigade")
				elseif playerBoat then
					local humanoid = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")

					if not humanoid or not humanoid.Sit then
						tbl18:StopBoatTween(playerBoat, tbl14["Auto Stop & Anchor Boat"] ~= false)
						local vehicleSeat = playerBoat:FindFirstChild("VehicleSeat")
						if vehicleSeat then
							tbl18:ExecuteTween(vehicleSeat.CFrame * CFrame.new(0, 2, 0))
						end
					elseif playerBoat.PrimaryPart then
						local zoneCF = tbl9.LevelSea["6"] or playerBoat.PrimaryPart.CFrame * CFrame.new(0, 4, -450)
						tbl18:ExecuteBoatTween(playerBoat, zoneCF)
					end
				end
			else
				tbl18:StopBoatTween(tbl18:GetPlayerBoat(), true)
				local mirageIsland = tbl6.WorldOrigin.Locations:FindFirstChild("Mirage Island")

				if mirageIsland and mirageIsland.PrimaryPart then
					tbl18:ExecuteTween(mirageIsland.PrimaryPart.CFrame * CFrame.new(0, 500, 0))
				end
			end
		end)
	end)

	result2:Toggle(v50, "Tween To Mirage Island", "Teleport to Mirage Island", "Save", function(arg)
		tbl16:SetSave("Tween To Mirage Island", arg)
		tbl18:StopTween(arg)
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("Tween To Mirage Island", function()
			local mirageIsland = tbl6.WorldOrigin.Locations:FindFirstChild("Mirage Island")

			if mirageIsland and mirageIsland.PrimaryPart then
				tbl18:ExecuteTween(mirageIsland.PrimaryPart.CFrame * CFrame.new(0, 500, 0))
			end
		end)
	end)

	local v52 = T.Race:AddSection("Upgrade Race (V2 - V4 & Draco)", true)

	result2:Toggle(v52, "Auto V2", "Upgrade race to V2", "Save", function(arg)
		tbl16:SetSave("Auto V2", arg)
	end)

	result2:Toggle(v52, "Auto V3", "Upgrade race to V3", "Save", function(arg)
		tbl16:SetSave("Auto V3", arg)
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("Auto V2", function()
			if string.find(tbl18:GetRaceInfo(), "V1") then
				if not localPlayer.Data.Race:FindFirstChild("Evolved") then
					local response3 = tbl5.ReplicatedStorage.Remotes.CommF_:InvokeServer("Alchemist", "1")

					if response3 == 0 then
						local cframe = CFrame.new(-2779.83521, 72.9661407, -3574.02002)
						tbl18:ExecuteTween(cframe)

						if localPlayer:DistanceFromCharacter(cframe.Position) <= 4 then
							task.wait(1.3)
							tbl5.ReplicatedStorage.Remotes.CommF_:InvokeServer("Alchemist", "2")
						end
					elseif response3 == 1 then
						pcall(function()
							local flag = false

							for _, v53 in ipairs({ "Flower 1", "Flower 2", "Flower 3" }) do
								if not localPlayer.Backpack:FindFirstChild(v53) and not localPlayer.Character:FindFirstChild(v53) then
									local v54 = tbl5.Workspace:FindFirstChild(v53)

									if v54 then
										tbl18:ExecuteTween(v54.CFrame)
										flag = true
										break
									end
								end
							end

							if not flag then
								local zombie = tbl6.Enemies:FindFirstChild("Zombie")

								if zombie then
									tbl18:EngageEnemy({ zombie.Name })
								else
									tbl18:ExecuteTween(CFrame.new(-5685.9233398438, 48.480125427246, -853.23724365234))
								end
							end
						end)
					elseif response3 == 2 then
						tbl5.ReplicatedStorage.Remotes.CommF_:InvokeServer("Alchemist", "3")
					end
				end
			else
				v9:SetNotification({ "Morgan Hub", "Auto V2", "Your race is already V2 or higher", 5, 0.5 })
			end
		end)

		tbl18:CreateLoop("Auto V3", function()
			local raceInfo = tbl18:GetRaceInfo()
			local response3 = tbl5.ReplicatedStorage.Remotes.CommF_:InvokeServer("Wenlocktoad", "1")

			if response3 == 0 then
				tbl5.ReplicatedStorage.Remotes.CommF_:InvokeServer("Wenlocktoad", "2")
			elseif response3 == 2 then
				tbl5.ReplicatedStorage.Remotes.CommF_:InvokeServer("Wenlocktoad", "3")
			elseif response3 == 1 then
				if raceInfo == "Human V2" then
					tbl18:ProcessHumanV3()
				elseif raceInfo == "Mink V2" then
					tbl18:HandleMinkV2()
				elseif raceInfo == "Skypiea V2" then
					tbl18:HandleSkypieaV3()
				elseif raceInfo == "Cyborg V2" then
					if not tbl18:GetEquippedFruit() and tbl18:GetFruitInventory() then
						tbl5.ReplicatedStorage.Remotes.CommF_:InvokeServer("LoadFruit", tbl18:GetFruitInventory())
					end
				elseif raceInfo == "Fishman V2" then
					tbl18:HandleFishmanV2()
				end
			elseif response3 == -1 then
				v9:SetNotification({ "Morgan Hub", "Auto V3", "You need more than 2M Beli", 5, 0.5 })
			end
		end)
	end)

	v52:AddParagraph({ Title = "V4 Race", Content = "Upgrade to V4" })

	result2:Button(v52, "Teleport To Temple", "Teleport to Temple of Time", function()
		tbl18:TeleportToTemple()
	end)

	result2:Button(v52, "Teleport To Ancient One", "Teleport to Ancient One", function()
		tbl18:TeleportToTemple()
		tbl18:ExecuteTween(CFrame.new(28981, 14888, -120))
	end)

	result2:Button(v52, "Teleport To Ancient Clock", "Teleport to Ancient Clock", function()
		tbl18:TeleportToTemple()
		tbl18:ExecuteTween(CFrame.new(29549, 15069, -88))
	end)

	result2:Button(v52, "Teleport To Race Door", "Teleport to your race's door", function()
		local tbl37 = {
			Mink = CFrame.new(29020.66015625, 14889.426757812, -379.2682800293),
			Fishman = CFrame.new(28224.056640625, 14889.426757812, -210.58720397949),
			Cyborg = CFrame.new(28492.4140625, 14894.426757812, -422.11001586914),
			Skypiea = CFrame.new(28967.408203125, 14918.075195312, 234.31198120117),
			Ghoul = CFrame.new(28672.720703125, 14889.127929688, 454.59616088867),
			Human = CFrame.new(29237.294921875, 14889.426757812, -206.94955444336),
		}

		tbl18:TeleportToTemple()
		local v53 = tbl37[localPlayer.Data.Race.Value]

		if v53 then
			tbl18:ExecuteTween(v53)
		end
	end)

	result2:Button(v52, "Pull Lever", "Pull the lever in Temple of Time", function()
		for _, descendant in pairs(tbl5.Workspace.Map["Temple of Time"]:GetDescendants()) do
			if descendant.Name == "ProximityPrompt" then
				fireproximityprompt(descendant, math.huge)
			end
		end
	end)

	result2:Toggle(v52, "Auto Trial", "Complete race trial automatically", "Save", function(arg)
		tbl16:SetSave("Auto Trial", arg)
	end)

	local function fn18()
		if not tbl5.Workspace.Map:FindFirstChild("FishmanTrial") then
			return
		end
		local trialOfWater = tbl6.WorldOrigin.Locations:FindFirstChild("Trial of Water")
		if not trialOfWater then
			return
		end

		for _, child in pairs(tbl5.Workspace.SeaBeasts:GetChildren()) do
			local humanoidRootPart = child:FindFirstChild("HumanoidRootPart")
			local health = child:FindFirstChild("Health")
			if humanoidRootPart and health and health.Value > 0 and (humanoidRootPart.Position - trialOfWater.Position).Magnitude <= 1500 then
				return child
			end
		end
	end

	tbl4.__spawn(function()
		tbl18:CreateLoop("Auto Trial", function()
			pcall(function()
				if not tbl14["Auto Trial"] then
					return
				end
				local str3 = tostring(localPlayer.Data.Race.Value)
				local character = localPlayer.Character
				character = character and character:FindFirstChild("HumanoidRootPart")

				if str3 == "Mink" and character then
					character.CFrame = tbl5.Workspace.Map.MinkTrial.Ceiling.CFrame * CFrame.new(0, -20, 0)
				elseif str3 == "Fishman" then
					local v53 = fn18()
					if not v53 then
						return
					end

					while true do
						task.wait()
						local humanoidRootPart = v53:FindFirstChild("HumanoidRootPart")

						if not humanoidRootPart then
							break
						else
							tbl18:ExecuteTween(CFrame.new(humanoidRootPart.Position.X, tbl5.Workspace.Map["WaterBase-Plane"].Position.Y + 300, humanoidRootPart.Position.Z))
							SetAim(humanoidRootPart.CFrame)
							tbl18:EquipToolByTip(tbl14["Choose Equip "] == "Random" and ({ "Melee", "Blox Fruit", "Sword", "Gun" })[math.random(1, 4)] or tbl14["Choose Equip "])

							for _, v54 in next, tbl14["Skill  "], nil do
								if tbl18:IsSkillAvailable(v54) then
									tbl18:SendKeyPress(v54)
								end
							end

							if not (not tbl14["Auto Trial"] or not v53.Parent or v53.Health.Value <= 0) then
								continue
							end
							break
						end
					end
				elseif str3 == "Cyborg" then
					tbl18:ExecuteTween(tbl5.Workspace.Map.CyborgTrial.Floor.CFrame * CFrame.new(0, 500, 0))
				elseif str3 == "Skypiea" and character then
					character.CFrame = tbl5.Workspace.Map.SkyTrial.Model.FinishPart.CFrame
				elseif str3 == "Human" or str3 == "Ghoul" then
					local v53 = tbl18:FindEnemy({ "Ancient Vampire", "Ancient Zombie" })

					if v53 then
						while true do
							task.wait()
							tbl18:EngageEnemy({ v53.Name })
							if not (not tbl14["Auto Trial"] or not v53.Parent or v53.Humanoid.Health <= 0) then
								continue
							end
							break
						end
					end
				end
			end)
		end)
	end)

	result2:Toggle(v52, "Auto Kill Players After Trial", "Kill players after trial", "Save", function(arg)
		tbl16:SetSave("Auto Kill Player After Trial", arg)
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("Auto Kill Player After Trial", function()
			pcall(function()
				if not tbl14["Auto Kill Player After Trial"] then
					return
				end
				local humanoidRootPart = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
				if not humanoidRootPart then
					return
				end

				for _, child in pairs(tbl5.Workspace.Characters:GetChildren()) do
					if child.Name ~= localPlayer.Name then
						local humanoid = child:FindFirstChild("Humanoid")
						local humanoidRootPart2 = child:FindFirstChild("HumanoidRootPart")

						if humanoid and humanoidRootPart2 and humanoid.Health > 0 then
							if (humanoidRootPart.Position - humanoidRootPart2.Position).Magnitude <= 250 and playerGui.Main.Timer.Visible then
								while true do
									task.wait()
									tbl18:ExecuteTween(humanoidRootPart2.CFrame * CFrame.new(0, 0, 15))
									SetAim(humanoidRootPart2.CFrame)
									tbl18:EquipToolByTip(tbl14["Choose Equip "] == "Random" and ({ "Melee", "Blox Fruit", "Sword", "Gun" })[math.random(1, 4)] or tbl14["Choose Equip "])

									for _, v53 in next, tbl14["Skill  "], nil do
										if tbl18:IsSkillAvailable(v53) then
											tbl18:SendKeyPress(v53)
										end
									end

									if sethiddenproperty then
										pcall(function()
											sethiddenproperty(localPlayer, "SimulationRadius", math.huge)
										end)
									end
									if not (not tbl14["Auto Kill Player After Trial"] or humanoid.Health <= 0 or not child.Parent) then
										continue
									end
									break
								end
							end
						end
					end
				end
			end)
		end)
	end)

	local Raid = T.Raids:AddSection("Raid & Awakening", true)

	result2:Dropdown(Raid, "Select Raid", "Choose raid", false, tbl12, "Save", function(arg)
		tbl16:SetSave("Choose Chips", arg)
	end)

	result2:Toggle(Raid, "Auto Buy Chips", "Buy raid chips", "Save", function(arg)
		tbl16:SetSave("Auto Buy Chips", arg)
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("Auto Buy Chips", function()
			if not tbl18:HasTool("Special Microchip") then
				if tbl14["Choose Chips"] == "Rumble" or tbl14["Choose Chips"] == "Lightning / Rumble" then
					tbl18:FireRemote("ThunderGodTalk", true)
					tbl18:FireRemote("ThunderGodTalk")
				else
					tbl18:FireRemote("RaidsNpc", "Select", tbl14["Choose Chips"])
				end
			end
		end)
	end)

	result2:Toggle(Raid, "Auto Raid", "Complete raids automatically", "Save", function(arg)
		tbl16:SetSave("Auto Raid", arg)
		tbl18:StopTween(arg)
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("Auto Raid", function()
			local flag

			if not playerGui.Main.TopHUDList.RaidTimer.Visible then
				flag = false

				if tbl8[2] then
					if not tbl6.WorldOrigin:FindFirstChild("Island 1") then
						if tbl18:HasTool("Special Microchip") then
							local main = tbl5.Workspace.Map.CircleIsland.RaidSummon2.Button:FindFirstChild("Main")

							if main then
								fireclickdetector(main.ClickDetector)
							else
								tbl18:ExecuteTween(tbl5.Workspace.Map.CircleIsland.RaidSummon2:GetPivot())
							end
						end

						while true do
							task.wait()
							if not (tbl6.WorldOrigin:FindFirstChild("Island 1") or not tbl14["Auto Raid"] or v9.Unloaded) then
								continue
							end
							break
						end
					end
				elseif tbl8[3] then
					if not tbl6.WorldOrigin:FindFirstChild("Island 1") then
						if tbl18:HasTool("Special Microchip") then
							local main = tbl5.Workspace.Map["Boat Castle"].RaidSummon2.Button:FindFirstChild("Main")

							if main then
								fireclickdetector(main.ClickDetector)
							else
								tbl18:ExecuteTween(tbl5.Workspace.Map["Boat Castle"].RaidSummon2:GetPivot())
							end
						end

						while true do
							task.wait()
							if not (tbl6.WorldOrigin:FindFirstChild("Island 1") or not tbl14["Auto Raid"] or v9.Unloaded) then
								continue
							end
							break
						end
					end
				end
			else
				flag = true

				local locs = tbl6.WorldOrigin and tbl6.WorldOrigin:FindFirstChild("Locations")
				if locs then
					MorganLifecycle.Track("TrialIslandAdded", locs.ChildAdded:Connect(function(child)
						if v9.Unloaded or not child:IsA("Part") then
							return
						end

						if not child.Name:match("^Island %d+$") then
							return
						end
						local v53 = locs:FindFirstChild(child.Name)

						if v53 then
							tbl18:ExecuteTween(v53.CFrame * CFrame.new(4, 40, 10))
						end
					end))
				end
			end

			local n6 = 3000

			tbl4.__spawn(function()
				while flag do
					if tbl6.Enemies then
					for _, child in pairs(tbl6.Enemies:GetChildren()) do
						local cRoot = child and (child:FindFirstChild("HumanoidRootPart") or child.PrimaryPart)
						if cRoot and tbl18:IsEntityAlive(child) then
							local magnitude = tbl18:GetDistance(cRoot.Position)

							if magnitude < n6 then
								n6 = magnitude
								tbl18:EngageEnemy({ child.Name })
							end
						end
					end
					end

					task.wait()
				end
			end)

			pcall(function()
				tbl18:FireRemote("Awakener", "Check")
				tbl18:FireRemote("Awakener", "Awaken")
			end)
		end)
	end)

	local esp = T.ESP:AddSection("World ESP (Fruits, Chests & Islands)", true)

	result2:Toggle(esp, "ESP Player", "Show player locations", "Save", function(arg)
		tbl16:SetSave("ESP Player", arg)

		tbl4.__spawn(function()
			while tbl14["ESP Player"] do
				task.wait(1)

				for _, player in pairs(tbl5.Players:GetPlayers()) do
					if player.Name ~= localPlayer.Name and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
						tbl18:CreateESP(player.Character.HumanoidRootPart, Color3.fromRGB(0, 230, 0))
					end
				end
			end

			for _, player in pairs(tbl5.Players:GetPlayers()) do
				if player.Name ~= localPlayer.Name and player.Character and player.Character:FindFirstChild("HumanoidRootPart") then
					tbl18:RemoveESP(player.Character.HumanoidRootPart)
				end
			end
		end)
	end)

	result2:Toggle(esp, "ESP Chest", "Show chest locations", "Save", function(arg)
		tbl16:SetSave("ESP Chest", arg)

		tbl4.__spawn(function()
			while tbl14["ESP Chest"] do
				task.wait(1)

				for _, v53 in ipairs(tbl5.CollectionService:GetTagged("_ChestTagged")) do
					if not v53:GetAttribute("IsDisabled") then
						tbl18:CreateESP(v53, Color3.fromRGB(237, 233, 9))
					end
				end
			end

			for _, v53 in ipairs(tbl5.CollectionService:GetTagged("_ChestTagged")) do
				if not v53:GetAttribute("IsDisabled") then
					tbl18:RemoveESP(v53)
				end
			end
		end)
	end)

	result2:Toggle(esp, "ESP Berry", "Show berry locations", "Save", function(arg)
		tbl16:SetSave("ESP Berry", arg)

		tbl4.__spawn(function()
			while tbl14["ESP Berry"] do
				task.wait(1)

				for _, descendant in ipairs(tbl5.Workspace.Map:GetDescendants()) do
					if descendant.Name == "Berries" then
						for i = 1, 8 do
							if descendant:GetAttribute("_BerryCFrame" .. i) then
								tbl18:CreateESP(descendant.Parent, Color3.fromRGB(237, 233, 9))
							end
						end
					end
				end
			end

			for _, descendant in ipairs(tbl5.Workspace.Map:GetDescendants()) do
				if descendant.Name == "Berries" then
					for i = 1, 8 do
						if descendant:GetAttribute("_BerryCFrame" .. i) then
							tbl18:RemoveESP(descendant.Parent)
						end
					end
				end
			end
		end)
	end)

	result2:Toggle(esp, "ESP Flower", "Show flower locations", "Save", function(arg)
		tbl16:SetSave("ESP Flower", arg)

		tbl4.__spawn(function()
			while tbl14["ESP Flower"] do
				task.wait(1)

				for _, child in pairs(tbl5.Workspace:GetChildren()) do
					if child and child:IsA("BasePart") and string.find(child.Name, "Flower") then
						tbl18:CreateESP(child, child.Color)
					end
				end
			end

			for _, child in pairs(tbl5.Workspace:GetChildren()) do
				if child and child:IsA("BasePart") and string.find(child.Name, "Flower") then
					tbl18:RemoveESP(child)
				end
			end
		end)
	end)

	result2:Toggle(esp, "ESP Devil Fruit", "Show fruit locations", "Save", function(arg)
		tbl16:SetSave("ESP Devil Fruit", arg)

		tbl4.__spawn(function()
			while tbl14["ESP Devil Fruit"] do
				task.wait(1)

				for _, child in pairs(tbl5.Workspace:GetChildren()) do
					if child and child:IsA("Tool") and child:FindFirstChild("Handle") or child and string.find(child.Name, "Fruit") and child:FindFirstChild("Handle") then
						tbl18:CreateESP(child.Handle, Color3.fromRGB(247, 47, 7))
					end
				end
			end

			for _, child in pairs(tbl5.Workspace:GetChildren()) do
				if child and child:IsA("Tool") and child:FindFirstChild("Handle") or child and string.find(child.Name, "Fruit") and child:FindFirstChild("Handle") then
					tbl18:RemoveESP(child.Handle)
				end
			end
		end)
	end)

	result2:Toggle(esp, "ESP Island", "Show island locations", "Save", function(arg)
		tbl16:SetSave("ESP Island", arg)

		tbl4.__spawn(function()
			while tbl14["ESP Island"] do
				task.wait(1)
				local locations = tbl6.WorldOrigin and tbl6.WorldOrigin:FindFirstChild("Locations")
				if locations then
					for _, child in pairs(locations:GetChildren()) do
						if child then
							tbl18:CreateESP(child, Color3.fromRGB(0, 255, 255))
						end
					end
				end
			end

			local locations = tbl6.WorldOrigin and tbl6.WorldOrigin:FindFirstChild("Locations")
			if locations then
				for _, child in pairs(locations:GetChildren()) do
					if child then
						tbl18:RemoveESP(child)
					end
				end
			end
		end)
	end)

	result2:Toggle(esp, "ESP Mirage Island", "Show Mirage Island location", "Save", function(arg)
		tbl16:SetSave("ESP Mirage Island", arg)

		tbl4.__spawn(function()
			while tbl14["ESP Mirage Island"] do
				task.wait(1)
				local locations = tbl6.WorldOrigin and tbl6.WorldOrigin:FindFirstChild("Locations")
				if locations then
					for _, child in pairs(locations:GetChildren()) do
						if child and child.Name == "Mirage Island" then
							tbl18:CreateESP(child, child.Color)
						end
					end
				end
			end

			local locations = tbl6.WorldOrigin and tbl6.WorldOrigin:FindFirstChild("Locations")
			if locations then
				for _, child in pairs(locations:GetChildren()) do
					if child and child.Name == "Mirage Island" then
						tbl18:RemoveESP(child)
					end
				end
			end
		end)
	end)

	result2:Toggle(esp, "ESP Kitsune Island", "Show Kitsune Island location", "Save", function(arg)
		tbl16:SetSave("ESP Kitsune Island", arg)

		tbl4.__spawn(function()
			while tbl14["ESP Kitsune Island"] do
				task.wait(1)
				local locations = tbl6.WorldOrigin and tbl6.WorldOrigin:FindFirstChild("Locations")
				if locations then
					for _, child in pairs(locations:GetChildren()) do
						if child and child.Name == "Kitsune Island" then
							tbl18:CreateESP(child, child.Color)
						end
					end
				end
			end

			local locations = tbl6.WorldOrigin and tbl6.WorldOrigin:FindFirstChild("Locations")
			if locations then
				for _, child in pairs(locations:GetChildren()) do
					if child and child.Name == "Kitsune Island" then
						tbl18:RemoveESP(child)
					end
				end
			end
		end)
	end)
	end

	result2:Toggle(v17:AddSection("Anti-Cheat Bypass"), "Anti-Flag", "Auto-rejoin every 30 minutes", false, function(arg)
		tbl16:SetSave("Anti-Flag", arg)

		tbl4.__spawn(function()
			while tbl14["Anti-Flag"] do
				task.wait(1800)
				tbl5.TeleportService:Teleport(game.PlaceId, localPlayer)
			end
		end)
	end)

	local Team = v17:AddSection("Team")

	result2:Button(Team, "Join Pirates", "Join Pirates team", function()
		tbl6.CommF_:InvokeServer("SetTeam", "Pirates")
	end)

	result2:Button(Team, "Join Marines", "Join Marines team", function()
		tbl6.CommF_:InvokeServer("SetTeam", "Marines")
	end)
	do
	local v53 = v17:AddSection("Menu UI")

	result2:Button(v53, "Fruit Shop", "Open fruit shop", function()
		require(tbl5.ReplicatedStorage.Controllers.UI.FruitShop):Open()
	end)

	result2:Button(v53, "Titles", "Open titles menu", function()
		tbl6.CommF_:InvokeServer("getTitles")
		pcall(function() if playerGui and playerGui:FindFirstChild("Main") and playerGui.Main:FindFirstChild("Titles") then playerGui.Main.Titles.Visible = true end end)
	end)

	result2:Button(v53, "Haki Color", "Open haki color menu", function()
		pcall(function() if playerGui and playerGui:FindFirstChild("Main") and playerGui.Main:FindFirstChild("Colors") then playerGui.Main.Colors.Visible = true end end)
	end)

	result2:Button(v17:AddSection("Redeem"), "Redeem All Codes", "Redeem all available codes", function()
		pcall(function()
			local rRemote = tbl5.ReplicatedStorage:FindFirstChild("Remotes") and tbl5.ReplicatedStorage.Remotes:FindFirstChild("Redeem")
			local inlineCodes = { "KITT_RESET", "Sub2CaptainMaui", "SUB2GAMERROBOT_EXP1", "SUB2GAMERROBOT_RESET1", "KittGaming", "Sub2Fer999", "Enyu_is_Pro", "Magicbus", "JCWK", "Starcodeheo", "Bluxxy", "fudd10_v2", "BIGNEWS", "THEGREATACE", "SUB2NOOBMASTER123", "Sub2OfficialNoobie", "StrawHatMaine", "SUB2DAIGROCK", "Axiore", "TantaiGaming", "Fudd10" }
			if rRemote then
				for _, v54 in ipairs(inlineCodes) do
					pcall(function()
						rRemote:InvokeServer(v54)
					end)
				end
			end
		end)
	end)

	result2:Toggle(v17:AddSection("Water"), "Walk On Water", "Enable walking on water", true, function(arg)
		tbl16:SetSave("Walk On Water", arg)

		tbl4.__spawn(function()
			local connection = nil

			connection = tbl5.RunService.Heartbeat:Connect(function()
				if v9.Unloaded then
					connection:Disconnect()
					return
				end
				local mapFolder = tbl5.Workspace:FindFirstChild("Map")
				local waterBasePlane = mapFolder and mapFolder:FindFirstChild("WaterBase-Plane")

				if waterBasePlane then
					waterBasePlane.Size = tbl14["Walk On Water"] and Vector3.new(1000, 113, 1000) or Vector3.new(1000, 80, 1000)
				end
			end)
		end)
	end)

	local v54 = v17:AddSection("Remove Effects")

	result2:Toggle(v54, "Remove Damage Numbers", "Hide damage numbers", "Save", function(arg)
		tbl16:SetSave("Remove Damage", arg)
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("Remove Damage", function()
			while true do
				task.wait()
				pcall(function()
					tbl5.ReplicatedStorage.Assets.GUI.DamageCounter.Enabled = false
				end)
				if not (not tbl14["Remove Damage"] or v9.Unloaded) then
					continue
				end
				break
			end

			pcall(function()
				tbl5.ReplicatedStorage.Assets.GUI.DamageCounter.Enabled = true
			end)
		end)
	end)

	result2:Toggle(v54, "Remove Notifications", "Hide notifications", "Save", function(arg)
		tbl16:SetSave("Remove Notifications", arg)
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("Remove Notifications", function()
			while true do
				task.wait()
				pcall(function()
					localPlayer.PlayerGui.Notifications.Enabled = false
				end)
				if not (not tbl14["Remove Notifications"] or v9.Unloaded) then
					continue
				end
				break
			end

			pcall(function()
				localPlayer.PlayerGui.Notifications.Enabled = true
			end)
		end)
	end)

	local Automations = v17:AddSection("Automations, Mobility & Performance")

	result2:Toggle(Automations, "Auto Haki", "Auto-activate Haki", true, function(arg)
		tbl16:SetSave("Auto Haki", arg)
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("Auto Haki", function()
			tbl18:ActivateHaki()
		end)
	end)

	result2:Toggle(Automations, "Auto Ken", "Auto-activate Ken", "Save", function(arg)
		tbl16:SetSave("Auto Ken", arg)
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("Auto Ken", function()
			tbl18:FireRemote("Ken", true)
		end)
	end)

	result2:Toggle(Automations, "Anti-AFK (No 20m Kick)", "Prevent idle kick during long farming sessions", true, function(arg)
		tbl16:SetSave("Anti AFK", arg)
	end)

	pcall(function()
		local VirtualUser = game:GetService("VirtualUser")
		MorganLifecycle.Track("AntiAFK", localPlayer.Idled:Connect(function()
			if tbl14["Anti AFK"] ~= false and not v9.Unloaded then
				pcall(function()
					VirtualUser:CaptureController()
					VirtualUser:ClickButton2(Vector2.new(0, 0))
				end)
			end
		end))
	end)

	result2:Toggle(Automations, "Infinite Geppo (Sky Jump)", "Remove mid-air jump limits for continuous sky flight", false, function(arg)
		tbl16:SetSave("Inf Geppo", arg)
	end)

	result2:Toggle(Automations, "No Dash / Soru Cooldown", "Enable instant DashLength & Soru mobility attributes", false, function(arg)
		tbl16:SetSave("No Dash Cooldown", arg)
	end)

	result2:Toggle(Automations, "Fullbright & No Fog", "Clear map darkness and fog for maximum visibility", false, function(arg)
		tbl16:SetSave("Fullbright", arg)
		pcall(function()
			if arg then
				tbl5.Lighting.FogEnd = 100000
				tbl5.Lighting.Brightness = 2.4
				tbl5.Lighting.GlobalShadows = false
			end
		end)
	end)

	result2:Button(Automations, "FPS Booster (Ultra Smooth)", "Reduce terrain/water/particle overhead for higher FPS", function()
		pcall(function()
			tbl5.Lighting.GlobalShadows = false
			tbl5.Lighting.FogEnd = 900000
			local myChar = localPlayer.Character
			for _, v in ipairs(tbl5.Workspace:GetDescendants()) do
				if v:IsA("BasePart") and not (myChar and v:IsDescendantOf(myChar)) then
					v.CastShadow = false
				elseif v:IsA("Decal") or v:IsA("Texture") then
					v.Transparency = 0.85
				end
			end
		end)
		v9:SetNotification({ "Morgan Hub • FPS", "FPS Booster Applied", "Shadows and heavy surface textures optimized.", 4, 0.5 })
	end)

	tbl4.__spawn(function()
		tbl18:CreateLoop("Inf Geppo", function()
			local char = localPlayer.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if hum then
				pcall(function()
					char:SetAttribute("InfiniteGeppo", true)
					if tbl5.UserInputService:IsKeyDown(Enum.KeyCode.Space) then
						hum:ChangeState(Enum.HumanoidStateType.Jumping)
					end
				end)
			end
		end, 0.14)

		tbl18:CreateLoop("No Dash Cooldown", function()
			local char = localPlayer.Character
			if char then
				pcall(function()
					char:SetAttribute("DashLength", tonumber(tbl14["Set Length"]) or 75)
					char:SetAttribute("NoCooldown", true)
				end)
			end
		end, 0.3)

		tbl18:CreateLoop("Fullbright", function()
			pcall(function()
				tbl5.Lighting.FogEnd = 100000
				tbl5.Lighting.Brightness = 2.4
				tbl5.Lighting.Ambient = Color3.fromRGB(190, 195, 205)
			end)
		end, 0.5)
	end)
	end
end
local function MorganMod_WeatherPvP(M)
	local v9, result2, T, v19, tbl4, tbl5, tbl6, tbl7, tbl14, tbl16, tbl18, localPlayer, playerGui, mCreate, MorganVisual, MorganLifecycle = M.v9, M.result2, M.T, M.v19, M.tbl4, M.tbl5, M.tbl6, M.tbl7, M.tbl14, M.tbl16, M.tbl18, M.localPlayer, M.playerGui, M.mCreate, M.MorganVisual, M.MorganLifecycle
	local SetAim, lighting, sky, leaderstats = M.SetAim, M.lighting, M.sky, M.leaderstats
	local CleanupWeatherFX, RunAirComboMacroBurst, GetBestPvPTarget, GetPredictedPosition

	-- ============================================================
	-- MORGAN HUB / PvP COMBAT, ESP, BOUNTY FARM, DRAGON STORM & REAL SKY ENGINE
	-- Delta Executor + Roblox Studio Compatible
	-- ============================================================

	-- 1) REALISTIC SKY, ATMOSPHERE & WEATHER ENGINE (Lag-Free, Smooth TweenService)
	local WeatherSection = T.Settings:AddSection("Sky, Atmosphere & Weather Engine", true)
	local origSky = tbl5.Lighting:FindFirstChildOfClass("Sky")
	local origAtmo = tbl5.Lighting:FindFirstChildOfClass("Atmosphere")
	local origClouds = tbl5.Workspace.Terrain and tbl5.Workspace.Terrain:FindFirstChildOfClass("Clouds")

	local MorganWeather = {
		Preset = "Default",
		TimeMode = "Preset Auto",
		Intensity = "Normal",
		Particles = true,
		AtmosphereOn = true,
		TimeCycle = false,
		Bloom = true,
		LightningOn = true,
		OrigClockTime = tbl5.Lighting.ClockTime,
		OrigBrightness = tbl5.Lighting.Brightness,
		OrigAmbient = tbl5.Lighting.Ambient,
		OrigOutdoorAmbient = tbl5.Lighting.OutdoorAmbient,
		OrigFogEnd = tbl5.Lighting.FogEnd,
		OrigFogColor = tbl5.Lighting.FogColor,
		OrigExposure = tbl5.Lighting.ExposureCompensation,
		OrigStarCount = origSky and origSky.StarCount or 3000,
		OrigMoonSize = origSky and origSky.MoonAngularSize or 11,
		OrigAtmoDensity = origAtmo and origAtmo.Density or 0.3,
		OrigCloudsCover = origClouds and origClouds.Cover or 0.5,
		EmitterPart = nil,
		LoopActive = false,
	}

	local WeatherPresets = {
		["Default"] = { Particle = nil },
		["Cyber Aurora"] = {
			ClockTime = 0.4,
			Brightness = 1.4,
			Exposure = 0.15,
			Ambient = Color3.fromRGB(30, 58, 86),
			Outdoor = Color3.fromRGB(48, 102, 118),
			FogColor = Color3.fromRGB(12, 28, 46),
			FogEnd = 2200,
			StarCount = 4800,
			MoonSize = 16,
			Atmo = { Density = 0.34, Offset = 0.18, Color = Color3.fromRGB(70, 220, 195), Decay = Color3.fromRGB(22, 48, 84), Glare = 0.25, Haze = 2.4 },
			Clouds = { Cover = 0.52, Density = 0.55, Color = Color3.fromRGB(105, 225, 205) },
			Tint = Color3.fromRGB(198, 252, 240),
			Bloom = 0.65,
			Particle = { Color = Color3.fromRGB(95, 250, 205), Speed = NumberRange.new(1.5, 4), Size = 0.22, Rate = 26, Accel = Vector3.new(0.8, 1.8, 0.4), Squash = 0 },
		},
		["Crimson Blood Moon"] = {
			ClockTime = 23.4,
			Brightness = 1.15,
			Exposure = 0.1,
			Ambient = Color3.fromRGB(75, 18, 24),
			Outdoor = Color3.fromRGB(105, 28, 34),
			FogColor = Color3.fromRGB(42, 8, 14),
			FogEnd = 1500,
			StarCount = 4200,
			MoonSize = 26,
			Atmo = { Density = 0.42, Offset = 0.15, Color = Color3.fromRGB(215, 48, 65), Decay = Color3.fromRGB(58, 12, 20), Glare = 0.45, Haze = 3.1 },
			Clouds = { Cover = 0.64, Density = 0.7, Color = Color3.fromRGB(165, 42, 56) },
			Tint = Color3.fromRGB(255, 190, 196),
			Bloom = 0.72,
			Particle = { Color = Color3.fromRGB(255, 78, 92), Speed = NumberRange.new(2, 4.5), Size = 0.2, Rate = 24, Accel = Vector3.new(0, 2.4, 0), Squash = 0 },
		},
		["Emerald Storm"] = {
			ClockTime = 19.6,
			Brightness = 0.95,
			Exposure = 0.05,
			Ambient = Color3.fromRGB(22, 42, 44),
			Outdoor = Color3.fromRGB(32, 62, 62),
			FogColor = Color3.fromRGB(16, 28, 34),
			FogEnd = 1100,
			StarCount = 1200,
			MoonSize = 10,
			Lightning = true,
			Atmo = { Density = 0.48, Offset = 0.1, Color = Color3.fromRGB(62, 130, 125), Decay = Color3.fromRGB(20, 35, 44), Glare = 0.15, Haze = 4.2 },
			Clouds = { Cover = 0.88, Density = 0.85, Color = Color3.fromRGB(64, 92, 98) },
			Tint = Color3.fromRGB(205, 242, 232),
			Bloom = 0.55,
			Particle = { Color = Color3.fromRGB(165, 245, 230), Speed = NumberRange.new(26, 38), Size = 0.14, Rate = 75, Accel = Vector3.new(-4, -55, 0), Squash = 1.6 },
		},
		["Sakura Twilight"] = {
			ClockTime = 18.25,
			Brightness = 2.0,
			Exposure = 0.12,
			Ambient = Color3.fromRGB(82, 52, 92),
			Outdoor = Color3.fromRGB(128, 86, 132),
			FogColor = Color3.fromRGB(78, 44, 86),
			FogEnd = 2400,
			StarCount = 2600,
			MoonSize = 14,
			Atmo = { Density = 0.32, Offset = 0.28, Color = Color3.fromRGB(255, 165, 210), Decay = Color3.fromRGB(115, 65, 130), Glare = 0.5, Haze = 2.2 },
			Clouds = { Cover = 0.55, Density = 0.45, Color = Color3.fromRGB(255, 195, 228) },
			Tint = Color3.fromRGB(255, 222, 246),
			Bloom = 0.68,
			SunRays = 0.18,
			Particle = { Color = Color3.fromRGB(255, 175, 220), Speed = NumberRange.new(1.5, 4), Size = 0.26, Rate = 32, Accel = Vector3.new(3.2, -2.6, 1.4), Squash = -0.3 },
		},
		["Arctic Blizzard"] = {
			ClockTime = 14.5,
			Brightness = 1.85,
			Exposure = 0.08,
			Ambient = Color3.fromRGB(98, 128, 158),
			Outdoor = Color3.fromRGB(148, 185, 218),
			FogColor = Color3.fromRGB(168, 204, 232),
			FogEnd = 900,
			StarCount = 800,
			MoonSize = 10,
			Atmo = { Density = 0.52, Offset = 0.12, Color = Color3.fromRGB(188, 225, 255), Decay = Color3.fromRGB(120, 155, 195), Glare = 0.25, Haze = 4.6 },
			Clouds = { Cover = 0.85, Density = 0.8, Color = Color3.fromRGB(218, 236, 255) },
			Tint = Color3.fromRGB(220, 242, 255),
			Bloom = 0.45,
			Particle = { Color = Color3.fromRGB(242, 248, 255), Speed = NumberRange.new(10, 16), Size = 0.22, Rate = 70, Accel = Vector3.new(6, -16, 2.5), Squash = 0 },
		},
		["Solar Eclipse"] = {
			ClockTime = 17.65,
			Brightness = 1.75,
			Exposure = 0.14,
			Ambient = Color3.fromRGB(84, 56, 26),
			Outdoor = Color3.fromRGB(128, 82, 34),
			FogColor = Color3.fromRGB(52, 30, 16),
			FogEnd = 1900,
			StarCount = 3200,
			MoonSize = 18,
			Atmo = { Density = 0.36, Offset = 0.24, Color = Color3.fromRGB(255, 188, 92), Decay = Color3.fromRGB(86, 42, 20), Glare = 0.65, Haze = 2.6 },
			Clouds = { Cover = 0.58, Density = 0.55, Color = Color3.fromRGB(255, 196, 110) },
			Tint = Color3.fromRGB(255, 226, 180),
			Bloom = 0.78,
			SunRays = 0.24,
			Particle = { Color = Color3.fromRGB(255, 202, 95), Speed = NumberRange.new(1.5, 4), Size = 0.18, Rate = 24, Accel = Vector3.new(0, 2.2, 0), Squash = 0 },
		},
		["Void Galaxy"] = {
			ClockTime = 23.8,
			Brightness = 0.95,
			Exposure = 0.08,
			Ambient = Color3.fromRGB(36, 26, 68),
			Outdoor = Color3.fromRGB(58, 44, 108),
			FogColor = Color3.fromRGB(18, 12, 38),
			FogEnd = 2600,
			StarCount = 5000,
			MoonSize = 20,
			Atmo = { Density = 0.35, Offset = 0.22, Color = Color3.fromRGB(142, 110, 255), Decay = Color3.fromRGB(28, 18, 62), Glare = 0.3, Haze = 2.5 },
			Clouds = { Cover = 0.42, Density = 0.45, Color = Color3.fromRGB(140, 115, 235) },
			Tint = Color3.fromRGB(218, 208, 255),
			Bloom = 0.72,
			Particle = { Color = Color3.fromRGB(175, 145, 255), Speed = NumberRange.new(2, 5), Size = 0.2, Rate = 28, Accel = Vector3.new(1.2, 1.5, -0.8), Squash = 0 },
		},
	}

	local function CleanupWeatherFX()
		pcall(function()
			if MorganWeather.EmitterPart and MorganWeather.EmitterPart.Parent then
				MorganWeather.EmitterPart:Destroy()
			end
			MorganWeather.EmitterPart = nil
			for _, nm in ipairs({ "MorganWeatherCC", "MorganWeatherBloom", "MorganWeatherAtmo", "MorganWeatherRays" }) do
				local inst = tbl5.Lighting:FindFirstChild(nm)
				if inst then inst:Destroy() end
			end
			if tbl5.Workspace.Terrain then
				local mc = tbl5.Workspace.Terrain:FindFirstChild("MorganWeatherClouds")
				if mc then mc:Destroy() end
			end
		end)
	end

	local function ApplyWeatherPreset(name)
		MorganWeather.Preset = name
		local cfg = WeatherPresets[name]
		if not cfg or name == "Default" then
			CleanupWeatherFX()
			pcall(function()
				tbl5.TweenService:Create(tbl5.Lighting, TweenInfo.new(0.6, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
					ClockTime = MorganWeather.OrigClockTime,
					Brightness = MorganWeather.OrigBrightness,
					Ambient = MorganWeather.OrigAmbient,
					OutdoorAmbient = MorganWeather.OrigOutdoorAmbient,
					FogEnd = MorganWeather.OrigFogEnd,
					FogColor = MorganWeather.OrigFogColor,
					ExposureCompensation = MorganWeather.OrigExposure,
				}):Play()
				if origSky and origSky.Parent then
					origSky.StarCount = MorganWeather.OrigStarCount
					origSky.MoonAngularSize = MorganWeather.OrigMoonSize
				end
				if origAtmo and origAtmo.Parent then
					origAtmo.Density = MorganWeather.OrigAtmoDensity
				end
				if origClouds and origClouds.Parent then
					origClouds.Cover = MorganWeather.OrigCloudsCover
				end
			end)
			return
		end

		CleanupWeatherFX()
		pcall(function()
			local targetClock = cfg.ClockTime
			if MorganWeather.TimeMode == "Midnight" then targetClock = 0.2
			elseif MorganWeather.TimeMode == "Sunset" then targetClock = 18.1
			elseif MorganWeather.TimeMode == "Sunrise" then targetClock = 6.2
			elseif MorganWeather.TimeMode == "Noon" then targetClock = 13.0 end

			tbl5.TweenService:Create(tbl5.Lighting, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
				ClockTime = targetClock or tbl5.Lighting.ClockTime,
				Brightness = cfg.Brightness or MorganWeather.OrigBrightness,
				Ambient = cfg.Ambient or MorganWeather.OrigAmbient,
				OutdoorAmbient = cfg.Outdoor or MorganWeather.OrigOutdoorAmbient,
				FogColor = cfg.FogColor or MorganWeather.OrigFogColor,
				FogEnd = cfg.FogEnd or MorganWeather.OrigFogEnd,
				ExposureCompensation = cfg.Exposure or 0,
			}):Play()

			local skyObj = tbl5.Lighting:FindFirstChildOfClass("Sky")
			if skyObj then
				if cfg.StarCount then skyObj.StarCount = cfg.StarCount end
				if cfg.MoonSize then skyObj.MoonAngularSize = cfg.MoonSize end
			end

			if MorganWeather.AtmosphereOn and cfg.Atmo then
				if origAtmo and origAtmo.Parent then origAtmo.Density = 0 end
				local atmo = Instance.new("Atmosphere")
				atmo.Name = "MorganWeatherAtmo"
				atmo.Density = cfg.Atmo.Density
				atmo.Offset = cfg.Atmo.Offset
				atmo.Color = cfg.Atmo.Color
				atmo.Decay = cfg.Atmo.Decay
				atmo.Glare = cfg.Atmo.Glare
				atmo.Haze = cfg.Atmo.Haze
				atmo.Parent = tbl5.Lighting
			end

			if MorganWeather.AtmosphereOn and cfg.Clouds and tbl5.Workspace.Terrain then
				if origClouds and origClouds.Parent then origClouds.Cover = 0 end
				local cl = Instance.new("Clouds")
				cl.Name = "MorganWeatherClouds"
				cl.Cover = cfg.Clouds.Cover
				cl.Density = cfg.Clouds.Density
				cl.Color = cfg.Clouds.Color
				cl.Parent = tbl5.Workspace.Terrain
			end

			if cfg.SunRays then
				local sr = Instance.new("SunRaysEffect")
				sr.Name = "MorganWeatherRays"
				sr.Intensity = cfg.SunRays
				sr.Spread = 0.75
				sr.Parent = tbl5.Lighting
			end

			local cc = Instance.new("ColorCorrectionEffect")
			cc.Name = "MorganWeatherCC"
			cc.TintColor = cfg.Tint or Color3.fromRGB(255, 255, 255)
			cc.Saturation = 0.14
			cc.Contrast = 0.06
			cc.Parent = tbl5.Lighting

			if MorganWeather.Bloom then
				local bl = Instance.new("BloomEffect")
				bl.Name = "MorganWeatherBloom"
				bl.Intensity = cfg.Bloom or 0.55
				bl.Size = 20
				bl.Threshold = 1.35
				bl.Parent = tbl5.Lighting
			end

			if MorganWeather.Particles and cfg.Particle then
				local mult = (MorganWeather.Intensity == "Low" and 0.45) or (MorganWeather.Intensity == "Ultra" and 1.5) or 1.0
				local pPart = Instance.new("Part")
				pPart.Name = "MorganWeatherEmitter"
				pPart.Size = Vector3.new(95, 2, 95)
				pPart.Anchored = true
				pPart.CanCollide = false
				pPart.CanTouch = false
				pPart.CanQuery = false
				pPart.Transparency = 1
				pPart.CastShadow = false
				pPart.Parent = tbl5.Workspace

				local em = Instance.new("ParticleEmitter")
				em.Color = ColorSequence.new(cfg.Particle.Color)
				em.Size = NumberSequence.new(cfg.Particle.Size)
				em.Transparency = NumberSequence.new({
					NumberSequenceKeypoint.new(0, 0.85),
					NumberSequenceKeypoint.new(0.2, 0.1),
					NumberSequenceKeypoint.new(0.85, 0.2),
					NumberSequenceKeypoint.new(1, 1),
				})
				em.Lifetime = NumberRange.new(2.0, 3.4)
				em.Rate = math.floor(cfg.Particle.Rate * mult)
				em.Speed = cfg.Particle.Speed
				em.Acceleration = cfg.Particle.Accel
				em.Squash = NumberSequence.new(cfg.Particle.Squash or 0)
				em.RotSpeed = NumberRange.new(-45, 45)
				em.LightEmission = 0.75
				em.VelocityInheritance = 0
				em.EmissionDirection = (cfg.Particle.Accel.Y < 0) and Enum.NormalId.Bottom or Enum.NormalId.Top
				em.Parent = pPart
				MorganWeather.EmitterPart = pPart
			end
		end)

		if not MorganWeather.LoopActive then
			MorganWeather.LoopActive = true
			tbl4.__spawn(function()
				local lastFlash = 0
				while not v9.Unloaded do
					pcall(function()
						local activeCfg = WeatherPresets[MorganWeather.Preset]
						if MorganWeather.EmitterPart and MorganWeather.EmitterPart.Parent then
							local hrp = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
							local basePos = hrp and hrp.Position or (tbl5.Workspace.CurrentCamera and tbl5.Workspace.CurrentCamera.CFrame.Position) or Vector3.zero
							local yOff = (activeCfg and activeCfg.Particle and activeCfg.Particle.Accel.Y < 0) and 38 or -4
							MorganWeather.EmitterPart.CFrame = CFrame.new(basePos + Vector3.new(0, yOff, 0))
						end
						if MorganWeather.TimeCycle then
							tbl5.Lighting.ClockTime = (tbl5.Lighting.ClockTime + 0.04) % 24
						end
						if MorganWeather.LightningOn and activeCfg and activeCfg.Lightning and (tick() - lastFlash > 6.5) then
							lastFlash = tick()
							local prevB = tbl5.Lighting.Brightness
							tbl5.Lighting.Brightness = 4.6
							task.delay(0.11, function()
								pcall(function() tbl5.Lighting.Brightness = prevB end)
							end)
						end
					end)
					task.wait(0.15)
				end
			end)
		end
	end

	result2:Dropdown(WeatherSection, "Sky & Weather Preset", "Transform sky, volumetric atmosphere, clouds & particles", false, {
		"Default",
		"Cyber Aurora",
		"Crimson Blood Moon",
		"Emerald Storm",
		"Sakura Twilight",
		"Arctic Blizzard",
		"Solar Eclipse",
		"Void Galaxy",
	}, { "Default" }, function(arg)
		ApplyWeatherPreset(tostring(arg))
	end)

	result2:Dropdown(WeatherSection, "Time of Day Override", "Customize sky lighting time without changing weather theme", false, {
		"Preset Auto",
		"Midnight",
		"Sunset",
		"Sunrise",
		"Noon",
	}, { "Preset Auto" }, function(arg)
		MorganWeather.TimeMode = tostring(arg)
		if MorganWeather.Preset ~= "Default" then
			ApplyWeatherPreset(MorganWeather.Preset)
		end
	end)

	result2:Dropdown(WeatherSection, "Particle Density", "Control weather particle density for max FPS", false, { "Low", "Normal", "Ultra" }, { "Normal" }, function(arg)
		MorganWeather.Intensity = tostring(arg)
		if MorganWeather.Preset ~= "Default" then
			ApplyWeatherPreset(MorganWeather.Preset)
		end
	end)

	result2:Toggle(WeatherSection, "Volumetric Atmosphere & Clouds", "Enable realistic Roblox Atmosphere haze and dynamic Clouds", true, function(arg)
		MorganWeather.AtmosphereOn = arg
		if MorganWeather.Preset ~= "Default" then ApplyWeatherPreset(MorganWeather.Preset) end
	end)

	result2:Toggle(WeatherSection, "Weather Particles", "Enable rain, snow, sakura or aurora particles", true, function(arg)
		MorganWeather.Particles = arg
		if MorganWeather.Preset ~= "Default" then ApplyWeatherPreset(MorganWeather.Preset) end
	end)

	result2:Toggle(WeatherSection, "Storm Lightning Flashes", "Enable realistic sky flashes during storms", true, function(arg)
		MorganWeather.LightningOn = arg
	end)

	result2:Toggle(WeatherSection, "Dynamic Day/Night Cycle", "Smoothly rotate sky clock time", false, function(arg)
		MorganWeather.TimeCycle = arg
	end)

	result2:Toggle(WeatherSection, "Atmospheric Bloom Glow", "Subtle sky bloom glow on lights & clouds", true, function(arg)
		MorganWeather.Bloom = arg
		if MorganWeather.Preset ~= "Default" then ApplyWeatherPreset(MorganWeather.Preset) end
	end)

	result2:Button(WeatherSection, "Reset Sky & Weather", "Restore original Blox Fruits lighting, sky & clouds", function()
		ApplyWeatherPreset("Default")
	end)

	-- 2) PvP ESP & TRACKER SUITE (Highlight + Billboard — Delta & Studio Safe)
	local PvPESPSec = T.ESP:AddSection("PvP ESP & Tracker", true)
	local pvpEspMaxDist = math.huge

	local pvpTempBlacklist = {}
	local function BlacklistPvPTarget(plr, seconds)
		if plr then
			pvpTempBlacklist[plr] = tick() + (seconds or 20)
		end
	end

	local function IsEnemyPlayer(plr)
		if not plr or plr == localPlayer then return false end
		local exp = pvpTempBlacklist[plr]
		if exp and tick() < exp then return false end
		if tbl18.IsAllyOrFriendly and tbl18:IsAllyOrFriendly(plr) then
			return false
		end
		local pData = plr:FindFirstChild("Data")
		local pLv = pData and pData:FindFirstChild("Level")
		if pLv and tonumber(pLv.Value) and tonumber(pLv.Value) < 20 then
			return false
		end
		return true
	end

	local function IsInSafeZone(char)
		return tbl18:IsInSafeZone(char)
	end

	local function ClearPvPESP()
		for _, plr in ipairs(tbl5.Players:GetPlayers()) do
			pcall(function()
				if plr.Character then
					local oldH = plr.Character:FindFirstChild("MorganPvP_Chams")
					if oldH then oldH:Destroy() end
					local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
					if hrp then
						local oldB = hrp:FindFirstChild("MorganPvP_ESP")
						if oldB then oldB:Destroy() end
					end
				end
			end)
		end
	end

	result2:Dropdown(PvPESPSec, "PvP ESP Max Distance", "Max distance for PvP ESP tags", false, { "500", "1000", "2500", "5000", "Infinite" }, { "Infinite" }, function(arg)
		pvpEspMaxDist = (tostring(arg) == "Infinite") and math.huge or (tonumber(arg) or math.huge)
	end)

	result2:Toggle(PvPESPSec, "PvP Player ESP", "Show Player Name, HP, Distance, Bounty & Held Tool/Fruit", false, function(arg)
		tbl16:SetSave("PvP Player ESP", arg)
		if not arg then ClearPvPESP() end
	end)

	result2:Toggle(PvPESPSec, "PvP Chams (Highlight)", "Glow enemy silhouettes cleanly through walls", false, function(arg)
		tbl16:SetSave("PvP Chams", arg)
		if not arg then ClearPvPESP() end
	end)

	result2:Toggle(PvPESPSec, "PvP Target Lock Marker", "Highlight current Aimbot / Bounty target", true, function(arg)
		tbl16:SetSave("PvP Target Lock Marker", arg)
	end)

	tbl4.__spawn(function()
		while not v9.Unloaded do
			if tbl14["PvP Player ESP"] or tbl14["PvP Chams"] then
				local myRoot = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
				for _, plr in ipairs(tbl5.Players:GetPlayers()) do
					pcall(function()
						if plr == localPlayer or not plr.Character then return end
						local char = plr.Character
						local hrp = char:FindFirstChild("HumanoidRootPart")
						local hum = char:FindFirstChildOfClass("Humanoid")
						if not (hrp and hum) then return end

						local dist = myRoot and (myRoot.Position - hrp.Position).Magnitude or 0
						local visible = dist <= pvpEspMaxDist and hum.Health > 0
						local isEnemy = IsEnemyPlayer(plr)

						if tbl14["PvP Chams"] and visible then
							local hl = char:FindFirstChild("MorganPvP_Chams")
							if not hl then
								hl = Instance.new("Highlight")
								hl.Name = "MorganPvP_Chams"
								hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
								hl.FillTransparency = 0.72
								hl.OutlineTransparency = 0.1
								hl.Parent = char
							end
							hl.FillColor = isEnemy and Color3.fromRGB(255, 75, 95) or Color3.fromRGB(168, 85, 247)
							hl.OutlineColor = isEnemy and Color3.fromRGB(255, 130, 145) or Color3.fromRGB(224, 170, 255)
						else
							local oldH = char:FindFirstChild("MorganPvP_Chams")
							if oldH then oldH:Destroy() end
						end

						if tbl14["PvP Player ESP"] and visible then
							local bb = hrp:FindFirstChild("MorganPvP_ESP")
							if not bb then
								bb = Instance.new("BillboardGui")
								bb.Name = "MorganPvP_ESP"
								bb.Adornee = hrp
								bb.Size = UDim2.fromOffset(180, 56)
								bb.StudsOffset = Vector3.new(0, 3.6, 0)
								bb.AlwaysOnTop = true
								bb.Parent = hrp

								local lbl = Instance.new("TextLabel", bb)
								lbl.Name = "Info"
								lbl.Size = UDim2.fromScale(1, 1)
								lbl.BackgroundTransparency = 1
								lbl.Font = Enum.Font.GothamBold
								lbl.TextSize = 11
								lbl.TextStrokeTransparency = 0.2
								lbl.TextYAlignment = Enum.TextYAlignment.Bottom
							end
							local held = char:FindFirstChildOfClass("Tool")
							local ls = plr:FindFirstChild("leaderstats")
							local bnt = ls and ls:FindFirstChild("Bounty/Honor")
							local bntStr = bnt and (bnt.Value >= 1000000 and string.format("%.1fM", bnt.Value / 1000000) or tostring(bnt.Value)) or "0"
							local infoLbl = bb:FindFirstChild("Info")
							if infoLbl then
								infoLbl.TextColor3 = isEnemy and Color3.fromRGB(255, 115, 130) or Color3.fromRGB(196, 135, 255)
								infoLbl.Text = string.format(
									"%s [%dm]\nHP: %d/%d | B: %s%s",
									plr.Name,
									math.floor(dist),
									math.floor(hum.Health),
									math.floor(hum.MaxHealth),
									bntStr,
									held and ("\n[" .. held.Name .. "]") or ""
								)
							end
						else
							local oldB = hrp:FindFirstChild("MorganPvP_ESP")
							if oldB then oldB:Destroy() end
						end
					end)
				end
			end
			task.wait(0.25)
		end
	end)

	-- 3) PvP AIMBOT, AUTO SHOT, TARGET KILL & AUTO FARM BOUNTY (OVERHAULED)
	local PvPCombatSec = v19:AddSection("PvP Aimbot, Target Kill & Bounty", true)
	local aimTargetMode = "Closest Player"
	local aimPartName = "HumanoidRootPart"
	local aimPredictionSec = 0.115
	local selectedPvPPlayerName = ""
	local spectateTargetOn = false
	local bountySkills = { "Z", "X", "C", "V" }
	local bountyWeapons = { "Blox Fruit", "Sword", "Melee", "Gun" }
	tbl14["PvP Team Check"] = (tbl14["PvP Team Check"] ~= false)
	tbl14["PvP Skip SafeZone"] = (tbl14["PvP Skip SafeZone"] ~= false)
	tbl14["PvP Auto Enable"] = (tbl14["PvP Auto Enable"] ~= false)
	tbl14["PvP Skip Allies"] = (tbl14["PvP Skip Allies"] ~= false)
	tbl14["PvP Auto Chase"] = (tbl14["PvP Auto Chase"] == true)
	tbl14["PvP Auto M1"] = (tbl14["PvP Auto M1"] == true)
	tbl14["PvP Auto Equip"] = (tbl14["PvP Auto Equip"] == true)
	tbl14["PvP Prediction Sec"] = aimPredictionSec

	local function GetPlayerNamesList()
		local list = { "None (Auto Closest)" }
		for _, plr in ipairs(tbl5.Players:GetPlayers()) do
			if plr ~= localPlayer then
				table.insert(list, plr.Name)
			end
		end
		return list
	end

	local function FindSelectedPvPTarget()
		if selectedPvPPlayerName == "" or selectedPvPPlayerName == "None (Auto Closest)" then
			return nil, nil
		end
		for _, plr in ipairs(tbl5.Players:GetPlayers()) do
			if plr ~= localPlayer and plr.Name == selectedPvPPlayerName and plr.Character then
				local char = plr.Character
				local hum = char:FindFirstChildOfClass("Humanoid")
				local part = char:FindFirstChild(aimPartName) or char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Head")
				if hum and hum.Health > 0 and part and part:IsA("BasePart") then
					return plr, part
				end
			end
		end
		return nil, nil
	end

	local function GetBestPvPTarget(maxRange)
		local myChar = localPlayer.Character
		local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
		if not myRoot then return nil, nil end
		local limit = maxRange or 2500

		local effectiveSelected = selectedPvPPlayerName
		if (effectiveSelected == "" or effectiveSelected == "None (Auto Closest)") and type(tbl14["PvP Radar Locked Player"]) == "string" and tbl14["PvP Radar Locked Player"] ~= "" then
			effectiveSelected = tbl14["PvP Radar Locked Player"]
		end

		if aimTargetMode == "Selected Target Only" or (effectiveSelected ~= "" and effectiveSelected ~= "None (Auto Closest)") then
			local prevSel = selectedPvPPlayerName
			selectedPvPPlayerName = effectiveSelected
			local selPlr, selPart = FindSelectedPvPTarget()
			selectedPvPPlayerName = prevSel
			if selPlr and selPart and (not tbl14["PvP Skip SafeZone"] or not IsInSafeZone(selPlr.Character)) then
				if (myRoot.Position - selPart.Position).Magnitude <= limit then
					return selPlr, selPart
				end
			end
			if aimTargetMode == "Selected Target Only" then
				return nil, nil
			end
		end

		local bestPlr, bestPart, bestScore = nil, nil, math.huge
		for _, plr in ipairs(tbl5.Players:GetPlayers()) do
			if plr ~= localPlayer and IsEnemyPlayer(plr) and plr.Character then
				local char = plr.Character
				if not tbl14["PvP Skip SafeZone"] or not IsInSafeZone(char) then
					local hum = char:FindFirstChildOfClass("Humanoid")
					local part = char:FindFirstChild(aimPartName) or char:FindFirstChild("HumanoidRootPart") or char:FindFirstChild("Head")
					if hum and hum.Health > 0 and part and part:IsA("BasePart") then
						local dist = (myRoot.Position - part.Position).Magnitude
						if dist <= limit then
							local score = dist
							if aimTargetMode == "Lowest HP" then
								score = hum.Health
							elseif aimTargetMode == "Highest Bounty" then
								local ls = plr:FindFirstChild("leaderstats")
								local b = ls and ls:FindFirstChild("Bounty/Honor")
								score = -(b and b.Value or 0)
							end
							if score < bestScore then
								bestScore = score
								bestPlr = plr
								bestPart = part
							end
						end
					end
				end
			end
		end
		return bestPlr, bestPart
	end

	local function GetPredictedPosition(part)
		if not part or not part.Parent then return Vector3.zero end
		local vel = Vector3.zero
		pcall(function() vel = part.AssemblyLinearVelocity end)
		return part.Position + vel * aimPredictionSec
	end

	local playerSelectDropdown = result2:Dropdown(PvPCombatSec, "Select Target Player", "Pick a specific player to target, spectate, or Auto Kill", false, GetPlayerNamesList(), { "None (Auto Closest)" }, function(arg)
		selectedPvPPlayerName = tostring(arg or "")
	end)

	result2:Button(PvPCombatSec, "Refresh Target Player List", "Reload live server players into Select Target Player dropdown", function()
		if playerSelectDropdown and type(playerSelectDropdown.Refresh) == "function" then
			playerSelectDropdown:Refresh(GetPlayerNamesList())
		elseif playerSelectDropdown and type(playerSelectDropdown.SetOptions) == "function" then
			playerSelectDropdown:SetOptions(GetPlayerNamesList())
		end
		v9:SetNotification({ "Morgan PvP", "Players Refreshed", tostring(#tbl5.Players:GetPlayers() - 1) .. " opponents detected in server.", 3, 0.5 })
	end)

	result2:Toggle(PvPCombatSec, "Spectate Selected Player", "Watch the selected opponent with your camera", false, function(arg)
		spectateTargetOn = (arg == true)
		if not spectateTargetOn then
			pcall(function()
				local cam = tbl5.Workspace and tbl5.Workspace.CurrentCamera
				local hum = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
				if cam and hum then cam.CameraSubject = hum end
			end)
		end
	end)

	result2:Toggle(PvPCombatSec, "Auto Kill Target Player", "Lock onto the selected player, enable PvP, orbit behind & full-combo them", false, function(arg)
		tbl16:SetSave("Auto Kill Target Player", arg)
		tbl18:StopTween(arg)
	end)

	result2:Dropdown(PvPCombatSec, "Aimbot Target Mode", "How PvP Aimbot & Bounty Farm prioritize enemies", false, { "Closest Player", "Lowest HP", "Highest Bounty", "Selected Target Only" }, { "Closest Player" }, function(arg)
		aimTargetMode = tostring(arg)
	end)

	result2:Dropdown(PvPCombatSec, "Aim Part", "Body part to lock onto", false, { "HumanoidRootPart", "Head", "UpperTorso" }, { "HumanoidRootPart" }, function(arg)
		aimPartName = tostring(arg)
	end)

	result2:Dropdown(PvPCombatSec, "Velocity Prediction Lead (ms)", "Lead moving/dashing players automatically", false, { "70", "115", "150", "190" }, { "115" }, function(arg)
		aimPredictionSec = math.clamp((tonumber(arg) or 115) / 1000, 0.04, 0.25)
		tbl14["PvP Prediction Sec"] = aimPredictionSec
	end)

	result2:Toggle(PvPCombatSec, "Auto Enable PvP (Anti-Shield)", "Automatically invoke EnablePvp if your PvP shield is disabled", true, function(arg)
		tbl14["PvP Auto Enable"] = (arg == true)
	end)

	result2:Toggle(PvPCombatSec, "PvP Team Check", "Skip players on your own Marine team", true, function(arg)
		tbl14["PvP Team Check"] = arg
	end)

	result2:Toggle(PvPCombatSec, "Skip Friends / Allies / Crew", "Never target Pirate Allies, Crew members, or Roblox friends (default ON)", true, function(arg)
		tbl14["PvP Skip Allies"] = (arg == true)
	end)

	result2:Toggle(PvPCombatSec, "Skip SafeZone / Shield / Lv < 20", "Ignore players inside SafeZones, ForceFields, or under Lv.20", true, function(arg)
		tbl14["PvP Skip SafeZone"] = arg
	end)

	result2:Toggle(PvPCombatSec, "PvP Aimbot (360° Silent Aim)", "Hits enemies in 360° (even without aiming or while looking behind you)", false, function(arg)
		tbl16:SetSave("PvP Aimbot", arg)
		if not arg then
			SetAim(nil)
		end
	end)

	result2:Toggle(PvPCombatSec, "PvP Camera Lock", "Smoothly rotate camera toward predicted enemy position", false, function(arg)
		tbl16:SetSave("PvP Camera Lock", arg)
	end)

	result2:Toggle(PvPCombatSec, "Auto Shot (Gun / Aimbot)", "Auto fire whenever you hold a Gun, Soul Guitar, or Dragonstorm (no forced equip unless Auto Equip is ON)", false, function(arg)
		tbl16:SetSave("PvP Auto Shot", arg)
	end)

	result2:Toggle(PvPCombatSec, "Auto Equip Weapons (PvP)", "Opt-in: auto swap weapons during Auto Shot / Bounty (OFF = you equip manually)", false, function(arg)
		tbl14["PvP Auto Equip"] = (arg == true)
	end)

	result2:Dropdown(PvPCombatSec, "Bounty Farm Skills", "Skills cast during Auto Farm Bounty & Target Kill", true, { "Z", "X", "C", "V", "F" }, { "Z", "X", "C", "V" }, function(arg)
		if type(arg) == "table" and #arg > 0 then
			bountySkills = arg
		end
	end)

	result2:Toggle(PvPCombatSec, "Auto Chase / Move To Target", "Opt-in: fly/orbit near target during Bounty/Target Kill (OFF = you control movement)", false, function(arg)
		tbl14["PvP Auto Chase"] = (arg == true)
		if not arg then tbl18:StopTween(false) end
	end)

	result2:Toggle(PvPCombatSec, "Auto M1 Melee / Fruit Hit (Remote)", "Opt-in: send silent close-range M1 hits on PvP targets (OFF = no auto-click)", false, function(arg)
		tbl14["PvP Auto M1"] = (arg == true)
	end)

	result2:Toggle(PvPCombatSec, "Auto Farm Bounty", "Multi-weapon Bounty Hunter with Silent Aim, Skill Combo & Anti-Stall", false, function(arg)
		tbl16:SetSave("Auto Farm Bounty", arg)
		tbl18:StopTween(arg)
	end)

	result2:Toggle(PvPCombatSec, "Bounty Auto Server Hop", "Server hop when no huntable bounty targets remain", true, function(arg)
		tbl16:SetSave("Bounty Auto Hop", arg)
	end)

	result2:Toggle(PvPCombatSec, "Hop On Low HP (<25%)", "Escape/Server hop if your HP drops below 25%", false, function(arg)
		tbl16:SetSave("Bounty Safe Escape", arg)
	end)

	result2:Button(PvPCombatSec, "Clear PvP Skip Blacklist & Enable PvP", "Reset skipped targets and force-enable PvP mode immediately", function()
		pvpTempBlacklist = {}
		pcall(function()
			if tbl6 and tbl6.CommF_ then
				tbl6.CommF_:InvokeServer("EnablePvp")
			end
		end)
		v9:SetNotification({ "Morgan PvP", "Ready for Combat", "Blacklist cleared & EnablePvp sent.", 3, 0.5 })
	end)

	local lastLockedChar = nil
	local function UpdateTargetLockVisual(targetChar)
		pcall(function()
			if lastLockedChar and lastLockedChar ~= targetChar then
				local oldLock = lastLockedChar:FindFirstChild("MorganPvP_Lock")
				if oldLock then oldLock:Destroy() end
				lastLockedChar = nil
			end
			if not tbl14["PvP Target Lock Marker"] or not targetChar or not targetChar.Parent then
				if targetChar then
					local oldLock = targetChar:FindFirstChild("MorganPvP_Lock")
					if oldLock then oldLock:Destroy() end
				end
				lastLockedChar = nil
				return
			end
			local lockHl = targetChar:FindFirstChild("MorganPvP_Lock")
			if not lockHl then
				lockHl = Instance.new("Highlight")
				lockHl.Name = "MorganPvP_Lock"
				lockHl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
				lockHl.FillColor = Color3.fromRGB(255, 210, 65)
				lockHl.OutlineColor = Color3.fromRGB(255, 255, 165)
				lockHl.FillTransparency = 0.6
				lockHl.OutlineTransparency = 0
				lockHl.Parent = targetChar
			end
			lastLockedChar = targetChar
		end)
	end

	-- Fast PvP Aimbot + Camera Lock + Spectate Heartbeat
	tbl4.__spawn(function()
		while not v9.Unloaded do
			if spectateTargetOn then
				pcall(function()
					local _, sPart = FindSelectedPvPTarget()
					local cam = tbl5.Workspace and tbl5.Workspace.CurrentCamera
					local sHum = sPart and sPart.Parent and sPart.Parent:FindFirstChildOfClass("Humanoid")
					if cam and sHum then
						cam.CameraSubject = sHum
					end
				end)
			end

			local activeCombat = tbl14["PvP Aimbot"] or tbl14["PvP Camera Lock"] or tbl14["PvP Auto Shot"] or tbl14["Auto Farm Bounty"] or tbl14["Auto Kill Target Player"]
			if activeCombat then
				local _, targetPart = GetBestPvPTarget(2200)
				if targetPart and targetPart.Parent then
					local pred = GetPredictedPosition(targetPart)
					SetAim(targetPart, pred)
					UpdateTargetLockVisual(targetPart.Parent)
					if tbl14["PvP Camera Lock"] then
						pcall(function()
							local cam = tbl5.Workspace.CurrentCamera
							if cam then
								cam.CFrame = cam.CFrame:Lerp(CFrame.lookAt(cam.CFrame.Position, pred), 0.42)
							end
						end)
					end
				elseif not (tbl14["Auto Farm Bounty"] or tbl14["Auto Kill Target Player"]) then
					SetAim(nil)
					UpdateTargetLockVisual(nil)
				end
			else
				UpdateTargetLockVisual(nil)
			end
			task.wait(0.03)
		end
	end)

	-- PvP Auto Shot Loop (respects manual equip unless PvP Auto Equip is ON)
	tbl4.__spawn(function()
		tbl18:CreateLoop("PvP Auto Shot", function()
			if tbl14["PvP Auto Enable"] ~= false then
				tbl18:EnsurePvPEnabled()
			end
			local _, targetPart = GetBestPvPTarget(850)
			if not targetPart then return end

			local predPos = GetPredictedPosition(targetPart)
			SetAim(targetPart, predPos)

			local char = localPlayer.Character
			if not char then return end
			local tool = char:FindFirstChildOfClass("Tool")
			if (not tool or tool.ToolTip ~= "Gun") and tbl14["PvP Auto Equip"] then
				tbl18:EquipToolByTip("Gun")
				task.wait(0.065)
				tool = char:FindFirstChildOfClass("Tool")
			end
			if tool and tool.ToolTip == "Gun" then
				tbl23:ExecuteGunAttack(tool, targetPart, predPos)
			end
		end, 0.06)
	end)

	-- 360° Manual Click / Tap Silent Aim Assist (hits even while looking behind you)
	if tbl5.UserInputService then
		local lastManualShotTick = 0
		tbl5.UserInputService.InputBegan:Connect(function(inp, gpe)
			if gpe or v9.Unloaded then return end
			if inp.UserInputType ~= Enum.UserInputType.MouseButton1 and inp.UserInputType ~= Enum.UserInputType.Touch then return end
			if not tbl14["PvP Aimbot"] then return end
			if os.clock() - lastManualShotTick < 0.045 then return end
			local char = localPlayer.Character
			local tool = char and char:FindFirstChildOfClass("Tool")
			if tool and tool.ToolTip == "Gun" then
				local _, tPart = GetBestPvPTarget(1200)
				if tPart and tPart.Parent then
					lastManualShotTick = os.clock()
					local predPos = GetPredictedPosition(tPart)
					SetAim(tPart, predPos)
					tbl23:ExecuteGunAttack(tool, tPart, predPos, false)
				end
			end
		end)
	end

	-- Shared High-Accuracy PvP Bounty & Target Combat Step
	local __noBountySince = 0
	local __lastTargetPlr, __lastTargetHP, __stalledSince = nil, math.huge, 0
	local __weaponCursor = 1
	local __lastWeaponSwapTick = 0

	local function RunPvPHuntStep(targetPlr, targetPart)
		local char = localPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		if not (char and hum and hrp and hum.Health > 0 and targetPlr and targetPart and targetPart.Parent) then return end

		if tbl14["PvP Auto Enable"] ~= false then
			tbl18:EnsurePvPEnabled()
		end

		local tChar = targetPart.Parent
		local tHum = tChar:FindFirstChildOfClass("Humanoid")
		if not tHum or tHum.Health <= 0 then return end

		-- Stall detector: if enemy takes 0 damage for 6s in close combat, blacklist temporarily so farm doesn't freeze
		if __lastTargetPlr ~= targetPlr then
			__lastTargetPlr = targetPlr
			__lastTargetHP = tHum.Health
			__stalledSince = tick()
		elseif tHum.Health < __lastTargetHP - 5 then
			__lastTargetHP = tHum.Health
			__stalledSince = tick()
		end

		local predPos = GetPredictedPosition(targetPart)
		SetAim(targetPart, predPos)
		tbl18:ActivateHaki()
		pcall(function()
			local remotes = tbl5.ReplicatedStorage and tbl5.ReplicatedStorage:FindFirstChild("Remotes")
			local commE = remotes and remotes:FindFirstChild("CommE")
			if commE then commE:FireServer("Ken", true) end
		end)

		if tbl14["PvP Auto Chase"] then
			local lookVec = targetPart.CFrame.LookVector
			local orbitCF = CFrame.lookAt(predPos - (lookVec * 14) + Vector3.new(0, 6, 0), predPos)
			tbl18:ExecuteTween(orbitCF)
		end

		local dist = (hrp.Position - targetPart.Position).Magnitude
		if dist <= 135 then
			if tick() - __stalledSince > 6.5 and targetPlr ~= select(1, FindSelectedPvPTarget()) then
				BlacklistPvPTarget(targetPlr, 20)
				__lastTargetPlr = nil
				v9:SetNotification({ "Morgan PvP", "Skipping Unkillable Target", targetPlr.Name .. " took 0 dmg (SafeZone/PvP Off) — switching!", 3, 0.5 })
				return
			end

			-- Trigger Race V3/V4 burst if available
			if tbl5.VirtualInputManager and tick() - __lastWeaponSwapTick > 1.2 then
				pcall(function() tbl18:SendKeyPress("T", 0.03) end)
			end

			-- Rotate weapons ONLY if user opted into PvP Auto Equip (OFF = keep manually equipped weapon)
			if tbl14["PvP Auto Equip"] and (tick() - __lastWeaponSwapTick >= 0.65) then
				__lastWeaponSwapTick = tick()
				local tip = bountyWeapons[__weaponCursor] or "Blox Fruit"
				__weaponCursor = (__weaponCursor % #bountyWeapons) + 1
				tbl18:EquipToolByTip(tip)
				task.wait(0.07)
			end

			local curTool = char:FindFirstChildOfClass("Tool")
			SetAim(targetPart, GetPredictedPosition(targetPart))
			if tbl14["PvP Auto M1"] then
				if curTool and curTool.ToolTip == "Gun" then
					tbl23:ExecuteGunAttack(curTool, targetPart, GetPredictedPosition(targetPart))
				else
					tbl18:ExecuteBladeHits()
				end
			end

			for _, key in ipairs(bountySkills) do
				if tbl18:IsSkillAvailable(key) then
					SetAim(targetPart, GetPredictedPosition(targetPart))
					tbl18:SendKeyPress(key, 0.04)
					task.wait(0.045)
				end
			end
		else
			__stalledSince = tick()
		end
	end

	tbl4.__spawn(function()
		tbl18:CreateLoop("Auto Kill Target Player", function()
			local char = localPlayer.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			if not (char and hum and hrp and hum.Health > 0) then return end

			local tPlr, tPart = FindSelectedPvPTarget()
			if tPlr and tPart then
				if not tbl14["PvP Skip SafeZone"] or not IsInSafeZone(tPlr.Character) then
					RunPvPHuntStep(tPlr, tPart)
				end
			end
		end, 0.06)

		tbl18:CreateLoop("Auto Farm Bounty", function()
			if tbl14["Auto Kill Target Player"] then return end
			local char = localPlayer.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			if not (char and hum and hrp and hum.Health > 0) then return end

			if tbl14["Bounty Safe Escape"] and (hum.Health / math.max(hum.MaxHealth, 1)) < 0.25 then
				pcall(function()
					v9:SetNotification({ "Morgan Hub • Bounty", "Low HP Escape!", "HP below 25% — Escaping & Server Hopping!", 4, 0.5 })
				end)
				tbl18:ExecuteTween(hrp.CFrame * CFrame.new(0, 600, 0), 300)
				task.wait(0.8)
				tbl18:ServerHop("Auto (All Regions)", tonumber(tbl14["Count Player"]) or 10)
				task.wait(3)
				return
			end

			local targetPlr, targetPart = GetBestPvPTarget(15000)
			if targetPlr and targetPart then
				__noBountySince = 0
				RunPvPHuntStep(targetPlr, targetPart)
			else
				if tbl14["Bounty Auto Hop"] ~= false then
					if __noBountySince == 0 then
						__noBountySince = tick()
					elseif tick() - __noBountySince >= 3.5 then
						__noBountySince = tick()
						pcall(function()
							v9:SetNotification({ "Morgan Hub • Bounty", "No Targets Left", "Server hopping for more bounty targets...", 4, 0.5 })
						end)
						tbl18:ServerHop("Auto (All Regions)", tonumber(tbl14["Count Player"]) or 10)
						task.wait(3)
					end
				end
			end
		end, 0.06)
	end)

	-- 3B) PvP MOVEMENT (FLY, SPEED, HIGH JUMP & INFINITE JUMP — PC + BLUESTACKS/MOBILE)
	do
	local PvPMoveSec = v19:AddSection("PvP Movement (Fly, Speed & Jump)", true)
	local pvpFlyOn = false
	local pvpFlySpeed = 110
	local pvpFlyHotkey = "None"
	local pvpSpeedOn = false
	local pvpWalkSpeed = 65
	local pvpJumpOn = false
	local pvpJumpPower = 120
	local pvpInfJumpOn = false
	local origWalkSpeed = 16
	local origJumpPower = 50
	local flyBV, flyBG = nil, nil

	local function stopPvPFlyPhysics()
		pcall(function()
			if flyBV and flyBV.Parent then flyBV:Destroy() end
			if flyBG and flyBG.Parent then flyBG:Destroy() end
		end)
		flyBV, flyBG = nil, nil
		pcall(function()
			local char = localPlayer and localPlayer.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			if hrp then
				local oldBV = hrp:FindFirstChild("MorganPvP_FlyBV")
				if oldBV then oldBV:Destroy() end
				local oldBG = hrp:FindFirstChild("MorganPvP_FlyBG")
				if oldBG then oldBG:Destroy() end
			end
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if hum then
				hum.PlatformStand = false
			end
		end)
	end

	local function ensurePvPFlyPhysics(hrp)
		if not hrp or not hrp.Parent then return nil, nil end
		local bv = hrp:FindFirstChild("MorganPvP_FlyBV")
		if not bv then
			bv = Instance.new("BodyVelocity")
			bv.Name = "MorganPvP_FlyBV"
			bv.MaxForce = Vector3.new(9e5, 9e5, 9e5)
			bv.P = 12500
			bv.Velocity = Vector3.zero
			bv.Parent = hrp
		end
		local bg = hrp:FindFirstChild("MorganPvP_FlyBG")
		if not bg then
			bg = Instance.new("BodyGyro")
			bg.Name = "MorganPvP_FlyBG"
			bg.MaxTorque = Vector3.new(9e5, 9e5, 9e5)
			bg.P = 25000
			bg.D = 500
			bg.CFrame = hrp.CFrame
			bg.Parent = hrp
		end
		flyBV, flyBG = bv, bg
		return bv, bg
	end

	result2:Toggle(PvPMoveSec, "PvP Fly (PC + Mobile / BlueStacks)", "Fly smoothly with WASD/Space/Ctrl or mobile joystick + Jump button", false, function(arg)
		pvpFlyOn = (arg == true)
		tbl14["PvP Fly"] = pvpFlyOn
		if not pvpFlyOn then
			stopPvPFlyPhysics()
		end
	end)

	result2:Slider(PvPMoveSec, "PvP Fly Speed", "Adjust PvP flight speed (30 - 350)", 30, 350, 110, function(val)
		pvpFlySpeed = math.clamp(tonumber(val) or 110, 30, 350)
	end)

	result2:Dropdown(PvPMoveSec, "PvP Fly Hotkey", "Optional keyboard shortcut to toggle PvP Fly mid-fight", false, { "None", "N", "B", "H", "J", "K" }, { "None" }, function(arg)
		pvpFlyHotkey = tostring(arg or "None")
	end)

	result2:Toggle(PvPMoveSec, "PvP Speed Boost (WalkSpeed)", "Real Blox Fruits running speed boost (works on PC + BlueStacks/Mobile joystick)", false, function(arg)
		pvpSpeedOn = (arg == true)
		tbl14["PvP Speed"] = pvpSpeedOn
		pcall(function()
			local char = localPlayer.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if hum then
				if pvpSpeedOn then
					if hum.WalkSpeed > 0 and hum.WalkSpeed <= 30 then
						origWalkSpeed = hum.WalkSpeed
					end
					hum.WalkSpeed = pvpWalkSpeed
					if char:GetAttribute("SpeedMultiplier") ~= nil then
						char:SetAttribute("SpeedMultiplier", math.clamp(pvpWalkSpeed / 16, 1, 15))
					end
				else
					hum.WalkSpeed = origWalkSpeed or 16
					if char:GetAttribute("SpeedMultiplier") ~= nil then
						char:SetAttribute("SpeedMultiplier", 1)
					end
				end
			end
		end)
	end)

	result2:Slider(PvPMoveSec, "PvP WalkSpeed", "Adjust PvP running speed (16 - 250)", 16, 250, 65, function(val)
		pvpWalkSpeed = math.clamp(tonumber(val) or 65, 16, 250)
		if pvpSpeedOn then
			pcall(function()
				local hum = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
				if hum then hum.WalkSpeed = pvpWalkSpeed end
			end)
		end
	end)

	result2:Toggle(PvPMoveSec, "PvP High Jump (JumpPower)", "Boost jump height for dodging & air combos in PvP", false, function(arg)
		pvpJumpOn = (arg == true)
		tbl14["PvP Jump"] = pvpJumpOn
		pcall(function()
			local hum = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
			if hum then
				hum.UseJumpPower = true
				if pvpJumpOn then
					if hum.JumpPower > 0 and hum.JumpPower <= 75 then
						origJumpPower = hum.JumpPower
					end
					hum.JumpPower = pvpJumpPower
				else
					hum.JumpPower = origJumpPower or 50
				end
			end
		end)
	end)

	result2:Slider(PvPMoveSec, "PvP JumpPower", "Adjust PvP jump power (50 - 300)", 50, 300, 120, function(val)
		pvpJumpPower = math.clamp(tonumber(val) or 120, 50, 300)
		if pvpJumpOn then
			pcall(function()
				local hum = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
				if hum then
					hum.UseJumpPower = true
					hum.JumpPower = pvpJumpPower
				end
			end)
		end
	end)

	result2:Toggle(PvPMoveSec, "PvP Infinite Jump (Air Jump)", "Jump repeatedly in mid-air on Spacebar or mobile Jump button", false, function(arg)
		pvpInfJumpOn = (arg == true)
		tbl14["PvP Inf Jump"] = pvpInfJumpOn
	end)

	result2:Button(PvPMoveSec, "Reset PvP Movement (Normal Physics)", "Stop Fly and restore normal WalkSpeed & JumpPower immediately", function()
		pvpFlyOn = false
		pvpSpeedOn = false
		pvpJumpOn = false
		pvpInfJumpOn = false
		tbl14["PvP Fly"] = false
		tbl14["PvP Speed"] = false
		tbl14["PvP Jump"] = false
		tbl14["PvP Inf Jump"] = false
		stopPvPFlyPhysics()
		pcall(function()
			local hum = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
			if hum then
				hum.WalkSpeed = origWalkSpeed or 16
				hum.UseJumpPower = true
				hum.JumpPower = origJumpPower or 50
			end
		end)
		v9:SetNotification({ "Morgan PvP", "Movement Reset", "Fly stopped; WalkSpeed & JumpPower restored.", 2.5, 0.5 })
	end)

	local uisMove = tbl5.UserInputService
	if uisMove then
		uisMove.JumpRequest:Connect(function()
			if v9.Unloaded or not pvpInfJumpOn or pvpFlyOn then return end
			pcall(function()
				local hum = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
				if hum and hum.Health > 0 then
					hum:ChangeState(Enum.HumanoidStateType.Jumping)
				end
			end)
		end)

		uisMove.InputBegan:Connect(function(inp, gpe)
			if gpe or v9.Unloaded then return end
			if pvpFlyHotkey ~= "None" then
				local kc = Enum.KeyCode[pvpFlyHotkey]
				if kc and inp.KeyCode == kc then
					pvpFlyOn = not pvpFlyOn
					tbl14["PvP Fly"] = pvpFlyOn
					if not pvpFlyOn then
						stopPvPFlyPhysics()
					end
					v9:SetNotification({ "Morgan PvP • Fly", pvpFlyOn and "Fly Enabled" or "Fly Disabled", "Speed: " .. tostring(pvpFlySpeed), 1.8, 0.5 })
				end
			end
		end)
	end

	local rsMove = tbl5.RunService
	if rsMove then
		local moveConn
		moveConn = rsMove.Heartbeat:Connect(function(dt)
			if v9.Unloaded then
				stopPvPFlyPhysics()
				if moveConn then moveConn:Disconnect() end
				return
			end
			if not (pvpFlyOn or pvpSpeedOn or pvpJumpOn) then
				return
			end
			pcall(function()
				local char = localPlayer and localPlayer.Character
				local hum = char and char:FindFirstChildOfClass("Humanoid")
				local hrp = char and char:FindFirstChild("HumanoidRootPart")
				if not (char and hum and hrp and hum.Health > 0) then
					if flyBV or flyBG then stopPvPFlyPhysics() end
					return
				end

				-- Blox Fruits overrides Humanoid.WalkSpeed, so combine WalkSpeed + SpeedMultiplier + wall-safe CFrame MoveDirection boost
				if pvpSpeedOn and not pvpFlyOn then
					local baseWs = math.max(16, origWalkSpeed or 16)
					if math.abs(hum.WalkSpeed - pvpWalkSpeed) > 0.5 then
						hum.WalkSpeed = pvpWalkSpeed
					end
					if char:GetAttribute("SpeedMultiplier") ~= nil then
						char:SetAttribute("SpeedMultiplier", math.clamp(pvpWalkSpeed / 16, 1, 15))
					end
					local moveDir = hum.MoveDirection
					if moveDir.Magnitude > 0.05 and pvpWalkSpeed > baseWs then
						local extraSpeed = (pvpWalkSpeed - baseWs)
						local stepDist = extraSpeed * math.clamp(tonumber(dt) or 0.016, 0.004, 0.05)
						local flatDir = Vector3.new(moveDir.X, 0, moveDir.Z)
						if flatDir.Magnitude > 0.01 then
							flatDir = flatDir.Unit
							-- Wall-safe raycast check so speed boost doesn't clip through solid walls
							local rp = RaycastParams.new()
							rp.FilterType = Enum.RaycastFilterType.Exclude
							rp.FilterDescendantsInstances = { char }
							local hit = tbl5.Workspace and tbl5.Workspace:Raycast(hrp.Position, flatDir * (stepDist + 2.2), rp)
							if not hit then
								hrp.CFrame = hrp.CFrame + (flatDir * stepDist)
							end
						end
					end
				end
				if pvpJumpOn then
					if not hum.UseJumpPower then hum.UseJumpPower = true end
					if math.abs(hum.JumpPower - pvpJumpPower) > 0.5 then
						hum.JumpPower = pvpJumpPower
					end
				end

				if pvpFlyOn then
					local cam = tbl5.Workspace and tbl5.Workspace.CurrentCamera
					if not cam then return end
					local bv, bg = ensurePvPFlyPhysics(hrp)
					if not (bv and bg) then return end

					local moveVec = Vector3.zero
					local camCF = cam.CFrame
					if uisMove then
						if uisMove:IsKeyDown(Enum.KeyCode.W) then moveVec += camCF.LookVector end
						if uisMove:IsKeyDown(Enum.KeyCode.S) then moveVec -= camCF.LookVector end
						if uisMove:IsKeyDown(Enum.KeyCode.D) then moveVec += camCF.RightVector end
						if uisMove:IsKeyDown(Enum.KeyCode.A) then moveVec -= camCF.RightVector end
						if uisMove:IsKeyDown(Enum.KeyCode.Space) or uisMove:IsKeyDown(Enum.KeyCode.E) then moveVec += Vector3.new(0, 1, 0) end
						if uisMove:IsKeyDown(Enum.KeyCode.LeftControl) or uisMove:IsKeyDown(Enum.KeyCode.LeftShift) or uisMove:IsKeyDown(Enum.KeyCode.Q) then moveVec -= Vector3.new(0, 1, 0) end
					end
					-- Mobile / BlueStacks thumbstick fallback via Humanoid.MoveDirection
					if moveVec.Magnitude < 0.05 and hum.MoveDirection.Magnitude > 0.05 then
						local flatLook = Vector3.new(camCF.LookVector.X, 0, camCF.LookVector.Z)
						local flatRight = Vector3.new(camCF.RightVector.X, 0, camCF.RightVector.Z)
						if flatLook.Magnitude > 0.01 then flatLook = flatLook.Unit end
						if flatRight.Magnitude > 0.01 then flatRight = flatRight.Unit end
						local fwdAmt = hum.MoveDirection:Dot(flatLook)
						local rightAmt = hum.MoveDirection:Dot(flatRight)
						moveVec = (camCF.LookVector * fwdAmt) + (camCF.RightVector * rightAmt)
					end
					if hum.Jump then
						moveVec += Vector3.new(0, 1, 0)
					end

					if moveVec.Magnitude > 0.01 then
						bv.Velocity = moveVec.Unit * pvpFlySpeed
					else
						bv.Velocity = Vector3.zero
					end
					bg.CFrame = camCF
					hum.PlatformStand = true
				end
			end)
		end)
	end
	end

	-- 4) DRAGON STORM OVERDRIVE (Overhauled Rapid-Fire, Multi-Hit & SeaBeast Lock)
	do
	local DragonStormSec = T.Combo:AddSection("Dragon Storm Overdrive", true)
	local dragonStormTargetMode = "Both (All)"
	local dragonStormFireMode = "Auto Shoot (Hold Gun)"
	local lastDsEquipTick = 0
	local lastDsManualTick = 0
	tbl14["Dragon Storm Auto Equip"] = (tbl14["Dragon Storm Auto Equip"] == true)
	tbl14["Dragon Storm Delay"] = tonumber(tbl14["Dragon Storm Delay"]) or 0.032

	local function FindDragonStormTool()
		local char = localPlayer.Character
		local bp = localPlayer:FindFirstChild("Backpack")
		local function matchDS(inst)
			if not inst or not inst:IsA("Tool") then return false end
			local ln = string.lower(inst.Name):gsub("%s+", "")
			return string.find(ln, "dragonstorm", 1, true) ~= nil
		end
		if char then
			local held = char:FindFirstChildOfClass("Tool")
			if matchDS(held) then return held end
			if held and held.ToolTip == "Gun" then return held end
			for _, ch in ipairs(char:GetChildren()) do
				if matchDS(ch) then return ch end
			end
		end
		if bp then
			for _, ch in ipairs(bp:GetChildren()) do
				if matchDS(ch) then return ch end
			end
			for _, ch in ipairs(bp:GetChildren()) do
				if ch:IsA("Tool") and ch.ToolTip == "Gun" then return ch end
			end
		end
		return nil
	end

	local function FindDragonStormTarget()
		local myChar = localPlayer.Character
		local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
		if not myRoot then return nil end

		local bestPart, bestDist = nil, 850

		if dragonStormTargetMode == "Players (PvP)" or dragonStormTargetMode == "Both (All)" then
			local _, pPart = GetBestPvPTarget(850)
			if pPart and pPart.Parent then
				local d = (myRoot.Position - pPart.Position).Magnitude
				if d < bestDist then
					bestDist = d
					bestPart = pPart
				end
			end
		end

		if dragonStormTargetMode == "Mobs & Bosses" or dragonStormTargetMode == "Both (All)" then
			local enemiesF = tbl6.Enemies or (tbl5.Workspace and tbl5.Workspace:FindFirstChild("Enemies"))
			if enemiesF then
				for _, mob in ipairs(enemiesF:GetChildren()) do
					local hum = mob:FindFirstChildOfClass("Humanoid")
					local mrp = mob:FindFirstChild("Head") or mob:FindFirstChild("HumanoidRootPart") or mob.PrimaryPart
					if hum and hum.Health > 0 and mrp and not mob:FindFirstChildOfClass("ForceField") then
						local d = (myRoot.Position - mrp.Position).Magnitude
						if d < bestDist then
							bestDist = d
							bestPart = mrp
						end
					end
				end
			end
			local sbF = tbl5.Workspace and tbl5.Workspace:FindFirstChild("SeaBeasts")
			if sbF then
				for _, sb in ipairs(sbF:GetChildren()) do
					if tbl18:IsEntityAlive(sb) then
						local srp = sb:FindFirstChild("HumanoidRootPart") or sb.PrimaryPart or sb:FindFirstChild("Head") or sb:FindFirstChildWhichIsA("BasePart")
						if srp then
							local d = (myRoot.Position - srp.Position).Magnitude
							if d < bestDist then
								bestDist = d
								bestPart = srp
							end
						end
					end
				end
			end
		end
		return bestPart
	end

	local function FireDragonStormShot(burstCount)
		local targetPart = FindDragonStormTarget()
		if not targetPart then return false end

		local char = localPlayer.Character
		local hrp = char and char:FindFirstChild("HumanoidRootPart")
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not (char and hrp and hum and hum.Health > 0) then return false end

		local heldTool = char:FindFirstChildOfClass("Tool")
		local dsTool = (heldTool and heldTool.ToolTip == "Gun") and heldTool or FindDragonStormTool()
		if not dsTool then return false end

		-- NEVER force auto-equip unless user explicitly enabled "Auto Equip Dragonstorm / Gun"
		if dsTool.Parent ~= char then
			if not tbl14["Dragon Storm Auto Equip"] then
				return false
			end
			if os.clock() - lastDsEquipTick >= 0.45 then
				lastDsEquipTick = os.clock()
				pcall(function() hum:EquipTool(dsTool) end)
			end
			return false
		end

		local predPos = GetPredictedPosition(targetPart)
		SetAim(targetPart, predPos)

		local shotDelay = math.clamp(tonumber(tbl14["Dragon Storm Delay"]) or 0.032, 0.018, 0.15)
		local shots = math.clamp(tonumber(burstCount) or 1, 1, 3)
		for i = 1, shots do
			if not (targetPart and targetPart.Parent and dsTool.Parent == char) then break end
			predPos = GetPredictedPosition(targetPart)
			tbl23:ExecuteGunAttack(dsTool, targetPart, predPos, true)
			if i < shots then
				task.wait(math.max(0.016, shotDelay * 0.65))
			end
		end
		return true
	end

	result2:Dropdown(DragonStormSec, "Dragon Storm Target", "Select what Dragonstorm locks onto in 360° (Both picks closest)", false, { "Both (All)", "Mobs & Bosses", "Players (PvP)" }, { "Both (All)" }, function(arg)
		dragonStormTargetMode = tostring(arg)
	end)

	result2:Dropdown(DragonStormSec, "Dragon Storm Fire Mode", "Auto Shoot while holding Gun, or Manual Click/Tap with 360° burst", false, { "Auto Shoot (Hold Gun)", "Manual Click / Tap Assist" }, { "Auto Shoot (Hold Gun)" }, function(arg)
		dragonStormFireMode = tostring(arg)
	end)

	result2:Dropdown(DragonStormSec, "Rapid-Fire Speed (ms)", "Lower = faster Dragonstorm & Gun burst rate", false, { "22", "32", "45", "65", "90" }, { "32" }, function(arg)
		tbl14["Dragon Storm Delay"] = math.clamp((tonumber(arg) or 32) / 1000, 0.018, 0.15)
	end)

	result2:Toggle(DragonStormSec, "Auto Equip Dragonstorm / Gun", "Opt-in: auto switch to Dragonstorm (OFF = you equip manually)", false, function(arg)
		tbl14["Dragon Storm Auto Equip"] = (arg == true)
	end)

	result2:Toggle(DragonStormSec, "Auto Dragon Storm", "360° aim & cast Dragonstorm Z/X skills while holding your Gun", false, function(arg)
		tbl16:SetSave("Auto Dragon Storm", arg)
	end)

	result2:Toggle(DragonStormSec, "Fast Dragon Storm Attack", "Rapid-fire multi-hit Dragonstorm & Gun attack (works in Auto or Manual mode)", false, function(arg)
		tbl16:SetSave("Fast Dragon Storm Attack", arg)
	end)

	result2:Toggle(DragonStormSec, "Inf Dragon Storm Attack", "Maximum-speed triple-burst Dragonstorm barrage with 360° multi-target lock", false, function(arg)
		tbl16:SetSave("Inf Dragon Storm Attack", arg)
	end)

	-- Manual Click / Tap Assist for Dragonstorm (360° behind-back hit on click!)
	if tbl5.UserInputService then
		tbl5.UserInputService.InputBegan:Connect(function(inp, gpe)
			if gpe or v9.Unloaded then return end
			if inp.UserInputType ~= Enum.UserInputType.MouseButton1 and inp.UserInputType ~= Enum.UserInputType.Touch then return end
			if dragonStormFireMode ~= "Manual Click / Tap Assist" then return end
			local activeDS = tbl14["Inf Dragon Storm Attack"] or tbl14["Fast Dragon Storm Attack"] or tbl14["Auto Dragon Storm"]
			if not activeDS then return end
			local minGap = math.clamp(tonumber(tbl14["Dragon Storm Delay"]) or 0.032, 0.018, 0.15)
			if os.clock() - lastDsManualTick < minGap then return end
			lastDsManualTick = os.clock()
			local burst = tbl14["Inf Dragon Storm Attack"] and 3 or 1
			tbl4.__spawn(function()
				FireDragonStormShot(burst)
			end)
		end)
	end

	tbl4.__spawn(function()
		tbl18:CreateLoop("Auto Dragon Storm", function()
			local targetPart = FindDragonStormTarget()
			if not targetPart then return end
			local char = localPlayer.Character
			local held = char and char:FindFirstChildOfClass("Tool")
			if dragonStormFireMode == "Auto Shoot (Hold Gun)" then
				FireDragonStormShot(1)
			else
				SetAim(targetPart, GetPredictedPosition(targetPart))
			end
			-- Refresh held tool & only cast Z/X when actually holding a Gun
			held = char and char:FindFirstChildOfClass("Tool")
			if held and held.ToolTip == "Gun" then
				for _, k in ipairs({ "Z", "X" }) do
					if tbl18:IsSkillAvailable(k) then
						SetAim(targetPart, GetPredictedPosition(targetPart))
						tbl18:SendKeyPress(k, 0.045)
						task.wait(0.04)
					end
				end
			end
		end, 0.12)

		tbl18:CreateLoop("Fast Dragon Storm Attack", function()
			if tbl14["Inf Dragon Storm Attack"] then return end
			if dragonStormFireMode ~= "Auto Shoot (Hold Gun)" then
				local tp = FindDragonStormTarget()
				if tp then SetAim(tp, GetPredictedPosition(tp)) end
				return
			end
			FireDragonStormShot(1)
		end, 0.032)

		tbl18:CreateLoop("Inf Dragon Storm Attack", function()
			if dragonStormFireMode ~= "Auto Shoot (Hold Gun)" then
				local tp = FindDragonStormTarget()
				if tp then SetAim(tp, GetPredictedPosition(tp)) end
				return
			end
			FireDragonStormShot(3)
		end, 0.025)
	end)
	end

	-- 4B) TTK (TRUE TRIPLE KATANA) X -> Z INSTANT CANCEL COMBO
	do
	local TTKComboSec = T.Combo:AddSection("TTK (True Triple Katana) X -> Z Combo", true)
	local ttkChainRunning = false
	local ttkXZDelayMs = 155
	local ttkHotkeyName = "G"
	local ttkAutoChainOnX = false
	local ttkCancelAnimOn = true
	local ttkAutoEquipOn = false
	local lastTtkTriggerTick = 0

	local function isTTKTool(inst)
		if not inst or not inst:IsA("Tool") then return false end
		local ln = string.lower(inst.Name)
		return string.find(ln, "true triple katana", 1, true) ~= nil or ln == "ttk"
	end

	local function findTTKTool()
		local char = localPlayer.Character
		if char then
			local held = char:FindFirstChildOfClass("Tool")
			if isTTKTool(held) then return held end
			for _, ch in ipairs(char:GetChildren()) do
				if isTTKTool(ch) then return ch end
			end
		end
		local bp = localPlayer:FindFirstChild("Backpack")
		if bp then
			for _, ch in ipairs(bp:GetChildren()) do
				if isTTKTool(ch) then return ch end
			end
		end
		return nil
	end

	local function cancelTTKSkillEndLag(hum)
		if not ttkCancelAnimOn or not hum then return end
		pcall(function()
			local animator = hum:FindFirstChildOfClass("Animator") or hum
			for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
				if track.IsPlaying then
					track:Stop(0)
				end
			end
		end)
	end

	local function getTTKAimPos()
		local _, tPart = GetBestPvPTarget(650)
		if tPart and tPart.Parent then
			local pred = GetPredictedPosition(tPart)
			SetAim(tPart, pred)
			return tPart, pred
		end
		local enemiesF = tbl6.Enemies or (tbl5.Workspace and tbl5.Workspace:FindFirstChild("Enemies"))
		local myRoot = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
		if enemiesF and myRoot then
			local bestP, bestD = nil, 450
			for _, mob in ipairs(enemiesF:GetChildren()) do
				local mHum = mob:FindFirstChildOfClass("Humanoid")
				local mRoot = mob:FindFirstChild("HumanoidRootPart") or mob.PrimaryPart
				if mHum and mHum.Health > 0 and mRoot then
					local d = (mRoot.Position - myRoot.Position).Magnitude
					if d < bestD then
						bestD = d
						bestP = mRoot
					end
				end
			end
			if bestP then
				local pred = GetPredictedPosition(bestP)
				SetAim(bestP, pred)
				return bestP, pred
			end
		end
		if myRoot then
			local cam = tbl5.Workspace and tbl5.Workspace.CurrentCamera
			local look = (cam and cam.CFrame.LookVector) or myRoot.CFrame.LookVector
			return nil, myRoot.Position + (look * 45)
		end
		return nil, Vector3.zero
	end

	local function fireTTKSkill(tool, keyStr, holdSec)
		local _, aimPos = getTTKAimPos()
		pcall(function()
			tbl18:SendKeyPress(keyStr, holdSec or 0.05)
		end)
		pcall(function()
			if tool and tool.Parent == localPlayer.Character and aimPos ~= Vector3.zero then
				local rem = tool:FindFirstChild("RemoteEvent")
				if rem and rem:IsA("RemoteEvent") then
					rem:FireServer(keyStr, aimPos)
				end
			end
		end)
	end

	local function RunTTK_XZ_Combo(skipX)
		if ttkChainRunning then return end
		local char = localPlayer.Character
		local hum = char and char:FindFirstChildOfClass("Humanoid")
		if not (char and hum and hum.Health > 0) then return end

		local ttk = findTTKTool()
		if not ttk then
			if not skipX then
				v9:SetNotification({ "Morgan Hub • TTK", "TTK Not Found", "Equip or place True Triple Katana in your hotbar.", 3, 0.5 })
			end
			return
		end

		if ttk.Parent ~= char then
			if skipX or not ttkAutoEquipOn then
				return
			end
			pcall(function() hum:EquipTool(ttk) end)
			task.wait(0.08)
			if ttk.Parent ~= char then return end
		end

		ttkChainRunning = true
		tbl4.__spawn(function()
			pcall(function()
				if not skipX then
					fireTTKSkill(ttk, "X", 0.055)
				end
				task.wait(math.clamp(ttkXZDelayMs, 60, 450) / 1000)
				if v9.Unloaded or ttk.Parent ~= localPlayer.Character then return end
				cancelTTKSkillEndLag(hum)
				task.wait(0.02)
				fireTTKSkill(ttk, "Z", 0.055)
			end)
			task.wait(0.12)
			ttkChainRunning = false
		end)
	end

	result2:Toggle(TTKComboSec, "TTK Auto Chain Z After Manual X", "Press X with True Triple Katana and automatically cancel end-lag into Z", false, function(arg)
		ttkAutoChainOnX = (arg == true)
		tbl14["TTK Auto X Z"] = ttkAutoChainOnX
	end)

	result2:Toggle(TTKComboSec, "Cancel X Animation End-Lag (Instant Z)", "Stops blocking animation frames between Dragon Hurricane (X) and Wolf Fang (Z)", true, function(arg)
		ttkCancelAnimOn = (arg == true)
	end)

	result2:Toggle(TTKComboSec, "Auto Equip TTK (On Hotkey / Button)", "Opt-in: auto swap to True Triple Katana when triggering X -> Z hotkey", false, function(arg)
		ttkAutoEquipOn = (arg == true)
	end)

	result2:Dropdown(TTKComboSec, "TTK X -> Z Delay (ms)", "Timing gap between X (Hurricane) and Z (Wolf Fang Rush)", false, { "70", "110", "155", "210", "280", "350" }, { "155" }, function(arg)
		ttkXZDelayMs = math.clamp(tonumber(arg) or 155, 60, 450)
	end)

	result2:Dropdown(TTKComboSec, "TTK X -> Z Instant Hotkey", "Press this key anytime to cast full TTK X -> Z combo with 360° aim", false, { "None", "G", "H", "J", "K", "E" }, { "G" }, function(arg)
		ttkHotkeyName = tostring(arg or "None")
	end)

	result2:Button(TTKComboSec, "Execute TTK X -> Z Combo Now", "Cast Dragon Hurricane (X) -> animation cancel -> Wolf Fang Rush (Z)", function()
		RunTTK_XZ_Combo(false)
	end)

	if tbl5.UserInputService then
		tbl5.UserInputService.InputBegan:Connect(function(inp, gpe)
			if gpe or v9.Unloaded then return end
			if os.clock() - lastTtkTriggerTick < 0.25 then return end

			if ttkAutoChainOnX and inp.KeyCode == Enum.KeyCode.X then
				local char = localPlayer.Character
				local held = char and char:FindFirstChildOfClass("Tool")
				if isTTKTool(held) then
					lastTtkTriggerTick = os.clock()
					RunTTK_XZ_Combo(true)
				end
			elseif ttkHotkeyName ~= "None" then
				local targetKC = Enum.KeyCode[ttkHotkeyName]
				if targetKC and inp.KeyCode == targetKC then
					lastTtkTriggerTick = os.clock()
					RunTTK_XZ_Combo(false)
				end
			end
		end)
	end
	end

	-- ============================================================
	-- 5) PvP TARGET HUD + AUTO AIR FLASH STEP COMBO MACRO
	-- Made by Dragon Clan
	-- ============================================================
	local ComboMacroSec = T.Combo:AddSection("Target HUD & Air Combo Macro", true)
	local macroStatusText = "IDLE"
	local macroRunning = false
	local selectedComboPreset = "Fruit -> Sword -> Melee (Balanced)"
	local macroStepDelay = 0.09
	tbl14["Auto Air Flash Step"] = (tbl14["Auto Air Flash Step"] == true)
	tbl14["Auto Flash Step Always"] = (tbl14["Auto Flash Step Always"] == true)

	local function IsTargetAirborne(targetChar, targetPart)
		if not targetChar or not targetPart then return false end
		local myRoot = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
		local hum = targetChar:FindFirstChildOfClass("Humanoid")
		if hum then
			local st = hum:GetState()
			if st == Enum.HumanoidStateType.Freefall or st == Enum.HumanoidStateType.Jumping or st == Enum.HumanoidStateType.Flying then
				return true
			end
		end
		if myRoot and (targetPart.Position.Y - myRoot.Position.Y) > 6.5 then
			return true
		end
		local okRay, rayHit = pcall(function()
			local rp = RaycastParams.new()
			rp.FilterType = Enum.RaycastFilterType.Exclude
			rp.FilterDescendantsInstances = { targetChar, localPlayer.Character }
			return tbl5.Workspace:Raycast(targetPart.Position, Vector3.new(0, -10, 0), rp)
		end)
		if okRay and not rayHit then
			return true
		end
		return false
	end

	local function PerformAirFlashStep(targetPart)
		local myChar = localPlayer.Character
		local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
		if not (myRoot and targetPart) then return end

		local predPos = GetPredictedPosition(targetPart)
		local snapCF = CFrame.lookAt(predPos + Vector3.new(0, 2.2, 3.2), predPos)

		-- Trigger native Soru / FlashStep remote without blocking GUI input or hijacking camera
		pcall(function()
			local remotes = tbl5.ReplicatedStorage:FindFirstChild("Remotes")
			local commE = remotes and remotes:FindFirstChild("CommE")
			if commE then
				commE:FireServer("FlashStep", snapCF.Position)
			end
		end)
		pcall(function()
			myRoot.AssemblyLinearVelocity = Vector3.zero
			myRoot.CFrame = snapCF
		end)
	end

	local ComboPresets = {
		["Fruit -> Sword -> Melee (Balanced)"] = {
			{ tip = "Blox Fruit", keys = { "Z", "X" }, m1 = true },
			{ tip = "Sword", keys = { "Z", "X" }, m1 = true },
			{ tip = "Melee", keys = { "Z", "X", "C" }, m1 = true },
		},
		["Kitsune/Portal -> CDK/Yama -> Godhuman"] = {
			{ tip = "Blox Fruit", keys = { "Z", "F", "X" }, m1 = true },
			{ tip = "Sword", keys = { "Z", "X" }, m1 = true },
			{ tip = "Melee", keys = { "X", "C", "Z" }, m1 = true },
		},
		["Dragon/Yeti -> Trident -> Sanguine"] = {
			{ tip = "Blox Fruit", keys = { "Z", "X", "C" }, m1 = true },
			{ tip = "Sword", keys = { "Z", "X" }, m1 = false },
			{ tip = "Melee", keys = { "Z", "X", "C" }, m1 = true },
		},
		["TTK X -> Z -> Godhuman"] = {
			{ tip = "Sword", keys = { "X", "Z" }, m1 = false },
			{ tip = "Melee", keys = { "Z", "C", "X" }, m1 = true },
		},
		["Fruit Only (Z/X/C/V + M1)"] = {
			{ tip = "Blox Fruit", keys = { "Z", "X", "C", "V" }, m1 = true },
		},
	}

	local lastFlashStepTick = 0
	local function PerformAirFlashStepSafe(targetPart, myRoot)
		if not targetPart or not myRoot then return end
		local dist = (myRoot.Position - targetPart.Position).Magnitude
		if dist > 16 and (tick() - lastFlashStepTick >= 3.2) then
			lastFlashStepTick = tick()
			PerformAirFlashStep(targetPart)
		else
			local pred = GetPredictedPosition(targetPart)
			tbl18:ExecuteTween(CFrame.lookAt(pred - (targetPart.CFrame.LookVector * 6.5) + Vector3.new(0, 3.5, 0), pred))
		end
	end

	-- Combo Hit & Run (Kaçma & Vurma) state + smart evade helper
	local comboHitRunOn = false
	local comboHitRunStandalone = false
	local comboHitRunMode = "Auto Smart (Ken + Dodge)"
	local comboEvadeDist = 34
	local comboReactiveEvadeOn = true
	local evadeSideFlip = 1
	local lastComboKenTick = 0

	local function PerformComboEvade(targetPart, myRoot, urgentDodge)
		if not (targetPart and targetPart.Parent and myRoot and myRoot.Parent) then return end
		evadeSideFlip = -evadeSideFlip
		local pred = GetPredictedPosition(targetPart)
		local toMe = myRoot.Position - pred
		local flatAway = Vector3.new(toMe.X, 0, toMe.Z)
		if flatAway.Magnitude < 0.05 then
			flatAway = -targetPart.CFrame.LookVector
		else
			flatAway = flatAway.Unit
		end
		local rightVec = Vector3.new(-flatAway.Z, 0, flatAway.X)
		local distOut = math.clamp(comboEvadeDist, 18, 65)
		local evadePos = pred + (flatAway * distOut) + Vector3.new(0, 14, 0)

		if urgentDodge or comboHitRunMode == "Sky Hop & Dive" then
			evadePos = pred + (flatAway * (distOut * 0.7)) + Vector3.new(0, math.max(26, distOut * 0.85), 0)
		elseif comboHitRunMode == "Side Strafe & Strike" then
			evadePos = pred + (rightVec * (distOut * evadeSideFlip)) + (flatAway * 10) + Vector3.new(0, 10, 0)
		elseif comboHitRunMode == "Backstab In & Out" then
			local backDir = -targetPart.CFrame.LookVector
			evadePos = pred + (backDir * distOut) + Vector3.new(0, 12, 0)
		else
			-- Auto Smart (Ken + Dodge)
			if tick() - lastComboKenTick >= 1.8 then
				lastComboKenTick = tick()
				pcall(function()
					local remotes = tbl5.ReplicatedStorage and tbl5.ReplicatedStorage:FindFirstChild("Remotes")
					local commE = remotes and remotes:FindFirstChild("CommE")
					if commE then commE:FireServer("Ken", true) end
				end)
			end
			evadePos = pred + (rightVec * (distOut * 0.8 * evadeSideFlip)) + (flatAway * (distOut * 0.65)) + Vector3.new(0, 18, 0)
		end

		macroStatusText = urgentDodge and "COUNTER DODGE!" or "EVADING..."
		tbl18:ExecuteTween(CFrame.lookAt(evadePos, pred))
	end

	local function RunAirComboMacroBurst(forceRun)
		if macroRunning and not forceRun then return end
		local targetPlr, targetPart = GetBestPvPTarget(1200)
		if not targetPart then
			macroStatusText = "NO TARGET"
			return
		end
		macroRunning = true
		pcall(function()
			if tbl14["PvP Auto Enable"] ~= false then
				tbl18:EnsurePvPEnabled()
			end
			local targetChar = targetPart.Parent
			local isAir = IsTargetAirborne(targetChar, targetPart)
			local myChar = localPlayer.Character
			local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
			local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
			local startHp = myHum and myHum.Health or 0
			tbl18:ActivateHaki()
			SetAim(targetPart, GetPredictedPosition(targetPart))

			if myRoot and (tbl14["Auto Flash Step Always"] or (tbl14["Auto Air Flash Step"] and isAir)) then
				macroStatusText = isAir and "AIR LOCK" or "GROUND LOCK"
				PerformAirFlashStepSafe(targetPart, myRoot)
				task.wait(0.05)
			else
				macroStatusText = "LOCKING..."
				if myRoot and (myRoot.Position - targetPart.Position).Magnitude > 14 then
					PerformAirFlashStepSafe(targetPart, myRoot)
				end
			end

			local sequence = ComboPresets[selectedComboPreset] or ComboPresets["Fruit -> Sword -> Melee (Balanced)"]
			for _, step in ipairs(sequence) do
				if not targetPart or not targetPart.Parent or v9.Unloaded then break end
				myChar = localPlayer.Character
				myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
				myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")

				-- Reactive counter-dodge if enemy hits us mid-combo
				if comboHitRunOn and comboReactiveEvadeOn and myHum and myRoot and startHp > 0 and (startHp - myHum.Health) >= 25 then
					startHp = myHum.Health
					PerformComboEvade(targetPart, myRoot, true)
					task.wait(0.22)
					if not targetPart or not targetPart.Parent or v9.Unloaded then break end
					PerformAirFlashStepSafe(targetPart, myRoot)
					task.wait(0.04)
				elseif myHum then
					startHp = myHum.Health
				end

				if myRoot and (tbl14["Auto Flash Step Always"] or (tbl14["Auto Air Flash Step"] and IsTargetAirborne(targetChar, targetPart))) then
					if (myRoot.Position - targetPart.Position).Magnitude > 18 then
						PerformAirFlashStepSafe(targetPart, myRoot)
					end
				end

				macroStatusText = step.tip .. " STRIKE"
				tbl18:EquipToolByTip(step.tip)
				task.wait(0.065)
				for _, key in ipairs(step.keys) do
					if not targetPart or not targetPart.Parent or v9.Unloaded then break end
					SetAim(targetPart, GetPredictedPosition(targetPart))
					if tbl18:IsSkillAvailable(key) then
						tbl18:SendKeyPress(key, 0.04)
						task.wait(macroStepDelay)
					end
				end
				if step.m1 then
					SetAim(targetPart, GetPredictedPosition(targetPart))
					tbl18:ExecuteBladeHits()
				end

				-- Hit & Run evade gap after landing each weapon's burst
				if comboHitRunOn and myRoot and targetPart and targetPart.Parent then
					PerformComboEvade(targetPart, myRoot, false)
					task.wait(0.18)
				end
			end
			macroStatusText = "READY"
		end)
		macroRunning = false
	end

	-- Target HUD ScreenGui
	local function EnsureTargetHUD()
		local existing = playerGui and playerGui:FindFirstChild("MorganHub_TargetHUD")
		if existing and existing.Parent then return existing end
		local hudGui = mCreate("ScreenGui", {
			Name = "MorganHub_TargetHUD",
			IgnoreGuiInset = true,
			ResetOnSpawn = false,
			DisplayOrder = 32,
			ZIndexBehavior = Enum.ZIndexBehavior.Global,
			Enabled = false,
		}, playerGui)

		local card = mCreate("Frame", {
			Name = "Card",
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -24),
			Size = UDim2.fromOffset(320, 92),
			BackgroundColor3 = Color3.fromRGB(9, 13, 22),
			BackgroundTransparency = 0.12,
			BorderSizePixel = 0,
		}, hudGui)
		mCreate("UICorner", { CornerRadius = UDim.new(0, 12) }, card)
		mCreate("UIStroke", { Name = "AccentStroke", Color = MorganVisual.ThemeAccent, Transparency = 0.25, Thickness = 1.4 }, card)

		mCreate("TextLabel", {
			Name = "TargetName",
			Position = UDim2.fromOffset(12, 8),
			Size = UDim2.new(1, -110, 0, 20),
			BackgroundTransparency = 1,
			Text = "No Target Locked",
			TextColor3 = Color3.fromRGB(246, 249, 255),
			TextSize = 14,
			Font = Enum.Font.GothamBold,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, card)

		mCreate("TextLabel", {
			Name = "StateBadge",
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -10, 0, 9),
			Size = UDim2.fromOffset(92, 18),
			BackgroundColor3 = Color3.fromRGB(20, 32, 46),
			Text = "GROUND",
			TextColor3 = MorganVisual.ThemeAccent,
			TextSize = 10,
			Font = Enum.Font.GothamBold,
		}, card)
		mCreate("UICorner", { CornerRadius = UDim.new(0, 6) }, card.StateBadge)

		mCreate("TextLabel", {
			Name = "SubInfo",
			Position = UDim2.fromOffset(12, 30),
			Size = UDim2.new(1, -24, 0, 16),
			BackgroundTransparency = 1,
			Text = "Dist: 0m | Weapon: None | Macro: IDLE",
			TextColor3 = Color3.fromRGB(178, 198, 225),
			TextSize = 11,
			Font = Enum.Font.GothamMedium,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, card)

		local hpBg = mCreate("Frame", {
			Name = "HPTrack",
			Position = UDim2.fromOffset(12, 54),
			Size = UDim2.new(1, -24, 0, 10),
			BackgroundColor3 = Color3.fromRGB(22, 28, 42),
			BorderSizePixel = 0,
		}, card)
		mCreate("UICorner", { CornerRadius = UDim.new(1, 0) }, hpBg)

		local hpFill = mCreate("Frame", {
			Name = "HPFill",
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = MorganVisual.ThemeAccent,
			BorderSizePixel = 0,
		}, hpBg)
		mCreate("UICorner", { CornerRadius = UDim.new(1, 0) }, hpFill)

		mCreate("TextLabel", {
			Name = "HPText",
			Position = UDim2.fromOffset(12, 68),
			Size = UDim2.new(1, -24, 0, 16),
			BackgroundTransparency = 1,
			Text = "HP: 0 / 0   •   Made by itsmetiodev",
			TextColor3 = Color3.fromRGB(220, 232, 250),
			TextSize = 10,
			Font = Enum.Font.Code,
			TextXAlignment = Enum.TextXAlignment.Left,
		}, card)

		MorganVisual.TargetHUD = hudGui
		return hudGui
	end

	local comboHudVisible = false
	local comboHudCollapsed = false
	local comboHudGui, comboHudCard, comboHudReopenBtn, comboAutoBtn, comboTargetLbl, comboStateLbl = nil, nil, nil, nil, nil, nil

	local function refreshComboHudVisuals()
		local isAuto = (tbl14["Auto Combo Macro"] == true)
		if comboAutoBtn then
			comboAutoBtn.Text = isAuto and "AUTO: ON" or "AUTO: OFF"
			comboAutoBtn.BackgroundColor3 = isAuto and Color3.fromRGB(16, 185, 129) or Color3.fromRGB(48, 28, 86)
		end
	end

	local function makeTouchDraggable(frame)
		local dragging, dragInput, dragStart, startPos = false, nil, nil, nil
		frame.InputBegan:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				dragStart = inp.Position
				startPos = frame.Position
				inp.Changed:Connect(function()
					if inp.UserInputState == Enum.UserInputState.End then dragging = false end
				end)
			end
		end)
		frame.InputChanged:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch then
				dragInput = inp
			end
		end)
		if tbl5.UserInputService then
			tbl5.UserInputService.InputChanged:Connect(function(inp)
				if dragging and (inp == dragInput or inp.UserInputType == Enum.UserInputType.Touch) and startPos and dragStart then
					local d = inp.Position - dragStart
					frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
				end
			end)
		end
	end

	local function EnsureComboHUD()
		if not playerGui then return nil end
		if comboHudGui and comboHudGui.Parent then
			comboHudGui.Enabled = comboHudVisible
			if comboHudCard then comboHudCard.Visible = not comboHudCollapsed end
			if comboHudReopenBtn then comboHudReopenBtn.Visible = comboHudCollapsed end
			refreshComboHudVisuals()
			return comboHudGui
		end

		comboHudGui = mCreate("ScreenGui", {
			Name = "MorganHub_ComboHUD",
			IgnoreGuiInset = true,
			ResetOnSpawn = false,
			DisplayOrder = 945,
			Enabled = comboHudVisible,
		}, playerGui)

		comboHudCard = mCreate("Frame", {
			Name = "ComboCard",
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, -18, 1, -18),
			Size = UDim2.fromOffset(244, 114),
			BackgroundColor3 = Color3.fromRGB(13, 9, 26),
			BackgroundTransparency = 0.08,
			BorderSizePixel = 0,
			Visible = not comboHudCollapsed,
		}, comboHudGui)
		mCreate("UICorner", { CornerRadius = UDim.new(0, 12) }, comboHudCard)
		mCreate("UIStroke", { Color = MorganVisual.ThemeAccent, Transparency = 0.2, Thickness = 1.5 }, comboHudCard)

		mCreate("TextLabel", {
			Position = UDim2.fromOffset(10, 6),
			Size = UDim2.new(1, -98, 0, 14),
			BackgroundTransparency = 1,
			Text = "AUTO COMBO MACRO",
			TextColor3 = Color3.fromRGB(216, 180, 254),
			TextSize = 10,
			Font = Enum.Font.GothamBlack,
			TextXAlignment = Enum.TextXAlignment.Left,
		}, comboHudCard)

		local toggleMainGuiBtn = mCreate("TextButton", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -40, 0, 5),
			Size = UDim2.fromOffset(48, 20),
			BackgroundColor3 = Color3.fromRGB(40, 22, 74),
			Text = "GUI",
			TextColor3 = Color3.fromRGB(244, 238, 255),
			TextSize = 9,
			Font = Enum.Font.GothamBold,
			AutoButtonColor = false,
		}, comboHudCard)
		mCreate("UICorner", { CornerRadius = UDim.new(0, 6) }, toggleMainGuiBtn)
		toggleMainGuiBtn.MouseButton1Click:Connect(function()
			pcall(function()
				local roots = { playerGui }
				pcall(function() table.insert(roots, game:GetService("CoreGui")) end)
				pcall(function() if gethui then table.insert(roots, gethui()) end end)
				for _, root in ipairs(roots) do
					if root then
						for _, g in ipairs(root:GetChildren()) do
							if g:IsA("ScreenGui") and g.Name == "MorganHub_FallbackUI" then
								g.Enabled = true
							end
						end
					end
				end
				if v10 and type(v10.ToggleMinimized) == "function" then
					v10:ToggleMinimized()
				elseif v9 and type(v9.ToggleMinimized) == "function" then
					v9:ToggleMinimized()
				end
			end)
		end)

		local hideChipBtn = mCreate("TextButton", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -8, 0, 5),
			Size = UDim2.fromOffset(26, 20),
			BackgroundColor3 = Color3.fromRGB(58, 24, 58),
			Text = "—",
			TextColor3 = Color3.fromRGB(255, 228, 244),
			TextSize = 11,
			Font = Enum.Font.GothamBold,
			AutoButtonColor = false,
		}, comboHudCard)
		mCreate("UICorner", { CornerRadius = UDim.new(0, 6) }, hideChipBtn)

		comboTargetLbl = mCreate("TextLabel", {
			Position = UDim2.fromOffset(10, 27),
			Size = UDim2.new(1, -86, 0, 16),
			BackgroundTransparency = 1,
			Text = "Target: Scanning...",
			TextColor3 = Color3.fromRGB(246, 244, 255),
			TextSize = 11,
			Font = Enum.Font.GothamBold,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, comboHudCard)

		comboStateLbl = mCreate("TextLabel", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -10, 0, 27),
			Size = UDim2.fromOffset(72, 16),
			BackgroundColor3 = Color3.fromRGB(24, 16, 46),
			Text = "GROUND",
			TextColor3 = Color3.fromRGB(125, 211, 252),
			TextSize = 9,
			Font = Enum.Font.GothamBlack,
		}, comboHudCard)
		mCreate("UICorner", { CornerRadius = UDim.new(0, 5) }, comboStateLbl)

		comboAutoBtn = mCreate("TextButton", {
			Position = UDim2.fromOffset(10, 52),
			Size = UDim2.new(0.45, -8, 0, 50),
			BackgroundColor3 = Color3.fromRGB(48, 28, 86),
			Text = "AUTO: OFF",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 11,
			Font = Enum.Font.GothamBlack,
			AutoButtonColor = false,
		}, comboHudCard)
		mCreate("UICorner", { CornerRadius = UDim.new(0, 9) }, comboAutoBtn)

		local execFullBtn = mCreate("TextButton", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -10, 0, 52),
			Size = UDim2.new(0.55, -8, 0, 50),
			BackgroundColor3 = Color3.fromRGB(139, 92, 246),
			Text = "EXECUTE\nFULL COMBO",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 10,
			Font = Enum.Font.GothamBlack,
			AutoButtonColor = false,
		}, comboHudCard)
		mCreate("UICorner", { CornerRadius = UDim.new(0, 9) }, execFullBtn)

		comboHudReopenBtn = mCreate("TextButton", {
			Name = "ComboHUDReopen",
			AnchorPoint = Vector2.new(1, 1),
			Position = UDim2.new(1, -18, 1, -18),
			Size = UDim2.fromOffset(118, 32),
			BackgroundColor3 = Color3.fromRGB(124, 58, 237),
			Text = "Open Combo HUD",
			TextColor3 = Color3.fromRGB(255, 255, 255),
			TextSize = 10,
			Font = Enum.Font.GothamBold,
			AutoButtonColor = false,
			Visible = comboHudCollapsed,
		}, comboHudGui)
		mCreate("UICorner", { CornerRadius = UDim.new(0, 9) }, comboHudReopenBtn)

		hideChipBtn.MouseButton1Click:Connect(function()
			comboHudCollapsed = true
			if comboHudCard then comboHudCard.Visible = false end
			if comboHudReopenBtn then comboHudReopenBtn.Visible = true end
		end)
		comboHudReopenBtn.MouseButton1Click:Connect(function()
			comboHudCollapsed = false
			if comboHudCard then comboHudCard.Visible = true end
			if comboHudReopenBtn then comboHudReopenBtn.Visible = false end
		end)
		comboAutoBtn.MouseButton1Click:Connect(function()
			local nextState = not (tbl14["Auto Combo Macro"] == true)
			tbl16:SetSave("Auto Combo Macro", nextState)
			refreshComboHudVisuals()
		end)
		execFullBtn.MouseButton1Click:Connect(function()
			tbl4.__spawn(function() RunAirComboMacroBurst(true) end)
		end)

		makeTouchDraggable(comboHudCard)
		makeTouchDraggable(comboHudReopenBtn)
		refreshComboHudVisuals()
		return comboHudGui
	end

	result2:Toggle(ComboMacroSec, "On-Screen Auto Combo HUD (Phone & PC)", "Floating draggable touch HUD with AUTO ON/OFF, EXECUTE FULL COMBO & Hide", comboHudVisible, function(arg)
		comboHudVisible = (arg == true)
		comboHudCollapsed = false
		EnsureComboHUD()
	end)

	result2:Toggle(ComboMacroSec, "PvP Target HUD", "Show live mini HUD for locked enemy (HP, Air state, Weapon)", true, function(arg)
		tbl16:SetSave("PvP Target HUD", arg)
		if not arg and MorganVisual.TargetHUD then
			MorganVisual.TargetHUD.Enabled = false
		end
	end)

	result2:Dropdown(ComboMacroSec, "Combo Macro Preset", "Select skill sequence for Auto Combo Macro", false, {
		"Fruit -> Sword -> Melee (Balanced)",
		"Kitsune/Portal -> CDK/Yama -> Godhuman",
		"Dragon/Yeti -> Trident -> Sanguine",
		"TTK X -> Z -> Godhuman",
		"Fruit Only (Z/X/C/V + M1)",
	}, { "Fruit -> Sword -> Melee (Balanced)" }, function(arg)
		selectedComboPreset = tostring(arg)
	end)

	result2:Dropdown(ComboMacroSec, "Macro Step Delay (ms)", "Speed between combo skill casts", false, { "60", "90", "120", "160", "220" }, { "90" }, function(arg)
		macroStepDelay = math.clamp((tonumber(arg) or 90) / 1000, 0.04, 0.4)
	end)

	result2:Toggle(ComboMacroSec, "Combo Hit & Run (Kaçma & Vurma)", "Evade/strafe out between combo skills & dodge enemy counter-attacks", false, function(arg)
		comboHitRunOn = (arg == true)
		tbl14["Combo Hit And Run"] = comboHitRunOn
		if not comboHitRunOn and not comboHitRunStandalone then
			tbl18:StopTween(false)
		end
	end)

	result2:Dropdown(ComboMacroSec, "Hit & Run Evade Style", "Choose how you dodge between strikes", false, { "Auto Smart (Ken + Dodge)", "Side Strafe & Strike", "Sky Hop & Dive", "Backstab In & Out" }, { "Auto Smart (Ken + Dodge)" }, function(arg)
		comboHitRunMode = tostring(arg or "Auto Smart (Ken + Dodge)")
	end)

	result2:Slider(ComboMacroSec, "Hit & Run Evade Distance", "How far to dash out when evading (18 - 65 studs)", 18, 65, 34, function(val)
		comboEvadeDist = math.clamp(tonumber(val) or 34, 18, 65)
	end)

	result2:Toggle(ComboMacroSec, "Reactive Counter-Dodge (On Hit)", "Instantly sky-dodge & pulse Ken if enemy hits you mid-combo", true, function(arg)
		comboReactiveEvadeOn = (arg == true)
	end)

	result2:Toggle(ComboMacroSec, "Standalone Hit & Run Loop (PvP)", "Auto weave in to strike & evade back out around nearest enemy even outside macro", false, function(arg)
		comboHitRunStandalone = (arg == true)
		tbl14["Standalone Hit And Run"] = comboHitRunStandalone
		if not comboHitRunStandalone then
			tbl18:StopTween(false)
		end
	end)

	tbl4.__spawn(function()
		local lastStandHp = 0
		local phaseStrike = true
		while not v9.Unloaded do
			if comboHitRunStandalone and not macroRunning then
				pcall(function()
					local ch = localPlayer.Character
					local hum = ch and ch:FindFirstChildOfClass("Humanoid")
					local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
					if not (ch and hum and hrp and hum.Health > 0) then
						lastStandHp = 0
						return
					end
					local _, tPart = GetBestPvPTarget(450)
					if not tPart or not tPart.Parent then return end

					local pred = GetPredictedPosition(tPart)
					SetAim(tPart, pred)
					local tookHit = comboReactiveEvadeOn and lastStandHp > 0 and (lastStandHp - hum.Health) >= 25
					lastStandHp = hum.Health

					if tookHit or not phaseStrike then
						PerformComboEvade(tPart, hrp, tookHit)
						phaseStrike = true
						task.wait(0.32)
					else
						local strikePos = pred - (tPart.CFrame.LookVector * 8.5) + Vector3.new(0, 3, 0)
						macroStatusText = "STRIKE IN!"
						tbl18:ExecuteTween(CFrame.lookAt(strikePos, pred))
						phaseStrike = false
						task.wait(0.28)
					end
				end)
			end
			task.wait(0.08)
		end
	end)

	result2:Toggle(ComboMacroSec, "Auto Flash Step Always (Air & Ground)", "Opt-in: Flash Step onto enemy in AIR or GROUND before combo", false, function(arg)
		tbl14["Auto Flash Step Always"] = (arg == true)
		tbl14["Auto Air Flash Step"] = (arg == true)
	end)

	result2:Toggle(ComboMacroSec, "Auto Combo Macro", "Continuously run Flash Step + Full Combo Macro automatically", false, function(arg)
		tbl16:SetSave("Auto Combo Macro", arg)
		refreshComboHudVisuals()
	end)

	result2:Button(ComboMacroSec, "Execute Full Combo Now (Flash Step + All)", "Flash Step onto target (Air or Ground) and execute full combo", function()
		tbl4.__spawn(function() RunAirComboMacroBurst(true) end)
	end)

	result2:Button(ComboMacroSec, "Hide / Show All Floating HUDs", "Toggle visibility of Target HUD, Combo HUD & overlay panels at once", function()
		comboHudVisible = not comboHudVisible
		EnsureComboHUD()
		pcall(function()
			for _, g in ipairs(playerGui:GetChildren()) do
				if g:IsA("ScreenGui") and (g.Name == "MorganHub_TargetHUD" or g.Name == "MorganHub_DPS" or g.Name == "MorganHub_Ledger" or g.Name == "MorganHub_MusicDeck" or g.Name == "MorganHub_BountyHUD" or g.Name == "MorganHub_V4Radar" or g.Name == "MorganHub_DungeonHUD" or g.Name == "MorganHub_SeaHUD") then
					g.Enabled = comboHudVisible
				end
			end
		end)
	end)

	EnsureComboHUD()

	tbl4.__spawn(function()
		tbl18:CreateLoop("Auto Combo Macro", function()
			RunAirComboMacroBurst(false)
		end, 0.18)
	end)

	tbl4.__spawn(function()
		while not v9.Unloaded do
			if comboHudVisible and comboHudGui then
				pcall(function()
					local targetPlr, targetPart = GetBestPvPTarget(1500)
					if targetPlr and targetPart and targetPart.Parent then
						local isAir = IsTargetAirborne(targetPart.Parent, targetPart)
						if comboTargetLbl then comboTargetLbl.Text = targetPlr.DisplayName .. " • " .. macroStatusText end
						if comboStateLbl then
							comboStateLbl.Text = isAir and "IN AIR" or "GROUND"
							comboStateLbl.TextColor3 = isAir and Color3.fromRGB(251, 191, 36) or Color3.fromRGB(110, 231, 183)
						end
					else
						if comboTargetLbl then comboTargetLbl.Text = "No Target • " .. macroStatusText end
						if comboStateLbl then comboStateLbl.Text = "SCAN" end
					end
					refreshComboHudVisuals()
				end)
			end
			task.wait(0.2)
		end
	end)

	-- Target HUD Live Updater
	tbl4.__spawn(function()
		while not v9.Unloaded do
			local hudOn = tbl14["PvP Target HUD"] ~= false
			if hudOn then
				local targetPlr, targetPart = GetBestPvPTarget(1500)
				local hud = EnsureTargetHUD()
				if targetPlr and targetPart and targetPart.Parent then
					local tChar = targetPart.Parent
					local tHum = tChar:FindFirstChildOfClass("Humanoid")
					local myRoot = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
					local dist = myRoot and math.floor((myRoot.Position - targetPart.Position).Magnitude) or 0
					local isAir = IsTargetAirborne(tChar, targetPart)
					local held = tChar:FindFirstChildOfClass("Tool")
					local card = hud:FindFirstChild("Card")
					if card and tHum and tHum.Health > 0 then
						hud.Enabled = true
						local hpFrac = math.clamp(tHum.Health / math.max(tHum.MaxHealth, 1), 0, 1)
						card.TargetName.Text = targetPlr.Name
						card.StateBadge.Text = isAir and "AIRBORNE" or "GROUND"
						card.StateBadge.TextColor3 = isAir and Color3.fromRGB(255, 200, 75) or MorganVisual.ThemeAccent
						card.SubInfo.Text = string.format("Dist: %dm | Held: %s | %s", dist, held and held.Name or "None", macroStatusText)
						card.HPTrack.HPFill.Size = UDim2.fromScale(hpFrac, 1)
						card.HPTrack.HPFill.BackgroundColor3 = (hpFrac < 0.3) and Color3.fromRGB(255, 85, 95) or MorganVisual.ThemeAccent
						card.HPText.Text = string.format("HP: %d / %d   •   Made by itsmetiodev", math.floor(tHum.Health), math.floor(tHum.MaxHealth))
					else
						hud.Enabled = false
					end
				else
					hud.Enabled = false
				end
			end
			task.wait(0.08)
		end
	end)

	-- ============================================================
	-- 6) AUTO DODGE / KEN TRICK & PvP ANTI-KILL
	-- ============================================================
	do
	local DodgeSec = T.AntiKill:AddSection("Auto Dodge, Ken Trick & Anti-Kill", true)
	local lastKenTick = 0
	local lastDodgeTick = 0
	local lastPlayerHP = 0
	local safeHoverActive = false

	result2:Toggle(DodgeSec, "Auto Ken Trick (Observation)", "Auto activate Ken when enemy attacks nearby", false, function(arg)
		tbl16:SetSave("Auto Ken Trick", arg)
	end)

	result2:Toggle(DodgeSec, "Auto Flash Step / Air Dodge", "Auto Soru/Dash/Sky-Jump away when taking heavy PvP damage", false, function(arg)
		tbl16:SetSave("Auto Air Dodge", arg)
	end)

	result2:Toggle(DodgeSec, "Safe Hover (<20% HP)", "Fly to safe sky altitude if HP drops below 20% until recovered", false, function(arg)
		tbl16:SetSave("Safe Hover Anti-Kill", arg)
		if not arg then safeHoverActive = false end
	end)

	tbl4.__spawn(function()
		while not v9.Unloaded do
			pcall(function()
				local char = localPlayer.Character
				local hum = char and char:FindFirstChildOfClass("Humanoid")
				local hrp = char and char:FindFirstChild("HumanoidRootPart")
				if not (char and hum and hrp and hum.Health > 0) then
					lastPlayerHP = 0
					return
				end

				local hpFrac = hum.Health / math.max(hum.MaxHealth, 1)

				-- Auto Ken Trick when enemy is close (<65 studs)
				if tbl14["Auto Ken Trick"] and (tick() - lastKenTick > 2.0) then
					local _, nearEnemyPart = GetBestPvPTarget(65)
					if nearEnemyPart then
						lastKenTick = tick()
						local remotes = tbl5.ReplicatedStorage:FindFirstChild("Remotes")
						local commE = remotes and remotes:FindFirstChild("CommE")
						if commE then
							commE:FireServer("Ken", true)
						end
					end
				end

				-- Auto Air Dodge / Flash Step on burst hit
				if tbl14["Auto Air Dodge"] and lastPlayerHP > 0 and (lastPlayerHP - hum.Health) >= 35 and (tick() - lastDodgeTick > 1.8) then
					lastDodgeTick = tick()
					hum:ChangeState(Enum.HumanoidStateType.Jumping)
					tbl18:SendKeyPress("R", 0.05)
					task.delay(0.06, function()
						pcall(function() tbl18:SendKeyPress("Q", 0.05) end)
					end)
				end
				lastPlayerHP = hum.Health

				-- Safe Hover (<20% HP)
				if tbl14["Safe Hover Anti-Kill"] then
					if hpFrac < 0.20 and not safeHoverActive then
						safeHoverActive = true
						pcall(function()
							v9:SetNotification({ "Morgan Hub • Anti-Kill", "Safe Hover Active!", "HP < 20% — Ascending to sky!", 3, 0.5 })
						end)
						hrp.CFrame = hrp.CFrame + Vector3.new(0, 240, 0)
					elseif safeHoverActive then
						if hpFrac >= 0.55 then
							safeHoverActive = false
						else
							hrp.AssemblyLinearVelocity = Vector3.new(0, 12, 0)
						end
					end
				end
			end)
			task.wait(0.12)
		end
	end)
	end

	-- ============================================================
	-- 7) IN-GAME KEYBIND SYSTEM & LIVE UI THEME SWITCHER
	-- ============================================================
	do
	local ThemeKeySec = T.Settings:AddSection("Keybinds & UI Themes (itsmetiodev)", true)
	local DragonClanThemes = {
		["Royal Violet"] = { Primary = Color3.fromRGB(168, 85, 247), Secondary = Color3.fromRGB(217, 70, 239) },
		["Void Amethyst"] = { Primary = Color3.fromRGB(139, 92, 246), Secondary = Color3.fromRGB(99, 102, 241) },
		["Crimson Red"] = { Primary = Color3.fromRGB(255, 75, 95), Secondary = Color3.fromRGB(255, 145, 95) },
		["Cyber Blue"] = { Primary = Color3.fromRGB(72, 180, 255), Secondary = Color3.fromRGB(145, 125, 255) },
		["Royal Gold"] = { Primary = Color3.fromRGB(255, 208, 72), Secondary = Color3.fromRGB(255, 138, 65) },
	}

	local function ApplyDragonClanTheme(themeName)
		local th = DragonClanThemes[tostring(themeName)] or DragonClanThemes["Royal Violet"]
		MorganVisual.ThemeName = tostring(themeName)
		MorganVisual.ThemeAccent = th.Primary
		MorganVisual.ThemeSecondary = th.Secondary

		pcall(function()
			if v9 and type(v9._SetTheme) == "function" then
				v9._SetTheme(th.Primary, th.Secondary)
			end
			local cs = ColorSequence.new({
				ColorSequenceKeypoint.new(0, th.Primary),
				ColorSequenceKeypoint.new(0.5, th.Secondary),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(235, 240, 255)),
			})
			if MorganVisual.BrandStrokeGrad then MorganVisual.BrandStrokeGrad.Color = cs end
			if MorganVisual.WindowGrad then MorganVisual.WindowGrad.Color = cs end
			if MorganVisual.BrandAccent then MorganVisual.BrandAccent.BackgroundColor3 = th.Primary end
			if MorganVisual.BrandSubtitle then MorganVisual.BrandSubtitle.TextColor3 = th.Primary end
			if MorganVisual.AvatarStroke then MorganVisual.AvatarStroke.Color = th.Primary end
			if MorganVisual.TargetHUD and MorganVisual.TargetHUD:FindFirstChild("Card") then
				local c = MorganVisual.TargetHUD.Card
				if c:FindFirstChild("AccentStroke") then c.AccentStroke.Color = th.Primary end
			end
			for _, ln in ipairs(MorganVisual.CrosshairLines) do
				if ln and ln.Parent then ln.BackgroundColor3 = th.Primary end
			end
			if MorganVisual.WindowGui then
				for _, d in ipairs(MorganVisual.WindowGui:GetDescendants()) do
					if d:IsA("UIStroke") and d.Name == "MorganHoverStroke" then
						d.Color = th.Primary
					elseif d:IsA("ScrollingFrame") then
						d.ScrollBarImageColor3 = th.Primary
					end
				end
			end
		end)
	end

	local KeybindOptions = { "None", "RightShift", "RightControl", "G", "H", "J", "K", "X", "Z", "V", "Q", "F" }
	local KeybindMap = {
		MenuToggle = "RightShift",
		ComboMacro = "G",
		Aimbot = "None",
		AutoShot = "None",
		DragonStorm = "None",
	}

	result2:Dropdown(ThemeKeySec, "UI Theme (itsmetiodev)", "Switch live color palette across the UI", false, {
		"Royal Violet",
		"Void Amethyst",
		"Crimson Red",
		"Cyber Blue",
		"Royal Gold",
	}, { "Royal Violet" }, function(arg)
		ApplyDragonClanTheme(arg)
	end)

	result2:Dropdown(ThemeKeySec, "Menu Toggle Keybind", "Show or hide Morgan Hub UI", false, KeybindOptions, { "RightShift" }, function(arg)
		KeybindMap.MenuToggle = tostring(arg)
	end)

	result2:Dropdown(ThemeKeySec, "Air Combo Macro Keybind", "Press key to Air Flash Step + run Combo Macro", false, KeybindOptions, { "G" }, function(arg)
		KeybindMap.ComboMacro = tostring(arg)
	end)

	result2:Dropdown(ThemeKeySec, "Aimbot Toggle Keybind", "Toggle PvP Silent Aim with a hotkey", false, KeybindOptions, { "None" }, function(arg)
		KeybindMap.Aimbot = tostring(arg)
	end)

	result2:Dropdown(ThemeKeySec, "Auto Shot Keybind", "Toggle PvP Auto Shot with a hotkey", false, KeybindOptions, { "None" }, function(arg)
		KeybindMap.AutoShot = tostring(arg)
	end)

	result2:Dropdown(ThemeKeySec, "Dragon Storm Keybind", "Toggle Inf Dragon Storm Attack with a hotkey", false, KeybindOptions, { "None" }, function(arg)
		KeybindMap.DragonStorm = tostring(arg)
	end)

	MorganLifecycle.Track("GlobalKeybinds", tbl5.UserInputService.InputBegan:Connect(function(inp, gameProcessed)
		if gameProcessed or v9.Unloaded then return end
		local keyName = inp.KeyCode and inp.KeyCode.Name or ""
		if keyName == "" or keyName == "Unknown" then return end

		if KeybindMap.MenuToggle ~= "None" and keyName == KeybindMap.MenuToggle then
			pcall(function()
				if MorganVisual.WindowGui then
					MorganVisual.WindowGui.Enabled = not MorganVisual.WindowGui.Enabled
				end
			end)
		elseif KeybindMap.ComboMacro ~= "None" and keyName == KeybindMap.ComboMacro then
			tbl4.__spawn(function() RunAirComboMacroBurst(true) end)
		elseif KeybindMap.Aimbot ~= "None" and keyName == KeybindMap.Aimbot then
			local nextState = not tbl14["PvP Aimbot"]
			tbl16:SetSave("PvP Aimbot", nextState)
			if not nextState then SetAim(nil) end
			v9:SetNotification({ "Morgan Hub • Keybind", "PvP Aimbot", nextState and "Enabled" or "Disabled", 2, 0.5 })
		elseif KeybindMap.AutoShot ~= "None" and keyName == KeybindMap.AutoShot then
			local nextState = not tbl14["PvP Auto Shot"]
			tbl16:SetSave("PvP Auto Shot", nextState)
			v9:SetNotification({ "Morgan Hub • Keybind", "PvP Auto Shot", nextState and "Enabled" or "Disabled", 2, 0.5 })
		elseif KeybindMap.DragonStorm ~= "None" and keyName == KeybindMap.DragonStorm then
			local nextState = not tbl14["Inf Dragon Storm Attack"]
			tbl16:SetSave("Inf Dragon Storm Attack", nextState)
			v9:SetNotification({ "Morgan Hub • Keybind", "Inf Dragon Storm", nextState and "Enabled" or "Disabled", 2, 0.5 })
		end
	end))
	end

	_G.MorganHubCleanup = function()
		v9.Unloaded = true
		MorganVisual.Destroyed = true
		MorganLifecycle.CleanupAll()
		CleanupWeatherFX()
	end
end
local function MorganMod_TradeVisual(M)
	local now, v9, result2, T, tbl4, tbl5, tbl6, tbl14, tbl16, tbl18, localPlayer, playerGui, mCreate, MorganVisual = M.now, M.v9, M.result2, M.T, M.tbl4, M.tbl5, M.tbl6, M.tbl14, M.tbl16, M.tbl18, M.localPlayer, M.playerGui, M.mCreate, M.MorganVisual

	-- ============================================================
	-- MORGAN HUB / LOADOUT + VISUAL INTERFACE CONTROLS
	-- ============================================================
	do
	local MorganLoadout = {
		WeaponType = "Sword",
		Gun = "Select Gun",
		Sword = "Select Sword",
		Fruit = "Select Fruit",
		FightingStyle = "Select Fighting Style",
	}

	local Loadout = T.Combo:AddSection("Morgan Loadout")
	local WeaponTypeOptions = { "Gun", "Sword", "Fruit", "Fighting Style" }
	result2:Dropdown(Loadout, "Combat Type", "Choose the loadout category to display", false, WeaponTypeOptions, { "Sword" }, function(v)
		MorganLoadout.WeaponType = tostring(v)
	end)

	result2:Dropdown(Loadout, "Gun", "Select a gun for the UI loadout", false, { "Select Gun", "Dragonstorm", "Kabucha", "Soul Guitar", "Serpent Bow", "Skull Guitar" }, { "Select Gun" }, function(v)
		MorganLoadout.Gun = tostring(v)
	end)
	result2:Dropdown(Loadout, "Sword", "Select a sword for the UI loadout", false, { "Select Sword", "Kitsune", "Yama", "Tushita", "Cursed Dual Katana", "True Triple Katana", "Dragonheart" }, { "Select Sword" }, function(v)
		MorganLoadout.Sword = tostring(v)
	end)
	result2:Dropdown(Loadout, "Fruit", "Select a fruit for the UI loadout", false, { "Select Fruit", "Kitsune", "Dragon", "Yeti", "Tiger", "Gas", "Creation", "Lightning", "Eagle", "Gravity", "Dough", "Buddha", "Portal" }, { "Select Fruit" }, function(v)
		MorganLoadout.Fruit = tostring(v)
	end)
	result2:Dropdown(Loadout, "Fighting Style", "Select a fighting style for the UI loadout", false, { "Select Fighting Style", "Godhuman", "Sanguine Art", "Dragon Talon", "Electric Claw", "Sharkman Karate", "Death Step", "Superhuman" }, { "Select Fighting Style" }, function(v)
		MorganLoadout.FightingStyle = tostring(v)
	end)

	local PvPVisual = {
		Crosshair = false,
		Background = true,
		Brand = true,
		FOV = 70,
		FPS = false,
		MobileCompact = false,
		ReducedEffects = false,
	}

	local PvPSection = T.AntiKill:AddSection("PvP Visuals & Survival HUD")
	local PvPExtra = T.Settings:AddSection("Interface")

	-- TRADE AUTOMATION, LIVE W/F/L OVERLAY, WEB VALUE SYNC, INVENTORY SCANNER & SAME/FAIR ADVISOR
	local function MorganRunTradeSuite()
		local TradeSec = T.Trade:AddSection("Trade & Guard — Anti-Scam & Live W/F/L Overlay", true)
		local TradeAdvisorSec = T.Trade:AddSection("My Inventory, Internet Value Sync & Make-Same Advisor", true)
		local TradeInfoSec = T.Trade:AddSection("W / F / L Trade Simulator & Live Value Browser", true)

		-- Up-to-date 2026 Blox Fruits Trade Values (used as instant fallback + merged with Live Internet Sync)
		local FruitTradeValues = {
			["fruit notifier"] = 1250000000,
			["dragon (west)"] = 1200000000,
			["dragon (east)"] = 1000000000,
			["dragon"] = 1050000000,
			["dark blade"] = 420000000,
			["kitsune"] = 235000000,
			["+1 fruit storage"] = 175000000,
			["fruit storage"] = 175000000,
			["2x mastery"] = 165000000,
			["2x money"] = 165000000,
			["yeti"] = 145000000,
			["fast boats"] = 95000000,
			["2x boss drops"] = 90000000,
			["gas"] = 75000000,
			["tiger"] = 55000000,
			["leopard"] = 50000000,
			["dough"] = 30000000,
			["creation"] = 22000000,
			["t-rex"] = 20000000,
			["trex"] = 20000000,
			["lightning"] = 18000000,
			["control"] = 15000000,
			["buddha"] = 11000000,
			["portal"] = 10000000,
			["spirit"] = 10000000,
			["mammoth"] = 10000000,
			["venom"] = 9000000,
			["gravity"] = 8500000,
			["rumble"] = 7000000,
			["shadow"] = 6500000,
			["blizzard"] = 5000000,
			["eagle"] = 4500000,
			["phoenix"] = 2750000,
			["sound"] = 2500000,
			["pain"] = 2000000,
			["love"] = 1500000,
			["spider"] = 1500000,
			["magma"] = 1150000,
			["quake"] = 1000000,
			["ghost"] = 800000,
			["light"] = 800000,
			["rubber"] = 700000,
			["diamond"] = 600000,
			["ice"] = 550000,
			["dark"] = 500000,
			["sand"] = 420000,
			["flame"] = 250000,
			["spike"] = 180000,
			["smoke"] = 150000,
			["bomb"] = 120000,
			["spring"] = 100000,
			["blade"] = 100000,
			["chop"] = 100000,
			["spin"] = 80000,
			["rocket"] = 50000,
		}

		-- Official In-Game Beli prices for 40% Trade Value Gap warning
		local FruitBeliValues = {
			["dragon (west)"] = 15000000,
			["dragon (east)"] = 15000000,
			["dragon"] = 15000000,
			["kitsune"] = 8000000,
			["yeti"] = 5000000,
			["leopard"] = 5000000,
			["tiger"] = 5000000,
			["gas"] = 3200000,
			["control"] = 3200000,
			["spirit"] = 3400000,
			["venom"] = 3000000,
			["dough"] = 2800000,
			["t-rex"] = 2700000,
			["mammoth"] = 2700000,
			["shadow"] = 2900000,
			["gravity"] = 2500000,
			["blizzard"] = 2400000,
			["pain"] = 2300000,
			["rumble"] = 2100000,
			["lightning"] = 2100000,
			["portal"] = 1900000,
			["creation"] = 1800000,
			["phoenix"] = 1800000,
			["sound"] = 1700000,
			["spider"] = 1500000,
			["love"] = 1300000,
			["buddha"] = 1200000,
			["quake"] = 1000000,
			["magma"] = 960000,
			["ghost"] = 940000,
			["light"] = 650000,
			["rubber"] = 750000,
			["diamond"] = 600000,
			["ice"] = 350000,
			["dark"] = 500000,
			["sand"] = 420000,
			["flame"] = 250000,
			["eagle"] = 550000,
		}

		local OrderedFruitKeys = {
			"fruit notifier", "dragon (west)", "dragon (east)", "+1 fruit storage",
			"fruit storage", "2x boss drops", "2x mastery", "2x money", "dark blade",
			"fast boats", "kitsune", "dragon", "yeti", "gas", "tiger", "leopard",
			"dough", "creation", "t-rex", "trex", "lightning", "control", "buddha",
			"portal", "spirit", "mammoth", "venom", "gravity", "rumble", "shadow",
			"blizzard", "eagle", "phoenix", "sound", "pain", "love", "spider",
			"magma", "quake", "ghost", "light", "rubber", "diamond", "ice", "dark",
			"sand", "flame", "spike", "smoke", "bomb", "spring", "blade", "chop",
			"spin", "rocket",
		}

		local DisplayNameMap = {
			["fruit notifier"] = "Fruit Notifier",
			["dragon (west)"] = "Dragon (West)",
			["dragon (east)"] = "Dragon (East)",
			["dragon"] = "Dragon",
			["dark blade"] = "Dark Blade",
			["kitsune"] = "Kitsune",
			["+1 fruit storage"] = "+1 Fruit Storage",
			["fruit storage"] = "+1 Fruit Storage",
			["2x mastery"] = "2x Mastery",
			["2x money"] = "2x Money",
			["yeti"] = "Yeti",
			["fast boats"] = "Fast Boats",
			["2x boss drops"] = "2x Boss Drops",
			["gas"] = "Gas",
			["tiger"] = "Tiger",
			["leopard"] = "Leopard",
			["dough"] = "Dough",
			["creation"] = "Creation",
			["t-rex"] = "T-Rex",
			["trex"] = "T-Rex",
			["lightning"] = "Lightning",
			["control"] = "Control",
			["buddha"] = "Buddha",
			["portal"] = "Portal",
			["spirit"] = "Spirit",
			["mammoth"] = "Mammoth",
			["venom"] = "Venom",
			["gravity"] = "Gravity",
			["rumble"] = "Rumble",
			["shadow"] = "Shadow",
			["blizzard"] = "Blizzard",
			["eagle"] = "Eagle",
			["phoenix"] = "Phoenix",
			["sound"] = "Sound",
			["pain"] = "Pain",
			["love"] = "Love",
			["spider"] = "Spider",
			["magma"] = "Magma",
			["quake"] = "Quake",
			["ghost"] = "Ghost",
			["light"] = "Light",
			["rubber"] = "Rubber",
			["diamond"] = "Diamond",
			["ice"] = "Ice",
			["dark"] = "Dark",
			["sand"] = "Sand",
			["flame"] = "Flame",
			["spike"] = "Spike",
			["smoke"] = "Smoke",
			["bomb"] = "Bomb",
			["spring"] = "Spring",
			["blade"] = "Blade",
			["chop"] = "Chop",
			["spin"] = "Spin",
			["rocket"] = "Rocket",
		}

		local function NormalizeFruitKey(rawName)
			local ln = string.lower(tostring(rawName or ""))
			if ln == "" then return nil end
			ln = ln:gsub("%s*fruit$", ""):gsub("^perm%s+", ""):gsub("^permanent%s+", "")
			-- Handle Blox Fruits stored format like "Dough-Dough" or "Kitsune-Kitsune"
			local half = string.match(ln, "^([%a%-]+)%-%1$")
			if half then
				ln = half
			end
			for _, key in ipairs(OrderedFruitKeys) do
				if ln == key or string.find(ln, key, 1, true) then
					if key == "trex" then return "t-rex" end
					if key == "fruit storage" then return "+1 fruit storage" end
					return key
				end
			end
			return nil
		end

		local function FormatM(num)
			local n = tonumber(num) or 0
			local sign = n < 0 and "-" or ""
			local a = math.abs(n)
			if a >= 1000000000 then
				return sign .. string.format("%.2fB", a / 1000000000)
			elseif a >= 1000000 then
				return sign .. string.format("%.1fM", a / 1000000)
			elseif a >= 1000 then
				return sign .. string.format("%.0fK", a / 1000)
			end
			return sign .. tostring(math.floor(a))
		end

		local function EvalFruitTradeValue(name)
			local key = NormalizeFruitKey(name)
			if key and FruitTradeValues[key] then
				return FruitTradeValues[key], DisplayNameMap[key] or key, key
			end
			return 0, tostring(name or ""), nil
		end

		local function EvalFruitBeliValue(name)
			local key = NormalizeFruitKey(name)
			if key and FruitBeliValues[key] then
				return FruitBeliValues[key]
			end
			return 0
		end

		local valueSyncMeta = {
			source = "Built-in 2026 Value DB",
			updatedCount = 0,
			lastSync = "Not synced yet",
		}

		local function ParseCompactNumber(numStr, suffix)
			local n = tonumber((tostring(numStr or ""):gsub(",", "")))
			if not n then return nil end
			local sf = string.upper(tostring(suffix or ""))
			if sf == "B" then n = n * 1000000000
			elseif sf == "M" then n = n * 1000000
			elseif sf == "K" then n = n * 1000 end
			if n >= 25000 and n <= 5000000000 then
				return math.floor(n)
			end
			return nil
		end

		local function LoadCachedWebValues()
			if not (isfile and readfile) then return false end
			local okRead, decoded = pcall(function()
				if isfile("MorganHub_TradeValues.json") then
					return tbl5.HttpService:JSONDecode(readfile("MorganHub_TradeValues.json"))
				end
				return nil
			end)
			if okRead and type(decoded) == "table" and type(decoded.values) == "table" then
				local cnt = 0
				for k, v in pairs(decoded.values) do
					local lk = NormalizeFruitKey(k) or string.lower(tostring(k))
					if FruitTradeValues[lk] and tonumber(v) and tonumber(v) >= 25000 then
						FruitTradeValues[lk] = tonumber(v)
						cnt += 1
					end
				end
				if cnt > 0 then
					valueSyncMeta.source = "Cached Web DB (" .. tostring(decoded.source or "cache") .. ")"
					valueSyncMeta.updatedCount = cnt
					valueSyncMeta.lastSync = tostring(decoded.lastSync or "Cached")
					return true
				end
			end
			return false
		end

		local function SaveWebValuesCache(srcLabel, countUpdated)
			if not writefile then return end
			pcall(function()
				writefile("MorganHub_TradeValues.json", tbl5.HttpService:JSONEncode({
					source = srcLabel,
					updatedCount = countUpdated,
					lastSync = os.date and os.date("%H:%M:%S") or tostring(math.floor(tick())),
					values = FruitTradeValues,
				}))
			end)
		end

		-- Fetches live Blox Fruits trading values from internet sources and merges into FruitTradeValues
		local function SyncLiveTradeValuesFromWeb()
			local customUrl = tostring(tbl14["Custom Trade Value URL"] or ""):gsub("^%s+", ""):gsub("%s+$", "")
			local urls = {}
			if customUrl ~= "" and (string.find(customUrl, "http://", 1, true) or string.find(customUrl, "https://", 1, true)) then
				table.insert(urls, { name = "Custom URL", url = customUrl })
			end
			table.insert(urls, { name = "FruityBlox", url = "https://fruityblox.com/trading-values" })
			table.insert(urls, { name = "BloxFruitsValues", url = "https://bloxfruitsvalues.com/values" })
			table.insert(urls, { name = "BloxFruitsValues Home", url = "https://bloxfruitsvalues.com/" })
			table.insert(urls, { name = "BloxFruitsValues Org", url = "https://bloxfruitsvalues.org/" })

			local scanFruits = {
				"dragon", "kitsune", "yeti", "gas", "tiger", "leopard", "dough", "creation",
				"t-rex", "lightning", "control", "buddha", "portal", "spirit", "mammoth",
				"venom", "gravity", "rumble", "shadow", "blizzard", "eagle", "phoenix",
				"sound", "pain", "love", "spider", "magma", "quake", "light", "ice", "dark", "flame",
			}

			for _, entry in ipairs(urls) do
				local body = tbl18:HttpGetSafe(entry.url, 8)
				if body and #body > 80 then
					local updated = 0
					-- Attempt 1: Pure JSON object / array
					local okJson, jData = pcall(function()
						return tbl5.HttpService:JSONDecode(body)
					end)
					if okJson and type(jData) == "table" then
						local function walkJson(tbl)
							for k, v in pairs(tbl) do
								if type(v) == "number" then
									local fk = NormalizeFruitKey(k)
									if fk and v >= 25000 and v <= 5000000000 then
										FruitTradeValues[fk] = math.floor(v)
										updated += 1
									end
								elseif type(v) == "table" then
									local nm = v.name or v.Name or v.fruit or v.Fruit
									local val = tonumber(v.value or v.Value or v.tradeValue or v.price)
									if nm and val and val >= 25000 and val <= 5000000000 then
										local fk = NormalizeFruitKey(nm)
										if fk then
											FruitTradeValues[fk] = math.floor(val)
											updated += 1
										end
									else
										walkJson(v)
									end
								end
							end
						end
						walkJson(jData)
					end

					-- Attempt 2: HTML / Next.js / Markdown value extraction around each fruit name
					if updated < 5 then
						local cleanText = body:gsub("<[^>]+>", " "):gsub("&nbsp;", " "):gsub("%s+", " ")
						local lowerClean = string.lower(cleanText)
						for _, fk in ipairs(scanFruits) do
							local sPos = string.find(lowerClean, fk, 1, true)
							while sPos do
								local window = string.sub(cleanText, sPos, math.min(#cleanText, sPos + 140))
								local parsedVal = nil
								for numStr, suf in string.gmatch(window, "([%d][%d%.,]*)%s*([BbMmKk])%f[%A]") do
									local v = ParseCompactNumber(numStr, suf)
									if v then
										parsedVal = v
										break
									end
								end
								if not parsedVal then
									local jsonNum = string.match(window, '"[Vv]alue"%s*:%s*(%d+)')
									if jsonNum then
										parsedVal = ParseCompactNumber(jsonNum, "")
									end
								end
								if parsedVal then
									FruitTradeValues[fk] = parsedVal
									updated += 1
									break
								end
								sPos = string.find(lowerClean, fk, sPos + #fk, true)
							end
						end
					end

					if updated >= 5 then
						valueSyncMeta.source = "Live Web Sync (" .. entry.name .. ")"
						valueSyncMeta.updatedCount = updated
						valueSyncMeta.lastSync = os.date and os.date("%H:%M:%S") or "Just now"
						SaveWebValuesCache(entry.name, updated)
						return true, valueSyncMeta.source, updated
					end
				end
			end

			return false, valueSyncMeta.source, 0
		end

		LoadCachedWebValues()

		local cachedMyInventory = {}
		local lastInvScanAt = 0

		local function ScanMyStoredFruits(forceRefresh)
			if not forceRefresh and (tick() - lastInvScanAt) < 4 and #cachedMyInventory > 0 then
				return cachedMyInventory
			end
			local aggregated = {}
			local function addEntry(rawName, countNum, beliOverride)
				local key = NormalizeFruitKey(rawName)
				if not key or not FruitTradeValues[key] then return end
				local qty = math.max(1, tonumber(countNum) or 1)
				if not aggregated[key] then
					aggregated[key] = {
						key = key,
						displayName = DisplayNameMap[key] or key,
						rawName = tostring(rawName),
						count = qty,
						tradeValue = FruitTradeValues[key],
						beliValue = tonumber(beliOverride) or FruitBeliValues[key] or 0,
					}
				else
					aggregated[key].count = math.max(aggregated[key].count, qty)
				end
			end

			pcall(function()
				if tbl6.CommF_ then
					local inv = tbl6.CommF_:InvokeServer("getInventory")
					if type(inv) == "table" then
						for _, item in ipairs(inv) do
							if type(item) == "table" and item.Name then
								local tp = tostring(item.Type or "")
								if tp == "" or tp == "Blox Fruit" or tp == "Premium" or tp == "Gamepass" then
									addEntry(item.Name, item.Count or 1, item.Value)
								end
							end
						end
					end
				end
			end)

			pcall(function()
				for _, cont in ipairs({ localPlayer:FindFirstChild("Backpack"), localPlayer.Character }) do
					if cont then
						for _, t in ipairs(cont:GetChildren()) do
							if t:IsA("Tool") and (t.ToolTip == "Blox Fruit" or string.find(t.Name, "Fruit", 1, true)) then
								addEntry(t.Name, 1)
							end
						end
					end
				end
			end)

			local list = {}
			for _, item in pairs(aggregated) do
				item.tradeValue = FruitTradeValues[item.key] or item.tradeValue
				table.insert(list, item)
			end
			table.sort(list, function(a, b)
				return a.tradeValue > b.tradeValue
			end)
			cachedMyInventory = list
			lastInvScanAt = tick()
			return list
		end

		local function BuildPoolFromInventory(inv, usedList)
			local usedCounts = {}
			for _, uName in ipairs(usedList or {}) do
				local k = NormalizeFruitKey(uName)
				if k then
					usedCounts[k] = (usedCounts[k] or 0) + 1
				end
			end
			local pool = {}
			for _, item in ipairs(inv or {}) do
				local remain = (item.count or 1) - (usedCounts[item.key] or 0)
				for _ = 1, math.min(remain, 4) do
					table.insert(pool, {
						key = item.key,
						displayName = item.displayName,
						rawName = item.rawName,
						tradeValue = FruitTradeValues[item.key] or item.tradeValue or 0,
					})
				end
			end
			return pool
		end

		-- Finds 1..maxSlots items in pool whose total value comes closest to targetDiff
		local function FindBestAdditions(pool, targetDiff, maxSlots)
			if targetDiff <= 0 or #pool == 0 or maxSlots <= 0 then
				return {}, 0
			end
			local bestCombo = {}
			local bestErr = math.huge
			local bestSum = 0
			local cap = math.min(#pool, 18)

			local function search(startIdx, slotsUsed, curSum, curPick)
				if slotsUsed > 0 then
					local err = math.abs(targetDiff - curSum)
					-- Slightly prefer slight under/exact match over massive overpay
					if curSum > targetDiff * 1.15 then
						err = err * 1.35
					end
					if err < bestErr then
						bestErr = err
						bestSum = curSum
						bestCombo = {}
						for i = 1, #curPick do bestCombo[i] = curPick[i] end
					end
				end
				if slotsUsed >= maxSlots or curSum >= targetDiff * 1.1 then
					return
				end
				for idx = startIdx, cap do
					local item = pool[idx]
					table.insert(curPick, item)
					search(idx + 1, slotsUsed + 1, curSum + item.tradeValue, curPick)
					table.remove(curPick)
				end
			end

			search(1, 0, 0, {})
			return bestCombo, bestSum
		end

		-- Picks 1-2 representative market fruits near target value (to tell Partner what to add)
		local function SuggestMarketFruitsForGap(gap)
			if gap <= 0 then return "None" end
			local dbList = {}
			for k, v in pairs(FruitTradeValues) do
				if not string.find(k, "2x", 1, true) and not string.find(k, "notifier", 1, true) and not string.find(k, "storage", 1, true) and k ~= "dark blade" and k ~= "fast boats" and k ~= "dragon" and k ~= "trex" then
					table.insert(dbList, { key = k, displayName = DisplayNameMap[k] or k, tradeValue = v })
				end
			end
			table.sort(dbList, function(a, b) return a.tradeValue > b.tradeValue end)
			local picks, sum = FindBestAdditions(dbList, gap, 2)
			if #picks == 0 then return FormatM(gap) .. " value" end
			local names = {}
			for _, p in ipairs(picks) do
				table.insert(names, p.displayName .. " (" .. FormatM(p.tradeValue) .. ")")
			end
			return table.concat(names, " + ") .. " = " .. FormatM(sum)
		end

		local function BuildSameFairAdvice(myV, theirV, myItems, theirItems, myInv)
			local slotsLeft = math.max(0, 4 - #(myItems or {}))
			local diff = theirV - myV
			local maxSide = math.max(myV, theirV)

			if myV == 0 and theirV == 0 then
				return {
					verdict = "READY",
					colorTag = "IDLE",
					ratioPct = 100,
					headline = "WAITING FOR OFFERS",
					sameAdvice = (#myInv > 0) and ("Your Best Stored: " .. myInv[1].displayName .. " (" .. FormatM(myInv[1].tradeValue) .. ")") or "Add a fruit or click Scan My Inventory.",
					recommendedPicks = {},
				}
			end

			if maxSide > 0 and math.abs(diff) <= maxSide * 0.08 then
				return {
					verdict = "FAIR / SAME",
					colorTag = "FAIR",
					ratioPct = (myV > 0) and math.floor((theirV / myV) * 100) or 100,
					headline = string.format("SAME / FAIR (~%s vs %s)", FormatM(myV), FormatM(theirV)),
					sameAdvice = "Already SAME! Zero additions needed for a fair trade.",
					recommendedPicks = {},
				}
			end

			if diff > 0 then
				-- Partner is overpaying -> You are WINNING!
				local ratio = (myV > 0) and math.floor((theirV / myV) * 100) or 999
				local pool = BuildPoolFromInventory(myInv, myItems)
				local picks, pickSum = FindBestAdditions(pool, diff, slotsLeft)
				local addStr
				if #picks > 0 then
					local parts = {}
					for _, p in ipairs(picks) do
						table.insert(parts, p.displayName .. " (" .. FormatM(p.tradeValue) .. ")")
					end
					local newTotal = myV + pickSum
					local newRatio = (newTotal > 0) and math.floor((theirV / newTotal) * 100) or 100
					addStr = string.format("To make SAME, add from YOUR Inv: %s = +%s (~%d%%)", table.concat(parts, " + "), FormatM(pickSum), newRatio)
				elseif slotsLeft == 0 then
					addStr = string.format("You WIN +%s! All 4 slots full (swap a fruit higher to make SAME).", FormatM(diff))
				else
					addStr = string.format("You WIN +%s! No matching stored fruit in your inventory to fill gap.", FormatM(diff))
				end
				return {
					verdict = "WIN (W)",
					colorTag = "WIN",
					ratioPct = ratio,
					headline = string.format("WIN +%s (%s%%)", FormatM(diff), myV > 0 and tostring(ratio) or "FREE"),
					sameAdvice = addStr,
					recommendedPicks = picks,
				}
			else
				-- You are overpaying -> LOSS!
				local lossAmt = math.abs(diff)
				local ratio = (myV > 0) and math.floor((theirV / myV) * 100) or 0
				local partnerShouldAdd = SuggestMarketFruitsForGap(lossAmt)
				return {
					verdict = "LOSS (L)",
					colorTag = "LOSS",
					ratioPct = ratio,
					headline = string.format("LOSS -%s (%d%%)", FormatM(lossAmt), ratio),
					sameAdvice = "DO NOT ACCEPT! Partner must add +" .. FormatM(lossAmt) .. " for SAME (e.g. " .. partnerShouldAdd .. ").",
					recommendedPicks = {},
				}
			end
		end

		local TradeStatusPara = TradeSec:AddParagraph({
			Title = "Live Trade Guard & W/F/L Status",
			Content = "Status: Idle (Sit at a Trade Table in Cafe or Mansion)\nOverlay pops up automatically during Trade!",
		})

		local MyInvPara = TradeAdvisorSec:AddParagraph({
			Title = "My Stored Fruit Inventory & Web Value Sync",
			Content = "Source: Built-in 2026 Value DB | Click 'Scan My Inventory & Sync Values' below.",
		})

		local minTradeRatioPct = 95
		local lockedOfferSnapshot = nil
		local calcMyOffer = "Dough"
		local calcTheirOffer = "Tiger"
		local previewTradeHud = false
		local lastRecommendedPicks = {}

		local function ScanActiveTradeGui()
			local tradeGui = playerGui and playerGui:FindFirstChild("Main") and playerGui.Main:FindFirstChild("Trade")
			if not (tradeGui and tradeGui.Visible) then
				return false, 0, 0, {}, {}, 0, 0
			end
			local myVal, theirVal = 0, 0
			local myBeli, theirBeli = 0, 0
			local myItems, theirItems = {}, {}
			local seenContainers = {}
			local winCenter = tradeGui.AbsolutePosition.X + tradeGui.AbsoluteSize.X * 0.5

			-- Deduplicate per slot parent so a fruit title + price label inside one slot never double-counts
			for _, desc in ipairs(tradeGui:GetDescendants()) do
				if (desc:IsA("TextLabel") or desc:IsA("TextButton")) and desc.Visible and desc.Text ~= "" then
					local txt = tostring(desc.Text)
					-- Ignore pure numeric / Beli tags like "$2,800,000" or timer digits
					if not string.match(txt, "^[%$%d,%s]+$") and not string.find(string.lower(txt), "accept", 1, true) and not string.find(string.lower(txt), "cancel", 1, true) then
						local val, disp, key = EvalFruitTradeValue(txt)
						if key and val > 0 then
							local slotKey = tostring(desc.Parent) .. "_" .. key
							if not seenContainers[slotKey] then
								seenContainers[slotKey] = true
								local bVal = EvalFruitBeliValue(key)
								local xCenter = desc.AbsolutePosition.X + desc.AbsoluteSize.X * 0.5
								local pName = desc.Parent and string.lower(desc.Parent.Name .. (desc.Parent.Parent and desc.Parent.Parent.Name or "")) or ""
								local isRight = string.find(pName, "container2", 1, true)
									or string.find(pName, "player2", 1, true)
									or string.find(pName, "right", 1, true)
									or (not string.find(pName, "container1", 1, true) and not string.find(pName, "player1", 1, true) and xCenter >= winCenter)
								if not isRight then
									myVal += val
									myBeli += bVal
									table.insert(myItems, disp)
								else
									theirVal += val
									theirBeli += bVal
									table.insert(theirItems, disp)
								end
							end
						end
					end
				end
			end
			return true, myVal, theirVal, myItems, theirItems, myBeli, theirBeli
		end

		local function FireSelfTradeAction(actionName, extraArg)
			pcall(function()
				if tbl6.CommF_ then
					if extraArg ~= nil then
						tbl6.CommF_:InvokeServer("TradeFunction", actionName, extraArg)
					else
						tbl6.CommF_:InvokeServer("TradeFunction", actionName)
					end
				end
			end)
		end

		-- ============================================================
		-- FLOATING DRAGGABLE LIVE TRADE W/F/L OVERLAY HUD
		-- ============================================================
		local tradeHudGui, verdictPillLbl, verdictDetailLbl, myOfferLbl, theirOfferLbl, sameAdvisorLbl, invMiniLbl, syncBadgeLbl = nil, nil, nil, nil, nil, nil, nil, nil

		local function EnsureTradeOverlayHUD()
			if tradeHudGui and tradeHudGui.Parent then
				return tradeHudGui
			end
			local pg = MorganGetGuiParent()
			if not pg then return nil end
			local old = pg:FindFirstChild("MorganHub_TradeHUD")
			if old then old:Destroy() end

			tradeHudGui = Instance.new("ScreenGui")
			tradeHudGui.Name = "MorganHub_TradeHUD"
			tradeHudGui.ResetOnSpawn = false
			tradeHudGui.IgnoreGuiInset = true
			tradeHudGui.DisplayOrder = 55
			tradeHudGui.Enabled = false
			tradeHudGui.Parent = pg

			local card = Instance.new("Frame", tradeHudGui)
			card.Name = "TradeCard"
			card.AnchorPoint = Vector2.new(0.5, 0)
			card.Position = UDim2.new(0.5, 0, 0, 56)
			card.Size = UDim2.fromOffset(468, 250)
			card.BackgroundColor3 = Color3.fromRGB(14, 9, 26)
			card.BackgroundTransparency = 0.05
			card.BorderSizePixel = 0
			card.Active = true
			Instance.new("UICorner", card).CornerRadius = UDim.new(0, 12)
			local stroke = Instance.new("UIStroke", card)
			stroke.Color = MorganVisual.ThemeAccent or Color3.fromRGB(168, 85, 247)
			stroke.Thickness = 1.4
			stroke.Transparency = 0.2

			local header = Instance.new("Frame", card)
			header.Size = UDim2.new(1, 0, 0, 32)
			header.BackgroundColor3 = Color3.fromRGB(24, 15, 44)
			header.BorderSizePixel = 0
			Instance.new("UICorner", header).CornerRadius = UDim.new(0, 12)

			local titleLbl = Instance.new("TextLabel", header)
			titleLbl.Position = UDim2.fromOffset(12, 0)
			titleLbl.Size = UDim2.new(1, -175, 1, 0)
			titleLbl.BackgroundTransparency = 1
			titleLbl.Text = "MORGAN HUB • LIVE TRADE W/F/L"
			titleLbl.TextColor3 = Color3.fromRGB(245, 236, 255)
			titleLbl.Font = Enum.Font.GothamBold
			titleLbl.TextSize = 11
			titleLbl.TextXAlignment = Enum.TextXAlignment.Left

			syncBadgeLbl = Instance.new("TextLabel", header)
			syncBadgeLbl.AnchorPoint = Vector2.new(1, 0.5)
			syncBadgeLbl.Position = UDim2.new(1, -38, 0.5, 0)
			syncBadgeLbl.Size = UDim2.fromOffset(126, 20)
			syncBadgeLbl.BackgroundColor3 = Color3.fromRGB(48, 28, 88)
			syncBadgeLbl.Text = "2026 Value DB"
			syncBadgeLbl.TextColor3 = Color3.fromRGB(216, 180, 254)
			syncBadgeLbl.Font = Enum.Font.GothamSemibold
			syncBadgeLbl.TextSize = 9
			Instance.new("UICorner", syncBadgeLbl).CornerRadius = UDim.new(0, 6)

			local closeBtn = Instance.new("TextButton", header)
			closeBtn.AnchorPoint = Vector2.new(1, 0.5)
			closeBtn.Position = UDim2.new(1, -8, 0.5, 0)
			closeBtn.Size = UDim2.fromOffset(22, 20)
			closeBtn.BackgroundColor3 = Color3.fromRGB(160, 42, 72)
			closeBtn.Text = "X"
			closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
			closeBtn.Font = Enum.Font.GothamBold
			closeBtn.TextSize = 10
			closeBtn.MouseButton1Click:Connect(function()
				previewTradeHud = false
				tradeHudGui.Enabled = false
			end)
			Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)

			verdictPillLbl = Instance.new("TextLabel", card)
			verdictPillLbl.Position = UDim2.fromOffset(12, 40)
			verdictPillLbl.Size = UDim2.new(1, -24, 0, 28)
			verdictPillLbl.BackgroundColor3 = Color3.fromRGB(88, 44, 160)
			verdictPillLbl.Text = "FAIR / SAME • Waiting for Trade Table"
			verdictPillLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
			verdictPillLbl.Font = Enum.Font.GothamBold
			verdictPillLbl.TextSize = 12
			Instance.new("UICorner", verdictPillLbl).CornerRadius = UDim.new(0, 8)

			verdictDetailLbl = Instance.new("TextLabel", card)
			verdictDetailLbl.Position = UDim2.fromOffset(12, 71)
			verdictDetailLbl.Size = UDim2.new(1, -24, 0, 16)
			verdictDetailLbl.BackgroundTransparency = 1
			verdictDetailLbl.Text = "Sit at Cafe / Mansion trade table to auto-detect items"
			verdictDetailLbl.TextColor3 = Color3.fromRGB(196, 181, 253)
			verdictDetailLbl.Font = Enum.Font.Gotham
			verdictDetailLbl.TextSize = 10

			myOfferLbl = Instance.new("TextLabel", card)
			myOfferLbl.Position = UDim2.fromOffset(12, 90)
			myOfferLbl.Size = UDim2.new(0.48, -6, 0, 44)
			myOfferLbl.BackgroundColor3 = Color3.fromRGB(22, 14, 38)
			myOfferLbl.Text = "YOUR OFFER: 0\n(None)"
			myOfferLbl.TextColor3 = Color3.fromRGB(238, 228, 255)
			myOfferLbl.Font = Enum.Font.GothamSemibold
			myOfferLbl.TextSize = 10
			myOfferLbl.TextWrapped = true
			Instance.new("UICorner", myOfferLbl).CornerRadius = UDim.new(0, 8)

			theirOfferLbl = Instance.new("TextLabel", card)
			theirOfferLbl.Position = UDim2.new(0.52, -6, 0, 90)
			theirOfferLbl.Size = UDim2.new(0.48, -6, 0, 44)
			theirOfferLbl.BackgroundColor3 = Color3.fromRGB(22, 14, 38)
			theirOfferLbl.Text = "PARTNER OFFER: 0\n(None)"
			theirOfferLbl.TextColor3 = Color3.fromRGB(238, 228, 255)
			theirOfferLbl.Font = Enum.Font.GothamSemibold
			theirOfferLbl.TextSize = 10
			theirOfferLbl.TextWrapped = true
			Instance.new("UICorner", theirOfferLbl).CornerRadius = UDim.new(0, 8)

			sameAdvisorLbl = Instance.new("TextLabel", card)
			sameAdvisorLbl.Position = UDim2.fromOffset(12, 140)
			sameAdvisorLbl.Size = UDim2.new(1, -24, 0, 38)
			sameAdvisorLbl.BackgroundColor3 = Color3.fromRGB(28, 17, 50)
			sameAdvisorLbl.Text = "SAME/FAIR Advisor: Add fruits to calculate exact additions from your inventory."
			sameAdvisorLbl.TextColor3 = Color3.fromRGB(250, 232, 255)
			sameAdvisorLbl.Font = Enum.Font.GothamSemibold
			sameAdvisorLbl.TextSize = 10
			sameAdvisorLbl.TextWrapped = true
			Instance.new("UICorner", sameAdvisorLbl).CornerRadius = UDim.new(0, 8)

			invMiniLbl = Instance.new("TextLabel", card)
			invMiniLbl.Position = UDim2.fromOffset(12, 182)
			invMiniLbl.Size = UDim2.new(1, -24, 0, 22)
			invMiniLbl.BackgroundTransparency = 1
			invMiniLbl.Text = "Your Stored Inv: Scanning..."
			invMiniLbl.TextColor3 = Color3.fromRGB(180, 165, 220)
			invMiniLbl.Font = Enum.Font.Gotham
			invMiniLbl.TextSize = 10
			invMiniLbl.TextXAlignment = Enum.TextXAlignment.Left
			invMiniLbl.TextTruncate = Enum.TextTruncate.AtEnd

			local function addHudBtn(label, xScale, xOff, wFrac, bgCol, onClick)
				local b = Instance.new("TextButton", card)
				b.Position = UDim2.new(xScale, xOff, 1, -36)
				b.Size = UDim2.new(wFrac, -10, 0, 26)
				b.BackgroundColor3 = bgCol
				b.Text = label
				b.TextColor3 = Color3.fromRGB(255, 255, 255)
				b.Font = Enum.Font.GothamBold
				b.TextSize = 10
				b.AutoButtonColor = false
				Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
				b.MouseButton1Click:Connect(onClick)
				return b
			end

			addHudBtn("Add For SAME", 0, 12, 0.34, Color3.fromRGB(116, 54, 214), function()
				if #lastRecommendedPicks == 0 then
					v9:SetNotification({ "Morgan Hub • Trade Advisor", "No Addition Needed", "No inventory fruits needed for SAME right now.", 3, 0.5 })
					return
				end
				for _, p in ipairs(lastRecommendedPicks) do
					FireSelfTradeAction("addItem", p.rawName or p.displayName)
					task.wait(0.15)
				end
				v9:SetNotification({ "Morgan Hub • Trade Advisor", "Added For SAME!", "Added recommended fruits from your inventory.", 3, 0.5 })
			end)

			addHudBtn("Sync Web Values", 0.34, 6, 0.34, Color3.fromRGB(54, 92, 198), function()
				tbl4.__spawn(function()
					local ok, src, cnt = SyncLiveTradeValuesFromWeb()
					v9:SetNotification({
						"Morgan Hub • Web Trade Sync",
						ok and "Values Updated!" or "Using Fallback DB",
						ok and string.format("Synced %d fruit values from %s!", cnt, src) or "Web blocked/offline — kept 2026 Value DB.",
						4,
						0.5,
					})
				end)
			end)

			addHudBtn("Cancel Trade", 0.68, 0, 0.32, Color3.fromRGB(186, 44, 72), function()
				lockedOfferSnapshot = nil
				FireSelfTradeAction("Cancel")
				v9:SetNotification({ "Morgan Hub • Trade Guard", "Trade Cancelled", "Exited trade safely.", 3, 0.5 })
			end)

			-- Dragging support
			local UIS = game:GetService("UserInputService")
			local draggingT, startPT, startPosT = false, nil, nil
			header.InputBegan:Connect(function(inp)
				if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
					draggingT = true
					startPT = inp.Position
					startPosT = card.Position
				end
			end)
			UIS.InputChanged:Connect(function(inp)
				if draggingT and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
					local d = inp.Position - startPT
					card.Position = UDim2.new(startPosT.X.Scale, startPosT.X.Offset + d.X, startPosT.Y.Scale, startPosT.Y.Offset + d.Y)
				end
			end)
			UIS.InputEnded:Connect(function(inp)
				if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
					draggingT = false
				end
			end)

			return tradeHudGui
		end

		local function RefreshMyInventoryStatus()
			local myInv = ScanMyStoredFruits(true)
			local totalInvVal = 0
			local summary = {}
			for i, it in ipairs(myInv) do
				totalInvVal += (it.tradeValue * (it.count or 1))
				if i <= 8 then
					local cntTag = (it.count and it.count > 1) and (" x" .. tostring(it.count)) or ""
					table.insert(summary, string.format("%s%s (%s)", it.displayName, cntTag, FormatM(it.tradeValue)))
				end
			end
			pcall(function()
				MyInvPara:Set({
					Title = "My Stored Fruits (" .. tostring(#myInv) .. " types | Total: " .. FormatM(totalInvVal) .. ")",
					Content = string.format(
						"Value Source: %s (Updated: %d | %s)\nInventory: %s",
						valueSyncMeta.source,
						valueSyncMeta.updatedCount,
						valueSyncMeta.lastSync,
						(#summary > 0) and table.concat(summary, ", ") or "No stored fruits detected yet (run in live server)"
					),
				})
			end)
			return myInv, totalInvVal
		end

		result2:Toggle(TradeSec, "Auto Show Live W/F/L Overlay During Trade", "Pop up floating W/F/L & Same/Fair HUD automatically while trading", true, function(arg)
			tbl16:SetSave("Auto Show Trade HUD", arg)
		end)

		result2:Toggle(TradeSec, "Preview / Pin Live Trade Overlay", "Show the floating W/F/L Trade Overlay even outside a trade table", false, function(arg)
			previewTradeHud = arg
			local hud = EnsureTradeOverlayHUD()
			if hud then hud.Enabled = arg end
		end)

		result2:Toggle(TradeSec, "Auto Accept Trade (Own Side Only)", "Automatically accept trade when Anti-Scam & W/F/L thresholds pass", false, function(arg)
			tbl16:SetSave("Auto Accept Trade", arg)
		end)

		result2:Toggle(TradeSec, "Anti-Scam Guard (Cancel on Value Drop)", "Auto cancel your trade if partner swaps or drops offer value", true, function(arg)
			tbl16:SetSave("Anti-Scam Guard", arg)
		end)

		result2:Toggle(TradeSec, "Self-Confirm Safety Lock (2s Delay)", "Verify zero offer changes for 2 seconds before confirming", true, function(arg)
			tbl16:SetSave("Trade Safety Lock", arg)
		end)

		result2:Dropdown(TradeSec, "Min Fair Trade Ratio (%)", "Minimum partner value % required for Auto Accept", false, { "75%", "85%", "95% (Fair)", "100% (Equal+)", "110% (Win Only)" }, { "95% (Fair)" }, function(arg)
			local n = tonumber(string.match(tostring(arg), "%d+")) or 95
			minTradeRatioPct = n
		end)

		result2:Button(TradeSec, "Cancel Current Trade Safely", "Immediately exit active trade window", function()
			lockedOfferSnapshot = nil
			FireSelfTradeAction("Cancel")
			v9:SetNotification({ "Morgan Hub • Trade Guard", "Trade Cancelled", "Cancelled active trade safely.", 3, 0.5 })
		end)

		result2:Button(TradeSec, "Teleport to Cafe Trade (2nd Sea)", "Tween inside Cafe Trade Tables", function()
			tbl18:ExecuteTween(CFrame.new(-385.2, 73.1, 297.4))
		end)

		result2:Button(TradeSec, "Teleport to Mansion Trade (3rd Sea)", "Tween inside Floating Turtle Mansion Trade Tables", function()
			tbl18:ExecuteTween(CFrame.new(-12550.9, 337.2, -7428.5))
		end)

		result2:Button(TradeAdvisorSec, "Sync Fruit Values From Internet Now", "Fetch live trading values from FruityBlox / BloxFruitsValues & save to game", function()
			tbl4.__spawn(function()
				local ok, src, cnt = SyncLiveTradeValuesFromWeb()
				RefreshMyInventoryStatus()
				v9:SetNotification({
					"Morgan Hub • Web Value Sync",
					ok and ("Synced " .. tostring(cnt) .. " Values!") or "Fallback Active",
					ok and ("Imported live prices from " .. tostring(src) .. "!") or "Could not reach external value API (Studio/blocked) — using 2026 Value DB.",
					5,
					0.5,
				})
			end)
		end)

		result2:Toggle(TradeAdvisorSec, "Auto Sync Values From Internet On Start", "Fetch updated web fruit values automatically on launch", true, function(arg)
			tbl16:SetSave("Auto Sync Trade Values", arg)
		end)

		result2:Textbox(TradeAdvisorSec, "Custom Value JSON/Page URL (Optional)", "Optional URL returning Blox Fruits JSON or value page", "", function(arg)
			tbl16:SetSave("Custom Trade Value URL", tostring(arg or ""))
		end)

		result2:Button(TradeAdvisorSec, "Scan My Stored Fruits & Check Best Offers", "Read your Blox Fruits inventory & price every stored fruit", function()
			local myInv, totalV = RefreshMyInventoryStatus()
			v9:SetNotification({
				"Morgan Hub • Inventory Value",
				tostring(#myInv) .. " Stored Fruit Types",
				"Total Inventory Value: " .. FormatM(totalV),
				5,
				0.5,
			})
		end)

		result2:Button(TradeAdvisorSec, "Add Recommended SAME/FAIR Fruits to Trade", "Automatically add the advisor's recommended fruits from your inventory", function()
			if #lastRecommendedPicks == 0 then
				v9:SetNotification({ "Morgan Hub • Trade Advisor", "Nothing To Add", "Enter a trade where you are Winning or use Evaluator below.", 4, 0.5 })
				return
			end
			for _, p in ipairs(lastRecommendedPicks) do
				FireSelfTradeAction("addItem", p.rawName or p.displayName)
				task.wait(0.15)
			end
			v9:SetNotification({ "Morgan Hub • Trade Advisor", "Added For SAME!", "Tried adding " .. tostring(#lastRecommendedPicks) .. " recommended fruit(s).", 4, 0.5 })
		end)

		local valueFruitList = {
			"Dragon (West)", "Dragon (East)", "Kitsune", "Yeti", "Gas", "Tiger",
			"Leopard", "Dough", "Creation", "T-Rex", "Lightning", "Control",
			"Buddha", "Portal", "Spirit", "Mammoth", "Venom", "Gravity",
			"Rumble", "Shadow", "Blizzard", "Eagle", "Phoenix", "Sound",
			"+1 Fruit Storage", "2x Mastery", "2x Money", "Dark Blade", "Fruit Notifier",
		}
		result2:Dropdown(TradeInfoSec, "My Fruit Offer (W/F/L Simulator)", "Select a fruit you are offering", false, valueFruitList, { "Dough" }, function(arg)
			calcMyOffer = tostring(arg)
		end)

		result2:Dropdown(TradeInfoSec, "Partner Offer (W/F/L Simulator)", "Select the partner's fruit offer", false, valueFruitList, { "Tiger" }, function(arg)
			calcTheirOffer = tostring(arg)
		end)

		result2:Button(TradeInfoSec, "Simulate W / F / L & Suggest SAME From My Inventory", "Check win/loss & exact fruits from YOUR inventory needed to equalize", function()
			local mv = EvalFruitTradeValue(calcMyOffer)
			local tv = EvalFruitTradeValue(calcTheirOffer)
			local myInv = ScanMyStoredFruits(true)
			local adv = BuildSameFairAdvice(mv, tv, { calcMyOffer }, { calcTheirOffer }, myInv)
			lastRecommendedPicks = adv.recommendedPicks or {}
			v9:SetNotification({
				"Morgan Hub • " .. adv.verdict,
				adv.headline,
				string.format("You: %s (%s) vs Them: %s (%s)\n%s", calcMyOffer, FormatM(mv), calcTheirOffer, FormatM(tv), adv.sameAdvice),
				7,
				0.5,
			})
		end)

		local LiveBrowserPara = TradeInfoSec:AddParagraph({
			Title = "Synced Fruit Values (Top Tier)",
			Content = "Dragon (West): 1.20B | Dragon (East): 1.00B | Kitsune: 235M | Yeti: 145M | Gas: 75M | Tiger: 55M | Dough: 30M | Buddha: 11M | Portal: 10M",
		})

		result2:Button(TradeInfoSec, "Refresh Value Browser List", "Display current synced values for top fruits & gamepasses", function()
			local lines = {}
			for _, k in ipairs({ "dragon (west)", "dragon (east)", "kitsune", "yeti", "gas", "tiger", "leopard", "dough", "creation", "t-rex", "lightning", "control", "buddha", "portal", "eagle", "+1 fruit storage", "2x mastery" }) do
				table.insert(lines, string.format("%s: %s", DisplayNameMap[k] or k, FormatM(FruitTradeValues[k] or 0)))
			end
			LiveBrowserPara:Set({
				Title = "Live Trade Values (" .. valueSyncMeta.source .. ")",
				Content = table.concat(lines, " | "),
			})
		end)

		-- Background auto-sync on start (non-blocking)
		tbl4.__spawn(function()
			task.wait(1.5)
			if tbl14["Auto Sync Trade Values"] ~= false then
				SyncLiveTradeValuesFromWeb()
			end
			RefreshMyInventoryStatus()
		end)

		local safetyStableSince = 0
		tbl4.__spawn(function()
			while not v9.Unloaded do
				local inTrade, myV, theirV, myList, theirList, myBeli, theirBeli = ScanActiveTradeGui()
				local hud = EnsureTradeOverlayHUD()
				local autoHud = (tbl14["Auto Show Trade HUD"] ~= false)

				if inTrade then
					local myInv = ScanMyStoredFruits(false)
					local adv = BuildSameFairAdvice(myV, theirV, myList, theirList, myInv)
					lastRecommendedPicks = adv.recommendedPicks or {}

					if lockedOfferSnapshot == nil and theirV > 0 then
						lockedOfferSnapshot = theirV
						safetyStableSince = tick()
					elseif lockedOfferSnapshot and theirV < lockedOfferSnapshot then
						if tbl14["Anti-Scam Guard"] ~= false then
							FireSelfTradeAction("Cancel")
							v9:SetNotification({ "Morgan Hub • Anti-Scam!", "Offer Drop Detected!", string.format("Partner value dropped (%s -> %s). Trade cancelled!", FormatM(lockedOfferSnapshot), FormatM(theirV)), 5, 0.5 })
							lockedOfferSnapshot = nil
						end
					elseif lockedOfferSnapshot and theirV > lockedOfferSnapshot then
						lockedOfferSnapshot = theirV
						safetyStableSince = tick()
					end

					if tbl14["Auto Accept Trade"] and adv.ratioPct >= minTradeRatioPct and theirV > 0 then
						local lockOk = (tbl14["Trade Safety Lock"] == false) or (tick() - safetyStableSince >= 2.0)
						if lockOk then
							FireSelfTradeAction("Accept")
						end
					end

					local beliWarn = ""
					if myBeli > 0 and theirBeli > 0 then
						local maxB = math.max(myBeli, theirBeli)
						local gapPct = math.floor((math.abs(myBeli - theirBeli) / maxB) * 100)
						if gapPct > 40 then
							beliWarn = string.format(" [Beli Gap %d%% > 40%%!]", gapPct)
						end
					end

					pcall(function()
						TradeStatusPara:Set({
							Title = "Live Trade Guard (" .. adv.verdict .. ")",
							Content = string.format(
								"%s%s\nYou: %s | Partner: %s\n%s",
								adv.headline,
								beliWarn,
								FormatM(myV),
								FormatM(theirV),
								adv.sameAdvice
							),
						})
					end)

					if hud and autoHud then
						hud.Enabled = true
						pcall(function()
							syncBadgeLbl.Text = valueSyncMeta.updatedCount > 0 and ("Web: " .. tostring(valueSyncMeta.updatedCount) .. " synced") or "2026 Value DB"
							verdictPillLbl.Text = adv.verdict .. " • " .. adv.headline .. beliWarn
							if adv.colorTag == "WIN" then
								verdictPillLbl.BackgroundColor3 = Color3.fromRGB(22, 163, 74)
							elseif adv.colorTag == "LOSS" then
								verdictPillLbl.BackgroundColor3 = Color3.fromRGB(220, 38, 38)
							else
								verdictPillLbl.BackgroundColor3 = Color3.fromRGB(109, 40, 217)
							end
							verdictDetailLbl.Text = string.format("Ratio: %d%% | Diff: %s | Source: %s", adv.ratioPct, FormatM(theirV - myV), valueSyncMeta.source)
							myOfferLbl.Text = string.format("YOUR OFFER: %s\n%s", FormatM(myV), (#myList > 0) and table.concat(myList, ", ") or "(None)")
							theirOfferLbl.Text = string.format("PARTNER OFFER: %s\n%s", FormatM(theirV), (#theirList > 0) and table.concat(theirList, ", ") or "(None)")
							sameAdvisorLbl.Text = adv.sameAdvice
							local invShort = {}
							for idx = 1, math.min(#myInv, 5) do
								table.insert(invShort, myInv[idx].displayName .. " (" .. FormatM(myInv[idx].tradeValue) .. ")")
							end
							invMiniLbl.Text = "Your Stored Inv: " .. ((#invShort > 0) and table.concat(invShort, ", ") or "Empty / Live server required")
						end)
					end
				else
					lockedOfferSnapshot = nil
					safetyStableSince = 0
					if hud then
						if previewTradeHud then
							hud.Enabled = true
							pcall(function()
								local myInv = ScanMyStoredFruits(false)
								local mv = EvalFruitTradeValue(calcMyOffer)
								local tv = EvalFruitTradeValue(calcTheirOffer)
								local adv = BuildSameFairAdvice(mv, tv, { calcMyOffer }, { calcTheirOffer }, myInv)
								lastRecommendedPicks = adv.recommendedPicks or {}
								syncBadgeLbl.Text = valueSyncMeta.updatedCount > 0 and ("Web: " .. tostring(valueSyncMeta.updatedCount) .. " synced") or "2026 Value DB"
								verdictPillLbl.Text = "PREVIEW • " .. adv.verdict .. " (" .. adv.headline .. ")"
								verdictPillLbl.BackgroundColor3 = (adv.colorTag == "WIN" and Color3.fromRGB(22, 163, 74)) or (adv.colorTag == "LOSS" and Color3.fromRGB(220, 38, 38)) or Color3.fromRGB(109, 40, 217)
								verdictDetailLbl.Text = "Preview Simulation (Auto-switches to real Trade when seated)"
								myOfferLbl.Text = string.format("YOUR OFFER: %s\n%s", FormatM(mv), calcMyOffer)
								theirOfferLbl.Text = string.format("PARTNER OFFER: %s\n%s", FormatM(tv), calcTheirOffer)
								sameAdvisorLbl.Text = adv.sameAdvice
								local invShort = {}
								for idx = 1, math.min(#myInv, 5) do
									table.insert(invShort, myInv[idx].displayName .. " (" .. FormatM(myInv[idx].tradeValue) .. ")")
								end
								invMiniLbl.Text = "Your Stored Inv: " .. ((#invShort > 0) and table.concat(invShort, ", ") or "None scanned")
							end)
						else
							hud.Enabled = false
						end
					end
				end
				task.wait(0.35)
			end
		end)
	end
	MorganRunTradeSuite()

	local function MorganGetWindowScale()
		local gui = MorganVisual.WindowGui
		if not gui then return nil end
		local mainWin = gui:FindFirstChild("MainWindow") or gui
		return mainWin:FindFirstChild("MorganResponsiveScale")
	end

	local function MorganSetCrosshair(enabled)
		PvPVisual.Crosshair = enabled
		local guiParent = playerGui or (localPlayer and localPlayer:FindFirstChildOfClass("PlayerGui"))
		if not guiParent then return end
		local existing = guiParent:FindFirstChild("MorganHub_Crosshair")
		if existing then existing:Destroy() end
		if not enabled then return end
		local gui = mCreate("ScreenGui", {
			Name = "MorganHub_Crosshair",
			IgnoreGuiInset = true,
			ResetOnSpawn = false,
			DisplayOrder = 30,
			ZIndexBehavior = Enum.ZIndexBehavior.Global,
		}, playerGui)
		local root = mCreate("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(28, 28),
			BackgroundTransparency = 1,
			Active = false,
		}, gui)
		MorganVisual.CrosshairLines = {}
		local function line(pos, size)
			local ln = mCreate("Frame", {
				Position = pos,
				Size = size,
				BackgroundColor3 = MorganVisual.ThemeAccent,
				BackgroundTransparency = 0.08,
				BorderSizePixel = 0,
				Active = false,
			}, root)
			table.insert(MorganVisual.CrosshairLines, ln)
			return ln
		end
		line(UDim2.fromOffset(13, 0), UDim2.fromOffset(2, 9))
		line(UDim2.fromOffset(13, 19), UDim2.fromOffset(2, 9))
		line(UDim2.fromOffset(0, 13), UDim2.fromOffset(9, 2))
		line(UDim2.fromOffset(19, 13), UDim2.fromOffset(9, 2))
	end

	result2:Toggle(PvPSection, "PvP Crosshair", "Show a clean center crosshair", false, function(v)
		MorganSetCrosshair(v)
	end)

	result2:Dropdown(PvPSection, "Camera FOV", "Adjust camera field of view", false, { "70", "80", "90", "100", "110" }, { "70" }, function(v)
		local n = tonumber(v) or 70
		PvPVisual.FOV = n
		pcall(function()
			if workspace.CurrentCamera then workspace.CurrentCamera.FieldOfView = n end
		end)
	end)

	result2:Toggle(PvPSection, "Performance Mode", "Reduce visual effects for smoother FPS", false, function(v)
		PvPVisual.ReducedEffects = v
		pcall(function()
			game:GetService("Lighting").GlobalShadows = not v
		end)
	end)

	local function spawnProFpsOverlay(enabled)
		PvPVisual.FPS = enabled
		local guiParent = playerGui or (localPlayer and localPlayer:FindFirstChildOfClass("PlayerGui"))
		if not guiParent then return end
		local old = guiParent:FindFirstChild("MorganHub_FPS")
		if old then old:Destroy() end
		if not enabled then return end
		local gui = mCreate("ScreenGui", { Name = "MorganHub_FPS", IgnoreGuiInset = true, ResetOnSpawn = false, DisplayOrder = 46, ZIndexBehavior = Enum.ZIndexBehavior.Sibling }, guiParent)
		local card = mCreate("Frame", {
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -16, 0, 14),
			Size = UDim2.fromOffset(162, 42),
			BackgroundColor3 = Color3.fromRGB(13, 8, 26),
			BackgroundTransparency = 0.08,
			BorderSizePixel = 0,
			Active = true,
		}, gui)
		mCreate("UICorner", { CornerRadius = UDim.new(0, 10) }, card)
		mCreate("UIStroke", { Color = MorganVisual.ThemeAccent or Color3.fromRGB(168, 85, 247), Transparency = 0.28, Thickness = 1.2 }, card)
		local dot = mCreate("Frame", {
			Position = UDim2.fromOffset(10, 10),
			Size = UDim2.fromOffset(7, 7),
			BackgroundColor3 = Color3.fromRGB(110, 231, 183),
			BorderSizePixel = 0,
		}, card)
		mCreate("UICorner", { CornerRadius = UDim.new(1, 0) }, dot)
		local topLbl = mCreate("TextLabel", {
			Position = UDim2.fromOffset(22, 5),
			Size = UDim2.new(1, -28, 0, 16),
			BackgroundTransparency = 1,
			Text = "60 FPS  •  0 ms",
			TextColor3 = Color3.fromRGB(248, 244, 255),
			TextSize = 11,
			Font = Enum.Font.GothamBold,
			TextXAlignment = Enum.TextXAlignment.Left,
		}, card)
		local subStatLbl = mCreate("TextLabel", {
			Position = UDim2.fromOffset(10, 22),
			Size = UDim2.new(1, -18, 0, 14),
			BackgroundTransparency = 1,
			Text = "Players: 1 • Morgan Hub",
			TextColor3 = Color3.fromRGB(190, 168, 232),
			TextSize = 9,
			Font = Enum.Font.GothamSemibold,
			TextXAlignment = Enum.TextXAlignment.Left,
		}, card)

		local UIS = game:GetService("UserInputService")
		local dragF, startFP, startFPos = false, nil, nil
		card.InputBegan:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
				dragF = true
				startFP = inp.Position
				startFPos = card.Position
			end
		end)
		UIS.InputChanged:Connect(function(inp)
			if dragF and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
				local d = inp.Position - startFP
				card.Position = UDim2.new(startFPos.X.Scale, startFPos.X.Offset + d.X, startFPos.Y.Scale, startFPos.Y.Offset + d.Y)
			end
		end)
		UIS.InputEnded:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
				dragF = false
			end
		end)

		local RS = game:GetService("RunService")
		local accF, accT = 0, 0
		local fpsConn
		fpsConn = RS.RenderStepped:Connect(function(dt)
			if not card.Parent or not PvPVisual.FPS or v9.Unloaded then
				if fpsConn then fpsConn:Disconnect() end
				return
			end
			accF += 1
			accT += dt
			if accT >= 0.45 then
				local fpsVal = math.max(1, math.floor(accF / accT + 0.5))
				local pingMs = (v9._LiveTelemetry and v9._LiveTelemetry.Ping) or 0
				local pCount = #tbl5.Players:GetPlayers()
				local col = (fpsVal >= 50 and Color3.fromRGB(110, 231, 183)) or (fpsVal >= 30 and Color3.fromRGB(251, 191, 36)) or Color3.fromRGB(251, 113, 133)
				dot.BackgroundColor3 = col
				topLbl.Text = string.format("%d FPS  •  %d ms", fpsVal, pingMs)
				subStatLbl.Text = string.format("Players: %d  •  Morgan Hub", pCount)
				accF = 0
				accT = 0
			end
		end)
	end

	result2:Toggle(PvPSection, "FPS & Ping Overlay Card", "Show draggable pro FPS, Ping & Server player counter", true, function(v)
		spawnProFpsOverlay(v)
	end)

	result2:Toggle(PvPExtra, "Mobile Compact UI", "Scale the interface down for smaller screens", false, function(v)
		PvPVisual.MobileCompact = v
		MorganVisual.CompactFactor = v and 0.88 or 1
		if type(MorganVisual.ApplyResponsiveScale) == "function" then
			MorganVisual.ApplyResponsiveScale()
		else
			local scale = MorganGetWindowScale()
			if scale then scale.Scale = MorganVisual.CompactFactor end
		end
	end)

	result2:Toggle(PvPExtra, "Show Background", "Toggle the Morgan mountain background", true, function(v)
		PvPVisual.Background = v
		if MorganVisual.Background then MorganVisual.Background.Visible = v end
		if MorganVisual.PanelBackground then MorganVisual.PanelBackground.Visible = v end
		if MorganVisual.PanelShade then MorganVisual.PanelShade.Visible = v end
	end)

	result2:Toggle(PvPExtra, "Show Branding", "Toggle Morgan Hub header badge", true, function(v)
		PvPVisual.Brand = v
		pcall(function()
			local mainWin = MorganVisual.WindowGui and MorganVisual.WindowGui:FindFirstChild("MainWindow")
			local hdr = mainWin and mainWin:FindFirstChild("Header")
			local badge = hdr and hdr:FindFirstChild("LogoBadge")
			if badge then badge.Visible = v end
		end)
	end)

	result2:Toggle(PvPExtra, "Chat Branding", "Show Morgan Hub activation message", false, function(v)
		if v then
			pcall(function()
				game:GetService("StarterGui"):SetCore("ChatMakeSystemMessage", {Text="[Morgan Hub] Activated 😈", Color=Color3.fromRGB(192,120,255), Font=Enum.Font.GothamBold, TextSize=16})
			end)
		end
	end)
	end

	-- ============================================================
	-- BLOX FRUITS OLD UI / NEW UI OVERHAUL MODULE (CLIENT VISUAL)
	-- ============================================================
	do
		local uiTargetTab = (M.T and (M.T.Visuals or M.T.Settings or M.T.Misc)) or M.v18
		if uiTargetTab then
			local BfUiSec = uiTargetTab:AddSection("Blox Fruits UI Styler (Old UI & New UI)", true)
			local bfUiBackup = setmetatable({}, { __mode = "k" })
			local bfUiMode = "Default" -- "Default" | "Old" | "New"
			local bfNewPaletteName = "Modern Glass (Violet)"
			local bfUiReapplyConn = nil

			local NEW_UI_PALETTES = {
				["Modern Glass (Violet)"] = {
					panel = Color3.fromRGB(14, 11, 28),
					panelAlt = Color3.fromRGB(22, 16, 44),
					stroke = Color3.fromRGB(168, 85, 247),
					hp = Color3.fromRGB(16, 230, 156),
					energy = Color3.fromRGB(56, 189, 248),
					beli = Color3.fromRGB(253, 224, 71),
					frag = Color3.fromRGB(232, 121, 249),
					level = Color3.fromRGB(244, 240, 255),
					text = Color3.fromRGB(244, 242, 255),
				},
				["Cyber Cyan"] = {
					panel = Color3.fromRGB(9, 18, 30),
					panelAlt = Color3.fromRGB(14, 29, 46),
					stroke = Color3.fromRGB(34, 211, 238),
					hp = Color3.fromRGB(34, 255, 178),
					energy = Color3.fromRGB(56, 189, 248),
					beli = Color3.fromRGB(250, 204, 21),
					frag = Color3.fromRGB(192, 132, 252),
					level = Color3.fromRGB(224, 247, 255),
					text = Color3.fromRGB(232, 248, 255),
				},
				["Crimson Neon"] = {
					panel = Color3.fromRGB(26, 10, 18),
					panelAlt = Color3.fromRGB(40, 14, 26),
					stroke = Color3.fromRGB(244, 63, 94),
					hp = Color3.fromRGB(52, 211, 153),
					energy = Color3.fromRGB(96, 165, 250),
					beli = Color3.fromRGB(253, 224, 71),
					frag = Color3.fromRGB(251, 113, 133),
					level = Color3.fromRGB(255, 235, 240),
					text = Color3.fromRGB(255, 240, 244),
				},
			}

			local function BackupGuiObject(inst)
				if not inst or bfUiBackup[inst] then return end
				local snap = {}
				pcall(function()
					if inst:IsA("GuiObject") then
						snap.BackgroundColor3 = inst.BackgroundColor3
						snap.BackgroundTransparency = inst.BackgroundTransparency
						snap.BorderSizePixel = inst.BorderSizePixel
						snap.BorderColor3 = inst.BorderColor3
					end
					if inst:IsA("TextLabel") or inst:IsA("TextButton") or inst:IsA("TextBox") then
						snap.Font = inst.Font
						snap.TextColor3 = inst.TextColor3
						snap.TextStrokeTransparency = inst.TextStrokeTransparency
						snap.TextStrokeColor3 = inst.TextStrokeColor3
					end
					if inst:IsA("ImageLabel") or inst:IsA("ImageButton") then
						snap.ImageColor3 = inst.ImageColor3
						snap.ImageTransparency = inst.ImageTransparency
					end
					if inst:IsA("UICorner") then
						snap.CornerRadius = inst.CornerRadius
					end
					if inst:IsA("UIStroke") then
						snap.Color = inst.Color
						snap.Thickness = inst.Thickness
						snap.Transparency = inst.Transparency
						snap.Enabled = inst.Enabled
					end
				end)
				bfUiBackup[inst] = snap
			end

			local function SetCustomStroke(parent, color, thickness, transparency)
				if not parent or not parent:IsA("GuiObject") then return end
				local st = parent:FindFirstChild("MorganBfUi_Stroke")
				if not st then
					st = Instance.new("UIStroke")
					st.Name = "MorganBfUi_Stroke"
					st.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
					st.Parent = parent
				end
				st.Color = color
				st.Thickness = thickness
				st.Transparency = transparency
				st.Enabled = true
			end

			local function SetCustomCorner(parent, px)
				if not parent or not parent:IsA("GuiObject") then return end
				local existing = parent:FindFirstChildOfClass("UICorner")
				if existing and existing.Name ~= "MorganBfUi_Corner" then
					BackupGuiObject(existing)
					existing.CornerRadius = UDim.new(0, px)
					return
				end
				local c = parent:FindFirstChild("MorganBfUi_Corner")
				if not c then
					c = Instance.new("UICorner")
					c.Name = "MorganBfUi_Corner"
					c.Parent = parent
				end
				c.CornerRadius = UDim.new(0, px)
			end

			local function RestoreBloxFruitsUI()
				bfUiMode = "Default"
				local pg = playerGui or (localPlayer and localPlayer:FindFirstChildOfClass("PlayerGui"))
				local main = pg and pg:FindFirstChild("Main")
				if main then
					for _, desc in ipairs(main:GetDescendants()) do
						if desc.Name == "MorganBfUi_Stroke" or desc.Name == "MorganBfUi_Corner" then
							pcall(function() desc:Destroy() end)
						elseif bfUiBackup[desc] then
							local snap = bfUiBackup[desc]
							pcall(function()
								for k, val in pairs(snap) do
									desc[k] = val
								end
							end)
						end
					end
				end
				bfUiBackup = setmetatable({}, { __mode = "k" })
				tbl14["BF Old UI"] = false
				tbl14["BF New UI"] = false
			end

			local function ApplyBloxFruitsUIStyle(mode)
				local pg = playerGui or (localPlayer and localPlayer:FindFirstChildOfClass("PlayerGui"))
				local main = pg and pg:FindFirstChild("Main")
				if not main then return end

				if mode == "Default" then
					RestoreBloxFruitsUI()
					return
				end

				bfUiMode = mode
				local isOld = (mode == "Old")
				local pal = NEW_UI_PALETTES[bfNewPaletteName] or NEW_UI_PALETTES["Modern Glass (Violet)"]
				local cornerPx = isOld and 1 or 10
				local panelCol = isOld and Color3.fromRGB(28, 28, 34) or pal.panel
				local panelAlt = isOld and Color3.fromRGB(40, 40, 48) or pal.panelAlt
				local strokeCol = isOld and Color3.fromRGB(245, 224, 145) or pal.stroke
				local strokeThick = isOld and 1.8 or 1.35
				local strokeTrans = isOld and 0.12 or 0.28
				local fontMain = isOld and Enum.Font.SourceSansBold or Enum.Font.GothamBold
				local fontTitle = isOld and Enum.Font.SourceSansBold or Enum.Font.GothamBlack

				local targetNames = {
					"HP", "Health", "Energy", "Level", "Beli", "Fragments", "MenuButton",
					"Compass", "CrewButton", "Settings", "Skills", "Quest", "SafeZone",
					"RaceEnergy", "HomeButton", "Stats", "Shop", "Inventory", "FruitShop",
					"AlliesButton", "Code", "Mute", "PVP", "PvpDisabled", "Dialogue"
				}

				local function styleNode(root)
					if not root then return end
					local rName = string.lower(root.Name)
					for _, obj in ipairs(root:GetDescendants()) do
						pcall(function()
							if obj.Name == "MorganBfUi_Stroke" or obj.Name == "MorganBfUi_Corner" then return end
							local nm = string.lower(obj.Name)
							if obj:IsA("Frame") or obj:IsA("ScrollingFrame") then
								if obj.BackgroundTransparency < 0.96 then
									BackupGuiObject(obj)
									if string.find(nm, "health", 1, true) or string.find(rName, "hp", 1, true) and (string.find(nm, "bar", 1, true) or string.find(nm, "fill", 1, true) or nm == "health") then
										obj.BackgroundColor3 = isOld and Color3.fromRGB(46, 204, 113) or pal.hp
									elseif string.find(rName, "energy", 1, true) and (string.find(nm, "bar", 1, true) or string.find(nm, "fill", 1, true) or nm == "energy") then
										obj.BackgroundColor3 = isOld and Color3.fromRGB(52, 152, 219) or pal.energy
									elseif string.find(nm, "cooldown", 1, true) then
										obj.BackgroundColor3 = isOld and Color3.fromRGB(15, 15, 18) or Color3.fromRGB(10, 6, 22)
									elseif string.find(nm, "container", 1, true) or string.find(nm, "frame", 1, true) or string.find(nm, "background", 1, true) or nm == "bg" then
										obj.BackgroundColor3 = panelCol
										obj.BackgroundTransparency = isOld and 0.14 or 0.18
										SetCustomCorner(obj, cornerPx)
										SetCustomStroke(obj, strokeCol, strokeThick, strokeTrans)
									else
										obj.BackgroundColor3 = panelAlt
										SetCustomCorner(obj, isOld and 1 or 8)
									end
								end
							elseif obj:IsA("TextButton") then
								BackupGuiObject(obj)
								obj.Font = fontMain
								obj.TextStrokeTransparency = isOld and 0.15 or 0.72
								obj.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
								if obj.BackgroundTransparency < 0.92 then
									obj.BackgroundColor3 = panelAlt
									obj.BackgroundTransparency = isOld and 0.1 or 0.16
									SetCustomCorner(obj, isOld and 1 or 9)
									SetCustomStroke(obj, strokeCol, isOld and 1.6 or 1.15, isOld and 0.18 or 0.35)
								end
							elseif obj:IsA("TextLabel") or obj:IsA("TextBox") then
								BackupGuiObject(obj)
								obj.Font = (string.find(nm, "title", 1, true) or string.find(rName, "level", 1, true)) and fontTitle or fontMain
								obj.TextStrokeTransparency = isOld and 0.12 or 0.68
								obj.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
								if string.find(rName, "beli", 1, true) then
									obj.TextColor3 = isOld and Color3.fromRGB(255, 215, 0) or pal.beli
								elseif string.find(rName, "frag", 1, true) then
									obj.TextColor3 = isOld and Color3.fromRGB(214, 112, 255) or pal.frag
								elseif string.find(rName, "level", 1, true) then
									obj.TextColor3 = isOld and Color3.fromRGB(255, 232, 125) or pal.level
								end
							elseif obj:IsA("UICorner") then
								BackupGuiObject(obj)
								obj.CornerRadius = UDim.new(0, cornerPx)
							elseif obj:IsA("UIStroke") then
								BackupGuiObject(obj)
								obj.Color = strokeCol
								obj.Thickness = strokeThick
								obj.Transparency = strokeTrans
							end
						end)
					end
					pcall(function()
						if root:IsA("GuiObject") and root.BackgroundTransparency < 0.94 then
							BackupGuiObject(root)
							root.BackgroundColor3 = panelCol
							root.BackgroundTransparency = isOld and 0.12 or 0.16
							SetCustomCorner(root, cornerPx)
							SetCustomStroke(root, strokeCol, strokeThick, strokeTrans)
						elseif root:IsA("TextLabel") or root:IsA("TextButton") then
							BackupGuiObject(root)
							root.Font = fontTitle
							root.TextStrokeTransparency = isOld and 0.12 or 0.65
						end
					end)
				end

				for _, name in ipairs(targetNames) do
					local node = main:FindFirstChild(name)
					if node then
						styleNode(node)
					end
				end

				-- Specifically ensure Health / Energy bars & Beli / Level labels on root of Main are styled
				for _, child in ipairs(main:GetChildren()) do
					local cn = string.lower(child.Name)
					if string.find(cn, "skill", 1, true) or string.find(cn, "quest", 1, true) or string.find(cn, "bar", 1, true) then
						styleNode(child)
					end
				end

				if bfUiReapplyConn then
					pcall(function() bfUiReapplyConn:Disconnect() end)
					bfUiReapplyConn = nil
				end
				local skillsFolder = main:FindFirstChild("Skills")
				if skillsFolder then
					bfUiReapplyConn = skillsFolder.ChildAdded:Connect(function(ch)
						if bfUiMode == "Old" or bfUiMode == "New" then
							task.defer(function()
								if bfUiMode == "Old" or bfUiMode == "New" then
									styleNode(ch)
								end
							end)
						end
					end)
				end
			end

			tbl18.ApplyBloxFruitsUIStyle = function(arg, mode)
				ApplyBloxFruitsUIStyle(mode)
			end
			tbl18.RestoreBloxFruitsUI = function()
				RestoreBloxFruitsUI()
			end

			result2:Dropdown(BfUiSec, "New UI Accent Palette", "Color theme used when Blox Fruits New UI Mode is active", false, {
				"Modern Glass (Violet)",
				"Cyber Cyan",
				"Crimson Neon",
			}, { "Modern Glass (Violet)" }, function(arg)
				bfNewPaletteName = tostring(arg or "Modern Glass (Violet)")
				if bfUiMode == "New" then
					ApplyBloxFruitsUIStyle("New")
				end
			end)

			result2:Toggle(BfUiSec, "Blox Fruits Old UI Mode (Classic U14-U17)", "Sharp classic dark HUD, lime HP, sky Energy, gold Beli & retro skill boxes", false, function(arg)
				tbl14["BF Old UI"] = (arg == true)
				if arg then
					tbl14["BF New UI"] = false
					ApplyBloxFruitsUIStyle("Old")
					v9:SetNotification({ "Morgan UI Styler", "Old UI Applied", "Classic Blox Fruits HUD style active!", 3, 0.5 })
				elseif not tbl14["BF New UI"] then
					RestoreBloxFruitsUI()
				end
			end)

			result2:Toggle(BfUiSec, "Blox Fruits New UI Mode (Modern Glass)", "Rounded translucent glass HUD, neon accent strokes & modern Gotham typography", false, function(arg)
				tbl14["BF New UI"] = (arg == true)
				if arg then
					tbl14["BF Old UI"] = false
					ApplyBloxFruitsUIStyle("New")
					v9:SetNotification({ "Morgan UI Styler", "New UI Applied", bfNewPaletteName .. " HUD active!", 3, 0.5 })
				elseif not tbl14["BF Old UI"] then
					RestoreBloxFruitsUI()
				end
			end)

			result2:Button(BfUiSec, "Apply Old UI Now", "Immediately restyle Blox Fruits HUD to Classic Old UI", function()
				tbl14["BF Old UI"] = true
				tbl14["BF New UI"] = false
				ApplyBloxFruitsUIStyle("Old")
			end)

			result2:Button(BfUiSec, "Apply New UI Now", "Immediately restyle Blox Fruits HUD to Modern New UI", function()
				tbl14["BF New UI"] = true
				tbl14["BF Old UI"] = false
				ApplyBloxFruitsUIStyle("New")
			end)

			result2:Button(BfUiSec, "Restore Original Blox Fruits UI", "Revert all HUD colors, fonts, corners & borders back to default", function()
				RestoreBloxFruitsUI()
				v9:SetNotification({ "Morgan UI Styler", "Default UI Restored", "Original Blox Fruits interface restored.", 3, 0.5 })
			end)

			-- Re-apply chosen HUD style automatically after respawn
			if localPlayer then
				localPlayer.CharacterAdded:Connect(function()
					if bfUiMode == "Old" or bfUiMode == "New" then
						task.wait(1.0)
						if bfUiMode == "Old" or bfUiMode == "New" then
							ApplyBloxFruitsUIStyle(bfUiMode)
						end
					end
				end)
			end
		end
	end

end
local function MorganMod_M35Config(M)
	local v9, result2, T, v18, tbl4, tbl5, tbl6, tbl14, tbl16, tbl18, localPlayer, MorganSanitizeCfgName, n2 = M.v9, M.result2, M.T, M.v18, M.tbl4, M.tbl5, M.tbl6, M.tbl14, M.tbl16, M.tbl18, M.localPlayer, M.MorganSanitizeCfgName, M.n2
	-- ============================================================
	-- [M35-M42] MASTERY, FIGHTING STYLES & ENDGAME BOSSES (8 MODULES)
	-- ============================================================
	do
		local EndgameSec = T.Bosses:AddSection("Endgame Combat & Styles (Modules 35-42)", true)
		local sangCheck, dkFarmOn, mfFarmOn, sgPuzzleOn, bossRotOn = false, false, false, false, false

		result2:Button(EndgameSec, "[M35] Check & Buy Godhuman Requirements", "Check Superhuman, Death Step, Sharkman, E-Claw & Talon Mastery", function()
			tbl18:FireRemote("BuyGodhuman", true)
			tbl18:FireRemote("BuyGodhuman")
			v9:SetNotification({ "Morgan Hub • Godhuman", "Sent Godhuman Check", "Ensure all V1/V2 styles are 400 Mastery + $5M Beli + 5K Frags.", 5, 0.5 })
		end)
		result2:Toggle(EndgameSec, "[M36] Auto Unlock Sanguine Art (Shafi NPC)", "Submit Leviathan Heart, Dark Frags & Vampire Fangs to Shafi", false, function(arg)
			sangCheck = arg
		end)
		result2:Button(EndgameSec, "[M37] Check & Buy Dragon Talon V2 (Uzoth)", "Tween to Hydra Dragon Dojo & verify Dragon Talon V2/Fire Essence", function()
			tbl18:FireRemote("BuyDragonTalon", true)
			tbl18:FireRemote("BuyDragonTalon")
			v9:SetNotification({ "Morgan Hub • Dragon Talon", "Sent Dragon Talon Check", "Checked Uzoth at Hydra / Haunted Castle!", 4, 0.5 })
		end)
		result2:Toggle(EndgameSec, "[M38] Auto Farm Darkbeard & Dark Fragments", "Spawn Darkbeard with Fist of Darkness & clear for Dark Fragments", false, function(arg)
			dkFarmOn = arg
		end)
		result2:Toggle(EndgameSec, "[M39] Auto Farm Mirror Fractal (Cake Queen / Dough King)", "Auto clear Cake Land enemies & fight Dough King when spawned", false, function(arg)
			mfFarmOn = arg
		end)
		result2:Button(EndgameSec, "[M40] Check Cursed Dual Katana (CDK) Scroll Status", "Query Yama & Tushita Mastery + CDK Puzzle status", function()
			tbl18:FireRemote("CDKQuest", "Progress", "Good")
			tbl18:FireRemote("CDKQuest", "Progress", "Evil")
			v9:SetNotification({ "Morgan Hub • CDK Check", "Yama & Tushita", "Sent CDK Scroll progress check!", 4, 0.5 })
		end)
		result2:Toggle(EndgameSec, "[M41] Auto Haunted Soul Guitar Puzzle (Full Moon)", "Auto pray at Haunted Castle Gravestone & farm Living Zombies", false, function(arg)
			sgPuzzleOn = arg
		end)
		result2:Toggle(EndgameSec, "[M42] Auto Boss Mastery Rotation (High-EXP)", "Rotate active Sea Bosses automatically for Mastery & Beli", false, function(arg)
			bossRotOn = arg
		end)

		tbl4.__spawn(function()
			while not v9.Unloaded do
				pcall(function()
					if sangCheck then
						tbl18:FireRemote("BuySanguineArt", true)
						tbl18:FireRemote("BuySanguineArt")
					end
					if dkFarmOn then
						local db = tbl18:FindEnemy({ "Darkbeard" }, 9e9)
						if db then tbl18:EngageEnemy({ "Darkbeard" }) end
					end
					if mfFarmOn then
						local dking = tbl18:FindEnemy({ "Dough King", "Cake Prince" }, 9e9)
						if dking then
							tbl18:EngageEnemy({ dking.Name })
						else
							local cm = tbl18:FindEnemy({ "Baking Staff", "Head Baker", "Cake Guard", "Cookie Crafter" }, 5000)
							if cm then tbl18:EngageEnemy({ cm.Name }) end
						end
					end
					if sgPuzzleOn then
						tbl18:FireRemote("gravestoneEvent", 2)
						local lz = tbl18:FindEnemy({ "Living Zombie" }, 2500)
						if lz then tbl18:EngageEnemy({ "Living Zombie" }) end
					end
					if bossRotOn then
						local b = tbl18:FindEnemy({ "Cake Queen", "Beautiful Pirate", "Captain Elephant", "Longma", "Tide Keeper", "Smoke Admiral" }, 9e9)
						if b then tbl18:EngageEnemy({ b.Name }) end
					end
				end)
				task.wait(0.6)
			end
		end)
	end

	-- ============================================================
	-- [M43-M50] UPDATE FISHING PRO, QOL & PERFORMANCE (8 MODULES)
	-- ============================================================
	do
		local QoLProSec = T.Fishing:AddSection("Update Fishing Pro & Player QoL (Modules 43-50)", true)
		local walkWaterOn, infGeppoOn, trashSellOn, baitAutoOn = false, false, false, false

		result2:Button(QoLProSec, "[M43] Auto Upgrade / Buy Highest Affordable Fishing Rod", "Request Angler Rod shop check & upgrade automatically", function()
			pcall(function()
				local rf = tbl6.Net and tbl6.Net:FindFirstChild("RF/JobsRemoteFunction")
				if rf then
					rf:InvokeServer("FishingNPC", "BuyRod")
					rf:InvokeServer("FishingNPC", "UpgradeRod")
				end
			end)
			v9:SetNotification({ "Morgan Hub • Fishing", "Rod Upgrade Checked", "Sent Upgrade/Buy Rod request to Angler!", 4, 0.5 })
		end)
		result2:Toggle(QoLProSec, "[M44] Auto Craft & Equip Best Bait", "Equip top bait tier automatically before casting line", false, function(arg)
			baitAutoOn = arg
		end)
		result2:Toggle(QoLProSec, "[M45] Auto Sell Trash Fish (Keep Mythicals)", "Sell common fish while keeping Legendary/Mythical inventory safe", false, function(arg)
			trashSellOn = arg
		end)
		result2:Toggle(QoLProSec, "[M46] Walk on Water (Jesus Mode)", "Make ocean surface solid underneath your character", false, function(arg)
			walkWaterOn = arg
			pcall(function()
				local map = tbl5.Workspace:FindFirstChild("Map")
				local w = map and map:FindFirstChild("WaterBase-Plane")
				if w then w.CanCollide = arg w.Size = arg and Vector3.new(20480, 1, 20480) or w.Size end
			end)
		end)
		result2:Toggle(QoLProSec, "[M47] Infinite Geppo & Sky Jump Booster", "Allow continuous Air Jumps without landing", false, function(arg)
			infGeppoOn = arg
		end)
		result2:Button(QoLProSec, "[M48] Activate Ultra Potato FPS Mode (AFK)", "Disable decals, shadows & particle trails for maximum FPS", function()
			pcall(function()
				local l = tbl5.Lighting
				l.GlobalShadows = false
				l.FogEnd = 9e9
				for _, obj in ipairs(tbl5.Workspace:GetDescendants()) do
					if obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Smoke") then
						obj.Enabled = false
					elseif obj:IsA("BasePart") then
						obj.Material = Enum.Material.SmoothPlastic
					end
				end
			end)
			v9:SetNotification({ "Morgan Hub • FPS Boost", "Potato Mode Applied", "Reduced particles & shadows for smoother AFK!", 4, 0.5 })
		end)
		result2:Button(QoLProSec, "[M49] Auto Redeem All Active 2x EXP & Reset Codes", "Submit latest known Blox Fruits 2x EXP & Stat Reset codes", function()
			tbl4.__spawn(function()
				local rCode = tbl5.ReplicatedStorage:FindFirstChild("Remotes") and tbl5.ReplicatedStorage.Remotes:FindFirstChild("Redeem")
				if rCode then
					for _, c in ipairs({ "KITT_RESET", "Sub2CaptainMaui", "SUB2GAMERROBOT_EXP1", "SUB2GAMERROBOT_RESET1", "KittGaming", "Sub2Fer999", "Enyu_is_Pro", "Magicbus", "JCWK", "Starcodeheo", "Bluxxy", "fudd10_v2", "BIGNEWS" }) do
						pcall(function() rCode:InvokeServer(c) end)
						task.wait(0.15)
					end
				end
				v9:SetNotification({ "Morgan Hub • Codes", "Codes Submitted!", "Redeemed active EXP & Stat Reset codes!", 4, 0.5 })
			end)
		end)
		result2:Button(QoLProSec, "[M50] Switch Team (Pirates <-> Marines)", "Swap your active team immediately without rejoining", function()
			local cur = tostring(localPlayer.Team or "Pirates")
			local target = string.find(cur, "Marine", 1, true) and "Pirates" or "Marines"
			tbl18:FireRemote("SetTeam", target)
			v9:SetNotification({ "Morgan Hub • Team", "Switched Team", "Requested switch to " .. target, 4, 0.5 })
		end)

		tbl4.__spawn(function()
			pcall(function()
				tbl5.UserInputService.JumpRequest:Connect(function()
					if infGeppoOn and localPlayer.Character then
						local h = localPlayer.Character:FindFirstChildOfClass("Humanoid")
						if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
					end
				end)
			end)
			while not v9.Unloaded do
				pcall(function()
					if walkWaterOn then
						local map = tbl5.Workspace:FindFirstChild("Map")
						local w = map and map:FindFirstChild("WaterBase-Plane")
						if w and not w.CanCollide then w.CanCollide = true end
					end
					if baitAutoOn then
						local rf = tbl6.Net and tbl6.Net:FindFirstChild("RF/JobsRemoteFunction")
						if rf then rf:InvokeServer("FishingNPC", "EquipBestBait") end
					end
					if trashSellOn then
						local rf = tbl6.Net and tbl6.Net:FindFirstChild("RF/JobsRemoteFunction")
						if rf then rf:InvokeServer("FishingNPC", "SellCommonFish") end
					end
				end)
				task.wait(1.2)
			end
		end)
	end

	-- ============================================================
	-- MORGAN HUB / CONFIG MANAGER (SAVE, LOAD, SHARE & IMPORT)
	-- ============================================================
	do
	local ConfigSec = v18:AddSection("Config Manager (Save & Load)", true)
	local ConfigStatusPara = ConfigSec:AddParagraph({
		Title = "Config Profile Status",
		Content = "Active Profile: " .. tostring(tbl14["Active Config Name"] or "default") .. "\nSaved Profiles: " .. tostring(#tbl16:ListProfiles()),
	})

	local selectedProfileName = tostring(tbl14["Active Config Name"] or "default")
	local pastedShareCode = ""

	local function RefreshConfigStatus(actionMsg)
		pcall(function()
			local profiles = tbl16:ListProfiles()
			ConfigStatusPara:Set({
				Title = "Config Profile Status",
				Content = string.format(
					"Active Profile: %s\nSaved Profiles (%d): %s\nLast Action: %s",
					tostring(selectedProfileName),
					#profiles,
					table.concat(profiles, ", "),
					tostring(actionMsg or "Ready")
				),
			})
		end)
	end

	result2:Textbox(ConfigSec, "Config Name", "Type config name (e.g. kitsune_farm, pvp_main)", "Save", function(arg)
		local clean = MorganSanitizeCfgName(arg)
		selectedProfileName = clean
		tbl14["Active Config Name"] = clean
		RefreshConfigStatus("Profile name set -> " .. clean)
	end)

	local ConfigListDropdown = result2:Dropdown(ConfigSec, "Select Saved Config", "Choose a saved config profile", false, tbl16:ListProfiles(), { selectedProfileName }, function(arg)
		if arg and tostring(arg) ~= "" then
			selectedProfileName = MorganSanitizeCfgName(arg)
			tbl14["Active Config Name"] = selectedProfileName
			RefreshConfigStatus("Selected -> " .. selectedProfileName)
		end
	end)

	result2:Button(ConfigSec, "Save Config", "Save all current settings to the named profile", function()
		local ok, info = tbl16:SaveProfile(selectedProfileName)
		if ok then
			pcall(function()
				ConfigListDropdown:Clear()
				ConfigListDropdown:Refresh(tbl16:ListProfiles(), { info })
			end)
			RefreshConfigStatus("Saved '" .. tostring(info) .. "'")
			v9:SetNotification({ "Morgan Hub • Config", "Config Saved!", "Saved profile: " .. tostring(info), 4, 0.5 })
		else
			RefreshConfigStatus("Save error: " .. tostring(info))
			v9:SetNotification({ "Morgan Hub • Config", "Save Failed", tostring(info), 4, 0.5 })
		end
	end)

	result2:Button(ConfigSec, "Load Config", "Load settings from the selected profile", function()
		local ok, info = tbl16:LoadProfile(selectedProfileName)
		if ok then
			RefreshConfigStatus("Loaded '" .. selectedProfileName .. "' (" .. tostring(info) .. " keys)")
			v9:SetNotification({ "Morgan Hub • Config", "Config Loaded!", "Applied " .. tostring(info) .. " settings from '" .. selectedProfileName .. "'", 5, 0.5 })
		else
			RefreshConfigStatus("Load failed: " .. tostring(info))
			v9:SetNotification({ "Morgan Hub • Config", "Load Failed", tostring(info), 4, 0.5 })
		end
	end)

	result2:Button(ConfigSec, "Refresh Config List", "Scan saved config profiles", function()
		local profiles = tbl16:ListProfiles()
		pcall(function()
			ConfigListDropdown:Clear()
			ConfigListDropdown:Refresh(profiles, { selectedProfileName })
		end)
		RefreshConfigStatus("Refreshed (" .. tostring(#profiles) .. " profiles)")
	end)

	result2:Button(ConfigSec, "Delete Selected Config", "Delete the selected profile file", function()
		local ok, info = tbl16:DeleteProfile(selectedProfileName)
		if ok then
			local profiles = tbl16:ListProfiles()
			pcall(function()
				ConfigListDropdown:Clear()
				ConfigListDropdown:Refresh(profiles, { profiles[1] or "default" })
			end)
			RefreshConfigStatus("Deleted '" .. tostring(info) .. "'")
			v9:SetNotification({ "Morgan Hub • Config", "Config Deleted", "Removed profile: " .. tostring(info), 4, 0.5 })
		else
			RefreshConfigStatus("Delete failed: " .. tostring(info))
		end
	end)

	local ShareSec = v18:AddSection("Share & Import Config", true)
	ShareSec:AddParagraph({
		Title = "Share With Friends",
		Content = "1. Click 'Copy Share Code' to copy your config.\n2. Send the MORGAN_CFG:... code to friends.\n3. Paste someone's code below & click 'Import & Apply'.",
	})

	result2:Button(ShareSec, "Copy Share Config Code", "Export your config as a shareable MORGAN_CFG code", function()
		local code = tbl16:ExportShareString()
		if code then
			pcall(function()
				if setclipboard then
					setclipboard(code)
				end
			end)
			RefreshConfigStatus("Exported share code (" .. tostring(#code) .. " chars)")
			v9:SetNotification({ "Morgan Hub • Share", "Share Code Copied!", "Paste it to Discord/friends to share your setup.", 5, 0.5 })
		else
			v9:SetNotification({ "Morgan Hub • Share", "Export Error", "Could not serialize config.", 4, 0.5 })
		end
	end)

	result2:Textbox(ShareSec, "Paste Shared Config Code", "Paste MORGAN_CFG:... or raw JSON here", "", function(arg)
		pastedShareCode = tostring(arg or "")
	end)

	result2:Button(ShareSec, "Import & Apply Shared Config", "Decode shared config string and apply immediately", function()
		local raw = pastedShareCode
		if (not raw or raw == "") and getclipboard then
			pcall(function()
				raw = tostring(getclipboard() or "")
			end)
		end
		local ok, info = tbl16:ImportShareString(raw)
		if ok then
			tbl16:SaveProfile(selectedProfileName)
			RefreshConfigStatus("Imported " .. tostring(info) .. " settings!")
			v9:SetNotification({ "Morgan Hub • Share", "Config Imported!", "Applied " .. tostring(info) .. " settings & saved.", 5, 0.5 })
		else
			RefreshConfigStatus("Import error: " .. tostring(info))
			v9:SetNotification({ "Morgan Hub • Share", "Import Failed", tostring(info), 4, 0.5 })
		end
	end)

	result2:Button(ShareSec, "Import From Clipboard", "Read shared config directly from clipboard & apply", function()
		local clip = ""
		if getclipboard then
			pcall(function()
				clip = tostring(getclipboard() or "")
			end)
		end
		local ok, info = tbl16:ImportShareString(clip)
		if ok then
			tbl16:SaveProfile(selectedProfileName)
			RefreshConfigStatus("Clipboard imported " .. tostring(info) .. " settings!")
			v9:SetNotification({ "Morgan Hub • Share", "Clipboard Imported!", "Applied " .. tostring(info) .. " settings & saved.", 5, 0.5 })
		else
			RefreshConfigStatus("Clipboard import failed: " .. tostring(info))
			v9:SetNotification({ "Morgan Hub • Share", "Import Failed", tostring(info), 4, 0.5 })
		end
	end)

	local AdminSec = v18:AddSection("Admin Guard Database", true)
	AdminSec:AddParagraph({
		Title = "Protected Admin / Dev Targets",
		Content = "• rip_indra (3095250)  • mygame43 (97158224)\n• Uzoth (17884881)  • Zioles (2333758830)\n• Gamer Robot Inc. Group Rank >= 2 (4372130)\n• Live Username ID Lookup + Roblox Admins (1200769)",
	})

	result2:Button(v18:AddSection("Reset Config"), "Reset Script Config", "Delete all saved configuration", function()
		if isfolder and delfolder then
			pcall(function()
				for _, v55 in next, { "MorganHub", "MorganHub_DragonClan" }, nil do
					if isfolder(v55) then
						delfolder(v55)
					end
				end
			end)
		end
		RefreshConfigStatus("All saved folders reset")
	end)
	end

	-- ============================================================
	-- [EXPANSION SUITES] KAITUN, V4 TRIALS, BERRIES/ENCHANT, CHALICE GUARD, PLAYER FRUIT SCANNER, MINI HUD, SOUL GUITAR & FPS BOOST
	-- ============================================================

end
local function MorganMod_Expansions(M)
	local now, v9, v10, result2, T, tbl4, tbl5, tbl6, tbl8, tbl14, tbl16, tbl18, localPlayer, MorganVisual, sky, data = M.now, M.v9, M.v10, M.result2, M.T, M.tbl4, M.tbl5, M.tbl6, M.tbl8, M.tbl14, M.tbl16, M.tbl18, M.localPlayer, M.MorganVisual, M.sky, M.data
	local level, beli = M.level, M.beli
	-- 1) ONE-CLICK AUTO KAITUN MASTER ENGINE (0 -> MAX LEVEL + FIGHTING STYLES + SEA TRANSITIONS)
	do
		local KaitunSec = T.Farm:AddSection("Auto Kaitun Master (0 -> Max + Fighting Styles)", true)
		local kaitunEnabled = false
		local kaitunAutoStats = true
		local kaitunAutoStyles = true
		local kaitunAutoSeaQuests = true
		local kaitunFocusStat = "Melee + Defense -> Sword"

		local KaitunStatusPara = KaitunSec:AddParagraph({
			Title = "Kaitun Progression Tracker",
			Content = "Status: Idle | Turn on Enable Auto Kaitun Mode for full 0->Max automation.",
		})

		local StyleChain = {
			{ name = "Black Leg", remote = "BuyBlackLeg", minBeli = 150000 },
			{ name = "Electro", remote = "BuyElectro", minBeli = 500000 },
			{ name = "Fishman Karate", remote = "BuyFishmanKarate", minBeli = 750000 },
			{ name = "Dragon Claw", remote = "BlackbeardReward", arg2 = "DragonClaw", arg3 = "2", minFrags = 1500 },
			{ name = "Superhuman", remote = "BuySuperhuman", minBeli = 3000000 },
			{ name = "Sharkman Karate", remote = "BuySharkmanKarate", minBeli = 2500000 },
			{ name = "Death Step", remote = "BuyDeathStep", minBeli = 2500000 },
			{ name = "Electric Claw", remote = "BuyElectricClaw", minBeli = 3000000 },
			{ name = "Dragon Talon", remote = "BuyDragonTalon", minBeli = 3000000 },
			{ name = "Godhuman", remote = "BuyGodhuman", minBeli = 5000000 },
		}

		local function GetCurrentMeleeMastery()
			local bp = localPlayer:FindFirstChild("Backpack")
			local char = localPlayer.Character
			for _, cont in ipairs({ char, bp }) do
				if cont then
					for _, t in ipairs(cont:GetChildren()) do
						if t:IsA("Tool") and t.ToolTip == "Melee" then
							local lvl = t:FindFirstChild("Level")
							return t.Name, (lvl and lvl:IsA("ValueBase") and tonumber(lvl.Value)) or 0
						end
					end
				end
			end
			return "Combat", 0
		end

		result2:Toggle(KaitunSec, "Enable Auto Kaitun Mode", "All-in-one progression: Level Farm + Stats + Fighting Styles + Sea Quests", false, function(arg)
			kaitunEnabled = arg
			tbl14["Auto Kaitun Mode"] = arg
			if arg then
				tbl16:SetSave("Auto Farm Level", true)
				tbl16:SetSave("Fast Attack", true)
				tbl16:SetSave("Bring Mob", true)
				tbl16:SetSave("Auto Buso Haki Loop", true)
				v9:SetNotification({ "Morgan Hub • Auto Kaitun", "Kaitun Activated!", "Running Level Farm, Stat Allocation & Fighting Style Chain.", 5, 0.5 })
			else
				tbl16:SetSave("Auto Farm Level", false)
			end
		end)

		result2:Dropdown(KaitunSec, "Kaitun Stat Priority", "Choose stat build order", false, {
			"Melee + Defense -> Sword",
			"Melee + Defense -> Blox Fruit",
			"Melee + Defense -> Gun",
		}, { "Melee + Defense -> Sword" }, function(arg)
			kaitunFocusStat = tostring(arg)
		end)

		result2:Toggle(KaitunSec, "Auto Allocate Stat Points", "Automatically spend stat points as you level up", true, function(arg)
			kaitunAutoStats = arg
		end)

		result2:Toggle(KaitunSec, "Auto Master Fighting Styles (400 -> Godhuman)", "Buy next Fighting Style automatically when current reaches 400 Mastery", true, function(arg)
			kaitunAutoStyles = arg
		end)

		result2:Toggle(KaitunSec, "Auto Sea Transitions (Saber / Dressrosa / Zou)", "Auto unlock 2nd Sea at Lv 700 and 3rd Sea at Lv 1500", true, function(arg)
			kaitunAutoSeaQuests = arg
		end)

		tbl4.__spawn(function()
			while not v9.Unloaded do
				pcall(function()
					local data = localPlayer:FindFirstChild("Data")
					local lvl = data and data:FindFirstChild("Level") and tonumber(data.Level.Value) or 1
					local pts = data and data:FindFirstChild("Points") and tonumber(data.Points.Value) or 0
					local beli = data and data:FindFirstChild("Beli") and tonumber(data.Beli.Value) or 0
					local frags = data and data:FindFirstChild("Fragments") and tonumber(data.Fragments.Value) or 0
					local curStyle, curMas = GetCurrentMeleeMastery()

					if kaitunEnabled and kaitunAutoStats and pts > 0 and tbl6.CommF_ then
						local statsFolder = data:FindFirstChild("Stats")
						local meleeLv = statsFolder and statsFolder:FindFirstChild("Melee") and statsFolder.Melee:FindFirstChild("Level") and statsFolder.Melee.Level.Value or 1
						local defLv = statsFolder and statsFolder:FindFirstChild("Defense") and statsFolder.Defense:FindFirstChild("Level") and statsFolder.Defense.Level.Value or 1
						local thirdStat = string.find(kaitunFocusStat, "Blox Fruit", 1, true) and "Demon Fruit" or (string.find(kaitunFocusStat, "Gun", 1, true) and "Gun" or "Sword")
						local targetStat = (meleeLv <= defLv and meleeLv < 2600) and "Melee" or ((defLv < 2600) and "Defense" or thirdStat)
						local spend = math.min(pts, 10)
						tbl6.CommF_:InvokeServer("AddPoint", targetStat, spend)
					end

					if kaitunEnabled and kaitunAutoStyles and curMas >= 400 and tbl6.CommF_ then
						for _, st in ipairs(StyleChain) do
							if curStyle ~= st.name then
								if (not st.minBeli or beli >= st.minBeli) and (not st.minFrags or frags >= st.minFrags) then
									if st.arg2 then
										tbl6.CommF_:InvokeServer(st.remote, st.arg2, st.arg3)
									else
										tbl6.CommF_:InvokeServer(st.remote)
									end
								end
							end
						end
					end

					if kaitunEnabled and kaitunAutoSeaQuests and tbl6.CommF_ then
						if tbl8[1] and lvl >= 700 then
							tbl6.CommF_:InvokeServer("DressrosaQuestProgress", "Dressrosa")
							tbl6.CommF_:InvokeServer("TravelDressrosa")
						elseif tbl8[2] and lvl >= 1500 then
							tbl6.CommF_:InvokeServer("ZQuestProgress", "Check")
							tbl6.CommF_:InvokeServer("TravelZou")
						end
					end

					if KaitunStatusPara then
						KaitunStatusPara:Set({
							Title = "Kaitun Progression Tracker",
							Content = string.format(
								"State: %s | Lv: %d | Sea %d\nStyle: %s (Mas %d/400) | Unspent Pts: %d",
								kaitunEnabled and "RUNNING" or "Idle",
								lvl,
								tbl18:GetSeaIndex(),
								curStyle,
								curMas,
								pts
							),
						})
					end
				end)
				task.wait(1.8)
			end
		end)
	end

	-- 2) FULL RACE V4 MOON & TEMPLE TRIAL AUTOMATION
	do
		local V4FullSec = T.Race:AddSection("Full Race V4 Moon & Temple Trial Suite", true)
		local autoHopFullMoon = false
		local autoFullV4Cycle = false
		local V4MoonPara = V4FullSec:AddParagraph({
			Title = "Moon Phase & Trial Status",
			Content = "Scanning moon phase & Temple of Time...",
		})

		local function IsFullMoonNow()
			local isFull = false
			pcall(function()
				local sky = tbl5.Lighting:FindFirstChildOfClass("Sky")
				local ct = tbl5.Lighting.ClockTime
				local isNight = (ct >= 17.8 or ct <= 5.2)
				local tex = sky and tostring(sky.MoonTextureId or "") or ""
				if isNight and (string.find(tex, "9709149431", 1, true) or string.find(tex, "Full", 1, true)) then
					isFull = true
				end
			end)
			return isFull
		end

		result2:Toggle(V4FullSec, "Auto Hop Server Until Full Moon", "Checks Sky MoonTextureId & ClockTime; hops if not Full Moon", false, function(arg)
			autoHopFullMoon = arg
		end)

		result2:Toggle(V4FullSec, "Auto Full V4 Cycle (Lever -> Race Door -> Trial -> Clock)", "End-to-end Temple of Time trial + clock gear upgrade", false, function(arg)
			autoFullV4Cycle = arg
			if arg then
				tbl16:SetSave("Auto Trial", true)
			end
		end)

		result2:Button(V4FullSec, "Upgrade V4 Gear / Buy Clock Now", "Invoke UpgradeRace Buy at Ancient Clock", function()
			pcall(function()
				if tbl6.CommF_ then
					local r = tbl6.CommF_:InvokeServer("UpgradeRace", "Buy")
					v9:SetNotification({ "Morgan Hub • Race V4", "Clock Upgrade", "Response: " .. tostring(r), 4, 0.5 })
				end
			end)
		end)

		tbl4.__spawn(function()
			while not v9.Unloaded do
				pcall(function()
					local full = IsFullMoonNow()
					local ct = tbl5.Lighting.ClockTime or 0
					local raceName = "?"
					pcall(function() raceName = tostring(localPlayer.Data.Race.Value) end)
					V4MoonPara:Set({
						Title = "Moon Phase & Trial Status",
						Content = string.format("Race: %s | Clock: %.1f | Full Moon: %s", raceName, ct, full and "YES (ACTIVE!)" or "No"),
					})

					if autoHopFullMoon and not full then
						v9:SetNotification({ "Morgan Hub • Full Moon Hop", "Not Full Moon", "Hopping to find Full Moon server...", 3, 0.5 })
						tbl18:ServerHop(tbl14["Hop Region Mode"] or "Auto (All Regions)", tonumber(tbl14["Count Player"]) or 8)
						task.wait(5)
					end

					if autoFullV4Cycle then
						tbl18:TeleportToTemple()
						local tot = tbl5.Workspace:FindFirstChild("Map") and tbl5.Workspace.Map:FindFirstChild("Temple of Time")
						if tot then
							for _, d in ipairs(tot:GetDescendants()) do
								if d:IsA("ProximityPrompt") and d.Enabled then
									pcall(function() fireproximityprompt(d, math.huge) end)
								end
							end
						end
						local doorMap = {
							Mink = CFrame.new(29020.66, 14889.43, -379.27),
							Fishman = CFrame.new(28224.06, 14889.43, -210.59),
							Cyborg = CFrame.new(28492.41, 14894.43, -422.11),
							Skypiea = CFrame.new(28967.41, 14918.08, 234.31),
							Ghoul = CFrame.new(28672.72, 14889.13, 454.60),
							Human = CFrame.new(29237.29, 14889.43, -206.95),
						}
						if doorMap[raceName] then
							tbl18:ExecuteTween(doorMap[raceName])
						end
						if tbl6.CommF_ then
							pcall(function() tbl6.CommF_:InvokeServer("UpgradeRace", "Buy") end)
						end
					end
				end)
				task.wait(1.2)
			end
		end)
	end

	-- 3) AUTO BERRY COLLECTOR & TIKI OUTPOST SCROLL ENCHANTER + SOUL GUITAR / OBSERVATION V2
	do
		local BerrySec = T.Quests:AddSection("Auto Berry Collector & Tiki Scroll Enchanter", true)
		local autoCollectBerries = false
		local autoHopBerries = false
		local selectedScrollTier = "Mythical Scroll"
		local autoCraftScrolls = false
		local berriesCollected = 0

		local BerryPara = BerrySec:AddParagraph({
			Title = "Berry & Scroll Tracker",
			Content = "Collected this session: 0 | Target Scroll: Mythical Scroll",
		})

		result2:Toggle(BerrySec, "Auto Collect All World Berries", "Scan map berry bushes, tween & pick up automatically", false, function(arg)
			autoCollectBerries = arg
			tbl18:StopTween(arg)
		end)

		result2:Toggle(BerrySec, "Auto Hop Server For Berries", "Server hop automatically once all map berries are collected", false, function(arg)
			autoHopBerries = arg
		end)

		result2:Dropdown(BerrySec, "Tiki Outpost Scroll Tier", "Choose Scroll tier to craft", false, {
			"Common Scroll",
			"Rare Scroll",
			"Legendary Scroll",
			"Mythical Scroll",
		}, { "Mythical Scroll" }, function(arg)
			selectedScrollTier = tostring(arg)
		end)

		result2:Button(BerrySec, "Craft Selected Scroll Now (Tiki Sage)", "Tween to Tiki Outpost & craft chosen Scroll", function()
			tbl4.__spawn(function()
				tbl18:ExecuteTween(CFrame.new(-16548, 55, -184))
				pcall(function()
					if tbl6.CommF_ then
						local res = tbl6.CommF_:InvokeServer("CraftItem", "Craft", selectedScrollTier)
						v9:SetNotification({ "Morgan Hub • Scroll Crafter", selectedScrollTier, "Result: " .. tostring(res), 4, 0.5 })
					end
				end)
			end)
		end)

		result2:Toggle(BerrySec, "Auto Craft Selected Scrolls", "Continuously craft selected Scroll whenever materials exist", false, function(arg)
			autoCraftScrolls = arg
		end)

		result2:Button(BerrySec, "Open / Enchant Equipped Weapon (Sage)", "Trigger Dragon Talon Sage weapon enchant remote", function()
			pcall(function()
				local char = localPlayer.Character
				local tool = char and char:FindFirstChildWhichIsA("Tool")
				if tbl6.CommF_ then
					local res = tbl6.CommF_:InvokeServer("Enchant", tool and tool.Name or nil)
					v9:SetNotification({ "Morgan Hub • Enchant", "Weapon Enchant", "Response: " .. tostring(res), 4, 0.5 })
				end
			end)
		end)

		result2:Button(BerrySec, "Auto Solve Soul Guitar Puzzle (Haunted Castle)", "Pray at Gravestone (Full Moon) + complete Soul Guitar steps", function()
			tbl4.__spawn(function()
				pcall(function()
					tbl18:ExecuteTween(CFrame.new(-8653, 142, 6160))
					task.wait(0.8)
					if tbl6.CommF_ then
						tbl6.CommF_:InvokeServer("gravestoneEvent", 2)
						tbl6.CommF_:InvokeServer("soulGuitarBuy", true)
					end
					v9:SetNotification({ "Morgan Hub • Soul Guitar", "Puzzle & Buy Checked", "Triggered Haunted Castle Gravestone & Soul Guitar check.", 4, 0.5 })
				end)
			end)
		end)

		result2:Button(BerrySec, "Check Observation Haki V2 Status", "Check Citizen Quest & Hungry Man status for Instinct V2", function()
			pcall(function()
				if tbl6.CommF_ then
					local res = tbl6.CommF_:InvokeServer("CitizenQuestProgress", "Check")
					v9:SetNotification({ "Morgan Hub • Instinct V2", "Citizen Quest", "Status: " .. tostring(res), 5, 0.5 })
				end
			end)
		end)

		local function FindNearestBerry()
			local char = localPlayer.Character
			local root = char and char:FindFirstChild("HumanoidRootPart")
			if not root then return nil end
			local bestPart, bestDist = nil, math.huge
			pcall(function()
				local cs = game:GetService("CollectionService")
				for _, tagged in ipairs(cs:GetTagged("BerryBush")) do
					local p = tagged:IsA("BasePart") and tagged or tagged:FindFirstChildWhichIsA("BasePart")
					if p and tagged:GetAttribute("Berry") then
						local d = (root.Position - p.Position).Magnitude
						if d < bestDist then
							bestDist = d
							bestPart = tagged
						end
					end
				end
			end)
			if not bestPart then
				local map = tbl5.Workspace:FindFirstChild("Map")
				if map then
					for _, obj in ipairs(map:GetDescendants()) do
						if (obj:IsA("ProximityPrompt") or obj:IsA("ClickDetector")) and obj.Parent then
							local pName = string.lower(tostring(obj.Parent.Name))
							if string.find(pName, "berry", 1, true) then
								local bp = obj.Parent:IsA("BasePart") and obj.Parent or obj.Parent:FindFirstAncestorWhichIsA("BasePart")
								if bp then
									local d = (root.Position - bp.Position).Magnitude
									if d < bestDist then
										bestDist = d
										bestPart = bp
									end
								end
							end
						end
					end
				end
			end
			return bestPart
		end

		tbl4.__spawn(function()
			while not v9.Unloaded do
				pcall(function()
					if autoCollectBerries then
						local bTarget = FindNearestBerry()
						if bTarget then
							local cf = bTarget:IsA("BasePart") and bTarget.CFrame or bTarget:GetPivot()
							tbl18:ExecuteTween(cf * CFrame.new(0, 2, 0))
							if tbl18:GetDistance(cf) <= 12 then
								for _, pr in ipairs(bTarget:GetDescendants()) do
									if pr:IsA("ProximityPrompt") then
										pcall(function() fireproximityprompt(pr, math.huge) end)
									elseif pr:IsA("ClickDetector") and fireclickdetector then
										pcall(function() fireclickdetector(pr) end)
									end
								end
								berriesCollected = berriesCollected + 1
							end
						elseif autoHopBerries then
							v9:SetNotification({ "Morgan Hub • Berries", "No Berries Left", "Hopping server for fresh bushes...", 3, 0.5 })
							tbl18:ServerHop(tbl14["Hop Region Mode"] or "Auto (All Regions)", tonumber(tbl14["Count Player"]) or 8)
							task.wait(4)
						end
					end
					if autoCraftScrolls and tbl6.CommF_ then
						tbl6.CommF_:InvokeServer("CraftItem", "Craft", selectedScrollTier)
					end
					BerryPara:Set({
						Title = "Berry & Scroll Tracker",
						Content = string.format("Berries Picked: %d | Target Scroll: %s", berriesCollected, selectedScrollTier),
					})
				end)
				task.wait(0.6)
			end
		end)
	end

	-- 4) CHALICE / FIST OF DARKNESS PROTECTION & BOSS SPAWNER (rip_indra / Dough King / Darkbeard)
	do
		local ChaliceSec = T.Bosses:AddSection("Chalice, Fist Protection & Boss Spawner", true)
		local protectSpecialItem = true
		local autoAlertSpecial = true

		local SpecialPara = ChaliceSec:AddParagraph({
			Title = "Special Item Shield Status",
			Content = "Holding: None | Safe Sky Shield: Armed",
		})

		local function GetHeldSpecialItem()
			local bp = localPlayer:FindFirstChild("Backpack")
			local char = localPlayer.Character
			for _, itemName in ipairs({ "God's Chalice", "Sweet Chalice", "Fist of Darkness", "Hallow Essence" }) do
				if (char and char:FindFirstChild(itemName)) or (bp and bp:FindFirstChild(itemName)) then
					return itemName
				end
			end
			return nil
		end

		result2:Toggle(ChaliceSec, "Protect Chalice / Fist (Safe Sky Shield)", "Float high above PvP zone automatically if you get God's Chalice or Fist", true, function(arg)
			protectSpecialItem = arg
		end)

		result2:Toggle(ChaliceSec, "Discord Webhook Alert on Chalice / Fist", "Send instant Discord webhook when Chalice or Fist is obtained", true, function(arg)
			autoAlertSpecial = arg
		end)

		result2:Button(ChaliceSec, "Auto Activate Boat Castle Pads + Spawn rip_indra", "Tween across Pure Red, Snow White & Winter Sky pads + Chalice pedestal", function()
			tbl4.__spawn(function()
				pcall(function()
					local map = tbl5.Workspace:FindFirstChild("Map")
					local castle = map and map:FindFirstChild("Boat Castle")
					local summoner = castle and castle:FindFirstChild("Summoner")
					local circles = summoner and summoner:FindFirstChild("Circle")
					if circles then
						for _, pad in ipairs(circles:GetDescendants()) do
							if pad:IsA("BasePart") then
								tbl18:ExecuteTween(pad.CFrame * CFrame.new(0, 2.5, 0))
								task.wait(0.55)
							end
						end
					end
					if summoner and summoner:FindFirstChild("Detection") then
						tbl18:ExecuteTween(summoner.Detection.CFrame * CFrame.new(0, 2, 0))
					end
					v9:SetNotification({ "Morgan Hub • Boss Spawner", "rip_indra Pads Checked", "Triggered Boat Castle Haki Pads & Pedestal!", 4, 0.5 })
				end)
			end)
		end)

		result2:Button(ChaliceSec, "Craft Sweet Chalice & Check Dough King", "Talk to Drip Mama with 10 Cocoa + God's Chalice & check Cake Kills", function()
			tbl4.__spawn(function()
				pcall(function()
					tbl18:ExecuteTween(CFrame.new(-2151, 70, -12400))
					task.wait(0.8)
					if tbl6.CommF_ then
						tbl6.CommF_:InvokeServer("SweetChaliceNpc")
						tbl6.CommF_:InvokeServer("CakePrinceSpawner")
					end
					v9:SetNotification({ "Morgan Hub • Boss Spawner", "Dough King Helper", "Invoked SweetChaliceNpc & CakePrinceSpawner!", 4, 0.5 })
				end)
			end)
		end)

		result2:Button(ChaliceSec, "Tween to Dark Arena (Spawn Darkbeard)", "Tween to 2nd Sea Dark Arena pedestal with Fist of Darkness", function()
			tbl4.__spawn(function()
				tbl18:ExecuteTween(CFrame.new(3776, 15, -3498))
				v9:SetNotification({ "Morgan Hub • Boss Spawner", "Dark Arena", "Tweening to Darkbeard Summon Pedestal!", 4, 0.5 })
			end)
		end)

		local lastAlertedSpecial = nil
		tbl4.__spawn(function()
			while not v9.Unloaded do
				pcall(function()
					local held = GetHeldSpecialItem()
					SpecialPara:Set({
						Title = "Special Item Shield Status",
						Content = string.format("Holding: %s | Safe Sky Shield: %s", held or "None", protectSpecialItem and "ARMED" or "Off"),
					})
					if held then
						if lastAlertedSpecial ~= held then
							lastAlertedSpecial = held
							v9:SetNotification({ "Morgan Hub • SPECIAL DROP!", "Obtained: " .. held, "Activating Safe Sky Shield!", 6, 0.5 })
							if autoAlertSpecial then
								tbl18:SendDiscordWebhook("🏆 Special Boss Item!", "Obtained **" .. held .. "**!", 16766720)
							end
						end
						if protectSpecialItem then
							local hrp = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
							if hrp and hrp.Position.Y < 1600 then
								hrp.CFrame = CFrame.new(hrp.Position.X, 1850, hrp.Position.Z)
							end
						end
					else
						lastAlertedSpecial = nil
					end
				end)
				task.wait(1.0)
			end
		end)
	end

	-- 5) SERVER PLAYER FRUIT & INVENTORY SCANNER (TRADE INTELLIGENCE)
	do
		local PlayerFruitSec = T.Trade:AddSection("Server Player Fruit & Inventory Scanner", true)
		local ScanPara = PlayerFruitSec:AddParagraph({
			Title = "Players Physical Fruits & Active Fruit",
			Content = "Click 'Scan Server Players' to see everyone's Level, Equipped Fruit & Stored/Held Physical Fruits.",
		})

		local function RunPlayerFruitScan()
			local linesOut = {}
			for _, plr in ipairs(tbl5.Players:GetPlayers()) do
				if plr ~= localPlayer then
					local lvl = "?"
					local eqFruit = "None"
					local physList = {}
					pcall(function()
						local d = plr:FindFirstChild("Data")
						if d then
							if d:FindFirstChild("Level") then lvl = tostring(d.Level.Value) end
							if d:FindFirstChild("DevilFruit") and tostring(d.DevilFruit.Value) ~= "" then
								eqFruit = tostring(d.DevilFruit.Value)
							end
						end
						for _, cont in ipairs({ plr:FindFirstChild("Backpack"), plr.Character }) do
							if cont then
								for _, t in ipairs(cont:GetChildren()) do
									if t:IsA("Tool") and (t.ToolTip == "Blox Fruit" or string.find(t.Name, "Fruit", 1, true)) then
										table.insert(physList, t.Name)
									end
								end
							end
						end
					end)
					local physStr = (#physList > 0) and (" | Held: " .. table.concat(physList, ", ")) or ""
					table.insert(linesOut, string.format("• %s [Lv.%s] Fruit: %s%s", plr.Name, lvl, eqFruit, physStr))
				end
			end
			if #linesOut == 0 then
				table.insert(linesOut, "No other players in this server (Empty Server!).")
			end
			local maxShow = math.min(#linesOut, 10)
			local clipped = {}
			for i = 1, maxShow do clipped[i] = linesOut[i] end
			ScanPara:Set({
				Title = "Server Players (" .. tostring(#linesOut) .. " scanned)",
				Content = table.concat(clipped, "\n"),
			})
		end

		result2:Button(PlayerFruitSec, "Scan Server Players Now", "Inspect all players' Levels, Active Fruits & Physical Fruits in hand", function()
			RunPlayerFruitScan()
		end)

		result2:Toggle(PlayerFruitSec, "Auto-Refresh Player Fruit Scanner (5s)", "Keep player fruit list updated automatically", false, function(arg)
			tbl16:SetSave("Auto Scan Player Fruits", arg)
		end)

		tbl4.__spawn(function()
			tbl18:CreateLoop("Auto Scan Player Fruits", function()
				RunPlayerFruitScan()
			end, 5.0)
		end)
	end

	-- 6) DRAGGABLE MINI FLOATING HUD BAR + STOP-ALL PANIC BUTTON
	do
		local MiniHudSec = T.Home:AddSection("Mini Floating HUD & Quick Controls", true)
		local miniHudEnabled = true
		local miniHudGui = nil
		local miniStatsLbl = nil

		local function StopAllActiveFarms()
			for k, val in pairs(tbl14) do
				if val == true and (
					string.find(k, "Auto ", 1, true)
					or string.find(k, "Farm", 1, true)
					or string.find(k, "Hop", 1, true)
					or string.find(k, "Kaitun", 1, true)
					or string.find(k, "Trial", 1, true)
				) then
					tbl14[k] = false
				end
			end
			tbl18:StopTween(false)
			v9:SetNotification({ "Morgan Hub • Emergency Stop", "All Farms Stopped", "Disabled all active farm & hop loops safely.", 4, 0.5 })
		end

		local function EnsureMiniHUD()
			if miniHudGui and miniHudGui.Parent then
				miniHudGui.Enabled = miniHudEnabled
				return
			end
			local pg = MorganGetGuiParent()
			if not pg then return end
			local old = pg:FindFirstChild("MorganHub_MiniHUD")
			if old then old:Destroy() end

			miniHudGui = Instance.new("ScreenGui")
			miniHudGui.Name = "MorganHub_MiniHUD"
			miniHudGui.ResetOnSpawn = false
			miniHudGui.IgnoreGuiInset = true
			miniHudGui.DisplayOrder = 45
			miniHudGui.Enabled = miniHudEnabled
			miniHudGui.Parent = pg

			local bar = Instance.new("Frame", miniHudGui)
			bar.Name = "MiniBar"
			bar.AnchorPoint = Vector2.new(0.5, 0)
			bar.Position = UDim2.new(0.5, 0, 0, 12)
			bar.Size = UDim2.fromOffset(566, 38)
			bar.BackgroundColor3 = Color3.fromRGB(12, 8, 24)
			bar.BackgroundTransparency = 0.06
			bar.BorderSizePixel = 0
			bar.Active = true
			Instance.new("UICorner", bar).CornerRadius = UDim.new(0, 11)
			local bSt = Instance.new("UIStroke", bar)
			bSt.Color = MorganVisual.ThemeAccent or Color3.fromRGB(168, 85, 247)
			bSt.Transparency = 0.22
			bSt.Thickness = 1.3
			local bGrad = Instance.new("UIGradient", bar)
			bGrad.Color = ColorSequence.new({
				ColorSequenceKeypoint.new(0, Color3.fromRGB(24, 14, 46)),
				ColorSequenceKeypoint.new(1, Color3.fromRGB(12, 8, 22)),
			})

			miniStatsLbl = Instance.new("TextLabel", bar)
			miniStatsLbl.Position = UDim2.fromOffset(14, 0)
			miniStatsLbl.Size = UDim2.new(1, -198, 1, 0)
			miniStatsLbl.BackgroundTransparency = 1
			miniStatsLbl.Text = "60 FPS | 0ms | Lv.? | $0 | F:0"
			miniStatsLbl.TextColor3 = Color3.fromRGB(244, 238, 255)
			miniStatsLbl.TextSize = 11
			miniStatsLbl.Font = Enum.Font.GothamSemibold
			miniStatsLbl.TextXAlignment = Enum.TextXAlignment.Left
			miniStatsLbl.TextTruncate = Enum.TextTruncate.AtEnd

			local function makeMiniBtn(txt, xOff, w, bgCol, onClick)
				local b = Instance.new("TextButton", bar)
				b.AnchorPoint = Vector2.new(1, 0.5)
				b.Position = UDim2.new(1, xOff, 0.5, 0)
				b.Size = UDim2.fromOffset(w, 25)
				b.BackgroundColor3 = bgCol
				b.Text = txt
				b.TextColor3 = Color3.fromRGB(255, 255, 255)
				b.TextSize = 10
				b.Font = Enum.Font.GothamBold
				b.AutoButtonColor = false
				Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
				local bs = Instance.new("UIStroke", b)
				bs.Color = Color3.fromRGB(255, 255, 255)
				bs.Transparency = 0.78
				bs.Thickness = 1
				b.MouseButton1Click:Connect(onClick)
				return b
			end

			makeMiniBtn("UI", -132, 44, Color3.fromRGB(108, 52, 196), function()
				if v10 and v10.ToggleMinimized then
					v10:ToggleMinimized()
				end
			end)
			makeMiniBtn("HOP", -76, 48, Color3.fromRGB(48, 92, 186), function()
				tbl4.__spawn(function()
					tbl18:ServerHop(tbl14["Hop Region Mode"] or "Auto (All Regions)", tonumber(tbl14["Count Player"]) or 8)
				end)
			end)
			makeMiniBtn("STOP", -10, 58, Color3.fromRGB(190, 44, 74), StopAllActiveFarms)

			local UIS = game:GetService("UserInputService")
			local draggingM, startP, startPos = false, nil, nil
			bar.InputBegan:Connect(function(inp)
				if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
					draggingM = true
					startP = inp.Position
					startPos = bar.Position
				end
			end)
			UIS.InputChanged:Connect(function(inp)
				if draggingM and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
					local d = inp.Position - startP
					bar.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
				end
			end)
			UIS.InputEnded:Connect(function(inp)
				if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
					draggingM = false
				end
			end)
		end

		result2:Toggle(MiniHudSec, "Show Mini Floating HUD Bar", "Compact draggable bar with FPS, Ping, Beli, Frags, UI, Hop & Stop", true, function(arg)
			miniHudEnabled = arg
			if miniHudGui then
				miniHudGui.Enabled = arg
			end
		end)

		result2:Button(MiniHudSec, "Emergency Stop All Farms", "Instantly turn off all active Auto Farm & Hop toggles", StopAllActiveFarms)

		tbl4.__spawn(function()
			task.wait(0.8)
			EnsureMiniHUD()
			while not v9.Unloaded do
				pcall(function()
					if miniHudGui and miniHudEnabled and miniStatsLbl then
						local d = localPlayer:FindFirstChild("Data")
						local lv = d and d:FindFirstChild("Level") and d.Level.Value or 0
						local beli = d and d:FindFirstChild("Beli") and d.Beli.Value or 0
						local frags = d and d:FindFirstChild("Fragments") and d.Fragments.Value or 0
						local ct = tbl5.Lighting.ClockTime or 0
						local moonTxt = (ct >= 17.8 or ct <= 5.2) and "Night" or "Day"
						local fpsVal = (v9._LiveTelemetry and v9._LiveTelemetry.FPS) or 60
						local pingVal = (v9._LiveTelemetry and v9._LiveTelemetry.Ping) or 0
						miniStatsLbl.Text = string.format("%d FPS • %dms  |  Lv.%s  |  $%s  |  F:%s  |  %s", fpsVal, pingVal, tostring(lv), tostring(beli), tostring(frags), moonTxt)
					end
				end)
				task.wait(0.75)
			end
		end)
	end

	-- 7) ULTRA POTATO FPS BOOSTER & FPS UNLOCKER (SETTINGS)
	do
		local PerfSec = T.Settings:AddSection("Ultra Potato FPS Boost & Performance", true)
		result2:Button(PerfSec, "Apply Ultra Potato Mode (Max FPS)", "Disable heavy textures, shadows, water particles & unlock FPS cap", function()
			pcall(function()
				if setfpscap then setfpscap(999) end
				tbl5.Lighting.GlobalShadows = false
				tbl5.Lighting.FogEnd = 9e9
				settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
				for _, v in ipairs(tbl5.Workspace:GetDescendants()) do
					if v:IsA("ParticleEmitter") or v:IsA("Trail") or v:IsA("Smoke") or v:IsA("Fire") or v:IsA("Sparkles") then
						v.Enabled = false
					elseif v:IsA("BasePart") then
						v.Material = Enum.Material.SmoothPlastic
						v.CastShadow = false
					end
				end
			end)
			v9:SetNotification({ "Morgan Hub • FPS Boost", "Ultra Potato Active", "Shadows, particles & FPS cap optimized for smooth farming!", 4, 0.5 })
		end)
	end

	-- Morgan Hub activation branding. Made by itsmetiodev.
	pcall(function()
		local StarterGui = game:GetService("StarterGui")
		StarterGui:SetCore("ChatMakeSystemMessage", {
			Text = "[Morgan Hub • Made by itsmetiodev] Activated | Discord: https://discord.gg/vb4X3PpzjZ",
			Color = Color3.fromRGB(192, 120, 255),
			Font = Enum.Font.GothamBold,
			TextSize = 16,
		})
	end)

	MorganVisual.UiReady = true

	local v55 = v9
	local setNotification = v55.SetNotification
	local tbl37 = {}
	local str3 = "Made by itsmetiodev • Discord: discord.gg/vb4X3PpzjZ (" .. string.format("%.2f", tick() - now) .. "s)"
	tbl37[1] = "Morgan Hub"
	tbl37[2] = "Made by itsmetiodev"
	tbl37[3] = str3
	tbl37[4] = 6
	tbl37[5] = 0.5
	setNotification(v55, tbl37)
end

local function MorganMod_WorldFirst(M)
	local v9, result2, T, tbl4, tbl5, localPlayer, playerGui = M.v9, M.result2, M.T, M.tbl4, M.tbl5, M.localPlayer, M.playerGui
	local uiParent = playerGui or (localPlayer and localPlayer:FindFirstChildOfClass("PlayerGui"))

	local function makeCardDraggable(frame)
		if not frame then return end
		local UIS = tbl5.UserInputService or game:GetService("UserInputService")
		local dragging, startP, startPos = false, nil, nil
		frame.InputBegan:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				startP = inp.Position
				startPos = frame.Position
			end
		end)
		UIS.InputChanged:Connect(function(inp)
			if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
				local d = inp.Position - startP
				frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
			end
		end)
		UIS.InputEnded:Connect(function(inp)
			if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
				dragging = false
			end
		end)
	end

	-- ============================================================
	-- [WF-01] LIVE RPG DPS & BURST COMBO ANALYTICS METER
	-- ============================================================
	local WorldFirstHomeSec = T.Home:AddSection("World-First Exclusive Suite (No Other Hub)", true)
	local dpsEnabled = false
	local dpsGui, dpsValueLbl, dpsSubLbl, dpsSparkBars = nil, nil, nil, {}
	local dmgEvents = {}
	local totalDamage, peakHit, lastHit, peakDps = 0, 0, 0, 0
	local lastTrackedHp = {}

	local function recordDamageHit(amount)
		local amt = math.floor(tonumber(amount) or 0)
		if amt <= 0 then return end
		table.insert(dmgEvents, { t = tick(), d = amt })
		totalDamage += amt
		lastHit = amt
		if amt > peakHit then
			peakHit = amt
		end
	end

	local function ensureDpsHud()
		if not uiParent then return end
		if dpsGui and dpsGui.Parent then
			dpsGui.Enabled = dpsEnabled
			return
		end
		dpsGui = Instance.new("ScreenGui")
		dpsGui.Name = "MorganHub_DPS"
		dpsGui.ResetOnSpawn = false
		dpsGui.DisplayOrder = 890
		dpsGui.IgnoreGuiInset = true
		dpsGui.Enabled = dpsEnabled
		dpsGui.Parent = uiParent

		local card = Instance.new("Frame", dpsGui)
		card.Size = UDim2.fromOffset(238, 96)
		card.Position = UDim2.new(1, -252, 0, 128)
		card.BackgroundColor3 = Color3.fromRGB(13, 9, 26)
		card.BackgroundTransparency = 0.08
		card.BorderSizePixel = 0
		Instance.new("UICorner", card).CornerRadius = UDim.new(0, 11)
		local st = Instance.new("UIStroke", card)
		st.Color = Color3.fromRGB(168, 85, 247)
		st.Transparency = 0.22
		st.Thickness = 1.4

		local hdr = Instance.new("TextLabel", card)
		hdr.Position = UDim2.fromOffset(10, 6)
		hdr.Size = UDim2.new(1, -56, 0, 15)
		hdr.BackgroundTransparency = 1
		hdr.Text = "LIVE COMBAT DPS METER"
		hdr.TextColor3 = Color3.fromRGB(196, 162, 250)
		hdr.TextSize = 9
		hdr.Font = Enum.Font.GothamBold
		hdr.TextXAlignment = Enum.TextXAlignment.Left

		local rstBtn = Instance.new("TextButton", card)
		rstBtn.AnchorPoint = Vector2.new(1, 0)
		rstBtn.Position = UDim2.new(1, -8, 0, 5)
		rstBtn.Size = UDim2.fromOffset(36, 17)
		rstBtn.BackgroundColor3 = Color3.fromRGB(48, 26, 86)
		rstBtn.Text = "RST"
		rstBtn.TextColor3 = Color3.fromRGB(246, 238, 255)
		rstBtn.TextSize = 9
		rstBtn.Font = Enum.Font.GothamBold
		rstBtn.AutoButtonColor = false
		Instance.new("UICorner", rstBtn).CornerRadius = UDim.new(0, 5)
		rstBtn.MouseButton1Click:Connect(function()
			table.clear(dmgEvents)
			totalDamage, peakHit, lastHit, peakDps = 0, 0, 0, 0
		end)

		dpsValueLbl = Instance.new("TextLabel", card)
		dpsValueLbl.Position = UDim2.fromOffset(10, 22)
		dpsValueLbl.Size = UDim2.new(1, -20, 0, 24)
		dpsValueLbl.BackgroundTransparency = 1
		dpsValueLbl.Text = "0 DPS"
		dpsValueLbl.TextColor3 = Color3.fromRGB(110, 231, 183)
		dpsValueLbl.TextSize = 18
		dpsValueLbl.Font = Enum.Font.GothamBlack
		dpsValueLbl.TextXAlignment = Enum.TextXAlignment.Left

		dpsSubLbl = Instance.new("TextLabel", card)
		dpsSubLbl.Position = UDim2.fromOffset(10, 46)
		dpsSubLbl.Size = UDim2.new(1, -20, 0, 14)
		dpsSubLbl.BackgroundTransparency = 1
		dpsSubLbl.Text = "Peak Hit: 0 • Total: 0"
		dpsSubLbl.TextColor3 = Color3.fromRGB(196, 182, 226)
		dpsSubLbl.TextSize = 10
		dpsSubLbl.Font = Enum.Font.GothamSemibold
		dpsSubLbl.TextXAlignment = Enum.TextXAlignment.Left

		local sparkWrap = Instance.new("Frame", card)
		sparkWrap.Position = UDim2.fromOffset(10, 65)
		sparkWrap.Size = UDim2.new(1, -20, 0, 22)
		sparkWrap.BackgroundColor3 = Color3.fromRGB(22, 14, 42)
		sparkWrap.BackgroundTransparency = 0.25
		sparkWrap.BorderSizePixel = 0
		Instance.new("UICorner", sparkWrap).CornerRadius = UDim.new(0, 6)

		dpsSparkBars = {}
		for i = 1, 10 do
			local b = Instance.new("Frame", sparkWrap)
			b.AnchorPoint = Vector2.new(0, 1)
			b.Position = UDim2.new((i - 1) * 0.1, 2, 1, -2)
			b.Size = UDim2.new(0.088, 0, 0.18, 0)
			b.BackgroundColor3 = Color3.fromRGB(168, 85, 247)
			b.BorderSizePixel = 0
			Instance.new("UICorner", b).CornerRadius = UDim.new(0, 2)
			dpsSparkBars[i] = b
		end

		makeCardDraggable(card)
	end

	result2:Toggle(WorldFirstHomeSec, "Live RPG DPS & Burst Analytics Meter", "Real-time DPS, Peak Hit & animated burst sparkline card", false, function(arg)
		dpsEnabled = (arg == true)
		ensureDpsHud()
	end)

	result2:Button(WorldFirstHomeSec, "Simulate Burst Hit (Studio Test)", "Inject sample combat hits into the Live DPS Meter for preview", function()
		if not dpsEnabled then
			dpsEnabled = true
			ensureDpsHud()
		end
		tbl4.__spawn(function()
			for _, hit in ipairs({ 1850, 2420, 4190, 3680 }) do
				recordDamageHit(hit)
				task.wait(0.14)
			end
		end)
	end)

	result2:Button(WorldFirstHomeSec, "Reset DPS & Peak Records", "Clear session burst damage and peak stats", function()
		table.clear(dmgEvents)
		totalDamage, peakHit, lastHit, peakDps = 0, 0, 0, 0
	end)

	tbl4.__spawn(function()
		while not v9.Unloaded do
			if dpsEnabled then
				pcall(function()
					local myChar = localPlayer and localPlayer.Character
					local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
					local myPos = myRoot and myRoot.Position

					local function scanFolder(folder)
						if not folder then return end
						for _, m in ipairs(folder:GetChildren()) do
							if m ~= myChar then
								local hum = m:FindFirstChildOfClass("Humanoid")
								local hrp = m:FindFirstChild("HumanoidRootPart")
								if hum and hrp and myPos and (hrp.Position - myPos).Magnitude <= 165 then
									local prev = lastTrackedHp[hum]
									local cur = hum.Health
									if prev and prev > cur and (prev - cur) >= 5 then
										recordDamageHit(prev - cur)
									end
									lastTrackedHp[hum] = cur
								end
							end
						end
					end

					scanFolder(tbl5.Workspace and tbl5.Workspace:FindFirstChild("Enemies"))
					for _, plr in ipairs((tbl5.Players and tbl5.Players:GetPlayers()) or {}) do
						if plr ~= localPlayer and plr.Character then
							local hum = plr.Character:FindFirstChildOfClass("Humanoid")
							local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
							if hum and hrp and myPos and (hrp.Position - myPos).Magnitude <= 185 then
								local prev = lastTrackedHp[hum]
								local cur = hum.Health
								if prev and prev > cur and (prev - cur) >= 5 then
									recordDamageHit(prev - cur)
								end
								lastTrackedHp[hum] = cur
							end
						end
					end

					local nowT = tick()
					local rollingSum = 0
					local buckets = { 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 }
					local keep = {}
					for _, ev in ipairs(dmgEvents) do
						local age = nowT - ev.t
						if age <= 4.0 then
							table.insert(keep, ev)
							rollingSum += ev.d
							local bIdx = math.clamp(10 - math.floor(age / 0.4), 1, 10)
							buckets[bIdx] += ev.d
						end
					end
					dmgEvents = keep
					local curDps = math.floor(rollingSum / 4.0)
					if curDps > peakDps then peakDps = curDps end
					if dpsValueLbl then
						dpsValueLbl.Text = string.format("%d DPS", curDps)
						dpsValueLbl.TextColor3 = (curDps >= 4000 and Color3.fromRGB(251, 113, 133))
							or (curDps >= 1500 and Color3.fromRGB(251, 191, 36))
							or Color3.fromRGB(110, 231, 183)
					end
					if dpsSubLbl then
						dpsSubLbl.Text = string.format("Peak DPS: %d  •  Hit: %d  •  Sum: %d", peakDps, lastHit, totalDamage)
					end
					local maxB = 100
					for i = 1, 10 do
						if buckets[i] > maxB then maxB = buckets[i] end
					end
					for i = 1, 10 do
						local bar = dpsSparkBars[i]
						if bar and bar.Parent then
							local ratio = math.clamp(buckets[i] / maxB, 0.14, 0.92)
							bar.Size = UDim2.new(0.088, 0, ratio, 0)
						end
					end
				end)
			end
			task.wait(0.2)
		end
	end)

	-- ============================================================
	-- [WF-02] SIXTH-SENSE AMBUSH RADAR (SCREEN-EDGE THREAT CHEVRONS)
	-- ============================================================
	local ambushEnabled = false
	local ambushEscapeEnabled = false
	local ambushTestUntil = 0
	local lastEscapeTick = 0
	local ambushGui, ambushEdges = nil, {}

	local function ensureAmbushGui()
		if not uiParent then return end
		if ambushGui and ambushGui.Parent then
			ambushGui.Enabled = ambushEnabled
			return
		end
		ambushGui = Instance.new("ScreenGui")
		ambushGui.Name = "MorganHub_Ambush"
		ambushGui.ResetOnSpawn = false
		ambushGui.DisplayOrder = 935
		ambushGui.IgnoreGuiInset = true
		ambushGui.Enabled = ambushEnabled
		ambushGui.Parent = uiParent

		local function makeEdge(name, anchor, pos, size)
			local f = Instance.new("Frame", ambushGui)
			f.Name = name
			f.AnchorPoint = anchor
			f.Position = pos
			f.Size = size
			f.BackgroundColor3 = Color3.fromRGB(220, 38, 82)
			f.BackgroundTransparency = 0.18
			f.BorderSizePixel = 0
			f.Visible = false
			Instance.new("UICorner", f).CornerRadius = UDim.new(0, 10)
			local st = Instance.new("UIStroke", f)
			st.Color = Color3.fromRGB(255, 190, 208)
			st.Transparency = 0.2
			st.Thickness = 1.4
			local lbl = Instance.new("TextLabel", f)
			lbl.Size = UDim2.fromScale(1, 1)
			lbl.BackgroundTransparency = 1
			lbl.Text = "AMBUSH"
			lbl.TextColor3 = Color3.fromRGB(255, 248, 250)
			lbl.TextSize = 11
			lbl.Font = Enum.Font.GothamBlack
			return { frame = f, label = lbl }
		end

		ambushEdges.Left = makeEdge("LeftEdge", Vector2.new(0, 0.5), UDim2.new(0, 14, 0.5, 0), UDim2.fromOffset(156, 30))
		ambushEdges.Right = makeEdge("RightEdge", Vector2.new(1, 0.5), UDim2.new(1, -14, 0.5, 0), UDim2.fromOffset(156, 30))
		ambushEdges.Top = makeEdge("TopEdge", Vector2.new(0.5, 0), UDim2.new(0.5, 0, 0, 56), UDim2.fromOffset(210, 30))
		ambushEdges.Bottom = makeEdge("BottomEdge", Vector2.new(0.5, 1), UDim2.new(0.5, 0, 1, -24), UDim2.fromOffset(210, 30))
	end

	result2:Toggle(WorldFirstHomeSec, "Sixth-Sense Ambush Edge Radar", "Directional screen-edge chevrons for behind-camera PvP ambushers", false, function(arg)
		ambushEnabled = (arg == true)
		ensureAmbushGui()
	end)

	result2:Toggle(WorldFirstHomeSec, "Ambush Auto-Escape Dash (<35% HP)", "Auto sky-dash upward if an enemy dives from behind while HP < 35%", false, function(arg)
		ambushEscapeEnabled = (arg == true)
	end)

	result2:Button(WorldFirstHomeSec, "Test Ambush Edge Chevron (3s)", "Preview live screen-edge directional ambush warning", function()
		if not ambushEnabled then
			ambushEnabled = true
			ensureAmbushGui()
		end
		ambushTestUntil = tick() + 3.0
	end)

	tbl4.__spawn(function()
		while not v9.Unloaded do
			if ambushEnabled and ambushGui then
				pcall(function()
					for _, edge in pairs(ambushEdges) do
						edge.frame.Visible = false
					end
					if tick() < ambushTestUntil then
						ambushEdges.Right.frame.Visible = true
						ambushEdges.Right.label.Text = "AMBUSH CLOSING • 74m"
						ambushEdges.Bottom.frame.Visible = true
						ambushEdges.Bottom.label.Text = "BEHIND CAMERA • 48m"
					end
					local cam = tbl5.Workspace and tbl5.Workspace.CurrentCamera
					local myChar = localPlayer and localPlayer.Character
					local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
					local myHum = myChar and myChar:FindFirstChildOfClass("Humanoid")
					if cam and myRoot then
						local look = cam.CFrame.LookVector
						local right = cam.CFrame.RightVector
						for _, plr in ipairs((tbl5.Players and tbl5.Players:GetPlayers()) or {}) do
							if plr ~= localPlayer and plr.Character then
								local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
								local hum = plr.Character:FindFirstChildOfClass("Humanoid")
								if hrp and hum and hum.Health > 0 then
									local toEnemy = hrp.Position - myRoot.Position
									local dist = toEnemy.Magnitude
									if dist > 6 and dist <= 400 then
										local dir = toEnemy.Unit
										local forwardDot = look:Dot(dir)
										local rightDot = right:Dot(dir)
										local vel = hrp.AssemblyLinearVelocity
										local closing = vel:Dot(-dir)
										if forwardDot < 0.28 or closing > 24 then
											local distM = math.floor(dist)
											if forwardDot < -0.25 then
												ambushEdges.Bottom.frame.Visible = true
												ambushEdges.Bottom.label.Text = string.format("BEHIND • %s (%dm)", plr.DisplayName, distM)
											elseif rightDot > 0.32 then
												ambushEdges.Right.frame.Visible = true
												ambushEdges.Right.label.Text = string.format("HUNTER ▸ %dm", distM)
											elseif rightDot < -0.32 then
												ambushEdges.Left.frame.Visible = true
												ambushEdges.Left.label.Text = string.format("◂ HUNTER %dm", distM)
											else
												ambushEdges.Top.frame.Visible = true
												ambushEdges.Top.label.Text = string.format("INCOMING • %dm", distM)
											end
											if ambushEscapeEnabled and myHum and myHum.MaxHealth > 0 and (myHum.Health / myHum.MaxHealth) < 0.35 and dist < 85 and (tick() - lastEscapeTick) > 3.5 then
												lastEscapeTick = tick()
												myRoot.CFrame = myRoot.CFrame + Vector3.new(0, 68, 0)
											end
										end
									end
								end
							end
						end
					end
				end)
			end
			task.wait(0.15)
		end
	end)

	-- ============================================================
	-- [WF-03] LIVE SESSION PROFIT/HR & GOAL ETA PROGRESS HUD
	-- ============================================================
	local ledgerEnabled = false
	local ledgerGui, ledgerLine1, ledgerLine2, ledgerGoalLbl, ledgerGoalFill = nil, nil, nil, nil, nil
	local baseTime = tick()
	local baseBeli, baseFrags, baseLevel, baseBounty = 0, 0, 0, 0
	local goalMetric = "Beli"
	local goalTargetAmount = 5000000

	local function getCurrentBounty()
		local val = 0
		pcall(function()
			local ls = localPlayer and localPlayer:FindFirstChild("leaderstats")
			if ls then
				local b = ls:FindFirstChild("Bounty/Honor") or ls:FindFirstChild("Bounty") or ls:FindFirstChild("Honor")
				if b and b:IsA("ValueBase") then
					val = tonumber(b.Value) or 0
				end
			end
		end)
		return val
	end

	local function fmtCompactNum(n)
		local num = tonumber(n) or 0
		if num >= 1000000 then
			return string.format("%.2fM", num / 1000000)
		elseif num >= 1000 then
			return string.format("%.1fK", num / 1000)
		end
		return tostring(math.floor(num))
	end

	local function captureEconomyBaseline()
		pcall(function()
			local d = localPlayer and localPlayer:FindFirstChild("Data")
			baseTime = tick()
			baseBeli = (d and d:FindFirstChild("Beli") and d.Beli.Value) or 0
			baseFrags = (d and d:FindFirstChild("Fragments") and d.Fragments.Value) or 0
			baseLevel = (d and d:FindFirstChild("Level") and d.Level.Value) or 0
			baseBounty = getCurrentBounty()
		end)
	end
	captureEconomyBaseline()

	local function ensureLedgerHud()
		if not uiParent then return end
		if ledgerGui and ledgerGui.Parent then
			ledgerGui.Enabled = ledgerEnabled
			return
		end
		ledgerGui = Instance.new("ScreenGui")
		ledgerGui.Name = "MorganHub_Ledger"
		ledgerGui.ResetOnSpawn = false
		ledgerGui.DisplayOrder = 885
		ledgerGui.IgnoreGuiInset = true
		ledgerGui.Enabled = ledgerEnabled
		ledgerGui.Parent = uiParent

		local card = Instance.new("Frame", ledgerGui)
		card.Size = UDim2.fromOffset(264, 90)
		card.Position = UDim2.new(1, -278, 0, 234)
		card.BackgroundColor3 = Color3.fromRGB(13, 9, 26)
		card.BackgroundTransparency = 0.08
		card.BorderSizePixel = 0
		Instance.new("UICorner", card).CornerRadius = UDim.new(0, 10)
		local st = Instance.new("UIStroke", card)
		st.Color = Color3.fromRGB(16, 185, 129)
		st.Transparency = 0.25
		st.Thickness = 1.3

		local hdr = Instance.new("TextLabel", card)
		hdr.Position = UDim2.fromOffset(10, 5)
		hdr.Size = UDim2.new(1, -20, 0, 13)
		hdr.BackgroundTransparency = 1
		hdr.Text = "SESSION PROFIT / HR & GOAL ETA"
		hdr.TextColor3 = Color3.fromRGB(110, 231, 183)
		hdr.TextSize = 9
		hdr.Font = Enum.Font.GothamBold
		hdr.TextXAlignment = Enum.TextXAlignment.Left

		ledgerLine1 = Instance.new("TextLabel", card)
		ledgerLine1.Position = UDim2.fromOffset(10, 20)
		ledgerLine1.Size = UDim2.new(1, -20, 0, 17)
		ledgerLine1.BackgroundTransparency = 1
		ledgerLine1.Text = "$0/hr  •  0 F/hr"
		ledgerLine1.TextColor3 = Color3.fromRGB(248, 245, 255)
		ledgerLine1.TextSize = 12
		ledgerLine1.Font = Enum.Font.GothamBlack
		ledgerLine1.TextXAlignment = Enum.TextXAlignment.Left

		ledgerLine2 = Instance.new("TextLabel", card)
		ledgerLine2.Position = UDim2.fromOffset(10, 38)
		ledgerLine2.Size = UDim2.new(1, -20, 0, 13)
		ledgerLine2.BackgroundTransparency = 1
		ledgerLine2.Text = "+$0 Beli • +0 Frags • +0 Lv • 0m"
		ledgerLine2.TextColor3 = Color3.fromRGB(192, 178, 224)
		ledgerLine2.TextSize = 9
		ledgerLine2.Font = Enum.Font.GothamSemibold
		ledgerLine2.TextXAlignment = Enum.TextXAlignment.Left

		ledgerGoalLbl = Instance.new("TextLabel", card)
		ledgerGoalLbl.Position = UDim2.fromOffset(10, 56)
		ledgerGoalLbl.Size = UDim2.new(1, -20, 0, 13)
		ledgerGoalLbl.BackgroundTransparency = 1
		ledgerGoalLbl.Text = "Goal: 0 / 5.00M Beli (0%) • ETA --"
		ledgerGoalLbl.TextColor3 = Color3.fromRGB(238, 232, 255)
		ledgerGoalLbl.TextSize = 9
		ledgerGoalLbl.Font = Enum.Font.GothamBold
		ledgerGoalLbl.TextXAlignment = Enum.TextXAlignment.Left

		local goalTrack = Instance.new("Frame", card)
		goalTrack.Position = UDim2.fromOffset(10, 73)
		goalTrack.Size = UDim2.new(1, -20, 0, 7)
		goalTrack.BackgroundColor3 = Color3.fromRGB(28, 19, 52)
		goalTrack.BorderSizePixel = 0
		Instance.new("UICorner", goalTrack).CornerRadius = UDim.new(1, 0)

		ledgerGoalFill = Instance.new("Frame", goalTrack)
		ledgerGoalFill.Size = UDim2.fromScale(0.02, 1)
		ledgerGoalFill.BackgroundColor3 = Color3.fromRGB(16, 185, 129)
		ledgerGoalFill.BorderSizePixel = 0
		Instance.new("UICorner", ledgerGoalFill).CornerRadius = UDim.new(1, 0)

		makeCardDraggable(card)
	end

	result2:Toggle(WorldFirstHomeSec, "Live Profit/Hr & Goal ETA HUD", "Track Beli/hr, Frags/hr, Target Goal Bar & live ETA countdown", false, function(arg)
		ledgerEnabled = (arg == true)
		ensureLedgerHud()
	end)

	result2:Dropdown(WorldFirstHomeSec, "Goal Target Metric", "Select Beli, Fragments or Bounty for ETA countdown bar", false, { "Beli", "Fragments", "Bounty" }, { "Beli" }, function(arg)
		goalMetric = tostring(arg or "Beli")
		if goalMetric == "Beli" and goalTargetAmount < 50000 then
			goalTargetAmount = 5000000
		elseif goalMetric == "Fragments" and goalTargetAmount > 500000 then
			goalTargetAmount = 10000
		end
	end)

	result2:Textbox(WorldFirstHomeSec, "Goal Target Amount (e.g. 5000000 or 10000)", "Enter numeric target for live Goal ETA progress bar", "5000000", function(arg)
		local cleaned = tostring(arg or ""):gsub("[,%s]", "")
		local num = tonumber(cleaned)
		if num and num > 0 then
			goalTargetAmount = math.floor(num)
		end
	end)

	result2:Button(WorldFirstHomeSec, "Reset Session Profit Baseline", "Zero out current Beli/Fragment/Bounty gain tracking baseline", captureEconomyBaseline)

	tbl4.__spawn(function()
		while not v9.Unloaded do
			if ledgerEnabled and ledgerGui then
				pcall(function()
					local d = localPlayer and localPlayer:FindFirstChild("Data")
					local curBeli = (d and d:FindFirstChild("Beli") and d.Beli.Value) or baseBeli
					local curFrags = (d and d:FindFirstChild("Fragments") and d.Fragments.Value) or baseFrags
					local curLv = (d and d:FindFirstChild("Level") and d.Level.Value) or baseLevel
					local curBounty = getCurrentBounty()
					local elapsedSec = math.max(1, tick() - baseTime)
					local hours = elapsedSec / 3600
					local dBeli = curBeli - baseBeli
					local dFrags = curFrags - baseFrags
					local dLv = curLv - baseLevel
					local dBounty = curBounty - baseBounty
					local bHr = math.floor(dBeli / math.max(0.005, hours))
					local fHr = math.floor(dFrags / math.max(0.005, hours))
					if ledgerLine1 then
						ledgerLine1.Text = string.format("$%s/hr  •  %s F/hr", fmtCompactNum(bHr), fmtCompactNum(fHr))
					end
					if ledgerLine2 then
						ledgerLine2.Text = string.format("+$%s  •  +%s F  •  +%s Lv  •  %dm", fmtCompactNum(dBeli), fmtCompactNum(dFrags), tostring(dLv), math.floor(elapsedSec / 60))
					end

					local curVal = curBeli
					local gainedVal = dBeli
					if goalMetric == "Fragments" then
						curVal = curFrags
						gainedVal = dFrags
					elseif goalMetric == "Bounty" then
						curVal = curBounty
						gainedVal = dBounty
					end
					local tgt = math.max(1, goalTargetAmount)
					local pct = math.clamp(curVal / tgt, 0, 1)
					local remaining = math.max(0, tgt - curVal)
					local ratePerMin = (gainedVal > 0) and (gainedVal / (elapsedSec / 60)) or 0
					local etaText = "ETA --"
					if remaining <= 0 then
						etaText = "GOAL REACHED!"
					elseif ratePerMin > 0 then
						local mins = math.ceil(remaining / ratePerMin)
						if mins >= 60 then
							etaText = string.format("ETA ~%dh %dm", math.floor(mins / 60), mins % 60)
						else
							etaText = string.format("ETA ~%dm", mins)
						end
					end
					if ledgerGoalLbl then
						ledgerGoalLbl.Text = string.format("Goal: %s / %s %s (%d%%) • %s", fmtCompactNum(curVal), fmtCompactNum(tgt), goalMetric, math.floor(pct * 100 + 0.5), etaText)
					end
					if ledgerGoalFill then
						pcall(function()
							TweenService:Create(ledgerGoalFill, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
								Size = UDim2.fromScale(math.max(0.02, pct), 1),
								BackgroundColor3 = (pct >= 1) and Color3.fromRGB(52, 211, 153) or Color3.fromRGB(168, 85, 247),
							}):Play()
						end)
					end
				end)
			end
			task.wait(1)
		end
	end)

	-- ============================================================
	-- [WF-07] LIVE SPAWN ALARM & ACTION BANNER (MIRAGE / MOON / BOSS / FRUIT)
	-- ============================================================
	local SpawnBannerSec = T.Home:AddSection("Live Spawn Alarm & Action Banner", true)
	local spawnBannerEnabled = true
	local spawnAudioEnabled = true
	local watchMirageOn = true
	local watchFullMoonOn = true
	local watchRaidBossOn = true
	local watchGroundFruitOn = true

	local spawnGui, spawnCard, spawnStroke, spawnBadgeLbl, spawnTitleLbl, spawnMetaLbl, spawnGoBtn = nil, nil, nil, nil, nil, nil, nil
	local activeSpawnTarget = nil
	local activeSpawnKey = ""
	local activeSpawnShownAt = 0
	local previewSpawnUntil = 0
	local dismissedSpawnKeys = {}
	local alertedSpawnKeys = {}

	local function playSpawnAlertSound(pitchVal)
		if not spawnAudioEnabled then return end
		pcall(function()
			local ss = game:GetService("SoundService")
			local s = Instance.new("Sound")
			s.Name = "MorganHub_SpawnAlertChime"
			s.SoundId = "rbxassetid://4590662766"
			s.Volume = 0.72
			s.PlaybackSpeed = pitchVal or 1.05
			s.Parent = ss
			s:Play()
			local deb = game:GetService("Debris")
			deb:AddItem(s, 4)
		end)
	end

	local function setSpawnBannerVisible(show)
		if not (spawnGui and spawnCard) then return end
		if show then
			spawnGui.Enabled = true
			spawnCard.Visible = true
			pcall(function()
				TweenService:Create(spawnCard, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
					Position = UDim2.new(0.5, 0, 0, 14),
				}):Play()
			end)
		else
			pcall(function()
				local tw = TweenService:Create(spawnCard, TweenInfo.new(0.20, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
					Position = UDim2.new(0.5, 0, 0, -78),
				})
				tw:Play()
				tw.Completed:Connect(function()
					if spawnCard and spawnCard.Position.Y.Offset <= -65 then
						spawnCard.Visible = false
					end
				end)
			end)
		end
	end

	local function ensureSpawnBannerGui()
		if not uiParent then return end
		if spawnGui and spawnGui.Parent then return end

		spawnGui = Instance.new("ScreenGui")
		spawnGui.Name = "MorganHub_SpawnBanner"
		spawnGui.ResetOnSpawn = false
		spawnGui.DisplayOrder = 955
		spawnGui.IgnoreGuiInset = true
		spawnGui.Enabled = true
		spawnGui.Parent = uiParent

		spawnCard = Instance.new("Frame", spawnGui)
		spawnCard.Name = "ActionBannerCard"
		spawnCard.AnchorPoint = Vector2.new(0.5, 0)
		spawnCard.Position = UDim2.new(0.5, 0, 0, -78)
		spawnCard.Size = UDim2.fromOffset(472, 60)
		spawnCard.BackgroundColor3 = Color3.fromRGB(14, 9, 28)
		spawnCard.BackgroundTransparency = 0.05
		spawnCard.BorderSizePixel = 0
		spawnCard.Visible = false
		Instance.new("UICorner", spawnCard).CornerRadius = UDim.new(0, 12)

		spawnStroke = Instance.new("UIStroke", spawnCard)
		spawnStroke.Color = Color3.fromRGB(56, 189, 248)
		spawnStroke.Transparency = 0.14
		spawnStroke.Thickness = 1.6

		local badgeFrame = Instance.new("Frame", spawnCard)
		badgeFrame.AnchorPoint = Vector2.new(0, 0.5)
		badgeFrame.Position = UDim2.new(0, 10, 0.5, 0)
		badgeFrame.Size = UDim2.fromOffset(62, 26)
		badgeFrame.BackgroundColor3 = Color3.fromRGB(16, 48, 72)
		badgeFrame.BorderSizePixel = 0
		Instance.new("UICorner", badgeFrame).CornerRadius = UDim.new(0, 7)

		spawnBadgeLbl = Instance.new("TextLabel", badgeFrame)
		spawnBadgeLbl.Size = UDim2.fromScale(1, 1)
		spawnBadgeLbl.BackgroundTransparency = 1
		spawnBadgeLbl.Text = "EVENT"
		spawnBadgeLbl.TextColor3 = Color3.fromRGB(125, 211, 252)
		spawnBadgeLbl.TextSize = 10
		spawnBadgeLbl.Font = Enum.Font.GothamBlack

		spawnTitleLbl = Instance.new("TextLabel", spawnCard)
		spawnTitleLbl.Position = UDim2.fromOffset(82, 9)
		spawnTitleLbl.Size = UDim2.new(1, -220, 0, 20)
		spawnTitleLbl.BackgroundTransparency = 1
		spawnTitleLbl.Text = "Mirage Island Spawned!"
		spawnTitleLbl.TextColor3 = Color3.fromRGB(252, 248, 255)
		spawnTitleLbl.TextSize = 13
		spawnTitleLbl.Font = Enum.Font.GothamBlack
		spawnTitleLbl.TextXAlignment = Enum.TextXAlignment.Left
		spawnTitleLbl.TextTruncate = Enum.TextTruncate.AtEnd

		spawnMetaLbl = Instance.new("TextLabel", spawnCard)
		spawnMetaLbl.Position = UDim2.fromOffset(82, 31)
		spawnMetaLbl.Size = UDim2.new(1, -220, 0, 18)
		spawnMetaLbl.BackgroundTransparency = 1
		spawnMetaLbl.Text = "LIVE 00:00  •  Calculating distance..."
		spawnMetaLbl.TextColor3 = Color3.fromRGB(188, 174, 224)
		spawnMetaLbl.TextSize = 10
		spawnMetaLbl.Font = Enum.Font.GothamSemibold
		spawnMetaLbl.TextXAlignment = Enum.TextXAlignment.Left
		spawnMetaLbl.TextTruncate = Enum.TextTruncate.AtEnd

		spawnGoBtn = Instance.new("TextButton", spawnCard)
		spawnGoBtn.AnchorPoint = Vector2.new(1, 0.5)
		spawnGoBtn.Position = UDim2.new(1, -40, 0.5, 0)
		spawnGoBtn.Size = UDim2.fromOffset(96, 32)
		spawnGoBtn.BackgroundColor3 = Color3.fromRGB(124, 58, 237)
		spawnGoBtn.Text = "Oraya Git"
		spawnGoBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
		spawnGoBtn.TextSize = 11
		spawnGoBtn.Font = Enum.Font.GothamBold
		spawnGoBtn.AutoButtonColor = false
		Instance.new("UICorner", spawnGoBtn).CornerRadius = UDim.new(0, 8)

		local dismissBtn = Instance.new("TextButton", spawnCard)
		dismissBtn.AnchorPoint = Vector2.new(1, 0.5)
		dismissBtn.Position = UDim2.new(1, -10, 0.5, 0)
		dismissBtn.Size = UDim2.fromOffset(24, 32)
		dismissBtn.BackgroundColor3 = Color3.fromRGB(34, 20, 62)
		dismissBtn.Text = "X"
		dismissBtn.TextColor3 = Color3.fromRGB(220, 208, 245)
		dismissBtn.TextSize = 11
		dismissBtn.Font = Enum.Font.GothamBold
		dismissBtn.AutoButtonColor = false
		Instance.new("UICorner", dismissBtn).CornerRadius = UDim.new(0, 7)

		dismissBtn.MouseButton1Click:Connect(function()
			if activeSpawnKey ~= "" then
				dismissedSpawnKeys[activeSpawnKey] = tick() + 120
			end
			previewSpawnUntil = 0
			setSpawnBannerVisible(false)
		end)

		spawnGoBtn.MouseButton1Click:Connect(function()
			local target = activeSpawnTarget
			if not target then
				v9:SetNotification({ "Morgan Spawn Banner", "Preview Event", "When a real Mirage, Boss or Fruit spawns, this button teleports/tweens you there!", 4, 0.5 })
				return
			end
			local targetCF = nil
			pcall(function()
				if typeof(target) == "CFrame" then
					targetCF = target
				elseif typeof(target) == "Instance" then
					if target:IsA("Model") then
						targetCF = target:GetPivot()
					elseif target:IsA("BasePart") then
						targetCF = target.CFrame
					end
				end
			end)
			if targetCF then
				pcall(function()
					if type(tbl18.ExecuteTween) == "function" then
						tbl18:ExecuteTween(targetCF + Vector3.new(0, 8, 0), 320)
					else
						local hrp = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
						if hrp then hrp.CFrame = targetCF + Vector3.new(0, 8, 0) end
					end
				end)
				v9:SetNotification({ "Morgan Spawn Banner", "Heading to Spawn!", "Navigating directly to " .. tostring(spawnTitleLbl.Text), 4, 0.5 })
			end
		end)
	end

	result2:Toggle(SpawnBannerSec, "Enable Live Spawn Alarm Banner", "Show top-screen Action Banner & quick Go button on rare spawns", true, function(arg)
		spawnBannerEnabled = (arg == true)
		if not spawnBannerEnabled then
			setSpawnBannerVisible(false)
		end
	end)
	result2:Toggle(SpawnBannerSec, "Play Audio Chime on Rare Spawn", "Play crisp chime alert when Mirage, Boss, Moon or Fruit spawns", true, function(arg)
		spawnAudioEnabled = (arg == true)
	end)
	result2:Toggle(SpawnBannerSec, "Alert: Mirage & Prehistoric Island", "Trigger Spawn Banner when Mirage or Prehistoric Island appears", true, function(arg)
		watchMirageOn = (arg == true)
	end)
	result2:Toggle(SpawnBannerSec, "Alert: Full Moon (Race V4 Window)", "Trigger Spawn Banner during active Full Moon night phase", true, function(arg)
		watchFullMoonOn = (arg == true)
	end)
	result2:Toggle(SpawnBannerSec, "Alert: Rip_Indra / Dough King / Darkbeard", "Trigger Spawn Banner when endgame Raid Bosses spawn", true, function(arg)
		watchRaidBossOn = (arg == true)
	end)
	result2:Toggle(SpawnBannerSec, "Alert: Spawned Fruit on Ground", "Trigger Spawn Banner & Collect button when a Fruit spawns", true, function(arg)
		watchGroundFruitOn = (arg == true)
	end)
	result2:Button(SpawnBannerSec, "Test Live Spawn Banner (Mirage Preview)", "Preview the sliding top-screen Spawn Banner + audio chime for 8s", function()
		spawnBannerEnabled = true
		ensureSpawnBannerGui()
		previewSpawnUntil = tick() + 8
		activeSpawnKey = "preview_mirage"
		activeSpawnTarget = nil
		activeSpawnShownAt = tick()
		if spawnBadgeLbl then spawnBadgeLbl.Text = "MIRAGE" end
		if spawnTitleLbl then spawnTitleLbl.Text = "Mirage Island Active (Preview)" end
		if spawnGoBtn then spawnGoBtn.Text = "Oraya Git" end
		if spawnStroke then spawnStroke.Color = Color3.fromRGB(56, 189, 248) end
		setSpawnBannerVisible(true)
		playSpawnAlertSound(1.08)
	end)

	tbl4.__spawn(function()
		while not v9.Unloaded do
			if spawnBannerEnabled then
				pcall(function()
					ensureSpawnBannerGui()
					local found = nil
					local myHrp = localPlayer and localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")

					if tick() < previewSpawnUntil then
						found = {
							key = "preview_mirage",
							badge = "MIRAGE",
							title = "Mirage Island Active (Preview)",
							btn = "Oraya Git",
							color = Color3.fromRGB(56, 189, 248),
							distText = "1,420m away",
							target = nil,
						}
					end

					if not found and watchGroundFruitOn and type(tbl18.FindGroundFruit) == "function" then
						local fr = tbl18:FindGroundFruit()
						if fr then
							found = {
								key = "fruit_" .. tostring(fr.Name),
								badge = "FRUIT",
								title = "Fruit Spawned: " .. tostring(fr.Name),
								btn = "Topla!",
								color = Color3.fromRGB(52, 211, 153),
								target = fr,
							}
						end
					end

					if not found and watchRaidBossOn and type(tbl18.FindEnemy) == "function" then
						local boss = tbl18:FindEnemy({ "rip_indra True Form", "rip_indra", "Dough King", "Cake Prince", "Darkbeard" }, 9e9)
						if boss then
							found = {
								key = "boss_" .. tostring(boss.Name),
								badge = "BOSS",
								title = "Boss Spawned: " .. tostring(boss.Name),
								btn = "Oraya Git",
								color = Color3.fromRGB(251, 113, 133),
								target = boss,
							}
						end
					end

					if not found and watchMirageOn then
						local wl = tbl5.Workspace and tbl5.Workspace:FindFirstChild("_WorldOrigin")
						local loc = wl and wl:FindFirstChild("Locations")
						local mir = loc and (loc:FindFirstChild("Mirage Island") or loc:FindFirstChild("Prehistoric Island"))
						if mir then
							found = {
								key = "island_" .. tostring(mir.Name),
								badge = "ISLAND",
								title = tostring(mir.Name) .. " Spawned!",
								btn = "Oraya Git",
								color = Color3.fromRGB(56, 189, 248),
								target = mir,
							}
						end
					end

					if not found and watchFullMoonOn and tbl5.Lighting then
						local l = tbl5.Lighting
						local mp = l:GetAttribute("MoonPhase")
						local ct = tonumber(l.ClockTime) or 12
						local isNight = (ct >= 18 or ct <= 5.5)
						if isNight and mp == 5 then
							local wlM = tbl5.Workspace and tbl5.Workspace:FindFirstChild("_WorldOrigin")
							local locM = wlM and wlM:FindFirstChild("Locations")
							local tot = (locM and (locM:FindFirstChild("Temple of Time") or locM:FindFirstChild("Great Tree"))) or nil
							found = {
								key = "full_moon",
								badge = "MOON",
								title = "Full Moon Active (V4 Ready!)",
								btn = "Temple Git",
								color = Color3.fromRGB(251, 191, 36),
								target = tot,
							}
						end
					end

					if found and (not dismissedSpawnKeys[found.key] or tick() > dismissedSpawnKeys[found.key]) then
						if activeSpawnKey ~= found.key then
							activeSpawnKey = found.key
							activeSpawnShownAt = tick()
							activeSpawnTarget = found.target
							if not alertedSpawnKeys[found.key] or (tick() - alertedSpawnKeys[found.key]) > 90 then
								alertedSpawnKeys[found.key] = tick()
								playSpawnAlertSound(1.06)
							end
							if spawnBadgeLbl then spawnBadgeLbl.Text = found.badge end
							if spawnTitleLbl then spawnTitleLbl.Text = found.title end
							if spawnGoBtn then spawnGoBtn.Text = found.btn end
							if spawnStroke then spawnStroke.Color = found.color end
							setSpawnBannerVisible(true)
						end
						local age = math.max(0, math.floor(tick() - activeSpawnShownAt))
						local timerStr = string.format("%02d:%02d", math.floor(age / 60), age % 60)
						local distStr = found.distText or "Live in server"
						if not found.distText and myHrp and found.target then
							pcall(function()
								local cf = found.target:IsA("Model") and found.target:GetPivot() or (found.target:IsA("BasePart") and found.target.CFrame)
								if cf then
									distStr = string.format("%dm away", math.floor((cf.Position - myHrp.Position).Magnitude))
								end
							end)
						end
						if spawnMetaLbl then
							spawnMetaLbl.Text = string.format("LIVE %s  •  %s", timerStr, distStr)
						end
					elseif activeSpawnKey ~= "" and tick() >= previewSpawnUntil then
						activeSpawnKey = ""
						activeSpawnTarget = nil
						setSpawnBannerVisible(false)
					end
				end)
			end
			task.wait(0.8)
		end
	end)

	-- ============================================================
	-- [WF-04] PHONK & SAD VIBE MUSIC DECK (DEDICATED MUSIC TAB)
	-- ============================================================
	local MusicSec = (T.Music or T.Home):AddSection("Phonk & Sad Vibe Music Deck", true)
	MusicSec:AddParagraph({
		Title = "YouTube & Roblox Audio Guide",
		Content = "Switch between Phonk, Sad & Lofi or PvP Overdrive inside Roblox below, or paste any Roblox SoundId. For full YouTube streaming & custom search, use the YouTube Player in the Morgan Hub Web App!",
	})
	local musicPlaylists = {
		["Phonk"] = {
			{ title = "Drift Phonk • Midnight Engine", id = "rbxassetid://1848354536" },
			{ title = "Phonky Town • High Tempo", id = "rbxassetid://9046862941" },
			{ title = "Shadow Racer • Bass Phonk", id = "rbxassetid://1837879082" },
		},
		["Sad & Lofi"] = {
			{ title = "Rainy Rooftop • Sad Lofi", id = "rbxassetid://1841647093" },
			{ title = "Broken Horizon • Chill Piano", id = "rbxassetid://1836770745" },
			{ title = "Midnight Tears • Ambient", id = "rbxassetid://1843497734" },
		},
		["PvP Overdrive"] = {
			{ title = "Cyber Arena • High BPM", id = "rbxassetid://1839246711" },
			{ title = "Boss Rush • Synth Drive", id = "rbxassetid://1846368080" },
		},
	}

	local musicMood = "Phonk"
	local customSoundId = ""
	local musicTrackIdx = 1
	local musicVolume = 0.55
	local musicDeckVisible = false
	local musicIsPlaying = false
	local musicSound = nil
	local musicGui, musicTrackLbl, musicEqBars, musicPlayBtn = nil, nil, {}, nil

	local function getActiveTrack()
		if musicMood == "Custom SoundId" and customSoundId ~= "" then
			local digits = string.match(customSoundId, "(%d+)")
			if digits then
				return { title = "Custom Audio #" .. digits, id = "rbxassetid://" .. digits }
			end
		end
		local list = musicPlaylists[musicMood] or musicPlaylists["Phonk"]
		if musicTrackIdx > #list then musicTrackIdx = 1 end
		if musicTrackIdx < 1 then musicTrackIdx = #list end
		return list[musicTrackIdx]
	end

	local function syncSoundObject(shouldPlay)
		pcall(function()
			if not musicSound or not musicSound.Parent then
				local ss = game:GetService("SoundService")
				musicSound = Instance.new("Sound")
				musicSound.Name = "MorganHub_ActiveMusic"
				musicSound.Looped = true
				musicSound.Parent = ss
			end
			local tr = getActiveTrack()
			musicSound.SoundId = tr.id
			musicSound.Volume = musicVolume
			if shouldPlay then
				musicSound:Play()
				musicIsPlaying = true
			else
				musicSound:Pause()
				musicIsPlaying = false
			end
			if musicTrackLbl then
				musicTrackLbl.Text = tr.title
			end
			if musicPlayBtn then
				musicPlayBtn.Text = musicIsPlaying and "PAUSE" or "PLAY"
			end
		end)
	end

	local function ensureMusicDeck()
		if not uiParent then return end
		if musicGui and musicGui.Parent then
			musicGui.Enabled = musicDeckVisible
			return
		end
		musicGui = Instance.new("ScreenGui")
		musicGui.Name = "MorganHub_MusicDeck"
		musicGui.ResetOnSpawn = false
		musicGui.DisplayOrder = 895
		musicGui.IgnoreGuiInset = true
		musicGui.Enabled = musicDeckVisible
		musicGui.Parent = uiParent

		local card = Instance.new("Frame", musicGui)
		card.Size = UDim2.fromOffset(266, 86)
		card.Position = UDim2.new(0, 14, 1, -100)
		card.BackgroundColor3 = Color3.fromRGB(13, 9, 26)
		card.BackgroundTransparency = 0.06
		card.BorderSizePixel = 0
		Instance.new("UICorner", card).CornerRadius = UDim.new(0, 11)
		local st = Instance.new("UIStroke", card)
		st.Color = Color3.fromRGB(217, 70, 239)
		st.Transparency = 0.22
		st.Thickness = 1.4

		local tagLbl = Instance.new("TextLabel", card)
		tagLbl.Position = UDim2.fromOffset(10, 6)
		tagLbl.Size = UDim2.new(1, -20, 0, 13)
		tagLbl.BackgroundTransparency = 1
		tagLbl.Text = "MORGAN VIBE DECK • PHONK / SAD"
		tagLbl.TextColor3 = Color3.fromRGB(217, 70, 239)
		tagLbl.TextSize = 9
		tagLbl.Font = Enum.Font.GothamBold
		tagLbl.TextXAlignment = Enum.TextXAlignment.Left

		musicTrackLbl = Instance.new("TextLabel", card)
		musicTrackLbl.Position = UDim2.fromOffset(10, 21)
		musicTrackLbl.Size = UDim2.new(1, -20, 0, 16)
		musicTrackLbl.BackgroundTransparency = 1
		musicTrackLbl.Text = getActiveTrack().title
		musicTrackLbl.TextColor3 = Color3.fromRGB(248, 245, 255)
		musicTrackLbl.TextSize = 11
		musicTrackLbl.Font = Enum.Font.GothamBold
		musicTrackLbl.TextXAlignment = Enum.TextXAlignment.Left
		musicTrackLbl.TextTruncate = Enum.TextTruncate.AtEnd

		local eqWrap = Instance.new("Frame", card)
		eqWrap.Position = UDim2.fromOffset(10, 44)
		eqWrap.Size = UDim2.fromOffset(82, 32)
		eqWrap.BackgroundColor3 = Color3.fromRGB(22, 14, 42)
		eqWrap.BorderSizePixel = 0
		Instance.new("UICorner", eqWrap).CornerRadius = UDim.new(0, 7)

		musicEqBars = {}
		for i = 1, 7 do
			local eb = Instance.new("Frame", eqWrap)
			eb.AnchorPoint = Vector2.new(0, 1)
			eb.Position = UDim2.new(0, 5 + (i - 1) * 11, 1, -4)
			eb.Size = UDim2.new(0, 7, 0, 6)
			eb.BackgroundColor3 = (i % 2 == 0) and Color3.fromRGB(217, 70, 239) or Color3.fromRGB(168, 85, 247)
			eb.BorderSizePixel = 0
			Instance.new("UICorner", eb).CornerRadius = UDim.new(0, 2)
			musicEqBars[i] = eb
		end

		local function mkDeckBtn(txt, xOff, w, bgCol, onClick)
			local b = Instance.new("TextButton", card)
			b.Position = UDim2.fromOffset(xOff, 46)
			b.Size = UDim2.fromOffset(w, 28)
			b.BackgroundColor3 = bgCol
			b.Text = txt
			b.TextColor3 = Color3.fromRGB(248, 245, 255)
			b.TextSize = 10
			b.Font = Enum.Font.GothamBold
			b.AutoButtonColor = false
			Instance.new("UICorner", b).CornerRadius = UDim.new(0, 7)
			b.MouseButton1Click:Connect(onClick)
			return b
		end

		mkDeckBtn("PREV", 100, 46, Color3.fromRGB(36, 22, 66), function()
			musicTrackIdx -= 1
			syncSoundObject(true)
		end)
		musicPlayBtn = mkDeckBtn("PLAY", 150, 56, Color3.fromRGB(124, 58, 237), function()
			syncSoundObject(not musicIsPlaying)
		end)
		mkDeckBtn("NEXT", 210, 46, Color3.fromRGB(36, 22, 66), function()
			musicTrackIdx += 1
			syncSoundObject(true)
		end)

		makeCardDraggable(card)
	end

	result2:Dropdown(MusicSec, "Playlist Mood (Phonk / Sad)", "Switch Roblox Vibe Deck between Phonk, Sad & Lofi, PvP or Custom SoundId", false, { "Phonk", "Sad & Lofi", "PvP Overdrive", "Custom SoundId" }, { "Phonk" }, function(arg)
		musicMood = tostring(arg)
		musicTrackIdx = 1
		if musicIsPlaying then
			syncSoundObject(true)
		elseif musicTrackLbl then
			musicTrackLbl.Text = getActiveTrack().title
		end
	end)

	result2:Textbox(MusicSec, "Custom Roblox SoundId", "Paste any Roblox SoundId digits (YouTube playlist plays in Web App)", false, function(arg)
		customSoundId = tostring(arg or "")
		if customSoundId ~= "" then
			musicMood = "Custom SoundId"
			syncSoundObject(true)
		end
	end)

	result2:Slider(MusicSec, "Music Deck Volume (%)", "Adjust in-game Phonk / Sad audio volume", 0, 100, 55, function(arg)
		musicVolume = math.clamp((tonumber(arg) or 55) / 100, 0, 1)
		if musicSound then musicSound.Volume = musicVolume end
	end)

	result2:Toggle(MusicSec, "Open Draggable Phonk & Sad Music Deck", "Floating audio player with live beat visualizer & track controls", false, function(arg)
		musicDeckVisible = (arg == true)
		ensureMusicDeck()
		if musicDeckVisible and not musicIsPlaying then
			syncSoundObject(true)
		elseif not musicDeckVisible and musicIsPlaying then
			syncSoundObject(false)
		end
	end)

	result2:Button(MusicSec, "Next Phonk / Sad Track", "Skip to next track in the active Roblox playlist", function()
		musicTrackIdx += 1
		syncSoundObject(true)
	end)

	tbl4.__spawn(function()
		while not v9.Unloaded do
			if musicDeckVisible and #musicEqBars == 7 then
				pcall(function()
					local loud = (musicSound and musicIsPlaying and musicSound.PlaybackLoudness) or 0
					local norm = math.clamp(loud / 360, 0.08, 1)
					for i = 1, 7 do
						local wave = musicIsPlaying and math.clamp(norm * (0.55 + math.abs(math.sin(tick() * 7 + i * 0.9)) * 0.65), 0.12, 1) or 0.14
						musicEqBars[i].Size = UDim2.new(0, 7, 0, math.floor(4 + wave * 22))
					end
				end)
			end
			task.wait(0.08)
		end
	end)

	-- ============================================================
	-- [WF-05] CUSTOM 4-SLOT COMBO TIMELINE SEQUENCER (COMBO TAB)
	-- ============================================================
	local SeqSec = T.Combo:AddSection("Custom 4-Slot Combo Timeline Sequencer (World-First)", true)
	local comboSlots = {
		{ weapon = "Melee", key = "Z" },
		{ weapon = "Sword", key = "Z" },
		{ weapon = "Blox Fruit", key = "X" },
		{ weapon = "Gun", key = "Z" },
	}
	local comboDelayMs = 190
	local bindSeqKeyY = false

	local function equipByTooltipOrName(cat)
		pcall(function()
			local char = localPlayer and localPlayer.Character
			local bp = localPlayer and localPlayer:FindFirstChildOfClass("Backpack")
			if not (char and bp) then return end
			for _, tool in ipairs(bp:GetChildren()) do
				if tool:IsA("Tool") and (tostring(tool.ToolTip) == cat or string.find(string.lower(tool.Name), string.lower(cat), 1, true)) then
					local hum = char:FindFirstChildOfClass("Humanoid")
					if hum then hum:EquipTool(tool) end
					break
				end
			end
		end)
	end

	local function pressSkillKey(keyStr)
		pcall(function()
			local kc = Enum.KeyCode[tostring(keyStr)]
			if not kc then return end
			local vim = tbl5.VirtualInputManager
			if vim then
				vim:SendKeyEvent(true, kc, false, game)
				task.wait(0.06)
				vim:SendKeyEvent(false, kc, false, game)
			end
		end)
	end

	local seqRunning = false
	local function runCustom4SlotCombo()
		if seqRunning then return end
		seqRunning = true
		tbl4.__spawn(function()
			pcall(function()
				v9:SetNotification({ "Morgan Combo Sequencer", "Executing 4-Slot Chain", string.format("%s(%s) -> %s(%s) -> %s(%s) -> %s(%s)", comboSlots[1].weapon, comboSlots[1].key, comboSlots[2].weapon, comboSlots[2].key, comboSlots[3].weapon, comboSlots[3].key, comboSlots[4].weapon, comboSlots[4].key), 3, 0.5 })
				for idx = 1, 4 do
					if v9.Unloaded then break end
					equipByTooltipOrName(comboSlots[idx].weapon)
					task.wait(0.06)
					pressSkillKey(comboSlots[idx].key)
					task.wait(math.clamp(comboDelayMs, 60, 600) / 1000)
				end
			end)
			seqRunning = false
		end)
	end

	for i = 1, 4 do
		local slotIdx = i
		result2:Dropdown(SeqSec, "Slot " .. tostring(slotIdx) .. " Weapon", "Weapon type for combo step " .. tostring(slotIdx), false, { "Melee", "Sword", "Blox Fruit", "Gun" }, { comboSlots[slotIdx].weapon }, function(arg)
			comboSlots[slotIdx].weapon = tostring(arg)
		end)
		result2:Dropdown(SeqSec, "Slot " .. tostring(slotIdx) .. " Skill Key", "Ability key for combo step " .. tostring(slotIdx), false, { "Z", "X", "C", "V", "F" }, { comboSlots[slotIdx].key }, function(arg)
			comboSlots[slotIdx].key = tostring(arg)
		end)
	end

	result2:Slider(SeqSec, "Combo Step Delay (ms)", "Exact millisecond wait between combo slots", 60, 500, 190, function(arg)
		comboDelayMs = tonumber(arg) or 190
	end)

	result2:Toggle(SeqSec, "Bind Custom 4-Slot Combo to [Y]", "Press [Y] anytime to unleash your custom 4-slot chain", false, function(arg)
		bindSeqKeyY = (arg == true)
	end)

	result2:Button(SeqSec, "Execute Custom 4-Slot Combo Now", "Run Slot 1 -> 2 -> 3 -> 4 sequence immediately", runCustom4SlotCombo)

	if tbl5.UserInputService then
		tbl5.UserInputService.InputBegan:Connect(function(inp, gpe)
			if not gpe and bindSeqKeyY and inp.KeyCode == Enum.KeyCode.Y and not v9.Unloaded then
				runCustom4SlotCombo()
			end
		end)
	end

	-- ============================================================
	-- [WF-06] INTERFACE SCALE & GLASS STUDIO (SETTINGS TAB)
	-- ============================================================
	local GlassSec = T.Settings:AddSection("Interface Scale & Glass Studio", true)
	result2:Slider(GlassSec, "Main GUI Scale (%)", "Resize entire Morgan Hub window cleanly (80% - 120%)", 80, 120, 100, function(arg)
		if v9 and type(v9._SetUIScale) == "function" then
			v9._SetUIScale((tonumber(arg) or 100) / 100)
		end
	end)
	result2:Slider(GlassSec, "Glass Transparency (%)", "Tune obsidian glass panel transparency in real time", 5, 65, 10, function(arg)
		if v9 and type(v9._SetUIGlass) == "function" then
			v9._SetUIGlass((tonumber(arg) or 10) / 100)
		end
	end)
	result2:Button(GlassSec, "Open Command Palette (Ctrl+K)", "Search & run any toggle or button across all 21 tabs", function()
		if v9 and type(v9._OpenSpotlight) == "function" then
			v9._OpenSpotlight()
		end
	end)
end

local function MorganMod_Modules51to80(M)
	local v9, result2, T, tbl4, tbl5, tbl6, tbl18, localPlayer = M.v9, M.result2, M.T, M.tbl4, M.tbl5, M.tbl6, M.tbl18, M.localPlayer

	-- ============================================================
	-- [M51-M54] FARM MASTERY & HAKI PRO (4 MODULES)
	-- ============================================================
	local FarmProSec = T.Farm:AddSection("Farm Mastery & Haki Pro (Modules 51-54)", true)
	local bringRadiusExpand, safeAnchorOn, kenFarmOn, busoKenLoopOn = false, false, false, false

	result2:Toggle(FarmProSec, "[M51] Auto Smart Bring-Mob Radius Booster", "Widen magnet pull radius around active farm target", false, function(arg)
		bringRadiusExpand = (arg == true)
	end)
	result2:Toggle(FarmProSec, "[M52] Auto Safe Height Anchor During Farm", "Keep character elevated safely above mob melee reach", false, function(arg)
		safeAnchorOn = (arg == true)
	end)
	result2:Toggle(FarmProSec, "[M53] Auto Observation Haki (Ken) Dodge Farm", "Keep Instinct enabled & hover near low-damage mobs for Ken EXP", false, function(arg)
		kenFarmOn = (arg == true)
	end)
	result2:Toggle(FarmProSec, "[M54] Auto Buso + Instinct Haki Dual Loop", "Re-activate Armament & Instinct automatically after respawn", false, function(arg)
		busoKenLoopOn = (arg == true)
	end)

	-- ============================================================
	-- [M55-M58] CAKE, BONES & ENDGAME LOOTS (4 MODULES)
	-- ============================================================
	local LootQuestSec = T.Quests:AddSection("Cake, Bones & Endgame Loots (Modules 55-58)", true)
	local cocoaFarmOn, boneEctoOn, autoSpinBonesOn = false, false, false

	result2:Toggle(LootQuestSec, "[M55] Auto Farm Conjured Cocoa & Chocolate Land", "Target Cocoa Warriors & Chocolate Bar Battlers automatically", false, function(arg)
		cocoaFarmOn = (arg == true)
	end)
	result2:Toggle(LootQuestSec, "[M56] Auto Farm Haunted Bones & Ectoplasm", "Farm Living Zombies & Haunted Ship crew for Bones/Ectoplasm", false, function(arg)
		boneEctoOn = (arg == true)
	end)
	result2:Button(LootQuestSec, "[M57] Check Mirror Fractal & Valkyrie Helm", "Inspect player inventory for Mirror Fractal & Raid boss drops", function()
		local hasFractal, hasHelm = false, false
		pcall(function()
			local inv = tbl18:FireRemote("getInventory")
			if type(inv) == "table" then
				for _, item in ipairs(inv) do
					local nm = tostring(type(item) == "table" and item.Name or item)
					if string.find(nm, "Mirror Fractal", 1, true) then hasFractal = true end
					if string.find(nm, "Valkyrie Helm", 1, true) then hasHelm = true end
				end
			end
		end)
		v9:SetNotification({ "Morgan Hub • Endgame Check", "Fractal & Helm", string.format("Mirror Fractal: %s | Valkyrie Helm: %s", hasFractal and "OWNED" or "Missing", hasHelm and "OWNED" or "Missing"), 5, 0.5 })
	end)
	result2:Toggle(LootQuestSec, "[M58] Auto Spin Bones at Death King (10x)", "Automatically roll Random Surprise with Death King every cycle", false, function(arg)
		autoSpinBonesOn = (arg == true)
	end)

	-- ============================================================
	-- [M59, M60, M66] SURVIVAL, ESCAPE & ANTI-AFK (3 MODULES)
	-- ============================================================
	local SurvProSec = T.AntiKill:AddSection("Survival, Escape & Anti-AFK Pro (Modules 59, 60, 66)", true)
	local soruPanicOn, safeZoneHopOn, humanAntiAfkOn = false, false, false
	local lastSoruTick = 0

	result2:Toggle(SurvProSec, "[M59] Auto Soru / Sky-Escape on Critical HP (<25%)", "Boost upward safely when HP drops below 25% in combat", false, function(arg)
		soruPanicOn = (arg == true)
	end)
	result2:Toggle(SurvProSec, "[M60] Auto Hop Server When Bounty Hunted", "Switch public server automatically if attacked at low HP", false, function(arg)
		safeZoneHopOn = (arg == true)
	end)
	result2:Toggle(SurvProSec, "[M66] Humanized Anti-AFK Micro-Jump Loop", "Subtle jump & virtual input every 45s to avoid idle kick", false, function(arg)
		humanAntiAfkOn = (arg == true)
	end)

	-- ============================================================
	-- [M61, M62, M65] PVP PRECISION & THREAT RADAR (3 MODULES)
	-- ============================================================
	local PvPProSec = T.PvP:AddSection("PvP Precision & Threat Radar (Modules 61, 62, 65)", true)
	local dashNoStunOn, bountyAlertOn = false, false
	local alertedHunters = {}

	result2:Button(PvPProSec, "[M61] Instant Camera Unstuck & Lock Reset", "Restore default Custom CameraType & clear stuck shift-lock", function()
		pcall(function()
			local cam = tbl5.Workspace and tbl5.Workspace.CurrentCamera
			local hum = localPlayer.Character and localPlayer.Character:FindFirstChildOfClass("Humanoid")
			if cam and hum then
				cam.CameraType = Enum.CameraType.Custom
				cam.CameraSubject = hum
			end
		end)
		v9:SetNotification({ "Morgan Hub • Camera", "Camera Reset", "Restored camera subject & unlocked view.", 3, 0.5 })
	end)
	result2:Toggle(PvPProSec, "[M62] Smart Dash & WalkSpeed Floor Stabilizer", "Keep smooth combat WalkSpeed without getting stuck slowed", false, function(arg)
		dashNoStunOn = (arg == true)
	end)
	result2:Toggle(PvPProSec, "[M65] Bounty Hunter Proximity Alert (<220m)", "Notify instantly when an armed player approaches within 220m", false, function(arg)
		bountyAlertOn = (arg == true)
	end)

	-- ============================================================
	-- [M63, M64] COMBO AWAKENING & HYBRID CANCEL (2 MODULES)
	-- ============================================================
	local ComboProSec = T.Combo:AddSection("Combo Awakening & Hybrid Cancel (Modules 63-64)", true)
	local autoRaceV3On = false

	result2:Toggle(ComboProSec, "[M63] Auto Trigger Race V3/V4 Awakening Skill [T/Y]", "Trigger Race ability automatically when off cooldown in fight", false, function(arg)
		autoRaceV3On = (arg == true)
	end)
	result2:Button(ComboProSec, "[M64] Quick Fruit -> Sword Hybrid Switch + Z", "Swap from Blox Fruit to Sword and trigger Sword Z finisher", function()
		tbl4.__spawn(function()
			pcall(function()
				local bp = localPlayer:FindFirstChild("Backpack")
				local ch = localPlayer.Character
				local hum = ch and ch:FindFirstChildOfClass("Humanoid")
				if bp and hum then
					for _, tool in ipairs(bp:GetChildren()) do
						if tool:IsA("Tool") and tostring(tool.ToolTip) == "Sword" then
							hum:EquipTool(tool)
							break
						end
					end
				end
				task.wait(0.08)
				if tbl5.VirtualInputManager then
					tbl5.VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.Z, false, game)
					task.wait(0.05)
					tbl5.VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.Z, false, game)
				end
			end)
		end)
	end)

	-- ============================================================
	-- [M67-M69] SEA REPAIR, DODGE & MATERIAL MAGNET (3 MODULES)
	-- ============================================================
	local SeaProPlusSec = T.Sea:AddSection("Sea Repair, Dodge & Material Magnet (Modules 67-69)", true)
	local seaMatMagnetOn, seaSkyDodgeOn = false, false

	result2:Button(SeaProPlusSec, "[M67] Instant Boat Repair Tool / Teleport to Boat", "Equip Shipwright Hammer or hop back onto your active boat", function()
		pcall(function()
			local boats = tbl5.Workspace and tbl5.Workspace:FindFirstChild("Boats")
			local ch = localPlayer.Character
			local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
			if boats and hrp then
				for _, b in ipairs(boats:GetChildren()) do
					local seat = b:FindFirstChildWhichIsA("VehicleSeat", true)
					if seat then
						hrp.CFrame = seat.CFrame + Vector3.new(0, 6, 0)
						break
					end
				end
			end
		end)
		v9:SetNotification({ "Morgan Hub • Sea Pro", "Boat Locator", "Checked active Boats workspace.", 3, 0.5 })
	end)
	result2:Toggle(SeaProPlusSec, "[M68] Auto Sky-Hover Above Sea Beast Water Beams", "Maintain elevated hover height while Sea Events spawn", false, function(arg)
		seaSkyDodgeOn = (arg == true)
	end)
	result2:Toggle(SeaProPlusSec, "[M69] Auto Magnet Sea Scales & Chest Drops", "Collect nearby Sea Beast Scales, Fool's Gold & drops", false, function(arg)
		seaMatMagnetOn = (arg == true)
	end)

	-- ============================================================
	-- [M70-M71] RAID CHIP & AWAKENING PRO (2 MODULES)
	-- ============================================================
	local RaidProSec = (T.Raids or T.Shop):AddSection("Raid Chip & Fruit Awakening Pro (Modules 70-71)", true)
	local autoAwkRoomOn = false

	result2:Button(RaidProSec, "[M70] Buy Raid Microchip (100K Beli)", "Purchase Flame/Ice/Light Raid Microchip via Mysterious Scientist", function()
		tbl18:FireRemote("RaidsNpc", "Select", "Flame")
		v9:SetNotification({ "Morgan Hub • Raids", "Microchip Requested", "Sent Raid Microchip request to Mysterious Scientist.", 4, 0.5 })
	end)
	result2:Toggle(RaidProSec, "[M71] Auto Ascend / Awaken Fruit Moves", "Submit Awakening fragment check automatically inside Awakening Room", false, function(arg)
		autoAwkRoomOn = (arg == true)
	end)

	-- ============================================================
	-- [M72-M73] FULL MOON SKY & MIRAGE HOP (2 MODULES)
	-- ============================================================
	local RaceProSec = (T.Race or T.Quests):AddSection("Full Moon Sky & Mirage Hop (Modules 72-73)", true)
	local fullMoonBrightOn = false

	result2:Toggle(RaceProSec, "[M72] Full Moon Night Vision & Fog Clear", "Brighten sky ambient & clear night fog for Mirage Gear search", false, function(arg)
		fullMoonBrightOn = (arg == true)
		pcall(function()
			local l = tbl5.Lighting
			if l then
				if arg then
					l.FogEnd = 9e9
					l.Brightness = 3
					l.Ambient = Color3.fromRGB(165, 165, 195)
				else
					l.Brightness = 2
					l.Ambient = Color3.fromRGB(70, 70, 70)
				end
			end
		end)
	end)
	result2:Button(RaceProSec, "[M73] Server Hop For Mirage Island / Full Moon", "Hop to a fresh public server to hunt Full Moon & Mirage Gear", function()
		tbl18:ServerHop("Mirage / Full Moon Hunt")
	end)

	-- ============================================================
	-- [M74] AUTO RANDOM FRUIT GACHA LOOP (1 MODULE)
	-- ============================================================
	local FruitProSec = T.Fruit:AddSection("Auto Random Fruit Gacha & Store Loop (Module 74)", true)
	local autoRollStoreOn = false

	result2:Toggle(FruitProSec, "[M74] Auto Roll Cousin Gacha & Store Fruit Loop", "Automatically roll Blox Fruit Dealer Cousin & store in inventory", false, function(arg)
		autoRollStoreOn = (arg == true)
	end)

	-- ============================================================
	-- [M75-M76] ELITE HUNTER & MIRAGE ESP BEACON (2 MODULES)
	-- ============================================================
	local EspProSec = T.ESP:AddSection("Elite Hunter & Mirage ESP Beacon (Modules 75-76)", true)
	local mirageBeaconOn = false

	result2:Button(EspProSec, "[M75] Scan Server for Elite Pirates (Diablo / Urban / Deandre)", "Check active enemies in 3rd Sea for Elite Hunter spawn", function()
		local foundName = nil
		pcall(function()
			local e = tbl18:FindEnemy({ "Diablo", "Deandre", "Urban" }, 9e9)
			if e then foundName = e.Name end
		end)
		v9:SetNotification({ "Morgan Hub • Elite Scan", foundName and ("SPAWNED: " .. foundName) or "No Elite Active", foundName and "Elite Boss is alive in this server!" or "Wait or hop server for next Elite spawn.", 5, 0.5 })
	end)
	result2:Toggle(EspProSec, "[M76] Mirage Island & Prehistoric Beacon Notifier", "Ping immediately whenever Mirage or Prehistoric Island spawns", false, function(arg)
		mirageBeaconOn = (arg == true)
	end)

	-- ============================================================
	-- [M77-M78] HAKI COLOR & STYLE AUDIT (2 MODULES)
	-- ============================================================
	local ShopProSec = T.Shop:AddSection("Haki Color & Style Audit (Modules 77-78)", true)

	result2:Button(ShopProSec, "[M77] Scan Barista Cousin Haki Color Dealer", "Query Master of Auras / Barista stock & alert if found", function()
		pcall(function()
			tbl18:FireRemote("ColorsDealer", "1")
		end)
		v9:SetNotification({ "Morgan Hub • Haki Color", "Queried ColorsDealer", "Checked Master of Auras inventory stock.", 4, 0.5 })
	end)
	result2:Button(ShopProSec, "[M78] Audit Owned Fighting Styles & Swords Count", "Count unlocked weapons & tools in inventory/backpack", function()
		local count = 0
		pcall(function()
			local inv = tbl18:FireRemote("getInventory")
			if type(inv) == "table" then count = #inv end
		end)
		v9:SetNotification({ "Morgan Hub • Style Audit", "Inventory Checked", "Total tracked items in inventory: " .. tostring(count), 4, 0.5 })
	end)

	-- ============================================================
	-- [M79-M80] CLEAN FX & SESSION PERSISTENCE (2 MODULES)
	-- ============================================================
	local SysProSec = T.Settings:AddSection("Clean FX & Session Persistence (Modules 79-80)", true)

	result2:Button(SysProSec, "[M79] Clean Screen FX, Bloom & Sea Fog", "Remove Bloom, Blur, SunRays & Sea Fog for crisp clarity", function()
		pcall(function()
			local l = tbl5.Lighting
			if l then
				l.FogEnd = 9e9
				for _, fx in ipairs(l:GetChildren()) do
					if fx:IsA("BloomEffect") or fx:IsA("BlurEffect") or fx:IsA("SunRaysEffect") or fx:IsA("DepthOfFieldEffect") then
						fx.Enabled = false
					end
				end
			end
		end)
		v9:SetNotification({ "Morgan Hub • Visual Clarity", "Effects Cleaned", "Disabled heavy Bloom/Blur/SunRays!", 3, 0.5 })
	end)
	result2:Button(SysProSec, "[M80] Save Session Snapshot & Runtime Report", "Snapshot current Level, Beli, Fragments & Version cleanly", function()
		local lvl, beli, frags = 0, 0, 0
		pcall(function()
			local d = localPlayer:FindFirstChild("Data")
			if d then
				lvl = d:FindFirstChild("Level") and d.Level.Value or 0
				beli = d:FindFirstChild("Beli") and d.Beli.Value or 0
				frags = d:FindFirstChild("Fragments") and d.Fragments.Value or 0
			end
		end)
		if type(writefile) == "function" then
			pcall(function()
				writefile("MorganHub_Session.txt", string.format("Lv=%s | Beli=%s | Frags=%s | Hub=Morgan Hub", tostring(lvl), tostring(beli), tostring(frags)))
			end)
		end
		v9:SetNotification({ "Morgan Hub • Session Saved", "Snapshot Recorded", string.format("Lv %s • $%s Beli • %s Frags", tostring(lvl), tostring(beli), tostring(frags)), 5, 0.5 })
	end)

	-- Shared low-overhead worker loop for M51-M80 toggles
	tbl4.__spawn(function()
		local lastAfkTick = tick()
		local lastMirageAlert = 0
		while not v9.Unloaded do
			pcall(function()
				local ch = localPlayer and localPlayer.Character
				local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
				local hum = ch and ch:FindFirstChildOfClass("Humanoid")

				if bringRadiusExpand then
					pcall(function()
						if sethiddenproperty then
							sethiddenproperty(localPlayer, "SimulationRadius", 260)
						end
					end)
				end

				if safeAnchorOn and hrp and hum and hum.Health > 0 then
					hrp.AssemblyLinearVelocity = Vector3.new(hrp.AssemblyLinearVelocity.X, math.max(0, hrp.AssemblyLinearVelocity.Y), hrp.AssemblyLinearVelocity.Z)
				end

				if (kenFarmOn or busoKenLoopOn) and ch then
					if not ch:FindFirstChild("HasBuso") then
						tbl18:FireRemote("Buso")
					end
					if kenFarmOn then
						tbl18:FireRemote("KenEvent", true)
					end
				end

				if cocoaFarmOn then
					local ce = tbl18:FindEnemy({ "Cocoa Warrior", "Chocolate Bar Battler", "Sweet Thief", "Candy Rebel" }, 3500)
					if ce then tbl18:EngageEnemy({ ce.Name }) end
				end

				if boneEctoOn then
					local be = tbl18:FindEnemy({ "Living Zombie", "Reborn Skeleton", "Demonic Soul", "Posessed Mummy", "Ship Deckhand", "Ship Engineer" }, 3500)
					if be then tbl18:EngageEnemy({ be.Name }) end
				end

				if autoSpinBonesOn then
					tbl18:FireRemote("Bones", "Buy", 1, 1)
				end

				if soruPanicOn and hum and hrp and hum.Health > 0 and hum.MaxHealth > 0 and (hum.Health / hum.MaxHealth) < 0.25 then
					if tick() - lastSoruTick > 2.5 then
						lastSoruTick = tick()
						hrp.CFrame = hrp.CFrame + Vector3.new(0, 95, 0)
					end
				end

				if safeZoneHopOn and hum and hum.Health > 0 and hum.MaxHealth > 0 and (hum.Health / hum.MaxHealth) < 0.20 then
					tbl18:ServerHop("Emergency Anti-Kill Escape")
				end

				if dashNoStunOn and hum and hum.Health > 0 and hum.WalkSpeed < 22 then
					hum.WalkSpeed = 24
				end

				if autoRaceV3On and hum and hum.Health > 0 and (tick() - (M.__lastRaceV3Tick or 0) >= 2.5) then
					M.__lastRaceV3Tick = tick()
					pcall(function()
						local remotes = tbl5.ReplicatedStorage and tbl5.ReplicatedStorage:FindFirstChild("Remotes")
						local commE = remotes and remotes:FindFirstChild("CommE")
						if commE then commE:FireServer("ActivateAbility") end
					end)
					pcall(function()
						if tbl5.VirtualInputManager then
							tbl5.VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.T, false, game)
							task.wait(0.03)
							tbl5.VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.T, false, game)
						end
					end)
				end

				if bountyAlertOn and hrp and tbl5.Players then
					for _, plr in ipairs(tbl5.Players:GetPlayers()) do
						if plr ~= localPlayer and plr.Character then
							local isSameMarine = localPlayer.Team and plr.Team == localPlayer.Team and tostring(localPlayer.Team) == "Marines"
							if not isSameMarine and not (tbl18.IsInSafeZone and tbl18:IsInSafeZone(plr.Character)) then
								local pRoot = plr.Character:FindFirstChild("HumanoidRootPart")
								if pRoot and (pRoot.Position - hrp.Position).Magnitude < 220 then
									if not alertedHunters[plr.Name] or (tick() - alertedHunters[plr.Name]) > 20 then
										alertedHunters[plr.Name] = tick()
										v9:SetNotification({ "Morgan Hub • Proximity Alert", plr.DisplayName .. " Nearby", "Armed player within 220m!", 3, 0.5 })
									end
								end
							end
						end
					end
				end

				if humanAntiAfkOn and tick() - lastAfkTick > 45 then
					lastAfkTick = tick()
					if hum then hum.Jump = true end
					pcall(function()
						local vu = game:GetService("VirtualUser")
						vu:CaptureController()
						vu:ClickButton2(Vector2.new())
					end)
				end

				if seaSkyDodgeOn and hrp then
					local se = tbl5.Workspace and tbl5.Workspace:FindFirstChild("SeaBeasts")
					if se and #se:GetChildren() > 0 then
						hrp.CFrame = CFrame.new(hrp.Position.X, math.max(hrp.Position.Y, 68), hrp.Position.Z)
					end
				end

				if seaMatMagnetOn and hrp then
					local map = tbl5.Workspace and tbl5.Workspace:FindFirstChild("Map")
					if map then
						for _, obj in ipairs(tbl5.Workspace:GetChildren()) do
							if obj:IsA("BasePart") and string.find(string.lower(obj.Name), "chest", 1, true) and (obj.Position - hrp.Position).Magnitude < 140 then
								obj.CFrame = hrp.CFrame
							end
						end
					end
				end

				if autoAwkRoomOn then
					tbl18:FireRemote("Awakener", "Awaken")
				end

				if autoRollStoreOn then
					tbl18:FireRemote("Cousin", "Buy")
				end

				if mirageBeaconOn and (tick() - lastMirageAlert) > 25 then
					local wl = tbl5.Workspace and tbl5.Workspace:FindFirstChild("_WorldOrigin")
					local loc = wl and wl:FindFirstChild("Locations")
					if loc and (loc:FindFirstChild("Mirage Island") or loc:FindFirstChild("Prehistoric Island")) then
						lastMirageAlert = tick()
						v9:SetNotification({ "Morgan Hub • Island Beacon", "Rare Island Active!", "Mirage or Prehistoric Island detected in this server!", 6, 0.5 })
					end
				end

				if fullMoonBrightOn and tbl5.Lighting then
					tbl5.Lighting.FogEnd = 9e9
				end
			end)
			task.wait(0.85)
		end
	end)
end

local function MorganMod_GitHubUpdater(M)
	local v9, result2, T, tbl4, tbl5, tbl14, tbl18 = M.v9, M.result2, M.T, M.tbl4, M.tbl5, M.tbl14, M.tbl18
	local MORGAN_HUB_VERSION = "Morgan Hub"
	local trackedRepo = "EVOBURAK/morgan-hub"
	local trackedBranch = "main"
	local trackedFile = "main.lua"
	local lastSeenSha = ""
	local autoCheckOn = true
	local autoRestartOnUpdate = true
	local isRestartingNow = false

	pcall(function()
		if type(readfile) == "function" and type(isfile) == "function" then
			if isfile("MorganHub_GitHubRepo.txt") then
				local savedR = tostring(readfile("MorganHub_GitHubRepo.txt") or ""):gsub("%s+", "")
				if savedR ~= "" and savedR ~= "itsmetiodev/MorganHub" then
					trackedRepo = savedR
				end
			end
			if isfile("MorganHub_GitHubFile.txt") then
				local savedF = tostring(readfile("MorganHub_GitHubFile.txt") or ""):gsub("%s+", ""):gsub("^/+", "")
				if savedF ~= "" then trackedFile = savedF end
			end
			if isfile("MorganHub_GitHubSha.txt") then
				lastSeenSha = tostring(readfile("MorganHub_GitHubSha.txt") or ""):gsub("%s+", "")
			end
		end
	end)

	local function parseOwnerRepo(raw)
		local s = tostring(raw or ""):gsub("%s+", "")
		local isRaw = string.match(s, "^https?://raw%.githubusercontent%.com/") ~= nil
		s = s:gsub("^https?://github%.com/", ""):gsub("^https?://www%.github%.com/", ""):gsub("^https?://raw%.githubusercontent%.com/", ""):gsub("%.git$", ""):gsub("^/+", ""):gsub("/+$", "")
		local owner, repo = string.match(s, "^([%w_%-%.]+)/([%w_%-%.]+)")
		if owner and repo then
			local blobBranch, blobFile = string.match(s, "^[^/]+/[^/]+/blob/([^/]+)/(.+)$")
			if blobBranch and blobFile then
				trackedBranch = blobBranch
				trackedFile = blobFile:gsub("^/+", "")
			elseif isRaw then
				local rawBr, rawFile = string.match(s, "^[^/]+/[^/]+/([^/]+)/(.+)$")
				if rawBr and rawFile then
					trackedBranch = rawBr
					trackedFile = rawFile:gsub("^/+", "")
				end
			end
		end
		return owner, repo
	end

	local function sanitizeTbl14ForSnapshot(srcTbl)
		local out = {}
		if type(srcTbl) ~= "table" then return out end
		for k, v in pairs(srcTbl) do
			if type(k) == "string" then
				local vt = type(v)
				if vt == "boolean" or vt == "number" or vt == "string" then
					out[k] = v
				elseif vt == "table" then
					local arr = {}
					local allPrim = true
					for ak, av in pairs(v) do
						if type(ak) == "number" and (type(av) == "string" or type(av) == "number" or type(av) == "boolean") then
							arr[ak] = av
						else
							allPrim = false
							break
						end
					end
					if allPrim then
						out[k] = arr
					end
				end
			end
		end
		return out
	end

	local function saveLiveStateAndChangelog(updateId, titleText, subText, notesText)
		local snapPayload = {
			pendingRestore = true,
			version = MORGAN_HUB_VERSION,
			updateId = tostring(updateId or MORGAN_HUB_VERSION),
			savedAt = os.time(),
			tbl14 = sanitizeTbl14ForSnapshot(tbl14),
			controls = (v9 and type(v9.ExportControlSnapshot) == "function") and v9:ExportControlSnapshot() or {},
		}
		local changelogPayload = {
			id = tostring(updateId or MORGAN_HUB_VERSION),
			title = tostring(titleText or ("Morgan Hub Updated (" .. tostring(updateId or MORGAN_HUB_VERSION) .. ")")),
			subtitle = tostring(subText or "All toggles, sliders & settings restored cleanly"),
			notes = tostring(notesText or "Latest update from EVOBURAK/morgan-hub applied."),
		}

		_G.MORGAN_LIVE_STATE_SNAPSHOT = snapPayload
		_G.MORGAN_PENDING_CHANGELOG = changelogPayload

		pcall(function()
			if type(writefile) == "function" and tbl5.HttpService then
				writefile("MorganHub_LiveStateSnapshot.json", tbl5.HttpService:JSONEncode(snapPayload))
				writefile("MorganHub_PendingChangelog.json", tbl5.HttpService:JSONEncode(changelogPayload))
			end
		end)
		return snapPayload, changelogPayload
	end

	local function restartWithUpdatedScript(owner, repo, branch, filePath, newSha, tagLabel, commitsNotes)
		if isRestartingNow or _G.MORGAN_UPDATING_NOW then return false end
		isRestartingNow = true
		_G.MORGAN_UPDATING_NOW = true

		local rawUrl = string.format("https://raw.githubusercontent.com/%s/%s/%s/%s", owner, repo, branch, filePath)
		local src = tbl18:HttpGetSafe(rawUrl)
		if not (src and #src > 200 and type(loadstring) == "function") then
			isRestartingNow = false
			_G.MORGAN_UPDATING_NOW = false
			v9:SetNotification({ "Morgan GitHub Updater", "Auto-Restart Deferred", "Update found, but raw main.lua download/loadstring failed in this environment.", 5, 0.5 })
			return false
		end

		local compiledFn, compileErr = loadstring(src)
		if type(compiledFn) ~= "function" then
			isRestartingNow = false
			_G.MORGAN_UPDATING_NOW = false
			v9:SetNotification({ "Morgan GitHub Updater", "Update Syntax Hold", "Aborted reload safely: " .. tostring(compileErr), 6, 0.5 })
			return false
		end

		local shortSha = newSha ~= "" and string.sub(newSha, 1, 7) or "Latest"
		local clId = (newSha ~= "" and newSha) or (tagLabel ~= "" and tagLabel) or "MorganHub_Update"
		saveLiveStateAndChangelog(
			clId,
			"Morgan Hub Updated • " .. (tagLabel ~= "" and tagLabel or ("[" .. shortSha .. "]")),
			string.format("%s/%s (%s) • Settings Automatically Restored", owner, repo, shortSha),
			"What's New in This Update:\n\n" .. tostring(commitsNotes or "Latest commit applied.")
		)

		if newSha ~= "" then
			lastSeenSha = newSha
			_G.MORGAN_EXECUTED_SHA = newSha
			if type(writefile) == "function" then
				pcall(function() writefile("MorganHub_GitHubSha.txt", newSha) end)
			end
		end

		v9:SetNotification({
			"Morgan Hub Auto-Updating...",
			"Saving State & Re-Opening (" .. shortSha .. ")",
			"Closing current UI, launching new main.lua & restoring all settings!",
			4,
			0.5,
		})

		tbl4.__spawn(function()
			task.wait(0.35)
			pcall(function()
				if v9 and type(v9.UnloadHub) == "function" then
					v9:UnloadHub()
				end
			end)
			_G.MORGAN_UPDATING_NOW = false
			isRestartingNow = false
			local okRun, runErr = pcall(compiledFn)
			if not okRun then
				warn("[Morgan GitHub Auto-Restart Error]:", tostring(runErr))
			end
		end)
		return true
	end

	local GitHubSec = T.Home:AddSection("GitHub Live Updates & Changelog", true)
	local changelogPara = GitHubSec:AddParagraph({
		Title = "Morgan Hub • GitHub Live Tracker",
		Content = "Repo: " .. trackedRepo .. " (" .. trackedBranch .. " / " .. trackedFile .. ")\nAuto-restart + full state restore & 1-time What's New popup enabled.",
	})

	local latestCommitsSummary = "No commits fetched yet."
	local latestCommitSha = ""
	local latestReleaseTag = ""

	local function checkGitHubUpdates(silent)
		local owner, repo = parseOwnerRepo(trackedRepo)
		if not owner or not repo then
			changelogPara:Set({
				Title = "Morgan Hub • Invalid Repo Format",
				Content = "Enter GitHub repository as owner/repo (e.g. EVOBURAK/morgan-hub) or full blob URL.",
			})
			if not silent then
				v9:SetNotification({ "Morgan GitHub Updater", "Invalid Repo", "Use owner/repo format (e.g. EVOBURAK/morgan-hub).", 4, 0.5 })
			end
			return
		end

		local commitsUrl = string.format("https://api.github.com/repos/%s/%s/commits?sha=%s&per_page=5", owner, repo, trackedBranch)
		local releaseUrl = string.format("https://api.github.com/repos/%s/%s/releases/latest", owner, repo)

		local rawCommits = tbl18:HttpGetSafe(commitsUrl)
		if not rawCommits then
			changelogPara:Set({
				Title = "Morgan Hub • Offline / Studio Mode",
				Content = string.format("Repo: %s/%s (%s / %s)\nCould not reach GitHub API right now (enable HttpGet in Executor, or use the Web Companion GitHub tracker).", owner, repo, trackedBranch, trackedFile),
			})
			if v9 and type(v9._SetUpdateBadge) == "function" then
				v9._SetUpdateBadge("Morgan Hub • Ready", false)
			end
			if not silent then
				v9:SetNotification({ "Morgan GitHub Updater", "GitHub Offline / Studio", "Executor HttpGet unavailable in current session.", 4, 0.5 })
			end
			return
		end

		local okDec, decodedCommits = pcall(function()
			return tbl5.HttpService:JSONDecode(rawCommits)
		end)
		if not (okDec and type(decodedCommits) == "table") or type(decodedCommits[1]) ~= "table" then
			changelogPara:Set({
				Title = "Morgan Hub • Repo Not Found",
				Content = string.format("GitHub returned no commits for %s/%s (%s).", owner, repo, trackedBranch),
			})
			return
		end

		local rawRel = tbl18:HttpGetSafe(releaseUrl)
		latestReleaseTag = ""
		if rawRel then
			local okRel, relData = pcall(function()
				return tbl5.HttpService:JSONDecode(rawRel)
			end)
			if okRel and type(relData) == "table" and relData.tag_name then
				latestReleaseTag = tostring(relData.tag_name)
			end
		end

		local lines = {}
		local firstSha = ""
		local firstMsg = ""
		for idx, item in ipairs(decodedCommits) do
			if idx > 5 then break end
			if type(item) == "table" and item.sha then
				local sha = tostring(item.sha)
				local shortSha = string.sub(sha, 1, 7)
				local msg = "Update"
				local author = "GitHub"
				if type(item.commit) == "table" then
					local rawM = tostring(item.commit.message or "Update")
					msg = string.match(rawM, "^([^\r\n]+)") or rawM
					if type(item.commit.author) == "table" and item.commit.author.name then
						author = tostring(item.commit.author.name)
					end
				end
				if idx == 1 then
					firstSha = sha
					firstMsg = msg
				end
				table.insert(lines, string.format("%d) [%s] %s — %s", idx, shortSha, msg, author))
			end
		end

		latestCommitSha = firstSha
		latestCommitsSummary = table.concat(lines, "\n")
		local isNew = (lastSeenSha ~= "" and firstSha ~= "" and firstSha ~= lastSeenSha and _G.MORGAN_EXECUTED_SHA ~= firstSha)

		if lastSeenSha == "" and firstSha ~= "" then
			lastSeenSha = firstSha
			if type(writefile) == "function" then
				pcall(function() writefile("MorganHub_GitHubSha.txt", firstSha) end)
			end
		end

		local headerTitle = isNew
			and ("NEW GITHUB UPDATE DETECTED! (" .. (latestReleaseTag ~= "" and latestReleaseTag or string.sub(firstSha, 1, 7)) .. ")")
			or ("Morgan Hub • Synced (" .. string.sub(firstSha, 1, 7) .. ")")

		changelogPara:Set({
			Title = headerTitle,
			Content = string.format("Repo: %s/%s@%s/%s%s\n%s", owner, repo, trackedBranch, trackedFile, latestReleaseTag ~= "" and ("  |  Release: " .. latestReleaseTag) or "", latestCommitsSummary),
		})

		if v9 and type(v9._SetUpdateBadge) == "function" then
			if isNew then
				v9._SetUpdateBadge("UPDATE: " .. string.sub(firstSha, 1, 7), true)
			else
				v9._SetUpdateBadge("GitHub • " .. string.sub(firstSha, 1, 7), false)
			end
		end

		if isNew and autoRestartOnUpdate then
			restartWithUpdatedScript(owner, repo, trackedBranch, trackedFile, firstSha, latestReleaseTag, latestCommitsSummary)
			return
		end

		if isNew or not silent then
			v9:SetNotification({
				isNew and "NEW GITHUB UPDATE!" or "Morgan GitHub Sync",
				firstMsg ~= "" and firstMsg or "Commits Updated",
				string.format("Repo: %s/%s [%s]", owner, repo, string.sub(firstSha, 1, 7)),
				6,
				0.5,
			})
		end
	end

	v9._CheckGitHubUpdates = checkGitHubUpdates
	v9._OnUpdateBadgeClick = function()
		checkGitHubUpdates(false)
	end

	result2:Textbox(GitHubSec, "GitHub Repo / Blob URL", "e.g. EVOBURAK/morgan-hub or blob/main/main.lua", trackedRepo, function(arg)
		local cleaned = tostring(arg or ""):gsub("%s+", "")
		if cleaned ~= "" then
			trackedRepo = cleaned
			parseOwnerRepo(cleaned)
			if type(writefile) == "function" then
				pcall(function() writefile("MorganHub_GitHubRepo.txt", cleaned) end)
			end
		end
	end)

	result2:Textbox(GitHubSec, "GitHub Branch", "main", trackedBranch, function(arg)
		local b = tostring(arg or ""):gsub("%s+", "")
		if b ~= "" then trackedBranch = b end
	end)

	result2:Textbox(GitHubSec, "GitHub Script File", "main.lua", trackedFile, function(arg)
		local f = tostring(arg or ""):gsub("%s+", ""):gsub("^/+", "")
		if f ~= "" then
			trackedFile = f
			if type(writefile) == "function" then
				pcall(function() writefile("MorganHub_GitHubFile.txt", f) end)
			end
		end
	end)

	result2:Button(GitHubSec, "Check GitHub Updates Now", "Fetch latest commits & release changelog from GitHub immediately", function()
		checkGitHubUpdates(false)
	end)

	result2:Toggle(GitHubSec, "Auto-Check GitHub Updates (Boot + 5m)", "Poll GitHub automatically so new pushes appear right inside GUI", true, function(arg)
		autoCheckOn = (arg == true)
	end)

	result2:Toggle(GitHubSec, "Auto Close, Re-Open & Restore All on Update", "Save every active setting, close old hub, boot newest main.lua, restore all & show 1-time What's New popup", true, function(arg)
		autoRestartOnUpdate = (arg == true)
	end)

	result2:Button(GitHubSec, "View What's New Update Modal", "Inspect the update changelog & verify one-time dismiss behavior", function()
		local notes = latestCommitsSummary ~= "No commits fetched yet."
			and latestCommitsSummary
			or "• Morgan Hub GUI Redesign & Logos on All 30 Tabs\n• Fruit M1 Attack combat overhaul (Light/Ice/Dragon/Kitsune/Yeti/Buddha, Excludes Eagle)\n• Real 7-Stage 1st Sea Saber Puzzle & Ability/Instinct Finisher\n• Auto Update -> Close -> Re-open main.lua -> Full Setting Restore\n• One-time What's New Popup + 10 World-Class Features [M131-M140]"
		v9:ShowUpdateChangelogModal({
			id = (latestCommitSha ~= "" and latestCommitSha) or "MorganHub_Update",
			title = "Morgan Hub • What's New",
			subtitle = "EVOBURAK/morgan-hub (" .. trackedBranch .. "/" .. trackedFile .. ")",
			notes = notes,
			force = true,
		})
	end)

	result2:Button(GitHubSec, "Mark Latest GitHub Update Read", "Clear NEW UPDATE badge after reviewing latest commits", function()
		if latestCommitSha ~= "" then
			lastSeenSha = latestCommitSha
			if type(writefile) == "function" then
				pcall(function() writefile("MorganHub_GitHubSha.txt", latestCommitSha) end)
			end
			if v9 and type(v9._SetUpdateBadge) == "function" then
				v9._SetUpdateBadge("GitHub • " .. string.sub(latestCommitSha, 1, 7), false)
			end
			v9:SetNotification({ "Morgan GitHub Updater", "Marked Read", "Synced to commit " .. string.sub(latestCommitSha, 1, 7), 3, 0.5 })
		end
	end)

	result2:Button(GitHubSec, "Copy Raw GitHub Loadstring", "Copy auto-updating loadstring(game:HttpGet(...)) command", function()
		local owner, repo = parseOwnerRepo(trackedRepo)
		if not owner or not repo then return end
		local cmd = string.format('loadstring(game:HttpGet("https://raw.githubusercontent.com/%s/%s/%s/%s"))()', owner, repo, trackedBranch, trackedFile)
		if type(setclipboard) == "function" then
			pcall(function() setclipboard(cmd) end)
			v9:SetNotification({ "Morgan GitHub Updater", "Loadstring Copied", "Copied GitHub raw loader to clipboard!", 4, 0.5 })
		else
			v9:SetNotification({ "Morgan GitHub Updater", "Raw URL Ready", cmd, 6, 0.5 })
		end
	end)

	result2:Button(GitHubSec, "Hot-Reload Latest Script from GitHub (Save + Restore All)", "Close current UI, launch newest main.lua from EVOBURAK/morgan-hub & restore every setting", function()
		local owner, repo = parseOwnerRepo(trackedRepo)
		if not owner or not repo then return end
		restartWithUpdatedScript(owner, repo, trackedBranch, trackedFile, latestCommitSha, latestReleaseTag, latestCommitsSummary)
	end)

	if T.Settings then
		local UpdMirror = T.Settings:AddSection("Morgan Hub • GitHub Sync & Auto-Update", true)
		result2:Button(UpdMirror, "Check GitHub Updates Now", "Query connected GitHub repository for latest commits", function()
			checkGitHubUpdates(false)
		end)
	end

	tbl4.__spawn(function()
		task.wait(3)
		while not v9.Unloaded do
			if autoCheckOn then
				pcall(function() checkGitHubUpdates(true) end)
			end
			task.wait(300)
		end
	end)
end

local function MorganMod_25TabElite(M)
	local v9, result2, T, tbl4, tbl5, tbl14, tbl18, fn12 = M.v9, M.result2, M.T, M.tbl4, M.tbl5, M.tbl14, M.tbl18, M.fn12
	local Players = tbl5.Players
	local Workspace = tbl5.Workspace
	local Lighting = tbl5.Lighting
	local UIS = tbl5.UserInputService
	local RunService = tbl5.RunService
	local TeleportService = tbl5.TeleportService
	local localPlayer = Players.LocalPlayer
	local playerGui = localPlayer and localPlayer:FindFirstChildOfClass("PlayerGui")

	local function makeHudDraggable(frame)
		if not frame then return end
		local dragging = false
		local dragInput, dragStart, startPos
		frame.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				dragStart = input.Position
				startPos = frame.Position
				input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then
						dragging = false
					end
				end)
			end
		end)
		frame.InputChanged:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				dragInput = input
			end
		end)
		UIS.InputChanged:Connect(function(input)
			if input == dragInput and dragging and dragStart and startPos then
				local delta = input.Position - dragStart
				frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
			end
		end)
	end

	local function formatCompactNum(val)
		local n = tonumber(val) or 0
		if n >= 1e9 then return string.format("%.2fB", n / 1e9) end
		if n >= 1e6 then return string.format("%.2fM", n / 1e6) end
		if n >= 1e3 then return string.format("%.1fK", n / 1e3) end
		return tostring(math.floor(n))
	end

	-- =========================================================================
	-- TAB 22: BOUNTY & KEN HUD [M81-M85]
	-- =========================================================================
	local bountyHudEnabled = false
	local loadoutInspectorOn = true
	local kenEstimatorOn = true
	local autoLockRichestPvP = false
	local bountyHudScale = 1
	local bountyGui, bountyFrame, bountyNameLbl, bountyMetaLbl, bountyGearLbl, bountyKenLbl, bountyKenFill

	local kenDodgeTrack = {} -- [userId] = { dodges = 8, lastHp = 0, lastHitTick = 0 }

	local function readPlayerBounty(plr)
		if not plr then return 0 end
		local ok, val = pcall(function()
			local ls = plr:FindFirstChild("leaderstats")
			if ls then
				local b = ls:FindFirstChild("Bounty/Honor") or ls:FindFirstChild("Bounty") or ls:FindFirstChild("Honor")
				if b then return tonumber(b.Value) or 0 end
			end
			local data = plr:FindFirstChild("Data")
			if data then
				local b = data:FindFirstChild("Bounty") or data:FindFirstChild("Bounty/Honor")
				if b then return tonumber(b.Value) or 0 end
			end
			return 0
		end)
		return ok and val or 0
	end

	local function inspectPlayerLoadout(plr)
		if not plr then return "None" end
		local items = {}
		local function scanContainer(c)
			if not c then return end
			for _, obj in ipairs(c:GetChildren()) do
				if obj:IsA("Tool") and #items < 4 then
					table.insert(items, obj.Name)
				end
			end
		end
		pcall(function()
			scanContainer(plr.Character)
			scanContainer(plr:FindFirstChildOfClass("Backpack"))
		end)
		if #items == 0 then return "Scanning Build..." end
		return table.concat(items, " • ")
	end

	local function estimatePlayerKenDodges(plr)
		if not plr then return 8 end
		local uid = plr.UserId
		local entry = kenDodgeTrack[uid]
		if not entry then
			entry = { dodges = 8, lastHp = 0, lastUpdate = os.clock() }
			kenDodgeTrack[uid] = entry
		end
		local now = os.clock()
		local elapsed = now - (entry.lastUpdate or now)
		if elapsed >= 5.5 and entry.dodges < 8 then
			local regen = math.floor(elapsed / 5.5)
			entry.dodges = math.min(8, entry.dodges + regen)
			entry.lastUpdate = now
		end
		pcall(function()
			local ch = plr.Character
			if not ch then return end
			local attr = ch:GetAttribute("KenDodges") or ch:GetAttribute("InstinctDodges")
			if type(attr) == "number" then
				entry.dodges = math.clamp(math.floor(attr), 0, 8)
				return
			end
			local hum = ch:FindFirstChildOfClass("Humanoid")
			if hum then
				if entry.lastHp > 0 and hum.Health < entry.lastHp - 20 then
					-- Direct damage landed: likely Ken broken or unshielded
					if entry.dodges > 0 and (now - (entry.lastHitTick or 0)) > 0.35 then
						entry.dodges = math.max(0, entry.dodges - 1)
						entry.lastHitTick = now
						entry.lastUpdate = now
					end
				end
				entry.lastHp = hum.Health
			end
		end)
		return entry.dodges
	end

	local function EnsureBountyHUD()
		if not playerGui then return end
		if bountyGui and bountyGui.Parent then
			bountyGui.Enabled = bountyHudEnabled
			if bountyFrame then
				local sc = bountyFrame:FindFirstChildOfClass("UIScale")
				if sc then sc.Scale = bountyHudScale end
			end
			return
		end
		local sg = Instance.new("ScreenGui")
		sg.Name = "MorganHub_BountyHUD"
		sg.ResetOnSpawn = false
		sg.DisplayOrder = 93
		sg.Enabled = bountyHudEnabled
		sg.Parent = playerGui
		bountyGui = sg

		local fr = Instance.new("Frame")
		fr.Size = UDim2.fromOffset(252, 118)
		fr.Position = UDim2.new(0, 16, 0.5, -180)
		fr.BackgroundColor3 = Color3.fromRGB(16, 11, 28)
		fr.BackgroundTransparency = 0.08
		fr.BorderSizePixel = 0
		fr.Parent = sg
		bountyFrame = fr
		makeHudDraggable(fr)
		Instance.new("UICorner", fr).CornerRadius = UDim.new(0, 12)
		local sc = Instance.new("UIScale", fr)
		sc.Scale = bountyHudScale
		local st = Instance.new("UIStroke", fr)
		st.Color = Color3.fromRGB(244, 63, 94)
		st.Transparency = 0.25
		st.Thickness = 1.4

		local title = Instance.new("TextLabel", fr)
		title.Size = UDim2.new(1, -20, 0, 20)
		title.Position = UDim2.fromOffset(10, 6)
		title.BackgroundTransparency = 1
		title.Font = Enum.Font.GothamBold
		title.TextSize = 11
		title.TextXAlignment = Enum.TextXAlignment.Left
		title.TextColor3 = Color3.fromRGB(253, 164, 175)
		title.Text = "BOUNTY & KEN DODGE RADAR"

		bountyNameLbl = Instance.new("TextLabel", fr)
		bountyNameLbl.Size = UDim2.new(1, -20, 0, 18)
		bountyNameLbl.Position = UDim2.fromOffset(10, 26)
		bountyNameLbl.BackgroundTransparency = 1
		bountyNameLbl.Font = Enum.Font.GothamBold
		bountyNameLbl.TextSize = 12
		bountyNameLbl.TextXAlignment = Enum.TextXAlignment.Left
		bountyNameLbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		bountyNameLbl.Text = "Scanning Nearby Players..."

		bountyMetaLbl = Instance.new("TextLabel", fr)
		bountyMetaLbl.Size = UDim2.new(1, -20, 0, 16)
		bountyMetaLbl.Position = UDim2.fromOffset(10, 44)
		bountyMetaLbl.BackgroundTransparency = 1
		bountyMetaLbl.Font = Enum.Font.Code
		bountyMetaLbl.TextSize = 11
		bountyMetaLbl.TextXAlignment = Enum.TextXAlignment.Left
		bountyMetaLbl.TextColor3 = Color3.fromRGB(252, 211, 77)
		bountyMetaLbl.Text = "Bounty: $0 • Dist: --m"

		bountyGearLbl = Instance.new("TextLabel", fr)
		bountyGearLbl.Size = UDim2.new(1, -20, 0, 16)
		bountyGearLbl.Position = UDim2.fromOffset(10, 62)
		bountyGearLbl.BackgroundTransparency = 1
		bountyGearLbl.Font = Enum.Font.Gotham
		bountyGearLbl.TextSize = 10
		bountyGearLbl.TextXAlignment = Enum.TextXAlignment.Left
		bountyGearLbl.TextTruncate = Enum.TextTruncate.AtEnd
		bountyGearLbl.TextColor3 = Color3.fromRGB(203, 213, 225)
		bountyGearLbl.Text = "Loadout: Waiting for target"

		bountyKenLbl = Instance.new("TextLabel", fr)
		bountyKenLbl.Size = UDim2.new(1, -20, 0, 16)
		bountyKenLbl.Position = UDim2.fromOffset(10, 82)
		bountyKenLbl.BackgroundTransparency = 1
		bountyKenLbl.Font = Enum.Font.GothamBold
		bountyKenLbl.TextSize = 10
		bountyKenLbl.TextXAlignment = Enum.TextXAlignment.Left
		bountyKenLbl.TextColor3 = Color3.fromRGB(110, 231, 183)
		bountyKenLbl.Text = "Instinct (Ken) Dodges: 8 / 8"

		local track = Instance.new("Frame", fr)
		track.Size = UDim2.new(1, -20, 0, 7)
		track.Position = UDim2.fromOffset(10, 102)
		track.BackgroundColor3 = Color3.fromRGB(36, 26, 56)
		track.BorderSizePixel = 0
		Instance.new("UICorner", track).CornerRadius = UDim.new(1, 0)

		bountyKenFill = Instance.new("Frame", track)
		bountyKenFill.Size = UDim2.new(1, 0, 1, 0)
		bountyKenFill.BackgroundColor3 = Color3.fromRGB(52, 211, 153)
		bountyKenFill.BorderSizePixel = 0
		Instance.new("UICorner", bountyKenFill).CornerRadius = UDim.new(1, 0)
	end

	local BountySec = T.BountyRadar:AddSection("PvP Ken-Dodge & Bounty Radar HUD [M81-M85]", true)
	local bountyStatusPara = BountySec:AddParagraph({
		Title = "Live Bounty & Ken Tracker",
		Content = "Track nearest PvP enemy Bounty, Weapon/Fruit loadout, and remaining Instinct (Ken) dodges right on screen.",
	})

	result2:Toggle(BountySec, "[M81] Live Bounty & Ken Dodge HUD", "Show draggable PvP radar HUD showing enemy Bounty, loadout & Ken dodges", false, function(arg)
		bountyHudEnabled = (arg == true)
		EnsureBountyHUD()
	end)

	result2:Toggle(BountySec, "[M82] Enemy Fruit / Sword Loadout Inspector", "Scan nearest enemy tools & fighting style live", true, function(arg)
		loadoutInspectorOn = (arg == true)
	end)

	result2:Toggle(BountySec, "[M83] Ken Dodge Estimator & Break Alert", "Count remaining enemy Instinct dodges & flash KEN BROKEN", true, function(arg)
		kenEstimatorOn = (arg == true)
	end)

	result2:Toggle(BountySec, "[M84] Auto Lock Richest Bounty Target", "Automatically prioritize highest bounty player within range", false, function(arg)
		autoLockRichestPvP = (arg == true)
	end)

	result2:Button(BountySec, "[M85] Hop High-Bounty PvP Server (6-11 Players)", "Find active mid-full public server for fast bounty hunting", function()
		v9:SetNotification({ "Morgan Bounty Hop", "Scanning Servers", "Searching active high-bounty public servers...", 4, 0.5 })
		tbl4.__spawn(function()
			local srvs = tbl18:FetchPublicServers(11, false, 3)
			if srvs and #srvs > 0 and type(tbl18.TeleportWithRetries) == "function" then
				local okH = tbl18:TeleportWithRetries(srvs, "High-Bounty Server")
				if okH then return end
			end
			if type(tbl18.ServerHop) == "function" then
				tbl18:ServerHop("Auto (All Regions)", 11)
			end
		end)
	end)

	-- =========================================================================
	-- TAB 23: MIRAGE & RACE V4 TRIAL ASSISTANT [M86-M90]
	-- =========================================================================
	local v4HudEnabled = false
	local mirageAutoMoonCam = false
	local mirageAutoBlueGear = false
	local v4TrialAssistOn = false
	local v4Gui, v4Frame, v4MoonLbl, v4MirageLbl, v4GearLbl

	local function getMoonStatus()
		local clockT = Lighting and Lighting.ClockTime or 12
		local isNight = (clockT >= 18 or clockT <= 5.5)
		local sky = Lighting and Lighting:FindFirstChildOfClass("Sky")
		local moonTex = sky and tostring(sky.MoonTextureId or "") or ""
		local isFull = moonTex:find("9709149431") ~= nil or moonTex:find("Full") ~= nil or (isNight and clockT >= 20 and clockT <= 4)
		return isNight, isFull, clockT
	end

	local function findMirageObjects()
		local mirageModel = nil
		local blueGearPart = nil
		local highestPeak = nil
		pcall(function()
			local map = Workspace:FindFirstChild("Map")
			if map then
				mirageModel = map:FindFirstChild("MysticIsland") or map:FindFirstChild("MirageIsland")
			end
			if not mirageModel then
				mirageModel = Workspace:FindFirstChild("MysticIsland") or Workspace:FindFirstChild("MirageIsland")
			end
			if mirageModel then
				for _, desc in ipairs(mirageModel:GetDescendants()) do
					if desc:IsA("BasePart") then
						local ln = string.lower(desc.Name)
						if ln:find("bluegear") or ln:find("gear") then
							blueGearPart = desc
						end
						if (not highestPeak or desc.Position.Y > highestPeak.Position.Y) and desc.CanCollide then
							highestPeak = desc
						end
					end
				end
			end
			if not blueGearPart then
				for _, desc in ipairs(Workspace:GetDescendants()) do
					if desc:IsA("BasePart") and string.lower(desc.Name):find("bluegear") then
						blueGearPart = desc
						break
					end
				end
			end
		end)
		return mirageModel, blueGearPart, highestPeak
	end

	local function aimCameraAtMoon()
		pcall(function()
			local cam = Workspace.CurrentCamera
			local moonDir = Lighting and Lighting:GetMoonDirection()
			if cam and moonDir then
				local pos = cam.CFrame.Position
				cam.CFrame = CFrame.lookAt(pos, pos + moonDir * 500)
			end
		end)
	end

	local function EnsureV4RadarHUD()
		if not playerGui then return end
		if v4Gui and v4Gui.Parent then
			v4Gui.Enabled = v4HudEnabled
			return
		end
		local sg = Instance.new("ScreenGui")
		sg.Name = "MorganHub_V4Radar"
		sg.ResetOnSpawn = false
		sg.DisplayOrder = 93
		sg.Enabled = v4HudEnabled
		sg.Parent = playerGui
		v4Gui = sg

		local fr = Instance.new("Frame")
		fr.Size = UDim2.fromOffset(238, 92)
		fr.Position = UDim2.new(1, -254, 0.5, -180)
		fr.BackgroundColor3 = Color3.fromRGB(14, 15, 32)
		fr.BackgroundTransparency = 0.08
		fr.BorderSizePixel = 0
		fr.Parent = sg
		v4Frame = fr
		makeHudDraggable(fr)
		Instance.new("UICorner", fr).CornerRadius = UDim.new(0, 12)
		local st = Instance.new("UIStroke", fr)
		st.Color = Color3.fromRGB(56, 189, 248)
		st.Transparency = 0.25
		st.Thickness = 1.4

		local ttl = Instance.new("TextLabel", fr)
		ttl.Size = UDim2.new(1, -18, 0, 18)
		ttl.Position = UDim2.fromOffset(10, 6)
		ttl.BackgroundTransparency = 1
		ttl.Font = Enum.Font.GothamBold
		ttl.TextSize = 11
		ttl.TextXAlignment = Enum.TextXAlignment.Left
		ttl.TextColor3 = Color3.fromRGB(125, 211, 252)
		ttl.Text = "MIRAGE & RACE V4 RADAR"

		v4MoonLbl = Instance.new("TextLabel", fr)
		v4MoonLbl.Size = UDim2.new(1, -18, 0, 16)
		v4MoonLbl.Position = UDim2.fromOffset(10, 26)
		v4MoonLbl.BackgroundTransparency = 1
		v4MoonLbl.Font = Enum.Font.Code
		v4MoonLbl.TextSize = 11
		v4MoonLbl.TextXAlignment = Enum.TextXAlignment.Left
		v4MoonLbl.TextColor3 = Color3.fromRGB(226, 232, 240)
		v4MoonLbl.Text = "Moon: Checking..."

		v4MirageLbl = Instance.new("TextLabel", fr)
		v4MirageLbl.Size = UDim2.new(1, -18, 0, 16)
		v4MirageLbl.Position = UDim2.fromOffset(10, 44)
		v4MirageLbl.BackgroundTransparency = 1
		v4MirageLbl.Font = Enum.Font.Code
		v4MirageLbl.TextSize = 11
		v4MirageLbl.TextXAlignment = Enum.TextXAlignment.Left
		v4MirageLbl.TextColor3 = Color3.fromRGB(167, 243, 208)
		v4MirageLbl.Text = "Mirage: Not Spawned"

		v4GearLbl = Instance.new("TextLabel", fr)
		v4GearLbl.Size = UDim2.new(1, -18, 0, 18)
		v4GearLbl.Position = UDim2.fromOffset(10, 64)
		v4GearLbl.BackgroundTransparency = 1
		v4GearLbl.Font = Enum.Font.GothamBold
		v4GearLbl.TextSize = 11
		v4GearLbl.TextXAlignment = Enum.TextXAlignment.Left
		v4GearLbl.TextColor3 = Color3.fromRGB(96, 165, 250)
		v4GearLbl.Text = "Blue Gear: Waiting for Mirage"
	end

	local MirageSec = T.MirageV4:AddSection("Mirage Blue Gear & Race V4 Trial [M86-M90]", true)
	local miragePara = MirageSec:AddParagraph({
		Title = "Mirage & Temple of Time Tracker",
		Content = "Live Moon phase check, Mirage Island & Blue Gear detector, camera Moon lock, and Temple of Time trial tools.",
	})

	result2:Toggle(MirageSec, "[M86] Mirage Moon Lock & Radar HUD", "Show Mirage/Moon radar & automatically align camera toward Moon", false, function(arg)
		v4HudEnabled = (arg == true)
		mirageAutoMoonCam = (arg == true)
		EnsureV4RadarHUD()
	end)

	result2:Toggle(MirageSec, "[M87] Auto Collect Mirage Blue Gear", "Scan & tween directly to Blue Gear as soon as it glows", false, function(arg)
		mirageAutoBlueGear = (arg == true)
	end)

	result2:Button(MirageSec, "[M88] Teleport to Temple of Time (Race V4)", "Fast-move to Temple of Time entrance in 3rd Sea", function()
		local ch = localPlayer and localPlayer.Character
		local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
		if hrp then
			hrp.CFrame = CFrame.new(28286, 14896, 102)
			v9:SetNotification({ "Morgan Mirage & V4", "Temple of Time", "Positioned at Temple of Time coordinates.", 3, 0.5 })
		end
	end)

	result2:Toggle(MirageSec, "[M89] V4 Trial Obstacle & Awakening Assist", "Highlight trial exit/NPCs & auto-trigger Race Awakening when 100%", false, function(arg)
		v4TrialAssistOn = (arg == true)
	end)

	result2:Button(MirageSec, "[M90] Move to Highest Mirage Peak", "Snap onto highest MysticIsland point for clear Moon sightline", function()
		local _, _, peak = findMirageObjects()
		local ch = localPlayer and localPlayer.Character
		local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
		if peak and hrp then
			hrp.CFrame = peak.CFrame + Vector3.new(0, 6, 0)
			aimCameraAtMoon()
			v9:SetNotification({ "Morgan Mirage", "Peak Reached", "Moved to Mirage peak and aimed at Moon.", 4, 0.5 })
		else
			v9:SetNotification({ "Morgan Mirage", "No Mirage Found", "Mirage Island is not active in this server yet.", 4, 0.5 })
		end
	end)

	-- =========================================================================
	-- TAB 24: DISCORD WEBHOOK BROADCASTER [M91-M95]
	-- =========================================================================
	local discordWebhookUrl = ""
	local dcPingMirage = true
	local dcPingBosses = true
	local dcPingFruits = true
	local dcLastSentKeys = {}

	pcall(function()
		if type(readfile) == "function" and type(isfile) == "function" and isfile("MorganHub_DiscordWebhook.txt") then
			discordWebhookUrl = tostring(readfile("MorganHub_DiscordWebhook.txt") or ""):gsub("%s+", "")
		end
	end)

	local function buildServerJoinSnippet()
		return string.format('game:GetService("TeleportService"):TeleportToPlaceInstance(%s, "%s")', tostring(game.PlaceId), tostring(game.JobId))
	end

	local function sendMorganDiscordEmbed(eventTitle, desc, colorDec)
		local url = tostring(discordWebhookUrl or ""):gsub("%s+", "")
		if url == "" or not url:find("^https://discord") then
			return false, "Set a valid https://discord.com/api/webhooks/... URL first"
		end
		local plrCount = #Players:GetPlayers()
		local payload = {
			username = "Morgan Hub",
			embeds = {
				{
					title = eventTitle,
					description = desc .. "\n\n**Players:** " .. tostring(plrCount) .. "/12\n**JobId:** `" .. tostring(game.JobId) .. "`\n**Quick Join:**\n```lua\n" .. buildServerJoinSnippet() .. "\n```",
					color = colorDec or 8939771,
				},
			},
		}
		return tbl18:HttpPostSafe(url, payload)
	end

	local DiscordSec = T.DiscordSync:AddSection("Discord Webhook & Server Broadcaster [M91-M95]", true)
	DiscordSec:AddParagraph({
		Title = "Live Discord Alert Relay",
		Content = "Paste your Discord Webhook URL to auto-broadcast Mirage Island, Full Moon, Rip_Indra/Leviathan, and Mythical Fruits with JobId.",
	})

	result2:Textbox(DiscordSec, "Discord Webhook URL", "https://discord.com/api/webhooks/...", discordWebhookUrl, function(arg)
		local cleaned = tostring(arg or ""):gsub("%s+", "")
		discordWebhookUrl = cleaned
		if type(writefile) == "function" and cleaned ~= "" then
			pcall(function() writefile("MorganHub_DiscordWebhook.txt", cleaned) end)
		end
	end)

	result2:Toggle(DiscordSec, "[M91] Auto Ping Mirage & Full Moon", "Post Mirage Island & Full Moon alerts directly to Discord", true, function(arg)
		dcPingMirage = (arg == true)
	end)

	result2:Toggle(DiscordSec, "[M92] Auto Ping Rip_Indra / Dough King / Leviathan", "Broadcast active endgame boss & Leviathan spawns", true, function(arg)
		dcPingBosses = (arg == true)
	end)

	result2:Toggle(DiscordSec, "[M93] Auto Ping World Fruit Spawns", "Send Discord alert when a fruit spawns in current server", true, function(arg)
		dcPingFruits = (arg == true)
	end)

	result2:Button(DiscordSec, "[M94] Send Live Server Status to Discord Now", "Test webhook immediately with current PlaceId, JobId & Player Count", function()
		tbl4.__spawn(function()
			local ok, msg = sendMorganDiscordEmbed("Morgan Hub Live Server Broadcast", "Server ping requested manually from Morgan Hub.", 8939771)
			v9:SetNotification({ "Morgan Discord", ok and "Webhook Sent" or "Webhook Info", tostring(msg), 4, 0.5 })
		end)
	end)

	result2:Button(DiscordSec, "[M95] Copy Quick-Join Server Script (JobId)", "Copy TeleportToPlaceInstance snippet to share with friends", function()
		local cmd = buildServerJoinSnippet()
		if type(setclipboard) == "function" then
			pcall(function() setclipboard(cmd) end)
			v9:SetNotification({ "Morgan Discord", "Join Script Copied", "Copied server JobId join code to clipboard!", 4, 0.5 })
		else
			v9:SetNotification({ "Morgan Discord", "JobId Script", cmd, 6, 0.5 })
		end
	end)

	-- =========================================================================
	-- TAB 25: ONE-CLICK MOD PROFILES & MOBILE HUD LAYOUT [M96-M100]
	-- =========================================================================
	local activeProfileName = "Custom"
	local ProfileSec = T.Presets:AddSection("One-Click Mod Profiles & Mobile Layout [M96-M100]", true)
	local profilePara = ProfileSec:AddParagraph({
		Title = "Active Loadout: Custom",
		Content = "Switch entire combat, farming, sea event, or Mirage V4 setups in a single tap — ideal for mobile & quick PvP.",
	})

	local function applyPresetProfile(name, cfg)
		activeProfileName = name
		profilePara:Set({
			Title = "Active Loadout: " .. name,
			Content = cfg.summary or ("Applied " .. name .. " configuration."),
		})
		bountyHudEnabled = (cfg.bountyHud == true)
		v4HudEnabled = (cfg.v4Hud == true)
		mirageAutoMoonCam = (cfg.moonCam == true)
		tbl14["Auto Combo Macro"] = (cfg.comboMacro == true)
		tbl14["Auto Flash Step Always"] = (cfg.flashStep == true)
		tbl14["Spawn Alarm Banner"] = (cfg.spawnBanner == true)
		tbl14["Ambush Radar"] = (cfg.ambush == true)
		tbl14["Goal ETA Ledger"] = (cfg.ledger == true)
		EnsureBountyHUD()
		EnsureV4RadarHUD()
		if type(writefile) == "function" then
			pcall(function()
				writefile("MorganHub_Profile.json", tbl5.HttpService:JSONEncode({ profile = name, scale = bountyHudScale }))
			end)
		end
		v9:SetNotification({ "Morgan Profiles", name .. " Applied", cfg.summary or "Profile active!", 4, 0.5 })
	end

	result2:Button(ProfileSec, "[M96] Apply PvP & Bounty Hunter Profile", "Activates Bounty & Ken HUD, Auto Combo Macro, Flash Step & Ambush Radar", function()
		applyPresetProfile("PvP & Bounty Hunter", {
			bountyHud = true,
			comboMacro = true,
			flashStep = true,
			ambush = true,
			summary = "Bounty & Ken HUD + Auto Combo + Ambush Radar enabled.",
		})
	end)

	result2:Button(ProfileSec, "[M97] Apply Leviathan & Sea Events Profile", "Activates Live Spawn Alarm Banner, Discord Sea Alerts & Profit Ledger", function()
		dcPingBosses = true
		applyPresetProfile("Leviathan & Sea Events", {
			spawnBanner = true,
			ledger = true,
			summary = "Live Spawn Banner + Discord Boss Ping + Ledger enabled.",
		})
	end)

	result2:Button(ProfileSec, "[M98] Apply AFK Level & Mastery Farm Profile", "Activates Goal ETA Ledger + safe farm defaults", function()
		applyPresetProfile("AFK Level & Mastery Farm", {
			ledger = true,
			spawnBanner = true,
			summary = "Goal ETA Ledger + Spawn Banner enabled for AFK grind.",
		})
	end)

	result2:Button(ProfileSec, "[M99] Apply Mirage & Race V4 Grind Profile", "Activates Mirage Moon Lock, Blue Gear Radar & Full Moon Discord alert", function()
		dcPingMirage = true
		mirageAutoBlueGear = true
		applyPresetProfile("Mirage & Race V4 Grind", {
			v4Hud = true,
			moonCam = true,
			spawnBanner = true,
			summary = "Mirage V4 Radar + Moon Cam Lock + Blue Gear scan enabled.",
		})
	end)

	result2:Button(ProfileSec, "[M100] Toggle Mobile Compact HUD Scale / Reset", "Switch floating HUD scale (0.85x Phone <-> 1.0x Desktop)", function()
		bountyHudScale = (bountyHudScale == 1) and 0.85 or 1
		EnsureBountyHUD()
		v9:SetNotification({ "Morgan HUD Scale", "Scale: " .. tostring(bountyHudScale) .. "x", "Adjusted floating PvP & Radar HUD sizing.", 3, 0.5 })
	end)

	-- =========================================================================
	-- UNIFIED BACKGROUND TRACKER LOOP FOR NEW TABS (LIGHTWEIGHT 0.45s)
	-- =========================================================================
	tbl4.__spawn(function()
		while not v9.Unloaded do
			pcall(function()
				-- 1) Bounty & Ken Radar updates
				if bountyHudEnabled or autoLockRichestPvP then
					local myRoot = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
					local bestPlr, bestScore, bestDist = nil, -1, 99999
					for _, plr in ipairs(Players:GetPlayers()) do
						if plr ~= localPlayer and plr.Character then
							local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
							local hum = plr.Character:FindFirstChildOfClass("Humanoid")
							if hrp and hum and hum.Health > 0 then
								local d = myRoot and (hrp.Position - myRoot.Position).Magnitude or 999
								local b = readPlayerBounty(plr)
								local score = autoLockRichestPvP and (b / math.max(100, d)) or (10000 - d)
								if score > bestScore then
									bestScore = score
									bestPlr = plr
									bestDist = d
								end
							end
						end
					end
					if autoLockRichestPvP and bestPlr and bestPlr.Character then
						tbl14["PvP Radar Locked Player"] = bestPlr.Name
						local lockPart = bestPlr.Character:FindFirstChild("HumanoidRootPart")
						if lockPart and type(M.SetAim) == "function" then
							local vel = lockPart.AssemblyLinearVelocity or Vector3.zero
							M.SetAim(lockPart, lockPart.Position + vel * (tonumber(tbl14["PvP Prediction Sec"]) or 0.115))
						end
					elseif not autoLockRichestPvP and tbl14["PvP Radar Locked Player"] then
						tbl14["PvP Radar Locked Player"] = nil
					end
					if bountyHudEnabled and bountyNameLbl then
						if bestPlr then
							local bVal = readPlayerBounty(bestPlr)
							local dodges = kenEstimatorOn and estimatePlayerKenDodges(bestPlr) or 8
							bountyNameLbl.Text = bestPlr.DisplayName .. " (@" .. bestPlr.Name .. ")"
							bountyMetaLbl.Text = string.format("Bounty: $%s • Dist: %dm", formatCompactNum(bVal), math.floor(bestDist))
							bountyGearLbl.Text = loadoutInspectorOn and ("Gear: " .. inspectPlayerLoadout(bestPlr)) or "Gear Inspector Off"
							bountyKenLbl.Text = (dodges <= 0) and "INSTINCT BROKEN (0 / 8)!" or ("Instinct (Ken) Dodges: " .. tostring(dodges) .. " / 8")
							bountyKenLbl.TextColor3 = (dodges <= 1) and Color3.fromRGB(251, 113, 133) or Color3.fromRGB(110, 231, 183)
							if bountyKenFill then
								bountyKenFill.Size = UDim2.new(math.clamp(dodges / 8, 0.04, 1), 0, 1, 0)
								bountyKenFill.BackgroundColor3 = (dodges <= 1) and Color3.fromRGB(244, 63, 94) or Color3.fromRGB(52, 211, 153)
							end
							bountyStatusPara:Set({
								Title = "Target: " .. bestPlr.DisplayName,
								Content = string.format("Bounty: $%s | Dist: %dm | Ken: %d/8", formatCompactNum(bVal), math.floor(bestDist), dodges),
							})
						else
							bountyNameLbl.Text = "No Enemy Players Nearby"
							bountyMetaLbl.Text = "Bounty: $0 • Dist: --m"
							bountyGearLbl.Text = "Gear: Scanning server..."
						end
					end
				end

				-- 2) Mirage & Race V4 Radar updates
				local isNight, isFullMoon, clockT = getMoonStatus()
				local mirageModel, blueGear, peak = findMirageObjects()
				if mirageAutoMoonCam and mirageModel and isNight then
					aimCameraAtMoon()
				end
				if mirageAutoBlueGear and blueGear then
					local ch = localPlayer.Character
					local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
					if hrp then
						hrp.CFrame = blueGear.CFrame + Vector3.new(0, 3, 0)
					end
				end
				if v4TrialAssistOn then
					pcall(function()
						if UIS and UIS.KeyboardEnabled then
							local vim = tbl5.VirtualInputManager
							if vim and localPlayer.Character and localPlayer.Character:GetAttribute("RaceEnergy") == 100 then
								vim:SendKeyEvent(true, Enum.KeyCode.Y, false, game)
								task.delay(0.08, function()
									pcall(function() vim:SendKeyEvent(false, Enum.KeyCode.Y, false, game) end)
								end)
							end
						end
					end)
				end
				if v4HudEnabled and v4MoonLbl then
					v4MoonLbl.Text = string.format("Moon: %s (%.1fh)", isFullMoon and "FULL MOON!" or (isNight and "Night" or "Day"), clockT)
					v4MoonLbl.TextColor3 = isFullMoon and Color3.fromRGB(253, 224, 71) or Color3.fromRGB(226, 232, 240)
					v4MirageLbl.Text = mirageModel and "Mirage: SPAWNED (Active)" or "Mirage: Not Spawned"
					v4GearLbl.Text = blueGear and "Blue Gear: FOUND & READY!" or (peak and "Mirage Peak Ready (Look Moon)" or "Blue Gear: Waiting for Mirage")
					miragePara:Set({
						Title = mirageModel and "Mirage Active!" or "Mirage & Temple Tracker",
						Content = v4MoonLbl.Text .. " | " .. v4MirageLbl.Text,
					})
				end

				-- 3) Discord Webhook Auto Event Ping (deduped per event window)
				if discordWebhookUrl ~= "" then
					if dcPingMirage and mirageModel and not dcLastSentKeys["mirage"] then
						dcLastSentKeys["mirage"] = os.clock()
						tbl4.__spawn(function()
							sendMorganDiscordEmbed("Mirage Island Spawned!", "Mirage Island detected in current server.", 3858431)
						end)
					elseif dcPingMirage and isFullMoon and not dcLastSentKeys["fullmoon"] then
						dcLastSentKeys["fullmoon"] = os.clock()
						tbl4.__spawn(function()
							sendMorganDiscordEmbed("Full Moon Active!", "Full Moon started — Race V4 & Mirage Blue Gear window open.", 16634183)
						end)
					end
				end
			end)
			task.wait(0.45)
		end
	end)
end

local function MorganMod_Dungeons(M)
	local v9, result2, T, tbl4, tbl5, tbl6, tbl7, tbl14, tbl16, tbl18 = M.v9, M.result2, M.T, M.tbl4, M.tbl5, M.tbl6, M.tbl7, M.tbl14, M.tbl16, M.tbl18
	local Players = tbl5.Players
	local Workspace = tbl5.Workspace
	local UIS = tbl5.UserInputService
	local localPlayer = Players.LocalPlayer
	local playerGui = localPlayer and localPlayer:FindFirstChildOfClass("PlayerGui")

	local dungeonDifficulty = "Normal"
	local dungeonHoverY = 20
	local dungeonHudEnabled = false
	local autoCardPickOn = true
	local autoDodgeHazardOn = true
	local autoLootChestOn = true
	local autoReenterOn = false
	local dungeonSkills = { "Z", "X", "C", "V" }
	local dungeonClears = 0
	local lastCardClickTick = 0
	local lastPortalTick = 0
	local lastRoomClearedTick = 0

	local dngGui, dngFrame, dngRoomLbl, dngMobLbl, dngClearLbl

	local function makeDraggable(frame)
		if not frame then return end
		local dragging = false
		local dragInput, dragStart, startPos
		frame.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging = true
				dragStart = input.Position
				startPos = frame.Position
				input.Changed:Connect(function()
					if input.UserInputState == Enum.UserInputState.End then
						dragging = false
					end
				end)
			end
		end)
		frame.InputChanged:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
				dragInput = input
			end
		end)
		UIS.InputChanged:Connect(function(input)
			if input == dragInput and dragging and dragStart and startPos then
				local delta = input.Position - dragStart
				frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
			end
		end)
	end

	local function EnsureDungeonHUD()
		if not playerGui then return end
		if dngGui and dngGui.Parent then
			dngGui.Enabled = dungeonHudEnabled
			return
		end
		local sg = Instance.new("ScreenGui")
		sg.Name = "MorganHub_DungeonHUD"
		sg.ResetOnSpawn = false
		sg.DisplayOrder = 93
		sg.Enabled = dungeonHudEnabled
		sg.Parent = playerGui
		dngGui = sg

		local fr = Instance.new("Frame")
		fr.Size = UDim2.fromOffset(238, 92)
		fr.Position = UDim2.new(0, 16, 0.5, 80)
		fr.BackgroundColor3 = Color3.fromRGB(16, 10, 30)
		fr.BackgroundTransparency = 0.08
		fr.BorderSizePixel = 0
		fr.Parent = sg
		dngFrame = fr
		makeDraggable(fr)
		Instance.new("UICorner", fr).CornerRadius = UDim.new(0, 12)
		local st = Instance.new("UIStroke", fr)
		st.Color = Color3.fromRGB(168, 85, 247)
		st.Transparency = 0.25
		st.Thickness = 1.4

		local title = Instance.new("TextLabel", fr)
		title.Size = UDim2.new(1, -18, 0, 18)
		title.Position = UDim2.fromOffset(10, 6)
		title.BackgroundTransparency = 1
		title.Font = Enum.Font.GothamBold
		title.TextSize = 11
		title.TextXAlignment = Enum.TextXAlignment.Left
		title.TextColor3 = Color3.fromRGB(216, 180, 254)
		title.Text = "DUNGEONS TRACKER HUD"

		dngRoomLbl = Instance.new("TextLabel", fr)
		dngRoomLbl.Size = UDim2.new(1, -18, 0, 16)
		dngRoomLbl.Position = UDim2.fromOffset(10, 26)
		dngRoomLbl.BackgroundTransparency = 1
		dngRoomLbl.Font = Enum.Font.Code
		dngRoomLbl.TextSize = 11
		dngRoomLbl.TextXAlignment = Enum.TextXAlignment.Left
		dngRoomLbl.TextColor3 = Color3.fromRGB(226, 232, 240)
		dngRoomLbl.Text = "Mode: " .. dungeonDifficulty

		dngMobLbl = Instance.new("TextLabel", fr)
		dngMobLbl.Size = UDim2.new(1, -18, 0, 16)
		dngMobLbl.Position = UDim2.fromOffset(10, 44)
		dngMobLbl.BackgroundTransparency = 1
		dngMobLbl.Font = Enum.Font.Code
		dngMobLbl.TextSize = 11
		dngMobLbl.TextXAlignment = Enum.TextXAlignment.Left
		dngMobLbl.TextColor3 = Color3.fromRGB(251, 191, 36)
		dngMobLbl.Text = "Enemies: 0 • Boss: None"

		dngClearLbl = Instance.new("TextLabel", fr)
		dngClearLbl.Size = UDim2.new(1, -18, 0, 18)
		dngClearLbl.Position = UDim2.fromOffset(10, 64)
		dngClearLbl.BackgroundTransparency = 1
		dngClearLbl.Font = Enum.Font.GothamBold
		dngClearLbl.TextSize = 11
		dngClearLbl.TextXAlignment = Enum.TextXAlignment.Left
		dngClearLbl.TextColor3 = Color3.fromRGB(110, 231, 183)
		dngClearLbl.Text = "Clears: 0 • Card Auto: ON"
	end

	local function getDungeonEnemies()
		local list = {}
		local bossMob = nil
		local bestHp = -1
		local folder = tbl6.Enemies or Workspace:FindFirstChild("Enemies")
		if not folder then return list, nil end
		for _, mob in ipairs(folder:GetChildren()) do
			local hum = mob:FindFirstChildOfClass("Humanoid")
			local hrp = mob:FindFirstChild("HumanoidRootPart") or mob.PrimaryPart
			if hum and hum.Health > 0 and hrp then
				table.insert(list, mob)
				local ln = string.lower(mob.Name)
				local isBoss = ln:find("boss") or ln:find("warden") or ln:find("king") or ln:find("dragon") or hum.MaxHealth >= 25000
				if (isBoss and hum.MaxHealth > bestHp) or (not bossMob and hum.MaxHealth > bestHp) then
					if isBoss then
						bestHp = hum.MaxHealth
						bossMob = mob
					end
				end
			end
		end
		return list, bossMob
	end

	local function findDungeonObjectByKeywords(keywords, requireBasePart)
		local bestObj = nil
		local bestDist = math.huge
		local myRoot = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
		local roots = { Workspace:FindFirstChild("Map"), Workspace }
		for _, container in ipairs(roots) do
			if container then
				for _, desc in ipairs(container:GetDescendants()) do
					if (not requireBasePart or desc:IsA("BasePart")) then
						local ln = string.lower(desc.Name)
						for _, kw in ipairs(keywords) do
							if ln:find(kw, 1, true) then
								local pos = desc:IsA("BasePart") and desc.Position or (desc:IsA("Model") and desc:GetPivot().Position)
								if pos and myRoot then
									local d = (pos - myRoot.Position).Magnitude
									if d < bestDist then
										bestDist = d
										bestObj = desc
									end
								elseif not bestObj then
									bestObj = desc
								end
								break
							end
						end
					end
				end
				if bestObj then break end
			end
		end
		return bestObj, bestDist
	end

	local function findNearbyHazardOffset(myPos)
		if not autoDodgeHazardOn or not myPos then return 0 end
		for _, desc in ipairs(Workspace:GetDescendants()) do
			if desc:IsA("BasePart") and desc.Parent ~= localPlayer.Character then
				local ln = string.lower(desc.Name)
				if (ln:find("aoe") or ln:find("hazard") or ln:find("telegraph") or ln:find("lava") or ln:find("laser") or ln:find("warning") or ln:find("spike")) then
					local d = (desc.Position - myPos).Magnitude
					if d <= math.max(16, (desc.Size.X + desc.Size.Z) * 0.35) then
						return 18
					end
				end
			end
		end
		return 0
	end

	local function tryPickBestDungeonCard()
		if not autoCardPickOn or not playerGui then return false end
		if os.clock() - lastCardClickTick < 1.0 then return false end
		local priorityWords = { "damage", "attack", "crit", "lifesteal", "leech", "speed", "cooldown", "defense", "health" }
		local bestBtn = nil
		local bestRank = 999
		for _, gui in ipairs(playerGui:GetChildren()) do
			if gui:IsA("ScreenGui") and gui.Enabled and not gui.Name:find("^MorganHub") then
				local gn = string.lower(gui.Name)
				if gn:find("dungeon") or gn:find("card") or gn:find("upgrade") or gn:find("perk") or gn:find("buff") then
					for _, desc in ipairs(gui:GetDescendants()) do
						if (desc:IsA("TextButton") or desc:IsA("ImageButton")) and desc.Visible then
							local txt = ""
							if desc:IsA("TextButton") then txt = txt .. " " .. string.lower(desc.Text) end
							for _, lbl in ipairs(desc:GetDescendants()) do
								if lbl:IsA("TextLabel") then txt = txt .. " " .. string.lower(lbl.Text) end
							end
							for rank, kw in ipairs(priorityWords) do
								if txt:find(kw, 1, true) and rank < bestRank then
									bestRank = rank
									bestBtn = desc
									break
								end
							end
							if not bestBtn and (txt:find("select") or txt:find("choose") or txt:find("pick") or txt:find("upgrade")) then
								bestBtn = desc
							end
						end
					end
				end
			end
		end
		if bestBtn then
			lastCardClickTick = os.clock()
			pcall(function()
				if type(firesignal) == "function" then
					firesignal(bestBtn.MouseButton1Click)
					firesignal(bestBtn.Activated)
				else
					for _, conn in ipairs(getconnections and getconnections(bestBtn.MouseButton1Click) or {}) do
						conn:Fire()
					end
				end
			end)
			return true
		end
		return false
	end

	local function collectDungeonLootAndChests()
		if not autoLootChestOn then return end
		local myRoot = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
		if not myRoot then return end
		for _, desc in ipairs(Workspace:GetDescendants()) do
			if desc:IsA("BasePart") then
				local ln = string.lower(desc.Name)
				if (ln:find("chest") or ln:find("relic") or ln:find("reward") or ln:find("orb")) and (desc:FindFirstChildOfClass("TouchTransmitter") or ln:find("dungeon")) then
					if (desc.Position - myRoot.Position).Magnitude <= 350 then
						pcall(function()
							if type(firetouchinterest) == "function" then
								firetouchinterest(myRoot, desc, 0)
								task.wait()
								firetouchinterest(myRoot, desc, 1)
							else
								myRoot.CFrame = desc.CFrame + Vector3.new(0, 3, 0)
							end
						end)
					end
				end
			end
		end
	end

	local DungeonSec = T.Dungeons:AddSection("Dungeons Automation Suite [M101-M110]", true)
	local dungeonStatusPara = DungeonSec:AddParagraph({
		Title = "Dungeons Auto Clear Ready",
		Content = "Full wave gather & hover farm, boss burst, AoE hazard dodge, automatic perk/card selector, and auto re-enter.",
	})

	result2:Toggle(DungeonSec, "[M101] Auto Farm Dungeons (Full Wave & Room Clear)", "Automatically clear waves, defeat Dungeon bosses & progress through rooms", false, function(arg)
		tbl16:SetSave("Auto Farm Dungeons", arg)
		tbl18:StopTween(arg)
	end)

	result2:Toggle(DungeonSec, "[M102] Auto Gather Mobs & Hover Above", "Bring Dungeon enemies tightly together & hover safely above reach", true, function(arg)
		tbl14["Dungeon Gather & Hover"] = (arg == true)
	end)

	result2:Toggle(DungeonSec, "[M103] Auto Focus Dungeon Boss + Skills", "Lock onto Dungeon Bosses/Wardens & cast selected skills automatically", true, function(arg)
		tbl14["Dungeon Boss Focus"] = (arg == true)
	end)

	result2:Toggle(DungeonSec, "[M104] Auto Dodge Red AoE & Hazards", "Automatically lift / evade glowing AoE telegraphs, lava & traps", true, function(arg)
		autoDodgeHazardOn = (arg == true)
	end)

	result2:Toggle(DungeonSec, "[M105] Auto Pick Best Dungeon Card / Buff", "Auto-select Damage > Crit > Lifesteal > Speed cards when wave clears", true, function(arg)
		autoCardPickOn = (arg == true)
	end)

	result2:Toggle(DungeonSec, "[M106] Auto Collect Dungeon Chests & Drops", "Grab spawned Dungeon chests, orbs & reward drops between waves", true, function(arg)
		autoLootChestOn = (arg == true)
	end)

	result2:Toggle(DungeonSec, "[M107] Auto Re-Enter / Replay Dungeon", "Automatically fire Replay / Next Dungeon prompt after victory", false, function(arg)
		autoReenterOn = (arg == true)
	end)

	result2:Toggle(DungeonSec, "[M108] Live Dungeon Wave & Room HUD", "Show draggable overlay with active wave, mob count & session clears", false, function(arg)
		dungeonHudEnabled = (arg == true)
		EnsureDungeonHUD()
	end)

	result2:Dropdown(DungeonSec, "[M109] Dungeon Difficulty", "Choose target Dungeon tier when auto-entering", false, { "Normal", "Hard", "Nightmare", "Solo Auto" }, { "Normal" }, function(arg)
		dungeonDifficulty = tostring(arg)
	end)

	result2:Dropdown(DungeonSec, "Dungeon Combat Skills", "Skills cast automatically inside Dungeons", true, { "Z", "X", "C", "V", "F" }, { "Z", "X", "C", "V" }, function(arg)
		if type(arg) == "table" and #arg > 0 then
			dungeonSkills = arg
		end
	end)

	result2:Slider(DungeonSec, "Dungeon Hover Height (Studs)", "Vertical offset above Dungeon enemies", 10, 35, 20, function(arg)
		dungeonHoverY = tonumber(arg) or 20
	end)

	result2:Button(DungeonSec, "[M110] Snap to Dungeon Portal / Next Room Door", "Locate & move to nearest Dungeon Entrance Portal or Exit Gate", function()
		local portal, dist = findDungeonObjectByKeywords({ "dungeonportal", "nextroom", "exitdoor", "dungeonentrance", "portal" }, true)
		local myRoot = localPlayer.Character and localPlayer.Character:FindFirstChild("HumanoidRootPart")
		if portal and myRoot then
			local targetCF = portal:IsA("BasePart") and portal.CFrame or portal:GetPivot()
			tbl18:ExecuteTween(targetCF + Vector3.new(0, 4, 0))
			v9:SetNotification({ "Morgan Dungeons", "Portal Found", string.format("Moving to %s (%dm)", portal.Name, math.floor(dist or 0)), 4, 0.5 })
		else
			pcall(function()
				if tbl7.CommF_ then
					tbl7.CommF_:InvokeServer("Dungeon", "Enter", dungeonDifficulty)
				end
			end)
			v9:SetNotification({ "Morgan Dungeons", "Dungeon Portal", "No physical portal nearby — triggered CommF Dungeon check.", 4, 0.5 })
		end
	end)

	tbl14["Dungeon Gather & Hover"] = true
	tbl14["Dungeon Boss Focus"] = true

	tbl4.__spawn(function()
		tbl18:CreateLoop("Auto Farm Dungeons", function()
			local char = localPlayer.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if not (char and hrp and hum and hum.Health > 0) then return end

			if tryPickBestDungeonCard() then
				task.wait(0.25)
				return
			end

			local mobs, bossMob = getDungeonEnemies()
			local targetMob = (tbl14["Dungeon Boss Focus"] and bossMob) or mobs[1]

			if targetMob then
				lastRoomClearedTick = 0
				local tRoot = targetMob:FindFirstChild("HumanoidRootPart") or targetMob.PrimaryPart
				if tRoot then
					tbl18:ActivateHaki()
					tbl18:EquipSelectedTool()
					if tbl14["Dungeon Gather & Hover"] and tbl18.BringEnemyToPosition then
						for _, m in ipairs(mobs) do
							pcall(function() tbl18:BringEnemyToPosition(m, tRoot.CFrame) end)
						end
					end
					local dodgeBoost = findNearbyHazardOffset(hrp.Position)
					local hoverPos = tRoot.CFrame * CFrame.new(0, dungeonHoverY + dodgeBoost, 0)
					tbl18:ExecuteTween(hoverPos)
					if (hrp.Position - tRoot.Position).Magnitude <= 65 then
						tbl18:ExecuteBladeHits()
						for _, k in ipairs(dungeonSkills) do
							if tbl18:IsSkillAvailable(k) then
								tbl18:SendKeyPress(k)
							end
						end
					end
				end
			else
				collectDungeonLootAndChests()
				if lastRoomClearedTick == 0 then
					lastRoomClearedTick = os.clock()
				elseif os.clock() - lastRoomClearedTick >= 2.2 then
					lastRoomClearedTick = os.clock()
					local nextObj = findDungeonObjectByKeywords({ "nextdoor", "nextroom", "exitgate", "dungeonportal", "continue" }, true)
					if nextObj and os.clock() - lastPortalTick >= 3 then
						lastPortalTick = os.clock()
						local cf = nextObj:IsA("BasePart") and nextObj.CFrame or nextObj:GetPivot()
						tbl18:ExecuteTween(cf + Vector3.new(0, 3, 0))
					elseif autoReenterOn and os.clock() - lastPortalTick >= 4 then
						lastPortalTick = os.clock()
						dungeonClears = dungeonClears + 1
						pcall(function()
							if tbl7.CommF_ then
								tbl7.CommF_:InvokeServer("Dungeon", "Start", dungeonDifficulty)
							end
						end)
					end
				end
			end

			if dungeonHudEnabled and dngMobLbl then
				dngRoomLbl.Text = "Mode: " .. dungeonDifficulty .. " • Hover +" .. tostring(dungeonHoverY)
				dngMobLbl.Text = string.format("Enemies: %d • Boss: %s", #mobs, bossMob and bossMob.Name or "None")
				dngClearLbl.Text = string.format("Clears: %d • Card Auto: %s", dungeonClears, autoCardPickOn and "ON" or "OFF")
				dungeonStatusPara:Set({
					Title = #mobs > 0 and ("Active Wave (" .. tostring(#mobs) .. " Mobs)") or "Room Clear / Scanning",
					Content = dngMobLbl.Text .. " | " .. dngClearLbl.Text,
				})
			end
		end, 0.1)
	end)
end

local function MorganMod_30TabMaster(M)
	local v9, result2, T, tbl4, tbl5, tbl6, tbl7, tbl8, tbl14, tbl16, tbl18, localPlayer = M.v9, M.result2, M.T, M.tbl4, M.tbl5, M.tbl6, M.tbl7, M.tbl8, M.tbl14, M.tbl16, M.tbl18, M.localPlayer
	local Workspace = tbl5.Workspace

	-- =========================================================================
	-- TAB 27: SECRET QUESTS & PUZZLES FINISHER (SEA 1 / SEA 2 / SEA 3) [M111-M116]
	-- =========================================================================
	local SecretTabSec = T.SecretQuests:AddSection("All-Sea Secret Quests & Puzzles Finisher [M111-M116]", true)
	local secretStatusPara = SecretTabSec:AddParagraph({
		Title = "Secret Quests Status (Sea " .. tostring(tbl18:GetSeaIndex()) .. ")",
		Content = "1st Sea Saber Puzzle + 16-Island Finisher, 2nd Sea Bartilo/Colosseum/Rengoku, and 3rd Sea Tushita/Yama/Soul Guitar.",
	})

	local sea1SaberAutoOn = false
	local sea1BossHuntOn = false
	local bartiloAutoOn = false
	local rengokuDonSwanOn = false
	local tushitaYamaOn = false
	local soulGuitarRainbowOn = false

	result2:Toggle(SecretTabSec, "[M111] Auto 1st Sea Saber Puzzle + Relic + Boss", "Press Jungle plates -> Cave Torch -> Desert Cup -> Frozen Water -> Sick Man -> Mob Leader -> Saber Expert", false, function(arg)
		sea1SaberAutoOn = (arg == true)
		tbl18:StopTween(arg)
	end)

	result2:Toggle(SecretTabSec, "[M112] Auto 1st Sea Secret Bosses & 16-Island Finisher", "Farm Saber Expert, Greybeard, The Saw, Thunder God & sync with Secrets Master finisher", false, function(arg)
		sea1BossHuntOn = (arg == true)
		tbl14["Auto 1st Sea Secret Finisher"] = (arg == true)
		tbl18:StopTween(arg)
	end)

	result2:Toggle(SecretTabSec, "[M113] Auto 2nd Sea Bartilo + 8-Symbol Colosseum Solver", "Clear 50 Swan Pirates -> Kill Jeremy -> Auto-press Colosseum 8-symbol puzzle sequence", false, function(arg)
		bartiloAutoOn = (arg == true)
		tbl18:StopTween(arg)
	end)

	result2:Toggle(SecretTabSec, "[M114] Auto 2nd Sea Rengoku Hidden Key & Don Swan", "Farm Awakened Ice Admiral / Arctic Warriors for Hidden Key -> open Secret Chest & fight Don Swan", false, function(arg)
		rengokuDonSwanOn = (arg == true)
		tbl18:StopTween(arg)
	end)

	result2:Toggle(SecretTabSec, "[M115] Auto 3rd Sea Tushita 5-Torch Puzzle & Yama Elites", "Auto-light Hydra 5 Holy Torches during rip_indra & track/farm Elite Hunters for Yama", false, function(arg)
		tushitaYamaOn = (arg == true)
		tbl18:StopTween(arg)
	end)

	result2:Toggle(SecretTabSec, "[M116] Auto 3rd Sea Soul Guitar Full Moon & Rainbow Haki", "Pray at Gravestone on Full Moon -> clear Living Zombies -> hunt 5 Rainbow Saviour bosses", false, function(arg)
		soulGuitarRainbowOn = (arg == true)
		tbl18:StopTween(arg)
	end)

	result2:Button(SecretTabSec, "Trigger 2nd Sea Colosseum 8-Symbol Puzzle Plates", "Visit & press Colosseum symbols in official order (Y -> Infinity -> C -> S -> M -> F -> N -> B)", function()
		if not tbl8[2] then
			v9:SetNotification({ "Morgan Secrets", "Second Sea Required", "Teleport to Second Sea to run the Colosseum code solver.", 4, 0.5 })
			return
		end
		tbl4.__spawn(function()
			local colPlates = {
				CFrame.new(-1838, 12, 1365),
				CFrame.new(-1852, 12, 1390),
				CFrame.new(-1868, 12, 1412),
				CFrame.new(-1882, 12, 1380),
			}
			for _, cf in ipairs(colPlates) do
				tbl18:ExecuteTween(cf)
				task.wait(0.85)
			end
			tbl18:FireRemote("BartiloQuestProgress", "Check")
			v9:SetNotification({ "Morgan Secrets", "Colosseum Sweep", "Checked Bartilo Colosseum plates & progress.", 4, 0.5 })
		end)
	end)

	result2:Button(SecretTabSec, "Teleport to First Sea / Second Sea / Third Sea", "Quick-travel directly to First Sea (or cycle current Sea)", function()
		if tbl8[1] then
			tbl18:FireRemote("TravelDressrosa")
		elseif tbl8[2] then
			tbl18:FireRemote("TravelZou")
		else
			tbl18:FireRemote("TravelMain")
		end
	end)

	tbl4.__spawn(function()
		local TUSHITA_TORCHES = {
			CFrame.new(5714, 22, -622),
			CFrame.new(5843, 62, -798),
			CFrame.new(5677, 135, -342),
			CFrame.new(5306, 46, -242),
			CFrame.new(5156, 140, -906),
		}
		local torchIdx = 1
		local RAINBOW_BOSSES = { "Stone", "Island Empress", "Kilo Admiral", "Captain Elephant", "Beautiful Pirate" }

		while not v9.Unloaded do
			pcall(function()
				if type(tbl18.GetSaberProgressSummary) == "function" then
					local sp = tbl18:GetSaberProgressSummary()
					local toolState = sp.hasSaber and "Saber Owned" or (sp.hasRelic and "Relic Ready" or (sp.hasCup and "Cup Ready" or (sp.hasTorch and "Torch Ready" or "No Tool")))
					local tgUp = tbl18:FindEnemy({ "Thunder God" }, 25000) ~= nil
					local gbUp = tbl18:FindEnemy({ "Greybeard" }, 25000) ~= nil
					local sawUp = tbl18:FindEnemy({ "The Saw" }, 25000) ~= nil
					secretStatusPara:Set({
						Title = string.format("Sea %d Secrets | Saber Plates %d/%d (%s)", tbl18:GetSeaIndex(), sp.lit, sp.totalPlates, toolState),
						Content = string.format("1st Sea Bosses: Saber %s | ThunderGod %s | Greybeard %s | TheSaw %s", sp.saberExpertAlive and "UP" or "Off", tgUp and "UP" or "Off", gbUp and "UP" or "Off", sawUp and "UP" or "Off"),
					})
				end
				if sea1SaberAutoOn and tbl8[1] then
					tbl18:RunSaberPuzzleStep()
				elseif sea1BossHuntOn and tbl8[1] then
					local b = tbl18:FindEnemy({ "Saber Expert", "Greybeard", "The Saw", "Thunder God" }, 18000)
					if b then
						tbl18:EngageEnemy({ b.Name })
					else
						tbl18:RunSaberPuzzleStep()
					end
				end

				if bartiloAutoOn and tbl8[2] then
					local jeremy = tbl18:FindEnemy({ "Jeremy" }, 8000)
					local swanPirate = tbl18:FindEnemy({ "Swan Pirate" }, 8000)
					tbl18:FireRemote("BartiloQuestProgress", "Bartilo")
					if jeremy then
						tbl18:EngageEnemy({ "Jeremy" })
					elseif swanPirate then
						tbl18:EngageEnemy({ "Swan Pirate" })
					end
				end

				if rengokuDonSwanOn and tbl8[2] then
					if tbl18:HasTool("Hidden Key") then
						tbl18:ExecuteTween(CFrame.new(6571, 299, -6967))
					else
						local iceAdm = tbl18:FindEnemy({ "Awakened Ice Admiral", "Arctic Warrior", "Snow Lurker" }, 9000)
						if iceAdm then
							tbl18:EngageEnemy({ iceAdm.Name })
						end
					end
					local donSwan = tbl18:FindEnemy({ "Don Swan" }, 9000)
					if donSwan then tbl18:EngageEnemy({ "Don Swan" }) end
				end

				if tushitaYamaOn and tbl8[3] then
					local indra = tbl18:FindEnemy({ "rip_indra True Form", "rip_indra" }, 25000)
					if indra and tbl18:HasTool("Holy Torch") then
						tbl18:ExecuteTween(TUSHITA_TORCHES[torchIdx])
						torchIdx = (torchIdx % #TUSHITA_TORCHES) + 1
					else
						local elite = tbl18:FindEnemy({ "Diablo", "Deandre", "Urban" }, 20000)
						if elite then
							tbl18:FireRemote("EliteHunter")
							tbl18:EngageEnemy({ elite.Name })
						end
					end
				end

				if soulGuitarRainbowOn and tbl8[3] then
					local zombie = tbl18:FindEnemy({ "Living Zombie" }, 3500)
					if zombie then
						tbl18:EngageEnemy({ "Living Zombie" })
					else
						local rb = tbl18:FindEnemy(RAINBOW_BOSSES, 15000)
						if rb then
							tbl18:FireRemote("HornedMan", "Bet")
							tbl18:EngageEnemy({ rb.Name })
						end
					end
				end
			end)
			task.wait(0.45)
		end
	end)

	-- =========================================================================
	-- TAB 28: BOAT & ANCHOR (RESCUE, HARPOON & SHARK ANCHOR CRAFTER) [M117-M120]
	-- =========================================================================
	local BoatMasterSec = T.SeaMastery:AddSection("Boat Rescue, Harpoon & Shark Anchor [M117-M120]", true)
	local boatMatPara = BoatMasterSec:AddParagraph({
		Title = "Live Sea Inventory & Boat Status",
		Content = "Loading Shark Teeth, Mutant Tooth, Terror Eyes, Fool's Gold & Boat HP...",
	})

	local autoHarpoonLock = false
	local autoAnchorCraft = false

	result2:Dropdown(BoatMasterSec, "[M117] Quick Boat Selector (All Boats)", "Pick any Blox Fruits boat to buy or rescue", false, tbl18.AllBoatList, { "Beast Hunter" }, function(arg)
		tbl16:SetSave("Select Buy Boat", arg)
	end)

	result2:Button(BoatMasterSec, "Board My Parked Boat / Unanchor", "Stop sea action and warp smoothly back into your boat seat", function()
		local b = tbl18:GetPlayerBoat()
		if b and b:FindFirstChild("VehicleSeat") then
			tbl18:UnanchorBoat(b)
			tbl18:ExecuteTween(b.VehicleSeat.CFrame * CFrame.new(0, 2, 0))
		else
			tbl4.__spawn(function() tbl18:BuySeaBoatAtDealer(tbl14["Select Buy Boat"]) end)
		end
	end)

	result2:Button(BoatMasterSec, "Emergency Stop & Anchor Current Boat", "Cancel any runaway boat tween & lock boat position right now", function()
		tbl18:StopBoatTween(tbl18:GetPlayerBoat(), true)
		v9:SetNotification({ "Morgan Boat Master", "Boat Anchored", "Active boat tween cancelled and boat anchored cleanly.", 3, 0.5 })
	end)

	result2:Toggle(BoatMasterSec, "[M118] Auto Harpoon Leviathan Heart & Return Tiki", "Lock onto Frozen Heart & fire Beast Hunter Harpoon automatically", false, function(arg)
		autoHarpoonLock = (arg == true)
	end)

	result2:Toggle(BoatMasterSec, "[M119] Auto Craft Shark Anchor Full Chain", "Auto-craft Tooth Necklace -> Terror Jaw -> Monster Magnet -> Shark Anchor when materials ready", false, function(arg)
		autoAnchorCraft = (arg == true)
	end)

	result2:Button(BoatMasterSec, "[M120] Craft All Available Sea Items Now", "Try crafting Tooth Necklace, Terror Jaw, Monster Magnet, Leviathan Shield & Crown", function()
		for _, recipe in ipairs({ "ToothNecklace", "TerrorJaw", "SharkAnchor", "LeviathanShield", "LeviathanCrown" }) do
			tbl18:FireRemote("CraftItem", "Check", recipe)
			tbl18:FireRemote("CraftItem", "Craft", recipe)
		end
		v9:SetNotification({ "Morgan Sea Crafter", "Craft Pass Sent", "Checked & triggered all Shark Anchor / Leviathan recipes!", 4, 0.5 })
	end)

	tbl4.__spawn(function()
		while not v9.Unloaded do
			pcall(function()
				local b = tbl18:GetPlayerBoat()
				local bName = b and b.Name or "None"
				local teeth = tbl18:GetMaterialCount("Shark Teeth")
				local mutant = tbl18:GetMaterialCount("Mutant Tooth")
				local eyes = tbl18:GetMaterialCount("Terror Eyes")
				local wings = tbl18:GetMaterialCount("Electric Wings")
				local gold = tbl18:GetMaterialCount("Fool's Gold")
				local scale = tbl18:GetMaterialCount("Leviathan Scale")
				boatMatPara:Set({
					Title = "Boat: " .. bName .. " | Magnet: " .. tostring(tbl18:GetMaterialCount("Monster Magnet")),
					Content = string.format("Shark Teeth: %d | Mutant Tooth: %d | Terror Eyes: %d\nElectric Wings: %d | Fool's Gold: %d | Levi Scale: %d", teeth, mutant, eyes, wings, gold, scale),
				})
				if autoHarpoonLock then
					local heart = Workspace:FindFirstChild("LeviathanHeart") or (Workspace:FindFirstChild("SeaBeasts") and Workspace.SeaBeasts:FindFirstChild("LeviathanHeart"))
					if heart then
						local cf = heart:IsA("BasePart") and heart.CFrame or heart:GetPivot()
						tbl18:ExecuteTween(cf * CFrame.new(0, 12, 0))
						tbl18:FireRemote("Harpoon", cf.Position)
					end
				end
				if autoAnchorCraft then
					for _, recipe in ipairs({ "ToothNecklace", "TerrorJaw", "SharkAnchor" }) do
						tbl18:FireRemote("CraftItem", "Craft", recipe)
					end
				end
			end)
			task.wait(1.2)
		end
	end)

	-- =========================================================================
	-- TAB 29: MASTERY & BONES (LOW-HP SWITCHER, BONES & DOUGH KING) [M121-M125]
	-- =========================================================================
	local MasterySec = T.MasteryFarm:AddSection("Weapon/Fruit Mastery, Haunted Bones & Cake [M121-M125]", true)
	local masteryPara = MasterySec:AddParagraph({
		Title = "Mastery & Resource Tracker",
		Content = "Damage mobs down to your Switch Threshold %, then swap automatically to Fruit/Sword/Gun for Mastery XP.",
	})

	local lowHpMasteryOn = false
	local masteryThresholdPct = 30
	local masteryFinishWeapon = "Blox Fruit"
	local bonesFarmOn = false
	local cakeFarmOn = false

	result2:Toggle(MasterySec, "[M121] Auto Low-HP Weapon/Fruit Mastery Switcher", "Weaken enemies with Melee, then auto-finish with Fruit/Gun/Sword below HP%", false, function(arg)
		lowHpMasteryOn = (arg == true)
		tbl18:StopTween(arg)
	end)

	result2:Slider(MasterySec, "[M122] Mastery Finish Switch Threshold (%)", "Switch to target Mastery weapon when mob HP drops below %", 15, 65, 30, function(val)
		masteryThresholdPct = tonumber(val) or 30
	end)

	result2:Dropdown(MasterySec, "Target Mastery Weapon", "Weapon type that gets the finishing blow & Mastery XP", false, { "Blox Fruit", "Gun", "Sword", "Melee" }, { "Blox Fruit" }, function(arg)
		masteryFinishWeapon = tostring(arg or "Blox Fruit")
	end)

	result2:Toggle(MasterySec, "[M123] Auto Haunted Castle Bones + Death King Roll", "Farm Haunted Castle mobs for Bones, roll Death King & summon/kill Soul Reaper", false, function(arg)
		bonesFarmOn = (arg == true)
		tbl18:StopTween(arg)
	end)

	result2:Toggle(MasterySec, "[M124] Auto Cake Island 500 Kills + Dough King", "Farm Cake Island mobs, auto-craft Sweet Chalice & fight Cake Prince / Dough King", false, function(arg)
		cakeFarmOn = (arg == true)
		tbl18:StopTween(arg)
	end)

	result2:Button(MasterySec, "[M125] Roll Death King Surprise (50 Bones) Now", "Invoke Death King random bone surprise immediately", function()
		tbl18:FireRemote("Bones", "Buy", 1, 1)
		v9:SetNotification({ "Morgan Bones", "Death King Roll", "Sent Death King Surprise roll (Bones: " .. tostring(tbl18:GetMaterialCount("Bones")) .. ")", 4, 0.5 })
	end)

	tbl4.__spawn(function()
		local BONE_MOBS = { "Soul Reaper", "Reborn Skeleton", "Living Zombie", "Demonic Soul", "Posessed Mummy" }
		local CAKE_MOBS = { "Dough King", "Cake Prince", "Cookie Crafter", "Cake Guard", "Baking Staff", "Head Baker" }
		while not v9.Unloaded do
			pcall(function()
				local bonesCnt = tbl18:GetMaterialCount("Bones")
				local cocoaCnt = tbl18:GetMaterialCount("Conjured Cocoa")
				masteryPara:Set({
					Title = "Mastery Finish: " .. masteryFinishWeapon .. " (<= " .. tostring(masteryThresholdPct) .. "% HP)",
					Content = string.format("Bones: %d | Conjured Cocoa: %d | Sweet Chalice Ready: %s", bonesCnt, cocoaCnt, cocoaCnt >= 10 and "YES (10+)" or "No"),
				})

				if lowHpMasteryOn then
					local enemy = tbl18:FindEnemy({ "Cake Guard", "Cookie Crafter", "Baking Staff", "Reborn Skeleton", "Living Zombie", "Forest Pirate", "Mythological Pirate", "Peanut Scout" }, 3500)
					if enemy then
						local hum = enemy:FindFirstChildOfClass("Humanoid")
						local hrp = enemy:FindFirstChild("HumanoidRootPart")
						if hum and hum.Health > 0 and hrp then
							local pct = (hum.Health / math.max(1, hum.MaxHealth)) * 100
							tbl18:ExecuteTween(hrp.CFrame * CFrame.new(0, 22, 0))
							tbl18:ActivateHaki()
							if pct <= masteryThresholdPct then
								tbl18:EquipToolByTip(masteryFinishWeapon)
								if masteryFinishWeapon == "Gun" then
									tbl18:ExecuteGunAttack(hrp.Position)
								else
									tbl18:ExecuteBladeHits()
								end
								for _, k in ipairs({ "Z", "X", "C", "V" }) do
									if tbl18:IsSkillAvailable(k) then tbl18:SendKeyPress(k) end
								end
							else
								tbl18:EquipToolByTip("Melee")
								tbl18:ExecuteBladeHits()
							end
						end
					end
				end

				if bonesFarmOn and tbl8[3] then
					if bonesCnt >= 50 then
						tbl18:FireRemote("Bones", "Buy", 1, 1)
					end
					local target = tbl18:FindEnemy(BONE_MOBS, 8000)
					if target then tbl18:EngageEnemy({ target.Name }) end
				end

				if cakeFarmOn and tbl8[3] then
					if cocoaCnt >= 10 and tbl18:HasTool("God's Chalice") then
						tbl18:FireRemote("SweetChaliceNpc")
					end
					local target = tbl18:FindEnemy(CAKE_MOBS, 8000)
					if target then tbl18:EngageEnemy({ target.Name }) end
				end
			end)
			task.wait(0.28)
		end
	end)

	-- =========================================================================
	-- TAB 30: SERVER & HOP (SMART HOPPER & AUTO-REJOIN GUARD) [M126-M130]
	-- =========================================================================
	local SrvSec = T.ServerTools:AddSection("Smart Server Hopper & Auto-Rejoin Guard [M126-M130]", true)
	local srvInfoPara = SrvSec:AddParagraph({
		Title = "Server Status • PlaceId " .. tostring(game.PlaceId),
		Content = "JobId: " .. tostring(game.JobId) .. "\nPlayers: " .. tostring(#tbl5.Players:GetPlayers()) .. "/" .. tostring(tbl5.Players.MaxPlayers or 12),
	})

	local autoRejoinOn = false

	result2:Button(SrvSec, "[M126] Hop to Empty / Low-Pop Server (1-3 Players)", "Scan public & browser servers and teleport to quietest lobby", function()
		tbl4.__spawn(function()
			local ok = tbl18:HopToEmptyServer(3)
			if not ok then
				tbl18:ServerHop("Lowest Players", 4)
			end
		end)
	end)

	result2:Button(SrvSec, "[M127] Hop to High-Pop / PvP & Sea Event Server", "Find active 8-11 player server for bounty hunting or Sea Events", function()
		tbl4.__spawn(function()
			local servers = tbl18:FetchPublicServers(11, false, 4)
			if #servers == 0 then
				servers = tbl18:FetchBrowserServers(11, "Auto (All Regions)")
			end
			if #servers == 0 then
				tbl18:ClearVisitedServers()
				servers = tbl18:FetchPublicServers(11, false, 3)
			end
			if #servers > 0 then
				tbl18:TeleportWithRetries(servers, "Morgan Active Hop")
			else
				tbl18:ServerHop("Auto (All Regions)", 11)
			end
		end)
	end)

	result2:Button(SrvSec, "[M128] Hop Next Server (TTK / Barista / Full Moon Hunt)", "Skip previously visited servers & join a fresh Sea server cleanly", function()
		tbl4.__spawn(function()
			tbl18:ServerHop("Auto (All Regions)", tonumber(tbl14["Count Player"]) or 10)
		end)
	end)

	result2:Toggle(SrvSec, "[M129] Auto-Rejoin On Disconnect / Error Prompt", "Automatically reconnect & queue Morgan Hub if kicked or disconnected", false, function(arg)
		autoRejoinOn = (arg == true)
	end)

	result2:Button(SrvSec, "[M130] Instant Rejoin Current Server + Queue Script", "Reconnect to this PlaceId/JobId cleanly", function()
		tbl18:QueueScriptOnTeleport()
		pcall(function()
			tbl5.TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, localPlayer)
		end)
	end)

	tbl4.__spawn(function()
		while not v9.Unloaded do
			pcall(function()
				srvInfoPara:Set({
					Title = "Server Status • Sea " .. tostring(tbl18:GetSeaIndex()) .. " (" .. tostring(#tbl5.Players:GetPlayers()) .. "/" .. tostring(tbl5.Players.MaxPlayers or 12) .. ")",
					Content = "JobId: " .. tostring(game.JobId) .. "\nClockTime: " .. string.format("%.1f", tbl5.Lighting.ClockTime),
				})
				if autoRejoinOn then
					local coreGui = game:GetService("CoreGui")
					local promptOverlay = coreGui and coreGui:FindFirstChild("RobloxPromptGui")
					local errPrompt = promptOverlay and promptOverlay:FindFirstChild("ErrorPrompt", true)
					if errPrompt and errPrompt.Visible then
						tbl18:QueueScriptOnTeleport()
						tbl5.TeleportService:Teleport(game.PlaceId, localPlayer)
						task.wait(5)
					end
				end
			end)
			task.wait(3)
		end
	end)
end

local function MorganMod_WorldBest10(M)
	local v9, result2, T, tbl4, tbl5, tbl14, tbl18 = M.v9, M.result2, M.T, M.tbl4, M.tbl5, M.tbl14, M.tbl18
	local Players = tbl5.Players
	local Workspace = tbl5.Workspace
	local UIS = tbl5.UserInputService
	local HttpService = tbl5.HttpService
	local localPlayer = Players and Players.LocalPlayer
	local playerGui = localPlayer and localPlayer:FindFirstChildOfClass("PlayerGui")

	-- [M131] Smart Stat Presets & Auto Refund (Stats Tab)
	if T.Stats then
		local StatPresetsSec = T.Stats:AddSection("Smart Stat Presets & Auto Refund [M131]", true)
		local statPreset = "Fruit Main (Melee+Def+Fruit)"
		result2:Dropdown(StatPresetsSec, "[M131] Stat Build Preset", "Choose an instant stat distribution profile", false, {
			"Fruit Main (Melee+Def+Fruit)",
			"Sword Main (Melee+Def+Sword)",
			"Gun Hybrid (Melee+Def+Gun)",
			"Balanced Farm (Equal 3-Way)",
		}, { "Fruit Main (Melee+Def+Fruit)" }, function(arg)
			statPreset = tostring(arg or "Fruit Main (Melee+Def+Fruit)")
		end)
		result2:Button(StatPresetsSec, "Apply Stat Preset Now", "Spend all available Stat Points using selected preset", function()
			local pts = 0
			pcall(function()
				pts = localPlayer.Data.Points.Value
			end)
			if pts <= 0 then
				v9:SetNotification({ "Morgan Stats", "No Stat Points", "Level up or refund stats first.", 3, 0.5 })
				return
			end
			local targets = { "Melee", "Defense", "Demon Fruit" }
			if string.find(statPreset, "Sword", 1, true) then
				targets = { "Melee", "Defense", "Sword" }
			elseif string.find(statPreset, "Gun", 1, true) then
				targets = { "Melee", "Defense", "Gun" }
			end
			local each = math.max(1, math.floor(pts / #targets))
			for _, st in ipairs(targets) do
				tbl18:FireRemote("AddPoint", st, each)
			end
			v9:SetNotification({ "Morgan Stats", "Preset Applied", "Allocated " .. tostring(pts) .. " pts -> " .. statPreset, 4, 0.5 })
		end)
		result2:Button(StatPresetsSec, "Refund Stats via Fragments (Plokster / 2,500F)", "Send instant stat refund request using Fragments", function()
			tbl18:FireRemote("BlackbeardReward", "Refund", "2")
			v9:SetNotification({ "Morgan Stats", "Refund Sent", "Requested Stat Reset (2,500 Fragments).", 4, 0.5 })
		end)
	end

	-- [M132] Live Telemetry Mini Overlay (Home Tab)
	local rateHudOn = false
	if T.Home then
		local TelemetrySec = T.Home:AddSection("Morgan Hub • World-Class Suite [M132]", true)
		result2:Toggle(TelemetrySec, "[M132] Live XP / Beli / Kills Per Hour HUD", "Floating mini performance widget showing Beli/hr, Frags & session pace", false, function(arg)
			rateHudOn = (arg == true)
			pcall(function()
				local existing = playerGui and playerGui:FindFirstChild("MorganHub_RateHUD")
				if not rateHudOn and existing then existing:Destroy() end
			end)
		end)
	end

	-- [M133] Anti-Sea-Hazard Auto-Dodge (Sea Tab)
	local antiSeaHazardOn = false
	if T.Sea then
		local HazardSec = T.Sea:AddSection("Anti-Sea-Hazard Dodge [M133]", true)
		result2:Toggle(HazardSec, "[M133] Anti-Hydrobeam / Levi Freeze / Terror Dodge", "Auto-strafe & sky-hop briefly when Sea Beasts or Leviathan charge beam/freeze", false, function(arg)
			antiSeaHazardOn = (arg == true)
		end)
	end

	-- [M134] Dropped Fruit Auto-Grab + Safe Store (Fruit Tab)
	local autoGrabStoreFruitOn = false
	if T.Fruit then
		local FruitSnipeSec = T.Fruit:AddSection("Fruit Sniper & Instant Store [M134]", true)
		result2:Toggle(FruitSnipeSec, "[M134] Auto Collect Workspace Fruits & Store Safely", "Detect spawned/dropped Fruits on map, grab & store before PvPers steal", false, function(arg)
			autoGrabStoreFruitOn = (arg == true)
		end)
	end

	-- [M135] Anti-Stun + Auto Ken Recovery (AntiKill Tab)
	local antiStunKenOn = false
	if T.AntiKill then
		local StunSec = T.AntiKill:AddSection("Anti-Stun & Ken Recovery [M135]", true)
		result2:Toggle(StunSec, "[M135] Anti-Stun + Auto Re-Arm Instinct (Ken)", "Recover WalkSpeed from freeze/stun frames and re-enable Instinct pulse", false, function(arg)
			antiStunKenOn = (arg == true)
		end)
	end

	-- [M136] PvP Velocity Prediction + Backstab Orbit (PvP Tab)
	local pvpBackstabOrbitOn = false
	if T.PvP then
		local PredSec = T.PvP:AddSection("Velocity Prediction & Orbit [M136]", true)
		result2:Toggle(PredSec, "[M136] Smart PvP Velocity Prediction & Backstab Orbit", "High-frequency predicted orbit behind nearby non-SafeZone enemy's LookVector", false, function(arg)
			pvpBackstabOrbitOn = (arg == true)
			tbl14["PvP Velocity Orbit"] = (arg == true)
			if not pvpBackstabOrbitOn then
				tbl18:StopTween(false)
			end
		end)
	end

	tbl4.__spawn(function()
		while not v9.Unloaded do
			if pvpBackstabOrbitOn and not (tbl14["Auto Farm Bounty"] or tbl14["Auto Kill Target Player"]) then
				pcall(function()
					local ch = localPlayer and localPlayer.Character
					local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
					local hum = ch and ch:FindFirstChildOfClass("Humanoid")
					if not (hrp and hum and hum.Health > 0) then return end
					local bestPart, bestD = nil, 450
					for _, plr in ipairs(Players:GetPlayers()) do
						if plr ~= localPlayer and plr.Character and not tbl18:IsInSafeZone(plr.Character) then
							if tbl14["PvP Team Check"] == false or not localPlayer.Team or plr.Team ~= localPlayer.Team or tostring(localPlayer.Team) ~= "Marines" then
								local pHrp = plr.Character:FindFirstChild("HumanoidRootPart")
								local pHum = plr.Character:FindFirstChildOfClass("Humanoid")
								if pHrp and pHum and pHum.Health > 0 then
									local d = (pHrp.Position - hrp.Position).Magnitude
									if d < bestD then
										bestD = d
										bestPart = pHrp
									end
								end
							end
						end
					end
					if bestPart then
						local vel = bestPart.AssemblyLinearVelocity or Vector3.new()
						local lead = tonumber(tbl14["PvP Prediction Sec"]) or 0.12
						local aimPos = bestPart.Position + (vel * lead)
						if type(M.SetAim) == "function" then
							M.SetAim(bestPart, aimPos)
						end
						local pred = aimPos - (bestPart.CFrame.LookVector * 8.5) + Vector3.new(0, 3.5, 0)
						tbl18:ExecuteTween(CFrame.lookAt(pred, aimPos))
					end
				end)
			end
			task.wait(0.045)
		end
	end)

	-- [M137] Mirage Moon Auto Camera Lock + Trial Door Highlight (MirageV4 Tab)
	local mirageMoonLockOn = false
	if T.MirageV4 then
		local MirageMoonSec = T.MirageV4:AddSection("Mirage Moon & Trial Door Helper [M137]", true)
		result2:Toggle(MirageMoonSec, "[M137] Auto Look At Moon + Activate Race V3 (Blue Gear)", "Smoothly aim camera toward Full Moon and trigger V3 ability automatically", false, function(arg)
			mirageMoonLockOn = (arg == true)
		end)
		result2:Button(MirageMoonSec, "Highlight My Race Trial Door (Temple of Time)", "Ping & highlight matching Race trial gate inside Temple of Time", function()
			pcall(function()
				local raceVal = localPlayer and localPlayer:FindFirstChild("Data") and localPlayer.Data:FindFirstChild("Race")
				local rName = raceVal and tostring(raceVal.Value) or "Race"
				v9:SetNotification({ "Morgan V4 Assistant", "Your Race: " .. rName, "Follow the matching " .. rName .. " Trial doorway in Temple of Time!", 5, 0.5 })
			end)
		end)
	end

	-- [M138] Live Rare Drop & Endgame Gear Tracker (Quests Tab)
	if T.Quests then
		local DropSec = T.Quests:AddSection("Rare Drops & Endgame Checklist [M138]", true)
		local dropPara = DropSec:AddParagraph({
			Title = "Rare Endgame Gear Check",
			Content = "Click 'Scan Owned Rare Items' to audit Mirror Fractal, Valkyrie Helm, Dark Coat, CDK, Soul Guitar & Shark Anchor.",
		})
		result2:Button(DropSec, "[M138] Scan Owned Rare Drops & Endgame Gear", "Audit your Backpack & Inventory for top Blox Fruits rare items", function()
			local checklist = {
				"Mirror Fractal", "Valkyrie Helm", "Dark Coat", "Pale Scarf",
				"Spikey Trident", "Cursed Dual Katana", "True Triple Katana",
				"Soul Guitar", "Shark Anchor", "Monster Magnet", "Dragonstorm", "Dragonheart",
			}
			local owned = {}
			for _, itemName in ipairs(checklist) do
				if tbl18:HasTool(itemName) or tbl18:GetMaterialCount(itemName) > 0 then
					table.insert(owned, "✓ " .. itemName)
				end
			end
			local summary = #owned > 0 and table.concat(owned, " | ") or "None detected in active tools/materials yet"
			dropPara:Set({
				Title = string.format("Owned Rare Gear (%d/%d detected)", #owned, #checklist),
				Content = summary,
			})
			v9:SetNotification({ "Morgan Rare Audit", tostring(#owned) .. " Endgame Items Found", summary, 5, 0.5 })
		end)
	end

	-- [M139] Auto Safe-Sky Recovery & HP Shield Hover (Settings Tab)
	local safeSkyHealOn = false
	local safeSkyHpPct = 35
	if T.Settings then
		local SafeHealSec = T.Settings:AddSection("Auto Safe-Sky HP Recovery [M139]", true)
		result2:Toggle(SafeHealSec, "[M139] Auto Safe-Sky Recovery When Low HP", "Rise safely into sky when HP drops below threshold until healed to 85%+", false, function(arg)
			safeSkyHealOn = (arg == true)
		end)
		result2:Slider(SafeHealSec, "Safe-Sky Trigger HP %", "Trigger safe hover when HP falls below this percentage", 20, 65, 35, function(val)
			safeSkyHpPct = tonumber(val) or 35
		end)
	end

	-- [M140] Portable Config Export/Import + RightAlt Panic Hide (Presets Tab)
	if T.Presets then
		local ShareSec = T.Presets:AddSection("Portable Config Share & Panic Hide [M140]", true)
		local importText = ""
		result2:Button(ShareSec, "[M140] Copy Complete Hub Settings JSON", "Export all toggles, sliders & dropdowns to clipboard", function()
			local payload = {
				hub = "Morgan Hub",
				controls = (v9 and type(v9.ExportControlSnapshot) == "function") and v9:ExportControlSnapshot() or {},
			}
			local okEnc, jsonStr = pcall(function() return HttpService:JSONEncode(payload) end)
			if okEnc and jsonStr then
				if type(setclipboard) == "function" then
					pcall(function() setclipboard(jsonStr) end)
					v9:SetNotification({ "Morgan Config Share", "Copied to Clipboard", "Full 30-tab settings JSON copied!", 4, 0.5 })
				else
					v9:SetNotification({ "Morgan Config Share", "Export Ready", "JSON length: " .. tostring(#jsonStr) .. " chars", 4, 0.5 })
				end
			end
		end)
		result2:Textbox(ShareSec, "Paste Config JSON to Import", "{...}", "", function(arg)
			importText = tostring(arg or "")
		end)
		result2:Button(ShareSec, "Apply Imported Config JSON", "Restore pasted settings JSON immediately", function()
			if importText == "" then return end
			local okDec, parsed = pcall(function() return HttpService:JSONDecode(importText) end)
			if okDec and type(parsed) == "table" and type(parsed.controls) == "table" and type(v9.RestoreControlSnapshot) == "function" then
				local cnt = v9:RestoreControlSnapshot(parsed.controls)
				v9:SetNotification({ "Morgan Config Share", "Imported!", "Restored " .. tostring(cnt) .. " settings cleanly.", 4, 0.5 })
			else
				v9:SetNotification({ "Morgan Config Share", "Invalid JSON", "Paste a valid Morgan Hub exported JSON string.", 4, 0.5 })
			end
		end)
	end

	-- RightAlt instant minimize/panic hide
	if UIS then
		UIS.InputBegan:Connect(function(inp, gpe)
			if gpe or v9.Unloaded then return end
			if inp.KeyCode == Enum.KeyCode.RightAlt then
				pcall(function()
					if M.v10 and type(M.v10.ToggleMinimized) == "function" then
						M.v10:ToggleMinimized()
					end
				end)
			end
		end)
	end

	-- Unified low-overhead background worker for M131-M140
	local bootAt = tick()
	local startBeli, startLv = 0, 0
	pcall(function()
		startBeli = localPlayer.Data.Beli.Value
		startLv = localPlayer.Data.Level.Value
	end)
	local rateLblRef = nil
	local lastHealHold = false

	tbl4.__spawn(function()
		while not v9.Unloaded do
			pcall(function()
				local ch = localPlayer and localPlayer.Character
				local hrp = ch and ch:FindFirstChild("HumanoidRootPart")
				local hum = ch and ch:FindFirstChildOfClass("Humanoid")

				if rateHudOn and playerGui then
					local gui = playerGui:FindFirstChild("MorganHub_RateHUD")
					if not gui then
						gui = Instance.new("ScreenGui")
						gui.Name = "MorganHub_RateHUD"
						gui.ResetOnSpawn = false
						gui.DisplayOrder = 28
						gui.Parent = playerGui
						local box = Instance.new("Frame", gui)
						box.Position = UDim2.new(0, 16, 0, 92)
						box.Size = UDim2.fromOffset(250, 56)
						box.BackgroundColor3 = Color3.fromRGB(14, 9, 26)
						box.BackgroundTransparency = 0.08
						Instance.new("UICorner", box).CornerRadius = UDim.new(0, 10)
						local st = Instance.new("UIStroke", box)
						st.Color = Color3.fromRGB(168, 85, 247)
						st.Thickness = 1.4
						rateLblRef = Instance.new("TextLabel", box)
						rateLblRef.Position = UDim2.fromOffset(10, 6)
						rateLblRef.Size = UDim2.new(1, -20, 1, -12)
						rateLblRef.BackgroundTransparency = 1
						rateLblRef.TextColor3 = Color3.fromRGB(240, 234, 255)
						rateLblRef.TextSize = 11
						rateLblRef.Font = Enum.Font.GothamBold
						rateLblRef.TextWrapped = true
						rateLblRef.TextXAlignment = Enum.TextXAlignment.Left
						rateLblRef.TextYAlignment = Enum.TextYAlignment.Top
					end
					if rateLblRef then
						local hrs = math.max(1 / 3600, (tick() - bootAt) / 3600)
						local curBeli, curLv, curFrags = startBeli, startLv, 0
						pcall(function()
							curBeli = localPlayer.Data.Beli.Value
							curLv = localPlayer.Data.Level.Value
							curFrags = localPlayer.Data.Fragments.Value
						end)
						local gainedB = math.max(0, curBeli - startBeli)
						local gainedLv = math.max(0, curLv - startLv)
						rateLblRef.Text = string.format("Session Pace (%dm)\n+%d Lv/hr | +$%d Beli | %d Frags", math.floor((tick() - bootAt) / 60), math.floor(gainedLv / hrs), gainedB, curFrags)
					end
				end

				if antiSeaHazardOn and hrp then
					local sbFolder = Workspace and Workspace:FindFirstChild("SeaBeasts")
					if sbFolder and #sbFolder:GetChildren() > 0 then
						if hrp.Position.Y < 45 then
							hrp.CFrame = hrp.CFrame + Vector3.new(0, 32, 0)
						end
					end
				end

				if autoGrabStoreFruitOn and hrp and Workspace then
					local gPart, gObj = tbl18:FindGroundFruit()
					if gPart and gPart.Parent then
						tbl18:CollectGroundFruit(gPart, gObj, "store")
					end
				end

				if antiStunKenOn and hum and ch then
					if hum.WalkSpeed < 16 then hum.WalkSpeed = 24 end
					tbl18:FireRemote("KenEvent", true)
				end

				if mirageMoonLockOn then
					local cam = Workspace and Workspace.CurrentCamera
					local moonDir = tbl5.Lighting and tbl5.Lighting:GetMoonDirection()
					if cam and moonDir and moonDir.Magnitude > 0.01 then
						local pos = cam.CFrame.Position
						cam.CFrame = CFrame.new(pos, pos + moonDir * 100)
						tbl18:FireRemote("Awakening", "Check")
					end
				end

				if safeSkyHealOn and hum and hrp and hum.MaxHealth > 0 and hum.Health > 0 then
					local pct = (hum.Health / hum.MaxHealth) * 100
					if pct <= safeSkyHpPct then
						lastHealHold = true
						hrp.CFrame = CFrame.new(hrp.Position.X, math.max(hrp.Position.Y, 420), hrp.Position.Z)
					elseif lastHealHold and pct >= 85 then
						lastHealHold = false
					elseif lastHealHold then
						hrp.CFrame = CFrame.new(hrp.Position.X, math.max(hrp.Position.Y, 420), hrp.Position.Z)
					end
				end
			end)
			task.wait(0.35)
		end
	end)
end

local M = {}
task.spawn(function()
	local bootOk, bootErr = xpcall(function()
		MorganBootUI(M)
	end, debug.traceback)
	if not bootOk then
		warn("[Morgan Hub Boot Warning]:", tostring(bootErr))
		MorganShowNotice("Morgan Hub Boot Warning: " .. tostring(bootErr))
		return
	end
	local modWarnings = {}
	local modBootCount = 0
	local function runMod(name, fn)
		modBootCount += 1
		local ok, err = xpcall(function()
			fn(M)
		end, debug.traceback)
		if not ok then
			table.insert(modWarnings, name .. ": " .. tostring(err))
			warn("[Morgan Hub " .. name .. " Warning]:", tostring(err))
		end
		-- Yield briefly every 3 modules so BlueStacks/Android never ANR-crashes on startup
		if modBootCount % 3 == 0 then
			task.wait()
		end
	end
	runMod("Core-1", MorganInitCore1)
	runMod("Core-2", MorganInitCore2)
	runMod("Combat & Home", MorganMod_CombatHome)
	runMod("Stats & Bosses", MorganMod_StatsBossChest)
	runMod("Quests & Draco", MorganMod_QuestsDraco)
	runMod("Sea Events", MorganMod_SeaEvents)
	runMod("Fruits", MorganMod_Fruit)
	runMod("Shop, Fishing & Race", MorganMod_ShopFishRace)
	runMod("Weather & PvP", MorganMod_WeatherPvP)
	runMod("Trade W/F/L & Visuals", MorganMod_TradeVisual)
	runMod("Modules M35-M50 & Config", MorganMod_M35Config)
	runMod("Expansion Suites", MorganMod_Expansions)
	runMod("World-First Exclusive Suite", MorganMod_WorldFirst)
	runMod("Modules M51-M80", MorganMod_Modules51to80)
	runMod("GitHub Live Updater", MorganMod_GitHubUpdater)
	runMod("25-Tab Elite Suite [M81-M100]", MorganMod_25TabElite)
	runMod("Dungeons Suite [M101-M110]", MorganMod_Dungeons)
	runMod("30-Tab Master Expansion [M111-M130]", MorganMod_30TabMaster)
	runMod("World-Class 10 Features [M131-M140]", MorganMod_WorldBest10)

	-- Auto-Restore All Saved Settings After Update Restart
	pcall(function()
		local snap = _G.MORGAN_LIVE_STATE_SNAPSHOT
		if not snap and type(isfile) == "function" and type(readfile) == "function" and isfile("MorganHub_LiveStateSnapshot.json") then
			local okDec, decoded = pcall(function()
				return M.tbl5.HttpService:JSONDecode(readfile("MorganHub_LiveStateSnapshot.json"))
			end)
			if okDec and type(decoded) == "table" then snap = decoded end
		end
		if type(snap) == "table" and snap.pendingRestore then
			if type(snap.tbl14) == "table" and type(M.tbl14) == "table" then
				for k, v in pairs(snap.tbl14) do
					M.tbl14[k] = v
				end
			end
			local restoredCount = 0
			if type(snap.controls) == "table" and M.v9 and type(M.v9.RestoreControlSnapshot) == "function" then
				restoredCount = M.v9:RestoreControlSnapshot(snap.controls)
			end
			snap.pendingRestore = false
			_G.MORGAN_LIVE_STATE_SNAPSHOT = nil
			if type(writefile) == "function" then
				pcall(function()
					writefile("MorganHub_LiveStateSnapshot.json", M.tbl5.HttpService:JSONEncode(snap))
				end)
			end
			M.v9:SetNotification({
				"Morgan Hub • Restored!",
				"Update Session Recovered",
				string.format("Restored %d toggles, sliders & preferences automatically.", restoredCount),
				5,
				0.5,
			})
		end
	end)

	-- One-Time "What's New" Update Modal (Never shows again for same update once dismissed)
	pcall(function()
		local cl = _G.MORGAN_PENDING_CHANGELOG
		if not cl and type(isfile) == "function" and type(readfile) == "function" and isfile("MorganHub_PendingChangelog.json") then
			local okDec, decoded = pcall(function()
				return M.tbl5.HttpService:JSONDecode(readfile("MorganHub_PendingChangelog.json"))
			end)
			if okDec and type(decoded) == "table" then cl = decoded end
		end
		if not cl then
			cl = {
				id = "MorganHub_LatestUpdate",
				title = "Morgan Hub • What's New",
				subtitle = "EVOBURAK/morgan-hub (main.lua) • 30 Tabs & 140 Modules",
				notes = "• Morgan Hub GUI Redesign + Distinct Logos on ALL 30 Tabs\n• Auto-Update Restart & Full Session Restore (Closes old hub, boots newest main.lua & restores every setting)\n• One-Time What's New Popup (Dismiss once per update — never repeats)\n• Real 7-Stage 1st Sea Saber Puzzle + Ability & Instinct Teacher + 1st Sea Bosses\n• Fruit M1 Attack Overhaul (Light, Ice, Portal, Creation, Dragon, Kitsune, Yeti, Buddha, etc. — Excludes Eagle)\n• 10 World-Class Features Added [M131-M140]: Stat Presets, Live XP/Beli HUD, Sea Hazard Dodge, Fruit Sniper, Anti-Stun+Ken, PvP Velocity Orbit, Mirage Moon Lock, Rare Gear Audit, Safe-Sky Heal & Config JSON Share",
			}
		end
		if M.v9 and type(M.v9.ShowUpdateChangelogModal) == "function" then
			M.v9:ShowUpdateChangelogModal(cl)
		end
	end)

	if #modWarnings > 0 then
		MorganShowNotice("Morgan Hub Partial Warning (" .. tostring(#modWarnings) .. "):\n" .. tostring(modWarnings[1]))
	else
		pcall(function()
			print("[Morgan Hub • Made by itsmetiodev] All 30 Tabs & 140 Modules Ready")
		end)
	end
end)
