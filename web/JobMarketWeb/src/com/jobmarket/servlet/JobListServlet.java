package com.jobmarket.servlet;

import java.io.IOException;
import java.util.List;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import com.jobmarket.bean.Job;
import com.jobmarket.dao.JobDAO;

/** 岗位列表Servlet：分页与条件检索。 */
@WebServlet("/jobs")
public class JobListServlet extends HttpServlet {

    private static final long serialVersionUID = 1L;
    private static final int PAGE_SIZE = 10;

    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String city = request.getParameter("city");
        String keyword = request.getParameter("keyword");
        int page = parsePage(request.getParameter("page"));

        JobDAO dao = new JobDAO();
        int total = dao.countJobs(city, keyword);
        int totalPages = (total + PAGE_SIZE - 1) / PAGE_SIZE;
        if (totalPages == 0) {
            totalPages = 1;
        }
        if (page > totalPages) {
            page = totalPages;
        }
        List<Job> jobs = dao.queryJobs(city, keyword, page, PAGE_SIZE);
        List<String> cities = dao.listCities();

        request.setAttribute("jobs", jobs);
        request.setAttribute("cities", cities);
        request.setAttribute("city", city);
        request.setAttribute("keyword", keyword);
        request.setAttribute("page", page);
        request.setAttribute("totalPages", totalPages);
        request.setAttribute("total", total);
        request.getRequestDispatcher("/views/jobs.jsp").forward(request, response);
    }

    private int parsePage(String s) {
        if (s == null || s.trim().isEmpty()) {
            return 1;
        }
        try {
            int p = Integer.parseInt(s);
            return p < 1 ? 1 : p;
        } catch (NumberFormatException e) {
            return 1;
        }
    }
}
