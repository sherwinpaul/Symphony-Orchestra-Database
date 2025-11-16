# Technical Documentation - Symphony Database

## Database Architecture

### Technology Stack
- **RDBMS**: Microsoft SQL Server / PostgreSQL
- **Normalization**: Third Normal Form (3NF)
- **Indexing Strategy**: Optimized for OLTP operations
- **Backup Schedule**: Daily full, hourly incremental

## Schema Design Principles

### Referential Integrity
All foreign key relationships enforced with CASCADE options:
- ON DELETE RESTRICT for critical data
- ON UPDATE CASCADE for propagating changes

### Data Types
- **IDs**: INT IDENTITY for auto-incrementing primary keys
- **Money**: DECIMAL(10,2) for currency values
- **Dates**: DATE for date-only, DATETIME for timestamps
- **Text**: VARCHAR with appropriate lengths

### Performance Optimization

#### Indexes
```sql
-- Covering indexes for common queries
CREATE INDEX IX_Tickets_Concert_Patron ON Tickets(concert_id, patron_id) INCLUDE (final_price);
CREATE INDEX IX_Donations_Date_Amount ON Donations(donation_date) INCLUDE (amount, donor_id);
```

#### Computed Columns
- `final_price` in Tickets table (persisted)
- `variance` in Budget table (persisted)

#### Views
Pre-computed views for reporting:
- `vw_AvailableSeats` - Real-time seat availability
- `vw_ConcertRevenue` - Revenue analytics
- `vw_DonorSummary` - Donor metrics

## Security

### Role-Based Access Control (RBAC)

```sql
-- Database roles
CREATE ROLE BoxOffice;
CREATE ROLE Development;
CREATE ROLE Finance;
CREATE ROLE Management;

-- Grant appropriate permissions
GRANT SELECT, INSERT, UPDATE ON Tickets TO BoxOffice;
GRANT SELECT ON Donations TO Development;
GRANT SELECT, INSERT ON Revenue, Expenses TO Finance;
GRANT ALL ON DATABASE TO Management;
```

### Data Encryption
- Sensitive data (credit cards) encrypted at column level
- SSL/TLS for connections
- Parameterized queries to prevent SQL injection

## Data Quality

### Constraints
```sql
-- Check constraints
ALTER TABLE Tickets
ADD CONSTRAINT CK_TicketPrice CHECK (ticket_price > 0);

ALTER TABLE Donations
ADD CONSTRAINT CK_DonationAmount CHECK (amount > 0);

-- Unique constraints
ALTER TABLE Patrons
ADD CONSTRAINT UQ_PatronEmail UNIQUE (email);
```

### Triggers
```sql
-- Update lifetime giving on new donation
CREATE TRIGGER trg_UpdateLifetimeGiving
ON Donations
AFTER INSERT
AS
BEGIN
    UPDATE d
    SET lifetime_giving = lifetime_giving + i.amount,
        last_donation_date = i.donation_date
    FROM Donors d
    JOIN inserted i ON d.donor_id = i.donor_id;
END;
```

## Backup & Recovery

### Backup Strategy
- **Full Backup**: Daily at 2 AM
- **Differential Backup**: Every 6 hours
- **Transaction Log Backup**: Every hour
- **Retention**: 30 days online, 1 year archive

### Disaster Recovery
- **RTO**: 4 hours
- **RPO**: 1 hour
- **Off-site Replication**: Real-time to DR site

## Monitoring & Maintenance

### Performance Metrics
- Query execution times
- Index fragmentation levels
- Table scan ratios
- Lock wait times

### Maintenance Jobs
```sql
-- Weekly index maintenance
EXEC sp_updatestats;
ALTER INDEX ALL ON Tickets REBUILD;

-- Monthly integrity check
DBCC CHECKDB;
```

## Scalability Considerations

### Current Capacity
- Supports 100,000+ patrons
- 1,000+ concerts annually
- 500,000+ ticket transactions/year

### Growth Strategy
- Partitioning by season_year for historical data
- Archive old transactions to separate database
- Implement caching layer for read-heavy queries

## Integration Points

### External Systems
- **Payment Gateway**: Stripe/PayPal API
- **Email Marketing**: Mailchimp integration
- **Accounting**: QuickBooks export
- **CRM**: Salesforce sync

### API Endpoints
```
POST /api/tickets/purchase
GET  /api/concerts/available
POST /api/donations/submit
GET  /api/patrons/{id}/history
```

## Testing

### Unit Tests
- Data integrity tests
- Constraint validation
- Trigger functionality

### Performance Tests
- Load testing: 1000 concurrent ticket purchases
- Stress testing: Peak sales scenarios
- Endurance testing: 24-hour operations

## Migration & Deployment

### Version Control
- Database schema in Git
- Migration scripts versioned
- Rollback procedures documented

### Deployment Process
1. Backup current database
2. Apply migration scripts
3. Validate data integrity
4. Update application connections
5. Monitor for issues

## Documentation

### Entity-Relationship Diagram
See `erd_diagram.png` for complete visual representation

### Data Dictionary
See `data_dictionary.xlsx` for complete field definitions

### Business Rules
See `business_rules.md` for operational constraints
