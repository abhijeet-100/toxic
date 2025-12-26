# KeyAuth Admin Login System

## Overview
The admin panel now has a secure login system powered by KeyAuth. This prevents unauthorized access to the admin control panel.

## Setup Instructions

### 1. Create KeyAuth Account
- Go to https://keyauth.cc
- Sign up for a seller account
- Create a new application

### 2. Get Your Credentials
After creating an app in KeyAuth, you'll have:
- **App ID** (also called Seller Key)
- **Owner Email** (your account email)

### 3. Configure the Admin Login Page
When you visit the admin panel (`http://localhost:3000`):

1. You'll see the **KeyAuth Login** page
2. Click **KeyAuth Settings** button at the bottom
3. Enter:
   - Your **App ID** (from KeyAuth dashboard)
   - Your **Owner Email** (your KeyAuth account email)
4. Click **Save Settings** (settings are stored locally in your browser)

### 4. Add Users to KeyAuth
In your KeyAuth dashboard:
- Go to **Users** section
- Add usernames and passwords for admin access
- Each user can have different subscription levels/expiry dates

### 5. Login to Admin Panel
- Enter the username and password you created in KeyAuth
- Click **LOGIN**
- You'll be authenticated and can access the admin panel
- Your username appears in the top-right corner
- Click **LOGOUT** to log out

## Features
- ✓ Secure authentication via KeyAuth
- ✓ Token-based session management
- ✓ Local browser storage (tokens are stored securely)
- ✓ User info display (username in header)
- ✓ Easy logout
- ✓ Settings configuration via UI

## How It Works
1. **Frontend**: Collects credentials and sends to backend
2. **Backend**: Proxies request to KeyAuth API (`https://api.keyauth.cc/api/seller/`)
3. **Response**: If valid, generates token and stores user info
4. **Protection**: Admin panel locked behind login gate
5. **Session**: Token stored in localStorage, checked on app load

## Testing (Without KeyAuth Account)

If you want to test without setting up KeyAuth:

### Option 1: Mock Login (Development)
Modify `/server/routes/keyauth.js` temporarily:
```javascript
// Temporarily accept any credentials
if (username && password) {
  const token = Buffer.from(`${username}:${Date.now()}`).toString('base64');
  return res.json({
    success: true,
    token,
    user: { username, email: 'test@test.com' },
  });
}
```

### Option 2: Bypass (For Quick Testing)
Modify `/admin/src/App.js`:
```javascript
// Temporarily set authenticated
useEffect(() => {
  setIsAuthenticated(true); // Remove comment to bypass login
  setCurrentUser({ username: 'Admin' });
}, []);
```

## Troubleshooting

**"Connection error. Make sure backend server is running."**
- Ensure backend is running: `npm start` in `/server` folder
- Check that port 5000 is available

**"Login failed"**
- Double-check your KeyAuth username/password
- Verify App ID and Owner Email are correct
- Ensure the user exists in your KeyAuth dashboard

**Settings not saving**
- Check browser's localStorage is enabled
- Try clearing cache and reloading

## Security Notes
- Tokens are base64 encoded (for demo purposes)
- In production, use JWT with signatures
- Consider implementing HTTPS for production deployment
- Never expose your seller key in client-side code
- All API calls go through the backend server (CORS safe)

## API Reference

### POST `/api/keyauth/login`
Authenticates user with KeyAuth

**Request:**
```json
{
  "username": "admin_user",
  "password": "password123",
  "appId": "your_app_id",
  "ownerEmail": "your_email@example.com"
}
```

**Response (Success):**
```json
{
  "success": true,
  "token": "base64_encoded_token",
  "user": {
    "username": "admin_user",
    "email": "user@example.com",
    "subscriptions": [],
    "expires": "2025-12-31"
  }
}
```

**Response (Failure):**
```json
{
  "success": false,
  "message": "Login failed"
}
```

### POST `/api/keyauth/verify`
Verifies existing token

**Request:**
```json
{
  "token": "base64_encoded_token"
}
```

**Response:**
```json
{
  "success": true,
  "username": "admin_user"
}
```
