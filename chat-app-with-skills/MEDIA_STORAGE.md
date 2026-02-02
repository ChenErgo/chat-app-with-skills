# Media Storage (Local Disk) (v1)

## 1. Storage Layout
- Base: /data/media/{yyyy}/{mm}/{dd}/{ownerId}/
- Original: orig_{mediaId}.jpg
- Thumbnail: thumb_{mediaId}.jpg
- Crop: crop_{mediaId}.jpg
- Preview: prev_{mediaId}.jpg (optional)

## 2. Upload Pipeline
1) Validate mime type and size
2) Write original to disk
3) Extract width/height and store metadata
4) Generate thumbnail (200px max side, q=80)
5) Generate preview (1080px max side, q=85)
6) Generate crop (1:1 for avatar, 4:3 for feed)
7) Persist variant paths and sizes

## 3. File Naming Rules
- Use media_id as stable identifier
- Use JPEG for images unless original is PNG and transparency is needed
- Do not overwrite original

## 4. Failure Handling
- If variant generation fails, keep original and mark status
- Retry processing via background job
- Clean up orphaned files on deletion

## 5. Access Control
- Require auth on all media reads
- Validate user access to private media (chat only participants, feed visibility)

## 6. API
### POST /media/upload (multipart)
Response:
```
{ "media_id": 1001, "original_url": "...", "thumb_url": "...", "crop_url": "..." }
```
Usage:
- Chat image messages store media_id in message.content (type=2)
- Feed posts store media_ids array

### GET /media/file/{id}/{variant}
- variant = orig | thumb | crop

### GET /media/{id}
Response:
```
{ "media_id": 1001, "mime_type": "image/jpeg", "original_url": "...", "thumb_url": "...", "crop_url": "..." }
```
