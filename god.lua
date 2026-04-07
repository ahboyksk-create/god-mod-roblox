-- Roblox God Mode Exploit Script - Delta Edition
-- Advanced persistent god mode with multiple protection layers

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")

-- ===== CORE GOD MODE FUNCTIONS =====

-- Function to hook damage events
local function hookDamageEvents()
    -- Hook humanoid damage-taking
    local originalTakeDamage = humanoid.TakeDamage
    humanoid.TakeDamage = function(self, damage)
        return 0 -- Block all damage
    end
    
    -- Hook health property changes
    humanoid:GetPropertyChangedSignal("Health"):Connect(function()
        if humanoid.Health < humanoid.MaxHealth then
            humanoid.Health = humanoid.MaxHealth
        end
    end)
    
    -- Hook health change events
    if humanoid:FindFirstChild("HealthChanged") then
        humanoid.HealthChanged:Connect(function()
            humanoid.Health = humanoid.MaxHealth
        end)
    end
end

-- Function to make character invulnerable to all attacks
local function applyFullInvulnerability()
    -- Set god mode flags
    humanoid.BreakJointsOnDeath = false
    humanoid.RequiresNeck = false
    
    -- Create force field effect
    local forceField = Instance.new("ForceField")
    forceField.Parent = character
    
    -- Add custom invulnerability tag
    local godTag = Instance.new("BoolValue")
    godTag.Name = "GodModeEnabled"
    godTag.Value = true
    godTag.Parent = character
    
    -- Prevent ragdoll
    for _, part in pairs(character:GetChildren()) do
        if part:IsA("BasePart") then
            part.CanCollide = true
            part.Massless = true
            part.CustomPhysicalProperties = PhysicalProperties.new(9e9, 0.3, 0.5)
        end
    end
end

-- Function to intercept remote events for damage
local function interceptRemoteEvents()
    -- Monitor for damage-related remote events
    for _, obj in pairs(ReplicatedStorage:GetDescendants()) do
        if obj:IsA("RemoteEvent") and (obj.Name:lower():find("damage") 
            or obj.Name:lower():find("hit") 
            or obj.Name:lower():find("health")) then
            
            local originalFireServer = obj.FireServer
            obj.FireServer = function(self, ...)
                local args = {...}
                -- Check if damage is being applied to local player
                if args[1] == player or args[1] == character then
                    return nil -- Block the damage call
                end
                return originalFireServer(self, ...)
            end
        end
    end
    
    -- Also check RemoteFunctions
    for _, obj in pairs(ReplicatedStorage:GetDescendants()) do
        if obj:IsA("RemoteFunction") and (obj.Name:lower():find("damage") 
            or obj.Name:lower():find("hit")) then
            
            local originalInvokeServer = obj.InvokeServer
            obj.InvokeServer = function(self, ...)
                local args = {...}
                if args[1] == player or args[1] == character then
                    return {success = false, damage = 0} -- Return no damage
                end
                return originalInvokeServer(self, ...)
            end
        end
    end
end

-- Function to prevent death from any cause
local function preventDeath()
    humanoid.Died:Connect(function()
        -- Immediately respawn without penalty
        humanoid.Health = humanoid.MaxHealth
        
        -- Force respawn if character is dead
        task.spawn(function()
            task.wait(0.1)
            if humanoid.Health <= 0 then
                player:LoadCharacter()
            end
        end)
    end)
    
    -- Constant health regeneration
    local regenConnection
    regenConnection = RunService.Heartbeat:Connect(function(delta)
        if humanoid.Health < humanoid.MaxHealth then
            humanoid.Health = humanoid.MaxHealth
        end
        
        -- Also regenerate other players if they're teammates (optional)
        if _G.godModeShare then
            for _, otherPlayer in pairs(Players:GetPlayers()) do
                if otherPlayer ~= player and otherPlayer.Team == player.Team then
                    local otherChar = otherPlayer.Character
                    if otherChar then
                        local otherHumanoid = otherChar:FindFirstChild("Humanoid")
                        if otherHumanoid and otherHumanoid.Health < otherHumanoid.MaxHealth then
                            otherHumanoid.Health = otherHumanoid.MaxHealth
                        end
                    end
                end
            end
        end
    end)
end

-- Function to handle anti-kick mechanisms
local function setupAntiKick()
    -- Hook kick/ban detection
    Players.PlayerRemoving:Connect(function(leavingPlayer)
        if leavingPlayer == player then
            -- Attempt to rejoin if kicked
            task.spawn(function()
                task.wait(2)
                game:GetService("TeleportService"):Teleport(game.PlaceId, player)
            end)
        end
    end)
    
    -- Monitor for anti-cheat scripts
    for _, descendant in pairs(game:GetDescendants()) do
        if descendant:IsA("Script") and (descendant.Name:lower():find("anti") 
            or descendant.Name:lower():find("cheat") 
            or descendant.Name:lower():find("security")) then
            
            -- Disable anti-cheat scripts
            descendant.Disabled = true
        end
    end
end

-- Function to add visual god mode effects
local function addVisualEffects()
    -- Create aura effect
    local aura = Instance.new("Part")
    aura.Name = "GodModeAura"
    aura.Size = Vector3.new(8, 8, 8)
    aura.Shape = Enum.PartType.Ball
    aura.Transparency = 0.7
    aura.Color = Color3.fromRGB(255, 215, 0) -- Gold color
    aura.Material = Enum.Material.Neon
    aura.CanCollide = false
    aura.Anchored = false
    aura.Locked = true
    
    local weld = Instance.new("Weld")
    weld.Part0 = character.HumanoidRootPart or character:WaitForChild("HumanoidRootPart")
    weld.Part1 = aura
    weld.C0 = CFrame.new(0, 0, 0)
    weld.Parent = aura
    
    aura.Parent = character
    
    -- Create particle emitter for divine effect
    local particles = Instance.new("ParticleEmitter")
    particles.Parent = aura
    particles.Texture = "rbxassetid://242019912"
    particles.Rate = 50
    particles.Lifetime = NumberRange.new(1, 2)
    particles.Speed = NumberRange.new(2, 5)
    particles.Size = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.5),
        NumberSequenceKeypoint.new(1, 0)
    })
    particles.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0),
        NumberSequenceKeypoint.new(1, 1)
    })
    particles.Color = ColorSequence.new(Color3.fromRGB(255, 255, 100))
end

-- Function to enhance abilities
local function enhanceAbilities()
    -- Super speed
    humanoid.WalkSpeed = 50
    
    -- Super jump
    humanoid.JumpPower = 100
    
    -- Infinite jump (mid-air jumps)
    local jumps = 0
    local maxJumps = 5
    
    humanoid.StateChanged:Connect(function(oldState, newState)
        if newState == Enum.HumanoidStateType.Freefall then
            jumps = jumps + 1
        elseif newState == Enum.HumanoidStateType.Landed then
            jumps = 0
        end
    end)
    
    -- Allow mid-air jumps
    local input = game:GetService("UserInputService")
    input.JumpRequest:Connect(function()
        if jumps < maxJumps and humanoid:GetState() == Enum.HumanoidStateType.Freefall then
            humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end)
    
    -- No clip through walls (optional toggle)
    if _G.noclipEnabled then
        local noclipConnection
        noclipConnection = RunService.Stepped:Connect(function()
            for _, part in pairs(character:GetChildren()) do
                if part:IsA("BasePart") then
                    part.CanCollide = false
                end
            end
        end)
    end
end

-- Function to create admin commands interface
local function createAdminInterface()
    -- Create ScreenGui for admin panel
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "Jerry Panel"
    screenGui.Parent = player.PlayerGui
    
    -- Main frame
    local mainFrame = Instance.new("Frame")
    mainFrame.Size = UDim2.new(0, 300, 0, 400)
    mainFrame.Position = UDim2.new(0, 10, 0, 10)
    mainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
    mainFrame.BorderSizePixel = 0
    mainFrame.Parent = screenGui
    
    -- Title
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 40)
    title.Text = "Δ DELTA GOD MODE v2.0"
    title.TextColor3 = Color3.fromRGB(255, 215, 0)
    title.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 18
    title.Parent = mainFrame
    
    -- Status indicator
    local status = Instance.new("TextLabel")
    status.Size = UDim2.new(1, -20, 0, 30)
    status.Position = UDim2.new(0, 10, 0, 50)
    status.Text = "STATUS: ACTIVE ✓"
    status.TextColor3 = Color3.fromRGB(0, 255, 0)
    status.BackgroundTransparency = 1
    status.Font = Enum.Font.Gotham
    status.TextSize = 14
    status.Parent = mainFrame
    
    -- Toggle buttons
    local buttons = {
        {"Share God Mode", function() _G.godModeShare = not _G.godModeShare end},
        {"No Clip", function() _G.noclipEnabled = not _G.noclipEnabled end},
        {"Infinite Yield", function() loadstring(game:HttpGet("https://raw.githubusercontent.com/EdgeIY/infiniteyield/master/source"))() end},
        {"Kill All", function()
            for _, otherPlayer in pairs(Players:GetPlayers()) do
                if otherPlayer ~= player then
                    local char = otherPlayer.Character
                    if char then
                        local hum = char:FindFirstChild("Humanoid")
                        if hum then hum.Health = 0 end
                    end
                end
            end
        end},
        {"Heal All", function()
            for _, otherPlayer in pairs(Players:GetPlayers()) do
                local char = otherPlayer.Character
                if char then
                    local hum = char:FindFirstChild("Humanoid")
                    if hum then hum.Health = hum.MaxHealth end
                end
            end
        end}
    }
    
    local yOffset = 90
    for i, buttonData in ipairs(buttons) do
        local buttonName, buttonFunc = buttonData[1], buttonData[2]
        
        local button = Instance.new("TextButton")
        button.Size = UDim2.new(1, -20, 0, 35)
        button.Position = UDim2.new(0, 10, 0, yOffset)
        button.Text = buttonName
        button.TextColor3 = Color3.fromRGB(255, 255, 255)
        button.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
        button.Font = Enum.Font.Gotham
        button.TextSize = 14
        
        button.MouseButton1Click:Connect(buttonFunc)
        button.Parent = mainFrame
        
        yOffset = yOffset + 40
    end
    
    -- Close button
    local closeButton = Instance.new("TextButton")
    closeButton.Size = UDim2.new(1, -20, 0, 35)
    closeButton.Position = UDim2.new(0, 10, 1, -45)
    closeButton.Text = "CLOSE PANEL"
    closeButton.TextColor3 = Color3.fromRGB(255, 100, 100)
    closeButton.BackgroundColor3 = Color3.fromRGB(80, 30, 30)
    closeButton.Font = Enum.Font.GothamBold
    
    closeButton.MouseButton1Click:Connect(function()
        screenGui:Destroy()
    end)
    closeButton.Parent = mainFrame
    
    -- Make frame draggable
    local dragging = false
    local dragInput, dragStart, startPos
    
    mainFrame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = mainFrame.Position
            
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    
    mainFrame.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement then
            dragInput = input
        end
    end)
    
    game:GetService("UserInputService").InputChanged:Connect(function(input)
        if dragging and input == dragInput then
            local delta = input.Position - dragStart
            mainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X,
                                         startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

-- Function to handle character respawns
local function handleRespawn()
    player.CharacterAdded:Connect(function(newChar)
        character = newChar
        humanoid = newChar:WaitForChild("Humanoid")
        
        -- Reapply all god mode features to new character
        task.wait(0.5) -- Wait for character to fully load
        
        hookDamageEvents()
        applyFullInvulnerability()
        preventDeath()
        addVisualEffects()
        enhanceAbilities()
        
        print("[Δ] God mode reapplied to new character")
    end)
end

-- Function to initialize everything
local function initializeGodMode()
    print("[Δ] Initializing Delta God Mode...")
    
    -- Apply all protections
    hookDamageEvents()
    applyFullInvulnerability()
    interceptRemoteEvents()
    preventDeath()
    setupAntiKick()
    addVisualEffects()
    enhanceAbilities()
    
    -- Create admin interface
    createAdminInterface()
    
    -- Setup respawn handling
    handleRespawn()
    
    print("[Δ] God Mode fully activated! You are now invincible.")
    
    -- Notification
    game.StarterGui:SetCore("SendNotification", {
        Title = "Δ DELTA GOD MODE",
        Text = "Activated successfully! Press F9 for admin panel.",
        Duration = 5,
        Icon = "rbxassetid://4483345998"
    })
end

-- Keybind to toggle admin panel (F9)
local input = game:GetService("UserInputService")
input.InputBegan:Connect(function(key)
    if key.KeyCode == Enum.KeyCode.F9 then
        if player.PlayerGui:FindFirstChild("GodModePanel") then
            player.PlayerGui.GodModePanel:Destroy()
        else
            createAdminInterface()
        end
    end
end)

-- Start the god mode
initializeGodMode()

-- Keep script running and protected
while true do
    task.wait(10) -- Regular maintenance checks
    
    -- Ensure god mode is still active
    if character and humanoid then
        if humanoid.Health < humanoid.MaxHealth then
            humanoid.Health = humanoid.MaxHealth
        end
        
        -- Reapply force field if missing
        if not character:FindFirstChild("ForceField") then
            local ff = Instance.new("ForceField")
            ff.Parent = character
        end
        
        -- Ensure god mode tag exists
        if not character:FindFirstChild("GodModeEnabled") then
            local godTag = Instance.new("BoolValue")
            godTag.Name = "GodModeEnabled"
            godTag.Value = true
            godTag.Parent = character
        end
    end
    
    -- Check for new remote events periodically
    interceptRemoteEvents()
end

print("[Δ] Delta God Mode script loaded and running.")
