CREATE DATABASE IF NOT EXISTS streaming_dbms;
USE streaming_dbms;

DROP TABLE IF EXISTS Watch_History;
DROP TABLE IF EXISTS Subscriptions;
DROP TABLE IF EXISTS Subscription_Plans;
DROP TABLE IF EXISTS Episodes;
DROP TABLE IF EXISTS Genres;
DROP TABLE IF EXISTS Studios;
DROP TABLE IF EXISTS Content_Items;
DROP TABLE IF EXISTS Users;

CREATE TABLE Users (
    user_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    date_of_birth DATE,
    country VARCHAR(100),
    join_date DATE DEFAULT (CURRENT_DATE),
    is_active TINYINT(1) DEFAULT 1
);

CREATE TABLE Content_Items (
    content_id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(255) NOT NULL,
    release_year INT,
    duration_minutes INT,
    language VARCHAR(50),
    age_rating VARCHAR(10)
);

CREATE TABLE Genres (
    genre_id INT PRIMARY KEY AUTO_INCREMENT,
    genre_name VARCHAR(50) NOT NULL
);

CREATE TABLE Studios (
    studio_id INT PRIMARY KEY AUTO_INCREMENT,
    studio_name VARCHAR(100),
    country VARCHAR(100),
    founded_year INT
);

CREATE TABLE Episodes (
    episode_id INT PRIMARY KEY AUTO_INCREMENT,
    content_id INT,
    season_number INT,
    episode_number INT,
    title VARCHAR(255),
    FOREIGN KEY (content_id) REFERENCES Content_Items(content_id)
);

CREATE TABLE Subscription_Plans (
    plan_id INT PRIMARY KEY AUTO_INCREMENT,
    plan_name VARCHAR(50),
    monthly_price DECIMAL(10, 2),
    max_streams INT,
    resolution_limit VARCHAR(20)
);

CREATE TABLE Subscriptions (
    subscription_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT,
    plan_id INT,
    status VARCHAR(20),
    FOREIGN KEY (user_id) REFERENCES Users(user_id),
    FOREIGN KEY (plan_id) REFERENCES Subscription_Plans(plan_id)
);

CREATE TABLE Watch_History (
    history_id INT PRIMARY KEY AUTO_INCREMENT,
    user_id INT,
    content_id INT,
    episode_id INT,
    watch_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    progress_pct INT,
    is_completed TINYINT(1),
    FOREIGN KEY (user_id) REFERENCES Users(user_id),
    FOREIGN KEY (content_id) REFERENCES Content_Items(content_id)
);

INSERT INTO Subscription_Plans (plan_name, monthly_price, max_streams, resolution_limit) VALUES 
('Basic', 9.99, 1, '720p'),
('Standard', 15.49, 2, '1080p'),
('Premium', 19.99, 4, '4K');

INSERT INTO Users (full_name, email, country, date_of_birth) VALUES 
('Ahmed Al-Mansoori', 'ahmed.uae@example.com', 'UAE', '1992-05-15'),
('Sarah Miller', 'sarah.usa@example.com', 'USA', '1988-11-22'),
('Robert Campbell', 'robert.can@example.com', 'Canada', '1995-01-30'),
('Kofi Thompson', 'kofi.jam@example.com', 'Jamaica', '1990-07-12'),
('Fatima Al-Hashimi', 'fatima.uae@example.com', 'UAE', '1994-03-08'),
('John Smith', 'john.usa@example.com', 'USA', '1985-12-05');

INSERT INTO Content_Items (title, release_year, duration_minutes, language, age_rating) VALUES 
('Desert Sands', 2023, 120, 'Arabic', 'PG-13'),
('Midnight in New York', 2022, 105, 'English', 'R'),
('Island Vibes', 2021, 90, 'English', 'G'),
('The Northern Lights', 2024, 110, 'English', 'PG');
