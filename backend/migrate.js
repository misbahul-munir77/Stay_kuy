const mysql = require('mysql2/promise');
const fs = require('fs');
const path = require('path');
require('dotenv').config();

async function migrate() {
  const sqlPath = path.join(__dirname, 'staykuy_db.sql');
  if (!fs.existsSync(sqlPath)) {
    console.error(`Error: SQL file not found at ${sqlPath}`);
    process.exit(1);
  }

  const sql = fs.readFileSync(sqlPath, 'utf8');

  try {
    const connection = await mysql.createConnection({
      host: process.env.DB_HOST || 'localhost',
      user: process.env.DB_USER || 'root',
      password: process.env.DB_PASSWORD || '',
      multipleStatements: true
    });

    console.log('Connected to MySQL server.');

    console.log('Dropping database staykuy_db if exists...');
    await connection.query('DROP DATABASE IF EXISTS `staykuy_db`;');
    
    console.log('Executing staykuy_db.sql to perform clean migration...');
    await connection.query(sql);

    console.log('Database migrated successfully!');
    await connection.end();
    process.exit(0);
  } catch (err) {
    console.error('Migration failed:', err.message);
    process.exit(1);
  }
}

migrate();
