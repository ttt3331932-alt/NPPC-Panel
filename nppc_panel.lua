-- Nuclear Power Plant Complex 实时信息面板（仅监控，只读不控制）
-- 执行后在屏幕左上角显示，可拖动标题栏、点 ▾ 收起、点 × 关闭。

do
  local Players = game:GetService("Players")
  local Workspace = game:GetService("Workspace")
  local UIS = game:GetService("UserInputService")

  local player = Players.LocalPlayer
  local pg = player:FindFirstChildOfClass("PlayerGui")
  if not pg then return end

  local OLD = pg:FindFirstChild("NPPC_Panel")
  if OLD then OLD:Destroy() end

  -- 布局：3 列，每格 96×24，行距 27，共 5 行
  local camera = Workspace.CurrentCamera
  local viewport = camera and camera.ViewportSize or Vector2.new(704, 360)
  local PANEL_W = math.max(280, math.min(320, viewport.X - 20))
  local GRID_ROWS = 5
  local ROW_H = 24
  local ROW_STEP = 27
  local TOP_PAD = 6
  local CONTENT_H = TOP_PAD + GRID_ROWS * ROW_STEP
  local EXPANDED_H = 30 + CONTENT_H
  local COLLAPSED_H = 30

  local gui = Instance.new("ScreenGui")
  gui.Name = "NPPC_Panel"
  gui.ResetOnSpawn = false
  gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
  gui.DisplayOrder = 100
  gui.Parent = pg

  local panel = Instance.new("Frame")
  panel.Name = "Panel"
  panel.Position = UDim2.new(0, 12, 0, 10)
  panel.Size = UDim2.new(0, PANEL_W, 0, EXPANDED_H)
  panel.BackgroundColor3 = Color3.fromRGB(16, 20, 24)
  panel.BackgroundTransparency = 0.1
  panel.BorderSizePixel = 0
  panel.Active = true
  panel.Parent = gui

  local corner = Instance.new("UICorner")
  corner.CornerRadius = UDim.new(0, 10)
  corner.Parent = panel

  local stroke = Instance.new("UIStroke")
  stroke.Color = Color3.fromRGB(70, 90, 100)
  stroke.Transparency = 0.4
  stroke.Thickness = 1
  stroke.Parent = panel

  -- ===== 标题栏 =====
  local title = Instance.new("Frame")
  title.Name = "Title"
  title.Size = UDim2.new(1, 0, 0, 30)
  title.BackgroundTransparency = 1
  title.Active = true
  title.Parent = panel

  local titleLabel = Instance.new("TextLabel")
  titleLabel.Name = "TitleLabel"
  titleLabel.Size = UDim2.new(1, -70, 1, 0)
  titleLabel.Position = UDim2.new(0, 10, 0, 0)
  titleLabel.BackgroundTransparency = 1
  titleLabel.Text = "☢ 核电站监控"
  titleLabel.Font = Enum.Font.GothamBold
  titleLabel.TextSize = 13
  titleLabel.TextColor3 = Color3.fromRGB(230, 240, 245)
  titleLabel.TextXAlignment = Enum.TextXAlignment.Left
  titleLabel.Parent = title

  local collapseBtn = Instance.new("TextButton")
  collapseBtn.Name = "Collapse"
  collapseBtn.Size = UDim2.new(0, 26, 0, 26)
  collapseBtn.Position = UDim2.new(1, -60, 0, 2)
  collapseBtn.BackgroundTransparency = 1
  collapseBtn.Text = "▾"
  collapseBtn.Font = Enum.Font.GothamBold
  collapseBtn.TextSize = 15
  collapseBtn.TextColor3 = Color3.fromRGB(160, 175, 185)
  collapseBtn.AutoButtonColor = false
  collapseBtn.Parent = title

  local close = Instance.new("TextButton")
  close.Name = "Close"
  close.Size = UDim2.new(0, 26, 0, 26)
  close.Position = UDim2.new(1, -30, 0, 2)
  close.BackgroundTransparency = 1
  close.Text = "×"
  close.Font = Enum.Font.GothamBold
  close.TextSize = 17
  close.TextColor3 = Color3.fromRGB(160, 175, 185)
  close.AutoButtonColor = false
  close.Parent = title

  -- ===== 内容区 =====
  local content = Instance.new("Frame")
  content.Name = "Content"
  content.Position = UDim2.new(0, 0, 0, 30)
  content.Size = UDim2.new(1, 0, 0, CONTENT_H)
  content.BackgroundTransparency = 1
  content.Parent = panel

  local COLORS = {
    normal = Color3.fromRGB(120, 235, 150),
    warn = Color3.fromRGB(255, 205, 90),
    bad = Color3.fromRGB(255, 105, 105),
    dim = Color3.fromRGB(150, 165, 175),
    hi = Color3.fromRGB(120, 200, 255),
    text = Color3.fromRGB(230, 240, 245),
  }

  local cells = {}

  local function addCell(key, label, col, rowIdx)
    local cell = Instance.new("Frame")
    cell.Name = key
    cell.BackgroundTransparency = 1
    local cellW = (PANEL_W - 34) / 3
    cell.Size = UDim2.new(0, cellW, 0, ROW_H)
    cell.Position = UDim2.new(0, 10 + col * (cellW + 7), 0, TOP_PAD + rowIdx * ROW_STEP)
    cell.Parent = content

    local l = Instance.new("TextLabel")
    l.Name = "Label"
    l.Size = UDim2.new(1, 0, 0, 10)
    l.BackgroundTransparency = 1
    l.Text = label
    l.Font = Enum.Font.GothamMedium
    l.TextSize = 9
    l.TextColor3 = COLORS.dim
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = cell

    local v = Instance.new("TextLabel")
    v.Name = "Value"
    v.Size = UDim2.new(1, 0, 0, 13)
    v.Position = UDim2.new(0, 0, 0, 10)
    v.BackgroundTransparency = 1
    v.Text = "—"
    v.Font = Enum.Font.GothamBold
    v.TextSize = 11
    v.TextColor3 = COLORS.text
    v.TextXAlignment = Enum.TextXAlignment.Left
    v.Parent = cell

    cells[key] = v
  end

  local GRID = {
    {"temp", "堆芯温度", 0, 0},
    {"power", "发电功率", 1, 0},
    {"press", "系统压力", 2, 0},
    {"core", "堆芯稳定", 0, 1},
    {"grid", "电网稳定", 1, 1},
    {"heat", "超温告警", 2, 1},
    {"boiler_wl", "锅炉水位", 0, 2},
    {"boiler_sp", "蒸汽压力", 1, 2},
    {"boiler_ot", "出口温度", 2, 2},
    {"boiler_po", "锅炉出力", 0, 3},
    {"rods", "控制棒 U1/U2", 1, 3},
    {"pumps", "冷却泵 1-4", 2, 3},
    {"lock", "设施封锁", 0, 4},
    {"me", "我的状态", 1, 4},
    {"relief", "压力释放", 2, 4},
  }
  for _, r in ipairs(GRID) do addCell(r[1], r[2], r[3], r[4]) end

  -- ===== 读取 =====
  local function valueObject(inst, name)
    local obj = inst and inst:FindFirstChild(name)
    if obj and obj:IsA("ValueBase") then return obj end
    return nil
  end

  local function gv(inst, name)
    local obj = valueObject(inst, name)
    if obj then return obj.Value end
    return nil
  end

  local function numberValue(v)
    if typeof(v) == "number" and v == v and v > -math.huge and v < math.huge then
      return v
    end
    return nil
  end

  local function num(v, fmt)
    v = numberValue(v)
    if v == nil then return "—" end
    return string.format(fmt or "%.1f", v)
  end

  local function setValue(key, value, color)
    cells[key].Text = value
    if color then cells[key].TextColor3 = color end
  end

  local TEAM_SHORT = {Engineers = "工程师", Security = "保安", Arsonists = "纵火犯"}

  local function refresh()
    local T = Workspace:FindFirstChild("Temperature")
    local temp = T and T:IsA("ValueBase") and numberValue(T.Value) or nil
    if temp == nil then
      setValue("temp", "等待数据", COLORS.dim)
    else
      setValue("temp", num(temp, "%.1f"), (temp >= 1000 and COLORS.bad) or (temp >= 700 and COLORS.warn) or COLORS.normal)
    end

    local config = T and T:FindFirstChild("Configuration")
    local power = numberValue(gv(T, "PowerOutput"))
    local maxPow = numberValue(gv(config, "MAX_POWOUT")) or 1200
    local minPow = numberValue(gv(config, "MIN_POWOUTPUT")) or 300
    if power == nil then
      setValue("power", "—", COLORS.text)
    else
      setValue("power", string.format("%d/%d", math.floor(power + 0.5), math.floor(maxPow + 0.5)), (power < minPow and COLORS.warn) or COLORS.normal)
    end

    setValue("press", num(gv(T, "Pressure"), "%.1f"), COLORS.hi)

    local core = numberValue(gv(T, "CoreStability"))
    setValue("core", num(core, "%.1f"), (core and core < 20 and COLORS.bad) or (core and core < 40 and COLORS.warn) or (core and COLORS.normal) or COLORS.text)

    local grid = numberValue(gv(T, "GridStability"))
    setValue("grid", num(grid, "%.1f"), (grid and grid < 20 and COLORS.bad) or (grid and grid < 40 and COLORS.warn) or (grid and COLORS.normal) or COLORS.text)

    local h1, h2 = gv(Workspace, "CORE_UNIT1_OVERHEAT"), gv(Workspace, "CORE_UNIT2_OVERHEAT")
    if h1 == nil and h2 == nil then
      cells.heat.Text = "—"
      cells.heat.TextColor3 = COLORS.text
    elseif h1 == true or h2 == true then
      local t = {}
      if h1 == true then t[#t + 1] = "U1!" end
      if h2 == true then t[#t + 1] = "U2!" end
      cells.heat.Text = "超温 " .. table.concat(t)
      cells.heat.TextColor3 = COLORS.bad
    else
      cells.heat.Text = "正常"
      cells.heat.TextColor3 = COLORS.normal
    end

    local wlSum, spSum, otSum, poSum = 0, 0, 0, 0
    local wlN, spN, otN, poN = 0, 0, 0, 0
    for _, cn in ipairs({"T_CONSOLEA", "T_CONSOLEB", "T_CONSOLEC", "T_CONSOLED"}) do
      local con = Workspace:FindFirstChild(cn)
      if con then
        local function gauge(modelName)
          local model = con:FindFirstChild(modelName)
          local gaugeObj = model and model:FindFirstChild("GAUGE", true)
          if gaugeObj and gaugeObj:IsA("ValueBase") then
            return numberValue(gaugeObj.Value)
          end
          return nil
        end
        local wl, sp, ot, po = gauge("WL"), gauge("SP"), gauge("OT"), gauge("PO")
        if wl ~= nil then wlSum, wlN = wlSum + wl, wlN + 1 end
        if sp ~= nil then spSum, spN = spSum + sp, spN + 1 end
        if ot ~= nil then otSum, otN = otSum + ot, otN + 1 end
        if po ~= nil then poSum, poN = poSum + po, poN + 1 end
      end
    end

    local function showAverage(key, sum, count, fmt, colorFn)
      if count > 0 then
        local v = sum / count
        setValue(key, string.format(fmt, v), colorFn(v))
      else
        setValue(key, "—", COLORS.text)
      end
    end
    showAverage("boiler_wl", wlSum, wlN, "%.0f%%", function(v)
      return (v < 20 and COLORS.bad) or (v < 40 and COLORS.warn) or COLORS.normal
    end)
    showAverage("boiler_sp", spSum, spN, "%.0f PSI", function(v)
      return (v > 950 and COLORS.warn) or COLORS.hi
    end)
    showAverage("boiler_ot", otSum, otN, "%.0f°C", function(v)
      return (v > 500 and COLORS.warn) or COLORS.normal
    end)
    if poN > 0 then
      setValue("boiler_po", string.format("%.0f MW/h", poSum), (poSum <= 0 and COLORS.warn) or COLORS.normal)
    else
      setValue("boiler_po", "—", COLORS.text)
    end

    local i1, i2 = gv(Workspace, "ROD_INS1"), gv(Workspace, "ROD_INS2")
    local o1, o2 = gv(Workspace, "ROD_OFFLINE_1"), gv(Workspace, "ROD_OFFLINE_2")
    local inop = gv(Workspace, "ROD_INOPERABLE")
    local a = o1 == true and "离线" or num(numberValue(i1), "%.2f")
    local b = o2 == true and "离线" or num(numberValue(i2), "%.2f")
    cells.rods.Text = a .. " / " .. b
    cells.rods.TextColor3 = inop == true and COLORS.bad or COLORS.hi

    local cf = T and T:FindFirstChild("CoolantFlowEnabled")
    local on = 0
    local bits = {}
    for _, n in ipairs({"COOLANT_PUMPONE", "COOLANT_PUMPTWO", "COOLANT_PUMPTHREE", "COOLANT_PUMPFOUR"}) do
      local v = gv(cf, n) or 0
      if v ~= 0 then on = on + 1 end
      bits[#bits + 1] = v ~= 0 and "1" or "0"
    end
    local auto = gv(cf, "CONTROL_FLOW")
    cells.pumps.Text = table.concat(bits) .. (auto and " 自动" or " 手动")
    cells.pumps.TextColor3 = on > 0 and COLORS.normal or COLORS.bad

    local lockdown = gv(Workspace, "LOCKDOWN")
    cells.lock.Text = lockdown and "封锁中" or "正常"
    cells.lock.TextColor3 = lockdown and COLORS.bad or COLORS.normal

    local char = player.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local hp = hum and math.floor(hum.Health + 0.5) or 0
    local maxHp = hum and math.floor(hum.MaxHealth + 0.5) or 100
    local team = player.Team and player.Team.Name or ""
    cells.me.Text = string.format("%s %d/%d", TEAM_SHORT[team] or team, hp, maxHp)
    cells.me.TextColor3 = (hp <= maxHp * 0.3 and COLORS.bad) or COLORS.hi

    -- 压力释放阀状态（只读）
    local rel = Workspace:FindFirstChild("PRESSURIZER_SAFETY_RELEASE_VALVE")
    local drain = valueObject(rel, "DRAIN")
    if drain then
      local on = drain.Value
      cells.relief.Text = on and "开启" or "关闭"
      cells.relief.TextColor3 = on and COLORS.warn or COLORS.normal
    else
      cells.relief.Text = "—"
      cells.relief.TextColor3 = COLORS.text
    end
  end

  -- ===== 拖动 / 收起 / 关闭 =====
  local function clampPos(p)
    local cam = Workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(704, 360)
    local sz = panel.AbsoluteSize
    local x = math.clamp(p.X.Offset, 0, math.max(0, vp.X - sz.X))
    local y = math.clamp(p.Y.Offset, 0, math.max(0, vp.Y - sz.Y))
    return UDim2.new(0, x, 0, y)
  end

  local function hit(btn, pos)
    local a = btn.AbsolutePosition
    local s = btn.AbsoluteSize
    return pos.X >= a.X and pos.X <= a.X + s.X and pos.Y >= a.Y and pos.Y <= a.Y + s.Y
  end

  local connections = {}
  local function connect(signal, callback)
    local connection = signal:Connect(callback)
    connections[#connections + 1] = connection
    return connection
  end

  local dragging = false
  local activeTouch = nil
  local dragStart = nil
  local startPos = nil
  local mouseDragging = false

  local function beginDrag(input)
    if hit(collapseBtn, input.Position) or hit(close, input.Position) then return end
    dragging = true
    activeTouch = input.UserInputType == Enum.UserInputType.Touch and input or nil
    mouseDragging = input.UserInputType == Enum.UserInputType.MouseButton1
    dragStart = input.Position
    startPos = panel.Position
  end

  local function movePanel(position)
    if not dragging or not dragStart or not startPos then return end
    local delta = position - dragStart
    panel.Position = clampPos(UDim2.new(
      startPos.X.Scale, startPos.X.Offset + delta.X,
      startPos.Y.Scale, startPos.Y.Offset + delta.Y
    ))
  end

  connect(title.InputBegan, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
      beginDrag(input)
    end
  end)

  connect(title.InputChanged, function(input)
    if dragging and input.UserInputType == Enum.UserInputType.Touch then
      activeTouch = input
    end
  end)

  connect(UIS.InputChanged, function(input)
    if not dragging then return end
    if activeTouch and input == activeTouch then
      movePanel(input.Position)
    elseif mouseDragging and input.UserInputType == Enum.UserInputType.MouseMovement then
      movePanel(input.Position)
    end
  end)

  connect(UIS.InputEnded, function(input)
    if (activeTouch and input.UserInputType == Enum.UserInputType.Touch) or (mouseDragging and input.UserInputType == Enum.UserInputType.MouseButton1) then
      dragging, activeTouch, mouseDragging = false, nil, false
      dragStart, startPos = nil, nil
    end
  end)

  local expanded = true
  local function setExpanded(v)
    expanded = v
    content.Visible = v
    collapseBtn.Text = v and "▾" or "▸"
    panel.Size = UDim2.new(0, PANEL_W, 0, v and EXPANDED_H or COLLAPSED_H)
    panel.Position = clampPos(panel.Position)
  end

  connect(collapseBtn.Activated, function()
    setExpanded(not expanded)
  end)

  local env = nil
  if type(getgenv) == "function" then
    local ok, result = pcall(getgenv)
    if ok and type(result) == "table" then
      env = result
      env.NPPC_PANEL_TOGGLE = function()
        if gui.Parent then setExpanded(not expanded) end
      end
    end
  end

  connect(close.Activated, function()
    gui:Destroy()
  end)

  connect(gui.Destroying, function()
    for _, connection in ipairs(connections) do
      if connection.Connected then connection:Disconnect() end
    end
    if env and env.NPPC_PANEL_TOGGLE then
      env.NPPC_PANEL_TOGGLE = nil
    end
  end)

  local initialOK, initialErr = pcall(refresh)
  if not initialOK then warn("[NPPC_PANEL] " .. tostring(initialErr)) end
  panel.Position = clampPos(panel.Position)
  task.spawn(function()
    while gui.Parent do
      local ok, err = pcall(refresh)
      if not ok then warn("[NPPC_PANEL] " .. tostring(err)) end
      task.wait(0.25)
    end
  end)

  print("[NPPC_PANEL] 监控面板已创建（纯监控，无控制）")
end
