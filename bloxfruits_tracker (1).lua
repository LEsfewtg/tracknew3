-- ⚡ Script gửi Webhook Discord cho Blox Fruits (cực đẹp)
-- Made by bduy2002 (đã chỉnh sửa để check Race V3 qua Title + Race hiện tại)

local HttpService = game:GetService("HttpService")
local plr = game.Players.LocalPlayer
local data = plr:WaitForChild("Data")

-- ⚙️ Cấu hình
local avatarImg = "https://i.ytimg.com/vi/fMR-k6tqHlQ/hq720.jpg?sqp=-oaymwEhCK4FEIIDSFryq4qpAxMIARUAAAAAGAElAADIQj0AgKJD&rs=AOn4CLCvz338TISpXnFQ9VUtzIDysiDthQ"

-- 🔢 Hàm format số
local function FormatNumber(n)
	return tostring(n):reverse():gsub("(%d%d%d)", "%1."):reverse():gsub("^%.", "")
end

-- ⏰ Lấy giờ Hồ Chí Minh (UTC+7)
local function GetTimeHCM()
	local localNow = os.time()
	local offsetLocalVsUTC = os.difftime(localNow, os.time(os.date("!*t")))
	local utc = localNow - offsetLocalVsUTC
	local hcm = utc + 7 * 60 * 60
	return os.date("!%H:%M:%S %d/%m/%Y", hcm)
end

-- 🎯 Kiểm tra item
local function HasItem(item)
	for _, v in pairs(game.ReplicatedStorage.Remotes.CommF_:InvokeServer("getInventory")) do
		if v.Name == item then return true end
	end
	return false
end

-- 🥋 Melee
local function GetMeleeList()
	local all = {"Superhuman","DeathStep","SharkmanKarate","ElectricClaw","DragonTalon","GodHuman","SanguineArt"}
	local owned = {}
	for _, name in pairs(all) do
		if game.ReplicatedStorage.Remotes.CommF_:InvokeServer("Buy" .. name, true) == 1 then
			table.insert(owned, name)
		end
	end
	return #owned > 0 and table.concat(owned, ", ") or "Không có"
end

-- 🧬 Race hiện tại (V1/V2/V3)
local function GetCurrentRace()
    local race = data.Race.Value
    local skillsV3 = {
        Human = "Last Resort", Mink = "Agility", Fishman = "Water Body",
        Skypiea = "Heavenly Blood", Ghoul = "Heightened Senses", Cyborg = "Energy Core"
    }
    if skillsV3[race] and (plr.Backpack:FindFirstChild(skillsV3[race]) or plr.Character:FindFirstChild(skillsV3[race])) then
        return race .. " V3"
    elseif data.Race:FindFirstChild("Evolved") then
        return race .. " V2"
    else
        return race .. " V1"
    end
end

-- 🧬 Race V3 qua Title
local function GetAllRaceV3_Title()
    local raceTitles = {
        ["Godspeed"] = "Rabbit V3",
        ["Hell Hound"] = "Ghoul V3",
        ["Demon"] = "Human V3",
        ["Angel"] = "Skypiea V3",
        ["Fisherman"] = "Fishman V3",
        ["Machine"] = "Cyborg V3"
    }
    local owned = {}
    if plr:FindFirstChild("Titles") then
        for _, title in pairs(plr.Titles:GetChildren()) do
            if title.Value == true and raceTitles[title.Name] then
                table.insert(owned, raceTitles[title.Name])
            end
        end
    end
    return #owned > 0 and table.concat(owned, ", ") or "Chưa có tộc V3 nào"
end

-- 🍎 Trái & Awaken
local function GetFruit()
	return data.DevilFruit.Value ~= "" and data.DevilFruit.Value or "Không có"
end

local function GetAwakenedSkills()
	local fruit = data.DevilFruit.Value
	local valid = {
		["Buddha-Buddha"]=true,["Magma-Magma"]=true,["Dark-Dark"]=true,["Dough-Dough"]=true,
		["Phoenix-Phoenix"]=true,["Flame-Flame"]=true,["Quake-Quake"]=true,["Ice-Ice"]=true,
		["Rumble-Rumble"]=true,["Light-Light"]=true,["Sand-Sand"]=true,["Spider-Spider"]=true
	}
	if not valid[fruit] then return "Không hỗ trợ" end
	local skills = game.ReplicatedStorage.Remotes.CommF_:InvokeServer("getAwakenedAbilities")
	local result = {}
	for _, s in pairs(skills) do
		if s.Awakened then table.insert(result, s.Key) end
	end
	return #result > 0 and table.concat(result, ", ") or "Chưa awaken"
end

-- 📦 Thông tin thêm
local function FormatItemList(list)
	local result = {}
	for _, item in ipairs(list) do
		table.insert(result, (HasItem(item) and "✅" or "❌") .. " " .. item)
	end
	return table.concat(result, "\n")
end

-- Danh sách kiểm tra
local accessories = {"Dark Coat", "Ghoul Mask", "Swan Glasses", "Pale Scarf", "Valkyrie Helm"}
local swords = {"Cursed Dual Katana", "Tushita", "Yama", "Shisui", "Saber"}
local guns = {"Skull Guitar", "Kabucha", "Bizarre Rifle"}
local fruits = {"Leopard-Leopard", "Dough-Dough", "Dragon-Dragon", "Venom-Venom"}
local mats = {"Mirror Fractal", "Dragon Scale", "Bones", "Dark Fragment"}

-- 📤 Hàm gửi webhook
local function SendWebhook(data)
	local jsonData = HttpService:JSONEncode(data)
	request = request or http_request or syn.request
	if request then
		request({
			Url = webhookUrl,
			Method = "POST",
			Headers = { ["Content-Type"] = "application/json" },
			Body = jsonData
		})
	else
		warn("❌ Executor không hỗ trợ HTTP request")
	end
end

-- 🔄 Loop gửi webhook
while task.wait(delay) do
    local inventoryData = game.ReplicatedStorage.Remotes.CommF_:InvokeServer("getInventory")

    -- 🥋 Melee
    local ownedMelee = {}
    for _, name in pairs({"Superhuman","DeathStep","SharkmanKarate","ElectricClaw","DragonTalon","GodHuman","SanguineArt"}) do
        if game.ReplicatedStorage.Remotes.CommF_:InvokeServer("Buy" .. name, true) == 1 then
            table.insert(ownedMelee, name)
        end
    end

    -- 🍎 Fruit Inventory
    local inventoryFruits = {}
    for _, v in pairs(inventoryData) do
        if v.Type == "Blox Fruit" then
            local countText = v.Count and (" x"..tostring(v.Count)) or ""
            table.insert(inventoryFruits, v.Name..countText)
        end
    end

    -- 🗡️ Sword Inventory
    local inventorySwords = {}
    for _, v in pairs(inventoryData) do
        if v.Type == "Sword" then
            table.insert(inventorySwords, v.Name)
        end
    end

    -- ✅ Material hiếm
    local specialMats = {"Valkyrie Helm","Summer Token","Mirror Fractal","Alucard Fragment","Dark Fragment"}
    local inventoryMats = {}
    for _, mat in ipairs(specialMats) do
        for _, v in pairs(inventoryData) do
            if v.Name == mat then
                if v.Name == "Valkyrie Helm" then
                    table.insert(inventoryMats, v.Name)
                else
                    local countText = v.Count and (" x"..tostring(v.Count)) or ""
                    table.insert(inventoryMats, v.Name .. countText)
                end
            end
        end
    end

    -- 📦 Gửi webhook
    local content = {
        username = "📊 Blox Fruits Tracker",
        avatar_url = avatarImg,
        embeds = {{
            title = "✨ Báo cáo real-time của " .. plr.Name,
            color = 0xFFD700,
            fields = {
                    { name = "🏷️ Level", value = "```"..tostring(data.Level.Value).."```", inline = true },
                    { name = "💰 Beli", value = "```"..FormatNumber(data.Beli.Value).."```", inline = true },
                    { name = "💎 Fragments", value = "```"..FormatNumber(data.Fragments.Value).."```", inline = true },
                    { name = "🧬 Race hiện tại", value = "```"..GetCurrentRace().."```", inline = true },
                    { name = "🧬 Race V3 đã mở", value = "```"..GetAllRaceV3_Title().."```", inline = true },

                    { name = "🍏 Fruits", value = "```"..GetFruit().."```", inline = true },
                    { name = "🌌 Awakened", value = "```"..GetAwakenedSkills().."```", inline = true },

                    { name = "🥋 Melee", value = "```"..(#ownedMelee > 0 and table.concat(ownedMelee, "\n") or "Không có").."```", inline = true },
                    { name = "🍎 Inventory Fruit", value = "```"..(#inventoryFruits > 0 and table.concat(inventoryFruits, "\n") or "Không có").."```", inline = true },
                    { name = "🗡️ Sword", value = "```"..(#inventorySwords > 0 and table.concat(inventorySwords, "\n") or "Không có").."```", inline = true },
                    { name = "🧱 Material (Hiếm)", value = "```"..(#inventoryMats > 0 and table.concat(inventoryMats, "\n") or "Không có").."```", inline = true },
                     },            
            footer = { text = "⏰ " .. GetTimeHCM() }
        }}
    }
    SendWebhook(content)
end
