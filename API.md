# 安装柜文件接口草案

建议导入名为 `archive_cab`。以下为讨论用伪签名，未承诺 K ABI。

```text
unpack_cab(buf: const u8[:], max_bytes: i64, out: CabInfo&) -> i64
encode_header(info: CabInfo, out: u8[:]) -> i64
validate_cab(buf: const u8[:], max_bytes: i64) -> i64
cab_flags(buf: const u8[:]) -> i64
is_cab(buf: const u8[:]) -> bool
cab_diagnostic(rc: i64) -> const u8[:]
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 归档输入与资源预算，首个夹具使用「为安装柜文件构造最小有效归档输入与资源预算，调用 unpack_cab。对照组覆盖空文件、嵌套目录与大块数据」 |
| 成功 | 返回数据块与元信息，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。损坏数据或超过额度时停止 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |
