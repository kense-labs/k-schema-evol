# 有限域契约验证

- 实现提交 `f8ad9c144c467d7567a960cf4b1b7773489073d7`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为向后兼容性演进差异检查器，对比旧版与新版契约字段集，精确识别并阻断破坏性改动（删除字段、类型变更、新增无默认值必填字段）。
- [独立判据及枚举](model.k) 生成 24 个观察值，期望为真的有 6 个，为假的有 18 个。
- 输入边界为覆盖新增可选字段（兼容）、新增必填字段（破坏）、字段删除（破坏）与类型变更（破坏）共 32 组样本。
- 契约文件 SHA-256 为 `3a7284bb8343837034892511756edf16945beb43292be0301ef77a36211ce1ff`。

## 结果

```text
states: 47 generated, 24 distinct, 0 left on queue, depth 2
actions (times enabled): Done=23 Evaluate=23
VERDICT: PASS
states: 49 generated, 25 distinct, 0 left on queue, depth 2
actions (times enabled): Done=24 Evaluate=24
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `if new_f.required && !new_f.has_default {` 改为 `if new_f.required && !new_f.has_default && false {` 后，第 14 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
