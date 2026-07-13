const mysql = require('mysql');
const util = require('util');

// Konfigurasi Koneksi ke MySQL (XAMPP)
const db = mysql.createConnection({
    host: 'localhost',
    user: 'root',      // Default user XAMPP
    password: '',      // Default password XAMPP kosong
    database: 'db_inventaris_it'
});

// Promisify query
const query = util.promisify(db.query).bind(db);

// Koneksi ke database
db.connect((err) => {
    if (err) {
        console.error('Error connecting to database:', err);
        process.exit(1);
    }
    console.log('Connected to database for seeding.');
    seedDatabase();
});

async function seedDatabase() {
    try {
        // Seed tbuser
        console.log('Creating and seeding tbuser...');
        await query(`
            CREATE TABLE IF NOT EXISTS tbuser (
                id INT AUTO_INCREMENT PRIMARY KEY,
                username VARCHAR(50) NOT NULL UNIQUE,
                password VARCHAR(255) NOT NULL
            )
        `);
        await query(`INSERT IGNORE INTO tbuser (username, password) VALUES ('admin', 'admin123')`);
        console.log('Inserted admin user.');

        // Seed tbtype
        console.log('Creating tbtype and tbasset tables if needed...');
        await query(`
            CREATE TABLE IF NOT EXISTS tbtype (
                id INT AUTO_INCREMENT PRIMARY KEY,
                nama_tipe VARCHAR(100) NOT NULL,
                keterangan TEXT
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
        `);
        await query(`
            CREATE TABLE IF NOT EXISTS tbasset (
                id INT AUTO_INCREMENT PRIMARY KEY,
                type_id INT NOT NULL,
                nama_aset VARCHAR(255) NOT NULL,
                spesifikasi TEXT,
                tahun_beli INT,
                FOREIGN KEY (type_id) REFERENCES tbtype(id) ON DELETE CASCADE
            ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
        `);

        console.log('Seeding tbtype...');
        const types = [
            { nama_tipe: 'Laptop', keterangan: 'Perangkat komputer portabel' },
            { nama_tipe: 'Desktop', keterangan: 'Komputer meja' },
            { nama_tipe: 'Printer', keterangan: 'Mesin cetak' },
            { nama_tipe: 'Monitor', keterangan: 'Layar komputer' },
            { nama_tipe: 'Keyboard', keterangan: 'Papan ketik' },
            { nama_tipe: 'Mouse', keterangan: 'Perangkat penunjuk' }
        ];

        const typeIds = [];
        for (const type of types) {
            const result = await query('INSERT INTO tbtype SET ?', type);
            typeIds.push(result.insertId);
            console.log(`Inserted type: ${type.nama_tipe} with ID: ${result.insertId}`);
        }

        // Seed tbasset
        console.log('Seeding tbasset...');
        const assets = [
            { type_id: typeIds[0], nama_aset: 'Laptop Dell Inspiron', spesifikasi: 'Intel Core i5, 8GB RAM, 256GB SSD', tahun_beli: 2022 },
            { type_id: typeIds[0], nama_aset: 'Laptop HP Pavilion', spesifikasi: 'Intel Core i7, 16GB RAM, 512GB SSD', tahun_beli: 2023 },
            { type_id: typeIds[1], nama_aset: 'Desktop Lenovo ThinkCentre', spesifikasi: 'Intel Core i5, 16GB RAM, 1TB HDD', tahun_beli: 2021 },
            { type_id: typeIds[1], nama_aset: 'Desktop ASUS ROG', spesifikasi: 'Intel Core i9, 32GB RAM, 1TB SSD', tahun_beli: 2023 },
            { type_id: typeIds[2], nama_aset: 'Printer Epson L3150', spesifikasi: 'Inkjet, Wireless, Scanner', tahun_beli: 2022 },
            { type_id: typeIds[2], nama_aset: 'Printer Canon PIXMA', spesifikasi: 'Inkjet, USB, Color', tahun_beli: 2021 },
            { type_id: typeIds[3], nama_aset: 'Monitor Samsung 24"', spesifikasi: '1920x1080, IPS, 75Hz', tahun_beli: 2023 },
            { type_id: typeIds[3], nama_aset: 'Monitor LG 27"', spesifikasi: '2560x1440, IPS, 144Hz', tahun_beli: 2024 },
            { type_id: typeIds[4], nama_aset: 'Keyboard Logitech K380', spesifikasi: 'Bluetooth, Multi-device', tahun_beli: 2022 },
            { type_id: typeIds[4], nama_aset: 'Keyboard Mechanical Redragon', spesifikasi: 'RGB, Mechanical Switches', tahun_beli: 2023 },
            { type_id: typeIds[5], nama_aset: 'Mouse Logitech MX Master 3', spesifikasi: 'Wireless, Ergonomic', tahun_beli: 2023 },
            { type_id: typeIds[5], nama_aset: 'Mouse Razer DeathAdder', spesifikasi: 'Wired, Gaming', tahun_beli: 2022 }
        ];

        for (const asset of assets) {
            const result = await query('INSERT INTO tbasset SET ?', asset);
            console.log(`Inserted asset: ${asset.nama_aset} with ID: ${result.insertId}`);
        }

        console.log('Seeding completed successfully!');
    } catch (error) {
        console.error('Error during seeding:', error);
    } finally {
        db.end();
    }
}