# TTTick

Bulk follow / unfollow automation for TikTok, driven by an Android AccessibilityService.

## Build

Push to `main`. The Actions workflow builds `TTTick-apk` as a downloadable artifact.

## Use

1. Install the APK and open TTTick.
2. Enable the "TTTick automation" accessibility service.
3. Pick Follow or Unfollow, set a speed, press START.
4. Open TikTok: an account's Followers list (follow) or Following on your own profile (unfollow).

The service only clicks while TikTok is on screen. Stop it from the notification or the app.
