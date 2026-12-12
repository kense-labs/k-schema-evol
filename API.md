# 兼容性差异检查接口草案

建议导入名为 `schema_evol`。以下为讨论用伪签名，未承诺 K ABI。

```text
compare_schema(input, options) -> Result
evol_diagnostic(error) -> Diagnostic
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 契约定义及目标配置，首个夹具使用「为兼容性差异检查构造最小有效契约定义及目标配置，调用 compare_schema。对照组覆盖嵌套引用和可选字段」 |
| 成功 | 返回类型模型或生成文件，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。未解析引用需报告来源 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
