/* ==========================================================================
 * db.js — MySQL 连接池
 *
 * 为什么用连接池：数据库连接建立成本高（TCP + 认证握手），
 * 池子预先建好一批连接复用，请求来了借一个、用完还回去。
 * 这是所有后端框架的标准做法，面试常问。
 * ========================================================================== */
'use strict';

const mysql = require('mysql2/promise');

const pool = mysql.createPool({
  host: process.env.DB_HOST || '127.0.0.1',
  port: Number(process.env.DB_PORT || 3307),
  user: process.env.DB_USER || 'root',
  password: process.env.DB_PASSWORD || '',
  database: process.env.DB_NAME || 'fulfillment',
  waitForConnections: true,
  connectionLimit: 10,   // 最多 10 个并发连接
  charset: 'utf8mb4'
});

module.exports = pool;
