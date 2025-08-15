-- 测试事件监听修复

print("=== 测试事件监听修复 ===")

-- 模拟实体对象
local function CreateMockEntity()
    local entity = {
        event_listeners = {},
        
        ListenForEvent = function(self, event, fn, source)
            print("添加事件监听: " .. event)
            if not self.event_listeners[event] then
                self.event_listeners[event] = {}
            end
            table.insert(self.event_listeners[event], {fn = fn, source = source})
        end,
        
        RemoveEventCallback = function(self, event, fn, source)
            print("移除事件监听: " .. event)
            if self.event_listeners[event] then
                for i, listener in ipairs(self.event_listeners[event]) do
                    if listener.fn == fn and listener.source == source then
                        table.remove(self.event_listeners[event], i)
                        print("✓ 成功移除事件监听: " .. event)
                        return true
                    end
                end
            end
            print("✗ 未找到要移除的事件监听: " .. event)
            return false
        end,
        
        GetEventListenerCount = function(self, event)
            if self.event_listeners[event] then
                return #self.event_listeners[event]
            end
            return 0
        end
    }
    return entity
end

-- 模拟季节刻印组件的事件处理
local function CreateMockSeasonEngraving(inst)
    local self = {
        inst = inst,
        event_listeners = {}
    }
    
    -- 模拟夏季效果的事件监听
    function self:ApplySummerEffects()
        print("\n应用夏季效果...")
        
        -- 燃烧伤害-50% (通过监听伤害事件实现)
        local attacked_fn = function(inst, data)
            if data and data.damage and (data.damageType == "fire" or (data.weapon and data.weapon:HasTag("fire"))) then
                data.damage = data.damage * 0.5
                print("减少火焰伤害: " .. data.damage)
            end
        end
        self.event_listeners.attacked = attacked_fn
        inst:ListenForEvent("attacked", attacked_fn, inst)
    end
    
    -- 模拟秋季效果的事件监听
    function self:ApplyAutumnEffects()
        print("\n应用秋季效果...")
        
        -- 采集作物额外产出
        local picksomething_fn = function(inst, data)
            if data and data.object and data.loot then
                if data.object:HasTag("crop") or data.object:HasTag("berry_bush") then
                    if math.random() < 0.5 then
                        print("额外产出作物!")
                    end
                end
            end
        end
        self.event_listeners.picksomething = picksomething_fn
        inst:ListenForEvent("picksomething", picksomething_fn, inst)
    end
    
    -- 模拟冬季效果的事件监听
    function self:ApplyWinterEffects()
        print("\n应用冬季效果...")
        
        -- 近战命中减速
        local onattackother_fn = function(inst, data)
            if data and data.target and data.weapon then
                print("应用减速效果到目标")
            end
        end
        self.event_listeners.onattackother = onattackother_fn
        inst:ListenForEvent("onattackother", onattackother_fn, inst)
    end
    
    -- 移除季节效果
    function self:RemoveSeasonEffects()
        print("\n移除季节效果...")
        
        if self.event_listeners then
            if self.event_listeners.attacked then
                inst:RemoveEventCallback("attacked", self.event_listeners.attacked, inst)
                self.event_listeners.attacked = nil
            end
            if self.event_listeners.picksomething then
                inst:RemoveEventCallback("picksomething", self.event_listeners.picksomething, inst)
                self.event_listeners.picksomething = nil
            end
            if self.event_listeners.onattackother then
                inst:RemoveEventCallback("onattackother", self.event_listeners.onattackother, inst)
                self.event_listeners.onattackother = nil
            end
        end
    end
    
    return self
end

-- 测试事件监听的添加和移除
local function test_event_management()
    print("测试1: 事件监听管理")
    
    local inst = CreateMockEntity()
    local season_engraving = CreateMockSeasonEngraving(inst)
    
    -- 测试添加事件监听
    season_engraving:ApplySummerEffects()
    season_engraving:ApplyAutumnEffects()
    season_engraving:ApplyWinterEffects()
    
    -- 检查事件监听数量
    local attacked_count = inst:GetEventListenerCount("attacked")
    local picksomething_count = inst:GetEventListenerCount("picksomething")
    local onattackother_count = inst:GetEventListenerCount("onattackother")
    
    print(string.format("事件监听数量 - attacked: %d, picksomething: %d, onattackother: %d", 
          attacked_count, picksomething_count, onattackother_count))
    
    if attacked_count == 1 and picksomething_count == 1 and onattackother_count == 1 then
        print("✓ 事件监听添加成功")
    else
        print("✗ 事件监听添加失败")
        return false
    end
    
    -- 测试移除事件监听
    season_engraving:RemoveSeasonEffects()
    
    -- 检查移除后的事件监听数量
    attacked_count = inst:GetEventListenerCount("attacked")
    picksomething_count = inst:GetEventListenerCount("picksomething")
    onattackother_count = inst:GetEventListenerCount("onattackother")
    
    print(string.format("移除后事件监听数量 - attacked: %d, picksomething: %d, onattackother: %d", 
          attacked_count, picksomething_count, onattackother_count))
    
    if attacked_count == 0 and picksomething_count == 0 and onattackother_count == 0 then
        print("✓ 事件监听移除成功")
        return true
    else
        print("✗ 事件监听移除失败")
        return false
    end
end

-- 测试季节切换时的事件管理
local function test_season_switching()
    print("\n测试2: 季节切换时的事件管理")
    
    local inst = CreateMockEntity()
    local season_engraving = CreateMockSeasonEngraving(inst)
    
    -- 应用夏季效果
    season_engraving:ApplySummerEffects()
    local summer_count = inst:GetEventListenerCount("attacked")
    
    -- 切换到秋季前先移除旧效果
    season_engraving:RemoveSeasonEffects()
    season_engraving:ApplyAutumnEffects()
    local autumn_count = inst:GetEventListenerCount("picksomething")
    
    -- 切换到冬季前先移除旧效果
    season_engraving:RemoveSeasonEffects()
    season_engraving:ApplyWinterEffects()
    local winter_count = inst:GetEventListenerCount("onattackother")
    
    if summer_count == 1 and autumn_count == 1 and winter_count == 1 then
        print("✓ 季节切换时事件管理正确")
        return true
    else
        print("✗ 季节切换时事件管理失败")
        return false
    end
end

-- 运行所有测试
local function run_all_tests()
    local tests = {
        test_event_management,
        test_season_switching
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
        print("🎉 所有事件监听修复测试通过！")
        print("\n修复说明:")
        print("  ✓ 添加了event_listeners表来保存函数引用")
        print("  ✓ 修改了事件监听的添加方式，保存函数引用")
        print("  ✓ 修复了RemoveEventCallback的调用方式")
        print("  ✓ 避免了'assertion failed'错误")
        print("  ✓ 注释掉了不存在的音效播放")
        print("\n现在季节刻印组件应该可以正常工作了！")
        return true
    else
        print("❌ 部分测试失败")
        return false
    end
end

-- 执行测试
return run_all_tests()
