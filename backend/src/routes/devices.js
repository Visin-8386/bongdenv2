import express from 'express';
import { v4 as uuidv4, validate as uuidValidate } from 'uuid';
import { query } from '../db.js';

const router = express.Router();

function ensureUuidDeviceId(res, deviceId) {
  if (typeof deviceId !== 'string' || !uuidValidate(deviceId)) {
    res.status(400).json({ error: 'deviceId must be a valid UUID' });
    return false;
  }

  return true;
}

router.get('/recent/online', async (req, res) => {
  try {
    const limit = Math.min(Math.max(Number(req.query.limit) || 5, 1), 20);
    const withinSec = Math.min(Math.max(Number(req.query.withinSec) || 180, 30), 3600);

    const result = await query(
      `SELECT *
       FROM devices
       WHERE ip_address IS NOT NULL
         AND last_seen_at IS NOT NULL
         AND last_seen_at >= NOW() - ($1::text || ' seconds')::interval
       ORDER BY last_seen_at DESC, updated_at DESC
       LIMIT $2`,
      [withinSec, limit]
    );

    res.json(result.rows);
  } catch (error) {
    console.error('Error fetching recently seen devices:', error);
    res.status(500).json({ error: error.message });
  }
});

router.get('/lookup/ip/:ipAddress', async (req, res) => {
  try {
    const ipAddress = decodeURIComponent(req.params.ipAddress ?? '').trim();
    if (!ipAddress) {
      return res.status(400).json({ error: 'ipAddress is required' });
    }

    const result = await query(
      `SELECT *
       FROM devices
       WHERE ip_address = $1::inet
       ORDER BY last_seen_at DESC NULLS LAST, updated_at DESC
       LIMIT 1`,
      [ipAddress]
    );

    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'Device not found' });
    }

    res.json(result.rows[0]);
  } catch (error) {
    if (error.code === '22P02') {
      return res.status(400).json({ error: 'Invalid IP address' });
    }

    console.error('Error fetching device by IP:', error);
    res.status(500).json({ error: error.message });
  }
});

router.get('/uid/:deviceUid', async (req, res) => {
  try {
    const { deviceUid } = req.params;
    const result = await query('SELECT * FROM devices WHERE device_uid = $1', [deviceUid]);

    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'Device not found' });
    }

    res.json(result.rows[0]);
  } catch (error) {
    console.error('Error fetching device by UID:', error);
    res.status(500).json({ error: error.message });
  }
});

router.get('/', async (req, res) => {
  try {
    const result = await query('SELECT * FROM devices ORDER BY created_at DESC');
    res.json(result.rows);
  } catch (error) {
    console.error('Error fetching devices:', error);
    res.status(500).json({ error: error.message });
  }
});

router.get('/:deviceId', async (req, res) => {
  try {
    const { deviceId } = req.params;
    if (!ensureUuidDeviceId(res, deviceId)) {
      return;
    }

    const result = await query('SELECT * FROM devices WHERE id = $1', [deviceId]);

    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'Device not found' });
    }

    res.json(result.rows[0]);
  } catch (error) {
    console.error('Error fetching device:', error);
    res.status(500).json({ error: error.message });
  }
});

router.delete('/:deviceId', async (req, res) => {
  try {
    const { deviceId } = req.params;
    if (!ensureUuidDeviceId(res, deviceId)) {
      return;
    }

    const result = await query('DELETE FROM devices WHERE id = $1 RETURNING id', [deviceId]);

    if (result.rows.length === 0) {
      return res.status(404).json({ error: 'Device not found' });
    }

    res.json({ message: 'Device deleted successfully', deviceId: result.rows[0].id });
  } catch (error) {
    console.error('Error deleting device:', error);
    res.status(500).json({ error: error.message });
  }
});

router.post('/heartbeat', async (req, res) => {
  try {
    const {
      deviceUid,
      ipAddress,
      name = 'ESP32 Light',
      deviceType = 'light',
    } = req.body;

    if (!deviceUid || typeof deviceUid !== 'string') {
      return res.status(400).json({ error: 'deviceUid is required' });
    }

    if (!ipAddress || typeof ipAddress !== 'string') {
      return res.status(400).json({ error: 'ipAddress is required' });
    }

    const upsertResult = await query(
      `INSERT INTO devices (id, device_uid, name, device_type, ip_address, state_on, last_seen_at, created_at, updated_at)
       VALUES ($1, $2, $3, $4, $5::inet, FALSE, NOW(), NOW(), NOW())
       ON CONFLICT (device_uid)
       DO UPDATE SET
         ip_address = EXCLUDED.ip_address,
         last_seen_at = NOW(),
         updated_at = NOW(),
         name = COALESCE(NULLIF(EXCLUDED.name, ''), devices.name),
         device_type = COALESCE(NULLIF(EXCLUDED.device_type, ''), devices.device_type)
       RETURNING *`,
      [uuidv4(), deviceUid.trim(), name, deviceType, ipAddress.trim()]
    );

    res.json({
      ok: true,
      deviceId: upsertResult.rows[0].id,
      deviceUid: upsertResult.rows[0].device_uid,
      ipAddress: upsertResult.rows[0].ip_address,
      lastSeenAt: upsertResult.rows[0].last_seen_at,
    });
  } catch (error) {
    if (error.code === '22P02') {
      return res.status(400).json({ error: 'Invalid IP address' });
    }

    console.error('Error processing device heartbeat:', error);
    res.status(500).json({ error: error.message });
  }
});

router.put('/:deviceId/state', async (req, res) => {
  try {
    const { deviceId } = req.params;
    if (!ensureUuidDeviceId(res, deviceId)) {
      return;
    }

    const { stateOn, source = 'app', note = null, userId = null } = req.body;

    if (typeof stateOn !== 'boolean') {
      return res.status(400).json({ error: 'stateOn must be a boolean' });
    }

    const updateResult = await query(
      `UPDATE devices
       SET state_on = $1,
           updated_at = NOW()
       WHERE id = $2
       RETURNING *`,
      [stateOn, deviceId]
    );

    if (updateResult.rows.length === 0) {
      return res.status(404).json({ error: 'Device not found' });
    }

    await query(
      `INSERT INTO device_state_history (id, device_id, state_on, timestamp, source, user_id, note)
       VALUES ($1, $2, $3, NOW(), $4, $5, $6)`,
      [uuidv4(), deviceId, stateOn, source, userId, note]
    );

    res.json(updateResult.rows[0]);
  } catch (error) {
    console.error('Error updating device state:', error);
    res.status(500).json({ error: error.message });
  }
});

router.get('/:deviceId/history', async (req, res) => {
  try {
    const { deviceId } = req.params;
    if (!ensureUuidDeviceId(res, deviceId)) {
      return;
    }

    const limit = Math.min(Number(req.query.limit) || 50, 200);
    const offset = Math.max(Number(req.query.offset) || 0, 0);

    const result = await query(
      `SELECT id, device_id, state_on, timestamp, source, user_id, note
       FROM device_state_history
       WHERE device_id = $1
       ORDER BY timestamp DESC
       LIMIT $2 OFFSET $3`,
      [deviceId, limit, offset]
    );

    const totalResult = await query(
      `SELECT COUNT(*)::int AS total
       FROM device_state_history
       WHERE device_id = $1`,
      [deviceId]
    );

    res.json({
      data: result.rows,
      total: totalResult.rows[0]?.total ?? 0,
      limit,
      offset,
    });
  } catch (error) {
    console.error('Error fetching device history:', error);
    res.status(500).json({ error: error.message });
  }
});

router.get('/:deviceId/anomalies', async (req, res) => {
  try {
    const { deviceId } = req.params;
    if (!ensureUuidDeviceId(res, deviceId)) {
      return;
    }

    const windowMin = Math.min(Math.max(Number(req.query.windowMin) || 5, 1), 60);
    const toggleThreshold = Math.min(Math.max(Number(req.query.toggleThreshold) || 4, 2), 30);

    const toggleStats = await query(
      `SELECT COUNT(*)::int AS toggle_count
       FROM device_state_history
       WHERE device_id = $1
         AND timestamp >= NOW() - ($2::text || ' minutes')::interval`,
      [deviceId, windowMin]
    );

    const rapidChanges = toggleStats.rows[0]?.toggle_count ?? 0;
    const alerts = [];

    if (rapidChanges >= toggleThreshold) {
      alerts.push({
        level: 'warning',
        code: 'RAPID_TOGGLE',
        message: `Device changed state ${rapidChanges} times in the last ${windowMin} minutes.`,
      });
    }

    res.json({
      deviceId,
      windowMin,
      toggleThreshold,
      rapidChanges,
      alerts,
      hasAnomaly: alerts.length > 0,
    });
  } catch (error) {
    console.error('Error checking device anomalies:', error);
    res.status(500).json({ error: error.message });
  }
});

export default router;
