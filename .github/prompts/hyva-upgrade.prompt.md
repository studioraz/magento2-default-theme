---
mode: agent
description: Upgrade studioraz/magento2-default-theme to a target Hyvä version using 3-way merge
---

Execute the Hyvä theme upgrade workflow defined in [SKILL.md](../skills/hyva-upgrade/SKILL.md).

1. Read `.github/skills/hyva-upgrade/SKILL.md` completely first.
2. Run `.github/skills/hyva-upgrade/scripts/hyva-3way-merge.sh` using the baseline in `.hyva-version` and the requested target version.
3. Never overwrite `"replace"`, `"name"`, `studioraz/*`, or `snowdog/*` in `composer.json`.
4. Pause and ask me with `Option A / Option B / Option C` choices whenever a conflict involves custom StudioRaz markup, Alpine.js logic, icon replacements, or removed upstream Composer packages.
5. Finish by running `npm install && npm run build` in `web/tailwind`, linting modified `.phtml` files with `php -l`, updating `.hyva-version`, and outputting a targeted QA checklist.