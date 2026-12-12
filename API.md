# 椭圆曲线签名接口草案

建议导入名为 `crypto_ecdsa`。以下为讨论用伪签名，未承诺 K ABI。

```text
verify_ecdsa(input, options) -> Result
ecdsa_diagnostic(error) -> Diagnostic
```

| 契约 | 含义 |
| --- | --- |
| 输入 | 后端句柄与请求，首个夹具使用「为椭圆曲线签名构造最小有效后端句柄与请求，调用 verify_ecdsa。对照组覆盖有效测试向量与替换单字节的样例」 |
| 成功 | 返回校验状态或资源句柄，可按[验收用例](ACCEPTANCE.md)复核 |
| 失败 | 保留错误分类和出错上下文。未通过验证时不交付受保护结果 |
| 生命周期 | 调用方持有输入。跨调用保存的数据须显式复制或转移所有权 |

## 确定性 P-256 签名

`sign_p256(secret, point, message, out)` 接收 32 字节大端私有标量、匹配的 65 字节未压缩 SEC1 公钥和消息。按 [RFC 6979 §3.2](https://www.rfc-editor.org/rfc/rfc6979#section-3.2) 使用 SHA-256 与 HMAC-SHA256，最多尝试 16 个候选。校验派生公钥并自验签名后向 out 追加 DER，失败返回 false 并保留已有输出。测试密钥与预期签名采用[附录 A.2.5](https://www.rfc-editor.org/rfc/rfc6979#appendix-A.2.5)公开向量。实现使用可变时间算术，未保证内存擦除，仅供隔离测试。

## 本地生成 P-256 密钥

`generate_sec1(out)` 使用 K 标准库的系统随机字节，最多尝试 16 次。拒绝零及不小于曲线阶的标量。随机源失败立即返回 false。成功写入 121 字节 [RFC 5915](https://www.rfc-editor.org/rfc/rfc5915) DER，包含命名曲线及未压缩公钥。输出长度必须完全匹配，失败不改写。底层 `encode_sec1(scalar, out)` 只编码调用方给出的有效 32 字节大端标量。返回的完整 DER 属于私有材料，禁止写入日志。仅限隔离测试，未保证常数时间或内存擦除。
