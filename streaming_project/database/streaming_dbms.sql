CREATE DATABASE IF NOT EXISTS streaming_dbms;
USE streaming_dbms;

-- drop tables if they exist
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

-- Also drop any tables introduced during normalization steps
DROP TABLE IF EXISTS NF1_Streaming_Flat;
DROP TABLE IF EXISTS NF2_User_Subscriptions;
DROP TABLE IF EXISTS NF2_Plan_Details;
DROP TABLE IF EXISTS NF2_Content_Episodes;
DROP TABLE IF EXISTS NF2_Episode_Details;
DROP TABLE IF EXISTS NF2_Watch_Events;
DROP TABLE IF EXISTS NF3_Users;
DROP TABLE IF EXISTS NF3_Countries;
DROP TABLE IF EXISTS NF3_Subscription_Statuses;
DROP TABLE IF EXISTS NF3_Payment_Methods;
DROP TABLE IF EXISTS NF3_Payments;
DROP TABLE IF EXISTS NF3_Subscriptions;
DROP TABLE IF EXISTS NF3_Content_Items;
DROP TABLE IF EXISTS NF3_Languages;
DROP TABLE IF EXISTS NF3_Age_Ratings;
DROP TABLE IF EXISTS NF3_Studios;
DROP TABLE IF EXISTS NF3_Genres;
DROP TABLE IF EXISTS NF3_Content_Genres;
DROP TABLE IF EXISTS NF3_Content_Studios;
DROP TABLE IF EXISTS NF3_Episodes;
DROP TABLE IF EXISTS NF3_Reviews;
DROP TABLE IF EXISTS NF3_Watch_History;
DROP TABLE IF EXISTS NF3_Devices;
DROP TABLE IF EXISTS NF3_Subscription_Plans;

--  STAGE 1 — UNNORMALIZED FORM (UNF)
CREATE TABLE NF1_Streaming_Flat (
    -- Watch event identity
    watch_id            INT,
    watch_date          DATETIME,
    progress_pct        INT,
    device_type         VARCHAR(50),
    completed           BOOLEAN,

    -- User info (repeated for every row the user has)
    user_id             INT,
    user_full_name      VARCHAR(150),
    user_email          VARCHAR(200),
    user_dob            DATE,
    user_country        VARCHAR(100),
    user_join_date      DATE,
    user_is_active      BOOLEAN,

    -- Subscription info 
    subscription_id     INT,
    plan_name           VARCHAR(100),
    plan_monthly_price  DECIMAL(8,2),
    plan_max_streams    INT,
    plan_resolution     VARCHAR(20),
    plan_has_downloads  BOOLEAN,
    sub_start_date      DATE,
    sub_end_date        DATE,
    sub_status          VARCHAR(50),

    -- Content info 
    content_id          INT,
    content_title       VARCHAR(200),
    content_type        VARCHAR(50),
    content_year        INT,
    content_language    VARCHAR(50),
    content_age_rating  VARCHAR(20),
    content_genres      VARCHAR(255),   -- ← VIOLATION: 'Action,Sci-Fi' in one cell
    studio_names        VARCHAR(255),   -- ← VIOLATION: 'Horizon Pictures,Summit' in one cell

    -- Episode info 
    episode_id          INT,
    season_no           INT,
    episode_no          INT,
    episode_title       VARCHAR(200),
    episode_duration    INT
);

INSERT INTO NF1_Streaming_Flat VALUES
(1,'2024-01-12 21:00:00',100,'Smart TV',TRUE,
 1,'Aryan Mehta','aryan.mehta@email.com','1998-03-15','India','2022-01-10',TRUE,
 1,'Premium',14.99,4,'4K',TRUE,'2024-01-01','2025-01-01','active',
 1,'Galactic Descent','Movie',2023,'English','PG-13','Action,Sci-Fi','Horizon Pictures',
 NULL,NULL,NULL,NULL,NULL),

(2,'2024-03-08 19:00:00',100,'Mobile',TRUE,
 2,'Sara Al Mansoori','sara.almansoori@email.com','1995-07-22','UAE','2022-03-05',TRUE,
 2,'Standard',9.99,2,'1080p',FALSE,'2024-03-01','2025-03-01','active',
 3,'Mumbai Nights','Movie',2021,'Hindi','U/A','Drama,Romance','Bollywood Gold',
 NULL,NULL,NULL,NULL,NULL),

(3,'2023-07-19 20:30:00',60,'Laptop',FALSE,
 3,'Lucas Ferreira','lucas.ferreira@email.com','2000-11-30','Brazil','2023-06-18',TRUE,
 3,'Basic',4.99,1,'480p',FALSE,'2023-06-18','2024-06-18','expired',
 6,'Carnival of Lies','Movie',2024,'Portuguese','14+','Comedy,Drama','Lagoon Media',
 NULL,NULL,NULL,NULL,NULL),

(4,'2024-05-11 20:00:00',100,'Smart TV',TRUE,
 4,'Emily Watson','emily.watson@email.com','1993-04-08','USA','2021-09-25',TRUE,
 4,'Ultimate',19.99,4,'8K',TRUE,'2024-05-10','2025-05-10','active',
 7,'The Crown Legacy','Series',2019,'English','TV-PG','Drama,Crime','Summit Productions',
 7,1,1,'The Coronation',60),

(5,'2024-11-13 18:00:00',100,'Tablet',TRUE,
 5,'Yuki Tanaka','yuki.tanaka@email.com','1997-12-01','Japan','2022-11-12',TRUE,
 5,'Premium',14.99,4,'4K',TRUE,'2024-11-12','2025-11-12','active',
 2,'Sakura & Shadows','Series',2022,'Japanese','TV-14','Drama,Romance','Sakura Films',
 1,1,1,'First Petal',42),

(6,'2024-02-02 22:00:00',100,'Smart TV',TRUE,
 6,'Omar Hassan','omar.hassan@email.com','1990-08-17','Egypt','2020-05-30',TRUE,
 6,'Family',18.99,6,'4K',TRUE,'2024-02-01','2025-02-01','active',
 5,'Desert Storm Chronicles','Series',2020,'Arabic','TV-14','Thriller,Crime','Cairo Creative',
 5,1,1,'Sand and Silence',48),

(7,'2024-01-08 21:30:00',75,'Laptop',FALSE,
 7,'Priya Nair','priya.nair@email.com','1999-02-14','India','2023-01-07',TRUE,
 7,'Student',4.49,1,'720p',FALSE,'2024-01-07','2025-01-07','active',
 4,'Arctic Code','Series',2023,'Swedish','TV-MA','Thriller,Sci-Fi','Nordic Noir Studios',
 3,1,1,'Cold Start',55),

(8,'2019-12-15 15:00:00',100,'Mobile',TRUE,
 8,'James Okafor','james.okafor@email.com','1985-06-20','Nigeria','2019-12-01',FALSE,
 8,'Standard',9.99,2,'1080p',FALSE,'2019-12-01','2020-12-01','cancelled',
 8,'Dragon Heart Reborn','Movie',2022,'Mandarin','PG-13','Action,Sci-Fi','Dragon Gate Studio',
 NULL,NULL,NULL,NULL,NULL),

(9,'2024-02-22 14:00:00',90,'Tablet',FALSE,
 9,'Chen Wei','chen.wei@email.com','2001-09-09','China','2024-02-20',TRUE,
 9,'Basic',4.99,1,'480p',FALSE,'2024-02-20','2025-02-20','active',
 9,'Sahara Rising','Series',2023,'French','TV-14','Documentary,Drama','Atlas Entertainment',
 9,1,1,'Dunes of Time',47),

(10,'2024-07-15 11:00:00',100,'Smart TV',TRUE,
 10,'Fatima Zahra','fatima.zahra@email.com','1994-01-25','Morocco','2021-07-14',TRUE,
 10,'Duo',7.99,2,'1080p',FALSE,'2024-07-14','2025-07-14','active',
 10,'Dubai Diaries','Movie',2024,'Arabic','G','Romance,Comedy','Gulf Vision',
 NULL,NULL,NULL,NULL,NULL);

--  STAGE 2 — FIRST NORMAL FORM (1NF)
CREATE TABLE Users (
    user_id         INT             PRIMARY KEY,
    full_name       VARCHAR(150)    NOT NULL,
    email           VARCHAR(200)    NOT NULL UNIQUE,
    date_of_birth   DATE,
    country         VARCHAR(100),
    join_date       DATE            NOT NULL,
    is_active       BOOLEAN         NOT NULL DEFAULT TRUE
);

INSERT INTO Users VALUES
(1, 'Aryan Mehta',       'aryan.mehta@email.com',      '1998-03-15','India',   '2022-01-10',TRUE),
(2, 'Sara Al Mansoori',  'sara.almansoori@email.com',  '1995-07-22','UAE',     '2022-03-05',TRUE),
(3, 'Lucas Ferreira',    'lucas.ferreira@email.com',   '2000-11-30','Brazil',  '2023-06-18',TRUE),
(4, 'Emily Watson',      'emily.watson@email.com',     '1993-04-08','USA',     '2021-09-25',TRUE),
(5, 'Yuki Tanaka',       'yuki.tanaka@email.com',      '1997-12-01','Japan',   '2022-11-12',TRUE),
(6, 'Omar Hassan',       'omar.hassan@email.com',      '1990-08-17','Egypt',   '2020-05-30',TRUE),
(7, 'Priya Nair',        'priya.nair@email.com',       '1999-02-14','India',   '2023-01-07',TRUE),
(8, 'James Okafor',      'james.okafor@email.com',     '1985-06-20','Nigeria', '2019-12-01',FALSE),
(9, 'Chen Wei',          'chen.wei@email.com',         '2001-09-09','China',   '2024-02-20',TRUE),
(10,'Fatima Zahra',      'fatima.zahra@email.com',     '1994-01-25','Morocco', '2021-07-14',TRUE);

-- ── 1NF Table 2: Subscription_Plans ──────────────────────────
-- All columns are atomic single values. PK = plan_id.
CREATE TABLE Subscription_Plans (
    plan_id             INT             PRIMARY KEY,
    plan_name           VARCHAR(100)    NOT NULL,
    monthly_price       DECIMAL(8,2)    NOT NULL,
    max_streams         INT             NOT NULL,
    resolution_limit    VARCHAR(20)     NOT NULL,
    has_downloads       BOOLEAN         NOT NULL DEFAULT FALSE
);

INSERT INTO Subscription_Plans VALUES
(1, 'Basic',      4.99,  1,'480p', FALSE),
(2, 'Standard',   9.99,  2,'1080p',FALSE),
(3, 'Premium',   14.99,  4,'4K',   TRUE),
(4, 'Family',    18.99,  6,'4K',   TRUE),
(5, 'Student',    4.49,  1,'720p', FALSE),
(6, 'Duo',        7.99,  2,'1080p',FALSE),
(7, 'Ultimate',  19.99,  4,'8K',   TRUE),
(8, 'Kids',       3.99,  2,'720p', FALSE),
(9, 'Lite',       2.99,  1,'480p', FALSE),
(10,'Enterprise',49.99, 10,'4K',   TRUE);

-- ── 1NF Table 3: Subscriptions ───────────────────────────────
-- Links users to plans. Each column is atomic. PK = subscription_id.
CREATE TABLE Subscriptions (
    subscription_id INT             PRIMARY KEY,
    user_id         INT             NOT NULL,
    plan_id         INT             NOT NULL,
    start_date      DATE            NOT NULL,
    end_date        DATE,
    auto_renew      BOOLEAN         NOT NULL DEFAULT TRUE,
    status          VARCHAR(50)     NOT NULL,
    FOREIGN KEY (user_id) REFERENCES Users(user_id),
    FOREIGN KEY (plan_id) REFERENCES Subscription_Plans(plan_id)
);

INSERT INTO Subscriptions VALUES
(1, 1,3,'2024-01-01','2025-01-01',TRUE, 'active'),
(2, 2,2,'2024-03-01','2025-03-01',TRUE, 'active'),
(3, 3,1,'2023-06-18','2024-06-18',FALSE,'expired'),
(4, 4,7,'2024-05-10','2025-05-10',TRUE, 'active'),
(5, 5,3,'2024-11-12','2025-11-12',TRUE, 'active'),
(6, 6,4,'2024-02-01','2025-02-01',TRUE, 'active'),
(7, 7,5,'2024-01-07','2025-01-07',FALSE,'active'),
(8, 8,2,'2019-12-01','2020-12-01',FALSE,'cancelled'),
(9, 9,1,'2024-02-20','2025-02-20',TRUE, 'active'),
(10,10,6,'2024-07-14','2025-07-14',TRUE,'active');

-- ── 1NF Table 4: Payments ────────────────────────────────────
-- Every attribute is atomic. PK = payment_id.
CREATE TABLE Payments (
    payment_id      INT             PRIMARY KEY,
    subscription_id INT             NOT NULL,
    amount          DECIMAL(8,2)    NOT NULL,
    currency        VARCHAR(10)     NOT NULL,
    method          VARCHAR(50)     NOT NULL,
    payment_date    DATETIME        NOT NULL,
    status          VARCHAR(50)     NOT NULL,
    FOREIGN KEY (subscription_id) REFERENCES Subscriptions(subscription_id)
);

INSERT INTO Payments VALUES
(1, 1, 14.99,'USD','Credit Card',  '2024-01-01 09:00:00','completed'),
(2, 2,  9.99,'AED','Debit Card',   '2024-03-01 11:30:00','completed'),
(3, 3,  4.99,'BRL','PayPal',       '2023-06-18 14:15:00','completed'),
(4, 4, 19.99,'USD','Credit Card',  '2024-05-10 08:45:00','completed'),
(5, 5, 14.99,'JPY','Credit Card',  '2024-11-12 20:00:00','completed'),
(6, 6, 18.99,'EGP','Bank Transfer','2024-02-01 10:00:00','completed'),
(7, 7,  4.49,'INR','UPI',          '2024-01-07 16:30:00','completed'),
(8, 8,  9.99,'USD','Credit Card',  '2019-12-01 12:00:00','failed'),
(9, 9,  4.99,'CNY','WeChat Pay',   '2024-02-20 18:00:00','completed'),
(10,10, 7.99,'MAD','Debit Card',   '2024-07-14 09:15:00','completed');

-- ── 1NF Table 5: Studios ─────────────────────────────────────
-- All atomic single values. PK = studio_id.
CREATE TABLE Studios (
    studio_id       INT             PRIMARY KEY,
    name            VARCHAR(150)    NOT NULL,
    country         VARCHAR(100),
    founded_year    INT
);

INSERT INTO Studios VALUES
(1, 'Horizon Pictures',    'USA',     1985),
(2, 'Sakura Films',        'Japan',   1993),
(3, 'Bollywood Gold',      'India',   2001),
(4, 'Nordic Noir Studios', 'Sweden',  2010),
(5, 'Cairo Creative',      'Egypt',   2005),
(6, 'Lagoon Media',        'Brazil',  1999),
(7, 'Summit Productions',  'UK',      1978),
(8, 'Dragon Gate Studio',  'China',   2008),
(9, 'Atlas Entertainment', 'Morocco', 2015),
(10,'Gulf Vision',         'UAE',     2012);

-- ── 1NF Table 6: Genres ──────────────────────────────────────
CREATE TABLE Genres (
    genre_id        INT             PRIMARY KEY,
    name            VARCHAR(100)    NOT NULL UNIQUE
);

INSERT INTO Genres VALUES
(1,'Action'),(2,'Drama'),(3,'Thriller'),(4,'Romance'),
(5,'Comedy'),(6,'Sci-Fi'),(7,'Horror'),(8,'Documentary'),
(9,'Animation'),(10,'Crime');

-- ── 1NF Table 7: Content_Items ───────────────────────────────
CREATE TABLE Content_Items (
    content_id          INT             PRIMARY KEY,
    title               VARCHAR(200)    NOT NULL,
    type                VARCHAR(50)     NOT NULL,
    release_year        INT,
    duration_minutes    INT,
    language            VARCHAR(50),
    age_rating          VARCHAR(20)
);

INSERT INTO Content_Items VALUES
(1, 'Galactic Descent',        'Movie',  2023, 148, 'English',    'PG-13'),
(2, 'Sakura & Shadows',        'Series', 2022, NULL,'Japanese',   'TV-14'),
(3, 'Mumbai Nights',           'Movie',  2021, 162, 'Hindi',      'U/A'),
(4, 'Arctic Code',             'Series', 2023, NULL,'Swedish',    'TV-MA'),
(5, 'Desert Storm Chronicles', 'Series', 2020, NULL,'Arabic',     'TV-14'),
(6, 'Carnival of Lies',        'Movie',  2024, 118, 'Portuguese', '14+'),
(7, 'The Crown Legacy',        'Series', 2019, NULL,'English',    'TV-PG'),
(8, 'Dragon Heart Reborn',     'Movie',  2022, 135, 'Mandarin',   'PG-13'),
(9, 'Sahara Rising',           'Series', 2023, NULL,'French',     'TV-14'),
(10,'Dubai Diaries',           'Movie',  2024, 105, 'Arabic',     'G');

-- ── 1NF Table 8: Content_Genres (junction) ───────────────────
CREATE TABLE Content_Genres (
    content_id      INT     NOT NULL,
    genre_id        INT     NOT NULL,
    PRIMARY KEY (content_id, genre_id),
    FOREIGN KEY (content_id) REFERENCES Content_Items(content_id),
    FOREIGN KEY (genre_id)   REFERENCES Genres(genre_id)
);

INSERT INTO Content_Genres VALUES
(1,1),(1,6),   -- Galactic Descent: Action, Sci-Fi
(2,2),(2,4),   -- Sakura & Shadows: Drama, Romance
(3,2),(3,4),   -- Mumbai Nights: Drama, Romance
(4,3),(4,6),   -- Arctic Code: Thriller, Sci-Fi
(5,3),(5,10),  -- Desert Storm Chronicles: Thriller, Crime
(6,5),(6,2),   -- Carnival of Lies: Comedy, Drama
(7,2),(7,10),  -- The Crown Legacy: Drama, Crime
(8,1),(8,6),   -- Dragon Heart Reborn: Action, Sci-Fi
(9,8),(9,2),   -- Sahara Rising: Documentary, Drama
(10,4),(10,5); -- Dubai Diaries: Romance, Comedy

-- ── 1NF Table 9: Content_Studios (junction) ──────────────────
CREATE TABLE Content_Studios (
    content_id      INT     NOT NULL,
    studio_id       INT     NOT NULL,
    PRIMARY KEY (content_id, studio_id),
    FOREIGN KEY (content_id) REFERENCES Content_Items(content_id),
    FOREIGN KEY (studio_id)  REFERENCES Studios(studio_id)
);

INSERT INTO Content_Studios VALUES
(1,1),(2,2),(3,3),(4,4),(5,5),
(6,6),(7,7),(8,8),(9,9),(10,10);

-- ── 1NF Table 10: Episodes ───────────────────────────────────
CREATE TABLE Episodes (
    episode_id          INT             PRIMARY KEY,
    content_id          INT             NOT NULL,
    season_no           INT             NOT NULL,
    episode_no          INT             NOT NULL,
    title               VARCHAR(200),
    duration_minutes    INT,
    FOREIGN KEY (content_id) REFERENCES Content_Items(content_id)
);

INSERT INTO Episodes VALUES
(1, 2,1,1,'First Petal',          42),
(2, 2,1,2,'Beneath the Blossoms', 45),
(3, 4,1,1,'Cold Start',           55),
(4, 4,1,2,'The Algorithm',        52),
(5, 5,1,1,'Sand and Silence',     48),
(6, 5,1,2,'Eye of the Storm',     50),
(7, 7,1,1,'The Coronation',       60),
(8, 7,1,2,'Divided Loyalties',    58),
(9, 9,1,1,'Dunes of Time',        47),
(10,9,1,2,'Rising Tide',          44);

-- ── 1NF Table 11: Reviews ────────────────────────────────────
CREATE TABLE Reviews (
    review_id       INT             PRIMARY KEY,
    user_id         INT             NOT NULL,
    content_id      INT             NOT NULL,
    rating          INT             NOT NULL,
    review_text     TEXT,
    posted_at       DATETIME        NOT NULL,
    helpful_votes   INT             NOT NULL DEFAULT 0,
    FOREIGN KEY (user_id)    REFERENCES Users(user_id),
    FOREIGN KEY (content_id) REFERENCES Content_Items(content_id)
);

INSERT INTO Reviews VALUES
(1,  1, 1, 9, 'Incredible visuals and a gripping storyline!',           '2024-01-15 20:00:00',42),
(2,  2, 3, 8, 'Very emotional story — reminds me of classic Bollywood.', '2024-03-10 18:30:00',15),
(3,  3, 6, 7, 'Funny but slightly predictable. Still enjoyed it.',       '2023-07-20 14:00:00',8),
(4,  4, 7,10, 'Absolutely masterful storytelling from start to finish.', '2024-05-11 21:00:00',87),
(5,  5, 2, 8, 'Beautiful cinematography and great acting.',              '2024-11-14 17:00:00',23),
(6,  6, 5, 9, 'Gripping political thriller — every episode hooks you.',  '2024-02-03 09:30:00',34),
(7,  7, 4, 7, 'Strong concept, execution a bit slow mid-season.',        '2024-01-09 22:00:00',11),
(8,  8, 8, 6, 'Good action but thin on character depth.',                '2020-01-05 16:00:00',5),
(9,  9, 9, 8, 'Stunning documentary; really eye-opening.',               '2024-02-25 13:00:00',29),
(10,10,10, 9, 'Loved the local Dubai feel — refreshing and fun!',        '2024-07-16 10:00:00',18);

-- ── 1NF Table 12: Watch_History ──────────────────────────────
CREATE TABLE Watch_History (
    history_id      INT             PRIMARY KEY,
    user_id         INT             NOT NULL,
    content_id      INT             NOT NULL,
    episode_id      INT,
    watch_date      DATETIME        NOT NULL,
    progress_pct    INT             NOT NULL DEFAULT 0,
    device_type     VARCHAR(50),
    completed       BOOLEAN         NOT NULL DEFAULT FALSE,
    FOREIGN KEY (user_id)    REFERENCES Users(user_id),
    FOREIGN KEY (content_id) REFERENCES Content_Items(content_id),
    FOREIGN KEY (episode_id) REFERENCES Episodes(episode_id)
);

INSERT INTO Watch_History VALUES
(1,  1, 1, NULL,'2024-01-12 21:00:00',100,'Smart TV',TRUE),
(2,  2, 3, NULL,'2024-03-08 19:00:00',100,'Mobile',  TRUE),
(3,  3, 6, NULL,'2023-07-19 20:30:00', 60,'Laptop',  FALSE),
(4,  4, 7,    7,'2024-05-11 20:00:00',100,'Smart TV',TRUE),
(5,  5, 2,    1,'2024-11-13 18:00:00',100,'Tablet',  TRUE),
(6,  6, 5,    5,'2024-02-02 22:00:00',100,'Smart TV',TRUE),
(7,  7, 4,    3,'2024-01-08 21:30:00', 75,'Laptop',  FALSE),
(8,  8, 8, NULL,'2019-12-15 15:00:00',100,'Mobile',  TRUE),
(9,  9, 9,    9,'2024-02-22 14:00:00', 90,'Tablet',  FALSE),
(10,10,10, NULL,'2024-07-15 11:00:00',100,'Smart TV',TRUE);

--  STAGE 3 — SECOND NORMAL FORM (2NF)
CREATE TABLE NF2_Watch_Events (
    -- Composite PK — plan_name partially depends on user_id only
    user_id             INT,
    content_id          INT,
    watch_date          DATETIME,
    progress_pct        INT,
    device_type         VARCHAR(50),
    completed           BOOLEAN,
    plan_name           VARCHAR(100),   -- ← depends only on user_id  ✗
    plan_monthly_price  DECIMAL(8,2),   -- ← depends only on user_id  ✗
    PRIMARY KEY (user_id, content_id)
);

DROP TABLE IF EXISTS NF2_Watch_Events;

--  STAGE 4 — THIRD NORMAL FORM (3NF)
CREATE TABLE NF3_Countries (
    country_id      INT             PRIMARY KEY AUTO_INCREMENT,
    country_name    VARCHAR(100)    NOT NULL UNIQUE,
    continent       VARCHAR(50)     NOT NULL,
    currency_code   VARCHAR(10)     NOT NULL
);

INSERT INTO NF3_Countries (country_name, continent, currency_code) VALUES
('India',    'Asia',          'INR'),
('UAE',      'Asia',          'AED'),
('Brazil',   'South America', 'BRL'),
('USA',      'North America', 'USD'),
('Japan',    'Asia',          'JPY'),
('Egypt',    'Africa',        'EGP'),
('Nigeria',  'Africa',        'NGN'),
('China',    'Asia',          'CNY'),
('Morocco',  'Africa',        'MAD'),
('UK',       'Europe',        'GBP'),
('Sweden',   'Europe',        'SEK');

-- ── 3NF Lookup Table 2: Resolution_Tiers ─────────────────────
CREATE TABLE NF3_Resolution_Tiers (
    tier_id             INT             PRIMARY KEY AUTO_INCREMENT,
    resolution_label    VARCHAR(20)     NOT NULL UNIQUE,
    max_bitrate_mbps    DECIMAL(5,1)    NOT NULL,
    supports_hdr        BOOLEAN         NOT NULL DEFAULT FALSE
);

INSERT INTO NF3_Resolution_Tiers (resolution_label, max_bitrate_mbps, supports_hdr) VALUES
('480p',   3.0,  FALSE),
('720p',   5.0,  FALSE),
('1080p',  8.0,  FALSE),
('4K',    25.0,  TRUE),
('8K',    80.0,  TRUE);

-- ── 3NF Lookup Table 3: Subscription_Statuses ────────────────
CREATE TABLE NF3_Subscription_Statuses (
    status_id           INT             PRIMARY KEY AUTO_INCREMENT,
    status_name         VARCHAR(50)     NOT NULL UNIQUE,
    is_billable         BOOLEAN         NOT NULL,
    status_description  VARCHAR(200)
);

INSERT INTO NF3_Subscription_Statuses (status_name, is_billable, status_description) VALUES
('active',    TRUE,  'Subscription is currently active and billing runs'),
('expired',   FALSE, 'Subscription period ended without renewal'),
('cancelled', FALSE, 'Subscription was manually cancelled by the user'),
('paused',    FALSE, 'Billing paused at user request');

-- ── 3NF Lookup Table 4: Payment_Methods ──────────────────────
CREATE TABLE NF3_Payment_Methods (
    method_id           INT             PRIMARY KEY AUTO_INCREMENT,
    method_name         VARCHAR(50)     NOT NULL UNIQUE,
    method_category     VARCHAR(50)     NOT NULL,
    processing_fee_pct  DECIMAL(4,2)    NOT NULL DEFAULT 0.00
);

INSERT INTO NF3_Payment_Methods (method_name, method_category, processing_fee_pct) VALUES
('Credit Card',   'Card',           1.50),
('Debit Card',    'Card',           0.80),
('PayPal',        'Digital Wallet', 2.00),
('Bank Transfer', 'Bank',           0.30),
('UPI',           'Digital Wallet', 0.00),
('WeChat Pay',    'Digital Wallet', 1.20);

-- ── 3NF Lookup Table 5: Languages ────────────────────────────
CREATE TABLE NF3_Languages (
    language_id     INT             PRIMARY KEY AUTO_INCREMENT,
    language_name   VARCHAR(50)     NOT NULL UNIQUE,
    language_code   CHAR(5)         NOT NULL,
    script          VARCHAR(50)
);

INSERT INTO NF3_Languages (language_name, language_code, script) VALUES
('English',    'en',    'Latin'),
('Japanese',   'ja',    'Japanese'),
('Hindi',      'hi',    'Devanagari'),
('Swedish',    'sv',    'Latin'),
('Arabic',     'ar',    'Arabic'),
('Portuguese', 'pt',    'Latin'),
('Mandarin',   'zh',    'Chinese'),
('French',     'fr',    'Latin');

-- ── 3NF Lookup Table 6: Age_Ratings ──────────────────────────
CREATE TABLE NF3_Age_Ratings (
    rating_id       INT             PRIMARY KEY AUTO_INCREMENT,
    rating_code     VARCHAR(20)     NOT NULL UNIQUE,
    min_age_years   INT             NOT NULL,
    description     VARCHAR(100)
);

INSERT INTO NF3_Age_Ratings (rating_code, min_age_years, description) VALUES
('G',      0,  'General audiences'),
('U/A',    7,  'Parental guidance suggested (India)'),
('PG-13', 13,  'Parents strongly cautioned'),
('14+',   14,  'Suitable for 14 and above'),
('TV-PG',  7,  'Parental guidance suggested (TV)'),
('TV-14', 14,  'Parents strongly cautioned (TV)'),
('TV-MA', 17,  'Mature audiences only');

-- ── 3NF Lookup Table 7: Devices ──────────────────────────────
CREATE TABLE NF3_Devices (
    device_id       INT             PRIMARY KEY AUTO_INCREMENT,
    device_type     VARCHAR(50)     NOT NULL UNIQUE,
    device_category VARCHAR(50)     NOT NULL,
    supports_4k     BOOLEAN         NOT NULL DEFAULT FALSE
);

INSERT INTO NF3_Devices (device_type, device_category, supports_4k) VALUES
('Smart TV', 'Television', TRUE),
('Mobile',   'Handheld',   FALSE),
('Laptop',   'Computer',   FALSE),
('Tablet',   'Handheld',   FALSE),
('Desktop',  'Computer',   TRUE);

-- ── 3NF Table: Users ─────────────────────────────────────────
CREATE TABLE NF3_Users (
    user_id         INT             PRIMARY KEY AUTO_INCREMENT,
    full_name       VARCHAR(150)    NOT NULL,
    email           VARCHAR(200)    NOT NULL UNIQUE,
    date_of_birth   DATE,
    country_id      INT,                -- FK replaces country string
    join_date       DATE            NOT NULL,
    is_active       BOOLEAN         NOT NULL DEFAULT TRUE,
    FOREIGN KEY (country_id) REFERENCES NF3_Countries(country_id)
);

INSERT INTO NF3_Users (full_name, email, date_of_birth, country_id, join_date, is_active) VALUES
('Aryan Mehta',      'aryan.mehta@email.com',      '1998-03-15', 1, '2022-01-10', TRUE),
('Sara Al Mansoori', 'sara.almansoori@email.com',  '1995-07-22', 2, '2022-03-05', TRUE),
('Lucas Ferreira',   'lucas.ferreira@email.com',   '2000-11-30', 3, '2023-06-18', TRUE),
('Emily Watson',     'emily.watson@email.com',     '1993-04-08', 4, '2021-09-25', TRUE),
('Yuki Tanaka',      'yuki.tanaka@email.com',      '1997-12-01', 5, '2022-11-12', TRUE),
('Omar Hassan',      'omar.hassan@email.com',      '1990-08-17', 6, '2020-05-30', TRUE),
('Priya Nair',       'priya.nair@email.com',       '1999-02-14', 1, '2023-01-07', TRUE),
('James Okafor',     'james.okafor@email.com',     '1985-06-20', 7, '2019-12-01', FALSE),
('Chen Wei',         'chen.wei@email.com',         '2001-09-09', 8, '2024-02-20', TRUE),
('Fatima Zahra',     'fatima.zahra@email.com',     '1994-01-25', 9, '2021-07-14', TRUE);

-- ── 3NF Table: Subscription_Plans ────────────────────────────
CREATE TABLE NF3_Subscription_Plans (
    plan_id             INT             PRIMARY KEY AUTO_INCREMENT,
    plan_name           VARCHAR(100)    NOT NULL UNIQUE,
    monthly_price       DECIMAL(8,2)    NOT NULL,
    max_streams         INT             NOT NULL,
    resolution_tier_id  INT             NOT NULL,   -- FK replaces string
    has_downloads       BOOLEAN         NOT NULL DEFAULT FALSE,
    FOREIGN KEY (resolution_tier_id) REFERENCES NF3_Resolution_Tiers(tier_id)
);

-- tier_id mapping: 1=480p, 2=720p, 3=1080p, 4=4K, 5=8K
INSERT INTO NF3_Subscription_Plans (plan_name, monthly_price, max_streams, resolution_tier_id, has_downloads) VALUES
('Basic',       4.99,  1, 1, FALSE),
('Standard',    9.99,  2, 3, FALSE),
('Premium',    14.99,  4, 4, TRUE),
('Family',     18.99,  6, 4, TRUE),
('Student',     4.49,  1, 2, FALSE),
('Duo',         7.99,  2, 3, FALSE),
('Ultimate',   19.99,  4, 5, TRUE),
('Kids',        3.99,  2, 2, FALSE),
('Lite',        2.99,  1, 1, FALSE),
('Enterprise', 49.99, 10, 4, TRUE);

-- ── 3NF Table: Subscriptions ─────────────────────────────────
CREATE TABLE NF3_Subscriptions (
    subscription_id INT             PRIMARY KEY AUTO_INCREMENT,
    user_id         INT             NOT NULL,
    plan_id         INT             NOT NULL,
    start_date      DATE            NOT NULL,
    end_date        DATE,
    auto_renew      BOOLEAN         NOT NULL DEFAULT TRUE,
    status_id       INT             NOT NULL,       -- FK replaces string
    FOREIGN KEY (user_id)    REFERENCES NF3_Users(user_id),
    FOREIGN KEY (plan_id)    REFERENCES NF3_Subscription_Plans(plan_id),
    FOREIGN KEY (status_id)  REFERENCES NF3_Subscription_Statuses(status_id)
);

-- status_id: 1=active, 2=expired, 3=cancelled, 4=paused
INSERT INTO NF3_Subscriptions (user_id, plan_id, start_date, end_date, auto_renew, status_id) VALUES
(1,  3,'2024-01-01','2025-01-01',TRUE, 1),
(2,  2,'2024-03-01','2025-03-01',TRUE, 1),
(3,  1,'2023-06-18','2024-06-18',FALSE,2),
(4,  7,'2024-05-10','2025-05-10',TRUE, 1),
(5,  3,'2024-11-12','2025-11-12',TRUE, 1),
(6,  4,'2024-02-01','2025-02-01',TRUE, 1),
(7,  5,'2024-01-07','2025-01-07',FALSE,1),
(8,  2,'2019-12-01','2020-12-01',FALSE,3),
(9,  1,'2024-02-20','2025-02-20',TRUE, 1),
(10, 6,'2024-07-14','2025-07-14',TRUE, 1);

-- ── 3NF Table: Payments ───────────────────────────────────────
CREATE TABLE NF3_Payments (
    payment_id      INT             PRIMARY KEY AUTO_INCREMENT,
    subscription_id INT             NOT NULL,
    amount          DECIMAL(8,2)    NOT NULL,
    currency        VARCHAR(10)     NOT NULL,
    method_id       INT             NOT NULL,       -- FK replaces string
    payment_date    DATETIME        NOT NULL,
    status          VARCHAR(50)     NOT NULL,
    FOREIGN KEY (subscription_id) REFERENCES NF3_Subscriptions(subscription_id),
    FOREIGN KEY (method_id)       REFERENCES NF3_Payment_Methods(method_id)
);

-- method_id: 1=Credit Card, 2=Debit Card, 3=PayPal, 4=Bank Transfer, 5=UPI, 6=WeChat Pay
INSERT INTO NF3_Payments (subscription_id, amount, currency, method_id, payment_date, status) VALUES
(1, 14.99,'USD',1,'2024-01-01 09:00:00','completed'),
(2,  9.99,'AED',2,'2024-03-01 11:30:00','completed'),
(3,  4.99,'BRL',3,'2023-06-18 14:15:00','completed'),
(4, 19.99,'USD',1,'2024-05-10 08:45:00','completed'),
(5, 14.99,'JPY',1,'2024-11-12 20:00:00','completed'),
(6, 18.99,'EGP',4,'2024-02-01 10:00:00','completed'),
(7,  4.49,'INR',5,'2024-01-07 16:30:00','completed'),
(8,  9.99,'USD',1,'2019-12-01 12:00:00','failed'),
(9,  4.99,'CNY',6,'2024-02-20 18:00:00','completed'),
(10, 7.99,'MAD',2,'2024-07-14 09:15:00','completed');

-- ── 3NF Table: Studios ───────────────────────────────────────
CREATE TABLE NF3_Studios (
    studio_id       INT             PRIMARY KEY AUTO_INCREMENT,
    name            VARCHAR(150)    NOT NULL,
    country_id      INT,                    -- FK replaces string
    founded_year    INT,
    FOREIGN KEY (country_id) REFERENCES NF3_Countries(country_id)
);

INSERT INTO NF3_Studios (name, country_id, founded_year) VALUES
('Horizon Pictures',    4,  1985),
('Sakura Films',        5,  1993),
('Bollywood Gold',      1,  2001),
('Nordic Noir Studios', 11, 2010),
('Cairo Creative',      6,  2005),
('Lagoon Media',        3,  1999),
('Summit Productions',  10, 1978),
('Dragon Gate Studio',  8,  2008),
('Atlas Entertainment', 9,  2015),
('Gulf Vision',         2,  2012);

-- ── 3NF Table: Content_Items ─────────────────────────────────
CREATE TABLE NF3_Content_Items (
    content_id          INT             PRIMARY KEY AUTO_INCREMENT,
    title               VARCHAR(200)    NOT NULL,
    type                VARCHAR(50)     NOT NULL,
    release_year        INT,
    duration_minutes    INT,
    language_id         INT,            -- FK replaces string
    rating_id           INT,            -- FK replaces string
    FOREIGN KEY (language_id) REFERENCES NF3_Languages(language_id),
    FOREIGN KEY (rating_id)   REFERENCES NF3_Age_Ratings(rating_id)
);

INSERT INTO NF3_Content_Items (title, type, release_year, duration_minutes, language_id, rating_id) VALUES
('Galactic Descent',        'Movie',  2023, 148, 1, 3),
('Sakura & Shadows',        'Series', 2022, NULL,2, 6),
('Mumbai Nights',           'Movie',  2021, 162, 3, 2),
('Arctic Code',             'Series', 2023, NULL,4, 7),
('Desert Storm Chronicles', 'Series', 2020, NULL,5, 6),
('Carnival of Lies',        'Movie',  2024, 118, 6, 4),
('The Crown Legacy',        'Series', 2019, NULL,1, 5),
('Dragon Heart Reborn',     'Movie',  2022, 135, 7, 3),
('Sahara Rising',           'Series', 2023, NULL,8, 6),
('Dubai Diaries',           'Movie',  2024, 105, 5, 1);

-- ── 3NF Table: Genres (unchanged — already in 3NF) ────────────
CREATE TABLE NF3_Genres (
    genre_id    INT             PRIMARY KEY AUTO_INCREMENT,
    name        VARCHAR(100)    NOT NULL UNIQUE
);
INSERT INTO NF3_Genres (name) VALUES
('Action'),('Drama'),('Thriller'),('Romance'),('Comedy'),
('Sci-Fi'),('Horror'),('Documentary'),('Animation'),('Crime');

-- ── 3NF Table: Content_Genres (unchanged — already in 3NF) ───
CREATE TABLE NF3_Content_Genres (
    content_id  INT NOT NULL,
    genre_id    INT NOT NULL,
    PRIMARY KEY (content_id, genre_id),
    FOREIGN KEY (content_id) REFERENCES NF3_Content_Items(content_id),
    FOREIGN KEY (genre_id)   REFERENCES NF3_Genres(genre_id)
);
INSERT INTO NF3_Content_Genres VALUES
(1,1),(1,6),(2,2),(2,4),(3,2),(3,4),(4,3),(4,6),(5,3),(5,10),
(6,5),(6,2),(7,2),(7,10),(8,1),(8,6),(9,8),(9,2),(10,4),(10,5);

-- ── 3NF Table: Content_Studios (unchanged — already in 3NF) ──
CREATE TABLE NF3_Content_Studios (
    content_id  INT NOT NULL,
    studio_id   INT NOT NULL,
    PRIMARY KEY (content_id, studio_id),
    FOREIGN KEY (content_id) REFERENCES NF3_Content_Items(content_id),
    FOREIGN KEY (studio_id)  REFERENCES NF3_Studios(studio_id)
);
INSERT INTO NF3_Content_Studios VALUES
(1,1),(2,2),(3,3),(4,4),(5,5),(6,6),(7,7),(8,8),(9,9),(10,10);

-- ── 3NF Table: Episodes (unchanged — already in 3NF) ─────────
CREATE TABLE NF3_Episodes (
    episode_id          INT             PRIMARY KEY AUTO_INCREMENT,
    content_id          INT             NOT NULL,
    season_no           INT             NOT NULL,
    episode_no          INT             NOT NULL,
    title               VARCHAR(200),
    duration_minutes    INT,
    FOREIGN KEY (content_id) REFERENCES NF3_Content_Items(content_id)
);
INSERT INTO NF3_Episodes (content_id, season_no, episode_no, title, duration_minutes) VALUES
(2,1,1,'First Petal',42),        (2,1,2,'Beneath the Blossoms',45),
(4,1,1,'Cold Start',55),         (4,1,2,'The Algorithm',52),
(5,1,1,'Sand and Silence',48),   (5,1,2,'Eye of the Storm',50),
(7,1,1,'The Coronation',60),     (7,1,2,'Divided Loyalties',58),
(9,1,1,'Dunes of Time',47),      (9,1,2,'Rising Tide',44);

-- ── 3NF Table: Reviews (unchanged — already in 3NF) ──────────
CREATE TABLE NF3_Reviews (
    review_id       INT             PRIMARY KEY AUTO_INCREMENT,
    user_id         INT             NOT NULL,
    content_id      INT             NOT NULL,
    rating          INT             NOT NULL,
    review_text     TEXT,
    posted_at       DATETIME        NOT NULL,
    helpful_votes   INT             NOT NULL DEFAULT 0,
    FOREIGN KEY (user_id)    REFERENCES NF3_Users(user_id),
    FOREIGN KEY (content_id) REFERENCES NF3_Content_Items(content_id)
);
INSERT INTO NF3_Reviews (user_id, content_id, rating, review_text, posted_at, helpful_votes) VALUES
(1, 1, 9,'Incredible visuals and a gripping storyline!',          '2024-01-15 20:00:00',42),
(2, 3, 8,'Very emotional story — reminds me of classic Bollywood.','2024-03-10 18:30:00',15),
(3, 6, 7,'Funny but slightly predictable. Still enjoyed it.',      '2023-07-20 14:00:00',8),
(4, 7,10,'Absolutely masterful storytelling from start to finish.','2024-05-11 21:00:00',87),
(5, 2, 8,'Beautiful cinematography and great acting.',             '2024-11-14 17:00:00',23),
(6, 5, 9,'Gripping political thriller — every episode hooks you.', '2024-02-03 09:30:00',34),
(7, 4, 7,'Strong concept, execution a bit slow mid-season.',       '2024-01-09 22:00:00',11),
(8, 8, 6,'Good action but thin on character depth.',               '2020-01-05 16:00:00',5),
(9, 9, 8,'Stunning documentary; really eye-opening.',              '2024-02-25 13:00:00',29),
(10,10, 9,'Loved the local Dubai feel — refreshing and fun!',      '2024-07-16 10:00:00',18);

-- ── 3NF Table: Watch_History ─────────────────────────────────
CREATE TABLE NF3_Watch_History (
    history_id      INT             PRIMARY KEY AUTO_INCREMENT,
    user_id         INT             NOT NULL,
    content_id      INT             NOT NULL,
    episode_id      INT,
    watch_date      DATETIME        NOT NULL,
    progress_pct    INT             NOT NULL DEFAULT 0,
    device_id       INT,                    -- FK replaces string
    completed       BOOLEAN         NOT NULL DEFAULT FALSE,
    FOREIGN KEY (user_id)    REFERENCES NF3_Users(user_id),
    FOREIGN KEY (content_id) REFERENCES NF3_Content_Items(content_id),
    FOREIGN KEY (episode_id) REFERENCES NF3_Episodes(episode_id),
    FOREIGN KEY (device_id)  REFERENCES NF3_Devices(device_id)
);

-- device_id: 1=Smart TV, 2=Mobile, 3=Laptop, 4=Tablet, 5=Desktop
INSERT INTO NF3_Watch_History (user_id, content_id, episode_id, watch_date, progress_pct, device_id, completed) VALUES
(1,  1, NULL,'2024-01-12 21:00:00',100,1,TRUE),
(2,  3, NULL,'2024-03-08 19:00:00',100,2,TRUE),
(3,  6, NULL,'2023-07-19 20:30:00', 60,3,FALSE),
(4,  7,    7,'2024-05-11 20:00:00',100,1,TRUE),
(5,  2,    1,'2024-11-13 18:00:00',100,4,TRUE),
(6,  5,    5,'2024-02-02 22:00:00',100,1,TRUE),
(7,  4,    3,'2024-01-08 21:30:00', 75,3,FALSE),
(8,  8, NULL,'2019-12-15 15:00:00',100,2,TRUE),
(9,  9,    9,'2024-02-22 14:00:00', 90,4,FALSE),
(10,10, NULL,'2024-07-15 11:00:00',100,1,TRUE);
