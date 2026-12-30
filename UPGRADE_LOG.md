# Hyva Upgrade Log

## [1.5.2 -> 1.5.5] - 2026-12-08

### Merge stats

- Auto-merged: 109 files.
- Added: 3 files.
- Manually resolved: 42 conflicts.
- Special cases: 0.
- Merge sandbox: `/tmp/hyva-upgrade-W4BGTN`.

### Key Decisions

- `composer.json`: retained `hyva-themes/magento2-graphql-tokens`, `hyva-themes/magento2-graphql-view-model`, and the Magento GraphQL module requirements. Option A was selected because `Snowdog_Menu/templates/hyva-topmenu-mobile/menu.phtml` still calls `/graphql`.
- `Magento_Bundle/templates/catalog/product/view/type/bundle/option/select.phtml`, `Magento_Catalog/layout/catalog_category_view.xml`, and `Magento_Catalog/layout/catalog_list_item.xml`: preserved StudioRaz label styling, description placement, and list item blocks while adopting 1.5.5 templates and paths.
- `Magento_Catalog/templates/product/list/toolbar/sorter.phtml`, `Magento_Catalog/templates/product/slider/product-slider.phtml`, `Magento_Catalog/templates/product/view/addtocart.phtml`, and `Magento_Catalog/templates/product/view/addtocompare.phtml`: adapted the custom sorter, loading state, and button styling to 1.5.5 APIs and Lucide methods while retaining the StudioRaz Swiper slider autoplay and no-pager behavior.
- `Magento_Catalog/templates/product/view/addtowishlist.phtml`, `Magento_Catalog/templates/product/view/attributes.phtml`, `Magento_Catalog/templates/product/view/breadcrumbs.phtml`, `Magento_Catalog/templates/product/view/options/type/text.phtml`, `Magento_Catalog/templates/product/view/price.phtml`, and `Magento_Catalog/templates/product/view/product-info.phtml`: preserved custom feedback, layout, breadcrumb behavior, purchase controls, and visual treatment while adopting server-side JSON-LD, `x-html-safe`/`x-text`, and 1.5.5 product markup.
- `Magento_ConfigurableProduct/templates/product/view/type/options/configurable.phtml` and `Magento_Swatches/templates/product/view/renderer.phtml`: retained StudioRaz option wrappers and null-safe custom option iteration.
- `Magento_Checkout/templates/php-cart/form.phtml` and `Magento_Checkout/templates/php-cart/item/default.phtml`: migrated the StudioRaz quantity spinner and item design onto the 1.5.5 fieldset/list/article cart structure.
- `Magento_Review/templates/form.phtml`: adopted the upstream server-side review submission while removing obsolete custom GraphQL loading/error state.
- `Magento_Theme/templates/html/cart/cart-drawer.phtml`: preserved the StudioRaz drawer layout, item controls, quantity spinner, OTP checkout behavior, totals, and loading state while adopting safe rendering and the 1.5.4 shortcut-buttons integration.
- `Magento_Theme/templates/messages.phtml`: retained the StudioRaz toast pipeline and integrated upstream timeout/CSP registration.
- `Magento_Theme/layout/default.xml`: retained the custom Ajax cart plugin and added the upstream in-app-browser view-transition block.
- `Magento_Customer/templates/account/dashboard/address.phtml`, `Magento_Customer/templates/account/dashboard/info.phtml`, `Magento_Customer/templates/address/book.phtml`, `Magento_Customer/templates/address/grid.phtml`, `Magento_Sales/templates/order/creditmemo/items.phtml`, and `Magento_Sales/templates/order/invoice/items.phtml`: migrated custom Lucide usages to typed 1.5.5 icon methods while preserving StudioRaz logical-direction classes.
- `Magento_Customer/templates/form/login.phtml` and `Magento_Customer/templates/form/resetforgottenpassword.phtml`: retained the custom login redirect and floating-label design while adopting Lucide icons, CSP registration, and the new reset-submit state.
- `Magento_Customer/templates/header/customer-menu.phtml` and `Magento_Customer/templates/newcustomer.phtml`: adopted the flexible account menu sizing/accessibility and intentionally preserved the StudioRaz removal of the new-customer callout.
- `web/tailwind/components/forms.css`, `web/tailwind/components/messages.css`, `web/tailwind/theme/form.css`, `web/tailwind/theme/page-builder.css`, and `web/tailwind/theme/page-customer.css`: retained StudioRaz design tokens and customer-page behavior while adopting the applicable Tailwind 4 / 1.5.5 layout rules and removing duplicate Page Builder button styling.

### Build & Validation

- `npm install` and `npm run build` completed successfully under Node.js 22 with Tailwind CSS 4.3.5.
- `php -l` completed without errors for all 117 modified `.php` and `.phtml` files.
- Modified XML layouts validated successfully.
- `composer validate --no-check-publish --no-interaction` completed successfully with only the existing unbounded-version warnings.
- No conflict markers remain.
