#!/bin/bash

# Color codes for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

BASE_URL="http://localhost:3036/api"

# Test user credentials
GUIDE_EMAIL="guide@test.com"
GUIDE_PASSWORD="1234567890"
TRAVELER_EMAIL="user@test.com"
TRAVELER_PASSWORD="1234567890"

echo -e "${BLUE}========== API Testing Script ==========${NC}\n"

# Function to login and get token
login() {
    local email=$1
    local password=$2
    
    echo -e "${YELLOW}Logging in as: $email${NC}"
    
    RESPONSE=$(curl -s -X POST "$BASE_URL/login" \
        -H "Content-Type: application/json" \
        -d "{
            \"email\": \"$email\",
            \"password\": \"$password\"
        }")
    
    TOKEN=$(echo $RESPONSE | grep -o '"token":"[^"]*' | cut -d'"' -f4)
    USER_ID=$(echo $RESPONSE | grep -o '"userId":[0-9]*' | cut -d':' -f2)
    
    if [ -z "$TOKEN" ]; then
        echo -e "${RED}Login failed!${NC}"
        echo "Response: $RESPONSE"
        return 1
    fi
    
    echo -e "${GREEN}Login successful!${NC}"
    echo -e "Token: ${BLUE}$TOKEN${NC}"
    echo -e "User ID: ${BLUE}$USER_ID${NC}\n"
}

# TRIPS API Tests

test_create_trip() {
    echo -e "${BLUE}=== Testing: Create Trip ===${NC}"
    
    if [ -z "$TOKEN" ]; then
        echo -e "${RED}No token available. Login first.${NC}"
        return 1
    fi
    
    RESPONSE=$(curl -s -X POST "$BASE_URL/trips" \
        -H "Authorization: Bearer $TOKEN" \
        -H "Content-Type: application/json" \
        -d '{
            "title": "Test Trip - Hanoi Discovery",
            "description": "Explore the beautiful streets of Hanoi",
            "duration": "2 days",
            "price": 250.00,
            "location": "Hanoi, Vietnam",
            "image_url": "assets/images/sunrise.png"
        }')
    
    TRIP_ID=$(echo $RESPONSE | grep -o '"id":[0-9]*' | head -1 | cut -d':' -f2)
    
    echo "Response:"
    echo $RESPONSE | jq '.' 2>/dev/null || echo $RESPONSE
    echo ""
    
    if [ -n "$TRIP_ID" ]; then
        echo -e "${GREEN}Trip created with ID: $TRIP_ID${NC}\n"
        echo $TRIP_ID
    else
        echo -e "${RED}Failed to create trip${NC}\n"
        return 1
    fi
}

test_get_trips() {
    echo -e "${BLUE}=== Testing: Get All Trips ===${NC}"
    
    RESPONSE=$(curl -s -X GET "$BASE_URL/trips" \
        -H "Content-Type: application/json")
    
    echo "Response:"
    echo $RESPONSE | jq '.' 2>/dev/null || echo $RESPONSE
    echo ""
}

test_get_trip_detail() {
    local trip_id=$1
    
    echo -e "${BLUE}=== Testing: Get Trip Detail (ID: $trip_id) ===${NC}"
    
    RESPONSE=$(curl -s -X GET "$BASE_URL/trips/$trip_id" \
        -H "Content-Type: application/json")
    
    echo "Response:"
    echo $RESPONSE | jq '.' 2>/dev/null || echo $RESPONSE
    echo ""
}

test_update_trip() {
    local trip_id=$1
    
    echo -e "${BLUE}=== Testing: Update Trip (ID: $trip_id) ===${NC}"
    
    if [ -z "$TOKEN" ]; then
        echo -e "${RED}No token available. Login first.${NC}"
        return 1
    fi
    
    RESPONSE=$(curl -s -X PUT "$BASE_URL/trips/$trip_id" \
        -H "Authorization: Bearer $TOKEN" \
        -H "Content-Type: application/json" \
        -d '{
            "title": "Updated: Hanoi Discovery Tour",
            "price": 300.00,
            "description": "Updated description with more details"
        }')
    
    echo "Response:"
    echo $RESPONSE | jq '.' 2>/dev/null || echo $RESPONSE
    echo ""
}

test_delete_trip() {
    local trip_id=$1
    
    echo -e "${BLUE}=== Testing: Delete Trip (ID: $trip_id) ===${NC}"
    
    if [ -z "$TOKEN" ]; then
        echo -e "${RED}No token available. Login first.${NC}"
        return 1
    fi
    
    RESPONSE=$(curl -s -X DELETE "$BASE_URL/trips/$trip_id" \
        -H "Authorization: Bearer $TOKEN")
    
    echo "Response:"
    echo $RESPONSE | jq '.' 2>/dev/null || echo $RESPONSE
    echo ""
}

test_get_guide_trips() {
    local guide_id=$1
    
    echo -e "${BLUE}=== Testing: Get Guide Trips (Guide ID: $guide_id) ===${NC}"
    
    RESPONSE=$(curl -s -X GET "$BASE_URL/trips/guide/$guide_id" \
        -H "Content-Type: application/json")
    
    echo "Response:"
    echo $RESPONSE | jq '.' 2>/dev/null || echo $RESPONSE
    echo ""
}

# NOTIFICATIONS API Tests

test_create_notification() {
    local user_id=$1
    
    echo -e "${BLUE}=== Testing: Create Notification ===${NC}"
    
    if [ -z "$TOKEN" ]; then
        echo -e "${RED}No token available. Login first.${NC}"
        return 1
    fi
    
    RESPONSE=$(curl -s -X POST "$BASE_URL/notifications" \
        -H "Authorization: Bearer $TOKEN" \
        -H "Content-Type: application/json" \
        -d "{
            \"user_id\": $user_id,
            \"type\": \"offer\",
            \"title\": \"New Offer Received\",
            \"message\": \"John Doe sent you an offer for Hanoi Discovery Tour\",
            \"related_trip_id\": 1
        }")
    
    NOTIF_ID=$(echo $RESPONSE | grep -o '"id":[0-9]*' | head -1 | cut -d':' -f2)
    
    echo "Response:"
    echo $RESPONSE | jq '.' 2>/dev/null || echo $RESPONSE
    echo ""
    
    if [ -n "$NOTIF_ID" ]; then
        echo -e "${GREEN}Notification created with ID: $NOTIF_ID${NC}\n"
        echo $NOTIF_ID
    fi
}

test_get_notifications() {
    local user_id=$1
    
    echo -e "${BLUE}=== Testing: Get Notifications (User ID: $user_id) ===${NC}"
    
    RESPONSE=$(curl -s -X GET "$BASE_URL/notifications/$user_id?limit=20" \
        -H "Content-Type: application/json")
    
    echo "Response:"
    echo $RESPONSE | jq '.' 2>/dev/null || echo $RESPONSE
    echo ""
}

test_mark_notification_read() {
    local notif_id=$1
    
    echo -e "${BLUE}=== Testing: Mark Notification as Read (ID: $notif_id) ===${NC}"
    
    if [ -z "$TOKEN" ]; then
        echo -e "${RED}No token available. Login first.${NC}"
        return 1
    fi
    
    RESPONSE=$(curl -s -X PUT "$BASE_URL/notifications/$notif_id/read" \
        -H "Authorization: Bearer $TOKEN")
    
    echo "Response:"
    echo $RESPONSE | jq '.' 2>/dev/null || echo $RESPONSE
    echo ""
}

test_delete_notification() {
    local notif_id=$1
    
    echo -e "${BLUE}=== Testing: Delete Notification (ID: $notif_id) ===${NC}"
    
    if [ -z "$TOKEN" ]; then
        echo -e "${RED}No token available. Login first.${NC}"
        return 1
    fi
    
    RESPONSE=$(curl -s -X DELETE "$BASE_URL/notifications/$notif_id" \
        -H "Authorization: Bearer $TOKEN")
    
    echo "Response:"
    echo $RESPONSE | jq '.' 2>/dev/null || echo $RESPONSE
    echo ""
}

# Main execution
echo -e "${YELLOW}Step 1: Login as Guide${NC}"
login "$GUIDE_EMAIL" "$GUIDE_PASSWORD"

echo -e "${YELLOW}Step 2: Create a new trip${NC}"
TRIP_ID=$(test_create_trip)
TRIP_ID=$(echo $TRIP_ID | tail -1)

if [ -n "$TRIP_ID" ] && [ "$TRIP_ID" -gt 0 ]; then
    echo -e "${YELLOW}Step 3: Get all trips${NC}"
    test_get_trips
    
    echo -e "${YELLOW}Step 4: Get trip detail${NC}"
    test_get_trip_detail "$TRIP_ID"
    
    echo -e "${YELLOW}Step 5: Update trip${NC}"
    test_update_trip "$TRIP_ID"
    
    echo -e "${YELLOW}Step 6: Get guide trips${NC}"
    test_get_guide_trips "2"
    
    echo -e "${YELLOW}Step 7: Create notification for traveler${NC}"
    NOTIF_ID=$(test_create_notification "1")
    NOTIF_ID=$(echo $NOTIF_ID | tail -1)
    
    if [ -n "$NOTIF_ID" ] && [ "$NOTIF_ID" -gt 0 ]; then
        echo -e "${YELLOW}Step 8: Get notifications${NC}"
        test_get_notifications "1"
        
        echo -e "${YELLOW}Step 9: Mark notification as read${NC}"
        test_mark_notification_read "$NOTIF_ID"
    fi
    
    echo -e "${YELLOW}Step 10: Delete trip${NC}"
    test_delete_trip "$TRIP_ID"
fi

echo -e "${BLUE}========== Test Complete ==========${NC}"
