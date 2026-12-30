# wang-mongo-scram

可选的有界单所有者 MongoDB standalone 客户端，只允许已明确可信的本机 IPv4 loopback。`OpenLocalScram` 进行 hello 和精确 SCRAM-SHA256 挑战及服务器证明检查，完成前不发业务请求；失败关闭、不降级、不重放、不泄露凭证或证明。**不是 TLS 或生产安全远程连接**，仅本机受信任场景。

便捷操作 Ping/InsertOne/FindOne/Count/DeleteOne/Close，明确结果和 UnknownOutcome。BSON 独立预校验深度8、字段512、单帧1MiB、输入树估计512KiB，各字段64KiB；严格长度、类型、UTF8、重复、数组索引和命令回执。仅已验证类型及可信结构化业务过滤条件，不是完整 MongoDB 驱动。

实际缓存 MongoDB7.0.50 ARM64 临时实例、独立 SCRAM-SHA256 用户、Mac VM/native CRUD 通过，独立 mongosh 精确两条提交记录及无残留删除/重复记录。独立 Python 对端9/9两端通过（错误证明/nonce/会话、重复字段、分片、超时、错误响应、第三轮）。详见 [English README](README.md)。

Current canonical source migration with strict retirement compiler19f2689 CWANG=0: Root VM5/5, SCRAM admission2/2, strict root and two children ownership clean; independent exact fragmented SCRAM peer actual VM/native1/1 each, crypto pin f9fe28aed3b157b57e6e6f276bd0d49af4ed2f2f. No live Mongo, no new TLS peer claim. Historical earlier dependency pins are evidence only; review current exact source and lock.
