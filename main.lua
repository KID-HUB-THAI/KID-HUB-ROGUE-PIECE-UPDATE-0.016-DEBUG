local Luna = loadstring(game:HttpGet("https://raw.githubusercontent.com/Nebula-Softworks/Luna-Interface-Suite/refs/heads/master/source.lua", true))()

local Window = Luna:CreateWindow({
    Name = "KID HUB",
    Subtitle = nil,
    LogoID = "82795327169782",
    LoadingEnabled = true,
    LoadingTitle = "THANKS FOR USE",
    LoadingSubtitle = "by Nebula Softworks",
    ConfigSettings = {RootFolder = nil, ConfigFolder = "Big Hub"},
    KeySystem = false
})

local Tab = Window:CreateTab({
    Name = "Fly System",
    Icon = "view_in_ar",
    ImageSource = "Material",
    ShowTitle = true
})

-- ================= STATE =================
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

getgenv().FlyToggle = false
getgenv().FlyDistance = 10
getgenv().TargetName = "Bandit" -- เริ่มต้นเป็น Bandit

local att0, att1, alignPos, alignOri

-- ================= FUNCTIONS =================

-- หาโมเดลมอนตามชื่อ
local function findTarget(name)
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("Model") and v.Name == name then
            if v:FindFirstChild("HumanoidRootPart") and v:FindFirstChild("Humanoid") then
                return v
            end
        end
    end
end

-- ปิด Collision ตัวละครทั้งหมด
local function disableCollision(character)
    for _, part in ipairs(character:GetDescendants()) do
        if part:IsA("BasePart") then
            part.CanCollide = false
        end
    end
end

-- เปิด Collision ตัวละครทั้งหมด
local function enableCollision(character)
    for _, part in ipairs(character:GetDescendants()) do
        if part:IsA("BasePart") then
            part.CanCollide = true
        end
    end
end

-- ฟังก์ชันเปิดบิน
local function enableFly(character, target)
    if not target or not character then return end

    local hrp = character:WaitForChild("HumanoidRootPart")
    local targetHRP = target:WaitForChild("HumanoidRootPart")

    -- ปิด Collision
    disableCollision(character)

    -- Attachments
    att0 = Instance.new("Attachment", hrp)
    att1 = Instance.new("Attachment", targetHRP)
    att1.Position = Vector3.new(0, getgenv().FlyDistance, 0)

    -- Align Position
    alignPos = Instance.new("AlignPosition")
    alignPos.Attachment0 = att0
    alignPos.Attachment1 = att1
    alignPos.RigidityEnabled = true
    alignPos.MaxForce = 200000
    alignPos.Parent = hrp

    -- Align Orientation (หันหน้าลง)
    alignOri = Instance.new("AlignOrientation")
    alignOri.Attachment0 = att0
    alignOri.Attachment1 = att1
    alignOri.RigidityEnabled = true
    alignOri.Parent = hrp
end

-- ฟังก์ชันปิดบิน
local function disableFly(character)
    if att0 then att0:Destroy() att0 = nil end
    if att1 then att1:Destroy() att1 = nil end
    if alignPos then alignPos:Destroy() alignPos = nil end
    if alignOri then alignOri:Destroy() alignOri = nil end
    if character then
        enableCollision(character)
    end
end

-- ฟังก์ชันอัปเดตเป้าหมายอัตโนมัติ
local function updateTarget()
    while getgenv().FlyToggle do
        local character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
        local target = findTarget(getgenv().TargetName)
        if not target then
            warn(getgenv().TargetName.." ไม่พบ! รอหามอนใหม่...")
            task.wait(1)
        else
            local humanoid = target:FindFirstChild("Humanoid")
            if humanoid and humanoid.Health <= 0 then
                print(getgenv().TargetName.." ตาย! เปลี่ยนเป้าใหม่...")
                disableFly(character)
                task.wait(0.2)
            end
            enableFly(character, target)
            task.wait(0.1)
        end
    end

    -- ปิด Fly ถ้า Toggle = false
    local character = LocalPlayer.Character
    if character then disableFly(character) end
end

-- ================= UI =================
Tab:CreateButton({
    Name = "Toggle Fly",
    Description = "บินไปบนหัวมอน, ทะลุ, เปลี่ยนเป้าอัตโนมัติ, หันหน้าลง",
    Callback = function()
        getgenv().FlyToggle = not getgenv().FlyToggle
        if getgenv().FlyToggle then
            task.spawn(updateTarget)
            print("Fly System : ON")
        else
            local character = LocalPlayer.Character
            if character then disableFly(character) end
            print("Fly System : OFF")
        end
    end
})

-- Slider ปรับระยะบิน
Tab:CreateSlider({
    Name = "Fly Distance",
    Range = {0,200},
    Increment = 5,
    CurrentValue = getgenv().FlyDistance,
    Callback = function(Value)
        getgenv().FlyDistance = Value
        if att1 then
            att1.Position = Vector3.new(0, Value, 0)
        end
    end
})

-- Dropdown เลือกเป้าหมาย (Bandit Leader / Bandit)

local TargetDropdown = Tab:CreateDropdown({
    Name = "Select Target",
    Description = "เลือกมอนที่ต้องการบินไปบนหัว",
    Options = {"Bandit Leader", "Bandit"},
    CurrentOption = "Bandit", -- ค่าเริ่มต้น
    MultipleOptions = false,   -- เลือกได้ครั้งละ 1 ตัว
    Callback = function(Option)
        -- Option จะเป็น string ของตัวเลือกที่ถูกเลือก
        getgenv().TargetName = Option
        print("Target selected:", Option)
    end
}, "FlyTargetDropdown") -- flag ชื่อไม่ซ้ำกับ element อื่น
