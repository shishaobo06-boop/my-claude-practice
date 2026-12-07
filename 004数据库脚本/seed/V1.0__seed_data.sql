-- ============================================================================
-- V1.0__seed_data.sql — 种子数据（150 单：50 在途 + 100 已完成）
-- 本文件由 tools/export_seed.js 自动生成，请勿手工修改。
-- 生成基准日：2026-12-06（所有日期以该日为"今天"回推）
-- ============================================================================

USE fulfillment;
SET NAMES utf8mb4;

-- 供应商（PRD 7.1：10 家）
INSERT INTO suppliers (id, name) VALUES (1, '华东智造精密');
INSERT INTO suppliers (id, name) VALUES (2, '南方云仓物流链');
INSERT INTO suppliers (id, name) VALUES (3, '捷顺光电科技');
INSERT INTO suppliers (id, name) VALUES (4, '博远工业耗材');
INSERT INTO suppliers (id, name) VALUES (5, '晨光办公集采');
INSERT INTO suppliers (id, name) VALUES (6, '鼎力包装材料');
INSERT INTO suppliers (id, name) VALUES (7, '恒瑞医疗器械');
INSERT INTO suppliers (id, name) VALUES (8, '泰安冷链食品');
INSERT INTO suppliers (id, name) VALUES (9, '锐驰汽车配件');
INSERT INTO suppliers (id, name) VALUES (10, '远航家居供应链');

-- 延迟原因字典（PRD 4.3：七类原因 + 所属环节 + 建议动作）
INSERT INTO delay_reason_dict (reason, stage, suggested_action) VALUES ('缺货待补', '备货中', '联系供应商确认补货到仓时间，必要时协商分批发货优先交付');
INSERT INTO delay_reason_dict (reason, stage, suggested_action) VALUES ('生产排期延误', '备货中', '索取最新排期承诺，评估是否启用备选供应商');
INSERT INTO delay_reason_dict (reason, stage, suggested_action) VALUES ('物流揽收延迟', '待发货', '催促承运商揽收，并确认最新发运计划');
INSERT INTO delay_reason_dict (reason, stage, suggested_action) VALUES ('干线运输延误', '运输中', '跟踪在途轨迹，与物流方确认预计到达时间');
INSERT INTO delay_reason_dict (reason, stage, suggested_action) VALUES ('待预约卸货', '已到货', '协调仓库卸货时段，优先安排超期订单');
INSERT INTO delay_reason_dict (reason, stage, suggested_action) VALUES ('验收排期待安排', '待验收', '尽快安排验收，释放占用库位');
INSERT INTO delay_reason_dict (reason, stage, suggested_action) VALUES ('质检异议处理', '待验收', '组织质检复核，明确处理结论与责任归属');

-- 订单主表（PRD 7.2 字段契约；派生口径不入库，由应用层计算）
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261126-001', 2, 'A4高速打印纸70g × 800箱', 114500.00, '2026-11-26', '2026-11-28', '2026-12-04', NULL, NULL, '缺货待补');
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261201-002', 4, '医用一次性丁腈手套 × 400箱', 8500.00, '2026-12-01', '2026-12-03', '2026-12-02', NULL, NULL, '生产排期延误');
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261128-003', 6, '环保可降解缓冲气柱袋 × 3000米', 117000.00, '2026-11-28', '2026-11-29', '2026-11-30', NULL, NULL, '生产排期延误');
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261203-004', 5, '工业级温湿度传感器 × 120套', 64500.00, '2026-12-03', '2026-12-05', '2026-12-08', NULL, NULL, NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261123-005', 7, 'LED防爆照明灯具 × 60台', 124500.00, '2026-11-23', '2026-11-25', '2026-12-14', NULL, NULL, NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261203-006', 9, '商用不锈钢货架 × 45组', 89500.00, '2026-12-03', '2026-12-04', '2026-12-07', NULL, NULL, NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261204-007', 8, '新能源充电线束总成 × 150条', 60000.00, '2026-12-04', '2026-12-06', '2026-12-21', NULL, NULL, NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261204-008', 10, '高强度瓦楞纸箱(大号) × 5000件', 95500.00, '2026-12-04', '2026-12-05', '2026-12-21', NULL, NULL, NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261203-009', 2, '冷链蓄冷冰排 × 2000个', 86500.00, '2026-12-03', '2026-12-04', '2026-12-10', NULL, NULL, NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261202-010', 4, '新能源充电线束总成 × 150条', 124000.00, '2026-12-02', '2026-12-04', '2026-12-20', NULL, NULL, NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261203-011', 6, '高强度瓦楞纸箱(大号) × 5000件', 92500.00, '2026-12-03', '2026-12-05', '2026-12-18', NULL, NULL, NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261126-012', 3, '工业级温湿度传感器 × 120套', 56500.00, '2026-11-26', '2026-11-27', '2026-12-04', NULL, NULL, '物流揽收延迟');
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261128-013', 5, 'LED防爆照明灯具 × 60台', 121000.00, '2026-11-28', '2026-11-29', '2026-12-02', NULL, NULL, '物流揽收延迟');
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261128-014', 7, '商用不锈钢货架 × 45组', 88500.00, '2026-11-28', '2026-11-30', '2026-11-30', NULL, NULL, '物流揽收延迟');
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261203-015', 6, '新能源充电线束总成 × 150条', 116500.00, '2026-12-03', '2026-12-04', '2026-12-06', NULL, NULL, NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261125-016', 8, '高强度瓦楞纸箱(大号) × 5000件', 59500.00, '2026-11-25', '2026-11-27', '2026-12-10', NULL, NULL, NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261201-017', 10, '冷链蓄冷冰排 × 2000个', 55000.00, '2026-12-01', '2026-12-02', '2026-12-06', NULL, NULL, NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261201-018', 9, '精密伺服电机模组 × 24台', 10500.00, '2026-12-01', '2026-12-02', '2026-12-13', NULL, NULL, NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261203-019', 1, '高精度条码扫描枪 × 80台', 6500.00, '2026-12-03', '2026-12-04', '2026-12-15', NULL, NULL, NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261202-020', 3, '无尘室防静电服 × 300套', 86000.00, '2026-12-02', '2026-12-03', '2026-12-19', NULL, NULL, NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261203-021', 5, '精密伺服电机模组 × 24台', 49000.00, '2026-12-03', '2026-12-04', '2026-12-12', NULL, NULL, NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261126-022', 3, '精密伺服电机模组 × 24台', 87000.00, '2026-11-26', '2026-11-28', '2026-12-04', NULL, NULL, '干线运输延误');
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261122-023', 5, '高精度条码扫描枪 × 80台', 53000.00, '2026-11-22', '2026-11-24', '2026-12-02', NULL, NULL, '干线运输延误');
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261122-024', 7, '无尘室防静电服 × 300套', 30500.00, '2026-11-22', '2026-11-24', '2026-11-30', NULL, NULL, '干线运输延误');
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261127-025', 9, '精密伺服电机模组 × 24台', 69000.00, '2026-11-27', '2026-11-29', '2026-11-27', NULL, NULL, '干线运输延误');
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261122-026', 7, '精密伺服电机模组 × 24台', 11500.00, '2026-11-22', '2026-11-24', '2026-12-16', NULL, NULL, NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261123-027', 9, '高精度条码扫描枪 × 80台', 92000.00, '2026-11-23', '2026-11-24', '2026-12-12', NULL, NULL, NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261121-028', 1, '无尘室防静电服 × 300套', 26000.00, '2026-11-21', '2026-11-23', '2026-12-10', NULL, NULL, NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261129-029', 10, 'A4高速打印纸70g × 800箱', 84000.00, '2026-11-29', '2026-12-01', '2026-12-20', NULL, NULL, NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261202-030', 2, '医用一次性丁腈手套 × 400箱', 97500.00, '2026-12-02', '2026-12-03', '2026-12-11', NULL, NULL, NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261202-031', 4, '环保可降解缓冲气柱袋 × 3000米', 97000.00, '2026-12-02', '2026-12-03', '2026-12-11', NULL, NULL, NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261130-032', 6, 'A4高速打印纸70g × 800箱', 14500.00, '2026-11-30', '2026-12-01', '2026-12-11', NULL, NULL, NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261203-033', 8, '医用一次性丁腈手套 × 400箱', 95000.00, '2026-12-03', '2026-12-04', '2026-12-16', NULL, NULL, NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261119-034', 5, '精密伺服电机模组 × 24台', 67000.00, '2026-11-19', '2026-11-21', '2026-11-30', '2026-12-02', NULL, '待预约卸货');
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261119-035', 7, '高精度条码扫描枪 × 80台', 114000.00, '2026-11-19', '2026-11-21', '2026-11-27', '2026-12-02', NULL, '待预约卸货');
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261123-036', 9, '无尘室防静电服 × 300套', 43500.00, '2026-11-23', '2026-11-25', '2026-11-24', '2026-12-04', NULL, '待预约卸货');
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261123-037', 8, 'A4高速打印纸70g × 800箱', 92500.00, '2026-11-23', '2026-11-24', '2026-12-11', '2026-11-29', NULL, NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261119-038', 10, '医用一次性丁腈手套 × 400箱', 87500.00, '2026-11-19', '2026-11-21', '2026-12-11', '2026-11-27', NULL, NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261129-039', 10, '新能源充电线束总成 × 150条', 80500.00, '2026-11-29', '2026-11-30', '2026-12-10', '2026-12-05', NULL, NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261201-040', 2, '高强度瓦楞纸箱(大号) × 5000件', 113000.00, '2026-12-01', '2026-12-02', '2026-12-13', '2026-12-05', NULL, NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261201-041', 4, '冷链蓄冷冰排 × 2000个', 26000.00, '2026-12-01', '2026-12-02', '2026-12-10', '2026-12-06', NULL, NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261129-042', 6, '新能源充电线束总成 × 150条', 113000.00, '2026-11-29', '2026-11-30', '2026-12-11', '2026-12-05', NULL, NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261119-043', 4, '新能源充电线束总成 × 150条', 108500.00, '2026-11-19', '2026-11-20', '2026-11-30', '2026-12-02', NULL, '质检异议处理');
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261115-044', 6, '高强度瓦楞纸箱(大号) × 5000件', 116000.00, '2026-11-15', '2026-11-17', '2026-11-24', '2026-11-29', NULL, '验收排期待安排');
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261116-045', 8, '冷链蓄冷冰排 × 2000个', 130000.00, '2026-11-16', '2026-11-17', '2026-11-19', '2026-11-29', NULL, '验收排期待安排');
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261122-046', 7, '精密伺服电机模组 × 24台', 50000.00, '2026-11-22', '2026-11-23', '2026-12-12', '2026-11-28', NULL, NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261117-047', 9, '高精度条码扫描枪 × 80台', 124000.00, '2026-11-17', '2026-11-19', '2026-12-13', '2026-11-24', NULL, NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261126-048', 9, '工业级温湿度传感器 × 120套', 68000.00, '2026-11-26', '2026-11-28', '2026-12-12', '2026-12-03', NULL, NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261126-049', 1, 'LED防爆照明灯具 × 60台', 36500.00, '2026-11-26', '2026-11-28', '2026-12-16', '2026-12-04', NULL, NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261126-050', 3, '商用不锈钢货架 × 45组', 10000.00, '2026-11-26', '2026-11-27', '2026-12-10', '2026-12-03', NULL, NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260909-051', 1, '工业级温湿度传感器 × 120套', 102000.00, '2026-09-09', '2026-09-11', '2026-09-19', '2026-09-18', '2026-09-20', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260710-052', 1, '高强度瓦楞纸箱(大号) × 5000件', 82000.00, '2026-07-10', '2026-07-12', '2026-07-25', '2026-07-22', '2026-07-25', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260723-053', 1, '无尘室防静电服 × 300套', 99500.00, '2026-07-23', '2026-07-25', '2026-08-03', '2026-07-31', '2026-08-03', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260908-054', 1, 'A4高速打印纸70g × 800箱', 17000.00, '2026-09-08', '2026-09-10', '2026-09-18', '2026-09-15', '2026-09-18', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260626-055', 1, 'LED防爆照明灯具 × 60台', 108500.00, '2026-06-26', '2026-06-28', '2026-07-07', '2026-07-04', '2026-07-08', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260918-056', 1, '冷链蓄冷冰排 × 2000个', 57000.00, '2026-09-18', '2026-09-20', '2026-09-28', '2026-09-28', '2026-09-30', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260804-057', 1, '精密伺服电机模组 × 24台', 35500.00, '2026-08-04', '2026-08-06', '2026-08-14', '2026-08-12', '2026-08-14', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261008-058', 1, '医用一次性丁腈手套 × 400箱', 5500.00, '2026-10-08', '2026-10-09', '2026-10-17', '2026-10-16', '2026-10-19', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261109-059', 1, '商用不锈钢货架 × 45组', 19000.00, '2026-11-09', '2026-11-11', '2026-11-20', '2026-11-18', '2026-11-21', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260726-060', 1, '新能源充电线束总成 × 150条', 45500.00, '2026-07-26', '2026-07-28', '2026-08-08', '2026-08-05', '2026-08-09', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261025-061', 2, '医用一次性丁腈手套 × 400箱', 50000.00, '2026-10-25', '2026-10-27', '2026-11-05', '2026-11-04', '2026-11-07', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260912-062', 2, '商用不锈钢货架 × 45组', 34500.00, '2026-09-12', '2026-09-13', '2026-09-22', '2026-09-19', '2026-09-22', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261012-063', 2, '新能源充电线束总成 × 150条', 61000.00, '2026-10-12', '2026-10-14', '2026-10-24', '2026-10-23', '2026-10-26', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261121-064', 2, '高精度条码扫描枪 × 80台', 62000.00, '2026-11-21', '2026-11-23', '2026-11-29', '2026-11-29', '2026-12-03', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260801-065', 2, '环保可降解缓冲气柱袋 × 3000米', 53500.00, '2026-08-01', '2026-08-02', '2026-08-11', '2026-08-10', '2026-08-13', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260925-066', 2, '工业级温湿度传感器 × 120套', 80500.00, '2026-09-25', '2026-09-26', '2026-10-05', '2026-10-02', '2026-10-06', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260821-067', 2, '高强度瓦楞纸箱(大号) × 5000件', 57000.00, '2026-08-21', '2026-08-22', '2026-08-27', '2026-08-26', '2026-08-29', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260612-068', 2, '无尘室防静电服 × 300套', 57000.00, '2026-06-12', '2026-06-13', '2026-06-25', '2026-06-22', '2026-06-26', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261006-069', 2, 'A4高速打印纸70g × 800箱', 26000.00, '2026-10-06', '2026-10-07', '2026-10-20', '2026-10-17', '2026-10-20', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260907-070', 2, 'LED防爆照明灯具 × 60台', 67000.00, '2026-09-07', '2026-09-08', '2026-09-16', '2026-09-15', '2026-09-17', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261024-071', 3, '无尘室防静电服 × 300套', 83500.00, '2026-10-24', '2026-10-26', '2026-11-05', '2026-11-04', '2026-11-07', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260925-072', 3, 'A4高速打印纸70g × 800箱', 99000.00, '2026-09-25', '2026-09-26', '2026-10-06', '2026-10-05', '2026-10-08', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261022-073', 3, 'LED防爆照明灯具 × 60台', 26500.00, '2026-10-22', '2026-10-23', '2026-11-02', '2026-11-01', '2026-11-04', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261107-074', 3, '冷链蓄冷冰排 × 2000个', 49000.00, '2026-11-07', '2026-11-09', '2026-11-18', '2026-11-15', '2026-11-19', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261018-075', 3, '精密伺服电机模组 × 24台', 41500.00, '2026-10-18', '2026-10-20', '2026-10-29', '2026-10-27', '2026-10-30', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261118-076', 3, '医用一次性丁腈手套 × 400箱', 80000.00, '2026-11-18', '2026-11-20', '2026-11-28', '2026-11-27', '2026-11-30', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260818-077', 3, '商用不锈钢货架 × 45组', 89000.00, '2026-08-18', '2026-08-19', '2026-08-28', '2026-08-28', '2026-08-31', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260629-078', 3, '新能源充电线束总成 × 150条', 107000.00, '2026-06-29', '2026-07-01', '2026-07-08', '2026-07-08', '2026-07-11', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260904-079', 3, '高精度条码扫描枪 × 80台', 78500.00, '2026-09-04', '2026-09-05', '2026-09-14', '2026-09-14', '2026-09-16', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260715-080', 3, '环保可降解缓冲气柱袋 × 3000米', 34500.00, '2026-07-15', '2026-07-17', '2026-07-19', '2026-07-24', '2026-07-27', '缺货待补');
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261031-081', 4, '新能源充电线束总成 × 150条', 60000.00, '2026-10-31', '2026-11-01', '2026-11-12', '2026-11-09', '2026-11-13', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260705-082', 4, '高精度条码扫描枪 × 80台', 95500.00, '2026-07-05', '2026-07-07', '2026-07-13', '2026-07-13', '2026-07-16', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261021-083', 4, '环保可降解缓冲气柱袋 × 3000米', 29500.00, '2026-10-21', '2026-10-22', '2026-10-31', '2026-10-28', '2026-11-01', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260826-084', 4, '工业级温湿度传感器 × 120套', 77500.00, '2026-08-26', '2026-08-27', '2026-09-01', '2026-08-31', '2026-09-04', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260925-085', 4, '高强度瓦楞纸箱(大号) × 5000件', 90000.00, '2026-09-25', '2026-09-26', '2026-10-03', '2026-10-02', '2026-10-06', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261117-086', 4, '无尘室防静电服 × 300套', 56500.00, '2026-11-17', '2026-11-18', '2026-11-28', '2026-11-25', '2026-11-28', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260713-087', 4, 'A4高速打印纸70g × 800箱', 91500.00, '2026-07-13', '2026-07-14', '2026-07-22', '2026-07-19', '2026-07-23', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260915-088', 4, 'LED防爆照明灯具 × 60台', 85500.00, '2026-09-15', '2026-09-17', '2026-09-26', '2026-09-25', '2026-09-28', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260706-089', 4, '冷链蓄冷冰排 × 2000个', 65000.00, '2026-07-06', '2026-07-08', '2026-07-19', '2026-07-16', '2026-07-18', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260905-090', 4, '精密伺服电机模组 × 24台', 69000.00, '2026-09-05', '2026-09-07', '2026-09-13', '2026-09-15', '2026-09-19', '缺货待补');
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260919-091', 5, 'LED防爆照明灯具 × 60台', 25500.00, '2026-09-19', '2026-09-21', '2026-09-28', '2026-09-28', '2026-10-01', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260715-092', 5, '冷链蓄冷冰排 × 2000个', 75000.00, '2026-07-15', '2026-07-16', '2026-07-27', '2026-07-24', '2026-07-26', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261009-093', 5, '精密伺服电机模组 × 24台', 79000.00, '2026-10-09', '2026-10-10', '2026-10-19', '2026-10-17', '2026-10-19', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260815-094', 5, '医用一次性丁腈手套 × 400箱', 84500.00, '2026-08-15', '2026-08-17', '2026-08-25', '2026-08-25', '2026-08-27', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260906-095', 5, '商用不锈钢货架 × 45组', 85000.00, '2026-09-06', '2026-09-08', '2026-09-17', '2026-09-14', '2026-09-17', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261109-096', 5, '新能源充电线束总成 × 150条', 107500.00, '2026-11-09', '2026-11-11', '2026-11-20', '2026-11-19', '2026-11-21', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260821-097', 5, '高精度条码扫描枪 × 80台', 36500.00, '2026-08-21', '2026-08-22', '2026-09-01', '2026-08-30', '2026-09-02', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261013-098', 5, '环保可降解缓冲气柱袋 × 3000米', 58500.00, '2026-10-13', '2026-10-14', '2026-10-19', '2026-10-19', '2026-10-22', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260816-099', 5, '工业级温湿度传感器 × 120套', 70500.00, '2026-08-16', '2026-08-18', '2026-08-28', '2026-08-25', '2026-08-28', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261021-100', 5, '高强度瓦楞纸箱(大号) × 5000件', 35500.00, '2026-10-21', '2026-10-22', '2026-10-28', '2026-10-30', '2026-11-03', '待预约卸货');
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260801-101', 6, '环保可降解缓冲气柱袋 × 3000米', 77000.00, '2026-08-01', '2026-08-02', '2026-08-09', '2026-08-09', '2026-08-11', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260929-102', 6, '工业级温湿度传感器 × 120套', 77500.00, '2026-09-29', '2026-10-01', '2026-10-10', '2026-10-07', '2026-10-09', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260909-103', 6, '高强度瓦楞纸箱(大号) × 5000件', 94500.00, '2026-09-09', '2026-09-10', '2026-09-18', '2026-09-17', '2026-09-20', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260705-104', 6, '无尘室防静电服 × 300套', 103500.00, '2026-07-05', '2026-07-06', '2026-07-15', '2026-07-15', '2026-07-19', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260810-105', 6, 'A4高速打印纸70g × 800箱', 68000.00, '2026-08-10', '2026-08-11', '2026-08-21', '2026-08-20', '2026-08-23', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260725-106', 6, 'LED防爆照明灯具 × 60台', 31500.00, '2026-07-25', '2026-07-27', '2026-08-07', '2026-08-04', '2026-08-07', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261105-107', 6, '冷链蓄冷冰排 × 2000个', 13000.00, '2026-11-05', '2026-11-07', '2026-11-14', '2026-11-12', '2026-11-15', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261015-108', 6, '精密伺服电机模组 × 24台', 80500.00, '2026-10-15', '2026-10-17', '2026-10-27', '2026-10-25', '2026-10-28', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261117-109', 6, '医用一次性丁腈手套 × 400箱', 28000.00, '2026-11-17', '2026-11-18', '2026-11-18', '2026-11-27', '2026-11-30', '待预约卸货');
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260630-110', 6, '商用不锈钢货架 × 45组', 40500.00, '2026-06-30', '2026-07-02', '2026-07-04', '2026-07-11', '2026-07-14', '验收排期待安排');
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260907-111', 7, '精密伺服电机模组 × 24台', 40000.00, '2026-09-07', '2026-09-08', '2026-09-17', '2026-09-16', '2026-09-18', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260714-112', 7, '医用一次性丁腈手套 × 400箱', 33500.00, '2026-07-14', '2026-07-15', '2026-07-23', '2026-07-21', '2026-07-25', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260806-113', 7, '商用不锈钢货架 × 45组', 23000.00, '2026-08-06', '2026-08-08', '2026-08-15', '2026-08-14', '2026-08-16', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260725-114', 7, '新能源充电线束总成 × 150条', 10500.00, '2026-07-25', '2026-07-26', '2026-08-04', '2026-08-01', '2026-08-04', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260717-115', 7, '高精度条码扫描枪 × 80台', 7000.00, '2026-07-17', '2026-07-18', '2026-07-24', '2026-07-23', '2026-07-25', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260716-116', 7, '环保可降解缓冲气柱袋 × 3000米', 80500.00, '2026-07-16', '2026-07-17', '2026-07-28', '2026-07-26', '2026-07-29', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261013-117', 7, '工业级温湿度传感器 × 120套', 54500.00, '2026-10-13', '2026-10-14', '2026-10-21', '2026-10-21', '2026-10-24', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261030-118', 7, '高强度瓦楞纸箱(大号) × 5000件', 42000.00, '2026-10-30', '2026-11-01', '2026-11-08', '2026-11-08', '2026-11-11', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260802-119', 7, '无尘室防静电服 × 300套', 57000.00, '2026-08-02', '2026-08-04', '2026-08-08', '2026-08-12', '2026-08-15', '验收排期待安排');
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260824-120', 7, 'A4高速打印纸70g × 800箱', 21500.00, '2026-08-24', '2026-08-25', '2026-08-30', '2026-09-01', '2026-09-03', '待预约卸货');
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261004-121', 8, '高强度瓦楞纸箱(大号) × 5000件', 85000.00, '2026-10-04', '2026-10-05', '2026-10-17', '2026-10-14', '2026-10-17', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261010-122', 8, '无尘室防静电服 × 300套', 34500.00, '2026-10-10', '2026-10-11', '2026-10-18', '2026-10-16', '2026-10-19', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260910-123', 8, 'A4高速打印纸70g × 800箱', 55500.00, '2026-09-10', '2026-09-12', '2026-09-24', '2026-09-21', '2026-09-23', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261113-124', 8, 'LED防爆照明灯具 × 60台', 85500.00, '2026-11-13', '2026-11-15', '2026-11-26', '2026-11-23', '2026-11-25', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260719-125', 8, '冷链蓄冷冰排 × 2000个', 65500.00, '2026-07-19', '2026-07-20', '2026-07-29', '2026-07-28', '2026-07-30', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261018-126', 8, '精密伺服电机模组 × 24台', 70000.00, '2026-10-18', '2026-10-20', '2026-10-28', '2026-10-25', '2026-10-29', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260923-127', 8, '医用一次性丁腈手套 × 400箱', 91500.00, '2026-09-23', '2026-09-25', '2026-10-03', '2026-10-01', '2026-10-04', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261004-128', 8, '商用不锈钢货架 × 45组', 90500.00, '2026-10-04', '2026-10-06', '2026-10-17', '2026-10-15', '2026-10-18', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261010-129', 8, '新能源充电线束总成 × 150条', 35000.00, '2026-10-10', '2026-10-11', '2026-10-12', '2026-10-18', '2026-10-21', '干线运输延误');
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260805-130', 8, '高精度条码扫描枪 × 80台', 95500.00, '2026-08-05', '2026-08-06', '2026-08-03', '2026-08-11', '2026-08-13', '待预约卸货');
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260804-131', 9, '商用不锈钢货架 × 45组', 68000.00, '2026-08-04', '2026-08-06', '2026-08-16', '2026-08-13', '2026-08-16', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260705-132', 9, '新能源充电线束总成 × 150条', 59500.00, '2026-07-05', '2026-07-06', '2026-07-17', '2026-07-14', '2026-07-17', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260625-133', 9, '高精度条码扫描枪 × 80台', 89500.00, '2026-06-25', '2026-06-26', '2026-07-05', '2026-07-03', '2026-07-05', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260823-134', 9, '环保可降解缓冲气柱袋 × 3000米', 86500.00, '2026-08-23', '2026-08-24', '2026-08-30', '2026-08-30', '2026-09-02', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261108-135', 9, '工业级温湿度传感器 × 120套', 83500.00, '2026-11-08', '2026-11-10', '2026-11-16', '2026-11-16', '2026-11-19', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260809-136', 9, '高强度瓦楞纸箱(大号) × 5000件', 45000.00, '2026-08-09', '2026-08-10', '2026-08-19', '2026-08-16', '2026-08-19', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261023-137', 9, '无尘室防静电服 × 300套', 77500.00, '2026-10-23', '2026-10-25', '2026-11-02', '2026-11-02', '2026-11-05', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260817-138', 9, 'A4高速打印纸70g × 800箱', 6000.00, '2026-08-17', '2026-08-19', '2026-08-18', '2026-08-27', '2026-08-31', '待预约卸货');
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260915-139', 9, 'LED防爆照明灯具 × 60台', 7000.00, '2026-09-15', '2026-09-17', '2026-09-22', '2026-09-26', '2026-09-29', '待预约卸货');
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261112-140', 9, '冷链蓄冷冰排 × 2000个', 57500.00, '2026-11-12', '2026-11-13', '2026-11-16', '2026-11-21', '2026-11-25', '质检异议处理');
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260624-141', 10, 'A4高速打印纸70g × 800箱', 34500.00, '2026-06-24', '2026-06-26', '2026-07-04', '2026-07-02', '2026-07-04', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260723-142', 10, 'LED防爆照明灯具 × 60台', 35500.00, '2026-07-23', '2026-07-25', '2026-08-04', '2026-08-02', '2026-08-05', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260909-143', 10, '冷链蓄冷冰排 × 2000个', 34500.00, '2026-09-09', '2026-09-10', '2026-09-17', '2026-09-17', '2026-09-19', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260928-144', 10, '精密伺服电机模组 × 24台', 36000.00, '2026-09-28', '2026-09-29', '2026-10-06', '2026-10-04', '2026-10-07', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261021-145', 10, '医用一次性丁腈手套 × 400箱', 13500.00, '2026-10-21', '2026-10-22', '2026-11-03', '2026-10-31', '2026-11-02', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260725-146', 10, '商用不锈钢货架 × 45组', 19500.00, '2026-07-25', '2026-07-26', '2026-08-05', '2026-08-02', '2026-08-05', NULL);
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20261120-147', 10, '新能源充电线束总成 × 150条', 28500.00, '2026-11-20', '2026-11-21', '2026-11-24', '2026-11-29', '2026-12-03', '验收排期待安排');
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260927-148', 10, '高精度条码扫描枪 × 80台', 60500.00, '2026-09-27', '2026-09-29', '2026-10-04', '2026-10-07', '2026-10-09', '待预约卸货');
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260720-149', 10, '环保可降解缓冲气柱袋 × 3000米', 27500.00, '2026-07-20', '2026-07-21', '2026-07-25', '2026-07-28', '2026-07-30', '干线运输延误');
INSERT INTO orders (order_id, supplier_id, item, amount, order_date, accept_date, planned_arrival_date, actual_arrival_date, completed_ts, delay_reason) VALUES ('PO-20260829-150', 10, '工业级温湿度传感器 × 120套', 96500.00, '2026-08-29', '2026-08-30', '2026-08-31', '2026-09-06', '2026-09-09', '质检异议处理');

-- 环节时间线（PRD 7.2 stageHistory；按环节顺序插入，id 自增即时间线顺序）
INSERT INTO order_stage_history (order_id, stage, stage_ts) VALUES
  ('PO-20261126-001', '备货中', '2026-11-28'),
  ('PO-20261201-002', '备货中', '2026-12-03'),
  ('PO-20261128-003', '备货中', '2026-11-29'),
  ('PO-20261203-004', '备货中', '2026-12-05'),
  ('PO-20261123-005', '备货中', '2026-11-25'),
  ('PO-20261203-006', '备货中', '2026-12-04'),
  ('PO-20261204-007', '备货中', '2026-12-06'),
  ('PO-20261204-008', '备货中', '2026-12-05'),
  ('PO-20261203-009', '备货中', '2026-12-04'),
  ('PO-20261202-010', '备货中', '2026-12-04'),
  ('PO-20261203-011', '备货中', '2026-12-05'),
  ('PO-20261126-012', '备货中', '2026-11-27'),
  ('PO-20261126-012', '待发货', '2026-11-30'),
  ('PO-20261128-013', '备货中', '2026-11-29'),
  ('PO-20261128-013', '待发货', '2026-12-01'),
  ('PO-20261128-014', '备货中', '2026-11-30'),
  ('PO-20261128-014', '待发货', '2026-12-01'),
  ('PO-20261203-015', '备货中', '2026-12-04'),
  ('PO-20261203-015', '待发货', '2026-12-05'),
  ('PO-20261125-016', '备货中', '2026-11-27'),
  ('PO-20261125-016', '待发货', '2026-11-29'),
  ('PO-20261201-017', '备货中', '2026-12-02'),
  ('PO-20261201-017', '待发货', '2026-12-04'),
  ('PO-20261201-018', '备货中', '2026-12-02'),
  ('PO-20261201-018', '待发货', '2026-12-04'),
  ('PO-20261203-019', '备货中', '2026-12-04'),
  ('PO-20261203-019', '待发货', '2026-12-05'),
  ('PO-20261202-020', '备货中', '2026-12-03'),
  ('PO-20261202-020', '待发货', '2026-12-05'),
  ('PO-20261203-021', '备货中', '2026-12-04'),
  ('PO-20261203-021', '待发货', '2026-12-06'),
  ('PO-20261126-022', '备货中', '2026-11-28'),
  ('PO-20261126-022', '待发货', '2026-11-30'),
  ('PO-20261126-022', '运输中', '2026-12-01'),
  ('PO-20261122-023', '备货中', '2026-11-24'),
  ('PO-20261122-023', '待发货', '2026-11-25'),
  ('PO-20261122-023', '运输中', '2026-11-28'),
  ('PO-20261122-024', '备货中', '2026-11-24'),
  ('PO-20261122-024', '待发货', '2026-11-26'),
  ('PO-20261122-024', '运输中', '2026-11-29'),
  ('PO-20261127-025', '备货中', '2026-11-29'),
  ('PO-20261127-025', '待发货', '2026-12-01'),
  ('PO-20261127-025', '运输中', '2026-12-03'),
  ('PO-20261122-026', '备货中', '2026-11-24'),
  ('PO-20261122-026', '待发货', '2026-11-26'),
  ('PO-20261122-026', '运输中', '2026-11-27'),
  ('PO-20261123-027', '备货中', '2026-11-24'),
  ('PO-20261123-027', '待发货', '2026-11-25'),
  ('PO-20261123-027', '运输中', '2026-11-27'),
  ('PO-20261121-028', '备货中', '2026-11-23'),
  ('PO-20261121-028', '待发货', '2026-11-24'),
  ('PO-20261121-028', '运输中', '2026-11-25'),
  ('PO-20261129-029', '备货中', '2026-12-01'),
  ('PO-20261129-029', '待发货', '2026-12-02'),
  ('PO-20261129-029', '运输中', '2026-12-04'),
  ('PO-20261202-030', '备货中', '2026-12-03'),
  ('PO-20261202-030', '待发货', '2026-12-04'),
  ('PO-20261202-030', '运输中', '2026-12-06'),
  ('PO-20261202-031', '备货中', '2026-12-03'),
  ('PO-20261202-031', '待发货', '2026-12-05'),
  ('PO-20261202-031', '运输中', '2026-12-06'),
  ('PO-20261130-032', '备货中', '2026-12-01'),
  ('PO-20261130-032', '待发货', '2026-12-03'),
  ('PO-20261130-032', '运输中', '2026-12-04'),
  ('PO-20261203-033', '备货中', '2026-12-04'),
  ('PO-20261203-033', '待发货', '2026-12-05'),
  ('PO-20261203-033', '运输中', '2026-12-06'),
  ('PO-20261119-034', '备货中', '2026-11-21'),
  ('PO-20261119-034', '待发货', '2026-11-24'),
  ('PO-20261119-034', '运输中', '2026-11-28'),
  ('PO-20261119-034', '已到货', '2026-12-02'),
  ('PO-20261119-035', '备货中', '2026-11-21'),
  ('PO-20261119-035', '待发货', '2026-11-25'),
  ('PO-20261119-035', '运输中', '2026-11-29'),
  ('PO-20261119-035', '已到货', '2026-12-02'),
  ('PO-20261123-036', '备货中', '2026-11-25'),
  ('PO-20261123-036', '待发货', '2026-11-27'),
  ('PO-20261123-036', '运输中', '2026-12-01'),
  ('PO-20261123-036', '已到货', '2026-12-04'),
  ('PO-20261123-037', '备货中', '2026-11-24'),
  ('PO-20261123-037', '待发货', '2026-11-25'),
  ('PO-20261123-037', '运输中', '2026-11-27'),
  ('PO-20261123-037', '已到货', '2026-11-29'),
  ('PO-20261119-038', '备货中', '2026-11-21'),
  ('PO-20261119-038', '待发货', '2026-11-23'),
  ('PO-20261119-038', '运输中', '2026-11-25'),
  ('PO-20261119-038', '已到货', '2026-11-27'),
  ('PO-20261129-039', '备货中', '2026-11-30'),
  ('PO-20261129-039', '待发货', '2026-12-02'),
  ('PO-20261129-039', '运输中', '2026-12-03'),
  ('PO-20261129-039', '已到货', '2026-12-05'),
  ('PO-20261201-040', '备货中', '2026-12-02'),
  ('PO-20261201-040', '待发货', '2026-12-03'),
  ('PO-20261201-040', '运输中', '2026-12-04'),
  ('PO-20261201-040', '已到货', '2026-12-05'),
  ('PO-20261201-041', '备货中', '2026-12-02'),
  ('PO-20261201-041', '待发货', '2026-12-03'),
  ('PO-20261201-041', '运输中', '2026-12-04'),
  ('PO-20261201-041', '已到货', '2026-12-06'),
  ('PO-20261129-042', '备货中', '2026-11-30');
INSERT INTO order_stage_history (order_id, stage, stage_ts) VALUES
  ('PO-20261129-042', '待发货', '2026-12-02'),
  ('PO-20261129-042', '运输中', '2026-12-04'),
  ('PO-20261129-042', '已到货', '2026-12-05'),
  ('PO-20261119-043', '备货中', '2026-11-20'),
  ('PO-20261119-043', '待发货', '2026-11-23'),
  ('PO-20261119-043', '运输中', '2026-11-27'),
  ('PO-20261119-043', '已到货', '2026-12-01'),
  ('PO-20261119-043', '待验收', '2026-12-03'),
  ('PO-20261115-044', '备货中', '2026-11-17'),
  ('PO-20261115-044', '待发货', '2026-11-20'),
  ('PO-20261115-044', '运输中', '2026-11-23'),
  ('PO-20261115-044', '已到货', '2026-11-26'),
  ('PO-20261115-044', '待验收', '2026-11-30'),
  ('PO-20261116-045', '备货中', '2026-11-17'),
  ('PO-20261116-045', '待发货', '2026-11-20'),
  ('PO-20261116-045', '运输中', '2026-11-24'),
  ('PO-20261116-045', '已到货', '2026-11-27'),
  ('PO-20261116-045', '待验收', '2026-12-01'),
  ('PO-20261122-046', '备货中', '2026-11-23'),
  ('PO-20261122-046', '待发货', '2026-11-24'),
  ('PO-20261122-046', '运输中', '2026-11-26'),
  ('PO-20261122-046', '已到货', '2026-11-28'),
  ('PO-20261122-046', '待验收', '2026-11-29'),
  ('PO-20261117-047', '备货中', '2026-11-19'),
  ('PO-20261117-047', '待发货', '2026-11-20'),
  ('PO-20261117-047', '运输中', '2026-11-22'),
  ('PO-20261117-047', '已到货', '2026-11-24'),
  ('PO-20261117-047', '待验收', '2026-11-25'),
  ('PO-20261126-048', '备货中', '2026-11-28'),
  ('PO-20261126-048', '待发货', '2026-11-29'),
  ('PO-20261126-048', '运输中', '2026-12-01'),
  ('PO-20261126-048', '已到货', '2026-12-02'),
  ('PO-20261126-048', '待验收', '2026-12-04'),
  ('PO-20261126-049', '备货中', '2026-11-28'),
  ('PO-20261126-049', '待发货', '2026-11-30'),
  ('PO-20261126-049', '运输中', '2026-12-02'),
  ('PO-20261126-049', '已到货', '2026-12-04'),
  ('PO-20261126-049', '待验收', '2026-12-05'),
  ('PO-20261126-050', '备货中', '2026-11-27'),
  ('PO-20261126-050', '待发货', '2026-11-29'),
  ('PO-20261126-050', '运输中', '2026-11-30'),
  ('PO-20261126-050', '已到货', '2026-12-02'),
  ('PO-20261126-050', '待验收', '2026-12-04'),
  ('PO-20260909-051', '备货中', '2026-09-11'),
  ('PO-20260909-051', '待发货', '2026-09-12'),
  ('PO-20260909-051', '运输中', '2026-09-14'),
  ('PO-20260909-051', '已到货', '2026-09-18'),
  ('PO-20260909-051', '待验收', '2026-09-19'),
  ('PO-20260909-051', '已完成', '2026-09-20'),
  ('PO-20260710-052', '备货中', '2026-07-12'),
  ('PO-20260710-052', '待发货', '2026-07-15'),
  ('PO-20260710-052', '运输中', '2026-07-17'),
  ('PO-20260710-052', '已到货', '2026-07-22'),
  ('PO-20260710-052', '待验收', '2026-07-24'),
  ('PO-20260710-052', '已完成', '2026-07-25'),
  ('PO-20260723-053', '备货中', '2026-07-25'),
  ('PO-20260723-053', '待发货', '2026-07-28'),
  ('PO-20260723-053', '运输中', '2026-07-29'),
  ('PO-20260723-053', '已到货', '2026-07-31'),
  ('PO-20260723-053', '待验收', '2026-08-02'),
  ('PO-20260723-053', '已完成', '2026-08-03'),
  ('PO-20260908-054', '备货中', '2026-09-10'),
  ('PO-20260908-054', '待发货', '2026-09-12'),
  ('PO-20260908-054', '运输中', '2026-09-13'),
  ('PO-20260908-054', '已到货', '2026-09-15'),
  ('PO-20260908-054', '待验收', '2026-09-16'),
  ('PO-20260908-054', '已完成', '2026-09-18'),
  ('PO-20260626-055', '备货中', '2026-06-28'),
  ('PO-20260626-055', '待发货', '2026-06-30'),
  ('PO-20260626-055', '运输中', '2026-07-02'),
  ('PO-20260626-055', '已到货', '2026-07-04'),
  ('PO-20260626-055', '待验收', '2026-07-06'),
  ('PO-20260626-055', '已完成', '2026-07-08'),
  ('PO-20260918-056', '备货中', '2026-09-20'),
  ('PO-20260918-056', '待发货', '2026-09-22'),
  ('PO-20260918-056', '运输中', '2026-09-24'),
  ('PO-20260918-056', '已到货', '2026-09-28'),
  ('PO-20260918-056', '待验收', '2026-09-29'),
  ('PO-20260918-056', '已完成', '2026-09-30'),
  ('PO-20260804-057', '备货中', '2026-08-06'),
  ('PO-20260804-057', '待发货', '2026-08-08'),
  ('PO-20260804-057', '运输中', '2026-08-09'),
  ('PO-20260804-057', '已到货', '2026-08-12'),
  ('PO-20260804-057', '待验收', '2026-08-13'),
  ('PO-20260804-057', '已完成', '2026-08-14'),
  ('PO-20261008-058', '备货中', '2026-10-09'),
  ('PO-20261008-058', '待发货', '2026-10-10'),
  ('PO-20261008-058', '运输中', '2026-10-12'),
  ('PO-20261008-058', '已到货', '2026-10-16'),
  ('PO-20261008-058', '待验收', '2026-10-17'),
  ('PO-20261008-058', '已完成', '2026-10-19'),
  ('PO-20261109-059', '备货中', '2026-11-11'),
  ('PO-20261109-059', '待发货', '2026-11-14'),
  ('PO-20261109-059', '运输中', '2026-11-15'),
  ('PO-20261109-059', '已到货', '2026-11-18'),
  ('PO-20261109-059', '待验收', '2026-11-20'),
  ('PO-20261109-059', '已完成', '2026-11-21'),
  ('PO-20260726-060', '备货中', '2026-07-28'),
  ('PO-20260726-060', '待发货', '2026-07-31'),
  ('PO-20260726-060', '运输中', '2026-08-01');
INSERT INTO order_stage_history (order_id, stage, stage_ts) VALUES
  ('PO-20260726-060', '已到货', '2026-08-05'),
  ('PO-20260726-060', '待验收', '2026-08-07'),
  ('PO-20260726-060', '已完成', '2026-08-09'),
  ('PO-20261025-061', '备货中', '2026-10-27'),
  ('PO-20261025-061', '待发货', '2026-10-30'),
  ('PO-20261025-061', '运输中', '2026-10-31'),
  ('PO-20261025-061', '已到货', '2026-11-04'),
  ('PO-20261025-061', '待验收', '2026-11-06'),
  ('PO-20261025-061', '已完成', '2026-11-07'),
  ('PO-20260912-062', '备货中', '2026-09-13'),
  ('PO-20260912-062', '待发货', '2026-09-14'),
  ('PO-20260912-062', '运输中', '2026-09-16'),
  ('PO-20260912-062', '已到货', '2026-09-19'),
  ('PO-20260912-062', '待验收', '2026-09-21'),
  ('PO-20260912-062', '已完成', '2026-09-22'),
  ('PO-20261012-063', '备货中', '2026-10-14'),
  ('PO-20261012-063', '待发货', '2026-10-17'),
  ('PO-20261012-063', '运输中', '2026-10-19'),
  ('PO-20261012-063', '已到货', '2026-10-23'),
  ('PO-20261012-063', '待验收', '2026-10-24'),
  ('PO-20261012-063', '已完成', '2026-10-26'),
  ('PO-20261121-064', '备货中', '2026-11-23'),
  ('PO-20261121-064', '待发货', '2026-11-25'),
  ('PO-20261121-064', '运输中', '2026-11-26'),
  ('PO-20261121-064', '已到货', '2026-11-29'),
  ('PO-20261121-064', '待验收', '2026-12-01'),
  ('PO-20261121-064', '已完成', '2026-12-03'),
  ('PO-20260801-065', '备货中', '2026-08-02'),
  ('PO-20260801-065', '待发货', '2026-08-05'),
  ('PO-20260801-065', '运输中', '2026-08-06'),
  ('PO-20260801-065', '已到货', '2026-08-10'),
  ('PO-20260801-065', '待验收', '2026-08-11'),
  ('PO-20260801-065', '已完成', '2026-08-13'),
  ('PO-20260925-066', '备货中', '2026-09-26'),
  ('PO-20260925-066', '待发货', '2026-09-28'),
  ('PO-20260925-066', '运输中', '2026-09-29'),
  ('PO-20260925-066', '已到货', '2026-10-02'),
  ('PO-20260925-066', '待验收', '2026-10-04'),
  ('PO-20260925-066', '已完成', '2026-10-06'),
  ('PO-20260821-067', '备货中', '2026-08-22'),
  ('PO-20260821-067', '待发货', '2026-08-23'),
  ('PO-20260821-067', '运输中', '2026-08-24'),
  ('PO-20260821-067', '已到货', '2026-08-26'),
  ('PO-20260821-067', '待验收', '2026-08-28'),
  ('PO-20260821-067', '已完成', '2026-08-29'),
  ('PO-20260612-068', '备货中', '2026-06-13'),
  ('PO-20260612-068', '待发货', '2026-06-15'),
  ('PO-20260612-068', '运输中', '2026-06-17'),
  ('PO-20260612-068', '已到货', '2026-06-22'),
  ('PO-20260612-068', '待验收', '2026-06-24'),
  ('PO-20260612-068', '已完成', '2026-06-26'),
  ('PO-20261006-069', '备货中', '2026-10-07'),
  ('PO-20261006-069', '待发货', '2026-10-10'),
  ('PO-20261006-069', '运输中', '2026-10-12'),
  ('PO-20261006-069', '已到货', '2026-10-17'),
  ('PO-20261006-069', '待验收', '2026-10-18'),
  ('PO-20261006-069', '已完成', '2026-10-20'),
  ('PO-20260907-070', '备货中', '2026-09-08'),
  ('PO-20260907-070', '待发货', '2026-09-09'),
  ('PO-20260907-070', '运输中', '2026-09-11'),
  ('PO-20260907-070', '已到货', '2026-09-15'),
  ('PO-20260907-070', '待验收', '2026-09-16'),
  ('PO-20260907-070', '已完成', '2026-09-17'),
  ('PO-20261024-071', '备货中', '2026-10-26'),
  ('PO-20261024-071', '待发货', '2026-10-29'),
  ('PO-20261024-071', '运输中', '2026-10-31'),
  ('PO-20261024-071', '已到货', '2026-11-04'),
  ('PO-20261024-071', '待验收', '2026-11-05'),
  ('PO-20261024-071', '已完成', '2026-11-07'),
  ('PO-20260925-072', '备货中', '2026-09-26'),
  ('PO-20260925-072', '待发货', '2026-09-29'),
  ('PO-20260925-072', '运输中', '2026-10-01'),
  ('PO-20260925-072', '已到货', '2026-10-05'),
  ('PO-20260925-072', '待验收', '2026-10-07'),
  ('PO-20260925-072', '已完成', '2026-10-08'),
  ('PO-20261022-073', '备货中', '2026-10-23'),
  ('PO-20261022-073', '待发货', '2026-10-26'),
  ('PO-20261022-073', '运输中', '2026-10-28'),
  ('PO-20261022-073', '已到货', '2026-11-01'),
  ('PO-20261022-073', '待验收', '2026-11-02'),
  ('PO-20261022-073', '已完成', '2026-11-04'),
  ('PO-20261107-074', '备货中', '2026-11-09'),
  ('PO-20261107-074', '待发货', '2026-11-10'),
  ('PO-20261107-074', '运输中', '2026-11-12'),
  ('PO-20261107-074', '已到货', '2026-11-15'),
  ('PO-20261107-074', '待验收', '2026-11-17'),
  ('PO-20261107-074', '已完成', '2026-11-19'),
  ('PO-20261018-075', '备货中', '2026-10-20'),
  ('PO-20261018-075', '待发货', '2026-10-21'),
  ('PO-20261018-075', '运输中', '2026-10-22'),
  ('PO-20261018-075', '已到货', '2026-10-27'),
  ('PO-20261018-075', '待验收', '2026-10-28'),
  ('PO-20261018-075', '已完成', '2026-10-30'),
  ('PO-20261118-076', '备货中', '2026-11-20'),
  ('PO-20261118-076', '待发货', '2026-11-21'),
  ('PO-20261118-076', '运输中', '2026-11-22'),
  ('PO-20261118-076', '已到货', '2026-11-27'),
  ('PO-20261118-076', '待验收', '2026-11-29'),
  ('PO-20261118-076', '已完成', '2026-11-30'),
  ('PO-20260818-077', '备货中', '2026-08-19');
INSERT INTO order_stage_history (order_id, stage, stage_ts) VALUES
  ('PO-20260818-077', '待发货', '2026-08-22'),
  ('PO-20260818-077', '运输中', '2026-08-23'),
  ('PO-20260818-077', '已到货', '2026-08-28'),
  ('PO-20260818-077', '待验收', '2026-08-29'),
  ('PO-20260818-077', '已完成', '2026-08-31'),
  ('PO-20260629-078', '备货中', '2026-07-01'),
  ('PO-20260629-078', '待发货', '2026-07-02'),
  ('PO-20260629-078', '运输中', '2026-07-03'),
  ('PO-20260629-078', '已到货', '2026-07-08'),
  ('PO-20260629-078', '待验收', '2026-07-10'),
  ('PO-20260629-078', '已完成', '2026-07-11'),
  ('PO-20260904-079', '备货中', '2026-09-05'),
  ('PO-20260904-079', '待发货', '2026-09-08'),
  ('PO-20260904-079', '运输中', '2026-09-10'),
  ('PO-20260904-079', '已到货', '2026-09-14'),
  ('PO-20260904-079', '待验收', '2026-09-15'),
  ('PO-20260904-079', '已完成', '2026-09-16'),
  ('PO-20260715-080', '备货中', '2026-07-17'),
  ('PO-20260715-080', '待发货', '2026-07-20'),
  ('PO-20260715-080', '运输中', '2026-07-21'),
  ('PO-20260715-080', '已到货', '2026-07-24'),
  ('PO-20260715-080', '待验收', '2026-07-25'),
  ('PO-20260715-080', '已完成', '2026-07-27'),
  ('PO-20261031-081', '备货中', '2026-11-01'),
  ('PO-20261031-081', '待发货', '2026-11-02'),
  ('PO-20261031-081', '运输中', '2026-11-04'),
  ('PO-20261031-081', '已到货', '2026-11-09'),
  ('PO-20261031-081', '待验收', '2026-11-11'),
  ('PO-20261031-081', '已完成', '2026-11-13'),
  ('PO-20260705-082', '备货中', '2026-07-07'),
  ('PO-20260705-082', '待发货', '2026-07-09'),
  ('PO-20260705-082', '运输中', '2026-07-10'),
  ('PO-20260705-082', '已到货', '2026-07-13'),
  ('PO-20260705-082', '待验收', '2026-07-15'),
  ('PO-20260705-082', '已完成', '2026-07-16'),
  ('PO-20261021-083', '备货中', '2026-10-22'),
  ('PO-20261021-083', '待发货', '2026-10-24'),
  ('PO-20261021-083', '运输中', '2026-10-25'),
  ('PO-20261021-083', '已到货', '2026-10-28'),
  ('PO-20261021-083', '待验收', '2026-10-30'),
  ('PO-20261021-083', '已完成', '2026-11-01'),
  ('PO-20260826-084', '备货中', '2026-08-27'),
  ('PO-20260826-084', '待发货', '2026-08-28'),
  ('PO-20260826-084', '运输中', '2026-08-29'),
  ('PO-20260826-084', '已到货', '2026-08-31'),
  ('PO-20260826-084', '待验收', '2026-09-02'),
  ('PO-20260826-084', '已完成', '2026-09-04'),
  ('PO-20260925-085', '备货中', '2026-09-26'),
  ('PO-20260925-085', '待发货', '2026-09-28'),
  ('PO-20260925-085', '运输中', '2026-09-29'),
  ('PO-20260925-085', '已到货', '2026-10-02'),
  ('PO-20260925-085', '待验收', '2026-10-04'),
  ('PO-20260925-085', '已完成', '2026-10-06'),
  ('PO-20261117-086', '备货中', '2026-11-18'),
  ('PO-20261117-086', '待发货', '2026-11-20'),
  ('PO-20261117-086', '运输中', '2026-11-22'),
  ('PO-20261117-086', '已到货', '2026-11-25'),
  ('PO-20261117-086', '待验收', '2026-11-26'),
  ('PO-20261117-086', '已完成', '2026-11-28'),
  ('PO-20260713-087', '备货中', '2026-07-14'),
  ('PO-20260713-087', '待发货', '2026-07-15'),
  ('PO-20260713-087', '运输中', '2026-07-17'),
  ('PO-20260713-087', '已到货', '2026-07-19'),
  ('PO-20260713-087', '待验收', '2026-07-21'),
  ('PO-20260713-087', '已完成', '2026-07-23'),
  ('PO-20260915-088', '备货中', '2026-09-17'),
  ('PO-20260915-088', '待发货', '2026-09-18'),
  ('PO-20260915-088', '运输中', '2026-09-20'),
  ('PO-20260915-088', '已到货', '2026-09-25'),
  ('PO-20260915-088', '待验收', '2026-09-27'),
  ('PO-20260915-088', '已完成', '2026-09-28'),
  ('PO-20260706-089', '备货中', '2026-07-08'),
  ('PO-20260706-089', '待发货', '2026-07-10'),
  ('PO-20260706-089', '运输中', '2026-07-12'),
  ('PO-20260706-089', '已到货', '2026-07-16'),
  ('PO-20260706-089', '待验收', '2026-07-17'),
  ('PO-20260706-089', '已完成', '2026-07-18'),
  ('PO-20260905-090', '备货中', '2026-09-07'),
  ('PO-20260905-090', '待发货', '2026-09-10'),
  ('PO-20260905-090', '运输中', '2026-09-11'),
  ('PO-20260905-090', '已到货', '2026-09-15'),
  ('PO-20260905-090', '待验收', '2026-09-17'),
  ('PO-20260905-090', '已完成', '2026-09-19'),
  ('PO-20260919-091', '备货中', '2026-09-21'),
  ('PO-20260919-091', '待发货', '2026-09-22'),
  ('PO-20260919-091', '运输中', '2026-09-24'),
  ('PO-20260919-091', '已到货', '2026-09-28'),
  ('PO-20260919-091', '待验收', '2026-09-29'),
  ('PO-20260919-091', '已完成', '2026-10-01'),
  ('PO-20260715-092', '备货中', '2026-07-16'),
  ('PO-20260715-092', '待发货', '2026-07-17'),
  ('PO-20260715-092', '运输中', '2026-07-19'),
  ('PO-20260715-092', '已到货', '2026-07-24'),
  ('PO-20260715-092', '待验收', '2026-07-25'),
  ('PO-20260715-092', '已完成', '2026-07-26'),
  ('PO-20261009-093', '备货中', '2026-10-10'),
  ('PO-20261009-093', '待发货', '2026-10-12'),
  ('PO-20261009-093', '运输中', '2026-10-13'),
  ('PO-20261009-093', '已到货', '2026-10-17'),
  ('PO-20261009-093', '待验收', '2026-10-18');
INSERT INTO order_stage_history (order_id, stage, stage_ts) VALUES
  ('PO-20261009-093', '已完成', '2026-10-19'),
  ('PO-20260815-094', '备货中', '2026-08-17'),
  ('PO-20260815-094', '待发货', '2026-08-20'),
  ('PO-20260815-094', '运输中', '2026-08-21'),
  ('PO-20260815-094', '已到货', '2026-08-25'),
  ('PO-20260815-094', '待验收', '2026-08-26'),
  ('PO-20260815-094', '已完成', '2026-08-27'),
  ('PO-20260906-095', '备货中', '2026-09-08'),
  ('PO-20260906-095', '待发货', '2026-09-11'),
  ('PO-20260906-095', '运输中', '2026-09-12'),
  ('PO-20260906-095', '已到货', '2026-09-14'),
  ('PO-20260906-095', '待验收', '2026-09-15'),
  ('PO-20260906-095', '已完成', '2026-09-17'),
  ('PO-20261109-096', '备货中', '2026-11-11'),
  ('PO-20261109-096', '待发货', '2026-11-14'),
  ('PO-20261109-096', '运输中', '2026-11-15'),
  ('PO-20261109-096', '已到货', '2026-11-19'),
  ('PO-20261109-096', '待验收', '2026-11-20'),
  ('PO-20261109-096', '已完成', '2026-11-21'),
  ('PO-20260821-097', '备货中', '2026-08-22'),
  ('PO-20260821-097', '待发货', '2026-08-24'),
  ('PO-20260821-097', '运输中', '2026-08-25'),
  ('PO-20260821-097', '已到货', '2026-08-30'),
  ('PO-20260821-097', '待验收', '2026-08-31'),
  ('PO-20260821-097', '已完成', '2026-09-02'),
  ('PO-20261013-098', '备货中', '2026-10-14'),
  ('PO-20261013-098', '待发货', '2026-10-15'),
  ('PO-20261013-098', '运输中', '2026-10-16'),
  ('PO-20261013-098', '已到货', '2026-10-19'),
  ('PO-20261013-098', '待验收', '2026-10-21'),
  ('PO-20261013-098', '已完成', '2026-10-22'),
  ('PO-20260816-099', '备货中', '2026-08-18'),
  ('PO-20260816-099', '待发货', '2026-08-20'),
  ('PO-20260816-099', '运输中', '2026-08-22'),
  ('PO-20260816-099', '已到货', '2026-08-25'),
  ('PO-20260816-099', '待验收', '2026-08-26'),
  ('PO-20260816-099', '已完成', '2026-08-28'),
  ('PO-20261021-100', '备货中', '2026-10-22'),
  ('PO-20261021-100', '待发货', '2026-10-25'),
  ('PO-20261021-100', '运输中', '2026-10-27'),
  ('PO-20261021-100', '已到货', '2026-10-30'),
  ('PO-20261021-100', '待验收', '2026-11-01'),
  ('PO-20261021-100', '已完成', '2026-11-03'),
  ('PO-20260801-101', '备货中', '2026-08-02'),
  ('PO-20260801-101', '待发货', '2026-08-03'),
  ('PO-20260801-101', '运输中', '2026-08-04'),
  ('PO-20260801-101', '已到货', '2026-08-09'),
  ('PO-20260801-101', '待验收', '2026-08-10'),
  ('PO-20260801-101', '已完成', '2026-08-11'),
  ('PO-20260929-102', '备货中', '2026-10-01'),
  ('PO-20260929-102', '待发货', '2026-10-04'),
  ('PO-20260929-102', '运输中', '2026-10-05'),
  ('PO-20260929-102', '已到货', '2026-10-07'),
  ('PO-20260929-102', '待验收', '2026-10-08'),
  ('PO-20260929-102', '已完成', '2026-10-09'),
  ('PO-20260909-103', '备货中', '2026-09-10'),
  ('PO-20260909-103', '待发货', '2026-09-13'),
  ('PO-20260909-103', '运输中', '2026-09-15'),
  ('PO-20260909-103', '已到货', '2026-09-17'),
  ('PO-20260909-103', '待验收', '2026-09-18'),
  ('PO-20260909-103', '已完成', '2026-09-20'),
  ('PO-20260705-104', '备货中', '2026-07-06'),
  ('PO-20260705-104', '待发货', '2026-07-09'),
  ('PO-20260705-104', '运输中', '2026-07-10'),
  ('PO-20260705-104', '已到货', '2026-07-15'),
  ('PO-20260705-104', '待验收', '2026-07-17'),
  ('PO-20260705-104', '已完成', '2026-07-19'),
  ('PO-20260810-105', '备货中', '2026-08-11'),
  ('PO-20260810-105', '待发货', '2026-08-14'),
  ('PO-20260810-105', '运输中', '2026-08-16'),
  ('PO-20260810-105', '已到货', '2026-08-20'),
  ('PO-20260810-105', '待验收', '2026-08-22'),
  ('PO-20260810-105', '已完成', '2026-08-23'),
  ('PO-20260725-106', '备货中', '2026-07-27'),
  ('PO-20260725-106', '待发货', '2026-07-29'),
  ('PO-20260725-106', '运输中', '2026-07-30'),
  ('PO-20260725-106', '已到货', '2026-08-04'),
  ('PO-20260725-106', '待验收', '2026-08-06'),
  ('PO-20260725-106', '已完成', '2026-08-07'),
  ('PO-20261105-107', '备货中', '2026-11-07'),
  ('PO-20261105-107', '待发货', '2026-11-08'),
  ('PO-20261105-107', '运输中', '2026-11-09'),
  ('PO-20261105-107', '已到货', '2026-11-12'),
  ('PO-20261105-107', '待验收', '2026-11-13'),
  ('PO-20261105-107', '已完成', '2026-11-15'),
  ('PO-20261015-108', '备货中', '2026-10-17'),
  ('PO-20261015-108', '待发货', '2026-10-19'),
  ('PO-20261015-108', '运输中', '2026-10-20'),
  ('PO-20261015-108', '已到货', '2026-10-25'),
  ('PO-20261015-108', '待验收', '2026-10-27'),
  ('PO-20261015-108', '已完成', '2026-10-28'),
  ('PO-20261117-109', '备货中', '2026-11-18'),
  ('PO-20261117-109', '待发货', '2026-11-21'),
  ('PO-20261117-109', '运输中', '2026-11-23'),
  ('PO-20261117-109', '已到货', '2026-11-27'),
  ('PO-20261117-109', '待验收', '2026-11-28'),
  ('PO-20261117-109', '已完成', '2026-11-30'),
  ('PO-20260630-110', '备货中', '2026-07-02'),
  ('PO-20260630-110', '待发货', '2026-07-05'),
  ('PO-20260630-110', '运输中', '2026-07-07');
INSERT INTO order_stage_history (order_id, stage, stage_ts) VALUES
  ('PO-20260630-110', '已到货', '2026-07-11'),
  ('PO-20260630-110', '待验收', '2026-07-12'),
  ('PO-20260630-110', '已完成', '2026-07-14'),
  ('PO-20260907-111', '备货中', '2026-09-08'),
  ('PO-20260907-111', '待发货', '2026-09-11'),
  ('PO-20260907-111', '运输中', '2026-09-13'),
  ('PO-20260907-111', '已到货', '2026-09-16'),
  ('PO-20260907-111', '待验收', '2026-09-17'),
  ('PO-20260907-111', '已完成', '2026-09-18'),
  ('PO-20260714-112', '备货中', '2026-07-15'),
  ('PO-20260714-112', '待发货', '2026-07-18'),
  ('PO-20260714-112', '运输中', '2026-07-19'),
  ('PO-20260714-112', '已到货', '2026-07-21'),
  ('PO-20260714-112', '待验收', '2026-07-23'),
  ('PO-20260714-112', '已完成', '2026-07-25'),
  ('PO-20260806-113', '备货中', '2026-08-08'),
  ('PO-20260806-113', '待发货', '2026-08-10'),
  ('PO-20260806-113', '运输中', '2026-08-11'),
  ('PO-20260806-113', '已到货', '2026-08-14'),
  ('PO-20260806-113', '待验收', '2026-08-15'),
  ('PO-20260806-113', '已完成', '2026-08-16'),
  ('PO-20260725-114', '备货中', '2026-07-26'),
  ('PO-20260725-114', '待发货', '2026-07-28'),
  ('PO-20260725-114', '运输中', '2026-07-29'),
  ('PO-20260725-114', '已到货', '2026-08-01'),
  ('PO-20260725-114', '待验收', '2026-08-02'),
  ('PO-20260725-114', '已完成', '2026-08-04'),
  ('PO-20260717-115', '备货中', '2026-07-18'),
  ('PO-20260717-115', '待发货', '2026-07-19'),
  ('PO-20260717-115', '运输中', '2026-07-21'),
  ('PO-20260717-115', '已到货', '2026-07-23'),
  ('PO-20260717-115', '待验收', '2026-07-24'),
  ('PO-20260717-115', '已完成', '2026-07-25'),
  ('PO-20260716-116', '备货中', '2026-07-17'),
  ('PO-20260716-116', '待发货', '2026-07-19'),
  ('PO-20260716-116', '运输中', '2026-07-21'),
  ('PO-20260716-116', '已到货', '2026-07-26'),
  ('PO-20260716-116', '待验收', '2026-07-28'),
  ('PO-20260716-116', '已完成', '2026-07-29'),
  ('PO-20261013-117', '备货中', '2026-10-14'),
  ('PO-20261013-117', '待发货', '2026-10-17'),
  ('PO-20261013-117', '运输中', '2026-10-18'),
  ('PO-20261013-117', '已到货', '2026-10-21'),
  ('PO-20261013-117', '待验收', '2026-10-22'),
  ('PO-20261013-117', '已完成', '2026-10-24'),
  ('PO-20261030-118', '备货中', '2026-11-01'),
  ('PO-20261030-118', '待发货', '2026-11-04'),
  ('PO-20261030-118', '运输中', '2026-11-06'),
  ('PO-20261030-118', '已到货', '2026-11-08'),
  ('PO-20261030-118', '待验收', '2026-11-10'),
  ('PO-20261030-118', '已完成', '2026-11-11'),
  ('PO-20260802-119', '备货中', '2026-08-04'),
  ('PO-20260802-119', '待发货', '2026-08-07'),
  ('PO-20260802-119', '运输中', '2026-08-08'),
  ('PO-20260802-119', '已到货', '2026-08-12'),
  ('PO-20260802-119', '待验收', '2026-08-14'),
  ('PO-20260802-119', '已完成', '2026-08-15'),
  ('PO-20260824-120', '备货中', '2026-08-25'),
  ('PO-20260824-120', '待发货', '2026-08-28'),
  ('PO-20260824-120', '运输中', '2026-08-29'),
  ('PO-20260824-120', '已到货', '2026-09-01'),
  ('PO-20260824-120', '待验收', '2026-09-02'),
  ('PO-20260824-120', '已完成', '2026-09-03'),
  ('PO-20261004-121', '备货中', '2026-10-05'),
  ('PO-20261004-121', '待发货', '2026-10-07'),
  ('PO-20261004-121', '运输中', '2026-10-09'),
  ('PO-20261004-121', '已到货', '2026-10-14'),
  ('PO-20261004-121', '待验收', '2026-10-15'),
  ('PO-20261004-121', '已完成', '2026-10-17'),
  ('PO-20261010-122', '备货中', '2026-10-11'),
  ('PO-20261010-122', '待发货', '2026-10-13'),
  ('PO-20261010-122', '运输中', '2026-10-14'),
  ('PO-20261010-122', '已到货', '2026-10-16'),
  ('PO-20261010-122', '待验收', '2026-10-17'),
  ('PO-20261010-122', '已完成', '2026-10-19'),
  ('PO-20260910-123', '备货中', '2026-09-12'),
  ('PO-20260910-123', '待发货', '2026-09-14'),
  ('PO-20260910-123', '运输中', '2026-09-16'),
  ('PO-20260910-123', '已到货', '2026-09-21'),
  ('PO-20260910-123', '待验收', '2026-09-22'),
  ('PO-20260910-123', '已完成', '2026-09-23'),
  ('PO-20261113-124', '备货中', '2026-11-15'),
  ('PO-20261113-124', '待发货', '2026-11-16'),
  ('PO-20261113-124', '运输中', '2026-11-18'),
  ('PO-20261113-124', '已到货', '2026-11-23'),
  ('PO-20261113-124', '待验收', '2026-11-24'),
  ('PO-20261113-124', '已完成', '2026-11-25'),
  ('PO-20260719-125', '备货中', '2026-07-20'),
  ('PO-20260719-125', '待发货', '2026-07-23'),
  ('PO-20260719-125', '运输中', '2026-07-24'),
  ('PO-20260719-125', '已到货', '2026-07-28'),
  ('PO-20260719-125', '待验收', '2026-07-29'),
  ('PO-20260719-125', '已完成', '2026-07-30'),
  ('PO-20261018-126', '备货中', '2026-10-20'),
  ('PO-20261018-126', '待发货', '2026-10-22'),
  ('PO-20261018-126', '运输中', '2026-10-23'),
  ('PO-20261018-126', '已到货', '2026-10-25'),
  ('PO-20261018-126', '待验收', '2026-10-27'),
  ('PO-20261018-126', '已完成', '2026-10-29'),
  ('PO-20260923-127', '备货中', '2026-09-25');
INSERT INTO order_stage_history (order_id, stage, stage_ts) VALUES
  ('PO-20260923-127', '待发货', '2026-09-27'),
  ('PO-20260923-127', '运输中', '2026-09-29'),
  ('PO-20260923-127', '已到货', '2026-10-01'),
  ('PO-20260923-127', '待验收', '2026-10-02'),
  ('PO-20260923-127', '已完成', '2026-10-04'),
  ('PO-20261004-128', '备货中', '2026-10-06'),
  ('PO-20261004-128', '待发货', '2026-10-09'),
  ('PO-20261004-128', '运输中', '2026-10-11'),
  ('PO-20261004-128', '已到货', '2026-10-15'),
  ('PO-20261004-128', '待验收', '2026-10-16'),
  ('PO-20261004-128', '已完成', '2026-10-18'),
  ('PO-20261010-129', '备货中', '2026-10-11'),
  ('PO-20261010-129', '待发货', '2026-10-13'),
  ('PO-20261010-129', '运输中', '2026-10-15'),
  ('PO-20261010-129', '已到货', '2026-10-18'),
  ('PO-20261010-129', '待验收', '2026-10-19'),
  ('PO-20261010-129', '已完成', '2026-10-21'),
  ('PO-20260805-130', '备货中', '2026-08-06'),
  ('PO-20260805-130', '待发货', '2026-08-08'),
  ('PO-20260805-130', '运输中', '2026-08-09'),
  ('PO-20260805-130', '已到货', '2026-08-11'),
  ('PO-20260805-130', '待验收', '2026-08-12'),
  ('PO-20260805-130', '已完成', '2026-08-13'),
  ('PO-20260804-131', '备货中', '2026-08-06'),
  ('PO-20260804-131', '待发货', '2026-08-09'),
  ('PO-20260804-131', '运输中', '2026-08-11'),
  ('PO-20260804-131', '已到货', '2026-08-13'),
  ('PO-20260804-131', '待验收', '2026-08-15'),
  ('PO-20260804-131', '已完成', '2026-08-16'),
  ('PO-20260705-132', '备货中', '2026-07-06'),
  ('PO-20260705-132', '待发货', '2026-07-07'),
  ('PO-20260705-132', '运输中', '2026-07-09'),
  ('PO-20260705-132', '已到货', '2026-07-14'),
  ('PO-20260705-132', '待验收', '2026-07-16'),
  ('PO-20260705-132', '已完成', '2026-07-17'),
  ('PO-20260625-133', '备货中', '2026-06-26'),
  ('PO-20260625-133', '待发货', '2026-06-27'),
  ('PO-20260625-133', '运输中', '2026-06-29'),
  ('PO-20260625-133', '已到货', '2026-07-03'),
  ('PO-20260625-133', '待验收', '2026-07-04'),
  ('PO-20260625-133', '已完成', '2026-07-05'),
  ('PO-20260823-134', '备货中', '2026-08-24'),
  ('PO-20260823-134', '待发货', '2026-08-25'),
  ('PO-20260823-134', '运输中', '2026-08-27'),
  ('PO-20260823-134', '已到货', '2026-08-30'),
  ('PO-20260823-134', '待验收', '2026-09-01'),
  ('PO-20260823-134', '已完成', '2026-09-02'),
  ('PO-20261108-135', '备货中', '2026-11-10'),
  ('PO-20261108-135', '待发货', '2026-11-11'),
  ('PO-20261108-135', '运输中', '2026-11-13'),
  ('PO-20261108-135', '已到货', '2026-11-16'),
  ('PO-20261108-135', '待验收', '2026-11-18'),
  ('PO-20261108-135', '已完成', '2026-11-19'),
  ('PO-20260809-136', '备货中', '2026-08-10'),
  ('PO-20260809-136', '待发货', '2026-08-11'),
  ('PO-20260809-136', '运输中', '2026-08-13'),
  ('PO-20260809-136', '已到货', '2026-08-16'),
  ('PO-20260809-136', '待验收', '2026-08-18'),
  ('PO-20260809-136', '已完成', '2026-08-19'),
  ('PO-20261023-137', '备货中', '2026-10-25'),
  ('PO-20261023-137', '待发货', '2026-10-28'),
  ('PO-20261023-137', '运输中', '2026-10-29'),
  ('PO-20261023-137', '已到货', '2026-11-02'),
  ('PO-20261023-137', '待验收', '2026-11-04'),
  ('PO-20261023-137', '已完成', '2026-11-05'),
  ('PO-20260817-138', '备货中', '2026-08-19'),
  ('PO-20260817-138', '待发货', '2026-08-22'),
  ('PO-20260817-138', '运输中', '2026-08-23'),
  ('PO-20260817-138', '已到货', '2026-08-27'),
  ('PO-20260817-138', '待验收', '2026-08-29'),
  ('PO-20260817-138', '已完成', '2026-08-31'),
  ('PO-20260915-139', '备货中', '2026-09-17'),
  ('PO-20260915-139', '待发货', '2026-09-20'),
  ('PO-20260915-139', '运输中', '2026-09-22'),
  ('PO-20260915-139', '已到货', '2026-09-26'),
  ('PO-20260915-139', '待验收', '2026-09-27'),
  ('PO-20260915-139', '已完成', '2026-09-29'),
  ('PO-20261112-140', '备货中', '2026-11-13'),
  ('PO-20261112-140', '待发货', '2026-11-14'),
  ('PO-20261112-140', '运输中', '2026-11-16'),
  ('PO-20261112-140', '已到货', '2026-11-21'),
  ('PO-20261112-140', '待验收', '2026-11-23'),
  ('PO-20261112-140', '已完成', '2026-11-25'),
  ('PO-20260624-141', '备货中', '2026-06-26'),
  ('PO-20260624-141', '待发货', '2026-06-29'),
  ('PO-20260624-141', '运输中', '2026-06-30'),
  ('PO-20260624-141', '已到货', '2026-07-02'),
  ('PO-20260624-141', '待验收', '2026-07-03'),
  ('PO-20260624-141', '已完成', '2026-07-04'),
  ('PO-20260723-142', '备货中', '2026-07-25'),
  ('PO-20260723-142', '待发货', '2026-07-27'),
  ('PO-20260723-142', '运输中', '2026-07-28'),
  ('PO-20260723-142', '已到货', '2026-08-02'),
  ('PO-20260723-142', '待验收', '2026-08-04'),
  ('PO-20260723-142', '已完成', '2026-08-05'),
  ('PO-20260909-143', '备货中', '2026-09-10'),
  ('PO-20260909-143', '待发货', '2026-09-13'),
  ('PO-20260909-143', '运输中', '2026-09-14'),
  ('PO-20260909-143', '已到货', '2026-09-17'),
  ('PO-20260909-143', '待验收', '2026-09-18');
INSERT INTO order_stage_history (order_id, stage, stage_ts) VALUES
  ('PO-20260909-143', '已完成', '2026-09-19'),
  ('PO-20260928-144', '备货中', '2026-09-29'),
  ('PO-20260928-144', '待发货', '2026-09-30'),
  ('PO-20260928-144', '运输中', '2026-10-01'),
  ('PO-20260928-144', '已到货', '2026-10-04'),
  ('PO-20260928-144', '待验收', '2026-10-05'),
  ('PO-20260928-144', '已完成', '2026-10-07'),
  ('PO-20261021-145', '备货中', '2026-10-22'),
  ('PO-20261021-145', '待发货', '2026-10-25'),
  ('PO-20261021-145', '运输中', '2026-10-26'),
  ('PO-20261021-145', '已到货', '2026-10-31'),
  ('PO-20261021-145', '待验收', '2026-11-01'),
  ('PO-20261021-145', '已完成', '2026-11-02'),
  ('PO-20260725-146', '备货中', '2026-07-26'),
  ('PO-20260725-146', '待发货', '2026-07-29'),
  ('PO-20260725-146', '运输中', '2026-07-30'),
  ('PO-20260725-146', '已到货', '2026-08-02'),
  ('PO-20260725-146', '待验收', '2026-08-04'),
  ('PO-20260725-146', '已完成', '2026-08-05'),
  ('PO-20261120-147', '备货中', '2026-11-21'),
  ('PO-20261120-147', '待发货', '2026-11-24'),
  ('PO-20261120-147', '运输中', '2026-11-25'),
  ('PO-20261120-147', '已到货', '2026-11-29'),
  ('PO-20261120-147', '待验收', '2026-12-01'),
  ('PO-20261120-147', '已完成', '2026-12-03'),
  ('PO-20260927-148', '备货中', '2026-09-29'),
  ('PO-20260927-148', '待发货', '2026-10-01'),
  ('PO-20260927-148', '运输中', '2026-10-03'),
  ('PO-20260927-148', '已到货', '2026-10-07'),
  ('PO-20260927-148', '待验收', '2026-10-08'),
  ('PO-20260927-148', '已完成', '2026-10-09'),
  ('PO-20260720-149', '备货中', '2026-07-21'),
  ('PO-20260720-149', '待发货', '2026-07-23'),
  ('PO-20260720-149', '运输中', '2026-07-24'),
  ('PO-20260720-149', '已到货', '2026-07-28'),
  ('PO-20260720-149', '待验收', '2026-07-29'),
  ('PO-20260720-149', '已完成', '2026-07-30'),
  ('PO-20260829-150', '备货中', '2026-08-30'),
  ('PO-20260829-150', '待发货', '2026-09-01'),
  ('PO-20260829-150', '运输中', '2026-09-03'),
  ('PO-20260829-150', '已到货', '2026-09-06'),
  ('PO-20260829-150', '待验收', '2026-09-07'),
  ('PO-20260829-150', '已完成', '2026-09-09');
