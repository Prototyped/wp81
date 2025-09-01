# Corel WordPerfect 8.1 container image

This container image is built using Debian 2.1 "slink" with specific debs
installed off the Corel Linux 1.2 Deluxe installation media as found on
archive.org.

## Building

Use the `./build-container.sh` script. Note that the container build
depends on Docker and `buildx`. On deb-based distributions, you are best off
using Microsoft's builds of the `moby` project (open source upstream
Docker engine) rather than the version of Docker that comes with your distro.
You might be able to make it work with Podman; I haven't tried.

There are similar repos available for rpm-based distributions as well.

See [Microsoft documentation](https://learn.microsoft.com/en-us/linux/packages)
for details. Quick start for Debian 12 or 13 for example:

```shell
curl -fLSsO https://packages.microsoft.com/config/debian/12/packages-microsoft-prod.deb
sudo dpkg -i packages-microsoft-prod.deb
rm packages-microsoft-prod.deb
sudo apt update
sudo apt install moby-cli moby-buildx moby-engine docker.io- runc- containerd-
```

## Fixing X11 TCP connectivity

The container depends on TCP connectivity to the X server. In modern distros,
the X server is generally started with `-nolisten tcp`. This will need to be
changed so that the container can reach the X server.

### lightdm

In `/etc/lightdm/lightdm.conf`, add

```toml
[SeatDefaults]
xserver-allow-tcp=true

[security]
DisallowTCP=false
```

Then restart `lightdm`.

[Credit](https://askubuntu.com/a/776676)

### sddm

In `/etc/sddm.conf.d/`, add a file with these contents:

```toml
[X11]
ServerArguments=-listen tcp
```

Then restart `sddm`.

### XWayland

To `${HOME}/.config/environment.d`, add a file with these contents:

```shell
XWAYLAND_SOCKET=tcp
XWAYLAND_ARGS="-listen tcp"
```

(This works at least for Plasma, and *should* work for any environment that uses
a systemd login session.)

Then restart your session.

### xrdp

In `/etc/xrdp/sesman.ini`, add to the `[Xorg]` section

```toml
[Xorg]
...
param=-listen
param=tcp
```

Then restart `xrdp-sesman`.

## Fixing DNS

In order for the connection via TCP to work, you will need to make your local
DNS nameserver available to the container. For this purpose, edit
`/etc/docker/daemon.json`:

```json
{
    "dns": [
        "<nameserver-ip-e.g.-router-ip-address>"
    ],
    "dns-search": [
        "<local-lan-domain-e.g.-lan>"
    ]
}
```

Then restart the docker service.

## Running

Set your `DISPLAY` variable appropriately. e.g.

```shell
echo $DISPLAY
```

If this shows `:0` or `:0.0`, set it to `<your-hostname>:0`.

```shell
DISPLAY=athena:0
export DISPLAY
```

In an xrdp session, this will usually be `:10.0` or `:11.0` or similar.

```shell
DISPLAY=athena:11
export DISPLAY
```

Now run

```shell
./startxwp.sh
```

from this repository. It will start the container, bind-mounting in your home
directory as a volume and setting environment variables to reach the X11 server.
