# Quick Setup Guide

## 🚀 5-Minute Setup (Docker)

### 1. Start the Application

```bash
docker compose up -d
```

### 2. Verify It's Running

```bash
docker compose ps
```

You should see both `quizmock-api` and `quizmock-postgres` running.

### 3. Test the API

```bash
./test-api.sh
```

or manually:

```bash
curl -X POST http://localhost:5000/api/auth/register \
  -H "Content-Type: application/json" \
  -d '{"email":"test@example.com","password":"Test123","firstName":"Test","lastName":"User"}'
```

**Done!** 🎉 Your API is running at http://localhost:5000

---

## 📝 Postman Quick Test

### 1. Register
- **POST** `http://localhost:5000/api/auth/register`
- **Body** (raw JSON):
```json
{
  "email": "your@email.com",
  "password": "Test123",
  "firstName": "John",
  "lastName": "Doe"
}
```
- Copy the `token` from response

### 2. Get User Info
- **GET** `http://localhost:5000/api/auth/me`
- **Authorization**: Bearer Token → Paste your token
- Click Send

---

## 🏭 Production Deployment

### 1. Create Environment File

```bash
cp .env.example .env
nano .env  # Edit with your production credentials
```

### 2. Generate Secure Keys

```bash
# Generate JWT secret (min 32 characters)
openssl rand -base64 32

# Generate database password
openssl rand -base64 24
```

### 3. Update .env File

```env
POSTGRES_PASSWORD=<your-generated-password>
JWT_SECRET_KEY=<your-generated-key>
ALLOWED_ORIGINS=https://yourdomain.com,https://app.yourdomain.com
```

### 4. Deploy

```bash
docker compose -f docker-compose.prod.yml up -d --build
```

---

## 🛠️ Common Commands

```bash
# View logs
docker compose logs -f api

# Restart API
docker compose restart api

# Stop everything
docker compose down

# Clean everything (including database)
docker compose down -v

# Access database
docker compose exec postgres psql -U quizmock_user -d quizmock
```

---

## 📚 Full Documentation

See [README.md](README.md) for complete documentation.

---

## ⚠️ Troubleshooting

**API not starting?**
```bash
docker compose logs api
```

**Database issues?**
```bash
docker compose logs postgres
docker compose restart postgres
```

**Port already in use?**
- Edit `docker-compose.yml` and change `5000:8080` to `5001:8080`

---

## 🔒 Security Checklist

- [ ] Changed default passwords in .env
- [ ] Generated strong JWT secret (32+ chars)
- [ ] Updated CORS allowed origins for production
- [ ] Enabled HTTPS (use reverse proxy)
- [ ] Reviewed security settings in docker-compose.prod.yml
