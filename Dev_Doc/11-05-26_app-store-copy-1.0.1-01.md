# App Store copy for 1.0.1

Date: 2026-11-05. Updates the App Store texts in `App_Store_Intro/` for
version 1.0.1, which adds Panasonic LUMIX, GoPro HERO9 and later, and RICOH
THETA X / A1 (see [11-03-26_panasonic-lumix-support-01.md](11-03-26_panasonic-lumix-support-01.md),
[11-03-26_gopro-and-theta-support-02.md](11-03-26_gopro-and-theta-support-02.md)
and [11-04-26_version-1.0.1-01.md](11-04-26_version-1.0.1-01.md)).

## What changed

All eleven files (English plus the ten translation files, thirteen App Store
Connect localizations) changed the same way:

- **Description.** The opening sentence names Panasonic and GoPro beside the
  original five brands. WORKS WITH gains three lines: Panasonic LUMIX with
  Bluetooth (such as the S5 and S5II), GoPro HERO9 and later as a remote
  shutter, and RICOH THETA X and A1 as a remote shutter for 360° photos. The
  not-affiliated line names Panasonic and GoPro. The "what each camera can do
  differs" sentence stays, so the GoPro and THETA lines need not list what
  they lack.
- **What's New, version 1.0.1.** One short line per update, as the
  maintainer asked: the three new brands, the GPLv3 licence in
  Settings › About, and the clearer close button on Apple Watch sheets. The
  1.0 text ("the first release") is gone. Spanish has two blocks, because
  Settings is *Ajustes* in `es` and *Configuración* in `es-419`.
- **Notes around the copy.** Keyword notes list Panasonic and GoPro among the
  brand names kept out of keywords; each translation file says what changed
  for 1.0.1; character counts were re-measured (the old Description counts
  were five too high since the Apache-to-GPLv3 change).
- **English only:** the App Review notes and the TestFlight description name
  the new brands, the TestFlight text says GoPro and THETA are shutter only,
  What to Test gains a step for the new brands, and "Still open" says none of
  the three has run on a real camera yet.

Unchanged: name, subtitle, promotional text, keywords, screenshot captions
(no brand names, by rule), App Privacy answers.

## Limits

- The longest Description is French at 3,947 of 4,000 characters; any
  further French addition must cut something.
- Every translated line is a machine draft and needs a native speaker's read,
  like the rest of the store copy.
- If a LUMIX, GoPro or THETA device test fails before submitting, remove that
  brand's WORKS WITH line and What's New line from every file.
