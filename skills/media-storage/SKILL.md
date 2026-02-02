---
name: media-storage
description: Local disk media storage and image processing (compress, crop, keep original) for chat and feed. Use when designing upload APIs, storage layout, image variants, and media metadata.
---

# Media Storage

## Overview
Store images on local disk, keep original, and generate compressed/cropped variants.

## Storage layout
- Base path: `/data/media/{yyyy}/{mm}/{dd}/{ownerId}/`
- Store original as `orig_{mediaId}.jpg`
- Store variants as `thumb_{mediaId}.jpg`, `crop_{mediaId}.jpg`

## Processing pipeline
- Validate mime type and size.
- Save original first, then generate variants.
- Store width/height/size for each variant in MySQL.
- Keep original always, even if variants fail (record status).

## API design
- POST `/media/upload` -> returns media_id and URLs.
- GET `/media/{media_id}` -> returns metadata and variant URLs.
- Enforce auth and access control on read.

## Output checklist
- Clear storage paths and filename rules.
- Image variant sizes and quality parameters.
- Error handling and cleanup strategy.


## References
Use these when deeper details are needed.
- `references/storage-layout.md`: Storage paths and naming
- `references/image-variants.md`: Variant sizing rules
- `references/api-contracts.md`: Media API contract
- `references/failure-handling.md`: Failure handling
