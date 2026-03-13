const express = require('express');
const cors = require('cors');

const app = express();
const PORT = process.env.PORT || 3000;

app.use(cors());
app.use(express.json());

// Health check endpoint
app.get('/health', (req, res) => {
  res.status(200).json({
    status: 'ok',
    service: 'gateway',
    timestamp: new Date().toISOString(),
    version: 'v1'
  });
});

// Root endpoint
app.get('/', (req, res) => {
  res.status(200).json({
    message: 'Azure Microservices Gateway is running',
    endpoints: ['/health', '/api/orders', '/api/inventory', '/api/billing']
  });
});

// Orders route
app.all('/api/orders*', (req, res) => {
  res.status(200).json({
    service: 'order-service',
    method: req.method,
    path: req.path,
    message: 'Request routed to Order Service'
  });
});

// Inventory route
app.all('/api/inventory*', (req, res) => {
  res.status(200).json({
    service: 'inventory-service',
    method: req.method,
    path: req.path,
    message: 'Request routed to Inventory Service'
  });
});

// Billing route
app.all('/api/billing*', (req, res) => {
  res.status(200).json({
    service: 'billing-service',
    method: req.method,
    path: req.path,
    message: 'Request routed to Billing Service'
  });
});

app.listen(PORT, () => {
  console.log(`Gateway service running on port ${PORT}`);
});
