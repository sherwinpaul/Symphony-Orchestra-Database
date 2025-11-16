-- Stockton Symphony Orchestra Database Schema
-- Comprehensive database design for symphony operations

-- =============================================
-- CORE ENTITIES
-- =============================================

-- Venues Table
CREATE TABLE Venues (
    venue_id INT PRIMARY KEY IDENTITY(1,1),
    venue_name VARCHAR(100) NOT NULL,
    address VARCHAR(200),
    city VARCHAR(50),
    state CHAR(2),
    zip_code VARCHAR(10),
    seating_capacity INT,
    orchestra_seats INT,
    balcony_seats INT,
    box_seats INT,
    created_date DATETIME DEFAULT GETDATE()
);

-- Concerts Table
CREATE TABLE Concerts (
    concert_id INT PRIMARY KEY IDENTITY(1,1),
    concert_title VARCHAR(200) NOT NULL,
    concert_date DATETIME NOT NULL,
    venue_id INT FOREIGN KEY REFERENCES Venues(venue_id),
    conductor VARCHAR(100),
    series_type VARCHAR(50), -- Classical, Pops, Family, Special
    duration_minutes INT,
    intermission BIT DEFAULT 1,
    ticket_price_orchestra DECIMAL(10,2),
    ticket_price_balcony DECIMAL(10,2),
    ticket_price_box DECIMAL(10,2),
    status VARCHAR(20) DEFAULT 'Scheduled' -- Scheduled, Completed, Cancelled
);

-- Program Details
CREATE TABLE ProgramWorks (
    program_id INT PRIMARY KEY IDENTITY(1,1),
    concert_id INT FOREIGN KEY REFERENCES Concerts(concert_id),
    composer VARCHAR(100) NOT NULL,
    work_title VARCHAR(200) NOT NULL,
    movement VARCHAR(100),
    duration_minutes INT,
    performance_order INT
);

-- =============================================
-- MUSICIANS & PERSONNEL
-- =============================================

-- Musicians Table
CREATE TABLE Musicians (
    musician_id INT PRIMARY KEY IDENTITY(1,1),
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    instrument VARCHAR(50) NOT NULL,
    section VARCHAR(50), -- Strings, Woodwinds, Brass, Percussion
    chair_position VARCHAR(50), -- Principal, Associate, Section
    hire_date DATE,
    contract_type VARCHAR(20), -- Full-time, Part-time, Per-service
    email VARCHAR(100),
    phone VARCHAR(20),
    active BIT DEFAULT 1
);

-- Concert Performances (Many-to-Many)
CREATE TABLE ConcertPerformances (
    performance_id INT PRIMARY KEY IDENTITY(1,1),
    concert_id INT FOREIGN KEY REFERENCES Concerts(concert_id),
    musician_id INT FOREIGN KEY REFERENCES Musicians(musician_id),
    substitute_for_musician_id INT NULL,
    payment_amount DECIMAL(10,2),
    payment_status VARCHAR(20) DEFAULT 'Pending'
);

-- =============================================
-- TICKETING SYSTEM
-- =============================================

-- Seat Inventory
CREATE TABLE Seats (
    seat_id INT PRIMARY KEY IDENTITY(1,1),
    venue_id INT FOREIGN KEY REFERENCES Venues(venue_id),
    section VARCHAR(20) NOT NULL, -- Orchestra, Balcony, Box
    row_number VARCHAR(5),
    seat_number VARCHAR(5),
    accessibility BIT DEFAULT 0,
    UNIQUE(venue_id, section, row_number, seat_number)
);

-- Ticket Sales
CREATE TABLE Tickets (
    ticket_id INT PRIMARY KEY IDENTITY(1,1),
    concert_id INT FOREIGN KEY REFERENCES Concerts(concert_id),
    seat_id INT FOREIGN KEY REFERENCES Seats(seat_id),
    patron_id INT, -- FK to Patrons table
    purchase_date DATETIME DEFAULT GETDATE(),
    ticket_price DECIMAL(10,2) NOT NULL,
    discount_applied DECIMAL(10,2) DEFAULT 0,
    final_price AS (ticket_price - discount_applied) PERSISTED,
    payment_method VARCHAR(20),
    status VARCHAR(20) DEFAULT 'Sold' -- Sold, Reserved, Cancelled
);

-- Season Subscriptions
CREATE TABLE Subscriptions (
    subscription_id INT PRIMARY KEY IDENTITY(1,1),
    patron_id INT,
    season_year INT NOT NULL,
    subscription_type VARCHAR(50), -- Full Season, Classical Series, Pops Series
    total_concerts INT,
    total_price DECIMAL(10,2),
    purchase_date DATETIME DEFAULT GETDATE(),
    renewal_status VARCHAR(20) DEFAULT 'Active'
);

-- =============================================
-- PATRONS & DONORS
-- =============================================

-- Patrons/Customers
CREATE TABLE Patrons (
    patron_id INT PRIMARY KEY IDENTITY(1,1),
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE,
    phone VARCHAR(20),
    address VARCHAR(200),
    city VARCHAR(50),
    state CHAR(2),
    zip_code VARCHAR(10),
    customer_since DATE DEFAULT GETDATE(),
    email_opt_in BIT DEFAULT 1,
    marketing_opt_in BIT DEFAULT 1
);

-- Donors
CREATE TABLE Donors (
    donor_id INT PRIMARY KEY,
    patron_id INT FOREIGN KEY REFERENCES Patrons(patron_id),
    donor_level VARCHAR(50), -- Friend, Patron, Benefactor, Legacy Circle
    lifetime_giving DECIMAL(12,2) DEFAULT 0,
    first_donation_date DATE,
    last_donation_date DATE,
    anonymous BIT DEFAULT 0,
    recognition_name VARCHAR(100)
);

-- Donations
CREATE TABLE Donations (
    donation_id INT PRIMARY KEY IDENTITY(1,1),
    donor_id INT FOREIGN KEY REFERENCES Donors(donor_id),
    donation_date DATE NOT NULL,
    amount DECIMAL(10,2) NOT NULL,
    donation_type VARCHAR(30), -- Cash, Check, Online, In-kind
    purpose VARCHAR(100), -- General, Endowment, Special Project
    tax_receipt_sent BIT DEFAULT 0,
    thank_you_sent BIT DEFAULT 0,
    pledge_id INT NULL -- For multi-payment pledges
);

-- =============================================
-- FINANCIAL MANAGEMENT
-- =============================================

-- Revenue Tracking
CREATE TABLE Revenue (
    revenue_id INT PRIMARY KEY IDENTITY(1,1),
    concert_id INT NULL FOREIGN KEY REFERENCES Concerts(concert_id),
    revenue_date DATE NOT NULL,
    revenue_category VARCHAR(50), -- Tickets, Donations, Grants, Merchandise
    amount DECIMAL(12,2) NOT NULL,
    notes VARCHAR(500)
);

-- Expenses
CREATE TABLE Expenses (
    expense_id INT PRIMARY KEY IDENTITY(1,1),
    concert_id INT NULL FOREIGN KEY REFERENCES Concerts(concert_id),
    expense_date DATE NOT NULL,
    expense_category VARCHAR(50), -- Musicians, Venue, Marketing, Administrative
    amount DECIMAL(12,2) NOT NULL,
    vendor VARCHAR(100),
    description VARCHAR(500)
);

-- Budget Planning
CREATE TABLE Budget (
    budget_id INT PRIMARY KEY IDENTITY(1,1),
    season_year INT NOT NULL,
    category VARCHAR(50) NOT NULL,
    budgeted_amount DECIMAL(12,2) NOT NULL,
    actual_amount DECIMAL(12,2) DEFAULT 0,
    variance AS (budgeted_amount - actual_amount) PERSISTED
);

-- =============================================
-- INDEXES FOR PERFORMANCE
-- =============================================

CREATE INDEX IX_Concerts_Date ON Concerts(concert_date);
CREATE INDEX IX_Tickets_Concert ON Tickets(concert_id);
CREATE INDEX IX_Tickets_Patron ON Tickets(patron_id);
CREATE INDEX IX_Donations_Donor ON Donations(donor_id);
CREATE INDEX IX_Donations_Date ON Donations(donation_date);
CREATE INDEX IX_Musicians_Instrument ON Musicians(instrument);

-- =============================================
-- VIEWS FOR REPORTING
-- =============================================

-- Available Seats View
GO
CREATE VIEW vw_AvailableSeats AS
SELECT
    c.concert_id,
    c.concert_title,
    c.concert_date,
    v.venue_name,
    s.section,
    s.row_number,
    s.seat_number,
    s.seat_id
FROM Concerts c
JOIN Venues v ON c.venue_id = v.venue_id
CROSS JOIN Seats s
WHERE s.venue_id = v.venue_id
    AND NOT EXISTS (
        SELECT 1 FROM Tickets t
        WHERE t.concert_id = c.concert_id
        AND t.seat_id = s.seat_id
        AND t.status = 'Sold'
    )
    AND c.status = 'Scheduled';
GO

-- Revenue Summary View
CREATE VIEW vw_ConcertRevenue AS
SELECT
    c.concert_id,
    c.concert_title,
    c.concert_date,
    COUNT(t.ticket_id) as tickets_sold,
    SUM(t.final_price) as total_ticket_revenue,
    v.seating_capacity,
    CAST(COUNT(t.ticket_id) AS FLOAT) / v.seating_capacity * 100 as occupancy_rate
FROM Concerts c
JOIN Venues v ON c.venue_id = v.venue_id
LEFT JOIN Tickets t ON c.concert_id = t.concert_id AND t.status = 'Sold'
GROUP BY c.concert_id, c.concert_title, c.concert_date, v.seating_capacity;
GO

-- Donor Contribution Summary
CREATE VIEW vw_DonorSummary AS
SELECT
    p.patron_id,
    p.first_name + ' ' + p.last_name as donor_name,
    d.donor_level,
    COUNT(dn.donation_id) as total_donations,
    SUM(dn.amount) as total_contribution,
    MAX(dn.donation_date) as last_donation_date,
    DATEDIFF(DAY, MAX(dn.donation_date), GETDATE()) as days_since_last_donation
FROM Patrons p
JOIN Donors d ON p.patron_id = d.patron_id
LEFT JOIN Donations dn ON d.donor_id = dn.donor_id
GROUP BY p.patron_id, p.first_name, p.last_name, d.donor_level;
GO
