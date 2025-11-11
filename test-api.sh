#!/bin/bash

# Colors for output
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo "========================================="
echo "QuizMock API Test Suite"
echo "========================================="
echo ""

# Test 1: Register a new user
echo -e "${YELLOW}Test 1: Register a new user${NC}"
REGISTER_RESPONSE=$(curl -s -X POST http://localhost:5000/api/auth/register \
  -H "Content-Type: application/json" \
  -d "{\"email\":\"testuser$(date +%s)@example.com\",\"password\":\"Test123\",\"firstName\":\"Test\",\"lastName\":\"User\"}")

if echo "$REGISTER_RESPONSE" | grep -q "token"; then
    echo -e "${GREEN}✓ Registration successful${NC}"
    echo "$REGISTER_RESPONSE" | head -c 100
    echo "..."
    TEST_EMAIL=$(echo "$REGISTER_RESPONSE" | grep -o '"email":"[^"]*"' | cut -d'"' -f4)
    echo -e "Registered user: ${GREEN}$TEST_EMAIL${NC}"
else
    echo -e "${RED}✗ Registration failed${NC}"
    echo "$REGISTER_RESPONSE"
fi
echo ""

# Test 2: Login with registered user
echo -e "${YELLOW}Test 2: Login with credentials${NC}"
LOGIN_RESPONSE=$(curl -s -X POST http://localhost:5000/api/auth/login \
  -H "Content-Type: application/json" \
  -d "{\"email\":\"$TEST_EMAIL\",\"password\":\"Test123\"}")

if echo "$LOGIN_RESPONSE" | grep -q "token"; then
    echo -e "${GREEN}✓ Login successful${NC}"
    TOKEN=$(echo "$LOGIN_RESPONSE" | grep -o '"token":"[^"]*"' | cut -d'"' -f4)
    echo "Token: ${TOKEN:0:50}..."
else
    echo -e "${RED}✗ Login failed${NC}"
    echo "$LOGIN_RESPONSE"
fi
echo ""

# Test 3: Login with wrong password
echo -e "${YELLOW}Test 3: Login with wrong password (should fail)${NC}"
WRONG_LOGIN=$(curl -s -X POST http://localhost:5000/api/auth/login \
  -H "Content-Type: application/json" \
  -d "{\"email\":\"$TEST_EMAIL\",\"password\":\"WrongPassword\"}")

if echo "$WRONG_LOGIN" | grep -q "Invalid"; then
    echo -e "${GREEN}✓ Correctly rejected invalid credentials${NC}"
    echo "$WRONG_LOGIN"
else
    echo -e "${RED}✗ Security issue: accepted wrong password${NC}"
fi
echo ""

# Test 4: Access protected endpoint with token
echo -e "${YELLOW}Test 4: Access protected endpoint with JWT${NC}"
ME_RESPONSE=$(curl -s -X GET http://localhost:5000/api/auth/me \
  -H "Authorization: Bearer $TOKEN")

if echo "$ME_RESPONSE" | grep -q "email"; then
    echo -e "${GREEN}✓ Protected endpoint accessible with valid token${NC}"
    echo "$ME_RESPONSE"
else
    echo -e "${RED}✗ Failed to access protected endpoint${NC}"
    echo "$ME_RESPONSE"
fi
echo ""

# Test 5: Access protected endpoint without token
echo -e "${YELLOW}Test 5: Access protected endpoint without token (should fail)${NC}"
UNAUTH_RESPONSE=$(curl -s -w "%{http_code}" -X GET http://localhost:5000/api/auth/me)

if echo "$UNAUTH_RESPONSE" | grep -q "401"; then
    echo -e "${GREEN}✓ Correctly rejected unauthorized request (401)${NC}"
else
    echo -e "${RED}✗ Security issue: allowed access without token${NC}"
fi
echo ""

# Test 6: Check database
echo -e "${YELLOW}Test 6: Verify data persisted in PostgreSQL${NC}"
DB_CHECK=$(docker compose exec -T postgres psql -U quizmock_user -d quizmock -c "SELECT COUNT(*) FROM \"AspNetUsers\";" 2>/dev/null | grep -o '[0-9]\+' | head -1)

if [ ! -z "$DB_CHECK" ] && [ "$DB_CHECK" -gt 0 ]; then
    echo -e "${GREEN}✓ Database has $DB_CHECK user(s)${NC}"
else
    echo -e "${YELLOW}⚠ Could not verify database (this is OK if you're running outside Docker)${NC}"
fi
echo ""

echo "========================================="
echo -e "${GREEN}All tests completed!${NC}"
echo "========================================="
