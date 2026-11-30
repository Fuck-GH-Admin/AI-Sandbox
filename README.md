# AI Sandbox

公开、可复现、短生命周期的软件开发与调试实验室。用于跨平台构建、测试、最小复现、技术验证和软件研究，不用于长期服务或无关计算。

> 本仓库及 Git 历史、Actions 日志和产物均按公开信息处理。不得提交密钥、私人源码、聊天记录或其他非公开资料。

## Quick start

1. 从 `main` 创建 `experiment/<topic>-<unique-id>` 分支。
2. 编辑根目录 `sandbox.json` 并放入实验代码。运行 `python scripts/run.py --validate` 检查配置。
3. 创建指向 `main` 的同仓库草稿 PR，触发实验；无需合并。
4. 查看 Actions 日志和 7 天保留的产物，修正后继续提交。记录结论并关闭 PR。

默认示例在 Linux、Windows、macOS 上运行。新实验推荐从 [模板](templates/sandbox.json) 开始，默认仅使用 Linux。Runner 可按实验安装正常开发工具；没有长期驻留环境、私密数据保护或强制网络隔离。

- [AI 操作规范](AGENTS.md)
- [安全边界](SECURITY.md)
- [实验指南与维护者设置](docs/usage.md)
- [报告目录](reports/README.md)
- [Actions](../../actions)
