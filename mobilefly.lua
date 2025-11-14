local plr = game.Players.LocalPlayer
local gui = Instance.new("ScreenGui", plr.PlayerGui)
gui.Name = "MobileFlyGUI"
gui.ResetOnSpawn = false

local frame = Instance.new("Frame", gui)
frame.Size = UDim2.new(0, 200, 0, 150)
frame.Position = UDim2.new(0.05, 0, 0.4, 0)
frame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
frame.Active = true
frame.Draggable = true

local flyBtn = Instance.new("TextButton", frame)
flyBtn.Size = UDim2.new(1, -20, 0, 40)
flyBtn.Position = UDim2.new(0, 10, 0, 10)
flyBtn.BackgroundColor3 = Color3.fromRGB(0, 200, 0)
flyBtn.Text = "FLY"
flyBtn.Font = Enum.Font.GothamBold
flyBtn.TextSize = 28
flyBtn.TextColor3 = Color3.new(1, 1, 1)

local sliderBack = Instance.new("Frame", frame)
sliderBack.Size = UDim2.new(1, -20, 0, 20)
sliderBack.Position = UDim2.new(0, 10, 0, 70)
sliderBack.BackgroundColor3 = Color3.fromRGB(70, 70, 70)

local sliderFill = Instance.new("Frame", sliderBack)
sliderFill.Size = UDim2.new(0.5, 0, 1, 0)
sliderFill.BackgroundColor3 = Color3.fromRGB(0, 180, 255)

local sliderBtn = Instance.new("TextButton", sliderBack)
sliderBtn.Size = UDim2.new(0, 20, 1, 0)
sliderBtn.Position = UDim2.new(0.5, -10, 0, 0)
sliderBtn.BackgroundColor3 = Color3.new(1, 1, 1)
sliderBtn.Text = ""

local speed = 80
local dragging = false
local uis = game:GetService("UserInputService")

sliderBtn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
    end
end)

sliderBtn.InputEnded:Connect(function(input)
    dragging = false
end)

sliderBack.InputChanged:Connect(function(input)
    if dragging then
        local rel = math.clamp((input.Position.X - sliderBack.AbsolutePosition.X) / sliderBack.AbsoluteSize.X, 0, 1)
        sliderBtn.Position = UDim2.new(rel, -10, 0, 0)
        sliderFill.Size = UDim2.new(rel, 0, 1, 0)
        speed = 40 + (rel * 200)
    end
end)

local flying = false
local bodyGyro, bodyVel

local function toggleFly()
    flying = not flying
    local char = plr.Character or plr.CharacterAdded:Wait()
    local root = char:WaitForChild("HumanoidRootPart")
    local cam = workspace.CurrentCamera
    local run = game:GetService("RunService")

    if flying then
        flyBtn.Text = "UNFLY"
        flyBtn.BackgroundColor3 = Color3.fromRGB(200, 0, 0)

        bodyGyro = Instance.new("BodyGyro", root)
        bodyGyro.MaxTorque = Vector3.new(1e6, 1e6, 1e6)

        bodyVel = Instance.new("BodyVelocity", root)
        bodyVel.MaxForce = Vector3.new(1e6, 1e6, 1e6)

        run:BindToRenderStep("FlyLoop", Enum.RenderPriority.Character.Value, function()
            local move = Vector3.new(0, 0, 0)
            local dir = char:WaitForChild("Humanoid").MoveDirection

            if dir.Magnitude > 0 then
                move = cam.CFrame:VectorToWorldSpace(dir)
            end

            bodyGyro.CFrame = cam.CFrame
            bodyVel.Velocity = move * speed
        end)

    else
        flyBtn.Text = "FLY"
        flyBtn.BackgroundColor3 = Color3.fromRGB(0, 200, 0)

        game:GetService("RunService"):UnbindFromRenderStep("FlyLoop")
        if bodyGyro then bodyGyro:Destroy() end
        if bodyVel then bodyVel:Destroy() end
    end
end

flyBtn.MouseButton1Click:Connect(toggleFly)
