# 有限域契约验证

- 实现提交 `b64597b0503d7486b1e6eb12566d2f4d03328836`，工具 `k v0.4.1-65-gaa152f5 (runtime ad0b647c1a57)`
- [端到端程序](../tests/e2e.k) 通过。验证范围为验证 P-256 与 SHA-256 签名。接受 SEC1 未压缩公钥、ES256 定长签名或严格 DER 整数对。检查曲线方程、标量范围和无穷远点。不强制低 S，不处理证书或其他曲线。新增 RFC 6979 HMAC-SHA256 确定性签名，签名前核对公私钥，结果自验后追加 DER。未证明常数时间、内存擦除或任意输入的正确性。仅限隔离实验，未经独立密码审计。 使用标准库系统随机源拒绝采样生成 P-256 密钥，编码包含公钥的 SEC1 DER。
- [独立判据及枚举](model.k) 生成 248 个观察值，期望为真的有 38 个，为假的有 210 个。
- 输入边界为cryptography 51.0.1 生成并验证 32 对独立公钥和签名，消息长度 0–124，分别检查有效签名、r 或 s 字节翻转、零分量、截断和不同消息。另测 https://www.rfc-editor.org/rfc/rfc6979 附录 A.2.5、DER 各前缀、无效点与释放后重放。 保留原 192 项，新增两条 RFC 6979 消息、8 种密钥组合和两种输出初始状态，共 224 项。检查 DER 精确字节及失败保留已有输出。 保留前 224 项，增加 8 种标量输入与 3 种输出长度的 24 项组合，共 248 项。用基点和公开向量核对公钥，检查拒绝时输出保留。随机源质量不在 TLC 枚举内。
- 契约文件 SHA-256 为 `92bba1e98163b3a9f0088dcba032f5a0301325e153b726fe40121cbff9aa955e`。

## 结果

```text
states: 495 generated, 248 distinct, 0 left on queue, depth 2
actions (times enabled): Done=247 Evaluate=247
VERDICT: PASS
states: 497 generated, 249 distinct, 0 left on queue, depth 2
actions (times enabled): Done=248 Evaluate=248
VERDICT: PASS
```

TLC 穷举前 N−1 和全部 N 个观察值。每个编号由 K 测试程序的循环确定。每行包含编号、独立预期、实际判定与后置条件。模型校验判定相符且后置条件成立。检查对象是实际 K 代码在有限域内的结果表，不覆盖未枚举输入、真实并发交错、编译器正确性或外部服务行为。

## 反例

在临时副本把 `    modular::store(y, result[89..121]);` 改为 `    modular::store(x, result[89..121]);` 后，第 232 号观察值出现反例。预期 1，实际 1，后置条件 0。模型中反转 Observed 判断也触发 ContractHolds 违规。原始源码未被更改。

## 复核

运行 `k run tests/e2e.k` 和 `k run verification/model.k`。正式复核使用 kense 主仓库的 [验证脚本](https://github.com/kense-labs/kense/blob/main/ecosystem/verify.py) 和 dmoka/skills 的 model-check-design 工具。
