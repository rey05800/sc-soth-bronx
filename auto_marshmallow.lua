-- ==============================================
-- Auto Marshmallow Script
-- Sequence: Water → FULL 30s wait → Sugar → Gelatin → 45s wait → Empty Bag → Repeat
-- ==============================================
if not game:IsLoaded() then game.Loaded:Wait() end

-- Services
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")
local VirtualInputManager = game:GetService("VirtualInputManager")

-- Remove old UI
if CoreGui:FindFirstChild("MarshmallowHub") then
    CoreGui.MarshmallowHub:Destroy()
    task.wait(0.2)
end

-- Create UI
local MarshmallowHub = Instance.new("ScreenGui")
MarshmallowHub.Name = "MarshmallowHub"
MarshmallowHub.ResetOnSpawn = false
MarshmallowHub.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
MarshmallowHub.Parent = CoreGui

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 320, 0, 320)
MainFrame.Position = UDim2.new(0.5, -160, 0.5, -160)
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.ClipsDescendants = true
MainFrame.Parent = MarshmallowHub
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 8)

-- Title
local Title = Instance.new("TextLabel", MainFrame)
Title.Size = UDim2.new(1, 0, 0, 40)
Title.Position = UDim2.new(0, 0, 0, 5)
Title.BackgroundTransparency = 1
Title.Text = "🍡 Auto Marshmallow"
Title.TextColor3 = Color3.new(1, 1, 1)
Title.TextSize = 20
Title.Font = Enum.Font.SourceSansBold

-- Status
local Status = Instance.new("TextLabel", MainFrame)
Status.Size = UDim2.new(1, -20, 0, 35)
Status.Position = UDim2.new(0, 10, 0, 50)
Status.BackgroundTransparency = 1
Status.Text = "Status: Waiting"
Status.TextColor3 = Color3.fromRGB(240, 210, 80)
Status.TextSize = 16
Status.Font = Enum.Font.SourceSansSemibold
Status.TextXAlignment = Enum.TextXAlignment.Center

-- Materials Counter
local Materials = Instance.new("TextLabel", MainFrame)
Materials.Size = UDim2.new(1, -20, 0, 80)
Materials.Position = UDim2.new(0, 10, 0, 90)
Materials.BackgroundTransparency = 1
Materials.Text = "Water: 0\nSugar Block Bag: 0\nGelatin: 0\nEmpty Bag: 0"
Materials.TextColor3 = Color3.fromRGB(180, 200, 255)
Materials.TextSize = 15
Materials.Font = Enum.Font.SourceSans
Materials.TextXAlignment = Enum.TextXAlignment.Left

-- Toggle Button
local StartBtn = Instance.new("TextButton", MainFrame)
StartBtn.Size = UDim2.new(1, -20, 0, 50)
StartBtn.Position = UDim2.new(0, 10, 0, 190)
StartBtn.BackgroundColor3 = Color3.fromRGB(0, 160, 0)
StartBtn.Text = "Start Auto"
StartBtn.TextColor3 = Color3.new(1, 1, 1)
StartBtn.TextSize = 20
StartBtn.Font = Enum.Font.SourceSansBold
StartBtn.AutoButtonColor = false
StartBtn.Parent = MainFrame
Instance.new("UICorner", StartBtn).CornerRadius = UDim.new(0, 6)

-- Variables
local Running = false
local LocalPlayer = Players.LocalPlayer

-- Get Character
local function GetCharacter()
    return LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
end

-- Equip Item
local function EquipItem(itemName)
    local Character = GetCharacter()
    local Humanoid = Character:FindFirstChildOfClass("Humanoid")
    if not Humanoid or Humanoid.Health <= 0 then return false end
    local Backpack = LocalPlayer:FindFirstChild("Backpack")
    if not Backpack then return false end
    if Character:FindFirstChild(itemName) then return true end
    local Item = Backpack:FindFirstChild(itemName)
    if not Item then return false end
    Humanoid:EquipTool(Item)
    task.wait(0.3)
    return true
end

-- Press E Key
local function PressE()
    VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.E, false, game)
    task.wait(0.1)
    VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.E, false, game)
    task.wait(0.2)
end

-- Find & Activate Stove
local function UseStove()
    local Character = GetCharacter()
    local Root = Character:FindFirstChild("HumanoidRootPart")
    if not Root then return false end
    local BestPrompt = nil
    local ShortestDistance = math.huge
    for _, Descendant in ipairs(Workspace:GetDescendants()) do
        if Descendant:IsA("ProximityPrompt") and Descendant.Enabled then
            local Parent = Descendant.Parent
            local Pos = Parent:IsA("BasePart") and Parent.Position
                or (Parent.PrimaryPart and Parent.PrimaryPart.Position)
            if Pos then
                local Distance = (Root.Position - Pos).Magnitude
                if Distance < Descendant.MaxActivationDistance and Distance < ShortestDistance then
                    ShortestDistance = Distance
                    BestPrompt = Descendant
                end
            end
        end
    end
    if BestPrompt then
        PressE()
        task.wait(BestPrompt.HoldDuration + 0.2)
        return true
    end
    return false
end

-- Update Material Count
task.spawn(function()
    while task.wait(0.5) do
        if not MarshmallowHub:IsDescendantOf(CoreGui) then break end
        local w, s, g, e = 0, 0, 0, 0
        local function CheckItems(Parent)
            if not Parent then return end
            for _, Item in ipairs(Parent:GetChildren()) do
                if Item:IsA("Tool") then
                    if Item.Name == "Water" then w += 1
                    elseif Item.Name == "Sugar Block Bag" then s += 1
                    elseif Item.Name == "Gelatin" then g += 1
                    elseif Item.Name == "Empty Bag" then e += 1
                    end
                end
            end
        end
        CheckItems(LocalPlayer.Backpack)
        CheckItems(GetCharacter())
        Materials.Text = string.format("Water: %d\nSugar Block Bag: %d\nGelatin: %d\nEmpty Bag: %d", w, s, g, e)
    end
end)

-- Main Loop
task.spawn(function()
    while task.wait(0.5) do
        if not Running then
            Status.Text = "Status: Waiting"
            continue
        end
        local Character = GetCharacter()
        local Humanoid = Character:FindFirstChildOfClass("Humanoid")
        if not Humanoid or Humanoid.Health <= 0 then
            Status.Text = "Status: Waiting for character..."
            task.wait(2)
            continue
        end

        -- Step 1: Water + WAIT FULL 30 SECONDS
        Status.Text = "Step 1/4: Adding Water"
        if not EquipItem("Water") then Status.Text = "❌ No Water!"; Running = false; task.wait(2); continue end
        UseStove()
        -- Hitung mundur penuh 30 detik
        for sec = 30, 1, -1 do
            if not Running then break end
            Status.Text = string.format("⏳ Heating Water: %ds", sec)
            task.wait(1)
        end

        -- Step 2: Sugar Block
        if not Running then continue end
        Status.Text = "Step 2/4: Adding Sugar Block"
        if not EquipItem("Sugar Block Bag") then Status.Text = "❌ No Sugar!"; Running = false; task.wait(2); continue end
        UseStove()
        task.wait(0.8)

        -- Step 3: Gelatin
        if not Running then continue end
        Status.Text = "Step 3/4: Adding Gelatin"
        if not EquipItem("Gelatin") then Status.Text = "❌ No Gelatin!"; Running = false; task.wait(2); continue end
        UseStove()
        task.wait(0.8)

        -- Step 4: Wait FULL 45 Seconds
        if not Running then continue end
        for sec = 45, 1, -1 do
            if not Running then break end
            Status.Text = string.format("⏳ Mixing: %ds", sec)
            task.wait(1)
        end

        -- Take result
        if not Running then continue end
        Status.Text = "Step 4/4: Collecting with Empty Bag"
        if not EquipItem("Empty Bag") then Status.Text = "❌ No Empty Bag!"; Running = false; task.wait(2); continue end
        UseStove()
        task.wait(2)

        Status.Text = "✅ Done! Restarting..."
        task.wait(1)
    end
end)

-- Toggle Start/Stop
StartBtn.MouseButton1Click:Connect(function()
    Running = not Running
    StartBtn.BackgroundColor3 = Running and Color3.fromRGB(180, 0, 0) or Color3.fromRGB(0, 160, 0)
    StartBtn.Text = Running and "Stop Auto" or "Start Auto"
end)

-- Hide/Show Menu (K key)
UserInputService.InputBegan:Connect(function(Input, Processed)
    if Processed then return end
    if Input.KeyCode == Enum.KeyCode.K then
        MainFrame.Visible = not MainFrame.Visible
    end
end)

print("✅ Script loaded successfully!")
