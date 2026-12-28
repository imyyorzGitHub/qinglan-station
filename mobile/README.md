# 风铃面包房 · 小红书小工具版

这一分支从桌面版 [v0.1.0](https://github.com/imyyorzGitHub/qinglan-station/tree/v0.1.0) 分出。桌面工程仍从仓库根目录的 `game/` 打开。移动版沿用 Blender 导出的网格、Godot 骨骼、表情笔触、动作和经营规则。手机运行包使用原生 WebGL 1 和经典外部脚本。客户端不需要下载 Godot、Wasm 或第三方渲染库。

## 构建

在 `mobile/` 下运行。Linux 构建机需要 Godot 4.7.2、Python 3.12（含 venv）、Node 24 / npm、Git、FFmpeg（含 libwebp）、C++17 编译器。首次构建会导入原工程的资源。

```sh
bash build/prepare.sh
bash build/make.sh
python3 -m http.server 8080 --bind 127.0.0.1 --directory .private/run
```

- 资源取自本仓库。初次安装编译依赖需要联网。开发用的 meshoptimizer 锁定到 [v1.2](https://github.com/zeux/meshoptimizer/tree/v1.2)，仅在构建机减面。
- 默认输出目录为 `.private/run/`，压缩包为 `.private/Windbell.zip`。可设 `HARBOUR_WORK` 为独立的绝对目录。
- 只调前端时可以用 `FAST=1 bash build/make.sh` 复用已编译的模型。修改模型、动画、教学数据或编译器后需重新完整构建。
- `bash build/make.sh --probe` 额外生成测试入口，单独放在 `.private/test/`。构建程序阻止测试模式生成发布 ZIP。
- 运行时的 [tiny-inflate](https://github.com/foliojs/tiny-inflate) 仅解压几何和姿势数据，MIT 授权及马善政毛笔字体 OFL 原文随外部脚本分发。美术来源参见[素材说明](../docs/素材说明.md)。

## 工具边界

参阅小红书官方的[小工具开发指南](https://miniapp-sandbox.xiaohongshu.com/minitool/guide/llms.txt)、[容器说明](https://miniapp-sandbox.xiaohongshu.com/minitool/guide/docs/container-runtime)、[图形边界](https://miniapp-sandbox.xiaohongshu.com/minitool/guide/docs/webgl-boundaries)和[上传规范](https://miniapp-sandbox.xiaohongshu.com/minitool/guide/docs/h5-zip)。CLI、Skill、MCP 和创作者授权均由开发者本地安装或配置，构建不读取账户凭据。
