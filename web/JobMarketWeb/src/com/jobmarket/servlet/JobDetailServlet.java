package com.jobmarket.servlet;

import java.io.IOException;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import com.jobmarket.bean.Job;
import com.jobmarket.util.DBUtil;

/** 岗位详情Servlet。 */
@WebServlet("/detail")
public class JobDetailServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String jobId = request.getParameter("id");
        Job job = null;
        List<String> skills = new ArrayList<String>();

        // 无id时重定向到列表
        if (jobId == null || jobId.trim().isEmpty()) {
            response.sendRedirect(request.getContextPath() + "/jobs");
            return;
        }

        String sql = "SELECT j.job_id,j.title,j.company_name,j.location,j.city,j.state,"
                + "j.salary_yearly,j.salary_min,j.salary_max,j.is_remote,j.schedule_type,"
                + "j.posted_at,j.description FROM jobs j WHERE j.job_id=?";
        String skillSql = "SELECT s.skill_name FROM job_skills js JOIN skills s "
                + "ON js.skill_id=s.skill_id WHERE js.job_id=? ORDER BY s.skill_name";

        Connection conn = null;
        PreparedStatement ps = null;
        ResultSet rs = null;
        try {
            conn = DBUtil.getConnection();
            ps = conn.prepareStatement(sql);
            ps.setString(1, jobId);
            rs = ps.executeQuery();
            if (rs.next()) {
                job = new Job();
                job.setJobId(rs.getString("job_id"));
                job.setTitle(rs.getString("title"));
                job.setCompanyName(rs.getString("company_name"));
                job.setLocation(rs.getString("location"));
                job.setCity(rs.getString("city"));
                job.setState(rs.getString("state"));
                job.setSalaryYearly(rs.getBigDecimal("salary_yearly"));
                job.setSalaryMin(rs.getBigDecimal("salary_min"));
                job.setSalaryMax(rs.getBigDecimal("salary_max"));
                job.setRemote(rs.getInt("is_remote"));
                job.setScheduleType(rs.getString("schedule_type"));
                job.setPostedAt(rs.getString("posted_at"));
                job.setDescription(rs.getString("description"));
            }
            if (ps != null) ps.close();
            ps = conn.prepareStatement(skillSql);
            ps.setString(1, jobId);
            rs = ps.executeQuery();
            while (rs.next()) {
                skills.add(rs.getString("skill_name"));
            }
        } catch (SQLException e) {
            throw new ServletException("query detail failed", e);
        } finally {
            try {
                if (rs != null) rs.close();
                if (ps != null) ps.close();
                if (conn != null) conn.close();
            } catch (SQLException ignored) {
            }
        }

        request.setAttribute("job", job);
        request.setAttribute("skills", skills);
        request.getRequestDispatcher("/views/detail.jsp").forward(request, response);
    }
}
