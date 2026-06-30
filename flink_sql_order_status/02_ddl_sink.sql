-- =============================================================================
-- 订单最新状态：Upsert 结果表（MySQL / JDBC）
-- PRIMARY KEY 保证同一 order_id 只保留一条最新记录
-- =============================================================================

CREATE TABLE order_latest_status (
    order_id          STRING COMMENT '订单ID',
    user_id           STRING COMMENT '用户ID',
    status            STRING COMMENT '最新订单状态',
    order_amount      DECIMAL(18, 2) COMMENT '订单金额',
    last_event_time   TIMESTAMP(3) COMMENT '最后一次状态变更时间',
    source_system     STRING COMMENT '来源系统',
    updated_at        TIMESTAMP(3) COMMENT 'Flink 写入时间',
    PRIMARY KEY (order_id) NOT ENFORCED
) WITH (
    'connector' = 'jdbc',
    'url' = 'jdbc:mysql://mysql:3306/order_db?useSSL=false&characterEncoding=utf8',
    'table-name' = 'order_latest_status',
    'username' = 'root',
    'password' = 'password',
    -- upsert 语义：存在则更新，不存在则插入
    'sink.buffer-flush.max-rows' = '100',
    'sink.buffer-flush.interval' = '2s'
);

-- -----------------------------------------------------------------------------
-- 可选：若下游也是 Kafka，可用 upsert-kafka 连接器
-- -----------------------------------------------------------------------------
-- CREATE TABLE order_latest_status_kafka (
--     order_id          STRING,
--     user_id           STRING,
--     status            STRING,
--     order_amount      DECIMAL(18, 2),
--     last_event_time   TIMESTAMP(3),
--     source_system     STRING,
--     updated_at        TIMESTAMP(3),
--     PRIMARY KEY (order_id) NOT ENFORCED
-- ) WITH (
--     'connector' = 'upsert-kafka',
--     'topic' = 'order_latest_status',
--     'properties.bootstrap.servers' = 'kafka:9092',
--     'key.format' = 'json',
--     'value.format' = 'json'
-- );
