# QuizMock API

A production-ready .NET Core 8.0 Web API with PostgreSQL, JWT authentication, and Docker support.

## Features

- ✅ Email-based authentication (login/register)
- ✅ JWT token authentication with configurable expiry
- ✅ PostgreSQL database with Entity Framework Core
- ✅ ASP.NET Core Identity for secure password hashing
- ✅ Automatic database migrations
- ✅ Docker & Docker Compose support
- ✅ Environment-based configuration
- ✅ Swagger/OpenAPI documentation
- ✅ CORS support

---

## Table of Contents

1. [Quick Start](#quick-start)
2. [Local Development Setup](#local-development-setup)
3. [Production Deployment](#production-deployment)
4. [API Endpoints](#api-endpoints)
5. [Testing](#testing)
6. [Troubleshooting](#troubleshooting)

---

## Quick Start

### Prerequisites

- [Docker](https://docs.docker.com/get-docker/) 20.10+
- [Docker Compose](https://docs.docker.com/compose/install/) V2

### Run with Docker (Recommended)

```bash
# Clone the repository
git clone <your-repo-url>
cd quizmock-backend-net-core

# Start the application
docker compose up -d

# View logs
docker compose logs -f api

# Access the API
# API: http://localhost:5000
# Swagger: http://localhost:5000/swagger (Development only)
```

That's it! The API is now running with PostgreSQL.

### Stop the Application

```bash
# Stop services
docker compose down

# Stop and remove all data (including database)
docker compose down -v
```

---

## Local Development Setup

### Option 1: Docker (Recommended)

**Database Only (Run API locally)**

```bash
# Start PostgreSQL and pgAdmin
docker compose -f docker-compose.dev.yml up -d

# Install dependencies
dotnet restore

# Update database connection in appsettings.Development.json
# ConnectionString: Host=localhost;Port=5432;Database=quizmock_dev;Username=postgres;Password=postgres

# Run migrations
dotnet ef database update

# Start the API
dotnet run

# API will be available at http://localhost:5000
# pgAdmin at http://localhost:5050 (admin@quizmock.com / admin)
```

### Option 2: Manual Setup

**Prerequisites:**
- .NET 8.0 SDK
- PostgreSQL 12+

**Steps:**

```bash
# 1. Install dependencies
dotnet restore

# 2. Create PostgreSQL database
psql -U postgres
CREATE DATABASE quizmock;
\q

# 3. Configure connection string
# Create appsettings.Development.json with your credentials
# See appsettings.Development.json.example

# 4. Run migrations
dotnet ef migrations add InitialCreate
dotnet ef database update

# 5. Run the application
dotnet run
```

### Environment Configuration

**Development:** Use `appsettings.Development.json` (gitignored)

```json
{
  "ConnectionStrings": {
    "DefaultConnection": "Host=localhost;Port=5432;Database=quizmock;Username=postgres;Password=yourpassword"
  },
  "JwtSettings": {
    "SecretKey": "YourDevelopmentSecretKey-AtLeast32Characters!",
    "Issuer": "QuizMockApi",
    "Audience": "QuizMockApiUsers",
    "ExpiryInMinutes": "60"
  }
}
```

**Best Practice:** Use User Secrets for sensitive data

```bash
dotnet user-secrets init
dotnet user-secrets set "ConnectionStrings:DefaultConnection" "your-connection-string"
dotnet user-secrets set "JwtSettings:SecretKey" "your-secret-key"
```

---

## Production Deployment

### Using Docker Compose

**1. Update Environment Variables**

Edit `docker-compose.yml` or create `.env` file:

```bash
# Copy example environment file
cp .env.example .env

# Edit with your production credentials
nano .env
```

**.env file:**

```env
# PostgreSQL
POSTGRES_DB=quizmock_prod
POSTGRES_USER=quizmock_admin
POSTGRES_PASSWORD=<strong-random-password>

# JWT Configuration
JWT_SECRET_KEY=<generate-strong-random-key-min-32-chars>
JWT_ISSUER=QuizMockApi
JWT_AUDIENCE=QuizMockApiUsers
JWT_EXPIRY_MINUTES=60

# API
ASPNETCORE_ENVIRONMENT=Production
API_PORT=5000
```

**2. Update docker-compose.yml for Production**

Use the provided `docker-compose.prod.yml`:

```bash
docker compose -f docker-compose.prod.yml up -d --build
```

**3. HTTPS Configuration**

For production, always use HTTPS:

```bash
# Use a reverse proxy like Nginx or Traefik
# Or configure Kestrel with certificates
```

### Production Checklist

- [ ] Use strong, random JWT secret key (min 32 characters)
- [ ] Configure HTTPS/TLS certificates
- [ ] Update CORS policy for specific origins
- [ ] Use environment variables for sensitive data
- [ ] Enable rate limiting (consider adding middleware)
- [ ] Set up logging and monitoring
- [ ] Use managed PostgreSQL database
- [ ] Configure backup strategy
- [ ] Review security headers
- [ ] Update default passwords in docker-compose

### Cloud Deployment

**Azure:**
```bash
# Use Azure App Service + Azure Database for PostgreSQL
az webapp up --runtime "DOTNETCORE:8.0" --name your-app-name
```

**AWS:**
```bash
# Use Elastic Beanstalk + RDS PostgreSQL
eb init -p "64bit Amazon Linux 2 v2.0.0 running .NET Core"
```

**DigitalOcean / VPS:**
```bash
# Use docker-compose on a droplet
docker compose -f docker-compose.prod.yml up -d
```

---

## API Endpoints

### Base URL
```
Local: http://localhost:5000
Production: https://your-domain.com
```

### Authentication Endpoints

#### 1. Register User

```http
POST /api/auth/register
Content-Type: application/json

{
  "email": "user@example.com",
  "password": "SecurePassword123",
  "firstName": "John",
  "lastName": "Doe"
}
```

**Response (200 OK):**
```json
{
  "token": "eyJhbGciOiJIUzI1NiIs...",
  "email": "user@example.com",
  "firstName": "John",
  "lastName": "Doe",
  "expiresAt": "2025-11-11T08:34:08Z"
}
```

#### 2. Login

```http
POST /api/auth/login
Content-Type: application/json

{
  "email": "user@example.com",
  "password": "SecurePassword123"
}
```

**Response (200 OK):**
```json
{
  "token": "eyJhbGciOiJIUzI1NiIs...",
  "email": "user@example.com",
  "firstName": "John",
  "lastName": "Doe",
  "expiresAt": "2025-11-11T08:34:08Z"
}
```

#### 3. Get Current User (Protected)

```http
GET /api/auth/me
Authorization: Bearer <your-token>
```

**Response (200 OK):**
```json
{
  "email": "user@example.com",
  "firstName": "John",
  "lastName": "Doe",
  "createdAt": "2025-11-11T06:34:07Z"
}
```

### Error Responses

**Invalid Credentials (401):**
```json
{
  "message": "Invalid email or password"
}
```

**Email Already Exists (400):**
```json
{
  "message": "Email already registered"
}
```

**Unauthorized (401):**
```json
{
  "message": "Unauthorized"
}
```

---

## Testing

### Unit & Integration Tests

The project includes a comprehensive test suite using xUnit, Moq, and FluentAssertions.

```bash
# Run all tests
dotnet test

# Run tests with coverage
dotnet test --collect:"XPlat Code Coverage"

# Run specific test class
dotnet test --filter "FullyQualifiedName~AuthControllerTests"

# Run with detailed output
dotnet test --logger "console;verbosity=detailed"
```

**Test Coverage:**
- ✅ Controller unit tests (mocked dependencies)
- ✅ Service unit tests (TokenService)
- ✅ Integration tests (full API flow)
- 📁 See [QuizMockApi.Tests/README.md](QuizMockApi.Tests/README.md) for details

### API Test Script

```bash
# Run automated API tests
./test-api.sh
```

### Manual Testing with cURL

**Register:**
```bash
curl -X POST http://localhost:5000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"email":"test@example.com","password":"Test123","firstName":"Test","lastName":"User"}'
```

**Login:**
```bash
curl -X POST http://localhost:5000/api/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"test@example.com","password":"Test123"}'
```

**Get User:**
```bash
curl -X GET http://localhost:5000/api/auth/me \
  -H "Authorization: Bearer YOUR_TOKEN"
```

### Testing with Postman

Import the endpoints into Postman:

1. Create collection "QuizMock API"
2. Add requests for Register, Login, Get User
3. Use environment variables for base URL and token
4. Set Authorization type to "Bearer Token" for protected endpoints

---

## Troubleshooting

### Docker Issues

**Port already in use:**
```bash
# Check what's using the port
sudo lsof -i :5000
sudo lsof -i :5432

# Change port in docker-compose.yml
ports:
  - "5001:8080"  # API
  - "5433:5432"  # PostgreSQL
```

**Database connection refused:**
```bash
# Check container health
docker compose ps

# View PostgreSQL logs
docker compose logs postgres

# Restart services
docker compose restart
```

**Containers not starting:**
```bash
# View all logs
docker compose logs

# Rebuild from scratch
docker compose down -v
docker compose up -d --build
```

### Application Issues

**Migrations not applied:**
```bash
# Check if migrations folder exists
ls Migrations/

# Create migrations if missing
dotnet ef migrations add InitialCreate

# Apply manually
docker compose exec api dotnet ef database update
```

**JWT token errors:**
```bash
# Ensure JWT secret is at least 32 characters
# Check appsettings or environment variables
```

**CORS errors:**
```bash
# Update CORS policy in Program.cs
# For development: AllowAny
# For production: Specific origins only
```

---

## Docker Commands Reference

```bash
# Start services
docker compose up -d

# View logs (all services)
docker compose logs -f

# View logs (specific service)
docker compose logs -f api
docker compose logs -f postgres

# Restart service
docker compose restart api

# Stop services
docker compose down

# Remove everything including volumes
docker compose down -v

# Rebuild and start
docker compose up -d --build

# Execute command in container
docker compose exec api bash
docker compose exec postgres psql -U quizmock_user -d quizmock

# View container status
docker compose ps
```

---

## Project Structure

```
quizmock-backend-net-core/
├── Controllers/              # API endpoints
│   └── AuthController.cs
├── Data/                     # Database context
│   └── ApplicationDbContext.cs
├── DTOs/                     # Data transfer objects
│   ├── AuthResponse.cs
│   ├── LoginRequest.cs
│   └── RegisterRequest.cs
├── Migrations/               # EF Core migrations
├── Models/                   # Domain models
│   └── ApplicationUser.cs
├── Services/                 # Business logic
│   └── TokenService.cs
├── docker-compose.yml        # Docker orchestration
├── docker-compose.dev.yml    # Development setup
├── docker-compose.prod.yml   # Production setup
├── Dockerfile                # Container image
├── Program.cs                # App entry point
├── QuizMockApi.csproj        # Project file
├── appsettings.json          # Base configuration
├── test-api.sh              # Test script
└── README.md                 # Documentation
```

---

## Security Considerations

- ✅ Passwords hashed with PBKDF2 (ASP.NET Core Identity)
- ✅ JWT tokens with expiration
- ✅ Email-based authentication
- ✅ Protected endpoints with `[Authorize]` attribute
- ✅ Input validation with Data Annotations
- ⚠️ Configure CORS for production (restrict origins)
- ⚠️ Use HTTPS in production
- ⚠️ Implement rate limiting
- ⚠️ Add API key authentication for external services
- ⚠️ Enable logging and monitoring

---

## License

MIT

---

## Support

For issues and questions:
- Create an issue on GitHub
- Check [Troubleshooting](#troubleshooting) section
- Review Docker logs: `docker compose logs -f`
