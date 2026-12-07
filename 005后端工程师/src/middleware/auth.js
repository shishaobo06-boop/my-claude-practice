/* ==========================================================================
 * middleware/auth.js — JWT 鉴权
 *
 * 令牌两种携带方式（二选一）：
 *  1. Cookie：fulfillment_token（httpOnly，浏览器登录后自动携带）——页面与前端请求用
 *  2. 请求头：Authorization: Bearer <token>——curl / Postman 等工具调试用
 *
 * 导出：
 *  - authRequired     API 中间件，未通过一律 401
 *  - verifyToken      校验并返回 payload（无效返回 null），页面守卫也用
 *  - TOKEN_COOKIE     cookie 名称常量
 * ========================================================================== */
'use strict';

const jwt = require('jsonwebtoken');

const TOKEN_COOKIE = 'fulfillment_token';

function extractToken(req) {
  const header = req.headers.authorization || '';
  if (header.startsWith('Bearer ')) return header.slice(7);
  if (req.cookies && req.cookies[TOKEN_COOKIE]) return req.cookies[TOKEN_COOKIE];
  return null;
}

function verifyToken(token) {
  if (!token) return null;
  try {
    return jwt.verify(token, process.env.JWT_SECRET);
  } catch (err) {
    return null;
  }
}

function authRequired(req, res, next) {
  const payload = verifyToken(extractToken(req));
  if (!payload) {
    return res.status(401).json({ error: '未登录或登录已过期' });
  }
  req.user = payload;
  next();
}

module.exports = authRequired;
module.exports.verifyToken = verifyToken;
module.exports.TOKEN_COOKIE = TOKEN_COOKIE;
