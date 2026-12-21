# k-crypto-ecdsa

[English](README.md) | 简体中文

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE) [![K >= 0.8.5](https://img.shields.io/badge/K-%3E%3D0.8.5-0f766e.svg)](https://github.com/kense-labs/klang) [![版本](https://img.shields.io/badge/version-v0.2.2-1d4ed8.svg)](CHANGELOG.md) [![端到端覆盖率](https://img.shields.io/badge/E2E%20Coverage-100.00%25-16a34a.svg)](tests/e2e.k) [![形式化验证](https://img.shields.io/badge/TLC%201.7.4-PASS%20x2-16a34a.svg)](verification/README.md)

**K0332** · K 语言 **椭圆曲线签名** 纯 K 库（所属领域：数据格式与安全 / 密码服务），隶属 [Kense K 语言生态目录](https://github.com/kense-labs/kense/tree/main/ecosystem)。

## 功能简介

验证 P-256 与 SHA-256 签名。接受 SEC1 未压缩公钥、ES256 定长签名或严格 DER 整数对。检查曲线方程、标量范围和无穷远点。不强制低 S，不处理证书或其他曲线。新增 RFC 6979 HMAC-SHA256 确定性签名，签名前核对公私钥，结果自验后追加 DER。未证明常数时间、内存擦除或任意输入的正确性。仅限隔离实验，未经独立密码审计。 使用标准库系统随机源拒绝采样生成 P-256 密钥，编码包含公钥的 SEC1 DER。

## 架构设计

- **公开门面**：[`crypto_ecdsa.k`](crypto_ecdsa.k)（`namespace crypto_ecdsa;`）对外提供稳定的领域类型、错误诊断与核心 API。
- **隔离内部层**：[`internal/`](internal/)（`digest_sha2.k, modular.k`）采用包级唯一命名空间封装核心算法与不变量，确保多包联合导入零命名冲突。
- **纯 K 零原生依赖**：100% 纯 K（`>=0.8.5`）实现，零 FFI / 零外部非 K 源码，支持 `k.kcl` + `k.lock` 离线确定性锁定。

## 安装与使用

通过最新版 K 语言包管理器（`k >= 0.8.5`）按 SemVer 语义化版本范围安装：

```sh
k add kense-labs/k-crypto-ecdsa --version "^0.2.2"
k lock
k audit
```

在 K 源码中直接导入根模块使用：

```k
import crypto_ecdsa;
```

完整的可运行端到端调用示例（含正常流程、错误诊断与隔离重放）请参见 [`tests/e2e.k`](tests/e2e.k)。

## 测试覆盖率与形式化验证

| 质量门禁 | 状态 | 证据文件 |
| --- | --- | --- |
| 纯 K 纯净度 | **PASS**（零 FFI、零外部非 K 代码） | [`crypto_ecdsa.k`](crypto_ecdsa.k) |
| 端到端测试 | **PASS**（`clang --coverage` + `llvm-cov` 实测 `.k` 源码行覆盖率 **100.00%**） | [`tests/e2e.k`](tests/e2e.k) |
| 形式化验证 | **PASS x2**（248 项有限域观察值，TLC 1.7.4 `Prefix`/`Full` 双规模通过、`able-to-fail` 与 `escape-hatches: 0`） | [`verification/README.md`](verification/README.md) |
| 源码变异测试 | **KILLED**（单点语义变异被独立判据捕获并记录反例） | [`verification/contract.json`](verification/contract.json) |
| 包管理与演进 | **PASS**（`k lock`、`k audit`、`k build -O3 --lto --cpu=native`、`k publish --dry-run` 与消费方安装全通过） | [`k.kcl`](k.kcl) · [`CHANGELOG.md`](CHANGELOG.md) |
| 性能优化 | **PASS**（`-O3 --lto --cpu=native` 原生 LTO 编译与 BCE 边界检查消除） | [`k.kcl`](k.kcl) |


在仓库根目录执行一键本地验证：

```sh
k task ci
```

形式化验证域：cryptography 51.0.1 生成并验证 32 对独立公钥和签名，消息长度 0–124，分别检查有效签名、r 或 s 字节翻转、零分量、截断和不同消息。另测 https://www.rfc-editor.org/rfc/rfc6979 附录 A.2.5、DER 各前缀、无效点与释放后重放。 保留原 192 项，新增两条 RFC 6979 消息、8 种密钥组合和两种输出初始状态，共 224 项。检查 DER 精确字节及失败保留已有输出。 保留前 224 项，增加 8 种标量输入与 3 种输出长度的 24 项组合，共 248 项。用基点和公开向量核对公钥，检查拒绝时输出保留。随机源质量不在 TLC 枚举内。

## 版本演进与文档

本仓库严格遵循 [SemVer 2.0.0](https://semver.org/) 与 [K 生态版本演进规范](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md)。

- [变更日志](CHANGELOG.md) · [设计文档](DESIGN.md) · [接口契约](API.md) · [验收标准](ACCEPTANCE.md)

## 开源协议

本项目采用 [MIT 协议](LICENSE) 开源。
