# Build your own Garmin watch face with Claude

This repository shows you how to make a custom Garmin watch face with [Claude Code](https://claude.com/claude-code) doing the programming. Describe the face you want, and Claude writes and builds it in Garmin's Monkey C language. You can then check it in Garmin's simulator before putting it on your watch.

The `example` folder contains a complete small face showing the time, date, heart rate, steps and battery. It builds as it is. You can start from the example or ask Claude to start from scratch.

![The example face in Garmin's simulator](images/simulator.png)

## What you need

- A Garmin watch that runs Connect IQ apps. Most recent Forerunner, Fenix, Venu, Epix and Vivoactive models do.
- A Mac, Windows or Linux computer with [Claude Code](https://claude.com/claude-code) installed.
- A free Garmin developer account, using the same login as Garmin Connect.
- Java, which Garmin's compiler needs. On a Mac, `brew install openjdk` provides it.

## One-time setup

1. **Install the Connect IQ SDK.** Download the SDK Manager from [developer.garmin.com/connect-iq/sdk](https://developer.garmin.com/connect-iq/sdk/), sign in and use it to download the latest SDK. In the Devices tab, download the profile for your watch too. The simulator and compiler need it.
2. **Make a signing key.** Every build is signed. Updates to a published face must use the same key, so keep it safe and out of git:

   ```bash
   mkdir -p ~/.connectiq
   openssl genrsa -out ~/.connectiq/developer_key.pem 4096
   openssl pkcs8 -topk8 -inform PEM -outform DER -in ~/.connectiq/developer_key.pem -out ~/.connectiq/developer_key.der -nocrypt
   ```

3. **Find your watch's device id.** The SDK Manager's device list shows it, for example `fr265` for a Forerunner 265 or `venu3` for a Venu 3. Put it in `example/manifest.xml` in place of `fr265`.
4. **Give the face its own app id.** Run `uuidgen` and paste the result, in lower case, over the id in `example/manifest.xml`. Two apps with the same id overwrite each other on the watch.

## Build and look at it

The SDK's tools are in its `bin` folder. On a Mac, this is under `~/Library/Application Support/Garmin/ConnectIQ/Sdks/<version>/bin`. From the `example` folder, run:

```bash
monkeyc -f monkey.jungle -d fr265 -o bin/SimpleFace.prg -y ~/.connectiq/developer_key.der -l 2
```

`-d` is your watch's device id. `-l 2` turns on type checking, which catches most mistakes before they reach the watch. Then start the simulator and load the face:

```bash
connectiq
monkeydo bin/SimpleFace.prg fr265
```

Use the simulator's menus to change the time, battery level, heart rate and settings, or switch the screen to always-on mode. Check the face in each state you care about.

## Put it on your watch

You can use a USB cable or install the face as a private beta on Garmin's store.

### USB

Connect the watch and copy the `.prg` file into its `GARMIN/Apps` folder. Unplug the watch and pick the face on it. On a Mac, the watch doesn't appear in Finder, so use [OpenMTP](https://openmtp.ganeshrvel.com) to copy the file. Some USB adapters carry power only. If the watch charges but no computer sees it, try another cable.

### A private beta on the Connect IQ store

A private beta installs from your phone like any other face and lets you send updates without a cable. Build a store package:

```bash
monkeyc -f monkey.jungle -e -r -o bin/SimpleFace.iq -y ~/.connectiq/developer_key.der
```

Sign in at [apps-developer.garmin.com](https://apps-developer.garmin.com), choose Upload an App, upload the `.iq` file as a beta app and fill in the title and description. A beta app is visible only to you. Open its store page in the Connect IQ app on your phone and install it.

For each update, rebuild the `.iq`, choose Upload New Version on the app's page with a higher version number, and install it again from your phone. If the phone's Install button does nothing after an update, delete the face in the Connect IQ app (My Device, then Watch Faces), install it again from its store page and sync the watch.

## Working with Claude

Open Claude Code in this folder and describe what you want, in as much or as little detail as you like. For example:

> Make a watch face for my Forerunner 265 with the time large in the middle, the date above it, and today's steps and heart rate below. Use warm colours on black. Build it and show me in the simulator.

Claude reads the example, writes the code, runs the compiler and fixes its own errors. Ask it to load the result into the simulator and take a screenshot, then say what you want to change. These help:

- **Check every build in the simulator.** A face can compile and still have overlapping text, run off the edge of a round screen or show nothing when a sensor has no reading yet.
- **Ask for always-on mode.** Watches with AMOLED screens turn most of the face off in always-on mode to avoid burn-in. Ask Claude to draw a dimmed, minimal version and shift it by a few pixels every so often.
- **Watch the memory figure.** The simulator's status bar shows how much memory the face uses against its limit (about 124 kB on a Forerunner 265). Images are the usual cause of running out.
- **Data the watch keeps.** Faces can read steps, heart rate and its recent history, battery, sunrise and sunset, weather from the phone, and, on newer watches, values such as VO2max and recovery time. Ask Claude what your watch's API level allows.
- **Keep information that changes in one file.** If the face shows something you edit by hand, such as a training plan, countdown or list of events, ask Claude to keep it in a single small source file. An update then takes one edit and one rebuild.

## Files in the example

| File | What it is |
|---|---|
| `manifest.xml` | The app's id, type (watch face), supported watches and permissions |
| `monkey.jungle` | Build settings; here only the path to the manifest |
| `source/SimpleApp.mc` | The entry point, which returns the face's view |
| `source/SimpleView.mc` | Draws the face on each update |
| `resources/` | The app name and launcher icon |

## Licence

MIT. See [LICENSE](LICENSE).
