SET @status_exists = (
  SELECT COUNT(*)
  FROM information_schema.columns
  WHERE table_schema = DATABASE()
    AND table_name = 'reports'
    AND column_name = 'status'
);

SET @status_matches = (
  SELECT COUNT(*) = 1
    AND MAX(CASE
      WHEN ordinal_position = 9
        AND column_default = 'reported'
        AND is_nullable = 'NO'
        AND data_type = 'enum'
        AND column_type = "enum('reported','repair_claimed','still_broken','community_confirmed_fixed')"
        AND extra = ''
        AND column_comment = ''
        AND generation_expression = ''
      THEN 1 ELSE 0
    END) = 1
  FROM information_schema.columns
  WHERE table_schema = DATABASE()
    AND table_name = 'reports'
    AND column_name = 'status'
);

SET @status_sql = CASE
  WHEN @status_exists = 0 THEN
    "ALTER TABLE reports ADD COLUMN IF NOT EXISTS status ENUM('reported','repair_claimed','still_broken','community_confirmed_fixed') NOT NULL DEFAULT 'reported' AFTER longitude"
  WHEN @status_matches = 1 THEN 'SELECT 1'
  ELSE
    "ALTER TABLE reports ADD COLUMN status ENUM('reported','repair_claimed','still_broken','community_confirmed_fixed') NOT NULL DEFAULT 'reported' AFTER longitude"
END;

PREPARE migration_stmt FROM @status_sql;
EXECUTE migration_stmt;
DEALLOCATE PREPARE migration_stmt;

SET @confirmed_fixed_at_exists = (
  SELECT COUNT(*)
  FROM information_schema.columns
  WHERE table_schema = DATABASE()
    AND table_name = 'reports'
    AND column_name = 'confirmed_fixed_at'
);

SET @confirmed_fixed_at_matches = (
  SELECT COUNT(*) = 1
    AND MAX(CASE
      WHEN ordinal_position = 10
        AND column_default IS NULL
        AND is_nullable = 'YES'
        AND data_type = 'timestamp'
        AND column_type = 'timestamp'
        AND datetime_precision = 0
        AND extra = ''
        AND column_comment = ''
        AND generation_expression = ''
      THEN 1 ELSE 0
    END) = 1
  FROM information_schema.columns
  WHERE table_schema = DATABASE()
    AND table_name = 'reports'
    AND column_name = 'confirmed_fixed_at'
);

SET @confirmed_fixed_at_sql = CASE
  WHEN @confirmed_fixed_at_exists = 0 THEN
    'ALTER TABLE reports ADD COLUMN IF NOT EXISTS confirmed_fixed_at TIMESTAMP NULL AFTER status'
  WHEN @confirmed_fixed_at_matches = 1 THEN 'SELECT 1'
  ELSE
    'ALTER TABLE reports ADD COLUMN confirmed_fixed_at TIMESTAMP NULL AFTER status'
END;

PREPARE migration_stmt FROM @confirmed_fixed_at_sql;
EXECUTE migration_stmt;
DEALLOCATE PREPARE migration_stmt;

SET @withdrawn_at_exists = (
  SELECT COUNT(*)
  FROM information_schema.columns
  WHERE table_schema = DATABASE()
    AND table_name = 'reports'
    AND column_name = 'withdrawn_at'
);

SET @withdrawn_at_matches = (
  SELECT COUNT(*) = 1
    AND MAX(CASE
      WHEN ordinal_position = 16
        AND column_default IS NULL
        AND is_nullable = 'YES'
        AND data_type = 'timestamp'
        AND column_type = 'timestamp'
        AND datetime_precision = 0
        AND extra = ''
        AND column_comment = ''
        AND generation_expression = ''
      THEN 1 ELSE 0
    END) = 1
  FROM information_schema.columns
  WHERE table_schema = DATABASE()
    AND table_name = 'reports'
    AND column_name = 'withdrawn_at'
);

SET @withdrawn_at_sql = CASE
  WHEN @withdrawn_at_exists = 0 THEN
    'ALTER TABLE reports ADD COLUMN IF NOT EXISTS withdrawn_at TIMESTAMP NULL AFTER archived_at'
  WHEN @withdrawn_at_matches = 1 THEN 'SELECT 1'
  ELSE
    'ALTER TABLE reports ADD COLUMN withdrawn_at TIMESTAMP NULL AFTER archived_at'
END;

PREPARE migration_stmt FROM @withdrawn_at_sql;
EXECUTE migration_stmt;
DEALLOCATE PREPARE migration_stmt;

SET @withdrawn_by_exists = (
  SELECT COUNT(*)
  FROM information_schema.columns
  WHERE table_schema = DATABASE()
    AND table_name = 'reports'
    AND column_name = 'withdrawn_by'
);

SET @withdrawn_by_matches = (
  SELECT COUNT(*) = 1
    AND MAX(CASE
      WHEN ordinal_position = 17
        AND column_default IS NULL
        AND is_nullable = 'YES'
        AND data_type = 'bigint'
        AND column_type = 'bigint(20) unsigned'
        AND numeric_precision = 20
        AND numeric_scale = 0
        AND extra = ''
        AND column_comment = ''
        AND generation_expression = ''
      THEN 1 ELSE 0
    END) = 1
  FROM information_schema.columns
  WHERE table_schema = DATABASE()
    AND table_name = 'reports'
    AND column_name = 'withdrawn_by'
);

SET @withdrawn_by_sql = CASE
  WHEN @withdrawn_by_exists = 0 THEN
    'ALTER TABLE reports ADD COLUMN IF NOT EXISTS withdrawn_by BIGINT UNSIGNED NULL AFTER withdrawn_at'
  WHEN @withdrawn_by_matches = 1 THEN 'SELECT 1'
  ELSE
    'ALTER TABLE reports ADD COLUMN withdrawn_by BIGINT UNSIGNED NULL AFTER withdrawn_at'
END;

PREPARE migration_stmt FROM @withdrawn_by_sql;
EXECUTE migration_stmt;
DEALLOCATE PREPARE migration_stmt;

SET @withdrawal_reason_exists = (
  SELECT COUNT(*)
  FROM information_schema.columns
  WHERE table_schema = DATABASE()
    AND table_name = 'reports'
    AND column_name = 'withdrawal_reason'
);

SET @withdrawal_reason_matches = (
  SELECT COUNT(*) = 1
    AND MAX(CASE
      WHEN ordinal_position = 18
        AND column_default IS NULL
        AND is_nullable = 'YES'
        AND data_type = 'varchar'
        AND column_type = 'varchar(255)'
        AND character_maximum_length = 255
        AND extra = ''
        AND column_comment = ''
        AND generation_expression = ''
      THEN 1 ELSE 0
    END) = 1
  FROM information_schema.columns
  WHERE table_schema = DATABASE()
    AND table_name = 'reports'
    AND column_name = 'withdrawal_reason'
);

SET @withdrawal_reason_sql = CASE
  WHEN @withdrawal_reason_exists = 0 THEN
    'ALTER TABLE reports ADD COLUMN IF NOT EXISTS withdrawal_reason VARCHAR(255) NULL AFTER withdrawn_by'
  WHEN @withdrawal_reason_matches = 1 THEN 'SELECT 1'
  ELSE
    'ALTER TABLE reports ADD COLUMN withdrawal_reason VARCHAR(255) NULL AFTER withdrawn_by'
END;

PREPARE migration_stmt FROM @withdrawal_reason_sql;
EXECUTE migration_stmt;
DEALLOCATE PREPARE migration_stmt;

SET @hidden_reason_exists = (
  SELECT COUNT(*)
  FROM information_schema.columns
  WHERE table_schema = DATABASE()
    AND table_name = 'reports'
    AND column_name = 'hidden_reason'
);

SET @hidden_reason_matches = (
  SELECT COUNT(*) = 1
    AND MAX(CASE
      WHEN ordinal_position = 14
        AND column_default IS NULL
        AND is_nullable = 'YES'
        AND data_type = 'varchar'
        AND column_type = 'varchar(255)'
        AND character_maximum_length = 255
        AND extra = ''
        AND column_comment = ''
        AND generation_expression = ''
      THEN 1 ELSE 0
    END) = 1
  FROM information_schema.columns
  WHERE table_schema = DATABASE()
    AND table_name = 'reports'
    AND column_name = 'hidden_reason'
);

SET @hidden_reason_sql = CASE
  WHEN @hidden_reason_exists = 0 THEN
    'ALTER TABLE reports ADD COLUMN IF NOT EXISTS hidden_reason VARCHAR(255) NULL AFTER hidden_at'
  WHEN @hidden_reason_matches = 1 THEN 'SELECT 1'
  ELSE
    'ALTER TABLE reports ADD COLUMN hidden_reason VARCHAR(255) NULL AFTER hidden_at'
END;

PREPARE migration_stmt FROM @hidden_reason_sql;
EXECUTE migration_stmt;
DEALLOCATE PREPARE migration_stmt;

SET @status_index_exists = (
  SELECT COUNT(*)
  FROM information_schema.statistics
  WHERE table_schema = DATABASE()
    AND table_name = 'reports'
    AND index_name = 'idx_reports_status_visible'
);

SET @status_index_matches = (
  SELECT COUNT(*) = 4
    AND MAX(CASE WHEN non_unique = '1' THEN 1 ELSE 0 END) = 1
    AND MAX(CASE WHEN index_type = 'BTREE' THEN 1 ELSE 0 END) = 1
    AND MAX(CASE WHEN is_visible = 'YES' THEN 1 ELSE 0 END) = 1
    AND MAX(CASE WHEN sub_part IS NULL THEN 1 ELSE 0 END) = 1
    AND MAX(CASE WHEN expression IS NULL THEN 1 ELSE 0 END) = 1
    AND MAX(CASE WHEN collation = 'A' THEN 1 ELSE 0 END) = 1
    AND MAX(CASE WHEN index_comment = '' THEN 1 ELSE 0 END) = 1
    AND GROUP_CONCAT(column_name ORDER BY seq_in_index SEPARATOR ',') =
      'domain,status,is_hidden,withdrawn_at'
  FROM information_schema.statistics
  WHERE table_schema = DATABASE()
    AND table_name = 'reports'
    AND index_name = 'idx_reports_status_visible'
);

SET @status_index_sql = CASE
  WHEN @status_index_exists = 0 THEN
    'ALTER TABLE reports ADD INDEX IF NOT EXISTS idx_reports_status_visible (domain, status, is_hidden, withdrawn_at)'
  WHEN @status_index_matches = 1 THEN 'SELECT 1'
  ELSE
    'ALTER TABLE reports ADD INDEX idx_reports_status_visible (domain, status, is_hidden, withdrawn_at)'
END;

PREPARE migration_stmt FROM @status_index_sql;
EXECUTE migration_stmt;
DEALLOCATE PREPARE migration_stmt;

SET @reports_withdrawn_by_fk_exists = (
  SELECT COUNT(*)
  FROM information_schema.table_constraints
  WHERE constraint_schema = DATABASE()
    AND table_name = 'reports'
    AND constraint_name = 'fk_reports_withdrawn_by'
    AND constraint_type = 'FOREIGN KEY'
);

SET @reports_withdrawn_by_fk_matches = (
  SELECT COUNT(*) = 1
    AND MAX(CASE
      WHEN rc.match_option = 'NONE'
        AND rc.update_rule = 'NO ACTION'
        AND rc.delete_rule = 'NO ACTION'
        AND rc.referenced_table_name = 'users'
        AND kcu.column_name = 'withdrawn_by'
        AND kcu.referenced_table_schema = DATABASE()
        AND kcu.referenced_table_name = 'users'
        AND kcu.referenced_column_name = 'id'
        AND kcu.ordinal_position = 1
        AND kcu.position_in_unique_constraint = 1
      THEN 1 ELSE 0
    END) = 1
  FROM information_schema.referential_constraints rc
  JOIN information_schema.key_column_usage kcu
    ON kcu.constraint_schema = rc.constraint_schema
   AND kcu.constraint_name = rc.constraint_name
   AND kcu.table_name = rc.table_name
  WHERE rc.constraint_schema = DATABASE()
    AND rc.table_name = 'reports'
    AND rc.constraint_name = 'fk_reports_withdrawn_by'
);

SET @reports_withdrawn_by_fk_sql = CASE
  WHEN @reports_withdrawn_by_fk_exists = 0 THEN
    'ALTER TABLE reports ADD CONSTRAINT fk_reports_withdrawn_by FOREIGN KEY (withdrawn_by) REFERENCES users(id)'
  WHEN @reports_withdrawn_by_fk_matches = 1 THEN 'SELECT 1'
  ELSE
    'ALTER TABLE reports ADD CONSTRAINT fk_reports_withdrawn_by FOREIGN KEY (withdrawn_by) REFERENCES users(id)'
END;

PREPARE migration_stmt FROM @reports_withdrawn_by_fk_sql;
EXECUTE migration_stmt;
DEALLOCATE PREPARE migration_stmt;

SET @created_by_exists = (
  SELECT COUNT(*)
  FROM information_schema.columns
  WHERE table_schema = DATABASE()
    AND table_name = 'report_links'
    AND column_name = 'created_by'
);

SET @created_by_matches = (
  SELECT COUNT(*) = 1
    AND MAX(CASE
      WHEN ordinal_position = 7
        AND column_default IS NULL
        AND is_nullable = 'YES'
        AND data_type = 'bigint'
        AND column_type = 'bigint(20) unsigned'
        AND numeric_precision = 20
        AND numeric_scale = 0
        AND extra = ''
        AND column_comment = ''
        AND generation_expression = ''
      THEN 1 ELSE 0
    END) = 1
  FROM information_schema.columns
  WHERE table_schema = DATABASE()
    AND table_name = 'report_links'
    AND column_name = 'created_by'
);

SET @created_by_sql = CASE
  WHEN @created_by_exists = 0 THEN
    'ALTER TABLE report_links ADD COLUMN IF NOT EXISTS created_by BIGINT UNSIGNED NULL AFTER review_status'
  WHEN @created_by_matches = 1 THEN 'SELECT 1'
  ELSE
    'ALTER TABLE report_links ADD COLUMN created_by BIGINT UNSIGNED NULL AFTER review_status'
END;

PREPARE migration_stmt FROM @created_by_sql;
EXECUTE migration_stmt;
DEALLOCATE PREPARE migration_stmt;

SET @reviewed_by_exists = (
  SELECT COUNT(*)
  FROM information_schema.columns
  WHERE table_schema = DATABASE()
    AND table_name = 'report_links'
    AND column_name = 'reviewed_by'
);

SET @reviewed_by_matches = (
  SELECT COUNT(*) = 1
    AND MAX(CASE
      WHEN ordinal_position = 8
        AND column_default IS NULL
        AND is_nullable = 'YES'
        AND data_type = 'bigint'
        AND column_type = 'bigint(20) unsigned'
        AND numeric_precision = 20
        AND numeric_scale = 0
        AND extra = ''
        AND column_comment = ''
        AND generation_expression = ''
      THEN 1 ELSE 0
    END) = 1
  FROM information_schema.columns
  WHERE table_schema = DATABASE()
    AND table_name = 'report_links'
    AND column_name = 'reviewed_by'
);

SET @reviewed_by_sql = CASE
  WHEN @reviewed_by_exists = 0 THEN
    'ALTER TABLE report_links ADD COLUMN IF NOT EXISTS reviewed_by BIGINT UNSIGNED NULL AFTER created_by'
  WHEN @reviewed_by_matches = 1 THEN 'SELECT 1'
  ELSE
    'ALTER TABLE report_links ADD COLUMN reviewed_by BIGINT UNSIGNED NULL AFTER created_by'
END;

PREPARE migration_stmt FROM @reviewed_by_sql;
EXECUTE migration_stmt;
DEALLOCATE PREPARE migration_stmt;

SET @reviewed_at_exists = (
  SELECT COUNT(*)
  FROM information_schema.columns
  WHERE table_schema = DATABASE()
    AND table_name = 'report_links'
    AND column_name = 'reviewed_at'
);

SET @reviewed_at_matches = (
  SELECT COUNT(*) = 1
    AND MAX(CASE
      WHEN ordinal_position = 9
        AND column_default IS NULL
        AND is_nullable = 'YES'
        AND data_type = 'timestamp'
        AND column_type = 'timestamp'
        AND datetime_precision = 0
        AND extra = ''
        AND column_comment = ''
        AND generation_expression = ''
      THEN 1 ELSE 0
    END) = 1
  FROM information_schema.columns
  WHERE table_schema = DATABASE()
    AND table_name = 'report_links'
    AND column_name = 'reviewed_at'
);

SET @reviewed_at_sql = CASE
  WHEN @reviewed_at_exists = 0 THEN
    'ALTER TABLE report_links ADD COLUMN IF NOT EXISTS reviewed_at TIMESTAMP NULL AFTER reviewed_by'
  WHEN @reviewed_at_matches = 1 THEN 'SELECT 1'
  ELSE
    'ALTER TABLE report_links ADD COLUMN reviewed_at TIMESTAMP NULL AFTER reviewed_by'
END;

PREPARE migration_stmt FROM @reviewed_at_sql;
EXECUTE migration_stmt;
DEALLOCATE PREPARE migration_stmt;

SET @links_created_by_fk_exists = (
  SELECT COUNT(*)
  FROM information_schema.table_constraints
  WHERE constraint_schema = DATABASE()
    AND table_name = 'report_links'
    AND constraint_name = 'fk_links_created_by'
    AND constraint_type = 'FOREIGN KEY'
);

SET @links_created_by_fk_matches = (
  SELECT COUNT(*) = 1
    AND MAX(CASE
      WHEN rc.match_option = 'NONE'
        AND rc.update_rule = 'NO ACTION'
        AND rc.delete_rule = 'NO ACTION'
        AND rc.referenced_table_name = 'users'
        AND kcu.column_name = 'created_by'
        AND kcu.referenced_table_schema = DATABASE()
        AND kcu.referenced_table_name = 'users'
        AND kcu.referenced_column_name = 'id'
        AND kcu.ordinal_position = 1
        AND kcu.position_in_unique_constraint = 1
      THEN 1 ELSE 0
    END) = 1
  FROM information_schema.referential_constraints rc
  JOIN information_schema.key_column_usage kcu
    ON kcu.constraint_schema = rc.constraint_schema
   AND kcu.constraint_name = rc.constraint_name
   AND kcu.table_name = rc.table_name
  WHERE rc.constraint_schema = DATABASE()
    AND rc.table_name = 'report_links'
    AND rc.constraint_name = 'fk_links_created_by'
);

SET @links_created_by_fk_sql = CASE
  WHEN @links_created_by_fk_exists = 0 THEN
    'ALTER TABLE report_links ADD CONSTRAINT fk_links_created_by FOREIGN KEY (created_by) REFERENCES users(id)'
  WHEN @links_created_by_fk_matches = 1 THEN 'SELECT 1'
  ELSE
    'ALTER TABLE report_links ADD CONSTRAINT fk_links_created_by FOREIGN KEY (created_by) REFERENCES users(id)'
END;

PREPARE migration_stmt FROM @links_created_by_fk_sql;
EXECUTE migration_stmt;
DEALLOCATE PREPARE migration_stmt;

SET @links_reviewed_by_fk_exists = (
  SELECT COUNT(*)
  FROM information_schema.table_constraints
  WHERE constraint_schema = DATABASE()
    AND table_name = 'report_links'
    AND constraint_name = 'fk_links_reviewed_by'
    AND constraint_type = 'FOREIGN KEY'
);

SET @links_reviewed_by_fk_matches = (
  SELECT COUNT(*) = 1
    AND MAX(CASE
      WHEN rc.match_option = 'NONE'
        AND rc.update_rule = 'NO ACTION'
        AND rc.delete_rule = 'NO ACTION'
        AND rc.referenced_table_name = 'users'
        AND kcu.column_name = 'reviewed_by'
        AND kcu.referenced_table_schema = DATABASE()
        AND kcu.referenced_table_name = 'users'
        AND kcu.referenced_column_name = 'id'
        AND kcu.ordinal_position = 1
        AND kcu.position_in_unique_constraint = 1
      THEN 1 ELSE 0
    END) = 1
  FROM information_schema.referential_constraints rc
  JOIN information_schema.key_column_usage kcu
    ON kcu.constraint_schema = rc.constraint_schema
   AND kcu.constraint_name = rc.constraint_name
   AND kcu.table_name = rc.table_name
  WHERE rc.constraint_schema = DATABASE()
    AND rc.table_name = 'report_links'
    AND rc.constraint_name = 'fk_links_reviewed_by'
);

SET @links_reviewed_by_fk_sql = CASE
  WHEN @links_reviewed_by_fk_exists = 0 THEN
    'ALTER TABLE report_links ADD CONSTRAINT fk_links_reviewed_by FOREIGN KEY (reviewed_by) REFERENCES users(id)'
  WHEN @links_reviewed_by_fk_matches = 1 THEN 'SELECT 1'
  ELSE
    'ALTER TABLE report_links ADD CONSTRAINT fk_links_reviewed_by FOREIGN KEY (reviewed_by) REFERENCES users(id)'
END;

PREPARE migration_stmt FROM @links_reviewed_by_fk_sql;
EXECUTE migration_stmt;
DEALLOCATE PREPARE migration_stmt;

UPDATE reports r
SET r.status = COALESCE(
  (
    SELECT CASE re.event_type
      WHEN 'confirmed_fixed' THEN 'community_confirmed_fixed'
      WHEN 'repair_claimed' THEN 'repair_claimed'
      WHEN 'still_broken' THEN 'still_broken'
      ELSE 'reported'
    END
    FROM report_events re
    WHERE re.report_id = r.id
      AND re.event_type IN ('reported','repair_claimed','still_broken','confirmed_fixed')
    ORDER BY re.created_at DESC, re.id DESC
    LIMIT 1
  ),
  'reported'
);

UPDATE reports r
SET r.confirmed_fixed_at = (
  SELECT re.created_at
  FROM report_events re
  WHERE re.report_id = r.id AND re.event_type = 'confirmed_fixed'
  ORDER BY re.created_at DESC, re.id DESC
  LIMIT 1
)
WHERE r.status = 'community_confirmed_fixed';
