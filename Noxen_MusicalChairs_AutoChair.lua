local NOXEN_PFG_CLEANUP = function() end
local NOXEN_GENV = (getgenv and getgenv()) or _G
if NOXEN_GENV.NOXEN_PFG_BRIDGE then
    pcall(function() NOXEN_GENV.NOXEN_PFG_BRIDGE.clearAll() end)
end
local FTF_BRIDGE = {
    espState = (NOXEN_GENV.NOXEN_PFG_BRIDGE and NOXEN_GENV.NOXEN_PFG_BRIDGE.espState) or {},
    clearAll = function()
        pcall(NOXEN_PFG_CLEANUP)
    end,
}
NOXEN_GENV.NOXEN_PFG_BRIDGE = FTF_BRIDGE

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local MarketplaceService = game:GetService("MarketplaceService")
local Workspace = game:GetService("Workspace")

local LocalPlayer = Players.LocalPlayer
local GuiParent = nil
pcall(function() GuiParent = gethui and gethui() end)
GuiParent = GuiParent or game:GetService("CoreGui")

local OLD = GuiParent:FindFirstChild("NoxenHubUI")
if OLD then OLD:Destroy() end

local Theme = {
    Bg = Color3.fromRGB(10, 11, 16),
    Sidebar = Color3.fromRGB(13, 15, 22),
    Surface = Color3.fromRGB(22, 25, 36),
    SurfaceHover = Color3.fromRGB(30, 34, 48),
    OptionBg = Color3.fromRGB(16, 18, 28),
    OptionActive = Color3.fromRGB(28, 33, 48),
    Stroke = Color3.fromRGB(64, 68, 88),
    Text = Color3.fromRGB(246, 246, 250),
    SubText = Color3.fromRGB(162, 166, 184),
    Accent = Color3.fromRGB(255, 255, 255),
    Emerald = Color3.fromRGB(255, 255, 255)
}

local Icons = {
    Home = "rbxassetid://10723407389",
    Sword = "rbxassetid://10734975486",
    Eye = "rbxassetid://10723346959",
    User = "rbxassetid://10747373176",
    Settings = "rbxassetid://10734950309",
    Close = "rbxassetid://10747384394",
    Minus = "rbxassetid://10734896206",
    ChevronDown = "rbxassetid://10709790948",
    Sparkles = "rbxassetid://10734964441"
}

local Connections = {}
local function Track(conn)
    table.insert(Connections, conn)
    return conn
end

local HttpService = game:GetService("HttpService")
local StatsService = game:GetService("Stats")
local SAVE_FILE = "noxen_musical_chairs_v1.json"
local SavedState = {}
pcall(function()
    local rf = readfile or (syn and syn.readfile)
    local isf = isfile or (syn and syn.isfile)
    if rf and (not isf or isf(SAVE_FILE)) then
        local raw = rf(SAVE_FILE)
        if raw and #raw > 1 then
            local dec = HttpService:JSONDecode(raw)
            if type(dec) == "table" then SavedState = dec end
        end
    end
end)

local function SaveConfig()
    pcall(function()
        local wf = writefile or (syn and syn.writefile)
        if wf then
            wf(SAVE_FILE, HttpService:JSONEncode(SavedState))
        end
    end)
end

local function SaveVal(key, val)
    SavedState[key] = val
    SaveConfig()
end

local function LoadVal(key, fallback)
    if SavedState[key] ~= nil then return SavedState[key] end
    return fallback
end

local RealNoxenLogo = nil
pcall(function()
    local wf = writefile or (syn and syn.writefile)
    local gca = getcustomasset or getsynasset or (syn and syn.getcustomasset)
    local req = (syn and syn.request) or http_request or request or (fluxus and fluxus.request)
    if wf and gca and req then
        local r = req({ Url = "https://noxenauth.cloud/assets/logo.png", Method = "GET" })
        if r and r.Body and #r.Body > 100 then
            wf("noxen_site_logo.png", r.Body)
            RealNoxenLogo = gca("noxen_site_logo.png")
        end
    end
end)

local function MakeDraggable(handle, target)
    local dragging, dragStart, startPos
    handle.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = inp.Position
            startPos = target.Position
        end
    end)
    Track(UserInputService.InputChanged:Connect(function(inp)
        if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
            local delta = inp.Position - dragStart
            target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end))
    Track(UserInputService.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))
end

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "NoxenHubUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.AutoLocalize = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = GuiParent

local SoundService = game:GetService("SoundService")
local function PlayBubbleClick()
    pcall(function()
        local s = Instance.new("Sound")
        s.SoundId = "rbxassetid://6895079853"
        s.Volume = 0.35
        s.PlaybackSpeed = 1.05
        s.Parent = SoundService
        s:Play()
        s.Ended:Connect(function()
            if s and s.Parent then s:Destroy() end
        end)
        task.delay(1.5, function()
            if s and s.Parent then s:Destroy() end
        end)
    end)
end

local function HookBubbleSound(obj)
    if obj:IsA("GuiButton") and not obj:GetAttribute("NoxenBubbleHooked") then
        obj:SetAttribute("NoxenBubbleHooked", true)
        obj.MouseButton1Click:Connect(PlayBubbleClick)
    end
end
Track(ScreenGui.DescendantAdded:Connect(HookBubbleSound))

local Main = Instance.new("CanvasGroup")
Main.Name = "Main"
Main.Size = UDim2.new(0, 620, 0, 400)
Main.AnchorPoint = Vector2.new(0.5, 0.5)
Main.Position = UDim2.new(0.5, 0, 0.5, 0)
Main.BackgroundColor3 = Theme.Bg
Main.BackgroundTransparency = 0.04
Main.GroupTransparency = 1
Main.BorderSizePixel = 0
Main.Active = true
Main.Parent = ScreenGui

local MainScale = Instance.new("UIScale")
MainScale.Scale = 0.92
MainScale.Parent = Main

local function NoxViewportSize()
    local cam = workspace.CurrentCamera
    return (cam and cam.ViewportSize) or Vector2.new(1280, 720)
end

local function GetResponsiveScale()
    local vp = NoxViewportSize()
    local sx = (vp.X - 24) / math.max(1, Main.Size.X.Offset)
    local sy = (vp.Y - 24) / math.max(1, Main.Size.Y.Offset)
    return math.clamp(math.min(1, sx, sy), 0.52, 1)
end

local isAnimating = false
local ViewportClampers = {}

local function ApplyResponsiveScale()
    local sc = GetResponsiveScale()
    if Main.Visible and not isAnimating then
        MainScale.Scale = sc
    end
    for _, fn in ipairs(ViewportClampers) do pcall(fn) end
end

local function BindViewportResponsive()
    local cam = workspace.CurrentCamera
    if cam then
        Track(cam:GetPropertyChangedSignal("ViewportSize"):Connect(ApplyResponsiveScale))
    end
end
BindViewportResponsive()
Track(workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(BindViewportResponsive))

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 18)
MainCorner.Parent = Main

local MainStroke = Instance.new("UIStroke")
MainStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
MainStroke.Color = Color3.fromRGB(72, 76, 98)
MainStroke.Thickness = 1.2
MainStroke.Transparency = 0.15
MainStroke.Parent = Main

local ParticleLayer = Instance.new("Frame")
ParticleLayer.Size = UDim2.new(1, 0, 1, 0)
ParticleLayer.BackgroundTransparency = 1
ParticleLayer.ZIndex = 1
ParticleLayer.Parent = Main

local particles = {}
for i = 1, 16 do
    local dot = Instance.new("Frame")
    local sz = math.random(2, 3)
    dot.Size = UDim2.new(0, sz, 0, sz)
    dot.Position = UDim2.new(math.random(), 0, math.random(), 0)
    dot.BackgroundColor3 = Color3.fromRGB(220, 226, 255)
    dot.BackgroundTransparency = math.random(55, 85) / 100
    dot.BorderSizePixel = 0
    dot.ZIndex = 1
    dot.Parent = ParticleLayer
    local dc = Instance.new("UICorner")
    dc.CornerRadius = UDim.new(1, 0)
    dc.Parent = dot
    table.insert(particles, { obj = dot, speed = math.random(5, 14) / 10000 })
end

Track(RunService.RenderStepped:Connect(function()
    if not Main.Visible then return end
    for _, p in ipairs(particles) do
        local pos = p.obj.Position
        local ny = pos.Y.Scale - p.speed
        if ny < -0.02 then
            p.obj.Position = UDim2.new(math.random(), 0, 1.02, 0)
        else
            p.obj.Position = UDim2.new(pos.X.Scale, 0, ny, 0)
        end
    end
end))

local TopBar = Instance.new("Frame")
TopBar.Name = "TopBar"
TopBar.Size = UDim2.new(1, 0, 0, 56)
TopBar.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
TopBar.BackgroundTransparency = 0.08
TopBar.BorderSizePixel = 0
TopBar.Active = true
TopBar.ZIndex = 4
TopBar.Parent = Main
local TopGrad = Instance.new("UIGradient")
TopGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(20, 23, 34)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(12, 14, 21))
})
TopGrad.Rotation = 90
TopGrad.Parent = TopBar

MakeDraggable(TopBar, Main)

local TopLine = Instance.new("Frame")
TopLine.Size = UDim2.new(1, 0, 0, 1)
TopLine.Position = UDim2.new(0, 0, 1, -1)
TopLine.BackgroundColor3 = Theme.Stroke
TopLine.BackgroundTransparency = 0.45
TopLine.BorderSizePixel = 0
TopLine.ZIndex = 5
TopLine.Parent = TopBar

if RealNoxenLogo then
    local LogoImg = Instance.new("ImageLabel")
    LogoImg.Size = UDim2.new(0, 32, 0, 32)
    LogoImg.Position = UDim2.new(0, 16, 0.5, -16)
    LogoImg.BackgroundTransparency = 1
    LogoImg.Image = RealNoxenLogo
    LogoImg.ImageColor3 = Theme.Accent
    LogoImg.ScaleType = Enum.ScaleType.Fit
    LogoImg.ZIndex = 6
    LogoImg.Parent = TopBar
else
    local LogoN = Instance.new("TextLabel")
    LogoN.Size = UDim2.new(0, 32, 0, 32)
    LogoN.Position = UDim2.new(0, 16, 0.5, -16)
    LogoN.BackgroundTransparency = 1
    LogoN.Text = "N"
    LogoN.Font = Enum.Font.GothamBlack
    LogoN.TextSize = 24
    LogoN.TextColor3 = Theme.Accent
    LogoN.ZIndex = 6
    LogoN.Parent = TopBar
end

local TitleLbl = Instance.new("TextLabel")
TitleLbl.Size = UDim2.new(0, 340, 0, 19)
TitleLbl.Position = UDim2.new(0, 58, 0, 9)
TitleLbl.BackgroundTransparency = 1
TitleLbl.Text = "NOXEN"
TitleLbl.Font = Enum.Font.GothamBold
TitleLbl.TextSize = 14.5
TitleLbl.TextColor3 = Theme.Accent
TitleLbl.TextXAlignment = Enum.TextXAlignment.Left
TitleLbl.ZIndex = 5
TitleLbl.Parent = TopBar

local TitleShimmer = Instance.new("UIGradient")
TitleShimmer.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(145, 150, 168)),
    ColorSequenceKeypoint.new(0.42, Color3.fromRGB(255, 255, 255)),
    ColorSequenceKeypoint.new(0.58, Color3.fromRGB(255, 255, 255)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(145, 150, 168))
})
TitleShimmer.Offset = Vector2.new(-1, 0)
TitleShimmer.Parent = TitleLbl

task.spawn(function()
    while TitleLbl and TitleLbl.Parent do
        TitleShimmer.Offset = Vector2.new(-1, 0)
        local t = TweenService:Create(TitleShimmer, TweenInfo.new(2.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), { Offset = Vector2.new(1, 0) })
        t:Play()
        t.Completed:Wait()
        task.wait(0.8)
    end
end)

local GameNameLbl = Instance.new("TextLabel")
GameNameLbl.Size = UDim2.new(0, 340, 0, 15)
GameNameLbl.Position = UDim2.new(0, 58, 0, 29)
GameNameLbl.BackgroundTransparency = 1
GameNameLbl.Text = "Loading game..."
GameNameLbl.Font = Enum.Font.GothamMedium
GameNameLbl.TextSize = 11
GameNameLbl.TextColor3 = Theme.SubText
GameNameLbl.TextXAlignment = Enum.TextXAlignment.Left
GameNameLbl.TextTruncate = Enum.TextTruncate.AtEnd
GameNameLbl.ZIndex = 5
GameNameLbl.Parent = TopBar

task.spawn(function()
    local gameName = nil
    pcall(function()
        local req = (syn and syn.request) or http_request or request or (fluxus and fluxus.request)
        if req and game.GameId and game.GameId > 0 then
            local r = req({ Url = "https://games.roblox.com/v1/games?universeIds=" .. tostring(game.GameId), Method = "GET" })
            if r and r.Body then
                local hs = game:GetService("HttpService")
                local dec = hs:JSONDecode(r.Body)
                if dec and dec.data and dec.data[1] and dec.data[1].name then
                    gameName = dec.data[1].name
                end
            end
        end
    end)
    if not gameName then
        local ok, info = pcall(function() return MarketplaceService:GetProductInfo(game.PlaceId) end)
        if ok and info and info.Name then gameName = info.Name end
    end
    GameNameLbl.Text = gameName or "Roblox"
end)

local function StyleCard(card, stroke)
    card.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    card.BackgroundTransparency = 0.08
    local cg = Instance.new("UIGradient")
    cg.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(26, 30, 44)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 18, 28))
    })
    cg.Rotation = 90
    cg.Parent = card
    if stroke then
        stroke.Color = Color3.fromRGB(255, 255, 255)
        stroke.Transparency = 0.84
        local sg = Instance.new("UIGradient")
        sg.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0),
            NumberSequenceKeypoint.new(0.5, 0.45),
            NumberSequenceKeypoint.new(1, 0.72)
        })
        sg.Rotation = 90
        sg.Parent = stroke
    end
end

local function MakeTopIconBtn(xOffset, iconId, isDanger)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, 30, 0, 30)
    b.Position = UDim2.new(1, xOffset, 0.5, -15)
    b.BackgroundColor3 = Theme.Surface
    b.Text = ""
    b.AutoButtonColor = false
    b.ZIndex = 5
    b.Parent = TopBar
    local bc = Instance.new("UICorner")
    bc.CornerRadius = UDim.new(0, 8)
    bc.Parent = b
    local bs = Instance.new("UIStroke")
    bs.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    bs.Color = Theme.Stroke
    bs.Thickness = 1
    bs.Transparency = 0.25
    bs.Parent = b
    StyleCard(b, bs)
    local ic = Instance.new("ImageLabel")
    ic.Size = UDim2.new(0, 15, 0, 15)
    ic.Position = UDim2.new(0.5, -7, 0.5, -7)
    ic.BackgroundTransparency = 1
    ic.Image = iconId
    ic.ImageColor3 = Theme.SubText
    ic.ZIndex = 6
    ic.Parent = b
    b.MouseEnter:Connect(function()
        TweenService:Create(bs, TweenInfo.new(0.16), {
            Color = isDanger and Color3.fromRGB(248, 113, 113) or Theme.Accent,
            Transparency = 0.2
        }):Play()
        TweenService:Create(ic, TweenInfo.new(0.16), {
            ImageColor3 = isDanger and Color3.fromRGB(248, 113, 113) or Theme.Accent
        }):Play()
    end)
    b.MouseLeave:Connect(function()
        TweenService:Create(bs, TweenInfo.new(0.16), { Color = Color3.fromRGB(255, 255, 255), Transparency = 0.84 }):Play()
        TweenService:Create(ic, TweenInfo.new(0.16), { ImageColor3 = Theme.SubText }):Play()
    end)
    return b
end

local CloseBtn = MakeTopIconBtn(-44, Icons.Close, true)
local MinBtn = MakeTopIconBtn(-80, Icons.Minus, false)

local SearchBox = Instance.new("Frame")
SearchBox.Name = "SearchBox"
SearchBox.Size = UDim2.new(0, 176, 0, 30)
SearchBox.Position = UDim2.new(1, -266, 0.5, -15)
SearchBox.BackgroundColor3 = Theme.Surface
SearchBox.ZIndex = 5
SearchBox.Parent = TopBar
local SearchC = Instance.new("UICorner")
SearchC.CornerRadius = UDim.new(0, 8)
SearchC.Parent = SearchBox
local SearchS = Instance.new("UIStroke")
SearchS.Color = Theme.Stroke
SearchS.Thickness = 1
SearchS.Transparency = 0.25
SearchS.Parent = SearchBox
StyleCard(SearchBox, SearchS)

local SearchIcon = Instance.new("ImageLabel")
SearchIcon.Size = UDim2.new(0, 13, 0, 13)
SearchIcon.Position = UDim2.new(0, 10, 0.5, -6)
SearchIcon.BackgroundTransparency = 1
SearchIcon.Image = "rbxassetid://10734943674"
SearchIcon.ImageColor3 = Theme.SubText
SearchIcon.ZIndex = 6
SearchIcon.Parent = SearchBox

local SearchInput = Instance.new("TextBox")
SearchInput.Size = UDim2.new(1, -34, 1, 0)
SearchInput.Position = UDim2.new(0, 28, 0, 0)
SearchInput.BackgroundTransparency = 1
SearchInput.Text = ""
SearchInput.PlaceholderText = "Search..."
SearchInput.PlaceholderColor3 = Theme.SubText
SearchInput.Font = Enum.Font.GothamMedium
SearchInput.TextSize = 11.5
SearchInput.TextColor3 = Theme.Text
SearchInput.TextXAlignment = Enum.TextXAlignment.Left
SearchInput.ClearTextOnFocus = false
SearchInput.ZIndex = 6
SearchInput.Parent = SearchBox

SearchInput.Focused:Connect(function()
    TweenService:Create(SearchS, TweenInfo.new(0.16), { Color = Theme.Accent, Transparency = 0.45 }):Play()
    TweenService:Create(SearchIcon, TweenInfo.new(0.16), { ImageColor3 = Theme.Text }):Play()
end)
SearchInput.FocusLost:Connect(function()
    TweenService:Create(SearchS, TweenInfo.new(0.16), { Color = Color3.fromRGB(255, 255, 255), Transparency = 0.84 }):Play()
    TweenService:Create(SearchIcon, TweenInfo.new(0.16), { ImageColor3 = Theme.SubText }):Play()
end)

local AccentButtons = {}
local AccentFills = {}
local AccentTexts = {}
local AccentImages = {}
local ThemeRefreshers = {}

local Sidebar = Instance.new("Frame")
Sidebar.Name = "Sidebar"
Sidebar.Size = UDim2.new(0, 168, 1, -56)
Sidebar.Position = UDim2.new(0, 0, 0, 56)
Sidebar.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
Sidebar.BackgroundTransparency = 0.12
Sidebar.BorderSizePixel = 0
Sidebar.ZIndex = 3
Sidebar.Parent = Main
local SideGrad = Instance.new("UIGradient")
SideGrad.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(16, 19, 28)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(10, 11, 17))
})
SideGrad.Rotation = 90
SideGrad.Parent = Sidebar

local SideLine = Instance.new("Frame")
SideLine.Size = UDim2.new(0, 1, 1, 0)
SideLine.Position = UDim2.new(1, -1, 0, 0)
SideLine.BackgroundColor3 = Theme.Stroke
SideLine.BackgroundTransparency = 0.45
SideLine.BorderSizePixel = 0
SideLine.ZIndex = 4
SideLine.Parent = Sidebar

local TabList = Instance.new("ScrollingFrame")
TabList.Size = UDim2.new(1, -16, 1, -74)
TabList.Position = UDim2.new(0, 8, 0, 10)
TabList.BackgroundTransparency = 1
TabList.BorderSizePixel = 0
TabList.ScrollBarThickness = 2
TabList.CanvasSize = UDim2.new(0, 0, 0, 0)
TabList.AutomaticCanvasSize = Enum.AutomaticSize.Y
TabList.ZIndex = 4
TabList.Parent = Sidebar

local TabLayout = Instance.new("UIListLayout")
TabLayout.SortOrder = Enum.SortOrder.LayoutOrder
TabLayout.Padding = UDim.new(0, 5)
TabLayout.Parent = TabList

local ProfileBox = Instance.new("Frame")
ProfileBox.Size = UDim2.new(1, 0, 0, 56)
ProfileBox.Position = UDim2.new(0, 0, 1, -56)
ProfileBox.BackgroundTransparency = 1
ProfileBox.ZIndex = 4
ProfileBox.Parent = Sidebar

local ProfileLine = Instance.new("Frame")
ProfileLine.Size = UDim2.new(1, 0, 0, 1)
ProfileLine.Position = UDim2.new(0, 0, 0, 0)
ProfileLine.BackgroundColor3 = Theme.Stroke
ProfileLine.BackgroundTransparency = 0.45
ProfileLine.BorderSizePixel = 0
ProfileLine.ZIndex = 5
ProfileLine.Parent = ProfileBox

local AvatarImg = Instance.new("ImageLabel")
AvatarImg.Size = UDim2.new(0, 32, 0, 32)
AvatarImg.Position = UDim2.new(0, 12, 0.5, -16)
AvatarImg.BackgroundColor3 = Theme.Surface
AvatarImg.ZIndex = 5
AvatarImg.Parent = ProfileBox
local AvC = Instance.new("UICorner")
AvC.CornerRadius = UDim.new(1, 0)
AvC.Parent = AvatarImg
local AvS = Instance.new("UIStroke")
AvS.Color = Theme.Stroke
AvS.Thickness = 1.2
AvS.Transparency = 0.2
AvS.Parent = AvatarImg

task.spawn(function()
    if LocalPlayer then
        local ok, img = pcall(function()
            return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
        end)
        if ok and img then AvatarImg.Image = img end
    end
end)

local UserLbl = Instance.new("TextLabel")
UserLbl.Size = UDim2.new(1, -56, 0, 16)
UserLbl.Position = UDim2.new(0, 52, 0, 12)
UserLbl.BackgroundTransparency = 1
UserLbl.Text = LocalPlayer and LocalPlayer.DisplayName or "User"
UserLbl.Font = Enum.Font.GothamBold
UserLbl.TextSize = 12
UserLbl.TextColor3 = Theme.Text
UserLbl.TextXAlignment = Enum.TextXAlignment.Left
UserLbl.TextTruncate = Enum.TextTruncate.AtEnd
UserLbl.ZIndex = 5
UserLbl.Parent = ProfileBox

local HandleLbl = Instance.new("TextLabel")
HandleLbl.Size = UDim2.new(1, -56, 0, 14)
HandleLbl.Position = UDim2.new(0, 52, 0, 29)
HandleLbl.BackgroundTransparency = 1
HandleLbl.Text = "@" .. (LocalPlayer and LocalPlayer.Name or "player")
HandleLbl.Font = Enum.Font.GothamMedium
HandleLbl.TextSize = 10.5
HandleLbl.TextColor3 = Theme.SubText
HandleLbl.TextXAlignment = Enum.TextXAlignment.Left
HandleLbl.TextTruncate = Enum.TextTruncate.AtEnd
HandleLbl.ZIndex = 5
HandleLbl.Parent = ProfileBox

local ContentHolder = Instance.new("Frame")
ContentHolder.Name = "ContentHolder"
ContentHolder.Size = UDim2.new(1, -168, 1, -56)
ContentHolder.Position = UDim2.new(0, 168, 0, 56)
ContentHolder.BackgroundTransparency = 1
ContentHolder.ZIndex = 3
ContentHolder.Parent = Main

local ResizeGrip = Instance.new("TextButton")
ResizeGrip.Name = "ResizeGrip"
ResizeGrip.Size = UDim2.new(0, 22, 0, 22)
ResizeGrip.Position = UDim2.new(1, -22, 1, -22)
ResizeGrip.BackgroundTransparency = 1
ResizeGrip.Text = ""
ResizeGrip.AutoButtonColor = false
ResizeGrip.ZIndex = 20
ResizeGrip.Parent = Main

local GripArc = Instance.new("Frame")
GripArc.Size = UDim2.new(0, 18, 0, 18)
GripArc.Position = UDim2.new(1, -20, 1, -20)
GripArc.BackgroundTransparency = 1
GripArc.ClipsDescendants = true
GripArc.ZIndex = 19
GripArc.Parent = ResizeGrip

local GripCircle = Instance.new("Frame")
GripCircle.Size = UDim2.new(0, 32, 0, 32)
GripCircle.Position = UDim2.new(0, -16, 0, -16)
GripCircle.BackgroundTransparency = 1
GripCircle.ZIndex = 19
GripCircle.Parent = GripArc
local GripCorner = Instance.new("UICorner")
GripCorner.CornerRadius = UDim.new(0, 16)
GripCorner.Parent = GripCircle
local GripStroke = Instance.new("UIStroke")
GripStroke.Color = Theme.SubText
GripStroke.Thickness = 2.5
GripStroke.Transparency = 0.35
GripStroke.Parent = GripCircle

ResizeGrip.MouseEnter:Connect(function()
    TweenService:Create(GripStroke, TweenInfo.new(0.15), { Color = Theme.Accent, Transparency = 0 }):Play()
end)
ResizeGrip.MouseLeave:Connect(function()
    TweenService:Create(GripStroke, TweenInfo.new(0.15), { Color = Theme.SubText, Transparency = 0.35 }):Play()
end)

do
    local resizing, rStart, startSize
    ResizeGrip.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            resizing = true
            rStart = inp.Position
            startSize = Main.Size
        end
    end)
    Track(UserInputService.InputChanged:Connect(function(inp)
        if resizing and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
            local delta = inp.Position - rStart
            local nw = math.clamp(startSize.X.Offset + delta.X, 540, 700)
            local nh = math.clamp(startSize.Y.Offset + delta.Y, 340, 460)
            Main.Size = UDim2.new(0, nw, 0, nh)
        end
    end))
    Track(UserInputService.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            resizing = false
        end
    end))
end

local ResizeHandle = Instance.new("TextButton")
ResizeHandle.Name = "ResizeHandle"
ResizeHandle.Size = UDim2.fromOffset(28, 28)
ResizeHandle.Position = UDim2.new(1, -28, 1, -28)
ResizeHandle.BackgroundTransparency = 1
ResizeHandle.Text = ""
ResizeHandle.AutoButtonColor = false
ResizeHandle.ClipsDescendants = true
ResizeHandle.ZIndex = 50
ResizeHandle.Parent = Main

local ResizeArc = Instance.new("Frame")
ResizeArc.Name = "ResizeArc"
ResizeArc.Size = UDim2.fromOffset(52, 52)
ResizeArc.Position = UDim2.fromOffset(-24, -24)
ResizeArc.BackgroundTransparency = 1
ResizeArc.ZIndex = 51
ResizeArc.Parent = ResizeHandle
local ResizeArcCorner = Instance.new("UICorner")
ResizeArcCorner.CornerRadius = UDim.new(0, 18)
ResizeArcCorner.Parent = ResizeArc
local ResizeArcStroke = Instance.new("UIStroke")
ResizeArcStroke.Thickness = 3
ResizeArcStroke.Color = Theme.SubText
ResizeArcStroke.Transparency = 0.35
ResizeArcStroke.Parent = ResizeArc

local isResizing = false
local resizeStartMouse = Vector2.zero
local resizeStartSize = Vector2.zero
local resizeStartPos = Main.Position

ResizeHandle.MouseEnter:Connect(function()
    if not isResizing then
        TweenService:Create(ResizeArcStroke, TweenInfo.new(0.15), {
            Color = Theme.Accent,
            Transparency = 0,
            Thickness = 3.8
        }):Play()
    end
end)
ResizeHandle.MouseLeave:Connect(function()
    if not isResizing then
        TweenService:Create(ResizeArcStroke, TweenInfo.new(0.15), {
            Color = Theme.SubText,
            Transparency = 0.35,
            Thickness = 3
        }):Play()
    end
end)
ResizeHandle.InputBegan:Connect(function(inp)
    if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
        isResizing = true
        resizeStartMouse = Vector2.new(inp.Position.X, inp.Position.Y)
        resizeStartSize = Vector2.new(Main.AbsoluteSize.X, Main.AbsoluteSize.Y)
        resizeStartPos = Main.Position
        TweenService:Create(ResizeArcStroke, TweenInfo.new(0.1), {
            Color = Theme.Emerald,
            Transparency = 0,
            Thickness = 4
        }):Play()
    end
end)
Track(UserInputService.InputChanged:Connect(function(inp)
    if isResizing and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
        local dx = inp.Position.X - resizeStartMouse.X
        local dy = inp.Position.Y - resizeStartMouse.Y
        local newW = math.clamp(math.floor(resizeStartSize.X + dx + 0.5), 540, 920)
        local newH = math.clamp(math.floor(resizeStartSize.Y + dy + 0.5), 340, 620)
        local appliedDx = newW - resizeStartSize.X
        local appliedDy = newH - resizeStartSize.Y
        Main.Size = UDim2.fromOffset(newW, newH)
        Main.Position = UDim2.new(
            resizeStartPos.X.Scale, resizeStartPos.X.Offset + math.floor(appliedDx * 0.5),
            resizeStartPos.Y.Scale, resizeStartPos.Y.Offset + math.floor(appliedDy * 0.5)
        )
    end
end))
Track(UserInputService.InputEnded:Connect(function(inp)
    if isResizing and (inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch) then
        isResizing = false
        TweenService:Create(ResizeArcStroke, TweenInfo.new(0.15), {
            Color = Theme.SubText,
            Transparency = 0.35,
            Thickness = 3
        }):Play()
    end
end))

local OpenPill = Instance.new("TextButton")
OpenPill.Size = UDim2.new(0, 48, 0, 48)
OpenPill.AnchorPoint = Vector2.new(0.5, 0.5)
OpenPill.Position = UDim2.new(0, 42, 0.5, 0)
OpenPill.BackgroundColor3 = Theme.Bg
OpenPill.Text = RealNoxenLogo and "" or "N"
OpenPill.Font = Enum.Font.GothamBlack
OpenPill.TextSize = 20
OpenPill.TextColor3 = Theme.Accent
OpenPill.Visible = false
OpenPill.AutoButtonColor = false
OpenPill.Parent = ScreenGui
local OpenPillC = Instance.new("UICorner")
OpenPillC.CornerRadius = UDim.new(0, 14)
OpenPillC.Parent = OpenPill
local OpenPillS = Instance.new("UIStroke")
OpenPillS.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
OpenPillS.Color = Theme.Stroke
OpenPillS.Thickness = 1.2
OpenPillS.Parent = OpenPill
StyleCard(OpenPill, OpenPillS)
local OpenPillScale = Instance.new("UIScale")
OpenPillScale.Scale = 0.8
OpenPillScale.Parent = OpenPill

local function ClampOpenPillPosition()
    local vp = NoxViewportSize()
    local pos = OpenPill.Position
    local x = pos.X.Scale * vp.X + pos.X.Offset
    local y = pos.Y.Scale * vp.Y + pos.Y.Offset
    local half = math.max(24, OpenPill.AbsoluteSize.X / 2)
    x = math.clamp(x, half + 8, math.max(half + 8, vp.X - half - 8))
    y = math.clamp(y, half + 8, math.max(half + 8, vp.Y - half - 8))
    OpenPill.Position = UDim2.fromOffset(x, y)
end
table.insert(ViewportClampers, function()
    if OpenPill.Visible then ClampOpenPillPosition() end
end)

if RealNoxenLogo then
    local pImg = Instance.new("ImageLabel")
    pImg.Size = UDim2.new(0, 28, 0, 28)
    pImg.Position = UDim2.new(0.5, -14, 0.5, -14)
    pImg.BackgroundTransparency = 1
    pImg.Image = RealNoxenLogo
    pImg.ImageColor3 = Theme.Accent
    pImg.ScaleType = Enum.ScaleType.Fit
    pImg.Parent = OpenPill
end

local pillDragged = false
do
    local dragging, dragStart, startPos
    OpenPill.InputBegan:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            pillDragged = false
            dragStart = inp.Position
            startPos = OpenPill.Position
        end
    end)
    Track(UserInputService.InputChanged:Connect(function(inp)
        if dragging and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
            local delta = inp.Position - dragStart
            if delta.Magnitude > 5 then pillDragged = true end
            OpenPill.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
            ClampOpenPillPosition()
        end
    end))
    Track(UserInputService.InputEnded:Connect(function(inp)
        if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))
end

local isUiOpen = true
isAnimating = false

local function AnimateOpen()
    isUiOpen = true
    Main.Visible = true
    Main.GroupTransparency = 1
    local targetScale = GetResponsiveScale()
    MainScale.Scale = targetScale * 0.92
    OpenPill.Visible = false
    TweenService:Create(Main, TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { GroupTransparency = 0 }):Play()
    TweenService:Create(MainScale, TweenInfo.new(0.32, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = targetScale }):Play()
end

local function SetOpen(state)
    if isAnimating or state == isUiOpen then return end
    isAnimating = true
    if state then
        TweenService:Create(OpenPillScale, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0.7 }):Play()
        task.delay(0.14, function()
            AnimateOpen()
            isAnimating = false
        end)
    else
        isUiOpen = false
        TweenService:Create(Main, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.In), { GroupTransparency = 1 }):Play()
        TweenService:Create(MainScale, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.In), { Scale = 0.9 }):Play()
        task.delay(0.22, function()
            Main.Visible = false
            ClampOpenPillPosition()
            OpenPill.Visible = true
            OpenPillScale.Scale = 0.75
            TweenService:Create(OpenPillScale, TweenInfo.new(0.26, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()
            isAnimating = false
        end)
    end
end

MinBtn.MouseButton1Click:Connect(function() SetOpen(false) end)
OpenPill.MouseButton1Click:Connect(function()
    if pillDragged then
        pillDragged = false
        return
    end
    SetOpen(true)
end)
CloseBtn.MouseButton1Click:Connect(function()
    if isAnimating then return end
    isAnimating = true
    local tiClose = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.In)
    local tFade = TweenService:Create(Main, tiClose, { GroupTransparency = 1 })
    TweenService:Create(MainScale, tiClose, { Scale = MainScale.Scale * 0.9 }):Play()
    pcall(function()
        if OpenPill then OpenPill.Visible = false end
        local hud = ScreenGui:FindFirstChild("NoxenStatsHUD")
        if hud then hud.Visible = false end
    end)
    tFade:Play()
    tFade.Completed:Connect(function()
        if FTF_BRIDGE then
            pcall(function()
                if type(FTF_BRIDGE.espState) == "table" then
                    for k, v in pairs(FTF_BRIDGE.espState) do
                        if type(v) == "boolean" then
                            FTF_BRIDGE.espState[k] = false
                        end
                    end
                end
            end)
            pcall(function()
                local hum = LocalPlayer and LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
                if hum then hum.WalkSpeed = 16 end
            end)
            pcall(function() if FTF_BRIDGE.setShiftLock then FTF_BRIDGE.setShiftLock(false) end end)
            pcall(function() if FTF_BRIDGE.FTF and FTF_BRIDGE.FTF.applyNoFog then FTF_BRIDGE.FTF.applyNoFog(false) end end)
            pcall(function() if FTF_BRIDGE.FTF and FTF_BRIDGE.FTF.applyFullbright then FTF_BRIDGE.FTF.applyFullbright(false) end end)
            pcall(function() if FTF_BRIDGE.clearAll then FTF_BRIDGE.clearAll() end end)
            pcall(function() if FTF_BRIDGE.MainGui then FTF_BRIDGE.MainGui:Destroy() end end)
        end
        for _, c in ipairs(Connections) do pcall(function() c:Disconnect() end) end
        pcall(function() ScreenGui:Destroy() end)
    end)
end)

local ToggleKey = Enum.KeyCode.RightShift
local ListeningKeybind = false

Track(UserInputService.InputBegan:Connect(function(inp)
    if ListeningKeybind or UserInputService:GetFocusedTextBox() then return end
    if inp.KeyCode == ToggleKey then
        SetOpen(not isUiOpen)
    end
end))

local NotifyHolder = Instance.new("Frame")
NotifyHolder.Size = UDim2.new(0, 290, 1, -28)
NotifyHolder.Position = UDim2.new(1, -304, 0, 14)
NotifyHolder.BackgroundTransparency = 1
NotifyHolder.Parent = ScreenGui
local NotifyLayout = Instance.new("UIListLayout")
NotifyLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
NotifyLayout.Padding = UDim.new(0, 10)
NotifyLayout.Parent = NotifyHolder

local NoxenHub = {}
local QuickKeybindToggles = {}
local RefreshMobileQuick = nil
local MobileQuickTitleLbl = nil
local tabs = {}
local activeTab = nil
local tabOrder = 0

function NoxenHub:Notify(title, msg, duration)
    local dur = duration or 2.8
    local wrap = Instance.new("Frame")
    wrap.Size = UDim2.new(1, 0, 0, 66)
    wrap.BackgroundTransparency = 1
    wrap.Parent = NotifyHolder

    local card = Instance.new("CanvasGroup")
    card.Size = UDim2.new(1, 0, 1, 0)
    card.Position = UDim2.new(0, 320, 0, 0)
    card.BackgroundTransparency = 1
    card.GroupTransparency = 1
    card.BorderSizePixel = 0
    card.Parent = wrap
    local cc = Instance.new("UICorner")
    cc.CornerRadius = UDim.new(0, 13)
    cc.Parent = card
    local cs = Instance.new("UIStroke")
    cs.Color = Color3.fromRGB(255, 255, 255)
    cs.Thickness = 1.1
    cs.Transparency = 0.82
    cs.Parent = card
    local csg = Instance.new("UIGradient")
    csg.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0),
        NumberSequenceKeypoint.new(0.5, 0.45),
        NumberSequenceKeypoint.new(1, 0.72)
    })
    csg.Rotation = 90
    csg.Parent = cs

    local cardBg = Instance.new("Frame")
    cardBg.Size = UDim2.new(1, 0, 1, 0)
    cardBg.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    cardBg.BackgroundTransparency = 0.06
    cardBg.BorderSizePixel = 0
    cardBg.ZIndex = 0
    cardBg.Parent = card
    local cardBgG = Instance.new("UIGradient")
    cardBgG.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(26, 30, 44)),
        ColorSequenceKeypoint.new(1, Color3.fromRGB(16, 18, 28))
    })
    cardBgG.Rotation = 90
    cardBgG.Parent = cardBg

    local accent = Instance.new("Frame")
    accent.Size = UDim2.new(0, 3, 0, 32)
    accent.Position = UDim2.new(0, 0, 0.5, -16)
    accent.BackgroundColor3 = Theme.Emerald
    accent.BorderSizePixel = 0
    accent.Parent = card
    local ac = Instance.new("UICorner")
    ac.CornerRadius = UDim.new(1, 0)
    ac.Parent = accent

    if RealNoxenLogo then
        local ni = Instance.new("ImageLabel")
        ni.Size = UDim2.new(0, 22, 0, 22)
        ni.Position = UDim2.new(0, 14, 0.5, -12)
        ni.BackgroundTransparency = 1
        ni.Image = RealNoxenLogo
        ni.ImageColor3 = Theme.Accent
        ni.ScaleType = Enum.ScaleType.Fit
        ni.Parent = card
    end

    local textX = RealNoxenLogo and 46 or 16
    local t = Instance.new("TextLabel")
    t.Size = UDim2.new(1, -textX - 12, 0, 18)
    t.Position = UDim2.new(0, textX, 0, 11)
    t.BackgroundTransparency = 1
    t.Text = title
    t.Font = Enum.Font.GothamBold
    t.TextSize = 12.5
    t.TextColor3 = Theme.Text
    t.TextXAlignment = Enum.TextXAlignment.Left
    t.Parent = card

    local d = Instance.new("TextLabel")
    d.Size = UDim2.new(1, -textX - 12, 0, 16)
    d.Position = UDim2.new(0, textX, 0, 31)
    d.BackgroundTransparency = 1
    d.Text = msg
    d.Font = Enum.Font.GothamMedium
    d.TextSize = 11.5
    d.TextColor3 = Theme.SubText
    d.TextXAlignment = Enum.TextXAlignment.Left
    d.TextTruncate = Enum.TextTruncate.AtEnd
    d.Parent = card

    local prog = Instance.new("Frame")
    prog.Size = UDim2.new(1, 0, 0, 2)
    prog.Position = UDim2.new(0, 0, 1, -2)
    prog.BackgroundColor3 = Theme.Emerald
    prog.BorderSizePixel = 0
    prog.Parent = card

    TweenService:Create(card, TweenInfo.new(0.28, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
        Position = UDim2.new(0, 0, 0, 0),
        GroupTransparency = 0
    }):Play()
    card.Active = true
    local hovered = false
    local elapsed = 0
    local dismissed = false
    card.MouseEnter:Connect(function() hovered = true end)
    card.MouseLeave:Connect(function() hovered = false end)

    local nConn
    nConn = Track(RunService.RenderStepped:Connect(function(dt)
        if dismissed or not card or not card.Parent then
            if nConn then nConn:Disconnect() end
            return
        end
        if not hovered then
            elapsed += dt
            local rem = math.clamp(1 - (elapsed / dur), 0, 1)
            prog.Size = UDim2.new(rem, 0, 0, 2)
            if elapsed >= dur then
                dismissed = true
                if nConn then nConn:Disconnect() end
                TweenService:Create(card, TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.In), {
                    Position = UDim2.new(0, 320, 0, 0),
                    GroupTransparency = 1
                }):Play()
                task.delay(0.26, function()
                    if wrap and wrap.Parent then wrap:Destroy() end
                end)
            end
        end
    end))
end

function NoxenHub:AddTab(name, iconId)
    tabOrder += 1
    local btn = Instance.new("TextButton")
    btn.LayoutOrder = tabOrder
    btn.Size = UDim2.new(1, 0, 0, 36)
    btn.BackgroundColor3 = Theme.Surface
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.AutoButtonColor = false
    btn.ZIndex = 5
    btn.Parent = TabList
    local bc = Instance.new("UICorner")
    bc.CornerRadius = UDim.new(0, 9)
    bc.Parent = btn

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(0, 3, 0, 18)
    bar.Position = UDim2.new(0, 0, 0.5, -9)
    bar.BackgroundColor3 = Theme.Accent
    bar.BackgroundTransparency = 1
    bar.BorderSizePixel = 0
    bar.ZIndex = 6
    bar.Parent = btn
    local barC = Instance.new("UICorner")
    barC.CornerRadius = UDim.new(1, 0)
    barC.Parent = bar

    local ic = Instance.new("ImageLabel")
    ic.Size = UDim2.new(0, 16, 0, 16)
    ic.Position = UDim2.new(0, 12, 0.5, -8)
    ic.BackgroundTransparency = 1
    ic.Image = iconId or Icons.Sparkles
    ic.ImageColor3 = Theme.SubText
    ic.ZIndex = 6
    ic.Parent = btn

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -40, 1, 0)
    lbl.Position = UDim2.new(0, 36, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = name
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 12.5
    lbl.TextColor3 = Theme.SubText
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.ZIndex = 6
    lbl.Parent = btn

    local page = Instance.new("ScrollingFrame")
    page.Size = UDim2.new(1, -24, 1, -20)
    page.Position = UDim2.new(0, 12, 0, 10)
    page.BackgroundTransparency = 1
    page.BorderSizePixel = 0
    page.ScrollBarThickness = 3
    page.CanvasSize = UDim2.new(0, 0, 0, 0)
    page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    page.Visible = false
    page.ZIndex = 4
    page.Parent = ContentHolder

    local pl = Instance.new("UIListLayout")
    pl.SortOrder = Enum.SortOrder.LayoutOrder
    pl.Padding = UDim.new(0, 8)
    pl.Parent = page

    local pagePad = Instance.new("UIPadding")
    pagePad.PaddingLeft = UDim.new(0, 2)
    pagePad.PaddingRight = UDim.new(0, 4)
    pagePad.PaddingTop = UDim.new(0, 2)
    pagePad.PaddingBottom = UDim.new(0, 8)
    pagePad.Parent = page

    local itemOrder = 0
    local function nextOrder()
        itemOrder += 1
        return itemOrder
    end

    local tabObj = { Button = btn, Bar = bar, Icon = ic, Label = lbl, Page = page }

    local function Select()
        for _, t in ipairs(tabs) do
            t.Page.Visible = false
            TweenService:Create(t.Button, TweenInfo.new(0.16), { BackgroundTransparency = 1 }):Play()
            TweenService:Create(t.Bar, TweenInfo.new(0.16), { BackgroundTransparency = 1 }):Play()
            TweenService:Create(t.Icon, TweenInfo.new(0.16), { ImageColor3 = Theme.SubText }):Play()
            TweenService:Create(t.Label, TweenInfo.new(0.16), { TextColor3 = Theme.SubText }):Play()
        end
        page.Visible = true
        activeTab = tabObj
        TweenService:Create(btn, TweenInfo.new(0.16), { BackgroundTransparency = 0 }):Play()
        TweenService:Create(bar, TweenInfo.new(0.16), { BackgroundTransparency = 0 }):Play()
        TweenService:Create(ic, TweenInfo.new(0.16), { ImageColor3 = Theme.Accent }):Play()
        TweenService:Create(lbl, TweenInfo.new(0.16), { TextColor3 = Theme.Text }):Play()
    end

    btn.MouseEnter:Connect(function()
        if activeTab ~= tabObj then
            TweenService:Create(btn, TweenInfo.new(0.14), { BackgroundTransparency = 0.55 }):Play()
            TweenService:Create(lbl, TweenInfo.new(0.14), { TextColor3 = Theme.Text }):Play()
            TweenService:Create(ic, TweenInfo.new(0.14), { ImageColor3 = Theme.Text }):Play()
        end
    end)
    btn.MouseLeave:Connect(function()
        if activeTab ~= tabObj then
            TweenService:Create(btn, TweenInfo.new(0.14), { BackgroundTransparency = 1 }):Play()
            TweenService:Create(lbl, TweenInfo.new(0.14), { TextColor3 = Theme.SubText }):Play()
            TweenService:Create(ic, TweenInfo.new(0.14), { ImageColor3 = Theme.SubText }):Play()
        end
    end)
    btn.MouseButton1Click:Connect(Select)
    table.insert(tabs, tabObj)
    if not activeTab then Select() end

    function tabObj:AddSection(title)
        local s = Instance.new("TextLabel")
        s.LayoutOrder = nextOrder()
        s.Size = UDim2.new(1, -6, 0, 20)
        s.BackgroundTransparency = 1
        s.Text = string.upper(title)
        s.Font = Enum.Font.GothamBold
        s.TextSize = 10.5
        s.TextColor3 = Theme.SubText
        s.TextXAlignment = Enum.TextXAlignment.Left
        s.ZIndex = 5
        s.Parent = page
    end

    function tabObj:AddLabel(text)
        local lbl = Instance.new("TextLabel")
        lbl.LayoutOrder = nextOrder()
        lbl.Size = UDim2.new(1, -6, 0, 18)
        lbl.BackgroundTransparency = 1
        lbl.Text = tostring(text or "")
        lbl.Font = Enum.Font.GothamMedium
        lbl.TextSize = 11
        lbl.TextColor3 = Theme.SubText
        lbl.TextXAlignment = Enum.TextXAlignment.Left
        lbl.TextWrapped = true
        lbl.ZIndex = 5
        lbl.Parent = page
        return {
            Set = function(t)
                local v = tostring(t or "")
                lbl.Text = v
                pcall(function() lbl:SetAttribute("NoxenOrigEn", v) end)
            end,
            SetColor = function(c)
                lbl.TextColor3 = c
            end,
            Object = lbl,
        }
    end

    function tabObj:AddToggle(label, default, callback)
        local saveKey = "toggle:" .. tostring(label)
        local state = LoadVal(saveKey, default == true) == true
        local row = Instance.new("TextButton")
        row.LayoutOrder = nextOrder()
        row.Size = UDim2.new(1, -6, 0, 44)
        row.BackgroundColor3 = Theme.Surface
        row.Text = ""
        row.AutoButtonColor = false
        row.ZIndex = 5
        row.Parent = page
        local rc = Instance.new("UICorner")
        rc.CornerRadius = UDim.new(0, 11)
        rc.Parent = row
        local rs = Instance.new("UIStroke")
        rs.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        rs.Color = Theme.Stroke
        rs.Thickness = 1
        rs.Transparency = 0.25
        rs.Parent = row
        StyleCard(row, rs)

        local txt = Instance.new("TextLabel")
        txt.Size = UDim2.new(1, -68, 1, 0)
        txt.Position = UDim2.new(0, 14, 0, 0)
        txt.BackgroundTransparency = 1
        txt.Text = label
        txt.Font = Enum.Font.GothamMedium
        txt.TextSize = 12.5
        txt.TextColor3 = Theme.Text
        txt.TextXAlignment = Enum.TextXAlignment.Left
        txt.ZIndex = 6
        txt.Parent = row

        local pill = Instance.new("Frame")
        pill.Size = UDim2.new(0, 38, 0, 20)
        pill.Position = UDim2.new(1, -50, 0.5, -10)
        pill.BackgroundColor3 = state and Theme.Emerald or Color3.fromRGB(50, 54, 70)
        pill.ZIndex = 6
        pill.Parent = row
        local pc = Instance.new("UICorner")
        pc.CornerRadius = UDim.new(1, 0)
        pc.Parent = pill

        local function IsBrightAccent()
            return Theme.Emerald.R > 0.85 and Theme.Emerald.G > 0.85 and Theme.Emerald.B > 0.85
        end

        local knob = Instance.new("Frame")
        knob.Size = UDim2.new(0, 14, 0, 14)
        knob.Position = state and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)
        knob.BackgroundColor3 = (state and IsBrightAccent()) and Color3.fromRGB(16, 18, 28) or Theme.Accent
        knob.ZIndex = 7
        knob.Parent = pill
        local kc = Instance.new("UICorner")
        kc.CornerRadius = UDim.new(1, 0)
        kc.Parent = knob

        local function SetState(newState)
            state = newState
            SaveVal(saveKey, state)
            TweenService:Create(pill, TweenInfo.new(0.16), { BackgroundColor3 = state and Theme.Emerald or Color3.fromRGB(50, 54, 70) }):Play()
            TweenService:Create(knob, TweenInfo.new(0.16), {
                Position = state and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7),
                BackgroundColor3 = (state and IsBrightAccent()) and Color3.fromRGB(16, 18, 28) or Theme.Accent
            }):Play()
            if callback then pcall(callback, state) end
        end
        if type(FTF_BRIDGE) == "table" and type(FTF_BRIDGE.espState) == "table" then
            if type(FTF_BRIDGE.espState._toggles) ~= "table" then FTF_BRIDGE.espState._toggles = {} end
            FTF_BRIDGE.espState._toggles[label] = { Set = SetState, Get = function() return state == true end }
        end
        row.MouseButton1Click:Connect(function()
            SetState(not state)
        end)
        table.insert(ThemeRefreshers, function(ti)
            if state then
                TweenService:Create(pill, ti, { BackgroundColor3 = Theme.Emerald }):Play()
                TweenService:Create(knob, ti, { BackgroundColor3 = IsBrightAccent() and Color3.fromRGB(16, 18, 28) or Theme.Accent }):Play()
            end
        end)
    end

    function tabObj:AddButton(label, callback)
        local b = Instance.new("TextButton")
        b.LayoutOrder = nextOrder()
        b.Size = UDim2.new(1, -6, 0, 42)
        b.BackgroundColor3 = Theme.Accent
        b.BackgroundTransparency = 0.04
        b.Text = ""
        b.AutoButtonColor = false
        b.ZIndex = 5
        b.Parent = page
        local bc2 = Instance.new("UICorner")
        bc2.CornerRadius = UDim.new(0, 11)
        bc2.Parent = b
        local bGrad = Instance.new("UIGradient")
        bGrad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(165, 175, 195))
        })
        bGrad.Rotation = 90
        bGrad.Parent = b
        local bt = Instance.new("TextLabel")
        bt.Size = UDim2.new(1, -24, 1, 0)
        bt.Position = UDim2.new(0, 12, 0, 0)
        bt.BackgroundTransparency = 1
        bt.Text = label
        bt.Font = Enum.Font.GothamBold
        bt.TextSize = 12.5
        bt.TextColor3 = Color3.fromRGB(10, 10, 14)
        bt.TextXAlignment = Enum.TextXAlignment.Center
        bt.ZIndex = 6
        bt.Parent = b
        table.insert(AccentButtons, { btn = b, txt = bt })
        b.MouseEnter:Connect(function()
            TweenService:Create(b, TweenInfo.new(0.14), { BackgroundTransparency = 0.14 }):Play()
        end)
        b.MouseLeave:Connect(function()
            TweenService:Create(b, TweenInfo.new(0.14), { BackgroundTransparency = 0.04 }):Play()
        end)
        b.MouseButton1Click:Connect(function()
            if callback then pcall(callback) end
        end)
    end

    function tabObj:AddSlider(label, minVal, maxVal, defaultVal, callback)
        local saveKey = "slider:" .. tostring(label)
        local val = math.clamp(tonumber(LoadVal(saveKey, defaultVal or minVal)) or minVal, minVal, maxVal)
        local box = Instance.new("Frame")
        box.LayoutOrder = nextOrder()
        box.Size = UDim2.new(1, -6, 0, 56)
        box.BackgroundColor3 = Theme.Surface
        box.ZIndex = 5
        box.Parent = page
        local bc2 = Instance.new("UICorner")
        bc2.CornerRadius = UDim.new(0, 11)
        bc2.Parent = box
        local bs = Instance.new("UIStroke")
        bs.Color = Theme.Stroke
        bs.Thickness = 1
        bs.Transparency = 0.25
        bs.Parent = box
        StyleCard(box, bs)

        local txt = Instance.new("TextLabel")
        txt.Size = UDim2.new(1, -76, 0, 18)
        txt.Position = UDim2.new(0, 14, 0, 9)
        txt.BackgroundTransparency = 1
        txt.Text = label
        txt.Font = Enum.Font.GothamMedium
        txt.TextSize = 12.5
        txt.TextColor3 = Theme.Text
        txt.TextXAlignment = Enum.TextXAlignment.Left
        txt.ZIndex = 6
        txt.Parent = box

        local valLbl = Instance.new("TextLabel")
        valLbl.Size = UDim2.new(0, 58, 0, 18)
        valLbl.Position = UDim2.new(1, -70, 0, 9)
        valLbl.BackgroundTransparency = 1
        valLbl.Text = tostring(val)
        valLbl.Font = Enum.Font.GothamBold
        valLbl.TextSize = 12
        valLbl.TextColor3 = Theme.Emerald
        valLbl.TextXAlignment = Enum.TextXAlignment.Right
        valLbl.ZIndex = 6
        valLbl.Parent = box
        table.insert(AccentTexts, valLbl)

        local barHit = Instance.new("TextButton")
        barHit.Size = UDim2.new(1, -28, 0, 20)
        barHit.Position = UDim2.new(0, 14, 0, 28)
        barHit.BackgroundTransparency = 1
        barHit.Text = ""
        barHit.AutoButtonColor = false
        barHit.ZIndex = 9
        barHit.Parent = box

        local barBg = Instance.new("Frame")
        barBg.Size = UDim2.new(1, 0, 0, 6)
        barBg.Position = UDim2.new(0, 0, 0.5, -3)
        barBg.BackgroundColor3 = Color3.fromRGB(46, 50, 66)
        barBg.ZIndex = 6
        barBg.Parent = barHit
        local barBgC = Instance.new("UICorner")
        barBgC.CornerRadius = UDim.new(1, 0)
        barBgC.Parent = barBg

        local fill = Instance.new("Frame")
        local initRel = (val - minVal) / math.max(1, (maxVal - minVal))
        fill.Size = UDim2.new(initRel, 0, 1, 0)
        fill.BackgroundColor3 = Theme.Emerald
        fill.ZIndex = 7
        fill.Parent = barBg
        table.insert(AccentFills, fill)
        local fillC = Instance.new("UICorner")
        fillC.CornerRadius = UDim.new(1, 0)
        fillC.Parent = fill

        local thumb = Instance.new("Frame")
        thumb.Size = UDim2.new(0, 14, 0, 14)
        thumb.Position = UDim2.new(initRel, -7, 0.5, -7)
        thumb.BackgroundColor3 = Theme.Accent
        thumb.BorderSizePixel = 0
        thumb.ZIndex = 8
        thumb.Parent = barBg
        local thumbC = Instance.new("UICorner")
        thumbC.CornerRadius = UDim.new(1, 0)
        thumbC.Parent = thumb
        local thumbS = Instance.new("UIStroke")
        thumbS.Color = Theme.Bg
        thumbS.Thickness = 2
        thumbS.Parent = thumb

        local dragS = false
        local function UpdateFromX(x)
            local rel = math.clamp((x - barBg.AbsolutePosition.X) / math.max(1, barBg.AbsoluteSize.X), 0, 1)
            val = math.floor(minVal + (maxVal - minVal) * rel + 0.5)
            fill.Size = UDim2.new(rel, 0, 1, 0)
            thumb.Position = UDim2.new(rel, -7, 0.5, -7)
            valLbl.Text = tostring(val)
            if callback then pcall(callback, val) end
        end

        barHit.InputBegan:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                dragS = true
                UpdateFromX(inp.Position.X)
            end
        end)
        Track(UserInputService.InputChanged:Connect(function(inp)
            if dragS and (inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch) then
                UpdateFromX(inp.Position.X)
            end
        end))
        Track(UserInputService.InputEnded:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                if dragS then SaveVal(saveKey, val) end
                dragS = false
            end
        end))
    end

    function tabObj:AddDropdown(label, options, defaultOpt, callback)
        local saveKey = "dropdown:" .. tostring(label)
        local selected = LoadVal(saveKey, defaultOpt or (options and options[1]) or "Select")
        local open = false
        local wrap = Instance.new("Frame")
        wrap.LayoutOrder = nextOrder()
        wrap.Size = UDim2.new(1, -6, 0, 44)
        wrap.BackgroundColor3 = Theme.Surface
        wrap.ClipsDescendants = true
        wrap.ZIndex = 5
        wrap.Parent = page
        local wc = Instance.new("UICorner")
        wc.CornerRadius = UDim.new(0, 11)
        wc.Parent = wrap
        local ws = Instance.new("UIStroke")
        ws.Color = Theme.Stroke
        ws.Thickness = 1
        ws.Transparency = 0.25
        ws.Parent = wrap
        StyleCard(wrap, ws)

        local hdr = Instance.new("TextButton")
        hdr.Size = UDim2.new(1, 0, 0, 44)
        hdr.BackgroundTransparency = 1
        hdr.Text = ""
        hdr.ZIndex = 6
        hdr.Parent = wrap

        local lblT = Instance.new("TextLabel")
        lblT.Size = UDim2.new(1, -130, 1, 0)
        lblT.Position = UDim2.new(0, 14, 0, 0)
        lblT.BackgroundTransparency = 1
        lblT.Text = label
        lblT.Font = Enum.Font.GothamMedium
        lblT.TextSize = 12.5
        lblT.TextColor3 = Theme.Text
        lblT.TextXAlignment = Enum.TextXAlignment.Left
        lblT.ZIndex = 6
        lblT.Parent = hdr

        local function trSel(v)
            local raw = tostring(v)
            if NoxenHub and NoxenHub.Language == "PT" and type(NoxenHub.I18n) == "table" and NoxenHub.I18n[raw] then
                return NoxenHub.I18n[raw]
            end
            return raw
        end

        local selT = Instance.new("TextLabel")
        selT.Size = UDim2.new(0, 120, 1, 0)
        selT.Position = UDim2.new(1, -150, 0, 0)
        selT.BackgroundTransparency = 1
        selT.Text = trSel(selected)
        selT:SetAttribute("NoxenOrigEn", tostring(selected))
        selT.Font = Enum.Font.GothamMedium
        selT.TextSize = 12
        selT.TextColor3 = Theme.SubText
        selT.TextXAlignment = Enum.TextXAlignment.Right
        selT.TextTruncate = Enum.TextTruncate.AtEnd
        selT.ZIndex = 7
        selT.Parent = hdr

        local chev = Instance.new("ImageLabel")
        chev.Size = UDim2.new(0, 14, 0, 14)
        chev.Position = UDim2.new(1, -24, 0.5, -7)
        chev.BackgroundTransparency = 1
        chev.Image = Icons.ChevronDown
        chev.ImageColor3 = Theme.SubText
        chev.ZIndex = 6
        chev.Parent = hdr

        local dropDiv = Instance.new("Frame")
        dropDiv.Size = UDim2.new(1, -24, 0, 1)
        dropDiv.Position = UDim2.new(0, 12, 0, 44)
        dropDiv.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        dropDiv.BackgroundTransparency = 0.9
        dropDiv.BorderSizePixel = 0
        dropDiv.ZIndex = 6
        dropDiv.Parent = wrap

        local listFrame = Instance.new("Frame")
        listFrame.Size = UDim2.new(1, -16, 0, (#options) * 36 + 8)
        listFrame.Position = UDim2.new(0, 8, 0, 48)
        listFrame.BackgroundTransparency = 1
        listFrame.ZIndex = 6
        listFrame.Parent = wrap
        local lfp = Instance.new("UIPadding")
        lfp.PaddingTop = UDim.new(0, 3)
        lfp.PaddingBottom = UDim.new(0, 5)
        lfp.PaddingLeft = UDim.new(0, 2)
        lfp.PaddingRight = UDim.new(0, 2)
        lfp.Parent = listFrame
        local ll = Instance.new("UIListLayout")
        ll.SortOrder = Enum.SortOrder.LayoutOrder
        ll.Padding = UDim.new(0, 4)
        ll.Parent = listFrame

        local optBtns = {}
        local function RefreshOpts()
            for _, item in ipairs(optBtns) do
                local isSel = (item.val == selected)
                TweenService:Create(item.btn, TweenInfo.new(0.14), {
                    BackgroundColor3 = isSel and Color3.fromRGB(28, 33, 48) or Color3.fromRGB(14, 16, 24),
                    BackgroundTransparency = isSel and 0.08 or 0.45
                }):Play()
                TweenService:Create(item.stroke, TweenInfo.new(0.14), {
                    Transparency = isSel and 0.80 or 0.92
                }):Play()
                item.txt.Font = isSel and Enum.Font.GothamBold or Enum.Font.GothamMedium
                item.txt.TextColor3 = isSel and Theme.Accent or Theme.SubText
                item.dot.Visible = isSel
                item.bar.Visible = isSel
            end
        end

        for idx, opt in ipairs(options or {}) do
            local ob = Instance.new("TextButton")
            ob.LayoutOrder = idx
            ob.Size = UDim2.new(1, 0, 0, 32)
            ob.BackgroundColor3 = (opt == selected) and Color3.fromRGB(28, 33, 48) or Color3.fromRGB(14, 16, 24)
            ob.BackgroundTransparency = (opt == selected) and 0.08 or 0.45
            ob.Text = ""
            ob.AutoButtonColor = false
            ob.ZIndex = 7
            ob.Parent = listFrame
            local oc = Instance.new("UICorner")
            oc.CornerRadius = UDim.new(0, 8)
            oc.Parent = ob
            local os = Instance.new("UIStroke")
            os.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            os.Color = Color3.fromRGB(255, 255, 255)
            os.Thickness = 1
            os.Transparency = (opt == selected) and 0.80 or 0.92
            os.Parent = ob

            local obBar = Instance.new("Frame")
            obBar.Size = UDim2.new(0, 3, 0, 14)
            obBar.Position = UDim2.new(0, 0, 0.5, -7)
            obBar.BackgroundColor3 = Theme.Emerald
            obBar.BorderSizePixel = 0
            obBar.Visible = (opt == selected)
            obBar.ZIndex = 8
            obBar.Parent = ob
            table.insert(AccentFills, obBar)
            local obBarC = Instance.new("UICorner")
            obBarC.CornerRadius = UDim.new(1, 0)
            obBarC.Parent = obBar

            local dot = Instance.new("ImageLabel")
            dot.Size = UDim2.new(0, 13, 0, 13)
            dot.Position = UDim2.new(1, -22, 0.5, -6)
            dot.BackgroundTransparency = 1
            dot.Image = "rbxassetid://10709790644"
            dot.ImageColor3 = Theme.Emerald
            dot.Visible = (opt == selected)
            dot.ZIndex = 8
            dot.Parent = ob
            table.insert(AccentImages, dot)

            local ot = Instance.new("TextLabel")
            ot.Size = UDim2.new(1, -34, 1, 0)
            ot.Position = UDim2.new(0, 12, 0, 0)
            ot.BackgroundTransparency = 1
            ot.Text = (NoxenHub and NoxenHub.Language == 'PT' and NoxenHub.I18n and NoxenHub.I18n[tostring(opt)]) or tostring(opt)
            ot:SetAttribute('NoxenOrigEn', tostring(opt))
            ot.Font = (opt == selected) and Enum.Font.GothamBold or Enum.Font.GothamMedium
            ot.TextSize = 12
            ot.TextColor3 = (opt == selected) and Theme.Accent or Theme.SubText
            ot.TextXAlignment = Enum.TextXAlignment.Left
            ot.ZIndex = 8
            ot.Parent = ob

            ob.MouseEnter:Connect(function()
                if opt ~= selected then
                    TweenService:Create(ob, TweenInfo.new(0.12), { BackgroundColor3 = Color3.fromRGB(22, 26, 38), BackgroundTransparency = 0.22 }):Play()
                    TweenService:Create(ot, TweenInfo.new(0.12), { TextColor3 = Theme.Text }):Play()
                end
            end)
            ob.MouseLeave:Connect(function()
                if opt ~= selected then
                    TweenService:Create(ob, TweenInfo.new(0.12), { BackgroundColor3 = Color3.fromRGB(14, 16, 24), BackgroundTransparency = 0.45 }):Play()
                    TweenService:Create(ot, TweenInfo.new(0.12), { TextColor3 = Theme.SubText }):Play()
                end
            end)

            table.insert(optBtns, { btn = ob, stroke = os, txt = ot, dot = dot, bar = obBar, val = opt })
            ob.MouseButton1Click:Connect(function()
                selected = opt
                SaveVal(saveKey, selected)
                selT.Text = trSel(opt)
                selT:SetAttribute("NoxenOrigEn", tostring(opt))
                RefreshOpts()
                open = false
                TweenService:Create(wrap, TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Size = UDim2.new(1, -6, 0, 44) }):Play()
                TweenService:Create(chev, TweenInfo.new(0.2), { Rotation = 0 }):Play()
                if callback then pcall(callback, opt) end
            end)
        end
        RefreshOpts()

        hdr.MouseButton1Click:Connect(function()
            open = not open
            local targetH = open and (54 + (#options) * 36 + 8) or 44
            TweenService:Create(wrap, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Size = UDim2.new(1, -6, 0, targetH) }):Play()
            TweenService:Create(chev, TweenInfo.new(0.2), { Rotation = open and 180 or 0 }):Play()
        end)
    end

    function tabObj:AddKeybind(label, defaultKey, callback)
        local saveKey = "keybind:" .. tostring(label)
        local currentKey = defaultKey or Enum.KeyCode.RightShift
        local savedKeyName = LoadVal(saveKey, nil)
        if type(savedKeyName) == "string" and Enum.KeyCode[savedKeyName] then
            currentKey = Enum.KeyCode[savedKeyName]
            if callback then pcall(callback, currentKey) end
        end
        local waiting = false
        local row = Instance.new("Frame")
        row.LayoutOrder = nextOrder()
        row.Size = UDim2.new(1, -6, 0, 44)
        row.BackgroundColor3 = Theme.Surface
        row.ZIndex = 5
        row.Parent = page
        local rc = Instance.new("UICorner")
        rc.CornerRadius = UDim.new(0, 11)
        rc.Parent = row
        local rs = Instance.new("UIStroke")
        rs.Color = Theme.Stroke
        rs.Thickness = 1
        rs.Transparency = 0.25
        rs.Parent = row
        StyleCard(row, rs)

        local txt = Instance.new("TextLabel")
        txt.Size = UDim2.new(1, -130, 1, 0)
        txt.Position = UDim2.new(0, 14, 0, 0)
        txt.BackgroundTransparency = 1
        txt.Text = label
        txt.Font = Enum.Font.GothamMedium
        txt.TextSize = 12.5
        txt.TextColor3 = Theme.Text
        txt.TextXAlignment = Enum.TextXAlignment.Left
        txt.ZIndex = 6
        txt.Parent = row

        local keyBtn = Instance.new("TextButton")
        keyBtn.Size = UDim2.new(0, 96, 0, 26)
        keyBtn.Position = UDim2.new(1, -108, 0.5, -13)
        keyBtn.BackgroundColor3 = Theme.OptionBg
        keyBtn.Text = currentKey.Name
        keyBtn.Font = Enum.Font.GothamBold
        keyBtn.TextSize = 11
        keyBtn.TextColor3 = Theme.Text
        keyBtn.AutoButtonColor = false
        keyBtn.ZIndex = 6
        keyBtn.Parent = row
        local kc = Instance.new("UICorner")
        kc.CornerRadius = UDim.new(0, 7)
        kc.Parent = keyBtn
        local ks = Instance.new("UIStroke")
        ks.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        ks.Color = Theme.Stroke
        ks.Thickness = 1
        ks.Transparency = 0.3
        ks.Parent = keyBtn

        keyBtn.MouseEnter:Connect(function()
            TweenService:Create(keyBtn, TweenInfo.new(0.14), { BackgroundColor3 = Theme.SurfaceHover }):Play()
            TweenService:Create(ks, TweenInfo.new(0.14), { Color = Theme.Accent, Transparency = 0.1 }):Play()
        end)
        keyBtn.MouseLeave:Connect(function()
            TweenService:Create(keyBtn, TweenInfo.new(0.14), { BackgroundColor3 = Theme.OptionBg }):Play()
            TweenService:Create(ks, TweenInfo.new(0.14), { Color = Theme.Stroke, Transparency = 0.3 }):Play()
        end)
        keyBtn.MouseButton1Click:Connect(function()
            if waiting then return end
            waiting = true
            ListeningKeybind = true
            keyBtn.Text = "..."
            keyBtn.TextColor3 = Theme.Emerald
            local conn
            conn = UserInputService.InputBegan:Connect(function(inp, gp)
                if inp.UserInputType == Enum.UserInputType.Keyboard and inp.KeyCode ~= Enum.KeyCode.Unknown then
                    currentKey = inp.KeyCode
                    SaveVal(saveKey, currentKey.Name)
                    keyBtn.Text = currentKey.Name
                    keyBtn.TextColor3 = Theme.Text
                    waiting = false
                    task.defer(function() ListeningKeybind = false end)
                    if conn then conn:Disconnect() end
                    if callback then pcall(callback, currentKey) end
                end
            end)
        end)
    end

    function tabObj:AddColorSwatches(label, presets, callback)
        local box = Instance.new("Frame")
        box.LayoutOrder = nextOrder()
        box.Size = UDim2.new(1, -6, 0, 52)
        box.BackgroundColor3 = Theme.Surface
        box.ZIndex = 5
        box.Parent = page
        local bc2 = Instance.new("UICorner")
        bc2.CornerRadius = UDim.new(0, 11)
        bc2.Parent = box
        local bs = Instance.new("UIStroke")
        bs.Color = Theme.Stroke
        bs.Thickness = 1
        bs.Transparency = 0.25
        bs.Parent = box
        StyleCard(box, bs)

        local txt = Instance.new("TextLabel")
        txt.Size = UDim2.new(1, -180, 1, 0)
        txt.Position = UDim2.new(0, 14, 0, 0)
        txt.BackgroundTransparency = 1
        txt.Text = label
        txt.Font = Enum.Font.GothamMedium
        txt.TextSize = 12.5
        txt.TextColor3 = Theme.Text
        txt.TextXAlignment = Enum.TextXAlignment.Left
        txt.ZIndex = 6
        txt.Parent = box

        local holder = Instance.new("Frame")
        holder.Size = UDim2.new(0, (#presets) * 28, 0, 24)
        holder.Position = UDim2.new(1, -((#presets) * 28) - 12, 0.5, -12)
        holder.BackgroundTransparency = 1
        holder.ZIndex = 6
        holder.Parent = box
        local hl = Instance.new("UIListLayout")
        hl.FillDirection = Enum.FillDirection.Horizontal
        hl.HorizontalAlignment = Enum.HorizontalAlignment.Right
        hl.VerticalAlignment = Enum.VerticalAlignment.Center
        hl.Padding = UDim.new(0, 6)
        hl.Parent = holder

        for _, p in ipairs(presets) do
            local sw = Instance.new("TextButton")
            sw.Size = UDim2.new(0, 22, 0, 22)
            sw.BackgroundColor3 = p.color
            sw.Text = ""
            sw.AutoButtonColor = false
            sw.ZIndex = 7
            sw.Parent = holder
            local sc = Instance.new("UICorner")
            sc.CornerRadius = UDim.new(1, 0)
            sc.Parent = sw
            local ss = Instance.new("UIStroke")
            ss.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            ss.Color = Theme.Bg
            ss.Thickness = 1.5
            ss.Parent = sw
            sw.MouseButton1Click:Connect(function()
                pcall(function()
                    local cx = (sw.AbsolutePosition.X + sw.AbsoluteSize.X * 0.5) - Main.AbsolutePosition.X
                    local cy = (sw.AbsolutePosition.Y + sw.AbsoluteSize.Y * 0.5) - Main.AbsolutePosition.Y
                    local ripple = Instance.new("Frame")
                    ripple.Name = "ThemeRipple"
                    ripple.AnchorPoint = Vector2.new(0.5, 0.5)
                    ripple.Position = UDim2.fromOffset(cx, cy)
                    ripple.Size = UDim2.fromOffset(12, 12)
                    ripple.BackgroundColor3 = p.color
                    ripple.BackgroundTransparency = 0.68
                    ripple.BorderSizePixel = 0
                    ripple.ZIndex = 25
                    ripple.Parent = Main
                    local rc = Instance.new("UICorner")
                    rc.CornerRadius = UDim.new(1, 0)
                    rc.Parent = ripple
                    local t = TweenService:Create(ripple, TweenInfo.new(0.58, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                        Size = UDim2.fromOffset(1500, 1500),
                        BackgroundTransparency = 1
                    })
                    t:Play()
                    t.Completed:Connect(function()
                        if ripple and ripple.Parent then ripple:Destroy() end
                    end)
                end)
                if callback then pcall(callback, p.color, p.name) end
            end)
        end
    end

    function tabObj:AddDropdownWithAction(label, options, defaultOpt, actionLabel, callback)
        local saveKey = "dropdown:" .. tostring(label)
        local selected = LoadVal(saveKey, defaultOpt or (options and options[1]) or "Select")
        local open = false
        local rowWrap = Instance.new("Frame")
        rowWrap.LayoutOrder = nextOrder()
        rowWrap.Size = UDim2.new(1, -6, 0, 44)
        rowWrap.BackgroundTransparency = 1
        rowWrap.ZIndex = 5
        rowWrap.Parent = page

        local wrap = Instance.new("Frame")
        wrap.Size = UDim2.new(1, -92, 1, 0)
        wrap.BackgroundColor3 = Theme.Surface
        wrap.ClipsDescendants = true
        wrap.ZIndex = 5
        wrap.Parent = rowWrap
        local wc = Instance.new("UICorner")
        wc.CornerRadius = UDim.new(0, 11)
        wc.Parent = wrap
        local ws = Instance.new("UIStroke")
        ws.Color = Theme.Stroke
        ws.Thickness = 1
        ws.Transparency = 0.25
        ws.Parent = wrap
        StyleCard(wrap, ws)

        local hdr = Instance.new("TextButton")
        hdr.Size = UDim2.new(1, 0, 0, 44)
        hdr.BackgroundTransparency = 1
        hdr.Text = ""
        hdr.ZIndex = 6
        hdr.Parent = wrap

        local lblT = Instance.new("TextLabel")
        lblT.Size = UDim2.new(1, -110, 1, 0)
        lblT.Position = UDim2.new(0, 14, 0, 0)
        lblT.BackgroundTransparency = 1
        lblT.Text = label
        lblT.Font = Enum.Font.GothamMedium
        lblT.TextSize = 12.5
        lblT.TextColor3 = Theme.Text
        lblT.TextXAlignment = Enum.TextXAlignment.Left
        lblT.ZIndex = 6
        lblT.Parent = hdr

        local function trSelDrop(v)
            local raw = tostring(v)
            if NoxenHub and NoxenHub.Language == "PT" and type(NoxenHub.I18n) == "table" and NoxenHub.I18n[raw] then
                return NoxenHub.I18n[raw]
            end
            return raw
        end

        local selT = Instance.new("TextLabel")
        selT.Size = UDim2.new(0, 96, 1, 0)
        selT.Position = UDim2.new(1, -124, 0, 0)
        selT.BackgroundTransparency = 1
        selT.Text = trSelDrop(selected)
        selT:SetAttribute("NoxenOrigEn", tostring(selected))
        selT.Font = Enum.Font.GothamMedium
        selT.TextSize = 12
        selT.TextColor3 = Theme.SubText
        selT.TextXAlignment = Enum.TextXAlignment.Right
        selT.TextTruncate = Enum.TextTruncate.AtEnd
        selT.ZIndex = 7
        selT.Parent = hdr

        local chev = Instance.new("ImageLabel")
        chev.Size = UDim2.new(0, 14, 0, 14)
        chev.Position = UDim2.new(1, -24, 0.5, -7)
        chev.BackgroundTransparency = 1
        chev.Image = Icons.ChevronDown
        chev.ImageColor3 = Theme.SubText
        chev.ZIndex = 6
        chev.Parent = hdr

        local dropDiv = Instance.new("Frame")
        dropDiv.Size = UDim2.new(1, -24, 0, 1)
        dropDiv.Position = UDim2.new(0, 12, 0, 44)
        dropDiv.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        dropDiv.BackgroundTransparency = 0.9
        dropDiv.BorderSizePixel = 0
        dropDiv.ZIndex = 6
        dropDiv.Parent = wrap

        local listFrame = Instance.new("Frame")
        listFrame.Size = UDim2.new(1, -16, 0, (#options) * 36 + 8)
        listFrame.Position = UDim2.new(0, 8, 0, 48)
        listFrame.BackgroundTransparency = 1
        listFrame.ZIndex = 6
        listFrame.Parent = wrap
        local lfp = Instance.new("UIPadding")
        lfp.PaddingTop = UDim.new(0, 3)
        lfp.PaddingBottom = UDim.new(0, 5)
        lfp.PaddingLeft = UDim.new(0, 2)
        lfp.PaddingRight = UDim.new(0, 2)
        lfp.Parent = listFrame
        local ll = Instance.new("UIListLayout")
        ll.SortOrder = Enum.SortOrder.LayoutOrder
        ll.Padding = UDim.new(0, 4)
        ll.Parent = listFrame

        local optBtns = {}
        local function RefreshOpts()
            for _, item in ipairs(optBtns) do
                local isSel = (item.val == selected)
                TweenService:Create(item.btn, TweenInfo.new(0.14), {
                    BackgroundColor3 = isSel and Color3.fromRGB(28, 33, 48) or Color3.fromRGB(14, 16, 24),
                    BackgroundTransparency = isSel and 0.08 or 0.45
                }):Play()
                TweenService:Create(item.stroke, TweenInfo.new(0.14), {
                    Transparency = isSel and 0.80 or 0.92
                }):Play()
                item.txt.Font = isSel and Enum.Font.GothamBold or Enum.Font.GothamMedium
                item.txt.TextColor3 = isSel and Theme.Accent or Theme.SubText
                item.dot.Visible = isSel
                item.bar.Visible = isSel
            end
        end

        for idx, opt in ipairs(options or {}) do
            local ob = Instance.new("TextButton")
            ob.LayoutOrder = idx
            ob.Size = UDim2.new(1, 0, 0, 32)
            ob.BackgroundColor3 = (opt == selected) and Color3.fromRGB(28, 33, 48) or Color3.fromRGB(14, 16, 24)
            ob.BackgroundTransparency = (opt == selected) and 0.08 or 0.45
            ob.Text = ""
            ob.AutoButtonColor = false
            ob.ZIndex = 7
            ob.Parent = listFrame
            local oc = Instance.new("UICorner")
            oc.CornerRadius = UDim.new(0, 8)
            oc.Parent = ob
            local os = Instance.new("UIStroke")
            os.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            os.Color = Color3.fromRGB(255, 255, 255)
            os.Thickness = 1
            os.Transparency = (opt == selected) and 0.80 or 0.92
            os.Parent = ob

            local obBar = Instance.new("Frame")
            obBar.Size = UDim2.new(0, 3, 0, 14)
            obBar.Position = UDim2.new(0, 0, 0.5, -7)
            obBar.BackgroundColor3 = Theme.Emerald
            obBar.BorderSizePixel = 0
            obBar.Visible = (opt == selected)
            obBar.ZIndex = 8
            obBar.Parent = ob
            table.insert(AccentFills, obBar)
            local obBarC = Instance.new("UICorner")
            obBarC.CornerRadius = UDim.new(1, 0)
            obBarC.Parent = obBar

            local dot = Instance.new("ImageLabel")
            dot.Size = UDim2.new(0, 13, 0, 13)
            dot.Position = UDim2.new(1, -22, 0.5, -6)
            dot.BackgroundTransparency = 1
            dot.Image = "rbxassetid://10709790644"
            dot.ImageColor3 = Theme.Emerald
            dot.Visible = (opt == selected)
            dot.ZIndex = 8
            dot.Parent = ob
            table.insert(AccentImages, dot)

            local ot = Instance.new("TextLabel")
            ot.Size = UDim2.new(1, -34, 1, 0)
            ot.Position = UDim2.new(0, 12, 0, 0)
            ot.BackgroundTransparency = 1
            ot.Text = (NoxenHub and NoxenHub.Language == 'PT' and NoxenHub.I18n and NoxenHub.I18n[tostring(opt)]) or tostring(opt)
            ot:SetAttribute('NoxenOrigEn', tostring(opt))
            ot.Font = (opt == selected) and Enum.Font.GothamBold or Enum.Font.GothamMedium
            ot.TextSize = 12
            ot.TextColor3 = (opt == selected) and Theme.Accent or Theme.SubText
            ot.TextXAlignment = Enum.TextXAlignment.Left
            ot.ZIndex = 8
            ot.Parent = ob

            ob.MouseEnter:Connect(function()
                if opt ~= selected then
                    TweenService:Create(ob, TweenInfo.new(0.12), { BackgroundColor3 = Color3.fromRGB(22, 26, 38), BackgroundTransparency = 0.22 }):Play()
                    TweenService:Create(ot, TweenInfo.new(0.12), { TextColor3 = Theme.Text }):Play()
                end
            end)
            ob.MouseLeave:Connect(function()
                if opt ~= selected then
                    TweenService:Create(ob, TweenInfo.new(0.12), { BackgroundColor3 = Color3.fromRGB(14, 16, 24), BackgroundTransparency = 0.45 }):Play()
                    TweenService:Create(ot, TweenInfo.new(0.12), { TextColor3 = Theme.SubText }):Play()
                end
            end)

            table.insert(optBtns, { btn = ob, stroke = os, txt = ot, dot = dot, bar = obBar, val = opt })
            ob.MouseButton1Click:Connect(function()
                selected = opt
                SaveVal(saveKey, selected)
                selT.Text = trSelDrop(opt)
                selT:SetAttribute("NoxenOrigEn", tostring(opt))
                RefreshOpts()
                open = false
                TweenService:Create(rowWrap, TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Size = UDim2.new(1, -6, 0, 44) }):Play()
                TweenService:Create(chev, TweenInfo.new(0.2), { Rotation = 0 }):Play()
            end)
        end
        RefreshOpts()

        hdr.MouseButton1Click:Connect(function()
            open = not open
            local targetH = open and (54 + (#options) * 36 + 8) or 44
            TweenService:Create(rowWrap, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Size = UDim2.new(1, -6, 0, targetH) }):Play()
            TweenService:Create(chev, TweenInfo.new(0.2), { Rotation = open and 180 or 0 }):Play()
        end)

        local actBtn = Instance.new("TextButton")
        actBtn.Size = UDim2.new(0, 84, 0, 44)
        actBtn.Position = UDim2.new(1, -84, 0, 0)
        actBtn.BackgroundColor3 = Theme.Accent
        actBtn.BackgroundTransparency = 0.04
        actBtn.Text = ""
        actBtn.AutoButtonColor = false
        actBtn.ZIndex = 5
        actBtn.Parent = rowWrap
        local ac2 = Instance.new("UICorner")
        ac2.CornerRadius = UDim.new(0, 11)
        ac2.Parent = actBtn
        local aGrad = Instance.new("UIGradient")
        aGrad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(165, 175, 195))
        })
        aGrad.Rotation = 90
        aGrad.Parent = actBtn
        local at = Instance.new("TextLabel")
        at.Size = UDim2.new(1, 0, 1, 0)
        at.BackgroundTransparency = 1
        at.Text = actionLabel or "Join"
        at.Font = Enum.Font.GothamBold
        at.TextSize = 12.5
        at.TextColor3 = Color3.fromRGB(10, 10, 14)
        at.ZIndex = 6
        at.Parent = actBtn
        table.insert(AccentButtons, { btn = actBtn, txt = at })
        actBtn.MouseEnter:Connect(function()
            TweenService:Create(actBtn, TweenInfo.new(0.14), { BackgroundTransparency = 0.14 }):Play()
        end)
        actBtn.MouseLeave:Connect(function()
            TweenService:Create(actBtn, TweenInfo.new(0.14), { BackgroundTransparency = 0.04 }):Play()
        end)
        actBtn.MouseButton1Click:Connect(function()
            if callback then pcall(callback, selected) end
        end)
    end

    function tabObj:AddInputWithAction(placeholder, actionLabel, callback)
        local rowWrap = Instance.new("Frame")
        rowWrap.LayoutOrder = nextOrder()
        rowWrap.Size = UDim2.new(1, -6, 0, 42)
        rowWrap.BackgroundTransparency = 1
        rowWrap.ZIndex = 5
        rowWrap.Parent = page

        local inBox = Instance.new("Frame")
        inBox.Size = UDim2.new(1, -92, 1, 0)
        inBox.BackgroundColor3 = Theme.Surface
        inBox.ZIndex = 5
        inBox.Parent = rowWrap
        local ic = Instance.new("UICorner")
        ic.CornerRadius = UDim.new(0, 11)
        ic.Parent = inBox
        local is = Instance.new("UIStroke")
        is.Color = Theme.Stroke
        is.Thickness = 1
        is.Transparency = 0.25
        is.Parent = inBox
        StyleCard(inBox, is)

        local tb = Instance.new("TextBox")
        tb.Size = UDim2.new(1, -24, 1, 0)
        tb.Position = UDim2.new(0, 12, 0, 0)
        tb.BackgroundTransparency = 1
        tb.Text = ""
        tb.PlaceholderText = placeholder or "Enter value..."
        tb.PlaceholderColor3 = Theme.SubText
        tb.Font = Enum.Font.GothamMedium
        tb.TextSize = 12
        tb.TextColor3 = Theme.Text
        tb.TextXAlignment = Enum.TextXAlignment.Left
        tb.ClearTextOnFocus = false
        tb.ZIndex = 6
        tb.Parent = inBox
        tb.Focused:Connect(function()
            TweenService:Create(is, TweenInfo.new(0.16), { Color = Theme.Accent, Transparency = 0.45 }):Play()
        end)
        tb.FocusLost:Connect(function()
            TweenService:Create(is, TweenInfo.new(0.16), { Color = Color3.fromRGB(255, 255, 255), Transparency = 0.84 }):Play()
        end)

        local actBtn = Instance.new("TextButton")
        actBtn.Size = UDim2.new(0, 84, 1, 0)
        actBtn.Position = UDim2.new(1, -84, 0, 0)
        actBtn.BackgroundColor3 = Theme.Accent
        actBtn.BackgroundTransparency = 0.04
        actBtn.Text = ""
        actBtn.AutoButtonColor = false
        actBtn.ZIndex = 5
        actBtn.Parent = rowWrap
        local ac2 = Instance.new("UICorner")
        ac2.CornerRadius = UDim.new(0, 11)
        ac2.Parent = actBtn
        local aGrad = Instance.new("UIGradient")
        aGrad.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(165, 175, 195))
        })
        aGrad.Rotation = 90
        aGrad.Parent = actBtn
        local at = Instance.new("TextLabel")
        at.Size = UDim2.new(1, 0, 1, 0)
        at.BackgroundTransparency = 1
        at.Text = actionLabel or "Join"
        at.Font = Enum.Font.GothamBold
        at.TextSize = 12.5
        at.TextColor3 = Color3.fromRGB(10, 10, 14)
        at.ZIndex = 6
        at.Parent = actBtn
        table.insert(AccentButtons, { btn = actBtn, txt = at })
        actBtn.MouseEnter:Connect(function()
            TweenService:Create(actBtn, TweenInfo.new(0.14), { BackgroundTransparency = 0.14 }):Play()
        end)
        actBtn.MouseLeave:Connect(function()
            TweenService:Create(actBtn, TweenInfo.new(0.14), { BackgroundTransparency = 0.04 }):Play()
        end)
        actBtn.MouseButton1Click:Connect(function()
            if callback then pcall(callback, tb.Text) end
        end)
    end

    function tabObj:AddCheckbox(label, default, callback)
        local saveKey = "checkbox:" .. tostring(label)
        local state = LoadVal(saveKey, default == true) == true
        local row = Instance.new("TextButton")
        row.LayoutOrder = nextOrder()
        row.Size = UDim2.new(1, -6, 0, 44)
        row.BackgroundColor3 = Theme.Surface
        row.Text = ""
        row.AutoButtonColor = false
        row.ZIndex = 5
        row.Parent = page
        local rc = Instance.new("UICorner")
        rc.CornerRadius = UDim.new(0, 11)
        rc.Parent = row
        local rs = Instance.new("UIStroke")
        rs.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        rs.Color = Theme.Stroke
        rs.Thickness = 1
        rs.Transparency = 0.25
        rs.Parent = row
        StyleCard(row, rs)

        local txt = Instance.new("TextLabel")
        txt.Size = UDim2.new(1, -56, 1, 0)
        txt.Position = UDim2.new(0, 14, 0, 0)
        txt.BackgroundTransparency = 1
        txt.Text = label
        txt.Font = Enum.Font.GothamMedium
        txt.TextSize = 12.5
        txt.TextColor3 = Theme.Text
        txt.TextXAlignment = Enum.TextXAlignment.Left
        txt.ZIndex = 6
        txt.Parent = row

        local chk = Instance.new("Frame")
        chk.Size = UDim2.new(0, 20, 0, 20)
        chk.Position = UDim2.new(1, -34, 0.5, -10)
        chk.BackgroundColor3 = state and Theme.Emerald or Color3.fromRGB(22, 26, 38)
        chk.BorderSizePixel = 0
        chk.ZIndex = 6
        chk.Parent = row
        local chkC = Instance.new("UICorner")
        chkC.CornerRadius = UDim.new(0, 6)
        chkC.Parent = chk
        local chkS = Instance.new("UIStroke")
        chkS.Color = Color3.fromRGB(255, 255, 255)
        chkS.Thickness = 1
        chkS.Transparency = state and 0.85 or 0.78
        chkS.Parent = chk

        row.MouseButton1Click:Connect(function()
            state = not state
            SaveVal(saveKey, state)
            TweenService:Create(chk, TweenInfo.new(0.16), {
                BackgroundColor3 = state and Theme.Emerald or Color3.fromRGB(22, 26, 38)
            }):Play()
            TweenService:Create(chkS, TweenInfo.new(0.16), {
                Transparency = state and 0.85 or 0.78
            }):Play()
            if callback then pcall(callback, state) end
        end)
        table.insert(ThemeRefreshers, function(ti)
            if state then
                TweenService:Create(chk, ti, { BackgroundColor3 = Theme.Emerald }):Play()
            end
        end)
    end

    function tabObj:AddMultiDropdown(label, options, defaultSelected, callback)
        local saveKey = "multi:" .. tostring(label)
        local savedList = LoadVal(saveKey, defaultSelected)
        local selectedMap = {}
        if type(savedList) == "table" then
            for _, v in ipairs(savedList) do selectedMap[v] = true end
        end
        local open = false

        local function GetSelectedList()
            local list = {}
            for _, opt in ipairs(options or {}) do
                if selectedMap[opt] then table.insert(list, opt) end
            end
            return list
        end

        local function FormatSelected()
            local list = GetSelectedList()
            if #list == 0 then return "None" end
            return table.concat(list, ", ")
        end

        local wrap = Instance.new("Frame")
        wrap.LayoutOrder = nextOrder()
        wrap.Size = UDim2.new(1, -6, 0, 44)
        wrap.BackgroundColor3 = Theme.Surface
        wrap.ClipsDescendants = true
        wrap.ZIndex = 5
        wrap.Parent = page
        local wc = Instance.new("UICorner")
        wc.CornerRadius = UDim.new(0, 11)
        wc.Parent = wrap
        local ws = Instance.new("UIStroke")
        ws.Color = Theme.Stroke
        ws.Thickness = 1
        ws.Transparency = 0.25
        ws.Parent = wrap
        StyleCard(wrap, ws)

        local hdr = Instance.new("TextButton")
        hdr.Size = UDim2.new(1, 0, 0, 44)
        hdr.BackgroundTransparency = 1
        hdr.Text = ""
        hdr.ZIndex = 6
        hdr.Parent = wrap

        local lblT = Instance.new("TextLabel")
        lblT.Size = UDim2.new(1, -155, 1, 0)
        lblT.Position = UDim2.new(0, 14, 0, 0)
        lblT.BackgroundTransparency = 1
        lblT.Text = label
        lblT.Font = Enum.Font.GothamMedium
        lblT.TextSize = 12.5
        lblT.TextColor3 = Theme.Text
        lblT.TextXAlignment = Enum.TextXAlignment.Left
        lblT.ZIndex = 6
        lblT.Parent = hdr

        local selT = Instance.new("TextLabel")
        selT.Size = UDim2.new(0, 130, 1, 0)
        selT.Position = UDim2.new(1, -160, 0, 0)
        selT.BackgroundTransparency = 1
        selT.Text = FormatSelected()
        selT.Font = Enum.Font.GothamMedium
        selT.TextSize = 11.5
        selT.TextColor3 = Theme.SubText
        selT.TextXAlignment = Enum.TextXAlignment.Right
        selT.TextTruncate = Enum.TextTruncate.AtEnd
        selT.ZIndex = 7
        selT.Parent = hdr

        local chev = Instance.new("ImageLabel")
        chev.Size = UDim2.new(0, 14, 0, 14)
        chev.Position = UDim2.new(1, -24, 0.5, -7)
        chev.BackgroundTransparency = 1
        chev.Image = Icons.ChevronDown
        chev.ImageColor3 = Theme.SubText
        chev.ZIndex = 6
        chev.Parent = hdr

        local dropDiv = Instance.new("Frame")
        dropDiv.Size = UDim2.new(1, -24, 0, 1)
        dropDiv.Position = UDim2.new(0, 12, 0, 44)
        dropDiv.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        dropDiv.BackgroundTransparency = 0.9
        dropDiv.BorderSizePixel = 0
        dropDiv.ZIndex = 6
        dropDiv.Parent = wrap

        local listFrame = Instance.new("Frame")
        listFrame.Size = UDim2.new(1, -16, 0, (#options) * 36 + 8)
        listFrame.Position = UDim2.new(0, 8, 0, 48)
        listFrame.BackgroundTransparency = 1
        listFrame.ZIndex = 6
        listFrame.Parent = wrap
        local lfp = Instance.new("UIPadding")
        lfp.PaddingTop = UDim.new(0, 3)
        lfp.PaddingBottom = UDim.new(0, 5)
        lfp.PaddingLeft = UDim.new(0, 2)
        lfp.PaddingRight = UDim.new(0, 2)
        lfp.Parent = listFrame
        local ll = Instance.new("UIListLayout")
        ll.SortOrder = Enum.SortOrder.LayoutOrder
        ll.Padding = UDim.new(0, 4)
        ll.Parent = listFrame

        local optBtns = {}
        local function RefreshOpts()
            for _, item in ipairs(optBtns) do
                local isSel = (selectedMap[item.val] == true)
                TweenService:Create(item.btn, TweenInfo.new(0.14), {
                    BackgroundColor3 = isSel and Color3.fromRGB(28, 33, 48) or Color3.fromRGB(14, 16, 24),
                    BackgroundTransparency = isSel and 0.08 or 0.45
                }):Play()
                TweenService:Create(item.stroke, TweenInfo.new(0.14), {
                    Transparency = isSel and 0.80 or 0.92
                }):Play()
                item.txt.Font = isSel and Enum.Font.GothamBold or Enum.Font.GothamMedium
                item.txt.TextColor3 = isSel and Theme.Accent or Theme.SubText
                item.dot.Visible = isSel
                item.bar.Visible = isSel
            end
            selT.Text = FormatSelected()
        end

        for idx, opt in ipairs(options or {}) do
            local isInit = (selectedMap[opt] == true)
            local ob = Instance.new("TextButton")
            ob.LayoutOrder = idx
            ob.Size = UDim2.new(1, 0, 0, 32)
            ob.BackgroundColor3 = isInit and Color3.fromRGB(28, 33, 48) or Color3.fromRGB(14, 16, 24)
            ob.BackgroundTransparency = isInit and 0.08 or 0.45
            ob.Text = ""
            ob.AutoButtonColor = false
            ob.ZIndex = 7
            ob.Parent = listFrame
            local oc = Instance.new("UICorner")
            oc.CornerRadius = UDim.new(0, 8)
            oc.Parent = ob
            local os = Instance.new("UIStroke")
            os.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
            os.Color = Color3.fromRGB(255, 255, 255)
            os.Thickness = 1
            os.Transparency = isInit and 0.80 or 0.92
            os.Parent = ob

            local obBar = Instance.new("Frame")
            obBar.Size = UDim2.new(0, 3, 0, 14)
            obBar.Position = UDim2.new(0, 0, 0.5, -7)
            obBar.BackgroundColor3 = Theme.Emerald
            obBar.BorderSizePixel = 0
            obBar.Visible = isInit
            obBar.ZIndex = 8
            obBar.Parent = ob
            table.insert(AccentFills, obBar)
            local obBarC = Instance.new("UICorner")
            obBarC.CornerRadius = UDim.new(1, 0)
            obBarC.Parent = obBar

            local dot = Instance.new("ImageLabel")
            dot.Size = UDim2.new(0, 13, 0, 13)
            dot.Position = UDim2.new(1, -22, 0.5, -6)
            dot.BackgroundTransparency = 1
            dot.Image = "rbxassetid://10709790644"
            dot.ImageColor3 = Theme.Emerald
            dot.Visible = isInit
            dot.ZIndex = 8
            dot.Parent = ob
            table.insert(AccentImages, dot)

            local ot = Instance.new("TextLabel")
            ot.Size = UDim2.new(1, -34, 1, 0)
            ot.Position = UDim2.new(0, 12, 0, 0)
            ot.BackgroundTransparency = 1
            ot.Text = tostring(opt)
            ot.Font = isInit and Enum.Font.GothamBold or Enum.Font.GothamMedium
            ot.TextSize = 12
            ot.TextColor3 = isInit and Theme.Accent or Theme.SubText
            ot.TextXAlignment = Enum.TextXAlignment.Left
            ot.ZIndex = 8
            ot.Parent = ob

            ob.MouseEnter:Connect(function()
                if not selectedMap[opt] then
                    TweenService:Create(ob, TweenInfo.new(0.12), { BackgroundColor3 = Color3.fromRGB(22, 26, 38), BackgroundTransparency = 0.22 }):Play()
                    TweenService:Create(ot, TweenInfo.new(0.12), { TextColor3 = Theme.Text }):Play()
                end
            end)
            ob.MouseLeave:Connect(function()
                if not selectedMap[opt] then
                    TweenService:Create(ob, TweenInfo.new(0.12), { BackgroundColor3 = Color3.fromRGB(14, 16, 24), BackgroundTransparency = 0.45 }):Play()
                    TweenService:Create(ot, TweenInfo.new(0.12), { TextColor3 = Theme.SubText }):Play()
                end
            end)

            table.insert(optBtns, { btn = ob, stroke = os, txt = ot, dot = dot, bar = obBar, val = opt })
            ob.MouseButton1Click:Connect(function()
                selectedMap[opt] = not selectedMap[opt]
                RefreshOpts()
                local list = GetSelectedList()
                SaveVal(saveKey, list)
                if callback then pcall(callback, list, selectedMap) end
            end)
        end
        RefreshOpts()

        hdr.MouseButton1Click:Connect(function()
            open = not open
            local targetH = open and (54 + (#options) * 36 + 8) or 44
            TweenService:Create(wrap, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), { Size = UDim2.new(1, -6, 0, targetH) }):Play()
            TweenService:Create(chev, TweenInfo.new(0.2), { Rotation = open and 180 or 0 }):Play()
        end)
    end

    function tabObj:AddColorPicker(label, defaultColor, callback)
        local saveColorKey = "color:" .. tostring(label)
        local col = defaultColor or Color3.fromRGB(52, 211, 153)
        local savedCol = LoadVal(saveColorKey, nil)
        if type(savedCol) == "table" and savedCol.r and savedCol.g and savedCol.b then
            col = Color3.new(savedCol.r, savedCol.g, savedCol.b)
        end
        local h, s, v = col:ToHSV()
        local open = false

        local function ToHex(c)
            return string.format("#%02X%02X%02X", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
        end

        local wrap = Instance.new("Frame")
        wrap.LayoutOrder = nextOrder()
        wrap.Size = UDim2.new(1, -6, 0, 44)
        wrap.BackgroundColor3 = Theme.Surface
        wrap.ClipsDescendants = true
        wrap.ZIndex = 5
        wrap.Parent = page
        local wc = Instance.new("UICorner")
        wc.CornerRadius = UDim.new(0, 11)
        wc.Parent = wrap
        local ws = Instance.new("UIStroke")
        ws.Color = Theme.Stroke
        ws.Thickness = 1
        ws.Transparency = 0.25
        ws.Parent = wrap
        StyleCard(wrap, ws)

        local hdr = Instance.new("TextButton")
        hdr.Size = UDim2.new(1, 0, 0, 44)
        hdr.BackgroundTransparency = 1
        hdr.Text = ""
        hdr.ZIndex = 6
        hdr.Parent = wrap

        local lblT = Instance.new("TextLabel")
        lblT.Size = UDim2.new(1, -130, 1, 0)
        lblT.Position = UDim2.new(0, 14, 0, 0)
        lblT.BackgroundTransparency = 1
        lblT.Text = label
        lblT.Font = Enum.Font.GothamMedium
        lblT.TextSize = 12.5
        lblT.TextColor3 = Theme.Text
        lblT.TextXAlignment = Enum.TextXAlignment.Left
        lblT.ZIndex = 6
        lblT.Parent = hdr

        local hexLbl = Instance.new("TextLabel")
        hexLbl.Size = UDim2.new(0, 64, 1, 0)
        hexLbl.Position = UDim2.new(1, -110, 0, 0)
        hexLbl.BackgroundTransparency = 1
        hexLbl.Text = ToHex(col)
        hexLbl.Font = Enum.Font.Code
        hexLbl.TextSize = 11.5
        hexLbl.TextColor3 = Theme.SubText
        hexLbl.TextXAlignment = Enum.TextXAlignment.Right
        hexLbl.ZIndex = 6
        hexLbl.Parent = hdr

        local preview = Instance.new("Frame")
        preview.Size = UDim2.new(0, 28, 0, 18)
        preview.Position = UDim2.new(1, -40, 0.5, -9)
        preview.BackgroundColor3 = col
        preview.BorderSizePixel = 0
        preview.ZIndex = 6
        preview.Parent = hdr
        local prevC = Instance.new("UICorner")
        prevC.CornerRadius = UDim.new(0, 5)
        prevC.Parent = preview
        local prevS = Instance.new("UIStroke")
        prevS.Color = Color3.fromRGB(255, 255, 255)
        prevS.Thickness = 1
        prevS.Transparency = 0.78
        prevS.Parent = preview

        local cpDiv = Instance.new("Frame")
        cpDiv.Size = UDim2.new(1, -24, 0, 1)
        cpDiv.Position = UDim2.new(0, 12, 0, 44)
        cpDiv.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        cpDiv.BackgroundTransparency = 0.9
        cpDiv.BorderSizePixel = 0
        cpDiv.ZIndex = 6
        cpDiv.Parent = wrap

        local svBox = Instance.new("TextButton")
        svBox.Size = UDim2.new(1, -56, 0, 124)
        svBox.Position = UDim2.new(0, 12, 0, 54)
        svBox.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
        svBox.Text = ""
        svBox.AutoButtonColor = false
        svBox.ClipsDescendants = true
        svBox.ZIndex = 7
        svBox.Parent = wrap
        local svC = Instance.new("UICorner")
        svC.CornerRadius = UDim.new(0, 8)
        svC.Parent = svBox

        local whiteOverlay = Instance.new("Frame")
        whiteOverlay.Size = UDim2.new(1, 0, 1, 0)
        whiteOverlay.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        whiteOverlay.BorderSizePixel = 0
        whiteOverlay.ZIndex = 8
        whiteOverlay.Parent = svBox
        local wg = Instance.new("UIGradient")
        wg.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0),
            NumberSequenceKeypoint.new(1, 1)
        })
        wg.Rotation = 0
        wg.Parent = whiteOverlay

        local blackOverlay = Instance.new("Frame")
        blackOverlay.Size = UDim2.new(1, 0, 1, 0)
        blackOverlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
        blackOverlay.BorderSizePixel = 0
        blackOverlay.ZIndex = 9
        blackOverlay.Parent = svBox
        local bg = Instance.new("UIGradient")
        bg.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(1, 0)
        })
        bg.Rotation = 90
        bg.Parent = blackOverlay

        local svKnob = Instance.new("Frame")
        svKnob.Size = UDim2.new(0, 12, 0, 12)
        svKnob.AnchorPoint = Vector2.new(0.5, 0.5)
        svKnob.Position = UDim2.new(s, 0, 1 - v, 0)
        svKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        svKnob.BorderSizePixel = 0
        svKnob.ZIndex = 10
        svKnob.Parent = svBox
        local svKC = Instance.new("UICorner")
        svKC.CornerRadius = UDim.new(1, 0)
        svKC.Parent = svKnob
        local svKS = Instance.new("UIStroke")
        svKS.Color = Color3.fromRGB(0, 0, 0)
        svKS.Thickness = 1.5
        svKS.Parent = svKnob

        local hueBar = Instance.new("TextButton")
        hueBar.Size = UDim2.new(0, 22, 0, 124)
        hueBar.Position = UDim2.new(1, -34, 0, 54)
        hueBar.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        hueBar.Text = ""
        hueBar.AutoButtonColor = false
        hueBar.ZIndex = 7
        hueBar.Parent = wrap
        local hueC = Instance.new("UICorner")
        hueC.CornerRadius = UDim.new(0, 7)
        hueC.Parent = hueBar
        local hueG = Instance.new("UIGradient")
        hueG.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 0)),
            ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
            ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
            ColorSequenceKeypoint.new(0.50, Color3.fromRGB(0, 255, 255)),
            ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
            ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
            ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 0, 0))
        })
        hueG.Rotation = 90
        hueG.Parent = hueBar

        local hueKnob = Instance.new("Frame")
        hueKnob.Size = UDim2.new(1, 4, 0, 5)
        hueKnob.AnchorPoint = Vector2.new(0.5, 0.5)
        hueKnob.Position = UDim2.new(0.5, 0, h, 0)
        hueKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        hueKnob.BorderSizePixel = 0
        hueKnob.ZIndex = 9
        hueKnob.Parent = hueBar
        local hueKC = Instance.new("UICorner")
        hueKC.CornerRadius = UDim.new(1, 0)
        hueKC.Parent = hueKnob
        local hueKS = Instance.new("UIStroke")
        hueKS.Color = Color3.fromRGB(0, 0, 0)
        hueKS.Thickness = 1.2
        hueKS.Parent = hueKnob

        local function ApplyColor()
            col = Color3.fromHSV(h, s, v)
            svBox.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
            preview.BackgroundColor3 = col
            hexLbl.Text = ToHex(col)
            svKnob.Position = UDim2.new(s, 0, 1 - v, 0)
            hueKnob.Position = UDim2.new(0.5, 0, h, 0)
            if callback then pcall(callback, col) end
        end

        local dragSV, dragHue = false, false
        local function UpdateSV(pos)
            s = math.clamp((pos.X - svBox.AbsolutePosition.X) / math.max(1, svBox.AbsoluteSize.X), 0, 1)
            v = 1 - math.clamp((pos.Y - svBox.AbsolutePosition.Y) / math.max(1, svBox.AbsoluteSize.Y), 0, 1)
            ApplyColor()
        end
        local function UpdateHue(pos)
            h = math.clamp((pos.Y - hueBar.AbsolutePosition.Y) / math.max(1, hueBar.AbsoluteSize.Y), 0, 0.999)
            ApplyColor()
        end

        svBox.InputBegan:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                dragSV = true
                UpdateSV(inp.Position)
            end
        end)
        hueBar.InputBegan:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                dragHue = true
                UpdateHue(inp.Position)
            end
        end)
        Track(UserInputService.InputChanged:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch then
                if dragSV then UpdateSV(inp.Position)
                elseif dragHue then UpdateHue(inp.Position) end
            end
        end))
        Track(UserInputService.InputEnded:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                if dragSV or dragHue then
                    SaveVal(saveColorKey, { r = col.R, g = col.G, b = col.B })
                end
                dragSV = false
                dragHue = false
            end
        end))

        hdr.MouseButton1Click:Connect(function()
            open = not open
            TweenService:Create(wrap, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                Size = UDim2.new(1, -6, 0, open and 190 or 44)
            }):Play()
        end)
    end

    function tabObj:AddToggleWithColor(label, defaultState, defaultColor, onToggle, onColor)
        local saveToggleKey = "toggle:" .. tostring(label)
        local saveColorKey = "color:" .. tostring(label)
        local state = LoadVal(saveToggleKey, defaultState == true) == true
        local col = defaultColor or Color3.fromRGB(255, 255, 255)
        local savedCol = LoadVal(saveColorKey, nil)
        if type(savedCol) == "table" and savedCol.r and savedCol.g and savedCol.b then
            col = Color3.new(savedCol.r, savedCol.g, savedCol.b)
        end
        local h, s, v = col:ToHSV()
        local open = false

        local function IsBrightAccent()
            return Theme.Emerald.R > 0.85 and Theme.Emerald.G > 0.85 and Theme.Emerald.B > 0.85
        end

        local wrap = Instance.new("Frame")
        wrap.LayoutOrder = nextOrder()
        wrap.Size = UDim2.new(1, -6, 0, 44)
        wrap.BackgroundColor3 = Theme.Surface
        wrap.ClipsDescendants = true
        wrap.ZIndex = 5
        wrap.Parent = page
        local wc = Instance.new("UICorner")
        wc.CornerRadius = UDim.new(0, 11)
        wc.Parent = wrap
        local ws = Instance.new("UIStroke")
        ws.Color = Theme.Stroke
        ws.Thickness = 1
        ws.Transparency = 0.25
        ws.Parent = wrap
        StyleCard(wrap, ws)

        local hdr = Instance.new("TextButton")
        hdr.Size = UDim2.new(1, 0, 0, 44)
        hdr.BackgroundTransparency = 1
        hdr.Text = ""
        hdr.ZIndex = 6
        hdr.Parent = wrap

        local txt = Instance.new("TextLabel")
        txt.Size = UDim2.new(1, -110, 1, 0)
        txt.Position = UDim2.new(0, 14, 0, 0)
        txt.BackgroundTransparency = 1
        txt.Text = label
        txt.Font = Enum.Font.GothamMedium
        txt.TextSize = 12.5
        txt.TextColor3 = Theme.Text
        txt.TextXAlignment = Enum.TextXAlignment.Left
        txt.ZIndex = 6
        txt.Parent = hdr

        local swatchBtn = Instance.new("TextButton")
        swatchBtn.Size = UDim2.new(0, 24, 0, 18)
        swatchBtn.Position = UDim2.new(1, -82, 0.5, -9)
        swatchBtn.BackgroundColor3 = col
        swatchBtn.Text = ""
        swatchBtn.AutoButtonColor = false
        swatchBtn.ZIndex = 8
        swatchBtn.Parent = hdr
        local swC = Instance.new("UICorner")
        swC.CornerRadius = UDim.new(0, 5)
        swC.Parent = swatchBtn
        local swS = Instance.new("UIStroke")
        swS.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        swS.Color = Color3.fromRGB(255, 255, 255)
        swS.Thickness = 1
        swS.Transparency = 0.72
        swS.Parent = swatchBtn

        local pill = Instance.new("Frame")
        pill.Size = UDim2.new(0, 38, 0, 20)
        pill.Position = UDim2.new(1, -50, 0.5, -10)
        pill.BackgroundColor3 = state and Theme.Emerald or Color3.fromRGB(50, 54, 70)
        pill.ZIndex = 7
        pill.Parent = hdr
        local pc = Instance.new("UICorner")
        pc.CornerRadius = UDim.new(1, 0)
        pc.Parent = pill

        local knob = Instance.new("Frame")
        knob.Size = UDim2.new(0, 14, 0, 14)
        knob.Position = state and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)
        knob.BackgroundColor3 = (state and IsBrightAccent()) and Color3.fromRGB(16, 18, 28) or Theme.Accent
        knob.ZIndex = 8
        knob.Parent = pill
        local kc = Instance.new("UICorner")
        kc.CornerRadius = UDim.new(1, 0)
        kc.Parent = knob

        hdr.MouseButton1Click:Connect(function()
            state = not state
            SaveVal(saveToggleKey, state)
            TweenService:Create(pill, TweenInfo.new(0.16), { BackgroundColor3 = state and Theme.Emerald or Color3.fromRGB(50, 54, 70) }):Play()
            TweenService:Create(knob, TweenInfo.new(0.16), {
                Position = state and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7),
                BackgroundColor3 = (state and IsBrightAccent()) and Color3.fromRGB(16, 18, 28) or Theme.Accent
            }):Play()
            if onToggle then pcall(onToggle, state) end
        end)
        table.insert(ThemeRefreshers, function(ti)
            if state then
                TweenService:Create(pill, ti, { BackgroundColor3 = Theme.Emerald }):Play()
                TweenService:Create(knob, ti, { BackgroundColor3 = IsBrightAccent() and Color3.fromRGB(16, 18, 28) or Theme.Accent }):Play()
            end
        end)

        local cpDiv = Instance.new("Frame")
        cpDiv.Size = UDim2.new(1, -24, 0, 1)
        cpDiv.Position = UDim2.new(0, 12, 0, 44)
        cpDiv.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        cpDiv.BackgroundTransparency = 0.9
        cpDiv.BorderSizePixel = 0
        cpDiv.ZIndex = 6
        cpDiv.Parent = wrap

        local svBox = Instance.new("TextButton")
        svBox.Size = UDim2.new(1, -56, 0, 124)
        svBox.Position = UDim2.new(0, 12, 0, 54)
        svBox.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
        svBox.Text = ""
        svBox.AutoButtonColor = false
        svBox.ClipsDescendants = true
        svBox.ZIndex = 7
        svBox.Parent = wrap
        local svC = Instance.new("UICorner")
        svC.CornerRadius = UDim.new(0, 8)
        svC.Parent = svBox

        local whiteOverlay = Instance.new("Frame")
        whiteOverlay.Size = UDim2.new(1, 0, 1, 0)
        whiteOverlay.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        whiteOverlay.BorderSizePixel = 0
        whiteOverlay.ZIndex = 8
        whiteOverlay.Parent = svBox
        local wg = Instance.new("UIGradient")
        wg.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0),
            NumberSequenceKeypoint.new(1, 1)
        })
        wg.Rotation = 0
        wg.Parent = whiteOverlay

        local blackOverlay = Instance.new("Frame")
        blackOverlay.Size = UDim2.new(1, 0, 1, 0)
        blackOverlay.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
        blackOverlay.BorderSizePixel = 0
        blackOverlay.ZIndex = 9
        blackOverlay.Parent = svBox
        local bg = Instance.new("UIGradient")
        bg.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 1),
            NumberSequenceKeypoint.new(1, 0)
        })
        bg.Rotation = 90
        bg.Parent = blackOverlay

        local svKnob = Instance.new("Frame")
        svKnob.Size = UDim2.new(0, 12, 0, 12)
        svKnob.AnchorPoint = Vector2.new(0.5, 0.5)
        svKnob.Position = UDim2.new(s, 0, 1 - v, 0)
        svKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        svKnob.BorderSizePixel = 0
        svKnob.ZIndex = 10
        svKnob.Parent = svBox
        local svKC = Instance.new("UICorner")
        svKC.CornerRadius = UDim.new(1, 0)
        svKC.Parent = svKnob
        local svKS = Instance.new("UIStroke")
        svKS.Color = Color3.fromRGB(0, 0, 0)
        svKS.Thickness = 1.5
        svKS.Parent = svKnob

        local hueBar = Instance.new("TextButton")
        hueBar.Size = UDim2.new(0, 22, 0, 124)
        hueBar.Position = UDim2.new(1, -34, 0, 54)
        hueBar.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        hueBar.Text = ""
        hueBar.AutoButtonColor = false
        hueBar.ZIndex = 7
        hueBar.Parent = wrap
        local hueC = Instance.new("UICorner")
        hueC.CornerRadius = UDim.new(0, 7)
        hueC.Parent = hueBar
        local hueG = Instance.new("UIGradient")
        hueG.Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0.00, Color3.fromRGB(255, 0, 0)),
            ColorSequenceKeypoint.new(0.17, Color3.fromRGB(255, 255, 0)),
            ColorSequenceKeypoint.new(0.33, Color3.fromRGB(0, 255, 0)),
            ColorSequenceKeypoint.new(0.50, Color3.fromRGB(0, 255, 255)),
            ColorSequenceKeypoint.new(0.67, Color3.fromRGB(0, 0, 255)),
            ColorSequenceKeypoint.new(0.83, Color3.fromRGB(255, 0, 255)),
            ColorSequenceKeypoint.new(1.00, Color3.fromRGB(255, 0, 0))
        })
        hueG.Rotation = 90
        hueG.Parent = hueBar

        local hueKnob = Instance.new("Frame")
        hueKnob.Size = UDim2.new(1, 4, 0, 5)
        hueKnob.AnchorPoint = Vector2.new(0.5, 0.5)
        hueKnob.Position = UDim2.new(0.5, 0, h, 0)
        hueKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        hueKnob.BorderSizePixel = 0
        hueKnob.ZIndex = 9
        hueKnob.Parent = hueBar
        local hueKC = Instance.new("UICorner")
        hueKC.CornerRadius = UDim.new(1, 0)
        hueKC.Parent = hueKnob
        local hueKS = Instance.new("UIStroke")
        hueKS.Color = Color3.fromRGB(0, 0, 0)
        hueKS.Thickness = 1.2
        hueKS.Parent = hueKnob

        local function ApplyColor()
            col = Color3.fromHSV(h, s, v)
            svBox.BackgroundColor3 = Color3.fromHSV(h, 1, 1)
            swatchBtn.BackgroundColor3 = col
            svKnob.Position = UDim2.new(s, 0, 1 - v, 0)
            hueKnob.Position = UDim2.new(0.5, 0, h, 0)
            if onColor then pcall(onColor, col) end
        end

        local dragSV, dragHue = false, false
        local function UpdateSV(pos)
            s = math.clamp((pos.X - svBox.AbsolutePosition.X) / math.max(1, svBox.AbsoluteSize.X), 0, 1)
            v = 1 - math.clamp((pos.Y - svBox.AbsolutePosition.Y) / math.max(1, svBox.AbsoluteSize.Y), 0, 1)
            ApplyColor()
        end
        local function UpdateHue(pos)
            h = math.clamp((pos.Y - hueBar.AbsolutePosition.Y) / math.max(1, hueBar.AbsoluteSize.Y), 0, 0.999)
            ApplyColor()
        end

        svBox.InputBegan:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                dragSV = true
                UpdateSV(inp.Position)
            end
        end)
        hueBar.InputBegan:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                dragHue = true
                UpdateHue(inp.Position)
            end
        end)
        Track(UserInputService.InputChanged:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch then
                if dragSV then UpdateSV(inp.Position)
                elseif dragHue then UpdateHue(inp.Position) end
            end
        end))
        Track(UserInputService.InputEnded:Connect(function(inp)
            if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
                if dragSV or dragHue then
                    SaveVal(saveColorKey, { r = col.R, g = col.G, b = col.B })
                end
                dragSV = false
                dragHue = false
            end
        end))

        swatchBtn.MouseButton1Click:Connect(function()
            open = not open
            TweenService:Create(wrap, TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
                Size = UDim2.new(1, -6, 0, open and 190 or 44)
            }):Play()
        end)
    end

    function tabObj:AddToggleWithKeybind(label, defaultState, defaultKey, onToggle, onKeyChange)
        local saveToggleKey = "toggle:" .. tostring(label)
        local saveBindKey = "keybind:" .. tostring(label)
        local state = LoadVal(saveToggleKey, defaultState == true) == true
        local currentKey = defaultKey or Enum.KeyCode.Q
        local savedKeyName = LoadVal(saveBindKey, nil)
        if type(savedKeyName) == "string" and Enum.KeyCode[savedKeyName] then
            currentKey = Enum.KeyCode[savedKeyName]
        end
        local waiting = false

        local function IsBrightAccent()
            return Theme.Emerald.R > 0.85 and Theme.Emerald.G > 0.85 and Theme.Emerald.B > 0.85
        end

        local row = Instance.new("TextButton")
        row.LayoutOrder = nextOrder()
        row.Size = UDim2.new(1, -6, 0, 44)
        row.BackgroundColor3 = Theme.Surface
        row.Text = ""
        row.AutoButtonColor = false
        row.ZIndex = 5
        row.Parent = page
        local rc = Instance.new("UICorner")
        rc.CornerRadius = UDim.new(0, 11)
        rc.Parent = row
        local rs = Instance.new("UIStroke")
        rs.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        rs.Color = Theme.Stroke
        rs.Thickness = 1
        rs.Transparency = 0.25
        rs.Parent = row
        StyleCard(row, rs)

        local txt = Instance.new("TextLabel")
        txt.Size = UDim2.new(1, -130, 1, 0)
        txt.Position = UDim2.new(0, 14, 0, 0)
        txt.BackgroundTransparency = 1
        txt.Text = label
        txt.Font = Enum.Font.GothamMedium
        txt.TextSize = 12.5
        txt.TextColor3 = Theme.Text
        txt.TextXAlignment = Enum.TextXAlignment.Left
        txt.ZIndex = 6
        txt.Parent = row

        local keyBtn = Instance.new("TextButton")
        keyBtn.Size = UDim2.new(0, 56, 0, 22)
        keyBtn.Position = UDim2.new(1, -114, 0.5, -11)
        keyBtn.BackgroundColor3 = Theme.OptionBg
        keyBtn.Text = currentKey.Name
        keyBtn.Font = Enum.Font.GothamBold
        keyBtn.TextSize = 10.5
        keyBtn.TextColor3 = Theme.SubText
        keyBtn.TextTruncate = Enum.TextTruncate.AtEnd
        keyBtn.AutoButtonColor = false
        keyBtn.ZIndex = 8
        keyBtn.Parent = row
        local kbc = Instance.new("UICorner")
        kbc.CornerRadius = UDim.new(0, 6)
        kbc.Parent = keyBtn
        local kbs = Instance.new("UIStroke")
        kbs.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        kbs.Color = Color3.fromRGB(255, 255, 255)
        kbs.Thickness = 1
        kbs.Transparency = 0.86
        kbs.Parent = keyBtn

        local pill = Instance.new("Frame")
        pill.Size = UDim2.new(0, 38, 0, 20)
        pill.Position = UDim2.new(1, -50, 0.5, -10)
        pill.BackgroundColor3 = state and Theme.Emerald or Color3.fromRGB(50, 54, 70)
        pill.ZIndex = 7
        pill.Parent = row
        local pc = Instance.new("UICorner")
        pc.CornerRadius = UDim.new(1, 0)
        pc.Parent = pill

        local knob = Instance.new("Frame")
        knob.Size = UDim2.new(0, 14, 0, 14)
        knob.Position = state and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7)
        knob.BackgroundColor3 = (state and IsBrightAccent()) and Color3.fromRGB(16, 18, 28) or Theme.Accent
        knob.ZIndex = 8
        knob.Parent = pill
        local kc = Instance.new("UICorner")
        kc.CornerRadius = UDim.new(1, 0)
        kc.Parent = knob

        local function SetState(newState, silent)
            state = newState
            SaveVal(saveToggleKey, state)
            TweenService:Create(pill, TweenInfo.new(0.16), { BackgroundColor3 = state and Theme.Emerald or Color3.fromRGB(50, 54, 70) }):Play()
            TweenService:Create(knob, TweenInfo.new(0.16), {
                Position = state and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7),
                BackgroundColor3 = (state and IsBrightAccent()) and Color3.fromRGB(16, 18, 28) or Theme.Accent
            }):Play()
            if not silent and onToggle then pcall(onToggle, state) end
            if RefreshMobileQuick then pcall(RefreshMobileQuick) end
        end
        QuickKeybindToggles[#QuickKeybindToggles + 1] = {
            Label = label,
            Set = SetState,
            Get = function() return state == true end
        }
        if type(FTF_BRIDGE) == "table" and type(FTF_BRIDGE.espState) == "table" then
            if type(FTF_BRIDGE.espState._toggles) ~= "table" then FTF_BRIDGE.espState._toggles = {} end
            FTF_BRIDGE.espState._toggles[label] = { Set = SetState, Get = function() return state == true end }
        end

        row.MouseButton1Click:Connect(function()
            SetState(not state)
        end)

        keyBtn.MouseButton1Click:Connect(function()
            if waiting then return end
            waiting = true
            ListeningKeybind = true
            keyBtn.Text = "..."
            keyBtn.TextColor3 = Theme.Emerald
            local conn
            conn = UserInputService.InputBegan:Connect(function(inp)
                if inp.UserInputType == Enum.UserInputType.Keyboard and inp.KeyCode ~= Enum.KeyCode.Unknown then
                    currentKey = inp.KeyCode
                    SaveVal(saveBindKey, currentKey.Name)
                    keyBtn.Text = currentKey.Name
                    keyBtn.TextColor3 = Theme.SubText
                    waiting = false
                    task.defer(function() ListeningKeybind = false end)
                    if conn then conn:Disconnect() end
                    if onKeyChange then pcall(onKeyChange, currentKey) end
                end
            end)
        end)

        Track(UserInputService.InputBegan:Connect(function(inp)
            if UserInputService:GetFocusedTextBox() or waiting or ListeningKeybind then return end
            if inp.UserInputType == Enum.UserInputType.Keyboard and inp.KeyCode == currentKey then
                SetState(not state)
            end
        end))

        table.insert(ThemeRefreshers, function(ti)
            if state then
                TweenService:Create(pill, ti, { BackgroundColor3 = Theme.Emerald }):Play()
                TweenService:Create(knob, ti, { BackgroundColor3 = IsBrightAccent() and Color3.fromRGB(16, 18, 28) or Theme.Accent }):Play()
            end
        end)
    end

    return tabObj
end

if UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled then
    task.defer(function() SetOpen(false) end)
else
    AnimateOpen()
end


local ReplicatedStorage = game:GetService('ReplicatedStorage')

local function getMatchState()
    return ReplicatedStorage:FindFirstChild('MatchState')
end

local function getPhase()
    local ms = getMatchState()
    if not ms then return '' end
    return tostring(ms:GetAttribute('Phase') or '')
end

local function getHumanoidAndRoot()
    local char = LocalPlayer.Character
    if not char then return nil, nil, nil end
    return char:FindFirstChildOfClass('Humanoid'), char:FindFirstChild('HumanoidRootPart'), char
end

local function isAlive()
    return tostring(LocalPlayer:GetAttribute('Status') or '') == 'Alive'
end

local function isSeatedNow()
    local hum = getHumanoidAndRoot()
    if hum and hum.SeatPart then return true end
    return tostring(LocalPlayer:GetAttribute('Status') or '') == 'Seated'
end

local function phaseAllowedFor(filter)
    local phase = getPhase()
    if filter == 'Any round phase' then
        return phase == 'Scramble' or phase == 'Music' or phase == 'Lineup' or phase == 'RoundEnd' or phase == 'Loading'
    elseif filter == 'Scramble + Music' then
        return phase == 'Scramble' or phase == 'Music'
    end
    return phase == 'Scramble'
end

local function getFreeChairs()
    local chairs = {}
    local activeMap = Workspace:FindFirstChild('ActiveMap')
    local folder = activeMap and activeMap:FindFirstChild('Chairs')
    if not folder then return chairs end
    for _, model in ipairs(folder:GetChildren()) do
        if model:IsA('Model') then
            local seat = model:FindFirstChildWhichIsA('Seat', true)
            if seat and seat:IsA('Seat') and (not seat.Disabled) and seat.Occupant == nil then
                table.insert(chairs, { model = model, seat = seat })
            end
        end
    end
    return chairs
end

local function pickChair(chairs, mode, hrp)
    if #chairs == 0 then return nil end
    if mode == 'Random' then
        return chairs[math.random(1, #chairs)]
    end
    local best, bestDist = nil, nil
    for _, c in ipairs(chairs) do
        local seatPos = c.seat.Position
        local d = (hrp.Position - seatPos).Magnitude
        if not bestDist
            or (mode == 'Farthest' and d > bestDist)
            or (mode ~= 'Farthest' and d < bestDist) then
            best, bestDist = c, d
        end
    end
    return best
end

local function getNearestFreeChair(hrp)
    return pickChair(getFreeChairs(), 'Nearest', hrp)
end

local function isSeatFree(seat)
    return seat
        and seat.Parent
        and seat:IsA('Seat')
        and (not seat.Disabled)
        and seat.Occupant == nil
end

-- =========================
-- Anti AFK (real)
-- =========================
local AntiAfkState = {
    enabled = LoadVal('toggle:Anti AFK', true) == true,
}

local AntiAfkStarted = false
local function setupAntiAfk()
    if AntiAfkStarted then return end
    AntiAfkStarted = true

    pcall(function()
        local vu = game:GetService('VirtualUser')
        LocalPlayer.Idled:Connect(function()
            if not AntiAfkState.enabled then return end
            pcall(function()
                vu:CaptureController()
                vu:ClickButton2(Vector2.new(0, 0))
            end)
            pcall(function()
                local vim = game:GetService('VirtualInputManager')
                local cam = workspace.CurrentCamera
                local vp = cam and cam.ViewportSize or Vector2.new(800, 600)
                vim:SendMouseMoveEvent(vp.X / 2, vp.Y / 2, game)
            end)
        end)
    end)

    task.spawn(function()
        while ScreenGui.Parent do
            if AntiAfkState.enabled then
                pcall(function()
                    local vu = game:GetService('VirtualUser')
                    vu:CaptureController()
                    vu:ClickButton2(Vector2.new(0, 0))
                end)
                pcall(function()
                    local vim = game:GetService('VirtualInputManager')
                    local cam = workspace.CurrentCamera
                    local vp = cam and cam.ViewportSize or Vector2.new(800, 600)
                    vim:SendMouseMoveEvent(vp.X / 2 + 1, vp.Y / 2, game)
                    task.wait(0.05)
                    vim:SendMouseMoveEvent(vp.X / 2, vp.Y / 2, game)
                end)
                pcall(function()
                    local afkRemote = ReplicatedStorage:FindFirstChild('AfkRejoinRemote')
                    if afkRemote then
                        afkRemote:FireServer('Active')
                    end
                end)
            end
            task.wait(45)
        end
    end)
end

-- =========================
-- Speed Boost
-- =========================
local SpeedState = {
    enabled = LoadVal('toggle:Speed Boost', false) == true,
    value = tonumber(LoadVal('slider:Speed Value', 24)) or 24,
}

local SpeedOrigWalkSpeed = nil
local SpeedConn = nil
local SpeedCharConn = nil
local startSpeedBoost -- forward declaration (used by hookSpeedCharacter)

local function hookSpeedCharacter()
    if SpeedCharConn then
        SpeedCharConn:Disconnect()
        SpeedCharConn = nil
    end
    SpeedCharConn = Track(LocalPlayer.CharacterAdded:Connect(function()
        SpeedOrigWalkSpeed = nil
        if SpeedState.enabled then
            task.defer(function()
                startSpeedBoost()
            end)
        end
    end))
end

hookSpeedCharacter()

local function restoreSpeed()
    local hum = select(1, getHumanoidAndRoot())
    if hum then
        pcall(function()
            hum.WalkSpeed = tonumber(SpeedOrigWalkSpeed) or 16
        end)
    end
    SpeedOrigWalkSpeed = nil
end

local function stopSpeedBoost(restore)
    if SpeedConn then
        SpeedConn:Disconnect()
        SpeedConn = nil
    end
    if restore then
        restoreSpeed()
    else
        SpeedOrigWalkSpeed = nil
    end
end

startSpeedBoost = function()
    stopSpeedBoost(false)
    SpeedConn = Track(RunService.Heartbeat:Connect(function()
        if not SpeedState.enabled then return end
        local hum = select(1, getHumanoidAndRoot())
        if not hum then return end

        local target = math.clamp(tonumber(SpeedState.value) or 24, 8, 120)
        local current = tonumber(hum.WalkSpeed) or 16

        if SpeedOrigWalkSpeed == nil then
            -- capture original speed (if current already equals target, assume default 16)
            if math.abs(current - target) < 0.01 then
                SpeedOrigWalkSpeed = 16
            else
                SpeedOrigWalkSpeed = current
            end
        end

        if math.abs(current - target) > 0.01 then
            pcall(function() hum.WalkSpeed = target end)
        end
    end))
end

local function setSpeedBoostEnabled(enabled)
    SpeedState.enabled = enabled == true
    if SpeedState.enabled then
        startSpeedBoost()
    else
        stopSpeedBoost(true)
    end
end

-- =========================
-- Auto Play modes
-- =========================
local LegitState = {
    enabled = LoadVal('toggle:Legit Auto Play (Walk)', false) == true,
    phaseFilter = tostring(LoadVal('dropdown:Legit Phase Filter', 'Scramble only')),
    onlyAlive = LoadVal('toggle:Legit Only When Alive', true) == true,
    retargetMs = tonumber(LoadVal('slider:Legit Retarget (ms)', 120)) or 120,
}

local RAGE_TP_Y_OFFSET = 2

local RageState = {
    enabled = LoadVal('toggle:Rage Auto Play (Teleport)', false) == true,
    mode = tostring(LoadVal('dropdown:Rage Target Mode', 'Nearest')),
    phaseFilter = tostring(LoadVal('dropdown:Rage Phase Filter', 'Scramble only')),
    yOffset = RAGE_TP_Y_OFFSET,
    intervalMs = tonumber(LoadVal('slider:Rage TP Interval (ms)', 100)) or 100,
    onlyAlive = LoadVal('toggle:Rage Only When Alive', true) == true,
}

local ModeSwitching = false
local LegitToggleRef = nil
local RageToggleRef = nil

local LegitConn = nil
local LegitAccum = 0
local LegitTargetSeat = nil

local function stopLegit()
    if LegitConn then
        LegitConn:Disconnect()
        LegitConn = nil
    end
    LegitAccum = 0
    LegitTargetSeat = nil
end

local function startLegit()
    stopLegit()
    LegitAccum = 0
    LegitConn = Track(RunService.Heartbeat:Connect(function(dt)
        if not LegitState.enabled then return end
        LegitAccum = LegitAccum + dt
        local interval = math.max(0.05, (tonumber(LegitState.retargetMs) or 120) / 1000)
        if LegitAccum < interval then return end
        LegitAccum = 0

        local hum, hrp = getHumanoidAndRoot()
        if not hum or not hrp then return end
        if hum.Sit or hum.SeatPart or tostring(LocalPlayer:GetAttribute('Status') or '') == 'Seated' then
            LegitTargetSeat = nil
            return
        end
        if LegitState.onlyAlive and (not isAlive()) then return end
        if not phaseAllowedFor(LegitState.phaseFilter) then return end

        if not isSeatFree(LegitTargetSeat) then
            local nextChair = getNearestFreeChair(hrp)
            LegitTargetSeat = nextChair and nextChair.seat or nil
        end

        if LegitTargetSeat then
            pcall(function()
                hum:MoveTo(LegitTargetSeat.Position)
            end)
        end
    end))
end

local RageConn = nil
local RageAccum = 0
local LastTeleportInfo = 'none'

local function stopRage()
    if RageConn then
        RageConn:Disconnect()
        RageConn = nil
    end
    RageAccum = 0
end

local function teleportToChairNow(manual)
    local hum, hrp = getHumanoidAndRoot()
    if not hum or not hrp then
        LastTeleportInfo = 'no character'
        return false, LastTeleportInfo
    end
    if hum.Sit or hum.SeatPart or tostring(LocalPlayer:GetAttribute('Status') or '') == 'Seated' then
        LastTeleportInfo = 'already seated'
        return false, LastTeleportInfo
    end
    if RageState.onlyAlive and (not isAlive()) then
        LastTeleportInfo = 'not alive (' .. tostring(LocalPlayer:GetAttribute('Status') or '?') .. ')'
        return false, LastTeleportInfo
    end
    if (not manual) and (not phaseAllowedFor(RageState.phaseFilter)) then
        LastTeleportInfo = 'phase not allowed (' .. getPhase() .. ')'
        return false, LastTeleportInfo
    end

    local chairs = getFreeChairs()
    local chair = pickChair(chairs, RageState.mode, hrp)
    if not chair then
        LastTeleportInfo = 'no free chair'
        return false, LastTeleportInfo
    end

    local seat = chair.seat
    hrp.CFrame = seat.CFrame + Vector3.new(0, RAGE_TP_Y_OFFSET, 0)
    hrp.AssemblyLinearVelocity = Vector3.zero
    hrp.AssemblyAngularVelocity = Vector3.zero
    pcall(function()
        hum:ChangeState(Enum.HumanoidStateType.Running)
    end)

    LastTeleportInfo = 'teleported to ' .. chair.model.Name
    return true, LastTeleportInfo
end

local function startRage()
    stopRage()
    RageAccum = 0
    RageConn = Track(RunService.Heartbeat:Connect(function(dt)
        if not RageState.enabled then return end
        RageAccum = RageAccum + dt
        local interval = math.max(0, (tonumber(RageState.intervalMs) or 100) / 1000)
        if RageAccum < interval then return end
        RageAccum = 0

        local hum, hrp = getHumanoidAndRoot()
        if not hum or not hrp then return end
        if hum.Sit or hum.SeatPart or tostring(LocalPlayer:GetAttribute('Status') or '') == 'Seated' then return end
        if RageState.onlyAlive and (not isAlive()) then return end
        if not phaseAllowedFor(RageState.phaseFilter) then return end

        local chairs = getFreeChairs()
        if #chairs == 0 then return end
        local chair = pickChair(chairs, RageState.mode, hrp)
        if not chair then return end

        hrp.CFrame = chair.seat.CFrame + Vector3.new(0, RAGE_TP_Y_OFFSET, 0)
        hrp.AssemblyLinearVelocity = Vector3.zero
        hrp.AssemblyAngularVelocity = Vector3.zero
    end))
end

local MainTab = NoxenHub:AddTab('Auto Chair', Icons.Sword)

MainTab:AddSection('Speed Boost')
MainTab:AddToggleWithKeybind('Speed Boost', SpeedState.enabled, Enum.KeyCode.LeftShift, function(v)
    setSpeedBoostEnabled(v)
    if v then
        NoxenHub:Notify('Speed', 'Speed Boost ENABLED', 2)
    else
        NoxenHub:Notify('Speed', 'Speed Boost DISABLED', 2)
    end
end, function(newKey)
    NoxenHub:Notify('Keybind', 'Speed key: ' .. tostring(newKey.Name), 1.5)
end)

MainTab:AddSlider('Speed Value', 8, 120, SpeedState.value, function(v)
    SpeedState.value = math.clamp(tonumber(v) or 24, 8, 120)
end)

MainTab:AddSection('Legit Auto Play')
MainTab:AddToggleWithKeybind('Legit Auto Play (Walk)', LegitState.enabled, Enum.KeyCode.G, function(v)
    LegitState.enabled = v == true
    if LegitState.enabled then
        if (not ModeSwitching) and RageState.enabled and RageToggleRef and RageToggleRef.Set then
            ModeSwitching = true
            pcall(function() RageToggleRef.Set(false) end)
            ModeSwitching = false
        end
        startLegit()
        NoxenHub:Notify('Auto Chair', 'Legit Auto Play ENABLED', 2)
    else
        stopLegit()
        NoxenHub:Notify('Auto Chair', 'Legit Auto Play DISABLED', 2)
    end
end, function(newKey)
    NoxenHub:Notify('Keybind', 'Legit key: ' .. tostring(newKey.Name), 1.5)
end)

MainTab:AddDropdown('Legit Phase Filter', {'Scramble only', 'Scramble + Music', 'Any round phase'}, LegitState.phaseFilter, function(v)
    LegitState.phaseFilter = tostring(v)
end)

MainTab:AddSlider('Legit Retarget (ms)', 50, 500, LegitState.retargetMs, function(v)
    LegitState.retargetMs = tonumber(v) or 120
end)

MainTab:AddToggle('Legit Only When Alive', LegitState.onlyAlive, function(v)
    LegitState.onlyAlive = v == true
end)

MainTab:AddSection('Rage Auto Play')
MainTab:AddToggleWithKeybind('Rage Auto Play (Teleport)', RageState.enabled, Enum.KeyCode.H, function(v)
    RageState.enabled = v == true
    if RageState.enabled then
        if (not ModeSwitching) and LegitState.enabled and LegitToggleRef and LegitToggleRef.Set then
            ModeSwitching = true
            pcall(function() LegitToggleRef.Set(false) end)
            ModeSwitching = false
        end
        startRage()
        NoxenHub:Notify('Auto Chair', 'Rage Auto Play ENABLED', 2)
    else
        stopRage()
        NoxenHub:Notify('Auto Chair', 'Rage Auto Play DISABLED', 2)
    end
end, function(newKey)
    NoxenHub:Notify('Keybind', 'Rage key: ' .. tostring(newKey.Name), 1.5)
end)

MainTab:AddDropdown('Rage Target Mode', {'Nearest', 'Random', 'Farthest'}, RageState.mode, function(v)
    RageState.mode = tostring(v)
end)

MainTab:AddDropdown('Rage Phase Filter', {'Scramble only', 'Scramble + Music', 'Any round phase'}, RageState.phaseFilter, function(v)
    RageState.phaseFilter = tostring(v)
end)

MainTab:AddSlider('Rage TP Interval (ms)', 0, 1000, RageState.intervalMs, function(v)
    RageState.intervalMs = tonumber(v) or 100
end)

MainTab:AddToggle('Rage Only When Alive', RageState.onlyAlive, function(v)
    RageState.onlyAlive = v == true
end)

MainTab:AddSection('Utility')
MainTab:AddToggle('Anti AFK', AntiAfkState.enabled, function(v)
    AntiAfkState.enabled = v == true
    if AntiAfkState.enabled then
        NoxenHub:Notify('Anti AFK', 'Anti AFK ENABLED', 2)
    else
        NoxenHub:Notify('Anti AFK', 'Anti AFK DISABLED', 2)
    end
end)

MainTab:AddButton('Teleport to Chair Now', function()
    local ok, info = teleportToChairNow(true)
    if ok then
        NoxenHub:Notify('Auto Chair', 'OK: ' .. tostring(info), 2.5)
    else
        NoxenHub:Notify('Auto Chair', 'Fail: ' .. tostring(info), 3)
    end
end)

-- resolve toggle refs (for mutual exclusion)
pcall(function()
    local t = FTF_BRIDGE and FTF_BRIDGE.espState and FTF_BRIDGE.espState._toggles
    if type(t) == 'table' then
        LegitToggleRef = t['Legit Auto Play (Walk)']
        RageToggleRef = t['Rage Auto Play (Teleport)']
    end
end)

-- =========================
-- Missions auto-collect
-- =========================
local QuestsState = {
    autoClaim = LoadVal('toggle:Auto Collect Missions', true) == true,
}

local function decodeQuests()
    local raw = LocalPlayer:GetAttribute('Quests')
    if type(raw) ~= 'string' or raw == '' then return nil end
    local ok, decoded = pcall(function()
        return HttpService:JSONDecode(raw)
    end)
    if ok and type(decoded) == 'table' then
        return decoded
    end
    return nil
end

local QuestsBusy = false
local function collectMissionsOnce(notify)
    if QuestsBusy then return 0 end
    QuestsBusy = true
    local okRun, result = pcall(function()
        local quests = decodeQuests()
        if not quests then
            if notify then NoxenHub:Notify('Quests', 'No quest data found', 2) end
            return 0
        end
        local claimed = 0
        for _, kind in ipairs({'Daily', 'Weekly'}) do
            local list = quests[kind]
            if type(list) == 'table' then
                for i, q in ipairs(list) do
                    if type(q) == 'table' and q.Claimed ~= true then
                        local progress = tonumber(q.Progress) or 0
                        local target = tonumber(q.Target) or 0
                        if target > 0 and progress >= target then
                            pcall(function()
                                local remotes = ReplicatedStorage:FindFirstChild('Remotes')
                                local ev = remotes and remotes:FindFirstChild('ClaimQuest')
                                if ev then
                                    ev:FireServer(kind, i)
                                end
                            end)
                            claimed = claimed + 1
                            task.wait(0.15)
                        end
                    end
                end
            end
        end
        if notify then
            if claimed > 0 then
                NoxenHub:Notify('Quests', 'Claimed ' .. tostring(claimed) .. ' mission(s)', 2.5)
            else
                NoxenHub:Notify('Quests', 'No completed missions to claim', 2)
            end
        end
        return claimed
    end)
    QuestsBusy = false
    if okRun then return result end
    return 0
end

local QuestConn = nil
local LastQuestScan = 0
local function StartQuestWatcher()
    if QuestConn then QuestConn:Disconnect(); QuestConn = nil end
    QuestConn = Track(LocalPlayer:GetAttributeChangedSignal('Quests'):Connect(function()
        if not QuestsState.autoClaim then return end
        task.defer(function()
            if QuestsState.autoClaim then
                collectMissionsOnce(false)
            end
        end)
    end))
end

StartQuestWatcher()

task.spawn(function()
    while ScreenGui.Parent do
        if QuestsState.autoClaim and (os.clock() - LastQuestScan) >= 5 then
            LastQuestScan = os.clock()
            pcall(function() collectMissionsOnce(false) end)
        end
        task.wait(1)
    end
end)

-- =========================
-- Obby rewards
-- =========================
local ObbyState = {
    autoClaim = LoadVal('toggle:Auto Obby Rewards', false) == true,
    delay = tonumber(LoadVal('slider:Obby TP Delay (s)', 2)) or 2,
}

local ObbyChests = {
    { name = 'Obby Chest', path = 'Lobby.Obby.Chest', short = 'Obby' },
    { name = 'Spiral Obby Chest', path = 'Lobby.SpiralObby.Chest', short = 'Spiral' },
    { name = 'Tightrope Obby Chest', path = 'Lobby.TightropeObby.Chest', short = 'Tightrope' },
}

local ObbyLastAttemptAt = {}
local ObbyNextRetryAt = {} -- os.clock() based local backoff

local function formatDuration(sec)
    sec = math.max(0, math.floor(tonumber(sec) or 0))
    local h = math.floor(sec / 3600)
    local m = math.floor((sec % 3600) / 60)
    local s = sec % 60
    if h > 0 then return string.format('%dh %02dm %02ds', h, m, s) end
    if m > 0 then return string.format('%dm %02ds', m, s) end
    return string.format('%ds', s)
end

local function getChestByPath(pathStr)
    local current = Workspace
    for _, seg in ipairs(string.split(pathStr, '.')) do
        current = current and current:FindFirstChild(seg)
    end
    return current
end

local function getObbyCooldownSeconds(info)
    local now = os.time()
    local chest = getChestByPath(info.path)

    local function readNum(v)
        if type(v) == 'number' then return v end
        if type(v) == 'string' then return tonumber(v) end
        return nil
    end

    local function consider(name, val, source)
        local n = readNum(val)
        if not n then return nil end
        local low = string.lower(tostring(name or ''))
        if n > 1000000000 then
            return { remaining = n - now, source = source .. ':' .. tostring(name) }
        end
        -- likely remaining seconds
        if low:find('cool') or low:find('remain') or low:find('left') or low:find('timer') or low:find('wait') then
            if n >= 0 and n <= 172800 then
                return { remaining = n, source = source .. ':' .. tostring(name) }
            end
        end
        return nil
    end

    -- 1) Player attributes (best source when server stores cooldown)
    for attrName, attrVal in pairs(LocalPlayer:GetAttributes()) do
        local low = string.lower(tostring(attrName))
        local shortLow = string.lower(tostring(info.short or ''))
        local looksRelated = low:find('obby') or low:find('chest') or (shortLow ~= '' and low:find(shortLow, 1, true))
        if looksRelated and (low:find('cool') or low:find('next') or low:find('time') or low:find('claim') or low:find('reset') or low:find('ready') or low:find('reward')) then
            local hit = consider(attrName, attrVal, 'Player')
            if hit then return hit.remaining, hit.source end
            if type(attrVal) == 'boolean' and (low:find('claim') or low:find('reward') or low:find('ready')) then
                -- ambiguous, ignore
            end
        end
    end

    -- 2) Chest / prompt attributes
    if chest then
        for attrName, attrVal in pairs(chest:GetAttributes()) do
            local low = string.lower(tostring(attrName))
            if low:find('cool') or low:find('next') or low:find('time') or low:find('claim') or low:find('reset') or low:find('timer') then
                local hit = consider(attrName, attrVal, 'Chest')
                if hit then return hit.remaining, hit.source end
            end
        end
        local prompt = chest:FindFirstChildWhichIsA('ProximityPrompt', true)
        if prompt then
            for attrName, attrVal in pairs(prompt:GetAttributes()) do
                local low = string.lower(tostring(attrName))
                if low:find('cool') or low:find('next') or low:find('time') or low:find('claim') or low:find('reset') or low:find('timer') then
                    local hit = consider(attrName, attrVal, 'Prompt')
                    if hit then return hit.remaining, hit.source end
                end
            end
            -- 3) GUI timer text (common pattern: 00:00 label near chest)
            for _, d in ipairs(chest:GetDescendants()) do
                if d:IsA('TextLabel') or d:IsA('TextBox') or d:IsA('TextButton') then
                    local t = tostring(d.Text or '')
                    local h,m,s = t:match('(%d+):(%d+):(%d+)')
                    if h and m and s then
                        return ((tonumber(h) or 0) * 3600 + (tonumber(m) or 0) * 60 + (tonumber(s) or 0)), 'GUI'
                    end
                    local mm,ss = t:match('(%d+):(%d+)')
                    if mm and ss and #t <= 16 then
                        return ((tonumber(mm) or 0) * 60 + (tonumber(ss) or 0)), 'GUI'
                    end
                end
            end
        end
    end

    return nil, nil
end

local function getObbyStatusText()
    local lines = {}
    local nowClock = os.clock()
    local isPt = NoxenHub and NoxenHub.Language == 'PT'
    for _, info in ipairs(ObbyChests) do
        local rem, _src = getObbyCooldownSeconds(info)
        local short = info.short or info.name
        if rem and rem > 0 then
            table.insert(lines, short .. ': ' .. formatDuration(rem))
        elseif rem and rem <= 0 then
            table.insert(lines, short .. ': ' .. (isPt and 'pronto' or 'ready'))
        elseif ObbyNextRetryAt[info.path] and ObbyNextRetryAt[info.path] > nowClock then
            local prefix = isPt and 'tentar em ' or 'retry in '
            table.insert(lines, short .. ': ' .. prefix .. formatDuration(ObbyNextRetryAt[info.path] - nowClock))
        else
            table.insert(lines, short .. ': ' .. (isPt and 'pronto/sem timer detectado' or 'ready/no timer detected'))
        end
    end
    return table.concat(lines, '  |  ')
end

local function fireChestPrompt(chest)
    if not chest then return false end
    local prompt = chest:FindFirstChildWhichIsA('ProximityPrompt', true)
    if not prompt then return false end
    local fpp = rawget(_G, 'fireproximityprompt')
    if typeof(fpp) ~= 'function' and type(getgenv) == 'function' then
        local env = getgenv()
        if type(env) == 'table' then fpp = rawget(env, 'fireproximityprompt') end
    end
    if typeof(fpp) == 'function' then
        local ok = pcall(function()
            local fn = fpp :: any
            fn(prompt)
        end)
        if not ok then
            ok = pcall(function()
                local fn = fpp :: any
                fn(prompt, 1, true)
                task.wait(0.1)
                fn(prompt, 1, false)
            end)
        end
        if ok then return true end
    end
    local _, hrp = getHumanoidAndRoot()
    if hrp and chest:IsA('BasePart') then
        pcall(function()
            firetouchinterest(hrp, chest, 0)
            task.wait(0.1)
            firetouchinterest(hrp, chest, 1)
        end)
        return true
    end
    return false
end

local function isContestantNow()
    local status = tostring(LocalPlayer:GetAttribute('Status') or '')
    return status == 'Alive' or status == 'Seated'
end

local ObbyBusy = false
local ObbyStatusLabel = nil

local function setObbyStatus(text)
    if ObbyStatusLabel and ObbyStatusLabel.Set then
        ObbyStatusLabel.Set(tostring(text or ''))
    end
end

local function refreshObbyStatusLabel()
    local isPt = NoxenHub and NoxenHub.Language == 'PT'
    local prefix = isPt and 'Status: ' or 'Status: '
    setObbyStatus(prefix .. getObbyStatusText())
end

local function collectObbyRewardsOnce(manual)
    if ObbyBusy then
        if manual then NoxenHub:Notify('Obby', 'Already running...', 2) end
        return
    end
    if (not manual) and isContestantNow() then
        return
    end
    ObbyBusy = true
    refreshObbyStatusLabel()
    task.spawn(function()
        local _, hrp = getHumanoidAndRoot()
        if not hrp then
            ObbyBusy = false
            if manual then NoxenHub:Notify('Obby', 'No character found', 2) end
            refreshObbyStatusLabel()
            return
        end
        local originalCFrame = hrp.CFrame
        local claimed = 0
        local skippedCooldown = 0
        local nowClock = os.clock()
        for _, info in ipairs(ObbyChests) do
            if (not manual) and isContestantNow() then break end

            local rem = select(1, getObbyCooldownSeconds(info))
            if rem and rem > 0 then
                skippedCooldown = skippedCooldown + 1
                ObbyNextRetryAt[info.path] = nowClock + math.min(rem, 3600)
                continue
            end
            if (not manual) and ObbyNextRetryAt[info.path] and ObbyNextRetryAt[info.path] > nowClock then
                skippedCooldown = skippedCooldown + 1
                continue
            end

            local chest = getChestByPath(info.path)
            if chest then
                local _, hrp2 = getHumanoidAndRoot()
                if hrp2 then
                    pcall(function()
                        hrp2.CFrame = (chest:IsA('Model') and chest:GetPivot() or chest.CFrame) + Vector3.new(0, 3, 0)
                        hrp2.AssemblyLinearVelocity = Vector3.zero
                        hrp2.AssemblyAngularVelocity = Vector3.zero
                    end)
                end
                task.wait(math.max(0.5, tonumber(ObbyState.delay) or 2))
                local okPrompt = fireChestPrompt(chest)
                ObbyLastAttemptAt[info.path] = os.clock()
                if okPrompt then
                    claimed = claimed + 1
                    -- Unknown real cooldown until server exposes it; avoid spamming.
                    if not ObbyNextRetryAt[info.path] or ObbyNextRetryAt[info.path] <= os.clock() then
                        ObbyNextRetryAt[info.path] = os.clock() + (5 * 60)
                    end
                else
                    ObbyNextRetryAt[info.path] = os.clock() + 60
                end
                task.wait(0.4)
            end
        end
        local _, hrpBack = getHumanoidAndRoot()
        if hrpBack and originalCFrame then
            pcall(function()
                hrpBack.CFrame = originalCFrame
                hrpBack.AssemblyLinearVelocity = Vector3.zero
                hrpBack.AssemblyAngularVelocity = Vector3.zero
            end)
        end
        ObbyBusy = false
        refreshObbyStatusLabel()
        if manual then
            local msg = 'Attempted ' .. tostring(claimed) .. '/' .. tostring(#ObbyChests) .. ' chest(s).'
            if skippedCooldown > 0 then
                msg = msg .. ' ' .. tostring(skippedCooldown) .. ' on cooldown/queued.'
            end
            msg = msg .. ' If no reward, complete the obby first.'
            NoxenHub:Notify('Obby', msg, 4)
        end
    end)
end

task.spawn(function()
    while ScreenGui.Parent do
        if ObbyState.autoClaim and not ObbyBusy and not isContestantNow() then
            pcall(function() collectObbyRewardsOnce(false) end)
        end
        pcall(refreshObbyStatusLabel)
        task.wait(1)
    end
end)

-- =========================
-- Visuals (ESP / Highlights)
-- =========================
local VisualsState = {
    playerNames = LoadVal('toggle:Player Name ESP', false) == true,
    playerNameColor = (function()
        local c = LoadVal('color:Player Name ESP', nil)
        if type(c) == 'table' and c.r and c.g and c.b then return Color3.new(c.r, c.g, c.b) end
        return Color3.fromRGB(255, 255, 255)
    end)(),
    playerHighlight = LoadVal('toggle:Player Highlight', false) == true,
    playerHighlightColor = (function()
        local c = LoadVal('color:Player Highlight', nil)
        if type(c) == 'table' and c.r and c.g and c.b then return Color3.new(c.r, c.g, c.b) end
        return Color3.fromRGB(80, 200, 255)
    end)(),
    showPlayerStatus = LoadVal('toggle:Show Player Status', true) == true,
    chairFreeHighlight = LoadVal('toggle:Highlight Free Chairs', false) == true,
    chairFreeColor = (function()
        local c = LoadVal('color:Highlight Free Chairs', nil)
        if type(c) == 'table' and c.r and c.g and c.b then return Color3.new(c.r, c.g, c.b) end
        return Color3.fromRGB(80, 255, 140)
    end)(),
    chairOccupiedHighlight = LoadVal('toggle:Highlight Occupied Chairs', false) == true,
    chairOccupiedColor = (function()
        local c = LoadVal('color:Highlight Occupied Chairs', nil)
        if type(c) == 'table' and c.r and c.g and c.b then return Color3.new(c.r, c.g, c.b) end
        return Color3.fromRGB(255, 90, 90)
    end)(),
}

local VisualObjects = {
    playerHighlights = {}, -- [Player] = Highlight
    playerNameGuis = {},   -- [Player] = BillboardGui
    chairHighlights = {},  -- [Model] = Highlight
}

local function destroyVisual(obj)
    if obj and obj.Parent then
        pcall(function() obj:Destroy() end)
    end
end

local function clearPlayerVisual(plr)
    if VisualObjects.playerHighlights[plr] then
        destroyVisual(VisualObjects.playerHighlights[plr])
        VisualObjects.playerHighlights[plr] = nil
    end
    if VisualObjects.playerNameGuis[plr] then
        destroyVisual(VisualObjects.playerNameGuis[plr])
        VisualObjects.playerNameGuis[plr] = nil
    end
end

local function clearAllPlayerVisuals()
    for plr, _ in pairs(VisualObjects.playerHighlights) do
        clearPlayerVisual(plr)
    end
    for plr, _ in pairs(VisualObjects.playerNameGuis) do
        clearPlayerVisual(plr)
    end
end

local function clearChairVisual(model)
    local hl = VisualObjects.chairHighlights[model]
    if hl then
        destroyVisual(hl)
        VisualObjects.chairHighlights[model] = nil
    end
end

local function clearAllChairVisuals()
    for model, hl in pairs(VisualObjects.chairHighlights) do
        destroyVisual(hl)
        VisualObjects.chairHighlights[model] = nil
    end
    table.clear(VisualObjects.chairHighlights)
end

local function getPlayerStatusText(plr)
    local st = tostring(plr:GetAttribute('Status') or 'Unknown')
    if st == '' then st = 'Unknown' end
    return st
end

local function ensurePlayerHighlight(plr, char)
    if not (VisualsState.playerHighlight and char and char.Parent) then
        if VisualObjects.playerHighlights[plr] then
            VisualObjects.playerHighlights[plr].Enabled = false
        end
        return
    end

    local hl = VisualObjects.playerHighlights[plr]
    if not hl or not hl.Parent or hl.Adornee ~= char then
        if hl then destroyVisual(hl) end
        -- clean stale highlights we may have left behind
        for _, d in ipairs(char:GetChildren()) do
            if d:IsA('Highlight') and d.Name == 'Noxen_MC_PlayerHL' then
                pcall(function() d:Destroy() end)
            end
        end
        hl = Instance.new('Highlight')
        hl.Name = 'Noxen_MC_PlayerHL'
        hl.Adornee = char
        hl.FillColor = VisualsState.playerHighlightColor
        hl.OutlineColor = VisualsState.playerHighlightColor
        hl.FillTransparency = 0.55
        hl.OutlineTransparency = 0
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        hl.Parent = char
        VisualObjects.playerHighlights[plr] = hl
    end

    hl.Enabled = true
    hl.FillColor = VisualsState.playerHighlightColor
    hl.OutlineColor = VisualsState.playerHighlightColor
end

local function ensurePlayerName(plr, char)
    local head = char and char:FindFirstChild('Head')
    if not (VisualsState.playerNames and head and head.Parent) then
        if VisualObjects.playerNameGuis[plr] then
            VisualObjects.playerNameGuis[plr].Enabled = false
        end
        return
    end

    local gui = VisualObjects.playerNameGuis[plr]
    if not gui or not gui.Parent or gui.Adornee ~= head then
        if gui then destroyVisual(gui) end
        for _, d in ipairs(head:GetChildren()) do
            if d:IsA('BillboardGui') and d.Name == 'Noxen_MC_NameESP' then
                pcall(function() d:Destroy() end)
            end
        end
        gui = Instance.new('BillboardGui')
        gui.Name = 'Noxen_MC_NameESP'
        gui.Adornee = head
        gui.Size = UDim2.new(0, 180, 0, 28)
        gui.StudsOffset = Vector3.new(0, 2.8, 0)
        gui.AlwaysOnTop = true
        gui.MaxDistance = 1000
        gui.LightInfluence = 0
        gui.Parent = head

        local lbl = Instance.new('TextLabel')
        lbl.Name = 'Label'
        lbl.BackgroundTransparency = 1
        lbl.Size = UDim2.new(1, 0, 1, 0)
        lbl.Font = Enum.Font.GothamBold
        lbl.TextSize = 12
        lbl.TextStrokeTransparency = 0.25
        lbl.TextStrokeColor3 = Color3.new(0, 0, 0)
        lbl.TextColor3 = VisualsState.playerNameColor
        lbl.TextWrapped = false
        lbl.Parent = gui

        VisualObjects.playerNameGuis[plr] = gui
    end

    local lbl = gui:FindFirstChild('Label')
    if lbl and lbl:IsA('TextLabel') then
        local status = getPlayerStatusText(plr)
        local txt = plr.DisplayName or plr.Name
        if VisualsState.showPlayerStatus then
            txt = txt .. ' [' .. status .. ']'
        end
        if lbl.Text ~= txt then lbl.Text = txt end
        if lbl.TextColor3 ~= VisualsState.playerNameColor then lbl.TextColor3 = VisualsState.playerNameColor end
    end
    gui.Enabled = true
end

local function updatePlayerVisual(plr)
    if not plr or not plr.Parent then return end
    if plr == LocalPlayer then
        clearPlayerVisual(plr)
        return
    end
    local char = plr.Character
    if not char or not char.Parent then
        clearPlayerVisual(plr)
        return
    end
    ensurePlayerHighlight(plr, char)
    ensurePlayerName(plr, char)
end

local function updateAllPlayerVisuals()
    for _, plr in ipairs(Players:GetPlayers()) do
        updatePlayerVisual(plr)
    end
end

local function getChairSeat(model)
    if not (model and model.Parent) then return nil end
    local seat = model:FindFirstChildWhichIsA('Seat', true)
    if seat and seat:IsA('Seat') then return seat end
    return nil
end

local function isChairFree(model)
    local seat = getChairSeat(model)
    if not seat then return false end
    return (not seat.Disabled) and seat.Occupant == nil
end

local function isChairOccupied(model)
    local seat = getChairSeat(model)
    if not seat then return false end
    return seat.Occupant ~= nil
end

local function ensureChairHighlight(model)
    local free = isChairFree(model)
    local occupied = isChairOccupied(model)
    local shouldShow = (free and VisualsState.chairFreeHighlight) or (occupied and VisualsState.chairOccupiedHighlight)

    local hl = VisualObjects.chairHighlights[model]
    if not shouldShow then
        if hl then hl.Enabled = false end
        return
    end

    if not hl or not hl.Parent or hl.Adornee ~= model then
        if hl then destroyVisual(hl) end
        for _, d in ipairs(model:GetChildren()) do
            if d:IsA('Highlight') and d.Name == 'Noxen_MC_ChairHL' then
                pcall(function() d:Destroy() end)
            end
        end
        hl = Instance.new('Highlight')
        hl.Name = 'Noxen_MC_ChairHL'
        hl.Adornee = model
        hl.FillTransparency = 0.6
        hl.OutlineTransparency = 0
        hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        hl.Parent = model
        VisualObjects.chairHighlights[model] = hl
    end

    local color = free and VisualsState.chairFreeColor or VisualsState.chairOccupiedColor
    hl.FillColor = color
    hl.OutlineColor = color
    hl.Enabled = true
end

local function updateChairVisuals()
    local activeMap = Workspace:FindFirstChild('ActiveMap')
    local folder = activeMap and activeMap:FindFirstChild('Chairs')

    -- Hide visuals for chairs no longer present
    for model, hl in pairs(VisualObjects.chairHighlights) do
        if not (model and model.Parent and folder and model.Parent == folder) then
            destroyVisual(hl)
            VisualObjects.chairHighlights[model] = nil
        end
    end

    if not folder then return end
    for _, model in ipairs(folder:GetChildren()) do
        if model:IsA('Model') then
            ensureChairHighlight(model)
        end
    end
end

local function refreshVisualsNow()
    updateAllPlayerVisuals()
    updateChairVisuals()
end

-- Player lifecycle hooks
for _, plr in ipairs(Players:GetPlayers()) do
    Track(plr.CharacterAdded:Connect(function()
        task.defer(function() updatePlayerVisual(plr) end)
    end))
    Track(plr.CharacterRemoving:Connect(function()
        clearPlayerVisual(plr)
    end))
end
Track(Players.PlayerAdded:Connect(function(plr)
    Track(plr.CharacterAdded:Connect(function()
        task.defer(function() updatePlayerVisual(plr) end)
    end))
    Track(plr.CharacterRemoving:Connect(function()
        clearPlayerVisual(plr)
    end))
end))
Track(Players.PlayerRemoving:Connect(function(plr)
    clearPlayerVisual(plr)
end))

task.spawn(function()
    while ScreenGui.Parent do
        pcall(updateAllPlayerVisuals)
        pcall(updateChairVisuals)
        task.wait(0.35)
    end
end)


local VisualsTab = NoxenHub:AddTab('Visuals', Icons.Eye)
VisualsTab:AddSection('Players')
VisualsTab:AddToggleWithColor('Player Name ESP', VisualsState.playerNames, VisualsState.playerNameColor, function(v)
    VisualsState.playerNames = v == true
    if not VisualsState.playerNames then
        for _, gui in pairs(VisualObjects.playerNameGuis) do
            if gui then gui.Enabled = false end
        end
    end
    refreshVisualsNow()
end, function(c)
    VisualsState.playerNameColor = c
    refreshVisualsNow()
end)

VisualsTab:AddToggleWithColor('Player Highlight', VisualsState.playerHighlight, VisualsState.playerHighlightColor, function(v)
    VisualsState.playerHighlight = v == true
    if not VisualsState.playerHighlight then
        for _, hl in pairs(VisualObjects.playerHighlights) do
            if hl then hl.Enabled = false end
        end
    end
    refreshVisualsNow()
end, function(c)
    VisualsState.playerHighlightColor = c
    refreshVisualsNow()
end)

VisualsTab:AddToggle('Show Player Status', VisualsState.showPlayerStatus, function(v)
    VisualsState.showPlayerStatus = v == true
    refreshVisualsNow()
end)

VisualsTab:AddSection('Chairs')
VisualsTab:AddToggleWithColor('Highlight Free Chairs', VisualsState.chairFreeHighlight, VisualsState.chairFreeColor, function(v)
    VisualsState.chairFreeHighlight = v == true
    refreshVisualsNow()
end, function(c)
    VisualsState.chairFreeColor = c
    refreshVisualsNow()
end)

VisualsTab:AddToggleWithColor('Highlight Occupied Chairs', VisualsState.chairOccupiedHighlight, VisualsState.chairOccupiedColor, function(v)
    VisualsState.chairOccupiedHighlight = v == true
    refreshVisualsNow()
end, function(c)
    VisualsState.chairOccupiedColor = c
    refreshVisualsNow()
end)


local RewardTab = NoxenHub:AddTab('Rewards', Icons.Sparkles)
RewardTab:AddSection('Missions')

RewardTab:AddToggle('Auto Collect Missions', QuestsState.autoClaim, function(v)
    QuestsState.autoClaim = v == true
    if v then
        NoxenHub:Notify('Quests', 'Auto collect missions ENABLED', 2)
        task.defer(function() collectMissionsOnce(false) end)
    else
        NoxenHub:Notify('Quests', 'Auto collect missions DISABLED', 2)
    end
end)

RewardTab:AddButton('Collect Missions Now', function()
    collectMissionsOnce(true)
end)

RewardTab:AddSection('Obby Rewards')

RewardTab:AddToggle('Auto Obby Rewards', ObbyState.autoClaim, function(v)
    ObbyState.autoClaim = v == true
    if v then
        NoxenHub:Notify('Obby', 'Auto obby rewards ENABLED', 2)
        task.defer(function() collectObbyRewardsOnce(false) end)
    else
        NoxenHub:Notify('Obby', 'Auto obby rewards DISABLED', 2)
    end
end)

RewardTab:AddSlider('Obby TP Delay (s)', 1, 10, ObbyState.delay, function(v)
    ObbyState.delay = tonumber(v) or 2
end)

ObbyStatusLabel = RewardTab:AddLabel((NoxenHub and NoxenHub.Language == 'PT') and 'Status: verificando cooldown...' or 'Status: checking cooldown...')
task.defer(function()
    pcall(refreshObbyStatusLabel)
end)

RewardTab:AddButton('Collect Obby Rewards Now', function()
    collectObbyRewardsOnce(true)
end)

local _oldCleanup = NOXEN_PFG_CLEANUP
NOXEN_PFG_CLEANUP = function()
    pcall(_oldCleanup)
    stopLegit()
    stopRage()
    stopSpeedBoost(true)
    pcall(clearAllPlayerVisuals)
    pcall(clearAllChairVisuals)
end

setupAntiAfk()

if SpeedState.enabled then
    startSpeedBoost()
end

if LegitState.enabled then
    startLegit()
end
if RageState.enabled then
    -- if both were somehow saved on, rage wins
    if LegitState.enabled and LegitToggleRef and LegitToggleRef.Set then
        ModeSwitching = true
        pcall(function() LegitToggleRef.Set(false) end)
        ModeSwitching = false
        stopLegit()
    end
    startRage()
end

local function ApplyFullTheme(col, name, silent)
    Theme.Emerald = col
    SaveVal("theme_name", name)
    SaveVal("theme_rgb", { r = col.R, g = col.G, b = col.B })
    local ti = TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

    for _, t in ipairs(tabs) do
        if t.Bar and t.Bar.Parent then
            TweenService:Create(t.Bar, ti, { BackgroundColor3 = col }):Play()
        end
        if t == activeTab and t.Icon and t.Icon.Parent then
            TweenService:Create(t.Icon, ti, { ImageColor3 = col }):Play()
        end
    end

    local isWhiteTheme = (name == "White")
    for _, item in ipairs(AccentButtons) do
        if item.btn and item.btn.Parent then
            TweenService:Create(item.btn, ti, { BackgroundColor3 = col }):Play()
        end
        if item.txt and item.txt.Parent then
            TweenService:Create(item.txt, ti, {
                TextColor3 = isWhiteTheme and Color3.fromRGB(10, 10, 14) or Color3.fromRGB(255, 255, 255)
            }):Play()
        end
    end
    for _, f in ipairs(AccentFills) do
        if f and f.Parent then TweenService:Create(f, ti, { BackgroundColor3 = col }):Play() end
    end
    for _, tx in ipairs(AccentTexts) do
        if tx and tx.Parent then TweenService:Create(tx, ti, { TextColor3 = col }):Play() end
    end
    for _, im in ipairs(AccentImages) do
        if im and im.Parent then TweenService:Create(im, ti, { ImageColor3 = col }):Play() end
    end
    for _, fn in ipairs(ThemeRefreshers) do
        pcall(fn, ti)
    end

    if not silent then
        NoxenHub:Notify("Theme", "Accent color set to " .. tostring(name), 2.2)
    end
end

local SettingsTab = NoxenHub:AddTab('Settings', Icons.Settings)
SettingsTab:AddSection('Global Config')

SettingsTab:AddColorSwatches("Interface Color", {
    { name = "Emerald", color = Color3.fromRGB(52, 211, 153) },
    { name = "White", color = Color3.fromRGB(255, 255, 255) },
    { name = "Purple", color = Color3.fromRGB(168, 85, 247) },
    { name = "Cyan", color = Color3.fromRGB(56, 189, 248) },
    { name = "Rose", color = Color3.fromRGB(244, 63, 94) },
    { name = "Amber", color = Color3.fromRGB(251, 191, 36) }
}, function(col, name)
    ApplyFullTheme(col, name)
end)




local HubI18nEnToPt = {
    ["Auto Chair"] = "Auto Cadeira",
    ["AUTO CHAIR"] = "AUTO CADEIRA",
    ["Speed Boost"] = "Speed Boost",
    ["Speed Value"] = "Valor da Velocidade",
    ["Visuals"] = "Visuais",
    ["VISUALS"] = "VISUAIS",
    ["Players"] = "Jogadores",
    ["PLAYERS"] = "JOGADORES",
    ["Chairs"] = "Cadeiras",
    ["CHAIRS"] = "CADEIRAS",
    ["Player Name ESP"] = "ESP Nome dos Jogadores",
    ["Player Highlight"] = "Highlight dos Jogadores",
    ["Highlight Free Chairs"] = "Highlight Cadeiras Livres",
    ["Highlight Occupied Chairs"] = "Highlight Cadeiras Ocupadas",
    ["Show Player Status"] = "Mostrar Status no Nome",
    ["Legit Auto Play"] = "Auto Play Legítimo",
    ["LEGIT AUTO PLAY"] = "AUTO PLAY LEGÍTIMO",
    ["Legit Auto Play (Walk)"] = "Auto Play Legítimo (Andar)",
    ["Rage Auto Play"] = "Auto Play Rage",
    ["RAGE AUTO PLAY"] = "AUTO PLAY RAGE",
    ["Rage Auto Play (Teleport)"] = "Auto Play Rage (Teleporte)",
    ["Legit Phase Filter"] = "Filtro de Fase (Legit)",
    ["Rage Phase Filter"] = "Filtro de Fase (Rage)",
    ["Legit Only When Alive"] = "Somente Vivo (Legit)",
    ["Rage Only When Alive"] = "Somente Vivo (Rage)",
    ["Legit Retarget (ms)"] = "Retarget Legit (ms)",
    ["Rage Target Mode"] = "Modo de Alvo (Rage)",
    ["Rage TP Interval (ms)"] = "Intervalo TP (ms) (Rage)",
    ["Target Mode"] = "Modo de Alvo",
    ["Phase Filter"] = "Filtro de Fase",
    ["TP Offset Y"] = "Offset Y do TP",
    ["TP Interval (ms)"] = "Intervalo do TP (ms)",
    ["Only When Alive"] = "Somente Quando Vivo",
    ["Manual"] = "Manual",
    ["MANUAL"] = "MANUAL",
    ["Teleport to Chair Now"] = "Teleportar para Cadeira Agora",
    ["Utility"] = "Utilidades",
    ["UTILITY"] = "UTILIDADES",
    ["Anti AFK"] = "Anti AFK",
    ["Rewards"] = "Recompensas",
    ["REWARDS"] = "RECOMPENSAS",
    ["Missions"] = "Missões",
    ["MISSIONS"] = "MISSÕES",
    ["Auto Collect Missions"] = "Coletar Missões Automaticamente",
    ["Collect Missions Now"] = "Coletar Missões Agora",
    ["Obby Rewards"] = "Recompensas de Obby",
    ["OBBY REWARDS"] = "RECOMPENSAS DE OBBY",
    ["Auto Obby Rewards"] = "Auto Recompensas de Obby",
    ["Obby TP Delay (s)"] = "Delay TP Obby (s)",
    ["Collect Obby Rewards Now"] = "Coletar Recompensas de Obby Agora",
    ["Status: verificando cooldown..."] = "Status: verificando cooldown...",
    ["Scramble only"] = "Apenas Scramble",
    ["Scramble + Music"] = "Scramble + Música",
    ["Any round phase"] = "Qualquer fase da rodada",
    ["Nearest"] = "Mais Próximo",
    ["Random"] = "Aleatório",
    ["Farthest"] = "Mais Longe",

    ["Settings"] = "Configurações",
    ["GLOBAL CONFIG"] = "CONFIGURAÇÃO GLOBAL",
    ["Interface Color"] = "Cor da Interface",
    ["Language"] = "Idioma",
    ["Mobile Keybind"] = "Teclas Mobile",
    ["Panel Keybind"] = "Tecla do Painel",
    ["Search..."] = "Pesquisar...",
    ["SERVER"] = "SERVIDOR",
    ["Server Hop"] = "Trocar de Servidor",
    ["Empty"] = "Vazio",
    ["Populated"] = "Cheio",
    ["Join"] = "Entrar",
    ["Rejoin Current Server"] = "Reconectar ao Servidor Atual",
    ["Copy Current Job ID"] = "Copiar Job ID Atual",
    ["Performance HUD"] = "HUD de Desempenho",
    ["Performance Mode"] = "Modo Desempenho",
}

local function ApplyHubLanguage(lang)
    NoxenHub.Language = lang
    NoxenHub.I18n = HubI18nEnToPt
    SaveVal("lang", lang)
    local isPt = (lang == "PT")
    SearchInput.PlaceholderText = isPt and "Pesquisar..." or "Search..."
    for _, d in ipairs(Main:GetDescendants()) do
        if d:IsA("TextLabel") or d:IsA("TextButton") then
            if d ~= TitleLbl and d ~= GameNameLbl and d ~= UserLbl and d ~= HandleLbl then
                local orig = d:GetAttribute("NoxenOrigEn")
                if not orig then
                    orig = d.Text
                    d:SetAttribute("NoxenOrigEn", orig)
                end
                if isPt then
                    local tr = HubI18nEnToPt[orig]
                    if tr then d.Text = tr end
                else
                    if HubI18nEnToPt[orig] then d.Text = orig end
                end
            end
        end
    end
    if MobileQuickTitleLbl then
        MobileQuickTitleLbl.Text = isPt and "Teclas Mobile" or "Quick Binds"
    end
    pcall(function()
        if refreshObbyStatusLabel then refreshObbyStatusLabel() end
    end)
end

local _savedLang = tostring(SavedState.lang or "EN")
local _langDefault = (_savedLang == "PT") and "Português (BR)" or "English"
NoxenHub.Language = "EN"
SettingsTab:AddDropdown("Language", { "English", "Português (BR)" }, _langDefault, function(choice)
    local target = (tostring(choice):find("Portugu")) and "PT" or "EN"
    ApplyHubLanguage(target)
    if target == "PT" then
        NoxenHub:Notify("Idioma", "Idioma alterado para Português (BR)", 2)
    else
        NoxenHub:Notify("Language", "Language set to English", 2)
    end
end)

local StatsPill = Instance.new("Frame")
StatsPill.Name = "NoxenStatsHUD"
StatsPill.Size = UDim2.new(0, 304, 0, 36)
StatsPill.Position = UDim2.new(0.5, -152, 0, 14)
StatsPill.BackgroundColor3 = Theme.Surface
StatsPill.Active = true
StatsPill.Visible = LoadVal("toggle:Performance HUD", false) == true
StatsPill.ZIndex = 40
StatsPill.Parent = ScreenGui
local spC = Instance.new("UICorner")
spC.CornerRadius = UDim.new(1, 0)
spC.Parent = StatsPill
local spScale = Instance.new("UIScale")
spScale.Scale = math.clamp(GetResponsiveScale(), 0.75, 1)
spScale.Parent = StatsPill
if workspace.CurrentCamera then
    Track(workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
        spScale.Scale = math.clamp(GetResponsiveScale(), 0.75, 1)
    end))
end
local spS = Instance.new("UIStroke")
spS.Color = Theme.Stroke
spS.Thickness = 1
spS.Transparency = 0.25
spS.Parent = StatsPill
StyleCard(StatsPill, spS)
MakeDraggable(StatsPill, StatsPill)

if RealNoxenLogo then
    local spLogo = Instance.new("ImageLabel")
    spLogo.Size = UDim2.new(0, 18, 0, 18)
    spLogo.Position = UDim2.new(0, 14, 0.5, -9)
    spLogo.BackgroundTransparency = 1
    spLogo.Image = RealNoxenLogo
    spLogo.ImageColor3 = Theme.Accent
    spLogo.ScaleType = Enum.ScaleType.Fit
    spLogo.ZIndex = 41
    spLogo.Parent = StatsPill
else
    local spLogoT = Instance.new("TextLabel")
    spLogoT.Size = UDim2.new(0, 18, 0, 18)
    spLogoT.Position = UDim2.new(0, 14, 0.5, -9)
    spLogoT.BackgroundTransparency = 1
    spLogoT.Text = "N"
    spLogoT.Font = Enum.Font.GothamBlack
    spLogoT.TextSize = 14
    spLogoT.TextColor3 = Theme.Accent
    spLogoT.ZIndex = 41
    spLogoT.Parent = StatsPill
end

local spFps = Instance.new("TextLabel")
spFps.Size = UDim2.new(0, 68, 1, 0)
spFps.Position = UDim2.new(0, 40, 0, 0)
spFps.BackgroundTransparency = 1
spFps.Text = "FPS: 60"
spFps.Font = Enum.Font.GothamBold
spFps.TextSize = 11.5
spFps.TextColor3 = Theme.Text
spFps.TextXAlignment = Enum.TextXAlignment.Center
spFps.ZIndex = 41
spFps.Parent = StatsPill

local spDiv1 = Instance.new("Frame")
spDiv1.Size = UDim2.new(0, 1, 0, 16)
spDiv1.Position = UDim2.new(0, 112, 0.5, -8)
spDiv1.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
spDiv1.BackgroundTransparency = 0.82
spDiv1.BorderSizePixel = 0
spDiv1.ZIndex = 41
spDiv1.Parent = StatsPill

local spPing = Instance.new("TextLabel")
spPing.Size = UDim2.new(0, 82, 1, 0)
spPing.Position = UDim2.new(0, 118, 0, 0)
spPing.BackgroundTransparency = 1
spPing.Text = "Ping: --"
spPing.Font = Enum.Font.GothamBold
spPing.TextSize = 11.5
spPing.TextColor3 = Theme.Text
spPing.TextXAlignment = Enum.TextXAlignment.Center
spPing.ZIndex = 41
spPing.Parent = StatsPill

local spDiv2 = Instance.new("Frame")
spDiv2.Size = UDim2.new(0, 1, 0, 16)
spDiv2.Position = UDim2.new(0, 206, 0.5, -8)
spDiv2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
spDiv2.BackgroundTransparency = 0.82
spDiv2.BorderSizePixel = 0
spDiv2.ZIndex = 41
spDiv2.Parent = StatsPill

local spRegion = Instance.new("TextLabel")
spRegion.Size = UDim2.new(0, 82, 1, 0)
spRegion.Position = UDim2.new(0, 212, 0, 0)
spRegion.BackgroundTransparency = 1
spRegion.Text = "SERVER"
spRegion.Font = Enum.Font.GothamBold
spRegion.TextSize = 11.5
spRegion.TextColor3 = Theme.SubText
spRegion.TextXAlignment = Enum.TextXAlignment.Center
spRegion.ZIndex = 41
spRegion.Parent = StatsPill

task.spawn(function()
    local reg = nil
    pcall(function()
        local req = (syn and syn.request) or http_request or request or (fluxus and fluxus.request)
        if req then
            local r = req({ Url = "http://ip-api.com/json/?fields=countryCode,region", Method = "GET" })
            if r and r.Body then
                local d = HttpService:JSONDecode(r.Body)
                if d and d.countryCode then
                    reg = d.region and (d.countryCode .. "-" .. d.region) or d.countryCode
                end
            end
        end
    end)
    spRegion.Text = reg or (tostring(#Players:GetPlayers()) .. "/" .. tostring(Players.MaxPlayers))
end)

do
    local frames, acc = 0, 0
    Track(RunService.RenderStepped:Connect(function(dt)
        if not StatsPill.Visible then return end
        frames += 1
        acc += dt
        if acc >= 0.5 then
            local fps = math.floor(frames / acc + 0.5)
            spFps.Text = "FPS: " .. tostring(fps)
            local pingVal = 0
            pcall(function()
                pingVal = math.floor(StatsService.Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5)
            end)
            spPing.Text = "Ping: " .. tostring(pingVal) .. "ms"
            frames = 0
            acc = 0
        end
    end))
end

SettingsTab:AddToggle("Performance HUD", false, function(on)
    StatsPill.Visible = on
end)
do
    local rowCount = math.max(1, #QuickKeybindToggles)
    local fullHeight = 48 + rowCount * 42 + 8
    local collapsed = LoadVal("mobileQuickCollapsed", false) == true
    local quickPanel = Instance.new("Frame")
    quickPanel.Name = "NoxenMobileKeybinds"
    quickPanel.Size = UDim2.new(0, 210, 0, collapsed and 42 or fullHeight)
    quickPanel.Position = UDim2.new(1, -222, 0, 96)
    quickPanel.BackgroundColor3 = Theme.Bg
    quickPanel.BackgroundTransparency = 0.04
    quickPanel.BorderSizePixel = 0
    quickPanel.ClipsDescendants = true
    quickPanel.Active = true
    quickPanel.Visible = LoadVal("toggle:Mobile Keybind", false) == true
    quickPanel.ZIndex = 34
    quickPanel.Parent = ScreenGui
    local qpC = Instance.new("UICorner")
    qpC.CornerRadius = UDim.new(0, 14)
    qpC.Parent = quickPanel
    local qpS = Instance.new("UIStroke")
    qpS.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    qpS.Color = Theme.Stroke
    qpS.Thickness = 1.1
    qpS.Transparency = 0.22
    qpS.Parent = quickPanel
    StyleCard(quickPanel, qpS)

    local qHeader = Instance.new("TextButton")
    qHeader.Size = UDim2.new(1, 0, 0, 40)
    qHeader.BackgroundTransparency = 1
    qHeader.Text = ""
    qHeader.AutoButtonColor = false
    qHeader.ZIndex = 36
    qHeader.Parent = quickPanel
    local qAccent = Instance.new("Frame")
    qAccent.Size = UDim2.new(0, 4, 0, 18)
    qAccent.Position = UDim2.new(0, 12, 0.5, -9)
    qAccent.BackgroundColor3 = Theme.Emerald
    qAccent.BorderSizePixel = 0
    qAccent.ZIndex = 37
    qAccent.Parent = qHeader
    local qAccentC = Instance.new("UICorner")
    qAccentC.CornerRadius = UDim.new(1, 0)
    qAccentC.Parent = qAccent
    table.insert(AccentFills, qAccent)
    local qTitle = Instance.new("TextLabel")
    qTitle.Size = UDim2.new(1, -70, 1, 0)
    qTitle.Position = UDim2.new(0, 24, 0, 0)
    qTitle.BackgroundTransparency = 1
    qTitle.Text = "Quick Binds"
    qTitle.Font = Enum.Font.GothamBold
    qTitle.TextSize = 12.5
    qTitle.TextColor3 = Theme.Text
    qTitle.TextXAlignment = Enum.TextXAlignment.Left
    qTitle.ZIndex = 37
    qTitle.Parent = qHeader
    MobileQuickTitleLbl = qTitle
    local qCollapse = Instance.new("TextButton")
    qCollapse.Size = UDim2.new(0, 28, 0, 24)
    qCollapse.Position = UDim2.new(1, -36, 0.5, -12)
    qCollapse.BackgroundColor3 = Theme.OptionBg
    qCollapse.Text = collapsed and "+" or "-"
    qCollapse.Font = Enum.Font.GothamBlack
    qCollapse.TextSize = 14
    qCollapse.TextColor3 = Theme.SubText
    qCollapse.AutoButtonColor = false
    qCollapse.ZIndex = 38
    qCollapse.Parent = qHeader
    local qcC = Instance.new("UICorner")
    qcC.CornerRadius = UDim.new(0, 7)
    qcC.Parent = qCollapse

    local qBody = Instance.new("Frame")
    qBody.Size = UDim2.new(1, -16, 0, fullHeight - 48)
    qBody.Position = UDim2.new(0, 8, 0, 44)
    qBody.BackgroundTransparency = 1
    qBody.Visible = not collapsed
    qBody.ZIndex = 36
    qBody.Parent = quickPanel
    local qList = Instance.new("UIListLayout")
    qList.Padding = UDim.new(0, 6)
    qList.SortOrder = Enum.SortOrder.LayoutOrder
    qList.Parent = qBody
    local function IsQuickBrightAccent()
        return Theme.Emerald.R > 0.85 and Theme.Emerald.G > 0.85 and Theme.Emerald.B > 0.85
    end

    local quickItems = {}
    local function refreshQuickButtons()
        for _, item in ipairs(quickItems) do
            local on = false
            pcall(function() on = item.entry.Get() == true end)
            local ti = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
            TweenService:Create(item.pill, ti, {
                BackgroundColor3 = on and Theme.Emerald or Color3.fromRGB(50, 54, 70)
            }):Play()
            TweenService:Create(item.knob, ti, {
                Position = on and UDim2.new(1, -17, 0.5, -7) or UDim2.new(0, 3, 0.5, -7),
                BackgroundColor3 = (on and IsQuickBrightAccent()) and Color3.fromRGB(16, 18, 28) or Theme.Accent
            }):Play()
            TweenService:Create(item.txt, ti, { TextColor3 = Theme.Text }):Play()
            item.txt.Font = Enum.Font.GothamMedium
        end
    end
    RefreshMobileQuick = refreshQuickButtons

    for i, entry in ipairs(QuickKeybindToggles) do
        local b = Instance.new("TextButton")
        b.LayoutOrder = i
        b.Size = UDim2.new(1, 0, 0, 38)
        b.BackgroundColor3 = Theme.Surface
        b.Text = ""
        b.AutoButtonColor = false
        b.ZIndex = 37
        b.Parent = qBody
        local bc = Instance.new("UICorner")
        bc.CornerRadius = UDim.new(0, 11)
        bc.Parent = b
        local bs = Instance.new("UIStroke")
        bs.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        bs.Color = Theme.Stroke
        bs.Thickness = 1
        bs.Transparency = 0.25
        bs.Parent = b
        StyleCard(b, bs)
        local short = tostring(entry.Label)
        if short == "Auto Protect Bed" then short = "Protect Bed" end
        if short == "TP Unfinished PC" then short = "TP PC" end
        if short == "TP to Player" then short = "TP Player" end
        local tx = Instance.new("TextLabel")
        tx.Size = UDim2.new(1, -62, 1, 0)
        tx.Position = UDim2.new(0, 12, 0, 0)
        tx.BackgroundTransparency = 1
        tx.Text = short
        tx.Font = Enum.Font.GothamMedium
        tx.TextSize = 11.5
        tx.TextColor3 = Theme.SubText
        tx.TextXAlignment = Enum.TextXAlignment.Left
        tx.TextTruncate = Enum.TextTruncate.AtEnd
        tx.ZIndex = 38
        tx.Parent = b
        local pill = Instance.new("Frame")
        pill.Size = UDim2.new(0, 38, 0, 20)
        pill.Position = UDim2.new(1, -50, 0.5, -10)
        pill.BackgroundColor3 = Color3.fromRGB(50, 54, 70)
        pill.BorderSizePixel = 0
        pill.ZIndex = 38
        pill.Parent = b
        local pc = Instance.new("UICorner")
        pc.CornerRadius = UDim.new(1, 0)
        pc.Parent = pill
        local knob = Instance.new("Frame")
        knob.Size = UDim2.new(0, 14, 0, 14)
        knob.Position = UDim2.new(0, 3, 0.5, -7)
        knob.BackgroundColor3 = Theme.Accent
        knob.BorderSizePixel = 0
        knob.ZIndex = 39
        knob.Parent = pill
        local kc = Instance.new("UICorner")
        kc.CornerRadius = UDim.new(1, 0)
        kc.Parent = knob
        quickItems[#quickItems + 1] = { entry = entry, btn = b, pill = pill, knob = knob, txt = tx }
        b.MouseButton1Click:Connect(function()
            local cur = false
            pcall(function() cur = entry.Get() == true end)
            entry.Set(not cur)
            refreshQuickButtons()
        end)
    end
    table.insert(ThemeRefreshers, function() refreshQuickButtons() end)
    refreshQuickButtons()

    qCollapse.MouseButton1Click:Connect(function()
        collapsed = not collapsed
        SaveVal("mobileQuickCollapsed", collapsed)
        qBody.Visible = not collapsed
        qCollapse.Text = collapsed and "+" or "-"
        TweenService:Create(quickPanel, TweenInfo.new(0.2, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), {
            Size = UDim2.new(0, 210, 0, collapsed and 42 or fullHeight)
        }):Play()
    end)
    MakeDraggable(qHeader, quickPanel)
    local function ClampMobileQuickPanel()
        local vp = NoxViewportSize()
        local pos = quickPanel.Position
        local w, h = quickPanel.AbsoluteSize.X, quickPanel.AbsoluteSize.Y
        if w <= 0 then w = 210 end
        if h <= 0 then h = fullHeight end
        local x = pos.X.Scale * vp.X + pos.X.Offset
        local y = pos.Y.Scale * vp.Y + pos.Y.Offset
        x = math.clamp(x, 8, math.max(8, vp.X - w - 8))
        y = math.clamp(y, 8, math.max(8, vp.Y - h - 8))
        quickPanel.Position = UDim2.new(0, x, 0, y)
    end
    table.insert(ViewportClampers, ClampMobileQuickPanel)
    ClampMobileQuickPanel()

    SettingsTab:AddToggle("Mobile Keybind", false, function(on)
        quickPanel.Visible = on == true
    end)
end
SettingsTab:AddKeybind("Panel Keybind", ToggleKey, function(newKey)
    ToggleKey = newKey
    NoxenHub:Notify("Keybind", "Toggle key set to " .. newKey.Name, 2)
end)

SettingsTab:AddSection("Server")

do
    local perfBackup = {}
    local perfLightBackup = nil
    local perfTerrainBackup = nil
    local perfConn = nil

    local function ApplyPerfToObj(obj)
        if perfBackup[obj] then return end
        if obj:IsA("BasePart") then
            perfBackup[obj] = { kind = "Part", Material = obj.Material, CastShadow = obj.CastShadow, Reflectance = obj.Reflectance }
            pcall(function()
                obj.Material = Enum.Material.SmoothPlastic
                obj.CastShadow = false
                obj.Reflectance = 0
            end)
        elseif obj:IsA("Decal") or obj:IsA("Texture") then
            perfBackup[obj] = { kind = "Decal", Transparency = obj.Transparency }
            pcall(function() obj.Transparency = 1 end)
        elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") or obj:IsA("Smoke") or obj:IsA("Fire") or obj:IsA("Sparkles") then
            perfBackup[obj] = { kind = "Effect", Enabled = obj.Enabled }
            pcall(function() obj.Enabled = false end)
        end
    end

    local function SetPerformanceMode(enabled)
        local Lighting = game:GetService("Lighting")
        local Terrain = workspace:FindFirstChildOfClass("Terrain")
        if enabled then
            if not perfLightBackup then
                perfLightBackup = { GlobalShadows = Lighting.GlobalShadows, ShadowSoftness = Lighting.ShadowSoftness, effects = {} }
                for _, fx in ipairs(Lighting:GetChildren()) do
                    if fx:IsA("PostEffect") then
                        perfLightBackup.effects[fx] = fx.Enabled
                        pcall(function() fx.Enabled = false end)
                    end
                end
                pcall(function()
                    Lighting.GlobalShadows = false
                    Lighting.ShadowSoftness = 0
                end)
            end
            if Terrain and not perfTerrainBackup then
                perfTerrainBackup = {
                    WaterWaveSize = Terrain.WaterWaveSize,
                    WaterWaveSpeed = Terrain.WaterWaveSpeed,
                    WaterReflectance = Terrain.WaterReflectance,
                    WaterTransparency = Terrain.WaterTransparency
                }
                pcall(function()
                    Terrain.WaterWaveSize = 0
                    Terrain.WaterWaveSpeed = 0
                    Terrain.WaterReflectance = 0
                    Terrain.WaterTransparency = 0
                end)
            end
            task.spawn(function()
                for _, obj in ipairs(workspace:GetDescendants()) do
                    ApplyPerfToObj(obj)
                end
            end)
            if not perfConn then
                perfConn = Track(workspace.DescendantAdded:Connect(function(obj)
                    ApplyPerfToObj(obj)
                end))
            end
        else
            if perfConn then
                pcall(function() perfConn:Disconnect() end)
                perfConn = nil
            end
            for obj, data in pairs(perfBackup) do
                if obj and obj.Parent then
                    pcall(function()
                        if data.kind == "Part" then
                            obj.Material = data.Material
                            obj.CastShadow = data.CastShadow
                            obj.Reflectance = data.Reflectance
                        elseif data.kind == "Decal" then
                            obj.Transparency = data.Transparency
                        elseif data.kind == "Effect" then
                            obj.Enabled = data.Enabled
                        end
                    end)
                end
            end
            table.clear(perfBackup)
            if perfLightBackup then
                pcall(function()
                    Lighting.GlobalShadows = perfLightBackup.GlobalShadows
                    Lighting.ShadowSoftness = perfLightBackup.ShadowSoftness
                end)
                for fx, wasOn in pairs(perfLightBackup.effects) do
                    if fx and fx.Parent then pcall(function() fx.Enabled = wasOn end) end
                end
                perfLightBackup = nil
            end
            if Terrain and perfTerrainBackup then
                pcall(function()
                    Terrain.WaterWaveSize = perfTerrainBackup.WaterWaveSize
                    Terrain.WaterWaveSpeed = perfTerrainBackup.WaterWaveSpeed
                    Terrain.WaterReflectance = perfTerrainBackup.WaterReflectance
                    Terrain.WaterTransparency = perfTerrainBackup.WaterTransparency
                end)
                perfTerrainBackup = nil
            end
        end
    end

    SettingsTab:AddToggle("Performance Mode", false, function(on)
        SetPerformanceMode(on)
    end)
    if LoadVal("toggle:Performance Mode", false) == true then
        SetPerformanceMode(true)
    end
end

SettingsTab:AddDropdownWithAction("Server Hop", { "Empty", "Random", "Populated" }, "Random", "Join", function(mode)
    task.spawn(function()
        local TeleportService = game:GetService("TeleportService")
        local HttpService = game:GetService("HttpService")
        NoxenHub:Notify("Server", "Searching " .. tostring(mode) .. " server...", 2)
        local url = "https://games.roblox.com/v1/games/" .. tostring(game.PlaceId) .. "/servers/Public?sortOrder=Asc&limit=100"
        local body = nil
        pcall(function()
            local req = (syn and syn.request) or http_request or request or (fluxus and fluxus.request)
            if req then
                local r = req({ Url = url, Method = "GET" })
                if r and r.Body then body = r.Body end
            else
                body = game:HttpGet(url)
            end
        end)
        if not body then
            NoxenHub:Notify("Server", "Failed to fetch servers", 2.5)
            return
        end
        local ok, data = pcall(function() return HttpService:JSONDecode(body) end)
        if not ok or not data or not data.data then
            NoxenHub:Notify("Server", "Invalid server list response", 2.5)
            return
        end
        local candidates = {}
        for _, srv in ipairs(data.data) do
            if srv.id and srv.id ~= game.JobId and (srv.playing or 0) < (srv.maxPlayers or 1) then
                table.insert(candidates, srv)
            end
        end
        if #candidates == 0 then
            NoxenHub:Notify("Server", "No available servers found", 2.5)
            return
        end
        local chosen = nil
        if mode == "Empty" then
            table.sort(candidates, function(a, b) return (a.playing or 0) < (b.playing or 0) end)
            chosen = candidates[1]
        elseif mode == "Populated" then
            table.sort(candidates, function(a, b) return (a.playing or 0) > (b.playing or 0) end)
            chosen = candidates[1]
        else
            chosen = candidates[math.random(1, #candidates)]
        end
        if chosen and chosen.id then
            NoxenHub:Notify("Server", "Joining server (" .. tostring(chosen.playing) .. "/" .. tostring(chosen.maxPlayers) .. ")...", 2.5)
            pcall(function()
                TeleportService:TeleportToPlaceInstance(game.PlaceId, chosen.id, LocalPlayer)
            end)
        end
    end)
end)

SettingsTab:AddButton("Rejoin Current Server", function()
    local TeleportService = game:GetService("TeleportService")
    NoxenHub:Notify("Server", "Rejoining current server...", 2.5)
    local ok = pcall(function()
        if game.JobId and game.JobId ~= "" then
            TeleportService:TeleportToPlaceInstance(game.PlaceId, game.JobId, LocalPlayer)
        else
            TeleportService:Teleport(game.PlaceId, LocalPlayer)
        end
    end)
    if not ok then
        pcall(function() TeleportService:Teleport(game.PlaceId, LocalPlayer) end)
    end
end)

SettingsTab:AddInputWithAction("Job ID...", "Join", function(jobId)
    local clean = string.gsub(tostring(jobId or ""), "^%s*(.-)%s*$", "%1")
    if clean == "" then
        NoxenHub:Notify("Server", "Enter a valid Job ID", 2.2)
        return
    end
    local TeleportService = game:GetService("TeleportService")
    NoxenHub:Notify("Server", "Joining Job ID...", 2.5)
    pcall(function()
        TeleportService:TeleportToPlaceInstance(game.PlaceId, clean, LocalPlayer)
    end)
end)

SettingsTab:AddButton("Copy Current Job ID", function()
    local jid = tostring(game.JobId or "")
    if jid == "" then
        NoxenHub:Notify("Server", "Job ID unavailable", 2.2)
        return
    end
    local fn = setclipboard or toclipboard or (Clipboard and Clipboard.set)
    if fn then
        pcall(fn, jid)
        NoxenHub:Notify("Server", "Job ID copied to clipboard!", 2.2)
    else
        NoxenHub:Notify("Server", "Clipboard not supported by executor", 2.5)
    end
end)


if type(SavedState.theme_rgb) == "table" and SavedState.theme_rgb.r then
    ApplyFullTheme(Color3.new(SavedState.theme_rgb.r, SavedState.theme_rgb.g, SavedState.theme_rgb.b), SavedState.theme_name or "White", true)
end
if SavedState.lang == "PT" then
    ApplyHubLanguage("PT")
end

NoxenHub:Notify("Noxen", "Musical Chairs script loaded!", 3)
