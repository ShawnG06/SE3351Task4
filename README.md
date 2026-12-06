# WEVE campus tour

Open `3351 Project - TEB` in Luanti. This repository retains its established world directory rather than renaming it to `world`.

- `/weve_tour`: twelve-destination board, available to ordinary players.
- `/weve_hub`: safe return to the courtyard hub.
- `/weve_install`: server-only placement of board, directory, three return pads and POI information panels. Occupied/protected placements are skipped and counted. Run once after loading, then review its count. Existing signs are preserved.
- `/weve_verify`: list configured destinations.

The travel system loads destination mapblocks, checks for a full safe floor and two air nodes, and refuses travel if no safe landing exists. Test every destination in the actual world before accepting the tour. Nearby safe landing search may adjust the arrival position.

## Content

`3351 Project - TEB/worldmods/weve_tour/pois.json` is the central coordinate and metadata source, loaded by `config.lua`. P05–P08 reuse SEB metadata and stored relocated origin. P09–P12 are based on the actual ACEB sign metadata in the saved map. P01–P04 describe existing TEB entrances and corridors; these are proposed tour labels, not surveyed room names. ACEB floor numbering requires review.

Add approved photographs under `textures/photos`, set the POI's `photo` filename, and regenerate `companion/data.js` using `python tests/sync_companion.py`. Empty photo/reference fields are deliberately shown as unavailable. Existing SEB reference URLs were retained without claiming current verification. No laboratory photographs were supplied; the SEB PNGs are information labels.

## Companion

Open `companion/index.html` directly in a browser. It supports text search and building filtering without a server. It is local static HTML/CSS/JavaScript; hosting is not configured.

## Validation and evidence

Run `python tests/check_content.py` and `node --check companion/script.js`. Database snapshots and pre-change world settings are under `evidence/sprint2/backup-*`. Runtime installation, collision, forged forms, disconnect/reconnect and all twelve travel routes need engine verification. Existing SEB/TEB visit commands now route through the same safe landing checks.

## Engine verification

Luanti 5.17.0 loaded the mod successfully. All twelve destination landing searches passed, a solid-wall test was rejected, and three return pads and the board were placed in the isolated runtime world. The actual world installation receipt is in `evidence/sprint2/install.log`. Manual visual and player interaction review remains.

## Sprint 3 handover resources

- [Visitor guide](docs/user-help.md)
- [Staff content editing in five steps](docs/content-editing.md)
- [Maintainer and release guide](docs/maintainer-guide.md)
- [Five-user test protocol](docs/usability-test.md)
- [Final review and handover worksheet](docs/final-review.md)
