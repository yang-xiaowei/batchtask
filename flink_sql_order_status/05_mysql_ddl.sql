-- =============================================================================
-- MySQL 侧建表（与 02_ddl_sink.sql 中 JDBC sink 对应）
-- =============================================================================

CREATE DATABASE IF NOT EXISTS order_db DEFAULT CHARACTER SET utf8mb4;

USE order_db;

CREATE TABLE IF NOT EXISTS order_latest_status (
    order_id          VARCHAR(64)  NOT NULL COMMENT '订单ID',
    user_id           VARCHAR(64)  DEFAULT NULL COMMENT '用户ID',
    status            VARCHAR(32)  NOT NULL COMMENT '最新订单状态',
    order_amount      DECIMAL(18, 2) DEFAULT NULL COMMENT '订单金额',
    last_event_time   DATETIME(3)  DEFAULT NULL COMMENT '最后一次状态变更时间',
    source_system     VARCHAR(64)  DEFAULT NULL COMMENT '来源系统',
    updated_at        DATETIME(3)  DEFAULT NULL COMMENT 'Flink 写入时间',
    PRIMARY KEY (order_id),
    KEY idx_status (status),
    KEY idx_last_event_time (last_event_time)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='订单最新状态表';
