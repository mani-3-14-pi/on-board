# MealMate — Antigravity Development Handover (Revised)

## Purpose

This document is the implementation handover for the existing Flutter food-delivery application. The senior implementation pass has established the major foundations for the first four product phases, which are now designated as **major foundation implemented; production completion pending validation and data integration**:

1. Location & Address.
2. Home Screen.
3. Search, Filters & Sorting.
4. Restaurant Details.

Authentication is already substantially implemented and must be preserved. Antigravity should complete the smaller UI, data, testing, and integration tasks listed below. Do not rewrite working authentication or replace existing repositories without a demonstrated need.

---

## Current implementation status

| Phase | Better status wording | What is currently implemented / pending |
|---|---|---|
| **Location & Address** | Core GPS and saved-address foundation implemented. | **Implemented**: GPS permission flow, current GPS location, reverse geocoding, delivery-location chip, saved-address model, Firestore address repository, address book screen, add/edit/delete/set-default actions, active-address selection, manual text entry, and owner-scoped Firestore rules.<br>**Pending**: Map picker, address search, coordinate validation, default restoration on startup, and delivery-radius validation. |
| **Home Screen** | Browse foundation implemented. | **Implemented**: Authenticated browse screen, location header, search bar, category carousel, promotional banner, Firestore catalog stream, item cards, pull-to-refresh, loading/error/empty states, sign-out, and category navigation.<br>**Pending**: Several sections in the product brief—nearby, recommended, recently ordered, trending, and real availability—are not implemented because the data model does not support them. |
| **Search** | Local catalog search implemented. | **Implemented**: Search is case-insensitive and matches item title, restaurant name, and cuisine. Search input can be cleared.<br>**Pending**: Restaurant-level search, category suggestions, local search history, and server-side search. |
| **Filters & Sorting** | Local rating, delivery-time, offer, and sorting behavior implemented. | **Implemented**: Minimum rating, maximum delivery time, offers-only filtering (where `badge != null`), relevance, rating, delivery-time, low-to-high price, and high-to-low price sorting.<br>**Pending**: Price filter UI control (currently in provider but missing in bottom sheet UI), distance, dietary, and true availability filters. |
| **Restaurant Details** | Item-backed preview implemented. | **Implemented**: Catalog cards navigate to `/restaurant-details` using `GoRouter`'s `state.extra` with a `CatalogItem`. Display banner image, name, rating, time, cuisine, price, featured item, and info boundary.<br>**Pending**: Full restaurant entity, restaurant collection, repository, menu categories, operating hours, reviews, delivery fee, minimum order, and restaurant availability. |

---

## Important constraints

1. **Item-Backed Preview vs Full Details**:
   The current `/restaurant-details` route depends on passing a `CatalogItem` via `state.extra`. This is an item-backed preview, not a full restaurant-details implementation. Passing objects via route extras fails on deep links, refreshes, or app relaunches. Antigravity must migrate to a stable route parameter like `/restaurants/:restaurantId`.
2. **Catalog Model & Contract**:
   The current Firestore catalog model is item-centric. To support full details, define the relationship:
   ```text
   restaurants/{restaurantId}
   items/{itemId}
     restaurantId: string
   ```
   Do not query or group restaurants by name display string.
3. **Active Location Precedence**:
   - If the user explicitly selects a saved address, display that active address.
   - If no saved address is selected, display the current GPS result.
   - If neither exists, display the permission/setup state.
   - Persisted **default address** is loaded from Firestore on app startup / auth change and set as the active address. **Active delivery address** is the runtime selection.
4. **Offers-Only Terminology**:
   Current offers filtering is simply `badge != null`. It does not validate a real campaign, discount amount, expiry date, or coupon.
5. **Search State Behavior**:
   Search is local filtering over the already streamed catalog. No pagination or server-side full-text search exists.
6. **No-Invent List**:
   Antigravity must not claim completion for payment checkout, cart, coupons, orders, order tracking, rider tracking, WebSockets, push notifications, reviews, favorites, or real restaurant operating hours unless those features are explicitly implemented with matching schemas, repositories, and rules.

---

## Dependency order

1. Stabilize authentication, user identity, and address data validation.
2. Finalize address database contract and active-location precedence/restoration.
3. Finalize restaurant and menu schemas, then seed Firestore.
4. Implement restaurant details from stable IDs with dynamic route loading states.
5. Add server-backed filters only after the schema supports them.
6. Add cart and checkout only after restaurant/item identity is stable.

---

## Antigravity task order

### Task 1 — Stabilize and test the Location & Address phase

* **Status**: Foundation implemented; testing pending.
* **Allowed files**:
  - `lib/features/location/domain/saved_address.dart`
  - `lib/features/location/data/address_repository.dart`
  - `lib/features/location/presentation/providers/address_providers.dart`
* **Required behavior**:
  - Implement strict validation for `SavedAddress`: non-empty label, non-empty fullAddress, normalized phone (if provided), supported label values (Home, Work, Other), and coordinates validation.
  - Implement default address restoration on authentication success and app startup.
  - Implement transactional safety or batch commit for setting a default address to avoid double-default concurrency issues.
* **Do not change**:
  - Existing core GPS permission handling.
* **Acceptance criteria**:
  - An unauthenticated user receives an empty address stream and cannot access address data.
  - When a user logs in, the default address is restored as active.
* **Tests**:
  - Unit tests for address serialization, default-address exclusivity, and validation.
  - Mock tests for GPS permissions: first request, permission denied, permission permanently denied, location services disabled, successful GPS lookup, reverse-geocoding failure, and timeout.

---

### Task 2 — Add the Location & Address UI improvements

* **Status**: Not started.
* **Allowed files**:
  - `lib/features/location/presentation/screens/address_book_screen.dart`
  - `lib/features/location/presentation/widgets/location_chip.dart`
* **Required behavior**:
  - Improve form text inputs, spacing, and error styling in the address book edit dialog.
  - Add a visible confirmation dialog before deleting an address.
  - Add confirmation snackbars after save, edit, delete, and default-address setting actions.
  - Ensure the selected active address is instantly reflected in the location chip after pop.
* **Acceptance criteria**:
  - User is prompted "Are you sure you want to delete this address?" before deletion occurs.
  - Location chip reflects the chosen address correctly.

---

### Task 3 — Complete Home Screen content using real data only

* **Status**: Foundation implemented; polish pending.
* **Allowed files**:
  - `lib/features/catalog/presentation/screens/browse_screen.dart`
* **Required behavior**:
  - Disable the notification bell icon button or show a clear "Notifications coming soon" tooltip/dialog.
  - Improve responsive spacing and add semantic accessibility labels for all icon buttons.
  - Refactor browse screen by extracting `CategoryCarousel` and `CatalogItemList` into separate, reusable widgets.
  - Add an error state retry action to the category carousel.
  - Rephrase promotional banner text to avoid implying checkout/coupons are functional.
* **Acceptance criteria**:
  - App is fully accessible via Screen Readers (accessibility labels present).
  - Spacing is correct on both small and large device profiles.

---

### Task 4 — Complete Search details

* **Status**: Foundation implemented.
* **Allowed files**:
  - `lib/features/catalog/presentation/screens/browse_screen.dart`
  - `lib/features/catalog/presentation/providers/catalog_providers.dart`
* **Required behavior**:
  - Debounce search input (300ms delay) before invoking local catalog filtering.
  - Add clear search action button with accessible Semantics.
  - Persist recent search queries locally (using memory-based list or shared preferences) and show them when focusing the search field.
* **Tests**:
  - Widget and unit tests for search matching: title, restaurant name, cuisine matching, case-insensitive logic, empty queries, and no-results view.

---

### Task 5 — Complete Filters & Sorting UI polish

* **Status**: Foundation implemented.
* **Allowed files**:
  - `lib/features/catalog/presentation/screens/browse_screen.dart`
  - `lib/features/catalog/presentation/providers/catalog_filters.dart`
* **Required behavior**:
  - Update the filter bottom sheet UI to expose the maximum price filter control (supported in provider but currently missing in layout).
  - Fix any layout alignment issues in the sheet.
* **Tests**:
  - Unit/widget tests verifying all combinations of rating, delivery time, offers-only, and sorting.

---

### Task 6 — Complete Restaurant Details with stable route parameters

* **Status**: Item-backed preview implemented.
* **Allowed files**:
  - `lib/features/catalog/presentation/screens/restaurant_details_screen.dart`
  - `lib/core/router/app_router.dart`
  - `lib/main.dart` (Firestore seeding)
  - `firestore.rules`
* **Required behavior**:
  - Create the `Restaurant` domain model and populate a new `restaurants/{restaurantId}` Firestore collection during app startup seeding.
  - Add `restaurantId` to `CatalogItem` and update seeder items.
  - Update the `/restaurant-details` route to accept a stable ID parameter: `/restaurants/:restaurantId`.
  - Fetch restaurant details in the screen using a new Firestore repository.
  - Query and display the restaurant's menu items using `restaurantId` filter.
  - Implement full loading, not found, inactive/closed, menu loading failure, empty menu, invalid ID, and back-navigation states.
* **Do not change**:
  - Security rules for other collections.
* **Acceptance criteria**:
  - Relaunching the app directly on the restaurant route loads details correctly.
  - Real address, reviews count, delivery fee, minimum order, and opening hours are loaded from the database and displayed.

---

## Validation and completion

Static analysis completed without Dart errors but reported informational deprecation/style diagnostics. Full automated tests still require a separate successful run in the development environment. Antigravity must not mark the project production-ready until `flutter analyze` and `flutter test` both complete successfully.

To verify, run:
```bash
flutter analyze
flutter test
```
And perform the manual authenticated journey (login, permit location, add address, set default, search/filter, open restaurant via stable route, sign out).
