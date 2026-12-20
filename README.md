# k-schema-evol

K0396 · 兼容性差异检查 · **v0.1.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

向后兼容性演进差异检查器，对比旧版与新版契约字段集，精确识别并阻断破坏性改动（删除字段、类型变更、新增无默认值必填字段）。

## 架构与安装

根门面 [`schema_evol.k`](schema_evol.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import schema_evol;`：

```sh
k add kense-labs/k-schema-evol --version "^0.1.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](schema_evol.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：覆盖新增可选字段（兼容）、新增必填字段（破坏）、字段删除（破坏）与类型变更（破坏）共 32 组样本。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
