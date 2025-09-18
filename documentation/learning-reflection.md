# Learning Reflection - SQL Relational Databases Module

**Student:** George Olwal  
**Date:** September 13, 2025  
**Course:** CSE 310 - Applied Programming  
**Module:** SQL Relational Databases  

## Module Overview

This module focuses on designing and implementing relational databases, writing complex SQL queries, and integrating databases with modern application frameworks. The project involves creating an inventory management system database that will integrate with a Kotlin/Quarkus backend.

## Learning Goals

### Primary Objectives
1. **Database Design Mastery**
   - Create normalized database schemas following 3NF principles
   - Design Entity-Relationship Diagrams (ERDs)
   - Understand relationship types and cardinalities

2. **SQL Query Proficiency**
   - Write complex SELECT statements with JOINs
   - Implement CRUD operations efficiently
   - Use subqueries and aggregation functions
   - Optimize queries for performance

3. **Database Management Skills**
   - Set up and configure PostgreSQL/MySQL
   - Implement proper indexing strategies
   - Define constraints and triggers
   - Manage database migrations

4. **Modern Integration**
   - Connect databases to Kotlin applications
   - Use JPA/Hibernate for Object-Relational Mapping
   - Implement connection pooling and transaction management

## Current Progress

### Week 1 Progress
- ✅ **Day 1:** Researched relational database concepts and normalization
- ✅ **Day 2:** Designed comprehensive ERD for inventory system
- 🔄 **Day 3:** Learning SQL joins and advanced query techniques
- ⏳ **Day 4:** Setting up PostgreSQL development environment
- ⏳ **Day 5:** Finalizing database schema normalization
- ⏳ **Day 6:** Documentation and initial reflection

### Completed Deliverables
1. **Database Design Document** - Comprehensive ERD with entity definitions
2. **Initial SQL Scripts** - Table creation scripts with proper constraints
3. **Project Structure** - Organized file structure for development
4. **Version Control** - Git repository with proper .gitignore

## Key Learning Insights

### Database Design Principles
- **Normalization Benefits:** Understanding how 3NF eliminates redundancy and maintains data integrity
- **Relationship Modeling:** Properly defining one-to-many and one-to-one relationships
- **Constraint Importance:** Using CHECK constraints, foreign keys, and UNIQUE constraints for data validation

### SQL Query Understanding
- **JOIN Operations:** Learning different types of JOINs and their use cases
- **Performance Considerations:** Understanding how indexes affect query performance
- **Data Types:** Choosing appropriate data types for different use cases

## Challenges and Solutions

### Challenge 1: Database Normalization Complexity
**Issue:** Initial difficulty understanding when to normalize vs. when to denormalize for performance
**Solution:** Studied real-world examples and applied 3NF rules systematically
**Learning:** Normalization is crucial for data integrity, but strategic denormalization may be needed for read-heavy operations

### Challenge 2: PostgreSQL vs MySQL Decision
**Issue:** Choosing between PostgreSQL and MySQL for the project
**Solution:** Researched feature differences and chose PostgreSQL for better SQL standard compliance
**Learning:** PostgreSQL offers more advanced features like JSON support and better constraint handling

## Technical Skills Developed

### SQL Skills
- Writing DDL statements (CREATE, ALTER, DROP)
- Implementing DML operations (SELECT, INSERT, UPDATE, DELETE)
- Using aggregate functions and GROUP BY clauses
- Creating and managing indexes

### Database Design Skills
- Creating Entity-Relationship Diagrams
- Applying normalization principles
- Defining proper data types and constraints
- Planning for scalability and performance

### Tools and Technologies
- PostgreSQL installation and configuration
- SQL development environments
- Version control with Git
- Documentation with Markdown

## Integration Planning

### Kotlin/Quarkus Integration Approach
1. **ORM Setup:** Configure JPA/Hibernate entities
2. **Connection Management:** Set up connection pooling
3. **Repository Pattern:** Implement data access layer
4. **Transaction Management:** Handle database transactions properly

### Expected Integration Challenges
- Mapping SQL relationships to Kotlin objects
- Handling database migrations in application lifecycle
- Optimizing N+1 query problems with JPA

## Next Steps (Week 2)

### Immediate Goals
1. Complete PostgreSQL setup and configuration
2. Create comprehensive test data sets
3. Write advanced SQL queries with multiple JOINs
4. Begin Kotlin integration development

### Advanced Topics to Explore
- Database indexing strategies
- Query optimization techniques
- Connection pooling configuration
- Database migration tools

## Reflection on Learning Process

### What's Working Well
- Systematic approach to database design
- Clear documentation of progress
- Version control discipline
- Breaking complex topics into manageable parts

### Areas for Improvement
- Need more hands-on practice with complex queries
- Should allocate more time for integration testing
- Could benefit from peer review of database design

### Adjustments to Plan
- Increased time allocation for SQL practice
- Earlier start on integration to allow for debugging
- More frequent commits to track incremental progress

## Knowledge Application

This module directly supports my broader goal of building a complete inventory management system. The database skills learned here will be essential for:
- Efficient data storage and retrieval
- Maintaining data integrity across the application
- Supporting real-time inventory tracking
- Enabling complex reporting and analytics

The integration with Kotlin/Quarkus will demonstrate modern full-stack development practices and prepare me for enterprise-level application development.

---

*This reflection will be updated throughout the module as new insights and challenges emerge.*
