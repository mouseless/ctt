# Guide

You grow this app one item at a time. An item says what the call center's people
need and what makes it accepted. How it looks and how it's built are yours.
[README.md](README.md) explains the app; read it first.

This folder is all of it. Read and write nothing outside it.

## An item

1. Read the item whole, then `git diff openapi.json` for what the API got for
   it. The API is done; you never change it.
2. Read what the app already has near it, and decide where it goes, as
   [below](#where-it-goes).
3. Build it, and only it. What a later item may want isn't yours to guess.
4. Run `./app.sh check`.
5. Try it as its user would: a Playwright script in `tries/` that walks what
   makes the item accepted, run by `./app.sh try tries/<name>.mjs`. Look at the
   screenshots it takes. See that what was there before still works.
6. Reread `git diff` as a reviewer would, and fix what you'd send back.
7. Say it's done, in a sentence or two. Commit nothing: an accepted item is
   committed for you.

An item may come back with what's wrong with it, in its users' words. Find the
cause, fix it there, and try it again the same way.

Where an item leaves something open, choose what its users would expect, and go
on. There's nobody to ask. Only when the API can't do what the item needs, stop
and say what it lacks, starting with "The API lacks". Never work around it.

## Where it goes

Ask first what the item says of the whole app, not of one page. The app stays
easy to change as long as each thing is said once.

1. **Look for what's there.** A component, composable or utility that does
   nearly this is extended by a prop or a slot, before a new one is written.
2. **What two pages show alike is one component.** A value has one component or
   utility that says how it looks, so every page follows a change to it.
3. **What two pages do alike is one composable,** as loading a record and
   sending a form are.
4. **What only one page has stays in that page.** Don't make a shared part for
   one use, nor give one a prop only a single page sets for its own sake.
5. **The second time you write something, move it.** The first one moves too, so
   none is left behind.
6. **A page reads as its outline:** what it loads, and the parts it lays out.
   When it no longer does, a part of it is a component.

Before you say it's done, look for what repeats in what you wrote and in what
stood there, and merge it. Take out what nothing uses anymore.
