import express from 'express';
import { v4 as uuidv4 } from 'uuid';
import { query } from '../db.js';
import { authenticateToken } from '../middleware/auth.js';

const router = express.Router();

// GET /api/scenes/home/:homeId - Get scenes for a home
router.get('/home/:homeId', authenticateToken, async (req, res) => {
  try {
    const { homeId } = req.params;

    // Verify home belongs to user
    const homeCheck = await query(
      'SELECT * FROM homes WHERE id = $1 AND owner_user_id = $2',
      [homeId, req.user.userId]
    );

    if (homeCheck.rows.length === 0) {
      return res.status(403).json({ error: 'Home not found or access denied' });
    }

    const result = await query(
      'SELECT * FROM smart_scenes WHERE home_id = $1 ORDER BY created_at DESC',
      [homeId]
    );

    res.json(result.rows);
  } catch (error) {
    console.error('Error fetching home scenes:', error);
    res.status(500).json({ error: error.message });
  }
});

// POST /api/scenes - Create new scene
router.post('/', authenticateToken, async (req, res) => {
  try {
    const { homeId, name, description = '', actions } = req.body;

    if (!homeId || !name) {
      return res.status(400).json({ error: 'homeId and name are required' });
    }

    // Verify home belongs to user
    const homeCheck = await query(
      'SELECT * FROM homes WHERE id = $1 AND owner_user_id = $2',
      [homeId, req.user.userId]
    );

    if (homeCheck.rows.length === 0) {
      return res.status(403).json({ error: 'Home not found or access denied' });
    }

    const id = uuidv4();
    const createdAt = new Date();

    const result = await query(
      `INSERT INTO smart_scenes (id, home_id, name, description, actions, created_at)
       VALUES ($1, $2, $3, $4, $5, $6)
       RETURNING *`,
      [id, homeId, name, description, JSON.stringify(actions || []), createdAt]
    );

    res.status(201).json({
      ...result.rows[0],
      actions: JSON.parse(result.rows[0].actions),
    });
  } catch (error) {
    console.error('Error creating scene:', error);
    res.status(500).json({ error: error.message });
  }
});

// PUT /api/scenes/:sceneId - Update scene
router.put('/:sceneId', authenticateToken, async (req, res) => {
  try {
    const { sceneId } = req.params;
    const { name, description, actions } = req.body;

    // Verify scene belongs to user's home
    const sceneCheck = await query(
      `SELECT s.* FROM smart_scenes s
       JOIN homes h ON s.home_id = h.id
       WHERE s.id = $1 AND h.owner_user_id = $2`,
      [sceneId, req.user.userId]
    );

    if (sceneCheck.rows.length === 0) {
      return res.status(403).json({ error: 'Scene not found or access denied' });
    }

    const result = await query(
      `UPDATE smart_scenes
       SET name = COALESCE($1, name),
           description = COALESCE($2, description),
           actions = COALESCE($3, actions),
           updated_at = NOW()
       WHERE id = $4
       RETURNING *`,
      [name, description, actions ? JSON.stringify(actions) : null, sceneId]
    );

    res.json({
      ...result.rows[0],
      actions: JSON.parse(result.rows[0].actions),
    });
  } catch (error) {
    console.error('Error updating scene:', error);
    res.status(500).json({ error: error.message });
  }
});

// POST /api/scenes/:sceneId/trigger - Trigger a scene
router.post('/:sceneId/trigger', authenticateToken, async (req, res) => {
  try {
    const { sceneId } = req.params;

    // Get scene details
    const sceneResult = await query(
      `SELECT s.* FROM smart_scenes s
       JOIN homes h ON s.home_id = h.id
       WHERE s.id = $1 AND h.owner_user_id = $2`,
      [sceneId, req.user.userId]
    );

    if (sceneResult.rows.length === 0) {
      return res.status(404).json({ error: 'Scene not found' });
    }

    const scene = sceneResult.rows[0];
    const actions = JSON.parse(scene.actions || '[]');

    // Execute actions for devices in this scene
    const results = [];
    for (const action of actions) {
      const { deviceId, state } = action;

      // Update device state in DB
      const updateResult = await query(
        'UPDATE devices SET state_on = $1, updated_at = NOW() WHERE id = $2 RETURNING *',
        [state, deviceId]
      );

      // Log state change
      await query(
        `INSERT INTO device_state_history (id, device_id, state_on, timestamp, source, user_id)
         VALUES ($1, $2, $3, NOW(), $4, $5)`,
        [uuidv4(), deviceId, state, 'scene', req.user.userId]
      );

      results.push({
        deviceId,
        newState: state,
        success: updateResult.rows.length > 0,
        deviceName: updateResult.rows[0]?.name,
      });
    }

    res.json({
      message: `Scene "${scene.name}" triggered`,
      actionsExecuted: results.length,
      results,
    });
  } catch (error) {
    console.error('Error triggering scene:', error);
    res.status(500).json({ error: error.message });
  }
});

// DELETE /api/scenes/:sceneId - Delete scene
router.delete('/:sceneId', authenticateToken, async (req, res) => {
  try {
    const { sceneId } = req.params;

    // Verify scene belongs to user's home
    const sceneCheck = await query(
      `SELECT s.* FROM smart_scenes s
       JOIN homes h ON s.home_id = h.id
       WHERE s.id = $1 AND h.owner_user_id = $2`,
      [sceneId, req.user.userId]
    );

    if (sceneCheck.rows.length === 0) {
      return res.status(403).json({ error: 'Scene not found or access denied' });
    }

    const result = await query(
      'DELETE FROM smart_scenes WHERE id = $1 RETURNING id',
      [sceneId]
    );

    res.json({ message: 'Scene deleted successfully', sceneId: result.rows[0].id });
  } catch (error) {
    console.error('Error deleting scene:', error);
    res.status(500).json({ error: error.message });
  }
});

export default router;
