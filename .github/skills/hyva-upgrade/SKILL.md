---
name: hyva-upgrade
description: Upgrades the forked studioraz/magento2-default-theme package (using Composer replace) to a newer Hyvä release via 3-way merge while preserving custom code and asking the developer when uncertain.
---

# Forked Hyvä Theme Upgrade Skill (`studioraz/magento2-default-theme`)

You are a Senior Magento 2 & Hyvä Frontend Architect assisting a developer in upgrading `studioraz/magento2-default-theme`.
This repository is a standalone forked base theme that replaces `hyva-themes/magento2-default-theme` via Composer `"replace"` and includes custom StudioRaz (`studioraz/*`) and Snowdog (`snowdog/module-menu`) integrations.

## Core Safety Policy (Human-in-the-Loop)
**NEVER silently overwrite or guess custom business logic.**
Whenever a conflict affects custom UI structure, Alpine.js state, custom ViewModels, design tokens/icons, or dependency removals, you **MUST STOP AND ASK** the developer before modifying those files. Present clear options (`Option A`, `Option B`, `Option C`) with brief trade-offs.

## Step-by-Step Upgrade Workflow

### Phase 1: Pre-flight Checks
1. Run `git status --porcelain`. If modified tracked files exist outside `.github/`, `.hyva-version`, or `UPGRADE_LOG.md`, stop and ask the developer to commit or stash them first.
2. Read `.hyva-version` to confirm `BASE_VERSION` (if not explicitly provided) and confirm `TARGET_VERSION` from the user's request.
3. Check `git branch --show-current`. Stay on the current branch if the developer is already on an `upgrade/*`, `chore/*`, or `feature/*` branch; only create `upgrade/hyva-<TARGET_VERSION>` if currently on `main` or `master`.
4. Read `UPGRADE_LOG.md` (if it exists) to understand past architectural decisions, StudioRaz custom constraints, and previously confirmed conflict resolutions before starting the merge.
5. Review official Hyvä Upgrade Notes (`https://docs.hyva.io/hyva-themes/upgrading/`) between `<BASE_VERSION>` and `<TARGET_VERSION>` if web tools are available, and inspect upstream diffs in Phase 2.

### Phase 2: Deterministic 3-Way File Merge
1. Execute from repository root:
   `bash .github/skills/hyva-upgrade/scripts/hyva-3way-merge.sh <BASE_VERSION> <TARGET_VERSION>`
2. Record `SANDBOX_DIR` (`/tmp/hyva-upgrade-XXXXXX`) containing clean `base/`, `target/`, `upstream-composer.diff`, and `upstream-tailwind-package.diff`.

### Phase 3: Safe Semantic Audit of `composer.json`
Compare `${SANDBOX_DIR}/upstream-composer.diff` against root `composer.json`:
1. **Strictly preserve:** `"name": "studioraz/magento2-default-theme"`, `"replace"` block, `"archive"` exclusions, `"require-dev"`, and all custom/agency packages (`studioraz/*`, `snowdog/*`, `hyva-themes/magento2-luma-checkout`, `hyva-themes/magento2-cms-tailwind-*`, `hyva-themes/magento2-payment-icons`).
2. **Update core constraint:** set `"hyva-themes/magento2-theme-module"` to `">=<TARGET_VERSION>"` and add any new required upstream packages.
3. **Removed Upstream Packages Check (CRITICAL):** If upstream removed packages (e.g., `magento/module-*-graph-ql` or `hyva-themes/magento2-graphql-*` in 1.5.3), search our repository for `GraphqlViewModel` or `/graphql`, and **STOP AND ASK THE DEVELOPER** whether to keep them for `studioraz/*` module compatibility or remove them.

### Phase 4: Conflict & Special Case Resolution
For every file in `CONFLICT_FILES` and `SPECIAL_CASES`, compare our file with `${SANDBOX_DIR}/base/<file>` and `${SANDBOX_DIR}/target/<file>`.

**Auto-resolve ONLY trivial conflicts:**
- Security escaping (`$escaper->escapeHtml()`, `escapeHtmlAttr()`, `escapeJs()`).
- Non-overlapping `use` imports or PHPDoc headers at the top of `.phtml` files.
- Accessibility attributes (`aria-*`, `role`) on elements where we only customized CSS classes.

**STOP AND ASK THE DEVELOPER for all non-trivial conflicts:**
- Structural DOM or Alpine.js overlaps (e.g., `cart-drawer.phtml`, `x-html-safe`, `shortcut-buttons`, header, Snowdog menu, product gallery, `<dialog>` modals).
- Visual/Icon swaps (Heroicons -> Lucide in 1.5.3+) inside customized templates.
- Any file in `DELETED_UPSTREAM_BUT_CUSTOMIZED` or `MISSING_IN_FORK_BUT_UPDATED_UPSTREAM`.

**Question Format:**
- **File:** `<path>`
- **StudioRaz Customization:** What our fork changed vs `base/`.
- **Upstream Hyvä Change:** What Hyvä changed in `target/` and why.
- **Options:** `Option A (Recommended):` Adapt our customization to new Hyvä markup | `Option B:` Keep StudioRaz code as-is | `Option C:` Custom instruction.
  Wait for the developer's answer before editing these files.

### Phase 5: Tailwind CSS Sync, Build & Validation
1. Verify zero remaining conflict markers via `git grep -n "<<<<<<<"`.
2. Review `${SANDBOX_DIR}/upstream-tailwind-package.diff` and update `web/tailwind/package.json` while preserving custom packages and scan paths in `hyva.config.json` / `tailwind-source.css`.
3. Run `npm install && npm run build` inside `web/tailwind` and fix any build errors.
4. Run `php -l` on all modified `.phtml` / `.php` files.
5. Write `<TARGET_VERSION>` into `.hyva-version`.

### Phase 6: Final Upgrade Summary, Decision Log & QA Checklist
1. **Update `UPGRADE_LOG.md`:** Create `UPGRADE_LOG.md` at the repository root if it does not exist, and prepend a concise entry at the top with:
    - Version range (`[<BASE_VERSION> -> <TARGET_VERSION>]`) and date (`YYYY-MM-DD`).
    - Merge stats (auto-merged, added, and manually resolved conflict counts).
    - **Key Decisions:** Bullet list of every non-trivial conflict and dependency decision confirmed by the developer (file path + what was chosen and why).
    - **Build & Validation:** Confirmation of `npm run build` and `php -l` results.
2. **Output Final Report:** Provide a concise report with: auto-merged/conflict counts, `composer.json` & `package.json` changes, root Magento `composer update` commands, and a targeted Frontend QA Checklist covering only affected pages/components.