# wang-mongo-scram-tls

可选强制验证 TLS1.3 MongoDB standalone SCRAM-SHA256 客户端；与明文受信任本机子包共享一套严格 BSON/OP_MSG/认证引擎。显式可信 IPv4、名称、DER CA，认证前验证证书，不发送明文 Mongo hello 或 SCRAM；无降级、重放、自动重试或系统根证书。新鲜 nonce 由调用方 CSPRNG 提供。返回操作接口，无私有 socket/引擎暴露。

官方 TLS 的最终目标是编译器内置的 stock `CWANG=0`，不依赖用户安装 C 工具链或外部静态库。现有过渡性 TLS 原生 Linux x64 验证需要 `CWANG=1` 及审核的 TLS/unwind 静态库；显式 `CWANG=0` 在输出前拒绝，普通本机/纯协议包不需要此依赖。当前编译器 unset 仍为过渡状态，不代表所有目标 stock0 已完成。

实际缓存 MongoDB7.0.50 ARM64（同 AArch64 Kiri 宿主），Linux amd64 目标 guest 静态客户端，独立 Go 错误 CA/名称拒绝、强制 TLS1.3、错误密码/用户名、CRUD/独立 mongosh 精确一条提交及无残留删除/重复记录。非实体 x64 性能、远程生产或其他平台证明。详见 [English README](README.md)。
