# Maintainer and release guide

## Layout

- `3351 Project - TEB/`: Luanti world with map database and world configuration.
- `worldmods/weve_tour/` inside the world: canonical POI JSON, configuration loader, teleport/landing logic, information panels, signage and assets.
- `worldmods/campus_teb/` and `worldmods/weve_seb/`: legacy building modules.
- `companion/`: static browser companion. Regenerate its data after every content change.
- `tests/`: content validation and engine scripts. `evidence/sprint2/` contains prior runtime logs and snapshots.

## Build and checks

There is no compilation step. Install Luanti with Minetest Game and Python 3. Run `python tests/sync_companion.py` followed by `python tests/check_content.py` and `node --check companion/script.js` (Node.js required for the last check). Optional regression test: `python tests/check_content_update.py` (requires texlua). Copy the world to a fresh Luanti installation and check the travel board and panels. The supplied historical `tests/install_world.py` uses a developer-specific Windows executable path; use the in-world administrator command instead unless adapting that path locally.

## Manual release acceptance

On a disposable copy, start at the courtyard. Use the board to visit all twelve stops, open each panel and check the labelled destination. Use each of the three return pads. Test a content edit using the content guide; verify an unrelated POI remains unchanged. Check the companion with keyboard navigation. Capture screenshots and attach them to Jira with build SHA and reviewer. A passing automated validation is only one part of the Definition of Done.

## Handover

Provide the exact release commit, zipped world, companion and guides. Confirm the receiving maintainer can run the world and update a record. Record open content gaps and scope limitations. The supplied build has no approved photographs configured, eight missing program references, provisional TEB names and an unresolved ACEB floor label. The 3D browser experience and analytics remain deferred. Obtain approval before publishing real campus images; inspect for identifiable people and restricted spaces.
