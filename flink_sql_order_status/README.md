# Flink SQL 订单最新状态流处理

从 Kafka 消费订单状态变更事件，按 `order_id` 去重后 Upsert 到结果表，始终保留每个订单的**最新状态**。

## 数据流

```
Kafka(order_events) → Flink SQL 去重/聚合 → MySQL(order_latest_status)
```

## 文件说明

| 文件 | 说明 |
|------|------|
| `01_ddl_source.sql` | Kafka 源表 DDL |
| `02_ddl_sink.sql` | JDBC Upsert 结果表 DDL |
| `03_process_latest_status.sql` | **推荐**：ROW_NUMBER 取最新状态 |
| `04_process_aggregate.sql` | 备选：GROUP BY 流式聚合 |
| `05_mysql_ddl.sql` | MySQL 结果表建表语句 |
| `sample_events.json` | 测试用样例事件 |

## 快速运行

```bash
# 1. 启动 Flink SQL Client（示例）
./bin/sql-client.sh -f flink_sql_order_status/01_ddl_source.sql
./bin/sql-client.sh -f flink_sql_order_status/02_ddl_sink.sql
./bin/sql-client.sh -f flink_sql_order_status/03_process_latest_status.sql

# 2. 或使用 SQL Gateway / 作业提交
./bin/flink run -c org.apache.flink.table.client.SqlClient \
  -Dexecution.runtime-mode=streaming \
  ...
```

## 核心 SQL 逻辑

对每个 `order_id`，按 `event_time` 降序排名，只保留 `rn = 1` 的记录写入带主键的 sink：

```sql
ROW_NUMBER() OVER (
    PARTITION BY order_id
    ORDER BY event_time DESC, proc_time DESC
) AS rn
```

Sink 表 `PRIMARY KEY (order_id)` + JDBC 连接器会自动执行 **INSERT ... ON DUPLICATE KEY UPDATE** 语义，实现状态更新而非重复追加。

## 方案选择

| 场景 | 推荐文件 |
|------|----------|
| 存在乱序、需精确取最新事件 | `03_process_latest_status.sql` |
| 吞吐优先、事件时间基本有序 | `04_process_aggregate.sql` |
| 下游为 Kafka | 使用 `02_ddl_sink.sql` 中 upsert-kafka 注释段 |

## 状态枚举示例

`CREATED` → `PAID` → `SHIPPED` → `COMPLETED`，或任意时刻 `CANCELLED`。
