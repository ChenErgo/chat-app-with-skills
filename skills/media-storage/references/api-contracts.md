# Media API

POST /media/upload (multipart)
Response: { media_id, original_url, thumb_url, crop_url }

GET /media/{id}
Response: metadata + variant urls
