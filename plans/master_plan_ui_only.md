# MealMate UI-Only Master Plan

## Objective

Build a complete, professional, fully navigable food delivery application interface in Flutter using local mock data only. The application must look and behave like a finished product for demonstration and assessment purposes, but it must not call Firebase, Firestore, payment APIs, maps, notifications, or any other backend service.

Every backend action will be represented with a realistic UI interaction: mock login, mock OTP, restaurant search, category filters, restaurant details, menu browsing, cart updates, address selection, checkout, order confirmation, live order tracking, order history, favorites, profile, settings, and empty/error states.

> **Important scope rule:** The app should have no working backend features. All data and state remain in memory and reset when the app restarts.

---

## Product direction

MealMate is a warm, premium food-delivery experience. The visual design should communicate freshness, convenience, and trust. Use a light cream background, deep charcoal text, coral-orange primary actions, generous whitespace, rounded cards, strong food imagery, clear labels, subtle shadows, and purposeful micro-interactions.

The app should feel more like a finished product than a collection of sample widgets. Each screen must have a clear hierarchy, meaningful copy, deliberate spacing, and complete states for loading, empty results, errors, success, and disabled actions.

---

## Technical approach

Use a feature-first Flutter structure with a central theme and local mock repositories. Firebase packages may remain in `pubspec.yaml` for later work, but they must not be initialized or called in the UI-only build.

| Area | UI-only implementation |
|---|---|
| Authentication | Mock phone number and OTP; any valid-looking number advances to OTP, and `000000` verifies successfully |
| Data | Static in-memory restaurant, category, menu, address, and order models |
| State | Stateful widgets, ChangeNotifier, or Riverpod local providers; no network state |
| Navigation | go_router or standard Navigator with visible route transitions |
| Images | Bundled assets if available, otherwise safe remote placeholders with fallbacks or gradient/icon artwork |
| Payments | Mock payment selection; checkout produces a simulated order |
| Maps | Styled static delivery map panel or illustrated route, not real location tracking |
| Notifications | In-app notification list with mock unread states |
| Persistence | None; reset on app restart |

---

## Complete screen map

### Entry and authentication

| Screen | Purpose | Main interactions |
|---|---|---|
| Welcome / onboarding | Introduce MealMate value proposition | Continue, skip, view next slide |
| Login | Collect phone number | Choose country code, enter phone, send mock OTP |
| OTP verification | Verify mock code | Enter six digits, resend, change number, verify |
| Location permission | Explain delivery location value | Allow visually, enter address manually, skip |

### Main customer experience

| Screen | Purpose | Main interactions |
|---|---|---|
| Home / Browse | Discover food and restaurants | Search, select category, open banner, open restaurant, open cart |
| Search results | Display food and restaurant matches | Search, filter, sort, open result, clear search |
| Categories | Browse by cuisine | Select category, scroll category list, open restaurant results |
| Restaurant details | View restaurant identity and menu | Favorite, filter menu, add item, open cart |
| Food item details | Customize an item | Select options, add notes, adjust quantity, add to cart |
| Cart | Review order | Adjust quantity, remove item, add promo, continue checkout |
| Address selection | Choose delivery location | Select saved address, add mock address, edit address |
| Checkout | Confirm payment and totals | Select payment method, apply coupon, place order |
| Order success | Confirm order creation | View order, return home |
| Live order tracking | Show order progress | View status timeline, contact restaurant mock action |

### Account and retention

| Screen | Purpose | Main interactions |
|---|---|---|
| Orders | List current and past orders | Open active order, reorder, view details |
| Order details | Show items, total, status, address | Track order, reorder, rate order |
| Favorites | Saved restaurants and dishes | Remove favorite, open restaurant |
| Profile | Customer account hub | Edit profile, addresses, payment, preferences |
| Edit profile | Update mock profile details | Save changes locally |
| Saved addresses | Manage delivery addresses | Add, edit, delete, select default |
| Notifications | Show mock app updates | Mark read, open related order |
| Settings | Preferences and support | Toggle preferences, open help, sign out to Login |
| Help center | Answer common questions | Expand FAQ, contact support mock action |

---

## Navigation model

Use a five-tab customer shell after authentication:

```text
Home       → Browse restaurants and promotions
Categories → Explore cuisines
Orders     → Current and past orders
Favorites  → Saved restaurants and dishes
Profile    → Account, addresses, settings, support
```

The cart should be accessible persistently from Home, Categories, Search Results, Restaurant Details, and Food Item Details. Display a floating cart summary when the cart contains at least one item.

Use route transitions that feel intentional. Prefer a short fade or slide for full screens and a bottom sheet for item customization, filters, address selection, and checkout summaries.

---

## Mock data requirements

Create local models and seed data for:

- At least six cuisine categories.
- At least eight restaurants with different cuisines, ratings, delivery times, fees, distance, open status, and badges.
- At least four menu sections per restaurant.
- At least twelve food items with images, prices, descriptions, dietary labels, and customization options.
- At least three saved addresses.
- At least three mock orders in different statuses.
- At least four notifications.
- At least five favorite restaurants or dishes.

Use realistic names, descriptions, prices, ratings, and status copy. Avoid placeholder text such as “Restaurant 1” or “Lorem ipsum”.

---

## Shared design system

Define the following tokens centrally:

| Token group | Direction |
|---|---|
| Primary | Coral-orange for CTAs and active states |
| Ink | Deep charcoal for headings and body emphasis |
| Muted text | Cool gray for supporting copy |
| Background | Warm off-white or cream |
| Surface | White cards with soft borders |
| Success | Fresh green |
| Warning | Amber |
| Radius | 12 px fields, 16 px controls, 20–28 px cards |
| Spacing | 4/8/12/16/24/32/48 rhythm |
| Typography | Display headline, strong section heading, readable body, compact labels |
| Motion | 150–250 ms for micro-interactions; no distracting animation |

Every shared component must support the brand theme, touch-friendly sizing, and accessibility labels.

Required shared components include `MealMateLogo`, `PrimaryButton`, `SecondaryButton`, `AppTextField`, `SearchField`, `SectionHeader`, `CategoryChip`, `CategoryCard`, `RestaurantCard`, `FoodItemCard`, `PromoBanner`, `RatingBadge`, `PriceText`, `QuantityStepper`, `CartBar`, `OrderStatusTimeline`, `EmptyStateView`, `ErrorStateView`, `LoadingSkeleton`, `AppBottomNavigation`, and `ConfirmationSheet`.

---

## Detailed screen requirements

### Home / Browse

The Home screen should contain a location header, greeting, notification button, search field, promotional hero banner, horizontally scrolling categories, popular restaurants, nearby restaurants, and a persistent cart bar when applicable.

The layout should use a single scroll view with clear section rhythm. Restaurant cards should show image, badge, restaurant name, cuisine, rating, delivery time, delivery fee, and favorite affordance. Selecting a category should visually update the active chip and filter the local restaurant list.

### Categories

Display a two-column or responsive grid of cuisine cards. Each card should have a strong visual color, icon or image, cuisine name, and restaurant count. Selecting a category opens filtered Search Results or updates the category context in Home.

### Search Results

Show the entered search term, result count, sort and filter controls, and restaurant/food result cards. Include a deliberate empty state when no search matches are found. Search should operate on local mock names, cuisines, descriptions, and food item titles.

### Restaurant Details

Use a large hero image or branded hero panel, restaurant name, rating, delivery estimate, cuisine tags, favorite button, and a segmented menu section list. Menu item cards should show image, item name, description, dietary tag, price, and add button.

### Food Item Details

Open as a bottom sheet or full-screen detail view. Show large image, name, description, price, customization groups, optional notes field, quantity stepper, and total-aware Add to Cart button. The button should visibly update its label or show a success confirmation after adding.

### Cart

Show the selected restaurant, cart items, quantity steppers, remove actions, subtotal, delivery fee, service fee, discount, total, promo-code field, and Continue to Checkout button. If empty, show an illustrated empty-cart state and a Browse Food action.

### Checkout

Use a clean order-summary layout. Include delivery address, delivery instructions, payment method, coupon area, pricing breakdown, and a primary Place Order button. Placing an order should show a short mock processing state, then navigate to Order Success.

### Order Success and Tracking

Order Success should use strong confirmation treatment, order number, estimated arrival time, summary, and View Order button. Tracking should show a visual timeline with statuses such as Order Confirmed, Preparing, Picked Up, and On the Way. Use mock progress and allow a simulated status update button only if useful for demonstration.

### Orders

Use active and past order sections. Each order card should show restaurant, items summary, amount, date, status badge, and actions such as Track Order or Reorder. Include a meaningful empty state if the local order list is cleared.

### Profile and settings

Create a professional account screen with avatar, phone number, quick links, saved addresses, payment methods, notifications, help, and sign-out. Toggles and list rows should have clear icons, labels, and trailing controls.

---

## Mock interaction rules

| Interaction | UI-only behavior |
|---|---|
| Send OTP | Show a brief loading state, then navigate to OTP |
| Verify OTP | Accept `000000`; show error for any other six-digit code; accept a test bypass button only in debug/demo context if needed |
| Search | Filter in-memory data immediately |
| Favorite | Toggle favorite icon and show a small confirmation message |
| Add to cart | Update in-memory cart and show cart bar |
| Quantity changes | Recalculate subtotal and total immediately |
| Apply coupon | Apply a local mock discount such as `MEAL10` |
| Place order | Show loading, create local order, navigate to success |
| Track order | Show static or locally simulated timeline |
| Sign out | Clear mock session and return to Login |
| Network error | Use a demo-only error state action when needed; no actual network call |

---

## Required UI states

Every data-driven screen should demonstrate at least one complete state in addition to its populated state.

| State | Required presentation |
|---|---|
| Loading | Branded skeleton cards or a compact progress treatment |
| Empty | Illustration/icon, clear explanation, and useful next action |
| Error | Human-friendly explanation and retry or return action |
| Success | Confirmation or completion treatment |
| Disabled | Reduced emphasis with preserved readability |
| Selected | Strong but accessible active state |
| Pressed | Short visual response |
| Validation error | Inline field message with correction guidance |

---

## UI quality checklist

The implementation should be reviewed visually on small and large phone sizes. Check for overflow with long restaurant names, long food descriptions, keyboard-open Login and OTP states, large text settings, dark backgrounds behind white text, and empty cart/order states.

The final UI should have consistent padding, no accidental default purple colors, no raw debug text, no generic Flutter counter content, no clipped images, no invisible buttons, no dead-end screens, and no interaction that appears clickable without a response.

Use semantic labels for icons and buttons, maintain sufficient color contrast, and keep tap targets comfortably large. Ensure that the most important action is visually obvious on every screen.

---

## Suggested build order

```text
1. Remove Firebase initialization from the UI-only entry point.
2. Create the professional theme and shared components.
3. Create mock models, repositories, and app session/cart state.
4. Create the navigation shell and bottom navigation.
5. Complete Login and OTP using mock authentication.
6. Build Home/Browse with realistic local data.
7. Build Categories and Search Results.
8. Build Restaurant Details and Food Item Details.
9. Build Cart and Checkout.
10. Build Order Success, Tracking, Orders, and Order Details.
11. Build Favorites, Profile, Addresses, Notifications, Settings, and Help.
12. Add empty, error, loading, and success states.
13. Run format, analyzer, tests, and visual device checks.
```

---

## Definition of done

The UI-only app is complete when a reviewer can start at Login, enter a mock phone number, verify with `000000`, browse the Home screen, filter categories, search for food, open a restaurant, customize a dish, add it to the cart, complete mock checkout, see order confirmation and tracking, view Orders, Favorites, and Profile, and return to Login through sign-out.

The app must be visually consistent, responsive, polished, and fully navigable. No screen should require Firebase, a real SMS, a Firestore document, a payment account, GPS permission, a map API, or a notification service.

## Final architecture principle

> Build the experience first. Keep the UI independent from Firebase so the entire app can be reviewed, demonstrated, and scored before backend integration begins.
