# AI Sandbox

公开、可复现、短生命周期的软件开发与调试实验室。用于跨平台构建、测试、最小复现、技术验证和软件研究，不用于长期服务或无关计算。

> 本仓库及其 Git 历史、Actions 日志和产物均按公开信息处理。不得提交密钥、私人源码、聊天记录或其他非公开资料。

## Quick start

1. 从 `main` 创建 `experiment/<topic>` 分支。
2. 编辑根目录 `sandbox.json` 并放入实验代码。使用 `python scripts/run.py` 本地验证（初始化完成后可用）。
3. 创建指向 `main` 的同仓库草稿 PR，触发受控实验工作流；无需合并实验 PR。
4. 查看 Actions 日志和短期产物，修正后继续提交。记录有价值的结论，关闭 PR。

阅读 [AGENTS.md](AGENTS.md)、[SECURITY.md](SECURITY.md) 和 [实验指南](docs/usage.md)（初始化过程中将补齐）。
