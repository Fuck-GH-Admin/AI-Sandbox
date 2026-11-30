# 安全边界 / Security

此仓库不是私密沙箱，也不是面向公众的任意代码执行服务。只接受维护者及其授权代理提交的实验。GitHub 托管 Runner 是临时执行环境，不等于对恶意代码的完整隔离。

## 仓库策略
- 仓库和组织层面均不要向实验 Job 提供 Secrets、PAT、部署密钥、云凭据、OIDC 权限或生产环境访问权限。
- 仅使用官方托管 Runner；不要注册自托管 Runner。
- 工作流使用只读 contents 权限、checkout 不保留凭据；不把 GITHUB_TOKEN 显式传给实验程序。
- 不使用 pull_request_target、issue_comment 或来自第三方的参数执行代码。工作流检查 PR 来源仓库和分支。
- 不批准陌生 fork 的 Actions；若设置允许，要求所有外部贡献者先经维护者批准。PR 可以修改其自身工作流，因此这一设置以及写权限控制不可省略。
- 建议保护 main，限制写入者并审查基础设施修改；此文件本身不会启用 GitHub 设置。
- 第三方 Actions 固定完整 commit SHA；依赖来自可信来源，能锁版本及校验和时应锁定。
- 不向公共日志或产物输出秘密、系统环境变量全集、私有源码、真实个人数据或带授权参数的 URL。删除分支不能撤销既有泄露。
- 默认允许联网，不提供强制出站隔离；任意代码可读 Runner 内可用数据、修改同一 Job 的文件并访问网络。超时和输出规则主要用于资源管理，不是恶意程序安全边界。
- 对未知或恶意样本，先另行设计隔离和授权，不在通用工作流中直接执行。

## 漏洞报告
通过维护者认可的私密渠道报告；不要在公开 Issue 中粘贴秘密或可识别个人信息。发生泄露应立即撤销或轮换凭据，再处理历史与日志。

参考：https://docs.github.com/en/actions/security-for-github-actions/security-guides/security-hardening-for-github-actions
