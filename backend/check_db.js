const mysql = require('mysql2/promise');
const fs = require('fs');
const path = require('path');
require('dotenv').config();

async function check() {
  console.log('Connecting with config:', {
    host: process.env.DB_HOST,
    user: process.env.DB_USER,
    password: process.env.DB_PASSWORD,
    database: process.env.DB_NAME
  });

  let connection;
  try {
    // Connect without database first to see if we can create it or if it exists
    connection = await mysql.createConnection({
      host: process.env.DB_HOST || 'localhost',
      user: process.env.DB_USER || 'root',
      password: process.env.DB_PASSWORD || '12345'
    });

    console.log('Successfully connected to MySQL server!');
    
    // Check databases
    const [databases] = await connection.query('SHOW DATABASES LIKE ?', [process.env.DB_NAME || 'lost_found_db']);
    if (databases.length === 0) {
      console.log(`Database ${process.env.DB_NAME} does not exist. Creating it...`);
      await connection.query(`CREATE DATABASE IF NOT EXISTS ${process.env.DB_NAME || 'lost_found_db'}`);
    } else {
      console.log(`Database ${process.env.DB_NAME} exists.`);
    }

    await connection.query(`USE ${process.env.DB_NAME || 'lost_found_db'}`);

    // Check tables
    const [tables] = await connection.query('SHOW TABLES');
    console.log('Current tables:', tables.map(r => Object.values(r)[0]));

    // Let's run the schema.sql to ensure everything is created and seeded!
    const schemaPath = path.join(__dirname, 'schema.sql');
    const schemaSql = fs.readFileSync(schemaPath, 'utf8');
    
    // Split by semicolon, but be careful with comments and formatting.
    // Clean SQL: remove single line comments starting with --
    const cleanSql = schemaSql
      .split('\n')
      .filter(line => !line.trim().startsWith('--'))
      .join('\n');

    // Split by semicolon
    const statements = cleanSql
      .split(';')
      .map(s => s.trim())
      .filter(s => s.length > 0);

    console.log(`Executing ${statements.length} statements from schema.sql...`);
    for (const statement of statements) {
      try {
        await connection.query(statement);
      } catch (err) {
        console.error('Error executing statement:', statement, '\nError:', err.message);
      }
    }
    console.log('Database initialization/verification complete!');
    
    // Query users and items to verify
    const [users] = await connection.query('SELECT * FROM users');
    const [items] = await connection.query('SELECT * FROM items');
    console.log(`Verified database: ${users.length} users, ${items.length} items exist.`);

  } catch (error) {
    console.error('Database check/init failed:', error);
  } finally {
    if (connection) {
      await connection.end();
    }
  }
}

check();
