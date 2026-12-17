# 第二章：诗集与紫藤妖

流程：走近树下诗集并点击 → 读诗、收起诗卷 → 走近井边紫藤妖 → 因私读诗集发生争执 → 战斗 → 战后讲述诗人与花妖的往事 → 重归庭院。

未读诗集时，走近紫藤妖不会开启战斗。读过诗集后，需要再走近她才开始对话。

对话原文集中在 `scripts/wisteria_story.gd`：OPENING（战前）、AFTER（战后）、AGAIN（再次交谈）。中文沿用确认的短版，英文在 `scripts/lang_en.gd`。

## 透明插图

- `secret_poem_cutout.png`：花妖提笔续诗；用于战后“他从前常在树下读诗”至“他知道是你吗”。
- `well_reflection_cutout.png`：诗人在井中看见花妖倒影；用于讲述井中相见与后来的分别。

两张均为真正带 alpha 通道的透明 PNG，采用与序章纸伞相近的简化色块、少量轮廓线和淡纸纹。在既有庭院和对话立绘之间显示，随对白淡入切换，不遮盖台词。生成工具：内置 image_gen.imagegen；完整提示词与来源见 GENERATION.json。

验证：scripts/verify_wisteria_story.gd（94 项，涵盖读诗前置、完整剧情流程、双语排版、图片线索、透明通道、暂停恢复），另回归诗卷交互和战斗规则。游戏实拍见 art_review/chapter2/story/。
