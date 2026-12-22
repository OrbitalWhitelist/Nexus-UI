local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")
local TextService = game:GetService("TextService")

local Library = {}
Library.Version = "3.0"

local function kp(time, value)
    return NumberSequenceKeypoint.new(time, value)
end

local function ck(time, color)
    return ColorSequenceKeypoint.new(time, color)
end

local function rgb(r, g, b)
    return Color3.fromRGB(r, g, b)
end

local Theme = {
    Background = rgb(13, 13, 14),
    Surface = rgb(21, 21, 23),
    Element = rgb(25, 25, 28),
    ElementHover = rgb(35, 35, 39),
    Accent = rgb(226, 226, 231),
    AccentLight = rgb(238, 238, 242),
    AccentDark = rgb(52, 52, 58),
    AccentDeep = rgb(190, 190, 197),
    Blue = rgb(190, 190, 197),
    Cyan = rgb(190, 190, 197),
    Pink = rgb(190, 190, 197),
    White = rgb(255, 255, 255),
    Text = rgb(242, 242, 244),
    SubText = rgb(150, 150, 158),
    Stroke = rgb(48, 48, 54),
    Success = rgb(140, 214, 172),
    Warning = rgb(230, 192, 112),
    Danger = rgb(226, 110, 122),
    Info = rgb(190, 190, 197),
}
Library.Theme = Theme

local Fonts = {Body = Enum.Font.BuilderSansMedium, Heading = Enum.Font.BuilderSansBold}
Library.Fonts = Fonts

local WHITE = Color3.new(1, 1, 1)
local PILL = UDim.new(0.5, 0)
local HOLO = ColorSequence.new(rgb(92, 92, 100), rgb(172, 172, 180))
local HOLO_SOFT = ColorSequence.new(rgb(52, 52, 58), rgb(84, 84, 92))
local CHROME = ColorSequence.new(rgb(242, 242, 244))
local TITLE_GRAD = ColorSequence.new(rgb(242, 242, 244))

local Style = Enum.EasingStyle
local Direction = Enum.EasingDirection
local active = setmetatable({}, {__mode = "k"})

local env = (typeof(getgenv) == "function" and getgenv()) or shared
env.__NovaUI = env.__NovaUI or {}

local Lucide = env.__NovaLucide
if Lucide == nil then
    local ok, result = pcall(function()
        return loadstring(game:HttpGet("https://raw.githubusercontent.com/deividcomsono/lucide-roblox-direct/refs/heads/main/source.lua"))()
    end)
    Lucide = (ok and type(result) == "table" and result.GetAsset) and result or false
    env.__NovaLucide = Lucide
end
Library.Lucide = Lucide or nil

local ALIASES = {
    close = "x", minus = "minus", plus = "plus", chevron = "chevron-down", check = "check",
    home = "house", main = "house", chart = "chart-column", stats = "chart-column",
    sliders = "sliders-horizontal", settings = "settings", user = "user", profile = "user", bolt = "zap",
}

local function safeFont(path, weight, style)
    local ok, font = pcall(function()
        return Font.new(path, weight, style)
    end)
    return ok and font or nil
end

local FACES = {}
local FONT_ENUM = {
    title = Enum.Font.BuilderSansBold,
    sub = Enum.Font.BuilderSansMedium,
    body = Enum.Font.BuilderSansMedium,
    bold = Enum.Font.BuilderSansBold,
    heading = Enum.Font.BuilderSansBold,
}

local function applyFont(label, kind)
    label.Font = FONT_ENUM[kind] or Enum.Font.Nunito
    local face = FACES[kind]
    if face then
        label.FontFace = face
    end
end

local function tween(object, props, time, style, direction)
    local map = active[object]
    if not map then
        map = {}
        active[object] = map
    end
    for property in pairs(props) do
        local old = map[property]
        if old then
            old:Cancel()
        end
    end
    local created = TweenService:Create(object, TweenInfo.new(time or 0.25, style or Style.Quint, direction or Direction.Out), props)
    for property in pairs(props) do
        map[property] = created
    end
    created:Play()
    return created
end

local function make(class, props, parent)
    local instance = Instance.new(class)
    for key, value in pairs(props) do
        instance[key] = value
    end
    if instance:IsA("GuiBase2d") then
        instance.AutoLocalize = false
    end
    if instance:IsA("GuiButton") then
        instance.Selectable = false
    end
    instance.Parent = parent
    return instance
end

local function round(parent, radius)
    local value = typeof(radius) == "UDim" and radius or UDim.new(0, radius or 12)
    return make("UICorner", {CornerRadius = value}, parent)
end

local function outline(parent, color, transparency, thickness)
    return make("UIStroke", {
        Color = color or Theme.Stroke,
        Transparency = transparency or 0.5,
        Thickness = thickness or 1,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    }, parent)
end

local function padding(parent, left, top, right, bottom)
    return make("UIPadding", {
        PaddingLeft = UDim.new(0, left),
        PaddingTop = UDim.new(0, top or left),
        PaddingRight = UDim.new(0, right or left),
        PaddingBottom = UDim.new(0, bottom or top or left),
    }, parent)
end

local function textLabel(parent, text, size, color, font, alignment)
    local label = make("TextLabel", {
        BackgroundTransparency = 1,
        Text = tostring(text),
        TextSize = math.clamp(size or 14, 8, 100),
        TextColor3 = color or Theme.Text,
        Font = Fonts.Body,
        TextXAlignment = alignment or Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Size = UDim2.fromScale(1, 1),
    }, parent)
    if type(font) == "string" then
        applyFont(label, font)
    elseif font then
        label.Font = font
    end
    return label
end

local function fire(callback, ...)
    if typeof(callback) == "function" then
        task.spawn(callback, ...)
    end
end

local function trim(text)
    return (string.gsub(tostring(text or ""), "^%s*(.-)%s*$", "%1"))
end

local function hex(color)
    return string.format("#%02x%02x%02x", math.floor(color.R * 255 + 0.5), math.floor(color.G * 255 + 0.5), math.floor(color.B * 255 + 0.5))
end

local function isPress(input)
    return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

local function isMove(input)
    return input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch
end

local function measureHeight(text, size, font, width)
    local ok, bounds = pcall(function()
        return TextService:GetTextSize(text, size, font, Vector2.new(math.max(width, 40), 10000))
    end)
    return ok and bounds.Y or size + 2
end

local function measureWidth(text, size, font)
    local ok, bounds = pcall(function()
        return TextService:GetTextSize(text, size, font, Vector2.new(1000, 100))
    end)
    return ok and bounds.X or #text * size * 0.55
end

local Spring = {}
Spring.__index = Spring

function Spring.new(position, stiffness, damping)
    return setmetatable({
        Position = position,
        Velocity = position * 0,
        Target = position,
        Stiffness = stiffness or 220,
        Damping = damping or 22,
    }, Spring)
end

function Spring:Update(dt)
    dt = math.min(dt, 1 / 30)
    local h = dt / 3
    for _ = 1, 3 do
        local acceleration = (self.Target - self.Position) * self.Stiffness - self.Velocity * self.Damping
        self.Velocity += acceleration * h
        self.Position += self.Velocity * h
    end
    return self.Position
end

function Spring:Settled()
    return (self.Target - self.Position).Magnitude < 0.1 and self.Velocity.Magnitude < 0.5
end

local FALLBACK = {
    x = {{6, 6, 18, 18}, {18, 6, 6, 18}},
    minus = {{6, 12, 18, 12}},
    plus = {{6, 12, 18, 12}, {12, 6, 12, 18}},
    ["chevron-down"] = {{7, 9, 12, 14.5}, {12, 14.5, 17, 9}},
    ["chevron-right"] = {{9, 6, 15, 12}, {15, 12, 9, 18}},
    ["arrow-right"] = {{5, 12, 19, 12}, {13, 6, 19, 12}, {19, 12, 13, 18}},
    check = {{6, 12.5, 10.5, 17}, {10.5, 17, 18, 8}},
    house = {{4, 11.5, 12, 5}, {12, 5, 20, 11.5}, {6, 10, 6, 19}, {6, 19, 18, 19}, {18, 19, 18, 10}},
    ["chart-column"] = {{7, 19, 7, 13}, {12, 19, 12, 6}, {17, 19, 17, 10}},
    ["sliders-horizontal"] = {{5, 8, 19, 8}, {5, 16, 19, 16}, {"c", 9, 8, 2.4, true}, {"c", 15, 16, 2.4, true}},
    user = {{"c", 12, 8, 3.6, false}, {5.5, 19.5, 7.5, 15.5}, {7.5, 15.5, 16.5, 15.5}, {16.5, 15.5, 18.5, 19.5}},
    zap = {{13, 4, 7, 13}, {7, 13, 12, 13}, {12, 13, 11, 20}, {11, 20, 17, 10}, {17, 10, 12, 10}, {12, 10, 13, 4}},
    lock = {{6, 11, 18, 11}, {6, 11, 6, 20}, {18, 11, 18, 20}, {6, 20, 18, 20}, {8.5, 11, 8.5, 8}, {8.5, 8, 10, 6}, {10, 6, 14, 6}, {14, 6, 15.5, 8}, {15.5, 8, 15.5, 11}},
    ["lock-open"] = {{6, 11, 18, 11}, {6, 11, 6, 20}, {18, 11, 18, 20}, {6, 20, 18, 20}, {8.5, 11, 8.5, 8}, {8.5, 8, 10, 6}, {10, 6, 14, 6}, {14, 6, 15.5, 8}},
    ["refresh-cw"] = {{"c", 12, 12, 6.5, false}, {16, 5, 17, 9}, {17, 9, 13, 9}},
    ["loader-circle"] = {{"c", 12, 12, 7, false}},
    search = {{"c", 11, 11, 5.5, false}, {15, 15, 19.5, 19.5}},
    ["triangle-alert"] = {{12, 4, 21, 19}, {21, 19, 3, 19}, {3, 19, 12, 4}, {12, 10, 12, 14}, {"c", 12, 16.5, 0.9, true}},
    info = {{"c", 12, 12, 8.5, false}, {12, 11, 12, 16}, {"c", 12, 8, 0.9, true}},
    ["circle-alert"] = {{"c", 12, 12, 8.5, false}, {12, 8, 12, 13}, {"c", 12, 16, 0.9, true}},
    ["key-round"] = {{"c", 8, 15, 3.6, false}, {10.8, 12.4, 19, 4.4}, {16, 7.5, 18.5, 10}},
    ["shopping-cart"] = {{3, 5, 6, 5}, {6, 5, 8, 15}, {8, 15, 19, 15}, {19, 15, 21, 8}, {21, 8, 7, 8}, {"c", 9.5, 19.5, 1.4, true}, {"c", 17.5, 19.5, 1.4, true}},
    crown = {{4, 18, 20, 18}, {4, 18, 3, 8}, {3, 8, 8, 12}, {8, 12, 12, 5}, {12, 5, 16, 12}, {16, 12, 21, 8}, {21, 8, 20, 18}},
    ["message-circle"] = {{"c", 12, 12, 8.5, false}},
}
FALLBACK["image-off"] = FALLBACK.x

local function drawIcon(parent, name, size, color)
    local text = tostring(name)
    local icon = {}
    local isAsset = string.find(text, "rbxassetid://", 1, true) ~= nil or tonumber(text) ~= nil
    local key = ALIASES[text] or text

    local sprite
    if not isAsset and Lucide then
        local ok, asset = pcall(Lucide.GetAsset, key)
        if ok and asset and asset.Url then
            sprite = asset
        end
    end

    if isAsset or sprite then
        local image = make("ImageLabel", {
            Name = "Icon",
            BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Size = UDim2.fromOffset(size, size),
            Image = sprite and sprite.Url or (tonumber(text) and ("rbxassetid://" .. text) or text),
            ImageRectOffset = sprite and sprite.ImageRectOffset or Vector2.zero,
            ImageRectSize = sprite and sprite.ImageRectSize or Vector2.zero,
            ImageColor3 = color,
            ScaleType = Enum.ScaleType.Fit,
        }, parent)
        icon.Holder = image
        function icon:SetColor(newColor, time)
            tween(image, {ImageColor3 = newColor}, time or 0.2)
        end
        return icon
    end

    local holder = make("Frame", {
        Name = "Icon",
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Size = UDim2.fromOffset(size, size),
    }, parent)
    local parts = {}
    local unit = size / 24
    local thickness = math.max(1.6, size / 10)
    for _, shape in ipairs(FALLBACK[key] or FALLBACK.zap) do
        if shape[1] == "c" then
            local radius = shape[4] * unit
            local circle = make("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromOffset(shape[2] * unit, shape[3] * unit),
                Size = UDim2.fromOffset(radius * 2, radius * 2),
                BackgroundColor3 = color,
                BackgroundTransparency = shape[5] and 0 or 1,
                BorderSizePixel = 0,
            }, holder)
            round(circle, PILL)
            if shape[5] then
                table.insert(parts, {circle, "BackgroundColor3"})
            else
                local ring = make("UIStroke", {Color = color, Thickness = thickness, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, circle)
                table.insert(parts, {ring, "Color"})
            end
        else
            local x1, y1, x2, y2 = shape[1] * unit, shape[2] * unit, shape[3] * unit, shape[4] * unit
            local dx, dy = x2 - x1, y2 - y1
            local line = make("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromOffset((x1 + x2) / 2, (y1 + y2) / 2),
                Size = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy) + thickness * 0.6, thickness),
                Rotation = math.deg(math.atan2(dy, dx)),
                BackgroundColor3 = color,
                BorderSizePixel = 0,
            }, holder)
            round(line, thickness / 2)
            table.insert(parts, {line, "BackgroundColor3"})
        end
    end
    icon.Holder = holder
    function icon:SetColor(newColor, time)
        for _, part in ipairs(parts) do
            tween(part[1], {[part[2]] = newColor}, time or 0.2)
        end
    end
    return icon
end

local function drawStar(parent, size, color, simple)
    local holder = make("Frame", {
        Name = "Star",
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Size = UDim2.fromOffset(size, size),
    }, parent)
    local pieces = {}
    local function arm(angle, length, thick)
        local bar = make("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(length, thick),
            Rotation = angle,
            BackgroundColor3 = color,
            BorderSizePixel = 0,
        }, holder)
        make("UIGradient", {Transparency = NumberSequence.new({kp(0, 1), kp(0.5, 0), kp(1, 1)})}, bar)
        table.insert(pieces, bar)
    end
    local thick = math.max(2, math.floor(size / 9))
    arm(0, size, thick)
    arm(90, size, thick)
    if not simple then
        arm(45, size * 0.62, math.max(1, thick - 1))
        arm(135, size * 0.62, math.max(1, thick - 1))
    end
    local core = make("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(size * 0.22, size * 0.22),
        BackgroundColor3 = WHITE,
        BorderSizePixel = 0,
        ZIndex = 2,
    }, holder)
    round(core, PILL)
    local star = {Holder = holder}
    function star:SetColor(newColor)
        for _, piece in ipairs(pieces) do
            piece.BackgroundColor3 = newColor
        end
    end
    return star
end

local function spinner(parent, size, color)
    local ring = make("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(size, size),
        BackgroundTransparency = 1,
    }, parent)
    round(ring, PILL)
    local stroke = outline(ring, color, 0, math.max(2, size / 6))
    make("UIGradient", {Transparency = NumberSequence.new({kp(0, 0), kp(0.65, 0.1), kp(0.72, 1), kp(1, 1)})}, stroke)
    local loop = TweenService:Create(ring, TweenInfo.new(0.8, Style.Linear, Direction.In, -1), {Rotation = 360})
    loop:Play()
    return ring, loop
end

local imageCache = {}
local imagePending = {}
local CACHE_DIR = "NovaUI/cache"
local PNG_SIG = "\137PNG\r\n\26\n"

local function hashString(text)
    local hash = 5381
    for index = 1, #text do
        hash = (hash * 33 + string.byte(text, index)) % 4294967296
    end
    return string.format("%08x", hash)
end

local function fileCapable()
    return typeof(writefile) == "function" and typeof(readfile) == "function" and typeof(isfile) == "function"
        and typeof(isfolder) == "function" and typeof(makefolder) == "function"
        and (typeof(getcustomasset) == "function" or typeof(getsynasset) == "function")
end

local function toAsset(path)
    return (getcustomasset or getsynasset)(path)
end

local function ensureFolders()
    for _, folder in ipairs({"NovaUI", CACHE_DIR, "NovaUI/keys"}) do
        if not isfolder(folder) then
            makefolder(folder)
        end
    end
end

local function httpGet(url)
    local ok, body = pcall(function()
        return game:HttpGet(url)
    end)
    if ok and type(body) == "string" and #body > 0 then
        return body
    end
    local requester = (typeof(request) == "function" and request) or (typeof(http_request) == "function" and http_request)
    if requester then
        local ok2, response = pcall(requester, {Url = url, Method = "GET"})
        if ok2 and type(response) == "table" and type(response.Body) == "string" and #response.Body > 0 then
            return response.Body
        end
    end
    return nil
end

local function isURL(source)
    return type(source) == "string" and string.find(source, "^https?://") ~= nil
end

local function resolveImage(source, callback)
    source = tostring(source or "")
    if source == "" then
        callback(nil)
        return
    end
    if string.find(source, "rbxassetid://", 1, true) or string.find(source, "rbxasset://", 1, true) or string.find(source, "rbxthumb://", 1, true) then
        callback(source)
        return
    end
    if tonumber(source) then
        callback("rbxassetid://" .. source)
        return
    end
    if not isURL(source) then
        callback(source)
        return
    end
    if imageCache[source] then
        callback(imageCache[source])
        return
    end
    if imagePending[source] then
        table.insert(imagePending[source], callback)
        return
    end
    if not fileCapable() then
        callback(nil)
        return
    end
    imagePending[source] = {callback}
    task.spawn(function()
        local result
        pcall(function()
            ensureFolders()
            local extension = string.match(string.lower(source), "%.(%w+)$")
            if extension ~= "png" and extension ~= "jpg" and extension ~= "jpeg" then
                extension = "png"
            end
            local path = CACHE_DIR .. "/" .. hashString(source) .. "." .. extension
            if not isfile(path) then
                local body = httpGet(source)
                if not body then
                    return
                end
                writefile(path, body)
            end
            result = toAsset(path)
        end)
        if result then
            imageCache[source] = result
        end
        local waiting = imagePending[source]
        imagePending[source] = nil
        for _, waiter in ipairs(waiting) do
            task.spawn(waiter, result)
        end
    end)
end
Library.LoadImage = resolveImage

local function imageView(parent, source, props)
    props = props or {}
    local object = {}
    local view = make("ImageLabel", {
        Name = "Image",
        BackgroundColor3 = Theme.Surface,
        BorderSizePixel = 0,
        Image = "",
        ImageTransparency = 1,
        ScaleType = props.ScaleType or Enum.ScaleType.Crop,
        Size = props.Size or UDim2.fromScale(1, 1),
        Position = props.Position or UDim2.new(),
        AnchorPoint = props.AnchorPoint or Vector2.zero,
        ZIndex = props.ZIndex or 1,
    }, parent)
    if props.Radius then
        round(view, props.Radius)
    end
    local token = 0
    local loop, sheen, fallback

    local function clearPlaceholder()
        if loop then
            loop:Cancel()
            loop = nil
        end
        if sheen then
            sheen:Destroy()
            sheen = nil
        end
        if fallback then
            fallback.Holder:Destroy()
            fallback = nil
        end
    end

    local function load(newSource)
        token += 1
        local mine = token
        clearPlaceholder()
        if type(newSource) == "string" and imageCache[newSource] then
            view.Image = imageCache[newSource]
            view.ImageTransparency = props.Transparency or 0
            return
        end
        view.Image = ""
        view.ImageTransparency = 1
        sheen = make("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, BorderSizePixel = 0, ZIndex = view.ZIndex}, view)
        if props.Radius then
            round(sheen, props.Radius)
        end
        local gradient = make("UIGradient", {Transparency = NumberSequence.new({kp(0, 1), kp(0.5, 0.88), kp(1, 1)}), Offset = Vector2.new(-1, 0)}, sheen)
        loop = TweenService:Create(gradient, TweenInfo.new(1.1, Style.Linear, Direction.Out, -1), {Offset = Vector2.new(1, 0)})
        loop:Play()
        resolveImage(newSource, function(asset)
            if mine ~= token or not view.Parent then
                return
            end
            clearPlaceholder()
            if asset then
                view.Image = asset
                tween(view, {ImageTransparency = props.Transparency or 0}, 0.45)
                fire(props.OnLoad, asset)
            else
                fallback = drawIcon(view, "image-off", 20, Theme.SubText)
                fallback.Holder.Position = UDim2.fromScale(0.5, 0.5)
                fire(props.OnFail)
            end
        end)
    end

    object.View = view
    function object:Set(newSource)
        load(newSource)
    end
    load(source)
    return object
end

local frameStart = os.clock()
local function slice()
    if os.clock() - frameStart > 0.01 then
        task.wait()
        frameStart = os.clock()
    end
end

local function u32(text, position)
    local a, b, c, d = string.byte(text, position, position + 3)
    return ((a * 256 + b) * 256 + c) * 256 + d
end

local function be32(number)
    return string.char(bit32.band(bit32.rshift(number, 24), 255), bit32.band(bit32.rshift(number, 16), 255), bit32.band(bit32.rshift(number, 8), 255), bit32.band(number, 255))
end

local LBASE = {3, 4, 5, 6, 7, 8, 9, 10, 11, 13, 15, 17, 19, 23, 27, 31, 35, 43, 51, 59, 67, 83, 99, 115, 131, 163, 195, 227, 258}
local LEXT = {0, 0, 0, 0, 0, 0, 0, 0, 1, 1, 1, 1, 2, 2, 2, 2, 3, 3, 3, 3, 4, 4, 4, 4, 5, 5, 5, 5, 0}
local DBASE = {1, 2, 3, 4, 5, 7, 9, 13, 17, 25, 33, 49, 65, 97, 129, 193, 257, 385, 513, 769, 1025, 1537, 2049, 3073, 4097, 6145, 8193, 12289, 16385, 24577}
local DEXT = {0, 0, 0, 0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 5, 6, 6, 7, 7, 8, 8, 9, 9, 10, 10, 11, 11, 12, 12, 13, 13}
local ORDER = {16, 17, 18, 0, 8, 7, 9, 6, 10, 5, 11, 4, 12, 3, 13, 2, 14, 1, 15}

local function huffman(lengths, n)
    local count = {}
    for index = 0, 15 do
        count[index] = 0
    end
    for index = 1, n do
        count[lengths[index]] += 1
    end
    local left = 1
    for len = 1, 15 do
        left = left * 2 - count[len]
        if left < 0 then
            error("oversubscribed code")
        end
    end
    local offsets = {[1] = 0}
    for len = 1, 14 do
        offsets[len + 1] = offsets[len] + count[len]
    end
    local symbol = {}
    for index = 1, n do
        local len = lengths[index]
        if len ~= 0 then
            symbol[offsets[len]] = index - 1
            offsets[len] += 1
        end
    end
    return {count = count, symbol = symbol}
end

local fixedLit, fixedDist

local function inflate(data, startPos, outSize)
    local out = buffer.create(outSize)
    local outLen = 0
    local pos = startPos
    local bitBuf, bitCnt = 0, 0
    local byte = string.byte
    local band, bor, lshift, rshift = bit32.band, bit32.bor, bit32.lshift, bit32.rshift
    local writeu8, readu8 = buffer.writeu8, buffer.readu8
    local done = 0

    local function bits(need)
        local value = bitBuf
        while bitCnt < need do
            value = bor(value, lshift(byte(data, pos), bitCnt))
            pos += 1
            bitCnt += 8
        end
        bitBuf = rshift(value, need)
        bitCnt -= need
        return band(value, lshift(1, need) - 1)
    end

    local function decode(tableData)
        local count, symbol = tableData.count, tableData.symbol
        local code, first, index = 0, 0, 0
        for len = 1, 15 do
            if bitCnt == 0 then
                bitBuf = byte(data, pos)
                pos += 1
                bitCnt = 8
            end
            code = bor(code, band(bitBuf, 1))
            bitBuf = rshift(bitBuf, 1)
            bitCnt -= 1
            local c = count[len]
            if code - c < first then
                return symbol[index + (code - first)]
            end
            index += c
            first = (first + c) * 2
            code = code * 2
        end
        error("bad huffman code")
    end

    local function codes(lit, dist)
        while true do
            local sym = decode(lit)
            if sym < 256 then
                writeu8(out, outLen, sym)
                outLen += 1
            elseif sym == 256 then
                return
            else
                sym -= 257
                local length = LBASE[sym + 1] + bits(LEXT[sym + 1])
                local dsym = decode(dist)
                local distance = DBASE[dsym + 1] + bits(DEXT[dsym + 1])
                for _ = 1, length do
                    writeu8(out, outLen, readu8(out, outLen - distance))
                    outLen += 1
                end
            end
            done += 1
            if done % 60000 == 0 then
                slice()
            end
        end
    end

    repeat
        local last = bits(1)
        local kind = bits(2)
        if kind == 0 then
            bitBuf, bitCnt = 0, 0
            local len = byte(data, pos) + byte(data, pos + 1) * 256
            pos += 4
            for _ = 1, len do
                writeu8(out, outLen, byte(data, pos))
                outLen += 1
                pos += 1
            end
        elseif kind == 1 then
            if not fixedLit then
                local lengths = {}
                for index = 1, 288 do
                    lengths[index] = index <= 144 and 8 or (index <= 256 and 9 or (index <= 280 and 7 or 8))
                end
                fixedLit = huffman(lengths, 288)
                local distLengths = {}
                for index = 1, 30 do
                    distLengths[index] = 5
                end
                fixedDist = huffman(distLengths, 30)
            end
            codes(fixedLit, fixedDist)
        elseif kind == 2 then
            local nlen = bits(5) + 257
            local ndist = bits(5) + 1
            local ncode = bits(4) + 4
            local lengths = {}
            for index = 1, 19 do
                lengths[index] = 0
            end
            for index = 1, ncode do
                lengths[ORDER[index] + 1] = bits(3)
            end
            local lencode = huffman(lengths, 19)
            local all = {}
            local index = 0
            while index < nlen + ndist do
                local sym = decode(lencode)
                if sym < 16 then
                    index += 1
                    all[index] = sym
                else
                    local value, repeatCount = 0, 0
                    if sym == 16 then
                        value = all[index]
                        repeatCount = 3 + bits(2)
                    elseif sym == 17 then
                        repeatCount = 3 + bits(3)
                    else
                        repeatCount = 11 + bits(7)
                    end
                    for _ = 1, repeatCount do
                        index += 1
                        all[index] = value
                    end
                end
            end
            local litLengths, distLengths = {}, {}
            for i = 1, nlen do
                litLengths[i] = all[i]
            end
            for i = 1, ndist do
                distLengths[i] = all[nlen + i]
            end
            codes(huffman(litLengths, nlen), huffman(distLengths, ndist))
        else
            error("bad block type")
        end
    until last == 1
    return out
end

local PNG_BPP = {[0] = 1, [2] = 3, [3] = 1, [4] = 2, [6] = 4}

local function decodePng(data, maxPixels, maxDim)
    if string.sub(data, 1, 8) ~= PNG_SIG then
        error("not a png")
    end
    local pos = 9
    local width, height, depth, ctype, interlace
    local idat, palette, trns = {}, nil, nil
    while pos < #data do
        local length = u32(data, pos)
        local kind = string.sub(data, pos + 4, pos + 7)
        if kind == "IHDR" then
            width = u32(data, pos + 8)
            height = u32(data, pos + 12)
            depth = string.byte(data, pos + 16)
            ctype = string.byte(data, pos + 17)
            interlace = string.byte(data, pos + 20)
        elseif kind == "PLTE" then
            palette = string.sub(data, pos + 8, pos + 7 + length)
        elseif kind == "tRNS" then
            trns = string.sub(data, pos + 8, pos + 7 + length)
        elseif kind == "IDAT" then
            table.insert(idat, string.sub(data, pos + 8, pos + 7 + length))
        elseif kind == "IEND" then
            break
        end
        pos += 12 + length
    end
    assert(width and height, "bad png header")
    assert(depth == 8 and interlace == 0 and PNG_BPP[ctype], "unsupported png format")
    assert(width * height <= maxPixels, "image too large")
    local bpp = PNG_BPP[ctype]
    local stride = width * bpp
    local raw = inflate(table.concat(idat), 3, height * (stride + 1))
    local readu8, writeu8 = buffer.readu8, buffer.writeu8

    for y = 0, height - 1 do
        local base = y * (stride + 1)
        local filter = readu8(raw, base)
        if filter ~= 0 then
            local rowStart = base + 1
            local prevStart = rowStart - (stride + 1)
            for x = 0, stride - 1 do
                local current = readu8(raw, rowStart + x)
                local a = x >= bpp and readu8(raw, rowStart + x - bpp) or 0
                local b = y > 0 and readu8(raw, prevStart + x) or 0
                local value
                if filter == 1 then
                    value = current + a
                elseif filter == 2 then
                    value = current + b
                elseif filter == 3 then
                    value = current + math.floor((a + b) / 2)
                elseif filter == 4 then
                    local c = (y > 0 and x >= bpp) and readu8(raw, prevStart + x - bpp) or 0
                    local p = a + b - c
                    local pa, pb, pc = math.abs(p - a), math.abs(p - b), math.abs(p - c)
                    local predictor
                    if pa <= pb and pa <= pc then
                        predictor = a
                    elseif pb <= pc then
                        predictor = b
                    else
                        predictor = c
                    end
                    value = current + predictor
                else
                    error("bad filter")
                end
                writeu8(raw, rowStart + x, value % 256)
            end
        end
        slice()
    end

    local function pixel(x, y)
        local offset = y * (stride + 1) + 1 + x * bpp
        if ctype == 6 then
            return readu8(raw, offset), readu8(raw, offset + 1), readu8(raw, offset + 2), readu8(raw, offset + 3)
        elseif ctype == 2 then
            return readu8(raw, offset), readu8(raw, offset + 1), readu8(raw, offset + 2), 255
        elseif ctype == 0 then
            local gray = readu8(raw, offset)
            return gray, gray, gray, 255
        elseif ctype == 4 then
            local gray = readu8(raw, offset)
            return gray, gray, gray, readu8(raw, offset + 1)
        end
        local index = readu8(raw, offset)
        local r, g, b = string.byte(palette, index * 3 + 1, index * 3 + 3)
        local a = trns and string.byte(trns, index + 1) or 255
        return r, g, b, a
    end

    local factor = math.max(1, math.floor(math.max(width, height) / maxDim))
    local ow, oh = math.floor(width / factor), math.floor(height / factor)
    local img = buffer.create(ow * oh * 4)
    local area = factor * factor
    local out = 0
    for oy = 0, oh - 1 do
        for ox = 0, ow - 1 do
            local sr, sg, sb, sa = 0, 0, 0, 0
            for dy = 0, factor - 1 do
                for dx = 0, factor - 1 do
                    local r, g, b, a = pixel(ox * factor + dx, oy * factor + dy)
                    sr += r
                    sg += g
                    sb += b
                    sa += a
                end
            end
            writeu8(img, out, math.floor(sr / area))
            writeu8(img, out + 1, math.floor(sg / area))
            writeu8(img, out + 2, math.floor(sb / area))
            writeu8(img, out + 3, math.floor(sa / area))
            out += 4
        end
        slice()
    end
    local hasAlpha = ctype == 4 or ctype == 6 or (ctype == 3 and trns ~= nil)
    return img, ow, oh, hasAlpha
end

local function removeBackground(img, w, h, opts, hasAlpha)
    local readu8, writeu8 = buffer.readu8, buffer.writeu8
    local tolerance = opts.Tolerance or 40
    local feather = math.max(opts.Feather or 28, 1)

    local br, bg, bb
    if typeof(opts.Color) == "Color3" then
        br, bg, bb = opts.Color.R * 255, opts.Color.G * 255, opts.Color.B * 255
    else
        local step = math.max(1, math.floor((w + h) / 160))
        local samples, transparent = 0, 0
        local buckets = {}
        local function sample(x, y)
            local o = (y * w + x) * 4
            local r, g, b, a = readu8(img, o), readu8(img, o + 1), readu8(img, o + 2), readu8(img, o + 3)
            samples += 1
            if a < 16 then
                transparent += 1
                return
            end
            local key = math.floor(r / 16) * 256 + math.floor(g / 16) * 16 + math.floor(b / 16)
            local bucket = buckets[key]
            if not bucket then
                bucket = {0, 0, 0, 0}
                buckets[key] = bucket
            end
            bucket[1] += 1
            bucket[2] += r
            bucket[3] += g
            bucket[4] += b
        end
        for x = 0, w - 1, step do
            sample(x, 0)
            sample(x, h - 1)
        end
        for y = 0, h - 1, step do
            sample(0, y)
            sample(w - 1, y)
        end
        if hasAlpha and transparent / samples > 0.6 then
            return nil, "already transparent"
        end
        local best
        for _, bucket in pairs(buckets) do
            if not best or bucket[1] > best[1] then
                best = bucket
            end
        end
        if not best then
            return nil, "no background found"
        end
        br, bg, bb = best[2] / best[1], best[3] / best[1], best[4] / best[1]
    end

    local function distance(index)
        local o = index * 4
        if readu8(img, o + 3) < 16 then
            return 0
        end
        return math.max(math.abs(readu8(img, o) - br), math.abs(readu8(img, o + 1) - bg), math.abs(readu8(img, o + 2) - bb))
    end

    local mark = buffer.create(w * h)
    local queue = {}
    local head, tail = 1, 0
    local function push(index)
        if readu8(mark, index) == 0 and distance(index) <= tolerance then
            writeu8(mark, index, 1)
            tail += 1
            queue[tail] = index
        end
    end
    for x = 0, w - 1 do
        push(x)
        push((h - 1) * w + x)
    end
    for y = 0, h - 1 do
        push(y * w)
        push(y * w + w - 1)
    end
    while head <= tail do
        local index = queue[head]
        head += 1
        local x = index % w
        local y = (index - x) / w
        if x > 0 then push(index - 1) end
        if x < w - 1 then push(index + 1) end
        if y > 0 then push(index - w) end
        if y < h - 1 then push(index + w) end
        if head % 20000 == 0 then
            slice()
        end
    end

    local minX, minY, maxX, maxY = w, h, -1, -1
    for index = 0, w * h - 1 do
        local o = index * 4
        local x = index % w
        local y = (index - x) / w
        if readu8(mark, index) == 1 then
            writeu8(img, o + 3, 0)
        else
            local edge = (x > 0 and readu8(mark, index - 1) == 1) or (x < w - 1 and readu8(mark, index + 1) == 1)
                or (y > 0 and readu8(mark, index - w) == 1) or (y < h - 1 and readu8(mark, index + w) == 1)
            if edge then
                local alpha = math.clamp((distance(index) - tolerance) / feather, 0, 1)
                if alpha < 1 then
                    for channel = 0, 2 do
                        local value = readu8(img, o + channel)
                        local background = channel == 0 and br or (channel == 1 and bg or bb)
                        if alpha > 0.05 then
                            value = math.clamp((value - background * (1 - alpha)) / alpha, 0, 255)
                        end
                        writeu8(img, o + channel, math.floor(value + 0.5))
                    end
                    writeu8(img, o + 3, math.floor(alpha * readu8(img, o + 3)))
                end
            end
            if readu8(img, o + 3) > 12 then
                if x < minX then minX = x end
                if x > maxX then maxX = x end
                if y < minY then minY = y end
                if y > maxY then maxY = y end
            end
        end
        if index % 40000 == 0 then
            slice()
        end
    end
    if maxX < 0 then
        return nil, "nothing left after removal"
    end

    local x0, y0 = math.max(minX - 2, 0), math.max(minY - 2, 0)
    local x1, y1 = math.min(maxX + 2, w - 1), math.min(maxY + 2, h - 1)
    local nw, nh = x1 - x0 + 1, y1 - y0 + 1
    if nw == w and nh == h then
        return img, w, h
    end
    local cropped = buffer.create(nw * nh * 4)
    for y = 0, nh - 1 do
        buffer.copy(cropped, y * nw * 4, img, ((y0 + y) * w + x0) * 4, nw * 4)
    end
    return cropped, nw, nh
end

local crcTable
local function crc32(text)
    if not crcTable then
        crcTable = {}
        for n = 0, 255 do
            local c = n
            for _ = 1, 8 do
                if bit32.band(c, 1) == 1 then
                    c = bit32.bxor(0xEDB88320, bit32.rshift(c, 1))
                else
                    c = bit32.rshift(c, 1)
                end
            end
            crcTable[n] = c
        end
    end
    local c = 0xFFFFFFFF
    local byte = string.byte
    for index = 1, #text do
        c = bit32.bxor(crcTable[bit32.band(bit32.bxor(c, byte(text, index)), 255)], bit32.rshift(c, 8))
        if index % 120000 == 0 then
            slice()
        end
    end
    return bit32.bxor(c, 0xFFFFFFFF)
end

local function encodePng(img, w, h)
    local rowBytes = w * 4
    local total = h * (rowBytes + 1)
    local raw = buffer.create(total)
    for y = 0, h - 1 do
        buffer.copy(raw, y * (rowBytes + 1) + 1, img, y * rowBytes, rowBytes)
    end
    local a, b = 1, 0
    for index = 0, total - 1 do
        a += buffer.readu8(raw, index)
        b += a
        if index % 4000 == 3999 then
            a %= 65521
            b %= 65521
        end
        if index % 150000 == 0 then
            slice()
        end
    end
    a %= 65521
    b %= 65521
    local parts = {"\120\1"}
    local position = 0
    while position < total do
        local length = math.min(65535, total - position)
        local final = (position + length >= total) and 1 or 0
        local inverse = 65535 - length
        table.insert(parts, string.char(final, length % 256, math.floor(length / 256), inverse % 256, math.floor(inverse / 256)))
        table.insert(parts, buffer.readstring(raw, position, length))
        position += length
    end
    table.insert(parts, be32(b * 65536 + a))
    local idat = table.concat(parts)
    local function chunk(kind, data)
        return be32(#data) .. kind .. data .. be32(crc32(kind .. data))
    end
    return PNG_SIG .. chunk("IHDR", be32(w) .. be32(h) .. "\8\6\0\0\0") .. chunk("IDAT", idat) .. chunk("IEND", "")
end

local function processPng(bytes, opts)
    local img, w, h, hasAlpha = decodePng(bytes, opts.MaxPixels or 1100000, opts.MaxSize or 384)
    local cleaned, nw, nh = removeBackground(img, w, h, opts, hasAlpha)
    if not cleaned then
        return nil, nw
    end
    return encodePng(cleaned, nw, nh)
end

local function cutout(source, opts, callback)
    opts = opts or {}
    source = tostring(source or "")
    if not fileCapable() or (not isURL(source) and not (typeof(isfile) == "function" and isfile(source))) then
        resolveImage(source, function(asset)
            callback(asset, asset and "passthrough" or "failed")
        end)
        return
    end
    task.spawn(function()
        local asset, info = nil, "failed"
        local ok, failure = pcall(function()
            ensureFolders()
            local signature = table.concat({source, tostring(opts.Tolerance), tostring(opts.Feather), tostring(opts.MaxSize), tostring(opts.Color)}, "|")
            local key = hashString(signature)
            local cutPath = CACHE_DIR .. "/cut_" .. key .. ".png"
            if isfile(cutPath) then
                asset = toAsset(cutPath)
                info = "cutout"
                return
            end
            local bytes
            if isURL(source) then
                bytes = httpGet(source)
                if bytes and string.sub(bytes, 1, 8) ~= PNG_SIG and string.find(source, "imgur") then
                    local alternative = string.gsub(source, "%.jpe?g", ".png")
                    if alternative ~= source then
                        local converted = httpGet(alternative)
                        if converted and string.sub(converted, 1, 8) == PNG_SIG then
                            bytes = converted
                        end
                    end
                end
            else
                bytes = readfile(source)
            end
            if not bytes then
                return
            end
            if string.sub(bytes, 1, 8) == PNG_SIG then
                local processed, result, reason = pcall(processPng, bytes, opts)
                if processed and type(result) == "string" then
                    writefile(cutPath, result)
                    asset = toAsset(cutPath)
                    info = "cutout"
                    return
                end
                local rawPath = CACHE_DIR .. "/raw_" .. key .. ".png"
                writefile(rawPath, bytes)
                asset = toAsset(rawPath)
                info = processed and ("kept original (" .. tostring(reason) .. ")") or ("kept original (" .. tostring(result) .. ")")
            else
                local rawPath = CACHE_DIR .. "/raw_" .. key .. ".jpg"
                writefile(rawPath, bytes)
                asset = toAsset(rawPath)
                info = "kept original (not a png, use a png link for background removal)"
            end
        end)
        if not ok then
            info = "failed: " .. tostring(failure)
        end
        callback(asset, info)
    end)
end
Library.Cutout = cutout

local function loadPicture(spec, callback)
    if type(spec) == "string" then
        spec = {Image = spec}
    end
    if type(spec) ~= "table" or not spec.Image then
        callback(nil, "none")
        return
    end
    if spec.RemoveBackground ~= false then
        cutout(spec.Image, spec, callback)
    else
        resolveImage(spec.Image, function(asset)
            callback(asset, asset and "image" or "failed")
        end)
    end
end

local function preload(list, timeout)
    local pending = 0
    for _, source in ipairs(list) do
        if type(source) == "string" and source ~= "" then
            pending += 1
            resolveImage(source, function()
                pending -= 1
            end)
        end
    end
    local deadline = os.clock() + (timeout or 10)
    while pending > 0 and os.clock() < deadline do
        task.wait(0.05)
    end
end
Library.Preload = preload

local SHINE = NumberSequence.new({kp(0, 1), kp(0.38, 1), kp(0.5, 0), kp(0.62, 1), kp(1, 1)})

local function textShine(label, color)
    local overlay, gradient
    local shine = {}
    function shine:Play(duration)
        if not label.Parent then
            return
        end
        if not overlay then
            overlay = make("TextLabel", {
                Name = "Shine",
                Visible = false,
                BackgroundTransparency = 1,
                Text = label.Text,
                TextSize = label.TextSize,
                FontFace = label.FontFace,
                TextColor3 = color or Theme.White,
                TextXAlignment = label.TextXAlignment,
                TextTruncate = label.TextTruncate,
                RichText = label.RichText,
                Size = UDim2.fromScale(1, 1),
                ZIndex = label.ZIndex + 1,
            }, label)
            gradient = make("UIGradient", {Transparency = SHINE, Offset = Vector2.new(-1, 0)}, overlay)
            label:GetPropertyChangedSignal("Text"):Connect(function()
                overlay.Text = label.Text
            end)
        end
        overlay.Visible = true
        gradient.Offset = Vector2.new(-1, 0)
        local played = tween(gradient, {Offset = Vector2.new(1, 0)}, duration or 0.8, Style.Quad, Direction.InOut)
        played.Completed:Connect(function(state)
            if state == Enum.PlaybackState.Completed then
                overlay.Visible = false
            end
        end)
    end
    return shine
end

local function captionRow(parent, name, iconName, rightInset, description, rowWidth)
    local x = 18
    local icon
    if iconName then
        icon = drawIcon(parent, iconName, 18, Theme.SubText)
        icon.Holder.Position = UDim2.new(0, 27, 0.5, 0)
        x = 46
    end
    local label = textLabel(parent, name, 14, Theme.Text)
    label.Position = UDim2.fromOffset(x, 0)
    label.Size = UDim2.new(1, -(x + rightInset), 1, 0)
    local shine = textShine(label)
    local height = 46
    local descLabel
    if description and description ~= "" then
        local available = (rowWidth or 360) - x - rightInset
        local descHeight = math.ceil(measureHeight(description, 12, Fonts.Body, available))
        label.Position = UDim2.fromOffset(x, 8)
        label.Size = UDim2.new(1, -(x + rightInset), 0, 18)
        descLabel = textLabel(parent, description, 12, Theme.SubText)
        descLabel.TextWrapped = true
        descLabel.TextTruncate = Enum.TextTruncate.None
        descLabel.TextYAlignment = Enum.TextYAlignment.Top
        descLabel.Position = UDim2.fromOffset(x, 27)
        descLabel.Size = UDim2.new(1, -(x + rightInset), 0, descHeight)
        height = math.max(46, 27 + descHeight + 10)
    end
    return label, icon, shine, height, descLabel
end

local function toastStyle(kind)
    local map = {
        Success = {Theme.Success, "check"},
        Warning = {Theme.Warning, "triangle-alert"},
        Error = {Theme.Danger, "x"},
        Info = {Theme.Info, "info"},
        Loading = {Theme.AccentLight, "loader-circle"},
    }
    local entry = map[kind] or {Theme.Accent, "zap"}
    return entry[1], entry[2]
end

local function containers()
    local list = {}
    local getters = {
        function() return gethui() end,
        function() return game:GetService("CoreGui") end,
        function()
            local localPlayer = Players.LocalPlayer
            return localPlayer and localPlayer:FindFirstChildOfClass("PlayerGui")
        end,
    }
    for _, getter in ipairs(getters) do
        local ok, target = pcall(getter)
        if ok and target then
            table.insert(list, target)
        end
    end
    return list
end

local function mountGui(gui)
    pcall(function()
        if syn and syn.protect_gui then
            syn.protect_gui(gui)
        elseif protect_gui then
            protect_gui(gui)
        end
    end)
    for _, container in ipairs(containers()) do
        if pcall(function() gui.Parent = container end) and gui.Parent then
            return
        end
    end
    gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
end

local function keyPath(name)
    return "NovaUI/keys/" .. hashString(name) .. ".txt"
end

local function readSaved(name)
    if typeof(isfile) ~= "function" or typeof(readfile) ~= "function" then
        return nil
    end
    local ok, value = pcall(function()
        local path = keyPath(name)
        if isfile(path) then
            return readfile(path)
        end
    end)
    if ok and type(value) == "string" and trim(value) ~= "" then
        return trim(value)
    end
    return nil
end

local function writeSaved(name, key)
    pcall(function()
        ensureFolders()
        writefile(keyPath(name), key)
    end)
end

local function hardwareId()
    local ok, id = pcall(function()
        return game:GetService("RbxAnalyticsService"):GetClientId()
    end)
    return ok and tostring(id) or ""
end


local function bubble(parent, o)
    o = o or {}
    local class = o.Class or "Frame"
    local body = make(class, {
        Name = o.Name or "Bubble",
        AnchorPoint = o.AnchorPoint or Vector2.zero,
        Position = o.Position or UDim2.new(),
        Size = o.Size or UDim2.fromScale(1, 1),
        BackgroundColor3 = WHITE,
        BackgroundTransparency = o.Alpha or 0.15,
        BorderSizePixel = 0,
        ZIndex = o.ZIndex or 1,
        ClipsDescendants = o.Clip == true,
        LayoutOrder = o.LayoutOrder or 0,
        Visible = o.Visible ~= false,
    }, parent)
    if class == "TextButton" then
        body.Text = ""
        body.AutoButtonColor = false
    end
    round(body, o.Radius or PILL)
    local tint = o.Tint or Theme.Element
    make("UIGradient", {
        Color = o.Gradient or ColorSequence.new(tint),
        Rotation = o.Rotation or 90,
    }, body)
    local rim = outline(body, rgb(120, 120, 128), o.RimTransparency or 0.7, o.RimThickness or 1)
    if o.HoloRim then
        make("UIGradient", {Color = HOLO, Rotation = 25}, rim)
    elseif o.RimGlow then
        make("UIGradient", {
            Color = ColorSequence.new(WHITE, Theme.AccentLight),
            Transparency = NumberSequence.new({kp(0, 0.9), kp(0.55, 0.78), kp(1, 0.4)}),
            Rotation = 90,
        }, rim)
    end
    if o.Gloss == true then
        local gloss = make("Frame", {
            Name = "Gloss",
            Position = UDim2.new(0, 7, 0, 2),
            Size = o.GlossPixels and UDim2.new(1, -14, 0, o.GlossPixels) or UDim2.new(1, -14, o.GlossHeight or 0.44, 0),
            BackgroundColor3 = WHITE,
            BorderSizePixel = 0,
            ZIndex = 0,
            Active = false,
        }, body)
        round(gloss, PILL)
        make("UIGradient", {Transparency = NumberSequence.new({kp(0, o.GlossAlpha or 0.92), kp(1, 1)}), Rotation = 90}, gloss)
    end
    return body, rim
end

local function sphere(parent, o)
    local zindex = o.ZIndex or 2
    local body = make("Frame", {
        Name = o.Name or "Sphere",
        AnchorPoint = o.AnchorPoint or Vector2.zero,
        Position = o.Position or UDim2.new(),
        Size = o.Size,
        BackgroundColor3 = WHITE,
        BorderSizePixel = 0,
        ZIndex = zindex,
    }, parent)
    round(body, PILL)
    make("UIGradient", {Color = o.Gradient or ColorSequence.new(WHITE), Rotation = 65}, body)
    outline(body, o.Rim or WHITE, 0.7, o.RimThickness or 1.25)
    if o.Spec then
        local spec = make("Frame", {
            Position = UDim2.fromScale(0.2, 0.12),
            Size = UDim2.fromScale(0.38, 0.22),
            BackgroundColor3 = WHITE,
            BackgroundTransparency = 0.3,
            BorderSizePixel = 0,
            Rotation = -24,
            ZIndex = zindex + 1,
        }, body)
        round(spec, PILL)
    end
    return body
end

local function fadeProperties(root, duration)
    local info = TweenInfo.new(duration, Style.Quad, Direction.In)
    local function fade(instance, property)
        TweenService:Create(instance, info, {[property] = 1}):Play()
    end
    local function consider(instance)
        if instance:IsA("GuiObject") then
            if not instance.Visible then
                return
            end
            if instance.BackgroundTransparency < 1 then
                fade(instance, "BackgroundTransparency")
            end
            if instance:IsA("TextLabel") or instance:IsA("TextButton") or instance:IsA("TextBox") then
                if instance.TextTransparency < 1 then
                    fade(instance, "TextTransparency")
                end
            elseif instance:IsA("ImageLabel") or instance:IsA("ImageButton") then
                if instance.ImageTransparency < 1 then
                    fade(instance, "ImageTransparency")
                end
            elseif instance:IsA("ScrollingFrame") then
                if instance.ScrollBarImageTransparency < 1 then
                    fade(instance, "ScrollBarImageTransparency")
                end
            end
        elseif instance:IsA("UIStroke") then
            if instance.Transparency < 1 then
                fade(instance, "Transparency")
            end
        end
    end
    consider(root)
    for _, descendant in ipairs(root:GetDescendants()) do
        consider(descendant)
    end
end

local function quickClose(target, scaleObject, opts, done)
    opts = opts or {}
    local duration = 0.24
    fadeProperties(target, duration)
    tween(scaleObject, {Scale = 0.96}, duration, Style.Quad, Direction.In)
    if opts.Drop then
        tween(target, {Position = target.Position + UDim2.fromOffset(0, opts.Drop)}, duration, Style.Quad, Direction.In)
    end
    task.delay(duration + 0.02, function()
        if done then
            done()
        end
    end)
end
Library.Close = quickClose

local function bubbleButton(parent, o, link)
    local height = o.Size.Y.Offset
    local primary = o.Primary == true
    local root = make("Frame", {
        Name = o.Name or "BubbleButton",
        AnchorPoint = o.AnchorPoint or Vector2.zero,
        Position = o.Position or UDim2.new(),
        Size = o.Size,
        BackgroundTransparency = 1,
    }, parent)
    local glow = make("Frame", {Visible = false, Size = UDim2.new(), BackgroundTransparency = 1}, root)
    local scale = make("UIScale", {Scale = 1}, root)
    local body, rim = bubble(root, {
        Class = "TextButton",
        Name = "Body",
        Radius = UDim.new(0, 10),
        Tint = Theme.Element,
        Gradient = primary and ColorSequence.new(rgb(236, 236, 240))
            or ColorSequence.new(rgb(25, 25, 28)),
        Rotation = primary and 0 or 90,
        Alpha = primary and 0 or 0.04,
        RimTransparency = primary and 0.55 or 0.8,
        HoloRim = false,
        RimGlow = not primary,
        GlossHeight = 0.46,
        GlossAlpha = primary and 0.84 or 0.94,
    })

    local sheen = make("Frame", {Visible = false, Size = UDim2.fromScale(1, 1), BackgroundColor3 = WHITE, BorderSizePixel = 0, ZIndex = 0}, body)
    round(sheen, 10)
    local sheenGradient = make("UIGradient", {
        Rotation = 18,
        Offset = Vector2.new(-1, 0),
        Transparency = NumberSequence.new({kp(0, 1), kp(0.4, 1), kp(0.5, 0.78), kp(0.6, 1), kp(1, 1)}),
    }, sheen)

    local leftPad = 0
    if o.Tile ~= false and (o.Icon or o.IconImage or o.IconAsset) then
        local tileSize = height - 16
        local tile = sphere(body, {
            Position = UDim2.fromOffset(8, 8),
            Size = UDim2.fromOffset(tileSize, tileSize),
            Gradient = primary and ColorSequence.new(rgb(236, 236, 240)) or ColorSequence.new(rgb(190, 190, 197)),
            ZIndex = 3,
        })
        local iconSize = math.floor(tileSize * 0.58)
        local iconHolder = make("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.56),
            Size = UDim2.fromOffset(iconSize, iconSize),
            BackgroundTransparency = 1,
            ZIndex = 6,
        }, tile)
        local function fallbackIcon()
            local fallback = drawIcon(iconHolder, o.Icon or "message-circle", iconSize, WHITE)
            fallback.Holder.Position = UDim2.fromScale(0.5, 0.5)
            fallback.Holder.ZIndex = 6
        end
        if o.IconAsset then
            make("ImageLabel", {BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ScaleType = Enum.ScaleType.Fit, Image = o.IconAsset, ZIndex = 6}, iconHolder)
        elseif o.IconImage then
            local image = make("ImageLabel", {BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ScaleType = Enum.ScaleType.Fit, ImageTransparency = 1, ZIndex = 6}, iconHolder)
            loadPicture(o.IconImage, function(asset)
                if not image.Parent then
                    return
                end
                if asset then
                    image.Image = asset
                    tween(image, {ImageTransparency = 0}, 0.4)
                else
                    image:Destroy()
                    fallbackIcon()
                end
            end)
        else
            fallbackIcon()
        end
        leftPad = tileSize + 16
    end

    local chevronWidth = o.Chevron == false and 0 or 32
    local label = textLabel(body, o.Text, o.TextSize or 15, primary and rgb(16, 16, 18) or WHITE, "bold", Enum.TextXAlignment.Center)
    label.Position = UDim2.fromOffset(leftPad, 0)
    label.Size = UDim2.new(1, -(leftPad + chevronWidth), 1, 0)
    label.ZIndex = 4

    local chevron, chevronHolder
    if o.Chevron ~= false then
        chevronHolder = make("Frame", {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.fromOffset(20, 20), BackgroundTransparency = 1, ZIndex = 4}, body)
        chevron = drawIcon(chevronHolder, "chevron-right", 20, WHITE)
        chevron.Holder.Position = UDim2.fromScale(0.5, 0.5)
    end

    local button = {Root = root, Label = label, Body = body, Rim = rim}
    local enabled = true
    local hovering = false
    local spin, spinLoop

    function button:SetText(text)
        label.Text = text
    end
    function button:SetLoading(state)
        if state and not spin then
            tween(label, {TextTransparency = 1}, 0.15)
            if chevron then
                chevron.Holder.Visible = false
            end
            spin, spinLoop = spinner(chevronHolder or body, 18, WHITE)
            spin.ZIndex = 5
        elseif not state and spin then
            spinLoop:Cancel()
            spin:Destroy()
            spin, spinLoop = nil, nil
            tween(label, {TextTransparency = enabled and 0 or 0.5}, 0.2)
            if chevron then
                chevron.Holder.Visible = true
            end
        end
    end
    function button:SetEnabled(state)
        enabled = state
        tween(body, {BackgroundTransparency = state and (primary and 0 or 0.08) or 0.7}, 0.25)
        tween(label, {TextTransparency = state and 0 or 0.5}, 0.25)
        tween(glow, {BackgroundTransparency = state and (primary and 0.86 or 0.95) or 0.99}, 0.25)
    end

    local function leave()
        if not hovering then
            return
        end
        hovering = false
        tween(scale, {Scale = 1}, 0.35, Style.Quint)
        tween(rim, {Thickness = 1.25}, 0.3)
        tween(glow, {BackgroundTransparency = primary and 0.86 or 0.95}, 0.3)
        if chevron then
            tween(chevron.Holder, {Position = UDim2.fromScale(0.5, 0.5)}, 0.35, Style.Quint)
        end
    end

    link(body.MouseEnter, function()
        if not enabled then
            return
        end
        hovering = true
        sheen.Visible = true
        sheenGradient.Offset = Vector2.new(-1, 0)
        local played = tween(sheenGradient, {Offset = Vector2.new(1, 0)}, 0.7, Style.Quad)
        played.Completed:Connect(function(state)
            if state == Enum.PlaybackState.Completed then
                sheen.Visible = false
            end
        end)
        tween(scale, {Scale = 1}, 0.4, Style.Quint)
        tween(rim, {Thickness = 2}, 0.25)
        tween(glow, {BackgroundTransparency = primary and 0.7 or 0.88}, 0.3)
        if chevron then
            tween(chevron.Holder, {Position = UDim2.new(0.5, 4, 0.5, 0)}, 0.4, Style.Back)
        end
        if UserInputService.TouchEnabled and not UserInputService.MouseEnabled then
            task.delay(0.45, leave)
        end
    end)
    link(body.MouseLeave, leave)
    link(body.MouseButton1Down, function()
        if enabled then
            tween(scale, {Scale = 0.95}, 0.08)
        end
    end)
    link(body.MouseButton1Up, function()
        if enabled then
            tween(scale, {Scale = 1}, 0.4, Style.Quint)
        end
    end)
    link(body.MouseButton1Click, function()
        if enabled then
            fire(o.Callback)
        end
    end)
    return button
end

local function reveal(frame, delay)
    local target = frame.Position
    local scale = make("UIScale", {Scale = 0.94}, frame)
    frame.Position = target + UDim2.fromOffset(0, 14)
    frame.Visible = false
    task.delay(delay, function()
        if frame.Parent then
            frame.Visible = true
            tween(frame, {Position = target}, 0.6, Style.Quint)
            tween(scale, {Scale = 1}, 0.6, Style.Quint)
        end
    end)
end

local function boxAt(x, y, w, h)
    return Vector2.new(0.5, 0.5), UDim2.fromOffset(x + w / 2, y + h / 2), UDim2.fromOffset(w, h)
end

local function nullWindow()
    local stub
    stub = setmetatable({Destroyed = true, Flags = {}, Tabs = {}}, {
        __index = function()
            return function()
                return stub
            end
        end,
    })
    return stub
end

function Library:Unload()
    for key, instance in pairs(env.__NovaUI) do
        pcall(function()
            instance:Destroy(true)
        end)
        env.__NovaUI[key] = nil
    end
end

function Library:CreateWindow(options)
    options = options or {}
    local name = options.Name or "NovaUI"

    local previousWindow = env.__NovaUI[name]
    if previousWindow and not previousWindow.Destroyed then
        pcall(function()
            previousWindow:Destroy(true)
        end)
    end
    env.__NovaUI[name] = nil

    do
        local specs = {}
        if type(options.Logo) == "string" then
            table.insert(specs, options.Logo)
        end
        local toggleConfig = type(options.ToggleButton) == "table" and options.ToggleButton or nil
        if toggleConfig and type(toggleConfig.Image) == "string" then
            table.insert(specs, toggleConfig.Image)
        end
        local backgroundConfig = options.Background
        if backgroundConfig then
            table.insert(specs, type(backgroundConfig) == "table" and backgroundConfig.Image or backgroundConfig)
        end
        if type(options.UserImage) == "string" then
            table.insert(specs, options.UserImage)
        end
        preload(specs, options.AssetTimeout or 12)
    end

    local window = {
        Name = name,
        Connections = {},
        Tabs = {},
        Toasts = {},
        Flags = {},
        Registry = {},
        Refreshers = {},
        RefreshCallbacks = {},
        DestroyHooks = {},
        Visible = true,
        Destroyed = false,
        DragLocked = false,
        GlobalLocked = false,
        GlobalReason = "Everything is locked",
    }
    local beats = {}
    local registryOrder = 0
    local budgetClock = os.clock()

    local function budget()
        if options.Smooth ~= false and os.clock() - budgetClock > 0.006 then
            task.wait()
            budgetClock = os.clock()
        end
    end

    for _, container in ipairs(containers()) do
        pcall(function()
            for _, child in ipairs(container:GetChildren()) do
                if child:IsA("ScreenGui") and child.Name == name then
                    child:Destroy()
                end
            end
        end)
    end
    pcall(function()
        local stale = Lighting:FindFirstChild("NovaBlur_" .. name)
        if stale then
            stale:Destroy()
        end
    end)

    local function link(signal, callback)
        local connection = signal:Connect(callback)
        table.insert(window.Connections, connection)
        return connection
    end

    function window:Connect(signal, callback)
        return link(signal, callback)
    end

    function window:OnDestroy(callback)
        table.insert(window.DestroyHooks, callback)
    end

    function window:OnRefresh(callback)
        table.insert(window.RefreshCallbacks, callback)
    end

    local function startBeat(key, step)
        if beats[key] then
            return
        end
        beats[key] = RunService.Heartbeat:Connect(function(dt)
            if step(dt) then
                local beat = beats[key]
                beats[key] = nil
                if beat then
                    beat:Disconnect()
                end
            end
        end)
    end

    local gui = make("ScreenGui", {
        Name = name,
        ResetOnSpawn = false,
        IgnoreGuiInset = true,
        DisplayOrder = 100,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    })
    gui:SetAttribute("NovaUI", true)
    window.Gui = gui
    mountGui(gui)
    env.__NovaUI[name] = window

    local function screen()
        local size = gui.AbsoluteSize
        if size.X < 1 then
            size = workspace.CurrentCamera.ViewportSize
        end
        return size
    end

    local touchOnly = UserInputService.TouchEnabled and not UserInputService.MouseEnabled
    local TOP = 52
    local requested = options.Size or Vector2.new(580, 400)
    local screenSize = screen()
    local width = math.floor(math.min(requested.X, screenSize.X - 24))
    local height = math.floor(math.min(requested.Y, screenSize.Y - 24))
    local compact = width < 480
    local sideWidth = compact and 62 or 152
    local tabHeight = 42
    local tabGap = 6
    local contentWidth = math.max(width - sideWidth - 32 - 16, 160)

    local blur
    local blurAmount = 0
    if options.Blur then
        blurAmount = math.clamp(options.Blur == true and 14 or options.Blur, 1, 24)
        pcall(function()
            blur = Instance.new("BlurEffect")
            blur.Name = "NovaBlur_" .. name
            blur.Size = 0
            blur.Parent = Lighting
        end)
    end
    local function setBlur(state)
        if blur and blur.Parent then
            tween(blur, {Size = state and blurAmount or 0}, 0.4)
        end
    end
    setBlur(true)

    local main = make("Frame", {
        Name = "Main",
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.fromOffset(screenSize.X / 2, (screenSize.Y - height) / 2),
        Size = UDim2.fromOffset(width, height),
        BackgroundColor3 = WHITE,
        BorderSizePixel = 0,
        ClipsDescendants = true,
    }, gui)
    round(main, 14)
    make("UIGradient", {
        Color = ColorSequence.new(rgb(28, 28, 31), rgb(11, 11, 12)),
        Rotation = 125,
    }, main)
    local mainStroke = outline(main, rgb(120, 120, 128), 0.6, 1)

    local rootScale = make("UIScale", {Scale = 0.88}, main)
    window.Main = main
    tween(rootScale, {Scale = 1}, 0.55, Style.Quint)

    local background
    function window:SetBackground(source, transparency)
        if not source then
            if background then
                background.View:Destroy()
                background = nil
                local shade = main:FindFirstChild("Shade")
                if shade then
                    shade:Destroy()
                end
            end
            return
        end
        if background then
            background:Set(source)
            return
        end
        background = imageView(main, source, {Transparency = transparency or 0.55, ZIndex = 0, Radius = 28})
        background.View.Name = "Background"
        local shade = make("Frame", {Name = "Shade", Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0, ZIndex = 0}, main)
        round(shade, 14)
        make("UIGradient", {Transparency = NumberSequence.new({kp(0, 0.55), kp(1, 0.25)}), Rotation = 90}, shade)
    end
    if options.Background then
        local config = type(options.Background) == "table" and options.Background or {Image = options.Background}
        window:SetBackground(config.Image, config.Transparency)
    end

    local spring = Spring.new(Vector2.new(screenSize.X / 2, (screenSize.Y - height) / 2), 200, 21)
    local dragging = false
    local dragOrigin = Vector2.zero
    local springOrigin = Vector2.zero

    local function dragStep(dt)
        local position = spring:Update(dt)
        main.Position = UDim2.fromOffset(position.X, position.Y)
        return not dragging and spring:Settled()
    end

    local topbar = make("Frame", {Name = "Topbar", Size = UDim2.new(1, 0, 0, TOP), BackgroundTransparency = 1}, main)
    local handle = make("TextButton", {
        Name = "Handle",
        Text = "",
        AutoButtonColor = false,
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
    }, topbar)
    if options.Logo then
        imageView(topbar, options.Logo, {
            Radius = PILL,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromOffset(32, TOP / 2),
            Size = UDim2.fromOffset(30, 30),
        })
    else
        local tile = make("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(32, TOP / 2), Size = UDim2.fromOffset(32, 32), BackgroundColor3 = Theme.Accent, BackgroundTransparency = 0.84, BorderSizePixel = 0}, topbar)
        round(tile, 10)
        outline(tile, Theme.Accent, 0.6, 1)
        local logo = drawIcon(topbar, options.Icon or "zap", 18, Theme.AccentLight)
        logo.Holder.Position = UDim2.fromOffset(32, TOP / 2)
    end
    local title = textLabel(topbar, options.Title or "Window", 15, WHITE, Fonts.Heading)
    title.Position = UDim2.fromOffset(58, 0)
    local titleShine = {Play = function() end}
    make("Frame", {
        Position = UDim2.fromOffset(0, TOP - 1),
        Size = UDim2.new(1, 0, 0, 1),
        BackgroundColor3 = Theme.Stroke,
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
    }, main)

    task.delay(0.6, function()
        if not window.Destroyed then
            titleShine:Play(1.1)
        end
    end)

    link(handle.InputBegan, function(input)
        if isPress(input) and not window.DragLocked then
            dragging = true
            dragOrigin = Vector2.new(input.Position.X, input.Position.Y)
            springOrigin = spring.Target
            tween(rootScale, {Scale = 1.02}, 0.3, Style.Quint)
            tween(mainStroke, {Thickness = 2}, 0.25)
            startBeat(main, dragStep)
        end
    end)
    link(UserInputService.InputChanged, function(input)
        if dragging and isMove(input) then
            local delta = Vector2.new(input.Position.X, input.Position.Y) - dragOrigin
            local bounds = screen()
            local half = main.AbsoluteSize / 2
            local x = math.clamp(springOrigin.X + delta.X, half.X, math.max(bounds.X - half.X, half.X))
            local y = math.clamp(springOrigin.Y + delta.Y, 0, math.max(bounds.Y - main.AbsoluteSize.Y, 0))
            spring.Target = Vector2.new(x, y)
        end
    end)
    link(UserInputService.InputEnded, function(input)
        if dragging and isPress(input) then
            dragging = false
            tween(rootScale, {Scale = 1}, 0.4, Style.Quint)
            tween(mainStroke, {Thickness = 1}, 0.3)
        end
    end)

    local function topButton(iconName, offsetX, hoverColor)
        local state = {Rest = Theme.SubText}
        local button, rim = bubble(topbar, {
            Class = "TextButton",
            Name = "TopButton",
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, offsetX, 0.5, 0),
            Size = UDim2.fromOffset(34, 34),
            Radius = UDim.new(0, 10),
            Tint = Theme.Element,
            Alpha = 0.2,
            RimTransparency = 0.65,
            GlossHeight = 0.46,
        })
        state.Icon = drawIcon(button, iconName, 16, state.Rest)
        state.Icon.Holder.Position = UDim2.fromScale(0.5, 0.5)
        local scale = make("UIScale", {Scale = 1}, button)
        local function leave()
            tween(button, {BackgroundTransparency = 0.2}, 0.25)
            tween(rim, {Color = WHITE, Transparency = 0.65, Thickness = 1.25}, 0.25)
            state.Icon:SetColor(state.Rest)
            tween(scale, {Scale = 1}, 0.3, Style.Quint)
        end
        link(button.MouseEnter, function()
            tween(button, {BackgroundTransparency = 0}, 0.2)
            tween(rim, {Color = hoverColor, Transparency = 0.1, Thickness = 2}, 0.2)
            state.Icon:SetColor(WHITE)
            tween(scale, {Scale = 1.1}, 0.35, Style.Back)
            if touchOnly then
                task.delay(0.4, leave)
            end
        end)
        link(button.MouseLeave, leave)
        link(button.MouseButton1Down, function()
            tween(scale, {Scale = 0.88}, 0.08)
        end)
        link(button.MouseButton1Up, function()
            tween(scale, {Scale = 1.1}, 0.35, Style.Back)
        end)
        return button, state
    end

    local function swapIcon(button, state, iconName, color)
        state.Icon.Holder:Destroy()
        state.Icon = drawIcon(button, iconName, 16, color)
        state.Icon.Holder.Position = UDim2.fromScale(0.5, 0.5)
    end

    local slot = -16
    local function nextSlot()
        local value = slot
        slot -= 40
        return value
    end
    local closeButton = topButton("x", nextSlot(), Theme.Danger)
    local minimizeButton, minimizeState = topButton("minus", nextSlot(), Theme.Cyan)
    local lockButton, lockState, refreshButton, refreshState, searchButton
    if options.ShowLock ~= false then
        lockButton, lockState = topButton("lock-open", nextSlot(), Theme.Pink)
    end
    if options.ShowRefresh ~= false then
        refreshButton, refreshState = topButton("refresh-cw", nextSlot(), Theme.Blue)
    end
    if options.ShowSearch ~= false then
        searchButton = topButton("search", nextSlot(), Theme.AccentLight)
    end
    title.Size = UDim2.new(1, -(56 + (-slot)), 1, 0)

    local body = make("Frame", {
        Name = "Body",
        Position = UDim2.fromOffset(0, TOP),
        Size = UDim2.new(1, 0, 0, height - TOP),
        BackgroundTransparency = 1,
    }, main)

    local sidebarCard = bubble(body, {
        Name = "Sidebar",
        Position = UDim2.fromOffset(12, 8),
        Size = UDim2.new(0, sideWidth, 1, -20),
        Radius = UDim.new(0, 14),
        Tint = Theme.Surface,
        Alpha = 0.08,
        RimTransparency = 0.78,
        Gloss = false,
    })

    local userHeight = compact and 46 or 54
    local showUser = options.UserInfo ~= false

    local tabScroll = make("ScrollingFrame", {
        Size = UDim2.new(1, 0, 1, showUser and -(userHeight + 12) or 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 0,
        CanvasSize = UDim2.new(),
        ClipsDescendants = true,
    }, sidebarCard)
    padding(tabScroll, 8)

    local pill = make("Frame", {
        Name = "Pill",
        Visible = false,
        Size = UDim2.new(1, 0, 0, tabHeight),
        BackgroundColor3 = WHITE,
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        ZIndex = 0,
    }, tabScroll)
    round(pill, 12)
    make("UIGradient", {Color = ColorSequence.new(rgb(50, 50, 56), rgb(36, 36, 41)), Rotation = 0}, pill)
    outline(pill, rgb(150, 150, 158), 0.7, 1)

    local pages = make("Frame", {
        Name = "Pages",
        Position = UDim2.fromOffset(sideWidth + 20, 0),
        Size = UDim2.new(1, -(sideWidth + 32), 1, -8),
        BackgroundTransparency = 1,
        ClipsDescendants = true,
    }, body)

    local pillY = 0
    local pillToken = 0
    local function movePill(index, instant)
        local targetY = (index - 1) * (tabHeight + tabGap)
        pill.Visible = true
        pillToken += 1
        local token = pillToken
        if instant then
            pill.Position = UDim2.fromOffset(0, targetY)
            pill.Size = UDim2.new(1, 0, 0, tabHeight)
            pillY = targetY
            return
        end
        local top = math.min(pillY, targetY)
        local span = math.abs(targetY - pillY) + tabHeight
        tween(pill, {Position = UDim2.fromOffset(0, top), Size = UDim2.new(1, 0, 0, span)}, 0.16, Style.Quad)
        task.delay(0.15, function()
            if token == pillToken then
                tween(pill, {Position = UDim2.fromOffset(0, targetY), Size = UDim2.new(1, 0, 0, tabHeight)}, 0.5, Style.Back)
            end
        end)
        pillY = targetY
    end

    local hoverLeaves = {}
    local function leaveAllHovers()
        for leaveFn in pairs(hoverLeaves) do
            hoverLeaves[leaveFn] = nil
            leaveFn()
        end
    end
    link(UserInputService.InputEnded, function(input)
        if input.UserInputType == Enum.UserInputType.Touch then
            leaveAllHovers()
        end
    end)
    link(tabScroll:GetPropertyChangedSignal("CanvasPosition"), leaveAllHovers)

    local function bindHover(target, normal, hover, source, onEnter, onLeave)
        source = source or target
        local corner = target:FindFirstChildOfClass("UICorner")
        local stroke = target:FindFirstChildOfClass("UIStroke")
        local baseColor = stroke and stroke.Color
        local baseTransparency = stroke and stroke.Transparency
        local pop = target:FindFirstChild("Pop")
        local sheen, gradient, bloom
        local hovering = false

        local function leave()
            hoverLeaves[leave] = nil
            if not hovering then
                return
            end
            hovering = false
            tween(target, normal, 0.25)
            if stroke then
                tween(stroke, {Color = baseColor, Transparency = baseTransparency}, 0.3)
            end
            if pop then
                tween(pop, {Scale = 1}, 0.35, Style.Quint)
            end
            if bloom then
                tween(bloom, {BackgroundTransparency = 1}, 0.3)
            end
            if onLeave then
                onLeave()
            end
        end

        link(source.MouseEnter, function()
            hovering = true
            hoverLeaves[leave] = true
            if not sheen then
                bloom = make("Frame", {
                    Name = "Bloom",
                    Size = UDim2.fromScale(1, 1),
                    BackgroundColor3 = Theme.Accent,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    ZIndex = 0,
                    Active = false,
                }, target)
                make("UIGradient", {Transparency = NumberSequence.new({kp(0, 1), kp(0.5, 0.88), kp(1, 0.35)}), Rotation = 90}, bloom)
                sheen = make("Frame", {
                    Name = "Sheen",
                    Visible = false,
                    Size = UDim2.fromScale(1, 1),
                    BackgroundColor3 = Theme.AccentLight,
                    BorderSizePixel = 0,
                    ZIndex = 0,
                    Active = false,
                }, target)
                if corner then
                    make("UICorner", {CornerRadius = corner.CornerRadius}, bloom)
                    make("UICorner", {CornerRadius = corner.CornerRadius}, sheen)
                end
                gradient = make("UIGradient", {
                    Rotation = 18,
                    Offset = Vector2.new(-1, 0),
                    Transparency = NumberSequence.new({kp(0, 1), kp(0.4, 1), kp(0.5, 0.86), kp(0.6, 1), kp(1, 1)}),
                }, sheen)
            end
            sheen.Visible = true
            gradient.Offset = Vector2.new(-1, 0)
            local played = tween(gradient, {Offset = Vector2.new(1, 0)}, 0.7, Style.Quad, Direction.Out)
            played.Completed:Connect(function(state)
                if state == Enum.PlaybackState.Completed then
                    sheen.Visible = false
                end
            end)
            tween(target, hover, 0.2)
            tween(bloom, {BackgroundTransparency = 0.1}, 0.3)
            if stroke then
                tween(stroke, {Color = Theme.AccentLight, Transparency = 0.45}, 0.25)
            end
            if pop then
                tween(pop, {Scale = 1}, 0.3, Style.Quint)
            end
            if onEnter then
                onEnter()
            end
            if UserInputService:GetLastInputType() == Enum.UserInputType.Touch then
                task.delay(0.4, leave)
            end
        end)
        link(source.MouseLeave, leave)
    end

    if showUser then
        local player = Players.LocalPlayer
        local display = player.DisplayName
        local handleName = "@" .. player.Name
        local hidden = options.HideUser == true

        local card = bubble(sidebarCard, {
            Class = "TextButton",
            Name = "User",
            AnchorPoint = Vector2.new(0.5, 1),
            Position = UDim2.new(0.5, 0, 1, -8),
            Size = UDim2.new(1, -16, 0, userHeight),
            Radius = UDim.new(0, 12),
            Tint = rgb(25, 25, 28),
            Alpha = 0.06,
            RimTransparency = 0.84,
            GlossHeight = 0.42,
        })

        local avatarSize = compact and 32 or 38
        local avatar = make("ImageLabel", {
            AnchorPoint = compact and Vector2.new(0.5, 0.5) or Vector2.new(0, 0.5),
            Position = compact and UDim2.fromScale(0.5, 0.5) or UDim2.new(0, 8, 0.5, 0),
            Size = UDim2.fromOffset(avatarSize, avatarSize),
            BackgroundColor3 = Theme.Element,
            BorderSizePixel = 0,
        }, card)
        round(avatar, PILL)
        local avatarRim = outline(avatar, WHITE, 0.3, 1.5)
        make("UIGradient", {Color = HOLO, Rotation = 45}, avatarRim)
        local frost = make("Frame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = WHITE,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 3,
        }, avatar)
        round(frost, PILL)
        make("UIGradient", {Color = HOLO, Rotation = 45}, frost)

        if options.UserImage then
            resolveImage(options.UserImage, function(asset)
                if asset and avatar.Parent then
                    avatar.Image = asset
                end
            end)
        else
            task.spawn(function()
                local ok, content = pcall(function()
                    return Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
                end)
                if ok and avatar.Parent then
                    avatar.Image = content
                end
            end)
        end

        local nameLabel, subLabel
        if not compact then
            nameLabel = textLabel(card, display, 11, Theme.Text, Fonts.Heading)
            nameLabel.Position = UDim2.fromOffset(54, 9)
            nameLabel.Size = UDim2.new(1, -62, 0, 18)
            subLabel = textLabel(card, handleName, 12, Theme.SubText)
            subLabel.Position = UDim2.fromOffset(54, 27)
            subLabel.Size = UDim2.new(1, -62, 0, 16)
        end

        local function applyHidden(instant)
            if nameLabel then
                nameLabel.Text = hidden and string.rep(".", math.clamp(#display, 5, 10)) or display
                subLabel.Text = hidden and "........" or handleName
            end
            tween(frost, {BackgroundTransparency = hidden and 0.08 or 1}, instant and 0 or 0.35)
        end
        applyHidden(true)

        local userShine = nameLabel and textShine(nameLabel) or nil
        bindHover(card, {BackgroundTransparency = 0.12}, {BackgroundTransparency = 0.04}, nil, function()
            if userShine then
                userShine:Play(0.7)
            end
        end)
        link(card.MouseButton1Click, function()
            hidden = not hidden
            applyHidden(false)
        end)
        function window:SetUserHidden(state)
            hidden = state == true
            applyHidden(false)
        end
    end

    local dialogOpen = false
    local escape = nil
    local minimized = false
    local setMinimized

    local function pulse(frame)
        local stroke = frame:FindFirstChildOfClass("UIStroke")
        local pop = frame:FindFirstChild("Pop")
        if stroke then
            tween(stroke, {Color = Theme.Cyan, Transparency = 0, Thickness = 2}, 0.2)
            task.delay(0.9, function()
                if stroke.Parent then
                    tween(stroke, {Color = WHITE, Transparency = 0.78, Thickness = 1.25}, 0.5)
                end
            end)
        end
        if pop then
            tween(pop, {Scale = 1.02}, 0.2, Style.Quint)
            task.delay(0.35, function()
                if pop.Parent then
                    tween(pop, {Scale = 1}, 0.4, Style.Quint)
                end
            end)
        end
    end

    function window:Confirm(opts)
        opts = opts or {}
        if dialogOpen or window.Destroyed then
            return
        end
        dialogOpen = true
        local accent = opts.Danger and Theme.Danger or Theme.Accent
        local bag = {}
        local function dlink(signal, callback)
            local connection = signal:Connect(callback)
            table.insert(bag, connection)
            return connection
        end

        local dim = make("TextButton", {
            Name = "Dialog",
            Text = "",
            AutoButtonColor = false,
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = Color3.new(0, 0, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 100,
        }, gui)
        local card = bubble(dim, {
            Name = "Card",
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(math.min(330, screen().X - 40), 148),
            Radius = UDim.new(0, 14),
            Tint = rgb(25, 25, 28),
            Alpha = 0.02,
            RimTransparency = 0.45,
            RimThickness = 1.25,
            HoloRim = true,
            GlossHeight = 0.3,
        })
        card.Active = true
        local cardScale = make("UIScale", {Scale = 0.86}, card)

        local tone = opts.Danger and rgb(226, 110, 122) or rgb(190, 190, 197)
        local badge = make("Frame", {
            Position = UDim2.fromOffset(16, 16),
            Size = UDim2.fromOffset(34, 34),
            BackgroundColor3 = tone,
            BackgroundTransparency = 0.84,
            BorderSizePixel = 0,
        }, card)
        round(badge, 10)
        outline(badge, tone, 0.55, 1)
        local badgeIcon = drawIcon(badge, opts.Icon or "triangle-alert", 18, tone)
        badgeIcon.Holder.Position = UDim2.fromScale(0.5, 0.5)
        local heading = textLabel(card, opts.Title or "Are You Sure?", 15, Theme.Text, Fonts.Heading)
        heading.Position = UDim2.fromOffset(62, 15)
        heading.Size = UDim2.new(1, -78, 0, 18)
        local content = textLabel(card, opts.Content or "", 13, Theme.SubText, Fonts.Body)
        content.Position = UDim2.fromOffset(62, 35)
        content.Size = UDim2.new(1, -78, 0, 34)
        content.TextWrapped = true
        content.TextYAlignment = Enum.TextYAlignment.Top
        local headingShine = {Play = function() end}

        local closing = false
        local function close(confirmed)
            if closing then
                return
            end
            closing = true
            dialogOpen = false
            escape = nil
            tween(dim, {BackgroundTransparency = 1}, 0.22)
            tween(cardScale, {Scale = 0.9}, 0.22, Style.Quad, Direction.In)
            task.delay(0.24, function()
                for _, connection in ipairs(bag) do
                    connection:Disconnect()
                end
                dim:Destroy()
                if confirmed then
                    fire(opts.OnConfirm)
                else
                    fire(opts.OnCancel)
                end
            end)
        end
        escape = function()
            close(false)
        end

        bubbleButton(card, {
            Position = UDim2.new(0, 16, 1, -52),
            Size = UDim2.new(0.5, -22, 0, 36),
            Text = opts.Cancel or "Cancel",
            Tile = false,
            Chevron = false,
            Callback = function()
                close(false)
            end,
        }, dlink)
        bubbleButton(card, {
            Position = UDim2.new(0.5, 6, 1, -52),
            Size = UDim2.new(0.5, -22, 0, 36),
            Text = opts.Confirm or "Confirm",
            Primary = true,
            Tile = false,
            Chevron = false,
            Callback = function()
                close(true)
            end,
        }, dlink)
        dlink(dim.MouseButton1Click, function()
            close(false)
        end)

        tween(dim, {BackgroundTransparency = 0.5}, 0.25)
        tween(cardScale, {Scale = 1}, 0.5, Style.Back)
        task.delay(0.2, function()
            if heading.Parent then
                headingShine:Play(0.7)
            end
        end)
    end

    function window:OpenSearch()
        if dialogOpen or window.Destroyed then
            return
        end
        dialogOpen = true
        local viewport = screen()
        local cardWidth = math.min(390, viewport.X - 32)

        local dim = make("TextButton", {
            Name = "Search",
            Text = "",
            AutoButtonColor = false,
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = Color3.new(0, 0, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 100,
        }, gui)
        local card = bubble(dim, {
            Name = "Card",
            AnchorPoint = Vector2.new(0.5, 0),
            Position = UDim2.new(0.5, 0, 0, math.max(20, viewport.Y * 0.1)),
            Size = UDim2.fromOffset(cardWidth, 60),
            Radius = UDim.new(0, 14),
            Tint = rgb(25, 25, 28),
            Alpha = 0.02,
            RimTransparency = 0.5,
            HoloRim = true,
            Gloss = false,
            Clip = true,
        })
        card.Active = true
        local cardScale = make("UIScale", {Scale = 0.92}, card)

        local searchIcon = drawIcon(card, "search", 18, Theme.AccentLight)
        searchIcon.Holder.Position = UDim2.fromOffset(28, 29)
        local box = make("TextBox", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(50, 0),
            Size = UDim2.new(1, -66, 0, 58),
            Text = "",
            PlaceholderText = "Search all features...",
            PlaceholderColor3 = Theme.SubText,
            TextColor3 = Theme.Text,
            TextSize = 15,
            Font = Fonts.Body,
            TextXAlignment = Enum.TextXAlignment.Left,
            ClearTextOnFocus = false,
        }, card)
        make("Frame", {
            Position = UDim2.fromOffset(16, 58),
            Size = UDim2.new(1, -32, 0, 1),
            BackgroundColor3 = WHITE,
            BackgroundTransparency = 0.93,
            BorderSizePixel = 0,
        }, card)
        local results = make("ScrollingFrame", {
            Position = UDim2.fromOffset(10, 64),
            Size = UDim2.new(1, -20, 0, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 0,
            ScrollBarImageColor3 = Theme.Stroke,
            CanvasSize = UDim2.new(),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
        }, card)
        make("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}, results)

        local rows = {}
        local ranked = {}
        local closing = false

        local function close()
            if closing then
                return
            end
            closing = true
            dialogOpen = false
            escape = nil
            tween(dim, {BackgroundTransparency = 1}, 0.2)
            tween(cardScale, {Scale = 0.94}, 0.2, Style.Quad, Direction.In)
            task.delay(0.22, function()
                dim:Destroy()
            end)
        end
        escape = close

        local function rankEntries(query)
            query = string.lower(query or "")
            local list = {}
            for _, entry in ipairs(window.Registry) do
                if entry.Frame and entry.Frame.Parent and entry.Name ~= "" then
                    local nameText = string.lower(entry.Name)
                    local score = 0
                    if query == "" then
                        score = 1
                    elseif string.sub(nameText, 1, #query) == query then
                        score = 4
                    elseif string.find(nameText, query, 1, true) then
                        score = 3
                    elseif string.find(string.lower(entry.Description or ""), query, 1, true) then
                        score = 2
                    elseif string.find(string.lower(entry.TabName), query, 1, true) then
                        score = 1.5
                    elseif entry.Keywords and string.find(string.lower(tostring(entry.Keywords)), query, 1, true) then
                        score = 1.2
                    end
                    if score > 0 then
                        table.insert(list, {Entry = entry, Score = score})
                    end
                end
            end
            table.sort(list, function(a, b)
                if a.Score ~= b.Score then
                    return a.Score > b.Score
                end
                return a.Entry.Order < b.Entry.Order
            end)
            return list
        end

        local function jump(entry)
            close()
            task.delay(0.25, function()
                window:Reveal(entry)
            end)
        end

        local function render(query)
            for _, row in ipairs(rows) do
                row:Destroy()
            end
            table.clear(rows)
            ranked = rankEntries(query)
            local count = math.min(#ranked, 7)
            if count == 0 then
                local empty = make("TextLabel", {
                    Size = UDim2.new(1, -4, 0, 46),
                    BackgroundTransparency = 1,
                    Text = "No results",
                    TextSize = 13,
                    Font = Fonts.Body,
                    TextColor3 = Theme.SubText,
                }, results)
                table.insert(rows, empty)
                count = 1
            end
            for index = 1, math.min(#ranked, 7) do
                local entry = ranked[index].Entry
                local row = make("TextButton", {
                    AutoButtonColor = false,
                    Text = "",
                    Size = UDim2.new(1, -4, 0, 46),
                    BackgroundColor3 = Theme.ElementHover,
                    BackgroundTransparency = index == 1 and 0.45 or 1,
                    BorderSizePixel = 0,
                    LayoutOrder = index,
                }, results)
                round(row, 12)
                local rowIcon = drawIcon(row, entry.Tab.IconName or "house", 16, Theme.SubText)
                rowIcon.Holder.Position = UDim2.fromOffset(26, 23)
                local rowName = textLabel(row, entry.Name, 13, Theme.Text)
                rowName.Position = UDim2.fromOffset(48, 6)
                rowName.Size = UDim2.new(1, -60, 0, 18)
                local subtitle = entry.TabName
                if entry.Description and entry.Description ~= "" then
                    subtitle = subtitle .. "  ›  " .. entry.Description
                end
                local rowSub = textLabel(row, subtitle, 11, Theme.SubText)
                rowSub.Position = UDim2.fromOffset(48, 24)
                rowSub.Size = UDim2.new(1, -60, 0, 16)
                local function leaveRow()
                    hoverLeaves[leaveRow] = nil
                    if not row.Parent then
                        return
                    end
                    tween(row, {BackgroundTransparency = index == 1 and 0.45 or 1}, 0.15)
                    rowIcon:SetColor(Theme.SubText)
                end
                row.MouseEnter:Connect(function()
                    hoverLeaves[leaveRow] = true
                    tween(row, {BackgroundTransparency = 0.35}, 0.15)
                    rowIcon:SetColor(WHITE)
                    if touchOnly or UserInputService:GetLastInputType() == Enum.UserInputType.Touch then
                        task.delay(0.4, leaveRow)
                    end
                end)
                row.MouseLeave:Connect(leaveRow)
                row.MouseButton1Click:Connect(function()
                    leaveRow()
                    jump(entry)
                end)
                table.insert(rows, row)
            end
            local rowsHeight = count * 50
            results.Size = UDim2.new(1, -20, 0, rowsHeight)
            tween(card, {Size = UDim2.fromOffset(cardWidth, 66 + rowsHeight + 10)}, 0.3, Style.Quint)
        end

        box:GetPropertyChangedSignal("Text"):Connect(function()
            render(box.Text)
        end)
        box.FocusLost:Connect(function(enterPressed)
            if enterPressed and ranked[1] then
                jump(ranked[1].Entry)
            end
        end)
        dim.MouseButton1Click:Connect(close)

        tween(dim, {BackgroundTransparency = 0.5}, 0.25)
        tween(cardScale, {Scale = 1}, 0.4, Style.Back)
        render("")
        task.delay(0.2, function()
            if box.Parent then
                box:CaptureFocus()
            end
        end)
    end

    function window:Reveal(entry)
        if window.Destroyed or not entry.Frame.Parent then
            return
        end
        if minimized then
            setMinimized(false)
        end
        if not window.Visible then
            window:SetVisible(true)
        end
        entry.Tab:Select()
        task.delay(0.2, function()
            local page = entry.Tab.Page
            if not (page and entry.Frame.Parent) then
                return
            end
            local offset = (entry.Frame.AbsolutePosition.Y - page.AbsolutePosition.Y) / rootScale.Scale + page.CanvasPosition.Y - 10
            tween(page, {CanvasPosition = Vector2.new(0, math.max(offset, 0))}, 0.5, Style.Quint)
            pulse(entry.Frame)
        end)
    end

    setMinimized = function(state)
        minimized = state
        swapIcon(minimizeButton, minimizeState, state and "plus" or "minus", minimizeState.Rest)
        if not state then
            body.Visible = true
        end
        tween(main, {Size = UDim2.fromOffset(width, state and TOP or height)}, 0.42, Style.Quint)
        setBlur(not state and window.Visible)
        if state then
            task.delay(0.3, function()
                if minimized then
                    body.Visible = false
                end
            end)
        end
    end
    link(minimizeButton.MouseButton1Click, function()
        setMinimized(not minimized)
    end)

    local function refreshLockButton()
        if lockButton then
            lockState.Rest = window.GlobalLocked and Theme.AccentLight or Theme.SubText
            swapIcon(lockButton, lockState, window.GlobalLocked and "lock" or "lock-open", lockState.Rest)
        end
    end

    function window:SetDragLocked(state)
        window.DragLocked = state == true
        if window.DragLocked then
            dragging = false
        end
    end

    function window:Refresh()
        if refreshState then
            tween(refreshState.Icon.Holder, {Rotation = refreshState.Icon.Holder.Rotation + 360}, 0.7, Style.Quint)
        end
        for _, refresher in ipairs(window.Refreshers) do
            task.spawn(function()
                pcall(refresher)
            end)
        end
        for _, callback in ipairs(window.RefreshCallbacks) do
            fire(callback)
        end
        fire(options.OnRefresh)
    end
    if refreshButton then
        link(refreshButton.MouseButton1Click, function()
            window:Refresh()
        end)
    end
    if searchButton then
        link(searchButton.MouseButton1Click, function()
            window:OpenSearch()
        end)
    end

    link(closeButton.MouseButton1Click, function()
        if options.ConfirmClose == false then
            window:Destroy()
        else
            window:Confirm({
                Title = "Are You Sure?",
                Content = "This will close the window and remove the UI.",
                Confirm = "Close",
                Cancel = "Stay",
                Danger = true,
                OnConfirm = function()
                    window:Destroy()
                end,
            })
        end
    end)

    task.spawn(function()
        while not window.Destroyed do
            task.wait(8)
            if window.Visible and not minimized and not window.Destroyed then
                titleShine:Play(1.1)
            end
        end
    end)

    local toastHolder = make("Frame", {
        Name = "Toasts",
        AnchorPoint = Vector2.new(1, 0),
        Position = UDim2.new(1, -14, 0, 14),
        Size = UDim2.new(0, 260, 1, -28),
        BackgroundTransparency = 1,
        ZIndex = 50,
    }, gui)
    make("UIListLayout", {
        Padding = UDim.new(0, 0),
        SortOrder = Enum.SortOrder.LayoutOrder,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
    }, toastHolder)
    local toastOrder = 0

    function window:Notify(opts)
        if window.Destroyed then
            return
        end
        opts = opts or {}
        local handleObject = {}
        local actions = type(opts.Actions) == "table" and opts.Actions or {}
        local hasActions = #actions > 0
        local toastHeight = hasActions and 94 or 56
        toastOrder += 1
        local wrapper = make("Frame", {Size = UDim2.new(1, 0, 0, toastHeight + 6), BackgroundTransparency = 1, LayoutOrder = toastOrder}, toastHolder)
        local toast, toastRim = bubble(wrapper, {
            Class = "TextButton",
            Name = "Toast",
            Position = UDim2.new(1.3, 0, 0, 0),
            Size = UDim2.new(1, 0, 0, toastHeight),
            Radius = UDim.new(0, 10),
            Tint = Theme.Surface,
            Alpha = 0,
            RimTransparency = 0.45,
            RimThickness = 1,
        })
        toast.ClipsDescendants = true
        local dot = make("Frame", {
            Position = UDim2.fromOffset(12, 12),
            Size = UDim2.fromOffset(32, 32),
            BackgroundColor3 = rgb(40, 40, 45),
            BackgroundTransparency = 0,
            BorderSizePixel = 0,
        }, toast)
        round(dot, 9)
        local heading = textLabel(toast, "", 13, Theme.Text, Fonts.Heading)
        heading.Position = UDim2.fromOffset(56, 11)
        heading.Size = UDim2.new(1, -100, 0, 16)
        local content = textLabel(toast, "", 12, Theme.SubText)
        content.Position = UDim2.fromOffset(56, 29)
        content.Size = UDim2.new(1, -100, 0, 16)
        local headingShine = {Play = function() end}
        local bar = make("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.new(0, 0, 1, 0),
            Size = UDim2.new(1, 0, 0, 2),
            BackgroundColor3 = Theme.Accent,
            BorderSizePixel = 0,
            Visible = false,
        }, nil)

        local dotIcon, spin, imageObject, lastImage
        local closed = false
        local token = 0
        local dismiss
        local closeButton = make("TextButton", {Text = "", AutoButtonColor = false, BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 10), Size = UDim2.fromOffset(26, 26)}, toast)
        round(closeButton, 8)
        local closeIcon = drawIcon(closeButton, "x", 14, Theme.SubText)
        closeIcon.Holder.Position = UDim2.fromScale(0.5, 0.5)
        closeButton.MouseEnter:Connect(function()
            tween(closeButton, {BackgroundTransparency = 0.85, BackgroundColor3 = WHITE}, 0.15)
            closeIcon:SetColor(WHITE)
        end)
        closeButton.MouseLeave:Connect(function()
            tween(closeButton, {BackgroundTransparency = 1}, 0.2)
            closeIcon:SetColor(Theme.SubText)
        end)
        closeButton.MouseButton1Click:Connect(function()
            if dismiss then
                dismiss()
            end
        end)

        local function paint()
            local accent, iconName = toastStyle(opts.Type)
            heading.Text = tostring(opts.Title or "Notice")
            content.Text = tostring(opts.Content or "")
            if spin then
                spin:Cancel()
                spin = nil
            end
            if dotIcon then
                dotIcon.Holder:Destroy()
                dotIcon = nil
            end
            if opts.Image then
                if not imageObject then
                    imageObject = imageView(dot, opts.Image, {Radius = PILL})
                elseif lastImage ~= opts.Image then
                    imageObject:Set(opts.Image)
                end
                lastImage = opts.Image
            else
                if imageObject then
                    imageObject.View:Destroy()
                    imageObject = nil
                end
                dotIcon = drawIcon(dot, opts.Icon or iconName, 14, accent)
                dotIcon.Holder.Position = UDim2.fromScale(0.5, 0.5)
                if opts.Type == "Loading" then
                    spin = TweenService:Create(dotIcon.Holder, TweenInfo.new(0.9, Style.Linear, Direction.In, -1), {Rotation = 360})
                    spin:Play()
                end
            end
        end

        local function schedule()
            token += 1
            local mine = token
            local duration = opts.Duration
            if duration == nil then
                duration = opts.Type == "Loading" and 0 or 4
            end
            duration = duration > 0 and math.clamp(duration, 1, 120) or 0
            tween(bar, {Size = UDim2.new(1, 0, 0, 2)}, 0)
            if duration > 0 then
                bar.Visible = true
                tween(bar, {Size = UDim2.new(0, 0, 0, 2)}, duration, Style.Linear)
                task.delay(duration, function()
                    if mine == token then
                        dismiss()
                    end
                end)
            else
                bar.Visible = false
            end
        end

        dismiss = function()
            if closed then
                return
            end
            closed = true
            token += 1
            if spin then
                spin:Cancel()
            end
            for index, fn in ipairs(window.Toasts) do
                if fn == dismiss then
                    table.remove(window.Toasts, index)
                    break
                end
            end
            tween(toast, {Position = UDim2.new(1.3, 0, 0, 0)}, 0.35, Style.Quint, Direction.In)
            task.delay(0.3, function()
                if wrapper.Parent then
                    tween(wrapper, {Size = UDim2.new(1, 0, 0, 0)}, 0.22)
                    task.delay(0.25, function()
                        wrapper:Destroy()
                    end)
                end
            end)
        end

        local cursor = 56
        for _, action in ipairs(actions) do
            local text = tostring(action.Text or "OK")
            local buttonWidth = measureWidth(text, 12, Fonts.Body) + 26
            local button = make("TextButton", {
                AutoButtonColor = false,
                Text = text,
                TextSize = 12,
                Font = Fonts.Body,
                TextColor3 = Theme.AccentLight,
                BackgroundColor3 = Theme.Element,
                BackgroundTransparency = 0.2,
                BorderSizePixel = 0,
                Position = UDim2.fromOffset(cursor, 56),
                Size = UDim2.fromOffset(buttonWidth, 28),
            }, toast)
            round(button, 8)
            outline(button, WHITE, 0.8, 1)
            button.MouseEnter:Connect(function()
                tween(button, {BackgroundTransparency = 0, TextColor3 = WHITE}, 0.15)
            end)
            button.MouseLeave:Connect(function()
                tween(button, {BackgroundTransparency = 0.2, TextColor3 = Theme.AccentLight}, 0.2)
            end)
            button.MouseButton1Click:Connect(function()
                fire(action.Callback, handleObject)
                if action.Dismiss ~= false then
                    dismiss()
                end
            end)
            cursor += buttonWidth + 8
        end

        toast.MouseButton1Click:Connect(function()
            if opts.ClickToDismiss ~= false and not hasActions and opts.Type ~= "Loading" then
                dismiss()
            end
        end)

        function handleObject:Update(new)
            if closed then
                return
            end
            for key, value in pairs(new or {}) do
                opts[key] = value
            end
            paint()
            if new and (new.Duration ~= nil or new.Type ~= nil) then
                schedule()
            end
        end
        function handleObject:Dismiss()
            dismiss()
        end
        function handleObject:IsOpen()
            return not closed
        end

        paint()
        schedule()
        tween(toast, {Position = UDim2.new(0, 0, 0, 0)}, 0.5, Style.Quint)
        task.delay(0.35, function()
            if heading.Parent then
                headingShine:Play(0.7)
            end
        end)
        table.insert(window.Toasts, dismiss)
        if #window.Toasts > 5 then
            local oldest = table.remove(window.Toasts, 1)
            oldest()
        end
        return handleObject
    end

    function window:SaveConfig(configName)
        configName = configName or "default"
        local data = {}
        for flag, object in pairs(window.Flags) do
            local ok, value = pcall(object.Get, object)
            if ok and value ~= nil then
                data[flag] = typeof(value) == "EnumItem" and value.Name or value
            end
        end
        return pcall(function()
            for _, folder in ipairs({"NovaUI", "NovaUI/" .. name}) do
                if not isfolder(folder) then
                    makefolder(folder)
                end
            end
            writefile("NovaUI/" .. name .. "/" .. configName .. ".json", HttpService:JSONEncode(data))
        end)
    end

    function window:LoadConfig(configName)
        configName = configName or "default"
        local ok, data = pcall(function()
            return HttpService:JSONDecode(readfile("NovaUI/" .. name .. "/" .. configName .. ".json"))
        end)
        if not ok or type(data) ~= "table" then
            return false
        end
        for flag, value in pairs(data) do
            local object = window.Flags[flag]
            if object and object.Set then
                pcall(object.Set, object, value)
            end
        end
        return true
    end

    function window:ListConfigs()
        local result = {}
        pcall(function()
            for _, path in ipairs(listfiles("NovaUI/" .. name)) do
                local file = string.match(string.gsub(path, "\\", "/"), "([^/]+)%.json$")
                if file then
                    table.insert(result, file)
                end
            end
        end)
        return result
    end

    local function lockReason(entry)
        if entry.Manual then
            return entry.ManualReason
        end
        if entry.Auto then
            return entry.AutoReason
        end
        if entry.Global then
            return entry.GlobalReason
        end
        return nil
    end

    local function isLocked(entry)
        return entry.Manual or entry.Auto or entry.Global
    end

    local function lockFeedback(entry)
        tween(entry.ChipScale, {Scale = 1.35}, 0.12, Style.Quad)
        task.delay(0.12, function()
            if entry.ChipScale.Parent then
                tween(entry.ChipScale, {Scale = 1}, 0.45, Style.Back)
            end
        end)
        local stroke = entry.Frame:FindFirstChildOfClass("UIStroke")
        if stroke then
            tween(stroke, {Color = Theme.Danger, Transparency = 0.05}, 0.12)
            task.delay(0.3, function()
                if stroke.Parent then
                    tween(stroke, {Color = WHITE, Transparency = 0.78}, 0.4)
                end
            end)
        end
        local pop = entry.Frame:FindFirstChild("Pop")
        if pop then
            tween(pop, {Scale = 0.975}, 0.08)
            task.delay(0.08, function()
                if pop.Parent then
                    tween(pop, {Scale = 1}, 0.45, Style.Quint)
                end
            end)
        end
        if entry.NotifyLocked ~= false and os.clock() - entry.LastNotice > 1.5 then
            entry.LastNotice = os.clock()
            window:Notify({Title = "Locked", Content = lockReason(entry) or "This option is locked", Type = "Warning", Duration = 2.5, Icon = "lock"})
        end
        fire(entry.OnLockedClick, lockReason(entry))
    end

    local function applyLock(entry)
        local locked = isLocked(entry)
        if locked and not entry.Cover then
            entry.Cover = make("TextButton", {
                Name = "LockCover",
                Text = "",
                AutoButtonColor = false,
                BackgroundColor3 = Color3.new(0, 0, 0),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Size = UDim2.fromScale(1, 1),
                ZIndex = 20,
                Visible = false,
            }, entry.Frame)
            local corner = entry.Frame:FindFirstChildOfClass("UICorner")
            if corner then
                make("UICorner", {CornerRadius = corner.CornerRadius}, entry.Cover)
            end
            local chip = sphere(entry.Cover, {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = entry.LockPos,
                Size = UDim2.fromOffset(28, 28),
                Gradient = ColorSequence.new(rgb(190, 190, 197)),
                ZIndex = 21,
            })
            entry.ChipScale = make("UIScale", {Scale = 0}, chip)
            local chipIcon = drawIcon(chip, "lock", 13, WHITE)
            chipIcon.Holder.Position = UDim2.fromScale(0.5, 0.5)
            chipIcon.Holder.ZIndex = 24
            entry.Cover.MouseButton1Click:Connect(function()
                lockFeedback(entry)
            end)
        end
        if not entry.Cover then
            return
        end
        if locked then
            entry.Cover.Visible = true
            tween(entry.Cover, {BackgroundTransparency = 0.5}, 0.25)
            tween(entry.ChipScale, {Scale = 1}, 0.45, Style.Back)
            if entry.Object.Close then
                pcall(entry.Object.Close, entry.Object)
            end
        else
            tween(entry.Cover, {BackgroundTransparency = 1}, 0.25)
            tween(entry.ChipScale, {Scale = 0}, 0.25, Style.Quint)
            task.delay(0.28, function()
                if entry.Cover and not isLocked(entry) then
                    entry.Cover.Visible = false
                end
            end)
        end
    end

    local function flagValue(flag)
        local target = window.Flags[flag]
        if not target or not target.Get then
            return nil
        end
        local ok, value = pcall(target.Get, target)
        if ok then
            return value
        end
        return nil
    end

    local function truthy(value)
        if type(value) == "table" then
            return next(value) ~= nil
        end
        return value ~= nil and value ~= false and value ~= ""
    end

    local function requirementMet(requirement)
        local kind = type(requirement)
        if kind == "function" then
            local ok, result, reason = pcall(requirement)
            return ok and result == true, reason or "Locked"
        elseif kind == "string" then
            return truthy(flagValue(requirement)), "Requires " .. requirement
        elseif kind == "table" then
            local value = flagValue(requirement.Flag)
            local met
            if requirement.Value ~= nil then
                met = value == requirement.Value
            else
                met = truthy(value)
            end
            if requirement.Not then
                met = not met
            end
            return met, requirement.Reason or ("Requires " .. tostring(requirement.Flag))
        end
        return true, nil
    end

    function window:Evaluate()
        for _, entry in ipairs(window.Registry) do
            if entry.Requires ~= nil then
                local met, reason = requirementMet(entry.Requires)
                local newAuto = not met
                local newReason = entry.RequiresReason or reason
                if newAuto ~= entry.Auto or newReason ~= entry.AutoReason then
                    entry.Auto = newAuto
                    entry.AutoReason = newReason
                    applyLock(entry)
                end
            end
        end
    end

    function window:LockAll(state, reason)
        window.GlobalLocked = state == true
        window.GlobalReason = reason or "Everything is locked"
        for _, entry in ipairs(window.Registry) do
            if not entry.Exempt then
                entry.Global = window.GlobalLocked
                entry.GlobalReason = window.GlobalReason
                applyLock(entry)
            end
        end
        refreshLockButton()
    end

    if lockButton then
        link(lockButton.MouseButton1Click, function()
            window:LockAll(not window.GlobalLocked, "Locked from the toolbar")
            window:Notify({
                Title = window.GlobalLocked and "Controls locked" or "Controls unlocked",
                Content = window.GlobalLocked and "Interaction is frozen" or "Everything is available again",
                Type = window.GlobalLocked and "Warning" or "Success",
                Duration = 2.2,
                Icon = window.GlobalLocked and "lock" or "lock-open",
            })
        end)
    end
    if options.LockAll then
        window:LockAll(true)
    end

    local function register(tab, opts, object, frame, lockPos)
        registryOrder += 1
        local entry = {
            Object = object,
            Frame = frame,
            Tab = tab,
            TabName = tab.Name,
            Name = tostring(opts.Name or ""),
            Description = tostring(opts.Description or ""),
            Keywords = opts.Keywords,
            Requires = opts.Requires,
            RequiresReason = opts.RequiresReason,
            Exempt = opts.LockExempt == true,
            NotifyLocked = opts.LockNotify,
            OnLockedClick = opts.OnLockedClick,
            LockPos = lockPos or UDim2.new(1, -26, 0.5, 0),
            Section = tab.CurrentSection,
            Order = registryOrder,
            LastNotice = 0,
            Manual = false,
            Auto = false,
            Global = false,
        }
        table.insert(window.Registry, entry)
        table.insert(tab.Items, entry)

        function object:SetLocked(state, reason)
            entry.Manual = state == true
            entry.ManualReason = reason
            applyLock(entry)
        end
        function object:IsLocked()
            return isLocked(entry)
        end
        function object:SetEnabled(state)
            object:SetLocked(not state, "Disabled")
        end
        function object:SetVisible(state)
            frame.Visible = state
        end
        function object:Destroy()
            if opts.Flag and window.Flags[opts.Flag] == object then
                window.Flags[opts.Flag] = nil
            end
            for index, value in ipairs(window.Registry) do
                if value == entry then
                    table.remove(window.Registry, index)
                    break
                end
            end
            for index, value in ipairs(tab.Items) do
                if value == entry then
                    table.remove(tab.Items, index)
                    break
                end
            end
            frame:Destroy()
        end

        if opts.Flag then
            window.Flags[opts.Flag] = object
        end
        if opts.Locked then
            object:SetLocked(true, opts.LockReason or "Locked")
        end
        if window.GlobalLocked and not entry.Exempt then
            entry.Global = true
            entry.GlobalReason = window.GlobalReason
            applyLock(entry)
        end
        window:Evaluate()
        return object
    end

    function window:Tab(tabName, iconName, builder)
        local tab = {Entries = {}, Items = {}, Sections = {}, Name = tabName, IconName = iconName or "house", Builder = builder}
        local index = #window.Tabs + 1
        local order = 0
        local hovered = false
        local function nextOrder()
            order += 1
            return order
        end

        local button = make("TextButton", {
            Name = tabName,
            AutoButtonColor = false,
            Text = "",
            Position = UDim2.fromOffset(0, (index - 1) * (tabHeight + tabGap)),
            Size = UDim2.new(1, 0, 0, tabHeight),
            BackgroundColor3 = Theme.Accent,
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
        }, tabScroll)
        round(button, 12)
        tabScroll.CanvasSize = UDim2.fromOffset(0, index * (tabHeight + tabGap))

        local icon = drawIcon(button, tab.IconName, 18, Theme.SubText)
        local iconRest = compact and UDim2.fromScale(0.5, 0.5) or UDim2.new(0, 26, 0.5, 0)
        local iconNudge = compact and UDim2.fromScale(0.5, 0.5) or UDim2.new(0, 31, 0.5, 0)
        icon.Holder.Position = iconRest
        local caption, shine
        if not compact then
            caption = textLabel(button, tabName, 14, Theme.SubText)
            caption.Position = UDim2.fromOffset(48, 0)
            caption.Size = UDim2.new(1, -56, 1, 0)
            shine = textShine(caption)
        end

        local function refresh()
            local selected = window.Current == tab
            icon:SetColor(hovered and WHITE or (selected and WHITE or Theme.SubText), 0.2)
            if caption then
                tween(caption, {TextColor3 = (selected or hovered) and WHITE or Theme.SubText}, 0.2)
            end
        end

        bindHover(button, {BackgroundTransparency = 1}, {BackgroundTransparency = 0.86}, nil, function()
            hovered = true
            refresh()
            tween(icon.Holder, {Position = iconNudge}, 0.4, Style.Back)
            if shine then
                shine:Play(0.7)
            end
        end, function()
            hovered = false
            refresh()
            tween(icon.Holder, {Position = iconRest}, 0.35, Style.Quint)
        end)

        local page = make("ScrollingFrame", {
            Name = tabName,
            Visible = false,
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ScrollBarThickness = 0,
            ScrollBarImageColor3 = Theme.Stroke,
            CanvasSize = UDim2.new(),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollingDirection = Enum.ScrollingDirection.Y,
        }, pages)
        padding(page, 4, 6, 12, 12)
        make("UIListLayout", {Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder}, page)
        tab.Page = page
        link(page:GetPropertyChangedSignal("CanvasPosition"), leaveAllHovers)

        function tab:Build()
            if tab.Builder then
                local run = tab.Builder
                tab.Builder = nil
                run(tab)
            end
        end

        function tab:Select()
            if window.Current == tab then
                return
            end
            leaveAllHovers()
            local previousTab = window.Current
            window.Current = tab
            if previousTab then
                previousTab:Deselect()
            end
            movePill(index, previousTab == nil)
            refresh()
            if shine then
                shine:Play(0.8)
            end
            if tab.Builder then
                task.spawn(function()
                    tab:Build()
                end)
            end
            page.Position = UDim2.fromOffset(0, 14)
            page.Visible = true
            tween(page, {Position = UDim2.fromOffset(0, 0)}, 0.45, Style.Quint)
            for position, pop in ipairs(tab.Entries) do
                if pop.Parent and position <= 8 then
                    pop.Scale = 0.97
                    task.delay(0.035 * position, function()
                        if pop.Parent then
                            tween(pop, {Scale = 1}, 0.5, Style.Quint)
                        end
                    end)
                end
            end
        end

        function tab:Deselect()
            page.Visible = false
            refresh()
        end

        function tab:SetLocked(state, reason)
            for _, entry in ipairs(tab.Items) do
                entry.Object:SetLocked(state, reason)
            end
        end

        link(button.MouseButton1Click, function()
            tab:Select()
        end)

        local elementGradient = ColorSequence.new(rgb(25, 25, 28))
        local NORMAL = {BackgroundTransparency = 0.08}
        local HOVER = {BackgroundTransparency = 0}

        local function element(elementHeight, class, glossPixels)
            budget()
            local frame = bubble(page, {
                Class = class,
                Name = "Element",
                Size = UDim2.new(1, 0, 0, elementHeight),
                Radius = UDim.new(0, 12),
                Tint = Theme.Element,
                Gradient = elementGradient,
                Alpha = 0,
                RimTransparency = 0.62,
                LayoutOrder = nextOrder(),
                Clip = true,
                GlossHeight = 0.4,
                GlossAlpha = 0.95,
                GlossPixels = glossPixels,
            })
            local pop = make("UIScale", {Name = "Pop", Scale = 1}, frame)
            table.insert(tab.Entries, pop)
            return frame, pop
        end

        local function resize(frame, newHeight)
            frame.Size = UDim2.new(1, 0, 0, newHeight)
        end

        local function hoverElement(target, shineObject, iconObject, source, restColor)
            bindHover(target, NORMAL, HOVER, source, function()
                if shineObject then
                    shineObject:Play(0.75)
                end
                if iconObject then
                    iconObject:SetColor(WHITE)
                end
            end, function()
                if iconObject then
                    iconObject:SetColor(restColor and restColor() or Theme.SubText)
                end
            end)
        end

        function tab:Section(text)
            local holder = make("Frame", {Name = "Section", Size = UDim2.new(1, 0, 0, 28), BackgroundTransparency = 1, LayoutOrder = nextOrder()}, page)
            make("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, HorizontalAlignment = Enum.HorizontalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 12)}, holder)
            local labelText = string.upper(text)
            local labelWidth = math.ceil(measureWidth(labelText, 11, Fonts.Heading))
            local function line(order, fade)
                local bar = make("Frame", {Size = UDim2.new(0, 0, 0, 1), BackgroundColor3 = Theme.SubText, BorderSizePixel = 0, LayoutOrder = order}, holder)
                make("UIFlexItem", {FlexMode = Enum.UIFlexMode.Fill}, bar)
                make("UIGradient", {Transparency = fade}, bar)
            end
            line(1, NumberSequence.new({kp(0, 1), kp(1, 0.7)}))
            local label = textLabel(holder, labelText, 11, Theme.SubText, Fonts.Heading, Enum.TextXAlignment.Center)
            label.TextTruncate = Enum.TextTruncate.None
            label.Size = UDim2.fromOffset(labelWidth + 4, 28)
            label.LayoutOrder = 2
            line(3, NumberSequence.new({kp(0, 0.7), kp(1, 1)}))
            local section = {Label = holder, Shown = false}
            table.insert(tab.Sections, section)
            tab.CurrentSection = section
            return holder
        end

        function tab:Collapsible(opts)
            opts = type(opts) == "table" and opts or {Name = tostring(opts)}
            local open = opts.Open == true
            local holder = make("Frame", {Name = "Collapsible", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = nextOrder()}, page)
            make("UIListLayout", {Padding = UDim.new(0, 0), SortOrder = Enum.SortOrder.LayoutOrder}, holder)
            local head = make("TextButton", {Text = "", AutoButtonColor = false, BorderSizePixel = 0, BackgroundColor3 = Theme.Surface, Size = UDim2.new(1, 0, 0, 38), LayoutOrder = 1}, holder)
            round(head, 12)
            outline(head, Theme.Stroke, 0, 1)
            local label = textLabel(head, opts.Name or "Section", 14, Theme.Text, Fonts.Heading)
            label.Position = UDim2.fromOffset(12, 0)
            label.Size = UDim2.new(1, -44, 1, 0)
            local mark = textLabel(head, "", 16, Theme.SubText, Fonts.Heading, Enum.TextXAlignment.Center)
            mark.Position = UDim2.new(1, -32, 0, 0)
            mark.Size = UDim2.fromOffset(24, 38)
            local clip = make("Frame", {Name = "Clip", BackgroundTransparency = 1, ClipsDescendants = true, Size = UDim2.new(1, 0, 0, 0), LayoutOrder = 2}, holder)
            local body = make("Frame", {Name = "Body", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y}, clip)
            local layout = make("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, body)
            make("UIPadding", {PaddingTop = UDim.new(0, 6), PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 2), PaddingBottom = UDim.new(0, 2)}, body)
            local position, velocity = 0, 0
            local running = false
            local function targetHeight()
                return open and (layout.AbsoluteContentSize.Y + 8) or 0
            end
            local function setHeight(value)
                position = value
                clip.Size = UDim2.new(1, 0, 0, math.max(0, math.floor(value + 0.5)))
            end
            local function drive()
                if running then
                    return
                end
                running = true
                clip.ClipsDescendants = true
                body.Visible = true
                local connection
                connection = RunService.RenderStepped:Connect(function(dt)
                    dt = math.min(dt, 1 / 30)
                    local target = targetHeight()
                    local force = (target - position) * 240 - velocity * 26
                    velocity += force * dt
                    local nextPos = position + velocity * dt
                    if open and nextPos >= target then
                        nextPos = target
                        velocity = 0
                    end
                    setHeight(nextPos)
                    if open and target - position < 0.5 then
                        connection:Disconnect()
                        running = false
                        velocity = 0
                        setHeight(target)
                        clip.ClipsDescendants = false
                        body.Visible = true
                        return
                    end
                    if math.abs(target - position) < 0.4 and math.abs(velocity) < 2 then
                        connection:Disconnect()
                        running = false
                        velocity = 0
                        setHeight(target)
                        clip.ClipsDescendants = not open
                        body.Visible = open
                    end
                end)
            end
            local function refresh(animate)
                mark.Text = open and "-" or "+"
                tween(head, {BackgroundColor3 = open and Theme.ElementHover or Theme.Surface}, 0.2)
                if animate then
                    drive()
                else
                    setHeight(targetHeight())
                    clip.ClipsDescendants = not open
                    body.Visible = open
                end
            end
            layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
                if not running then
                    setHeight(targetHeight())
                end
            end)
            refresh(false)
            head.MouseButton1Click:Connect(function() open = not open refresh(true) end)
            local api = {}
            function api:Flip() open = not open refresh(true) end
            function api:SetOpen(state) open = state == true refresh(true) end
            return setmetatable(api, {__index = function(_, key)
                local method = tab[key]
                if type(method) ~= "function" then return nil end
                return function(_, ...)
                    local previous = page
                    local entryCount = #tab.Entries
                    page = body
                    local result = table.pack(pcall(method, tab, ...))
                    page = previous
                    for index = #tab.Entries, entryCount + 1, -1 do
                        table.remove(tab.Entries, index)
                    end
                    assert(result[1], result[2])
                    return table.unpack(result, 2, result.n)
                end
            end})
        end

        function tab:Bento(cards)
            local holder = make("Frame", {Name = "Bento", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = nextOrder()}, page)
            make("UIListLayout", {Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}, holder)
            local objects, row, used = {}, nil, 0
            for index, card in ipairs(cards) do
                local span = card.Wide and 2 or 1
                if not row or used + span > 2 then
                    row = make("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, card.Wide and 96 or 80), LayoutOrder = index}, holder)
                    make("UIListLayout", {Padding = UDim.new(0, 8), FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder}, row)
                    used = 0
                end
                used += span
                local box = make("TextButton", {Text = "", AutoButtonColor = false, BorderSizePixel = 0, BackgroundColor3 = Theme.Surface, ClipsDescendants = true, Size = span == 2 and UDim2.fromScale(1, 1) or UDim2.new(0.5, -4, 1, 0), LayoutOrder = index}, row)
                round(box, 12)
                outline(box, Theme.Stroke, 0, 1)
                padding(box, 12, 10)
                local title = textLabel(box, card.Title or "", 12, Theme.SubText)
                title.Size = UDim2.new(1, 0, 0, 14)
                local value = textLabel(box, card.Value or "", card.Wide and 22 or 18, Theme.Text, Fonts.Heading)
                value.Position = UDim2.fromOffset(0, 20)
                value.Size = UDim2.new(1, 0, 0, 26)
                if card.Description then
                    local info = textLabel(box, card.Description, 11, Theme.SubText)
                    info.Position = UDim2.new(0, 0, 1, -14)
                    info.Size = UDim2.new(1, 0, 0, 14)
                end
                if card.Callback then
                    box.MouseEnter:Connect(function() box.BackgroundColor3 = Theme.ElementHover end)
                    box.MouseLeave:Connect(function() box.BackgroundColor3 = Theme.Surface end)
                    box.MouseButton1Click:Connect(function() fire(card.Callback) end)
                end
                objects[index] = {SetValue = function(_, text) value.Text = tostring(text) end}
            end
            return objects
        end

        function tab:Divider()
            local line = make("Frame", {
                Size = UDim2.new(1, -24, 0, 1),
                BackgroundColor3 = Theme.AccentLight,
                BorderSizePixel = 0,
                LayoutOrder = nextOrder(),
            }, page)
            make("UIGradient", {Transparency = NumberSequence.new({kp(0, 1), kp(0.5, 0.82), kp(1, 1)})}, line)
            return line
        end

        function tab:Label(text)
            local label = make("TextLabel", {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Text = text,
                TextWrapped = true,
                TextSize = 13,
                Font = Fonts.Body,
                TextColor3 = Theme.SubText,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Top,
                LayoutOrder = nextOrder(),
            }, page)
            padding(label, 8, 2, 8, 2)
            local object = {}
            function object:Set(value)
                label.Text = value
            end
            function object:SetVisible(state)
                label.Visible = state
            end
            return object
        end

        function tab:Paragraph(opts)
            opts = opts or {}
            local titleText = tostring(opts.Title or "")
            local contentText = tostring(opts.Content or "")
            local textWidth = contentWidth - 40
            local textHeight = math.ceil(measureHeight(contentText, 13, Fonts.Body, textWidth))
            local titleHeight = titleText ~= "" and 22 or 0
            local frame = element(16 + titleHeight + textHeight + 16)
            local heading = textLabel(frame, titleText, 11, Theme.Text, Fonts.Heading)
            heading.Position = UDim2.fromOffset(20, 16)
            heading.Size = UDim2.new(1, -40, 0, 16)
            heading.Visible = titleText ~= ""
            local bodyText = textLabel(frame, contentText, 13, Theme.SubText)
            bodyText.TextWrapped = true
            bodyText.TextTruncate = Enum.TextTruncate.None
            bodyText.TextYAlignment = Enum.TextYAlignment.Top
            bodyText.Position = UDim2.fromOffset(20, 16 + titleHeight)
            bodyText.Size = UDim2.new(1, -40, 0, textHeight)
            local object = {}
            function object:SetTitle(value)
                heading.Text = tostring(value)
                heading.Visible = tostring(value) ~= ""
            end
            function object:SetContent(value)
                local text = tostring(value)
                bodyText.Text = text
                local newHeight = math.ceil(measureHeight(text, 13, Fonts.Body, textWidth))
                bodyText.Size = UDim2.new(1, -40, 0, newHeight)
                resize(frame, 16 + titleHeight + newHeight + 16)
            end
            local info = setmetatable({Name = opts.Title, Description = opts.Content}, {__index = opts})
            return register(tab, info, object, frame, UDim2.new(1, -26, 0, 23))
        end

        function tab:Banner(opts)
            opts = opts or {}
            local side = opts.Layout == "Side"
            local bannerHeight = math.clamp(opts.Height or (side and 96 or 132), 64, 320)
            local frame, pop = element(bannerHeight, "TextButton")
            local imageObject, textHolder, zoom
            if side then
                local pad = 8
                imageObject = imageView(frame, opts.Image, {
                    Radius = 10,
                    Size = UDim2.fromOffset(bannerHeight - pad * 2, bannerHeight - pad * 2),
                    Position = UDim2.fromOffset(pad, pad),
                })
                textHolder = make("Frame", {
                    BackgroundTransparency = 1,
                    Position = UDim2.fromOffset(bannerHeight + 6, 0),
                    Size = UDim2.new(1, -(bannerHeight + 24), 1, 0),
                }, frame)
                make("UIListLayout", {Padding = UDim.new(0, 3), VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder}, textHolder)
            else
                local canvas = make("CanvasGroup", {Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0}, frame)
                round(canvas, 12)
                imageObject = imageView(canvas, opts.Image, {
                    Radius = 12,
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Position = UDim2.fromScale(0.5, 0.5),
                    Size = UDim2.fromScale(1, 1),
                })
                zoom = make("UIScale", {Scale = 1}, imageObject.View)
                local shade = make("Frame", {Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), BorderSizePixel = 0}, canvas)
                round(shade, 12)
                make("UIGradient", {Transparency = NumberSequence.new({kp(0, 0.82), kp(0.45, 0.55), kp(1, 0.06)}), Rotation = 90}, shade)
                textHolder = make("Frame", {
                    BackgroundTransparency = 1,
                    AnchorPoint = Vector2.new(0, 1),
                    Position = UDim2.new(0, 20, 1, -16),
                    Size = UDim2.new(1, -40, 0, 0),
                    AutomaticSize = Enum.AutomaticSize.Y,
                }, frame)
                make("UIListLayout", {Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder}, textHolder)
            end
            local heading = make("TextLabel", {
                BackgroundTransparency = 1,
                Text = tostring(opts.Title or ""),
                TextSize = 12,
                Font = Fonts.Heading,
                TextColor3 = WHITE,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextTruncate = Enum.TextTruncate.AtEnd,
                Size = UDim2.new(1, 0, 0, 18),
                LayoutOrder = 1,
            }, textHolder)
            local description = make("TextLabel", {
                BackgroundTransparency = 1,
                Text = tostring(opts.Description or ""),
                TextSize = 13,
                Font = Fonts.Body,
                TextColor3 = rgb(242, 242, 244),
                TextWrapped = true,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Top,
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                Visible = opts.Description ~= nil and opts.Description ~= "",
                LayoutOrder = 2,
            }, textHolder)
            if opts.Badge then
                local badge = bubble(frame, {
                    Position = UDim2.fromOffset(14, 14),
                    Size = UDim2.fromOffset(measureWidth(tostring(opts.Badge), 9, Fonts.Heading) + 24, 24),
                    Radius = PILL,
                    Gradient = HOLO_SOFT,
                    Alpha = 0.05,
                    RimTransparency = 0.4,
                    GlossHeight = 0.46,
                    ZIndex = 3,
                })
                local badgeLabel = textLabel(badge, string.upper(tostring(opts.Badge)), 9, WHITE, Fonts.Heading, Enum.TextXAlignment.Center)
                badgeLabel.TextTruncate = Enum.TextTruncate.None
                badgeLabel.ZIndex = 4
            end
            bindHover(frame, NORMAL, HOVER, nil, function()
                if zoom then
                    tween(zoom, {Scale = 1.06}, 0.7, Style.Quint)
                end
            end, function()
                if zoom then
                    tween(zoom, {Scale = 1}, 0.6, Style.Quint)
                end
            end)
            link(frame.MouseButton1Down, function()
                tween(pop, {Scale = 0.98}, 0.08)
            end)
            link(frame.MouseButton1Up, function()
                tween(pop, {Scale = 1.01}, 0.4, Style.Quint)
            end)
            link(frame.MouseButton1Click, function()
                fire(opts.Callback)
            end)
            local object = {}
            function object:SetTitle(value)
                heading.Text = tostring(value)
            end
            function object:SetDescription(value)
                description.Text = tostring(value)
                description.Visible = tostring(value) ~= ""
            end
            function object:SetImage(value)
                imageObject:Set(value)
            end
            local info = setmetatable({Name = opts.Title, Description = opts.Description}, {__index = opts})
            return register(tab, info, object, frame, UDim2.new(1, -26, 0, 23))
        end

        function tab:Image(opts)
            opts = opts or {}
            local frame = element(math.clamp(opts.Height or 160, 60, 420))
            local imageObject = imageView(frame, opts.Image, {
                Radius = 12,
                ScaleType = opts.ScaleType or Enum.ScaleType.Crop,
            })
            local object = {}
            function object:SetImage(value)
                imageObject:Set(value)
            end
            local info = setmetatable({Name = opts.Caption or opts.Name or "", Description = opts.Description}, {__index = opts})
            return register(tab, info, object, frame, UDim2.new(1, -26, 0, 23))
        end

        function tab:Search(opts)
            opts = opts or {}
            local frame = element(46)
            local frameStroke = frame:FindFirstChildOfClass("UIStroke")
            local searchIcon = drawIcon(frame, "search", 18, Theme.SubText)
            searchIcon.Holder.Position = UDim2.new(0, 28, 0.5, 0)
            local box = make("TextBox", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(50, 0),
                Size = UDim2.new(1, -90, 1, 0),
                Text = "",
                PlaceholderText = opts.Placeholder or "Search this tab...",
                PlaceholderColor3 = Theme.SubText,
                TextColor3 = Theme.Text,
                TextSize = 14,
                Font = Fonts.Body,
                TextXAlignment = Enum.TextXAlignment.Left,
                ClearTextOnFocus = false,
            }, frame)
            local clear = make("TextButton", {
                AutoButtonColor = false,
                Text = "",
                BackgroundColor3 = Theme.ElementHover,
                BorderSizePixel = 0,
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -12, 0.5, 0),
                Size = UDim2.fromOffset(24, 24),
                Visible = false,
            }, frame)
            round(clear, PILL)
            local clearIcon = drawIcon(clear, "x", 12, Theme.SubText)
            clearIcon.Holder.Position = UDim2.fromScale(0.5, 0.5)
            local empty = make("TextLabel", {
                Size = UDim2.new(1, 0, 0, 40),
                BackgroundTransparency = 1,
                Text = "No matching options",
                TextSize = 13,
                Font = Fonts.Body,
                TextColor3 = Theme.SubText,
                LayoutOrder = 1000000,
                Visible = false,
            }, page)

            local function matches(entry, query)
                return string.find(string.lower(entry.Name), query, 1, true) ~= nil
                    or string.find(string.lower(entry.Description or ""), query, 1, true) ~= nil
                    or (entry.Keywords ~= nil and string.find(string.lower(tostring(entry.Keywords)), query, 1, true) ~= nil)
            end

            local function applyFilter(text)
                local query = string.lower(text)
                local any = false
                for _, section in ipairs(tab.Sections) do
                    section.Shown = false
                end
                for _, entry in ipairs(tab.Items) do
                    local show = query == "" or matches(entry, query)
                    if entry.Frame.Visible ~= show then
                        entry.Frame.Visible = show
                        if show then
                            local pop = entry.Frame:FindFirstChild("Pop")
                            if pop then
                                pop.Scale = 0.95
                                tween(pop, {Scale = 1}, 0.35, Style.Back)
                            end
                        end
                    end
                    if show then
                        any = true
                        if entry.Section then
                            entry.Section.Shown = true
                        end
                    end
                end
                for _, section in ipairs(tab.Sections) do
                    section.Label.Visible = query == "" or section.Shown
                end
                empty.Visible = query ~= "" and not any
                clear.Visible = query ~= ""
            end

            link(box:GetPropertyChangedSignal("Text"), function()
                applyFilter(box.Text)
            end)
            link(box.Focused, function()
                tween(frameStroke, {Color = Theme.AccentLight, Transparency = 0.1}, 0.2)
                searchIcon:SetColor(Theme.AccentLight)
            end)
            link(box.FocusLost, function()
                tween(frameStroke, {Color = WHITE, Transparency = 0.78}, 0.25)
                searchIcon:SetColor(Theme.SubText)
            end)
            link(clear.MouseButton1Click, function()
                box.Text = ""
            end)

            local object = {}
            function object:Set(value)
                box.Text = tostring(value)
            end
            function object:Get()
                return box.Text
            end
            function object:Focus()
                box:CaptureFocus()
            end
            return object
        end

        function tab:Button(opts)
            local frame, pop = element(46, "TextButton")
            local label, labelIcon, labelShine, rowHeight = captionRow(frame, opts.Name, opts.Icon, 46, opts.Description, contentWidth)
            resize(frame, rowHeight)
            hoverElement(frame, labelShine, labelIcon)
            local arrow = drawIcon(frame, "chevron-right", 16, Theme.SubText)
            arrow.Holder.Position = UDim2.new(1, -26, 0.5, 0)
            link(frame.MouseButton1Down, function()
                tween(pop, {Scale = 0.965}, 0.08)
            end)
            link(frame.MouseButton1Up, function()
                tween(pop, {Scale = 1.01}, 0.4, Style.Quint)
            end)
            link(frame.MouseButton1Click, function()
                fire(opts.Callback)
            end)
            local object = {}
            function object:SetText(value)
                label.Text = value
            end
            return register(tab, opts, object, frame, UDim2.new(1, -26, 0.5, 0))
        end

        function tab:Toggle(opts)
            local state = opts.Default == true
            local frame = element(46, "TextButton")
            local label, labelIcon, labelShine, rowHeight = captionRow(frame, opts.Name, opts.Icon, 88, opts.Description, contentWidth)
            resize(frame, rowHeight)
            if labelIcon and state then
                labelIcon:SetColor(Theme.AccentLight, 0)
            end
            hoverElement(frame, labelShine, labelIcon, nil, function()
                return state and Theme.AccentLight or Theme.SubText
            end)
            local track = bubble(frame, {
                Name = "Track",
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -16, 0.5, 0),
                Size = UDim2.fromOffset(54, 28),
                Radius = PILL,
                Tint = rgb(25, 25, 28),
                Alpha = 0.05,
                RimTransparency = 0.6,
                Gloss = false,
            })
            local fill = make("Frame", {
                Name = "Fill",
                Size = UDim2.fromScale(1, 1),
                BackgroundColor3 = WHITE,
                BackgroundTransparency = state and 0 or 1,
                BorderSizePixel = 0,
            }, track)
            round(fill, PILL)
            make("UIGradient", {Color = HOLO, Rotation = 0}, fill)
            local knob = sphere(track, {
                AnchorPoint = Vector2.new(0, 0.5),
                Position = state and UDim2.new(1, -25, 0.5, 0) or UDim2.new(0, 3, 0.5, 0),
                Size = UDim2.fromOffset(22, 22),
                ZIndex = 3,
            })

            local object = {}
            function object:Set(value, silent)
                state = value == true
                tween(fill, {BackgroundTransparency = state and 0 or 1}, 0.25)
                tween(knob, {Position = state and UDim2.new(1, -25, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)}, 0.5, Style.Back)
                if labelIcon then
                    labelIcon:SetColor(state and Theme.AccentLight or Theme.SubText)
                end
                window:Evaluate()
                if not silent then
                    fire(opts.Callback, state)
                end
            end
            function object:Get()
                return state
            end
            link(frame.MouseButton1Down, function()
                tween(knob, {Size = UDim2.fromOffset(28, 22)}, 0.12)
            end)
            link(frame.MouseButton1Up, function()
                tween(knob, {Size = UDim2.fromOffset(22, 22)}, 0.4, Style.Back)
            end)
            link(frame.MouseButton1Click, function()
                object:Set(not state)
            end)
            return register(tab, opts, object, frame, UDim2.new(1, -26, 0.5, 0))
        end

        function tab:Slider(opts)
            local min = opts.Min or 0
            local max = opts.Max or 100
            local increment = opts.Increment or 1
            local range = math.max(max - min, 1e-9)
            local decimals = #(string.match(tostring(increment), "%.(%d+)") or "")
            local value = math.clamp(opts.Default or min, min, max)
            local frame = element(66)
            local label, sliderIcon, labelShine, rowHeight, descLabel = captionRow(frame, opts.Name, opts.Icon, 96, opts.Description, contentWidth)
            if not descLabel then
                label.Position = UDim2.new(0, label.Position.X.Offset, 0, 10)
                label.Size = UDim2.new(1, -(label.Position.X.Offset + 96), 0, 20)
            end
            if sliderIcon then
                sliderIcon.Holder.Position = UDim2.fromOffset(27, descLabel and 17 or 20)
            end
            local barY = descLabel and rowHeight or 46
            resize(frame, barY + 28)
            local readout = textLabel(frame, "", 11, Theme.AccentLight, Fonts.Heading, Enum.TextXAlignment.Right)
            readout.AnchorPoint = Vector2.new(1, 0)
            readout.Position = UDim2.new(1, -20, 0, 10)
            readout.Size = UDim2.new(0, 84, 0, 20)
            local bar = bubble(frame, {
                Name = "Bar",
                Position = UDim2.new(0, 22, 0, barY),
                Size = UDim2.new(1, -44, 0, 10),
                Radius = PILL,
                Tint = rgb(25, 25, 28),
                Alpha = 0.05,
                RimTransparency = 0.7,
                Gloss = false,
            })
            local fill = make("Frame", {Size = UDim2.fromScale(0, 1), BackgroundColor3 = WHITE, BorderSizePixel = 0}, bar)
            round(fill, PILL)
            make("UIGradient", {Color = HOLO, Rotation = 0}, fill)
            local knob = sphere(bar, {
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.new(0, 12, 0.5, 0),
                Size = UDim2.fromOffset(24, 24),
                ZIndex = 3,
            })
            local hit = make("TextButton", {
                AutoButtonColor = false,
                Text = "",
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 12, 0, barY - 14),
                Size = UDim2.new(1, -24, 0, 38),
            }, frame)

            local function knobPosition(alpha)
                return UDim2.new(alpha, math.floor((0.5 - alpha) * 24), 0.5, 0)
            end

            local function apply(raw, silent)
                local clean = tonumber(string.format("%." .. decimals .. "f", math.clamp(raw, min, max)))
                local alpha = (clean - min) / range
                local changed = clean ~= value
                value = clean
                readout.Text = string.format("%." .. decimals .. "f", clean) .. (opts.Suffix or "")
                tween(fill, {Size = UDim2.fromScale(alpha, 1)}, 0.14, Style.Quad)
                tween(knob, {Position = knobPosition(alpha)}, 0.14, Style.Quad)
                if changed then
                    window:Evaluate()
                    if not silent then
                        fire(opts.Callback, clean)
                    end
                end
            end

            local function fromX(px)
                local alpha = math.clamp((px - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
                apply(math.floor((min + range * alpha) / increment + 0.5) * increment)
            end

            local sliding = false
            link(hit.InputBegan, function(input)
                if isPress(input) then
                    sliding = true
                    page.ScrollingEnabled = false
                    tween(knob, {Size = UDim2.fromOffset(30, 30)}, 0.3, Style.Back)
                    labelShine:Play(0.6)
                    fromX(input.Position.X)
                end
            end)
            link(UserInputService.InputChanged, function(input)
                if sliding and isMove(input) then
                    fromX(input.Position.X)
                end
            end)
            link(UserInputService.InputEnded, function(input)
                if sliding and isPress(input) then
                    sliding = false
                    page.ScrollingEnabled = true
                    tween(knob, {Size = UDim2.fromOffset(24, 24)}, 0.4, Style.Back)
                end
            end)
            link(hit.MouseEnter, function()
                if not sliding then
                    tween(knob, {Size = UDim2.fromOffset(28, 28)}, 0.3, Style.Back)
                end
                if sliderIcon then
                    sliderIcon:SetColor(WHITE)
                end
            end)
            link(hit.MouseLeave, function()
                if not sliding then
                    tween(knob, {Size = UDim2.fromOffset(24, 24)}, 0.3, Style.Quint)
                end
                if sliderIcon then
                    sliderIcon:SetColor(Theme.SubText)
                end
            end)

            apply(value, true)
            local object = {}
            function object:Set(newValue, silent)
                apply(tonumber(newValue) or value, silent)
            end
            function object:Get()
                return value
            end
            return register(tab, opts, object, frame, UDim2.new(1, -26, 0, 23))
        end

        function tab:Input(opts)
            local frame = element(46)
            local boxRatio = 0.58
            local label, labelIcon, labelShine, rowHeight = captionRow(frame, opts.Name, opts.Icon, math.floor(contentWidth * boxRatio), opts.Description, contentWidth)
            resize(frame, rowHeight)
            hoverElement(frame, labelShine, labelIcon)
            local well, wellRim = bubble(frame, {
                Name = "Well",
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -8, 0.5, 0),
                Size = UDim2.new(boxRatio, -16, 0, 32),
                Radius = PILL,
                Tint = rgb(25, 25, 28),
                Alpha = 0.04,
                RimTransparency = 0.6,
                Gloss = false,
            })
            local box = make("TextBox", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Text = opts.Default or "",
                PlaceholderText = opts.Placeholder or "Type here",
                PlaceholderColor3 = Theme.SubText,
                TextColor3 = Theme.Text,
                TextSize = 13,
                Font = Fonts.Body,
                TextXAlignment = Enum.TextXAlignment.Left,
                ClearTextOnFocus = opts.ClearOnFocus == true,
                TextTruncate = Enum.TextTruncate.AtEnd,
            }, well)
            padding(box, 14, 0, 14, 0)

            local function sanitize()
                local text = box.Text
                if opts.Numeric then
                    text = (string.gsub(text, "[^%d%.%-]", ""))
                end
                if opts.MaxLength and #text > opts.MaxLength then
                    text = string.sub(text, 1, opts.MaxLength)
                end
                if text ~= box.Text then
                    box.Text = text
                end
            end

            local function valid(text)
                if not opts.Validate then
                    return true
                end
                local ok, result = pcall(opts.Validate, text)
                return ok and result ~= false
            end

            link(box:GetPropertyChangedSignal("Text"), function()
                sanitize()
                if opts.Live then
                    if valid(box.Text) then
                        fire(opts.Callback, box.Text)
                    end
                end
            end)
            link(box.Focused, function()
                tween(wellRim, {Color = Theme.AccentLight, Transparency = 0, Thickness = 2}, 0.25)
            end)
            link(box.FocusLost, function()
                local ok = valid(box.Text)
                tween(wellRim, {Color = ok and WHITE or Theme.Danger, Transparency = ok and 0.6 or 0, Thickness = 1.25}, 0.25)
                window:Evaluate()
                if ok then
                    if not opts.Live then
                        fire(opts.Callback, box.Text)
                    end
                else
                    fire(opts.OnInvalid, box.Text)
                end
            end)
            local object = {}
            function object:Set(value, silent)
                box.Text = tostring(value)
                window:Evaluate()
                if not silent and not opts.Live then
                    fire(opts.Callback, box.Text)
                end
            end
            function object:Get()
                return box.Text
            end
            function object:Focus()
                box:CaptureFocus()
            end
            return register(tab, opts, object, frame, UDim2.new(1, -26, 0.5, 0))
        end
        tab.TextBox = tab.Input

        function tab:Keybind(opts)
            local current = nil
            local listening = false
            local frame = element(46, "TextButton")
            local label, labelIcon, labelShine, rowHeight = captionRow(frame, opts.Name, opts.Icon, 124, opts.Description, contentWidth)
            resize(frame, rowHeight)
            hoverElement(frame, labelShine, labelIcon)
            local chip, chipRim = bubble(frame, {
                Name = "Chip",
                AnchorPoint = Vector2.new(1, 0.5),
                Position = UDim2.new(1, -14, 0.5, 0),
                Size = UDim2.fromOffset(98, 30),
                Radius = PILL,
                Tint = rgb(25, 25, 28),
                Alpha = 0.04,
                RimTransparency = 0.55,
                GlossHeight = 0.46,
            })
            local chipText = textLabel(chip, "NONE", 10, Theme.AccentLight, Fonts.Heading, Enum.TextXAlignment.Center)

            local function show()
                chipText.Text = listening and "..." or (current and string.upper(current.Name) or "NONE")
                tween(chipRim, listening and {Color = Theme.Cyan, Transparency = 0, Thickness = 2} or {Color = WHITE, Transparency = 0.55, Thickness = 1.25}, 0.2)
            end

            local function resolve(value)
                if typeof(value) == "EnumItem" then
                    return value
                end
                if type(value) == "string" then
                    local ok, key = pcall(function()
                        return Enum.KeyCode[value]
                    end)
                    if ok then
                        return key
                    end
                end
                return nil
            end

            local object = {}
            function object:Set(value, silent)
                current = resolve(value)
                listening = false
                show()
                window:Evaluate()
                if not silent then
                    fire(opts.Changed, current)
                end
            end
            function object:Get()
                return current
            end
            link(frame.MouseButton1Click, function()
                listening = not listening
                show()
            end)
            link(UserInputService.InputBegan, function(input, processed)
                if input.UserInputType ~= Enum.UserInputType.Keyboard then
                    return
                end
                if listening then
                    if input.KeyCode == Enum.KeyCode.Escape then
                        object:Set(nil)
                    else
                        object:Set(input.KeyCode)
                    end
                    return
                end
                if not processed and current and input.KeyCode == current and not object:IsLocked() then
                    fire(opts.Callback)
                end
            end)
            object:Set(opts.Default, true)
            return register(tab, opts, object, frame, UDim2.new(1, -26, 0.5, 0))
        end

        local function buildDropdown(opts, multi)
            local options_ = opts.Options or {}
            if opts.Source then
                local ok, result = pcall(opts.Source)
                if ok and type(result) == "table" then
                    options_ = result
                end
            end
            local selected = {}
            local single = nil
            local isOpen = false
            local collapsed = 46
            local itemHeight = 36
            local gap = 6
            local items = {}
            local searchable = opts.Searchable == true
            local searchOffset = searchable and 42 or 0
            local object = {}

            local frame = element(collapsed, nil, 20)
            local header = make("TextButton", {
                AutoButtonColor = false,
                Text = "",
                Size = UDim2.new(1, 0, 0, collapsed),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
            }, frame)
            local label, labelIcon, labelShine, rowHeight = captionRow(header, opts.Name, opts.Icon, math.floor(contentWidth * 0.55), opts.Description, contentWidth)
            collapsed = rowHeight
            resize(frame, collapsed)
            header.Size = UDim2.new(1, 0, 0, collapsed)
            hoverElement(frame, labelShine, labelIcon, header)
            local valueLabel = textLabel(header, "None", 13, Theme.SubText, Fonts.Body, Enum.TextXAlignment.Right)
            valueLabel.Position = UDim2.new(0.45, 0, 0, 0)
            valueLabel.Size = UDim2.new(0.55, -(opts.Source and 82 or 50), 1, 0)
            local arrow = drawIcon(header, "chevron-down", 16, Theme.SubText)
            arrow.Holder.Position = UDim2.new(1, -28, 0.5, 0)

            local refreshIcon
            if opts.Source then
                local refreshButton = make("TextButton", {
                    AutoButtonColor = false,
                    Text = "",
                    BackgroundTransparency = 1,
                    AnchorPoint = Vector2.new(1, 0.5),
                    Position = UDim2.new(1, -46, 0.5, 0),
                    Size = UDim2.fromOffset(28, 28),
                    BorderSizePixel = 0,
                }, header)
                refreshIcon = drawIcon(refreshButton, "refresh-cw", 14, Theme.SubText)
                refreshIcon.Holder.Position = UDim2.fromScale(0.5, 0.5)
                refreshButton.MouseEnter:Connect(function()
                    refreshIcon:SetColor(WHITE)
                end)
                refreshButton.MouseLeave:Connect(function()
                    refreshIcon:SetColor(Theme.SubText)
                end)
                refreshButton.MouseButton1Click:Connect(function()
                    object:Reload()
                end)
            end

            local searchBox
            if searchable then
                local wrap, wrapRim = bubble(frame, {
                    Name = "SearchWell",
                    Position = UDim2.fromOffset(12, collapsed + 2),
                    Size = UDim2.new(1, -24, 0, 34),
                    Radius = PILL,
                    Tint = rgb(25, 25, 28),
                    Alpha = 0.04,
                    RimTransparency = 0.65,
                    Gloss = false,
                })
                local wrapIcon = drawIcon(wrap, "search", 14, Theme.SubText)
                wrapIcon.Holder.Position = UDim2.fromOffset(20, 17)
                searchBox = make("TextBox", {
                    BackgroundTransparency = 1,
                    Position = UDim2.fromOffset(38, 0),
                    Size = UDim2.new(1, -48, 1, 0),
                    Text = "",
                    PlaceholderText = "Search...",
                    PlaceholderColor3 = Theme.SubText,
                    TextColor3 = Theme.Text,
                    TextSize = 13,
                    Font = Fonts.Body,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    ClearTextOnFocus = false,
                }, wrap)
                searchBox.Focused:Connect(function()
                    tween(wrapRim, {Color = Theme.AccentLight, Transparency = 0, Thickness = 2}, 0.2)
                end)
                searchBox.FocusLost:Connect(function()
                    tween(wrapRim, {Color = WHITE, Transparency = 0.65, Thickness = 1.25}, 0.2)
                end)
            end

            local list = make("ScrollingFrame", {
                Position = UDim2.fromOffset(12, collapsed + 4 + searchOffset),
                Size = UDim2.new(1, -24, 0, 0),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ScrollBarThickness = 0,
                ScrollBarImageColor3 = Theme.Stroke,
                CanvasSize = UDim2.new(),
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
            }, frame)
            make("UIListLayout", {Padding = UDim.new(0, gap), SortOrder = Enum.SortOrder.LayoutOrder}, list)

            local function isSelected(option)
                if multi then
                    return selected[option] == true
                end
                return single == option
            end

            local function getSelected()
                local result = {}
                for _, option in ipairs(options_) do
                    if selected[option] then
                        table.insert(result, option)
                    end
                end
                return result
            end

            local function headerText()
                if multi then
                    local picked = getSelected()
                    if #picked == 0 then
                        return "None"
                    end
                    if #picked <= 2 then
                        local names = {}
                        for _, option in ipairs(picked) do
                            table.insert(names, tostring(option))
                        end
                        return table.concat(names, ", ")
                    end
                    return #picked .. " selected"
                end
                return single ~= nil and tostring(single) or "None"
            end

            local function visibleCount()
                local count = 0
                for _, item in ipairs(items) do
                    if item.Button.Visible then
                        count += 1
                    end
                end
                return count
            end

            local function listHeight()
                local visible = math.min(visibleCount(), 5)
                return visible * itemHeight + math.max(visible - 1, 0) * gap
            end

            local function expandedHeight()
                return collapsed + 4 + searchOffset + listHeight() + 14
            end

            local function paint(item)
                local on = isSelected(item.Option)
                tween(item.Button, {BackgroundTransparency = on and 0.35 or 1}, 0.2)
                tween(item.Label, {TextColor3 = on and WHITE or Theme.SubText}, 0.2)
                tween(item.Mark, {Scale = on and 1 or 0}, 0.4, Style.Back)
            end

            local function applyFilter()
                if not searchBox then
                    return
                end
                local query = string.lower(searchBox.Text)
                for _, item in ipairs(items) do
                    item.Button.Visible = query == "" or string.find(string.lower(tostring(item.Option)), query, 1, true) ~= nil
                end
                list.Size = UDim2.new(1, -24, 0, listHeight())
                if isOpen then
                    tween(frame, {Size = UDim2.new(1, 0, 0, expandedHeight())}, 0.3, Style.Quint)
                end
            end
            if searchBox then
                searchBox:GetPropertyChangedSignal("Text"):Connect(applyFilter)
            end

            local function setOpen(state)
                isOpen = state
                tween(frame, {Size = UDim2.new(1, 0, 0, state and expandedHeight() or collapsed)}, 0.4, Style.Quint)
                tween(arrow.Holder, {Rotation = state and 180 or 0}, 0.4, Style.Quint)
                arrow:SetColor(state and WHITE or Theme.SubText)
                if state then
                    for position, item in ipairs(items) do
                        if position <= 8 then
                            item.Label.TextTransparency = 1
                            task.delay(0.03 * position, function()
                                if item.Label.Parent then
                                    tween(item.Label, {TextTransparency = 0}, 0.3)
                                end
                            end)
                        end
                    end
                end
            end

            local function choose(option)
                if multi then
                    selected[option] = not selected[option] or nil
                else
                    single = option
                end
                for _, item in ipairs(items) do
                    paint(item)
                end
                valueLabel.Text = headerText()
                window:Evaluate()
                fire(opts.Callback, multi and getSelected() or single)
                if not multi then
                    setOpen(false)
                end
            end

            local function rebuild()
                for _, item in ipairs(items) do
                    item.Button:Destroy()
                end
                table.clear(items)
                for position, option in ipairs(options_) do
                    local itemButton = make("TextButton", {
                        AutoButtonColor = false,
                        Text = "",
                        Size = UDim2.new(1, -4, 0, itemHeight),
                        BackgroundColor3 = Theme.ElementHover,
                        BackgroundTransparency = 1,
                        BorderSizePixel = 0,
                        LayoutOrder = position,
                    }, list)
                    round(itemButton, 10)
                    local itemLabel = textLabel(itemButton, option, 13, Theme.SubText)
                    itemLabel.Position = UDim2.fromOffset(16, 0)
                    itemLabel.Size = UDim2.new(1, -50, 1, 0)
                    local mark = sphere(itemButton, {
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        Position = UDim2.new(1, -22, 0.5, 0),
                        Size = UDim2.fromOffset(20, 20),
                        Gradient = HOLO_SOFT,
                        ZIndex = 2,
                    })
                    local markScale = make("UIScale", {Scale = 0}, mark)
                    local tick = drawIcon(mark, "check", 11, WHITE)
                    tick.Holder.Position = UDim2.fromScale(0.5, 0.52)
                    tick.Holder.ZIndex = 5
                    local item = {Button = itemButton, Label = itemLabel, Mark = markScale, Option = option}
                    items[position] = item
                    local function leaveItem()
                        hoverLeaves[leaveItem] = nil
                        if not itemButton.Parent then
                            return
                        end
                        paint(item)
                    end
                    itemButton.MouseEnter:Connect(function()
                        hoverLeaves[leaveItem] = true
                        if not isSelected(option) then
                            tween(itemButton, {BackgroundTransparency = 0.6}, 0.15)
                        end
                        tween(itemLabel, {TextColor3 = WHITE}, 0.15)
                        if touchOnly or UserInputService:GetLastInputType() == Enum.UserInputType.Touch then
                            task.delay(0.4, leaveItem)
                        end
                    end)
                    itemButton.MouseLeave:Connect(leaveItem)
                    itemButton.MouseButton1Click:Connect(function()
                        choose(option)
                        leaveItem()
                    end)
                    paint(item)
                end
                list.Size = UDim2.new(1, -24, 0, listHeight())
                applyFilter()
            end

            link(header.MouseButton1Click, function()
                setOpen(not isOpen)
            end)

            if multi then
                for _, value in ipairs(opts.Default or {}) do
                    selected[value] = true
                end
            else
                single = opts.Default
            end
            rebuild()
            valueLabel.Text = headerText()

            function object:Set(value, silent)
                if multi then
                    selected = {}
                    for _, entry in ipairs(type(value) == "table" and value or {value}) do
                        selected[entry] = true
                    end
                else
                    single = value
                end
                for _, item in ipairs(items) do
                    paint(item)
                end
                valueLabel.Text = headerText()
                window:Evaluate()
                if not silent then
                    fire(opts.Callback, multi and getSelected() or single)
                end
            end
            function object:Get()
                return multi and getSelected() or single
            end
            function object:Refresh(newOptions, keepSelection, silent)
                options_ = newOptions or {}
                local changed = false
                if keepSelection then
                    local present = {}
                    for _, option in ipairs(options_) do
                        present[option] = true
                    end
                    if multi then
                        for key in pairs(selected) do
                            if not present[key] then
                                selected[key] = nil
                                changed = true
                            end
                        end
                    elseif single ~= nil and not present[single] then
                        single = nil
                        changed = true
                    end
                else
                    changed = single ~= nil or next(selected) ~= nil
                    selected = {}
                    single = nil
                end
                rebuild()
                valueLabel.Text = headerText()
                if isOpen then
                    setOpen(true)
                end
                window:Evaluate()
                if changed and not silent then
                    fire(opts.Callback, multi and getSelected() or single)
                end
            end
            function object:Reload()
                if refreshIcon then
                    tween(refreshIcon.Holder, {Rotation = refreshIcon.Holder.Rotation + 360}, 0.6, Style.Quint)
                end
                if opts.Source then
                    local ok, result = pcall(opts.Source)
                    if ok and type(result) == "table" then
                        object:Refresh(result, true)
                    end
                end
            end
            function object:Open()
                setOpen(true)
            end
            function object:Close()
                setOpen(false)
            end

            if opts.Source then
                table.insert(window.Refreshers, function()
                    object:Reload()
                end)
            end
            return register(tab, opts, object, frame, UDim2.new(1, -26, 0, collapsed / 2))
        end

        function tab:Dropdown(opts)
            return buildDropdown(opts, false)
        end

        function tab:MultiDropdown(opts)
            return buildDropdown(opts, true)
        end

        function tab:Graph(opts)
            opts = opts or {}
            local count = math.clamp(opts.Points or 30, 5, 100)
            local isBar = opts.Type == "Bar"
            local color = opts.Color or Theme.Accent
            local graphHeight = math.clamp(opts.Height or 160, 110, 400)
            local decimals = opts.Decimals or 1
            local suffix = opts.Suffix or ""
            local floorValue = opts.Min
            local ceilValue = opts.Max

            local frame = element(graphHeight)
            local label = captionRow(frame, opts.Name or "Graph", opts.Icon, 0)
            label.Position = UDim2.new(0, label.Position.X.Offset, 0, 12)
            label.Size = UDim2.new(0.6, -label.Position.X.Offset, 0, 22)
            local readout = textLabel(frame, "-", 12, color, Fonts.Heading, Enum.TextXAlignment.Right)
            readout.AnchorPoint = Vector2.new(1, 0)
            readout.Position = UDim2.new(1, -20, 0, 12)
            readout.Size = UDim2.new(0.4, 0, 0, 22)

            local plot = make("Frame", {
                Position = UDim2.fromOffset(20, 44),
                Size = UDim2.new(1, -40, 1, -62),
                BackgroundTransparency = 1,
                ClipsDescendants = true,
            }, frame)
            for _, y in ipairs({0, 0.5, 1}) do
                make("Frame", {
                    AnchorPoint = Vector2.new(0, y),
                    Position = UDim2.fromScale(0, y),
                    Size = UDim2.new(1, 0, 0, 1),
                    BackgroundColor3 = Theme.AccentLight,
                    BackgroundTransparency = 0.88,
                    BorderSizePixel = 0,
                }, plot)
            end
            local topLabel = textLabel(plot, "", 10, Theme.SubText)
            topLabel.Size = UDim2.new(1, 0, 0, 12)
            topLabel.ZIndex = 3
            local bottomLabel = textLabel(plot, "", 10, Theme.SubText)
            bottomLabel.AnchorPoint = Vector2.new(0, 1)
            bottomLabel.Position = UDim2.fromScale(0, 1)
            bottomLabel.Size = UDim2.new(1, 0, 0, 12)
            bottomLabel.ZIndex = 3

            local data = {}
            local shown = {}
            for position = 1, count do
                data[position] = floorValue or 0
                shown[position] = data[position]
            end
            local shift = 0

            local shapeCount = isBar and count or count - 1
            local shapes = {}
            for position = 1, shapeCount do
                local piece = make("Frame", {
                    AnchorPoint = isBar and Vector2.new(0, 1) or Vector2.new(0.5, 0.5),
                    BackgroundColor3 = WHITE,
                    BorderSizePixel = 0,
                    ZIndex = 2,
                }, plot)
                round(piece, isBar and 5 or 2)
                make("UIGradient", {
                    Color = isBar and ColorSequence.new(color, Theme.AccentDark) or ColorSequence.new(color),
                    Rotation = 90,
                }, piece)
                shapes[position] = piece
            end

            local function format(value)
                return string.format("%." .. decimals .. "f", value) .. suffix
            end

            local function bounds()
                local lo = floorValue or math.huge
                local hi = ceilValue or -math.huge
                for _, value in ipairs(shown) do
                    if not floorValue and value < lo then
                        lo = value
                    end
                    if not ceilValue and value > hi then
                        hi = value
                    end
                end
                if hi - lo < 1e-6 then
                    hi = lo + 1
                end
                return lo, hi
            end

            local function render()
                local lo, hi = bounds()
                local size = plot.AbsoluteSize / rootScale.Scale
                local usable = math.max(size.Y - 4, 1)
                local step = size.X / (isBar and count or (count - 1))
                local top, bottom = format(hi), format(lo)
                if topLabel.Text ~= top then
                    topLabel.Text = top
                end
                if bottomLabel.Text ~= bottom then
                    bottomLabel.Text = bottom
                end
                for position = 1, shapeCount do
                    local piece = shapes[position]
                    if isBar then
                        local alpha = (shown[position] - lo) / (hi - lo)
                        piece.Position = UDim2.fromOffset((position - 1 - shift) * step + 1, size.Y)
                        piece.Size = UDim2.fromOffset(math.max(step - 2, 1), math.max(alpha * usable, 2))
                    else
                        local x1 = (position - 1 - shift) * step
                        local y1 = size.Y - 2 - (shown[position] - lo) / (hi - lo) * usable
                        local x2 = (position - shift) * step
                        local y2 = size.Y - 2 - (shown[position + 1] - lo) / (hi - lo) * usable
                        local dx, dy = x2 - x1, y2 - y1
                        piece.Position = UDim2.fromOffset((x1 + x2) / 2, (y1 + y2) / 2)
                        piece.Size = UDim2.fromOffset(math.sqrt(dx * dx + dy * dy) + 1.5, 2.5)
                        piece.Rotation = math.deg(math.atan2(dy, dx))
                    end
                end
            end

            local function step(dt)
                local alpha = 1 - math.exp(-dt * 10)
                local moving = false
                for position = 1, count do
                    local difference = data[position] - shown[position]
                    if math.abs(difference) > 1e-4 then
                        shown[position] += difference * alpha
                        moving = true
                    else
                        shown[position] = data[position]
                    end
                end
                if shift > 1e-3 then
                    shift *= math.exp(-dt * 12)
                    moving = true
                else
                    shift = 0
                end
                render()
                return not moving
            end

            local object = {}
            function object:Push(value)
                table.remove(data, 1)
                table.insert(data, value)
                table.remove(shown, 1)
                table.insert(shown, shown[#shown])
                shift = 1
                readout.Text = format(value)
                startBeat(plot, step)
            end
            function object:SetData(values)
                local offset = count - #values
                for position = 1, count do
                    data[position] = values[position - offset] or values[1] or 0
                end
                if #values > 0 then
                    readout.Text = format(values[#values])
                end
                startBeat(plot, step)
            end
            function object:Clear()
                for position = 1, count do
                    data[position] = floorValue or 0
                end
                readout.Text = "-"
                startBeat(plot, step)
            end
            function object:SetRange(newMin, newMax)
                floorValue = newMin
                ceilValue = newMax
                startBeat(plot, step)
            end

            if opts.Data then
                object:SetData(opts.Data)
            else
                startBeat(plot, step)
            end
            local info = setmetatable({Name = opts.Name or "Graph", Description = opts.Description}, {__index = opts})
            return register(tab, info, object, frame, UDim2.new(1, -26, 0, 23))
        end

        table.insert(window.Tabs, tab)
        if #window.Tabs == 1 then
            tab:Select()
        end
        return tab
    end

    local bubbleObject = {}
    window.Bubble = bubbleObject
    if options.ToggleButton ~= false then
        local config = type(options.ToggleButton) == "table" and options.ToggleButton or {}
        local size = math.clamp(config.Size or 50, 32, 80)
        local startX = config.Side == "Right" and screenSize.X - size / 2 - 12 or size / 2 + 12
        local orbRoot = make("Frame", {
            Name = "BubbleRoot",
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromOffset(startX, config.Y or screenSize.Y * 0.4),
            Size = UDim2.fromOffset(size, size),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ZIndex = 60,
        }, gui)
        local orbScale = make("UIScale", {Scale = 0}, orbRoot)
        tween(orbScale, {Scale = 1}, 0.55, Style.Back)
        local orb = make("TextButton", {
            Name = "Bubble",
            Text = "",
            AutoButtonColor = false,
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = WHITE,
            BorderSizePixel = 0,
            ZIndex = 2,
        }, orbRoot)
        round(orb, PILL)
        make("UIGradient", {Color = ColorSequence.new(rgb(25, 25, 28)), Rotation = 60}, orb)
        local orbStroke = outline(orb, Theme.AccentLight, 0.35, math.clamp(size * 0.045, 1.25, 2))

        local source = config.Image or options.Logo
        if source then
            local inset = math.max(0, tonumber(config.Padding) or 0)
            local imageSize = inset > 0 and UDim2.new(1, -inset * 2, 1, -inset * 2) or UDim2.fromScale(1, 1)
            bubbleObject.Image = imageView(orb, source, {
                Radius = PILL,
                AnchorPoint = Vector2.new(0.5, 0.5),
                Position = UDim2.fromScale(0.5, 0.5),
                Size = imageSize,
                ScaleType = config.ScaleType or Enum.ScaleType.Crop,
                ZIndex = 3,
                OnLoad = function()
                    if bubbleObject.Image and bubbleObject.Image.View then
                        bubbleObject.Image.View.BackgroundTransparency = 1
                    end
                end,
            })
            if bubbleObject.Image.View.Image ~= "" then
                bubbleObject.Image.View.BackgroundTransparency = 1
            end
        else
            local orbIcon = drawIcon(orb, options.Icon or "zap", size * 0.5, WHITE)
            orbIcon.Holder.Position = UDim2.fromScale(0.5, 0.5)
            orbIcon.Holder.ZIndex = 3
        end
        local ripple = make("Frame", {
            Name = "Ripple",
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(size, size),
            BackgroundTransparency = 1,
            Visible = false,
            ZIndex = 1,
        }, orbRoot)
        round(ripple, PILL)
        local rippleStroke = outline(ripple, WHITE, 0.4, 1.5)
        local rippleSize, rippleFade

        function bubbleObject.Pulse(state)
            if rippleSize then
                rippleSize:Cancel()
                rippleSize = nil
            end
            if rippleFade then
                rippleFade:Cancel()
                rippleFade = nil
            end
            ripple.Visible = state
            if state then
                ripple.Size = UDim2.fromOffset(size, size)
                rippleStroke.Transparency = 0.3
                rippleSize = TweenService:Create(ripple, TweenInfo.new(1.4, Style.Quad, Direction.Out, -1), {Size = UDim2.fromOffset(size + 28, size + 28)})
                rippleFade = TweenService:Create(rippleStroke, TweenInfo.new(1.4, Style.Quad, Direction.Out, -1), {Transparency = 1})
                rippleSize:Play()
                rippleFade:Play()
            end
        end
        function bubbleObject.SetImage(newSource)
            if bubbleObject.Image then
                bubbleObject.Image:Set(newSource)
                if bubbleObject.Image.View.Image ~= "" then
                    bubbleObject.Image.View.BackgroundTransparency = 1
                end
            end
        end
        function bubbleObject.SetVisible(state)
            orbRoot.Visible = state
        end

        local pressing = false
        local moved = false
        local pressOrigin = Vector2.zero
        local startPosition = Vector2.zero
        link(orb.InputBegan, function(input)
            if isPress(input) then
                pressing = true
                moved = false
                pressOrigin = Vector2.new(input.Position.X, input.Position.Y)
                startPosition = Vector2.new(orbRoot.Position.X.Offset, orbRoot.Position.Y.Offset)
                tween(orbScale, {Scale = 0.9}, 0.1)
            end
        end)
        link(UserInputService.InputChanged, function(input)
            if pressing and isMove(input) and config.Draggable ~= false then
                local delta = Vector2.new(input.Position.X, input.Position.Y) - pressOrigin
                if delta.Magnitude > 6 then
                    moved = true
                end
                if moved then
                    local bounds = screen()
                    local x = math.clamp(startPosition.X + delta.X, size / 2, bounds.X - size / 2)
                    local y = math.clamp(startPosition.Y + delta.Y, size / 2, bounds.Y - size / 2)
                    orbRoot.Position = UDim2.fromOffset(x, y)
                end
            end
        end)
        link(UserInputService.InputEnded, function(input)
            if pressing and isPress(input) then
                pressing = false
                tween(orbScale, {Scale = 1}, 0.4, Style.Back)
                if moved then
                    local bounds = screen()
                    local x = orbRoot.Position.X.Offset
                    local target = x < bounds.X / 2 and size / 2 + 10 or bounds.X - size / 2 - 10
                    tween(orbRoot, {Position = UDim2.fromOffset(target, orbRoot.Position.Y.Offset)}, 0.45, Style.Back)
                else
                    window:Toggle()
                end
            end
        end)
        link(orb.MouseEnter, function()
            if not pressing then
                tween(orbScale, {Scale = 1.08}, 0.35, Style.Back)
            end
        end)
        link(orb.MouseLeave, function()
            if not pressing then
                tween(orbScale, {Scale = 1}, 0.3, Style.Quint)
            end
        end)
    end

    function window:SetVisible(state)
        window.Visible = state
        setBlur(state and not minimized)
        if bubbleObject.Pulse then
            bubbleObject.Pulse(not state)
        end
        if state then
            main.Visible = true
            tween(rootScale, {Scale = 1}, 0.4, Style.Quint)
        else
            tween(rootScale, {Scale = 0.9}, 0.2, Style.Quad, Direction.In)
            task.delay(0.2, function()
                if not window.Visible then
                    main.Visible = false
                end
            end)
        end
    end

    function window:Toggle()
        window:SetVisible(not window.Visible)
    end

    function window:BuildAll()
        for _, tab in ipairs(window.Tabs) do
            tab:Build()
        end
    end

    function window:Stats()
        return {Instances = #gui:GetDescendants(), Elements = #window.Registry, Tabs = #window.Tabs}
    end

    function window:Destroy(instant)
        if window.Destroyed then
            return
        end
        window.Destroyed = true
        if env.__NovaUI[name] == window then
            env.__NovaUI[name] = nil
        end
        for _, hook in ipairs(window.DestroyHooks) do
            pcall(hook)
        end
        fire(options.OnClose)
        local function finalize()
            for _, connection in ipairs(window.Connections) do
                connection:Disconnect()
            end
            for _, beat in pairs(beats) do
                beat:Disconnect()
            end
            table.clear(beats)
            if blur then
                blur:Destroy()
            end
            gui:Destroy()
        end
        if instant then
            finalize()
            return
        end
        if beats[main] then
            beats[main]:Disconnect()
            beats[main] = nil
        end
        dragging = false
        setBlur(false)
        for _, child in ipairs(gui:GetChildren()) do
            if child ~= main and child:IsA("GuiObject") then
                child.Visible = false
            end
        end
        local center = main.AbsolutePosition + main.AbsoluteSize / 2
        main.AnchorPoint = Vector2.new(0.5, 0.5)
        main.Position = UDim2.fromOffset(center.X, center.Y)
        quickClose(main, rootScale, {Radius = 14, CoverColor = Theme.Background, Drop = 8}, finalize)
    end

    local keybind = options.Keybind or Enum.KeyCode.RightShift
    link(UserInputService.InputBegan, function(input, processed)
        if input.UserInputType ~= Enum.UserInputType.Keyboard then
            return
        end
        if input.KeyCode == Enum.KeyCode.Escape and escape then
            escape()
            return
        end
        if processed then
            return
        end
        if input.KeyCode == keybind then
            window:Toggle()
        elseif options.SearchHotkey ~= false and input.KeyCode == Enum.KeyCode.K
            and (UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)) then
            window:OpenSearch()
        end
    end)

    local tagX = 58 + math.ceil(measureWidth(options.Title or "Window", 15, Fonts.Heading)) + 12
    local tagDivider
    function window:Tag(config)
        config = config or {}
        if not tagDivider then
            tagDivider = make("Frame", {Name = "TagDivider", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(tagX - 4, TOP / 2), Size = UDim2.fromOffset(1, 18), BackgroundColor3 = Theme.Stroke, BorderSizePixel = 0}, topbar)
            tagX = tagX + 10
        end
        local color = config.Color or Theme.Accent
        local text = tostring(config.Title or "")
        local hasIcon = config.Icon ~= nil
        local width = math.ceil(measureWidth(text, 11, Fonts.Heading)) + 16 + (hasIcon and 16 or 0)
        local chip = make("Frame", {Name = "Tag", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromOffset(tagX, TOP / 2), Size = UDim2.fromOffset(width, 22), BackgroundColor3 = color, BackgroundTransparency = 0.82, BorderSizePixel = 0}, topbar)
        round(chip, UDim.new(0, math.clamp(config.Radius or 6, 0, 11)))
        outline(chip, color, 0.55, 1)
        local x = 8
        if hasIcon then
            pcall(function()
                local icon = drawIcon(chip, config.Icon, 12, color)
                icon.Holder.Position = UDim2.fromOffset(8 + 6, 11)
                x = 24
            end)
        end
        local label = textLabel(chip, text, 11, color, Fonts.Heading)
        label.Position = UDim2.fromOffset(x, 0)
        label.Size = UDim2.new(1, -x - 8, 1, 0)
        tagX = tagX + width + 6
        local tag = {}
        function tag:SetTitle(value) label.Text = tostring(value) end
        function tag:SetColor(value) chip.BackgroundColor3 = value label.TextColor3 = value end
        function tag:Destroy() chip:Destroy() end
        return tag
    end

    return window
end

return Library
