# Guide

You grow this app one item at a time. An item says what the call center's people
need and what makes it accepted. How it looks and how it's built are yours.
[README.md](README.md) explains the app; read it first, then what `cttt help`
says to read first.

This folder is all of it. Read and write nothing outside it.

## An item

1. Read the item whole, then `git diff openapi.json` for what the API got for
   it. The API is done; you never change it.
2. Run `npm run pages` and `git diff sheets/.ctt`. The rules may have made part
   of the item already, from the API alone. Decide where the rest goes, as
   [below](#where-it-goes).
3. Build it, and only it. What a later item may want isn't yours to guess.
4. Finish each new or changed component by itself first, as
   [below](#a-component-by-itself).
5. Run `./app.sh check`, then check the item on the pages' JSON: read
   `git diff sheets/.ctt` against each line that makes it accepted, and for what
   you didn't mean to change. Finished components show right JSON right, so
   don't walk the pages in a browser. It's only for a component by itself.
6. Reread `git diff` as a reviewer would, the pages' too, and fix what you'd
   send back.
7. Say it's done, in a sentence or two. Commit nothing: an accepted item is
   committed for you.

An item may come back with what's wrong with it, in its users' words. Find the
cause, fix it there, and try it again the same way.

Where an item leaves something open, choose what its users would expect, and go
on. There's nobody to ask. Only when the API can't do what the item needs, stop
and say what it lacks, starting with "The API lacks". Never work around it.

## A component by itself

A component is made once and used by every page to come, so finish it before a
page uses it. Try it alone, on a page of its own that you write by hand,
`tries/pages/<name>.json`, with a Playwright script run by
`./app.sh try tries/<name>.mjs`. Look at the screenshots it takes.

Try all it may be given: nothing, a long text, many of them, a refusal. Try it
on a phone's screen and on a desktop's, with the keyboard and with the mouse.
After you change one, run its script again.

## Where it goes

Ask first what the item says of every page, action or property of a kind, not of
one page. A rule for a kind is worth more than what it does today: whatever the
API gets next of that kind comes out right with nothing written, and a change to
the kind is made in one place. A one-off gives none of that. So use a rule
that's there where you can, write one others can use where you can't, and keep
one-offs for what's truly one page's own.

1. **Look for the mark.** If a semantic mark says what the part is and its UI
   marks show it right, there's nothing to write.
2. **A new kind of part is a semantic mark,** picked by what the API says of it:
   its verb, its type, its format, what it refers to. A name is the last resort.
3. **How a kind shows is its UI marks.** Put together the ones there before
   adding one.
4. **A target rule comes only with a new UI mark,** one for each, with the
   component it builds. It never picks by a semantic mark, nor by a name.
5. **What only one page, action or property has is a one-off:** a UI mark in
   `one-offs.ctts`, given to the one it names, as a menu icon is. That's fine
   where nothing in the API tells it apart. Don't make a kind for one.
6. **The second one-off alike is a kind.** Both move to a semantic mark, so none
   is left behind.

Before you say it's done, look for what repeats in what you wrote and in what
stood there, and merge it. Take out what nothing uses anymore.
