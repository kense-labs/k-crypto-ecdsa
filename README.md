# k-crypto-ecdsa

English | [简体中文](README.zh-CN.md)

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE) [![K >= 0.8.5](https://img.shields.io/badge/K-%3E%3D0.8.5-0f766e.svg)](https://github.com/kense-labs/klang) [![Version](https://img.shields.io/badge/version-v0.2.2-1d4ed8.svg)](CHANGELOG.md) [![E2E Coverage](https://img.shields.io/badge/E2E%20Coverage-100.00%25-16a34a.svg)](tests/e2e.k) [![TLC Verified](https://img.shields.io/badge/TLC%201.7.4-PASS%20x2-16a34a.svg)](verification/README.md)

**K0332** · Pure-K **椭圆曲线签名** library (`数据格式与安全 / 密码服务`) for the [Kense K Language Ecosystem](https://github.com/kense-labs/kense/tree/main/ecosystem).

## Overview

验证 P-256 与 SHA-256 签名。接受 SEC1 未压缩公钥、ES256 定长签名或严格 DER 整数对。检查曲线方程、标量范围和无穷远点。不强制低 S，不处理证书或其他曲线。新增 RFC 6979 HMAC-SHA256 确定性签名，签名前核对公私钥，结果自验后追加 DER。未证明常数时间、内存擦除或任意输入的正确性。仅限隔离实验，未经独立密码审计。 使用标准库系统随机源拒绝采样生成 P-256 密钥，编码包含公钥的 SEC1 DER。

## Architecture

- **Public Facade**: [`crypto_ecdsa.k`](crypto_ecdsa.k) (`namespace crypto_ecdsa;`) exposes stable domain types, diagnostics, and primary APIs.
- **Isolated Internals**: [`internal/`](internal/) (`digest_sha2.k, modular.k`) encapsulates core algorithms and invariants in package-scoped namespaces for collision-free multi-package imports.
- **Zero Native/FFI Dependencies**: 100% pure K (`>=0.8.5`), offline-lockable via `k.kcl` + `k.lock`.

## Installation & Usage

Install via the K package manager (`k >= 0.8.5`) with SemVer range resolution:

```sh
k add kense-labs/k-crypto-ecdsa --version "^0.2.2"
k lock
k audit
```

Import the root module in your K source file:

```k
import crypto_ecdsa;
```

See [`tests/e2e.k`](tests/e2e.k) for complete runnable end-to-end examples covering normal flows, error diagnostics, and isolated replay.

## Verification & Quality Gates

| Gate | Status | Evidence |
| --- | --- | --- |
| Pure-K Purity | **PASS** (zero FFI / foreign code) | [`crypto_ecdsa.k`](crypto_ecdsa.k) |
| End-to-End Tests | **PASS** (**100.00%** `.k` line coverage via `clang --coverage` + `llvm-cov`) | [`tests/e2e.k`](tests/e2e.k) |
| Formal Verification | **PASS x2** (248 bounded observations, TLC 1.7.4 `Prefix` & `Full`, `able-to-fail`, `escape-hatches: 0`) | [`verification/README.md`](verification/README.md) |
| Mutation Testing | **KILLED** (single-site source mutant caught with recorded counterexample) | [`verification/contract.json`](verification/contract.json) |
| Package & SemVer | **PASS** (`k lock`, `k audit`, `k build -O3 --lto --cpu=native`, `k publish --dry-run`, consumer install verified) | [`k.kcl`](k.kcl) · [`CHANGELOG.md`](CHANGELOG.md) |
| Performance | **PASS** (`-O3 --lto --cpu=native`, BCE-optimized pure K) | [`k.kcl`](k.kcl) |


Run all checks locally:

```sh
k task ci
```

Verification domain: cryptography 51.0.1 生成并验证 32 对独立公钥和签名，消息长度 0–124，分别检查有效签名、r 或 s 字节翻转、零分量、截断和不同消息。另测 https://www.rfc-editor.org/rfc/rfc6979 附录 A.2.5、DER 各前缀、无效点与释放后重放。 保留原 192 项，新增两条 RFC 6979 消息、8 种密钥组合和两种输出初始状态，共 224 项。检查 DER 精确字节及失败保留已有输出。 保留前 224 项，增加 8 种标量输入与 3 种输出长度的 24 项组合，共 248 项。用基点和公开向量核对公钥，检查拒绝时输出保留。随机源质量不在 TLC 枚举内。

## Versioning & Documentation

This package follows [SemVer 2.0.0](https://semver.org/) and the [K Ecosystem Versioning Policy](https://github.com/kense-labs/kense/blob/main/ecosystem/VERSIONING.md).

- [CHANGELOG](CHANGELOG.md) · [Architecture & Design](DESIGN.md) · [API Specification](API.md) · [Acceptance Criteria](ACCEPTANCE.md)

## License

Licensed under the [MIT License](LICENSE).
