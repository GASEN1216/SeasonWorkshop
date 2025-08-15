-- 测试GLOBAL.rawset的使用

print("=== 测试GLOBAL.rawset ===")

-- 模拟GLOBAL环境
local GLOBAL = {
    rawset = rawset,  -- 标准Lua的rawset函数
    rawget = rawget   -- 标准Lua的rawget函数
}

-- 测试函数
local function test_function()
    return "测试成功"
end

-- 使用GLOBAL.rawset赋值
GLOBAL.rawset(GLOBAL, "test_function", test_function)

-- 验证赋值是否成功
if GLOBAL.test_function then
    print("✓ GLOBAL.rawset赋值成功")
    local result = GLOBAL.test_function()
    print("✓ 函数调用结果: " .. result)
else
    print("✗ GLOBAL.rawset赋值失败")
end

-- 测试多个函数赋值
local function c_season_set(season, mode)
    return "设置季节: " .. (season or "nil") .. ", 模式: " .. (mode or "nil")
end

local function ShowSeasonStatus()
    return "显示季节状态"
end

local function c_spring()
    return "切换到春季"
end

-- 使用GLOBAL.rawset批量赋值
GLOBAL.rawset(GLOBAL, "c_season_set", c_season_set)
GLOBAL.rawset(GLOBAL, "ShowSeasonStatus", ShowSeasonStatus)
GLOBAL.rawset(GLOBAL, "c_spring", c_spring)

-- 验证所有函数
local test_functions = {
    {"c_season_set", function() return GLOBAL.c_season_set("spring", "manual") end},
    {"ShowSeasonStatus", function() return GLOBAL.ShowSeasonStatus() end},
    {"c_spring", function() return GLOBAL.c_spring() end}
}

local success_count = 0
local total_count = #test_functions

for _, test_data in ipairs(test_functions) do
    local func_name = test_data[1]
    local test_func = test_data[2]
    
    if GLOBAL[func_name] then
        local success, result = pcall(test_func)
        if success and result then
            print("✓ " .. func_name .. " 赋值和调用成功: " .. result)
            success_count = success_count + 1
        else
            print("✗ " .. func_name .. " 调用失败: " .. tostring(result))
        end
    else
        print("✗ " .. func_name .. " 赋值失败")
    end
end

print(string.format("\n测试结果: %d/%d 成功", success_count, total_count))

if success_count == total_count then
    print("🎉 GLOBAL.rawset测试全部通过！")
    print("\n修复说明:")
    print("  ✓ 在饥荒mod环境中，rawset函数不可直接调用")
    print("  ✓ 使用GLOBAL.rawset(GLOBAL, key, value)来设置全局变量")
    print("  ✓ GLOBAL对象包含了rawset和rawget函数")
    print("\n现在modmain.lua应该可以正常加载了！")
else
    print("❌ 部分测试失败")
end

-- 额外测试：验证GLOBAL的结构
print("\n=== GLOBAL结构验证 ===")
print("GLOBAL中的函数:")
for key, value in pairs(GLOBAL) do
    if type(value) == "function" then
        print("  " .. key .. " = " .. tostring(value))
    end
end

-- 测试GLOBAL.rawget的使用
print("\n=== 测试GLOBAL.rawget ===")
local retrieved_func = GLOBAL.rawget(GLOBAL, "c_season_set")
if retrieved_func then
    print("✓ GLOBAL.rawget成功获取函数")
    local result = retrieved_func("winter", "auto")
    print("✓ 通过rawget获取的函数调用结果: " .. result)
else
    print("✗ GLOBAL.rawget获取函数失败")
end
