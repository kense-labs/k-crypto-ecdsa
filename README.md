# k-crypto-ecdsa

K0332 · 椭圆曲线签名 · **v0.2.0** · K `>=0.8.5` · [MIT](LICENSE) · [生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)

验证 P-256 与 SHA-256 签名。接受 SEC1 未压缩公钥、ES256 定长签名或严格 DER 整数对。检查曲线方程、标量范围和无穷远点。不强制低 S，不处理证书或其他曲线。新增 RFC 6979 HMAC-SHA256 确定性签名，签名前核对公私钥，结果自验后追加 DER。未证明常数时间、内存擦除或任意输入的正确性。仅限隔离实验，未经独立密码审计。 使用标准库系统随机源拒绝采样生成 P-256 密钥，编码包含公钥的 SEC1 DER。

## 架构与安装

根门面 [`crypto_ecdsa.k`](crypto_ecdsa.k) 暴露公开类型与 API，核心实现隔离在 [`internal/`](internal/) 目录。

在消费项目运行以下命令安装并锁定兼容版本，随后在源码中 `import crypto_ecdsa;`：

```sh
k add kense-labs/k-crypto-ecdsa --version "^0.2.0"
k lock
k audit
```

## 本地验证与版本演进

[实现](crypto_ecdsa.k) · [端到端测试](tests/e2e.k) · [形式化验证与反例](verification/README.md) · [变更日志](CHANGELOG.md)

```sh
k task ci
# 或分步执行：
k install --locked --offline
k test --locked --offline
k verify
k build --locked --offline
k publish --dry-run
```

验证域：cryptography 51.0.1 生成并验证 32 对独立公钥和签名，消息长度 0–124，分别检查有效签名、r 或 s 字节翻转、零分量、截断和不同消息。另测 https://www.rfc-editor.org/rfc/rfc6979 附录 A.2.5、DER 各前缀、无效点与释放后重放。 保留原 192 项，新增两条 RFC 6979 消息、8 种密钥组合和两种输出初始状态，共 224 项。检查 DER 精确字节及失败保留已有输出。 保留前 224 项，增加 8 种标量输入与 3 种输出长度的 24 项组合，共 248 项。用基点和公开向量核对公钥，检查拒绝时输出保留。随机源质量不在 TLC 枚举内。

[设计](DESIGN.md)、[接口草案](API.md)与[验收规划](ACCEPTANCE.md)保留立项约定；版本演进遵循 [SemVer 2.0.0](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。
