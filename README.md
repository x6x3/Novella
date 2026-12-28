<p align="center">
  <img src="banner.png" alt="Novella" width="600">
</p>

<p align="center">
  <b>Novella</b> — Universal Free IAP tweak for iOS<br>
  <i>Forked from <a href="https://github.com/Paisseon/Satella">Satella</a> by Paisseon</i>
</p>

---

Novella is a fork of [Satella](https://github.com/Paisseon/Satella) with expanded SDK support and improved stability.

## Satella vs Novella

| | Satella | Novella |
|---|---|---|
| Language | Swift | Objective-C |
| Thread Safety | — | NSLock on all proxies |
| Proxies | Basic observer/delegate | Thread-safe, dedup, error forwarding |
| Receipt Intercept | NSURLSession hook | NSURLProtocol + NSURLSession |
| SDKs | StoreKit 1 | SK1/2, OpenIAP, Unity, RevenueCat, Adapty, Superwall + more |
| Stealth | dyld | dyld + dladdr + sysctl |
| Architectures | arm64 | arm64 + arm64e |
| Jailbreak | Rootless | Rootful, Rootless, Roothide |

## Install

### Jailbroken
- **Rootful** (unc0ver, checkra1n): `Novella_1.0.0b-fork.1_iphoneos-arm.deb`
- **Rootless** (Dopamine, palera1n): `Novella_1.0.0b-fork.1_iphoneos-arm64.deb`
- **Roothide**: `Novella_1.0.0b-fork.1_iphoneos-arm64e.deb`

### Build
```bash
./build.sh
./package.sh
```

## Credits

- [Paisseon](https://github.com/Paisseon) — Original Satella
- [x6x3](https://github.com/x6x3) — Novella
