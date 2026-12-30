# wang-mongo-scram-tls

可选强制验证 TLS1.3 MongoDB standalone SCRAM-SHA256 客户端；与明文受信任本机子包共享一套严格 BSON/OP_MSG/认证引擎。显式可信 IPv4、名称、DER CA，认证前验证证书，不发送明文 Mongo hello 或 SCRAM；无降级、重放、自动重试或系统根证书。新鲜 nonce 由调用方 CSPRNG 提供。返回操作接口，无私有 socket/引擎暴露。

当前官方内置 TLS 提供器已通过显式 stock `CWANG=0` Linux amd64 musl 实测，无用户安装 C 工具链、SDK、外部 TLS/unwind 静态库或默默回退。Git 可用于依赖获取和锁定源码核实；编译验证使用 Git-only PATH，锁后禁止网络。历史 `CWANG=1` 外部库仅是过渡回执，不代表当前默认。普通本机/纯协议与 TLS 保持独立。

实际缓存 MongoDB7.0.50 ARM64（同 AArch64 Kiri 宿主），Linux amd64 目标 guest 静态客户端，独立 Go 错误 CA/名称拒绝、强制 TLS1.3、错误密码/用户名、CRUD/独立 mongosh 精确一条提交及无残留删除/重复记录。非实体 x64 性能、远程生产或其他平台证明。详见 [English README](README.md)。

当前精确 Mongo f3c1182 + crypto SCRAM 19bcc762 四行 v3 锁 `ccef685ea2c0e9b2b502ae0b7b83a3d5641db41de308da939ec4dbbcbd1eb32d` 不变，严格8/234/30，编译器 afc6a807、静态 ELF bc4908e3。真实缓存 Mongo7.0.50 TLS1.3 专用实例在独立无网络 loopback，验证错误信任/身份、独立对端两次 ClientHello 拒绝、精确 CRUD 行和清理。无用户数据库、实体 x64 性能或其它平台宣称。

Current canonical source migration with strict retirement compiler19f2689 CWANG=0: Root VM5/5, SCRAM admission2/2, strict root and two children ownership clean; independent exact fragmented SCRAM peer actual VM/native1/1 each, crypto pin f9fe28aed3b157b57e6e6f276bd0d49af4ed2f2f. No live Mongo, no new TLS peer claim. Historical earlier dependency pins are evidence only; review current exact source and lock.
