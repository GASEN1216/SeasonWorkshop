-- 测试rawset的使用是否正确

print("测试rawset全局变量赋值...")

-- 模拟GLOBAL环境
local GLOBAL = {}

-- 测试函数
local function test_function()
    return "测试成功"
end

-- 使用rawset赋值
rawset(GLOBAL, "test_function", test_function)

-- 验证赋值是否成功
if GLOBAL.test_function then
    print("✓ rawset赋值成功")
    local result = GLOBAL.test_function()
    print("✓ 函数调用结果: " .. result)
else
    print("✗ rawset赋值失败")
end

-- 测试多个函数赋值
local function func1() return "func1" end
local function func2() return "func2" end
local function func3() return "func3" end

rawset(GLOBAL, "func1", func1)
rawset(GLOBAL, "func2", func2)
rawset(GLOBAL, "func3", func3)

-- 验证所有函数
local success_count = 0
local test_functions = {"func1", "func2", "func3"}

for _, func_name in ipairs(test_functions) do
    if GLOBAL[func_name] then
        local result = GLOBAL[func_name]()
        if result == func_name then
            print("✓ " .. func_name .. " 赋值和调用成功")
            success_count = success_count + 1
        else
            print("✗ " .. func_name .. " 调用结果错误")
        end
    else
        print("✗ " .. func_name .. " 赋值失败")
    end
end

print(string.format("测试结果: %d/%d 成功", success_count, #test_functions))

if success_count == #test_functions then
    print("🎉 rawset测试全部通过！")
    print("现在modmain.lua应该可以正常加载了。")
else
    print("❌ rawset测试失败")
end
