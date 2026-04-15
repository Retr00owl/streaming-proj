CREATE DATABASE IF NOT EXISTS streaming_dbms;
USE streaming_dbms;
-- Drop tables in reverse dependency order to avoid FK conflicts
DROP TABLE IF EXISTS Watch_History;
DROP TABLE IF EXISTS Payments;
DROP TABLE IF EXISTS Subscriptions;
DROP TABLE IF EXISTS Reviews;
DROP TABLE IF EXISTS Content_Genres;
DROP TABLE IF EXISTS Content_Studios;
DROP TABLE IF EXISTS Episodes;
DROP TABLE IF EXISTS Content_Items;
DROP TABLE IF EXISTS Genres;
DROP TABLE IF EXISTS Studios;
DROP TABLE IF EXISTS Subscription_Plans;
DROP TABLE IF EXISTS Users;


-- 1. SUBSCRIPTION_PLANS
CREATE TABLE Subscription_Plans (
    plan_id         INT             PRIMARY KEY AUTO_INCREMENT,
    plan_name       VARCHAR(100)    NOT NULL,
    monthly_price   DECIMAL(8,2)    NOT NULL,
    max_streams     INT             NOT NULL,
    resolution_limit VARCHAR(20)   NOT NULL,
    has_downloads   BOOLEAN         NOT NULL DEFAULT FALSE
);

INSERT INTO Subscription_Plans (plan_name, monthly_price, max_streams, resolution_limit, has_downloads) VALUES
('Basic',       4.99,   1, '480p',  FALSE),
('Standard',    9.99,   2, '1080p', FALSE),
('Premium',    14.99,   4, '4K',    TRUE),
('Family',     18.99,   6, '4K',    TRUE),
('Student',     4.49,   1, '720p',  FALSE),
('Duo',         7.99,   2, '1080p', FALSE),
('Ultimate',   19.99,   4, '8K',    TRUE),
('Kids',        3.99,   2, '720p',  FALSE),
('Lite',        2.99,   1, '480p',  FALSE),
('Enterprise', 49.99,  10, '4K',    TRUE);

-- 2. USERS
CREATE TABLE Users (
    user_id         INT             PRIMARY KEY AUTO_INCREMENT,
    full_name       VARCHAR(150)    NOT NULL,
    email           VARCHAR(200)    NOT NULL UNIQUE,
    date_of_birth   DATE,
    country         VARCHAR(100),
    join_date       DATE            NOT NULL,
    is_active       BOOLEAN         NOT NULL DEFAULT TRUE
);

INSERT INTO Users (full_name, email, date_of_birth, country, join_date, is_active) VALUES
('Aryan Mehta',        'aryan.mehta@email.com',      '1998-03-15', 'India',          '2022-01-10', TRUE),
('Sara Al Mansoori',   'sara.almansoori@email.com',  '1995-07-22', 'UAE',            '2022-03-05', TRUE),
('Lucas Ferreira',     'lucas.ferreira@email.com',   '2000-11-30', 'Brazil',         '2023-06-18', TRUE),
('Emily Watson',       'emily.watson@email.com',     '1993-04-08', 'USA',            '2021-09-25', TRUE),
('Yuki Tanaka',        'yuki.tanaka@email.com',      '1997-12-01', 'Japan',          '2022-11-12', TRUE),
('Omar Hassan',        'omar.hassan@email.com',      '1990-08-17', 'Egypt',          '2020-05-30', TRUE),
('Priya Nair',         'priya.nair@email.com',       '1999-02-14', 'India',          '2023-01-07', TRUE),
('James Okafor',       'james.okafor@email.com',     '1985-06-20', 'Nigeria',        '2019-12-01', FALSE),
('Chen Wei',           'chen.wei@email.com',         '2001-09-09', 'China',          '2024-02-20', TRUE),
('Fatima Zahra',       'fatima.zahra@email.com',     '1994-01-25', 'Morocco',        '2021-07-14', TRUE);

-- 3. SUBSCRIPTIONS  
CREATE TABLE Subscriptions (
    subscription_id INT             PRIMARY KEY AUTO_INCREMENT,
    user_id         INT             NOT NULL,
    plan_id         INT             NOT NULL,
    start_date      DATE            NOT NULL,
    end_date        DATE,
    auto_renew      BOOLEAN         NOT NULL DEFAULT TRUE,
    status          VARCHAR(50)     NOT NULL DEFAULT 'active',
    FOREIGN KEY (user_id) REFERENCES Users(user_id),
    FOREIGN KEY (plan_id) REFERENCES Subscription_Plans(plan_id)
);

INSERT INTO Subscriptions (user_id, plan_id, start_date, end_date, auto_renew, status) VALUES
(1,  3, '2024-01-01', '2025-01-01', TRUE,  'active'),
(2,  2, '2024-03-01', '2025-03-01', TRUE,  'active'),
(3,  1, '2023-06-18', '2024-06-18', FALSE, 'expired'),
(4,  7, '2024-05-10', '2025-05-10', TRUE,  'active'),
(5,  3, '2024-11-12', '2025-11-12', TRUE,  'active'),
(6,  4, '2024-02-01', '2025-02-01', TRUE,  'active'),
(7,  5, '2024-01-07', '2025-01-07', FALSE, 'active'),
(8,  2, '2019-12-01', '2020-12-01', FALSE, 'cancelled'),
(9,  1, '2024-02-20', '2025-02-20', TRUE,  'active'),
(10, 6, '2024-07-14', '2025-07-14', TRUE,  'active');

-- 4. PAYMENTS 
CREATE TABLE Payments (
    payment_id      INT             PRIMARY KEY AUTO_INCREMENT,
    subscription_id INT             NOT NULL,
    amount          DECIMAL(8,2)    NOT NULL,
    currency        VARCHAR(10)     NOT NULL DEFAULT 'USD',
    method          VARCHAR(50)     NOT NULL,
    payment_date    DATETIME        NOT NULL,
    status          VARCHAR(50)     NOT NULL DEFAULT 'completed',
    FOREIGN KEY (subscription_id) REFERENCES Subscriptions(subscription_id)
);

INSERT INTO Payments (subscription_id, amount, currency, method, payment_date, status) VALUES
(1,  14.99, 'USD', 'Credit Card',   '2024-01-01 09:00:00', 'completed'),
(2,   9.99, 'AED', 'Debit Card',    '2024-03-01 11:30:00', 'completed'),
(3,   4.99, 'BRL', 'PayPal',        '2023-06-18 14:15:00', 'completed'),
(4,  19.99, 'USD', 'Credit Card',   '2024-05-10 08:45:00', 'completed'),
(5,  14.99, 'JPY', 'Credit Card',   '2024-11-12 20:00:00', 'completed'),
(6,  18.99, 'EGP', 'Bank Transfer', '2024-02-01 10:00:00', 'completed'),
(7,   4.49, 'INR', 'UPI',           '2024-01-07 16:30:00', 'completed'),
(8,   9.99, 'USD', 'Credit Card',   '2019-12-01 12:00:00', 'failed'),
(9,   4.99, 'CNY', 'WeChat Pay',    '2024-02-20 18:00:00', 'completed'),
(10,  7.99, 'MAD', 'Debit Card',    '2024-07-14 09:15:00', 'completed');

-- 5. STUDIOS
CREATE TABLE Studios (
    studio_id       INT             PRIMARY KEY AUTO_INCREMENT,
    name            VARCHAR(150)    NOT NULL,
    country         VARCHAR(100),
    founded_year    INT
);

INSERT INTO Studios (name, country, founded_year) VALUES
('Horizon Pictures',    'USA',     1985),
('Sakura Films',        'Japan',   1993),
('Bollywood Gold',      'India',   2001),
('Nordic Noir Studios', 'Sweden',  2010),
('Cairo Creative',      'Egypt',   2005),
('Lagoon Media',        'Brazil',  1999),
('Summit Productions',  'UK',      1978),
('Dragon Gate Studio',  'China',   2008),
('Atlas Entertainment', 'Morocco', 2015),
('Gulf Vision',         'UAE',     2012);

-- 6. CONTENT_ITEMS
CREATE TABLE Content_Items (
    content_id       INT            PRIMARY KEY AUTO_INCREMENT,
    title            VARCHAR(200)   NOT NULL,
    type             VARCHAR(50)    NOT NULL,       -- 'Movie' | 'Series'
    release_year     INT,
    duration_minutes INT,
    language         VARCHAR(50),
    age_rating       VARCHAR(20)
);

INSERT INTO Content_Items (title, type, release_year, duration_minutes, language, age_rating) VALUES
('Galactic Descent',       'Movie',  2023, 148, 'English', 'PG-13'),
('Sakura & Shadows',       'Series', 2022, NULL,'Japanese','TV-14'),
('Mumbai Nights',          'Movie',  2021, 162, 'Hindi',   'U/A'),
('Arctic Code',            'Series', 2023, NULL,'Swedish', 'TV-MA'),
('Desert Storm Chronicles','Series', 2020, NULL,'Arabic',  'TV-14'),
('Carnival of Lies',       'Movie',  2024, 118, 'Portuguese','14+'),
('The Crown Legacy',       'Series', 2019, NULL,'English', 'TV-PG'),
('Dragon Heart Reborn',    'Movie',  2022, 135, 'Mandarin','PG-13'),
('Sahara Rising',          'Series', 2023, NULL,'French',  'TV-14'),
('Dubai Diaries',          'Movie',  2024, 105, 'Arabic',  'G');

-- 7. GENRES
CREATE TABLE Genres (
    genre_id        INT             PRIMARY KEY AUTO_INCREMENT,
    name            VARCHAR(100)    NOT NULL UNIQUE
);

INSERT INTO Genres (name) VALUES
('Action'),
('Drama'),
('Thriller'),
('Romance'),
('Comedy'),
('Sci-Fi'),
('Horror'),
('Documentary'),
('Animation'),
('Crime');

-- 8. CONTENT_GENRES
CREATE TABLE Content_Genres (
    content_id      INT             NOT NULL,
    genre_id        INT             NOT NULL,
    PRIMARY KEY (content_id, genre_id),
    FOREIGN KEY (content_id) REFERENCES Content_Items(content_id),
    FOREIGN KEY (genre_id)   REFERENCES Genres(genre_id)
);

INSERT INTO Content_Genres (content_id, genre_id) VALUES
(1, 1), (1, 6),   -- Galactic Descent: Action, Sci-Fi
(2, 2), (2, 4),   -- Sakura & Shadows: Drama, Romance
(3, 2), (3, 4),   -- Mumbai Nights: Drama, Romance
(4, 3), (4, 6),   -- Arctic Code: Thriller, Sci-Fi
(5, 3), (5, 10),  -- Desert Storm Chronicles: Thriller, Crime
(6, 5), (6, 2),   -- Carnival of Lies: Comedy, Drama
(7, 2), (7, 10),  -- The Crown Legacy: Drama, Crime
(8, 1), (8, 6),   -- Dragon Heart Reborn: Action, Sci-Fi
(9, 8), (9, 2),   -- Sahara Rising: Documentary, Drama
(10, 4),(10, 5);  -- Dubai Diaries: Romance, Comedy

-- 9. CONTENT_STUDIOS  
CREATE TABLE Content_Studios (
    content_id      INT             NOT NULL,
    studio_id       INT             NOT NULL,
    PRIMARY KEY (content_id, studio_id),
    FOREIGN KEY (content_id) REFERENCES Content_Items(content_id),
    FOREIGN KEY (studio_id)  REFERENCES Studios(studio_id)
);

INSERT INTO Content_Studios (content_id, studio_id) VALUES
(1,  1),
(2,  2),
(3,  3),
(4,  4),
(5,  5),
(6,  6),
(7,  7),
(8,  8),
(9,  9),
(10, 10);

-- 10. EPISODES 
CREATE TABLE Episodes (
    episode_id       INT            PRIMARY KEY AUTO_INCREMENT,
    content_id       INT            NOT NULL,
    season_no        INT            NOT NULL,
    episode_no       INT            NOT NULL,
    title            VARCHAR(200),
    duration_minutes INT,
    FOREIGN KEY (content_id) REFERENCES Content_Items(content_id)
);

-- Episodes only for Series (content_id 2,4,5,7,9)
INSERT INTO Episodes (content_id, season_no, episode_no, title, duration_minutes) VALUES
(2, 1, 1, 'First Petal',             42),
(2, 1, 2, 'Beneath the Blossoms',    45),
(4, 1, 1, 'Cold Start',              55),
(4, 1, 2, 'The Algorithm',           52),
(5, 1, 1, 'Sand and Silence',        48),
(5, 1, 2, 'Eye of the Storm',        50),
(7, 1, 1, 'The Coronation',          60),
(7, 1, 2, 'Divided Loyalties',       58),
(9, 1, 1, 'Dunes of Time',           47),
(9, 1, 2, 'Rising Tide',             44);

-- 11. REVIEWS 
CREATE TABLE Reviews (
    review_id       INT             PRIMARY KEY AUTO_INCREMENT,
    user_id         INT             NOT NULL,
    content_id      INT             NOT NULL,
    rating          INT             NOT NULL CHECK (rating BETWEEN 1 AND 10),
    review_text     TEXT,
    posted_at       DATETIME        NOT NULL,
    helpful_votes   INT             NOT NULL DEFAULT 0,
    FOREIGN KEY (user_id)    REFERENCES Users(user_id),
    FOREIGN KEY (content_id) REFERENCES Content_Items(content_id)
);

INSERT INTO Reviews (user_id, content_id, rating, review_text, posted_at, helpful_votes) VALUES
(1, 1, 9, 'Incredible visuals and a gripping storyline!',          '2024-01-15 20:00:00', 42),
(2, 3, 8, 'Very emotional story — reminds me of classic Bollywood.','2024-03-10 18:30:00', 15),
(3, 6, 7, 'Funny but slightly predictable. Still enjoyed it.',      '2023-07-20 14:00:00', 8),
(4, 7, 10,'Absolutely masterful storytelling from start to finish.', '2024-05-11 21:00:00', 87),
(5, 2, 8, 'Beautiful cinematography and great acting.',             '2024-11-14 17:00:00', 23),
(6, 5, 9, 'Gripping political thriller — every episode hooks you.',  '2024-02-03 09:30:00', 34),
(7, 4, 7, 'Strong concept, execution a bit slow mid-season.',       '2024-01-09 22:00:00', 11),
(8, 8, 6, 'Good action but thin on character depth.',               '2020-01-05 16:00:00', 5),
(9, 9, 8, 'Stunning documentary; really eye-opening.',              '2024-02-25 13:00:00', 29),
(10,10, 9,'Loved the local Dubai feel — refreshing and fun!',       '2024-07-16 10:00:00', 18);

-- 12. WATCH_HISTORY  
CREATE TABLE Watch_History (
    history_id      INT             PRIMARY KEY AUTO_INCREMENT,
    user_id         INT             NOT NULL,
    content_id      INT             NOT NULL,
    episode_id      INT,                          -- NULL for movies
    watch_date      DATETIME        NOT NULL,
    progress_pct    INT             NOT NULL DEFAULT 0 CHECK (progress_pct BETWEEN 0 AND 100),
    device_type     VARCHAR(50),
    completed       BOOLEAN         NOT NULL DEFAULT FALSE,
    FOREIGN KEY (user_id)    REFERENCES Users(user_id),
    FOREIGN KEY (content_id) REFERENCES Content_Items(content_id),
    FOREIGN KEY (episode_id) REFERENCES Episodes(episode_id)
);

INSERT INTO Watch_History (user_id, content_id, episode_id, watch_date, progress_pct, device_type, completed) VALUES
(1,  1, NULL, '2024-01-12 21:00:00', 100, 'Smart TV',  TRUE),
(2,  3, NULL, '2024-03-08 19:00:00', 100, 'Mobile',    TRUE),
(3,  6, NULL, '2023-07-19 20:30:00',  60, 'Laptop',    FALSE),
(4,  7,    7, '2024-05-11 20:00:00', 100, 'Smart TV',  TRUE),
(5,  2,    1, '2024-11-13 18:00:00', 100, 'Tablet',    TRUE),
(6,  5,    5, '2024-02-02 22:00:00', 100, 'Smart TV',  TRUE),
(7,  4,    3, '2024-01-08 21:30:00',  75, 'Laptop',    FALSE),
(8,  8, NULL, '2019-12-15 15:00:00', 100, 'Mobile',    TRUE),
(9,  9,    9, '2024-02-22 14:00:00',  90, 'Tablet',    FALSE),
(10,10, NULL, '2024-07-15 11:00:00', 100, 'Smart TV',  TRUE);
