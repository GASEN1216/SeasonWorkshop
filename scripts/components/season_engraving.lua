-- 季节刻印组件 - 季匠的核心被动技能
local SeasonEngraving = Class(function(self, inst)
    self.inst = inst
    
    -- 刻印模式：auto（自动跟随世界季节）、manual（手动设置）
    self.mode = "auto"
    
    -- 手动设置的季节（当mode为manual时生效）
    self.manual_season = nil
    
    -- 当前生效的季节
    self.current_season = "spring"
    
    -- 上次世界季节哈希，用于检测世界季节变化
    self.last_worldseason_hash = nil
    
    -- 最近切换时间（用于调试和冷却统计）
    self.toggled_time = 0

    -- 保存事件监听函数引用，用于正确移除
    self.event_listeners = {}

    -- NetVars for client synchronization
    self.season_mode = net_tinybyte(inst.GUID, "season_engraving.mode", "season_mode_dirty")
    self.season_current = net_tinybyte(inst.GUID, "season_engraving.current", "season_current_dirty")
    self.season_is_manual = net_bool(inst.GUID, "season_engraving.is_manual", "season_is_manual_dirty")
    
    -- 季节映射
    self.season_map = {
        spring = 0,
        summer = 1,
        autumn = 2,
        winter = 3
    }
    
    self.season_reverse_map = {
        [0] = "spring",
        [1] = "summer", 
        [2] = "autumn",
        [3] = "winter"
    }
    
    -- 初始化
    self:UpdateCurrentSeason()

    -- 延迟应用季节效果，确保所有组件都已初始化
    self.inst:DoTaskInTime(0, function()
        self:ApplySeasonEffects()
    end)

    -- 监听世界季节变化
    if TheWorld then
        self.inst:ListenForEvent("seasonchange", function() self:OnWorldSeasonChange() end, TheWorld)
    end

    -- 客户端事件监听
    if not TheWorld.ismastersim then
        self.inst:ListenForEvent("season_mode_dirty", function() self:OnSeasonModeDirty() end)
        self.inst:ListenForEvent("season_current_dirty", function() self:OnSeasonCurrentDirty() end)
        self.inst:ListenForEvent("season_is_manual_dirty", function() self:OnSeasonIsManualDirty() end)
    end
end)

-- 获取当前世界季节
function SeasonEngraving:GetWorldSeason()
    if TheWorld and TheWorld.state and TheWorld.state.season then
        return TheWorld.state.season
    end
    return "spring"
end

-- 获取世界季节哈希（用于检测变化）
function SeasonEngraving:GetWorldSeasonHash()
    local season = self:GetWorldSeason()
    return string.byte(season, 1) or 0
end

-- 世界季节变化处理
function SeasonEngraving:OnWorldSeasonChange()
    if not TheWorld.ismastersim then return end
    
    -- 如果是自动模式，重置为跟随世界季节
    if self.mode == "auto" then
        self:UpdateCurrentSeason()
        self:ApplySeasonEffects()
    else
        -- 手动模式下，世界季节变化时智能重置为自动模式
        self:SetMode("auto")
    end
    
    self.last_worldseason_hash = self:GetWorldSeasonHash()
end

-- 更新当前生效季节
function SeasonEngraving:UpdateCurrentSeason()
    if not TheWorld.ismastersim then return end
    
    local new_season
    if self.mode == "manual" and self.manual_season then
        new_season = self.manual_season
    else
        new_season = self:GetWorldSeason()
    end
    
    if new_season ~= self.current_season then
        self.current_season = new_season
        self:SyncToClient()
        
        -- 播放切换特效
        self:PlaySeasonChangeEffect()
    end
end

-- 设置刻印模式
function SeasonEngraving:SetMode(mode)
    if not TheWorld.ismastersim then return end
    
    if mode ~= "auto" and mode ~= "manual" then
        return false
    end
    
    self.mode = mode
    
    if mode == "auto" then
        self.manual_season = nil
    end
    
    self:UpdateCurrentSeason()
    self:ApplySeasonEffects()
    self:SyncToClient()
    
    return true
end

-- 手动设置季节（仅在manual模式下生效）
function SeasonEngraving:SetManualSeason(season)
    if not TheWorld.ismastersim then return end
    
    if not self.season_map[season] then
        return false
    end
    
    self.mode = "manual"
    self.manual_season = season
    self.toggled_time = GetTime()
    
    self:UpdateCurrentSeason()
    self:ApplySeasonEffects()
    self:SyncToClient()
    
    return true
end

-- 应用季节效果
function SeasonEngraving:ApplySeasonEffects()
    if not TheWorld.ismastersim then return end
    
    -- 清除之前的效果
    self:RemoveSeasonEffects()
    
    local season = self.current_season
    
    -- 根据季节应用不同效果
    if season == "spring" then
        self:ApplySpringEffects()
    elseif season == "summer" then
        self:ApplySummerEffects()
    elseif season == "autumn" then
        self:ApplyAutumnEffects()
    elseif season == "winter" then
        self:ApplyWinterEffects()
    end
    
    -- 更新角色颜色提示
    self:UpdateCharacterTint()
end

-- 春季效果：防水+0.5，采集速度+50%，潮湿理智损失-50%
function SeasonEngraving:ApplySpringEffects()
    local inst = self.inst

    print("应用春季效果...") -- 调试信息

    -- 防水 - 增加防水性（使用增量法，切换时按增量减回，避免误伤其他来源）
    if inst.components.moisture then
        local cur = inst.components.moisture.waterproofness or 0
        self._spring_waterproof_delta = 0.5
        inst.components.moisture.waterproofness = math.min(1, cur + self._spring_waterproof_delta)
        print("春季效果：防水 +0.5 (当前=" .. tostring(inst.components.moisture.waterproofness) .. ")")
    else
        print("警告：角色没有moisture组件")
    end

    -- 春季：一击完成砍伐/采矿 + 即时采摘
    -- 通过工作倍率与快速采摘标签实现，更稳健
    if inst.components.workmultiplier then
        inst.components.workmultiplier:AddMultiplier(ACTIONS.CHOP, 999, "season_spring")
        inst.components.workmultiplier:AddMultiplier(ACTIONS.MINE, 999, "season_spring")
    end
    inst:AddTag("fastpicker")
    inst:AddTag("farmplantfastpicker")

    -- 兜底：有些目标/流程不走倍率，这里保留一次 working 监听，确保第一下强制完成
    local working_fn = function(worker, data)
        if not TheWorld.ismastersim or worker ~= inst then return end
        if not (data and data.target and data.action) then return end
        local target, action = data.target, data.action
        if action == ACTIONS.PICK then
            if target.components and target.components.pickable and target.components.pickable:CanBePicked() then
                target.components.pickable:Pick(inst)
            end
        elseif action == ACTIONS.CHOP or action == ACTIONS.MINE then
            if target.components and target.components.workable and target.components.workable:CanBeWorked() then
                local left = target.components.workable:GetWorkLeft() or 1
                if left > 0 then target.components.workable:WorkedBy(inst, left) end
            end
        end
    end
    self.event_listeners.working = working_fn
    inst:ListenForEvent("working", working_fn, inst)
    print("春季效果：一击完成砍伐/采矿 + 即时采摘")

    -- 潮湿理智损失-50%
    -- 可以考虑通过监听sanity变化事件来实现
    if inst.components.sanity then
        -- 保存原始值以便恢复
        if not inst.components.sanity._original_moisture_rate then
            inst.components.sanity._original_moisture_rate = inst.components.sanity.moisture_rate_modifier or 1
        end
        inst.components.sanity.moisture_rate_modifier = inst.components.sanity._original_moisture_rate * 0.5
        print("春季效果：潮湿理智损失 -50%")
    else
        print("警告：角色没有sanity组件")
    end
end

-- 夏季效果：隔热+60，移速+20%，燃烧伤害-50%
function SeasonEngraving:ApplySummerEffects()
    local inst = self.inst

    print("应用夏季效果...") -- 调试信息

    -- 隔热 - 增加隔热值
    if inst.components.temperature then
        -- 保存原始值以便恢复
        if not inst.components.temperature._original_insulation then
            inst.components.temperature._original_insulation = inst.components.temperature.inherentinsulation or 0
        end
        inst.components.temperature.inherentinsulation = inst.components.temperature._original_insulation + 60
        print("夏季效果：隔热 +60")
    else
        print("警告：角色没有temperature组件")
    end

    -- 移速+20%
    if inst.components.locomotor then
        inst.components.locomotor:SetExternalSpeedMultiplier(inst, "season_summer", 1.2)
        print("夏季效果：移动速度 +20%")
    else
        print("警告：角色没有locomotor组件")
    end

    -- 燃烧伤害-50% (通过修改火焰伤害倍率实现)
    if inst.components.health then
        -- 保存原始火焰伤害倍率
        if not inst.components.health._original_fire_damage_scale then
            inst.components.health._original_fire_damage_scale = inst.components.health.fire_damage_scale or 1
        end
        -- 设置火焰伤害倍率为原来的50%
        inst.components.health.fire_damage_scale = inst.components.health._original_fire_damage_scale * 0.5
        print("夏季效果：燃烧伤害 -50% (火焰伤害倍率: " .. inst.components.health.fire_damage_scale .. ")")
    else
        print("警告：角色没有health组件")
    end
end

-- 秋季效果：饥饿消耗-50%，采集作物100%概率+1产出
function SeasonEngraving:ApplyAutumnEffects()
    local inst = self.inst

    print("应用秋季效果...") -- 调试信息

    -- 饥饿消耗-50%
    if inst.components.hunger then
        -- 保存原始值以便恢复
        if not inst.components.hunger._original_hungerrate then
            inst.components.hunger._original_hungerrate = inst.components.hunger.hungerrate
        end
        inst.components.hunger.hungerrate = inst.components.hunger._original_hungerrate * 0.5
        print("秋季效果：饥饿消耗 -50%，采集作物100%概率+1产出")
    else
        print("警告：角色没有hunger组件")
    end
    
    -- 采集作物双倍产出 - 100%概率直接给予玩家额外物品（使用pickable组件的product）
    local picksomething_fn = function(picker, data)
        if not TheWorld.ismastersim then return end
        if not (data and data.object) then return end
        local target = data.object
        -- 仅处理可采集类目标
        if not (target and target.components and target.components.pickable) then return end

        -- 只对本角色生效
        if picker ~= inst then return end
        if not inst.components.inventory then return end

        -- 获取产物与数量
        local product = target.components.pickable.product
        local amount = (target.components.pickable.numtoharvest or 1)
        -- 调试输出，确认触发
        print("[SeasonWorkshop] picksomething: target=" .. tostring(target.prefab) .. ", product=" .. tostring(product) .. ", amount=" .. tostring(amount))

        -- 某些植物（如多汁浆果丛）使用不同prefab名，补充常见映射
        if not product then
            local prefab = target.prefab
            local map = {
                berrybush = "berries",
                berrybush2 = "berries_juicy",
                berrybush_juicy = "berries_juicy",
                sapling = "twigs",
                grass = "cutgrass",
                reeds = "cutreeds",
                cactus = "cactus_meat",
                flower = "petals",
                flower_evil = "petals_evil",
            }
            product = map[prefab]
        end
        if not product then return end

        -- 延迟一帧再发放，避免与原逻辑合并冲突
        inst:DoTaskInTime(0, function()
            local extra = SpawnPrefab(product)
            if extra then
                -- 设置堆叠数量
                if extra.components.stackable then
                    extra.components.stackable:SetStackSize(amount)
                end
                local success = inst.components.inventory:GiveItem(extra, nil, target:GetPosition())
                if not success and extra then
                    extra.Transform:SetPosition(target.Transform:GetWorldPosition())
                end
                print("秋季效果：双倍产出 " .. product .. " x" .. tostring(amount))
                -- 橙色提示特效
                local fx = SpawnPrefab("impact")
                if fx then
                    local x, y, z = inst.Transform:GetWorldPosition()
                    fx.Transform:SetPosition(x, y, z)
                    if fx.AnimState then
                        fx.AnimState:SetMultColour(0.8, 0.5, 0.2, 1)
                    end
                end
            end
        end)
    end
    self.event_listeners.picksomething = picksomething_fn
    inst:ListenForEvent("picksomething", picksomething_fn, inst)

    -- 农作物/蜂箱等 harvestable 产出也双倍
    local harvestsomething_fn = function(harvester, data)
        if not TheWorld.ismastersim then return end
        if harvester ~= inst then return end
        if not (data and (data.object or data.target)) then return end
        local target = data.object or data.target
        if not (target and target.components and target.components.harvestable) then return end
        if not inst.components.inventory then return end

        local product = target.components.harvestable.product
        local amount = target.components.harvestable.produce or 1
        if not product then return end

        print("[SeasonWorkshop] harvestsomething:", tostring(target.prefab), tostring(product), tostring(amount))
        inst:DoTaskInTime(0, function()
            local extra = SpawnPrefab(product)
            if extra and extra.components.stackable then
                extra.components.stackable:SetStackSize(amount)
            end
            local ok = inst.components.inventory:GiveItem(extra, nil, target:GetPosition())
            if not ok and extra then
                extra.Transform:SetPosition(target.Transform:GetWorldPosition())
            end
            print("秋季效果：双倍产出 ", product, " x"..tostring(amount))
            local fx = SpawnPrefab("impact")
            if fx and fx.AnimState then
                local x, y, z = inst.Transform:GetWorldPosition()
                fx.Transform:SetPosition(x, y, z)
                fx.AnimState:SetMultColour(0.8, 0.5, 0.2, 1)
            end
        end)
    end
    self.event_listeners.harvestsomething = harvestsomething_fn
    inst:ListenForEvent("harvestsomething", harvestsomething_fn, inst)
end

-- 冬季效果：保温+120，近战命中减速敌人
function SeasonEngraving:ApplyWinterEffects()
    local inst = self.inst

    print("应用冬季效果...") -- 调试信息

    -- 保温 - 增加保温值
    if inst.components.temperature then
        -- 保存原始值以便恢复
        if not inst.components.temperature._original_insulation then
            inst.components.temperature._original_insulation = inst.components.temperature.inherentinsulation or 0
        end
        inst.components.temperature.inherentinsulation = inst.components.temperature._original_insulation + 120
        print("冬季效果：保温 +120")
    else
        print("警告：角色没有temperature组件")
    end
    
    -- 近战命中减速 (通过监听攻击事件实现)
    local onattackother_fn = function(attacker, data)
        if data and data.target then
            local target = data.target
            -- 确保目标是敌对生物且有移动组件
            if (target.components and target.components.locomotor) and (target.components and target.components.combat or target:HasTag("_combat"))
               and not target:HasTag("player") and not target:HasTag("structure") then

                -- 应用减速效果
                local slow_mult = target:HasTag("epic") and 0.85 or 0.8 -- Boss减速15%，普通敌人20%
                local duration = target:HasTag("epic") and 3.0 or 4.0 -- 增加持续时间让效果更明显

                target.components.locomotor:SetExternalSpeedMultiplier(target, "season_winter_slow", slow_mult)
                print("冬季效果：减速敌人 " .. (target.prefab or "unknown") .. " 至 " .. (slow_mult * 100) .. "%")

                -- 定时移除减速
                target:DoTaskInTime(duration, function()
                    if target and target:IsValid() and target.components.locomotor then
                        target.components.locomotor:RemoveExternalSpeedMultiplier(target, "season_winter_slow")
                        print("冬季减速效果结束")
                    end
                end)

                -- 播放冰霜特效 - 使用更明显的特效
                local x, y, z = target.Transform:GetWorldPosition()
                local fx = SpawnPrefab("impact")
                if fx then
                    fx.Transform:SetPosition(x, y, z)
                    if fx.AnimState then
                        fx.AnimState:SetMultColour(0.4, 0.7, 1.0, 1) -- 更明显的蓝色
                        fx.AnimState:SetScale(1.5, 1.5, 1.5) -- 放大特效
                    end
                end

                -- 额外添加一个冰霜音效提示
                if attacker.SoundEmitter then
                    attacker.SoundEmitter:PlaySound("dontstarve/common/destroy_ice")
                end
            end
        end
    end
    self.event_listeners.onattackother = onattackother_fn
    inst:ListenForEvent("onattackother", onattackother_fn, inst)
end

-- 移除季节效果
function SeasonEngraving:RemoveSeasonEffects()
    if not TheWorld.ismastersim then return end

    local inst = self.inst

    print("移除季节效果...") -- 调试信息

    -- 恢复火焰伤害倍率
    if inst.components.health and inst.components.health._original_fire_damage_scale then
        inst.components.health.fire_damage_scale = inst.components.health._original_fire_damage_scale
        print("恢复火焰伤害倍率")
    end

    -- 移除移速加成
    if inst.components.locomotor then
        inst.components.locomotor:RemoveExternalSpeedMultiplier(inst, "season_summer")
        print("移除移速加成")
    end

    -- 恢复饥饿速率
    if inst.components.hunger and inst.components.hunger._original_hungerrate then
        inst.components.hunger.hungerrate = inst.components.hunger._original_hungerrate
        print("恢复饥饿速率")
    end

    -- 恢复理智损失率
    if inst.components.sanity and inst.components.sanity._original_moisture_rate then
        inst.components.sanity.moisture_rate_modifier = inst.components.sanity._original_moisture_rate
        print("恢复理智损失率")
    end

    -- 恢复温度相关属性
    if inst.components.temperature and inst.components.temperature._original_insulation then
        inst.components.temperature.inherentinsulation = inst.components.temperature._original_insulation
        print("恢复温度属性")
    end

    -- 恢复防水属性（按增量减回，避免影响其他来源的加成）
    if inst.components.moisture then
        if self._spring_waterproof_delta then
            local cur = inst.components.moisture.waterproofness or 0
            inst.components.moisture.waterproofness = math.max(0, cur - self._spring_waterproof_delta)
            self._spring_waterproof_delta = nil
        end
        print("恢复防水属性")
    end

    -- 春季附加：移除快速采集与工作倍率
    inst:RemoveTag("fastpicker")
    if inst.components.workmultiplier then
        inst.components.workmultiplier:RemoveMultiplier(ACTIONS.CHOP, "season_spring")
        inst.components.workmultiplier:RemoveMultiplier(ACTIONS.MINE, "season_spring")
    end

    -- 移除事件监听 - 使用保存的函数引用
    if self.event_listeners then
        if self.event_listeners.working then
            inst:RemoveEventCallback("working", self.event_listeners.working, inst)
            self.event_listeners.working = nil
        end
        if self.event_listeners.finishedwork then
            inst:RemoveEventCallback("finishedwork", self.event_listeners.finishedwork, inst)
            self.event_listeners.finishedwork = nil
        end
        if self.event_listeners.picksomething then
            inst:RemoveEventCallback("picksomething", self.event_listeners.picksomething, inst)
            self.event_listeners.picksomething = nil
        end
        if self.event_listeners.harvestsomething then
            inst:RemoveEventCallback("harvestsomething", self.event_listeners.harvestsomething, inst)
            self.event_listeners.harvestsomething = nil
        end
        if self.event_listeners.onattackother then
            inst:RemoveEventCallback("onattackother", self.event_listeners.onattackother, inst)
            self.event_listeners.onattackother = nil
        end
    end
end

-- 播放季节切换特效
function SeasonEngraving:PlaySeasonChangeEffect()
    if not self.inst or not self.inst:IsValid() then return end
    
    local x, y, z = self.inst.Transform:GetWorldPosition()
    
    -- 播放光效 - 使用存在的特效prefab
    local fx = SpawnPrefab("impact")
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

            local color = colors[self.current_season] or {1, 1, 1, 1}
            fx.AnimState:SetMultColour(color[1], color[2], color[3], color[4])
        end
    end
    
    -- 播放音效 - 使用存在的音效文件
    if self.inst.SoundEmitter then
        -- 使用一个确实存在的音效，或者完全移除音效播放
        -- self.inst.SoundEmitter:PlaySound("dontstarve/wilson/pickup_reeds")
        -- 暂时注释掉音效播放，避免错误
    end
end

-- 更新角色色调提示
function SeasonEngraving:UpdateCharacterTint()
    if not self.inst or not self.inst.AnimState then return end
    
    -- 根据季节和模式调整角色色调
    local colors = {
        spring = {0.9, 1.0, 0.9, 1},
        summer = {1.0, 0.95, 0.85, 1},
        autumn = {1.0, 0.95, 0.9, 1},
        winter = {0.95, 0.95, 1.0, 1}
    }
    
    local color = colors[self.current_season] or {1, 1, 1, 1}
    
    -- 手动模式时色调更明显
    if self.mode == "manual" then
        for i = 1, 3 do
            color[i] = color[i] * 0.9 + 0.1 * (i == 1 and 1 or 0.8)
        end
    end
    
    self.inst.AnimState:SetMultColour(color[1], color[2], color[3], color[4])
end

-- 同步到客户端
function SeasonEngraving:SyncToClient()
    if not TheWorld.ismastersim then return end
    
    self.season_mode:set(self.mode == "manual" and 1 or 0)
    self.season_current:set(self.season_map[self.current_season] or 0)
    self.season_is_manual:set(self.mode == "manual")
end

-- 客户端事件处理
function SeasonEngraving:OnSeasonModeDirty()
    -- 客户端接收到模式变化
end

function SeasonEngraving:OnSeasonCurrentDirty()
    local season_id = self.season_current:value()
    self.current_season = self.season_reverse_map[season_id] or "spring"
    self:UpdateCharacterTint()
end

function SeasonEngraving:OnSeasonIsManualDirty()
    local is_manual = self.season_is_manual:value()
    self.mode = is_manual and "manual" or "auto"
    self:UpdateCharacterTint()
end

-- 获取当前季节状态信息
function SeasonEngraving:GetStatusString()
    local mode_str = self.mode == "auto" and "自动" or "手动"
    local season_names = {
        spring = "春",
        summer = "夏",
        autumn = "秋",
        winter = "冬"
    }
    local season_str = season_names[self.current_season] or "未知"

    -- 获取世界季节信息
    local world_season = self:GetWorldSeason()
    local world_season_str = season_names[world_season] or "未知"

    -- 基础状态信息
    local status = string.format("=== 季匠状态 ===\n季节刻印: %s (%s)\n世界季节: %s",
                                season_str, mode_str, world_season_str)

    -- 添加当前季节效果描述
    local effects = self:GetCurrentSeasonEffects()
    if effects and effects ~= "" then
        status = status .. "\n当前效果: " .. effects
    end

    -- 添加详细属性信息
    local attributes = self:GetDetailedAttributes()
    if attributes and attributes ~= "" then
        status = status .. "\n" .. attributes
    end

    return status
end

-- 获取当前季节效果描述
function SeasonEngraving:GetCurrentSeasonEffects()
    local effects = {
        spring = "防水+0.5，采集速度+50%，潮湿理智损失-50%",
        summer = "隔热+60，移速+20%，燃烧伤害-50%",
        autumn = "饥饿消耗-50%，采集作物100%双倍产出",
        winter = "保温+120，近战命中减速敌人"
    }
    return effects[self.current_season] or ""
end

-- 获取详细属性信息
function SeasonEngraving:GetDetailedAttributes()
    if not self.inst then return "" end

    local inst = self.inst
    local details = {}

    -- 温度相关
    if inst.components.temperature then
        local temp = inst.components.temperature
        local current_temp = temp:GetCurrent()
        local insulation = temp.inherentinsulation or 0
        table.insert(details, string.format("体温: %.1f°C (隔热: %d)", current_temp, insulation))
    end

    -- 移动速度
    if inst.components.locomotor then
        local speed = inst.components.locomotor:GetRunSpeed()
        table.insert(details, string.format("移速: %.2f", speed))
    end

    -- 饥饿速率
    if inst.components.hunger then
        local rate = inst.components.hunger.hungerrate
        table.insert(details, string.format("饥饿速率: %.3f/s", rate))
    end

    -- 防水性
    if inst.components.moisture then
        local waterproof = inst.components.moisture.waterproofness or 0
        local moisture = inst.components.moisture:GetMoisture()
        table.insert(details, string.format("防水: %.1f, 潮湿: %.1f", waterproof, moisture))
    end

    -- 工作效率
    if inst.components.workmultiplier then
        local chop_mult = inst.components.workmultiplier:GetMultiplier(ACTIONS.CHOP)
        local mine_mult = inst.components.workmultiplier:GetMultiplier(ACTIONS.MINE)
        local pick_mult = inst.components.workmultiplier:GetMultiplier(ACTIONS.PICK)
        if chop_mult > 1 or mine_mult > 1 or pick_mult > 1 then
            table.insert(details, string.format("工作效率: 砍%.1fx 挖%.1fx 采%.1fx", chop_mult, mine_mult, pick_mult))
        end
    end

    if #details > 0 then
        return "=== 详细属性 ===\n" .. table.concat(details, "\n")
    end

    return ""
end

-- 保存数据
function SeasonEngraving:OnSave()
    return {
        mode = self.mode,
        manual_season = self.manual_season,
        current_season = self.current_season,
        toggled_time = self.toggled_time,
        last_worldseason_hash = self.last_worldseason_hash
    }
end

-- 加载数据
function SeasonEngraving:OnLoad(data)
    if data then
        self.mode = data.mode or "auto"
        self.manual_season = data.manual_season
        self.current_season = data.current_season or "spring"
        self.toggled_time = data.toggled_time or 0
        self.last_worldseason_hash = data.last_worldseason_hash

        self:ApplySeasonEffects()
        self:SyncToClient()
    end
end

-- 测试秋季采集效果
function SeasonEngraving:TestAutumnHarvest()
    if self.current_season ~= "autumn" then
        print("请先切换到秋季模式: c_autumn()")
        return
    end

    print("=== 测试秋季双倍产出效果 ===")
    print("请采集浆果丛、草、树枝等，应该会看到：")
    print("1. 双倍物品直接进入背包")
    print("2. 橙色特效显示")
    print("3. 控制台输出'双倍产出'信息")
    print("4. 如果背包满了，额外物品会掉落在地上")
    print("注意：必须是季匠角色才有此效果")
end

-- 测试冬季攻击效果
function SeasonEngraving:TestWinterAttack()
    if self.current_season ~= "winter" then
        print("请先切换到冬季模式: c_winter()")
        return
    end

    print("=== 测试冬季攻击效果 ===")
    print("请攻击敌人，应该会看到：")
    print("1. 敌人移动速度明显变慢")
    print("2. 蓝色冰霜特效")
    print("3. 冰块破碎音效")
    print("4. 控制台输出减速信息")
end

-- 测试春季直接捡起效果
function SeasonEngraving:TestSpringPickup()
    if self.current_season ~= "spring" then
        print("请先切换到春季模式: c_spring()")
        return
    end

    print("=== 测试春季直接捡起效果 ===")
    print("请进行以下操作，物品应该直接进入背包：")
    print("1. 砍伐树木 - 木头和松果直接进背包")
    print("2. 挖掘石头 - 石头和燧石直接进背包")
    print("3. 采集浆果 - 浆果直接进背包")
    print("4. 听到拾取音效")
    print("5. 控制台输出'直接捡起'信息")
end

-- 测试夏季火焰抗性效果
function SeasonEngraving:TestSummerFireResist()
    if self.current_season ~= "summer" then
        print("请先切换到夏季模式: c_summer()")
        return
    end

    print("=== 测试夏季火焰抗性效果 ===")
    print("请进行以下测试：")
    print("1. 站在篝火旁边 - 火焰伤害应该减少50%")
    print("2. 被火焰攻击 - 伤害明显降低")
    print("3. 查看火焰伤害倍率：" .. (self.inst.components.health.fire_damage_scale or "未知"))
    print("4. 正常火焰伤害倍率应该是0.5")
end

-- 测试状态显示功能
function SeasonEngraving:TestStatusDisplay()
    print("=== 测试状态显示功能 ===")
    print("由于饥荒不支持右键检查自己，请使用以下方法查看状态：")
    print("")
    print("控制台命令：")
    print("- 输入 ShowSeasonStatus() 显示季节状态")
    print("- 这是推荐的方法")
    print("")
    print("显示内容包括：")
    print("- 当前季节刻印和模式")
    print("- 世界季节")
    print("- 当前生效的季节效果")
    print("- 详细的角色属性")
    print("")
    print("当前状态预览：")
    print(self:GetStatusString())
    print("")
    print("提示：")
    print("1. 确保你正在使用季匠角色")
    print("2. 按 ~ 打开控制台")
    print("3. 输入 ShowSeasonStatus() 并按回车")
    print("4. 如果命令不存在，请重新加载mod")
end

return SeasonEngraving
