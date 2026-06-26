# 项目目录结构

```
yib/
├── docs/                          # 文档目录
│   ├── architecture.md            # 技术架构方案
│   ├── api-specification.md       # API 规范文档
│   ├── database-design.md         # 数据库设计文档
│   └── deployment.md              # 部署文档
│
├── backend/                       # 后端项目
│   ├── src/
│   │   ├── config/               # 配置文件
│   │   ├── models/               # 数据模型
│   │   ├── controllers/          # 控制器
│   │   ├── services/             # 业务服务层
│   │   ├── routes/               # 路由定义
│   │   ├── middleware/           # 中间件
│   │   ├── utils/                # 工具函数
│   │   └── app.js                # 应用入口
│   ├── tests/                    # 测试文件
│   ├── package.json              # 依赖配置
│   └── .env.example              # 环境变量示例
│
├── frontend/                      # 前端项目
│   ├── src/
│   │   ├── components/           # 组件
│   │   ├── views/                # 页面
│   │   ├── api/                  # API 调用
│   │   ├── store/                # 状态管理
│   │   ├── router/               # 路由配置
│   │   ├── assets/               # 静态资源
│   │   ├── styles/               # 样式文件
│   │   └── main.js               # 应用入口
│   ├── public/                   # 公共文件
│   ├── tests/                    # 测试文件
│   ├── package.json              # 依赖配置
│   └── vite.config.js            # 构建配置
│
├── database/                      # 数据库相关
│   ├── migrations/               # 数据库迁移
│   ├── seeds/                    # 初始数据
│   └── schemas/                  # 数据库 schema
│
├── docker/                        # Docker 相关
│   ├── Dockerfile.backend        # 后端镜像
│   ├── Dockerfile.frontend       # 前端镜像
│   └── docker-compose.yml        # Docker Compose 配置
│
├── .github/
│   └── workflows/                # GitHub Actions
│       ├── ci.yml                # CI 流程
│       └── cd.yml                # CD 流程
│
├── .env.example                  # 环境变量示例
├── .gitignore                    # Git 忽略文件
├── docker-compose.yml            # 本地开发环境配置
├── README.md                     # 项目说明
└── CONTRIBUTING.md               # 贡献指南
```

## 目录说明

### `/docs` - 文档
- 存放所有项目文档
- 包括架构设计、API 规范、部署指南等

### `/backend` - 后端应用
- Node.js/Python/Java 应用
- 业务逻辑实现
- 数据库交互

### `/frontend` - 前端应用
- Vue.js/React 应用
- 用户界面实现
- 前端路由和状态管理

### `/database` - 数据库
- 数据库迁移脚本
- 初始化数据
- Schema 定义

### `/docker` - 容器配置
- Docker 镜像定义
- Docker Compose 配置

### `/.github/workflows` - CI/CD
- 自动化测试
- 自动化部署
