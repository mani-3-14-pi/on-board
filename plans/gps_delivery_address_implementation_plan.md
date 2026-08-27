# MealMate — GPS and Readable Delivery Address Implementation Plan

## 1. Objective

Implement GPS-based delivery location for MealMate. The app must request permission safely, read the device’s current coordinates, convert those coordinates into a readable address, and use that address visibly in the Browse/Home header.

The feature must never block the complete Home screen. If the user denies permission, disables location services, or the address lookup fails, the app must show a helpful fallback such as **Set delivery location** and keep restaurant discovery usable.

This document is written as a direct handoff for Antigravity to implement.

---

## 2. User experience

When the user opens Browse for the first time, MealMate should explain why location is useful:

> “Allow location access to see restaurants and delivery options near you.”

After permission is granted, the app reads the current position and converts it to a short address. The Browse header then displays something like:

```text
Deliver to
Koramangala, Bengaluru
```

If the location cannot be obtained, the same header remains usable:

```text
Deliver to
Set delivery location
```

Tapping the location chip should retry location or open a future address-selection screen. For this phase, a retry action and a manual fallback are sufficient.

---

## 3. Packages

Add these packages:

```bash
flutter pub add geolocator geocoding permission_handler
```

Package responsibilities:

| Package | Responsibility |
|---|---|
| `geolocator` | Check location services, request permission, and read GPS coordinates |
| `geocoding` | Convert latitude and longitude to a readable placemark/address |
| `permission_handler` | Optional centralized permission UX and settings redirection |
| `flutter_riverpod` | Expose location state to Browse |
| `go_router` | Future location or address routes, if required |

Use `geolocator` as the primary location API. Do not add a second GPS library for the same responsibility.

---

## 4. Platform configuration

### Android

Add the required location permissions to:

```text
android/app/src/main/AndroidManifest.xml
```

Place them directly under the `<manifest>` element:

```xml
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
```

Use foreground location only for this feature. Do not request background location because MealMate only needs the current location while the app is open.

Review the Android target SDK and the permission behavior on the target device. Test on a real Android phone because emulator location behavior can be misleading.

### iOS

Add these keys to:

```text
ios/Runner/Info.plist
```

```xml
<key>NSLocationWhenInUseUsageDescription</key>
<string>MealMate uses your location to show nearby restaurants and delivery options.</string>
```

Only add background location capabilities if a later feature genuinely requires them. They are not required for the onboarding assignment.

### Permission wording

The app should explain the value of location before invoking the operating-system permission dialog. The explanation must be short, clear, and specific to delivery.

---

## 5. Feature-first files

Create these files:

```text
lib/features/device/
├── data/
│   └── location_service.dart
├── domain/
│   └── delivery_location.dart
└── presentation/
    ├── providers/location_providers.dart
    └── widgets/location_chip.dart
```

If the project prefers to keep the location feature under `features/location`, use that name consistently. Do not put GPS logic directly into `browse_screen.dart`.

---

## 6. Domain model

Create an immutable model for the result shown by the UI:

```dart
class DeliveryLocation {
  const DeliveryLocation({
    required this.latitude,
    required this.longitude,
    required this.displayName,
    this.locality,
    this.city,
    this.postalCode,
  });

  final double latitude;
  final double longitude;
  final String displayName;
  final String? locality;
  final String? city;
  final String? postalCode;
}
```

The UI should use `displayName`. Keep the raw coordinates available for future delivery-radius or map features, but do not display raw latitude and longitude to the user.

---

## 7. Location service

Create a service that owns all platform calls. Its public API should be simple:

```dart
abstract interface class LocationService {
  Future<DeliveryLocation> getCurrentDeliveryLocation();
  Future<bool> openLocationSettings();
  Future<bool> openAppSettings();
}
```

The implementation must follow this sequence:

```text
1. Check whether device location services are enabled.
2. Read the current permission status.
3. Request permission if permission has not been granted.
4. Detect denied and permanently denied states.
5. Read the current position with a timeout.
6. Reverse-geocode the coordinates.
7. Build a short readable display name.
8. Return a structured DeliveryLocation.
```

Recommended implementation shape:

```dart
class GeolocatorLocationService implements LocationService {
  @override
  Future<DeliveryLocation> getCurrentDeliveryLocation() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      throw const LocationServicesDisabledException();
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied) {
      throw const LocationPermissionDeniedException();
    }

    if (permission == LocationPermission.deniedForever) {
      throw const LocationPermissionPermanentlyDeniedException();
    }

    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.balanced,
      ),
    ).timeout(const Duration(seconds: 15));

    final placemarks = await placemarkFromCoordinates(
      position.latitude,
      position.longitude,
    );

    final place = placemarks.firstOrNull;
    final displayName = formatPlacemark(place);

    return DeliveryLocation(
      latitude: position.latitude,
      longitude: position.longitude,
      displayName: displayName,
      locality: place?.locality,
      city: place?.locality,
      postalCode: place?.postalCode,
    );
  }
}
```

The exact exception classes may be custom project exceptions. The important requirement is to distinguish disabled services, denied permission, permanently denied permission, timeout, and geocoding failure.

Do not request high-accuracy GPS unless the product needs it. Balanced accuracy is sufficient for showing a neighborhood or city and is better for battery usage.

---

## 8. Readable address formatting

Reverse geocoding may return incomplete or inconsistent placemark fields. Build the display string defensively.

Preferred order:

```text
subLocality → locality → administrativeArea → country
```

For example:

```text
Koramangala, Bengaluru
```

Formatting rules:

- [ ] Remove empty fields.
- [ ] Remove duplicate locality and city values.
- [ ] Limit the visible address to one or two lines.
- [ ] Use ellipsis when the address is too long.
- [ ] Avoid displaying street-level details in the compact header.
- [ ] Keep the full result available for a future address screen.
- [ ] Use `Set delivery location` if no useful placemark field exists.

Example helper:

```dart
String formatPlacemark(Placemark? place) {
  if (place == null) return 'Set delivery location';

  final values = <String>[
    place.subLocality ?? '',
    place.locality ?? '',
    place.administrativeArea ?? '',
  ].map((value) => value.trim()).where((value) => value.isNotEmpty).toList();

  final uniqueValues = <String>[];
  for (final value in values) {
    if (!uniqueValues.any((item) => item.toLowerCase() == value.toLowerCase())) {
      uniqueValues.add(value);
    }
  }

  return uniqueValues.take(2).join(', ').isEmpty
      ? 'Set delivery location'
      : uniqueValues.take(2).join(', ');
}
```

---

## 9. Riverpod state

Create a provider for the service:

```dart
final locationServiceProvider = Provider<LocationService>((ref) {
  return GeolocatorLocationService();
});
```

Create a location state with explicit statuses:

```dart
enum LocationStatus {
  initial,
  explaining,
  loading,
  ready,
  servicesDisabled,
  permissionDenied,
  permissionPermanentlyDenied,
  failed,
}

class LocationState {
  const LocationState({
    this.status = LocationStatus.initial,
    this.location,
    this.message,
  });

  final LocationStatus status;
  final DeliveryLocation? location;
  final String? message;
}
```

Create a notifier that exposes:

- [ ] `loadCurrentLocation()`.
- [ ] `retry()`.
- [ ] `openLocationSettings()`.
- [ ] `openAppSettings()`.
- [ ] Optional `clear()` on logout.

The notifier must prevent duplicate requests while status is loading. It must convert service exceptions into user-facing state without leaking raw platform exception text.

---

## 10. Browse header integration

The location feature is only complete when its result is used in Browse.

The Browse header should contain:

```text
[location icon] Deliver to
                 Koramangala, Bengaluru       [bell]
```

Implement a reusable `LocationChip` widget that renders every state:

| State | Header output | Action |
|---|---|---|
| Initial | `Set delivery location` | Start location request |
| Explaining | Permission explanation sheet/dialog | Continue |
| Loading | `Finding your location…` + shimmer | Disabled while loading |
| Ready | Readable locality/city | Retry or change location |
| Services disabled | `Turn on location services` | Open location settings |
| Permission denied | `Allow location to see nearby restaurants` | Retry permission |
| Permanently denied | `Location permission is off` | Open app settings |
| Failed | `Location unavailable` | Retry |

When Browse opens:

1. Render the screen immediately.
2. Start location loading through the provider.
3. Keep restaurant content visible or show its own independent loading state.
4. Update only the header when location resolves.
5. Never block catalog rendering on GPS success.

The location result may be used in copy such as:

```text
Popular near Koramangala
```

Do not make Firestore catalog loading depend on precise GPS coordinates in this first version.

---

## 11. Permission UX

Use a two-step experience:

### In-app explanation

Before the system dialog, show a small bottom sheet or dialog:

```text
Find food near you
Allow location access to see restaurants and delivery options available in your area.

[Not now] [Allow location]
```

If the user selects Not now, keep Browse usable and show the fallback chip.

### System permission

Only the operating system can show the real permission dialog. The app should never repeatedly show the dialog on every Browse rebuild. Store a short-lived or local flag if needed to avoid repeated explanations.

### Permanent denial

When the platform reports permanent denial, show:

```text
Location permission is turned off for MealMate.
Open Settings to enable it and see nearby delivery options.

[Not now] [Open Settings]
```

---

## 12. Location persistence

For the onboarding version:

- [ ] Keep the latest location in Riverpod memory.
- [ ] Optionally cache the last readable address locally.
- [ ] Do not store exact coordinates in Firestore unless a later requirement needs them.
- [ ] Do not silently track the user in the background.
- [ ] Clear or refresh the location when the user signs out if it is tied to the session.

A cached address can be shown quickly while a fresh location request runs in the background, but label it as the last known delivery area if freshness matters.

---

## 13. Error handling

Map technical failures to clear actions:

| Technical situation | Message | Action |
|---|---|---|
| Location service off | `Turn on location services` | Open location settings |
| Permission denied | `Allow location to see nearby restaurants` | Retry |
| Permanently denied | `Location permission is off` | Open app settings |
| Timeout | `We could not find your location` | Retry |
| Geocoding failure | `Location found, address unavailable` | Retry or use coordinates internally |
| Network-related geocoder issue | `Address lookup failed` | Retry |
| Unknown failure | `Location unavailable` | Retry |

The rest of Browse must continue to work in all of these cases.

---

## 14. Testing plan

### Unit tests

- [ ] Location service returns a formatted address for a complete placemark.
- [ ] Empty placemark fields are removed.
- [ ] Duplicate locality and city names are removed.
- [ ] Missing placemark returns `Set delivery location`.
- [ ] Service-disabled exception maps to the correct state.
- [ ] Permission-denied exception maps to the correct state.
- [ ] Permanently-denied exception maps to the settings state.
- [ ] Timeout maps to a retryable error.
- [ ] Duplicate loading requests are ignored.

### Widget tests

- [ ] Initial location chip displays fallback text.
- [ ] Loading state displays a shimmer or progress indicator.
- [ ] Ready state displays a readable locality/city.
- [ ] Denied state displays an explanatory message.
- [ ] Permanently denied state exposes Open Settings.
- [ ] Retry calls the provider.
- [ ] Browse remains visible when location fails.
- [ ] Long addresses do not overflow.

### Real-device tests

- [ ] Allow location permission.
- [ ] Deny location permission once.
- [ ] Deny permanently.
- [ ] Turn device location services off.
- [ ] Test outdoors and indoors with weak GPS.
- [ ] Test with no network during address lookup.
- [ ] Test on a narrow phone screen.
- [ ] Test after app restart.
- [ ] Test after sign-out and sign-in.

---

## 15. Acceptance criteria

The GPS feature is complete when all of the following are true:

- [ ] Android and iOS location declarations are present for the target platforms.
- [ ] Permission is requested only with a clear explanation.
- [ ] The app checks whether location services are enabled.
- [ ] The app handles denied and permanently denied permission separately.
- [ ] The app reads the current position with a timeout.
- [ ] The app reverse-geocodes the position.
- [ ] The app displays a short readable address in the Browse header.
- [ ] The Browse header updates without rebuilding unrelated content.
- [ ] The user can retry location.
- [ ] The user can open system settings when necessary.
- [ ] Browse remains usable when GPS fails.
- [ ] No raw exception or coordinate string is shown to the user.
- [ ] No background tracking is added.
- [ ] Unit, widget, and real-device checks are completed.

---

## 16. Antigravity implementation order

```text
1. Add geolocator, geocoding, and permission_handler.
2. Add Android location permissions.
3. Add iOS location usage description.
4. Create DeliveryLocation model.
5. Create LocationService abstraction.
6. Implement GeolocatorLocationService.
7. Implement permission and service checks.
8. Implement current-position lookup with timeout.
9. Implement reverse geocoding.
10. Implement defensive readable-address formatting.
11. Create LocationState and Riverpod notifier.
12. Create LocationChip widget.
13. Add the chip to Browse header.
14. Add loading, denied, permanent-denial, disabled, and error states.
15. Add retry and settings actions.
16. Confirm catalog UI is independent of GPS success.
17. Add unit and widget tests.
18. Test on a real Android phone.
19. Run format, analyze, tests, and debug build.
```

## References

[1]: https://pub.dev/packages/geolocator "geolocator package on pub.dev"
[2]: https://pub.dev/packages/geocoding "geocoding package on pub.dev"
[3]: https://pub.dev/packages/permission_handler "permission_handler package on pub.dev"
[4]: https://developer.android.com/develop/sensors-and-location/location/permissions "Android location permissions"
[5]: https://developer.apple.com/documentation/corelocation/requesting_authorization_to_use_location_services "Apple location authorization"
