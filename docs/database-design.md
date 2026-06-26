# 钢管租赁管理系统 - 数据库设计文档

## 1. 数据库概述

### 1.1 数据库选择
- **主要数据库**: MySQL 8.0+ / PostgreSQL 12+
- **字符集**: UTF-8MB4 (支持中文和emoji)
- **排序规则**: utf8mb4_unicode_ci

### 1.2 数据库名称
```sql
CREATE DATABASE yib_rental_system CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
```

## 2. 表结构设计

### 2.1 用户表 (users)

存储系统用户信息

| 字段 | 类型 | 说明 |
|------|------|------|
| id | BIGINT | 用户ID（主键） |
| username | VARCHAR(50) | 用户名（唯一） |
| email | VARCHAR(100) | 邮箱（唯一） |
| password_hash | VARCHAR(255) | 密码哈希 |
| real_name | VARCHAR(50) | 真实姓名 |
| phone | VARCHAR(20) | 电话 |
| role | ENUM | 用户角色：admin/manager/operator/viewer |
| status | ENUM | 用户状态：active/inactive/locked |
| department | VARCHAR(100) | 部门 |
| created_at | TIMESTAMP | 创建时间 |
| updated_at | TIMESTAMP | 更新时间 |
| deleted_at | TIMESTAMP | 删除时间（逻辑删除） |

### 2.2 客户表 (customers)

存储租赁客户信息

| 字段 | 类型 | 说明 |
|------|------|------|
| id | BIGINT | 客户ID（主键） |
| customer_code | VARCHAR(50) | 客户编号（唯一） |
| customer_name | VARCHAR(100) | 客户名称 |
| customer_type | ENUM | 客户类型：enterprise/individual/government |
| contact_person | VARCHAR(50) | 联系人 |
| contact_phone | VARCHAR(20) | 联系电话 |
| contact_email | VARCHAR(100) | 联系邮箱 |
| company_address | VARCHAR(255) | 公司地址 |
| business_license | VARCHAR(100) | 营业执照 |
| credit_level | ENUM | 信用等级：excellent/good/average/poor |
| credit_score | INT | 信用分数（0-100） |
| max_rental_amount | DECIMAL(12, 2) | 最大租赁额度 |
| current_debt | DECIMAL(12, 2) | 当前欠款 |
| status | ENUM | 客户状态：active/inactive/blacklist |
| created_at | TIMESTAMP | 创建时间 |
| updated_at | TIMESTAMP | 更新时间 |

### 2.3 钢管表 (steel_pipes)

存储钢管库存信息

| 字段 | 类型 | 说明 |
|------|------|------|
| id | BIGINT | 钢管ID（主键） |
| pipe_code | VARCHAR(50) | 钢管编号（唯一） |
| specification | VARCHAR(50) | 规格型号 |
| diameter | DECIMAL(6, 2) | 外径（mm） |
| wall_thickness | DECIMAL(6, 2) | 壁厚（mm） |
| length | DECIMAL(8, 2) | 长度（m） |
| weight | DECIMAL(10, 2) | 重量（kg） |
| material | VARCHAR(50) | 材质 |
| status | ENUM | 状态：storage/rental/maintenance/scrap |
| location | VARCHAR(100) | 库位 |
| warehouse | VARCHAR(50) | 仓库 |
| purchase_date | DATE | 采购日期 |
| purchase_price | DECIMAL(10, 2) | 采购价格 |
| daily_rental_rate | DECIMAL(10, 2) | 日租赁费用 |
| condition | ENUM | 管道状况：excellent/good/fair/poor |
| remarks | TEXT | 备注 |
| created_at | TIMESTAMP | 创建时间 |
| updated_at | TIMESTAMP | 更新时间 |

### 2.4 合同表 (contracts)

存储租赁合同信息

| 字段 | 类型 | 说明 |
|------|------|------|
| id | BIGINT | 合同ID（主键） |
| contract_number | VARCHAR(50) | 合同号（唯一） |
| customer_id | BIGINT | 客户ID（外键） |
| contract_type | ENUM | 合同类型：standard/emergency/long_term |
| contract_date | DATE | 签约日期 |
| start_date | DATE | 生效日期 |
| end_date | DATE | 结束日期 |
| duration_days | INT | 租赁天数 |
| total_amount | DECIMAL(12, 2) | 合同总金额 |
| status | ENUM | 合同状态：draft/active/completed/terminated |
| payment_terms | VARCHAR(100) | 付款条件 |
| delivery_location | VARCHAR(255) | 交货地点 |
| created_by | BIGINT | 创建人ID（外键） |
| approved_by | BIGINT | 审批人ID（外键） |
| remarks | TEXT | 备注 |
| attachment_url | VARCHAR(255) | 附件URL |
| created_at | TIMESTAMP | 创建时间 |
| updated_at | TIMESTAMP | 更新时间 |

### 2.5 租赁订单表 (rental_orders)

存储租赁订单信息

| 字段 | 类型 | 说明 |
|------|------|------|
| id | BIGINT | 订单ID（主键） |
| order_number | VARCHAR(50) | 订单号（唯一） |
| contract_id | BIGINT | 合同ID（外键） |
| customer_id | BIGINT | 客户ID（外键） |
| order_date | DATE | 订单日期 |
| start_date | DATE | 租赁开始日期 |
| expected_end_date | DATE | 预期归还日期 |
| actual_end_date | DATE | 实际归还日期 |
| quantity | INT | 钢管数量 |
| total_quantity | DECIMAL(10, 2) | 总吨位 |
| order_amount | DECIMAL(12, 2) | 订单金额 |
| status | ENUM | 订单状态：pending/approved/in_progress/returned/completed/cancelled |
| delivery_method | VARCHAR(50) | 交货方式 |
| delivery_address | VARCHAR(255) | 交货地址 |
| receiver_name | VARCHAR(50) | 收货人 |
| receiver_phone | VARCHAR(20) | 收货人电话 |
| created_by | BIGINT | 创建人ID（外键） |
| approved_by | BIGINT | 审批人ID（外键） |
| remarks | TEXT | 备注 |
| created_at | TIMESTAMP | 创建时间 |
| updated_at | TIMESTAMP | 更新时间 |

### 2.6 订单项目表 (order_items)

存储订单中的具体钢管项目

| 字段 | 类型 | 说明 |
|------|------|------|
| id | BIGINT | 项目ID（主键） |
| order_id | BIGINT | 订单ID（外键） |
| pipe_id | BIGINT | 钢管ID（外键） |
| quantity | INT | 数量 |
| unit_price | DECIMAL(10, 2) | 单价 |
| daily_rate | DECIMAL(10, 2) | 日租赁费用 |
| subtotal | DECIMAL(12, 2) | 小计 |
| rental_start_date | DATE | 租赁开始日期 |
| rental_end_date | DATE | 租赁结束日期 |
| status | ENUM | 项目状态：pending/rented/returned/damaged |
| remarks | TEXT | 备注 |
| created_at | TIMESTAMP | 创建时间 |
| updated_at | TIMESTAMP | 更新时间 |

### 2.7 费用表 (fees)

存储租赁费用和额外费用

| 字段 | 类型 | 说明 |
|------|------|------|
| id | BIGINT | 费用ID（主键） |
| fee_number | VARCHAR(50) | 费用单号（唯一） |
| order_id | BIGINT | 订单ID（外键） |
| customer_id | BIGINT | 客户ID（外键） |
| fee_type | ENUM | 费用类型：rental/overdue/damage/penalty/other |
| fee_category | VARCHAR(50) | 费用分类 |
| amount | DECIMAL(12, 2) | 金额 |
| paid_amount | DECIMAL(12, 2) | 已支付金额 |
| unpaid_amount | DECIMAL(12, 2) | 未支付金额 |
| payment_status | ENUM | 支付状态：unpaid/partial/paid/overdue |
| due_date | DATE | 到期日期 |
| description | TEXT | 描述 |
| invoice_number | VARCHAR(50) | 发票号 |
| created_by | BIGINT | 创建人ID（外键） |
| created_at | TIMESTAMP | 创建时间 |
| updated_at | TIMESTAMP | 更新时间 |

### 2.8 付款表 (payments)

记录付款信息

| 字段 | 类型 | 说明 |
|------|------|------|
| id | BIGINT | 付款ID（主键） |
| payment_number | VARCHAR(50) | 付款单号（唯一） |
| customer_id | BIGINT | 客户ID（外键） |
| order_id | BIGINT | 订单ID（外键） |
| fee_id | BIGINT | 费用ID（外键） |
| payment_method | ENUM | 付款方式：bank_transfer/cash/check/credit/other |
| amount | DECIMAL(12, 2) | 付款金额 |
| payment_date | DATE | 付款日期 |
| status | ENUM | 付款状态：pending/confirmed/completed/failed |
| bank_name | VARCHAR(100) | 银行名称 |
| account_number | VARCHAR(50) | 账户号码 |
| transaction_id | VARCHAR(100) | 交易ID |
| remarks | TEXT | 备注 |
| created_by | BIGINT | 录入人ID（外键） |
| created_at | TIMESTAMP | 创建时间 |
| updated_at | TIMESTAMP | 更新时间 |

### 2.9 库存日志表 (inventory_logs)

记录库存变动日志

| 字段 | 类型 | 说明 |
|------|------|------|
| id | BIGINT | 日志ID（主键） |
| pipe_id | BIGINT | 钢管ID（外键） |
| operation_type | ENUM | 操作类型：in/out/transfer/maintenance/scrap |
| quantity_before | INT | 操作前数量 |
| quantity_after | INT | 操作后数量 |
| related_order_id | BIGINT | 关联订单ID |
| location_from | VARCHAR(100) | 来源位置 |
| location_to | VARCHAR(100) | 目标位置 |
| operator_id | BIGINT | 操作人ID（外键） |
| remarks | TEXT | 备注 |
| created_at | TIMESTAMP | 创建时间 |

### 2.10 操作日志表 (audit_logs)

记录系统操作审计日志

| 字段 | 类型 | 说明 |
|------|------|------|
| id | BIGINT | 日志ID（主键） |
| user_id | BIGINT | 用户ID（外键） |
| operation_type | VARCHAR(50) | 操作类型 |
| table_name | VARCHAR(50) | 表名 |
| record_id | BIGINT | 记录ID |
| old_value | TEXT | 修改前值 |
| new_value | TEXT | 修改后值 |
| ip_address | VARCHAR(50) | IP地址 |
| user_agent | VARCHAR(255) | User Agent |
| remarks | TEXT | 备注 |
| created_at | TIMESTAMP | 创建时间 |

## 3. 数据关系图

```
users (1) ──────┬─────── (N) contracts
                ├─────── (N) rental_orders
                ├─────── (N) fees
                ├─────── (N) payments
                ├─────── (N) inventory_logs
                └─────── (N) audit_logs

customers (1) ──┬─────── (N) contracts
                ├─────── (N) rental_orders
                ├─────── (N) fees
                └─────── (N) payments

steel_pipes (1) ┬─────── (N) order_items
                └─────── (N) inventory_logs

contracts (1) ──────── (N) rental_orders

rental_orders (1) ─────┬──── (N) order_items
                       ├──── (N) fees
                       └──── (N) payments

order_items (N) ──────── (1) steel_pipes

fees (1) ────── (N) payments
```

## 4. 索引策略

### 4.1 主键索引
所有表都包含主键索引

### 4.2 唯一索引
- users: username, email
- customers: customer_code
- steel_pipes: pipe_code
- contracts: contract_number
- rental_orders: order_number
- fees: fee_number
- payments: payment_number

### 4.3 普通索引
- 状态字段索引
- 日期字段索引
- 客户ID、订单ID等外键索引
- 创建时间、更新时间索引

## 5. 数据完整性约束

### 5.1 外键约束
所有外键关系均设置 FOREIGN KEY 约束，确保数据一致性

### 5.2 级联删除
- order_items 表设置 ON DELETE CASCADE，订单删除时自动删除订单项目

### 5.3 逻辑删除
- users、customers、steel_pipes 表包含 deleted_at 字段，实现软删除

## 6. 备份策略

- 每日全量备份（凌晨 2:00）
- 每小时增量备份
- 备份文件保留 30 天
- 异地备份（云存储）

## 7. 性能优化建议

- 为常用查询条件添加复合索引
- 定期分析和优化慢查询
- 使用数据库连接池
- 实现分区表（如按年份）
- 使用缓存层（Redis）减少数据库查询

---

**文档版本**: 1.0  
**最后更新**: 2024年  
**维护者**: 开发团队
