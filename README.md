# AtticAPI

The request and response models, error codes and endpoint paths shared by the Attic
server (Vapor) and the Attic apps for Mac and iOS. Foundation only, so it builds on Linux.

Both repos expect this one checked out beside them:

```
Attic/
  AtticAPI/   this package (attic-api)
  Server/     attic-server, depends on ../AtticAPI
  Apple/      attic-app, depends on ../AtticAPI
```

Clone all three into one folder, under these folder names (the packages refer to
`../AtticAPI`, and the Docker build copies `AtticAPI/` and `Server/`):

```bash
mkdir Attic && cd Attic
git clone https://github.com/anthonycastelli/attic-api.git AtticAPI
git clone https://github.com/anthonycastelli/attic-server.git Server
git clone https://github.com/anthonycastelli/attic-app.git Apple
```

```bash
swift test
```
