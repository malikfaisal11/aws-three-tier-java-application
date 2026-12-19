package com.dpt.demo;

import java.security.Principal;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.ModelAndView;

@Controller
public class login {

    @GetMapping("/login")
    public ModelAndView loginForm(
            @RequestParam(name = "error", required = false)
            String error) {

        ModelAndView mv = new ModelAndView("login");

        if (error != null) {
            mv.addObject("errorMessage",
                "Invalid username or password");
        }

        return mv;
    }

    @GetMapping("/user")
    public ModelAndView userPage(Principal principal) {

        ModelAndView mv = new ModelAndView("user");

        mv.addObject("username", principal.getName());

        return mv;
    }
}