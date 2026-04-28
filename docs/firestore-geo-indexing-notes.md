# Firestore Geo Indexing Notes

For radius-based discovery queries using bounding-box filters on `job_geo_points`,
add a composite index in Firestore for:

- `lat` (Ascending)
- `lng` (Ascending)
- `updatedAt` (Descending) when sorting by recency is needed

Recommended geo document shape:

- `entityId` (string)
- `ownerUid` (string)
- `lat` (number)
- `lng` (number)
- `updatedAt` (timestamp)

The app applies a bounding-box query first, then filters exact radius in-memory
using Haversine distance.
