# 《巷弄信差》AI 美术提示词与 Godot 替换指南

本文件用于生成 **2D 低饱和像素风** 美术参考：居民头像、UI 图标、场景 tile 参考图。
项目当前不含任何图片资源；生成图建议先放在 `assets/art/reference/` 检视，再清理并导入。
整体要求：安静、治愈、留白；忧伤是**温柔的遗憾**，不是恐怖、绝望或恶意虐心。

---

## 1. 统一风格锚点

将下面这段作为所有生成请求的“风格前缀”：

```text
2D pixel art asset for a quiet healing narrative game, low saturation, muted earthy palette,
soft limited shading, crisp pixel clusters, clean silhouettes, 1px dark outline,
calm cozy atmosphere, subtle paper grain, no anti-aliasing,
no text, no letters, no logo, no watermark, no UI frame
```

统一要求：

- 2D 俯视或 3/4 视角，严格正交，不要透视、3D、写实或厚涂。
- 低饱和、低对比、有限色板；不要霓虹、荧光、纯黑大块或高饱和橙蓝。
- 悲伤情绪通过冷色和柔和阴影表达，保留一处小暖光；不要流泪、惨白、虐待、死亡特写。
- 面向 AI 工具时可使用固定 seed 和同一风格参考图，保证角色与场景一致。

### 通用负面提示词

```text
photorealistic, 3D render, vector art, smooth gradient, airbrush, glossy anime,
high saturation, neon, harsh black, extreme contrast, gore, horror, creepy,
cruel expression, exaggerated crying, despair, cruelty, clutter, busy composition,
text, lettering, typography, caption, logo, watermark, signature, frame,
checkerboard background, blurry, anti-aliased edges, banding, low quality
```

---

## 2. 两套色调

### A. 温暖低饱和（Warm）

适用：面包房、花店、旧书店、日常回访、温暖与释然分支。

```text
dusty amber #C8A76A, faded cream #E7D8BA, muted sage #7D8A64,
clay brown #A7765D, dusty rose #B88991, soft ink #3B3230,
soft dusk daylight, gentle low contrast, small warm highlights
```

### B. 温柔忧伤（Gentle Melancholy）

适用：夜班邮局、码头、晚风旧渡口、回忆与遗憾分支。

```text
slate blue #5E6E83, dusty lavender #8A7F9A, muted teal #5F7D80,
fog grey #C0C1BA, faded cream #D9D0BC, dusk brown #4A4142,
one tiny warm lamp accent #D6B168, overcast dusk, soft haze,
melancholy but gentle, never oppressive
```

> 冷暖是**同一套像素画法的色彩/光线变化**，不要把忧伤版做成阴森恐怖版。

---

## 3. 生成规格

| 资产 | 建议生成 | 入项目 |
| --- | --- | --- |
| 头像 | 512×512 或 768×768，1:1 | 清理后缩到 96×96/128×128，Godot 内整数倍缩放 |
| UI 图标 | 512×512，1:1 | 32×32/48×48，透明背景 |
| tile 参考 | 1024×1024，8×8 网格 | 每个 tile 32×32，整理为图集 |
| 场景底图 | 1280×720（参考用） | 非 tile 方案时缩到 640×360 |

- 像素画生成后建议用 Aseprite / Libresprite 清理杂点、统一调色板，再做最近邻缩小。
- 不要让 UI 图标带文字、框体、棋盘格背景或水印。
- AI 常把透明背景画成棋盘格；生成“纯色中性背景版本”，后期抠掉背景。

---

## 4. 小镇居民头像提示词

统一使用“头像基础句”：

```text
2D pixel art bust portrait for a quiet healing narrative game, 64x64 logical pixels,
centered head and shoulders, 3/4 view, soft limited shading, crisp chunky pixels,
1px dark outline, calm gentle expression, simple muted background, no text
```

### 4.1 巷口阿婆 · `portrait_elder_round`

```text
2D pixel art bust portrait for a quiet healing narrative game, elderly Chinese townswoman
in her seventies, round gentle face, silver hair in a loose bun, calm tired eyes,
soft half-smile, muted clay-brown shawl over a faded cream blouse, a small old postage stamp
pinned near the collar, warm muted palette of dusty amber, cream, sage and faded rose,
soft dusk window light, simple background suggesting an old wooden picture frame,
64x64 logical pixels, chunky clean pixels, 2-3 tone shading, no anti-aliasing,
gentle and reassuring, no tears, no text
```

### 4.2 面包师阿岚 · `portrait_baker_apron`

```text
2D pixel art bust portrait, warm-hearted Chinese baker woman in her early thirties,
auburn hair tied back with a loose strand, flour dust on one cheek, bright but calm eyes,
small kind smile, mustard-ochre apron over rolled-up cream sleeves, bread basket edge visible,
warm low-saturation palette of dusty amber, cream, sage and clay, golden bakery light,
64x64 logical pixels, chunky pixel clusters, soft shading, no text, no harsh shadows
```

### 4.3 夜班邮差老周 · `portrait_postman_lantern`

```text
2D pixel art bust portrait, Chinese night-shift postman in his mid-fifties, weathered kind face,
short greying hair, tired eyes with a quiet smile, faded blue-grey uniform and dark cap,
small brass lantern glowing near one shoulder, gentle melancholy palette of slate blue,
fog grey and dusty lavender with one warm amber lamp accent, overcast night background,
64x64 logical pixels, muted low contrast, no tears, no despair, no text
```

### 4.4 花店阿澄 · `portrait_florist_ribbon`

```text
2D pixel art bust portrait, Chinese florist woman in her mid-twenties, soft freckles,
dark hair tied with a dusty rose ribbon, relaxed smile, muted rose apron over a cream blouse,
a few sprigs of baby's breath in her hands, warm low-saturation palette of dusty rose,
cream, sage and amber, gentle late-afternoon light, simple flower-shop background,
64x64 logical pixels, chunky clean pixels, soft quiet mood, no text
```

### 4.5 修表匠陆叔 · `portrait_watchmaker_loupe`

```text
2D pixel art bust portrait, Chinese watchmaker man in his sixties, thinning grey hair,
small round loupe pushed up on his forehead, calm focused eyes, faint worn smile,
olive-brown vest over a cream shirt, tiny brass gears on the workbench edge,
muted warm-neutral palette of olive, clay, amber and faded cream with cool shadows,
64x64 logical pixels, quiet and dignified expression, no exaggerated sadness, no text
```

### 4.6 图书管理员小满 · `portrait_librarian_spectacles`

```text
2D pixel art bust portrait, quiet Chinese librarian in their late twenties, short dark hair,
round glasses, thoughtful half-smile, muted slate-blue cardigan over an off-white shirt,
a closed book held against the chest, cool low-saturation palette of slate blue, faded cream,
dusty lavender and soft sage, dim library light with one warm desk lamp accent,
64x64 logical pixels, gentle introspective mood, no text
```

### 4.7 临水阿禾 · `portrait_laundress_scarf`

```text
2D pixel art bust portrait, middle-aged Chinese laundress by the canal, weathered gentle face,
dark hair under a muted teal headscarf, rolled sleeves and a simple apron,
calm knowing smile, soft wind-blown hair strands, cool-warm palette of muted teal,
faded cream, clay and pale sage, canal water light reflected softly on one side,
64x64 logical pixels, low saturation, quiet everyday warmth, no text
```

### 4.8 旧书店老板闻舟 · `portrait_bookseller_glasses`

```text
2D pixel art bust portrait, Chinese secondhand-bookshop owner in his fifties, rectangular glasses,
short greying hair, ink-stained fingers, calm eyes and a subtle smile, brown cardigan over
a faded olive shirt, an old hardcover book tucked under one arm, warm low-saturation palette
of clay brown, amber, sage and parchment cream, dusty window light, no text
```

### 4.9 码头老郑 · `portrait_dockman_cap`

```text
2D pixel art bust portrait, weathered Chinese dockman in his fifties, canvas cap and wool coat,
sun-lined face, kind crinkled eyes, quiet steady expression, coiled rope blurred in the lower edge,
gentle melancholy palette of muted teal, slate blue, fog grey and faded cream,
small warm lantern accent at the side, harbor mist background, 64x64 logical pixels,
low contrast, no tears, no despair, no text
```

### 4.10 晚风渡口的老艄公 · `portrait_ferryman_strawhat`

```text
2D pixel art bust portrait, elderly Chinese ferryman, wide woven straw hat, calm hidden smile,
deeply weathered face, indigo-charcoal coat with a faded scarf, old brass lantern held low,
soft twilight palette of dusty lavender, deep slate blue and mist grey with a single warm amber
lantern glow, quiet mysterious but kind presence, 64x64 logical pixels, no text, no horror
```

### 冷暖替换

如果想为同一个头像生成另一套情绪版本，保留人物描述，只把色彩段替换为：

```text
WARM: warm muted palette of dusty amber, faded cream, sage green, clay brown and dusty rose,
soft dusk daylight, gentle low contrast, small warm highlight
```

```text
MELANCHOLY: muted cool palette of slate blue, dusty lavender, fog grey and faded teal,
one tiny warm lamplight accent, overcast dusk, gentle melancholy, never oppressive
```

---

## 5. UI 图标提示词

统一 UI 图标基础句：

```text
2D pixel art UI icon for a quiet narrative game, single centered object, 32x32 logical pixels,
low saturation, 1px dark outline, soft 2-3 tone shading, clean readable silhouette,
isolated on a flat neutral background, no text, no frame, no watermark, no anti-aliasing
```

生成后去除纯色背景，保留透明 alpha。建议图标在 32×32 逻辑像素下仍能一眼辨认。

### 5.1 信件 · `icon_letter`

```text
single sealed envelope UI icon, folded cream paper with a muted rust-red wax seal shaped like
a tiny lamp, one small pressed flower sprig tucked under the flap, warm low-saturation palette
of parchment cream, dusty amber and clay, 32x32 logical pixels, 1px dark outline, no text,
no address lines, transparent background
```

### 5.2 邮票 · `icon_stamp`

```text
single perforated postage stamp UI icon, slightly uneven edges, tiny window-and-lantern motif,
muted dusty blue and faded cream paper, one warm ochre accent, gentle melancholy palette,
32x32 logical pixels, no denomination, no text, no watermark, transparent background
```

### 5.3 背包 · `icon_backpack`

```text
single worn canvas messenger bag UI icon, brass buckle, small folded letter peeking from flap,
warm low-saturation palette of clay brown, faded cream and sage, chunky pixel silhouette,
32x32 logical pixels, 1px dark outline, no text, no logo, transparent background
```

### 5.4 邮票图鉴 · `icon_album`

```text
single closed stamp album/book UI icon, dark muted teal cover, dusty gold corner fittings,
one small postage-stamp shape embossed on the cover, ribbon bookmark, low saturation,
32x32 logical pixels, cozy and orderly, no text, no title, transparent background
```

### 5.5 结局画廊 · `icon_gallery`

```text
single small gallery icon showing four tiny framed picture panels arranged in a quiet grid,
one warm lamp-lit panel and three muted dusk panels, dusty lavender, faded cream and slate blue,
gentle melancholy with a warm accent, 32x32 logical pixels, no text, no captions,
transparent background
```

### 5.6 隐藏线索（特殊交互标识）

```text
single small secret-clue UI icon, violet diamond with a soft inner glow, tiny sparkle and
a subtle exclamation mark shape cut into the center, dusty lavender and pale gold,
32x32 logical pixels, mysterious but gentle, no text, transparent background
```

### 冷暖图标替换

- 温暖版：羊皮纸奶油色、赭石、鼠尾草绿。
- 忧伤版：板岩蓝、灰紫、雾灰 + 唯一一处暖灯黄。
- 保持相同轮廓与像素尺寸，只换色板，才能在同一套 UI 中成立。

---

## 6. 场景 tile 参考图提示词

统一 tile 基础句：

```text
top-down 2D pixel art tile reference sheet for a quiet narrative game,
orthographic view, 32x32 pixel tile grid, 8 columns by 8 rows,
separate tiles on a flat neutral dark background, subtle grid spacing,
low saturation, limited palette, crisp pixel clusters, 1px dark outline,
no characters, no UI, no text, no perspective, no isometric
```

Tile 参考图的目标是**可拆分的地面、墙面、道具和边缘 tile**，不是完整插画。
生成后需按 32×32 切图、清理重复/不可平铺的边缘，再导入 Godot TileSet。

### 6.1 小镇主街 · `tiles_town_warm`

```text
top-down pixel art tile reference sheet for a quiet small-town main street,
warm muted daylight, dusty ochre cobblestone paths, cream plaster house walls,
muted clay-brown roof tiles, wooden doors, small bakery and post-office signboards without text,
stone planters, low lamp posts, fallen leaves, notice board, simple grass edges,
warm palette of dusty amber, cream, sage, clay and faded rose,
32x32 tile grid, separate walkable ground/wall/prop tiles, no characters, no text
```

### 6.2 临水小巷 · `tiles_alley_melancholy`

```text
top-down pixel art tile reference sheet for a narrow waterside alley, muted canal on one side,
stone embankment, damp paving stones, old wooden doors, hanging laundry, reeds,
small bridge fragments, wind-blown leaves, soft overcast haze, gentle melancholy palette of
slate blue, wet grey, sage and faded cream with one warm lantern accent,
32x32 tile grid, separate canal edge/path/wall/prop tiles, no characters, no text
```

### 6.3 旧书店 · `tiles_bookstore_warm`

```text
top-down pixel art tile reference sheet for a cozy old bookstore interior, warm muted amber,
wood plank floors, tall bookcases, stacked books without readable titles, wooden counter,
worn rug, window light, paper scraps, small desk lamp, low-saturation warm palette,
32x32 tile grid, separate floor/wall/shelf/counter tiles, no characters, no text
```

### 6.4 码头 · `tiles_dock_melancholy`

```text
top-down pixel art tile reference sheet for an old town dock at dusk, muted blue-grey water tiles,
weathered wooden planks, mooring posts, rope coils, wooden crates, one warm lantern,
soft harbor haze and restrained ripples, gentle melancholy palette of slate blue,
teal-grey, fog and faded timber, 32x32 tile grid, separate water/dock/prop tiles,
no characters, no text, no perspective
```

### 6.5 晚风旧渡口 · `tiles_ferry_hidden`

```text
top-down pixel art tile reference sheet for a hidden old ferry landing at twilight,
quiet dark teal water, weathered landing planks, small wooden ferry silhouette,
hanging paper lantern with a soft amber glow, reeds, mist and faint reflected light,
gentle mysterious but calm palette of deep slate, dusty lavender and one warm lamp accent,
32x32 tile grid, separate water/pier/boat/lantern/reeds tiles, no characters, no text
```

### 6.6 邮局 · `tiles_post_office_warm`

```text
top-down pixel art tile reference sheet for a small old post office interior at night,
warm wooden counter, mail cubbies, parcels and stacked letters, muted brass desk lamp,
dark wood floor, cream wall panels, quiet warm-low-saturation palette,
32x32 tile grid, separate floor/wall/counter/cubby/prop tiles, no characters,
no readable text, no perspective
```

### 6.7 标题页背景（可选）

不用于 tile 的标题背景可以单独生成：

```text
wide 2D pixel art background for a quiet narrative game title screen, view of a narrow town lane
at dusk, low-saturation warm amber windows, muted blue-grey roofs, distant water, a few drifting
leaves, large calm empty sky area for title text placement, soft grain, no characters, no text,
minimal detail, 16:9
```

---

## 7. Godot 内替换占位贴图

### 7.1 推荐目录

```text
assets/art/
├── portraits/        # portrait_elder_round.png 等
├── ui/               # icon_letter.png / icon_stamp.png / icon_backpack.png ...
├── tiles/            # tiles_town_warm.png / tiles_dock_melancholy.png ...
└── reference/        # AI 原图与构图参考，不直接打包
```

头像文件名必须与 `data/story/npcs.json` 中的 `avatar_placeholder` 一致：

| NPC | `avatar_placeholder` |
| --- | --- |
| 巷口阿婆 | `portrait_elder_round` |
| 面包师阿岚 | `portrait_baker_apron` |
| 夜班邮差老周 | `portrait_postman_lantern` |
| 花店阿澄 | `portrait_florist_ribbon` |
| 修表匠陆叔 | `portrait_watchmaker_loupe` |
| 图书管理员小满 | `portrait_librarian_spectacles` |
| 临水阿禾 | `portrait_laundress_scarf` |
| 旧书店老板闻舟 | `portrait_bookseller_glasses` |
| 码头老郑 | `portrait_dockman_cap` |
| 晚风渡口的老艄公 | `portrait_ferryman_strawhat` |

### 7.2 导入设置

1. 将 PNG 放入 `assets/art/` 对应目录。
2. Godot Import 面板：
   - Compression：`Lossless`
   - Mipmaps：关闭
   - 保持原始像素比例，不使用编辑器内的线性缩放。
3. 项目已使用最近邻过滤；若个别节点仍模糊，将节点属性 `Texture Filter` 设为 `Nearest`。
4. 透明图标使用 PNG alpha，不要带棋盘格底图。

### 7.3 替换 UI 图标

- 标题页按钮：为 `Button` 设置 `icon`，例如：

```gdscript
gallery_button.icon = preload("res://assets/art/ui/icon_gallery.png")
gallery_button.expand_icon = true
gallery_button.icon_max_width = 16
```

- 背包/图鉴面板：可在标题旁新增 `TextureRect`，或给按钮设置图标。
- 隐藏线索提示：当前 [interaction_prompt_icon.gd](../scripts/components/interaction_prompt_icon.gd)
  用 `_draw()` 画图标。若要换成贴图，可把该节点改为 `Sprite2D`：

```gdscript
# interaction_prompt_icon.gd 替换方案
func set_secret(value: bool) -> void:
    _is_secret = value
    texture = secret_texture if value else talk_texture
```

普通/秘密两张图分别导出为 `icon_talk.png`、`icon_secret.png`，节点 `texture_filter = Nearest`。
玩家脚本 [player.gd](../scripts/actors/player.gd) 的逻辑不需要改动。

### 7.4 在对话中显示头像

当前头像只是数据占位，并未显示在 UI。若要让头像进入对话面板：

1. 在 `DialogueBox.tscn` 的 `Panel/Margin/VBox` 前增加一个 `TextureRect`（建议 64×64 或 96×96）。
2. 给 `dialogue_box.gd` 添加：

```gdscript
@onready var _portrait: TextureRect = $Root/Panel/Portrait

func set_portrait(portrait_id: String) -> void:
    var path := "res://assets/art/portraits/%s.png" % portrait_id
    _portrait.texture = load(path) if ResourceLoader.exists(path) else null
```

3. 在 NPC 调用对话前传入头像 id：

```gdscript
DialogueBox.set_portrait(_avatar_placeholder)
DialogueBox.show_dialogue(lines, _display_name, callback)
```

`npcs.json` 中每个 `avatar_placeholder` 已经可以作为文件名使用。

### 7.5 替换场景占位背景

新区域的背景由 [area_backdrop.gd](../scripts/world/area_backdrop.gd) 的纯色 tile 绘制；
主街/邮局也由根节点 `_draw()` 绘制。替换步骤如下：

#### 方案 A：TileMapLayer

1. 生成并清理 32×32 tile 图集。
2. 在目标场景根节点下添加 `TileMapLayer`，z_index 设为 0。
3. 新建 `TileSet`，Tile Size 设 32×32，添加图集并切 tile。
4. 关闭/移除根节点上的背景绘制脚本：
   - `town.gd`
   - `waterside_alley.tscn` / `dock.tscn` / `old_bookstore.tscn` / `hidden_ferry.tscn` 的 `area_backdrop.gd`
   - `post_office.gd`
   只移除背景绘制脚本即可；**不要删除**碰撞、传送门、出生点、NPC 生成器、光照和粒子节点。
5. 将原有 `WorldCollision` 的碰撞块与 tile 边缘对齐；也可以改为在 TileSet 中配置物理层。
6. 保留 `DayNightLighting`、`NPCs`、`EdgePortal`、`ScenePortal` 与 `SpawnPoint`。

#### 方案 B：整张背景图

1. 生成/缩放到 640×360。
2. 在场景根节点下添加 `Sprite2D`，`centered = false`，位置 (0,0)，z_index=0。
3. 移除根节点的背景绘制脚本。
4. 保留所有碰撞与交互节点。

#### 注意

- 世界与相机为 640×360、Camera2D zoom=2；tile 请保持 32×32 或整数倍。
- 像素图不要开启 mipmap，不做非整数缩放。
- 正式替换前先备份 `.tscn`，或在分支中操作。

---

## 8. 生成检查清单

- [ ] 低饱和、有限色板，暖/冷两版不是两套画风。
- [ ] 角色表情温柔，没有恶意、血腥、恐怖或夸张哭泣。
- [ ] 图内没有文字、字母、数字、水印和 UI 框。
- [ ] 像素边缘干净，无抗锯齿和模糊渐变。
- [ ] 场景 tile 为 32×32，可平铺、可拆分；不是一张成品插画。
- [ ] UI 图标在 32×32 下轮廓清楚，背景透明。
- [ ] 所有图片本地导入 Godot，不涉及网络加载。
