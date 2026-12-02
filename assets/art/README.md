# 生成的 AI 美术资源放置说明

此目录当前不含图片资源，只保留后续替换占位贴图的目录结构。

```text
assets/art/
├── portraits/   # NPC 头像 PNG
├── ui/          # 信件、邮票、背包、图鉴、结局画廊等 UI 图标 PNG
├── tiles/       # 32×32 tile 图集 / 场景背景 PNG
└── reference/   # AI 生成的构图参考图，不直接打包
```

完整提示词与 Godot 替换步骤见 [docs/art_prompts.md](../../docs/art_prompts.md)。
所有图片都应使用 Nearest 过滤、关闭 mipmap、本地导入，不涉及联网加载。
