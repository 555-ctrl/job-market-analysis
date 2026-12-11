package com.jobmarket.servlet;

import java.io.IOException;
import java.math.BigDecimal;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import com.jobmarket.bean.Job;
import com.jobmarket.dao.JobDAO;

/** 岗位管理Servlet。 */
@WebServlet("/manage")
public class JobManageServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    /** GET显示管理页，避免405。 */
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("/views/admin.jsp").forward(request, response);
    }

    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");
        JobDAO dao = new JobDAO();
        if ("add".equals(action)) {
            Job job = new Job();
            job.setJobId(request.getParameter("jobId"));
            job.setTitle(request.getParameter("title"));
            job.setCompanyName(request.getParameter("companyName"));
            job.setCity(request.getParameter("city"));
            String sal = request.getParameter("salary");
            if (sal != null && !sal.trim().isEmpty()) {
                try {
                    job.setSalaryYearly(new BigDecimal(sal));
                } catch (NumberFormatException ignored) {
                    job.setSalaryYearly(BigDecimal.ZERO);
                }
            }
            job.setRemote("1".equals(request.getParameter("remote")) ? 1 : 0);
            dao.insertJob(job);
        } else if ("delete".equals(action)) {
            dao.deleteJob(request.getParameter("jobId"));
        }
        response.sendRedirect(request.getContextPath() + "/jobs");
    }
}
