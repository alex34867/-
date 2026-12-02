# 巷弄信差

> 一封没有地址的信，交到谁手里，就会长成不一样的故事。

《巷弄信差》是一款 **2D 低饱和像素风、俯视视角的步行叙事游戏**。
你是小镇信差，带着没有明确地址的心意信件穿过巷弄、临水小路、旧书店与码头，
把信交给不同的人，听见不同的回响。

- 引擎：Godot 4.3+
- 类型：叙事 / 步行模拟 / 治愈
- 玩法：探索、对话、线索发现、分支投递
- 内容：6 封信、17 个收信分支、12 条线索、4 个结局
- 网络：**纯本地离线，无 API、无账号、无遥测、不上传玩家数据**
- 授权：MIT

本项目没有战斗、没有失败惩罚，也没有纯粹邪恶的角色。
悲伤路线被写成**温柔的遗憾**：允许想念，也允许生活继续。

---

## 玩法

你会在小镇中步行探索，与居民交谈，从对话和昼夜变化中发现隐藏线索，
再决定一封信要交给谁。

一封信通常有 2–3 个合法收信人。选择不同的人会进入独立的剧情分支：

- 有时是温暖、圆满的相逢；
- 有时是没能挽回的遗憾，但会保留生活的微光；
- 有时是彼此好好告别之后的释然。

你的收信人选择、关键对话和线索会写入本地存档，并共同影响最终结局。
投递完成后会获得对应邮票，邮票和已解锁结局可以在图鉴与结局画廊中查看。

### 操作

| 按键 | 功能 |
| --- | --- |
| `WASD` / 方向键 | 四方向步行 |
| `E` / 空格 | 交谈、推进对话、跳过打字、投递、触发结局 |
| `Shift` | 对话文字加速 |
| `B` | 信使背包：待投递信件、描述、合法收信人、已解锁线索 |
| `C` | 邮票图鉴 |
| `T` | 切换白天 / 夜晚（原型调试键） |
| `Esc` | 关闭对话或面板 |
| `F5` / `F9` | 手动存档 / 读档 |

---

## 多结局与分支

不同投递选择会触发不同的对白、情绪基调和主线变量。
游戏不会用“正确答案”评判玩家：温暖、遗憾和释然都是完整的故事。

- 每封信的分支拥有独立的 `tone_tag` / `tone_label`；
- 隐藏线索可能要求特定昼夜、特定对话顺序、前置信件或某个收信人；
- 部分线索只在夜间或特定 NPC 处出现；
- 隐藏信件《巷尾的回声》与隐藏区域「晚风旧渡口」需要额外探索才能到达；
- 结局判定会读取存档中的关键选择、全局主线变量、隐藏线索与隐藏信件状态。

### 隐藏内容与反复游玩

- 六封信中包含一封隐藏信件；
- 隐藏结局不会在第一次通关时直接剧透；
- 完成信件、解锁线索和收信人选择会留下不同路线；
- 标题页的**结局画廊**会显示已解锁结局的完整文本，并为未解锁槽位保留位置，
  方便查漏补缺、尝试其他路线；
- 部分结局需要先完成特定信件、收集隐藏线索，或在主线终点之前回头寻找遗漏内容。

---

## 与 Lake、Mail Time 的区别

本作与 Lake、Mail Time 都共享“送信 + 小镇 + 无战斗”的温柔题材，
但在视角、核心动作和叙事结构上不同。本项目与这两部作品没有隶属或授权关系，
作品名称与商标归各自权利人所有。

| | Lake | Mail Time | 巷弄信差 |
| --- | --- | --- | --- |
| 视角 | 3D 第三人称 | 3D 卡通冒险 | **2D 俯视像素** |
| 主要动作 | 驾驶邮车跑小镇路线 | 探索与平台跳跃送件 | **步行、交谈、选择收信人** |
| 世界 | 普罗维登斯橡树镇 | 林地村庄 | **中国风巷弄、书店、码头、晚风旧渡口** |
| 故事结构 | 小镇人际关系与人生选择 | 轻松送件冒险 | **每封信是一个可分叉的故事单元** |
| 情绪 | 温情与人生抉择 | 轻快治愈 | **安静、温暖、温柔的遗憾与释然** |
| 重复游玩 | 选择与结局 | 探索收集 | **多收信人、隐藏线索、隐藏信件、结局画廊** |

本作没有车辆驾驶、3D 平台跳跃或开放世界。重点是把“信要交给谁”变成
可被反复探索的叙事选择：同一封信交给不同的人，走向完全不同的情绪与结局。

---

## 纯本地与隐私

- **游戏本体不发起任何网络请求。**
- 不使用 HTTP API、账号系统、云存档、分析 SDK 或遥测。
- 不会上传玩家数据；没有可上传的服务器。
- 存档仅写入本机 Godot 用户目录：

```text
user://saves/savegame.json
```

- 自动存档时机：对话结束、信件投递完成、进入结局；同时保留手动 `F5` 存档。
- 音效与环境底噪由代码在本地内存中合成，不依赖在线资源。

GitHub Actions 在构建时会下载官方 Godot 编辑器与导出模板；这是 CI 构建行为，
不改变游戏运行时的离线属性。

---

## 运行项目

1. 安装 Godot **4.3 或更高版本**。
2. 导入根目录的 `project.godot`。
3. 主场景是标题页 `scenes/ui/title_screen.tscn`，点击“进入小镇”开始。
4. 项目无第三方插件依赖。

### 本地导出

仓库已包含 `export_presets.cfg`，预设为：

- `Windows Desktop`
- `macOS`

可直接在 Godot 的“项目 → 导出”中导出。
导出的 macOS 版本默认**未签名**；从网络下载后，首次打开可能需要在 Finder 中
右键 → 打开，或由发布者自行补上 Apple 签名与公证。

---

## 自动构建

[.github/workflows/build.yml](.github/workflows/build.yml) 会在以下时机自动构建：

- push 到 `main`
- push 标签 `v*`
- pull request
- 手动 `workflow_dispatch`

工作流使用官方 Godot 4.3 Linux 编辑器与导出模板，自动：

1. 导入项目；
2. 导出 `Windows Desktop` 单文件 EXE；
3. 导出 unsigned macOS `.zip`；
4. 上传两个可下载 artifact。

构建完成后，在 GitHub Actions 运行页面的 Artifacts 区域下载：

- `xiangnong-xinchai-windows`
- `xiangnong-xinchai-macos`

macOS 包不包含开发者签名，适合测试与社区分发；正式上架 App Store 需要另行签名。

---

## 用 JSON 新增信件模组

游戏的所有剧情、对白、线索和分支都集中在 [data/story](data/story/)。
**新增一封信不需要修改 GDScript**，只需编辑 JSON 并重新运行或导出。

| 文件 | 用途 |
| --- | --- |
| [letters.json](data/story/letters.json) | 信件、收信人分支、对白、线索、前置条件 |
| [npcs.json](data/story/npcs.json) | NPC、作息、闲谈、线索对话、投递收尾对话 |
| [stamps.json](data/story/stamps.json) | 邮票定义与普通/隐藏专属分类 |
| [endings.json](data/story/endings.json) | 结局条件、优先级与结局文本 |

### 新增一封信

1. 在 `stamps.json` 新增奖励邮票。
2. 在 `letters.json` 的 `letters` 数组新增信件对象。
3. 为每个收信人准备一个 `recipients` 分支，包含独立 `branch_id`、`dialogue`、
   `tone_tag`、`tone_label` 和 `effects`。
4. 在对应 NPC 的 `delivery_dialogues` 中增加收尾对话，`letter_id` 与 `branch_id`
   必须与信件分支一致。
5. 如需新线索，把线索加到 `letters[].clues`，并在 NPC 的 `clue_dialogues` 中
   增加对应 `clue_id` 的对话；条件写在线索的 `unlock_conditions`。
6. 启动项目，`StoryDB` 会校验引用并加载新内容。若控制台提示校验错误，按提示修正。

### 最小信件示例

```json
{
  "id": "mod_letter_01",
  "title": "给窗边那盆薄荷",
  "summary": "一封写给窗台植物的短信。",
  "is_hidden": false,
  "is_mainline": false,
  "reward_stamp_id": "stamp_mod_01",
  "prerequisites": {},
  "clues": [],
  "recipients": [
    {
      "npc_id": "baker",
      "branch_id": "mod_letter_01_baker",
      "tone_tag": "warm_joy",
      "tone_label": "温暖喜悦",
      "summary": "阿岚把信放在窗边，给它浇了一点水。",
      "dialogue": [
        { "speaker": "面包师阿岚", "text": "薄荷不会回信，但它会好好长。" }
      ],
      "effects": {
        "choices": { "mod_letter_01": "baker" },
        "mainline_flags": { "mod_letter_01_baker": true },
        "ending_progress_add": { "ending_warm": 5 }
      }
    }
  ]
}
```

对应的邮票：

```json
{
  "id": "stamp_mod_01",
  "name": "薄荷邮票",
  "description": "一张闻起来像清晨的邮票。",
  "type": "normal",
  "source_letter_id": "mod_letter_01",
  "accent_color": "#9ab08a"
}
```

对应的 NPC 收尾对话（加入 `baker.delivery_dialogues`）：

```json
{
  "id": "baker_close_mod_letter_01",
  "letter_id": "mod_letter_01",
  "branch_id": "mod_letter_01_baker",
  "lines": [
    { "speaker": "面包师阿岚", "text": "我会记得每天给它浇水。" }
  ],
  "effects": {}
}
```

### 新增分支或隐藏信件的要点

- 同一封信可以有 2–3 个 `recipients`，每个分支都需要自己的 `branch_id`；
- `is_mainline: true` 的信件会参与主线终点开放条件；
- `is_hidden: true` 表示隐藏信件；隐藏区域可以通过 `unlocks_areas` 声明；
- 线索条件支持 `choice`、`mainline_flag`、`letter_completed`、`clue_unlocked`、
  `time_of_day`、`dialogue_order` 等；
- 投递分支的 `effects` 可写 `choices`、`mainline_flags`、`ending_progress(_add)`、
  `complete_letters`、`award_stamps` 以及 `unlock_clues`；
- 新 NPC 需要出现在 `npcs.json`，并带有有效的 `location.scene_id` 和 `schedule`。

目前这是**数据模组**工作流：修改 JSON 后运行或重新打包，而不是在游戏内浏览工坊。
在 MIT 许可下，社区可以自由 fork、增加信件与分支剧情，并在保留版权声明的前提下分发。
仓库特别欢迎新增温柔、克制、有留白的信件故事。

---

## 项目结构

```text
.
├── data/story/            # 全部剧情与条件 JSON
├── scenes/                # 标题页、世界场景、UI、可复用节点
├── scripts/               # GDScript：数据解析、对话、场景、音频、UI
├── themes/                # 纯色 UI 主题
├── assets/art/            # 预留美术目录（当前无图片资源）
├── docs/art_prompts.md    # AI 美术提示词与 Godot 替换指南
├── export_presets.cfg     # Windows / macOS 导出预设
├── .github/workflows/     # 自动构建
├── LICENSE                # MIT
└── project.godot
```

美术资源当前全部是代码绘制的色块占位。角色头像、UI 图标和 tile 的 AI 生成提示词
见 [docs/art_prompts.md](docs/art_prompts.md)。

---

## License

本项目以 **MIT License** 开源，详见 [LICENSE](LICENSE)。

你可以自由地使用、修改、分发、二次创作和用于商业项目，
但需要保留版权声明与许可声明。游戏中的第三方作品名称与商标
（Lake、Mail Time 等）不属于本项目，相关权利归各自所有者。

---

## 致谢

- [Godot Engine](https://godotengine.org/)
- 所有愿意为这条巷子写一封新信的人
