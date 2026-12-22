# 有限域契约验证

- 实现提交 `b87c7eb4825bd55498079586146c60701aef3cf9`，工具 `k v0.8.5 (runtime 05df1a2ae2ee)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为Microsoft CAB (MSCF) 安装柜头解析器，校验 MSCF 魔数、版本 1.3、文件计数、安全文件名及解压大小预算。
- [独立判据及枚举](model.k) 生成 25 个观察值，期望为真的有 3 个，为假的有 22 个。
- 输入边界为覆盖魔数、CAB 版本、文件数、路径穿越与解压上限共 32 组样本。
- 契约文件 SHA-256 为 `0e3fa5e373158bacf521c3394dc8664766631683828d58fdce31aace3b8a60f5`。

## 结果

```text
states: 49 generated, 25 distinct, 0 left on queue, depth 2
actions (times enabled): Done=24 Evaluate=24
VERDICT: PASS
states: 51 generated, 26 distinct, 0 left on queue, depth 2
actions (times enabled): Done=25 Evaluate=25
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `    out.files = 0;
    if !is_cab(buf) {
        return 1;
    }
    let cb_cabinet = archive_cab_core::read_le32(buf, 8);
    let ver_minor = buf[24] as i64;
    let ver_major = buf[25] as i64;
    if ver_major != 1 || ver_minor != 3 {
        return 2;
    }
    let cfolders = archive_cab_core::read_le16(buf, 26);
    let cfiles = archive_cab_core::read_le16(buf, 28);
    if cfolders == 0 || cfolders > 16 || cfiles == 0 || cfiles > 64 {` 改为 `    out.files = 0;
    if !is_cab(buf) {
        return 1;
    }
    let cb_cabinet = archive_cab_core::read_le32(buf, 8);
    let ver_minor = buf[24] as i64;
    let ver_major = buf[25] as i64;
    if ver_major != 1 || ver_minor != 3 {
        return 2;
    }
    let cfolders = archive_cab_core::read_le16(buf, 26);
    let cfiles = archive_cab_core::read_le16(buf, 28);
    if cfolders == 0 || cfolders > 16 || cfiles < 0 || cfiles > 64 {` 后，第 19 号观察值出现反例。预期 0，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
