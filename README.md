# Linux Install Script

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Shell: Bash](https://img.shields.io/badge/Shell-Bash-4EAA25?logo=gnubash&logoColor=white)](https://www.gnu.org/software/bash/)
[![Platform: Linux](https://img.shields.io/badge/Platform-Linux-FCC624?logo=linux&logoColor=black)](https://www.kernel.org/)
[![Last commit](https://img.shields.io/github/last-commit/martinjarmar/linux-install-script)](https://github.com/martinjarmar/linux-install-script/commits/main)

Interactive Bash scripts that set up a fresh Debian/Ubuntu-based machine as a
web/PHP development workstation: Apache, PHP, PostgreSQL, developer tooling,
desktop apps, VS Code, Docker Desktop and Google Antigravity.

The installer runs each module only after you confirm it, pauses before every
step, and prints verification output after each step so you can see what changed.

## Contents

```
.
├── install.sh          # Main entry point: installs base utilities, then offers each module
├── helper.sh           # Shared output helpers (sourced, not executed)
├── update_agy.sh       # Updates an existing Google Antigravity install
└── install.d/          # Installation modules, run in filename order
    ├── 00-apache.sh
    ├── 01-php.sh
    ├── 03-postgresql.sh
    ├── 04-devtools.sh
    ├── 05-apt.sh
    ├── 06-flatpak.sh
    ├── 07-code.sh
    ├── 08-docker.sh
    └── 09-agy.sh
```

## Requirements

- Ubuntu or an Ubuntu-based distribution (the scripts use `apt`, Launchpad PPAs and
  `UBUNTU_CODENAME`)
- Root access (`sudo`)
- An internet connection
- `flatpak` installed, if you want to run `06-flatpak.sh`
- `add-apt-repository` (package `software-properties-common`), used by `04-devtools.sh`

## Usage

Clone the repository and run the installer **from the repository directory**
(modules are looked up in `./install.d` relative to the current directory):

```bash
git clone https://github.com/martinjarmar/linux-install-script.git
```

```bash
cd linux-install-script
```

```bash
sudo bash install.sh
```

The installer will:

1. Install common utilities: `wget`, `curl`, `tar`, `gnupg`, `ca-certificates`, `unzip`.
2. Go through every `install.d/*.sh` module in order and ask
   `Source script '<name>'? [y/N]` — answer `y` to run it, anything else to skip.
3. Clean up the apt cache and unused packages.

Each step waits for a key press before running (`Press any key to continue...`), so
you can stop with `Ctrl+C` at any point. Restart the system when the installer
finishes.

## Modules

| Module | What it does |
| --- | --- |
| `00-apache.sh` | Installs Apache 2 and OpenSSL; puts `index.php` first in `DirectoryIndex`; listens on ports **80**, **8080** and **443**; creates a self-signed certificate (valid for 100 years); sets up three `localhost` virtual hosts serving `/var/www/html`; disables the default sites; enables `mod_rewrite`, `mod_ssl` and a global `ServerName localhost`. |
| `01-php.sh` | Installs PHP, `libapache2-mod-php` and `php-cli`; creates `/var/www/html/index.php` with `phpinfo()`; updates every `php.ini` (see [PHP settings](#php-settings)). |
| `03-postgresql.sh` | Installs PostgreSQL, `postgresql-contrib` and the PHP PostgreSQL extensions; moves PostgreSQL to port **5433**; sets a password for the `postgres` user; switches local authentication to `scram-sha-256` (backing up `pg_hba.conf` to `pg_hba.conf.bak`); creates `/var/www/html/db_test.php` to test the connection from PHP. |
| `04-devtools.sh` | Installs Composer to `/usr/bin/composer`, Git from the `git-core` PPA, OpenJDK 25, and NVM with Node.js 22 (as the invoking non-root user). |
| `05-apt.sh` | Installs apt applications. |
| `06-flatpak.sh` | Adds Flathub and installs flatpack applications. |
| `07-code.sh` | Adds Microsoft's apt repository and installs Visual Studio Code. |
| `08-docker.sh` | Removes conflicting Docker packages, adds Docker's apt repository, installs Docker Desktop, and adds `BUILDX_BAKE_ENTITLEMENTS_FS=0` to `/etc/environment`. |
| `09-agy.sh` | Asks for a Google Antigravity `.tar.gz` download URL, installs it to `/opt/antigravity`, links it as `/usr/local/bin/antigravity`, and creates a desktop entry. |

To change which packages are installed, edit the `APT_APPS` array in
`05-apt.sh` or the `FLATPAK_APPS` array in `06-flatpak.sh`. To add a module, drop a
new `*.sh` file into `install.d/`; it is sourced by `install.sh`, so it can use the
helpers and variables described below.

### PHP settings

`01-php.sh` sets these directives in every `php.ini` found under `/etc/php/`:

| Directive | Value |
| --- | --- |
| `max_execution_time` | `120` |
| `max_input_time` | `120` |
| `memory_limit` | `2048M` |
| `max_input_vars` | `3000` |
| `upload_max_filesize` | `128M` |
| `post_max_size` | `128M` |

### After installation

| Service | Address |
| --- | --- |
| Apache (HTTP) | <http://localhost> and <http://localhost:8080> |
| Apache (HTTPS, self-signed) | <https://localhost> |
| PHP info | <http://localhost/index.php> |
| PostgreSQL connection test | <http://localhost/db_test.php> |
| PostgreSQL | `127.0.0.1:5433`, user `postgres` |

Open a new terminal before using `nvm`, `node` or `npm`.

## Updating Google Antigravity

```bash
sudo bash update_agy.sh
```

The script asks for the URL of the new release archive, extracts it to `/opt`, and
replaces `/opt/antigravity` with the new version while keeping the icon.

## Writing modules

`helper.sh` provides output helpers that every module can use:

| Function | Purpose |
| --- | --- |
| `main_info "text"` | Boxed cyan header shown at the start of a module |
| `pause_step "text"` | Yellow task banner; waits for a key press before continuing |
| `verify_step "text"` | Magenta banner introducing verification output |
| `final_info "text"` | Boxed green header for the final summary |

Modules can also use these variables set by `install.sh`:

| Variable | Value |
| --- | --- |
| `CODENAME` | Ubuntu codename (`UBUNTU_CODENAME` or `VERSION_CODENAME`) |
| `TARGET_USER` | The user who ran `sudo` |
| `KEYRINGS_PATH` | `/etc/apt/keyrings` |
| `SOURCELIST_PATH` | `/etc/apt/sources.list.d` |
| `DOCUMENT_ROOT` | `/var/www/html` |

## Security notes

These scripts are meant for a **local development machine**, not a server:

- The Apache certificate is self-signed, and `/etc/ssl/private` is made world-readable
  (`chmod 755`).
- Several tools are installed by piping remote scripts into a shell (Composer, NVM).

Review each module before running it.

## License

Released under the [MIT License](LICENSE).
