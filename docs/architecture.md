# 钢管租赁管理系统 - 技术架构方案

## 1. 系统概述

钢管租赁管理系统是一个面向钢管出租行业的综合管理平台，用于处理租赁合同、库存管理、订单处理、费用结算等核心业务。

## 2. 系统架构

### 2.1 总体架构

```
┌─────────────────┐
│   前端应用       │ (Vue.js / React)
└────────┬────────┘
         │
┌────────▼────────┐
│   API 网关      │ (Kong / Nginx)
└────────┬────────┘
         │
┌────────▼────────────────────┐
│   后端服务                    │ (Node.js / Python / Java)
├─────────────┬────────────────┤
│  业务逻辑层  │   服务模块     │
│             ├─ 合同服务      │
│             ├─ 库存服务      │
│             ├─ 订单服务      │
│             ├─ 客户服务      │
│             ├─ 费用服务      │
│             └─ 报表服务      │
└────────┬────────────────────┘
         │
┌────────▼────────┐
│  数据访问层     │ (ORM / SQL)
└────────┬────────┘
         │
┌────────▼────────┐
│   数据库         │ (MySQL/PostgreSQL)
└─────────────────┘
```

### 2.2 分层设计

| 层级 | 技术栈 | 职责 |
|------|--------|------|
| 表现层 | Vue.js / React | 用户界面，交互逻辑 |
| 业务逻辑层 | Node.js / Python / Java | 核心业务处理 |
| 数据访问层 | ORM (Sequelize / SQLAlchemy) | 数据库操作 |
| 数据层 | MySQL / PostgreSQL | 数据存储 |

## 3. 核心模块设计

### 3.1 租赁合同管理 (Contract Management)
- 合同创建、修改、删除
- 合同状态管理（草稿、生效、结束）
- 合同签署和审批流程
- 合同期限管理

### 3.2 库存管理 (Inventory Management)
- 钢管入库、出库操作
- 库存实时追踪
- 库存预警系统
- 库位管理

### 3.3 订单管理 (Order Management)
- 租赁订单创建和处理
- 订单状态流转（待审批、进行中、已完成）
- 订单关联钢管追踪
- 订单取消和修改

### 3.4 客户管理 (Customer Management)
- 客户信息档案维护
- 客户分类（企业、个人）
- 信用等级管理
- 联系方式管理

### 3.5 费用管理 (Fee Management)
- 租赁费用计算
- 超期费用处理
- 损坏赔偿计算
- 发票生成

### 3.6 报表系统 (Report System)
- 租赁统计报表
- 收入报表
- 库存报表
- 客户报表

## 4. 数据库设计原则

### 4.1 主要表结构

```
users (用户表)
  ├─ id (主键)
  ├─ username
  ├─ email
  ├─ role (角色)
  └─ created_at

customers (客户表)
  ├─ id
  ├─ name
  ├─ type (企业/个人)
  ├─ credit_level
  └─ contact_info

contracts (合同表)
  ├─ id
  ├─ customer_id (外键)
  ├─ contract_number
  ├─ status
  ├─ start_date
  ├─ end_date
  └─ terms

steel_pipes (钢管表)
  ├─ id
  ├─ pipe_number
  ├─ specification
  ├─ location
  └─ status (在库/出租/维修)

rental_orders (租赁订单表)
  ├─ id
  ├─ customer_id
  ├─ contract_id
  ├─ order_date
  ├─ start_date
  ├─ end_date
  └─ status

order_items (订单项目表)
  ├─ id
  ├─ order_id
  ├─ pipe_id
  ├─ quantity
  └─ daily_rate

fees (费用表)
  ├─ id
  ├─ order_id
  ├─ fee_type (租赁费/超期费)
  ├─ amount
  └─ description
```

## 5. API 接口规范

### 5.1 RESTful API 设计
- 使用 HTTP 标准方法: GET, POST, PUT, DELETE, PATCH
- 资源路径: `/api/v1/{resource}/{id}`
- 返回 JSON 格式响应
- 统一错误处理机制

### 5.2 API 响应格式

```json
{
  "code": 200,
  "message": "Success",
  "data": {
    // 实际数据
  },
  "timestamp": "2024-01-01T00:00:00Z"
}
```

### 5.3 认证与授权
- JWT 令牌认证
- 基于角色的访问控制 (RBAC)
- 权限检查中间件

## 6. 技术栈选择

### 后端技术栈
- **开发语言**: Node.js (Express.js) / Python (FastAPI/Django) / Java (Spring Boot)
- **ORM**: Sequelize / SQLAlchemy / JPA
- **数据库**: PostgreSQL / MySQL
- **缓存**: Redis
- **消息队列**: RabbitMQ / Kafka (可选)

### 前端技术栈
- **框架**: Vue.js 3 / React 18
- **状态管理**: Vuex / Redux
- **HTTP 客户端**: Axios
- **UI 组件库**: Element UI / Ant Design

### 开发工具
- **版本控制**: Git / GitHub
- **容器化**: Docker
- **编排**: Docker Compose / Kubernetes
- **CI/CD**: GitHub Actions / Jenkins

## 7. 安全考虑

- SQL 注入防护
- XSS 防护
- CSRF 防护
- 数据加密（敏感信息）
- API 速率限制
- 审计日志记录

## 8. 性能优化

- 数据库索引优化
- 缓存策略（Redis）
- API 分页处理
- 异步任务处理
- 数据库连接池

## 9. 部署架构

```
开发环境 → 测试环境 → 预发布环境 → 生产环境
   (Dev)      (QA)       (Staging)      (Prod)
```

## 10. 项目初始化清单

- [ ] 选定具体的技术栈
- [ ] 建立项目仓库结构
- [ ] 配置开发环境
- [ ] 建立 CI/CD 流程
- [ ] 创建数据库初始化脚本
- [ ] 编写 API 文档模板
- [ ] 建立代码审查规范

## 11. 下一步

完成技术架构方案后，需要按以下顺序进行：

1. ✅ **技术架构方案制定** (当前)
2. ⏳ **数据库设计与建立**
3. ⏳ **API接口规范定义**
4. ⏳ **各功能模块开发**

---

**文档版本**: 1.0  
**最后更新**: 2024年  
**维护者**: 开发团队
