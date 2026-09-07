# ImproWiki upgrade notes

## Target path

MediaWiki cannot be upgraded directly from `1.34.4` to `1.43.x`.
Use this sequence:

1. `1.34.4 -> 1.35.x`
2. PostgreSQL preflight cleanup
3. `1.35.x -> 1.43.x`

## Validated versions

- intermediate: `1.35.14`
- target: `1.43.9`

## PostgreSQL preflight

After the `1.35.x` update and before the `1.43.x` update:

```sh
psql "$DATABASE_URL" -f upgrade-preflight.sql
```

This handles:

- duplicate rows in `l10n_cache`
- missing legacy indexes expected by 1.43 PostgreSQL migration patches
- missing legacy `pagelinks_pkey`

## Notes

- `LocalisationUpdate` is disabled in the 1.43 build; Czech UI still works because core `cs` localisation ships with MediaWiki.
- AWS/S3 uploads remain in place.
