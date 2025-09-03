-- 测试符印资源的图片显示
-- 在游戏中使用控制台命令加载此脚本：dofile("mods/SeasonWorkshop/test_season_seals.lua")

print("=== 符印资源图片显示测试 ===")

-- 测试生成所有符印
local function test_spawn_seals()
    local player = ThePlayer
    if not player then
        print("错误：找不到玩家")
        return
    end
    
    local seals = {"season_seal_spring", "season_seal_summer", "season_seal_autumn", "season_seal_winter"}
    
    for _, seal_name in ipairs(seals) do
        local seal = SpawnPrefab(seal_name)
        if seal then
            player.components.inventory:GiveItem(seal)
            print("成功生成并给予玩家：" .. seal_name)
        else
            print("错误：无法生成 " .. seal_name)
        end
    end
end

-- 测试地上掉落
local function test_drop_seals()
    local player = ThePlayer
    if not player then
        print("错误：找不到玩家")
        return
    end
    
    local seals = {"season_seal_spring", "season_seal_summer", "season_seal_autumn", "season_seal_winter"}
    local x, y, z = player.Transform:GetWorldPosition()
    
    for i, seal_name in ipairs(seals) do
        local seal = SpawnPrefab(seal_name)
        if seal then
            seal.Transform:SetPosition(x + i * 2, y, z)
            print("成功在地上生成：" .. seal_name)
        else
            print("错误：无法生成 " .. seal_name)
        end
    end
end

-- 执行测试
print("1. 测试生成符印到背包...")
test_spawn_seals()

print("2. 测试在地上生成符印...")
test_drop_seals()

print("=== 测试完成 ===")
print("请检查：")
print("- 背包中的符印是否显示正确的图片")
print("- 地上的符印是否显示正确的图片（现在使用了复制的动画文件）")
print("- 制作栏中的符印配方是否显示正确的图片（现在使用通用atlas）")
print("")
print("修改内容：")
print("1. 复制了优秀mod模板的动画文件 gourd.zip")
print("2. 使用了 RegisterInventoryItemAtlas 注册制作栏图片")
print("3. 添加了所有必要的Assets声明")
print("4. 修改了AnimState设置：Bank='gourd', Build='season_seal_xxx'")
print("5. 这应该能解决制作栏和地上显示的问题")
