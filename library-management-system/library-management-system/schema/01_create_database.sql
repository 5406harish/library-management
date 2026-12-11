-- ============================================================
-- Library Management System
-- File: 01_create_database.sql
-- Description: Creates the database and sets the active context.
-- Engine: MySQL 8.0+
-- ============================================================

DROP DATABASE IF EXISTS library_management;
CREATE DATABASE library_management
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE library_management;
