# G4Tube

> **Status: Active Alpha (Cross-Compilation Toolchain & Native Cocoa / Objective-C++20 Foundation Complete)**  
> A lightweight, native YouTube client designed and optimized for early-2000s Apple Macs with PowerPC G4 (AltiVec Velocity Engine) processors running Mac OS X 10.4 Tiger.

## Technical Highlights & Architecture
While high-level InnerTube API integration and media playback are actively in development, the turnkey cross-compilation pipeline, debug symbol patcher, and native Cocoa / Objective-C++20 bridge are complete and verified on target hardware:

* **Modern Objective-C++20 on Legacy OS X:** Written in Objective-C++20 and compiled via **GCC 14** targeting `powerpc-apple-darwin8` (`-mcpu=7450 -maltivec`) using Apple's `MacOSX10.4u.sdk`. A modified `cctools` Dockerfile (Ubuntu 24.04, GCC 14, `powerpc-apple-darwin8`) updated to build cleanly on OrbStack will be published to this repository soon.
* **GDB 6.3.50 DWARF Patcher (`patch_dwarf.py`):** Post-build Python script that patches `DW_TAG_unspecified_type` entries in DWARF-2 debug output so GCC 14 binaries debug cleanly in legacy Tiger GDB and Xcode.
* **Automated `.app` Bundle Assembly:** Self-contained `CMakeLists.txt` pipeline that populates `Info.plist.in`, writes `PkgInfo` (`APPL????`), and packages the standalone `G4Tube.app` bundle.
* **Nibless Cocoa UI & Dynamic Scaling:** Programmatically constructs native `NSMenu` bars and `NSWindow` hierarchies without Interface Builder `.nib` files, dynamically scaling to screen dimensions while accounting for the OS X Dock. *(Note: Contributors must read `OS_X_TIGER_LEOPARD_NIBLESS_WARNINGS.txt` before modifying UI initialization code.)*

## What's Been Done So Far
- [x] Turnkey CMake cross-compilation pipeline (`Objective-C++20` on PPC G4 via `cctools` and `GCC 14`)
- [x] Automated `G4Tube.app` bundle generation (`Info.plist.in` & `PkgInfo`)
- [x] DWARF-2 debug symbol patcher (`patch_dwarf.py`) for Tiger GDB 6.3.50
- [x] Nibless `NSMenu` initialization & Dock-aware `NSWindow` layout
- [x] Objective-C++ UI-to-C++20 event bridge

## What's Coming Next
- [ ] InnerTube-based client over TLS for retrieving the YouTube home feed, search results, and stream metadata
- [ ] AltiVec-accelerated video stream decoding and playback

## Building
The toolchain flags, DWARF patcher, and `.app` bundle assembly steps are configured in `CMakeLists.txt`. Compilation requires `MacOSX10.4u.sdk` at `~/MacOSX10.4u.sdk` and the PowerPC `cctools` + GCC 14 Docker image (currently configured for CLion; full CLI build instructions and the modified `Dockerfile` will be published soon).

## License
This software is licensed under Apache-2.0; please reference `LICENSE`  for more information.
