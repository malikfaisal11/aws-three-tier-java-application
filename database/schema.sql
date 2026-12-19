-- Database schema for the Java Login Application
-- Compatible with MySQL 8.0

USE javaapp;

CREATE TABLE IF NOT EXISTS Employee (
    id INT NOT NULL AUTO_INCREMENT,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    username VARCHAR(100) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    regdate DATE DEFAULT (CURRENT_DATE),
    PRIMARY KEY (id)
);
