-- ============================================================================
-- 常用口径查询.sql — 用 SQL 复现看板核心口径，用于验证数据与日常分析
--
-- 说明：正式产品中派生口径（风险类别等）由应用层计算（PRD 7.2），
-- 本文件是 DBA 侧的验证/分析查询，口径与 PRD 第 4 章保持一致。
-- ============================================================================

USE fulfillment;

-- ----------------------------------------------------------------------------
-- 0. 数据量自检：应为 订单 150（在途 50 / 已完成 100）、供应商 10、原因 7
-- ----------------------------------------------------------------------------
SELECT
  (SELECT COUNT(*) FROM orders)                                        AS 订单总数,
  (SELECT COUNT(*) FROM orders WHERE completed_ts IS NULL)             AS 在途订单,
  (SELECT COUNT(*) FROM orders WHERE completed_ts IS NOT NULL)         AS 已完成订单,
  (SELECT COUNT(*) FROM suppliers)                                     AS 供应商数,
  (SELECT COUNT(*) FROM delay_reason_dict)                             AS 延迟原因数,
  (SELECT COUNT(*) FROM order_stage_history)                           AS 环节记录数;

-- ----------------------------------------------------------------------------
-- 1. 各环节订单分布（PRD 5.4 履约链路图的数据来源）
--    当前环节 = 时间线中最后写入的一条（id 自增序即环节推进顺序）
-- ----------------------------------------------------------------------------
SELECT h.stage AS 当前环节, COUNT(*) AS 订单数
FROM order_stage_history h
WHERE NOT EXISTS (
  SELECT 1 FROM order_stage_history h2
  WHERE h2.order_id = h.order_id AND h2.id > h.id
)
GROUP BY h.stage
ORDER BY h.stage;  -- ENUM 按定义顺序排序，即履约链路顺序

-- ----------------------------------------------------------------------------
-- 2. 在途超期订单明细（PRD 4.2 overdue 口径：
--    当前在 备货中/待发货/运输中，且今天 > 计划到货日）
-- ----------------------------------------------------------------------------
SELECT o.order_id        AS 订单号,
       s.name            AS 供应商,
       cur.stage         AS 当前环节,
       o.planned_arrival_date AS 计划到货日,
       DATEDIFF(CURDATE(), o.planned_arrival_date) AS 超期天数,
       o.delay_reason    AS 延迟原因
FROM orders o
JOIN suppliers s ON s.id = o.supplier_id
JOIN (
  SELECT h.order_id, h.stage
  FROM order_stage_history h
  WHERE NOT EXISTS (
    SELECT 1 FROM order_stage_history h2
    WHERE h2.order_id = h.order_id AND h2.id > h.id
  )
) cur ON cur.order_id = o.order_id
WHERE o.completed_ts IS NULL
  AND cur.stage IN ('备货中', '待发货', '运输中')
  AND CURDATE() > o.planned_arrival_date
ORDER BY 超期天数 DESC;

-- ----------------------------------------------------------------------------
-- 3. 供应商按时交付率（PRD 4.4：已完成订单中"实际到货 ≤ 计划到货"占比）
-- ----------------------------------------------------------------------------
SELECT s.name                                            AS 供应商,
       COUNT(*)                                          AS 完成样本n,
       SUM(o.actual_arrival_date <= o.planned_arrival_date) AS 按时单数,
       ROUND(100.0 * SUM(o.actual_arrival_date <= o.planned_arrival_date) / COUNT(*), 1) AS 按时率百分比
FROM orders o
JOIN suppliers s ON s.id = o.supplier_id
WHERE o.completed_ts IS NOT NULL
GROUP BY s.name
ORDER BY 按时率百分比 ASC;  -- 最差排在前（PRD 5.7）

-- ----------------------------------------------------------------------------
-- 4. 超期原因分布（PRD 5.6：误期单按七类原因计数，降序）
-- ----------------------------------------------------------------------------
SELECT o.delay_reason AS 延迟原因, COUNT(*) AS 误期单数
FROM orders o
WHERE o.delay_reason IS NOT NULL
GROUP BY o.delay_reason
ORDER BY 误期单数 DESC;

-- ----------------------------------------------------------------------------
-- 5. 平均履约周期（PRD 4.4：已完成订单 接单→实际到货 天数均值，按按时/曾超期分档）
-- ----------------------------------------------------------------------------
SELECT CASE WHEN o.actual_arrival_date <= o.planned_arrival_date
            THEN '已按时完成' ELSE '曾超期完成' END        AS 完成类型,
       COUNT(*)                                           AS 单数,
       ROUND(AVG(DATEDIFF(o.actual_arrival_date, o.accept_date)), 1) AS 平均履约周期天
FROM orders o
WHERE o.completed_ts IS NOT NULL
GROUP BY 完成类型;
