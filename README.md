# VJ Compressor

A free Mac and Windows app that makes VJ loops fit the upload limits on [VJ Marketplace](https://vjmarketplace.com/compressor).

| Your computer | Download |
| --- | --- |
| Mac with an M1 chip or newer | [VJ-Compressor-mac-arm64.dmg](https://github.com/ShrikeSounds/vj-compressor/releases/latest/download/VJ-Compressor-mac-arm64.dmg) |
| Mac with an Intel chip | [VJ-Compressor-mac-x64.dmg](https://github.com/ShrikeSounds/vj-compressor/releases/latest/download/VJ-Compressor-mac-x64.dmg) |
| Windows 10 or 11, 64-bit | [VJ-Compressor-windows.exe](https://github.com/ShrikeSounds/vj-compressor/releases/latest/download/VJ-Compressor-windows.exe) |

Macs need macOS 13 or newer. The app isn't signed yet, so your computer will warn you the first time. [How to open it](https://vjmarketplace.com/compressor).

## The video engine

The app runs FFmpeg 6.1.1 as a separate program, under the GNU GPL version 3 or later. See [licenses](licenses). Source for FFmpeg, x264 and zimg is attached to each [release](https://github.com/ShrikeSounds/vj-compressor/releases/latest).

- **Apple Silicon:** built from that source with [build-mac-engine.sh](build-mac-engine.sh).
- **Intel Mac:** the unmodified [evermeet.cx](https://evermeet.cx/ffmpeg/) build, from [ffmpeg-static b6.1.1](https://github.com/eugeneware/ffmpeg-static/releases/tag/b6.1.1).
- **Windows:** the unmodified [gyan.dev](https://www.gyan.dev/ffmpeg/builds/) essentials build, from the same release.
