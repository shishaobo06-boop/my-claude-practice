/* ==========================================================================
 * data.js — 数据字典、数据加载（API 优先 / 模拟数据兜底）与口径计算
 *
 * 纯数据逻辑，无 DOM 依赖（PRD 第 4 章口径的唯一实现处）：
 *  - 六段履约环节 / 六类风险 / 七类延迟原因字典
 *  - 数据源：优先从后端 API（005后端工程师）读取 MySQL 真实数据；
 *    API 不可用或数据未通过校验护栏时，自动回退到内置 150 单模拟数据
 *  - 派生字段（当前环节 / 滞留 / 超期 / 风险）与校验护栏
 *
 * 浏览器中作为经典脚本加载，顶层声明对后续脚本可见；
 * Node 中可 require（见 003 scripts/validate.js，校验走模拟数据，同步可用）。
 * ========================================================================== */
'use strict';

/* ---- 常量字典（PRD 4.1 / 4.3 / 4.2）---- */

const STAGES = ['备货中', '待发货', '运输中', '已到货', '待验收', '已完成'];
const IN_TRANSIT_STAGES = STAGES.slice(0, 5);

const DELAY_REASONS = {
  '缺货待补':       { stage: '备货中', action: '联系供应商确认补货到仓时间，必要时协商分批发货优先交付' },
  '生产排期延误':   { stage: '备货中', action: '索取最新排期承诺，评估是否启用备选供应商' },
  '物流揽收延迟':   { stage: '待发货', action: '催促承运商揽收，并确认最新发运计划' },
  '干线运输延误':   { stage: '运输中', action: '跟踪在途轨迹，与物流方确认预计到达时间' },
  '待预约卸货':     { stage: '已到货', action: '协调仓库卸货时段，优先安排超期订单' },
  '验收排期待安排': { stage: '待验收', action: '尽快安排验收，释放占用库位' },
  '质检异议处理':   { stage: '待验收', action: '组织质检复核，明确处理结论与责任归属' }
};

/* 风险徽章展示配置：icon 对应 index.html 中的 SVG symbol id */
const RISK_META = {
  overdue:     { label: '已超期',     icon: 'icon-error',   tone: 'danger'  },
  arrivedLate: { label: '到货超期',   icon: 'icon-clock',   tone: 'orange'  },
  warn:        { label: '预警',       icon: 'icon-warning', tone: 'amber'   },
  ok:          { label: '正常',       icon: 'icon-truck',   tone: 'neutral' },
  doneLate:    { label: '曾超期完成', icon: 'icon-history', tone: 'amber'   },
  doneOk:      { label: '已按时完成', icon: 'icon-check',   tone: 'green'   }
};

const SUPPLIERS = [
  '华东智造精密', '南方云仓物流链', '捷顺光电科技', '博远工业耗材', '晨光办公集采',
  '鼎力包装材料', '恒瑞医疗器械', '泰安冷链食品', '锐驰汽车配件', '远航家居供应链'
];

const ITEMS = [
  '工业级温湿度传感器 × 120套', '高强度瓦楞纸箱(大号) × 5000件', '无尘室防静电服 × 300套',
  'A4高速打印纸70g × 800箱', 'LED防爆照明灯具 × 60台', '冷链蓄冷冰排 × 2000个',
  '精密伺服电机模组 × 24台', '医用一次性丁腈手套 × 400箱', '商用不锈钢货架 × 45组',
  '新能源充电线束总成 × 150条', '高精度条码扫描枪 × 80台', '环保可降解缓冲气柱袋 × 3000米'
];

/* ---- 日期与确定性随机数工具 ---- */

const DAY_MS = 86400000;
const _now = new Date();
/* 所有示例日期以打开页面当日零点为基准回推（PRD 7.1），统一用 UTC 避免时区误差 */
const TODAY = new Date(Date.UTC(_now.getFullYear(), _now.getMonth(), _now.getDate()));

function addDays(date, days) {
  return new Date(date.getTime() + days * DAY_MS);
}

function diffDays(a, b) {
  return Math.round((a.getTime() - b.getTime()) / DAY_MS);
}

function fmtDate(d) {
  if (!d) return '—';
  const y = d.getUTCFullYear();
  const m = String(d.getUTCMonth() + 1).padStart(2, '0');
  const day = String(d.getUTCDate()).padStart(2, '0');
  return `${y}-${m}-${day}`;
}

function parseDateInput(str) {
  if (!str) return null;
  const [y, m, d] = str.split('-').map(Number);
  if (!y || !m || !d) return null;
  return new Date(Date.UTC(y, m - 1, d));
}

function fmtRMB(val) {
  return '¥' + Number(val).toLocaleString('zh-CN', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
}

function mulberry32(seed) {
  let a = seed >>> 0;
  return function () {
    a |= 0; a = (a + 0x6D2B79F5) | 0;
    let t = Math.imul(a ^ (a >>> 15), 1 | a);
    t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t;
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

const rand = mulberry32(20261202);
function randInt(min, max) {
  return Math.floor(rand() * (max - min + 1)) + min;
}
function pick(arr) {
  return arr[Math.floor(rand() * arr.length)];
}
function reasonForStage(stage) {
  const list = Object.keys(DELAY_REASONS).filter(r => DELAY_REASONS[r].stage === stage);
  return list.length ? pick(list) : '干线运输延误';
}

/* ---- 确定性 150 单模拟数据生成（50 在途 + 100 已完成）---- */

function generateOrders() {
  const orders = [];
  let seq = 1;

  function nextId(date) {
    const ymd = fmtDate(date).replace(/-/g, '');
    return `PO-${ymd}-${String(seq++).padStart(3, '0')}`;
  }

  // 50 条在途单：显式覆盖各环节 × 风险配额
  const inTransitPlan = [
    { stageIdx: 0, risk: 'overdue', count: 3 },
    { stageIdx: 0, risk: 'warn', count: 3 },
    { stageIdx: 0, risk: 'ok', count: 5 },
    { stageIdx: 1, risk: 'overdue', count: 3 },
    { stageIdx: 1, risk: 'warn', count: 3 },
    { stageIdx: 1, risk: 'ok', count: 4 },
    { stageIdx: 2, risk: 'overdue', count: 4 },
    { stageIdx: 2, risk: 'warn', count: 3 },
    { stageIdx: 2, risk: 'ok', count: 5 },
    { stageIdx: 3, risk: 'arrivedLate', count: 3 },
    { stageIdx: 3, risk: 'warn', count: 2 },
    { stageIdx: 3, risk: 'ok', count: 4 },
    { stageIdx: 4, risk: 'arrivedLate', count: 3 },
    { stageIdx: 4, risk: 'warn', count: 2 },
    { stageIdx: 4, risk: 'ok', count: 3 }
  ];

  inTransitPlan.forEach(plan => {
    for (let i = 0; i < plan.count; i++) {
      const supplier = SUPPLIERS[(seq + i) % SUPPLIERS.length];
      const item = ITEMS[(seq * 3 + i) % ITEMS.length];
      const amount = randInt(8, 260) * 500;

      const stageDurations = [];
      let dwell = 1;
      let plannedArrivalDate;
      let actualArrivalDate = null;
      let delayReason = null;

      if (plan.risk === 'overdue') {
        const overdueDays = [2, 4, 6, 9, 13, 18][i % 6];
        dwell = randInt(3, 8);
        for (let s = 0; s < plan.stageIdx; s++) stageDurations.push(randInt(1, 3));
        plannedArrivalDate = addDays(TODAY, -overdueDays);
        delayReason = reasonForStage(STAGES[plan.stageIdx]);
      } else if (plan.risk === 'arrivedLate') {
        const lateDays = [2, 5, 10][i % 3];
        dwell = randInt(2, 6);
        for (let s = 0; s < plan.stageIdx; s++) stageDurations.push(randInt(2, 4));
        actualArrivalDate = addDays(TODAY, -(plan.stageIdx === 3 ? dwell : dwell + randInt(1, 2)));
        plannedArrivalDate = addDays(actualArrivalDate, -lateDays);
        delayReason = reasonForStage(STAGES[plan.stageIdx]);
      } else if (plan.risk === 'warn') {
        for (let s = 0; s < plan.stageIdx; s++) stageDurations.push(randInt(1, 2));
        if (plan.stageIdx <= 1 && i % 2 === 0) {
          // 临期预警：距计划到货 ≤ 2 天
          dwell = randInt(1, 2);
          plannedArrivalDate = addDays(TODAY, randInt(0, 2));
        } else {
          // 滞留超均值预警
          dwell = randInt(7, 11);
          plannedArrivalDate = addDays(TODAY, randInt(4, 10));
        }
        if (plan.stageIdx >= 3) {
          actualArrivalDate = addDays(TODAY, -(plan.stageIdx === 3 ? dwell : dwell + 1));
          if (actualArrivalDate > plannedArrivalDate) plannedArrivalDate = addDays(actualArrivalDate, 2);
        }
      } else {
        // ok
        dwell = randInt(0, 2);
        for (let s = 0; s < plan.stageIdx; s++) stageDurations.push(randInt(1, 2));
        plannedArrivalDate = addDays(TODAY, randInt(4, 15));
        if (plan.stageIdx >= 3) {
          actualArrivalDate = addDays(TODAY, -(plan.stageIdx === 3 ? dwell : dwell + 1));
        }
      }

      const totalPast = stageDurations.reduce((a, b) => a + b, 0) + dwell;
      const acceptDate = addDays(TODAY, -totalPast);
      const orderDate = addDays(acceptDate, -randInt(1, 2));

      const stageHistory = [];
      let cur = acceptDate;
      for (let s = 0; s <= plan.stageIdx; s++) {
        stageHistory.push({ stage: STAGES[s], ts: cur });
        if (s < plan.stageIdx) cur = addDays(cur, stageDurations[s]);
      }

      orders.push({
        orderId: nextId(orderDate),
        supplier,
        item,
        amount,
        orderDate,
        acceptDate,
        plannedArrivalDate,
        actualArrivalDate,
        completedTs: null,
        stageHistory,
        delayReason,
        _expectedRisk: plan.risk
      });
    }
  });

  // 100 条已完成单：10 家供应商 × 10 单，按时率梯度分布（60% ~ 100%，共 84 按时 / 16 曾超期）
  const supplierOnTimeTargets = [10, 10, 9, 9, 9, 8, 8, 8, 7, 6];
  SUPPLIERS.forEach((supplier, sIdx) => {
    const onTimeQuota = supplierOnTimeTargets[sIdx];
    for (let j = 0; j < 10; j++) {
      const isOnTime = j < onTimeQuota;
      const completedAgo = randInt(2, 165);
      const completedTs = addDays(TODAY, -completedAgo);
      const d0 = randInt(1, 3), d1 = randInt(1, 2), d2 = randInt(2, 5), d3 = randInt(1, 2), d4 = randInt(1, 2);
      const acceptDate = addDays(completedTs, -(d0 + d1 + d2 + d3 + d4));
      const orderDate = addDays(acceptDate, -randInt(1, 2));
      const actualArrivalDate = addDays(acceptDate, d0 + d1 + d2);
      const plannedArrivalDate = isOnTime
        ? addDays(actualArrivalDate, randInt(0, 3))
        : addDays(actualArrivalDate, -randInt(2, 9));

      const stageHistory = [
        { stage: '备货中', ts: acceptDate },
        { stage: '待发货', ts: addDays(acceptDate, d0) },
        { stage: '运输中', ts: addDays(acceptDate, d0 + d1) },
        { stage: '已到货', ts: actualArrivalDate },
        { stage: '待验收', ts: addDays(actualArrivalDate, d3) },
        { stage: '已完成', ts: completedTs }
      ];

      const delayStage = pick(['备货中', '待发货', '运输中', '已到货', '待验收']);
      const delayReason = isOnTime ? null : reasonForStage(delayStage);

      orders.push({
        orderId: nextId(orderDate),
        supplier,
        item: ITEMS[(sIdx * 7 + j) % ITEMS.length],
        amount: randInt(10, 220) * 500,
        orderDate,
        acceptDate,
        plannedArrivalDate,
        actualArrivalDate,
        completedTs,
        stageHistory,
        delayReason,
        _expectedRisk: isOnTime ? 'doneOk' : 'doneLate'
      });
    }
  });

  return orders;
}

/* ---- 各环节历史滞留均值（STAGE_AVG，预警滞留阈值基线）---- */

function computeStageAvg(orders) {
  const avg = {};
  IN_TRANSIT_STAGES.forEach(stage => {
    let sum = 0, cnt = 0;
    orders.forEach(o => {
      const idx = o.stageHistory.findIndex(h => h.stage === stage);
      if (idx === -1) return;
      const start = o.stageHistory[idx].ts;
      const end = (idx + 1 < o.stageHistory.length) ? o.stageHistory[idx + 1].ts : TODAY;
      sum += Math.max(0, diffDays(end, start));
      cnt++;
    });
    avg[stage] = cnt ? +(sum / cnt).toFixed(1) : 2.0;
  });
  return avg;
}

/* ---- 派生字段与风险分类（PRD 4.2 口径，不由数据源提供）+ 校验护栏 ----
 * 对传入的订单数组就地计算 _cls；全部通过后才更新全局 STAGE_AVG。
 * 任一护栏不通过直接抛错（调用方决定回退或暴露）。
 */
function finalizeOrders(orders) {
  const avg = computeStageAvg(orders);

  orders.forEach(o => {
    // 护栏 1：时间线首环节必须为"备货中"且时间戳单调递增
    if (!o.stageHistory.length || o.stageHistory[0].stage !== '备货中') {
      throw new Error(`Invalid stageHistory start for ${o.orderId}`);
    }
    for (let i = 1; i < o.stageHistory.length; i++) {
      if (o.stageHistory[i].ts < o.stageHistory[i - 1].ts) {
        throw new Error(`Non-monotonic stageHistory for ${o.orderId}`);
      }
    }

    const lastEntry = o.stageHistory[o.stageHistory.length - 1];
    const currentStage = lastEntry.stage;
    const isCompleted = currentStage === '已完成';
    const dwellDays = isCompleted ? null : Math.max(0, diffDays(TODAY, lastEntry.ts));
    const transitDays = isCompleted ? null : Math.max(0, diffDays(TODAY, o.acceptDate));

    let risk = 'ok';
    let overdueDays = 0;
    const remainDays = diffDays(o.plannedArrivalDate, TODAY);

    if (isCompleted) {
      if (o.actualArrivalDate > o.plannedArrivalDate) {
        risk = 'doneLate';
        overdueDays = diffDays(o.actualArrivalDate, o.plannedArrivalDate);
      } else {
        risk = 'doneOk';
      }
    } else {
      const isPreArrival = ['备货中', '待发货', '运输中'].includes(currentStage);
      if (isPreArrival && TODAY > o.plannedArrivalDate) {
        risk = 'overdue';
        overdueDays = diffDays(TODAY, o.plannedArrivalDate);
      } else if (!isPreArrival && o.actualArrivalDate && o.actualArrivalDate > o.plannedArrivalDate) {
        risk = 'arrivedLate';
        overdueDays = diffDays(o.actualArrivalDate, o.plannedArrivalDate);
      } else {
        const stageAvg = avg[currentStage] || 2;
        const warnByDue = ['备货中', '待发货'].includes(currentStage) && remainDays <= 2;
        const warnByDwell = dwellDays > Math.max(stageAvg * 1.5, stageAvg + 2);
        risk = (warnByDue || warnByDwell) ? 'warn' : 'ok';
      }
    }

    const isLate = ['overdue', 'arrivedLate', 'doneLate'].includes(risk);

    // 护栏 2：仅对内置模拟数据（带 _expectedRisk 配额）强制执行归因完整性；
    // 真实数据允许"误期但尚未归因"（delayReason 为空）——订单会随时间自然转为超期，
    // 归因是事后人工/流程补录的，不能因此判整批数据非法。
    if (o._expectedRisk) {
      if (isLate && !o.delayReason) {
        throw new Error(`Missing delayReason for late order ${o.orderId}`);
      }
      if (!isLate && o.delayReason) {
        throw new Error(`Unexpected delayReason on non-late order ${o.orderId}`);
      }
      // 护栏 3：模拟数据的配额预期校验
      if (o._expectedRisk !== risk) {
        throw new Error(`Risk mismatch for ${o.orderId}: expected ${o._expectedRisk}, got ${risk}`);
      }
    }

    o._cls = {
      currentStage,
      isCompleted,
      dwellDays,
      transitDays,
      risk,
      overdueDays,
      remainDays,
      isLate,
      isInTransitOverdue: risk === 'overdue' || risk === 'arrivedLate',
      cycleDays: isCompleted ? diffDays(o.actualArrivalDate, o.acceptDate) : null
    };
  });

  STAGE_AVG = avg;
}

/* ---- 全局数据（let：API 加载成功后被真实数据替换）---- */

let ORDERS = generateOrders();
let STAGE_AVG = {};
finalizeOrders(ORDERS);

/* ---- 数据源：API 优先（PRD 8.1 v1.1 真实数据接入），失败回退内置模拟数据 ----
 * 页面由后端托管时用同源相对路径；双击 file:// 打开时指向本机后端。
 */
const API_URL = (typeof location !== 'undefined' && /^https?:$/.test(location.protocol))
  ? '/api/orders'
  : 'http://127.0.0.1:3000/api/orders';

async function loadOrdersFromApi(url, timeoutMs, headers) {
  const ctrl = new AbortController();
  const timer = setTimeout(() => ctrl.abort(), timeoutMs || 2500);
  try {
    const res = await fetch(url || API_URL, {
      signal: ctrl.signal,
      headers: headers || {},
      credentials: 'same-origin' // 同源请求自动携带 httpOnly 会话 cookie
    });
    if (res.status === 401) {
      const err = new Error('未登录或登录已过期');
      err.status = 401; // 调用方据此跳登录页，而不是回退模拟数据
      throw err;
    }
    if (!res.ok) throw new Error('HTTP ' + res.status);
    const payload = await res.json();
    const raw = payload && payload.orders;
    if (!Array.isArray(raw) || !raw.length) throw new Error('接口返回为空或格式不符');

    const orders = raw.map(r => ({
      orderId: r.orderId,
      supplier: r.supplier,
      item: r.item,
      amount: Number(r.amount),
      orderDate: parseDateInput(r.orderDate),
      acceptDate: parseDateInput(r.acceptDate),
      plannedArrivalDate: parseDateInput(r.plannedArrivalDate),
      actualArrivalDate: parseDateInput(r.actualArrivalDate),
      completedTs: parseDateInput(r.completedTs),
      stageHistory: (r.stageHistory || []).map(h => ({ stage: h.stage, ts: parseDateInput(h.ts) })),
      delayReason: r.delayReason || null
    }));

    finalizeOrders(orders); // 校验护栏不通过会抛错 → 调用方回退模拟数据
    ORDERS = orders;
    return { count: orders.length };
  } finally {
    clearTimeout(timer);
  }
}

/* ---- 历史某时点"仍处超期"口径（PRD 4.2，趋势图 / KPI 环比 / 迷你趋势线共用）---- */

function isOverdueAtDate(order, dt) {
  if (order.acceptDate > dt) return false;
  if (order.plannedArrivalDate >= dt) return false;
  if (order.completedTs && order.completedTs <= dt) return false;
  if (order.actualArrivalDate && order.actualArrivalDate <= order.plannedArrivalDate) return false;
  return true;
}

/* ---- Node 环境导出（浏览器经典脚本场景下跳过）---- */

if (typeof module !== 'undefined' && module.exports) {
  module.exports = {
    STAGES, IN_TRANSIT_STAGES, DELAY_REASONS, RISK_META, SUPPLIERS, ITEMS,
    TODAY, addDays, diffDays, fmtDate, parseDateInput, fmtRMB,
    ORDERS, STAGE_AVG, isOverdueAtDate, generateOrders, finalizeOrders
  };
}
