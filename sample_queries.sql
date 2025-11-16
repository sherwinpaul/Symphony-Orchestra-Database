-- Sample Queries for Stockton Symphony Database
-- Common operational and analytical queries

-- =============================================
-- BOX OFFICE QUERIES
-- =============================================

-- 1. Find available seats for a specific concert
SELECT
    section,
    row_number,
    seat_number,
    CASE
        WHEN section = 'Orchestra' THEN c.ticket_price_orchestra
        WHEN section = 'Balcony' THEN c.ticket_price_balcony
        WHEN section = 'Box' THEN c.ticket_price_box
    END as price
FROM vw_AvailableSeats vas
JOIN Concerts c ON vas.concert_id = c.concert_id
WHERE c.concert_id = 1
ORDER BY section, row_number, seat_number;

-- 2. Ticket sales summary for upcoming concerts
SELECT
    concert_title,
    concert_date,
    tickets_sold,
    total_ticket_revenue,
    occupancy_rate,
    seating_capacity - tickets_sold as seats_remaining
FROM vw_ConcertRevenue
WHERE concert_date >= GETDATE()
ORDER BY concert_date;

-- 3. Process a ticket purchase
BEGIN TRANSACTION;

INSERT INTO Tickets (concert_id, seat_id, patron_id, ticket_price, payment_method)
VALUES (1, 50, 100, 65.00, 'Credit Card');

-- Update patron's last purchase date
UPDATE Patrons
SET last_name = last_name  -- Trigger update timestamp
WHERE patron_id = 100;

COMMIT TRANSACTION;

-- =============================================
-- DEVELOPMENT (FUNDRAISING) QUERIES
-- =============================================

-- 4. Top 20 donors by lifetime giving
SELECT TOP 20
    donor_name,
    donor_level,
    total_contribution,
    total_donations,
    last_donation_date
FROM vw_DonorSummary
ORDER BY total_contribution DESC;

-- 5. Donors who haven't given in over 365 days (lapsed donors)
SELECT
    donor_name,
    donor_level,
    total_contribution,
    last_donation_date,
    days_since_last_donation
FROM vw_DonorSummary
WHERE days_since_last_donation > 365
ORDER BY total_contribution DESC;

-- 6. Annual giving summary by donor level
SELECT
    d.donor_level,
    COUNT(DISTINCT d.donor_id) as donor_count,
    SUM(dn.amount) as total_raised,
    AVG(dn.amount) as avg_donation
FROM Donors d
JOIN Donations dn ON d.donor_id = dn.donor_id
WHERE YEAR(dn.donation_date) = YEAR(GETDATE())
GROUP BY d.donor_level
ORDER BY total_raised DESC;

-- 7. Generate tax receipts for current year
SELECT
    p.patron_id,
    p.first_name + ' ' + p.last_name as donor_name,
    p.address,
    p.city,
    p.state,
    p.zip_code,
    SUM(dn.amount) as total_deductible_donations,
    YEAR(GETDATE()) as tax_year
FROM Patrons p
JOIN Donors d ON p.patron_id = d.patron_id
JOIN Donations dn ON d.donor_id = dn.donor_id
WHERE YEAR(dn.donation_date) = YEAR(GETDATE())
    AND dn.donation_type != 'In-kind'  -- In-kind not always deductible
GROUP BY p.patron_id, p.first_name, p.last_name, p.address, p.city, p.state, p.zip_code
HAVING SUM(dn.amount) > 0;

-- =============================================
-- ARTISTIC PLANNING QUERIES
-- =============================================

-- 8. Concert schedule for the season
SELECT
    concert_date,
    concert_title,
    conductor,
    series_type,
    venue_name,
    status
FROM Concerts c
JOIN Venues v ON c.venue_id = v.venue_id
WHERE YEAR(concert_date) = 2025
ORDER BY concert_date;

-- 9. Program works by composer
SELECT
    pw.composer,
    COUNT(DISTINCT pw.concert_id) as concerts_performed,
    STRING_AGG(pw.work_title, ', ') as works_performed
FROM ProgramWorks pw
GROUP BY pw.composer
ORDER BY concerts_performed DESC;

-- 10. Musician roster by section
SELECT
    section,
    chair_position,
    first_name + ' ' + last_name as musician_name,
    instrument,
    contract_type
FROM Musicians
WHERE active = 1
ORDER BY
    CASE section
        WHEN 'Strings' THEN 1
        WHEN 'Woodwinds' THEN 2
        WHEN 'Brass' THEN 3
        WHEN 'Percussion' THEN 4
        ELSE 5
    END,
    chair_position,
    instrument;

-- =============================================
-- FINANCIAL QUERIES
-- =============================================

-- 11. Revenue vs Expenses by concert
SELECT
    c.concert_title,
    c.concert_date,
    COALESCE(SUM(r.amount), 0) as total_revenue,
    COALESCE(SUM(e.amount), 0) as total_expenses,
    COALESCE(SUM(r.amount), 0) - COALESCE(SUM(e.amount), 0) as net_income
FROM Concerts c
LEFT JOIN Revenue r ON c.concert_id = r.concert_id
LEFT JOIN Expenses e ON c.concert_id = e.concert_id
GROUP BY c.concert_id, c.concert_title, c.concert_date
ORDER BY c.concert_date DESC;

-- 12. Budget vs Actual for current season
SELECT
    category,
    budgeted_amount,
    actual_amount,
    variance,
    CAST(actual_amount AS FLOAT) / NULLIF(budgeted_amount, 0) * 100 as percent_of_budget
FROM Budget
WHERE season_year = YEAR(GETDATE())
ORDER BY ABS(variance) DESC;

-- 13. Monthly revenue breakdown
SELECT
    YEAR(revenue_date) as year,
    MONTH(revenue_date) as month,
    revenue_category,
    SUM(amount) as total_revenue
FROM Revenue
GROUP BY YEAR(revenue_date), MONTH(revenue_date), revenue_category
ORDER BY year DESC, month DESC, revenue_category;

-- =============================================
-- MARKETING & ANALYTICS QUERIES
-- =============================================

-- 14. Subscription renewal rate
SELECT
    season_year,
    COUNT(*) as total_subscribers,
    SUM(CASE WHEN renewal_status = 'Renewed' THEN 1 ELSE 0 END) as renewed,
    CAST(SUM(CASE WHEN renewal_status = 'Renewed' THEN 1 ELSE 0 END) AS FLOAT) / COUNT(*) * 100 as renewal_rate
FROM Subscriptions
GROUP BY season_year
ORDER BY season_year DESC;

-- 15. Most popular concert series
SELECT
    series_type,
    COUNT(*) as concerts_held,
    AVG(occupancy_rate) as avg_occupancy,
    SUM(total_ticket_revenue) as total_revenue
FROM vw_ConcertRevenue cr
JOIN Concerts c ON cr.concert_id = c.concert_id
GROUP BY series_type
ORDER BY total_revenue DESC;

-- 16. Patron purchase frequency
SELECT
    p.patron_id,
    p.first_name + ' ' + p.last_name as patron_name,
    COUNT(t.ticket_id) as tickets_purchased,
    MIN(t.purchase_date) as first_purchase,
    MAX(t.purchase_date) as last_purchase,
    SUM(t.final_price) as total_spent
FROM Patrons p
JOIN Tickets t ON p.patron_id = t.patron_id
WHERE t.status = 'Sold'
GROUP BY p.patron_id, p.first_name, p.last_name
HAVING COUNT(t.ticket_id) > 5
ORDER BY total_spent DESC;

-- =============================================
-- OPERATIONAL QUERIES
-- =============================================

-- 17. Musician payment summary by concert
SELECT
    c.concert_title,
    c.concert_date,
    COUNT(cp.performance_id) as musicians_hired,
    SUM(cp.payment_amount) as total_musician_cost,
    AVG(cp.payment_amount) as avg_musician_payment
FROM Concerts c
LEFT JOIN ConcertPerformances cp ON c.concert_id = cp.concert_id
GROUP BY c.concert_id, c.concert_title, c.concert_date
ORDER BY c.concert_date;

-- 18. Outstanding payments to musicians
SELECT
    m.first_name + ' ' + m.last_name as musician_name,
    c.concert_title,
    c.concert_date,
    cp.payment_amount,
    cp.payment_status
FROM ConcertPerformances cp
JOIN Musicians m ON cp.musician_id = m.musician_id
JOIN Concerts c ON cp.concert_id = c.concert_id
WHERE cp.payment_status != 'Paid'
ORDER BY c.concert_date;

-- 19. Email marketing list (opted-in patrons)
SELECT
    email,
    first_name,
    last_name,
    city,
    state
FROM Patrons
WHERE email_opt_in = 1
    AND email IS NOT NULL
ORDER BY last_name, first_name;
