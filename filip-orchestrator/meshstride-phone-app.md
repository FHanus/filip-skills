# Phone and app (read before app build, install or any phone step)

## App
- Build from a fresh clone via rb; the build id must have no -dirty.
- Always `--android-project-arg=appIdSuffix=.zero`, or it installs as a second app. After every install `pm list packages | grep malnus` must show only .zero.
- `adb install -r`, then `am force-stop` and relaunch.
- Before any reinstall or uninstall, check PHONE-FILES-BACKFILL is done: an uninstall wipes the phone's unsent videos and logs.
- Gate dialog: "Switch to ESB and start", never Dismiss.
- Filip bug reports from recordings outrank everything; each needs a real-app hardware test with before/after screenshots.

## Phones
- NEVER LOCK (strict, every phone): never set `stay_on_while_plugged_in` off (keep 15), never shorten `screen_off_timeout` (1800000), never send SLEEP/POWER. The PIN keyguard locks every agent out.
- Bench phone: Honor YAL-L21 serial NXEDU20401001191, USB on HULD (filip-hp), local adb server: `export PHONE_SERIAL=NXEDU20401001191 ADB_SERVER_SOCKET=tcp:127.0.0.1:5037` before dc.sh / preflight / bench-plan (scripts still default to the Pixel tunnel until row PHONE-ENV lands). It charges over HULD USB.
- Pixel (26271JEGR02000) on Wi-Fi debugging: run `fixrun/pixel-wifi.sh` (prints the serial, e.g. 127.0.0.1:45507; `export PHONE_SERIAL=<it>`). Manual fallback: the Pixel sits on bench Wi-Fi 10.91.51.x (random MAC). HULD cannot route there: find the port from the RP5 (TCP scan 30000-50000 on the Pixel IP), tunnel with user unit `pixel-wifi-adb` (ssh -L 45507:<ip>:<port> RP5), `adb connect 127.0.0.1:45507`. The HULD adb key is paired; the RP5's direct connect fails. Never report "no phone" before this check.
- Pixel over the old tunnel: `ADB_SERVER_SOCKET=tcp:127.0.0.1:15037` (unit `adbtunnel-night`). "Connection refused" = tunnel down: restart that unit; the phone is not dead.
- Battery: charge to full before any night (power bank or wall charger; the relay USB does not charge). Below 40 % phone-guard raises one PHONE-BATTERY event and a Filip line; phone work continues down to 20 % while powered. Never stop the plan for it.
