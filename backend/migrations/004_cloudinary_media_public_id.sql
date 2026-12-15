SET @public_id_exists = (
  SELECT COUNT(*)
  FROM information_schema.columns
  WHERE table_schema = DATABASE()
    AND table_name = 'report_media'
    AND column_name = 'public_id'
);

SET @public_id_matches = (
  SELECT COUNT(*) = 1
    AND MAX(CASE
      WHEN ordinal_position = 5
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
    AND table_name = 'report_media'
    AND column_name = 'public_id'
);

SET @public_id_sql = CASE
  WHEN @public_id_exists = 0 THEN
    'ALTER TABLE report_media ADD COLUMN IF NOT EXISTS public_id VARCHAR(255) NULL AFTER image_url'
  WHEN @public_id_matches = 1 THEN 'SELECT 1'
  ELSE
    'SELECT * FROM civictrace_schema_mismatch_report_media_public_id_expected_varchar_255_null'
END;

PREPARE migration_stmt FROM @public_id_sql;
EXECUTE migration_stmt;
DEALLOCATE PREPARE migration_stmt;
