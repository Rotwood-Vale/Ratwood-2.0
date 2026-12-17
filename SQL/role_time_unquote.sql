-- Repairs role_time and role_time_log rows saved with literal quotes around ckey/job (e.g. ckey `'name'`, job `'Living'`).
-- Quoted role_time rows are merged into the unquoted ones (summing minutes); role_time_log rows are renamed in place.
-- Run with the server down, after backing up both tables. If your tables are prefixed, rename them and the triggers accordingly.
-- The triggers are dropped so the repair adds no log rows. If a statement fails, fix it and run the whole file again.

DROP TRIGGER IF EXISTS role_timeTlogupdate;
DROP TRIGGER IF EXISTS role_timeTloginsert;
DROP TRIGGER IF EXISTS role_timeTlogdelete;

START TRANSACTION;

INSERT INTO role_time (ckey, job, minutes)
SELECT TRIM(BOTH '''' FROM ckey), TRIM(BOTH '''' FROM job), SUM(minutes)
FROM role_time
WHERE ckey LIKE '\'%\'' OR job LIKE '\'%\''
GROUP BY TRIM(BOTH '''' FROM ckey), TRIM(BOTH '''' FROM job)
ON DUPLICATE KEY UPDATE minutes = role_time.minutes + VALUES(minutes);

DELETE FROM role_time WHERE ckey LIKE '\'%\'' OR job LIKE '\'%\'';

UPDATE role_time_log
SET ckey = TRIM(BOTH '''' FROM ckey), job = TRIM(BOTH '''' FROM job), datetime = datetime
WHERE ckey LIKE '\'%\'' OR job LIKE '\'%\'';

COMMIT;

-- Recreated with signed arithmetic: the stock update and delete triggers fail with error 1690 when minutes go down.
CREATE TRIGGER role_timeTlogupdate AFTER UPDATE ON role_time FOR EACH ROW
INSERT INTO role_time_log (ckey, job, delta) VALUES (NEW.ckey, NEW.job, CAST(NEW.minutes AS SIGNED) - CAST(OLD.minutes AS SIGNED));

CREATE TRIGGER role_timeTloginsert AFTER INSERT ON role_time FOR EACH ROW
INSERT INTO role_time_log (ckey, job, delta) VALUES (NEW.ckey, NEW.job, NEW.minutes);

CREATE TRIGGER role_timeTlogdelete AFTER DELETE ON role_time FOR EACH ROW
INSERT INTO role_time_log (ckey, job, delta) VALUES (OLD.ckey, OLD.job, -CAST(OLD.minutes AS SIGNED));
