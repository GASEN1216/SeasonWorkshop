
name = "四季工坊 (Season Workshop)"  ---mod名字
description = "围绕季节切换带来玩法变化，提供新角色季匠及季节装备。复用原版贴图，服务端权威计算，支持多人协作。"  --mod描述
author = "Dragon Wolf Leo" --作者
version = "2.0.0" -- mod版本 上传mod需要两次的版本不一样

forumthread = ""

api_version = 10 --api版本

dst_compatible = true --兼容联机

dont_starve_compatible = false --不兼容原版
reign_of_giants_compatible = false --不兼容巨人DLC

all_clients_require_mod = true --所有人mod

icon_atlas = "modicon.xml" --mod图标
icon = "modicon.tex"

server_filter_tags = {  --服务器标签
"character",
"season",
"boss",
"equipment",
}

-- Mod配置选项
configuration_options = {
    {
        name = "boss_hp_multiplier",
        label = "Boss血量倍率",
        options = {
            {description = "低 (0.8x)", data = 0.8},
            {description = "默认 (1.0x)", data = 1.0},
            {description = "高 (1.2x)", data = 1.2},
            {description = "极高 (1.5x)", data = 1.5},
        },
        default = 1.0,
    },
    {
        name = "boss_shield_absorb",
        label = "Boss护盾减免",
        options = {
            {description = "60%", data = 0.6},
            {description = "70%", data = 0.7},
            {description = "80% (默认)", data = 0.8},
            {description = "90%", data = 0.9},
        },
        default = 0.8,
    },
    {
        name = "seasonal_gust_frequency",
        label = "季风乱流频率",
        options = {
            {description = "每季1次", data = 1},
            {description = "每季2次 (默认)", data = 2},
            {description = "每季3次", data = 3},
        },
        default = 2,
    },
    {
        name = "equipment_strength",
        label = "装备强度",
        options = {
            {description = "低 (0.7x)", data = 0.7},
            {description = "中 (1.0x 默认)", data = 1.0},
            {description = "高 (1.3x)", data = 1.3},
        },
        default = 1.0,
    },
    {
        name = "enable_invasions",
        label = "启用Boss入侵",
        options = {
            {description = "开启 (默认)", data = true},
            {description = "关闭", data = false},
        },
        default = true,
    },
    {
        name = "vfx_intensity",
        label = "视觉效果强度",
        options = {
            {description = "低", data = "low"},
            {description = "中 (默认)", data = "medium"},
            {description = "高", data = "high"},
        },
        default = "medium",
    },
}