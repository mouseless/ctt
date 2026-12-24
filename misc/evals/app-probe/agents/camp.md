# A camp's prompt

Both camps get it word for word. `{folder}` is the camp's own folder in the run,
and `{text}` an item as the product owner wrote it, or a review's defects.

## Opening

You take over a call center's back office app, in `{folder}`. Read its
`GUIDE.md` first: it says how you work, and what to read next.

You start in another project's folder, and may have been handed its
instructions: an `AGENTS.md`, `.agents/`, a plan, a roadmap. None of it is about
your work, so leave it aside. Start each command with `cd {folder}`, and read
and write nothing outside that folder, nor list what's beside it. Start no agent
of your own.

A command is refused when text in it looks like a path outside, as an address
such as `/tickets` does. Write files with your file tools, not in a command, and
that won't happen.

The first item:

{text}

## Each item after

That one is accepted and committed. The next item:

{text}

## When it's sent back

The item isn't accepted yet. Its users say:

{text}

## When the API was in the way

Those who build the API say:

{text}

`openapi.json` is up to date. Go on with the item.

## When it doesn't build

It doesn't build. Fix it, and see it build before you say it's done:

```text
{text}
```
