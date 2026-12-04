# bash-coloured-prompt

Minimal system-wide coloured bash prompt for Debian/Ubuntu.

<img width="519" height="280" alt="examples" src="examples.jpg" >

- Respects terminal theme (classic `01;32` style codes)
- Optional true-colour (`#RRGGBB`)
- Hostname colour is primary
- Username & root fall back automatically
- Colours follow you into `sudo -i` and `su -` (PAM loads `/etc/environment`)
- Conversion runs only once per shell
- Survives package upgrades

**Authored by KreAch3R**
**Implemented by Grok (xAI)**

## One-line install

```bash
curl -fsSL https://raw.githubusercontent.com/KreAch3R/bash-coloured-prompt/master/install.sh | bash
```

## Configuration

Add to `/etc/environment` (as root). It's read by PAM at every login, not by a shell, so use plain `KEY=value` with no quotes and no `export`:

```
HOSTNAME_COLOR=01;32
# HOSTNAME_COLOR=01;31
# HOSTNAME_COLOR=FF5555

# USERNAME_COLOR=01;36
# ROOT_COLOR=01;31
```

Accepted values: SGR codes like `01;36`, or hex `RRGGBB` (`#RRGGBB` also works, but `#` starts a comment in `/etc/environment`, so leave it out there). Anything else falls back to the default green. Log out and back in to apply.

Don't set the colours in `~/.bashrc` as well: the prompt reads the environment, so a `.bashrc` value would only confuse things.

## Examples

**Same colour (hostname only)**
```
HOSTNAME_COLOR=01;32
```

**Different user / host colours**
```
HOSTNAME_COLOR=01;36
USERNAME_COLOR=01;33
```

**Root colour (used with `sudo -i`)**
```
HOSTNAME_COLOR=01;36
ROOT_COLOR=01;31
```

## Caveats
 * Shells that skip login don't read `/etc/environment`, so they get the default green: `incus exec <name> -- bash`, `docker exec`, plain `su` without `-`
 * screen won't work by default on Debian Trixie, needs >5.0.2 (source built) and this `~/.screenrc`:
 ```
 defshell -bash
 truecolor on
 ```

## Disable

```bash
sudo mv /etc/profile.d/coloured-prompt.sh /etc/profile.d/coloured-prompt.sh.disabled
```

## License

Non-commercial. See [LICENSE](LICENSE).
