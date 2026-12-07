-- Repairs role_time rows saved with literal quotes around ckey/job (e.g. ckey `'name'`, job `'Living'`).
-- Merges them into the unquoted rows (summing minutes), then deletes the quoted ones.
-- Back up role_time and role_time_log first. If your tables are prefixed, rename them accordingly.

INSERT INTO role_time (ckey, job, minutes)
SELECT TRIM(BOTH '''' FROM ckey), TRIM(BOTH '''' FROM job), SUM(minutes)
FROM role_time
WHERE ckey LIKE '\'%\'' OR job LIKE '\'%\''
GROUP BY TRIM(BOTH '''' FROM ckey), TRIM(BOTH '''' FROM job)
ON DUPLICATE KEY UPDATE minutes = role_time.minutes + VALUES(minutes);

DELETE FROM role_time WHERE ckey LIKE '\'%\'' OR job LIKE '\'%\'';

-- role_time_log is filled by triggers on role_time, so it holds the quoted names too.
-- Run this after the statements above: they fire the triggers, and unquoting last keeps each name's deltas summing to its role_time minutes.
UPDATE role_time_log
SET ckey = TRIM(BOTH '''' FROM ckey), job = TRIM(BOTH '''' FROM job)
WHERE ckey LIKE '\'%\'' OR job LIKE '\'%\'';
