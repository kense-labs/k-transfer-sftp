# 有限域契约验证

- 实现提交 `8a385c0f3e4281367d115168cc343d8cd708e5d3`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为SFTP SSH_FXP_READ 文件分块读取与路径越界防护：拦截 .. 遍历、校验句柄与偏移范围并检测短读 EOF。
- [独立判据及枚举](model.k) 生成 30 个观察值，期望为真的有 3 个，为假的有 27 个。
- 输入边界为安全/越界路径、文件总长、读取偏移、请求长度与最大报文限额组合。
- 契约文件 SHA-256 为 `4d2950f6f7012d460a67fe3dcde6a78e9219f3efb7d5f5d159b970fc6ea4ebf6`。

## 结果

```text
states: 59 generated, 30 distinct, 0 left on queue, depth 2
actions (times enabled): Done=29 Evaluate=29
VERDICT: PASS
states: 61 generated, 31 distinct, 0 left on queue, depth 2
actions (times enabled): Done=30 Evaluate=30
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `offset > file_size` 改为 `offset >= file_size` 后，第 10 号观察值出现反例。预期 1，实际 0，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
