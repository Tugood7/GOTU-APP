const express = require('express');
const cors = require('cors');
const fs = require('fs').promises;
const path = require('path');

const app = express();
const PORT = 3000;
const DB_PATH = path.join(__dirname, 'database.json');

app.use(cors());
app.use(express.json());

const defaultState = {
  orders: [
    {
      id: "GT-849302",
      category: "elektronik",
      serviceName: "Servis Elektronik",
      subServiceName: "Cuci AC (1/2 - 2 PK)",
      price: 65000,
      total: 67000,
      address: "Jl. Merdeka No. 45, Jakarta Pusat",
      date: "3 hari yang lalu",
      status: "Selesai",
      mitra: "Budi Santoso",
      mitraAvatar: "👨‍🔧"
    }
  ],
  wallet: {
    customerBalance: 150000,
    mitraEarnings: 450000
  },
  mitras: [
    {
      name: "Budi Santoso",
      category: "elektronik",
      isOnline: true
    }
  ],
  complaints: [
    {
      id: "CMP-8293",
      orderId: "GT-849302",
      "clientName": "Bagus Fikri",
      "issue": "Teknisi datang terlambat 20 menit dari jadwal.",
      status: "Belum Selesai"
    }
  ]
};

// Helper to read database
async function readDb() {
  try {
    const data = await fs.readFile(DB_PATH, 'utf8');
    return JSON.parse(data);
  } catch (err) {
    console.error('Error reading database.json, initializing default state.', err);
    await writeDb(defaultState);
    return defaultState;
  }
}

// Helper to write database
async function writeDb(data) {
  await fs.writeFile(DB_PATH, JSON.stringify(data, null, 2), 'utf8');
}

// 1. Get all orders
app.get('/api/orders', async (req, res) => {
  console.log('GET /api/orders');
  const db = await readDb();
  res.json(db.orders);
});

// 2. Get specific order
app.get('/api/orders/:id', async (req, res) => {
  console.log(`GET /api/orders/${req.params.id}`);
  const db = await readDb();
  const order = db.orders.find(o => o.id === req.params.id);
  if (!order) {
    return res.status(404).json({ error: 'Order not found' });
  }
  res.json(order);
});

// 3. Create new order
app.post('/api/orders', async (req, res) => {
  console.log('POST /api/orders', req.body);
  const db = await readDb();
  const newOrder = req.body;
  
  // Ensure ID is unique
  if (!newOrder.id) {
    newOrder.id = 'GT-' + Math.floor(100000 + Math.random() * 900000).toString();
  }
  
  db.orders.unshift(newOrder);
  await writeDb(db);
  res.status(201).json(newOrder);
});

// 4. Update order status or assign technician
app.patch('/api/orders/:id', async (req, res) => {
  console.log(`PATCH /api/orders/${req.params.id}`, req.body);
  const db = await readDb();
  const index = db.orders.findIndex(o => o.id === req.params.id);
  
  if (index === -1) {
    return res.status(404).json({ error: 'Order not found' });
  }
  
  db.orders[index] = {
    ...db.orders[index],
    ...req.body
  };
  
  await writeDb(db);
  res.json(db.orders[index]);
});

// 5. Get wallet state
app.get('/api/wallet', async (req, res) => {
  console.log('GET /api/wallet');
  const db = await readDb();
  res.json(db.wallet);
});

// 6. Top up customer balance
app.post('/api/wallet/customer/topup', async (req, res) => {
  console.log('POST /api/wallet/customer/topup', req.body);
  const db = await readDb();
  const amount = Number(req.body.amount || 0);
  db.wallet.customerBalance += amount;
  await writeDb(db);
  res.json(db.wallet);
});

// 7. Deduct customer balance
app.post('/api/wallet/customer/deduct', async (req, res) => {
  console.log('POST /api/wallet/customer/deduct', req.body);
  const db = await readDb();
  const amount = Number(req.body.amount || 0);
  db.wallet.customerBalance -= amount;
  await writeDb(db);
  res.json(db.wallet);
});

// 8. Add mitra earnings
app.post('/api/wallet/mitra/add', async (req, res) => {
  console.log('POST /api/wallet/mitra/add', req.body);
  const db = await readDb();
  const amount = Number(req.body.amount || 0);
  db.wallet.mitraEarnings += amount;
  await writeDb(db);
  res.json(db.wallet);
});

// 9. Register or update mitra category/status
app.post('/api/mitra/register', async (req, res) => {
  console.log('POST /api/mitra/register', req.body);
  const db = await readDb();
  const { name, category, isOnline } = req.body;
  
  if (!db.mitras) db.mitras = [];
  
  const index = db.mitras.findIndex(m => m.name.toLowerCase() === name.toLowerCase());
  const updatedMitra = {
    name,
    category: category || 'cleaning',
    isOnline: isOnline !== undefined ? isOnline : true
  };
  
  if (index !== -1) {
    db.mitras[index] = {
      ...db.mitras[index],
      ...updatedMitra
    };
  } else {
    db.mitras.push(updatedMitra);
  }
  
  await writeDb(db);
  res.json(updatedMitra);
});

// 10. Get all registered mitras
app.get('/api/mitra', async (req, res) => {
  console.log('GET /api/mitra');
  const db = await readDb();
  res.json(db.mitras || []);
});

// 11. Get all complaints
app.get('/api/complaints', async (req, res) => {
  console.log('GET /api/complaints');
  const db = await readDb();
  res.json(db.complaints || []);
});

// 12. Resolve specific complaint
app.post('/api/complaints/:id/resolve', async (req, res) => {
  console.log(`POST /api/complaints/${req.params.id}/resolve`);
  const db = await readDb();
  if (!db.complaints) db.complaints = [];
  
  const index = db.complaints.findIndex(c => c.id === req.params.id);
  if (index !== -1) {
    db.complaints[index].status = 'Selesai';
    await writeDb(db);
    return res.json(db.complaints[index]);
  }
  res.status(404).json({ error: 'Complaint not found' });
});

// 13. Reset database to default simulation state
app.post('/api/reset', async (req, res) => {
  console.log('POST /api/reset');
  await writeDb(defaultState);
  res.json({ success: true, state: defaultState });
});

app.listen(PORT, '0.0.0.0', () => {
  console.log(`========================================`);
  console.log(`GoTu Local Backend is running!`);
  console.log(`Port: ${PORT}`);
  console.log(`Access internally: http://localhost:${PORT}`);
  console.log(`Access externally (LAN): http://192.168.32.58:${PORT}`);
  console.log(`========================================`);
});
