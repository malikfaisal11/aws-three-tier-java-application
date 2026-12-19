package com.dpt.demo;

import java.nio.charset.StandardCharsets;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.PreparedStatement;
import java.sql.SQLException;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.ModelAndView;

@Controller
public class register {

    private static final Logger logger =
            LoggerFactory.getLogger(register.class);

    @Value("${spring.datasource.url}")
    private String url;

    @Value("${spring.datasource.username}")
    private String dbUsername;

    @Value("${spring.datasource.password}")
    private String dbPassword;

    private final PasswordEncoder passwordEncoder;

    public register(PasswordEncoder passwordEncoder) {
        this.passwordEncoder = passwordEncoder;
    }

    @GetMapping("/register")
    public ModelAndView registerForm() {
        return new ModelAndView("register");
    }

    @PostMapping("/register")
    public ModelAndView registerUser(
            @RequestParam("firstName") String firstName,
            @RequestParam("lastName") String lastName,
            @RequestParam("email") String email,
            @RequestParam("userName") String userName,
            @RequestParam("password") String password) {

        ModelAndView mv = new ModelAndView("register");

        if (!userName.matches("[A-Za-z0-9_.-]{3,100}")
                || password.length() < 8
                || password.getBytes(StandardCharsets.UTF_8).length > 72
                || firstName.trim().isEmpty()
                || lastName.trim().isEmpty()
                || email.trim().isEmpty()
                || firstName.length() > 100
                || lastName.length() > 100
                || email.length() > 150) {

            mv.addObject("message", "Invalid registration details.");
            return mv;
        }

        String sql = "INSERT INTO Employee "
            + "(first_name, last_name, email, username, password, regdate) "
            + "VALUES (?, ?, ?, ?, ?, CURDATE())";

        try (Connection con =
                 DriverManager.getConnection(url, dbUsername, dbPassword);
             PreparedStatement stmt = con.prepareStatement(sql)) {

            stmt.setString(1, firstName);
            stmt.setString(2, lastName);
            stmt.setString(3, email);
            stmt.setString(4, userName);
            stmt.setString(5, passwordEncoder.encode(password));

            stmt.executeUpdate();

            mv.addObject("message",
                "User account has been added for " + userName);

        } catch (SQLException ex) {

            logger.error(
                "Registration SQL failure: SQLState={}, ErrorCode={}, Exception={}",
                ex.getSQLState(),
                ex.getErrorCode(),
                ex.getClass().getSimpleName()
            );

            mv.addObject("message",
                "Registration failed. Check your details or try another username.");
        }

        return mv;
    }
}