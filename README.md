# Code Example for the book "DMVCFramework - the official guide"
This repository contains all the examples from "DMVCFramework-The Official Guide" [book](https://www.danieleteti.it/books/) updated for **DMVCFramework 3.5.0** and **Delphi 13 Florence**.

DelphiMVCFramework is a Delphi framework which allows to create powerful RESTful and JSON-RPC servers without effort At the time of writing DMVCFramework is the most popular open source Delphi project on [Github](https://github.com/danieleteti/delphimvcframework) with the biggest developers community. After the collaboration with an editor for my first 3 books (Delphi Cookbook Series), I decided to switch and start a new self publishing adventure. After 2 years of hard work the first edition of [*DelphiMVCFramework - the official guide*](https://leanpub.com/delphimvcframework) has been published in august 2020 targeting version dmvcframework-3.2.1-carbon.

While the content is still relevant for the current version, some examples could not compile because some methods has been deprecated and then removed or just classes/types have been moved between different units. For these reasons I decided to update all the examples and release them as open source.

Please, consider that current framework version could offer a faster/shorter/easier way to do what the examples shown in 2020. The reason of this repository is to just make examples compatible with the current version of dmvcframework.

> Buy "DMVCFramework - the official guide" as [hardcopy on Lulu](https://www.lulu.com/en/en/shop/daniele-teti-and-jim-mckeeth/delphimvcframework-the-official-guide/hardcover/product-r26e8e.html) or buy as [e-Book on LeanPub](https://leanpub.com/delphimvcframework)

> 🚀 **Join the [DMVCFramework Patreon community](https://www.patreon.com/c/delphimvcframework)!** 🚀 Stay updated on all the latest DMVCFramework news, save precious development time ⏱️, and discover the newest best practices 💡. The Patreon community is the best way to get the most out of the framework and keep your skills sharp! 🔥

## Examples

| Example | Description |
|---------|-------------|
| **municipal_library_api_ver_1** | Basic REST API with manual SQL queries via FireDAC |
| **municipal_library_api_ver_2** | REST API with data module pattern |
| **municipal_library_api_ver_3** | REST API with ISAPI deployment variant |
| **municipal_library_api_ver_3_ex** | Extended version with pagination and additional features |
| **municipal_library_api_ver_4** | Full implementation with MVCActiveRecord ORM, JWT authentication, multiple controllers |
| **authentication_and_authorization/http_basic_authentication** | HTTP Basic authentication example |
| **authentication_and_authorization/jwt_authentication** | JWT token-based authentication example |
| **middlewares/proud_header** | Custom header injection middleware |
| **middlewares/cors_example** | CORS configuration middleware |
| **middlewares/compression_example** | Response compression middleware (gzip, deflate) |
| **middlewares/static_files** | Static file serving middleware |
| **jsonrpc/jsonrpc1** | JSON-RPC 2.0 server implementation |
| **jsonrpc/jsonrpc2** | JSON-RPC 2.0 server with additional features |
| **mvcactiverecord_primer** | MVCActiveRecord ORM primer and examples |

## Building from Command Line (optional)

If you prefer to build all projects from the command line, you can use the included Python build script. This is useful for CI/CD pipelines or if you simply prefer working from the terminal.

**Requirements:** Python 3.x with `invoke` package.

```bash
# Install invoke (if not already installed)
pip install invoke

# Build all projects (Win32 Release)
inv build

# Build a specific project
inv build --project MunicipalLibraryVer4

# Build with different configuration
inv build --config Debug
inv build --platform Win64

# List all available projects
inv list-projects

# Clean build artifacts
inv clean
```

The build script automatically locates your Delphi installation (default: Delphi 13 Florence). You can override this with environment variables:
```bash
set DELPHI_VERSION=37.0
set RSVARS_PATH=C:\path\to\rsvars.bat
```

In the next months I'll start to work on an updated version of the guide with updated and new contents. This version will contains many of the new features introduced in DMVCFramework since 2020.

Up to then, have fun with these updated examples.



Best Regards

-- Daniele Teti --
