-- 测试pcall修复

print("=== 测试pcall修复 ===")

-- 测试GLOBAL.pcall是否可用
local function TestGlobalPcall()
    print("测试GLOBAL.pcall是否可用...")
    
    -- 检查GLOBAL.pcall是否存在
    if not GLOBAL.pcall then
        print("✗ GLOBAL.pcall不存在")
        return false
    end
    
    print("✓ GLOBAL.pcall存在")
    
    -- 测试GLOBAL.pcall的基本功能
    local success, result = GLOBAL.pcall(function()
        return "test_success"
    end)
    
    if success and result == "test_success" then
        print("✓ GLOBAL.pcall基本功能正常")
    else
        print("✗ GLOBAL.pcall基本功能异常")
        return false
    end
    
    -- 测试GLOBAL.pcall的错误处理
    local success2, error_msg = GLOBAL.pcall(function()
        error("test_error")
    end)
    
    if not success2 and error_msg then
        print("✓ GLOBAL.pcall错误处理正常")
        return true
    else
        print("✗ GLOBAL.pcall错误处理异常")
        return false
    end
end

-- 测试直接pcall（应该不可用）
local function TestDirectPcall()
    print("\n测试直接pcall（应该不可用）...")
    
    -- 尝试直接使用pcall
    local has_direct_pcall = false
    local success, result = GLOBAL.pcall(function()
        return type(pcall)
    end)
    
    if success and result == "function" then
        has_direct_pcall = true
        print("⚠ 直接pcall可用，类型: " .. result)
        print("  注意：在mod环境中应该使用GLOBAL.pcall")
    else
        print("✓ 直接pcall不可用（符合预期）")
    end
    
    return not has_direct_pcall
end

-- 测试修复后的函数调用
local function TestFixedFunctionCalls()
    print("\n测试修复后的函数调用...")
    
    -- 测试一个简单的函数调用
    local test_func = function()
        return "function_call_success"
    end
    
    local success, result = GLOBAL.pcall(test_func)
    
    if success and result == "function_call_success" then
        print("✓ 修复后的函数调用正常")
    else
        print("✗ 修复后的函数调用异常: " .. tostring(result))
        return false
    end
    
    -- 测试带参数的函数调用
    local test_func_with_args = function(a, b)
        return a + b
    end
    
    local success2, result2 = GLOBAL.pcall(test_func_with_args, 10, 20)
    
    if success2 and result2 == 30 then
        print("✓ 带参数的函数调用正常")
        return true
    else
        print("✗ 带参数的函数调用异常: " .. tostring(result2))
        return false
    end
end

-- 测试错误处理
local function TestErrorHandling()
    print("\n测试错误处理...")
    
    -- 测试捕获运行时错误
    local success, error_msg = GLOBAL.pcall(function()
        local nil_var = nil
        return nil_var.nonexistent_field
    end)
    
    if not success and error_msg then
        print("✓ 运行时错误捕获正常: " .. tostring(error_msg))
    else
        print("✗ 运行时错误捕获异常")
        return false
    end
    
    -- 测试捕获语法错误（通过loadstring）
    if GLOBAL.loadstring then
        local func, load_error = GLOBAL.loadstring("invalid lua syntax !!!")
        if not func and load_error then
            print("✓ 语法错误检测正常")
        else
            print("⚠ 语法错误检测可能有问题")
        end
    else
        print("⚠ GLOBAL.loadstring不可用，跳过语法错误测试")
    end
    
    return true
end

-- 运行所有测试
local function RunAllTests()
    print("开始测试pcall修复...")
    
    local tests = {
        {"GLOBAL.pcall可用性", TestGlobalPcall},
        {"直接pcall检查", TestDirectPcall},
        {"修复后函数调用", TestFixedFunctionCalls},
        {"错误处理测试", TestErrorHandling}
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
        print("🎉 所有pcall修复测试通过！")
        print("\n修复说明:")
        print("  ✓ 将pcall替换为GLOBAL.pcall")
        print("  ✓ 错误处理功能正常")
        print("  ✓ 函数调用功能正常")
        print("  ✓ 参数传递功能正常")
        print("\n现在所有测试脚本应该可以正常运行了！")
        return true
    else
        print("❌ 部分测试失败")
        return false
    end
end

-- 导出测试函数 - 使用rawset避免strict模式错误
GLOBAL.rawset(GLOBAL, "TestPcallFix", RunAllTests)

print("pcall修复测试脚本已加载")
print("使用 TestPcallFix() 运行测试")

-- 自动运行测试
RunAllTests()
