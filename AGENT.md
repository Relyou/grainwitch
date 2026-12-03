# AGENT.md — 梦与穗与小魔女

> 给 AI 协作者的最高优先级约束。只写「必须遵守什么」，不写教程。
> 详细知识放 `docs/`，本文件只留索引。
> **v2 · 2026-11-13**

## 0. 基线

- 引擎 Godot **4.7** / GDScript / **2D 项目**（`Node2D` + `Sprite2D`）
- 渲染 **GL Compatibility**：2D 项目的正确选择，不换
- `project.godot` 里的 `Jolt Physics` 是 3D 物理设置，对 2D 不生效，无需处理
- 已启用插件：`TileMapDual`（双网格地形过渡）、`godot_ai`（AI 辅助）
- 场景清单（5 个）：
  - `scenes/levels/farm/farm.tscn` —— **主场景**
  - `scenes/actors/player/player.tscn` —— 玩家
  - `scripts/utils/bag_ui.tscn` / `button.tscn` —— UI 组件
  - `scenes/actors/Main.tscn` —— 早期测试场景，**已废弃，待删**
- **尚未 `git init`**
## 1. 铁律

违反任一条 = 本次改动整体回滚。

1. 不改 `.godot/`（引擎缓存，可重建）
2. 不手改 `project.godot`；需要改时先提案，由我在编辑器 UI 执行
3. 不手改 `.tscn` / `.tres` 里的 `uid=`；不手工移动或重命名资源文件
   → 资源的移动/重命名必须在 Godot 编辑器内完成，否则 UID 引用断裂
4. 不删除、不覆盖、不重命名任何已有文件，除非当轮明确批准
5. 不做与当前任务无关的改动（禁止顺手重构、顺手格式化、顺手升级）
6. 不擅自引入插件或第三方依赖
7. 文件名与节点名：
   - `res://` 下除 `docs/` 外的所有文件：**一律 ASCII**（导出兼容、跨平台、避免编码问题）
   - `docs/` 内允许中文（设计文档、映射表等非游戏资源）
   - 代码标识符、节点名、信号名：**一律 ASCII**
   - 中文只用于 UI 文案和 `docs/` 文档

## 2. 变更交付协议

按影响面分级，**默认走风险最低的一级**。

| 级别 | 触发条件 | 交付方式 |
|---|---|---|
| **L0 只读** | 分析、答疑、定位 | 直接回答，不动文件 |
| **L1 新建** | 只新增文件，不碰已有文件 | 直接创建 + CHANGELOG 记一行 |
| **L2 提案** | 改已有文件、跨文件改动、重构、改架构 | 写提案 md，批准后我才执行 |
| **L3 我操作** | 改 project.godot、移动资源、装插件 | 只给步骤，我在编辑器里做 |

> 拿不准时按高一级处理。

### 提案格式（七段不可省略）

`docs/proposals/YYYY-MM-DD-<slug>.md`

1. **目标** — 一句话
2. **涉及文件** — 完整相对路径
3. **原代码** — 原样贴出，带行号
4. **新代码** — 与上段一一对应
5. **为什么** — 取舍与被否决的方案
6. **影响面** — 谁引用它、会不会弄坏已能跑的
7. **验证与回滚** — 怎么确认生效；怎么退回

禁止只给结论不给 diff；禁止把不相关改动塞进一份提案。

## 3. 审查

不是「每段都审」——那会退化成走形式。**按触发条件审**：

- 新增完整脚本或场景
- 改动被 ≥2 处引用的东西（autoload、公共函数、信号）
- 改 `.tscn` 结构（节点增删、脚本挂载）
- 任何「我自己也觉得绕」的代码

方式：先自检（第 7 节）；规模大或风险高时另起**独立上下文**的 agent 复审（不看我的解释，只看 diff）。
通过标准：能打开、能跑、无新报错、旧功能未退化 —— 不是「看起来没问题」。

## 4. 记录体系：同一事实只写一处

| 记录 | 文件 | 写什么 | 时机 |
|---|---|---|---|
| 日常改动 | git commit | 一行：改了什么 + 为什么 | 每次 |
| 版本变更 | `CHANGELOG.md` | 面向玩家：新增/修改/修复/移除 | 每个可玩版本 |
| 技术决策 | `docs/adr/NNNN-<slug>.md` | 背景/选项/决定/后果 | 每次架构选择 |
| 计划 | `ROADMAP.md` | 里程碑 + 当前迭代 ≤3 项 | 每周 |
| 点子池 | `docs/ideas.md` | 未排期想法 | 随时 |
| 交付提案 | `docs/proposals/` | 见第 2 节 | 每次 L2 |

- CHANGELOG 按 Keep a Changelog 分组，禁止「修了点东西」
- ADR 只增不删；推翻旧决策就新写一篇并标 `Supersedes: NNNN`

## 5. 目录结构（已定）

```
scenes/
  levels/       关卡与大地图
  characters/   玩家、NPC、敌人
  ui/           HUD、菜单、弹窗
  components/   可复用小组件（掉落物、交互点、特效）
scripts/        无场景绑定的纯逻辑（工具、状态机、数据模型、常量）
autoloads/      全局单例
resources/
  textures/  audio/  fonts/  defs/
data/           数值表、配置、存档模板（json / csv / tres）
docs/
  adr/  proposals/  design/  ideas.md
```


**组织原则：按「作用」分类，不按「文件类型」分类。**

- 地形相关的东西（TileSet + 管理脚本）都放 `levels/terrain/`，即使以后别的场景也用
- UI 组件放 `scripts/utils/`，因为它们是「工具性质的复用件」，不绑定某个关卡
- 全局单例放 `scripts/autoload/`

**脚本归属规则**：

- 挂在场景上、且**该场景专用**的脚本 → 与场景同目录
- 跨场景复用的逻辑 → 按作用归类（如 `levels/terrain/`）
- 全局单例 → `scripts/autoload/`

**暂不建的目录**：`data/`、`autoloads/`、`scenes/ui/`、`scenes/components/`
→ 用到再建，空目录会误导。

## 6. 命名

- 脚本 `snake_case.gd`；`class_name` 用 `PascalCase`
- 场景 `snake_case.tscn`
- 节点名 `PascalCase`
- 信号 `snake_case` 过去式：`health_changed`、`transition_requested`

**素材命名**：

- 全小写 + 下划线，**不强制类型前缀**（Godot 文件面板可按类型过滤，前缀收益低）
- 有变体就带序号：`idle_01.png`、`idle_02.png`
- 音频**必须加前缀**，因为听不出文件名：`sfx_jump_01.wav`、`bgm_farm_day.ogg`

**字符集规则（分域）**：

| 范围 | 规则 |
|---|---|
| `res://` 下除 `docs/` 外的所有文件名 | **一律 ASCII**（导出兼容、跨平台） |
| `docs/` 内 | **允许中文**（设计文档、映射表等非游戏资源） |
| 代码标识符、节点名、信号名 | **一律 ASCII** |
| UI 文案 | 允许中文 |

- 代码里不散落 `res://` 字面量 → 集中成常量或注册表

## 7. 验证闭环

交付前必须能回答这 4 问，答不上就是没做完：

1. 项目还能打开、无解析错误吗？
2. 改动的场景能跑吗？
3. 输出面板有新的 error / warning 吗？
4. 受影响的旧功能还在吗？

禁止「应该可以」。

## 8. 资源与版本控制

- `.import` / `.uid` 必须入库；`.godot/` 不入库
- `export_presets.cfg` 不入库（可能含签名密钥路径）
- `temp/`、`*.tmp`、`*.bak` 不入库
- 单文件 > 5MB 先谈，再决定是否引入 Git LFS
- 导入设置按类别统一（纹理过滤/压缩、音频循环），不逐个手调

## 9. 先问再做

- 删文件、改目录结构
- 改渲染后端 / 物理引擎 / 主场景
- 引入插件或第三方依赖
- 调整 autoload 顺序
- 改存档格式

## 10. 项目初始化待办

- [ ] `git init` + 首次提交（先定好 `.gitignore` 再提交）
- [x] 设置主场景 → `scenes/levels/farm/farm.tscn`
- [x] 启用 Godot AI 插件
- [x] 启用 TileMapDual 插件
- [ ] 删除废弃场景 `scenes/actors/Main.tscn`（已确认无引用）
- [ ] `.gitignore` 补 `export_presets.cfg`