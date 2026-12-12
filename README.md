# AtticAPI

The request and response models, error codes and endpoint paths shared by the Attic
server (Vapor) and the Attic apps for Mac and iOS. Foundation only, so it builds on Linux.

Both repos expect this one checked out beside them:

```
Attic/
  AtticAPI/   this package
  Server/     depends on ../AtticAPI
  Apple/      depends on ../AtticAPI
```

```bash
swift test
```
