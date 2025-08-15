-- 测试右键检查功能修复

print("=== 测试右键检查功能修复 ===")

-- 测试inspectable组件
local function TestInspectableComponent()
    local player = ThePlayer
    if not player then
        print("错误: 未找到玩家")
        return false
    end
    
    print("检查inspectable组件...")
    
    -- 检查是否有inspectable组件
    if not player.components.inspectable then
        print("✗ 玩家没有inspectable组件")
        return false
    end
    
    print("✓ 玩家有inspectable组件")
    
    -- 检查GetDescription函数
    if not player.components.inspectable.GetDescription then
        print("✗ inspectable组件没有GetDescription函数")
        return false
    end
    
    print("✓ inspectable组件有GetDescription函数")
    
    -- 测试GetDescription调用
    local success, result = GLOBAL.pcall(function()
        return player.components.inspectable:GetDescription(player)
    end)
    
    if not success then
        print("✗ GetDescription调用失败: " .. tostring(result))
        return false
    end
    
    print("✓ GetDescription调用成功")
    print("返回内容: " .. tostring(result))
    
    return true
end

-- 测试季节刻印组件状态
local function TestSeasonEngravingStatus()
    local player = ThePlayer
    if not player then
        print("错误: 未找到玩家")
        return false
    end
    
    print("\n检查季节刻印组件...")
    
    if not player.components.season_engraving then
        print("✗ 玩家没有season_engraving组件")
        return false
    end
    
    print("✓ 玩家有season_engraving组件")
    
    -- 测试GetStatusString函数
    if not player.components.season_engraving.GetStatusString then
        print("✗ season_engraving组件没有GetStatusString函数")
        return false
    end
    
    print("✓ season_engraving组件有GetStatusString函数")
    
    -- 测试GetStatusString调用
    local success, result = GLOBAL.pcall(function()
        return player.components.season_engraving:GetStatusString()
    end)
    
    if not success then
        print("✗ GetStatusString调用失败: " .. tostring(result))
        return false
    end
    
    print("✓ GetStatusString调用成功")
    print("状态信息:\n" .. tostring(result))
    
    return true
end

-- 测试详细属性函数
local function TestDetailedAttributes()
    local player = ThePlayer
    if not player then
        print("错误: 未找到玩家")
        return false
    end
    
    print("\n检查详细属性函数...")
    
    if not player.components.season_engraving.GetDetailedAttributes then
        print("✗ season_engraving组件没有GetDetailedAttributes函数")
        return false
    end
    
    print("✓ season_engraving组件有GetDetailedAttributes函数")
    
    -- 测试GetDetailedAttributes调用
    local success, result = GLOBAL.pcall(function()
        return player.components.season_engraving:GetDetailedAttributes()
    end)
    
    if not success then
        print("✗ GetDetailedAttributes调用失败: " .. tostring(result))
        return false
    end
    
    print("✓ GetDetailedAttributes调用成功")
    if result and result ~= "" then
        print("详细属性:\n" .. tostring(result))
    else
        print("详细属性为空")
    end
    
    return true
end

-- 测试右键检查模拟
local function TestRightClickInspect()
    local player = ThePlayer
    if not player then
        print("错误: 未找到玩家")
        return false
    end
    
    print("\n模拟右键检查...")
    
    -- 模拟右键检查调用
    if player.components.inspectable and player.components.inspectable.GetDescription then
        local success, desc = GLOBAL.pcall(function()
            return player.components.inspectable:GetDescription(player)
        end)
        
        if success and desc then
            print("✓ 右键检查模拟成功")
            print("检查结果:")
            print("=" .. string.rep("=", 50))
            print(desc)
            print("=" .. string.rep("=", 50))
            return true
        else
            print("✗ 右键检查模拟失败: " .. tostring(desc))
            return false
        end
    else
        print("✗ 无法进行右键检查模拟")
        return false
    end
end

-- 运行所有测试
local function RunAllTests()
    print("开始测试右键检查功能...")
    
    local tests = {
        {"Inspectable组件测试", TestInspectableComponent},
        {"季节刻印状态测试", TestSeasonEngravingStatus},
        {"详细属性测试", TestDetailedAttributes},
        {"右键检查模拟", TestRightClickInspect}
    }
    
    local passed = 0
    local total = #tests
    
    for i, test_data in ipairs(tests) do
        local test_name = test_data[1]
        local test_func = test_data[2]
        
        print(string.format("\n[%d/%d] %s", i, total, test_name))
        local success, result = GLOBAL.pcall(test_func)
        
        if success and result then
            passed = passed + 1
            print("✓ " .. test_name .. " 通过")
        else
            print("✗ " .. test_name .. " 失败: " .. tostring(result))
        end
    end
    
    print(string.format("\n=== 测试结果: %d/%d 通过 ===", passed, total))
    
    if passed == total then
        print("🎉 所有右键检查功能测试通过！")
        print("\n使用说明:")
        print("1. 右键点击自己应该能看到季节刻印状态")
        print("2. 使用 c_show_attributes() 查看详细属性")
        print("3. 使用 ShowSeasonStatus() 查看季节状态")
        print("\n如果右键检查仍然不工作，可能需要:")
        print("- 重新进入游戏")
        print("- 检查是否为季匠角色")
        print("- 确认mod正确加载")
        return true
    else
        print("❌ 部分测试失败，需要进一步修复")
        return false
    end
end

-- 导出测试函数 - 使用rawset避免strict模式错误
GLOBAL.rawset(GLOBAL, "TestInspectFix", RunAllTests)
GLOBAL.rawset(GLOBAL, "TestInspectable", TestInspectableComponent)
GLOBAL.rawset(GLOBAL, "TestSeasonStatus", TestSeasonEngravingStatus)

print("右键检查测试脚本已加载")
print("可用命令:")
print("  TestInspectFix() - 运行所有测试")
print("  TestInspectable() - 测试inspectable组件")
print("  TestSeasonStatus() - 测试季节状态")

-- 自动运行测试（延迟执行，确保角色已加载）
if ThePlayer then
    ThePlayer:DoTaskInTime(1, function()
        RunAllTests()
    end)
else
    print("等待玩家加载后自动运行测试...")
end
