import express from 'express';
import { v4 as uuidv4 } from 'uuid';
import { query } from '../db.js';

const router = express.Router();

function normalizeText(text) {
  return String(text || '')
    .toLowerCase()
    .trim()
    .replace(/\s+/g, ' ');
}

function containsOnCommand(text) {
  return (
    text.includes('bat') ||
    text.includes('bật') ||
    text.includes('turn on') ||
    text.includes('switch on') ||
    text.includes(' on ')
  );
}

function containsOffCommand(text) {
  return (
    text.includes('tat') ||
    text.includes('tắt') ||
    text.includes('turn off') ||
    text.includes('switch off') ||
    text.includes(' off ')
  );
}

function containsSleepIntent(text) {
  return text.includes('ngủ') || text.includes('di ngu') || text.includes('đi ngủ');
}

function containsAwayIntent(text) {
  return text.includes('ra ngoài') || text.includes('ra ngoai') || text.includes('đi ra ngoài');
}

function extractMinutes(text) {
  const match = text.match(/(\d+)\s*(phút|phut|minute|min)/);
  if (!match) {
    return null;
  }
  const value = Number(match[1]);
  if (!Number.isFinite(value) || value <= 0) {
    return null;
  }
  return value;
}

async function applyStateToDevice(deviceId, stateOn, source, note) {
  await query(
    `UPDATE devices
     SET state_on = $1, updated_at = NOW()
     WHERE id = $2`,
    [stateOn, deviceId]
  );

  await query(
    `INSERT INTO device_state_history (id, device_id, state_on, timestamp, source, note)
     VALUES ($1, $2, $3, NOW(), $4, $5)`,
    [uuidv4(), deviceId, stateOn, source, note]
  );
}

router.post('/command', async (req, res) => {
  try {
    const { command, deviceId } = req.body;

    if (!command || typeof command !== 'string') {
      return res.status(400).json({ error: 'command is required' });
    }

    const normalized = normalizeText(command);
    const turnOn = containsOnCommand(normalized);
    const turnOff = containsOffCommand(normalized);
    const minutes = extractMinutes(normalized);

    let stateOn = null;
    let explanation = '';

    if (containsSleepIntent(normalized)) {
      stateOn = false;
      explanation = 'Sleep context detected. Turning off the light.';
    } else if (containsAwayIntent(normalized)) {
      stateOn = false;
      explanation = 'Away context detected. Turning off the light.';
    } else if (turnOn && !turnOff) {
      stateOn = true;
      explanation = 'Detected ON command.';
    } else if (turnOff && !turnOn) {
      stateOn = false;
      explanation = 'Detected OFF command.';
    } else {
      return res.status(400).json({ error: 'Could not detect actionable intent in command' });
    }

    let targetDevices;
    if (deviceId) {
      const result = await query('SELECT id FROM devices WHERE id = $1', [deviceId]);
      targetDevices = result.rows;
    } else {
      const result = await query('SELECT id FROM devices');
      targetDevices = result.rows;
    }

    if (targetDevices.length === 0) {
      return res.status(404).json({ error: 'No devices found to control' });
    }

    for (const row of targetDevices) {
      await applyStateToDevice(row.id, stateOn, 'voice', `Voice command: ${command}`);

      if (minutes != null && stateOn) {
        setTimeout(async () => {
          try {
            await applyStateToDevice(
              row.id,
              false,
              'voice_schedule',
              `Auto OFF after voice ON-for-${minutes}m command`
            );
          } catch (error) {
            console.error('Scheduled voice action failed:', error);
          }
        }, minutes * 60 * 1000);
      }
    }

    return res.json({
      message: 'Voice command executed',
      command,
      stateOn,
      explanation,
      scheduledAutoOffMinutes: minutes != null && stateOn ? minutes : null,
      affectedDevices: targetDevices.length,
    });
  } catch (error) {
    console.error('Error executing voice command:', error);
    return res.status(500).json({ error: error.message });
  }
});

export default router;
