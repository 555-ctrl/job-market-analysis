package com.jobmarket.listener;

import jakarta.servlet.ServletContext;
import jakarta.servlet.ServletContextEvent;
import jakarta.servlet.ServletContextListener;
import jakarta.servlet.http.HttpSessionEvent;
import jakarta.servlet.http.HttpSessionListener;

/** 在线人数监听器：会话增减计数。 */
public class OnlineCountListener implements ServletContextListener, HttpSessionListener {

    public static final String ONLINE_COUNT = "onlineCount";

    public void contextInitialized(ServletContextEvent event) {
        ServletContext ctx = event.getServletContext();
        ctx.setAttribute(ONLINE_COUNT, 0);
        ctx.setAttribute("appStartMessage", "岗位分析系统已启动");
    }

    public void contextDestroyed(ServletContextEvent event) {
    }

    public void sessionCreated(HttpSessionEvent event) {
        ServletContext ctx = event.getSession().getServletContext();
        Integer count = (Integer) ctx.getAttribute(ONLINE_COUNT);
        ctx.setAttribute(ONLINE_COUNT, count == null ? 1 : count + 1);
    }

    public void sessionDestroyed(HttpSessionEvent event) {
        ServletContext ctx = event.getSession().getServletContext();
        Integer count = (Integer) ctx.getAttribute(ONLINE_COUNT);
        ctx.setAttribute(ONLINE_COUNT, count == null || count <= 0 ? 0 : count - 1);
    }
}
