import express from 'express';
import { v4 as uuidv4 } from 'uuid';
import { query } from '../db.js';
import { authenticateToken } from '../middleware/auth.js';

const router = express.Router();

// GET /api/homes - Get all homes for current user
router.get('/', authenticateToken, async (req, res) => {
  try {
    const result = await query(
      'SELECT * FROM homes WHERE owner_user_id = $1 ORDER BY created_at DESC',
      [req.user.userId]
    );
    res.json(result.rows);
  } catch (error) {
    console.error('Error fetching homes:', error);
    res.status(500).json({ error: error.message });
  }
});

// GET /api/homes/:homeId - Get home details with devices
router.get('/:homeId', authenticateToken, async (req, res) => {
  try {
    const { homeId } = req.params;

    const homeResult = await query(
      'SELECT * FROM homes WHERE id = $1 AND owner_user_id = $2',
      [homeId, req.user.userId]
    );

    if (homeResult.rows.length === 0) {
      return res.status(404).json({ error: 'Home not found' });
    }

    const devicesResult = await query(
      'SELECT * FROM devices WHERE home_id = $1 ORDER BY created_at DESC',
      [homeId]
    );

    res.json({
      ...homeResult.rows[0],
      devices: devicesResult.rows,
    });
  } catch (error) {
    console.error('Error fetching home:', error);
    res.status(500).json({ error: error.message });
  }
});

// POST /api/homes - Create new home
router.post('/', authenticateToken, async (req, res) => {
  try {
    const { name, address = '' } = req.body;

    if (!name) {
      return res.status(400).json({ error: 'Home name is required' });
    }

    const id = uuidv4();
    const createdAt = new Date();

    const result = await query(
      `INSERT INTO homes (id, name, address, owner_user_id, created_at)
       VALUES ($1, $2, $3, $4, $5)
       RETURNING *`,
      [id, name, address, req.user.userId, createdAt]
    );

    res.status(201).json(result.rows[0]);
  } catch (error) {
    console.error('Error creating home:', error);
    res.status(500).json({ error: error.message });
  }
});

// PUT /api/homes/:homeId - Update home
router.put('/:homeId', authenticateToken, async (req, res) => {
  try {
    const { homeId } = req.params;
    const { name, address } = req.body;

    // Verify home belongs to user
    const homeCheck = await query(
      'SELECT * FROM homes WHERE id = $1 AND owner_user_id = $2',
      [homeId, req.user.userId]
    );

    if (homeCheck.rows.length === 0) {
      return res.status(403).json({ error: 'Home not found or access denied' });
    }

    const result = await query(
      `UPDATE homes 
       SET name = COALESCE($1, name), 
           address = COALESCE($2, address),
           updated_at = NOW()
       WHERE id = $3
       RETURNING *`,
      [name, address, homeId]
    );

    res.json(result.rows[0]);
  } catch (error) {
    console.error('Error updating home:', error);
    res.status(500).json({ error: error.message });
  }
});

// DELETE /api/homes/:homeId - Delete home
router.delete('/:homeId', authenticateToken, async (req, res) => {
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

    const result = await query('DELETE FROM homes WHERE id = $1 RETURNING id', [homeId]);

    res.json({ message: 'Home deleted successfully', homeId: result.rows[0].id });
  } catch (error) {
    console.error('Error deleting home:', error);
    res.status(500).json({ error: error.message });
  }
});

export default router;
