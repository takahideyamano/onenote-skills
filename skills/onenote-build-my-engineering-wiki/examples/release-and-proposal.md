# An import format under discussion

## Input

> Draft a OneNote wiki page for my local photo catalog. Keep the title “Catalog / Getting started”. Use only these excerpts.
>
> - The 2.1 README, “First import”, says to open the sample folder and choose Import. Three thumbnails should appear.
> - The 2.1 format guide says the importer reads a CSV manifest. The reader in `src/read_csv.py` returns rows to the thumbnail list.
> - Decision 14 says CSV was chosen so the manifest could be edited in a spreadsheet.
> - Proposal 21 suggests switching to JSON. I don't know whether that shipped. Release notes would be the place to check.

## Output

**Not saved to OneNote** — Draft based on the excerpts. No commands were run.

# Catalog / Getting started

The catalog turns a local photo manifest into a list of thumbnails.

## First import · 2.1

Open the sample folder and choose **Import**. The expected result is three thumbnails, according to the 2.1 README under “First import”. This is a documented expectation.

## Follow the import

CSV manifest → `src/read_csv.py` → rows for the thumbnail list. The 2.1 format guide describes CSV support.

## Why CSV?

Decision 14 records spreadsheet editing as the reason for choosing CSV. Proposal 21 suggests JSON. The available material does not establish that a migration shipped.

## Resume here

Check the release notes for the target version before changing the manifest instructions.
