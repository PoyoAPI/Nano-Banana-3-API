# Nano Banana 3 API: cURL, Python, and Node.js Examples

[![Nano Banana 3 on PoYo](https://img.shields.io/badge/Try%20on%20PoYo-nano--banana--3-84cc16)](https://poyo.ai/models/nano-banana-3?utm_source=github&utm_medium=readme&utm_campaign=nano-banana-3-api) [![API docs](https://img.shields.io/badge/API-docs-22d3ee)](https://docs.poyo.ai/api-manual/image-series/nano-banana-3?utm_source=github&utm_medium=readme&utm_campaign=nano-banana-3-api) [![Check](https://github.com/PoyoAPI/Nano-Banana-3-API/actions/workflows/check.yml/badge.svg)](https://github.com/PoyoAPI/Nano-Banana-3-API/actions/workflows/check.yml)

Runnable examples for Google's **Nano Banana 3** through PoYo's async image API: text-to-image, editing and composition with up to 14 reference images, binary-mask editing, native transparent PNGs, web search grounding, and 1K to 8K output in 15 aspect ratios.

**Answer:** To use the Nano Banana 3 API, send a server-side request to `POST https://api.poyo.ai/api/generate/submit` with model `nano-banana-3` and a PoYo API key, then poll `GET https://api.poyo.ai/api/generate/status/{task_id}`. The examples in this repository run with Python 3.9+, Node.js 22+, or cURL.

Last verified against the live PoYo schema and pricing on **December 9, 2026**.

## Nano Banana 3 at a glance

- **Model ID:** `nano-banana-3` for generation, reference editing, and mask editing
- **Provider:** Google
- **Editing:** the same model ID; add 1–14 reference images in `image_urls`, plus an optional binary PNG `mask_url`
- **Output:** one image per request at `1K`, `2K`, `4K`, or `8K` (default `1K`), `auto` or 14 fixed aspect ratios from `1:8` to `8:1`
- **Formats:** PNG or JPEG at 1K–4K (PNG by default); 8K is always JPEG
- **Transparency:** `background: "transparent"` with `output_format: "png"` returns an RGBA PNG at 1K, 2K, or 4K
- **Web search:** `enable_web_search: true` grounds the image in real-time search results
- **Price:** 4 credits ($0.02) per image at 1K, 6 credits ($0.03) at 2K, 10 credits ($0.05) at 4K, and 30 credits ($0.15) at 8K

## Quickstart

1. Create a key in the [PoYo dashboard](https://poyo.ai/dashboard/api-key?utm_source=github&utm_medium=readme&utm_campaign=nano-banana-3-api).
2. Copy `.env.example` to `.env` and replace the placeholder.
3. Run one of the examples. Each submits the task and polls until `finished` or `failed`.

```dotenv
POYO_API_KEY=YOUR_POYO_API_KEY_HERE
POYO_BASE_URL=https://api.poyo.ai
```

### Python

```bash
python python/generate.py
python python/generate.py payloads/nano-banana-3-mask-edit.json
```

[`python/generate.py`](python/generate.py) uses only the Python standard library.

### Node.js

```bash
node node/index.mjs
node node/index.mjs payloads/nano-banana-3-transparent-png.json
```

### cURL

```bash
curl -X POST "https://api.poyo.ai/api/generate/submit" \
  -H "Authorization: Bearer $POYO_API_KEY" \
  -H "Content-Type: application/json" \
  -d @payloads/nano-banana-3-text-to-image.json
```

Status polling and the other modes are in [curl/generate.md](curl/generate.md).

## Example requests

Every file in [`payloads/`](payloads) is a complete request body with public input media, so it runs as-is.

| File | Mode | Settings | Credits |
| --- | --- | --- | --- |
| [`nano-banana-3-text-to-image.json`](payloads/nano-banana-3-text-to-image.json) | Text-to-image | 16:9, 2K, PNG | 6 ($0.03) |
| [`nano-banana-3-edit.json`](payloads/nano-banana-3-edit.json) | Edit, 1 reference image | `size` auto, 1K, JPEG | 4 ($0.02) |
| [`nano-banana-3-mask-edit.json`](payloads/nano-banana-3-mask-edit.json) | Mask edit | 16:9, 2K, PNG | 6 ($0.03) |
| [`nano-banana-3-transparent-png.json`](payloads/nano-banana-3-transparent-png.json) | Transparent mascot | 1:1, 2K, RGBA PNG | 6 ($0.03) |
| [`nano-banana-3-8k.json`](payloads/nano-banana-3-8k.json) | 8K text-to-image | 16:9, 8K, JPEG | 30 ($0.15) |
| [`nano-banana-3-banner-8x1.json`](payloads/nano-banana-3-banner-8x1.json) | Ultra-wide banner | 8:1, 4K, JPEG | 10 ($0.05) |
| [`nano-banana-3-web-search.json`](payloads/nano-banana-3-web-search.json) | Web-search grounding | `size` auto, 1K, PNG | 4 ($0.02) |

The mask example uses [`base-room.png`](https://storage.poyo.ai/launch/nano-banana-3/base-room.png) as `image_urls[0]` and [`mask-vase.png`](https://storage.poyo.ai/launch/nano-banana-3/mask-vase.png) as the mask: the white area over the vase is repainted and the rest of the room is kept.

## Input modes

| Mode | Selected when |
| --- | --- |
| Text-to-image | `image_urls` is omitted |
| Reference editing and composition | `image_urls` has 1–14 URLs |
| Mask editing | `image_urls` and `mask_url` are both set; `image_urls[0]` is the base image |

Refer to reference images in the prompt by order (image 1, image 2, and so on), and say what changes and what stays the same. For mask editing, white areas of the mask are editable and black areas are preserved.

## Request fields

| Field | Requirement | Meaning |
| --- | --- | --- |
| prompt | required | 3–20,000 characters after trimming whitespace. |
| image_urls | optional | 1–14 public HTTP or HTTPS image URLs. Selects editing. Always an array, even for one image. |
| mask_url | optional | Public URL of a lossless binary black-and-white PNG. Needs `image_urls`; must match the EXIF-oriented size of `image_urls[0]`. |
| size | optional | `auto` (default), `1:1`, `2:3`, `3:2`, `3:4`, `4:3`, `4:5`, `5:4`, `9:16`, `16:9`, `21:9`, `4:1`, `1:4`, `8:1`, or `1:8`. |
| resolution | optional | `1K` (default), `2K`, `4K`, or `8K`. Uppercase. |
| background | optional | `auto` (default), `transparent`, or `opaque`. `transparent` needs `png` at 1K, 2K, or 4K. |
| enable_web_search | optional | Real-time web search grounding. Default `false`. |
| output_format | optional | `png` or `jpeg`. Default `png` at 1K–4K; 8K uses `jpeg`. |

## Pricing

Billing is per image and depends on the output resolution. 1 credit = $0.005.

| Resolution | 1K | 2K | 4K | 8K |
| --- | --- | --- | --- | --- |
| `nano-banana-3` | 4 credits ($0.02) | 6 credits ($0.03) | 10 credits ($0.05) | 30 credits ($0.15) |

The same prices apply to text-to-image, reference editing, and mask editing. Credits are charged only when the task succeeds. Confirm current prices on the [model page](https://poyo.ai/models/nano-banana-3?utm_source=github&utm_medium=readme&utm_campaign=nano-banana-3-api).

## Writing Nano Banana 3 prompts

- **Say what stays:** for edits, list what must not change (layout, lighting, other objects) as well as the change.
- **Use a mask for local changes:** when only one object should change, paint it white in a mask the same size as the base image and keep the prompt about that object.
- **Transparent assets:** describe an isolated subject "on a transparent background" and set `background` to `transparent`, `output_format` to `png`, and `resolution` to 1K, 2K, or 4K.
- **Draft small, finish large:** iterate at 1K, then rerun the final prompt at 4K or 8K.
- **Current facts:** turn on `enable_web_search` when the image depends on today's information, such as weather, scores, or recent products.

## Async production flow

```text
submit -> persist data.task_id -> poll during development -> receive callback_url webhook in production
```

Treat `finished` and `failed` as terminal states. A finished task returns one file with `file_url` and `file_type: "image"`. Copy outputs to your own storage after the task finishes.

## FAQ

**How much does the Nano Banana 3 API cost?** 4 credits ($0.02) per image at 1K, 6 credits ($0.03) at 2K, 10 credits ($0.05) at 4K, and 30 credits ($0.15) at 8K.

**Do I need a separate model ID for editing or masks?** No. Add `image_urls`, and optionally `mask_url`, to a `nano-banana-3` request.

**How many reference images can I send?** Up to 14 in `image_urls`. With a mask, `image_urls[0]` is the image being edited.

**Can it make transparent PNGs?** Yes. Set `background` to `transparent` and `output_format` to `png` at 1K, 2K, or 4K. 8K output is JPEG only.

**How long does a request take?** In PoYo tests, about 12–18 seconds at 1K, 18 seconds at 2K, 24 seconds at 4K, and 42 seconds for an 8K JPEG. Times vary with load and settings.

## Repository map

- [`payloads/`](payloads) — complete request bodies for each mode
- [`python/generate.py`](python/generate.py) — standard-library Python example
- [`node/index.mjs`](node/index.mjs) — dependency-free Node.js example
- [`curl/generate.md`](curl/generate.md) — copy-paste cURL requests
- [`docs/production-notes.md`](docs/production-notes.md) — limits and rollout checklist

## Related repositories

- [Nano-Banana-Pro-API](https://github.com/PoyoAPI/Nano-Banana-Pro-API) — the previous Nano Banana Pro model
- [GPT-Image-2.6-API](https://github.com/PoyoAPI/GPT-Image-2.6-API) — OpenAI's GPT Image 2.6
- [Seedream-5.5-API](https://github.com/PoyoAPI/Seedream-5.5-API) — Seedream 5.5 with transparent PNGs and layer decomposition
- [awesome-poyo-api](https://github.com/PoyoAPI/awesome-poyo-api) — every PoYo model repository in one list
- [poyo-devtools](https://github.com/PoyoAPI/poyo-devtools) — PoYo CLI, MCP bridge, and Agent Skill

## Links

- [Nano Banana 3 API on PoYo](https://poyo.ai/models/nano-banana-3?utm_source=github&utm_medium=readme&utm_campaign=nano-banana-3-api)
- [Nano Banana 3 API reference](https://docs.poyo.ai/api-manual/image-series/nano-banana-3?utm_source=github&utm_medium=readme&utm_campaign=nano-banana-3-api)
- [File upload for local images and masks](https://docs.poyo.ai/api-manual/file-series/upload-url?utm_source=github&utm_medium=readme&utm_campaign=nano-banana-3-api)
- [PoYo model catalog](https://poyo.ai/models?utm_source=github&utm_medium=readme&utm_campaign=nano-banana-3-api)

## License

MIT
