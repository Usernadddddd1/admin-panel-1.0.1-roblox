local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local flyEnabled = false
local flyBodyVelocity = nil
local flyGyro = nil
local noclipEnabled = false
local godModeEnabled = false
local invisEnabled = false
local customSpeedEnabled = false
local customSpeedValue = 16
local infiniteJumpEnabled = false
local espEnabled = false
local espObjects = {}
local teleportHistory = {}
local activeNotifications = {}
local originalTransparencies = {}
local activeTextParts = {}

local gui = Instance.new("ScreenGui")
gui.Name = "AdminPanel"
gui.ResetOnSpawn = false
pcall(function() gui.Parent = LocalPlayer:WaitForChild("PlayerGui") end)

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 320, 0, 85)
mainFrame.Position = UDim2.new(0.5, -160, 0, 50)
mainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 25)
mainFrame.BackgroundTransparency = 0.05
mainFrame.BorderSizePixel = 0
mainFrame.Visible = true
mainFrame.Parent = gui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 25)
title.BackgroundTransparency = 1
title.Text = "Admin Panel [Insert]"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextScaled = true
title.Font = Enum.Font.GothamBold
title.Parent = mainFrame

local commandBox = Instance.new("TextBox")
commandBox.Size = UDim2.new(1, -70, 0, 35)
commandBox.Position = UDim2.new(0, 5, 0, 30)
commandBox.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
commandBox.TextColor3 = Color3.fromRGB(255, 255, 255)
commandBox.PlaceholderText = "/help - все команды"
commandBox.ClearTextOnFocus = false
commandBox.Font = Enum.Font.Gotham
commandBox.TextSize = 14
commandBox.Parent = mainFrame

local executeBtn = Instance.new("TextButton")
executeBtn.Size = UDim2.new(0, 55, 0, 35)
executeBtn.Position = UDim2.new(1, -60, 0, 30)
executeBtn.BackgroundColor3 = Color3.fromRGB(0, 120, 215)
executeBtn.Text = "▶"
executeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
executeBtn.Font = Enum.Font.GothamBold
executeBtn.TextSize = 20
executeBtn.BorderSizePixel = 0
executeBtn.Parent = mainFrame

local notificationContainer = Instance.new("Frame")
notificationContainer.Size = UDim2.new(0, 450, 1, 0)
notificationContainer.Position = UDim2.new(0.5, -225, 0.5, -250)
notificationContainer.BackgroundTransparency = 1
notificationContainer.Visible = true
notificationContainer.Parent = gui

local function sendMessage(text, msgType)
    local color = Color3.fromRGB(100, 150, 255)
    local icon = "📌"
    
    if msgType == "success" then
        color = Color3.fromRGB(100, 255, 100)
        icon = "✅"
    elseif msgType == "error" then
        color = Color3.fromRGB(255, 80, 80)
        icon = "❌"
    elseif msgType == "warning" then
        color = Color3.fromRGB(255, 200, 80)
        icon = "⚠️"
    end
    
    local notification = Instance.new("Frame")
    notification.Size = UDim2.new(0, 400, 0, 40)
    notification.Position = UDim2.new(0.5, -200, 0.5, -20)
    notification.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
    notification.BackgroundTransparency = 0.1
    notification.BorderSizePixel = 1
    notification.BorderColor3 = color
    notification.ClipsDescendants = true
    notification.Parent = notificationContainer
    
    local iconLabel = Instance.new("TextLabel")
    iconLabel.Size = UDim2.new(0, 35, 1, 0)
    iconLabel.Position = UDim2.new(0, 5, 0, 0)
    iconLabel.BackgroundTransparency = 1
    iconLabel.Text = icon
    iconLabel.TextColor3 = color
    iconLabel.TextSize = 20
    iconLabel.Font = Enum.Font.GothamBold
    iconLabel.TextYAlignment = Enum.TextYAlignment.Center
    iconLabel.Parent = notification
    
    local textLabel = Instance.new("TextLabel")
    textLabel.Size = UDim2.new(1, -50, 1, 0)
    textLabel.Position = UDim2.new(0, 45, 0, 0)
    textLabel.BackgroundTransparency = 1
    textLabel.Text = text
    textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    textLabel.TextSize = 14
    textLabel.Font = Enum.Font.Gotham
    textLabel.TextXAlignment = Enum.TextXAlignment.Left
    textLabel.TextYAlignment = Enum.TextYAlignment.Center
    textLabel.Parent = notification
    
    for _, notif in pairs(activeNotifications) do
        local newPos = notif.Position.Y.Offset + 45
        local tween = TweenService:Create(notif, 
            TweenInfo.new(0.3, Enum.EasingStyle.Quad), 
            {Position = UDim2.new(0.5, -200, 0.5, newPos - 20)}
        )
        tween:Play()
    end
    
    table.insert(activeNotifications, notification)
    
    notification.BackgroundTransparency = 0.5
    local appearTween = TweenService:Create(notification, 
        TweenInfo.new(0.3, Enum.EasingStyle.Quad), 
        {BackgroundTransparency = 0.1}
    )
    appearTween:Play()
    
    local pulseTween = TweenService:Create(iconLabel, 
        TweenInfo.new(0.2, Enum.EasingStyle.Back), 
        {TextSize = 24}
    )
    pulseTween:Play()
    wait(0.1)
    local pulseBackTween = TweenService:Create(iconLabel, 
        TweenInfo.new(0.2, Enum.EasingStyle.Back), 
        {TextSize = 20}
    )
    pulseBackTween:Play()
    
    game:GetService("Debris"):AddItem(notification, 4)
    
    wait(4)
    for i, notif in pairs(activeNotifications) do
        if notif == notification then
            table.remove(activeNotifications, i)
            break
        end
    end
    
    for i, notif in pairs(activeNotifications) do
        local targetY = -20 + (i - 1) * 45
        local tween = TweenService:Create(notif, 
            TweenInfo.new(0.3, Enum.EasingStyle.Quad), 
            {Position = UDim2.new(0.5, -200, 0.5, targetY)}
        )
        tween:Play()
    end
end

local function sendBigMessage(lines)
    for i = 1, #lines do
        sendMessage(lines[i], "warning")
        wait(0.25)
    end
end

local function clearChat()
    pcall(function()
        local chatFrame = LocalPlayer.PlayerGui:FindFirstChild("Chat")
        if chatFrame then
            local messageListChat = chatFrame:FindFirstChild("ChatBarParentFrame")
            if messageListChat then
                local scrollFrame = messageListChat:FindFirstChild("Frame_MessageList")
                if scrollFrame then
                    for _, child in pairs(scrollFrame:GetChildren()) do
                        if child:IsA("Frame") and child.Name == "MessageContainer" then
                            child:Destroy()
                        end
                    end
                end
            end
        end
    end)
    
    for i = 1, 10 do
        local msg = Instance.new("Message")
        msg.Text = ""
        msg.Parent = workspace
        game:GetService("Debris"):AddItem(msg, 0.1)
    end
    
    sendMessage("Чат очищен!", "success")
end

local function saveOriginalTransparency()
    originalTransparencies = {}
    local char = LocalPlayer.Character
    if char then
        for _, part in pairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                originalTransparencies[part] = part.Transparency
            elseif part:IsA("Decal") then
                originalTransparencies[part] = part.Transparency
            end
        end
    end
end

local function restoreOriginalTransparency()
    for part, trans in pairs(originalTransparencies) do
        if part and part.Parent then
            if part:IsA("BasePart") or part:IsA("Decal") then
                part.Transparency = trans
            end
        end
    end
    originalTransparencies = {}
end

local function applyNoclip()
    if not noclipEnabled then return end
    local char = LocalPlayer.Character
    if char then
        for _, part in pairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                part.CanCollide = false
            end
        end
    end
end

local function applyInvisible()
    if not invisEnabled then return end
    local char = LocalPlayer.Character
    if char then
        for _, part in pairs(char:GetDescendants()) do
            if part:IsA("BasePart") then
                part.Transparency = 1
            elseif part:IsA("Decal") then
                part.Transparency = 1
            end
        end
    end
end

local function applyGodMode()
    if not godModeEnabled then return end
    local char = LocalPlayer.Character
    if char and char:FindFirstChild("Humanoid") then
        char.Humanoid.MaxHealth = math.huge
        char.Humanoid.Health = math.huge
        char.Humanoid.BreakJointsOnDeath = false
    end
end

local function applySpeed()
    if not customSpeedEnabled then return end
    local char = LocalPlayer.Character
    if char and char:FindFirstChild("Humanoid") then
        char.Humanoid.WalkSpeed = customSpeedValue
    end
end

local function applyInfiniteJump()
    if not infiniteJumpEnabled then return end
    local char = LocalPlayer.Character
    if char and char:FindFirstChild("Humanoid") then
        char.Humanoid.JumpPower = 50
    end
end

local function applyFly()
    if not flyEnabled then return end
    local char = LocalPlayer.Character
    if not char then return end
    local humanoid = char:FindFirstChild("Humanoid")
    local rootPart = char:FindFirstChild("HumanoidRootPart")
    if not humanoid or not rootPart then return end
    
    if not flyBodyVelocity or flyBodyVelocity.Parent == nil then
        flyBodyVelocity = Instance.new("BodyVelocity")
        flyBodyVelocity.MaxForce = Vector3.new(100000, 100000, 100000)
        flyBodyVelocity.Velocity = Vector3.new(0, 0, 0)
        flyBodyVelocity.Parent = rootPart
    end
    
    if not flyGyro or flyGyro.Parent == nil then
        flyGyro = Instance.new("BodyGyro")
        flyGyro.MaxTorque = Vector3.new(100000, 100000, 100000)
        flyGyro.CFrame = rootPart.CFrame
        flyGyro.Parent = rootPart
    end
    
    humanoid.PlatformStand = true
end

local function createTextOverhead(text)
    for _, obj in pairs(activeTextParts) do
        if obj and obj.Parent then
            obj:Destroy()
        end
    end
    activeTextParts = {}
    
    local char = LocalPlayer.Character
    if not char then
        sendMessage("Персонаж не найден", "error")
        return
    end
    
    local head = char:FindFirstChild("Head")
    if not head then
        sendMessage("Голова не найдена", "error")
        return
    end
    
    local billboard = Instance.new("BillboardGui")
    billboard.Name = "TextOverhead"
    billboard.Size = UDim2.new(0, 200, 0, 50)
    billboard.StudsOffset = Vector3.new(0, 2.5, 0)
    billboard.AlwaysOnTop = true
    billboard.Parent = head
    
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 1, 0)
    frame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    frame.BackgroundTransparency = 0.5
    frame.BorderSizePixel = 1
    frame.BorderColor3 = Color3.fromRGB(255, 255, 255)
    frame.Parent = billboard
    
    local textLabel = Instance.new("TextLabel")
    textLabel.Size = UDim2.new(1, -10, 1, -5)
    textLabel.Position = UDim2.new(0, 5, 0, 2)
    textLabel.BackgroundTransparency = 1
    textLabel.Text = text
    textLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    textLabel.TextSize = 18
    textLabel.Font = Enum.Font.GothamBold
    textLabel.TextScaled = true
    textLabel.Parent = frame
    
    table.insert(activeTextParts, billboard)
    
    sendMessage("Текст \"" .. text .. "\" появился над головой", "success")
end

local function removeTextOverhead()
    for _, obj in pairs(activeTextParts) do
        if obj and obj.Parent then
            obj:Destroy()
        end
    end
    activeTextParts = {}
    sendMessage("Текст над головой убран", "info")
end

spawn(function()
    while true do
        wait(0.2)
        applyGodMode()
        applySpeed()
        applyInvisible()
        applyNoclip()
        applyInfiniteJump()
    end
end)

local flySpeed = 60
local moveVector = Vector3.new()
local camera = workspace.CurrentCamera

UserInputService.InputBegan:Connect(function(input)
    if not flyEnabled then return end
    if input.KeyCode == Enum.KeyCode.W then moveVector = moveVector + Vector3.new(0, 0, -1) end
    if input.KeyCode == Enum.KeyCode.S then moveVector = moveVector + Vector3.new(0, 0, 1) end
    if input.KeyCode == Enum.KeyCode.A then moveVector = moveVector + Vector3.new(-1, 0, 0) end
    if input.KeyCode == Enum.KeyCode.D then moveVector = moveVector + Vector3.new(1, 0, 0) end
    if input.KeyCode == Enum.KeyCode.Space then moveVector = moveVector + Vector3.new(0, 1, 0) end
    if input.KeyCode == Enum.KeyCode.LeftControl then moveVector = moveVector + Vector3.new(0, -1, 0) end
end)

UserInputService.InputEnded:Connect(function(input)
    if not flyEnabled then return end
    if input.KeyCode == Enum.KeyCode.W then moveVector = moveVector - Vector3.new(0, 0, -1) end
    if input.KeyCode == Enum.KeyCode.S then moveVector = moveVector - Vector3.new(0, 0, 1) end
    if input.KeyCode == Enum.KeyCode.A then moveVector = moveVector - Vector3.new(-1, 0, 0) end
    if input.KeyCode == Enum.KeyCode.D then moveVector = moveVector - Vector3.new(1, 0, 0) end
    if input.KeyCode == Enum.KeyCode.Space then moveVector = moveVector - Vector3.new(0, 1, 0) end
    if input.KeyCode == Enum.KeyCode.LeftControl then moveVector = moveVector - Vector3.new(0, -1, 0) end
end)

RunService.RenderStepped:Connect(function()
    if not flyEnabled then return end
    local char = LocalPlayer.Character
    local rootPart = char and char:FindFirstChild("HumanoidRootPart")
    if rootPart and flyBodyVelocity and flyGyro then
        local moveDirection = (camera.CFrame:VectorToWorldSpace(moveVector) * flySpeed)
        flyBodyVelocity.Velocity = moveDirection
        flyGyro.CFrame = camera.CFrame
    end
end)

local function stopFly()
    flyEnabled = false
    moveVector = Vector3.new()
    local char = LocalPlayer.Character
    if char and char:FindFirstChild("Humanoid") then
        char.Humanoid.PlatformStand = false
    end
    if flyBodyVelocity then flyBodyVelocity:Destroy() end
    if flyGyro then flyGyro:Destroy() end
    flyBodyVelocity = nil
    flyGyro = nil
end

local function toggleESP()
    espEnabled = not espEnabled
    if espEnabled then
        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                local highlight = Instance.new("Highlight")
                highlight.Name = "ESP_" .. player.Name
                highlight.FillTransparency = 0.7
                highlight.OutlineColor = Color3.fromRGB(255, 0, 0)
                highlight.FillColor = Color3.fromRGB(255, 0, 0)
                highlight.Parent = player.Character or player.CharacterAdded:Wait()
                table.insert(espObjects, highlight)
                
                player.CharacterAdded:Connect(function(char)
                    wait(0.5)
                    local newHighlight = Instance.new("Highlight")
                    newHighlight.Name = "ESP_" .. player.Name
                    newHighlight.FillTransparency = 0.7
                    newHighlight.OutlineColor = Color3.fromRGB(255, 0, 0)
                    newHighlight.FillColor = Color3.fromRGB(255, 0, 0)
                    newHighlight.Parent = char
                    table.insert(espObjects, newHighlight)
                end)
            end
        end
        sendMessage("ESP включён", "success")
    else
        for _, obj in pairs(espObjects) do
            if obj then obj:Destroy() end
        end
        espObjects = {}
        sendMessage("ESP выключен", "info")
    end
end

local function resetAllEffects()
    if flyEnabled then stopFly() end
    if noclipEnabled then
        noclipEnabled = false
        local char = LocalPlayer.Character
        if char then
            for _, part in pairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = true
                end
            end
        end
    end
    if godModeEnabled then
        godModeEnabled = false
        local char = LocalPlayer.Character
        if char and char:FindFirstChild("Humanoid") then
            char.Humanoid.MaxHealth = 100
            char.Humanoid.Health = 100
            char.Humanoid.BreakJointsOnDeath = true
        end
    end
    if invisEnabled then
        invisEnabled = false
        restoreOriginalTransparency()
    end
    if customSpeedEnabled then
        customSpeedEnabled = false
        customSpeedValue = 16
        local char = LocalPlayer.Character
        if char and char:FindFirstChild("Humanoid") then
            char.Humanoid.WalkSpeed = 16
        end
    end
    if infiniteJumpEnabled then
        infiniteJumpEnabled = false
    end
    removeTextOverhead()
    sendMessage("Все эффекты сброшены", "success")
end

local function executeCommand(cmd)
    local parts = {}
    for word in cmd:gmatch("%S+") do
        table.insert(parts, word)
    end
    
    if #parts == 0 then return end
    local command = parts[1]:lower()
    
    if command == "/help" or command == "/h" then
        sendBigMessage({
            "══════════ ВСЕ КОМАНДЫ ══════════",
            "📌 /heal, /h - Исцеление",
            "💀 /kill, /k - Смерть",
            "⚡ /speed [число], /sd - Скорость",
            "🐢 /unspeed, /unsd - Сброс скорости",
            "✈️ /fly, /f - Полёт",
            "🛑 /unfly, /uf - Отключить полёт",
            "🛡️ /gmode, /god - Режим бога",
            "🔓 /ungmode, /ungod - Выкл режим бога",
            "👻 /invis, /in - Невидимость",
            "👀 /uninvis, /unin - Выкл невидимость",
            "🧱 /noclip, /nclip - Проход сквозь стены",
            "🚫 /unnoclip, /unnclip - Выкл noclip",
            "🦘 /infjump, /inf - Бесконечные прыжки",
            "🦘 /uninfjump, /uninf - Выкл инф прыжки",
            "🌀 /tp [ник] - Телепорт",
            "🔄 /tplast - Вернуться назад",
            "📋 /players, /pl - Список игроков",
            "🔄 /reset, /re - Сброс эффектов",
            "🧹 /clear, /c - Очистить всё",
            "👁️ /esp - Вкл/Выкл ESP",
            "💬 !s [текст] или /say [текст] - Текст над головой",
            "🗑️ /removetext - Убрать текст",
            "══════════════════════════════"
        })
    
    elseif command == "/heal" or command == "/h" then
        local char = LocalPlayer.Character
        if char and char:FindFirstChild("Humanoid") then
            char.Humanoid.Health = char.Humanoid.MaxHealth
            sendMessage("Вы исцелены!", "success")
        end
    
    elseif command == "/kill" or command == "/k" then
        local char = LocalPlayer.Character
        if char and char:FindFirstChild("Humanoid") then
            char.Humanoid.Health = 0
            sendMessage("Вы убиты", "error")
        end
    
    elseif command == "/speed" or command == "/sd" then
        if parts[2] then
            local spd = tonumber(parts[2])
            if spd and spd > 0 and spd < 500 then
                customSpeedValue = spd
                customSpeedEnabled = true
                sendMessage("Скорость установлена: " .. spd, "success")
            else
                sendMessage("Используйте: /speed [16-500]", "error")
            end
        else
            sendMessage("Текущая скорость: " .. customSpeedValue, "info")
        end
    elseif command == "/unspeed" or command == "/unsd" then
        customSpeedEnabled = false
        customSpeedValue = 16
        local char = LocalPlayer.Character
        if char and char:FindFirstChild("Humanoid") then
            char.Humanoid.WalkSpeed = 16
        end
        sendMessage("Скорость сброшена до 16", "info")
    
    elseif command == "/fly" or command == "/f" then
        if not flyEnabled then
            flyEnabled = true
            sendMessage("Полёт включён (WASD + Пробел/Ctrl)", "success")
            applyFly()
        else
            sendMessage("Полёт уже активен. Используйте /unfly", "warning")
        end
    elseif command == "/unfly" or command == "/uf" then
        if flyEnabled then
            stopFly()
            sendMessage("Полёт выключен", "info")
        else
            sendMessage("Полёт не активен", "error")
        end
    
    elseif command == "/gmode" or command == "/god" then
        godModeEnabled = true
        applyGodMode()
        sendMessage("Режим бога включён", "success")
    elseif command == "/ungmode" or command == "/ungod" then
        godModeEnabled = false
        local char = LocalPlayer.Character
        if char and char:FindFirstChild("Humanoid") then
            char.Humanoid.MaxHealth = 100
            char.Humanoid.Health = 100
            char.Humanoid.BreakJointsOnDeath = true
        end
        sendMessage("Режим бога выключен", "info")
    
    elseif command == "/invis" or command == "/in" then
        if not invisEnabled then
            saveOriginalTransparency()
            invisEnabled = true
            applyInvisible()
            sendMessage("Невидимость включена", "success")
        else
            sendMessage("Невидимость уже активна", "warning")
        end
    elseif command == "/uninvis" or command == "/unin" then
        if invisEnabled then
            invisEnabled = false
            restoreOriginalTransparency()
            sendMessage("Невидимость выключена", "info")
        else
            sendMessage("Невидимость не активна", "error")
        end
    
    elseif command == "/noclip" or command == "/nclip" then
        noclipEnabled = true
        applyNoclip()
        sendMessage("Noclip включён", "success")
    elseif command == "/unnoclip" or command == "/unnclip" then
        noclipEnabled = false
        local char = LocalPlayer.Character
        if char then
            for _, part in pairs(char:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = true
                end
            end
        end
        sendMessage("Noclip выключен", "info")
    
    elseif command == "/infjump" or command == "/inf" then
        infiniteJumpEnabled = true
        UserInputService.JumpRequest:Connect(function()
            if infiniteJumpEnabled then
                local char = LocalPlayer.Character
                if char and char:FindFirstChild("Humanoid") then
                    char.Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
                end
            end
        end)
        sendMessage("Бесконечные прыжки включены", "success")
    elseif command == "/uninfjump" or command == "/uninf" then
        infiniteJumpEnabled = false
        sendMessage("Бесконечные прыжки выключены", "info")
    
    elseif command == "/tp" or command == "/teleport" then
        if parts[2] then
            local target = nil
            for _, player in pairs(Players:GetPlayers()) do
                if string.lower(player.Name) == string.lower(parts[2]) then
                    target = player
                    break
                end
            end
            if target and target.Character then
                local char = LocalPlayer.Character
                if char and char:FindFirstChild("HumanoidRootPart") then
                    table.insert(teleportHistory, char.HumanoidRootPart.CFrame)
                    char.HumanoidRootPart.CFrame = target.Character.HumanoidRootPart.CFrame * CFrame.new(0, 3, 0)
                    sendMessage("Телепорт к " .. target.Name, "success")
                end
            else
                sendMessage("Игрок не найден", "error")
            end
        else
            sendMessage("Используйте: /tp [ник]", "warning")
        end
    elseif command == "/tplast" then
        if #teleportHistory > 0 then
            local char = LocalPlayer.Character
            if char and char:FindFirstChild("HumanoidRootPart") then
                char.HumanoidRootPart.CFrame = teleportHistory[#teleportHistory]
                table.remove(teleportHistory)
                sendMessage("Возврат на прошлую точку", "success")
            end
        else
            sendMessage("Нет точек для возврата", "error")
        end
    
    elseif command == "/players" or command == "/pl" then
        local list = "Игроки: "
        for _, player in pairs(Players:GetPlayers()) do
            list = list .. player.Name .. ", "
        end
        sendMessage(list:sub(1, -3), "info")
    
    elseif command == "/reset" or command == "/re" then
        resetAllEffects()
    
    elseif command == "/clear" or command == "/c" then
        resetAllEffects()
        clearChat()
        sendMessage("Полная очистка выполнена", "success")
    
    elseif command == "/esp" then
        toggleESP()
    
    elseif command == "/say" or command == "/s" or command == "!s" then
        if #parts >= 2 then
            local text = table.concat(parts, " ", 2)
            createTextOverhead(text)
        else
            sendMessage("Используйте: !s [текст] или /say [текст]", "warning")
        end
    
    elseif command == "/removetext" or command == "/rt" then
        removeTextOverhead()
    
    else
        sendMessage("Неизвестная команда. Используйте /help", "error")
    end
end

executeBtn.MouseButton1Click:Connect(function()
    local text = commandBox.Text
    if text and text ~= "" then
        executeCommand(text)
        commandBox.Text = ""
    end
end)

commandBox.FocusLost:Connect(function(enterPressed)
    if enterPressed then
        local text = commandBox.Text
        if text and text ~= "" then
            executeCommand(text)
            commandBox.Text = ""
        end
    end
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.Insert then
        mainFrame.Visible = not mainFrame.Visible
    end
end)

LocalPlayer.CharacterAdded:Connect(function(char)
    wait(0.5)
    if godModeEnabled then applyGodMode() end
    if invisEnabled then
        saveOriginalTransparency()
        applyInvisible()
    end
    if noclipEnabled then applyNoclip() end
    if customSpeedEnabled then applySpeed() end
    if flyEnabled then applyFly() end
    if #activeTextParts > 0 then
        wait(0.3)
        for _, obj in pairs(activeTextParts) do
            if obj and obj.Parent then
                obj.Parent = char:FindFirstChild("Head")
            end
        end
    end
end)

sendMessage("Панель загружена! Нажмите Insert", "success")
sendMessage("Введите /help для списка команд", "info")
