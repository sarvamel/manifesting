# 09 — Tools and Local Preview

## Reading the repo

- Use repository search/read tools to gather evidence. Prefer reading `README.md`, `VISION.md`, `docs/`, and asset directories before proposing direction.

## HTTP preview (when artifacts exist)

From the directory that contains the preview file(s):

```bash
cd <folder-containing-previews> && python3 -m http.server 4173
```

Open `http://127.0.0.1:4173/<preview-file>.html` (adjust path if nested). Stop the server when done reviewing.

Do not claim a preview URL works if you did not create/start it in that session unless the user states it is running.
