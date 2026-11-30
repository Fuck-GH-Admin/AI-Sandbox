# 实验指南

## 1. 任务清单

每个实验分支使用根目录 sandbox.json。platforms 可选 ubuntu-24.04、windows-2025、macos-15、ubuntu-24.04-arm（实际可用性取决于 GitHub）。最多 3 个且不重复。commands 是 argv 数组列表，直接传给子进程，不默认经过 shell。所有命令按顺序执行，非零退出即停止。默认工作目录为仓库根目录。

需要 shell 时显式写 ["bash","-lc","..."] 或 ["pwsh","-NoProfile","-Command","..."]；优先使用跨平台命令。Python 3.12 由工作流提供。其他语言使用 Runner 预装工具或在 commands 中安装（固定版本优先）；没有通用 GPU 或管理员控制面承诺。

单条命令 timeout_seconds（所有命令共享同一个设置，每条单独计时），取值 1–1200；整个 Job 上限 30 分钟。每个 Job 输出 out/，包括 result.json、command-NN.log 及实验自己生成的文件。产物保留 7 天。隐藏文件不上传。日志会有截断预览；完整命令输出在 artifact 中，实际可用性受 Actions 限制。

## 2. 启动和读取

从 main 创建 experiment/<topic>-<unique-id>，修改 manifest 和实验源码，创建同仓库 PR 指向 main；draft PR 可以触发。更新 PR 分支会自动重新运行，较新的提交取消旧运行。外部 fork 不应执行。手动触发仅限 main 的内置示例检查；实验使用 PR。不要合并实验 PR。

本地检查：python scripts/run.py --validate
本地执行：python scripts/run.py
测试运行器：python -m unittest discover -s tests -v

注意：本地执行会在你的本机运行命令；先阅读清单和脚本。网络、CPU、权限和可用工具取决于本地环境。不要用本地执行验证未知程序。

## 3. 结果与排障

进入 PR Checks 或 Actions 获取日志。使用 GitHub 连接器时从当前提交 SHA 查询 PR workflow runs，再读取 job 与 artifact。确认 run 对应当前提交，不要把旧运行当成新证据。检查失败时先修复清单；Runner 不可用时选择其他受支持标签；遇到执行错误先看 command 日志和 result.json。

报告至少包含源码 commit、平台、命令、退出码、测试证据与限制。不能只凭编译通过声称功能正确。

## 4. 仓库配置检查（维护者）
在 Settings → Actions → General 检查默认 token 为只读、外部贡献者需审批，不开放写 token 给 fork，不启用 PR 创建审批权限。检查 Secrets/Variables 和组织共享 Secrets 的可见范围。保护 main，禁止实验 PR 随意合并。上述设置不能由普通仓库文件代替。

GitHub Actions 仅用于符合服务条款的软件开发相关实验。公开 Runner 资源也有时间、并发、存储和使用政策限制。
