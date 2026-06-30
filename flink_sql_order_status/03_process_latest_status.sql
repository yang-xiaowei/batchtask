-- =============================================================================
-- 核心处理：消费订单事件流，按 order_id 去重，保留最新状态并 Upsert 到结果表
--
-- 思路：
--   1. 从 Kafka 持续消费 order_event_stream
--   2. 用 ROW_NUMBER 按 event_time 倒序，每个 order_id 只取最新一条
--   3. 写入带 PRIMARY KEY 的 sink，实现状态更新（非追加）
-- =============================================================================

-- 方式一：ROW_NUMBER 去重（推荐，语义清晰）
INSERT INTO order_latest_status
SELECT
    order_id,
    user_id,
    status,
    order_amount,
    event_time AS last_event_time,
    source_system,
    CURRENT_TIMESTAMP AS updated_at
FROM (
    SELECT
        order_id,
        user_id,
        status,
        order_amount,
        event_time,
        source_system,
        ROW_NUMBER() OVER (
            PARTITION BY order_id
            ORDER BY event_time DESC, proc_time DESC
        ) AS rn
    FROM order_event_stream
) t
WHERE rn = 1;
