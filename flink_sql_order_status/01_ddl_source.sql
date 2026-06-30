-- =============================================================================
-- 订单事件流：Kafka 源表
-- 每条消息代表一次订单状态变更（创建、支付、发货、完成、取消等）
-- =============================================================================

CREATE TABLE order_event_stream (
    order_id        STRING COMMENT '订单ID',
    user_id         STRING COMMENT '用户ID',
    status          STRING COMMENT '订单状态: CREATED/PAID/SHIPPED/COMPLETED/CANCELLED',
    order_amount    DECIMAL(18, 2) COMMENT '订单金额',
    event_time      TIMESTAMP(3) COMMENT '业务事件发生时间',
    source_system   STRING COMMENT '来源系统',
    -- 处理时间，用于同 event_time 时的 tie-break
  proc_time AS PROCTIME(),
    WATERMARK FOR event_time AS event_time - INTERVAL '5' SECOND
) WITH (
    'connector' = 'kafka',
    'topic' = 'order_events',
    'properties.bootstrap.servers' = 'kafka:9092',
    'properties.group.id' = 'flink-order-status-consumer',
    'scan.startup.mode' = 'latest-offset',
    'format' = 'json',
    'json.fail-on-missing-field' = 'false',
    'json.ignore-parse-errors' = 'true'
);
