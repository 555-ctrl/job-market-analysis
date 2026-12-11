<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List, com.jobmarket.bean.Job, java.text.DecimalFormat" %>
<%
    List<Job> jobs = (List<Job>) request.getAttribute("jobs");
    List<String> cities = (List<String>) request.getAttribute("cities");
    String city = (String) request.getAttribute("city");
    String keyword = (String) request.getAttribute("keyword");
    Integer pageNo = (Integer) request.getAttribute("page");
    Integer totalPages = (Integer) request.getAttribute("totalPages");
    Integer total = (Integer) request.getAttribute("total");
    DecimalFormat df = new DecimalFormat("#,##0");
%>
<!DOCTYPE html>
<html>
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>岗位检索 - 招聘市场分析系统</title>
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
            <a href="<%=request.getContextPath()%>/home">首页</a>
            <a href="<%=request.getContextPath()%>/jobs" class="active">岗位检索</a>
            <a href="<%=request.getContextPath()%>/stats">统计分析</a>
            <a href="<%=request.getContextPath()%>/manage">管理</a>
        </nav>
    </div>
</header>

<main class="sheet">
    <div class="section-head" style="margin-top:0">
        <span class="no">02</span>
        <h2>岗位检索</h2>
        <span class="rule"></span>
    </div>
    <p class="lede" style="margin-bottom:20px">共检索到 <strong><%=total == null ? 0 : df.format(total)%></strong> 个岗位，可按城市与关键字筛选。</p>

    <form class="filters" method="get" action="<%=request.getContextPath()%>/jobs">
        <select name="city">
            <option value="">全部城市</option>
            <% if (cities != null) for (String c : cities) { %>
            <option value="<%=c%>" <%=c.equals(city) ? "selected" : ""%>><%=c%></option>
            <% } %>
        </select>
        <input type="text" name="keyword" placeholder="标题 / 公司 / 技能关键字" value="<%=keyword == null ? "" : keyword%>">
        <button class="btn" type="submit">检索</button>
    </form>

    <table class="board">
        <thead>
        <tr><th>岗位名称</th><th>公司</th><th>城市</th><th style="text-align:right">年薪(USD)</th><th>方式</th><th></th></tr>
        </thead>
        <tbody>
        <%
            if (jobs != null) for (Job j : jobs) {
        %>
        <tr>
            <td class="name"><a style="color:inherit;text-decoration:none" href="<%=request.getContextPath()%>/detail?id=<%=j.getJobId()%>"><%=j.getTitle()%></a></td>
            <td><%=j.getCompanyName() == null ? "—" : j.getCompanyName()%></td>
            <td><%=j.getCity() == null ? "—" : j.getCity()%></td>
            <td class="num"><%=j.getSalaryYearly() == null ? "—" : df.format(j.getSalaryYearly())%></td>
            <td><span class="tag"><%=j.getRemote() == 1 ? "远程" : "现场"%></span></td>
            <td class="num"><a style="color:var(--accent)" href="<%=request.getContextPath()%>/detail?id=<%=j.getJobId()%>">详情 →</a></td>
        </tr>
        <% } %>
        </tbody>
    </table>

    <div class="pager">
        <% for (int i = 1; i <= totalPages; i++) { %>
        <a class="<%=i == pageNo ? "active" : ""%>"
           href="<%=request.getContextPath()%>/jobs?page=<%=i%>&city=<%=city == null ? "" : city%>&keyword=<%=keyword == null ? "" : keyword%>"><%=i%></a>
        <% } %>
    </div>

</main>
</body>
</html>
