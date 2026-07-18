loadstring([[
    local Players=game:GetService("Players")
    local RunService=game:GetService("RunService")
    local TweenService=game:GetService("TweenService")
    local player=Players.LocalPlayer
    local camera=workspace.CurrentCamera

    local farmEnabled=false
    local antiAFKEnabled=false
    local aimbotEnabled=false
    local espEnabled=false
    local espObjects={}
    local collectedCoins={}
    local farmTask=nil
    local currentTween=nil
    local isActive=true

    local screenGui=Instance.new("ScreenGui")
    screenGui.Parent=player.PlayerGui
    screenGui.ResetOnSpawn=false

    local mainFrame=Instance.new("Frame")
    mainFrame.Parent=screenGui
    mainFrame.Size=UDim2.new(0,260,0,340)
    mainFrame.Position=UDim2.new(0.5,-130,0.1,0)
    mainFrame.BackgroundColor3=Color3.new(0.05,0.05,0.08)
    mainFrame.BackgroundTransparency=0.05
    mainFrame.BorderSizePixel=0

    local corner=Instance.new("UICorner")
    corner.Parent=mainFrame
    corner.CornerRadius=UDim.new(0,10)

    local titleBar=Instance.new("Frame")
    titleBar.Parent=mainFrame
    titleBar.Size=UDim2.new(1,0,0.1,0)
    titleBar.BackgroundColor3=Color3.new(1,0.5,0)
    titleBar.BackgroundTransparency=0.15
    titleBar.BorderSizePixel=0

    local titleCorner=Instance.new("UICorner")
    titleCorner.Parent=titleBar
    titleCorner.CornerRadius=UDim.new(0,10)

    local title=Instance.new("TextLabel")
    title.Parent=titleBar
    title.Size=UDim2.new(0.6,0,1,0)
    title.Position=UDim2.new(0.05,0,0,0)
    title.BackgroundTransparency=1
    title.Text="Pulse Hub"
    title.TextColor3=Color3.new(1,1,1)
    title.TextScaled=true
    title.Font=Enum.Font.GothamBold
    title.TextXAlignment=Enum.TextXAlignment.Left

    local closeBtn=Instance.new("TextButton")
    closeBtn.Parent=titleBar
    closeBtn.Size=UDim2.new(0,25,0,25)
    closeBtn.Position=UDim2.new(0.88,0,0.02,0)
    closeBtn.BackgroundColor3=Color3.new(0.8,0.15,0.15)
    closeBtn.BackgroundTransparency=0.1
    closeBtn.BorderSizePixel=0
    closeBtn.Text="✕"
    closeBtn.TextColor3=Color3.new(1,1,1)
    closeBtn.TextScaled=true
    closeBtn.Font=Enum.Font.GothamBold

    local minimizeBtn=Instance.new("TextButton")
    minimizeBtn.Parent=titleBar
    minimizeBtn.Size=UDim2.new(0,25,0,25)
    minimizeBtn.Position=UDim2.new(0.76,0,0.02,0)
    minimizeBtn.BackgroundColor3=Color3.new(1,0.5,0)
    minimizeBtn.BackgroundTransparency=0.1
    minimizeBtn.BorderSizePixel=0
    minimizeBtn.Text="−"
    minimizeBtn.TextColor3=Color3.new(1,1,1)
    minimizeBtn.TextScaled=true
    minimizeBtn.Font=Enum.Font.GothamBold

    local line=Instance.new("Frame")
    line.Parent=minimizeBtn
    line.Size=UDim2.new(0.6,0,0.06,0)
    line.Position=UDim2.new(0.2,0,0.7,0)
    line.BackgroundColor3=Color3.new(1,0.7,0)
    line.BorderSizePixel=0

    local content=Instance.new("Frame")
    content.Parent=mainFrame
    content.Size=UDim2.new(1,0,0.86,0)
    content.Position=UDim2.new(0,0,0.12,0)
    content.BackgroundTransparency=1

    local function createToggle(parent, text, yPos)
        local container=Instance.new("Frame")
        container.Parent=parent
        container.Size=UDim2.new(0.92,0,0.12,0)
        container.Position=UDim2.new(0.04,0,yPos,0)
        container.BackgroundColor3=Color3.new(0.1,0.1,0.15)
        container.BackgroundTransparency=0.3
        container.BorderSizePixel=0

        local cCorner=Instance.new("UICorner")
        cCorner.Parent=container
        cCorner.CornerRadius=UDim.new(0,6)

        local label=Instance.new("TextLabel")
        label.Parent=container
        label.Size=UDim2.new(0.5,0,1,0)
        label.Position=UDim2.new(0.05,0,0,0)
        label.BackgroundTransparency=1
        label.Text=text
        label.TextColor3=Color3.new(1,1,1)
        label.TextScaled=true
        label.Font=Enum.Font.Gotham
        label.TextXAlignment=Enum.TextXAlignment.Left

        local btn=Instance.new("ImageButton")
        btn.Parent=container
        btn.Size=UDim2.new(0,45,0,20)
        btn.Position=UDim2.new(0.72,0,0.15,0)
        btn.BackgroundColor3=Color3.new(0.8,0.2,0.2)
        btn.BackgroundTransparency=0.15
        btn.BorderSizePixel=0

        local bCorner=Instance.new("UICorner")
        bCorner.Parent=btn
        bCorner.CornerRadius=UDim.new(0,5)

        local btnLabel=Instance.new("TextLabel")
        btnLabel.Parent=btn
        btnLabel.Size=UDim2.new(1,0,1,0)
        btnLabel.BackgroundTransparency=1
        btnLabel.Text="OFF"
        btnLabel.TextColor3=Color3.new(1,1,1)
        btnLabel.TextScaled=true
        btnLabel.Font=Enum.Font.GothamBold

        local state=false
        return container, btn, btnLabel, function()
            state=not state
            btn.BackgroundColor3=state and Color3.new(0.2,0.8,0.2) or Color3.new(0.8,0.2,0.2)
            btnLabel.Text=state and "ON" or "OFF"
            return state
        end, function() return state end
    end

    local espContainer, espBtn, espLabel, toggleEsp, getEsp = createToggle(content, "ESP", 0.05)
    local aimContainer, aimBtn, aimLabel, toggleAim, getAim = createToggle(content, "Aimbot", 0.20)
    local farmContainer, farmBtn, farmLabel, toggleFarm, getFarm = createToggle(content, "Фарм", 0.35)
    local afkContainer, afkBtn, afkLabel, toggleAFK, getAFK = createToggle(content, "Anti-AFK", 0.50)

    local timeContainer=Instance.new("Frame")
    timeContainer.Parent=content
    timeContainer.Size=UDim2.new(0.92,0,0.1,0)
    timeContainer.Position=UDim2.new(0.04,0,0.65,0)
    timeContainer.BackgroundColor3=Color3.new(0.1,0.1,0.15)
    timeContainer.BackgroundTransparency=0.3
    timeContainer.BorderSizePixel=0

    local tCorner=Instance.new("UICorner")
    tCorner.Parent=timeContainer
    tCorner.CornerRadius=UDim.new(0,6)

    local timeLabel=Instance.new("TextLabel")
    timeLabel.Parent=timeContainer
    timeLabel.Size=UDim2.new(0.5,0,1,0)
    timeLabel.Position=UDim2.new(0.05,0,0,0)
    timeLabel.BackgroundTransparency=1
    timeLabel.Text="Время"
    timeLabel.TextColor3=Color3.new(1,1,1)
    timeLabel.TextScaled=true
    timeLabel.Font=Enum.Font.Gotham
    timeLabel.TextXAlignment=Enum.TextXAlignment.Left

    local timeBox=Instance.new("TextBox")
    timeBox.Parent=timeContainer
    timeBox.Size=UDim2.new(0.3,0,0.7,0)
    timeBox.Position=UDim2.new(0.6,0,0.15,0)
    timeBox.BackgroundColor3=Color3.new(0.2,0.2,0.25)
    timeBox.TextColor3=Color3.new(1,1,1)
    timeBox.Text="1.5"
    timeBox.TextScaled=true
    timeBox.Font=Enum.Font.Gotham
    timeBox.ClearTextOnFocus=false

    local tBoxCorner=Instance.new("UICorner")
    tBoxCorner.Parent=timeBox
    tBoxCorner.CornerRadius=UDim.new(0,5)

    local function getRoleColor(targetPlayer)
        local char=targetPlayer.Character
        if char then
            for _,v in ipairs(char:GetChildren()) do
                if v:IsA("Tool") and (v.Name:lower():match("knife") or v.Name:lower():match("gun")) then
                    return Color3.new(1,0,0)
                end
            end
        end
        for _,v in ipairs(targetPlayer:GetChildren()) do
            if v:IsA("StringValue") then
                local val=v.Value
                if type(val)=="string" then
                    if val:lower():match("murder") or val:lower():match("killer") then return Color3.new(1,0,0) end
                    if val:lower():match("sheriff") then return Color3.new(0,0.5,1) end
                end
            end
            if v.Name:lower():match("murder") or v.Name:lower():match("killer") then return Color3.new(1,0,0) end
            if v.Name:lower():match("sheriff") then return Color3.new(0,0.5,1) end
        end
        return Color3.new(0,1,0)
    end

    local function createESP(targetPlayer)
        if targetPlayer==player then return end
        local char=targetPlayer.Character
        if not char then return end
        local head=char:FindFirstChild("Head")
        if not head then return end

        local highlight=Instance.new("Highlight")
        highlight.Adornee=char
        highlight.FillColor=getRoleColor(targetPlayer)
        highlight.FillTransparency=0.3
        highlight.OutlineColor=Color3.new(1,1,1)
        highlight.OutlineTransparency=0.1
        highlight.Parent=char

        local nameTag=Instance.new("BillboardGui")
        nameTag.Adornee=head
        nameTag.Size=UDim2.new(0,100,0,25)
        nameTag.StudsOffset=Vector3.new(0,2.5,0)
        nameTag.AlwaysOnTop=true
        nameTag.Parent=char

        local nameLabel=Instance.new("TextLabel")
        nameLabel.Size=UDim2.new(1,0,1,0)
        nameLabel.BackgroundTransparency=1
        nameLabel.Text=targetPlayer.Name
        nameLabel.TextColor3=Color3.new(1,1,1)
        nameLabel.TextScaled=true
        nameLabel.Font=Enum.Font.GothamBold
        nameLabel.Parent=nameTag

        espObjects[targetPlayer]={highlight,nameTag}
    end

    local function removeESP(targetPlayer)
        local objects=espObjects[targetPlayer]
        if objects then
            for _,obj in ipairs(objects) do obj:Destroy() end
            espObjects[targetPlayer]=nil
        end
    end

    local function toggleESPFunction()
        espEnabled=toggleEsp()
        if espEnabled then
            for _,p in ipairs(Players:GetPlayers()) do
                if p~=player then createESP(p) end
            end
        else
            for p,_ in pairs(espObjects) do removeESP(p) end
        end
    end

    local function getClosestPlayer()
        local char=player.Character
        if not char then return end
        local root=char:FindFirstChild("HumanoidRootPart")
        if not root then return end
        local closest,minDist
        for _,p in ipairs(Players:GetPlayers()) do
            if p~=player and p.Character then
                local pr=p.Character:FindFirstChild("HumanoidRootPart")
                if pr then
                    local dist=(root.Position-pr.Position).Magnitude
                    if dist< (minDist or 1e9) and dist<150 then
                        minDist=dist
                        closest=p
                    end
                end
            end
        end
        return closest
    end

    local function resetCharacter()
        local char=player.Character
        if char then
            for _,p in ipairs(char:GetChildren()) do
                if p:IsA("BasePart") then p.CanCollide=true end
            end
        end
    end

    local function setNoCollide()
        local char=player.Character
        if char then
            for _,p in ipairs(char:GetChildren()) do
                if p:IsA("BasePart") then p.CanCollide=false end
            end
        end
    end

    local function getCoins()
        local coins={}
        for _,v in ipairs(workspace:GetDescendants()) do
            if v:IsA("BasePart") and v.Name:lower():match("coin") then
                table.insert(coins,v)
            end
        end
        return coins
    end

    local function findNearestCoin()
        local char=player.Character
        if not char then return end
        local root=char:FindFirstChild("HumanoidRootPart")
        if not root then return end
        local coins=getCoins()
        local nearest,minDist
        for _,coin in ipairs(coins) do
            if coin:IsA("BasePart") and coin.Parent and coin.Parent:IsA("Model") and not collectedCoins[coin] then
                local dist=(root.Position-coin.Position).Magnitude
                if dist< (minDist or 1e9) and dist>2 then
                    minDist=dist
                    nearest=coin
                end
            end
        end
        return nearest
    end

    local function flyToCoin(coin)
        local char=player.Character
        if not char then return end
        local root=char:FindFirstChild("HumanoidRootPart")
        if not root then return end
        setNoCollide()
        local duration=tonumber(timeBox.Text) or 1.5
        if duration<0.05 then duration=0.05 end
        currentTween=TweenService:Create(root, TweenInfo.new(duration, Enum.EasingStyle.Linear), {CFrame=coin.CFrame+Vector3.new(0,2,0)})
        currentTween:Play()
        currentTween.Completed:Wait()
        currentTween=nil
        collectedCoins[coin]=true
        task.wait(0.15)
    end

    local function farmLoop()
        while farmEnabled and isActive do
            if not player.Character then RunService.Heartbeat:Wait() break end
            local coin=findNearestCoin()
            if coin then flyToCoin(coin) else collectedCoins={} RunService.Heartbeat:Wait() end
        end
    end

    espBtn.MouseButton1Click:Connect(toggleESPFunction)

    aimBtn.MouseButton1Click:Connect(function()
        aimbotEnabled=toggleAim()
        task.spawn(function()
            while aimbotEnabled and isActive do
                local target=getClosestPlayer()
                if target and target.Character then
                    local head=target.Character:FindFirstChild("Head")
                    if head then
                        camera.CFrame=CFrame.new(camera.CFrame.Position, head.Position)
                    end
                end
                RunService.Heartbeat:Wait()
            end
        end)
    end)

    farmBtn.MouseButton1Click:Connect(function()
        farmEnabled=toggleFarm()
        if farmEnabled then
            resetCharacter()
            setNoCollide()
            collectedCoins={}
            if farmTask then task.cancel(farmTask) end
            farmTask=task.spawn(farmLoop)
        else
            if currentTween then currentTween:Cancel() currentTween=nil end
            if farmTask then task.cancel(farmTask) farmTask=nil end
            resetCharacter()
        end
    end)

    afkBtn.MouseButton1Click:Connect(function()
        antiAFKEnabled=toggleAFK()
        task.spawn(function()
            while antiAFKEnabled and isActive do
                pcall(function()
                    local vu=game:GetService("VirtualUser")
                    if vu then
                        vu:Button2Down(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
                        task.wait(0.05)
                        vu:Button2Up(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
                    end
                end)
                task.wait(10)
            end
        end)
    end)

    Players.PlayerAdded:Connect(function(p)
        p.CharacterAdded:Connect(function()
            task.wait(0.5)
            if espEnabled then createESP(p) end
        end)
    end)

    Players.PlayerRemoving:Connect(function(p)
        removeESP(p)
    end)

    for _,p in ipairs(Players:GetPlayers()) do
        if p~=player then
            p.CharacterAdded:Connect(function()
                task.wait(0.5)
                if espEnabled then createESP(p) end
            end)
            if p.Character and espEnabled then createESP(p) end
        end
    end

    closeBtn.MouseButton1Click:Connect(function()
        isActive=false
        farmEnabled=false
        antiAFKEnabled=false
        aimbotEnabled=false
        espEnabled=false
        if currentTween then currentTween:Cancel() currentTween=nil end
        if farmTask then task.cancel(farmTask) farmTask=nil end
        for p,_ in pairs(espObjects) do removeESP(p) end
        resetCharacter()
        screenGui:Destroy()
    end)

    local isMinimized=false
    minimizeBtn.MouseButton1Click:Connect(function()
        isMinimized=not isMinimized
        if isMinimized then
            mainFrame.Size=UDim2.new(0,260,0,35)
            minimizeBtn.Text="+"
            line.Visible=false
            content.Visible=false
        else
            mainFrame.Size=UDim2.new(0,260,0,340)
            minimizeBtn.Text="−"
            line.Visible=true
            content.Visible=true
        end
    end)

    local dragData={}
    titleBar.InputBegan:Connect(function(input)
        if input.UserInputType==Enum.UserInputType.Touch then
            dragData.dragging=true
            dragData.startPos=mainFrame.Position
            dragData.startMouse=input.Position
        end
    end)

    titleBar.InputEnded:Connect(function()
        dragData.dragging=false
    end)

    titleBar.InputChanged:Connect(function(input)
        if dragData.dragging and input.UserInputType==Enum.UserInputType.Touch then
            local delta=input.Position-dragData.startMouse
            mainFrame.Position=UDim2.new(dragData.startPos.X.Scale, dragData.startPos.X.Offset+delta.X, dragData.startPos.Y.Scale, dragData.startPos.Y.Offset+delta.Y)
        end
    end)

    game.Players.PlayerRemoving:Connect(resetCharacter)
]])
