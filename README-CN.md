# wang-mongo

[English](README.md) | 简体中文

纯 Wang 实现的 BSON 编解码器和 MongoDB OP_MSG（opcode 2013）明文 TCP 客户端。

- `Node` 文档树：`NewDoc`、`SetString/Int32/Int64/Double/Bool/Null/BinaryHex/Oid/Date/Doc`、`NewArray`、`PushDoc/String/...`、`Find/Get*`。
- BSON 编解码：document/array、double、string（UTF-8）、binary、ObjectId、bool、UTC datetime、null、int32、int64；递归解码。
- `Client`：`Connect`、`Ping`、`Hello`、`Insert`、`Find`、`Count`、`DeleteOne`、`Close`；追加 `$db`，发送 OP_MSG body section 并校验 `ok`。
- 不包含 TLS、SCRAM/SASL 认证、OP_QUERY 旧协议、document sequence 响应，以及 firstBatch 之外的 update/aggregation/cursor。
- 包含回环 OP_MSG mock 测试和可选的 Kiri MongoDB 集成测试（`WANG_MONGO_PORT`，默认 17017）。

## 正确性边界

- BSON 有符号 int32/int64、负数 UTC 时间戳与 IEEE 754 double 位模式保持精确小端线表示，覆盖有符号最小值。
- OP_MSG 必须匹配请求 ID、opcode 2013、无 flags、单个 body 且顶层 BSON 长度一致。非法帧及检测到的短写关闭连接；后续请求直接失败，不发送新数据。`ok` 必须是精确数字 1。
- 仅可信隔离环境的明文协议子集。尚未全面防御畸形嵌套 BSON、网络异常、超大编码和未知 flags/section；TLS、认证和实际服务互操作未验收。

Wang 1.0.9（macOS arm64）定向 VM/Native 各 4/4：实际 localhost OP_MSG ping/insert/find、错误响应 ID/关闭连接、BSON 有符号线向量均通过。本轮未连接真实 MongoDB 服务或使用任何凭据。


2026-12-29：旧声明迁移到 `const`；当前 Mac arm64 编译器严格 VM/native 各 4/4。未重新验证真实服务。

## 所有权与源码 API 迁移

Node.Set* / Node.Push* 由所有者修改文档／数组并返回 void；原有模块级语句形式
仍保留为包装。故意移除借用返回别名及链式调用，原先赋值／链式写法改为顺序调用。
标量修改不复制文档，嵌入子树时复制独立所有权；Find/GetDoc/GetArray 返回独立
子树，标量读取无需复制。调用者必须维护无环树，不可通过直接字段修改产生环，
也不跨任务共享可变实例。解析器拥有游标，命令编码直接追加 $db 到线格式，
不保留借用树。仍非有界恶意 BSON 解析器，此前长度、深度及网络限制依然存在。
严格包检查、单测调用者及集成调用者编译检查通过；VM/Native 各 5 项，包括
嵌套隔离、BSON 有符号值、本机 OP_MSG ping/insert/find、$db 与错误关联关闭。
集成调用者仅编译，未连接真实 MongoDB、无凭据、TLS 或跨平台证明。

新受信任本机开发优先使用 [有界 SCRAM 客户端](scram/README-CN.md)。根库 Connect 为旧明文、可能 panic、宽松 BSON 的兼容接口，不是生产默认；新子包已实测独立 MongoDB7.0.50，但无 TLS 或生产远程保证。

可选 [TLS1.3 SCRAM](scram-tls/README-CN.md)，当前官方内置提供器显式 CWANG=0 Linux amd64 musl 实测通过，无外部库或用户 C 工具链；强制验证后才发送 Mongo 协议。受信任本机纯协议显式 Linux stock0 两个独立对端模式实测，无外部库。

## Canonical source / 规范源码

Current primary Mac retirement compiler19f2689062bb CWANG=0. Root VM5/5, SCRAM admission2/2, strict root and two children ownership clean; independent exact fragmented SCRAM peer actual VM/native1/1 each, crypto pin f9fe28aed3b157b57e6e6f276bd0d49af4ed2f2f. No live Mongo, no new TLS peer claim. Use Mongo, MongoScram, Scram, MongoTls and exact `src/Lib.wang`; historical live/native receipts retain their original source/pins.
