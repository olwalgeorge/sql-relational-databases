# Fixed PowerShell Demo Setup Script
# This version handles PostgreSQL 17 permission requirements

Write-Host "=== SQL Relational Database Demo Setup (Fixed) ===" -ForegroundColor Cyan
Write-Host ""

# Load environment variables from .env file
Write-Host "Loading environment variables..." -ForegroundColor Yellow
if (Test-Path ".env") {
    Get-Content .env | ForEach-Object {
        if ($_ -match '^([^=]+)=(.*)$') {
            [Environment]::SetEnvironmentVariable($matches[1], $matches[2], 'Process')
        }
    }
    $env:PGPASSWORD = $env:DB_PASSWORD
    Write-Host "✅ Environment variables loaded" -ForegroundColor Green
} else {
    Write-Host "❌ .env file not found. Please create .env with DB_PASSWORD=your_password" -ForegroundColor Red
    exit 1
}
$psqlPath = "C:\Program Files\PostgreSQL\17\bin\psql.exe"

Write-Host "1. Checking PostgreSQL connection..." -ForegroundColor Yellow
try {
    & $psqlPath -h localhost -U postgres -c "SELECT version();" 2>$null
    if ($LASTEXITCODE -eq 0) {
        Write-Host "✅ PostgreSQL is running" -ForegroundColor Green
    } else {
        Write-Host "❌ PostgreSQL connection failed." -ForegroundColor Red
        exit 1
    }
} catch {
    Write-Host "❌ PostgreSQL not found." -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "2. Setting up database as postgres user..." -ForegroundColor Yellow

# Create database and user
& $psqlPath -h localhost -U postgres -c "DROP DATABASE IF EXISTS inventory_system;"
& $psqlPath -h localhost -U postgres -c "DROP USER IF EXISTS inventory_user;"
& $psqlPath -h localhost -U postgres -c "CREATE DATABASE inventory_system;"
& $psqlPath -h localhost -U postgres -c "CREATE USER inventory_user WITH ENCRYPTED PASSWORD '$env:DB_PASSWORD';"

# Grant all necessary permissions
& $psqlPath -h localhost -U postgres -d inventory_system -c "
GRANT ALL PRIVILEGES ON DATABASE inventory_system TO inventory_user;
GRANT ALL PRIVILEGES ON SCHEMA public TO inventory_user;
GRANT CREATE ON SCHEMA public TO inventory_user;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON TABLES TO inventory_user;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON SEQUENCES TO inventory_user;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT ALL ON FUNCTIONS TO inventory_user;
"

Write-Host ""
Write-Host "3. Creating tables as postgres user..." -ForegroundColor Yellow
& $psqlPath -h localhost -U postgres -d inventory_system -f sql-scripts/01-create-tables.sql

Write-Host ""
Write-Host "4. Granting table permissions to inventory_user..." -ForegroundColor Yellow
& $psqlPath -h localhost -U postgres -d inventory_system -c "
GRANT ALL PRIVILEGES ON ALL TABLES IN SCHEMA public TO inventory_user;
GRANT ALL PRIVILEGES ON ALL SEQUENCES IN SCHEMA public TO inventory_user;
"

Write-Host ""
Write-Host "5. Loading sample data..." -ForegroundColor Yellow
& $psqlPath -h localhost -U inventory_user -d inventory_system -f sql-scripts/02-insert-sample-data.sql

Write-Host ""
Write-Host "6. Verification..." -ForegroundColor Yellow
& $psqlPath -h localhost -U inventory_user -d inventory_system -c "
SELECT 'Setup Complete - All tables created!' as status;
SELECT 
    schemaname,
    tablename,
    tableowner
FROM pg_tables 
WHERE schemaname = 'public' 
ORDER BY tablename;
"

Write-Host ""
Write-Host "🎉 Demo database ready!" -ForegroundColor Green
Write-Host ""
Write-Host "To connect and run demo queries:" -ForegroundColor Cyan
Write-Host "`$env:PGPASSWORD = `$env:DB_PASSWORD"
Write-Host "& `"C:\Program Files\PostgreSQL\17\bin\psql.exe`" -h localhost -U inventory_user -d inventory_system"
Write-Host ""
Write-Host "Then try these demo queries:" -ForegroundColor Yellow
Write-Host "SELECT * FROM categories;"
Write-Host "SELECT COUNT(*) FROM products;"
Write-Host "\dt"
