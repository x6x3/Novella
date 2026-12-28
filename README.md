<p align="center">
  <img src="banner.png" alt="Novella" width="600">
</p>

<p align="center">
  <b>Novella</b> — Universal Free IAP tweak for iOS<br>
  <i>Forked from <a href="https://github.com/Paisseon/Satella">Satella</a> by Paisseon</i>
</p>

---

## About

Novella is a fork of [Satella](https://github.com/Paisseon/Satella), rewritten in Objective-C with expanded SDK coverage, thread-safe architecture, and improved stealth.

## Satella vs Novella

| | Satella | Novella |
|---|---|---|
| Language | Swift | Objective-C |
| Thread Safety | — | NSLock on all proxies |
| Receipt Intercept | NSURLSession hook | NSURLProtocol + NSURLSession |
| Per-App Config | Preferences plist | NSUserDefaults suite with toggles |
| Observer Proxy | Basic | Thread-safe, add/remove/dedup |
| Delegate Proxy | Basic | Thread-safe, error/finish forwarding |
| Supported SDKs | StoreKit 1 | StoreKit 1/2, OpenIAP, Unity, RevenueCat, Qonversion, Adapty, Superwall, Glassfy, Purchasely |
| Analytics Bypass | — | AppsFlyer |
| Stealth | dyld | dyld + dladdr + sysctl |
| Logging | NSLog | Ring buffer (512 entries) |
| Architectures | arm64 | arm64 + arm64e |
| Jailbreak | Rootless | Rootful, Rootless, Roothide |

## Install

### Jailbroken
- **Rootful** (unc0ver, checkra1n): `Nvl_rootful.deb`
- **Rootless** (Dopamine, palera1n): `Nvl_rootless.deb`
- **Roothide**: `Nvl_roothide.deb`

### Build
```bash
./build.sh
./package.sh
```

## Credits

- [Paisseon](https://github.com/Paisseon) — Original Satella
- [x6x3](https://github.com/x6x3) — Novella
