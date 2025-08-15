PrefabFiles = {
	"esctemplate",  --人物代码文件
	"esctemplate_none",  --人物皮肤
}

-- 加载组件
GLOBAL.require("components/season_engraving")
---对比老版本 主要是增加了names图片 人物检查图标 还有人物的手臂修复（增加了上臂）
--人物动画里面有个SWAP_ICON 里面的图片是在检查时候人物头像那里显示用的


----2019.05.08 修复了 人物大图显示错误和检查图标显示错误
--2020.05.31  新加人物选人界面的属性显示信息
Assets = {
    Asset( "IMAGE", "images/saveslot_portraits/esctemplate.tex" ), --存档图片
    Asset( "ATLAS", "images/saveslot_portraits/esctemplate.xml" ),

    Asset( "IMAGE", "images/selectscreen_portraits/esctemplate.tex" ), --单机选人界面
    Asset( "ATLAS", "images/selectscreen_portraits/esctemplate.xml" ),
	
    Asset( "IMAGE", "images/selectscreen_portraits/esctemplate_silho.tex" ), --单机未解锁界面
    Asset( "ATLAS", "images/selectscreen_portraits/esctemplate_silho.xml" ),

    Asset( "IMAGE", "bigportraits/esctemplate.tex" ), --人物大图（方形的那个）
    Asset( "ATLAS", "bigportraits/esctemplate.xml" ),
	
	Asset( "IMAGE", "images/map_icons/esctemplate.tex" ), --小地图
	Asset( "ATLAS", "images/map_icons/esctemplate.xml" ),
	
	Asset( "IMAGE", "images/avatars/avatar_esctemplate.tex" ), --tab键人物列表显示的头像
    Asset( "ATLAS", "images/avatars/avatar_esctemplate.xml" ),
	
	Asset( "IMAGE", "images/avatars/avatar_ghost_esctemplate.tex" ),--tab键人物列表显示的头像（死亡）
    Asset( "ATLAS", "images/avatars/avatar_ghost_esctemplate.xml" ),
	
	Asset( "IMAGE", "images/avatars/self_inspect_esctemplate.tex" ), --人物检查按钮的图片
    Asset( "ATLAS", "images/avatars/self_inspect_esctemplate.xml" ),
	
	Asset( "IMAGE", "images/names_esctemplate.tex" ),  --人物名字
    Asset( "ATLAS", "images/names_esctemplate.xml" ),
	
    Asset( "IMAGE", "bigportraits/esctemplate_none.tex" ),  --人物大图（椭圆的那个）
    Asset( "ATLAS", "bigportraits/esctemplate_none.xml" ),

--[[---注意事项
1、目前官方自从熔炉之后人物的界面显示用的都是那个椭圆的图
2、官方人物目前的图片跟名字是分开的 
3、names_esctemplate 和 esctemplate_none 这两个文件需要特别注意！！！
这两文件每一次重新转换之后！需要到对应的xml里面改对应的名字 否则游戏里面无法显示
具体为：
降names_esctemplatxml 里面的 Element name="esctemplate.tex" （也就是去掉names——）
将esctemplate_none.xml 里面的 Element name="esctemplate_none_oval" 也就是后面要加  _oval
（注意看修改的名字！不是两个都需要修改）
	]]
}

local require = GLOBAL.require
local STRINGS = GLOBAL.STRINGS

GLOBAL.PREFAB_SKINS["esctemplate"] = {   --修复人物大图显示
	"esctemplate_none",
}

-- The character select screen lines  --人物选人界面的描述
STRINGS.CHARACTER_TITLES.esctemplate = "季匠"
STRINGS.CHARACTER_NAMES.esctemplate = "季匠"
STRINGS.CHARACTER_DESCRIPTIONS.esctemplate = "*掌握四季之力的工匠\n*可切换季节刻印获得不同效果\n*秋季采集双倍产出，春季直接捡起"
STRINGS.CHARACTER_QUOTES.esctemplate = "\"四季轮回，万物有序。\""

-- Custom speech strings  ----人物语言文件  可以进去自定义
STRINGS.CHARACTERS.ESCTEMPLATE = require "speech_esctemplate"

-- The character's name as appears in-game  --人物在游戏里面的名字
STRINGS.NAMES.ESCTEMPLATE = "季匠"
STRINGS.SKIN_NAMES.esctemplate_none = "季匠"  --检查界面显示的名字

AddMinimapAtlas("images/map_icons/esctemplate.xml")  --增加小地图图标

--增加人物到mod人物列表的里面 性别为中性（MALE, FEMALE, ROBOT, NEUTRAL, and PLURAL）
AddModCharacter("esctemplate", "NEUTRAL")

-- 季匠数值配置
TUNING.ESCTEMPLATE_HEALTH = 150
TUNING.ESCTEMPLATE_HUNGER = 150
TUNING.ESCTEMPLATE_SANITY = 200

-- 季节工坊相关数值配置
TUNING.SEASON_BLADE_DAMAGE = 34
TUNING.SEASON_BLADE_USES = 150
TUNING.CLIMATE_CLOAK_HEAT = 90
TUNING.CLIMATE_CLOAK_COLD = 150
TUNING.SEASON_CORE_SHARDS = 4
TUNING.SEASON_EVENT_MIN_DAYS = 8
TUNING.SEASON_EVENT_MAX_DAYS = 12
TUNING.SEASON_BOSS_HP = 8000
TUNING.SEASON_BOSS_COOLDOWN_DAYS = 5
TUNING.SEASON_BOSS_SHIELD_ABSORB = 0.8
TUNING.SEASON_BLADE_STACKS_MAX = 3
TUNING.SEASON_BLADE_STACK_WINDOW = 8
TUNING.SEASON_BLADE_BURST_CD = 3

--选人界面人物三维显示
TUNING.ESCTEMPLATE_HEALTH = 150
TUNING.ESCTEMPLATE_HUNGER = 150
TUNING.ESCTEMPLATE_SANITY = 200

--生存几率
STRINGS.CHARACTER_SURVIVABILITY.esctemplate = "掌握四季之力，适应万物变迁"

--选人界面初始物品显示 - 季匠初始装备
TUNING.GAMEMODE_STARTING_ITEMS.DEFAULT.ESCTEMPLATE = {"spear"}

-- 季节工坊相关字符串定义
STRINGS.SW = STRINGS.SW or {}

-- 季节刻印相关
STRINGS.SW.SEASON_ENGRAVING = {
    SPRING = "春之刻印",
    SUMMER = "夏之刻印",
    AUTUMN = "秋之刻印",
    WINTER = "冬之刻印",
    AUTO = "自动模式",
    MANUAL = "手动模式",
}

-- 季节效果描述
STRINGS.SW.SEASON_EFFECTS = {
    SPRING = "防水+0.5，直接捡起掉落物，潮湿理智损失-50%",
    SUMMER = "隔热+60，移速+20%，燃烧伤害-50%",
    AUTUMN = "饥饿消耗-50%，采集作物100%双倍产出",
    WINTER = "保温+120，近战命中减速敌人",
}

-- 调试命令提示
STRINGS.SW.DEBUG = {
    SEASON_SET = "季节刻印已切换至: ",
    INVALID_SEASON = "无效的季节类型",
    ONLY_SEASON_CRAFTER = "只有季匠可以使用此功能",
}

-- 控制台调试命令 (仅开发环境或管理员可用)
local function AddSeasonWorkshopDebugCommands()
    -- 检查是否为开发环境或管理员
    local function IsDebugEnabled()
        return GLOBAL.CHEATS_ENABLED or (GLOBAL.ThePlayer and GLOBAL.ThePlayer.Network and GLOBAL.ThePlayer.Network:IsServerAdmin())
    end

    -- 设置季节刻印
    local function c_season_set(season, mode)
        if not IsDebugEnabled() then
            print("调试命令仅在开发环境或管理员模式下可用")
            return
        end

        local player = GLOBAL.ThePlayer or GLOBAL.AllPlayers[1]
        if not player then
            print("未找到玩家")
            return
        end

        if not player:HasTag("season_crafter") then
            print(STRINGS.SW.DEBUG.ONLY_SEASON_CRAFTER)
            return
        end

        if not player.components.season_engraving then
            print("玩家没有季节刻印组件")
            return
        end

        local valid_seasons = {"spring", "summer", "autumn", "winter"}
        local valid_modes = {"auto", "manual"}

        -- 验证季节参数
        local function contains(t, val)
            for _, v in ipairs(t) do
                if v == val then return true end
            end
            return false
        end

        if season and not contains(valid_seasons, season) then
            print(STRINGS.SW.DEBUG.INVALID_SEASON .. ": " .. tostring(season))
            print("有效季节: spring, summer, autumn, winter")
            return
        end

        -- 验证模式参数
        if mode and not contains(valid_modes, mode) then
            print("无效的模式: " .. tostring(mode))
            print("有效模式: auto, manual")
            return
        end

        -- 设置模式
        if mode then
            player.components.season_engraving:SetMode(mode)
        end

        -- 设置季节
        if season then
            if mode == "manual" or player.components.season_engraving.mode == "manual" then
                player.components.season_engraving:SetManualSeason(season)
            else
                player.components.season_engraving:SetMode("manual")
                player.components.season_engraving:SetManualSeason(season)
            end
        end

        print(STRINGS.SW.DEBUG.SEASON_SET .. player.components.season_engraving:GetStatusString())
    end

    -- 显示季节状态
    local function ShowSeasonStatus()
        local player = GLOBAL.ThePlayer or GLOBAL.AllPlayers[1]
        if not player then
            print("未找到玩家")
            return
        end

        if not player:HasTag("season_crafter") then
            print(STRINGS.SW.DEBUG.ONLY_SEASON_CRAFTER)
            return
        end

        if not player.components.season_engraving then
            print("玩家没有季节刻印组件")
            return
        end

        local status = player.components.season_engraving:GetStatusString()
        local world_season = player.components.season_engraving:GetWorldSeason()

        print("=== 季匠状态 ===")
        print("当前状态: " .. status)
        print("世界季节: " .. world_season)
        print("刻印模式: " .. player.components.season_engraving.mode)
        print("生效季节: " .. player.components.season_engraving.current_season)

        if player.components.season_engraving.mode == "manual" then
            print("手动季节: " .. (player.components.season_engraving.manual_season or "无"))
        end

        -- 显示季节效果
        local effects = STRINGS.SW.SEASON_EFFECTS[string.upper(player.components.season_engraving.current_season)]
        if effects then
            print("当前效果: " .. effects)
        end
    end

    -- 快速切换到指定季节
    local function c_spring() c_season_set("spring", "manual") end
    local function c_summer() c_season_set("summer", "manual") end
    local function c_autumn() c_season_set("autumn", "manual") end
    local function c_winter() c_season_set("winter", "manual") end
    local function c_auto() c_season_set(nil, "auto") end

    -- 测试季节效果
    local function c_test_season_effects()
        if not IsDebugEnabled() then
            print("调试命令仅在开发环境或管理员模式下可用")
            return
        end

        local player = GLOBAL.ThePlayer or GLOBAL.AllPlayers[1]
        if not player or not player:HasTag("season_crafter") then
            print("需要季匠角色")
            return
        end

        print("=== 测试季节效果 ===")
        local seasons = {"spring", "summer", "autumn", "winter"}

        for _, season in ipairs(seasons) do
            c_season_set(season, "manual")
            print(season .. " 效果已应用")

            -- 等待一帧让效果生效
            player:DoTaskInTime(0.1, function()
                local effects = STRINGS.SW.SEASON_EFFECTS[string.upper(season)]
                if effects then
                    print("  " .. effects)
                end
            end)
        end

        -- 最后恢复自动模式
        player:DoTaskInTime(2, function()
            c_auto()
            print("已恢复自动模式")
        end)
    end

    -- 查看角色详细属性
    local function c_show_attributes()
        if not IsDebugEnabled() then
            print("调试命令仅在开发环境或管理员模式下可用")
            return
        end

        local player = GLOBAL.ThePlayer or GLOBAL.AllPlayers[1]
        if not player then
            print("错误: 未找到玩家")
            return
        end

        print("=== 角色详细属性 ===")

        -- 基础属性
        if player.components.health then
            local health = player.components.health
            print(string.format("生命值: %d/%d (%.1f%%)",
                  health.currenthealth, health.maxhealth, health:GetPercent() * 100))
        end

        if player.components.hunger then
            local hunger = player.components.hunger
            print(string.format("饥饿值: %d/%d (%.1f%%), 速率: %.3f/s",
                  hunger.current, hunger.max, hunger:GetPercent() * 100, hunger.hungerrate))
        end

        if player.components.sanity then
            local sanity = player.components.sanity
            print(string.format("理智值: %d/%d (%.1f%%)",
                  sanity.current, sanity.max, sanity:GetPercent() * 100))
        end

        -- 温度和环境
        if player.components.temperature then
            local temp = player.components.temperature
            print(string.format("体温: %.1f°C, 隔热: %d",
                  temp:GetCurrent(), temp.inherentinsulation or 0))
        end

        if player.components.moisture then
            local moisture = player.components.moisture
            print(string.format("潮湿度: %.1f/%.1f, 防水: %.1f",
                  moisture:GetMoisture(), moisture.maxMoisture, moisture.waterproofness or 0))
        end

        -- 移动和工作
        if player.components.locomotor then
            local locomotor = player.components.locomotor
            print(string.format("移动速度: 走%.2f 跑%.2f",
                  locomotor:GetWalkSpeed(), locomotor:GetRunSpeed()))
        end

        if player.components.workmultiplier then
            local wm = player.components.workmultiplier
            local chop = wm:GetMultiplier(ACTIONS.CHOP)
            local mine = wm:GetMultiplier(ACTIONS.MINE)
            local pick = wm:GetMultiplier(ACTIONS.PICK)
            print(string.format("工作效率: 砍伐%.1fx 挖掘%.1fx 采集%.1fx", chop, mine, pick))
        end

        -- 季节刻印状态
        if player.components.season_engraving then
            print("\n" .. player.components.season_engraving:GetStatusString())
        end

        print("=== 属性查看完成 ===")
    end

    -- 测试秋季采集效果
    local function c_test_autumn()
        local player = GLOBAL.ThePlayer or GLOBAL.AllPlayers[1]
        if not player then
            print("未找到玩家")
            return
        end

        if not player:HasTag("season_crafter") then
            print(STRINGS.SW.DEBUG.ONLY_SEASON_CRAFTER)
            return
        end

        if player.components.season_engraving then
            player.components.season_engraving:TestAutumnHarvest()
        else
            print("错误：玩家没有season_engraving组件")
        end
    end

    -- 测试冬季攻击效果
    local function c_test_winter()
        local player = GLOBAL.ThePlayer or GLOBAL.AllPlayers[1]
        if not player then
            print("未找到玩家")
            return
        end

        if not player:HasTag("season_crafter") then
            print(STRINGS.SW.DEBUG.ONLY_SEASON_CRAFTER)
            return
        end

        if player.components.season_engraving then
            player.components.season_engraving:TestWinterAttack()
        else
            print("错误：玩家没有season_engraving组件")
        end
    end

    -- 测试春季直接捡起效果
    local function c_test_spring()
        local player = GLOBAL.ThePlayer or GLOBAL.AllPlayers[1]
        if not player then
            print("未找到玩家")
            return
        end

        if not player:HasTag("season_crafter") then
            print(STRINGS.SW.DEBUG.ONLY_SEASON_CRAFTER)
            return
        end

        if player.components.season_engraving then
            player.components.season_engraving:TestSpringPickup()
        else
            print("错误：玩家没有season_engraving组件")
        end
    end

    -- 测试夏季火焰抗性效果
    local function c_test_summer()
        local player = GLOBAL.ThePlayer or GLOBAL.AllPlayers[1]
        if not player then
            print("未找到玩家")
            return
        end

        if not player:HasTag("season_crafter") then
            print(STRINGS.SW.DEBUG.ONLY_SEASON_CRAFTER)
            return
        end

        if player.components.season_engraving then
            player.components.season_engraving:TestSummerFireResist()
        else
            print("错误：玩家没有season_engraving组件")
        end
    end

    -- 测试状态显示功能
    local function c_test_status()
        local player = GLOBAL.ThePlayer or GLOBAL.AllPlayers[1]
        if not player then
            print("未找到玩家")
            return
        end

        if not player:HasTag("season_crafter") then
            print(STRINGS.SW.DEBUG.ONLY_SEASON_CRAFTER)
            return
        end

        if player.components.season_engraving then
            player.components.season_engraving:TestStatusDisplay()
        else
            print("错误：玩家没有season_engraving组件")
        end
    end

    -- 将所有调试函数赋值给全局变量
    -- 在饥荒mod环境中，使用GLOBAL.rawget和GLOBAL.rawset来设置全局变量
    GLOBAL.rawset(GLOBAL, "c_season_set", c_season_set)
    GLOBAL.rawset(GLOBAL, "ShowSeasonStatus", ShowSeasonStatus)
    GLOBAL.rawset(GLOBAL, "c_spring", c_spring)
    GLOBAL.rawset(GLOBAL, "c_summer", c_summer)
    GLOBAL.rawset(GLOBAL, "c_autumn", c_autumn)
    GLOBAL.rawset(GLOBAL, "c_winter", c_winter)
    GLOBAL.rawset(GLOBAL, "c_auto", c_auto)
    GLOBAL.rawset(GLOBAL, "c_test_season_effects", c_test_season_effects)
    GLOBAL.rawset(GLOBAL, "c_show_attributes", c_show_attributes)
    GLOBAL.rawset(GLOBAL, "c_test_spring", c_test_spring)
    GLOBAL.rawset(GLOBAL, "c_test_summer", c_test_summer)
    GLOBAL.rawset(GLOBAL, "c_test_autumn", c_test_autumn)
    GLOBAL.rawset(GLOBAL, "c_test_winter", c_test_winter)
    GLOBAL.rawset(GLOBAL, "c_test_status", c_test_status)

    print("四季工坊调试命令已加载:")
    print("  c_season_set(season, mode) - 设置季节刻印")
    print("  ShowSeasonStatus() - 显示季节状态")
    print("  c_spring/c_summer/c_autumn/c_winter - 快速切换季节")
    print("  c_auto - 切换到自动模式")
    print("  c_test_season_effects - 测试所有季节效果")
    print("  c_show_attributes - 查看角色详细属性")
    print("  c_test_spring - 测试春季直接捡起效果")
    print("  c_test_summer - 测试夏季火焰抗性效果")
    print("  c_test_autumn - 测试秋季采集效果")
    print("  c_test_winter - 测试冬季攻击效果")
    print("  c_test_status - 测试状态显示功能 (Shift+Tab)")
end

-- 在mod加载时添加调试命令
AddSeasonWorkshopDebugCommands()

-- 加载测试脚本
modimport("test_strict_fix.lua")
modimport("test_pcall_fix.lua")
modimport("test_season_effects.lua")
modimport("test_inspect_fix.lua")
modimport("test_global_fix.lua")

--[[如果你的初始物品是mod物品需要定义mod物品的图片路径 比如物品是 abc

TUNING.STARTING_ITEM_IMAGE_OVERRIDE["abc"] = {
	atlas = "images/inventoryimages/abc.xml",
	image = "abc.tex",
}

]]

