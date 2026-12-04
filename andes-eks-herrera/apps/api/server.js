'use strict';
const express = require('express');
const { Pool } = require('pg');

const VERSION = process.env.APP_VERSION || '1.0.0';
const PORT = parseInt(process.env.PORT || '3000', 10);

const pool = new Pool({
  host: process.env.DB_HOST || 'localhost',
  port: parseInt(process.env.DB_PORT || '5432', 10),
  user: process.env.DB_USER || 'andes',
  password: process.env.DB_PASSWORD || '',
  database: process.env.DB_NAME || 'andes',
  max: 10,
  connectionTimeoutMillis: 3000,
});

const app = express();
app.use(express.json());

// Log simple de cada petición (se ve en kubectl logs y en CloudWatch)
app.use((req, res, next) => {
  const t = Date.now();
  res.on('finish', () => {
    if (!req.path.endsWith('z')) {
      console.log(JSON.stringify({ method: req.method, path: req.path, status: res.statusCode, ms: Date.now() - t, version: VERSION }));
    }
  });
  next();
});

// Liveness: solo dice que el proceso responde (NO consulta la BD)
app.get('/api/healthz', (req, res) => res.status(200).json({ status: 'alive' }));

// Readiness: el pod recibe tráfico solo si llega a la BD
app.get('/api/readyz', async (req, res) => {
  try {
    await pool.query('SELECT 1');
    res.status(200).json({ status: 'ready' });
  } catch (e) {
    res.status(503).json({ status: 'db-unavailable' });
  }
});

app.get('/api/products', async (req, res) => {
  try {
    const { rows } = await pool.query('SELECT id, name, price FROM products ORDER BY id');
    res.json({ version: VERSION, count: rows.length, products: rows });
  } catch (e) {
    console.error('GET /api/products', e.message);
    res.status(500).json({ error: 'error leyendo productos' });
  }
});

app.post('/api/products', async (req, res) => {
  const { name, price } = req.body || {};
  if (!name || typeof name !== 'string' || price === undefined || isNaN(Number(price))) {
    return res.status(400).json({ error: 'se requiere name (texto) y price (número)' });
  }
  try {
    const { rows } = await pool.query(
      'INSERT INTO products (name, price) VALUES ($1, $2) RETURNING id, name, price',
      [name, Number(price)]
    );
    res.status(201).json({ version: VERSION, product: rows[0] });
  } catch (e) {
    console.error('POST /api/products', e.message);
    res.status(500).json({ error: 'error guardando producto' });
  }
});

// Consume CPU a propósito para la prueba de carga del HPA (Fase 7)
app.get('/api/load', (req, res) => {
  const ms = Math.min(parseInt(req.query.ms || '50', 10), 500);
  const end = Date.now() + ms;
  let x = 0;
  while (Date.now() < end) { x += Math.sqrt(Math.random() * 1e6); }
  res.json({ version: VERSION, burned_ms: ms, pod: process.env.HOSTNAME });
});

async function initDb(retries = 30) {
  for (let i = 1; i <= retries; i++) {
    try {
      await pool.query(`CREATE TABLE IF NOT EXISTS products (
        id SERIAL PRIMARY KEY,
        name TEXT NOT NULL,
        price NUMERIC(10,2) NOT NULL
      )`);
      console.log('Base de datos lista');
      return;
    } catch (e) {
      console.log(`Esperando BD (${i}/${retries}): ${e.message}`);
      await new Promise((r) => setTimeout(r, 2000));
    }
  }
  console.error('No se pudo inicializar la BD; el pod seguirá no-ready');
}

app.listen(PORT, () => {
  console.log(`andes-api v${VERSION} escuchando en :${PORT}`);
  initDb();
});

process.on('SIGTERM', () => { pool.end().finally(() => process.exit(0)); });
