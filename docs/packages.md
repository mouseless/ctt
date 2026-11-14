# Packages

> [!WARNING]
>
> Not built yet; decided 2026-10-31.

How cttt ships to .NET and npm projects.

Two tools, no libraries: a dotnet tool and an npm package, each a `cttt` command
over the binary. Each runs cttt in guest mode with the project's functions, the
host answering calls asynchronously by request ID, and dumps metadata:

| Package | Dumps                               |
| ------- | ----------------------------------- |
| .NET    | assemblies to `model.json`          |
| npm     | Vue components to `components.ctts` |

Build integration and watch mode (MSBuild targets, a Vite plugin) belong to the
caller; baked provides them for its users.

Both tools use guest mode, one IPC link each: the tool loads the functions and
starts cttt. Host mode stays for the binary run directly and for the Crystal
test plugin. `--functions` takes one source; merging an app's functions with
baked's is baked's job.

The license is AGPL-3.0-only ([LICENSE](../LICENSE)). A project that only starts
the command keeps its own license, baked included. Functions load into the
tool's process, so they must be AGPL-compatible (MIT is).

baked (MIT) never lists cttt as a dependency, keeping AGPL out of its package
graph, where scanners and legal teams would flag it. It installs the version it
pins on first use (skipped once there) and runs it directly:

```sh
dotnet tool install Baked.Tools --version <v> --tool-path obj/...   # on the first build
npm install --prefix node_modules/.cache/cttt/<v> cttt@<v>          # on the first run
```

Checked with SDK 10.0.114 and npm 12.0.1:

- a tool package can't be a `PackageReference`
- a `PackageDownload` in a package's targets is never restored
- `dotnet tool exec` costs about 2 s per run and `npm exec` 260–400 ms, against
  an installed binary's few ms

## .NET

`Baked.Tools` is a dotnet tool, command `cttt` (`dotnet cttt` local, `cttt`
global), the binaries inside it.

`--functions "MyApp.BakeFunctions, bin/MyApp.dll"` names a static class of
static functions and its assembly, loaded in its own `AssemblyLoadContext` with
the deps.json resolver; no marker attribute, so the app never references cttt.
Plain types only: string, number, bool, JSON.

The model dump reads assemblies with `System.Reflection.Metadata`, from a list
of assemblies and filters, shipping `model.schema.json`. Open: the options'
shape, what the filters select, whether it is its own command or part of a run,
and how attributes map to marks and nodes. Generic attributes aren't needed
(`ComponentGenerator<...>` goes once cttt ships).

## npm

A package exposes `cttt`; platform binaries ship as per-platform optional
dependencies, as esbuild does. `--functions <file>` imports a JS module and
registers its exports.

The component dump writes `components.ctts`, a `@target schema`, from Vue
component metadata; the file is committed. Open: how `.vue` marks a field's kind
and a list (proposal: a JSDoc tag in `defineSlots`, `/** @bake column* */`, if
vue-component-meta passes slot tags; untagged is `any?`), emits from
`defineEmits`, nesting by folder (`Button/Dialog.vue` = `button--dialog`).

## Later

Function results cached between runs, if a run's calls cost too much. Each
function then needs a version that invalidates its entries:

| Host | Version                                           |
| ---- | ------------------------------------------------- |
| Node | the functions module's hash (misses its imports)  |
| .NET | the assembly's MVID (changes with any code in it) |

Keys with nodes hash their JSON. Batching calls per phase is the other way to
cut IPC cost; inverting the plugin direction speeds up nothing by itself.
