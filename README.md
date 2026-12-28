<p align="center">
  <img src="banner.png" alt="Novella" width="600">
</p>

<p align="center">
  <b>Novella</b> — Free IAP tweak for iOS<br>
  <i>Forked from <a href="https://github.com/Paisseon/Satella">Satella</a> by Paisseon</i>
</p>

---

Novella is a fork of [Satella](https://github.com/Paisseon/Satella), rewritten in Objective-C with broader SDK coverage and better stability.

## Satella vs Novella

| | Satella | Novella |
|---|---|---|
| Language | Swift | Objective-C |
| Thread Safety | No | Yes (NSLock on all proxies) |
| Receipt Intercept | NSURLSession | NSURLProtocol + NSURLSession |
| SDK Support | StoreKit 1 | SK1/2, OpenIAP, Unity, RevenueCat, Adapty, Superwall, Glassfy, Purchasely, Qonversion |
| Stealth | dyld only | dyld + dladdr + sysctl |
| Architectures | arm64 | arm64 + arm64e (fat binary) |
| Jailbreak Support | Rootless | Rootful, Rootless, Roothide |

## Install

### Jailbroken

Pick the `.deb` that matches your jailbreak type:

- **Rootful**: `Novella_1.0.0b-fork.1_rootful.deb`
- **Rootless**: `Novella_1.0.0b-fork.1_rootless.deb`
- **Roothide**: `Novella_1.0.0b-fork.1_roothide.deb`

The `.deb` places `Novella.dylib` and `Novella.plist` into the MobileSubstrate directory so the jailbreak loads it automatically.

### Jailed (Sideloaded)

Inject `Novella_1.0.0b-fork.1.dylib` into your `.ipa` before signing and installing. The dylib is a fat binary (arm64 + arm64e), no separate architecture builds needed.

### Build from source

```bash
./build.sh    # compiles the fat dylib
./package.sh  # builds the .deb packages
```

## Credits

- [Paisseon](https://github.com/Paisseon) — Original Satella
- [x6x3](https://github.com/x6x3) — Novella
