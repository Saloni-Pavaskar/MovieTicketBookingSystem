CREATE DATABASE MovieBookingSystem;
USE MovieBookingSystem;
CREATE TABLE Movies (
    movie_id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(100) NOT NULL,
    genre VARCHAR(50),
    duration INT, -- in minutes
    release_date DATE
);
CREATE TABLE Theaters (
    theater_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    location VARCHAR(100)
);
CREATE TABLE Screens (
    screen_id INT AUTO_INCREMENT PRIMARY KEY,
    theater_id INT,
    screen_number INT,
    capacity INT,
    FOREIGN KEY (theater_id) REFERENCES Theaters(theater_id)
);
CREATE TABLE ShowTimes (
    showtime_id INT AUTO_INCREMENT PRIMARY KEY,
    movie_id INT,
    screen_id INT,
    show_date DATE,
    show_time TIME,
    FOREIGN KEY (movie_id) REFERENCES Movies(movie_id),
    FOREIGN KEY (screen_id) REFERENCES Screens(screen_id)
);
CREATE TABLE Users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100),
    email VARCHAR(100),
    phone VARCHAR(20)
);
CREATE TABLE Bookings (
    booking_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    showtime_id INT,
    tickets_booked INT,
    booking_date DATE,
    FOREIGN KEY (user_id) REFERENCES Users(user_id),
    FOREIGN KEY (showtime_id) REFERENCES ShowTimes(showtime_id)
);
-- Movies
INSERT INTO Movies (title, genre, duration, release_date) VALUES
('Avengers', 'Action', 150, '2025-05-01'),
('Inception', 'Sci-Fi', 148, '2025-06-01'),
('Titanic', 'Romance', 195, '2025-07-01');

-- Theaters
INSERT INTO Theaters (name, location) VALUES
('PVR Cinema', 'Mumbai'),
('INOX', 'Delhi');

-- Screens
INSERT INTO Screens (theater_id, screen_number, capacity) VALUES
(1, 1, 100),
(1, 2, 80),
(2, 1, 120);

-- ShowTimes
INSERT INTO ShowTimes (movie_id, screen_id, show_date, show_time) VALUES
(1, 1, '2025-12-30', '18:00:00'),
(2, 1, '2025-12-30', '21:00:00'),
(3, 2, '2025-12-30', '19:00:00');

-- Users
INSERT INTO Users (name, email, phone) VALUES
('Alice', 'alice@mail.com', '1234567890'),
('Bob', 'bob@mail.com', '9876543210');

-- Bookings
INSERT INTO Bookings (user_id, showtime_id, tickets_booked, booking_date) VALUES
(1, 1, 2, '2025-12-28'),
(2, 2, 3, '2025-12-28'),
(1, 3, 1, '2025-12-28');
SELECT m.title, SUM(b.tickets_booked) AS total_tickets
FROM Bookings b
JOIN ShowTimes s ON b.showtime_id = s.showtime_id
JOIN Movies m ON s.movie_id = m.movie_id
GROUP BY m.title
ORDER BY total_tickets DESC
LIMIT 5;
SELECT name FROM Users
WHERE user_id IN (
    SELECT user_id FROM Bookings
    GROUP BY user_id
    HAVING SUM(tickets_booked) > 2
);
SELECT title FROM Movies
WHERE movie_id NOT IN (
    SELECT s.movie_id
    FROM ShowTimes s
    JOIN Bookings b ON s.showtime_id = b.showtime_id
);
SELECT t.name AS theater, s.screen_number,
       SUM(b.tickets_booked)/s.capacity*100 AS utilization_percentage
FROM Bookings b
JOIN ShowTimes st ON b.showtime_id = st.showtime_id
JOIN Screens s ON st.screen_id = s.screen_id
JOIN Theaters t ON s.theater_id = t.theater_id
GROUP BY t.name, s.screen_number, s.capacity;
SELECT u.name
FROM Users u
WHERE NOT EXISTS (
    SELECT movie_id FROM Movies m
    WHERE m.movie_id NOT IN (
        SELECT s.movie_id
        FROM Bookings b
        JOIN ShowTimes s ON b.showtime_id = s.showtime_id
        WHERE b.user_id = u.user_id
        AND MONTH(s.show_date) = 12
    )
);









