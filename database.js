const sqlite3 = require('sqlite3').verbose();
const path = require('path');

const dbPath = path.resolve(__dirname, 'bielmenu.db');

const db = new sqlite3.Database(dbPath, (err) => {
    if (err) {
        console.error('Error opening database:', err.message);
    } else {
        console.log('Connected to the SQLite database.');
        initializeDatabase();
    }
});

function initializeDatabase() {
    db.serialize(() => {
        // Users Table
        db.run(`CREATE TABLE IF NOT EXISTS users (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            username TEXT UNIQUE NOT NULL,
            email TEXT UNIQUE NOT NULL,
            password TEXT NOT NULL,
            role TEXT DEFAULT 'client', -- 'client' or 'admin'
            created_at DATETIME DEFAULT CURRENT_TIMESTAMP
        )`);

        // Keys Table
        db.run(`CREATE TABLE IF NOT EXISTS keys (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            key_string TEXT UNIQUE NOT NULL,
            type TEXT NOT NULL, -- 'daily', 'weekly', 'monthly', '100days', 'infinite'
            duration_days INTEGER NOT NULL, -- 1, 7, 30, 100, 36500 (for infinite)
            is_used BOOLEAN DEFAULT 0,
            used_by INTEGER,
            used_at DATETIME,
            expires_at DATETIME,
            created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
            FOREIGN KEY (used_by) REFERENCES users (id)
        )`);

        // Admin User (Default)
        // password is 'admin123' hashed (we will create a script to seed it properly, or just let the first user register and change role)
        // For now, let's insert a default admin if none exists
        db.get("SELECT * FROM users WHERE role = 'admin'", [], (err, row) => {
            if (!row) {
                // simple unhashed for now, auth will hash it later or we seed properly
                // Actually, let's hash it. We will need bcrypt here, but it's async. 
                // Let's rely on a setup script later.
            }
        });
    });
}

module.exports = db;
