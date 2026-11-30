# Syncthing

chezmoi only manages the per-folder files that Syncthing does not sync
itself: `.stignore` (shared template in `.chezmoitemplates/stignore`) and the
`.stfolder` marker for `~/syncThing/Arbeit` and `~/syncThing/obsidian`.
The device identity and configuration are **not** part of this repository.

## Replacing a machine (keep the device ID)

The device ID is derived from `cert.pem`/`key.pem`. Taking these files plus
`config.xml` to the new machine keeps all pairings and folder shares, so no
other device has to add it again. Use this only to *replace* a machine; a
machine added alongside the others should get its own identity.

**Old machine** – wait until all folders are "Up to Date", then:

```sh
brew services stop syncthing
cd ~/Library/Application\ Support/Syncthing
tar czf ~/syncthing-identity.tgz cert.pem key.pem config.xml https-cert.pem https-key.pem
chmod 600 ~/syncthing-identity.tgz
```

Do not start Syncthing on the old machine again: the same device ID must
never be online twice. Transfer the archive offline (USB stick, AirDrop),
not through a cloud service – it contains the private key.

**New machine** – import the identity **before** `chezmoi apply`, because the
Brewfile starts the Syncthing service, which would otherwise generate a new
identity:

```sh
mkdir -p ~/Library/Application\ Support/Syncthing
tar xzf ~/syncthing-identity.tgz -C ~/Library/Application\ Support/Syncthing
chmod 600 ~/Library/Application\ Support/Syncthing/key.pem
```

**If the user name differs** between the machines, fix the absolute folder
paths in `config.xml` before Syncthing starts. Otherwise Syncthing tries to
create the folders under the old home directory and fails with
"permission denied":

```sh
grep -o 'path="[^"]*"' ~/Library/Application\ Support/Syncthing/config.xml
sed -i '' 's|/Users/<old-user>/|/Users/<new-user>/|g' \
  ~/Library/Application\ Support/Syncthing/config.xml
```

Only edit `config.xml` while Syncthing is stopped (`brew services stop
syncthing`); a running instance rewrites the file and may discard the change.

Then run `chezmoi init --apply …` as described in the
[README](../README.md#new-machine). It creates the folders
with `.stfolder` and `.stignore` and starts the service via the Brewfile.

To be safe on the first start, switch the folders to *Receive Only* in the web
GUI (<http://127.0.0.1:8384>) and back to *Send & Receive* once they are in sync.

## Troubleshooting

| Symptom                                 | Cause / fix                                                                                                         |
| --------------------------------------- | ------------------------------------------------------------------------------------------------------------------- |
| "permission denied" creating folders    | Old home path in `config.xml` (see above), or files owned by `root`: `sudo chown -R "$(whoami)":staff ~/syncThing` |
| "folder marker missing"                 | `.stfolder` missing – run `chezmoi apply`                                                                           |
| Remote device unreachable               | Its address may collide with a VPN subnet; disconnect the VPN or move the remote network                           |
| Deleted directory keeps failing to sync | It still contains ignored files without `(?d)` in `.stignore`                                                       |
