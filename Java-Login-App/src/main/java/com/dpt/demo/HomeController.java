package com.dpt.demo;

import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.servlet.ModelAndView;

@Controller
public class HomeController {

    @RequestMapping("home")
    public ModelAndView home() {
        return new ModelAndView("home");
    }

    @RequestMapping("/")
    public ModelAndView defaultHome() {
        return new ModelAndView("home");
    }
}
