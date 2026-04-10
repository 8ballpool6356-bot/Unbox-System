-- SERVICES
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- CREATE REMOTE EVENT
local unboxEvent = ReplicatedStorage:FindFirstChild("UnboxCarEvent")
if not unboxEvent then
    unboxEvent = Instance.new("RemoteEvent")
    unboxEvent.Name = "UnboxCarEvent"
    unboxEvent.Parent = ReplicatedStorage
end

-- CREATE CARS FOLDER
local carsFolder = ReplicatedStorage:FindFirstChild("Cars")
if not carsFolder then
    carsFolder = Instance.new("Folder")
    carsFolder.Name = "Cars"
    carsFolder.Parent = ReplicatedStorage
end

-- 🛠 CREATE SAMPLE CARS (so it works anywhere)
local function createCar(name, rarity)
    local model = Instance.new("Model")
    model.Name = name

    local part = Instance.new("Part")
    part.Size = Vector3.new(6,2,10)
    part.Anchored = false
    part.Name = "Main"
    part.Parent = model

    model.PrimaryPart = part

    local rarityVal = Instance.new("StringValue")
    rarityVal.Name = "Rarity"
    rarityVal.Value = rarity
    rarityVal.Parent = model

    model.Parent = carsFolder
end

-- Only create if empty
if #carsFolder:GetChildren() == 0 then
    createCar("StarterCar", "Common")
    createCar("SpeedCar", "Rare")
    createCar("SuperCar", "Epic")
    createCar("HyperCar", "Legendary")
end

-- 🎲 RARITY TABLE
local rarities = {
    {name = "Common", chance = 60},
    {name = "Rare", chance = 25},
    {name = "Epic", chance = 10},
    {name = "Legendary", chance = 5}
}

-- 🎲 GET RANDOM RARITY
local function getRarity()
    local roll = math.random(1,100)
    local count = 0

    for _, r in ipairs(rarities) do
        count += r.chance
        if roll <= count then
            return r.name
        end
    end

    return "Common"
end

-- 🚗 GET CAR BY RARITY
local function getCar(rarity)
    local list = {}

    for _, car in ipairs(carsFolder:GetChildren()) do
        if car:FindFirstChild("Rarity") and car.Rarity.Value == rarity then
            table.insert(list, car)
        end
    end

    if #list == 0 then return nil end
    return list[math.random(1,#list)]:Clone()
end

-- 🎁 UNBOX FUNCTION
local function unbox(player)
    local rarity = getRarity()
    local car = getCar(rarity)

    if not car then return end

    local char = player.Character
    if char and char:FindFirstChild("HumanoidRootPart") then
        car:SetPrimaryPartCFrame(char.HumanoidRootPart.CFrame * CFrame.new(0,0,-15))
        car.Parent = workspace
    end

    print(player.Name .. " got a " .. rarity .. " car!")
end

-- CONNECT
unboxEvent.OnServerEvent:Connect(function(player)
    unbox(player)
end)

-- 🔥 AUTO TRIGGER (for executor testing)
local player = game.Players.LocalPlayer
if player then
    wait(1)
    unboxEvent:FireServer()
end

print("RNG UNBOX LOADED ✅")
