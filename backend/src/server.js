import cors from 'cors';
import dotenv from 'dotenv';
import express from 'express';
import devicesRouter from './routes/devices.js';
import usersRouter from './routes/users.js';
import voiceRouter from './routes/voice.js';

dotenv.config();

const app = express();
const PORT = process.env.API_PORT || 3000;

// Middleware
app.use(cors());
app.use(express.json());

// Routes
app.use('/api/devices', devicesRouter);
app.use('/api/voice', voiceRouter);
app.use('/api/users', usersRouter);

// Health check
app.get('/health', (req, res) => {
  res.json({ status: 'ok', timestamp: new Date().toISOString() });
});

// Error handling
app.use((err, req, res, next) => {
  console.error('Error:', err);
  res.status(err.status || 500).json({
    error: err.message || 'Internal Server Error',
  });
});

app.listen(PORT, () => {
  console.log(`Smart Home Backend running on http://localhost:${PORT}`);
});
