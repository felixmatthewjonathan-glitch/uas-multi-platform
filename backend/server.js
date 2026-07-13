const express = require("express");
const mysql = require("mysql");
const bodyParser = require("body-parser");
const jwt = require("jsonwebtoken");
const cors = require("cors");

const app = express();
const port = 3000;
const SECRET_KEY = "password";

app.use(cors());

app.use(bodyParser.json());

const db = mysql.createConnection({
  host: "localhost",
  user: "root",
  password: "",
  database: "db_inventaris_it",
});

db.connect((err) => {
  if (err) throw err;
  console.log("Terkoneksi ke database MySQL db_inventaris_it.");
});

// Middleware untuk memvalidasi Token JWT
const authenticateToken = (req, res, next) => {
  const authHeader = req.headers["authorization"];
  const token = authHeader && authHeader.split(" ")[1]; // Format: Bearer <token>
  if (token == null)
    return res
      .status(401)
      .json({ message: "Akses ditolak. Token tidak ditemukan" });

  jwt.verify(token, SECRET_KEY, (err, user) => {
    if (err)
      return res
        .status(403)
        .json({ message: "Token tidak valid atau sudah kadaluarsa" });
    req.user = user;
    next();
  });
};

// Endpoint Login
app.post("/api/login", (req, res) => {
  const { username, password } = req.body;
  const sql = `SELECT * FROM tbuser WHERE username = ? AND password = ?`;
  db.query(sql, [username, password], (err, results) => {
    if (err) return res.status(500).json({ error: err.message });
    if (results.length === 0)
      return res.status(401).json({ message: "Username atau password salah" });

    const token = jwt.sign(
      { id: results[0].id, username: results[0].username },
      SECRET_KEY,
      { expiresIn: "1h" },
    );
    res.json({ message: "Login berhasil", token: token });
  });
});

app.get("/api/item_type", authenticateToken, (req, res) => {
  const sql = `SELECT * FROM tbtype`;
  db.query(sql, (err, results) => {
    if (err) return res.status(500).json({ error: err.message });
    res.json({ message: "Berhasil mengambil semua tipe", data: results });
  });
});

app.get("/api/item_type/:id", authenticateToken, (req, res) => {
  const sql = `SELECT * FROM tbtype WHERE id = ?`;
  db.query(sql, [req.params.id], (err, results) => {
    if (err) return res.status(500).json({ error: err.message });
    if (results.length === 0)
      return res.status(404).json({ message: "Data tidak ditemukan" });
    res.json({ message: "Berhasil mengambil data", data: results[0] });
  });
});

app.post("/api/item_type", authenticateToken, (req, res) => {
  if (!req.body || !req.body.nama_tipe || !req.body.keterangan) {
    return res
      .status(400)
      .json({
        error:
          "Bad request: nama_tipe and keterangan are required in JSON body",
      });
  }
  const { nama_tipe, keterangan } = req.body;
  const sql = `INSERT INTO tbtype (nama_tipe, keterangan) VALUES (?, ?)`;
  db.query(sql, [nama_tipe, keterangan], (err, result) => {
    if (err) return res.status(500).json({ error: err.message });
    res
      .status(201)
      .json({ message: "Data tipe berhasil ditambahkan", id: result.insertId });
  });
});

app.put("/api/item_type/:id", authenticateToken, (req, res) => {
  if (!req.body || !req.body.nama_tipe || !req.body.keterangan) {
    return res
      .status(400)
      .json({
        error:
          "Bad request: nama_tipe and keterangan are required in JSON body",
      });
  }
  const { nama_tipe, keterangan } = req.body;
  const sql = `UPDATE tbtype SET nama_tipe = ?, keterangan = ? WHERE id = ?`;
  db.query(sql, [nama_tipe, keterangan, req.params.id], (err, result) => {
    if (err) return res.status(500).json({ error: err.message });
    if (result.affectedRows === 0)
      return res.status(404).json({ message: "Data tidak ditemukan" });
    res.json({ message: "Data tipe berhasil diperbaharui" });
  });
});

app.delete("/api/item_type/:id", authenticateToken, (req, res) => {
  const sql = `DELETE FROM tbtype WHERE id = ?`;
  db.query(sql, [req.params.id], (err, result) => {
    if (err) return res.status(500).json({ error: err.message });
    if (result.affectedRows === 0)
      return res.status(404).json({ message: "Data tidak ditemukan" });
    res.json({ message: "Data tipe berhasil dihapus" });
  });
});

app.get("/api/asset", authenticateToken, (req, res) => {
  const sql = `
        SELECT tbasset.*, tbtype.nama_tipe 
        FROM tbasset 
        JOIN tbtype ON tbasset.type_id = tbtype.id`;

  db.query(sql, (err, results) => {
    if (err) return res.status(500).json({ error: err.message });
    res.json({ message: "Berhasil mengambil semua data aset", data: results });
  });
});

app.get("/api/asset/:id", authenticateToken, (req, res) => {
  const sql = `SELECT * FROM tbasset WHERE id = ?`;
  db.query(sql, [req.params.id], (err, results) => {
    if (err) return res.status(500).json({ error: err.message });
    if (results.length === 0)
      return res.status(404).json({ message: "Aset tidak ditemukan" });
    res.json({ message: "Berhasil mengambil data aset", data: results[0] });
  });
});

app.post("/api/asset", authenticateToken, (req, res) => {
  const { type_id, nama_aset, spesifikasi, tahun_beli } = req.body;
  const sql = `INSERT INTO tbasset (type_id, nama_aset, spesifikasi, tahun_beli) VALUES (?, ?, ?, ?)`;

  db.query(
    sql,
    [type_id, nama_aset, spesifikasi, tahun_beli],
    (err, result) => {
      if (err) return res.status(500).json({ error: err.message });
      res.status(201).json({
        message: "Aset berhasil ditambahkan",
        id: result.insertId,
      });
    },
  );
});

app.put("/api/asset/:id", authenticateToken, (req, res) => {
  const { type_id, nama_aset, spesifikasi, tahun_beli } = req.body;
  const sql = `UPDATE tbasset SET type_id = ?, nama_aset = ?, spesifikasi = ?, tahun_beli = ? WHERE id = ?`;

  db.query(
    sql,
    [type_id, nama_aset, spesifikasi, tahun_beli, req.params.id],
    (err, result) => {
      if (err) return res.status(500).json({ error: err.message });
      if (result.affectedRows === 0)
        return res.status(404).json({ message: "Aset tidak ditemukan" });
      res.json({ message: "Data aset berhasil diperbaharui" });
    },
  );
});

app.delete("/api/asset/:id", authenticateToken, (req, res) => {
  const sql = `DELETE FROM tbasset WHERE id = ?`;
  db.query(sql, [req.params.id], (err, result) => {
    if (err) return res.status(500).json({ error: err.message });
    if (result.affectedRows === 0)
      return res.status(404).json({ message: "Aset tidak ditemukan" });
    res.json({ message: "Aset berhasil dihapus" });
  });
});

app.listen(port, () => {
  console.log(`Server berjalan di http://localhost:${port}`);
});
