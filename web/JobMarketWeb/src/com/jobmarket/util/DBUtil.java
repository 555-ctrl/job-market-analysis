package com.jobmarket.util;

import java.io.IOException;
import java.io.InputStream;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.Properties;

/** DB工具类：从db.properties读取连接参数。 */
public final class DBUtil {

    private static final Properties PROPS = new Properties();
    private static String url;
    private static String username;
    private static String password;

    static {
        InputStream in = DBUtil.class.getClassLoader().getResourceAsStream("db.properties");
        if (in == null) {
            throw new RuntimeException("db.properties not found in classpath");
        }
        try {
            PROPS.load(in);
            Class.forName(PROPS.getProperty("db.driver"));
            url = PROPS.getProperty("db.url");
            username = PROPS.getProperty("db.username");
            password = PROPS.getProperty("db.password");
        } catch (IOException e) {
            throw new RuntimeException("load db.properties failed", e);
        } catch (ClassNotFoundException e) {
            throw new RuntimeException("MySQL JDBC driver not found", e);
        } finally {
            try {
                in.close();
            } catch (IOException ignored) {
            }
        }
    }

    private DBUtil() {
    }

    public static Connection getConnection() throws SQLException {
        return DriverManager.getConnection(url, username, password);
    }
}
