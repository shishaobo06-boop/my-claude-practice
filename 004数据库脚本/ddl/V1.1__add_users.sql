-- ============================================================================
-- V1.1__add_users.sql — 新增用户账号表（登录/注册，PRD v1.3 能力提前落地）
--
-- 安全原则：
--  · 绝不存明文密码，只存 bcrypt 哈希（由后端 005 在注册时生成）
--  · username 唯一约束，登录名不区分大小写由 collation 决定
--    （utf8mb4_0900_ai_ci 本身不区分大小写）
-- ============================================================================

USE fulfillment;
SET NAMES utf8mb4;

CREATE TABLE IF NOT EXISTS users (
  id            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT COMMENT '主键',
  username      VARCHAR(32)     NOT NULL                COMMENT '登录名，唯一',
  password_hash VARCHAR(100)    NOT NULL                COMMENT 'bcrypt 哈希（60 字符，留余量）',
  display_name  VARCHAR(64)     NULL                    COMMENT '显示名（看板页头展示）',
  created_at    TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP COMMENT '注册时间',
  PRIMARY KEY (id),
  UNIQUE KEY uk_users_username (username)
) ENGINE = InnoDB COMMENT ='用户账号';
