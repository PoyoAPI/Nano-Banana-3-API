# Nano Banana 3 API production notes

## Confirmed contract

- Endpoint: `POST /api/generate/submit`
- Model ID: `nano-banana-3`
- Authentication: `Authorization: Bearer <POYO_API_KEY>`
- Status: `GET /api/generate/status/{task_id}`

## Input limits

| Field | Requirement | Constraint |
| --- | --- | --- |
| prompt | required | 3–20,000 characters after trimming whitespace. |
| image_urls | optional | 1–14 public HTTP or HTTPS image URLs; array even for one image. |
| mask_url | optional | Lossless binary black-and-white PNG; needs image_urls; same EXIF-oriented size as image_urls[0]. White = editable, black = preserved. |
| size | optional | auto (default), 1:1, 2:3, 3:2, 3:4, 4:3, 4:5, 5:4, 9:16, 16:9, 21:9, 4:1, 1:4, 8:1, 1:8. |
| resolution | optional | 1K (default), 2K, 4K, or 8K; uppercase. |
| background | optional | auto (default), transparent, or opaque. transparent needs png at 1K–4K. |
| enable_web_search | optional | Default false. |
| output_format | optional | png (default at 1K–4K) or jpeg; 8K uses jpeg. |

Each request returns one image.

## Operational checklist

- Keep API keys in a server-side secret manager.
- Validate user input before calling the API, including the 8K/JPEG and transparent/PNG rules above.
- Upload local images and masks first through PoYo file upload; inputs must be public URLs.
- Persist `data.task_id` immediately after submission.
- Use five-second polling only for development; prefer `callback_url` in production.
- Make webhook processing idempotent and reconcile status before fulfilling an order.
- Copy output files to durable storage after the task finishes.
- Recheck the live model page before hard-coding prices.

## Failure handling

Treat non-2xx HTTP responses and non-success API `code` values as errors. Some validation errors return HTTP 200 with `code: 400` in the body. Preserve the HTTP status, API code, and a redacted response body for debugging.

Schema: [PoYo API documentation](https://docs.poyo.ai/api-manual/image-series/nano-banana-3?utm_source=github&utm_medium=readme&utm_campaign=nano-banana-3-api)
