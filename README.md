<p align="center">
  <img src="documentation_assets/eafreilogo.png" alt="eafrei logo">
</p>
<p align="center"><b>A web server built in Rust with reverse proxy and .htaccess support</b></p>
<div align="center">
  <a href="https://rust-lang.org"><img src="https://img.shields.io/badge/100%25-Rust-orange?style=flat-square&logo=rust" alt="Rust"></a>
  <a href="https://opensource.org/license/mit"><img src="https://img.shields.io/badge/License-MIT-blue?style=flat-square" alt="MIT license"></a>
  <a href="https://opensource.org/license/apache-2.0"><img src="https://img.shields.io/badge/License-Apache_2.0-blue?style=flat-square" alt="Apache 2.0 license"></a>
  <img src="https://img.shields.io/badge/Runs_on-Windows_and_Linux-green?style=flat-square" alt="Windows and Linux">
  <img src="https://img.shields.io/badge/Open-source-red?style=flat-square" alt="Open source">
</div>


> [!NOTE]
> eafrei is in an early stage right now and shouldn't replace other servers like NGINX or Apache Web Server

# Supported operating systems

Currently there are five operating systems supported by eafrei:

- Windows 10 64-bit (build 1809 and later)
- Windows 11 64-bit
- ANY Linux distro (tar.gz)
- RHEL-based distributions (rpm)
- Ubuntu/Debian (deb)

# Using eafrei

After installing eafrei (from a deb or rpm package), the configuration files will be created in the /etc/eafrei folder. Recommended editors for editing eafrei configuration files are `nano` and `vim`:

```bash
sudo nano /etc/eafrei/web.conf # web.conf, php.conf, mail.conf
sudo vim /etc/eafrei/web.conf # web.conf, php.conf, mail.conf
```

eafrei isn't starting automatically after installation. To start eafrei, use:

```bash
sudo systemctl enable --now eafrei
```

After this command, eafrei will start every time the OS boots.

On Windows and Linux (tar.gz) there's more work to do. On Windows, eafrei won't work in the background (unlike Linux, because eafrei on Linux can work as a systemd service).

On Windows, just open cmd in the same location as eafrei and type:

```
eafrei.exe
```

On Linux, open the terminal and type:

```bash
./eafrei # or if you want the port 80 to work, use sudo ./eafrei
```

On both operating systems, it will result with this showing up:

```bash
HTTP http://127.0.0.1:8080 # 8080 is the default port, will show the one you set in web.conf 
```

# eafrei commands

>[!TIP]
>You can use `eafrei help` to display all the commands anytime.

|            Command            |                                                               What it does                                                                |
| :---------------------------: | :---------------------------------------------------------------------------------------------------------------------------------------: |
|  `eafrei config /config/dir`  |                                      Starts eafrei with configuration files in a different location                                       |
|        `eafrei check`         | Checks the configuration files in the default location (won't work with custom locations unless you set the `EAFREI_CONFIG_DIR` variable) |
|        `eafrei reload`        |                                                              Reloads eafrei                                                               |
|        `eafrei status`        |                                   Shows the RAM usage of eafrei, the PID and shows if eafrei is running                                   |
|       `eafrei set-lang`       |                                               Changes the language (pl/en after `set-lang`)                                               |
| `eafrei add email-acc <name>` |                                       Creates an email account with an ability to make it no-reply                                        |
|         `eafrei help`         |                                                          Shows all the commands                                                           |
|       `eafrei version`        |                                                         Shows the version number                                                          |
# Setting up eafrei

eafrei's configuration is split into 3 `.conf` files. For a configuration reference, please click [here](CONFIG.md).
# Compiling

Rust >= 1.88 is required.

With script (only Linux, able to compile Windows and Linux):

```bash
sudo dnf install -y gcc mingw64-gcc zip osslsigncode openssl # Fedora/RHEL

sudo apt update && sudo apt install -y build-essential mingw-w64 zip osslsigncode openssl # Debian/Ubuntu

sudo pacman -S --needed base-devel mingw-w64-gcc zip openssl && yay -S osslsigncode # Arch/Manjaro
```

```bash
chmod +x build.sh
./build.sh
```

Manual compiling:

```bash
# prep work
cargo install cargo-generate-rpm # for rpm packages
cargo install cargo-deb # for deb packages
rustup target add x86_64-pc-windows-gnu # for Windows, requires mingw-w64 installed on Linux

# compiling
cargo check
cargo test
cargo build --release
cargo generate-rpm # for rpm packages
cargo deb # for deb packages
cargo build --release --target x86_64-pc-windows-gnu # for Windows
```

>[!WARNING]
>Cross compiling an eafrei Linux build on Windows is experimental and was not tested.

Then run:

```bash
./target/release/eafrei
cargo run --release # if you want to use cargo instead
```

# Signing Windows `.exe`

> [!IMPORTANT]
> This guide is only for signing after manual compilation, automated script does that automatically.

Make sure you have `osslsigncode` and `openssl` installed:

```bash
sudo dnf install -y openssl osslsigncode # Fedora/RHEL

sudo apt update && sudo apt install -y openssl osslsigncode # Debian/Ubuntu

sudo pacman -S --needed openssl && yay -S osslsigncode # for Arch/Manjaro, if you're using paru then do paru -S osslsigncode
```

Then paste this:

```bash
openssl req -x509 -newkey rsa:4096 -sha256 -days 3650 -nodes \
  -keyout eafrei-win.key -out eafrei-win.crt \
  -subj "/CN=eafrei/O=eafrei" \
  -addext "extendedKeyUsage=codeSigning"

openssl pkcs12 -export -out eafrei-win.pfx \
  -inkey eafrei-win.key -in eafrei-win.crt -passout pass:eafrei

osslsigncode sign \
  -pkcs12 eafrei-win.pfx \
  -pass eafrei \
  -n "eafrei" \
  -i "https://github.com/eafrei/eafrei" \
  -t "http://timestamp.digicert.com" \
  -in target/x86_64-pc-windows-gnu/release/eafrei.exe \
  -out target/x86_64-pc-windows-gnu/release/eafrei-signed.exe

mv target/x86_64-pc-windows-gnu/release/eafrei-signed.exe \
   target/x86_64-pc-windows-gnu/release/eafrei.exe
```

And after that, Defender shouldn't empty the `.exe` file after extracting.

>[!NOTE]
>Because this uses a self-signed certificate (not a comercial EV/OV certificate from a trusted CA), Windows SmartScreen or Defender may still show a warning or block the binary on other machines.

>[!WARNING]
>We recommend you change the password from `eafrei` to a strong one.

# Reporting vulnerabilities

Please follow [this guide](SECURITY.md) to correctly report a vulnerability found in eafrei. Do **not** report security vulnerabilities through public GitHub issues.

# Contributing

Everyone can contribute to eafrei. For details how to contribute, please see the [contribution guide](CONTRIBUTING.md). 

# License

[MIT License](LICENSE-MIT) OR [Apache License, Version 2.0](LICENSE-APACHE). For more legal information, please [click here](LEGAL.md).
