# 季节工坊（Season Workshop）设计文档 — v2.0（MVP）

> 在 v0.1 的基础上，补齐**存档/网络/分片职责**、**叠层与冷却的硬性定义**、**配方与角色限定**、**边界条件与反滥用**、**测试与发布配套**等上线必需内容，使文档可直接驱动落地实现。

---

## 0. 背景与目标

* **主题**：四季工坊（Seasonal Tech）。
* **目标**：围绕“季节切换”带来玩法变化，提供 1 名新角色 + 少量季节装备 + 1 个机制导向 Boss + 一个小型世界事件。
* **贴图约束**：全部复用原版贴图，进行改色（色相/饱和度/明度），不新增复杂动画。
* **联机定位**：多人可协作，但 MVP 以 1 名新角色可独立体验为基线；**服务端权威计算**，客户端仅渲染特效与提示。

---

## 1. 范围与不做清单

### 1.1 本期范围

* **新角色**：季匠（Season Crafter）
* **装备**：季节之刃、气候披风
* **建筑**：季工坊台（Season Workbench）、季祭坛（Season Altar）
* **世界事件**：季风乱流（Seasonal Gust）+ 季节宝珠/碎片/季芯
* **Boss**：季冠树守（Season Crown Warden，机制导向）

### 1.2 不做

* 新 UI 系统、复杂背包系统、全新怪物生态线（留到后续版本）
* 大型地形生成改动

---

## 2. 角色：季匠（Season Crafter）

### 2.1 基础属性

* 生命：150；饥饿：150（速率 1.0x）；理智：200。
* 战斗：无直接伤害加成，依赖季节被动与季节装备。

### 2.2 被动：季节刻印（Season Engraving）

* **模式**：

  * 自动：默认跟随世界季节自动切换。
  * 手动：使用“季节符印”在当前世界季节内切换到任意季节。
  * 智能重置：世界季节变化时自动清除手动设置，重新跟随世界季节。
* **切换表现**：轻量 VFX（改色 `staff_castinglight`）与 SFX；角色颜色轻微调整（手动时更明显）。
* **季节效果**：

  * **春**：`waterproofness +0.5`；采集/采矿/砍伐开始即直接完成；潮湿状态下理智损失 -50%。
  * **夏**：`insulation_heat +60`；移速 +20%；燃烧/灼烧伤害 -50%。
  * **秋**：饥饿消耗 -50%；所有 `pickable/harvestable` 目标双倍产出（服务端判定，背包直给/地面兜底）。
  * **冬**：`insulation_cold +120`；近战命中 -20% 移速 4s（Boss：-15%/3s）。

### 2.3 季节符印（Season Seal）

* 消耗品（四季变体），仅季匠可用；右键立即切换刻印；配方：`papyrus x1 + 对应碎片 x2`（在季工坊台）。

### 2.4 季节状态查看

* 角色检查交互；控制台 `ShowSeasonStatus()`；角色色调提示。

> **实现**：玩家组件 `season_engraving`（服务端计算，`tags/externalspeedmult/insulation` 设置；近战减速由 `seasonal_debuff` 实现，netvars 同步）。

---

## 3. 装备

### 3.1 季节之刃（Season Blade）

* 类型：近战（复用 spear build 改色）；基础伤害 34；耐久 150 次。
* **四季附加效果（OnHit 服务端判定持有者刻印）**：

  * 春：对潮湿目标 +25% 伤害。
  * 夏：命中附带**热灼 DoT**（3/秒 ×2s；Boss 2/秒 ×2s；**不会点燃**建筑）。
  * 秋：命中 15% 概率返还 1 点耐久（有提示，耐久上限不变）。
  * 冬：命中附 1 层小幅减速（与角色被动**取最大值**，上限 50%）。
* **连击叠层与爆发**：

  * 同一目标连续命中获得“季势”层数（8s 内刷新，换目标清零）。
  * 达 3 层触发“小型季节爆发”，清空层数并进入 3s 冷却（冷却中仍可叠层，但不触发）。
  * 爆发效果：

    * 春：半径 3 格电链 50（Boss 30），最多跳 2 次 + 轻度湿身。
    * 夏：半径 3 格热浪 25 + 灼烧（5/0.5s ×3s；Boss仅伤害）。
    * 秋：对目标 25（Boss 15）+ 持有者 **饥饿 +2 / 理智 +3**。
    * 冬：半径 2 格 -20% 移速 2s（Boss 10%/1.5s）+ 冰伤 20。
* **Boss 破盾协同**：与季节刻印/符印联动，见 §6。

### 3.2 气候披风（Climate Cloak）

* 身体装备（复用 trunkvest 改色），不衰减，随季节动态调参：

  * 春：`waterproofness +0.4`
  * 夏：`insulation_heat +90`
  * 秋：饥饿 -5%（与角色被动相乘：0.95×0.5≈0.475）
  * 冬：`insulation_cold +150`

---

## 4. 建筑与制作

### 4.1 季工坊台（Season Workbench）

* 用途：新科技站；解锁季节装备与材料配方。
* 合成：木板 x4、石砖 x2、齿轮 x1。
* **科技**：自定义 **SEASONAL=1**（独立于原科技）。

### 4.2 季祭坛（Season Altar）

* 用途：召唤 Boss、选择初始弱点季节。
* 合成：石砖 x6、月石 x4、季芯 x2。
* 交互：放入四季“季芯”激活并生成 Boss；最后放入芯决定初始弱点；击败后冷却 5 天（可配）。

### 4.3 材料体系

* **季节碎片 → 季芯（Season Core）**：四季碎片合成通用或专属季芯。
* **季节炸符（Season Sigil）**：由专属季芯制作，Boss 破盾道具（地面小圈 2s）。

---

## 5. 世界事件：季风乱流（Seasonal Gust）

* 触发：默认每季 2 次；间隔 8~~12 天；持续 0.5~~1 天（可配）。
* 现象：轻度变色滤镜；玩家附近生成 3\~5 个**季节宝珠**（当季颜色）。
* 交互：靠近吸收→获得当季**季节碎片**；四季碎片可合成 **季芯**。
* 实现：`seasonal_gust_manager`（Master 调度；宝珠为简易 pickup，FX 复用 `staff_castinglight` 改色）。

---

## 6. Boss：季冠树守（Season Crown Warden）

### 6.1 概念与外观

* 外观：复用 `leif` 动作与体型，四季光环 VFX；护盾时整体偏蓝色调。

### 6.2 数值（默认，可随配置缩放）

* 生命 8000；护甲：护盾外按正常伤害，护盾内**额外减免 80%**；普攻 75；季节技能 30\~50。
* 掉落：季芯 x2 + 当季食材/饰品蓝图若干（后续扩充）。

### 6.3 机制核心：四季护冠与弱点

* 四阶段（每损失 25% 生命切阶段），阶段主题在 春/夏/秋/冬 轮换或随机。
* **护冠效果**：未破盾前额外 80% 伤害减免 + 部分异常免疫。
* **破盾（任一）**：

  1. 对应季节**炸符**在脚下生效（2s 圈）；
  2. **季节之刃**持有者刻印与当前阶段匹配，8s 内**连续 3 次命中**自动破盾（与符印联动）。
* 破盾后：阶段内减免消失，额外对季节效果更弱（易受控）；进入下一阶段时护冠重置。

### 6.4 季节行为示例

* 春：雷鸣号令（延时预警圈 → 电击伤害 + 湿身），地面藤蔓陷阱（踩中 -30% 移速 3s）。
* 夏：灼热波（小范围 DoT，不蔓延点燃），短时移速 +10%。
* 秋：落叶旋风（追逐 3s，命中击退），掉落“秋实”（拾取回理智）。
* 冬：锥形寒息（缓速 + 体温下降），地面冰斑（滑步）。

### 6.5 野外入侵（赛季挑战）

* 每季**随机两次**在**随机玩家**附近入侵（避开基地密集区/洞口）。
* 入侵体：血量为常规 40%，掉落 50%（均可配）；预警 5s；战斗半径 30 格，越界返回回血至开场血量 50%。
* 与祭坛独立计数：祭坛=完整体，入侵=巡猎挑战。

---

## 7. 配方与数值（TUNING）

```lua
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
TUNING.SEASON_BLADE_BURST_DMG_SPRING = 50
TUNING.SEASON_BLADE_BURST_DMG_SPRING_BOSS = 30
TUNING.SEASON_BLADE_BURST_DMG_SUMMER = 25
TUNING.SEASON_BLADE_BURST_DMG_AUTUMN = 25
TUNING.SEASON_BLADE_BURST_DMG_AUTUMN_BOSS = 15
TUNING.SEASON_BLADE_BURST_DMG_WINTER = 20
TUNING.SEASON_WARDEN_INVASIONS_PER_SEASON = 2
TUNING.SEASON_WARDEN_INVASION_RESPAWN_DAYS = 2
TUNING.SEASON_WARDEN_INVASION_HP_MUL = 0.4
TUNING.SEASON_WARDEN_INVASION_LOOT_MUL = 0.5
TUNING.SEASON_WARDEN_BATTLE_RADIUS = 30
TUNING.SEASON_WARDEN_INVASION_WARN_SECS = 5
```

**配方（Season Workbench 下）**：

* 季节之刃：`twigs x2 + houndstooth x1 + season_core x1`
* 气候披风：

  * 主配方：`beefalowool x4 + silk x4 + season_core x1`
  * 备选：`beefalowool x4 + manrabbit_tail x4 + season_core x1`
* 季芯合成：

  * 通用季芯：四季碎片各 1
  * 专属季芯：同季碎片 ×4
* 季节炸符：`cutstone x1 + nitre x1 + 专属季芯 x1`
* 季节符印：`papyrus x1 + 对应碎片 x2`

---

## 8. 配置项（Mod Config）

### 8.1 Boss相关

* **Boss 血量倍率**：0.8/1.0（默认）/1.2/1.5
* **护盾减免**：60/70/80（默认）/90%（被减免伤害按比例回血，可开/关该回流）

### 8.2 事件与建筑

* **祭坛冷却**：3/5（默认）/7 天
* **季风乱流频率**：每季 1/2（默认）/3 次；**持续**：6/12（默认）/24 小时

### 8.3 装备强度

* **季节之刃特效强度**：低/中（默认）/高（0.7x/1.0x/1.3x）
* **气候披风强度**：低/中（默认）/高（同倍率）
* **叠层爆发强度**：0.8x/1.0x（默认）/1.2x

### 8.4 入侵

* **启用入侵**：开（默认）/关；**HP 倍率**：0.3/0.4（默认）/0.5；**掉落倍率**：0.5（默认）/0.75/1.0；**次数/季**：1/2（默认）/3；**重试间隔**：1/2（默认）/3 天。

### 8.5 视觉强度

* **爆盾/爆发 VFX 强度**：低/中（默认）/高（透明度 0.4/0.7/0.9；缩放 1.0/1.2/1.8；音量 0.3/0.6/1.0）。

---

## 9. 贴图与特效复用

* **贴图**：

  * 武器：`spear` 改色；披风：`trunkvest`；工坊：`researchlab2`；祭坛：`moonbase`；Boss：`leif`（护盾时蓝调）；宝珠/符印/炸符/碎片/季芯：`stafflight/trinket_6/nightmarefuel/gears` 改色。
* **统一季节色**（RGB）：春 `(0.5,1.0,0.5)`；夏 `(1.0,0.6,0.2)`；秋 `(0.8,0.5,0.2)`；冬 `(0.6,0.8,1.0)`。
* **核心特效**：`staff_castinglight` 为 90% 基础；预警圈 `fx_warning_circle`；音效复用 `staff_spell/lightning/ghost_spawn` 等。
* **性能策略**：FX 皆 `persists=false`，有显式移除时间；根据距离/帧率自适应降级（§13）。

---

## 10. **存档/恢复 & 版本迁移（上线必需）**

### 10.1 Save/Load 矩阵

| 组件/实体                   | 键                       | 类型         | 默认     | 说明                          |
| ----------------------- | ----------------------- | ---------- | ------ | --------------------------- |
| `season_engraving`      | `mode`                  | string     | "auto" | 刻印模式：auto/manual            |
|                         | `manual_season`         | string/nil | nil    | 手动季节标识                      |
|                         | `last_worldseason_hash` | int/nil    | nil    | 世界季节哈希，用于重置判断               |
|                         | `toggled_time`          | number     | 0      | 最近切换时间（调试/冷却统计）             |
| `seasonal_debuff`       | `effects`               | table      | {}     | 活动效果列表：{type,end\_time,mag} |
| `season_blade`          | `_stacks`               | int        | 0      | 叠层数                         |
|                         | `_lasttarget_guid`      | string/nil | nil    | 最近目标                        |
|                         | `_stack_expire`         | number     | 0      | 叠层过期时刻                      |
|                         | `_burst_ready_time`     | number     | 0      | 爆发冷却结束时刻                    |
| `season_workbench`      | `built`                 | bool       | true   | 是否建成                        |
| `season_altar`          | `cooldown_end_day`      | int        | 0      | 冷却结束世界日                     |
|                         | `summon_count`          | int        | 0      | 本局已召唤次数                     |
| `seasonal_gust_manager` | `next_gust_day`         | int        | RND    | 下一次触发日                      |
|                         | `active_orbs`           | int        | 0      | 生成统计或 GUID 列表（可选）           |
| `boss_season_warden`    | `phase_index`           | int        | 1      | 当前阶段                        |
|                         | `shielded`              | bool       | true   | 是否护盾                        |
|                         | `weak_season`           | string     | RND    | 当前弱点季节                      |
|                         | `leash_origin`          | point      | 祭坛点    | 牵引点                         |
|                         | `invaded_variant`       | bool       | false  | 是否入侵体                       |
|                         | `returning_home`        | bool       | false  | 是否返场                        |

### 10.2 版本迁移

* `TheWorld.net._season_mvp_ver`（int）。版本升高时：缺省键回填、无效键清理；必要时做数值映射（例如旧版 slow=0/1 → 新版 slow\_tier 0/10/20）。

### 10.3 OnSave/OnLoad 模板

```lua
function comp:OnSave()
    return { mode=self.mode, manual=self.manual_season,
             t=self.toggled_time, w=self.last_worldseason_hash }
end
function comp:OnLoad(data)
    self.mode = data.mode or "auto"
    self.manual_season = data.manual or nil
    self.toggled_time = data.t or 0
    self.last_worldseason_hash = data.w or nil
end
```

---

## 11. **Master+Caves 职责边界（上线必需）**

* **仅 Master 调度**：`seasonal_gust_manager`、`season_warden_invasion` 在 Master shard 运行；Caves 仅渲染或同步提示。
* **跨分片一致性**：Master 用 `TheWorld:PushEvent("seasonal_gust_start", payload)` 广播；必要时 `Shard_SendEvent` 通知 Caves。
* **Boss 生成**：默认**仅地表**；洞穴可显示提示与低成本 FX（不生成 Boss）。
* **IsMasterSim 守卫**：权威逻辑只在服务器执行；客户端只播 FX/SFX。

```lua
local function OnInit(inst)
    if not TheWorld.ismastersim then
        return inst -- 客户端：注册事件/FX
    end
    -- 服务器：权威逻辑
end
```

---

## 12. **NetVars & RPC 设计（上线必需）**

### 12.1 NetVars

| 所属     | 名称                 | 类型              | 用途                                  |
| ------ | ------------------ | --------------- | ----------------------------------- |
| 玩家     | `season_mode`      | `net_tinybyte`  | 0=auto,1=manual                     |
| 玩家     | `season_current`   | `net_tinybyte`  | 0 spring/1 summer/2 autumn/3 winter |
| 玩家     | `season_is_manual` | `net_bool`      | 是否手动                                |
| Boss   | `phase`            | `net_tinybyte`  | 阶段 1\~4                             |
| Boss   | `shielded`         | `net_bool`      | 护盾开关                                |
| Boss   | `weak_season`      | `net_tinybyte`  | 当前弱点季节                              |
| Debuff | `slow_tier`        | `net_smallbyte` | 当前减速层（0/10/20/…）                    |
| Debuff | `burn_dps`         | `net_shortint`  | 热灼每秒伤害                              |

### 12.2 RPC（频率限制）

* `RPC_UseSeasonSeal(season)`：仅季匠有效，冷却 3s/次。
* `RPC_PlaceSeasonSigil(type, pos)`：落地判定在服务端，玩家每 6s 最多 1 次；Boss 场内同类 Sigil 不叠加，只**刷新**持续。

---

## 13. **叠层/冷却精确定义（上线必需）**

* **叠层窗口**：以**最近一次命中时间**起算 8s；新的命中刷新；换目标 **清零**；未命中/被格挡不叠层。
* **冷却**：触发爆发后 3s；冷却期仍可叠层，**冷却结束时不会立刻爆发**，需在**下一次命中**触发。
* **多人同目标**：叠层**归属到武器实例**（或玩家组件，二选一，文档标注），彼此独立；不共享层数。
* **减速上限**：来自武器冬季与角色被动的减速**取最大值**，并与其他来源（冰杖、泥地）取最大值；全局上限 50%。

---

## 14. **数值叠加规则（上线必需）**

* **移动速度**：与手杖、路面、行走鞋等**乘算**，最终全局上限 `1.6x`；若存在超限，按 1.6x 截断。
* **防水**：与雨衣/雨帽等**加和**，上限 1.0（100%）。
* **保温**：与原件加和；热/冷分别独立。
* **夏季热灼 DoT**：为自定义 **heatburn** 类型（不触发可燃体点燃），对建筑/植物仅造成单位伤害且不蔓延。
* **秋季额外产出**：白名单：作物（含巨型作物**排除**）、浆果丛、蘑菇；黑名单：树/草/芦苇等。

---

## 15. **事件边界条件（上线必需）**

* **永夏/无冬 世界**：自动模式仍随世界季节；手动可切到任意刻印，但不会触发缺失季节的环境副作用（如寒冷）以免误伤。
* **改天/回档**：`seasonal_gust_manager` 在 `OnLoad` 校正 `next_gust_day ≥ 当前日+1`。
* **无人在线**：入侵调度暂停；只在有玩家的 shard 执行。
* **预警安全区**：避开基地密集度阈值区域、远古祭坛、洞口 5 格；圆域检测 + tag 过滤。

---

## 16. **Boss 行为树细则（上线必需）**

* **Retarget**：每 3s 选最近且仇恨最高玩家；脱战 10s 清仇恨。
* **Leash**：半径 30 格；越界 `GoHome`，血量回到该阶段开场值的 50%。
* **受控规则**：免疫催眠/网子；冻结仅转化为减速，不硬控；击退有限幅度。
* **攻击窗口**：`attackperiod` 3.5s；`hitrange` 3.5；不可穿树；阶段技能有独立冷却（8\~12s）。
* **多人缩放**：生命 `base * players^0.5`；掉落默认线性（可配：指数/线性）。

---

## 17. **VFX/SFX 性能与降级（体验/性能）**

* 客户端帧率 < 25 时临时降到“低强度”；距离 > 20 格不渲染低权重 FX；Boss 场上同时 FX ≤ 20。
* `AnimState:SetMultColour` 与皮肤/幽灵冲突时 OnUnequip/OnRemove 归零。
* 所有 `DoTaskInTime/DoPeriodicTask` 在 Remove 前 `Cancel`。FX prefab `persists=false`。

---

## 18. **反滥用/反捣乱（体验/公平）**

* 符印/炸符限频：每玩家 6s；Boss 场内同种效果不叠加，仅刷新计时。
* 祭坛交互防抖：同一帧多次放芯只计一次；掉线回滚到冷却态。
* PVP 服务器：对玩家的减速/灼烧默认**减半**或可关闭（配置项）。

---

## 19. **测试与调试基建（效率）**

### 19.1 开发者命令（仅本地/管理员）

* `c_season_set("spring|summer|autumn|winter", mode="auto|manual")`
* `c_spawn_warden(invaded=false)`
* `c_gust_now(intensity=1)`
* `c_give_core(kind="spring|summer|autumn|winter|generic", n)`
* HUD 调试：右上角显示 **刻印/叠层/爆发 CD/护盾状态**（本地可见）。

### 19.2 手动回归清单（更新）

* 刻印切换：自动/手动/世界季节变化重置。
* 装备：四季效果与数值叠加规则；DoT 不点燃。
* 叠层：8s 窗口、3 层触发、冷却期不触发。
* 事件：8\~12 天间隔；多人同步；跨分片提示。
* Boss：护盾破除两手段；阶段技能按血量触发；入侵次数/重试与边界生效。
* VFX：强度开关、距离衰减、任务清理。

---

## 20. **配方/科技 & 角色限定（上线必需）**

* 自定义科技 **SEASONAL**：

  * 自建 Prototyper 树 `TECH.SEASONAL_ONE`；制作栏 Filter “Season”。
  * `AddRecipe2` 时加 `nounlock=false, builder_tag="season_crafter"`（仅季匠可见/可做）。
* 本模组**全部物件**打上标签：`"seasonal"`；材料分别为 `"season_core"/"season_orb"/"season_sigil"` 等。

**示例**：

```lua
AddRecipe2("season_blade", { Ingredient("twigs",2), Ingredient("houndstooth",1), Ingredient("season_core",1) },
  TECH.SEASONAL_ONE, {
    product = "season_blade",
    builder_tag = "season_crafter",
    nounlock = false,
    atlas = nil,
    image = nil,
    filters = {"SEASON"},
})
```

---

## 21. **实现骨架片段**

### 21.1 武器叠层（伪码）

```lua
local function OnHit(inst, owner, target)
    if target ~= inst._lasttarget or GetTime() > inst._stack_expire then
        inst._stacks, inst._lasttarget = 0, target
    end
    inst._stacks = math.min((inst._stacks or 0) + 1, TUNING.SEASON_BLADE_STACKS_MAX)
    inst._stack_expire = GetTime() + TUNING.SEASON_BLADE_STACK_WINDOW

    if inst._stacks >= 3 and GetTime() >= (inst._burst_ready_time or 0) then
        TriggerSeasonBurst(owner, target)
        inst._stacks = 0
        inst._burst_ready_time = GetTime() + TUNING.SEASON_BLADE_BURST_CD
    end
end
```

### 21.2 IsMasterSim 守卫

```lua
local function OnInit(inst)
    if not TheWorld.ismastersim then
        return inst
    end
    -- 服务器：注册权威逻辑
end
```

### 21.3 DoT（热灼）模板

```lua
function ApplyHeatBurn(target, dps, dur)
    if target.components.health and not target:HasTag("structure") then
        local ticks = math.floor(dur / 0.5)
        for i = 1, ticks do
            target:DoTaskInTime(i*0.5, function()
                if target.components.health and not target.components.health:IsDead() then
                    target.components.health:DoDelta(-dps*0.5, nil, "heatburn")
                end
            end)
        end
    end
end
```

---

## 22. **兼容性与可配置（发行友好）**

* 与“季节长度/天气增强/全局移动”类 mod 可能冲突：本模组提供**叠加规则**与**开关**以降低冲突。
* 服务端改动的只读 Config 会广播给客户端；若需重载，会给出“需重进”提示。
* 语言：`STRINGS.SW.*` 命名空间，内置中英；其他语言留位。

---

## 23. **发布与工坊条目**

* `modinfo.lua`：

  * `api_version = 10`（DST）；`all_clients_require_mod = true`；
  * `server_filter_tags = {"Season","Boss","Character"}`；
  * `configuration_options = {...}`（与 §8 对应）。
* 简述卖点：**复用原版资源、低内存/低带宽、服务端权威、连击破盾的机制 Boss**。
* 预览图与图标：四季主题色；强调“零额外资源”。

---

## 24. 里程碑与实现顺序（更新）

1. 基础骨架：`modinfo.lua/modmain.lua/TUNING/目录结构`（1 天）
2. 季匠 + 刻印组件 + NetVars（1–2 天）
3. 季工坊台 + 科技/配方体系 + 角色限定（1 天）
4. 季节之刃 + 气候披风 + 叠层/DoT（1–2 天）
5. 季风乱流 + 宝珠/碎片/季芯（2 天）
6. 季祭坛 + Boss（护盾/阶段/AI/入侵）（3–5 天）
7. **存档/跨分片/反滥用** + 手动测试与修正（2 天）
8. 视觉/音效强度与降级、发布清单（1 天）

**验收标准**：

* 角色被动与两件装备稳定可用；
* 事件可靠触发，多人同步；
* Boss 需使用对应手段可破盾击杀；
* 符印系统可灵活切刻印；
* 配置可调，联机无明显不同步；
* 存档/恢复/跨分片稳定，FX 无泄露。

---

## 25. 附：统一颜色与 VFX 参数（速查）

* **季节色**：春 `(0.5,1.0,0.5)` | 夏 `(1.0,0.6,0.2)` | 秋 `(0.8,0.5,0.2)` | 冬 `(0.6,0.8,1.0)`。
* **VFX 强度**：低(α=0.4,scale=1.0,vol=0.3) / 中(0.7,1.2,0.6) / 高(0.9,1.8,1.0)。
