-- PostgreSQL preflight for ImproWiki MediaWiki upgrade
-- Apply after the 1.35.x update and before the 1.43.x update.

-- 1.43 expects l10n_cache to be unique by (lc_lang, lc_key).
TRUNCATE TABLE l10n_cache;

-- Some legacy PostgreSQL installs are missing indexes assumed by MW 1.43
-- cleanup patches during pagelinks/externallinks normalization.
CREATE INDEX IF NOT EXISTS el_to ON externallinks (el_to);
CREATE INDEX IF NOT EXISTS pl_namespace ON pagelinks (pl_namespace, pl_title, pl_from);
CREATE INDEX IF NOT EXISTS pl_backlinks_namespace ON pagelinks (pl_from_namespace, pl_namespace, pl_title, pl_from);

-- Some old schemas are also missing the legacy primary key expected to be
-- replaced during the 1.43 pagelinks migration.
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint
    WHERE conname = 'pagelinks_pkey'
      AND conrelid = 'pagelinks'::regclass
  ) THEN
    ALTER TABLE pagelinks
      ADD CONSTRAINT pagelinks_pkey PRIMARY KEY (pl_from, pl_namespace, pl_title);
  END IF;
END $$;
