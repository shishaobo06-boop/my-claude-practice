/* ==========================================================================
 * routes/orders.js — 订单查询接口
 *
 * 设计要点（对齐 PRD 7.2 字段契约）：
 *  - 只返回"原始事实"字段（camelCase），派生口径（风险/滞留/超期）
 *    由前端应用层按 PRD 第 4 章计算，后端不重复实现，保证口径唯一。
 *  - 日期在 SQL 层格式化为 'YYYY-MM-DD' 字符串，避免 JS Date 时区歧义。
 *  - DECIMAL 金额 CAST 为 DOUBLE 返回数字（mysql2 默认把 DECIMAL 返回成字符串）。
 * ========================================================================== */
'use strict';

const express = require('express');
const pool = require('../db');

const router = express.Router();

const ORDER_SELECT = `
  SELECT o.order_id                                        AS orderId,
         s.name                                            AS supplier,
         o.item                                            AS item,
         CAST(o.amount AS DOUBLE)                          AS amount,
         DATE_FORMAT(o.order_date, '%Y-%m-%d')             AS orderDate,
         DATE_FORMAT(o.accept_date, '%Y-%m-%d')            AS acceptDate,
         DATE_FORMAT(o.planned_arrival_date, '%Y-%m-%d')   AS plannedArrivalDate,
         DATE_FORMAT(o.actual_arrival_date, '%Y-%m-%d')    AS actualArrivalDate,
         DATE_FORMAT(o.completed_ts, '%Y-%m-%d')           AS completedTs,
         o.delay_reason                                    AS delayReason
  FROM orders o
  JOIN suppliers s ON s.id = o.supplier_id
`;

/* 把环节时间线按订单分组，挂到对应订单的 stageHistory 上 */
function attachHistory(orders, historyRows) {
  const byOrder = new Map();
  historyRows.forEach(h => {
    if (!byOrder.has(h.orderId)) byOrder.set(h.orderId, []);
    byOrder.get(h.orderId).push({ stage: h.stage, ts: h.ts });
  });
  orders.forEach(o => { o.stageHistory = byOrder.get(o.orderId) || []; });
  return orders;
}

// GET /api/orders —— 全部订单 + 环节时间线（看板全量取数）
router.get('/', async (req, res, next) => {
  try {
    const [orders] = await pool.query(`${ORDER_SELECT} ORDER BY o.order_id`);
    const [history] = await pool.query(
      `SELECT order_id AS orderId, stage, DATE_FORMAT(stage_ts, '%Y-%m-%d') AS ts
       FROM order_stage_history ORDER BY id`
    );
    attachHistory(orders, history);
    res.json({ dataSource: 'mysql', count: orders.length, orders });
  } catch (err) {
    next(err);
  }
});

// GET /api/orders/:id —— 单笔订单（含时间线）
router.get('/:id', async (req, res, next) => {
  try {
    const [orders] = await pool.query(`${ORDER_SELECT} WHERE o.order_id = ?`, [req.params.id]);
    if (!orders.length) {
      return res.status(404).json({ error: `订单不存在：${req.params.id}` });
    }
    const [history] = await pool.query(
      `SELECT order_id AS orderId, stage, DATE_FORMAT(stage_ts, '%Y-%m-%d') AS ts
       FROM order_stage_history WHERE order_id = ? ORDER BY id`,
      [req.params.id]
    );
    attachHistory(orders, history);
    res.json(orders[0]);
  } catch (err) {
    next(err);
  }
});

module.exports = router;
