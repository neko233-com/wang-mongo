# wang-mongo

[English](README.md) | 简体中文

纯 Wang 实现的 BSON 编解码器和 MongoDB OP_MSG（opcode 2013）明文 TCP 客户端。

- `Node` 文档树：`NewDoc`、`SetString/Int32/Int64/Double/Bool/Null/BinaryHex/Oid/Date/Doc`、`NewArray`、`PushDoc/String/...`、`Find/Get*`。
- BSON 编解码：document/array、double、string（UTF-8）、binary、ObjectId、bool、UTC datetime、null、int32、int64；递归解码。
- `Client`：`Connect`、`Ping`、`Hello`、`Insert`、`Find`、`Count`、`DeleteOne`、`Close`；追加 `$db`，发送 OP_MSG body section 并校验 `ok`。
- 不包含 TLS、SCRAM/SASL 认证、OP_QUERY 旧协议、document sequence 响应，以及 firstBatch 之外的 update/aggregation/cursor。
- 包含回环 OP_MSG mock 测试和可选的 Kiri MongoDB 集成测试（`WANG_MONGO_PORT`，默认 17017）。
