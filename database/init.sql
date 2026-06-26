-- 钢管租赁管理系统 - 数据库初始化脚本
-- MySQL 8.0+ / PostgreSQL 12+
-- 创建时间: 2024年
-- 说明: 初始化数据库表结构、视图和存储过程

-- ============================================================
-- 创建数据库
-- ============================================================
CREATE DATABASE IF NOT EXISTS yib_rental_system CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE yib_rental_system;

-- ============================================================
-- 用户表
-- ============================================================
CREATE TABLE IF NOT EXISTS users (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  username VARCHAR(50) UNIQUE NOT NULL COMMENT '用户名',
  email VARCHAR(100) UNIQUE NOT NULL COMMENT '邮箱',
  password_hash VARCHAR(255) NOT NULL COMMENT '密码哈希',
  real_name VARCHAR(50) NOT NULL COMMENT '真实姓名',
  phone VARCHAR(20) COMMENT '电话',
  role ENUM('admin', 'manager', 'operator', 'viewer') DEFAULT 'operator' COMMENT '用户角色',
  status ENUM('active', 'inactive', 'locked') DEFAULT 'active' COMMENT '用户状态',
  department VARCHAR(100) COMMENT '部门',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  deleted_at TIMESTAMP NULL COMMENT '删除时间（逻辑删除）',
  KEY idx_username (username),
  KEY idx_email (email),
  KEY idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='用户表';

-- ============================================================
-- 客户表
-- ============================================================
CREATE TABLE IF NOT EXISTS customers (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  customer_code VARCHAR(50) UNIQUE NOT NULL COMMENT '客户编号',
  customer_name VARCHAR(100) NOT NULL COMMENT '客户名称',
  customer_type ENUM('enterprise', 'individual', 'government') DEFAULT 'enterprise' COMMENT '客户类型',
  contact_person VARCHAR(50) COMMENT '联系人',
  contact_phone VARCHAR(20) COMMENT '联系电话',
  contact_email VARCHAR(100) COMMENT '联系邮箱',
  company_address VARCHAR(255) COMMENT '公司地址',
  business_license VARCHAR(100) COMMENT '营业执照',
  credit_level ENUM('excellent', 'good', 'average', 'poor') DEFAULT 'good' COMMENT '信用等级',
  credit_score INT DEFAULT 100 COMMENT '信用分数（0-100）',
  max_rental_amount DECIMAL(12, 2) COMMENT '最大租赁额度',
  current_debt DECIMAL(12, 2) DEFAULT 0 COMMENT '当前欠款',
  status ENUM('active', 'inactive', 'blacklist') DEFAULT 'active' COMMENT '客户状态',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  deleted_at TIMESTAMP NULL COMMENT '删除时间',
  KEY idx_customer_code (customer_code),
  KEY idx_customer_name (customer_name),
  KEY idx_status (status),
  KEY idx_credit_level (credit_level)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='客户表';

-- ============================================================
-- 钢管表
-- ============================================================
CREATE TABLE IF NOT EXISTS steel_pipes (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  pipe_code VARCHAR(50) UNIQUE NOT NULL COMMENT '钢管编号',
  specification VARCHAR(50) NOT NULL COMMENT '规格型号',
  diameter DECIMAL(6, 2) COMMENT '外径（mm）',
  wall_thickness DECIMAL(6, 2) COMMENT '壁厚（mm）',
  length DECIMAL(8, 2) COMMENT '长度（m）',
  weight DECIMAL(10, 2) COMMENT '重量（kg）',
  material VARCHAR(50) COMMENT '材质',
  status ENUM('storage', 'rental', 'maintenance', 'scrap') DEFAULT 'storage' COMMENT '状态',
  location VARCHAR(100) COMMENT '库位',
  warehouse VARCHAR(50) COMMENT '仓库',
  purchase_date DATE COMMENT '采购日期',
  purchase_price DECIMAL(10, 2) COMMENT '采购价格',
  daily_rental_rate DECIMAL(10, 2) NOT NULL COMMENT '日租赁费用',
  condition ENUM('excellent', 'good', 'fair', 'poor') DEFAULT 'good' COMMENT '管道状况',
  remarks TEXT COMMENT '备注',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  deleted_at TIMESTAMP NULL COMMENT '删除时间',
  KEY idx_pipe_code (pipe_code),
  KEY idx_specification (specification),
  KEY idx_status (status),
  KEY idx_warehouse (warehouse)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='钢管表';

-- ============================================================
-- 合同表
-- ============================================================
CREATE TABLE IF NOT EXISTS contracts (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  contract_number VARCHAR(50) UNIQUE NOT NULL COMMENT '合同号',
  customer_id BIGINT NOT NULL COMMENT '客户ID',
  contract_type ENUM('standard', 'emergency', 'long_term') DEFAULT 'standard' COMMENT '合同类型',
  contract_date DATE NOT NULL COMMENT '签约日期',
  start_date DATE NOT NULL COMMENT '生效日期',
  end_date DATE NOT NULL COMMENT '结束日期',
  duration_days INT COMMENT '租赁天数',
  total_amount DECIMAL(12, 2) NOT NULL COMMENT '合同总金额',
  status ENUM('draft', 'active', 'completed', 'terminated') DEFAULT 'draft' COMMENT '合同状态',
  payment_terms VARCHAR(100) COMMENT '付款条件',
  delivery_location VARCHAR(255) COMMENT '交货地点',
  created_by BIGINT COMMENT '创建人ID',
  approved_by BIGINT COMMENT '审批人ID',
  remarks TEXT COMMENT '备注',
  attachment_url VARCHAR(255) COMMENT '附件URL',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  CONSTRAINT fk_contracts_customer FOREIGN KEY (customer_id) REFERENCES customers(id),
  CONSTRAINT fk_contracts_created_by FOREIGN KEY (created_by) REFERENCES users(id),
  CONSTRAINT fk_contracts_approved_by FOREIGN KEY (approved_by) REFERENCES users(id),
  KEY idx_contract_number (contract_number),
  KEY idx_customer_id (customer_id),
  KEY idx_status (status),
  KEY idx_start_date (start_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='合同表';

-- ============================================================
-- 租赁订单表
-- ============================================================
CREATE TABLE IF NOT EXISTS rental_orders (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  order_number VARCHAR(50) UNIQUE NOT NULL COMMENT '订单号',
  contract_id BIGINT NOT NULL COMMENT '合同ID',
  customer_id BIGINT NOT NULL COMMENT '客户ID',
  order_date DATE NOT NULL COMMENT '订单日期',
  start_date DATE NOT NULL COMMENT '租赁开始日期',
  expected_end_date DATE NOT NULL COMMENT '预期归还日期',
  actual_end_date DATE COMMENT '实际归还日期',
  quantity INT NOT NULL COMMENT '钢管数量',
  total_quantity DECIMAL(10, 2) COMMENT '总吨位',
  order_amount DECIMAL(12, 2) NOT NULL COMMENT '订单金额',
  status ENUM('pending', 'approved', 'in_progress', 'returned', 'completed', 'cancelled') DEFAULT 'pending' COMMENT '订单状态',
  delivery_method VARCHAR(50) COMMENT '交货方式',
  delivery_address VARCHAR(255) COMMENT '交货地址',
  receiver_name VARCHAR(50) COMMENT '收货人',
  receiver_phone VARCHAR(20) COMMENT '收货人电话',
  created_by BIGINT COMMENT '创建人ID',
  approved_by BIGINT COMMENT '审批人ID',
  remarks TEXT COMMENT '备注',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  CONSTRAINT fk_rental_orders_contract FOREIGN KEY (contract_id) REFERENCES contracts(id),
  CONSTRAINT fk_rental_orders_customer FOREIGN KEY (customer_id) REFERENCES customers(id),
  CONSTRAINT fk_rental_orders_created_by FOREIGN KEY (created_by) REFERENCES users(id),
  CONSTRAINT fk_rental_orders_approved_by FOREIGN KEY (approved_by) REFERENCES users(id),
  KEY idx_order_number (order_number),
  KEY idx_customer_id (customer_id),
  KEY idx_contract_id (contract_id),
  KEY idx_status (status),
  KEY idx_order_date (order_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='租赁订单表';

-- ============================================================
-- 订单项目表
-- ============================================================
CREATE TABLE IF NOT EXISTS order_items (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  order_id BIGINT NOT NULL COMMENT '订单ID',
  pipe_id BIGINT NOT NULL COMMENT '钢管ID',
  quantity INT NOT NULL COMMENT '数量',
  unit_price DECIMAL(10, 2) NOT NULL COMMENT '单价',
  daily_rate DECIMAL(10, 2) NOT NULL COMMENT '日租赁费用',
  subtotal DECIMAL(12, 2) NOT NULL COMMENT '小计',
  rental_start_date DATE COMMENT '租赁开始日期',
  rental_end_date DATE COMMENT '租赁结束日期',
  status ENUM('pending', 'rented', 'returned', 'damaged') DEFAULT 'pending' COMMENT '项目状态',
  remarks TEXT COMMENT '备注',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  CONSTRAINT fk_order_items_order FOREIGN KEY (order_id) REFERENCES rental_orders(id) ON DELETE CASCADE,
  CONSTRAINT fk_order_items_pipe FOREIGN KEY (pipe_id) REFERENCES steel_pipes(id),
  KEY idx_order_id (order_id),
  KEY idx_pipe_id (pipe_id),
  KEY idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='订单项目表';

-- ============================================================
-- 费用表
-- ============================================================
CREATE TABLE IF NOT EXISTS fees (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  fee_number VARCHAR(50) UNIQUE NOT NULL COMMENT '费用单号',
  order_id BIGINT NOT NULL COMMENT '订单ID',
  customer_id BIGINT NOT NULL COMMENT '客户ID',
  fee_type ENUM('rental', 'overdue', 'damage', 'penalty', 'other') DEFAULT 'rental' COMMENT '费用类型',
  fee_category VARCHAR(50) COMMENT '费用分类',
  amount DECIMAL(12, 2) NOT NULL COMMENT '金额',
  paid_amount DECIMAL(12, 2) DEFAULT 0 COMMENT '已支付金额',
  unpaid_amount DECIMAL(12, 2) NOT NULL COMMENT '未支付金额',
  payment_status ENUM('unpaid', 'partial', 'paid', 'overdue') DEFAULT 'unpaid' COMMENT '支付状态',
  due_date DATE COMMENT '到期日期',
  description TEXT COMMENT '描述',
  invoice_number VARCHAR(50) COMMENT '发票号',
  created_by BIGINT COMMENT '创建人ID',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  CONSTRAINT fk_fees_order FOREIGN KEY (order_id) REFERENCES rental_orders(id),
  CONSTRAINT fk_fees_customer FOREIGN KEY (customer_id) REFERENCES customers(id),
  CONSTRAINT fk_fees_created_by FOREIGN KEY (created_by) REFERENCES users(id),
  KEY idx_fee_number (fee_number),
  KEY idx_order_id (order_id),
  KEY idx_customer_id (customer_id),
  KEY idx_fee_type (fee_type),
  KEY idx_payment_status (payment_status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='费用表';

-- ============================================================
-- 付款表
-- ============================================================
CREATE TABLE IF NOT EXISTS payments (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  payment_number VARCHAR(50) UNIQUE NOT NULL COMMENT '付款单号',
  customer_id BIGINT NOT NULL COMMENT '客户ID',
  order_id BIGINT COMMENT '关联订单ID',
  fee_id BIGINT COMMENT '关联费用ID',
  payment_method ENUM('bank_transfer', 'cash', 'check', 'credit', 'other') DEFAULT 'bank_transfer' COMMENT '付款方式',
  amount DECIMAL(12, 2) NOT NULL COMMENT '付款金额',
  payment_date DATE NOT NULL COMMENT '付款日期',
  status ENUM('pending', 'confirmed', 'completed', 'failed') DEFAULT 'pending' COMMENT '付款状态',
  bank_name VARCHAR(100) COMMENT '银行名称',
  account_number VARCHAR(50) COMMENT '账户号码',
  transaction_id VARCHAR(100) COMMENT '交易ID',
  remarks TEXT COMMENT '备注',
  created_by BIGINT COMMENT '录入人ID',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP COMMENT '更新时间',
  CONSTRAINT fk_payments_customer FOREIGN KEY (customer_id) REFERENCES customers(id),
  CONSTRAINT fk_payments_order FOREIGN KEY (order_id) REFERENCES rental_orders(id),
  CONSTRAINT fk_payments_fee FOREIGN KEY (fee_id) REFERENCES fees(id),
  CONSTRAINT fk_payments_created_by FOREIGN KEY (created_by) REFERENCES users(id),
  KEY idx_payment_number (payment_number),
  KEY idx_customer_id (customer_id),
  KEY idx_payment_date (payment_date),
  KEY idx_status (status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='付款表';

-- ============================================================
-- 库存日志表
-- ============================================================
CREATE TABLE IF NOT EXISTS inventory_logs (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  pipe_id BIGINT NOT NULL COMMENT '钢管ID',
  operation_type ENUM('in', 'out', 'transfer', 'maintenance', 'scrap') COMMENT '操作类型',
  quantity_before INT COMMENT '操作前数量',
  quantity_after INT COMMENT '操作后数量',
  related_order_id BIGINT COMMENT '关联订单ID',
  location_from VARCHAR(100) COMMENT '来源位置',
  location_to VARCHAR(100) COMMENT '目标位置',
  operator_id BIGINT COMMENT '操作人ID',
  remarks TEXT COMMENT '备注',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  CONSTRAINT fk_inventory_logs_pipe FOREIGN KEY (pipe_id) REFERENCES steel_pipes(id),
  CONSTRAINT fk_inventory_logs_operator FOREIGN KEY (operator_id) REFERENCES users(id),
  KEY idx_pipe_id (pipe_id),
  KEY idx_operation_type (operation_type),
  KEY idx_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='库存日志表';

-- ============================================================
-- 操作审计日志表
-- ============================================================
CREATE TABLE IF NOT EXISTS audit_logs (
  id BIGINT PRIMARY KEY AUTO_INCREMENT,
  user_id BIGINT NOT NULL COMMENT '用户ID',
  operation_type VARCHAR(50) NOT NULL COMMENT '操作类型',
  table_name VARCHAR(50) COMMENT '表名',
  record_id BIGINT COMMENT '记录ID',
  old_value TEXT COMMENT '修改前值',
  new_value TEXT COMMENT '修改后值',
  ip_address VARCHAR(50) COMMENT 'IP地址',
  user_agent VARCHAR(255) COMMENT 'User Agent',
  remarks TEXT COMMENT '备注',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP COMMENT '创建时间',
  CONSTRAINT fk_audit_logs_user FOREIGN KEY (user_id) REFERENCES users(id),
  KEY idx_user_id (user_id),
  KEY idx_operation_type (operation_type),
  KEY idx_created_at (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci COMMENT='操作审计日志表';

-- ============================================================
-- 初始化数据
-- ============================================================

-- 插入管理员用户
INSERT INTO users (username, email, password_hash, real_name, phone, role, status, department)
VALUES ('admin', 'admin@yib.com', '$2b$10$LQv3c1yqBWVHxkd0LHAkCOYz6TtxMQJqhN8/LewY5sNfZ5Py4TG6m', '系统管理员', '13800000001', 'admin', 'active', '管理部');

-- 插入测试客户
INSERT INTO customers (customer_code, customer_name, customer_type, contact_person, contact_phone, contact_email, credit_level, credit_score, status)
VALUES 
('CUST001', '北京建筑有限公司', 'enterprise', '李经理', '13800000002', 'contact@company.com', 'good', 100, 'active'),
('CUST002', '山东工程公司', 'enterprise', '王主任', '13800000003', 'wang@company.com', 'excellent', 100, 'active');

-- 插入测试钢管
INSERT INTO steel_pipes (pipe_code, specification, diameter, wall_thickness, length, weight, material, status, warehouse, purchase_date, purchase_price, daily_rental_rate, condition)
VALUES 
('PIPE001', 'φ114×4.5', 114, 4.5, 12, 450, '20号钢', 'storage', '1号仓库', '2024-01-01', 2500, 50, 'good'),
('PIPE002', 'φ114×4.5', 114, 4.5, 12, 450, '20号钢', 'storage', '1号仓库', '2024-01-01', 2500, 50, 'good'),
('PIPE003', 'φ89×3.5', 89, 3.5, 12, 280, '20号钢', 'storage', '1号仓库', '2024-01-15', 1800, 35, 'good');

-- ============================================================
-- 创建视图 - 订单统计视图
-- ============================================================
CREATE VIEW order_statistics AS
SELECT 
  ro.id,
  ro.order_number,
  ro.customer_id,
  c.customer_name,
  ro.status,
  COUNT(oi.id) as item_count,
  COALESCE(SUM(oi.subtotal), 0) as total_amount,
  ro.created_at
FROM rental_orders ro
LEFT JOIN customers c ON ro.customer_id = c.id
LEFT JOIN order_items oi ON ro.id = oi.order_id
GROUP BY ro.id, ro.order_number, ro.customer_id, c.customer_name, ro.status, ro.created_at;

-- ============================================================
-- 创建视图 - 费用统计视图
-- ============================================================
CREATE VIEW fee_statistics AS
SELECT 
  f.id,
  f.fee_number,
  f.customer_id,
  c.customer_name,
  f.fee_type,
  f.amount,
  f.paid_amount,
  f.unpaid_amount,
  f.payment_status,
  f.created_at
FROM fees f
LEFT JOIN customers c ON f.customer_id = c.id;

-- ============================================================
-- 创建视图 - 客户应收账款视图
-- ============================================================
CREATE VIEW customer_receivables AS
SELECT 
  c.id,
  c.customer_code,
  c.customer_name,
  COALESCE(SUM(f.unpaid_amount), 0) as total_receivable,
  COALESCE(SUM(CASE WHEN f.payment_status = 'overdue' THEN f.unpaid_amount ELSE 0 END), 0) as overdue_amount,
  c.credit_level,
  c.credit_score
FROM customers c
LEFT JOIN fees f ON c.id = f.customer_id AND f.payment_status IN ('unpaid', 'partial', 'overdue')
GROUP BY c.id, c.customer_code, c.customer_name, c.credit_level, c.credit_score;

-- ============================================================
-- 创建存储过程 - 计算订单费用
-- ============================================================
DELIMITER //

CREATE PROCEDURE calculate_rental_fee(
  IN p_order_id BIGINT,
  OUT p_total_fee DECIMAL(12, 2)
)
BEGIN
  SELECT COALESCE(SUM(oi.daily_rate * DATEDIFF(ro.expected_end_date, ro.start_date)), 0)
  INTO p_total_fee
  FROM order_items oi
  JOIN rental_orders ro ON oi.order_id = ro.id
  WHERE oi.order_id = p_order_id;
END//

-- ============================================================
-- 创建存储过程 - 生成订单号
-- ============================================================
CREATE PROCEDURE generate_order_number(
  OUT p_order_number VARCHAR(50)
)
BEGIN
  DECLARE v_date_str VARCHAR(8);
  DECLARE v_seq INT;
  
  SELECT DATE_FORMAT(NOW(), '%Y%m%d') INTO v_date_str;
  SELECT COALESCE(MAX(CAST(SUBSTRING(order_number, 10) AS UNSIGNED)), 0) + 1
  INTO v_seq
  FROM rental_orders
  WHERE order_number LIKE CONCAT('ORD', v_date_str, '%');
  
  SET p_order_number = CONCAT('ORD', v_date_str, LPAD(v_seq, 5, '0'));
END//

DELIMITER ;

-- ============================================================
-- 创建触发器 - 订单项目插入时更新钢管状态
-- ============================================================
DELIMITER //

CREATE TRIGGER update_pipe_status_on_order_insert
AFTER INSERT ON order_items
FOR EACH ROW
BEGIN
  UPDATE steel_pipes
  SET status = 'rental'
  WHERE id = NEW.pipe_id AND status = 'storage';
END//

-- ============================================================
-- 创建触发器 - 订单项目删除时恢复钢管状态
-- ============================================================
CREATE TRIGGER update_pipe_status_on_order_delete
AFTER DELETE ON order_items
FOR EACH ROW
BEGIN
  UPDATE steel_pipes
  SET status = 'storage'
  WHERE id = OLD.pipe_id AND status = 'rental'
  AND id NOT IN (SELECT pipe_id FROM order_items WHERE status IN ('rented', 'pending'));
END//

DELIMITER ;

-- ============================================================
-- 表初始化完成
-- ============================================================
COMMIT;
