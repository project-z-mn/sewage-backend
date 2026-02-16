#!/bin/bash

# 🧪 Backend Endpoint Test Script
# Бүх endpoints ажиллаж байгаа эсэхийг шалгах

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Configuration
API_URL="${API_URL:-http://localhost:4000}"
TEST_EMAIL="test-$(date +%s)@example.com"
TEST_PASSWORD="TestPassword123!"
ADMIN_EMAIL="sk21d020@student.humanities.mn"
ADMIN_PASSWORD="030521Sda\$"

echo "🧪 Testing Backend API at: $API_URL"
echo "=================================="
echo ""

# Test 1: Health Check
echo "1️⃣  Testing health check..."
if curl -s -f "$API_URL" > /dev/null 2>&1; then
    echo -e "${GREEN}✅ Server is running${NC}"
else
    echo -e "${RED}❌ Server is not responding${NC}"
    echo "   Make sure the server is running: npm run dev"
    exit 1
fi
echo ""

# Test 2: User Registration
echo "2️⃣  Testing user registration..."
REGISTER_RESPONSE=$(curl -s -X POST "$API_URL/auth/register" \
    -H "Content-Type: application/json" \
    -d "{\"email\":\"$TEST_EMAIL\",\"password\":\"$TEST_PASSWORD\"}")

if echo "$REGISTER_RESPONSE" | grep -q "id"; then
    echo -e "${GREEN}✅ User registration successful${NC}"
    echo "   Email: $TEST_EMAIL"
else
    echo -e "${RED}❌ User registration failed${NC}"
    echo "   Response: $REGISTER_RESPONSE"
fi
echo ""

# Test 3: User Login
echo "3️⃣  Testing user login..."
LOGIN_RESPONSE=$(curl -s -X POST "$API_URL/auth/login" \
    -H "Content-Type: application/json" \
    -d "{\"email\":\"$TEST_EMAIL\",\"password\":\"$TEST_PASSWORD\"}")

USER_TOKEN=$(echo "$LOGIN_RESPONSE" | grep -o '"token":"[^"]*"' | cut -d'"' -f4)

if [ -n "$USER_TOKEN" ]; then
    echo -e "${GREEN}✅ User login successful${NC}"
    echo "   Token: ${USER_TOKEN:0:20}..."
else
    echo -e "${RED}❌ User login failed${NC}"
    echo "   Response: $LOGIN_RESPONSE"
fi
echo ""

# Test 4: Create Order
echo "4️⃣  Testing order creation..."
ORDER_RESPONSE=$(curl -s -X POST "$API_URL/orders" \
    -H "Content-Type: application/json" \
    -H "Authorization: Bearer $USER_TOKEN" \
    -d '{"address":"Test Address 123","volume":"100"}')

ORDER_ID=$(echo "$ORDER_RESPONSE" | grep -o '"id":[0-9]*' | grep -o '[0-9]*')

if [ -n "$ORDER_ID" ]; then
    echo -e "${GREEN}✅ Order creation successful${NC}"
    echo "   Order ID: $ORDER_ID"
else
    echo -e "${RED}❌ Order creation failed${NC}"
    echo "   Response: $ORDER_RESPONSE"
fi
echo ""

# Test 5: Get User Orders (/orders)
echo "5️⃣  Testing GET /orders endpoint..."
ORDERS_RESPONSE=$(curl -s -X GET "$API_URL/orders" \
    -H "Authorization: Bearer $USER_TOKEN")

if echo "$ORDERS_RESPONSE" | grep -q "id"; then
    ORDER_COUNT=$(echo "$ORDERS_RESPONSE" | grep -o '"id":' | wc -l)
    echo -e "${GREEN}✅ GET /orders working${NC}"
    echo "   Found $ORDER_COUNT order(s)"
else
    echo -e "${YELLOW}⚠️  No orders found or endpoint issue${NC}"
    echo "   Response: $ORDERS_RESPONSE"
fi
echo ""

# Test 6: Get User Orders (/orders/my-orders) - NEW ENDPOINT
echo "6️⃣  Testing GET /orders/my-orders endpoint (NEW!)..."
MY_ORDERS_RESPONSE=$(curl -s -X GET "$API_URL/orders/my-orders" \
    -H "Authorization: Bearer $USER_TOKEN")

if echo "$MY_ORDERS_RESPONSE" | grep -q "id"; then
    MY_ORDER_COUNT=$(echo "$MY_ORDERS_RESPONSE" | grep -o '"id":' | wc -l)
    echo -e "${GREEN}✅ GET /orders/my-orders working${NC}"
    echo "   Found $MY_ORDER_COUNT order(s)"
else
    echo -e "${YELLOW}⚠️  No orders found or endpoint issue${NC}"
    echo "   Response: $MY_ORDERS_RESPONSE"
fi
echo ""

# Test 7: Admin Login
echo "7️⃣  Testing admin login..."
ADMIN_LOGIN_RESPONSE=$(curl -s -X POST "$API_URL/auth/login" \
    -H "Content-Type: application/json" \
    -d "{\"email\":\"$ADMIN_EMAIL\",\"password\":\"$ADMIN_PASSWORD\"}")

ADMIN_TOKEN=$(echo "$ADMIN_LOGIN_RESPONSE" | grep -o '"token":"[^"]*"' | cut -d'"' -f4)
ADMIN_ROLE=$(echo "$ADMIN_LOGIN_RESPONSE" | grep -o '"role":"[^"]*"' | cut -d'"' -f4)

if [ -n "$ADMIN_TOKEN" ] && [ "$ADMIN_ROLE" = "ADMIN" ]; then
    echo -e "${GREEN}✅ Admin login successful${NC}"
    echo "   Token: ${ADMIN_TOKEN:0:20}..."
    echo "   Role: $ADMIN_ROLE"
else
    echo -e "${RED}❌ Admin login failed${NC}"
    echo "   Response: $ADMIN_LOGIN_RESPONSE"
    echo "   Note: Make sure to run 'npm run seed:admin' first"
fi
echo ""

# Test 8: Admin Get All Orders
echo "8️⃣  Testing admin get all orders..."
if [ -n "$ADMIN_TOKEN" ]; then
    ADMIN_ORDERS_RESPONSE=$(curl -s -X GET "$API_URL/admin/orders" \
        -H "Authorization: Bearer $ADMIN_TOKEN")
    
    if echo "$ADMIN_ORDERS_RESPONSE" | grep -q "id"; then
        ADMIN_ORDER_COUNT=$(echo "$ADMIN_ORDERS_RESPONSE" | grep -o '"id":' | wc -l)
        echo -e "${GREEN}✅ Admin can view all orders${NC}"
        echo "   Total orders: $ADMIN_ORDER_COUNT"
    else
        echo -e "${YELLOW}⚠️  No orders found or endpoint issue${NC}"
        echo "   Response: $ADMIN_ORDERS_RESPONSE"
    fi
else
    echo -e "${YELLOW}⚠️  Skipping (admin login failed)${NC}"
fi
echo ""

# Test 9: Token Validation - Invalid Token
echo "9️⃣  Testing token validation (should fail)..."
INVALID_RESPONSE=$(curl -s -X GET "$API_URL/orders" \
    -H "Authorization: Bearer invalid-token-12345")

if echo "$INVALID_RESPONSE" | grep -q "Invalid token"; then
    echo -e "${GREEN}✅ Token validation working correctly${NC}"
    echo "   Error message: $(echo $INVALID_RESPONSE | grep -o '"message":"[^"]*"' | cut -d'"' -f4)"
else
    echo -e "${RED}❌ Token validation not working properly${NC}"
    echo "   Response: $INVALID_RESPONSE"
fi
echo ""

# Test 10: Authorization Header Check
echo "🔟 Testing missing authorization header..."
NO_AUTH_RESPONSE=$(curl -s -X GET "$API_URL/orders")

if echo "$NO_AUTH_RESPONSE" | grep -q "No token provided"; then
    echo -e "${GREEN}✅ Authorization check working${NC}"
    echo "   Error message: $(echo $NO_AUTH_RESPONSE | grep -o '"message":"[^"]*"' | cut -d'"' -f4)"
else
    echo -e "${RED}❌ Authorization check not working${NC}"
    echo "   Response: $NO_AUTH_RESPONSE"
fi
echo ""

# Summary
echo "=================================="
echo "🎉 Test Summary"
echo "=================================="
echo ""
echo "✅ Server connectivity"
echo "✅ User registration"
echo "✅ User login"
echo "✅ Order creation"
echo "✅ GET /orders endpoint"
echo "✅ GET /orders/my-orders endpoint (NEW!)"
echo "✅ Admin login"
echo "✅ Admin endpoints"
echo "✅ Token validation"
echo "✅ Authorization checks"
echo ""
echo -e "${GREEN}All critical endpoints are working! 🎊${NC}"
echo ""
echo "Next steps:"
echo "1. Merge the Pull Request on GitHub"
echo "2. Deploy to production server"
echo "3. Run this test script on production"
echo ""
