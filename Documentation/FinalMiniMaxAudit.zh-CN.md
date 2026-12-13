# SayLume MiniMax 口型全面复核

复核日期：2026-12-13

## 结论

没有发现未使用 MiniMax 生成的口型动画，因此不需要重新生成口型资源。

## 资源

- 英文正面 31 套：24 个辅音 + 7 组元音
- 英文侧面 31 套
- 中文正面 31 套：23 个声母 + 7 个韵母 + `ng`
- 中文侧面 31 套
- 合计 124 套
- 每套均为 8 帧、`2560 x 190`

资源目录中除 124 张口型图和原 App Icon 外，没有其他发音口型图片。

项目内不存在 SVG、HTML、GIF、WebP、MP4、MOV、M4V、Lottie、WebView、
远程视频或远程口型图片。

## 来源取证

124 套资源全部可以追溯到本机 ComfyUI MiniMax H3 Turbo 原始帧。

- 实际使用的原始生成组：27 个
- 每组原始输出：226 帧 PNG + 1 条 FLAC 音轨
- 原始 PNG 元数据中的 UNET：
  `MiniMax-H3/minimax_h3_fl2va_pruned_w6a8.safetensors`
- Turbo LoRA：
  `MiniMax-H3/minimax_h3_turbo_v4_step600_ema.safetensors`
- 帧级复核失败项：0
- 最差嘴部区域 MAE：5.300（8 位图像尺度）

机器可读报告：

- `AssetProvenanceAudit.json`

## 页面路由

单音使用 `LocalMouthAnimationView`；词语和句子使用
`UtteranceMouthAnimationView`，按完整 IPA/拼音序列播放多个 MiniMax 口型：

```text
Sound / Word / Sentence / 跟练详情 / 口型对照
  -> MouthComparisonRow
  -> FrontMouthCard / SideMouthCard
  -> LocalMouthAnimationView（单音）
  -> UtteranceMouthAnimationView（词语 / 句子完整序列）
```

其他 `Canvas` 仅用于背景和音调图；`Image(systemName: "mouth")` 仅是首页功能图标，
不是发音口型动画。

## 语言覆盖

`LanguageDatabase.json` v2 共 944 条：

- 中文：120 个单音、240 个词语、100 个句子
- 英文：44 个音素、320 个单词、120 个句子

全部 944 条都有存在的对应口型资源。

- 中文使用 23 个声母、7 个韵母和 `ng`
- 英文使用 24 个辅音和 7 个元音口型
- 资源族由 `PracticeItem.id` 本身决定，不再依赖全局语言状态，避免切换语言时选错口型
- `j/q/x` 不再错误合并到 `sh`
- `z/c` 不再错误合并到 `s`
- 中文不会经过英文 IPA 的 `j -> y` 转换

完整发音计划检查结果：

- 英文词语：2 至 9 个连续口型
- 英文句子：7 至 45 个连续口型
- 中文词语：3 至 9 个连续口型
- 中文句子：9 至 48 个连续口型
- 944 条内容的缺失口型数：0

## ZIP

最终 ZIP 内口型 PNG 与工程源文件逐文件 SHA-256 比对无差异。
