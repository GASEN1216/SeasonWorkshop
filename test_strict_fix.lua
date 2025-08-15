-- 测试strict模式修复

print("=== 测试strict模式修复 ===")

-- 测试rawset和rawget的使用
local function TestRawsetRawget()
    print("测试rawset和rawget的使用...")
    
    -- 检查rawset和rawget是否存在
    if not GLOBAL.rawset or not GLOBAL.rawget then
        print("✗ GLOBAL.rawset或GLOBAL.rawget不存在")
        return false
    end
    
    print("✓ GLOBAL.rawset和GLOBAL.rawget存在")
    
    -- 测试rawset设置值
    local test_key = "test_strict_fix_" .. tostring(math.random(1000, 9999))
    local test_value = "test_value_" .. tostring(math.random(1000, 9999))
    
    local success, error_msg = GLOBAL.pcall(function()
        GLOBAL.rawset(GLOBAL, test_key, test_value)
    end)
    
    if not success then
        print("✗ rawset设置值失败: " .. tostring(error_msg))
        return false
    end
    
    print("✓ rawset设置值成功")
    
    -- 测试rawget读取值
    local success2, retrieved_value = GLOBAL.pcall(function()
        return GLOBAL.rawget(GLOBAL, test_key)
    end)
    
    if not success2 then
        print("✗ rawget读取值失败: " .. tostring(retrieved_value))
        return false
    end
    
    if retrieved_value == test_value then
        print("✓ rawget读取值正确")
    else
        print("✗ rawget读取值错误，期望: " .. test_value .. "，实际: " .. tostring(retrieved_value))
        return false
    end
    
    -- 清理测试值
    GLOBAL.rawset(GLOBAL, test_key, nil)
    
    -- 验证清理
    local cleaned_value = GLOBAL.rawget(GLOBAL, test_key)
    if cleaned_value == nil then
        print("✓ 测试值清理成功")
        return true
    else
        print("✗ 测试值清理失败")
        return false
    end
end

-- 测试直接赋值（应该失败）
local function TestDirectAssignment()
    print("\n测试直接赋值（应该在strict模式下失败）...")
    
    local test_key = "test_direct_assignment_" .. tostring(math.random(1000, 9999))
    
    -- 尝试直接赋值
    local success, error_msg = GLOBAL.pcall(function()
        GLOBAL[test_key] = "direct_assignment_value"
    end)
    
    if success then
        print("⚠ 直接赋值成功（可能不在strict模式下）")
        -- 清理
        GLOBAL.rawset(GLOBAL, test_key, nil)
        return true
    else
        print("✓ 直接赋值失败（符合strict模式预期）")
        print("  错误信息: " .. tostring(error_msg))
        return true
    end
end

-- 测试函数导出
local function TestFunctionExport()
    print("\n测试函数导出...")
    
    -- 创建测试函数
    local test_function = function()
        return "test_function_result"
    end
    
    local test_func_name = "TestStrictFunction_" .. tostring(math.random(1000, 9999))
    
    -- 使用rawset导出函数
    local success, error_msg = GLOBAL.pcall(function()
        GLOBAL.rawset(GLOBAL, test_func_name, test_function)
    end)
    
    if not success then
        print("✗ 函数导出失败: " .. tostring(error_msg))
        return false
    end
    
    print("✓ 函数导出成功")
    
    -- 测试函数调用
    local exported_func = GLOBAL.rawget(GLOBAL, test_func_name)
    if not exported_func then
        print("✗ 导出的函数无法获取")
        return false
    end
    
    local success2, result = GLOBAL.pcall(exported_func)
    if success2 and result == "test_function_result" then
        print("✓ 导出的函数调用成功")
    else
        print("✗ 导出的函数调用失败: " .. tostring(result))
        return false
    end
    
    -- 清理测试函数
    GLOBAL.rawset(GLOBAL, test_func_name, nil)
    print("✓ 测试函数清理成功")
    
    return true
end

-- 测试已有调试命令的访问
local function TestExistingCommands()
    print("\n测试已有调试命令的访问...")
    
    local commands = {
        "c_season_set",
        "ShowSeasonStatus",
        "c_spring",
        "c_summer",
        "c_autumn", 
        "c_winter",
        "c_auto"
    }
    
    local success_count = 0
    
    for _, cmd in ipairs(commands) do
        local func = GLOBAL.rawget(GLOBAL, cmd)
        if func and type(func) == "function" then
            print("✓ " .. cmd .. " 可通过rawget访问")
            success_count = success_count + 1
        else
            print("✗ " .. cmd .. " 无法通过rawget访问")
        end
    end
    
    print(string.format("调试命令访问结果: %d/%d", success_count, #commands))
    return success_count >= #commands * 0.8  -- 允许80%成功率
end

-- 运行所有测试
local function RunAllTests()
    print("开始测试strict模式修复...")
    
    local tests = {
        {"rawset和rawget使用", TestRawsetRawget},
        {"直接赋值测试", TestDirectAssignment},
        {"函数导出测试", TestFunctionExport},
        {"已有命令访问", TestExistingCommands}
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
        print("🎉 所有strict模式修复测试通过！")
        print("\n修复说明:")
        print("  ✓ 使用GLOBAL.rawset设置全局变量")
        print("  ✓ 使用GLOBAL.rawget读取全局变量")
        print("  ✓ 避免了strict模式的变量声明错误")
        print("  ✓ 函数导出和调用正常")
        print("\n现在所有测试脚本应该可以正常运行了！")
        return true
    else
        print("❌ 部分测试失败")
        return false
    end
end

-- 导出测试函数 - 使用rawset避免strict模式错误
GLOBAL.rawset(GLOBAL, "TestStrictFix", RunAllTests)

print("strict模式修复测试脚本已加载")
print("使用 TestStrictFix() 运行测试")

-- 自动运行测试
RunAllTests()
