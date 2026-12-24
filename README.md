# 晴岚小站 · 运筹学手记

**第一卷　海风集市　0.0.1**　中文 3D 复习游戏，使用 Blender 4.3.2 和 Godot 4.7.2 制作。

![晴岚小站海岸实景](docs/images/coast.png)

从海边邮局收到的第一批券包出发，走进风车工坊、灯塔和车站。既能操作居民手里的券和车厢里的投入量，也能切换到同一张账本，追踪哪项资源限制了收益。每一封委托都有题设、提示、即时核对和复盘。

- [玩家说明](docs/开始游戏.txt)　[十五课教学大纲](docs/教学大纲.md)　[图文手册](docs/handbook.html)　[验收记录](docs/验收记录.md)
- 四站全部可直达，共 14 封委托、31 步。想快速验收，在「选关地图」中依次尝试邮局 03、工坊 04、灯塔 09、车站 14。
- 首卷涵盖前四课，第 3、4 课联合复习至 **3.S3 资源约束表导入**。下一题保留在「待答信」里。第 5 至 15 课只列教学规划。
- 教学数值均为假设。小镇、人物与故事为全新创作。券包数值练习等为复习改编，历史投放模型沿用原课程的动作用量、收益与变更顺序。练习结果不会写回外部课程。

## 游玩

有桌面发行包时，完整解压并按包内「开始游戏.txt」运行，无需安装开发工具。Web 版需要启用 WebGL 2 和 WebAssembly 的浏览器。建议使用电脑横屏，手机请横握。第一次载入须下载引擎和模型，之后点一下画面即可启用声音。设置里可以关闭音乐、减弱动态效果和使用轻量画面。

| 场合 | 操作 |
|---|---|
| 小镇 | WASD、方向键、触屏摇杆或点地面行走。点信封自动前往。E 进站，Q / R 前往左右站点。 |
| 镜头 | 鼠标右键拖动，滚轮缩放，F 复位。P 隐藏界面后可用系统截图，再按 P 或点画面退出取景。 |
| 导航 | M 选关地图，J 学习手记，Esc 返回。地图及站点可用 1 至 4 选择。地图下方「课程大纲」可按原课程进入。 |
| 委托 | 点卡片或拖图，H 看提示。选中图后可用方向键调点，Shift 加快。通过后按 Enter 前进。 |
| 立体试排 | 点居民换券，点车厢加货。1 至 4 对应各列，装货时 Shift 配合数字键减量。V 切换账本。点份数或单价输入小数。 |
| 手记 | 点「复盘」查看自己核对通过的步骤、理由和口述问题。点「随身存档」备份、恢复或导出 Markdown 复盘。 |

实际数学模型按连续量计算。为了方便操作，投放量与报价输入框接受 0 至 99，最多三位小数。每个车厢最多画八箱，使用量始终按输入数值计算。可行域视窗以 0.1 为拖动网格。所有算例的最优方案都能用上述控制输入。

## 存档与隐私

进度仅在本机处理。网页版存于当前浏览器、当前来源的 IndexedDB，隐私模式或清理站点数据可能丢失。新版或换设备前，先在「学习手记 → 随身存档」导出 JSON。恢复会展示记录数量，确认后替换本地练习，保留本机声音和画面偏好。Markdown 手记供人阅读，恢复使用 JSON 文件。

桌面版使用 Godot 的 `user://`，主文件为 `summer-v1.json`，上一份副本为 `summer-v1.prev`。常见位置如下。

| 系统 | 目录 |
|---|---|
| Windows | `%APPDATA%\QinglanStation\` |
| Linux | `$XDG_DATA_HOME/QinglanStation/`，通常为 `~/.local/share/QinglanStation/` |
| macOS | `~/Library/Application Support/QinglanStation/` |

## 打开源码

Godot 标准版打开 `game/project.godot`，等待导入完成后按 F5。工程包含已经导出的 glTF、字体与音频，无需先运行 Blender 或 Python。所有运行资源都在本地，没有第三方 Godot 插件、云端账号或密钥依赖。

```bash
godot --headless --path game --import
godot --path game
```

### 导出与运行

安装和引擎版本一致的官方 Godot 导出模板。下面的脚本适用于 Bash 和 Python 3.10 及以上，也可以直接在 Godot 的导出窗口选取一个预设。

```bash
bash tools/build.sh Web
python3 tools/serve.py --port 3000
```

打开 <http://127.0.0.1:3000/> 。浏览器不能直接从文件协议载入 PCK 和 WASM。网页使用单线程模板，不要求跨源隔离。若改用其他静态服务器，请配置 WebAssembly 的 MIME 类型。对压缩文件正确设置 Content-Encoding，保留未压缩的原文件。

```bash
bash tools/build.sh                # 四个平台
python3 tools/package.py           # 输出到 build/release
python3 tools/package.py --only Source
```

发行包包含引擎与字体声明。Windows 版未进行代码签名。macOS 为通用架构、本地签名，未经过 Apple 公证。若系统拦截，可使用 Web 版。在源码仓库内无需保留生成的 build 目录。

### 开发与复核

| 路径 | 作用 |
|---|---|
| `game/main.gd` | 主场景、菜单切换、地图与旅程、模态窗口、低性能渲染策略 |
| `game/lessons/book.gd` | 路线、大纲、委托与题设、错选反馈、口述自测 |
| `game/lessons/attempt.gd` | 单步状态、恢复、可行性与答案检查 |
| `game/core/linear.gd` | 两种资源的线性模型、对偶、间隙、图形交点和发券组合 |
| `game/core/journal.gd`、`record.gd` | 存盘、迁移边界、备份校验与 Markdown 生成 |
| `game/ui/` | 地图与手记、账本、可行域、装车和券摊操作 |
| `game/world/`、`game/shaders/` | 漫游、镜头、角色动作、装车模型和绘制材质 |
| `art/` | 两个可编辑的 Blender 文件、建模脚本及书法字源文件 |
| `tests/`、`game/tests/` | 独立求解器复核、浏览器、数学与实机流程测试。游戏发行包排除测试脚本。 |

数学检查与场景检查可独立执行，另见[验收记录](docs/验收记录.md)。

```bash
bash tools/test.sh
bash tools/test.sh solver          # 另需 NumPy、SciPy
bash tools/test.sh graphics        # 需要显示环境和 OpenGL 3.3
bash tools/test.sh web             # 先导出 Web，另需 Playwright 与 Chromium
```

设计上每个步骤引用模型和验收规则。装车和账本共享同一个 Attempt，切换界面不会重算成示例答案。两资源 LP 以数量非负、资源可行、价格非负、逐动作估值覆盖与上下界相等作为验收依据，允许多种满足条件的方案。数值容差为 0.00001。强制试投另加数量限制。它和二维作图器、发券穷举器只针对本卷案例。

### 继续开发

下一次从 3.S3 待答信接续，在实际完成资源变化的预测和达界验证之后再新增关卡。先保留本卷旧题设与旧存档，避免把不同轮次的成本、收益或价格混用。

1. 在 `linear.gd` 新建独立案例键。在 `book.gd` 追加委托与复盘口述题，补充地图分组和大纲入口。图形和站点按本卷的四个地点设计，单站当前显示三或四封信，增加站点时需要同步扩展地图和 3D 场景。
2. 新题型需同步扩展 `attempt.gd`、账本或立体交互、`record.gd` 的恢复与导出。将求解器真值与反例放入测试，核对提示、错因和展示结果。
3. 存档第一版按委托和步骤的零起始序号关联数据，已盖章委托还会校验课程标识。保留原顺序和标识。若需插入、删改或重排，先加版本迁移并回测旧备份。展现给用户的委托编号从 01 起。
4. 增加中文字符后执行 `bash tools/refresh.sh` 生成字体子集。需 fontTools、Noto CJK 简中常规与粗体、Noto Serif CJK 粗体、DejaVu Sans。脚本默认读取 Debian 标准字体路径。Ma Shan Zheng 原字体已随附。仅运行现有游戏无需此步。
5. 编辑 `docs/handbook.html` 后，可用 `python3 tools/print_book.py` 生成九页手册。需要 Playwright、Chromium、PyMuPDF 及系统 Noto CJK 字体。使用 `bash tools/tour.sh` 可通过 Godot Movie Maker 和 FFmpeg 录制约 61 秒的实机导览，带可选的简体中文字幕。脚本只操作独立的演示存档。

### Blender 模型

`art/Qinglan.blend` 包含海岸、邮局、风车、灯塔、车站、送信员及周边物件。`art/Freight.blend` 包含券摊、居民、车厢和可装卸物件。推荐用材质预览查看顶点着色。Blender 中 X 沿海岸，+Y 朝海面。glTF 导出后对应 Godot 的 −Z。游戏按节点名识别转动、摆动与可操作部件，导出前保留名称、局部原点和顶点色。

以下命令会从参数重建并**覆盖同名的 .blend 与 .glb**。手工编辑前请另存副本，用复制工程做重建测试。

```bash
blender --background --factory-startup --python-exit-code 1 -P art/build_village.py
blender --background --factory-startup --python-exit-code 1 -P art/build_yard.py
godot --headless --path game --import
```

## 素材说明

- 三维场景、角色、道具、动画控制、界面和图表为此项目制作。手绘风远景、邮戳及信使插图使用图像生成工具制作。配乐、海边环境与纸张、铃、印章声由 Sound 生成后混音并转为 Ogg。
- 游戏采用 Godot 引擎。引擎及第三方声明见 [Godot MIT](licenses/Godot-MIT.txt) 和 [第三方版权清单](licenses/Godot-ThirdParty.txt)。
- 字体为 [Noto CJK](licenses/NotoCJK-OFL.txt)、[Ma Shan Zheng](licenses/MaShanZheng-OFL.txt) 与 [DejaVu Sans](licenses/DejaVu.txt) 的子集。上游见 [Noto CJK](https://github.com/notofonts/noto-cjk)、[Ma Shan Zheng](https://github.com/google/fonts/tree/main/ofl/mashanzheng) 和 [DejaVu](https://dejavu-fonts.github.io/)。

