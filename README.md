# k-transfer-sftp

K0503 · 安全文件传输 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

SFTP SSH_FXP_READ 文件分块读取与路径越界防护：拦截 .. 遍历、校验句柄与偏移范围并检测短读 EOF。

## 架构与安装

根门面 [`transfer_sftp.k`](transfer_sftp.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import transfer_sftp;`：

```sh
k add kense-labs/k-transfer-sftp --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](transfer_sftp.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：安全/越界路径、文件总长、读取偏移、请求长度与最大报文限额组合。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
