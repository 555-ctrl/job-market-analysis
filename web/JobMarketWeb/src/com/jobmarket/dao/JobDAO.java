package com.jobmarket.dao;

import java.math.BigDecimal;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

import com.jobmarket.bean.Job;
import com.jobmarket.bean.StatRow;
import com.jobmarket.util.DBUtil;

/** 岗位DAO：JDBC参数化查询与统计。 */
public class JobDAO {

    /** 分页条件查询岗位（视图v_job_salary一次取技能串）。 */
    public List<Job> queryJobs(String city, String keyword, int page, int size) {
        List<Job> list = new ArrayList<Job>();
        StringBuilder sql = new StringBuilder();
        sql.append("SELECT job_id,title,company_name,city,salary_yearly,is_remote,skills ");
        sql.append("FROM v_job_salary WHERE 1=1 ");
        if (city != null && !city.trim().isEmpty()) {
            sql.append("AND city = ? ");
        }
        if (keyword != null && !keyword.trim().isEmpty()) {
            sql.append("AND (title LIKE ? OR company_name LIKE ? OR skills LIKE ?) ");
        }
        sql.append("ORDER BY salary_yearly DESC LIMIT ?, ? ");

        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql.toString());
            int idx = 1;
            if (city != null && !city.trim().isEmpty()) {
                ps.setString(idx++, city);
            }
            if (keyword != null && !keyword.trim().isEmpty()) {
                String kw = "%" + keyword.trim() + "%";
                ps.setString(idx++, kw);
                ps.setString(idx++, kw);
                ps.setString(idx++, kw);
            }
            ps.setInt(idx++, (page - 1) * size);
            ps.setInt(idx, size);
            rs = ps.executeQuery();
            while (rs.next()) {
                Job job = new Job();
                job.setJobId(rs.getString("job_id"));
                job.setTitle(rs.getString("title"));
                job.setCompanyName(rs.getString("company_name"));
                job.setCity(rs.getString("city"));
                BigDecimal salary = rs.getBigDecimal("salary_yearly");
                job.setSalaryYearly(salary);
                job.setRemote(rs.getInt("is_remote"));
                String skillsStr = rs.getString("skills");
                job.setSkills(skillsStr);
                job.setSkillsCount(countSkills(skillsStr));
                list.add(job);
            }
        } catch (SQLException e) {
            throw new RuntimeException("queryJobs failed", e);
        } finally {
            close(rs, ps, conn);
        }
        return list;
    }

    /** 统计岗位总数（分页用）。 */
    public int countJobs(String city, String keyword) {
        StringBuilder sql = new StringBuilder();
        sql.append("SELECT COUNT(*) FROM v_job_salary WHERE 1=1 ");
        if (city != null && !city.trim().isEmpty()) {
            sql.append("AND city = ? ");
        }
        if (keyword != null && !keyword.trim().isEmpty()) {
            sql.append("AND (title LIKE ? OR company_name LIKE ? OR skills LIKE ?) ");
        }
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql.toString());
            int idx = 1;
            if (city != null && !city.trim().isEmpty()) {
                ps.setString(idx++, city);
            }
            if (keyword != null && !keyword.trim().isEmpty()) {
                String kw = "%" + keyword.trim() + "%";
                ps.setString(idx++, kw);
                ps.setString(idx++, kw);
                ps.setString(idx++, kw);
            }
            rs = ps.executeQuery();
            if (rs.next()) {
                return rs.getInt(1);
            }
        } catch (SQLException e) {
            throw new RuntimeException("countJobs failed", e);
        } finally {
            close(rs, ps, conn);
        }
        return 0;
    }

    /** 查询所有城市（下拉筛选）。 */
    public List<String> listCities() {
        List<String> cities = new ArrayList<String>();
        String sql = "SELECT DISTINCT city FROM jobs WHERE city IS NOT NULL AND city<>'' ORDER BY city";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            rs = ps.executeQuery();
            while (rs.next()) {
                cities.add(rs.getString("city"));
            }
        } catch (SQLException e) {
            throw new RuntimeException("listCities failed", e);
        } finally {
            close(rs, ps, conn);
        }
        return cities;
    }

    /** 按城市统计岗位数。 */
    public List<StatRow> countByCity(int top) {
        List<StatRow> list = new ArrayList<StatRow>();
        String sql = "SELECT city, COUNT(*) AS cnt FROM jobs "
                + "WHERE city IS NOT NULL AND city<>'' GROUP BY city ORDER BY cnt DESC LIMIT ?";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, top);
            rs = ps.executeQuery();
            while (rs.next()) {
                list.add(new StatRow(rs.getString("city"), rs.getLong("cnt")));
            }
        } catch (SQLException e) {
            throw new RuntimeException("countByCity failed", e);
        } finally {
            close(rs, ps, conn);
        }
        return list;
    }

    /** 三表关联统计热门技能。 */
    public List<StatRow> topSkills(int top) {
        List<StatRow> list = new ArrayList<StatRow>();
        String sql = "SELECT s.skill_name, COUNT(*) AS cnt FROM job_skills js "
                + "JOIN skills s ON js.skill_id = s.skill_id "
                + "GROUP BY s.skill_id, s.skill_name ORDER BY cnt DESC LIMIT ?";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setInt(1, top);
            rs = ps.executeQuery();
            while (rs.next()) {
                list.add(new StatRow(rs.getString("skill_name"), rs.getLong("cnt")));
            }
        } catch (SQLException e) {
            throw new RuntimeException("topSkills failed", e);
        } finally {
            close(rs, ps, conn);
        }
        return list;
    }

    /** 远程与现场平均薪资对比。 */
    public List<StatRow> salaryByRemote() {
        List<StatRow> list = new ArrayList<StatRow>();
        String sql = "SELECT is_remote, COUNT(*) AS cnt, AVG(salary_yearly) AS avg_sal "
                + "FROM jobs WHERE salary_yearly IS NOT NULL GROUP BY is_remote ORDER BY is_remote";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            rs = ps.executeQuery();
            while (rs.next()) {
                String label = rs.getInt("is_remote") == 1 ? "远程岗位" : "现场岗位";
                StatRow row = new StatRow(label, rs.getLong("cnt"));
                row.setAvgSalary(rs.getDouble("avg_sal"));
                list.add(row);
            }
        } catch (SQLException e) {
            throw new RuntimeException("salaryByRemote failed", e);
        } finally {
            close(rs, ps, conn);
        }
        return list;
    }

    /** 全局概览统计。 */
    public StatRow overview() {
        String sql = "SELECT COUNT(*) AS cnt, AVG(salary_yearly) AS avg_sal, "
                + "SUM(CASE WHEN is_remote=1 THEN 1 ELSE 0 END) AS remote_cnt FROM jobs";
        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            rs = ps.executeQuery();
            if (rs.next()) {
                StatRow row = new StatRow("overview", rs.getLong("cnt"));
                row.setAvgSalary(rs.getDouble("avg_sal"));
                return row;
            }
        } catch (SQLException e) {
            throw new RuntimeException("overview failed", e);
        } finally {
            close(rs, ps, conn);
        }
        return new StatRow("overview", 0);
    }

    /** 新增岗位。 */
    public boolean insertJob(Job job) {
        String sql = "INSERT INTO jobs(job_id,title,company_name,city,salary_yearly,is_remote,skills_count) "
                + "VALUES(?,?,?,?,?,?,?)";
        Connection conn = null;
        PreparedStatement ps = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, job.getJobId());
            ps.setString(2, job.getTitle());
            ps.setString(3, job.getCompanyName());
            ps.setString(4, job.getCity());
            ps.setBigDecimal(5, job.getSalaryYearly());
            ps.setInt(6, job.getRemote());
            ps.setInt(7, job.getSkillsCount());
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            throw new RuntimeException("insertJob failed", e);
        } finally {
            close(null, ps, conn);
        }
    }

    /** 按主键删除岗位。 */
    public boolean deleteJob(String jobId) {
        String sql = "DELETE FROM jobs WHERE job_id=?";
        Connection conn = null;
        PreparedStatement ps = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, jobId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            throw new RuntimeException("deleteJob failed", e);
        } finally {
            close(null, ps, conn);
        }
    }

    /** 拆分技能串得到技能数。 */
    private int countSkills(String skillsStr) {
        if (skillsStr == null || skillsStr.trim().isEmpty()) {
            return 0;
        }
        String[] parts = skillsStr.split(",");
        int n = 0;
        for (String p : parts) {
            if (p != null && !p.trim().isEmpty()) {
                n++;
            }
        }
        return n;
    }

    private void close(ResultSet rs, PreparedStatement ps, Connection conn) {
        try {
            if (rs != null) rs.close();
            if (ps != null) ps.close();
            if (conn != null) conn.close();
        } catch (SQLException ignored) {
        }
    }
}
