-- 测试GLOBAL变量修复

print("=== 测试GLOBAL变量修复 ===")

-- 测试GLOBAL变量访问
local function TestGlobalAccess()
    print("测试GLOBAL变量访问...")
    
    -- 测试GLOBAL是否存在
    if not GLOBAL then
        print("✗ GLOBAL变量不存在")
        return false
    end
    
    print("✓ GLOBAL变量存在")
    
    -- 测试GLOBAL的基本功能
    local test_key = "test_global_access_" .. tostring(math.random(1000, 9999))
    local test_value = "test_value_" .. tostring(math.random(1000, 9999))
    
    -- 设置测试值 - 使用rawset避免strict模式错误
    GLOBAL.rawset(GLOBAL, test_key, test_value)

    -- 读取测试值 - 使用rawget
    local retrieved_value = GLOBAL.rawget(GLOBAL, test_key)
    
    if retrieved_value == test_value then
        print("✓ GLOBAL变量读写正常")
        -- 清理测试值
        GLOBAL.rawset(GLOBAL, test_key, nil)
        return true
    else
        print("✗ GLOBAL变量读写异常")
        return false
    end
end

-- 测试_G变量（应该不存在）
local function TestUnderscoreG()
    print("\n测试_G变量（应该不存在）...")
    
    -- 在mod环境中，_G应该不可用
    local has_underscore_g = false
    local success, result = GLOBAL.pcall(function()
        return type(_G)
    end)
    
    if success and result ~= "nil" then
        has_underscore_g = true
        print("⚠ _G变量存在，类型: " .. result)
        print("  注意：在mod环境中应该使用GLOBAL而不是_G")
    else
        print("✓ _G变量不存在（符合预期）")
    end
    
    return not has_underscore_g
end

-- 测试调试命令是否正确导出
local function TestDebugCommands()
    print("\n测试调试命令导出...")
    
    local commands = {
        "c_season_set",
        "ShowSeasonStatus", 
        "c_spring",
        "c_summer",
        "c_autumn",
        "c_winter",
        "c_auto",
        "c_test_season_effects",
        "c_show_attributes"
    }
    
    local success_count = 0
    
    for _, cmd in ipairs(commands) do
        if GLOBAL[cmd] and type(GLOBAL[cmd]) == "function" then
            print("✓ " .. cmd .. " 已正确导出")
            success_count = success_count + 1
        else
            print("✗ " .. cmd .. " 导出失败或不是函数")
        end
    end
    
    print(string.format("调试命令导出结果: %d/%d", success_count, #commands))
    return success_count == #commands
end

-- 测试测试函数是否正确导出
local function TestTestFunctions()
    print("\n测试测试函数导出...")
    
    local test_functions = {
        "TestSeasonEffects",
        "CheckComponents",
        "QuickTestAllSeasons",
        "TestInspectFix",
        "TestInspectable",
        "TestSeasonStatus"
    }
    
    local success_count = 0
    
    for _, func in ipairs(test_functions) do
        if GLOBAL[func] and type(GLOBAL[func]) == "function" then
            print("✓ " .. func .. " 已正确导出")
            success_count = success_count + 1
        else
            print("✗ " .. func .. " 导出失败或不是函数")
        end
    end
    
    print(string.format("测试函数导出结果: %d/%d", success_count, #test_functions))
    return success_count == #test_functions
end

-- 测试函数调用
local function TestFunctionCalls()
    print("\n测试函数调用...")
    
    -- 测试ShowSeasonStatus调用
    if GLOBAL.ShowSeasonStatus then
        local success, result = GLOBAL.pcall(GLOBAL.ShowSeasonStatus)
        if success then
            print("✓ ShowSeasonStatus 调用成功")
        else
            print("✗ ShowSeasonStatus 调用失败: " .. tostring(result))
            return false
        end
    else
        print("✗ ShowSeasonStatus 函数不存在")
        return false
    end
    
    -- 测试CheckComponents调用
    if GLOBAL.CheckComponents then
        local success, result = GLOBAL.pcall(GLOBAL.CheckComponents)
        if success then
            print("✓ CheckComponents 调用成功")
        else
            print("✗ CheckComponents 调用失败: " .. tostring(result))
            return false
        end
    else
        print("✗ CheckComponents 函数不存在")
        return false
    end
    
    return true
end

-- 运行所有测试
local function RunAllTests()
    print("开始测试GLOBAL变量修复...")
    
    local tests = {
        {"GLOBAL变量访问", TestGlobalAccess},
        {"_G变量检查", TestUnderscoreG},
        {"调试命令导出", TestDebugCommands},
        {"测试函数导出", TestTestFunctions},
        {"函数调用测试", TestFunctionCalls}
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
        print("🎉 所有GLOBAL变量修复测试通过！")
        print("\n修复说明:")
        print("  ✓ 将_G替换为GLOBAL")
        print("  ✓ 所有调试命令正确导出")
        print("  ✓ 所有测试函数正确导出")
        print("  ✓ 函数调用正常工作")
        print("\n现在所有功能应该可以正常使用了！")
        return true
    else
        print("❌ 部分测试失败")
        return false
    end
end

-- 导出测试函数 - 使用rawset避免strict模式错误
GLOBAL.rawset(GLOBAL, "TestGlobalFix", RunAllTests)

print("GLOBAL变量修复测试脚本已加载")
print("使用 TestGlobalFix() 运行测试")

-- 自动运行测试
RunAllTests()
