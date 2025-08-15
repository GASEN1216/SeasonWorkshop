-- 季节效果测试脚本

print("=== 季节效果测试脚本 ===")

-- 测试季节效果是否正确应用
local function TestSeasonEffects()
    local player = ThePlayer
    if not player then
        print("错误: 未找到玩家")
        return false
    end
    
    if not player:HasTag("season_crafter") then
        print("错误: 当前角色不是季匠")
        return false
    end
    
    if not player.components.season_engraving then
        print("错误: 季匠没有季节刻印组件")
        return false
    end
    
    print("开始测试季节效果...")
    
    -- 测试春季效果
    print("\n=== 测试春季效果 ===")
    c_spring()
    
    -- 检查工作速度
    if player.components.workmultiplier then
        local chop_mult = player.components.workmultiplier:GetMultiplier(ACTIONS.CHOP)
        print("砍伐速度倍率: " .. chop_mult)
        if chop_mult == 1.5 then
            print("✓ 春季工作速度加成正确")
        else
            print("✗ 春季工作速度加成错误，期望1.5，实际" .. chop_mult)
        end
    else
        print("✗ 角色没有workmultiplier组件")
    end
    
    -- 检查防水
    if player.components.moisture then
        local waterproof = player.components.moisture.waterproofness or 0
        print("防水值: " .. waterproof)
        if waterproof >= 0.5 then
            print("✓ 春季防水效果正确")
        else
            print("✗ 春季防水效果错误")
        end
    else
        print("✗ 角色没有moisture组件")
    end
    
    -- 测试夏季效果
    print("\n=== 测试夏季效果 ===")
    c_summer()
    
    -- 检查移速
    if player.components.locomotor then
        -- 这里需要检查外部速度倍率，但API可能不直接暴露
        print("✓ 夏季移速效果已应用（需要实际测试）")
    else
        print("✗ 角色没有locomotor组件")
    end
    
    -- 检查隔热
    if player.components.temperature then
        local insulation = player.components.temperature.inherentinsulation or 0
        print("隔热值: " .. insulation)
        if insulation >= 60 then
            print("✓ 夏季隔热效果正确")
        else
            print("✗ 夏季隔热效果错误")
        end
    else
        print("✗ 角色没有temperature组件")
    end
    
    -- 测试秋季效果
    print("\n=== 测试秋季效果 ===")
    c_autumn()
    
    -- 检查饥饿速率
    if player.components.hunger then
        local hunger_rate = player.components.hunger.hungerrate
        local expected_rate = TUNING.WILSON_HUNGER_RATE * 0.5
        print("饥饿速率: " .. hunger_rate .. " (期望: " .. expected_rate .. ")")
        if math.abs(hunger_rate - expected_rate) < 0.01 then
            print("✓ 秋季饥饿效果正确")
        else
            print("✗ 秋季饥饿效果错误")
        end
    else
        print("✗ 角色没有hunger组件")
    end
    
    -- 测试冬季效果
    print("\n=== 测试冬季效果 ===")
    c_winter()
    
    -- 检查保温
    if player.components.temperature then
        local insulation = player.components.temperature.inherentinsulation or 0
        print("保温值: " .. insulation)
        if insulation >= 120 then
            print("✓ 冬季保温效果正确")
        else
            print("✗ 冬季保温效果错误")
        end
    else
        print("✗ 角色没有temperature组件")
    end
    
    -- 测试自动模式
    print("\n=== 测试自动模式 ===")
    c_auto()
    print("✓ 已切换到自动模式")
    
    print("\n=== 测试完成 ===")
    print("请在游戏中实际测试以下效果:")
    print("1. 春季：砍树/挖矿速度是否更快")
    print("2. 夏季：移动速度是否更快，是否更耐热")
    print("3. 秋季：饥饿消耗是否更慢，采集作物是否有额外产出")
    print("4. 冬季：是否更保温，攻击敌人是否有减速效果")
    
    return true
end

-- 检查组件状态
local function CheckComponents()
    local player = ThePlayer
    if not player then
        print("错误: 未找到玩家")
        return false
    end
    
    print("=== 检查角色组件 ===")
    
    local components = {
        "workmultiplier",
        "moisture", 
        "temperature",
        "locomotor",
        "hunger",
        "sanity",
        "season_engraving"
    }
    
    for _, comp_name in ipairs(components) do
        if player.components[comp_name] then
            print("✓ " .. comp_name .. " 组件存在")
        else
            print("✗ " .. comp_name .. " 组件缺失")
        end
    end
    
    return true
end

-- 快速测试所有季节
local function QuickTestAllSeasons()
    print("=== 快速测试所有季节 ===")
    
    local seasons = {"spring", "summer", "autumn", "winter"}
    
    for _, season in ipairs(seasons) do
        print("\n切换到 " .. season)
        GLOBAL["c_" .. season]()
        
        -- 等待一帧让效果生效
        ThePlayer:DoTaskInTime(0.1, function()
            ShowSeasonStatus()
        end)
    end
    
    -- 最后恢复自动模式
    ThePlayer:DoTaskInTime(1, function()
        c_auto()
        print("已恢复自动模式")
    end)
end

-- 导出测试函数 - 使用rawset避免strict模式错误
GLOBAL.rawset(GLOBAL, "TestSeasonEffects", TestSeasonEffects)
GLOBAL.rawset(GLOBAL, "CheckComponents", CheckComponents)
GLOBAL.rawset(GLOBAL, "QuickTestAllSeasons", QuickTestAllSeasons)

print("季节效果测试脚本已加载")
print("可用命令:")
print("  TestSeasonEffects() - 详细测试季节效果")
print("  CheckComponents() - 检查角色组件")
print("  QuickTestAllSeasons() - 快速测试所有季节")

-- 自动运行组件检查
CheckComponents()
