# 招聘数据分析系统（Java Web 展示层）

本项目是 `job-market-analysis` 的 Web 展示层，用 JSP + Servlet + JavaBean + JDBC 把仓库中的招聘数据以网页形式呈现。它与根目录的 Python 分析脚本、FastAPI 接口共用同一个 MySQL 数据库 `job_market`。

## 技术栈

- JDK 21
- Apache Tomcat 10.1（Servlet 6.0 / jakarta.servlet）
- MySQL 8.0
- MySQL Connector/J 8.4.0（不包含在仓库中，见下）
- Eclipse IDE（Dynamic Web Project，可选，也可用命令行构建）

## 目录结构

```text
web/JobMarketWeb/
├── src/
│   ├── db.properties.example   # 配置模板，复制为 db.properties 后填写密码
│   └── com/jobmarket/
│       ├── bean/               # Job、StatRow
│       ├── dao/                # JobDAO
│       ├── servlet/            # 首页/检索/详情/统计/管理
│       ├── filter/             # EncodingFilter
│       ├── listener/           # OnlineCountListener
│       └── util/               # DBUtil
├── WebContent/
│   ├── views/                  # JSP 页面
│   ├── css/                    # 样式
│   └── WEB-INF/
│       ├── web.xml
│       └── lib/                # 放置 mysql-connector-j jar
├── sql/
│   └── init.sql                # 建表与少量测试数据
├── .project / .classpath / .settings/   # Eclipse 工程元数据
└── README.md
```

## 部署步骤（Linux）

以下命令假设你已在仓库根目录，且 MySQL 已安装并启动。

### 1. 准备数据库

复用仓库根目录的建表脚本和导入脚本，不必重复造数据：

```bash
mysql -u root -p < sql/01_create_tables.sql
python3 scripts/02_import_to_mysql.py
```

若只想快速看效果，也可以用本模块自带的样例数据：

```bash
mysql -u root -p < web/JobMarketWeb/sql/init.sql
```

### 2. 配置数据库连接

```bash
cp web/JobMarketWeb/src/db.properties.example web/JobMarketWeb/src/db.properties
vi web/JobMarketWeb/src/db.properties
```

把 `db.password` 改成你本机 MySQL 密码。`db.properties` 已加入 `.gitignore`，不会被提交。

### 3. 下载 JDBC 驱动

```bash
curl -L -o web/JobMarketWeb/WebContent/WEB-INF/lib/mysql-connector-j-8.4.0.jar \
  https://repo1.maven.org/maven2/com/mysql/mysql-connector-j/8.4.0/mysql-connector-j-8.4.0.jar
```

### 4. 部署到 Tomcat

方式 A（Eclipse）：`File > Import > Existing Projects into Workspace`，选择 `web/JobMarketWeb`，然后 Run on Server。

方式 B（命令行）：把工程编译并打成 WAR，或用 Tomcat 的 manager 部署：

```bash
cd web/JobMarketWeb
mkdir -p build/classes
javac -encoding UTF-8 \
  -cp "WebContent/WEB-INF/lib/mysql-connector-j-8.4.0.jar:$CATALINA_HOME/lib/servlet-api.jar" \
  -d build/classes $(find src -name '*.java')
cp -r WebContent/* build/
cp -r build/classes build/WEB-INF/
cd build && zip -r ../JobMarketWeb.war .
cp ../JobMarketWeb.war $CATALINA_HOME/webapps/
```

### 5. 访问

启动 Tomcat 后打开：

```text
http://localhost:8080/JobMarketWeb/home
```

首页显示岗位总量、平均年薪和热门技能；导航栏可进入岗位检索、统计分析和岗位管理。

## 功能

| 路径 | 说明 |
|------|------|
| `/home` | 首页概览，热门技能排行 |
| `/jobs` | 岗位分页检索，按城市和关键字过滤 |
| `/detail?id=...` | 岗位详情，含技能清单 |
| `/stats` | 城市分布、技能排行、远程与现场薪资对比 |
| `/manage` | 岗位新增与删除（演示 JDBC 写操作） |

## 与 Python 部分的关系

- 二者共用 MySQL 数据库 `job_market` 与三表结构（`jobs` / `skills` / `job_skills`）
- Python 脚本负责数据清洗、入库、统计与 FastAPI 接口
- 本 Java Web 模块负责把同一份数据做成可交互的网页展示
- `sql/01_create_tables.sql` 是唯一的建表来源，Web 模块的 `sql/init.sql` 只用于快速演示
