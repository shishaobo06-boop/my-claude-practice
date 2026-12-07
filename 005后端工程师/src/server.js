/* ==========================================================================
 * server.js — 服务入口
 *
 * 职责：
 *  1. 提供 REST API（/api/health、/api/orders）
 *  2. 托管前端静态页面（../003前端设计师），前后端同源，天然免 CORS；
 *     同时放开 CORS 头，让 file:// 双击打开的看板也能跨域取到 API
 * ========================================================================== */
'use strict';

require('dotenv').config();

const path = require('path');
const express = require('express');
const cookieParser = require('cookie-parser');
const pool = require('./db');
const ordersRouter = require('./routes/orders');
const authRouter = require('./routes/auth');
const authRequired = require('./middleware/auth');
const { verifyToken, TOKEN_COOKIE } = require('./middleware/auth');

const app = express();
const PORT = Number(process.env.PORT || 3000);

// CORS：允许任何来源读取（本地练习用；生产环境应收敛为白名单域名）
app.use((req, res, next) => {
  res.set('Access-Control-Allow-Origin', '*');
  res.set('Access-Control-Allow-Headers', 'Content-Type, Authorization');
  next();
});
app.use(express.json());
app.use(cookieParser());

// 健康检查：服务活着 + 数据库连通
app.get('/api/health', async (req, res) => {
  try {
    await pool.query('SELECT 1');
    res.json({ ok: true, db: 'up', time: new Date().toISOString() });
  } catch (err) {
    res.status(503).json({ ok: false, db: 'down', error: err.message });
  }
});

app.use('/api/auth', authRouter);

// 业务数据接口一律要求登录（PRD：登录后才可查看）
app.use('/api/orders', authRequired, ordersRouter);

// 托管前端看板（同源部署，浏览器地址栏直接打开 http://localhost:3000）
const FRONTEND_DIR = path.join(__dirname, '..', '..', '003前端设计师');

// 页面级守卫：看板 HTML 本身也要登录后才能拿到（未登录连页面源码都不给）
app.get(['/', '/index.html'], (req, res) => {
  const payload = verifyToken(req.cookies[TOKEN_COOKIE]);
  if (!payload) return res.redirect('/login.html');
  res.sendFile(path.join(FRONTEND_DIR, 'index.html'));
});

app.use(express.static(FRONTEND_DIR, { index: false }));

// API 404
app.use('/api', (req, res) => {
  res.status(404).json({ error: `接口不存在：${req.method} ${req.path}` });
});

// 统一错误处理：SQL 报错等不会把堆栈裸奔给前端
// eslint-disable-next-line no-unused-vars
app.use((err, req, res, next) => {
  console.error(`[${new Date().toISOString()}]`, err.message);
  res.status(500).json({ error: '服务内部错误', detail: err.message });
});

app.listen(PORT, () => {
  console.log(`✔ 履约看板 API 已启动：http://localhost:${PORT}`);
  console.log(`  看板页面：http://localhost:${PORT}/`);
  console.log(`  健康检查：http://localhost:${PORT}/api/health`);
});
