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

/** 首页Servlet：聚合概览与统计。 */
@WebServlet("/home")
public class HomeServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        JobDAO dao = new JobDAO();
        StatRow overview = dao.overview();
        List<StatRow> cityRows = dao.countByCity(8);
        List<StatRow> skillRows = dao.topSkills(10);
        List<StatRow> remoteRows = dao.salaryByRemote();

        request.setAttribute("overview", overview);
        request.setAttribute("cityRows", cityRows);
        request.setAttribute("skillRows", skillRows);
        request.setAttribute("remoteRows", remoteRows);
        request.getRequestDispatcher("/views/home.jsp").forward(request, response);
    }
}
