const express = require('express');
const cors = require('cors');
const mysql = require('mysql2/promise');
const admin = require('firebase-admin');
const fs = require('fs');
const path = require('path');
const midtransClient = require('midtrans-client');
require('dotenv').config();

const app = express();
const PORT = process.env.PORT || 3000;

// Initialize Midtrans Snap client
const midtransSnap = new midtransClient.Snap({
  isProduction: process.env.MIDTRANS_IS_PRODUCTION === 'true',
  serverKey: process.env.MIDTRANS_SERVER_KEY,
  clientKey: process.env.MIDTRANS_CLIENT_KEY
});

// Middleware
app.use(cors());
app.use(express.json());
app.use(express.static(path.join(__dirname, 'public')));

// Database connection pool
let pool;
async function connectDatabase() {
  try {
    // Connect without database first to ensure the database itself is created
    const tempConnection = await mysql.createConnection({
      host: process.env.DB_HOST || 'localhost',
      user: process.env.DB_USER || 'root',
      password: process.env.DB_PASSWORD || ''
    });

    await tempConnection.query(`CREATE DATABASE IF NOT EXISTS \`${process.env.DB_NAME || 'staykuy_db'}\`;`);
    await tempConnection.end();

    // Now initialize pool with the specific database
    pool = mysql.createPool({
      host: process.env.DB_HOST || 'localhost',
      user: process.env.DB_USER || 'root',
      password: process.env.DB_PASSWORD || '',
      database: process.env.DB_NAME || 'staykuy_db',
      waitForConnections: true,
      connectionLimit: 10,
      queueLimit: 0
    });

    console.log(`Connected to MySQL database: ${process.env.DB_NAME || 'staykuy_db'}`);
    await initializeTables();

    // Trigger initial automatic sync on boot
    syncFirebaseUsers().catch(err => {
      console.error('Failed initial Firebase user sync on boot:', err.message);
    });

    // Start periodic background synchronization every 10 minutes (600,000 ms)
    setInterval(() => {
      syncFirebaseUsers().catch(err => {
        console.error('Failed periodic Firebase user sync:', err.message);
      });
    }, 600000);
  } catch (err) {
    console.error('MySQL Connection Error:', err.message);
    console.error('Please ensure MySQL is running (e.g. Laragon/XAMPP) and credentials are correct.');
    process.exit(1);
  }
}

// Auto-initialize MySQL tables
async function initializeTables() {
  try {
    const usersTable = `
      CREATE TABLE IF NOT EXISTS users (
        uid VARCHAR(128) PRIMARY KEY,
        name VARCHAR(255) NOT NULL,
        username VARCHAR(255) NULL,
        email VARCHAR(255) NOT NULL UNIQUE,
        email_verified_at TIMESTAMP NULL DEFAULT NULL,
        password VARCHAR(255) NULL DEFAULT NULL,
        phone VARCHAR(50),
        gender VARCHAR(50) NULL,
        photo_url TEXT,
        provider VARCHAR(50) DEFAULT 'password',
        fcm_token TEXT,
        is_active BOOLEAN DEFAULT TRUE,
        is_blocked BOOLEAN DEFAULT FALSE,
        role VARCHAR(50) DEFAULT 'user',
        remember_token VARCHAR(100) DEFAULT NULL,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
      );
    `;

    const hotelsTable = `
      CREATE TABLE IF NOT EXISTS hotels (
        id VARCHAR(128) PRIMARY KEY,
        name VARCHAR(255) NOT NULL,
        location VARCHAR(255) NOT NULL,
        rating DOUBLE DEFAULT 4.0,
        price INT NOT NULL,
        image_url VARCHAR(255) NOT NULL,
        latitude DOUBLE DEFAULT 0.0,
        longitude DOUBLE DEFAULT 0.0,
        distance INT DEFAULT 1000,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
      );
    `;

    const hotelFeaturesTable = `
      CREATE TABLE IF NOT EXISTS hotel_features (
        hotel_id VARCHAR(128) PRIMARY KEY,
        aula INT DEFAULT 0,
        gym INT DEFAULT 0,
        spa INT DEFAULT 0,
        kolam INT DEFAULT 0,
        FOREIGN KEY (hotel_id) REFERENCES hotels(id) ON DELETE CASCADE
      );
    `;

    const bookingsTable = `
      CREATE TABLE IF NOT EXISTS bookings (
        id VARCHAR(128) PRIMARY KEY,
        user_id VARCHAR(128),
        hotel_id VARCHAR(128),
        title VARCHAR(255) NOT NULL,
        image VARCHAR(255) NOT NULL,
        location VARCHAR(255),
        room_type VARCHAR(255),
        guest_name VARCHAR(255),
        room_info VARCHAR(100),
        check_in VARCHAR(100),
        check_out VARCHAR(100),
        duration VARCHAR(50),
        price DOUBLE DEFAULT 0,
        tax DOUBLE DEFAULT 0,
        discount DOUBLE DEFAULT 0,
        total DOUBLE DEFAULT 0,
        status VARCHAR(50) DEFAULT 'Sukses',
        payment_method VARCHAR(100) DEFAULT 'Mandiri Virtual Account',
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        FOREIGN KEY (user_id) REFERENCES users(uid) ON DELETE SET NULL,
        FOREIGN KEY (hotel_id) REFERENCES hotels(id) ON DELETE SET NULL
      );
    `;

    const favoritesTable = `
      CREATE TABLE IF NOT EXISTS favorites (
        id INT AUTO_INCREMENT PRIMARY KEY,
        user_id VARCHAR(128) NOT NULL,
        hotel_id VARCHAR(128) NOT NULL,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        FOREIGN KEY (user_id) REFERENCES users(uid) ON DELETE CASCADE,
        FOREIGN KEY (hotel_id) REFERENCES hotels(id) ON DELETE CASCADE,
        UNIQUE KEY user_hotel_unique (user_id, hotel_id)
      );
    `;

    const reviewsTable = `
      CREATE TABLE IF NOT EXISTS reviews (
        id INT AUTO_INCREMENT PRIMARY KEY,
        booking_id VARCHAR(128) NOT NULL,
        user_id VARCHAR(128) NOT NULL,
        hotel_id VARCHAR(128) NOT NULL,
        rating DOUBLE NOT NULL,
        review_text TEXT NOT NULL,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        FOREIGN KEY (booking_id) REFERENCES bookings(id) ON DELETE CASCADE,
        FOREIGN KEY (user_id) REFERENCES users(uid) ON DELETE CASCADE,
        FOREIGN KEY (hotel_id) REFERENCES hotels(id) ON DELETE CASCADE
      );
    `;

    const notificationsTable = `
      CREATE TABLE IF NOT EXISTS notifications (
        id INT AUTO_INCREMENT PRIMARY KEY,
        user_id VARCHAR(128) NULL,
        title VARCHAR(255) NOT NULL,
        body TEXT NOT NULL,
        type VARCHAR(50) DEFAULT 'discount',
        is_read BOOLEAN DEFAULT FALSE,
        created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
        updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
        FOREIGN KEY (user_id) REFERENCES users(uid) ON DELETE CASCADE
      );
    `;

    await pool.query(usersTable);
    await pool.query(hotelsTable);
    await pool.query(hotelFeaturesTable);
    await pool.query(bookingsTable);
    await pool.query(favoritesTable);
    await pool.query(reviewsTable);
    await pool.query(notificationsTable);

    // Seeding hotels if empty
    const [hotelCount] = await pool.query('SELECT COUNT(*) as count FROM hotels');
    if (hotelCount[0].count === 0) {
      const seedHotels = `
        INSERT INTO hotels (id, name, location, rating, price, image_url, latitude, longitude, distance) VALUES
        ('exp1', 'StayKuy Tembung', 'Medan, Sumatera Utara', 4.8, 1800000, 'assets/images/hotel1.jpg', 3.5952, 98.6722, 400),
        ('exp2', 'StayKuy Margahayu', 'Bandung, Jawa Barat', 4.9, 2450000, 'assets/images/hotel1.jpg', -6.9175, 107.6191, 800),
        ('exp3', 'StayKuy Kute', 'Kuta, Bali', 4.9, 1900000, 'assets/images/hotel1.jpg', -8.4095, 115.1889, 150),
        ('exp4', 'StayKuy Lhokseumawe', 'Lhokseumawe, Aceh', 4.9, 1320000, 'assets/images/hotel1.jpg', 5.1801, 97.1507, 1200),
        ('exp5', 'StayKuy Marelan', 'Medan, Sumatera Utara', 4.7, 1700000, 'assets/images/hotel1.jpg', 3.6521, 98.6367, 600),
        ('exp6', 'StayKuy Kelapa Gading', 'Jakarta, DKI Jakarta', 4.8, 3500000, 'assets/images/hotel1.jpg', -6.1519, 106.9069, 300),
        ('pop1', 'StayKuy Tembung', 'Sabang', 4.9, 1500000, 'assets/images/hotel1.jpg', 3.5952, 98.6722, 400),
        ('pop2', 'StayKuy Marela', 'Marelan', 4.5, 1200000, 'assets/images/hotel1.jpg', 3.6521, 98.6367, 600),
        ('pop3', 'StayKuy Aceh', 'Aceh', 4.7, 1100000, 'assets/images/hotel1.jpg', 5.1801, 97.1507, 1200),
        ('nearby1', 'StayKuy Tembung', 'Medan Tembung', 4.6, 1500000, 'assets/images/hotel1.jpg', 3.5952, 98.6722, 400),
        ('nearby2', 'StayKuy Aceh', 'Banda Aceh', 4.4, 1000000, 'assets/images/hotel1.jpg', 5.5483, 95.3238, 1200),
        ('nearby3', 'StayKuy Belawan', 'Belawan', 4.2, 700000, 'assets/images/hotel1.jpg', 3.7845, 98.6901, 950),
        ('nearby4', 'StayKuy Marelan', 'Marelan', 4.1, 600000, 'assets/images/hotel1.jpg', 3.6521, 98.6367, 600)
      `;
      const seedFeatures = `
        INSERT INTO hotel_features (hotel_id, aula, gym, spa, kolam) VALUES
        ('exp1', 1, 0, 1, 1),
        ('exp2', 0, 1, 0, 1),
        ('exp3', 1, 1, 1, 2),
        ('exp4', 0, 0, 0, 0),
        ('exp5', 1, 1, 0, 0),
        ('exp6', 2, 2, 1, 1),
        ('pop1', 1, 0, 1, 1),
        ('pop2', 1, 1, 0, 0),
        ('pop3', 0, 0, 0, 0),
        ('nearby1', 1, 0, 1, 1),
        ('nearby2', 0, 0, 0, 0),
        ('nearby3', 0, 0, 1, 0),
        ('nearby4', 1, 1, 0, 0)
      `;
      await pool.query(seedHotels);
      await pool.query(seedFeatures);
      console.log('Hotel database and features seeded successfully.');
    }

    // Seeding users if empty
    const [userCount] = await pool.query('SELECT COUNT(*) as count FROM users');
    if (userCount[0].count === 0) {
      const seedUsers = `
        INSERT INTO users (uid, name, email, role, provider) VALUES
        ('admin123', 'Administrator StayKuy', 'admin@staykuy.com', 'admin', 'password'),
        ('operator123', 'Operator StayKuy', 'operator@staykuy.com', 'operator', 'password')
      `;
      await pool.query(seedUsers);
      console.log('User roles seeded successfully.');
    }

    console.log('Database tables verified/initialized successfully.');
  } catch (err) {
    console.error('Error initializing tables:', err.message);
  }
}

// Initialize Firebase Admin SDK if service account file exists
let firebaseApp = null;
const serviceAccountPath = process.env.FIREBASE_SERVICE_ACCOUNT_PATH || 'firebase-service-account.json';
const resolvedPath = path.resolve(__dirname, serviceAccountPath);

if (fs.existsSync(resolvedPath)) {
  try {
    const serviceAccount = require(resolvedPath);
    firebaseApp = admin.initializeApp({
      credential: admin.credential.cert(serviceAccount)
    });
    console.log('Firebase Admin SDK initialized successfully.');
  } catch (err) {
    console.error('Failed to initialize Firebase Admin SDK:', err.message);
  }
} else {
  console.warn(`Warning: Firebase service account key not found at ${resolvedPath}. Push notifications will run in mock/log mode.`);
}

// Function to automatically sync Firebase Auth and Firestore users to local MySQL
async function syncFirebaseUsers() {
  if (!firebaseApp) {
    console.log('[Sync] Firebase Admin SDK is not initialized. Skipping automatic user synchronization.');
    return;
  }

  console.log('[Sync] Automatic Firebase user synchronization started...');
  try {
    // 1. Fetch Firestore user profiles
    const firestoreUsers = {};
    try {
      const db = admin.firestore();
      const snapshot = await db.collection('users').get();
      snapshot.forEach(doc => {
        firestoreUsers[doc.id] = doc.data();
      });
      console.log(`[Sync] Fetched ${Object.keys(firestoreUsers).length} user profiles from Firestore.`);
    } catch (fsErr) {
      console.warn('[Sync] Failed to fetch user profiles from Firestore (checking rules/collections). Will rely on Firebase Auth data:', fsErr.message);
    }

    // 2. Fetch Firebase Auth users
    const authUsers = [];
    let nextPageToken;
    try {
      do {
        const listUsersResult = await admin.auth().listUsers(1000, nextPageToken);
        authUsers.push(...listUsersResult.users);
        nextPageToken = listUsersResult.pageToken;
      } while (nextPageToken);
      console.log(`[Sync] Fetched ${authUsers.length} users from Firebase Authentication.`);
    } catch (authErr) {
      console.error('[Sync] Failed to fetch users from Firebase Auth:', authErr.message);
      return; // If we can't list Auth users, abort sync
    }

    // Combine users. Keyed by uid.
    const combinedUsers = {};

    // First, populate from Firestore data
    for (const uid of Object.keys(firestoreUsers)) {
      const fsUser = firestoreUsers[uid];
      
      const parseDate = (val) => {
        if (!val) return new Date();
        if (typeof val.toDate === 'function') return val.toDate();
        return new Date(val);
      };

      combinedUsers[uid] = {
        uid: uid,
        name: fsUser.name || fsUser.username || 'User ' + uid.substring(0, 5),
        username: fsUser.username || null,
        email: fsUser.email || `${uid}@unknown.com`,
        email_verified_at: null,
        phone: fsUser.phone || null,
        gender: fsUser.gender || null,
        photo_url: fsUser.photoUrl || null,
        provider: fsUser.provider || 'password',
        is_active: fsUser.isActive !== false ? 1 : 0,
        is_blocked: fsUser.isBlocked === true ? 1 : 0,
        created_at: parseDate(fsUser.createdAt),
        updated_at: parseDate(fsUser.updatedAt)
      };
    }

    // Then, merge/overwrite with Auth records
    for (const authUser of authUsers) {
      const uid = authUser.uid;
      const provider = (authUser.providerData && authUser.providerData[0] && authUser.providerData[0].providerId) || 'password';
      const emailVerifiedAt = authUser.emailVerified ? new Date() : null;
      const createdAt = authUser.metadata && authUser.metadata.creationTime ? new Date(authUser.metadata.creationTime) : new Date();
      const lastLoginAt = authUser.metadata && authUser.metadata.lastSignInTime ? new Date(authUser.metadata.lastSignInTime) : new Date();

      if (combinedUsers[uid]) {
        const existing = combinedUsers[uid];
        existing.name = authUser.displayName || existing.name;
        existing.email = authUser.email || existing.email;
        existing.phone = authUser.phoneNumber || existing.phone;
        existing.photo_url = authUser.photoURL || existing.photo_url;
        existing.provider = provider !== 'password' ? provider : existing.provider;
        if (emailVerifiedAt) {
          existing.email_verified_at = emailVerifiedAt;
        }
        existing.created_at = createdAt || existing.created_at;
      } else {
        combinedUsers[uid] = {
          uid: uid,
          name: authUser.displayName || 'User ' + uid.substring(0, 5),
          username: null,
          email: authUser.email || `${uid}@unknown.com`,
          email_verified_at: emailVerifiedAt,
          phone: authUser.phoneNumber || null,
          gender: null,
          photo_url: authUser.photoURL || null,
          provider: provider,
          is_active: authUser.disabled ? 0 : 1,
          is_blocked: authUser.disabled ? 1 : 0,
          created_at: createdAt,
          updated_at: lastLoginAt
        };
      }
    }

    // 3. Upsert into MySQL
    let newCount = 0;
    let updatedCount = 0;

    for (const uid of Object.keys(combinedUsers)) {
      const user = combinedUsers[uid];
      const sql = `
        INSERT INTO users (
          uid, name, username, email, email_verified_at, 
          phone, gender, photo_url, provider, 
          is_active, is_blocked, created_at, updated_at
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
        ON DUPLICATE KEY UPDATE
          name = VALUES(name),
          username = COALESCE(VALUES(username), username),
          email = VALUES(email),
          email_verified_at = COALESCE(VALUES(email_verified_at), email_verified_at),
          phone = COALESCE(VALUES(phone), phone),
          gender = COALESCE(VALUES(gender), gender),
          photo_url = COALESCE(VALUES(photo_url), photo_url),
          provider = VALUES(provider),
          is_active = VALUES(is_active),
          is_blocked = VALUES(is_blocked),
          updated_at = VALUES(updated_at)
      `;

      const values = [
        user.uid,
        user.name,
        user.username,
        user.email,
        user.email_verified_at,
        user.phone,
        user.gender,
        user.photo_url,
        user.provider,
        user.is_active,
        user.is_blocked,
        user.created_at,
        user.updated_at
      ];

      const [result] = await pool.query(sql, values);
      if (result.affectedRows === 1) {
        newCount++;
      } else if (result.affectedRows === 2) {
        updatedCount++;
      }
    }

    console.log(`[Sync] Synchronization completed! Synced ${newCount} new users, updated ${updatedCount} profiles in MySQL.`);
  } catch (err) {
    console.error('[Sync] Error during Firebase to MySQL sync:', err.message);
  }
}


// ==========================================
// REST API ENDPOINTS
// ==========================================

// --- USERS ---

// Sync User (Registration or Google Sign-in Sync)
app.post('/api/users', async (req, res) => {
  const { uid, name, email, phone, photoUrl, provider, username, gender } = req.body;
  if (!uid || !name || !email) {
    return res.status(400).json({ error: 'Missing required user fields' });
  }

  try {
    const sql = `
      INSERT INTO users (uid, name, email, phone, photo_url, provider, username, gender) 
      VALUES (?, ?, ?, ?, ?, ?, ?, ?)
      ON DUPLICATE KEY UPDATE 
        name = VALUES(name),
        phone = COALESCE(VALUES(phone), phone),
        photo_url = COALESCE(VALUES(photo_url), photo_url),
        provider = VALUES(provider),
        username = COALESCE(VALUES(username), username),
        gender = COALESCE(VALUES(gender), gender),
        updated_at = CURRENT_TIMESTAMP
    `;
    await pool.query(sql, [
      uid, 
      name, 
      email, 
      phone || null, 
      photoUrl || null, 
      provider || 'password',
      username || null,
      gender || null
    ]);
    
    // Fetch updated user to return
    const [rows] = await pool.query('SELECT * FROM users WHERE uid = ?', [uid]);
    res.status(200).json(rows[0]);
  } catch (err) {
    console.error('Error syncing user:', err.message);
    res.status(500).json({ error: 'Failed to sync user data to MySQL' });
  }
});

// Upload Avatar (Base64 JPG Upload)
app.post('/api/users/:uid/avatar', async (req, res) => {
  const { uid } = req.params;
  const { avatar } = req.body; // Expect base64-encoded image string

  if (!avatar) {
    return res.status(400).json({ error: 'Missing avatar data' });
  }

  try {
    // Ensure uploads directory exists
    const uploadsDir = path.join(__dirname, 'public', 'uploads', 'avatars');
    if (!fs.existsSync(uploadsDir)) {
      fs.mkdirSync(uploadsDir, { recursive: true });
    }

    // Strip metadata prefix if present (e.g. data:image/jpeg;base64,)
    const base64Data = avatar.replace(/^data:image\/\w+;base64,/, "");
    const buffer = Buffer.from(base64Data, 'base64');

    // Generate path and write file
    const fileName = `${uid}-${Date.now()}.jpg`;
    const filePath = path.join(uploadsDir, fileName);
    fs.writeFileSync(filePath, buffer);

    const relativeUrl = `/uploads/avatars/${fileName}`;

    // Update in MySQL
    await pool.query('UPDATE users SET photo_url = ? WHERE uid = ?', [relativeUrl, uid]);

    res.status(200).json({ 
      success: true, 
      photoUrl: relativeUrl 
    });
  } catch (err) {
    console.error('Error saving avatar:', err.message);
    res.status(500).json({ error: 'Failed to save avatar image file' });
  }
});

// Update FCM Token
app.post('/api/users/:uid/fcm', async (req, res) => {
  const { uid } = req.params;
  const { token } = req.body;
  if (!token) {
    return res.status(400).json({ error: 'FCM token required' });
  }

  try {
    await pool.query('UPDATE users SET fcm_token = ? WHERE uid = ?', [token, uid]);
    res.status(200).json({ success: true, message: 'FCM token updated successfully' });
  } catch (err) {
    console.error('Error updating FCM token:', err.message);
    res.status(500).json({ error: 'Failed to update FCM token' });
  }
});

// Get Single User (for login status checks)
app.get('/api/users/:uid', async (req, res) => {
  const { uid } = req.params;
  try {
    const [rows] = await pool.query('SELECT * FROM users WHERE uid = ?', [uid]);
    if (rows.length === 0) {
      return res.status(404).json({ error: 'User not found in MySQL' });
    }
    res.status(200).json(rows[0]);
  } catch (err) {
    console.error('Error fetching user status:', err.message);
    res.status(500).json({ error: 'Failed to fetch user data' });
  }
});

// Get List of Users (for Admin Panel)
app.get('/api/users', async (req, res) => {
  try {
    const [rows] = await pool.query('SELECT * FROM users ORDER BY created_at DESC');
    res.status(200).json(rows);
  } catch (err) {
    console.error('Error fetching users:', err.message);
    res.status(500).json({ error: 'Failed to fetch users list' });
  }
});

// Update User Block/Active Status
app.put('/api/users/:uid/status', async (req, res) => {
  const { uid } = req.params;
  const { isBlocked } = req.body;
  if (isBlocked === undefined) {
    return res.status(400).json({ error: 'isBlocked status required' });
  }

  try {
    const isActive = !isBlocked;
    await pool.query('UPDATE users SET is_blocked = ?, is_active = ? WHERE uid = ?', [isBlocked, isActive, uid]);
    res.status(200).json({ success: true, message: 'User status updated successfully' });
  } catch (err) {
    console.error('Error updating user status:', err.message);
    res.status(500).json({ error: 'Failed to update user status' });
  }
});

// --- HOTELS ---

// Get Hotels with dynamic filtering and joins
app.get('/api/hotels', async (req, res) => {
  const { search, distance, minPrice, maxPrice, aula, gym, spa, kolam } = req.query;

  try {
    let sql = `
      SELECT h.*, 
             COALESCE(hf.aula, 0) as aula, 
             COALESCE(hf.gym, 0) as gym, 
             COALESCE(hf.spa, 0) as spa, 
             COALESCE(hf.kolam, 0) as kolam
      FROM hotels h
      LEFT JOIN hotel_features hf ON h.id = hf.hotel_id
      WHERE 1=1
    `;
    const params = [];

    if (search) {
      sql += " AND LOWER(h.name) LIKE ?";
      params.push(`%${search.toLowerCase()}%`);
    }

    if (distance) {
      sql += " AND h.distance <= ?";
      params.push(Number(distance));
    }

    if (minPrice) {
      sql += " AND h.price >= ?";
      params.push(Number(minPrice));
    }

    if (maxPrice) {
      sql += " AND h.price <= ?";
      params.push(Number(maxPrice));
    }

    if (aula) {
      sql += " AND COALESCE(hf.aula, 0) >= ?";
      params.push(Number(aula));
    }

    if (gym) {
      sql += " AND COALESCE(hf.gym, 0) >= ?";
      params.push(Number(gym));
    }

    if (spa) {
      sql += " AND COALESCE(hf.spa, 0) >= ?";
      params.push(Number(spa));
    }

    if (kolam) {
      sql += " AND COALESCE(hf.kolam, 0) >= ?";
      params.push(Number(kolam));
    }

    const [rows] = await pool.query(sql, params);
    res.status(200).json(rows);
  } catch (err) {
    console.error('Error fetching hotels:', err.message);
    res.status(500).json({ error: 'Failed to fetch hotels list' });
  }
});

// --- BOOKINGS ---

// Create Booking (Transaction Input)
app.post('/api/bookings', async (req, res) => {
  const {
    id, user_id, title, image, location, room_type, guest_name,
    room_info, check_in, check_out, duration, price, tax, discount, total, status, payment_method
  } = req.body;

  if (!id || !title || !image || !total) {
    return res.status(400).json({ error: 'Missing required booking fields' });
  }

  try {
    const sql = `
      INSERT INTO bookings (
        id, user_id, title, image, location, room_type, guest_name,
        room_info, check_in, check_out, duration, price, tax, discount, total, status, payment_method
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    `;
    await pool.query(sql, [
      id, user_id || null, title, image, location || null, room_type || null, guest_name || null,
      room_info || null, check_in || null, check_out || null, duration || null,
      price || 0, tax || 0, discount || 0, total, status || 'Sukses', payment_method || 'Mandiri Virtual Account'
    ]);

    res.status(201).json({ success: true, message: 'Booking transaction saved to MySQL' });
  } catch (err) {
    console.error('Error saving booking:', err.message);
    res.status(500).json({ error: 'Failed to save transaction data' });
  }
});

// Get Bookings (All for Admin, or filtered by user_id for mobile)
app.get('/api/bookings', async (req, res) => {
  const { userId } = req.query;
  try {
    let sql = 'SELECT * FROM bookings';
    const params = [];
    if (userId) {
      sql += ' WHERE user_id = ?';
      params.push(userId);
    }
    sql += ' ORDER BY created_at DESC';

    const [rows] = await pool.query(sql, params);
    res.status(200).json(rows);
  } catch (err) {
    console.error('Error fetching bookings:', err.message);
    res.status(500).json({ error: 'Failed to fetch transaction data' });
  }
});

// Update Booking/Payment Status (Admin Action)
app.put('/api/bookings/:id/status', async (req, res) => {
  const { id } = req.params;
  const { status } = req.body;
  if (!status) {
    return res.status(400).json({ error: 'Status is required' });
  }

  try {
    await pool.query('UPDATE bookings SET status = ? WHERE id = ?', [status, id]);
    res.status(200).json({ success: true, message: 'Booking status updated successfully' });
  } catch (err) {
    console.error('Error updating booking status:', err.message);
    res.status(500).json({ error: 'Failed to update booking status' });
  }
});

// Get Booking Receipt HTML (For printing/saving as PDF)
app.get('/api/bookings/:id/receipt', async (req, res) => {
  const { id } = req.params;
  try {
    const [rows] = await pool.query('SELECT * FROM bookings WHERE id = ?', [id]);
    if (rows.length === 0) {
      return res.status(404).send('<h1>Struk tidak ditemukan</h1>');
    }
    const booking = rows[0];

    const formatRupiah = (number) => {
      return new Intl.NumberFormat('id-ID', { style: 'currency', currency: 'IDR', maximumFractionDigits: 0 }).format(number);
    };

    const formatDate = (dateStr) => {
      if (!dateStr) return '-';
      try {
        const date = new Date(dateStr);
        if (isNaN(date.getTime())) return dateStr;
        return date.toLocaleDateString('id-ID', { day: 'numeric', month: 'long', year: 'numeric' });
      } catch (_) {
        return dateStr;
      }
    };

    const htmlContent = `
<!DOCTYPE html>
<html lang="id">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>E-Receipt StayKuy - ${booking.id}</title>
  <style>
    body {
      font-family: 'Segoe UI', Roboto, Helvetica, Arial, sans-serif;
      margin: 0;
      padding: 20px;
      background-color: #f5f7fa;
      color: #333;
    }
    .receipt-container {
      max-width: 600px;
      margin: 0 auto;
      background-color: #ffffff;
      border-radius: 16px;
      box-shadow: 0 4px 20px rgba(0, 0, 0, 0.08);
      padding: 30px;
      box-sizing: border-box;
      border: 1px solid #eef2f6;
    }
    .header {
      text-align: center;
      margin-bottom: 30px;
      border-bottom: 2px dashed #e2e8f0;
      padding-bottom: 20px;
    }
    .logo {
      font-size: 28px;
      font-weight: 800;
      color: #009BEB;
      margin: 0;
      letter-spacing: 0.5px;
    }
    .subtitle {
      font-size: 14px;
      color: #718096;
      margin: 5px 0 0 0;
    }
    .section-title {
      font-size: 14px;
      font-weight: 700;
      text-transform: uppercase;
      color: #718096;
      margin-bottom: 12px;
      letter-spacing: 0.5px;
    }
    .info-grid {
      display: grid;
      grid-template-columns: 1fr 1fr;
      gap: 16px;
      margin-bottom: 24px;
    }
    .info-item label {
      display: block;
      font-size: 12px;
      color: #a0aec0;
      margin-bottom: 4px;
    }
    .info-item span {
      font-size: 14px;
      font-weight: 600;
      color: #2d3748;
    }
    .hotel-card {
      background-color: #f7fafc;
      border-radius: 12px;
      padding: 16px;
      margin-bottom: 24px;
      border: 1px solid #edf2f7;
    }
    .hotel-title {
      font-size: 16px;
      font-weight: 700;
      color: #2d3748;
      margin: 0 0 6px 0;
    }
    .hotel-desc {
      font-size: 13px;
      color: #718096;
      margin: 0 0 4px 0;
    }
    .divider {
      height: 1px;
      background-color: #edf2f7;
      margin: 20px 0;
    }
    .price-row {
      display: flex;
      justify-content: space-between;
      margin-bottom: 10px;
      font-size: 14px;
      color: #4a5568;
    }
    .price-row.total {
      font-size: 18px;
      font-weight: 800;
      color: #1a202c;
      margin-top: 15px;
      border-top: 1px solid #e2e8f0;
      padding-top: 15px;
    }
    .discount {
      color: #48bb78;
    }
    .status-badge {
      display: inline-block;
      padding: 6px 12px;
      border-radius: 20px;
      font-size: 12px;
      font-weight: 700;
      background-color: #e6fffa;
      color: #319795;
      text-transform: uppercase;
    }
    .status-badge.failed {
      background-color: #fff5f5;
      color: #e53e3e;
    }
    .barcode-container {
      text-align: center;
      margin-top: 35px;
      padding-top: 25px;
      border-top: 2px dashed #e2e8f0;
    }
    .footer-note {
      font-size: 12px;
      color: #a0aec0;
      text-align: center;
      margin-top: 10px;
    }
    .actions {
      display: flex;
      justify-content: center;
      gap: 15px;
      margin-top: 30px;
      max-width: 600px;
      margin-left: auto;
      margin-right: auto;
    }
    .btn {
      padding: 12px 24px;
      border-radius: 12px;
      font-size: 14px;
      font-weight: 700;
      cursor: pointer;
      border: none;
      transition: all 0.2s ease;
      text-decoration: none;
      display: inline-flex;
      align-items: center;
      justify-content: center;
    }
    .btn-primary {
      background-color: #009BEB;
      color: white;
      box-shadow: 0 4px 12px rgba(0, 155, 235, 0.2);
    }
    .btn-primary:hover {
      background-color: #0082c7;
    }
    .btn-secondary {
      background-color: #edf2f7;
      color: #4a5568;
    }
    .btn-secondary:hover {
      background-color: #e2e8f0;
    }
    @media print {
      body {
        background-color: white;
        padding: 0;
      }
      .receipt-container {
        box-shadow: none;
        border: none;
        padding: 0;
      }
      .actions {
        display: none;
      }
    }
  </style>
</head>
<body>
  <div class="receipt-container">
    <div class="header">
      <h1 class="logo">StayKuy</h1>
      <p class="subtitle">Bukti Pemesanan Resmi (E-Receipt)</p>
    </div>

    <div class="section-title">Detail Transaksi</div>
    <div class="info-grid">
      <div class="info-item">
        <label>ID Transaksi</label>
        <span>${booking.id}</span>
      </div>
      <div class="info-item">
        <label>Tanggal Pembelian</label>
        <span>${formatDate(booking.created_at)}</span>
      </div>
      <div class="info-item">
        <label>Status Pembayaran</label>
        <div>
          <span class="status-badge ${booking.status === 'Sukses' ? 'success' : 'failed'}">
            ${booking.status}
          </span>
        </div>
      </div>
      <div class="info-item">
        <label>Metode Pembayaran</label>
        <span>${booking.payment_method}</span>
      </div>
    </div>

    <div class="hotel-card">
      <h3 class="hotel-title">${booking.title}</h3>
      <p class="hotel-desc">${booking.location || '-'}</p>
      <div class="divider" style="margin: 10px 0;"></div>
      <div style="display: grid; grid-template-columns: 1fr 1fr; gap: 10px; font-size: 13px;">
        <div><strong>Tipe Kamar:</strong> ${booking.room_type || '-'}</div>
        <div><strong>Kamar & Tamu:</strong> ${booking.room_info || '-'}</div>
        <div><strong>Check-in:</strong> ${formatDate(booking.check_in)}</div>
        <div><strong>Check-out:</strong> ${formatDate(booking.check_out)}</div>
        <div><strong>Durasi:</strong> ${booking.duration || '-'}</div>
        <div><strong>Nama Tamu:</strong> ${booking.guest_name || '-'}</div>
      </div>
    </div>

    <div class="section-title">Rincian Biaya</div>
    <div class="price-row">
      <span>Harga Kamar (${booking.duration || '1 Malam'})</span>
      <span>${formatRupiah(booking.price)}</span>
    </div>
    <div class="price-row">
      <span>Pajak PPN (11%)</span>
      <span>${formatRupiah(booking.tax)}</span>
    </div>
    ${booking.discount > 0 ? `
    <div class="price-row">
      <span>Diskon</span>
      <span class="discount">-${formatRupiah(booking.discount)}</span>
    </div>
    ` : ''}
    <div class="price-row total">
      <span>Total Bayar</span>
      <span>${formatRupiah(booking.total)}</span>
    </div>

    <div class="barcode-container">
      <div style="display: flex; justify-content: center; height: 50px; margin-bottom: 8px;">
        ${Array.from({ length: 40 }).map((_, i) => `
          <div style="width: \${i % 3 === 0 ? '3px' : '1px'}; background-color: black; margin: 0 1px; height: 100%;"></div>
        `).join('')}
      </div>
      <span style="font-family: monospace; font-size: 12px; color: #718096;">\${booking.id}</span>
      <p class="footer-note">Tunjukkan e-receipt ini saat melakukan check-in di hotel.</p>
    </div>
  </div>

  <div class="actions">
    <button class="btn btn-primary" onclick="window.print()">Cetak / Simpan PDF</button>
    <button class="btn btn-secondary" onclick="window.close()">Tutup</button>
  </div>
</body>
</html>
    `;
    res.setHeader('Content-Type', 'text/html');
    res.send(htmlContent);
  } catch (err) {
    console.error('Error serving receipt:', err.message);
    res.status(500).send('<h1>Gagal memuat receipt</h1>');
  }
});

// --- MIDTRANS PAYMENTS ---

// Initiate a Payment Transaction via Midtrans Snap API
app.post('/api/payments/charge', async (req, res) => {
  const {
    id, user_id, title, image, location, room_type, guest_name,
    room_info, check_in, check_out, duration, price, tax, discount, total, payment_method, user_email, user_name
  } = req.body;

  if (!id || !title || !total) {
    return res.status(400).json({ error: 'Missing required transaction details' });
  }

  try {
    // 1. Auto-create/sync user in MySQL users table if they don't exist
    // This prevents foreign key constraint failures (e.g. if Firestore sync was skipped)
    if (user_id) {
      const [userRows] = await pool.query('SELECT uid FROM users WHERE uid = ?', [user_id]);
      if (userRows.length === 0) {
        console.log(`User ${user_id} not found in MySQL. Auto-syncing stub profile.`);
        const syncUserSql = `
          INSERT INTO users (uid, name, email, provider) 
          VALUES (?, ?, ?, 'google/firebase')
          ON DUPLICATE KEY UPDATE name = VALUES(name), email = VALUES(email)
        `;
        await pool.query(syncUserSql, [
          user_id,
          user_name || guest_name || 'StayKuy Guest',
          user_email || `${user_id}@example.com`
        ]);
      }
    }

    // 2. Insert/update booking with status 'Menunggu Pembayaran'
    const insertSql = `
      INSERT INTO bookings (
        id, user_id, title, image, location, room_type, guest_name,
        room_info, check_in, check_out, duration, price, tax, discount, total, status, payment_method
      ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, 'Menunggu Pembayaran', ?)
      ON DUPLICATE KEY UPDATE status = 'Menunggu Pembayaran', payment_method = VALUES(payment_method)
    `;
    
    await pool.query(insertSql, [
      id, user_id || null, title, image, location || null, room_type || null, guest_name || null,
      room_info || null, check_in || null, check_out || null, duration || null,
      price || 0, tax || 0, discount || 0, total, payment_method || 'Midtrans Snap'
    ]);

    // 3. Build parameter for Midtrans Snap API (explicitly enabling DANA and other e-wallets)
    const parameter = {
      transaction_details: {
        order_id: id,
        gross_amount: Math.round(total)
      },
      item_details: [
        {
          id: room_type ? room_type.substring(0, 50) : 'HotelRoom',
          price: Math.round(total),
          quantity: 1,
          name: title.substring(0, 50)
        }
      ],
      customer_details: {
        first_name: guest_name || user_name || 'Guest',
        email: user_email || 'guest@example.com'
      },
      enabled_payments: [
        "credit_card",
        "gopay",
        "shopeepay",
        "dana",
        "qris",
        "bca_va",
        "bni_va",
        "bri_va",
        "cimb_va",
        "indomaret",
        "alfamart"
      ]
    };

    // Determine callback URL base (prefer NGROK_URL env, fallback to dynamic request host)
    let callbackUrlBase = process.env.NGROK_URL;
    if (!callbackUrlBase && req.headers.host) {
      const protocol = req.headers['x-forwarded-proto'] || req.protocol || 'http';
      callbackUrlBase = `${protocol}://${req.headers.host}`;
    }

    if (callbackUrlBase) {
      parameter.callbacks = {
        notification_url: `${callbackUrlBase.replace(/\/$/, '')}/api/payments/notification`
      };
      console.log(`Setting Midtrans notification URL dynamically: ${parameter.callbacks.notification_url}`);
    }

    // 4. Request transaction Snap token from Midtrans
    const transaction = await midtransSnap.createTransaction(parameter);
    
    res.status(200).json({
      success: true,
      token: transaction.token,
      redirect_url: transaction.redirect_url
    });
  } catch (err) {
    console.error('Error creating Midtrans transaction:', err.message);
    res.status(500).json({ error: 'Failed to initiate payment transaction' });
  }
});

// Check/Sync payment status from Midtrans directly
app.get('/api/payments/status/:orderId', async (req, res) => {
  const { orderId } = req.params;
  try {
    // Fetch transaction status directly from Midtrans Snap client
    const statusResponse = await midtransSnap.transaction.status(orderId);
    
    const transactionStatus = statusResponse.transaction_status;
    const fraudStatus = statusResponse.fraud_status;
    const paymentType = statusResponse.payment_type;
    
    let dbStatus = 'Menunggu Pembayaran';

    if (transactionStatus === 'capture') {
      if (fraudStatus === 'challenge') {
        dbStatus = 'Challenge';
      } else if (fraudStatus === 'accept') {
        dbStatus = 'Sukses';
      }
    } else if (transactionStatus === 'settlement') {
      dbStatus = 'Sukses';
    } else if (transactionStatus === 'cancel' || transactionStatus === 'deny' || transactionStatus === 'expire') {
      dbStatus = 'Batal';
    } else if (transactionStatus === 'pending') {
      dbStatus = 'Menunggu Pembayaran';
    }

    // Update booking status and payment method type in local MySQL
    const paymentMethodName = paymentType ? `${paymentType.toUpperCase()} (Midtrans)` : 'Midtrans Snap';
    await pool.query('UPDATE bookings SET status = ?, payment_method = ? WHERE id = ?', [dbStatus, paymentMethodName, orderId]);

    res.status(200).json({
      success: true,
      transactionStatus,
      fraudStatus,
      bookingStatus: dbStatus,
      paymentMethod: paymentMethodName
    });
  } catch (err) {
    console.error('Error checking Midtrans payment status:', err.message);
    
    // Fallback: Retrieve status from local DB if Midtrans returns error (like not found)
    try {
      const [rows] = await pool.query('SELECT status, payment_method FROM bookings WHERE id = ?', [orderId]);
      if (rows.length > 0) {
        return res.status(200).json({
          success: true,
          bookingStatus: rows[0].status,
          paymentMethod: rows[0].payment_method,
          message: 'Retrieved from local database fallback'
        });
      }
    } catch (_) {}
    
    res.status(500).json({ error: 'Failed to retrieve payment status' });
  }
});

// Webhook Handler for Midtrans payment notifications
app.post('/api/payments/notification', async (req, res) => {
  try {
    const notificationPayload = req.body;
    
    // Process notification helper (verifies signature)
    const statusResponse = await midtransSnap.transaction.notification(notificationPayload);
    
    const orderId = statusResponse.order_id;
    const transactionStatus = statusResponse.transaction_status;
    const fraudStatus = statusResponse.fraud_status;
    const paymentType = statusResponse.payment_type;
    
    let dbStatus = 'Menunggu Pembayaran';

    if (transactionStatus === 'capture') {
      if (fraudStatus === 'challenge') {
        dbStatus = 'Challenge';
      } else if (fraudStatus === 'accept') {
        dbStatus = 'Sukses';
      }
    } else if (transactionStatus === 'settlement') {
      dbStatus = 'Sukses';
    } else if (transactionStatus === 'cancel' || transactionStatus === 'deny' || transactionStatus === 'expire') {
      dbStatus = 'Batal';
    } else if (transactionStatus === 'pending') {
      dbStatus = 'Menunggu Pembayaran';
    }

    // Update local MySQL bookings database and set exact payment method type
    const paymentMethodName = paymentType ? `${paymentType.toUpperCase()} (Midtrans)` : 'Midtrans Snap';
    await pool.query('UPDATE bookings SET status = ?, payment_method = ? WHERE id = ?', [dbStatus, paymentMethodName, orderId]);

    // Log notification history
    await pool.query(
      'INSERT INTO notifications (user_id, title, body, type) VALUES (?, ?, ?, ?)',
      ['system', `Status Pembayaran: ${orderId}`, `Transaksi ${orderId} telah diperbarui ke status: ${dbStatus} via ${paymentMethodName}.`, 'payment']
    );

    res.status(200).json({ success: true, message: 'Notification processed' });
  } catch (err) {
    console.error('Error handling Midtrans webhook notification:', err.message);
    res.status(500).json({ error: 'Webhook processing failed' });
  }
});


// --- PUSH NOTIFICATIONS ---

// Send Push Notification (to a specific user or all users)
app.post('/api/notifications', async (req, res) => {
  const { userId, title, body, type, skipFcm } = req.body; // userId can be 'all' or specific uid
  if (!title || !body) {
    return res.status(400).json({ error: 'Notification title and body required' });
  }

  try {
    // 1. Write notification history to MySQL
    const sql = 'INSERT INTO notifications (user_id, title, body, type) VALUES (?, ?, ?, ?)';
    await pool.query(sql, [userId || 'all', title, body, type || 'discount']);

    // If skipFcm is true, we only save to the database and skip sending the FCM notification
    if (skipFcm === true || skipFcm === 'true') {
      return res.status(200).json({
        success: true,
        message: 'Notification saved to MySQL (FCM dispatch skipped)',
        databaseSaved: true
      });
    }

    // 2. Determine target FCM tokens
    let tokens = [];
    if (userId && userId !== 'all') {
      const [rows] = await pool.query('SELECT fcm_token FROM users WHERE uid = ? AND fcm_token IS NOT NULL', [userId]);
      if (rows.length > 0 && rows[0].fcm_token) {
        tokens.push(rows[0].fcm_token);
      }
    } else {
      // Send to all active users with FCM tokens
      const [rows] = await pool.query('SELECT fcm_token FROM users WHERE is_active = 1 AND fcm_token IS NOT NULL');
      tokens = rows.map(r => r.fcm_token).filter(t => t !== '');
    }

    // 3. Dispatch notifications via Firebase Admin SDK (if initialized)
    let fcmResult = 'Mock Mode (No FCM key provided)';
    if (firebaseApp && tokens.length > 0) {
      const messagePayload = {
        notification: { title, body },
        data: { type: type || 'discount' }
      };

      if (tokens.length === 1) {
        messagePayload.token = tokens[0];
        await admin.messaging().send(messagePayload);
        fcmResult = 'Sent to 1 device successfully';
      } else {
        messagePayload.tokens = tokens;
        const response = await admin.messaging().sendEachForMulticast(messagePayload);
        fcmResult = `Sent successfully to ${response.successCount} devices (failed: ${response.failureCount})`;
      }
    } else if (tokens.length === 0) {
      fcmResult = 'No registered FCM tokens found in database to receive notifications';
    }

    res.status(200).json({
      success: true,
      message: 'Notification processed',
      databaseSaved: true,
      fcmStatus: fcmResult
    });
  } catch (err) {
    console.error('Error processing notification:', err.message);
    res.status(500).json({ error: 'Failed to process push notification' });
  }
});

// Get Notifications Log
app.get('/api/notifications', async (req, res) => {
  try {
    const [rows] = await pool.query('SELECT * FROM notifications ORDER BY sent_at DESC');
    res.status(200).json(rows);
  } catch (err) {
    console.error('Error fetching notifications:', err.message);
    res.status(500).json({ error: 'Failed to fetch notifications history' });
  }
});

// --- ADMIN STATISTICS ---
app.get('/api/stats', async (req, res) => {
  try {
    // 1. Total revenue (completed/successful bookings)
    const [revenueRow] = await pool.query("SELECT SUM(total) as revenue FROM bookings WHERE status = 'Sukses'");
    const totalRevenue = revenueRow[0].revenue || 0;

    // 2. Total bookings count
    const [bookingsRow] = await pool.query("SELECT COUNT(*) as count FROM bookings");
    const totalBookings = bookingsRow[0].count || 0;

    // 3. Total active users count
    const [usersRow] = await pool.query("SELECT COUNT(*) as count FROM users WHERE is_active = 1");
    const activeUsers = usersRow[0].count || 0;

    // 4. Pending bookings count
    const [pendingRow] = await pool.query("SELECT COUNT(*) as count FROM bookings WHERE status = 'Pending' OR status = 'Menunggu Pembayaran'");
    const pendingBookings = pendingRow[0].count || 0;

    res.status(200).json({
      totalRevenue,
      totalBookings,
      activeUsers,
      pendingBookings
    });
  } catch (err) {
    console.error('Error fetching dashboard statistics:', err.message);
    res.status(500).json({ error: 'Failed to compile stats' });
  }
});

// Start listening
app.listen(PORT, async () => {
  await connectDatabase();
  console.log(`StayKuy Backend server running on http://localhost:${PORT}`);
});
