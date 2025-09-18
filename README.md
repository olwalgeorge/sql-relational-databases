# CSE 310 Module 1: SQL Relational Databases
**Student:** George Olwal  
**Date:** September 13, 2025  
**Module:** SQL Relational Databases

## Project Overview
This module focuses on designing and implementing a relational database to support an inventory system project using PostgreSQL/MySQL with Kotlin and Quarkus integration.

## Learning Objectives
- Database Design: Create ERD for inventory system
- SQL Queries: Write scripts for table creation and CRUD operations
- Database Management: Use PostgreSQL/MySQL with proper indexing and constraints
- Integration: Connect database to Kotlin backend using JPA/Hibernate

## Project Structure
```
sql-relational-databases/
├── database-design/          # ERD diagrams and schema design
├── sql-scripts/             # SQL table creation, data insertion, CRUD operations
├── documentation/           # Project documentation and reflections
├── kotlin-integration/      # Kotlin/Quarkus integration code
└── README.md               # This file
```

## Sprint Schedule

### Week 1
- **Monday:** Research relational DB concepts (1h)
- **Tuesday:** Design ERD for inventory system (2h)
- **Wednesday:** Learn SQL joins and constraints (2h)
- **Thursday:** Set up PostgreSQL/MySQL locally (1h)
- **Friday:** Normalize database schema (1h)
- **Saturday:** Write documentation and reflections (1h)

### Week 2
- **Monday:** Write SQL table creation scripts (1h)
- **Tuesday:** Insert sample data and test queries (2h)
- **Wednesday:** Implement CRUD operations (2h)
- **Thursday:** Integrate DB with Kotlin backend (2h)
- **Friday:** Test and debug integration (2h)
- **Saturday:** Final testing and optimization (2h)

## Progress Tracking

### Week 1 Progress ✅
- [x] **Monday:** Research relational DB concepts (1h) ✅
- [x] **Tuesday:** Design ERD for inventory system (2h) ✅
- [ ] **Wednesday:** Learn SQL joins and constraints (2h) 🔄
- [ ] **Thursday:** Set up PostgreSQL/MySQL locally (1h)
- [ ] **Friday:** Normalize database schema (1h)
- [ ] **Saturday:** Write documentation and reflections (1h)

### Week 2 Tasks
- [ ] **Monday:** Write SQL table creation scripts (1h)
- [ ] **Tuesday:** Insert sample data and test queries (2h)
- [ ] **Wednesday:** Implement CRUD operations (2h)
- [ ] **Thursday:** Integrate DB with Kotlin backend (2h)
- [ ] **Friday:** Test and debug integration (2h)
- [ ] **Saturday:** Final testing and optimization (2h)

### Completed Deliverables ✅
- [x] **Database Design Document** - Comprehensive ERD with entity definitions
- [x] **SQL Table Creation Scripts** - Complete schema with constraints and indexes
- [x] **Sample Data Scripts** - Realistic test data across all tables
- [x] **CRUD Operations** - Comprehensive create, read, update, delete examples
- [x] **Advanced Analytics** - Complex queries with CTEs and window functions
- [x] **Technical Documentation** - Detailed specifications and integration plans
- [x] **Learning Reflection** - Progress tracking and insights documentation
- [x] **Version Control** - Git repository with proper .gitignore and commit history

### Current Status
**Week 1 - Day 2 Complete** 🎯
- Database design and ERD completed
- Comprehensive SQL script collection ready
- Technical documentation established
- Kotlin integration planned and structured
- Ready to proceed with database setup and testing

## Risk Mitigation
1. **Limited SQL Experience:** Using online tutorials, official documentation, and peer consultation
2. **Integration Issues:** Starting integration early and using Quarkus community resources

## Getting Started

### 1. **Environment Setup:**
```bash
# Copy the environment template
copy .env.example .env

# Edit .env file and set your PostgreSQL password
# DB_PASSWORD=your_actual_password
```

### 2. **Database Setup:**
```bash
# Install PostgreSQL locally
# Run the setup script
.\setup-fixed.ps1
```

### 3. **Testing:**
```bash
# Run demonstration queries
.\demo-presentation.sql
```

## Security Notes

⚠️ **Important:** Never commit passwords to version control!
- The `.env` file contains your actual password and is ignored by git
- Use `.env.example` as a template for others  
- All scripts now reference environment variables, not hardcoded passwords
