# DelphiMVCFramework - The Official Guide, Second Edition: the examples

<a href="https://leanpub.com/delphimvcframework-2nd-edition"><img src="cover.jpg" alt="DelphiMVCFramework - The Official Guide, Second Edition" width="220" align="right"></a>

This repository holds every example project of
**[DelphiMVCFramework - The Official Guide, Second Edition](https://leanpub.com/delphimvcframework-2nd-edition)**
by Daniele Teti, the creator of DelphiMVCFramework. Each `CODE_CHAPTER_NN`
folder belongs to the chapter with the same number, and every project in it was
compiled and run against **DelphiMVCFramework 3.5.0-silicon**.

**This is the code only.** What each project does, why it is built that way,
the trade-offs behind it and how to exercise it are in the book.

### [Get the book on Leanpub](https://leanpub.com/delphimvcframework-2nd-edition)

- **33 chapters, 57 Delphi projects** that compile and run, from the first
  wizard-generated project to a production deployment.
- REST APIs, validation, MVCActiveRecord in depth, JWT and OpenID Connect, the
  3.5 filter pipeline, JSON-RPC, OpenAPI, TemplatePro, HTMX, WebSockets,
  dependency injection, HTTPS, logging, deployment, the RESTful client and the
  new Minimal API.
- **AI-ready Delphi**: MCP servers that Claude Code and other agents can call,
  AI agents running inside your own application, and decision models that
  answer in milliseconds.
- Covers **DelphiMVCFramework 3.5.0-silicon** on Delphi 10.2 Tokyo through
  13 Florence. Every later revision of this edition is free.

## Requirements

- Delphi 10.2 Tokyo or later (the examples were built with Delphi 13 Florence,
  Win32, Debug).
- [DelphiMVCFramework 3.5.0-silicon](https://github.com/danieleteti/delphimvcframework/releases).
- PostgreSQL 16 for the Municipal Library projects (chapters 8 to 11, 15, 26,
  29 to 32; chapters 22 and 28 use SQLite and need nothing). Create the `municipal_library` database with
  `CODE_CHAPTER_06/create_schema_postgresql.sql`, then load
  `CODE_CHAPTER_06/seed_data.sql`. The examples connect as `postgres` /
  `postgres` on `localhost`; change the connection in each project's `.env`.
- [TaurusTLS](https://taurustls.org) (external library, source at
  <https://github.com/TaurusTLS-Developers/TaurusTLS>) with the OpenSSL 3.x DLLs
  (`libcrypto-3.dll`, `libssl-3.dll`), only for HTTPS and asymmetric JWT
  (chapters 12, 13 and 23; the Chapter 27 client calls the Chapter 23 HTTPS
  server). Put both DLLs next to the executable.
- An OpenID provider for Chapter 13: the project is verified against Keycloak
  26 on port 8180, realm `municipal`, client `library-app`.
- [mcp-server-delphi](https://github.com/danieleteti/mcp-server-delphi) 0.11.4
  or later, only for chapters 30 and 31.
- [systemone-delphi](https://github.com/danieleteti/systemone-delphi) 0.9.0 or
  later, only for Chapter 32.
- UniDAC (Devart, commercial), only for the optional
  `Ch11ActiveRecordDepthUniDAC` project of Chapter 11. Everything else uses
  FireDAC.

## Building

Open a project in the IDE with DelphiMVCFramework installed, or build all of
them from a command prompt:

```
build_examples.bat
```

The script loads the Delphi environment, then builds every project with the
DelphiMVCFramework sources on the search path. Set these variables first if
your folders differ from the defaults:

| Variable | Default | Used for |
|----------|---------|----------|
| `DMVC_HOME` | `C:\DEV\dmvcframework` | the framework sources |
| `TAURUSTLS_HOME` | `C:\DLib\TaurusTLS` | HTTPS projects |
| `MCP_SERVER_DELPHI` | `C:\DEV\mcp-server-delphi` | chapters 30 and 31 |
| `SYSTEMONE_DELPHI` | `C:\DEV\systemone-delphi` | Chapter 32 |

Build logs go to `build_logs\`.

## Running

Every server is a console application that runs from its `bin` folder, where
it finds its `.env`, templates and static files. Each chapter listens on its
own port, so several can run at once:

| Chapter | Title | Port(s) |
|---------|-------|---------|
| 1 | Getting Started with DelphiMVCFramework | 8080 |
| 2 | Controllers and Routing | 8082 |
| 3 | Functional Actions | 8083 |
| 4 | Renders | 8084 |
| 5 | Validation | 8085 |
| 6 | Municipal Library: The Database | (SQL scripts) |
| 8 | Municipal Library: Creating APIs using Datasets | 8088 |
| 9 | Municipal Library: MVCActiveRecord Introduction | 8089 |
| 10 | Municipal Library: Complete APIs with MVCActiveRecord | 8090 |
| 11 | ActiveRecord in Depth | 8091 |
| 12 | Authentication & Authorization | 8101 |
| 13 | OpenID Connect | 8112 (Keycloak on 8180) |
| 14 | Filters and Middleware | 8102 |
| 15 | Municipal Library: Authentication & Authorization Implementation | 8103 |
| 16 | JSON-RPC | 8104 |
| 17 | Swagger / OpenAPI Documentation | 8105 |
| 18 | Server-Side Views with TemplatePro | 8916 |
| 19 | Building Modern Web Apps with HTMX | 8917 |
| 20 | WebSocket Support | 8918-8921 |
| 21 | Dependency Injection | 8019 |
| 22 | Repository Pattern | 8020 |
| 23 | Server Engines & HTTPS | 8021, 8024, 8025, 8443 |
| 24 | Logging and Monitoring | 8122 |
| 25 | Deployment Scenarios | 8123 |
| 26 | Hidden Gems | (console demos) |
| 27 | RESTful Client | 8125 |
| 28 | Tips and Tricks | 8126, 8127 |
| 29 | Minimal Web API | 8027 |
| 30 | MCP Servers | 9311, 9312 |
| 31 | AI Agents, Inside and Outside Your Application | 9321, 9322 |
| 32 | Decisions in Milliseconds: System One Models | 9331 |

Chapters 0 and 7 have no project of their own.

Some projects need a secret that is not in the repository. Chapters 30, 31 and
32 ship `bin/.env.example`: copy it to `bin/.env` next to the executable and
fill in the empty tokens. The language model of Chapter 31 is read from the
environment (`LLM_BASE_URL`, `LLM_MODEL`, `LLM_API_KEY`), the decision model of
Chapter 32 likewise (`SYSTEMONE_BASE_URL`, `SYSTEMONE_MODEL`,
`SYSTEMONE_API_KEY`).

## Get the book

These projects make the most sense next to the chapters that build them.
**[DelphiMVCFramework - The Official Guide, Second Edition](https://leanpub.com/delphimvcframework-2nd-edition)**
is on Leanpub, in PDF and EPUB.

Cover photo: NASA, ISS Expedition 75 crew (iss075e0099858), public domain.

## Feedback

Found a problem in an example? Open an issue in this repository, naming the
chapter and the project.

## License

Apache License 2.0, see `LICENSE`.
