# Staff content editing (WEVE-31)

Use the existing information panels; their descriptions and displayed text are generated from the central JSON when Luanti loads the mod. Legacy signs placed in the original world are preserved.

1. Back up the repository and stop the running world. Open `3351 Project - TEB/worldmods/weve_tour/pois.json` in a text editor. Find the record by its P01–P12 ID.
2. Edit its `name`, `description` or verified `program_url`. Keep IDs, positions and JSON syntax intact. Add only approved photos to `textures/photos` and set `photo` to the filename, plus `photo_source` and `photo_permission` to the actual provenance and permission. Keep `photo` empty when no image is available.
3. From the repository root run `python tests/sync_companion.py`, then `python tests/check_content.py`. Fix errors before continuing; the first command regenerates the companion from the source file.
4. Restart Luanti. The information nodes are registered from the updated record and the right-click panel renders the revised text. If an information node was never installed, a world administrator can use `/weve_install` on a backup.
5. Open the updated panel and the browser companion. Confirm the changed text matches in both, and check an unrelated POI. Save the verified change and evidence with the release.

The separate `companion/data.js` is generated, so do not edit it directly. An older legacy sign can retain its original text; the current WEVE info panel is the maintained interface.
