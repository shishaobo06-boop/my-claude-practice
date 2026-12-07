# 004 数据库脚本（DBA 交付物）

订单履约跟踪看板的数据库层：MySQL 8 建库建表脚本 + 种子数据 + 口径验证查询。
设计细节见 [docs/数据库设计.md](docs/数据库设计.md)，需求依据见 `../001产品经理/` 的 PRD。

## 目录结构

```
004数据库脚本/
├── ddl/
│   ├── V1.0__init_schema.sql   # 建库 fulfillment + 4 张表（可重复执行）
│   └── V1.1__add_users.sql     # 增量：用户账号表（登录/注册，bcrypt 哈希）
├── seed/
│   └── V1.0__seed_data.sql     # 种子数据 150 单（自动生成，勿手改）
├── queries/
│   └── 常用口径查询.sql         # 用 SQL 复现看板核心口径，验证数据用
├── tools/
│   └── export_seed.js          # 种子数据导出工具（读前端 data.js 生成 seed）
└── docs/
    └── 数据库设计.md            # ER 图、表字典、设计取舍、版本规范
```

## 快速开始（Docker）

以下命令均在 PowerShell、本目录下执行。

**1. 启动 MySQL 8 容器**（首次会自动拉取镜像，约 1~2 分钟）：

```powershell
docker run -d --name fulfillment-mysql `
  -e MYSQL_ROOT_PASSWORD=dev123456 `
  -p 3307:3306 `
  mysql:8.4
```

> 密码 `dev123456` 仅供本机练习，勿用于任何真实环境。
> 本机 3306 已被课程容器 `mysql84` 占用，所以本项目映射到 **3307**；
> 连接串：`127.0.0.1:3307`，库名 `fulfillment`，用户 `root`。

**2. 等待数据库就绪**（首次初始化约 30~60 秒，看到 `mysqld: ready for connections` 即可）：

```powershell
docker logs -f fulfillment-mysql
```

**3. 执行建库脚本与种子数据**：

```powershell
docker cp .\ddl\V1.0__init_schema.sql fulfillment-mysql:/tmp/
docker cp .\seed\V1.0__seed_data.sql fulfillment-mysql:/tmp/
docker exec fulfillment-mysql sh -c 'mysql -uroot -p"$MYSQL_ROOT_PASSWORD" --default-character-set=utf8mb4 < /tmp/V1.0__init_schema.sql'
docker exec fulfillment-mysql sh -c 'mysql -uroot -p"$MYSQL_ROOT_PASSWORD" --default-character-set=utf8mb4 < /tmp/V1.0__seed_data.sql'
```

**4. 验证**（数据量自检应为：订单 150、在途 50、已完成 100、供应商 10）：

```powershell
docker cp .\queries\常用口径查询.sql fulfillment-mysql:/tmp/
docker exec fulfillment-mysql sh -c 'mysql -uroot -p"$MYSQL_ROOT_PASSWORD" --default-character-set=utf8mb4 -t < /tmp/常用口径查询.sql'
```

**5. 进入交互式命令行随便逛**：

```powershell
docker exec -it fulfillment-mysql mysql -uroot -pdev123456 fulfillment
```

## 日常维护

- **重置数据库**：两个建库/种子脚本都可重复执行，重跑第 3 步即可（会先 DROP 再重建）。
- **更新种子数据**：前端 `data.js` 的日期以"打开当日"为基准，如需让库里的日期平移到今天：

  ```powershell
  node tools\export_seed.js   # 重新生成 seed/V1.0__seed_data.sql
  ```

  然后重跑第 3 步。
- **结构变更**：不要改已执行的 V1.0 脚本，新增 `V1.1__xxx.sql` 增量脚本（规范见设计文档第 6 节）。
- **删除容器**：`docker rm -f fulfillment-mysql`（数据随之删除，重跑快速开始即可重建）。

## 当前状态

- [x] V1.0 建库建表 + 150 单种子数据，已在本机 Docker（mysql:8.4.13，容器 `fulfillment-mysql`，端口 3307）实际执行并验证通过，各项统计与看板页面完全一致
- [x] v1.1 真实数据接入（对应 PRD 8.1）：由 `005后端工程师` 的 Express API 读取本库，前端优先使用真实数据（模拟数据仅作兜底）；`V1.1__add_users.sql` 用户表已用于注册登录
