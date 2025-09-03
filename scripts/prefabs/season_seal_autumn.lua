local assets = {
    Asset("ANIM", "anim/season_seal_autumn.zip"),
    Asset("ATLAS", "images/inventoryimages/season_seal_autumn.xml"),
    Asset("IMAGE", "images/inventoryimages/season_seal_autumn.tex"),
    Asset("ATLAS", "images/map_icons/season_seal_autumn.xml"),
    Asset("IMAGE", "images/map_icons/season_seal_autumn.tex"),
}

local function CanUse(user)
    return user ~= nil and user:HasTag("season_crafter") and user.components and user.components.season_engraving
end

local function OnUse(inst, user)
    if not CanUse(user) then
        if user and user.components.talker then
            user.components.talker:Say("只有季匠可以使用季节符印！")
        end
        return
    end
    if not TheWorld.ismastersim then
        return
    end

    -- 季匠使用时的台词
    if user.components.talker ~= nil then
        local autumn_quotes = {
            "秋高气爽，硕果累累！",
            "金秋时节，收获满满！",
            "秋风萧瑟，别有韵味！",
            "感受秋天的丰收吧！",
            "秋意浓浓，心境悠然！"
        }
        local quote = autumn_quotes[math.random(#autumn_quotes)]
        user.components.talker:Say(quote, 3, false)
    end

    local comp = user.components.season_engraving
    comp:SetMode("manual")
    comp:SetManualSeason("autumn")
    comp:PlaySeasonChangeEffect()

    if inst.components.stackable and inst.components.stackable:StackSize() > 1 then
        inst.components.stackable:Get():Remove()
    else
        inst:Remove()
    end
end

local function fn()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddNetwork()

    MakeInventoryPhysics(inst)
    MakeInventoryFloatable(inst)

    -- 设置动画和显示（使用复制的gourd动画）
    inst.AnimState:SetBank("gourd")
    inst.AnimState:SetBuild("season_seal_autumn")
    inst.AnimState:PlayAnimation("idle")

    -- 添加地图图标（暂时注释掉，专注于解决主要问题）
    -- inst.entity:AddMiniMapEntity()
    -- inst.MiniMapEntity:SetIcon("season_seal_autumn.tex")

    inst:AddTag("season_seal")

    inst.entity:SetPristine()

    -- 客户端需要组件以显示动作
    inst:AddComponent("useableitem")

    if not TheWorld.ismastersim then
        return inst
    end

    -- 服务器端设置
    inst.components.useableitem.CanInteract = function(_, doer)
        return doer ~= nil and doer:HasTag("season_crafter")
    end
    inst.components.useableitem:SetOnUseFn(OnUse)

    inst:AddComponent("inventoryitem")
    inst.components.inventoryitem.imagename = "season_seal_autumn"
    inst.components.inventoryitem.atlasname = "images/inventoryimages/season_seal_autumn.xml"

    inst:AddComponent("stackable")
    inst.components.stackable.maxsize = TUNING.STACK_SIZE_SMALLITEM

    inst:AddComponent("inspectable")

    return inst
end

return Prefab("season_seal_autumn", fn, assets)
