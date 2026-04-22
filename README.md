# call_screening_service

A new Flutter project.

## MVP Notes

### Android permissions

- `READ_PHONE_STATE` is required to observe incoming call state on Android.
- `POST_NOTIFICATIONS` is required to show the caller notification on Android 13 and later.

### Fixed tenant id setup

- The MVP uses a device-fixed `tenant_id` for every sync and call log write.
- Save the tenant id once in app setup and reuse it for the lifetime of the device profile.
- Do not switch tenant ids dynamically in the MVP flow.

### Sync schedule policy

- Sync runs on a simple periodic schedule and only pulls tenant-scoped delta rows.
- The app should prefer recent changes first and keep the local cache as the source of truth for incoming-call lookup.
- If a sync is already in progress, skip overlapping runs rather than stacking work.

### Known MVP limitations

- Incoming-call matching only works against locally synced customer data.
- Call logging is in-memory in this task-finalization stage and still needs a real persistence backend.
- The MVP does not yet cover background reliability edge cases, OEM battery restrictions, or advanced multi-device tenant workflows.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Lab: Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Cookbook: Useful Flutter samples](https://docs.flutter.dev/cookbook)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
