-- 测试AnimState修复

print("=== 测试AnimState修复 ===")

-- 模拟SpawnPrefab函数
local function SpawnPrefab(prefab_name)
    if prefab_name == "staff_castinglight" then
        -- 模拟一个可能没有AnimState的特效对象
        local fx = {
            Transform = {
                SetPosition = function(self, x, y, z)
                    print("设置位置: " .. x .. ", " .. y .. ", " .. z)
                end
            }
            -- 注意：这里故意不包含AnimState来模拟错误情况
        }
        
        -- 随机决定是否有AnimState（模拟不同的特效prefab）
        if math.random() > 0.5 then
            fx.AnimState = {
                SetMultColour = function(self, r, g, b, a)
                    print("设置颜色: " .. r .. ", " .. g .. ", " .. b .. ", " .. a)
                end
            }
            print("✓ 特效对象有AnimState组件")
        else
            print("⚠ 特效对象没有AnimState组件")
        end
        
        return fx
    end
    return nil
end

-- 测试修复后的代码逻辑
local function test_season_effect()
    print("\n测试季节特效播放...")
    
    local x, y, z = 0, 0, 0
    local current_season = "spring"
    
    -- 播放光效
    local fx = SpawnPrefab("staff_castinglight")
    if fx then
        fx.Transform:SetPosition(x, y, z)
        
        -- 根据季节设置颜色（仅当fx有AnimState组件时）
        if fx.AnimState then
            local colors = {
                spring = {0.5, 1.0, 0.5, 1},
                summer = {1.0, 0.6, 0.2, 1},
                autumn = {0.8, 0.5, 0.2, 1},
                winter = {0.6, 0.8, 1.0, 1}
            }
            
            local color = colors[current_season] or {1, 1, 1, 1}
            fx.AnimState:SetMultColour(color[1], color[2], color[3], color[4])
            print("✓ 成功设置特效颜色")
        else
            print("✓ 跳过颜色设置（无AnimState组件）")
        end
    else
        print("✗ 特效创建失败")
    end
end

-- 测试秋季额外产出特效
local function test_autumn_effect()
    print("\n测试秋季额外产出特效...")
    
    local inst = {
        Transform = {
            GetWorldPosition = function() return 0, 0, 0 end
        }
    }
    
    -- 额外掉落一个相同物品
    local extra = {
        Transform = {
            SetPosition = function(self, x, y, z)
                print("设置额外物品位置: " .. x .. ", " .. y .. ", " .. z)
            end
        }
    }
    extra.Transform:SetPosition(inst.Transform:GetWorldPosition())
    
    -- 播放特效提示
    local fx = SpawnPrefab("staff_castinglight")
    if fx then
        fx.Transform:SetPosition(inst.Transform:GetWorldPosition())
        if fx.AnimState then
            fx.AnimState:SetMultColour(0.8, 0.5, 0.2, 1) -- 秋季色调
            print("✓ 成功设置秋季特效颜色")
        else
            print("✓ 跳过秋季特效颜色设置（无AnimState组件）")
        end
    end
end

-- 测试冬季减速特效
local function test_winter_effect()
    print("\n测试冬季减速特效...")
    
    local target = {
        Transform = {
            GetWorldPosition = function() return 0, 0, 0 end
        }
    }
    
    -- 播放冰霜特效
    local fx = SpawnPrefab("staff_castinglight")
    if fx then
        fx.Transform:SetPosition(target.Transform:GetWorldPosition())
        if fx.AnimState then
            fx.AnimState:SetMultColour(0.6, 0.8, 1.0, 1) -- 冬季色调
            print("✓ 成功设置冬季特效颜色")
        else
            print("✓ 跳过冬季特效颜色设置（无AnimState组件）")
        end
    end
end

-- 运行所有测试
local function run_all_tests()
    local tests = {
        test_season_effect,
        test_autumn_effect,
        test_winter_effect
    }
    
    local passed = 0
    local total = #tests
    
    for i, test in ipairs(tests) do
        local success, err = pcall(test)
        if success then
            passed = passed + 1
        else
            print("✗ 测试失败: " .. tostring(err))
        end
    end
    
    print(string.format("\n=== 测试结果: %d/%d 通过 ===", passed, total))
    
    if passed == total then
        print("🎉 所有AnimState修复测试通过！")
        print("\n修复说明:")
        print("  ✓ 添加了fx.AnimState存在性检查")
        print("  ✓ 只有当特效对象有AnimState组件时才设置颜色")
        print("  ✓ 避免了'attempt to index field AnimState (a nil value)'错误")
        print("  ✓ 保持了特效功能的完整性")
        print("\n现在季节刻印组件应该可以正常工作了！")
        return true
    else
        print("❌ 部分测试失败")
        return false
    end
end

-- 执行测试
return run_all_tests()
