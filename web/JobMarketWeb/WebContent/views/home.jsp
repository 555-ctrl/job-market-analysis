<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List, com.jobmarket.bean.StatRow, java.text.DecimalFormat" %>
<%
    StatRow overview = (StatRow) request.getAttribute("overview");
    List<StatRow> skillRows = (List<StatRow>) request.getAttribute("skillRows");
    Integer online = (Integer) application.getAttribute("onlineCount");
    DecimalFormat df = new DecimalFormat("#,##0");
    long total = overview == null ? 0 : overview.getCount();
    double avg = overview == null ? 0 : overview.getAvgSalary();
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>首页 - 招聘市场分析系统</title>
<style>
/* ============================================================
   招聘市场分析系统 — 数据刊物风格
   纸感底色 / 墨蓝正文 / 朱红强调 / 衬线标题 / 等宽数字
   ============================================================ */
:root {
  --paper: #f6f4ee;
  --paper-2: #efece2;
  --ink: #1a2b40;
  --ink-soft: #52637a;
  --rule: #d8d3c6;
  --accent: #c1452f;
  --accent-soft: #e9d9d2;
  --serif: Georgia, "Songti SC", "SimSun", serif;
  --sans: "PingFang SC", "Microsoft YaHei", system-ui, sans-serif;
  --mono: "SFMono-Regular", Consolas, "Liberation Mono", monospace;
}

* { margin: 0; padding: 0; box-sizing: border-box; }

body {
  font-family: var(--sans);
  background: var(--paper);
  color: var(--ink);
  line-height: 1.65;
  -webkit-font-smoothing: antialiased;
}

/* 页头：编辑部式刊头 */
.masthead {
  border-bottom: 4px solid var(--ink);
  background: var(--paper);
  padding: 26px 0 18px;
}
.masthead-inner {
  max-width: 1180px;
  margin: 0 auto;
  padding: 0 32px;
  display: flex;
  align-items: flex-end;
  justify-content: space-between;
  gap: 24px;
  flex-wrap: wrap;
}
.brand-kicker {
  font-family: var(--mono);
  font-size: 11px;
  letter-spacing: 0.18em;
  text-transform: uppercase;
  color: var(--accent);
  margin-bottom: 4px;
}
.brand-title {
  font-family: var(--serif);
  font-weight: 700;
  font-size: clamp(26px, 3.4vw, 40px);
  line-height: 1.1;
  letter-spacing: 0.01em;
}
.nav {
  display: flex;
  gap: 26px;
  padding-bottom: 4px;
  flex-wrap: wrap;
  align-items: center;
}
.nav a {
  color: var(--ink-soft);
  text-decoration: none;
  font-size: 14px;
  letter-spacing: 0.03em;
  padding-bottom: 3px;
  border-bottom: 2px solid transparent;
  transition: color .2s ease, border-color .2s ease;
}
.nav a:hover, .nav a.active {
  color: var(--accent);
  border-bottom-color: var(--accent);
}
.nav .live {
  font-family: var(--mono);
  font-size: 12px;
  color: var(--ink-soft);
  border: 1px solid var(--rule);
  padding: 3px 9px;
  border-radius: 2px;
}
.nav .live b { color: var(--accent); font-weight: 700; }

/* 主体网格 */
.sheet {
  max-width: 1180px;
  margin: 0 auto;
  padding: 40px 32px 72px;
}
.lede {
  font-family: var(--serif);
  font-size: clamp(17px, 1.8vw, 21px);
  color: var(--ink-soft);
  max-width: 720px;
  margin-bottom: 34px;
  line-height: 1.7;
}

/* 关键指标：大字衬线 + 细分隔线 */
.metrics {
  display: grid;
  grid-template-columns: repeat(3, 1fr);
  gap: 0;
  border-top: 1px solid var(--rule);
  border-bottom: 1px solid var(--rule);
  margin-bottom: 46px;
}
.metric {
  padding: 22px 26px 24px;
  border-right: 1px solid var(--rule);
}
.metric:last-child { border-right: none; }
.metric .value {
  font-family: var(--serif);
  font-size: clamp(34px, 4.6vw, 56px);
  line-height: 1;
  font-variant-numeric: tabular-nums;
  letter-spacing: -0.02em;
  color: var(--ink);
}
.metric .unit {
  font-family: var(--mono);
  font-size: 12px;
  color: var(--accent);
  margin-left: 4px;
}
.metric .label {
  margin-top: 10px;
  font-size: 12px;
  letter-spacing: 0.14em;
  text-transform: uppercase;
  color: var(--ink-soft);
}

/* 栏目标题 */
.section-head {
  display: flex;
  align-items: baseline;
  gap: 14px;
  margin: 40px 0 18px;
}
.section-head .no {
  font-family: var(--mono);
  font-size: 12px;
  color: var(--accent);
  letter-spacing: 0.1em;
}
.section-head h2 {
  font-family: var(--serif);
  font-size: clamp(20px, 2.4vw, 27px);
  font-weight: 700;
}
.section-head .rule {
  flex: 1;
  border-bottom: 1px solid var(--rule);
  transform: translateY(-6px);
}

/* 排行榜：条带内嵌在表格中 */
.board {
  width: 100%;
  border-collapse: collapse;
  font-variant-numeric: tabular-nums;
}
.board th {
  text-align: left;
  font-family: var(--mono);
  font-size: 11px;
  letter-spacing: 0.12em;
  text-transform: uppercase;
  color: var(--ink-soft);
  font-weight: 400;
  padding: 8px 10px 10px;
  border-bottom: 2px solid var(--ink);
}
.board td {
  padding: 11px 10px;
  border-bottom: 1px solid var(--rule);
  font-size: 14px;
}
.board tbody tr:hover { background: var(--paper-2); }
.board .rank {
  font-family: var(--mono);
  color: var(--accent);
  font-size: 12px;
  width: 42px;
}
.board .name { font-weight: 500; }
.board .num {
  font-family: var(--mono);
  font-size: 13px;
  text-align: right;
  width: 92px;
}
.board .bar-cell { width: 42%; }
.bar {
  display: block;
  height: 8px;
  background: var(--accent);
  min-width: 2px;
}
.bar-track {
  display: block;
  background: var(--accent-soft);
  height: 8px;
}

/* 筛选栏 */
.filters {
  display: flex;
  gap: 12px;
  align-items: stretch;
  flex-wrap: wrap;
  padding: 18px 0 24px;
  border-bottom: 1px solid var(--rule);
  margin-bottom: 8px;
}
.filters select, .filters input {
  font-family: var(--sans);
  font-size: 14px;
  color: var(--ink);
  background: #fff;
  border: 1px solid var(--rule);
  border-radius: 2px;
  padding: 9px 12px;
  outline: none;
}
.filters input { flex: 1; min-width: 220px; }
.filters select:focus, .filters input:focus { border-color: var(--accent); }
.btn {
  font-family: var(--sans);
  font-size: 14px;
  letter-spacing: 0.04em;
  background: var(--ink);
  color: #fff;
  border: 1px solid var(--ink);
  padding: 9px 22px;
  border-radius: 2px;
  cursor: pointer;
  transition: background .2s ease;
}
.btn:hover { background: var(--accent); border-color: var(--accent); }
.btn-danger { background: transparent; color: var(--accent); border-color: var(--accent); }
.btn-danger:hover { background: var(--accent); color: #fff; }

/* 分页 */
.pager { display: flex; gap: 6px; margin-top: 22px; flex-wrap: wrap; }
.pager a {
  font-family: var(--mono);
  font-size: 13px;
  text-decoration: none;
  color: var(--ink);
  border: 1px solid var(--rule);
  padding: 5px 11px;
  border-radius: 2px;
}
.pager a:hover { border-color: var(--accent); color: var(--accent); }
.pager a.active { background: var(--ink); color: #fff; border-color: var(--ink); }

/* 详情 */
.detail-grid {
  display: grid;
  grid-template-columns: 160px 1fr;
  gap: 0;
  border-top: 2px solid var(--ink);
  margin-bottom: 30px;
}
.detail-grid dt {
  font-family: var(--mono);
  font-size: 11px;
  letter-spacing: 0.1em;
  text-transform: uppercase;
  color: var(--ink-soft);
  padding: 12px 10px;
  border-bottom: 1px solid var(--rule);
}
.detail-grid dd {
  padding: 12px 10px;
  border-bottom: 1px solid var(--rule);
  font-size: 15px;
}
.tag {
  display: inline-block;
  font-family: var(--mono);
  font-size: 12px;
  background: var(--accent-soft);
  color: var(--accent);
  padding: 3px 9px;
  margin: 3px 5px 3px 0;
  border-radius: 2px;
}
.desc-text { font-size: 14px; color: var(--ink-soft); line-height: 1.8; white-space: pre-wrap; }

/* 表单 */
.form-block {
  border-top: 2px solid var(--ink);
  padding-top: 18px;
  margin-bottom: 40px;
}
.form-block h3 { font-family: var(--serif); font-size: 19px; margin-bottom: 14px; }
.form-row { display: flex; gap: 10px; flex-wrap: wrap; margin-bottom: 10px; align-items: center; }
.form-row input {
  font-family: var(--sans);
  font-size: 14px;
  border: 1px solid var(--rule);
  background: #fff;
  padding: 9px 11px;
  border-radius: 2px;
}
.form-row label { font-size: 13px; color: var(--ink-soft); }

/* 运行截图占位 */
.fig-note {
  font-size: 13px;
  color: var(--ink-soft);
  border: 1px dashed var(--rule);
  padding: 30px;
  text-align: center;
  margin-bottom: 22px;
  background: var(--paper-2);
}

/* 页脚 */
.colophon {
  border-top: 1px solid var(--rule);
  margin-top: 60px;
  padding-top: 18px;
  font-family: var(--mono);
  font-size: 11px;
  letter-spacing: 0.06em;
  color: var(--ink-soft);
}

@media (max-width: 720px) {
  .masthead-inner, .sheet { padding-left: 18px; padding-right: 18px; }
  .metrics { grid-template-columns: 1fr; }
  .metric { border-right: none; border-bottom: 1px solid var(--rule); }
  .metric:last-child { border-bottom: none; }
  .detail-grid { grid-template-columns: 1fr; }
  .nav { gap: 14px; }
}

</style>
</head>
<body>
<header class="masthead">
    <div class="masthead-inner">
        <div>
            <div class="brand-kicker">Job Market · Data Desk</div>
            <div class="brand-title">数据分析师（美国）招聘市场分析</div>
        </div>
        <nav class="nav">
            <a href="<%=request.getContextPath()%>/home" class="active">首页</a>
            <a href="<%=request.getContextPath()%>/jobs">岗位检索</a>
            <a href="<%=request.getContextPath()%>/stats">统计分析</a>
            <a href="<%=request.getContextPath()%>/manage">管理</a>
            <span class="live">在线 <b><%=online == null ? 0 : online%></b></span>
        </nav>
    </div>
</header>

<main class="sheet">
    <p class="lede">从公开招聘数据中提炼岗位规模、薪资水平与技能需求，用数据说话。</p>

    <section class="metrics">
        <div class="metric">
            <div class="value"><%=df.format(total)%></div>
            <div class="label">岗位总数 / Positions</div>
        </div>
        <div class="metric">
            <div class="value"><%=df.format(avg)%><span class="unit">USD</span></div>
            <div class="label">平均年薪 / Avg. Salary</div>
        </div>
        <div class="metric">
            <div class="value"><%=online == null ? 0 : online%></div>
            <div class="label">当前在线 / Online</div>
        </div>
    </section>

    <div class="section-head">
        <span class="no">01</span>
        <h2>热门技能</h2>
        <span class="rule"></span>
    </div>
    <table class="board">
        <thead>
        <tr><th>排名</th><th>技能</th><th>需求岗位数</th><th>分布</th></tr>
        </thead>
        <tbody>
        <%
            if (skillRows != null) {
                long max = 1;
                for (StatRow r : skillRows) if (r.getCount() > max) max = r.getCount();
                int rank = 1;
                for (StatRow r : skillRows) {
                    int w = (int) (r.getCount() * 100 / max);
        %>
        <tr>
            <td class="rank"><%=String.format("%02d", rank++)%></td>
            <td class="name"><%=r.getLabel()%></td>
            <td class="num"><%=df.format(r.getCount())%></td>
            <td class="bar-cell"><span class="bar-track"><span class="bar" style="width:<%=w%>%"></span></span></td>
        </tr>
        <%
                }
            }
        %>
        </tbody>
    </table>

</main>
</body>
</html>
