const pool = require('../../config/database');
const civicConfig = require('../../config/civic');
const { getReport } = require('../reports/reportService');

function getResolutionRule() {
  const minConfirmations = Math.max(
    1,
    Number(
      process.env.RESOLUTION_MIN_CONFIRMATIONS || civicConfig.resolutionMinConfirmations
    )
  );
  const minPercent = Math.min(
    100,
    Math.max(1, Number(process.env.RESOLUTION_MIN_PERCENT || civicConfig.resolutionMinPercent))
  );
  return { minConfirmations, minPercent };
}

function logTransactionCleanupFailure(event, error) {
  const code = typeof error?.code === 'string' && /^[A-Za-z0-9_]+$/.test(error.code)
    ? error.code
    : undefined;
  console.error(JSON.stringify({
    level: 'error',
    event,
    code
  }));
}

async function recordObservation({ reportId, userId, action, note = '' }, files = []) {
  const connection = await pool.getConnection();
  let committed = false;
  let operationError;
  let destroyConnection = false;
  try {
    await connection.beginTransaction();

    const [reports] = await connection.execute(
      'SELECT id, status, confirmed_fixed_at FROM reports WHERE id = ? AND is_hidden = 0 AND withdrawn_at IS NULL AND archived_at IS NULL FOR UPDATE',
      [reportId]
    );
    if (!reports[0]) {
      const err = new Error('Report not found');
      err.status = 404;
      err.code = 'NOT_FOUND';
      throw err;
    }

    const previousReportStatus = reports[0].status;
    const cleanNote = typeof note === 'string' ? note.trim() : '';

    if (action === 'photo_update') {
      const [eventResult] = await connection.execute(
        'INSERT INTO report_events (report_id, actor_id, event_type, note) VALUES (?, ?, ?, ?)',
        [reportId, userId, 'note', cleanNote || 'Added a photo update from the location']
      );
      const eventId = eventResult.insertId;
      for (const file of files) {
        await connection.execute(
          'INSERT INTO report_media (report_id, event_id, image_url, public_id) VALUES (?, ?, ?, ?)',
          [reportId, eventId, file.url, file.publicId]
        );
      }
    } else {
      const [existingRows] = await connection.execute(
        'SELECT id, observation_type FROM report_observations WHERE report_id = ? AND user_id = ? FOR UPDATE',
        [reportId, userId]
      );
      const previousType = existingRows[0]?.observation_type || null;

      await connection.execute(
        `INSERT INTO report_observations (report_id, user_id, observation_type)
         VALUES (?, ?, ?)
         ON DUPLICATE KEY UPDATE observation_type = VALUES(observation_type), updated_at = CURRENT_TIMESTAMP`,
        [reportId, userId, action]
      );

      const [countsRows] = await connection.execute(
        `SELECT observation_type, COUNT(*) AS count
         FROM report_observations
         WHERE report_id = ?
         GROUP BY observation_type`,
        [reportId]
      );
      const counts = { seen_too: 0, still_there: 0, appears_fixed: 0 };
      for (const row of countsRows) {
        counts[row.observation_type] = Number(row.count);
      }

      const totalStances = counts.seen_too + counts.still_there + counts.appears_fixed;
      const positivePercent = totalStances > 0 ? (counts.appears_fixed / totalStances) * 100 : 0;
      const { minConfirmations, minPercent } = getResolutionRule();

      const thresholdSatisfied =
        counts.appears_fixed >= minConfirmations &&
        positivePercent >= minPercent &&
        counts.appears_fixed > counts.still_there;

      let nextStatus = previousReportStatus;
      let nextConfirmedFixedAt = reports[0].confirmed_fixed_at;

      if (thresholdSatisfied) {
        nextStatus = 'community_confirmed_fixed';
        if (!nextConfirmedFixedAt) {
          nextConfirmedFixedAt = new Date();
        }
      } else {
        nextConfirmedFixedAt = null;
        if (action === 'still_there') {
          nextStatus = 'still_broken';
        } else if (action === 'appears_fixed') {
          nextStatus = 'repair_claimed';
        } else if (previousReportStatus === 'community_confirmed_fixed') {
          nextStatus = counts.appears_fixed > 0 ? 'repair_claimed' : 'still_broken';
        }
      }

      await connection.execute(
        'UPDATE reports SET status = ?, confirmed_fixed_at = ?, updated_at = CURRENT_TIMESTAMP WHERE id = ?',
        [nextStatus, nextConfirmedFixedAt, reportId]
      );

      const statusChanged = nextStatus !== previousReportStatus;
      const stanceChanged = previousType !== action;

      if (statusChanged || stanceChanged || cleanNote) {
        let eventType = 'note';
        let eventNote = cleanNote;

        if (nextStatus === 'community_confirmed_fixed' && statusChanged) {
          eventType = 'confirmed_fixed';
          eventNote =
            cleanNote ||
            `Community threshold met (${counts.appears_fixed} of ${totalStances} citizens observed it appears fixed)`;
        } else if (action === 'still_there') {
          eventType = 'still_broken';
          eventNote = cleanNote || 'Observed this issue is still present';
        } else if (action === 'appears_fixed') {
          eventType = 'repair_claimed';
          eventNote =
            cleanNote ||
            'Observed as appearing fixed — awaiting additional community recheck';
        } else {
          eventType = 'note';
          eventNote = cleanNote || 'Observed this issue at the location';
        }

        await connection.execute(
          'INSERT INTO report_events (report_id, actor_id, event_type, note) VALUES (?, ?, ?, ?)',
          [reportId, userId, eventType, eventNote]
        );
      }
    }

    await connection.execute(
      'UPDATE reports SET updated_at = CURRENT_TIMESTAMP WHERE id = ?',
      [reportId]
    );

    await connection.commit();
    committed = true;
  } catch (err) {
    operationError = err;
    if (!committed) {
      try {
        await connection.rollback();
      } catch (rollbackError) {
        destroyConnection = true;
        logTransactionCleanupFailure('observation_transaction_rollback_failed', rollbackError);
      }
    }
  }
  try {
    if (destroyConnection) connection.destroy();
    else connection.release();
  } catch (cleanupError) {
    if (!operationError) operationError = cleanupError;
    else {
      logTransactionCleanupFailure(
        destroyConnection
          ? 'observation_connection_destroy_failed'
          : 'observation_connection_release_failed',
        cleanupError
      );
    }
  }
  if (operationError) {
    if (committed) operationError.mediaPersisted = true;
    throw operationError;
  }
  try {
    return await getReport(reportId, userId);
  } catch (err) {
    err.mediaPersisted = true;
    throw err;
  }
}

module.exports = { recordObservation, getResolutionRule };
