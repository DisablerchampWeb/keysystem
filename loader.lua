local CONFIG = {
    KEY_LINK = "https://work.ink/3gDJ/tsb-fish-ks",
    WORKER_URL = "https://keycheck.disablerchampgithub.workers.dev",
    SAVE_FILE = "mykey.txt",
}

local Players = game:GetService("Players")

local UUID = "^%x%x%x%x%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%-%x%x%x%x%x%x%x%x%x%x%x%x$"

local function fetchMain(key)
    if not key:match(UUID) then
        return nil, "That doesn't look like a key"
    end
    local ok, body = pcall(function()
        return game:HttpGet(CONFIG.WORKER_URL .. "/?key=" .. key)
    end)
    if not ok then
        return nil, "Couldn't reach the server, try again"
    end
    if body == "DENIED" then
        return nil, "Invalid or expired key"
    end
    local chunk, err = loadstring(body)
    if not chunk then
        return nil, "Script error: " .. tostring(err)
    end
    return chunk
end

local function readSaved()
    if not (isfile and readfile) then return nil end
    local ok, text = pcall(function()
        return isfile(CONFIG.SAVE_FILE) and readfile(CONFIG.SAVE_FILE) or nil
    end)
    return ok and text or nil
end

local saved = readSaved()
if saved then
    local chunk = fetchMain(saved)
    if chunk then
        chunk()
        return
    end
end

local gui = Instance.new("ScreenGui")
gui.Name = "KeySystem"
gui.ResetOnSpawn = false
local parented = pcall(function()
    gui.Parent = gethui and gethui() or game:GetService("CoreGui")
end)
if not parented then
    gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")
end

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(340, 180)
frame.Position = UDim2.fromScale(0.5, 0.5)
frame.AnchorPoint = Vector2.new(0.5, 0.5)
frame.BackgroundColor3 = Color3.fromRGB(30, 26, 36)
frame.Parent = gui
Instance.new("UICorner").Parent = frame

local function make(class, y, text)
    local item = Instance.new(class)
    item.Size = UDim2.new(1, -20, 0, 34)
    item.Position = UDim2.fromOffset(10, y)
    item.BackgroundColor3 = Color3.fromRGB(55, 46, 68)
    item.TextColor3 = Color3.new(1, 1, 1)
    item.Font = Enum.Font.Gotham
    item.TextSize = 14
    item.Text = text
    item.Parent = frame
    Instance.new("UICorner").Parent = item
    return item
end

local box = make("TextBox", 10, "")
box.PlaceholderText = "Paste your key"
box.ClearTextOnFocus = false
local submit = make("TextButton", 52, "Check key")
local getKey = make("TextButton", 94, "Get key")
local status = make("TextLabel", 136, "")
status.BackgroundTransparency = 1
status.TextWrapped = true

getKey.MouseButton1Click:Connect(function()
    if setclipboard then
        setclipboard(CONFIG.KEY_LINK)
        status.Text = "Link copied, open it in your browser"
    else
        box.Text = CONFIG.KEY_LINK
        status.Text = "Copy the link from the box"
    end
end)

local busy = false
submit.MouseButton1Click:Connect(function()
    if busy then return end
    busy = true
    status.Text = "Checking..."
    local key = box.Text:match("^%s*(.-)%s*$")
    local chunk, reason = fetchMain(key)
    if not chunk then
        status.Text = reason
        busy = false
        return
    end
    if writefile then
        pcall(writefile, CONFIG.SAVE_FILE, key)
    end
    gui:Destroy()
    chunk()
end)
