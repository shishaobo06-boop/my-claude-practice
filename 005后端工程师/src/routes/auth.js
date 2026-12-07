/* ==========================================================================
 * routes/auth.js — 注册 / 登录 / 当前用户
 *
 * 安全设计（面试高频）：
 *  - 密码绝不存明文：注册时用 bcrypt 哈希（带随机盐，同样密码每次哈希结果不同）
 *  - 登录用 bcrypt.compare 比对哈希，且"用户不存在"和"密码错误"返回同一句话，
 *    防止攻击者探测哪些用户名已注册
 *  - 登录成功签发 JWT（12 小时过期），前端之后每次请求带 Authorization: Bearer <token>
 * ========================================================================== */
'use strict';

const express = require('express');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const pool = require('../db');
const authRequired = require('../middleware/auth');
const { TOKEN_COOKIE } = require('../middleware/auth');

const router = express.Router();

const TOKEN_TTL = '12h';
const COOKIE_OPTS = {
  httpOnly: true,          // JS 读不到，防 XSS 窃取令牌
  sameSite: 'lax',         // 防 CSRF 的基本盘
  path: '/',
  maxAge: 12 * 3600 * 1000 // 与 JWT 过期时间一致
};

function signToken(user) {
  return jwt.sign(
    { uid: user.id, username: user.username },
    process.env.JWT_SECRET,
    { expiresIn: TOKEN_TTL }
  );
}

function publicUser(u) {
  return { username: u.username, displayName: u.display_name || u.username };
}

/* 登录/注册成功：写 httpOnly cookie（浏览器自动携带），
 * 同时返回 token 字段方便 curl/Postman 用 Bearer 方式调试 */
function respondWithSession(res, status, user) {
  const token = signToken(user);
  res.cookie(TOKEN_COOKIE, token, COOKIE_OPTS);
  return res.status(status).json({ token, user: publicUser(user) });
}

// POST /api/auth/register —— 注册
router.post('/register', async (req, res, next) => {
  try {
    const { username, password, displayName } = req.body || {};

    if (typeof username !== 'string' || !/^\w{3,32}$/.test(username)) {
      return res.status(400).json({ error: '用户名需为 3~32 位字母、数字或下划线' });
    }
    if (typeof password !== 'string' || password.length < 6 || password.length > 72) {
      return res.status(400).json({ error: '密码长度需为 6~72 位' });
    }

    const passwordHash = await bcrypt.hash(password, 10);
    try {
      const [result] = await pool.query(
        'INSERT INTO users (username, password_hash, display_name) VALUES (?, ?, ?)',
        [username, passwordHash, displayName ? String(displayName).slice(0, 64) : null]
      );
      const user = { id: result.insertId, username, display_name: displayName };
      return respondWithSession(res, 201, user);
    } catch (err) {
      if (err.code === 'ER_DUP_ENTRY') {
        return res.status(409).json({ error: '该用户名已被注册' });
      }
      throw err;
    }
  } catch (err) {
    next(err);
  }
});

// POST /api/auth/login —— 登录
router.post('/login', async (req, res, next) => {
  try {
    const { username, password } = req.body || {};
    if (!username || !password) {
      return res.status(400).json({ error: '请输入用户名和密码' });
    }

    const [rows] = await pool.query('SELECT * FROM users WHERE username = ?', [username]);
    const user = rows[0];
    const ok = user && await bcrypt.compare(password, user.password_hash);
    if (!ok) {
      // 用户不存在与密码错误返回同一提示，防止用户名枚举
      return res.status(401).json({ error: '用户名或密码错误' });
    }

    return respondWithSession(res, 200, user);
  } catch (err) {
    next(err);
  }
});

// POST /api/auth/logout —— 退出：清掉 cookie
router.post('/logout', (req, res) => {
  res.clearCookie(TOKEN_COOKIE, { path: '/' });
  res.json({ ok: true });
});

// GET /api/auth/me —— 校验 token 并返回当前用户（前端启动时自检用）
router.get('/me', authRequired, async (req, res, next) => {
  try {
    const [rows] = await pool.query('SELECT * FROM users WHERE id = ?', [req.user.uid]);
    if (!rows.length) return res.status(401).json({ error: '账号不存在' });
    res.json({ user: publicUser(rows[0]) });
  } catch (err) {
    next(err);
  }
});

module.exports = router;
