-- ============================================================================
-- V1.0__init_schema.sql — 建库 + 建表（订单履约跟踪看板 v1.0）
--
-- 设计依据：001产品经理/订单履约跟踪看板-PRD-产品经理.md
--   · 4.1 履约环节（六段，顺序固定）
--   · 4.3 延迟原因（七类，绑定环节与建议动作）
--   · 7.2 订单数据模型（字段契约）
--
-- 核心原则：库中只存"原始事实"字段；"当前环节 / 滞留天数 / 超期天数 /
-- 风险类别"等派生口径一律不入库，由应用层按 PRD 第 4 章统一计算，
-- 保证口径唯一（PRD 7.2 附注）。
--
-- 可重复执行：先按外键依赖逆序 DROP，再重建。
-- ============================================================================

CREATE DATABASE IF NOT EXISTS fulfillment
  DEFAULT CHARACTER SET utf8mb4
  COLLATE utf8mb4_0900_ai_ci;

USE fulfillment;
SET NAMES utf8mb4;

-- 可重复执行：先删子表再删父表
DROP TABLE IF EXISTS order_stage_history;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS delay_reason_dict;
DROP TABLE IF EXISTS suppliers;

-- ----------------------------------------------------------------------------
-- 供应商
-- ----------------------------------------------------------------------------
CREATE TABLE suppliers (
  id         BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键',
  name       VARCHAR(64)     NOT NULL                COMMENT '供应商名称',
  created_at TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '记录创建时间',
  PRIMARY KEY (id),
  UNIQUE KEY uk_suppliers_name (name)
) ENGINE = InnoDB COMMENT ='供应商';

-- ----------------------------------------------------------------------------
-- 延迟原因字典（PRD 4.3：七类原因，各绑定所属环节与系统建议动作）
-- ----------------------------------------------------------------------------
CREATE TABLE delay_reason_dict (
  reason            VARCHAR(32)  NOT NULL COMMENT '延迟原因（七类之一）',
  stage             VARCHAR(16)  NOT NULL COMMENT '所属履约环节',
  suggested_action  VARCHAR(255) NOT NULL COMMENT '系统建议动作',
  PRIMARY KEY (reason)
) ENGINE = InnoDB COMMENT ='延迟原因字典';

-- ----------------------------------------------------------------------------
-- 订单主表（PRD 7.2 字段契约）
-- ----------------------------------------------------------------------------
CREATE TABLE orders (
  order_id             VARCHAR(32)     NOT NULL                COMMENT '订单号，唯一（PO-yyyymmdd-nnn）',
  supplier_id          BIGINT UNSIGNED NOT NULL                COMMENT '供应商（外键 suppliers.id）',
  item                 VARCHAR(128)    NOT NULL                COMMENT '商品描述（含数量）',
  amount               DECIMAL(12, 2)  NOT NULL                COMMENT '订单金额（元）',
  order_date           DATE            NOT NULL                COMMENT '下单日',
  accept_date          DATE            NOT NULL                COMMENT '供应商接单日',
  planned_arrival_date DATE            NOT NULL                COMMENT '计划到货日',
  actual_arrival_date  DATE            NULL                    COMMENT '实际到货日（到货后必填）',
  completed_ts         DATE            NULL                    COMMENT '完成日（完成后必填；源字段 completedTs）',
  delay_reason         VARCHAR(32)     NULL                    COMMENT '延迟原因（误期单必填；非误期单必须为 NULL）',
  PRIMARY KEY (order_id),
  KEY idx_orders_supplier (supplier_id),
  KEY idx_orders_accept_date (accept_date),
  KEY idx_orders_planned (planned_arrival_date),
  KEY idx_orders_completed (completed_ts),
  CONSTRAINT fk_orders_supplier
    FOREIGN KEY (supplier_id) REFERENCES suppliers (id),
  CONSTRAINT fk_orders_reason
    FOREIGN KEY (delay_reason) REFERENCES delay_reason_dict (reason),
  CONSTRAINT chk_amount_positive CHECK (amount > 0)
) ENGINE = InnoDB COMMENT ='订单主表';

-- ----------------------------------------------------------------------------
-- 环节时间线（PRD 7.2 stageHistory：首环节必须为"备货中"，时间单调递增）
--
-- stage 用 ENUM 而非字典表：取值固定六段（PRD 4.1），且 MySQL 中
-- ENUM 按定义顺序排序，ORDER BY stage 即履约链路顺序，写统计查询更顺手。
-- ----------------------------------------------------------------------------
CREATE TABLE order_stage_history (
  id        BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键（自增序即写入顺序）',
  order_id  VARCHAR(32)     NOT NULL                COMMENT '订单号（外键 orders.order_id）',
  stage     ENUM('备货中', '待发货', '运输中', '已到货', '待验收', '已完成') NOT NULL COMMENT '履约环节',
  stage_ts  DATE            NOT NULL                COMMENT '进入该环节的日期',
  PRIMARY KEY (id),
  UNIQUE KEY uk_history_order_stage (order_id, stage),
  KEY idx_history_stage (stage),
  CONSTRAINT fk_history_order
    FOREIGN KEY (order_id) REFERENCES orders (order_id) ON DELETE CASCADE
) ENGINE = InnoDB COMMENT ='订单环节时间线';
