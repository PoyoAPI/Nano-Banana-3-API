# Nano Banana 3 API: cURL quickstart

```bash
export POYO_API_KEY="your-api-key"
export POYO_BASE_URL="https://api.poyo.ai"
```

## Text-to-image

```bash
curl -X POST "$POYO_BASE_URL/api/generate/submit" \
  -H "Authorization: Bearer $POYO_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
  "model": "nano-banana-3",
  "input": {
    "prompt": "Bright Scandinavian living room corner, natural window light: a light oak side table on the left holding a tall green ceramic vase with dried pampas grass, a grey linen sofa, a woven rug, a framed abstract print on a white wall, calm editorial interior photography.",
    "size": "16:9",
    "resolution": "2K",
    "output_format": "png"
  }
}'
```

## Edit with a reference image

```bash
curl -X POST "$POYO_BASE_URL/api/generate/submit" \
  -H "Authorization: Bearer $POYO_API_KEY" \
  -H "Content-Type: application/json" \
  -d @payloads/nano-banana-3-edit.json
```

Passing `image_urls` (1–14 URLs) selects editing. `size` defaults to `auto`.

## Mask edit

```bash
curl -X POST "$POYO_BASE_URL/api/generate/submit" \
  -H "Authorization: Bearer $POYO_API_KEY" \
  -H "Content-Type: application/json" \
  -d @payloads/nano-banana-3-mask-edit.json
```

`mask_url` is a lossless black-and-white PNG the same size as `image_urls[0]`. White areas are repainted; black areas are kept.

## Transparent PNG

```bash
curl -X POST "$POYO_BASE_URL/api/generate/submit" \
  -H "Authorization: Bearer $POYO_API_KEY" \
  -H "Content-Type: application/json" \
  -d @payloads/nano-banana-3-transparent-png.json
```

`background: transparent` needs `output_format: png` and `resolution` 1K, 2K, or 4K.

## 8K

```bash
curl -X POST "$POYO_BASE_URL/api/generate/submit" \
  -H "Authorization: Bearer $POYO_API_KEY" \
  -H "Content-Type: application/json" \
  -d @payloads/nano-banana-3-8k.json
```

8K output is JPEG. For ultra-wide or tall images, set `size` to `4:1`, `1:4`, `8:1`, or `1:8` (see `payloads/nano-banana-3-banner-8x1.json`).

## Web search grounding

```bash
curl -X POST "$POYO_BASE_URL/api/generate/submit" \
  -H "Authorization: Bearer $POYO_API_KEY" \
  -H "Content-Type: application/json" \
  -d @payloads/nano-banana-3-web-search.json
```

## Check status

Save `data.task_id` from the submit response, then poll:

```bash
curl "$POYO_BASE_URL/api/generate/status/<task_id>" \
  -H "Authorization: Bearer $POYO_API_KEY"
```

For production, add a public HTTPS `callback_url` to the top-level request and make the receiver idempotent.

See the [full README](../README.md) and [production notes](../docs/production-notes.md).
