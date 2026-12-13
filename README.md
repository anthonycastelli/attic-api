# AtticAPI

The request and response models, error codes and endpoint paths shared by the Attic
server (Vapor) and the Attic apps for Mac and iOS. Foundation only, so it builds on Linux.

Looking to run Attic? Start with the [attic-server README](https://github.com/anthonycastelli/attic-server)
and its [Getting started guide](https://github.com/anthonycastelli/attic-server/blob/main/docs/getting-started.md).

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

## Support Attic

Attic is built and maintained by one person in their spare time. If it's useful to you,
please consider [sponsoring it on GitHub](https://github.com/sponsors/anthonycastelli).

## License

Attic is source-available under the [Functional Source License 1.1, Apache 2.0 future license](LICENSE.md) (FSL-1.1-ALv2).
You can use, self-host, modify and share it, for yourself, your family or your company.
You can't sell it, or a hosted service built on it, as a product that competes with Attic.
Two years after each release, that release also becomes available under the Apache License 2.0.
