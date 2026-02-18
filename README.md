# PublicLink

macOS menu bar app to upload files to OVH S3-compatible storage and get public URLs instantly.

![PublicLink](images/product.png)

## Features

- **Menu bar app** — lives in your menu bar, no dock icon
- **Multiple storages** — manage several S3 buckets (OVH Object Storage)
- **Multiple users** — switch between S3 credentials easily
- **Test connection** — verify access before uploading
- **Drag & drop** — drop files directly onto the app
- **File picker** — or choose files from Finder
- **Public URLs** — copies shareable URLs after upload
- **Secure** — credentials stored in macOS Keychain

## Requirements

- macOS 14 (Sonoma) or later
- Swift 5.10+

## Install

### From source

```bash
git clone https://github.com/Oksitaine/publiclink.git
cd publiclink
bash Scripts/build-app.sh
cp -R .build/release/PublicLink.app /Applications/
```

### From DMG

```bash
bash Scripts/build-app.sh
bash Scripts/create-dmg.sh
open .build/release/PublicLink.dmg
```

## Launch at login

**System Settings > General > Login Items**, then add PublicLink.

## Usage

1. Click the link icon in the menu bar
2. Add a storage (bucket name, region, endpoint)
3. Add a user (name, access key, secret key)
4. Test the connection
5. Drop files or click "Choose Files..."
6. Click "Upload" — public URLs appear below
7. Click the copy icon to copy a URL

## Stack

- Swift 6 + SwiftUI with `NSPopover`
- [Soto v7](https://github.com/soto-project/soto) for S3 operations
- macOS Keychain for secure credential storage
- SPM (Swift Package Manager)

## License

MIT
