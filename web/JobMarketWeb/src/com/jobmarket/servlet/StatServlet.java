package com.jobmarket.servlet;

import java.io.IOException;
import java.util.List;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import com.jobmarket.bean.StatRow;
import com.jobmarket.dao.JobDAO;

/** 统计分析Servlet。 */
@WebServlet("/stats")
public class StatServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        JobDAO dao = new JobDAO();
        request.setAttribute("cityRows", dao.countByCity(10));
        request.setAttribute("skillRows", dao.topSkills(12));
        request.setAttribute("remoteRows", dao.salaryByRemote());
        request.setAttribute("overview", dao.overview());
        request.getRequestDispatcher("/views/stats.jsp").forward(request, response);
    }
}
