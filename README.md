# MIDI Voice Controller (PSR-I500 Companion)

A premium, cross-platform mobile and web application designed to browse, filter, and organize voice presets, manage live performance banks, and control hardware synthesizers (like the Yamaha PSR-I500) over MIDI.

---

## 📱 Mobile App Conversion (Capacitor)

The project has been converted into a cross-platform mobile application using Capacitor, supporting both **Android** and **iOS** while fully retaining the web application interface and features.

### 🛠️ Build and Sync Commands

For local testing and building the mobile applications, use the following commands:

1. **Build the Web Asset Bundle**:
   ```bash
   npm run build
   ```
   *Note: This command builds the production-ready web code to the `dist/` directory without running Capacitor sync, keeping the Vercel deployment fully compatible.*

2. **Sync Assets with Capacitor Platforms**:
   ```bash
   npx cap sync
   ```
   *Alternative npm script*: `npm run cap:sync`

3. **Open Android Project in Android Studio**:
   ```bash
   npx cap open android
   ```
   *Alternative npm script*: `npm run cap:open:android`

4. **Open iOS Project in Xcode**:
   ```bash
   npx cap open ios
   ```
   *Alternative npm script*: `npm run cap:open:ios`

---

## 🔒 MIDI Permission & Hardware Handling

### 🤖 Android
- **Web MIDI Support**: Web MIDI is fully supported natively in the Android WebView (Chromium) for USB OTG connections.
- **SysEx Permission**: The Android `MainActivity.java` is updated with a custom `BridgeWebChromeClient` that automatically intercepts and grants `PermissionRequest.RESOURCE_MIDI_SYSEX` to the WebView.
- **Manifest Permissions**: Android permissions for Bluetooth MIDI support (`BLUETOOTH_SCAN`, `BLUETOOTH_CONNECT`) and hardware features (`android.software.midi` and `android.hardware.usb.host`) are declared in `AndroidManifest.xml`.

### 🍎 iOS
- **WebView Limitation**: Safari and `WKWebView` on iOS do not natively support Web MIDI.
- **Native iOS MIDI Structure**: A custom native Capacitor plugin (`NativeMidi`) is implemented in Swift (`NativeMidiPlugin.swift` and `NativeMidiPlugin.m`) using Apple's native **CoreMIDI** framework.
- **React Bridge integration**: The `useMIDI` hook (`src/hooks/useMIDI.js`) is updated to automatically detect iOS platforms and route all MIDI discovery, receiving, and transmission requests through the native `NativeMidi` plugin.

---

## 🎨 Design & Mobile Responsiveness

- **Bottom Navigation Strip**: Added full horizontal scrolling compatibility with `flex-shrink-0` to the bottom navigation bar on mobile screen sizes. This prevents overcrowding of the seven navigation tabs and enables smooth swipe navigation.
- **Responsive Layout**: Sidebar is hidden on mobile devices, offset with a top header and a floating bottom tab bar.
- **App Icon and Splash Screen**: High-quality, premium icons and splash screens generated under the `/assets` folder and compiled for both Android and iOS projects using `@capacitor/assets`.
