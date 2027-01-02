# WinEx Widgets

The widgets for WinEx, a desktop layer for Windows 11. Each
folder here is one module: a `module.txt` manifest, a shader and
optionally a picture. A module holds no program code.

Download WinEx from <https://onticentia.ai/dl/winex>.

WinEx fetches from this collection when you get one: open the **Widgets**
page of its Settings and switch to **Discover**. To get everything you are
missing from the three official collections at once:

```powershell
winex --fetch
```

## What being in this collection means

- Every module here was checked by the owner of this repository before
  it was published. Nobody else publishes here.
- A module is text, a shader and pictures: no program code. The shader
  runs on the graphics card, where it can draw but cannot read files,
  use the network or touch other programs.
- Nothing goes online until you allow that module, and then WinEx asks
  only the sites its manifest names. An update that changes whom the
  module reaches, or what it asks of them, has to ask again.
- A module that reads a device on your own network (the UniFi widgets)
  cannot name the device itself: you type its address. Nothing is sent
  to it until you have trusted the certificate it shows, and a module
  that signs in is asked about separately from one that only reads.
- A key or password you give a module is stored encrypted for your
  Windows account and is never shown again.
- WinEx keeps where each module was installed from, and goes by that,
  not by what a manifest says. A module that is not from the official
  collections is marked **Not official** or **Local** on its card,
  and says so again when it asks to go online. Another collection never
  replaces a module that came from this one.

Collections hosted elsewhere are not checked by the owner of this one.
A module can be read before you install it: its manifest says in plain
text which sites it asks and what it sends them.

## Working on a module

How a module is written is in [MODULES.md](MODULES.md).

To try a change, install the folder you are working on over the
installed module:

```powershell
winex --install .\<id> --replace
```

That makes it a local module: it is marked **Local**, it starts without
the options, online approval and trusted devices kept for the official
one, and fetching no longer updates it. To get the official one back,
delete its folder in `%APPDATA%\WinEx\modules` and run `winex --fetch`.

Fetching from a checkout of this repository does not do this. WinEx
counts a checkout as another collection, and skips every module that is
installed from the official one.

## Hosting your own collection

A collection is a folder of module folders with an `index.txt` beside
them, as this repository is. Anyone can keep one.

1. Start a widget, switch it on and edit its shader; the desktop
   redraws when you save:

   ```powershell
   winex --new-module widget <id>
   winex --widget <id> on
   ```

   If the shader has a mistake, the widget is hidden and the compiler's
   message is written to `%APPDATA%\WinEx\effect-error.txt`.

2. Draw one frame to a file, without touching the desktop. A module can
   be named by its folder; what it reads online is shown by its samples:

   ```powershell
   winex --render .\<id> out.bmp
   ```

3. For a widget that goes online, allow it and ask its sites now. One
   that reads a device also needs the device's certificate trusted:

   ```powershell
   winex --online allow <id>
   winex --online fetch <id>
   winex --online trust <id> <device>
   ```

4. Put your own name in the manifest's `author=`, and give your modules
   ids of their own. WinEx updates a module only from the collection it
   was installed from, whatever `author=` says, so an id someone already
   has from another collection is skipped when they fetch yours.

5. Put the module folders in one folder and write its index, which also
   checks every module:

   ```powershell
   winex --index .
   ```

6. Serve that folder over `https://` from a public site, so that
   `index.txt` and the module folders sit under one base address. A
   public repository read through its raw-file address is enough.

Someone who wants your modules fetches them by naming that address:

```powershell
winex --fetch https://example.com/widgets
```

WinEx marks them **Not official** and names your address on their cards.

## Publishing here

Only the owner of this repository publishes to it.

1. Put the module's folder here. Its name is its id: lower-case letters,
   digits, `-` and `_`. Its manifest says `kind=widget`.
2. When you change a module that is already here, raise its `version`.
   WinEx only fetches a module again when its version has changed.
3. Write the index, which also checks every module. Do this whenever a
   module is added or removed, gains or loses a file, or changes its
   `version`:

   ```powershell
   winex --index .
   ```

4. Commit `index.txt` together with the change, and push to `main`.
   WinEx reads the collection from there over HTTPS, so nothing reaches
   anyone until it is pushed.

`index.txt` lists each module's version, author and files, because a
program reading over HTTPS cannot list a folder.

## Licence

You may copy these widgets, change them, and make your own from them,
for any purpose. The only condition is credit in the code: keep the
copyright line from [LICENSE](LICENSE) in a comment in the files you
took, or beside them. No credit is needed anywhere else, such as in a
module's name or description. The full terms are the MIT licence in
[LICENSE](LICENSE).

That licence covers what is in this repository: the widgets and the
module reference. It does not cover WinEx itself. The program is not
open source, and all rights in it are reserved.

The UniFi widgets are not affiliated with or endorsed by Ubiquiti. UniFi
is a trademark of Ubiquiti Inc.
