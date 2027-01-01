# Data sources

`dart run tool/build_assets.dart` turns these files into `assets/data/cities.db`. After rebuilding, raise `AssetDatabases._version` in `lib/core/data/databases.dart` so installed apps replace their copy.

| File | Origin | License |
|---|---|---|
| `cities15000.txt` | geonames.org | CC BY 4.0 |
| `city-names-ar.txt` | Written for this app: Arabic names of cities where GeoNames has none or a wrong one. Not reviewed by a second person | Ours |
