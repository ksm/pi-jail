<p align="center">
  <img src="assets/logo.svg" alt="A pixel-art hamster peeking out of a box with a colorful pi symbol on the front" width="200">
</p>

# pi-jail

A very simple way to run [Pi](https://pi.dev) in a sandbox on your Mac.

## Why

Pi is a great harness, but it's a YOLO harness: it doesn't ask before it runs commands or changes files. With plenty of risks everywhere these days, you should be careful how you run your agents.

I'm also a fan of built-in tooling over Docker Desktop. Apple has released [its own container tool](https://github.com/apple/container), so pijail uses that.

So: go into a project, type `pijail`, and Pi runs in a minimal Linux container that can only see that folder. It uses the settings and extensions from your normal `pi`, if you have one, and doesn't change it. Use whichever model provider you like.

This is a v1, and it may grow depending on what's needed.

> A sandbox limits the damage Pi can do, but it doesn't make Pi safe. Read [what it doesn't protect](#what-it-doesnt-protect) before you use it.

## Requirements

- Apple silicon and macOS 26 or later
- [Apple's container tool](https://github.com/apple/container/releases)
- An API key for a [provider Pi supports](https://pi.dev). Use a separate key with a low spending limit.
- bash, zsh or fish

## Install

Download or clone this repo, then run this from its folder:

```sh
bash setup.sh
```

Setup asks for your provider and API key, saves the key in your Mac's Keychain, builds the container, and puts four commands in `~/.local/bin`. It adds that folder to your shell's `PATH`.

## Use

Go into one project first, not the folder that holds all your projects.

| Command | What it does |
|---|---|
| `pijail` | Starts Pi in this folder |
| `pijail --continue` | Picks up your last chat in this folder |
| `pijail-look` | Read-only: no editing, commands or web search |
| `pijail-key openai` | Saves or replaces a provider's API key |
| `pijail-update` | Rebuilds with the newest Pi, or a version you name |

pijail won't start in your home, Desktop, Documents, Downloads or Library folder, in hidden folders in your home folder, or in its own source code.

When you quit Pi, its container is stopped and removed, so there's nothing to shut down. Apple's small background service stays on for next time. If you want that off too, run `container system stop`, which also stops any other containers you have running.

### Several sessions

You can run several sessions at once, in different projects or the same one. Each can use up to 4 GB of memory. The first launch in a project installs your extensions, so let that finish before you open a second session there. Two sessions in the same project can overwrite each other's edits.

Each project has its own storage in `~/.pijail/projects` for chats, logins and extensions. Delete a project's folder there to reset it. If you move or rename a project, it starts fresh.

## Providers

pijail uses the default provider from your normal Pi settings. If you don't have one, it uses the last provider you saved a key for. To use another one, save its key, then name it when you start:

```sh
pijail-key anthropic
PIJAIL_PROVIDER=anthropic pijail
```

Use Pi's own name for the provider. Only that provider's key goes into the container.

You can also use `/login` inside Pi. That saves the login as a file in that project's storage, not in Keychain. Providers that need more than an API key, and models running on your Mac, aren't set up for you yet.

## What it protects

Pi can't open files on your Mac outside the folder you start in and that project's own storage. It can't see your other projects or their chats.

## What it doesn't protect

Pi doesn't ask before it acts, and a web page or file it reads could trick it. It can still:

- read, change, delete or send out anything in the folder, including `.env` files
- read the API key it's using, and that project's saved chats and logins
- affect later sessions in the same project, for example by adding an extension
- write code that gets full access to your Mac if you run it there later, including git hooks and build scripts
- use the internet, and possibly reach your local network

Files Pi reads can be sent to your model provider. Keep secrets out of the folder. Before running anything on your Mac, check `git status`, `git diff` and `.git/hooks`.

## Limits

- It can't run Xcode, the Simulator or other Mac tools, because the container runs Linux.
- Chats from your normal `pi` don't carry over.
- Setup installs the Pi version this repo was tested with. That doesn't fix the versions of Pi's own dependencies or your extensions.

## Change it

- Tools available to Pi: `container/Containerfile`
- Memory limit and folder access: `bin/pijail`

Run `bash setup.sh` again after any change.

## Uninstall

This deletes your pijail chats and saved keys. Repeat the `security` line for each provider you saved.

```sh
rm -r ~/.pijail
rm ~/.local/bin/pijail ~/.local/bin/pijail-key ~/.local/bin/pijail-look ~/.local/bin/pijail-update
security delete-generic-password -a "$USER" -s pijail-openai
container image delete pijail
```

Then remove the line ending in `# pijail` from `~/.zshrc`, `~/.bash_profile` or `~/.profile`, and delete `~/.config/fish/conf.d/pijail.fish`, if you have them.

---

pi-jail is an independent project, not affiliated with Pi or Apple. [MIT licensed](LICENSE).
