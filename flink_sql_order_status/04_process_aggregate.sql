-- =============================================================================
-- 方式二：流式聚合维护最新状态（适合高吞吐、无需精确排序 tie-break 的场景）
--
-- 注意：MAX(event_time) 与 LAST_VALUE(status) 需保证同一事件内字段一致；
--       若存在乱序，建议仍用 03_process_latest_status.sql 的 ROW_NUMBER 方案。
-- =============================================================================

INSERT INTO order_latest_status
SELECT
    order_id,
    LAST_VALUE(user_id) AS user_id,
    LAST_VALUE(status) AS status,
    LAST_VALUE(order_amount) AS order_amount,
    MAX(event_time) AS last_event_time,
    LAST_VALUE(source_system) AS source_system,
    CURRENT_TIMESTAMP AS updated_at
FROM order_event_stream
GROUP BY order_id;
