# Stockton Symphony Database Management System

Comprehensive database design and management system for symphony orchestra operations. Handles ticketing, donor management, event scheduling, and performance tracking.

## Overview

This project implements a relational database system for managing the operations of a symphony orchestra, including concerts, musicians, donors, ticketing, and financial management.

## Key Features

- **Event Management**: Concert scheduling and planning
- **Ticketing System**: Seat reservations and sales
- **Donor Management**: Contribution tracking and engagement
- **Musician Database**: Roster and contract management
- **Financial Tracking**: Revenue, expenses, budgeting
- **Marketing Database**: Patron information and campaigns

## Database Schema

### Core Entities

#### Concerts & Events
- Concert schedules
- Venues and locations
- Program details
- Guest artists

#### Ticketing
- Seat inventory
- Pricing tiers (orchestra, balcony, box)
- Sales transactions
- Season subscriptions

#### Donors & Patrons
- Donor information
- Contribution history
- Donor levels (patron, benefactor, etc.)
- Tax receipt generation

#### Musicians
- Orchestra roster
- Instrument assignments
- Contract details
- Performance history

#### Financial
- Revenue tracking
- Expense management
- Budget planning
- Grant tracking

## Tech Stack

- **Database**: SQL Server / PostgreSQL / MySQL
- **Design**: Entity-Relationship modeling
- **Normalization**: 3NF compliance
- **Reporting**: SQL queries, stored procedures
- **Documentation**: ERD diagrams

## Key Relationships

- Concerts → Venues (many-to-one)
- Concerts → Musicians (many-to-many via performances)
- Tickets → Seats → Concerts (hierarchical)
- Donors → Donations (one-to-many)
- Patrons → Subscriptions (one-to-many)

## Database Capabilities

### Queries Supported
- Find available seats for concerts
- Track donor contribution history
- Generate financial reports
- Musician performance schedules
- Season subscription management

### Stored Procedures
- Process ticket sales
- Generate tax receipts
- Calculate season discounts
- Update musician contracts

### Views
- Revenue summary by concert
- Donor contribution levels
- Seat availability status
- Upcoming events calendar

## Use Cases

1. **Box Office**: Ticket sales and reservations
2. **Development**: Donor management and fundraising
3. **Artistic Planning**: Concert programming
4. **Finance**: Budget tracking and reporting
5. **Marketing**: Patron analytics and campaigns
6. **HR**: Musician contract management

## Business Rules

### Ticketing
- No double-booking of seats
- Season subscribers get priority
- Pricing varies by section and event

### Donations
- Track in-kind and monetary contributions
- Maintain donor anonymity preferences
- Generate annual tax statements

### Concerts
- Minimum/maximum musician requirements
- Venue capacity constraints
- Rehearsal scheduling rules

## Reporting & Analytics

### Financial Reports
- Revenue by concert series
- Donation trends
- Budget vs. actual analysis
- Forecasting

### Operational Reports
- Attendance statistics
- Subscription renewal rates
- Musician utilization
- Venue performance

## Business Impact

- Streamlined operations
- Improved donor relations
- Better financial visibility
- Enhanced ticketing efficiency
- Data-driven programming decisions

## Project Structure

```
Stockton-Symphony-DB/
├── Stockton Symphony Database Project.pdf   # Database design doc
└── README.md                                # This file
```

## Database Design Principles

- **Normalization**: Eliminate redundancy
- **Referential Integrity**: Foreign key constraints
- **Data Security**: Role-based access control
- **Scalability**: Support growth in patrons/events
- **Audit Trail**: Track changes to critical data

## Future Enhancements

- [ ] Web-based ticket portal
- [ ] Mobile app integration
- [ ] Online donation system
- [ ] CRM integration
- [ ] Business intelligence dashboard
- [ ] Automated marketing campaigns
- [ ] Predictive analytics for attendance

## License

Proprietary - For portfolio demonstration

---

**Domain**: Arts Management, Database Design, Non-Profit Operations
**Technologies**: SQL, Database Design, ERD Modeling
**Status**: Production-Ready
