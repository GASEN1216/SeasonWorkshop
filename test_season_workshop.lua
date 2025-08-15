-- 四季工坊测试脚本
-- 用于验证季匠功能是否正常工作

local function TestSeasonWorkshop()
    print("=== 四季工坊功能测试 ===")
    
    local player = ThePlayer
    if not player then
        print("错误: 未找到玩家")
        return false
    end
    
    -- 测试1: 检查季匠标签
    print("测试1: 检查季匠标签")
    if player:HasTag("season_crafter") then
        print("✓ 季匠标签存在")
    else
        print("✗ 季匠标签缺失")
        return false
    end
    
    -- 测试2: 检查季节刻印组件
    print("测试2: 检查季节刻印组件")
    if player.components.season_engraving then
        print("✓ 季节刻印组件存在")
    else
        print("✗ 季节刻印组件缺失")
        return false
    end
    
    -- 测试3: 检查初始状态
    print("测试3: 检查初始状态")
    local engraving = player.components.season_engraving
    print("  当前模式: " .. engraving.mode)
    print("  当前季节: " .. engraving.current_season)
    print("  世界季节: " .. engraving:GetWorldSeason())
    
    -- 测试4: 测试季节切换
    print("测试4: 测试季节切换")
    local test_seasons = {"spring", "summer", "autumn", "winter"}
    
    for _, season in ipairs(test_seasons) do
        local success = engraving:SetManualSeason(season)
        if success then
            print("✓ 成功切换到 " .. season)
            print("  状态: " .. engraving:GetStatusString())
        else
            print("✗ 切换到 " .. season .. " 失败")
        end
    end
    
    -- 测试5: 测试自动模式
    print("测试5: 测试自动模式")
    local success = engraving:SetMode("auto")
    if success then
        print("✓ 成功切换到自动模式")
        print("  状态: " .. engraving:GetStatusString())
    else
        print("✗ 切换到自动模式失败")
    end
    
    -- 测试6: 测试调试命令
    print("测试6: 测试调试命令")
    if c_season_set then
        print("✓ c_season_set 命令可用")
    else
        print("✗ c_season_set 命令不可用")
    end
    
    if ShowSeasonStatus then
        print("✓ ShowSeasonStatus 命令可用")
    else
        print("✗ ShowSeasonStatus 命令不可用")
    end
    
    -- 测试7: 测试属性值
    print("测试7: 测试属性值")
    if player.components.health then
        local max_health = player.components.health.maxhealth
        print("  最大生命值: " .. max_health .. " (期望: 150)")
        if max_health == 150 then
            print("✓ 生命值正确")
        else
            print("✗ 生命值不正确")
        end
    end
    
    if player.components.sanity then
        local max_sanity = player.components.sanity.max
        print("  最大理智值: " .. max_sanity .. " (期望: 200)")
        if max_sanity == 200 then
            print("✓ 理智值正确")
        else
            print("✗ 理智值不正确")
        end
    end
    
    if player.components.hunger then
        local max_hunger = player.components.hunger.max
        print("  最大饥饿值: " .. max_hunger .. " (期望: 150)")
        if max_hunger == 150 then
            print("✓ 饥饿值正确")
        else
            print("✗ 饥饿值不正确")
        end
    end
    
    print("=== 测试完成 ===")
    return true
end

-- 延迟执行测试，确保所有组件都已加载
local function DelayedTest()
    if ThePlayer and ThePlayer.components then
        TestSeasonWorkshop()
    else
        -- 如果玩家还没准备好，再等一会
        ThePlayer:DoTaskInTime(1, DelayedTest)
    end
end

-- 在玩家生成后执行测试
if ThePlayer then
    DelayedTest()
else
    -- 监听玩家生成事件
    local function OnPlayerSpawned(player)
        if player == ThePlayer then
            DelayedTest()
        end
    end
    
    TheWorld:ListenForEvent("ms_playerspawned", OnPlayerSpawned)
end

-- 导出测试函数供手动调用
GLOBAL.TestSeasonWorkshop = TestSeasonWorkshop

print("四季工坊测试脚本已加载")
print("可以手动调用 TestSeasonWorkshop() 来运行测试")
