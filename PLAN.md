# Plan

The items, in order.

**Pick up here:** ctt: First Release, the user moves the repo to `mouseless` and
makes it public.

## ctt: First Release

The first release anyone can install: the repo public under `mouseless`, every
platform checked, and the docs on a site of their own.

### Tasks (8)

- [x] Every `cihandeniz/ctt` reference becomes `mouseless/ctt`, before the repo
  moves: the install scripts, [README.md](README.md)'s commands and
  [specific.md](.agents/specific.md), which also stops calling the repo private.
  The Makefile's `cihandeniz/config-files` and local paths such as the nvim
  README's stay.
- [ ] The user moves the repo to `mouseless` and makes it public. No key or
  password was found in its history; every commit shows its author's email.
- [ ] Installing without the GitHub CLI: the scripts in `misc/install/` drop
  their `gh` path and download with `curl` and `Invoke-WebRequest` only.
  [README.md](README.md) and [tool.md](docs/tool.md#install) fetch them with
  `curl ... | sh` and `irm ... | iex`, a version and an uninstall included.
- [ ] Every platform checked on `main` and `release/*`: the five commented ones
  in `regular-checks.yml`'s Pick Platforms join; other branches stay on Linux
  x86_64.
  - [ ] Delete `os-checks.yml`, the check run by hand, once they all pass.
- [ ] Humanizer's notice in every release archive, beside `LICENSE`: the binary
  holds its vocabulary, and its MIT license asks for the notice in each copy.
  Today `publish.yml` packs `LICENSE` alone.
- [ ] A docs site, a Nuxt one in `.theme/` as baked has, generated from `docs/`
  and `lang/` with `npm run generate:production`. Very simple, like vim's, go's
  or crystal's page, but in the mouseless brand.
  - [ ] Ask the user for the logo, discussed in another session.
- [ ] The site at `ctt.mouseless.codes`, not on GitHub Pages: on each release
  `publish.yml` uploads `.theme/.output/public` over SFTP to
  `/var/www/ctt.mouseless.codes`, removing files no longer there, as
  mouseless.org's `deploy.yml` does with `wangyucode/sftp-upload-action`.
  baked's site moves the same way, in its own repo.
  - [ ] Settle how CI logs in: `root` with a password, as mouseless.org does, or
    an SSH deploy key limited to the upload folder.
- [ ] The release itself, from a `release/*` pull request, through
  [release.md](.github/pull_request_template/release.md)'s checklist, then
  installed by each script from the public repo.
  - [ ] Settle its version; `v0.0.0` is taken.

---

milestone: product maturization

---
