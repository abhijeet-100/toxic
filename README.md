# Toxic Web - Full Stack Media Manager

A complete full-stack application with an admin panel for managing Mediafire links and a user-facing site with an ad-supported download system.

## Project Structure

```
Toxic Web/
├── server/           # Express.js backend
├── admin/            # React admin panel
└── user-site/        # React user-facing site
```

## Features

### Admin Panel
- Create and manage Mediafire links as posts
- Edit existing posts
- Delete posts
- Manage community settings (name, about section)
- Configure ad settings

### User Site
- Display posts in reverse chronological order (latest first)
- Community header with name and description
- About section
- Ad-supported download flow (configurable number of ads)
- Direct Mediafire link access

### Backend
- Express.js API server
- SQLite database
- RESTful endpoints for posts and settings management
- CORS enabled for frontend communication

## Installation & Setup

### Prerequisites
- Node.js (v14 or higher)
- npm or yarn

### 1. Backend Setup

```bash
cd server
npm install
npm start
```

The server runs on `http://localhost:5000`

### 2. Admin Panel Setup

```bash
cd admin
npm install
npm start
```

Runs on `http://localhost:3000`

### 3. User Site Setup

```bash
cd user-site
npm install
npm start
```

Runs on `http://localhost:3001` (or another port if 3000 is taken)

## API Endpoints

### Posts
- `GET /api/posts` - Get all posts
- `GET /api/posts/:id` - Get single post
- `POST /api/admin/create` - Create new post
- `PUT /api/admin/update/:id` - Update post
- `DELETE /api/admin/delete/:id` - Delete post

### Settings
- `GET /api/settings` - Get community settings
- `PUT /api/settings/update` - Update settings

## Database Schema

### Posts Table
```sql
CREATE TABLE posts (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  mediafire_link TEXT NOT NULL,
  title TEXT,
  description TEXT,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
)
```

### Settings Table
```sql
CREATE TABLE settings (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  community_name TEXT,
  about_text TEXT,
  ads_enabled INTEGER DEFAULT 1,
  ad_pages_count INTEGER DEFAULT 2,
  updated_at DATETIME DEFAULT CURRENT_TIMESTAMP
)
```

## Configuration

### Environment Variables (server/.env)
```
PORT=5000
NODE_ENV=development
```

### Admin Panel Features
1. **Create/Edit Posts** - Add Mediafire links with title and description
2. **View All Posts** - Browse and manage existing posts
3. **Community Settings** - Configure community name, about text, and ad settings

### User Site Features
1. **Posts Feed** - Latest posts displayed at the top
2. **Community Info** - Shows community name and about section
3. **Download Flow** - Multi-page ad system before final download
4. **Ad Configuration** - Admin can set number of ad pages (default: 2)

## How It Works

1. Admin adds a Mediafire link through the admin panel
2. The link is saved to the database as a new post
3. The user site automatically fetches and displays the new post
4. Users click "Get Download" to start the download flow
5. Users see configured number of ads (each with 5-second delay)
6. Final page directs to Mediafire link in new window

## Development

### Stack
- **Frontend**: React 18, CSS3
- **Backend**: Node.js, Express.js
- **Database**: SQLite3
- **API**: RESTful API with CORS

### Styling
- Responsive design (mobile-friendly)
- Modern cyan/neon gradient UI
- Smooth animations and transitions
- Dark theme with glass-morphism effects

## Admin Panel - Complete Control

### Dashboard Sections

#### 1. **Posts Management** (POSTS tab)
- **Create New Post**: Add Mediafire links with title and description
- **View Posts**: See all posts in reverse chronological order
- **Edit Post**: Update link, title, and description
- **Delete Post**: Remove unwanted posts
- All changes reflect immediately on the user site

#### 2. **Settings Panel** (ABOUT tab)
Complete control over the user site appearance and content:

**Header & Navigation Section:**
- **Site Title**: Customize the main header title (appears in cyan)
  - Default: "TOXIC PANEL ZONE"
- **Subtitle**: Set a subtitle under the main title
  - Example: "Premium Media Hub"

**Home Page Section:**
- **Home Title**: Welcome message title
- **Home Description**: Welcome message content (appears on HOME tab)

**About Page Section:**
- **About Community**: Full description for the About page
- Shown when users click "About Us" or visit the ABOUT tab
- Supports detailed community information

**Ad Settings Section:**
- **Enable Ads**: Toggle all ads on/off across the user site
- **Ad Pages Count**: Set number of ad pages in the download flow (1-10)
- Affects the multi-step ad-supported download process

### How It Works

1. **Admin makes changes** in the Settings panel
2. **Click "Save All Settings"** to update the database
3. **User site refreshes** automatically with new content
4. Changes include:
   - Header text and subtitle
   - Home page messaging
   - About page content
   - Ad placement and frequency

### API Endpoints Used by Admin

**Posts Management:**
- `POST /api/admin/create` - Create new post
- `PUT /api/admin/update/:id` - Update existing post
- `DELETE /api/admin/delete/:id` - Delete post

**Settings Management:**
- `GET /api/settings` - Fetch current settings
- `PUT /api/settings/update` - Update all settings
  - Accepts: community_name, about_text, header_subtitle, home_title, home_description, ads_enabled, ad_pages_count

### Theme Customization

The entire user site uses a **cyan/neon blue theme** with:
- Primary accent: `#00d4ff` (bright cyan)
- Secondary: `#0099ff` (bright blue)
- Dark background: `#0d1220`
- Text color: `#d4e3ff` (light blue-white)

All admin panel changes automatically apply to the user site without needing to restart servers.

## Deployment Notes

For production deployment:
1. Set `NODE_ENV=production`
2. Configure proper CORS origins
3. Use environment variables for sensitive data
4. Consider reverse proxy (nginx) for serving both frontend and backend
5. Use database backups and monitoring
6. Add authentication to admin panel before production

## Future Enhancements

- User authentication for admin panel
- Post categories/tags
- Advanced analytics
- Comment system
- Post scheduling
- Custom ad content variants
- Rate limiting
- Caching strategies
- Admin action logs

