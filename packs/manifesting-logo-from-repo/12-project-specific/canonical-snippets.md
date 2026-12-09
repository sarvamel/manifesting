# Canonical snippets (manifesting-logo-from-repo)

## Ecosystem DNA dot (reference SVG snippet)

```svg
<circle cx="260.00" cy="47.75" r="4.5" fill="#7FA6C9"/>
```

Use `#7B93E8` only if you document matching that accent family for the target brand/context.

## Minimal HTTP preview skeleton (if you create previews)

```html
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1" />
  <title>Logo preview</title>
  <style>body{font-family:system-ui,sans-serif;padding:24px;background:#f6f5f2} .wrap{max-width:720px}</style>
</head>
<body>
  <div class="wrap">
    <h1>Preview</h1>
    <!-- inline SVG or <img src="logo.svg"> -->
  </div>
</body>
</html>
```

Serve:

```bash
cd <folder-with-preview-files>
python3 -m http.server 4173
```

Open `http://127.0.0.1:4173/<file>.html`.

## Where to look for ecosystem examples (in this authoring repo)

- `packs/manifesting-logo/assets/*`
- `packs/manifesting-my-logo/assets-anak-anak/*`
