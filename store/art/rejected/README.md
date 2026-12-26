# Rejected art

Sets that exist in this repo and are not the set. Kept, not deleted, so the files
and their history travel together and the reason can be read next to them.

## `docs-screenshots/` - the older set, moved out 26 Dec 2026

Six frames per locale plus the feature graphics, which sat in
`docs/store/screenshots/`. `store/art/current` is the set and has its composer.
The docs tree is where someone looking for store art goes first, so an older set
parked there reads as the current one. It is now beside the set it was replaced by,
with this note.

## Two rules that go with this folder

**Keep rejected art out of `fastlane/`.** Fastlane's deliver walks
`fastlane/screenshots/<locale>/` and treats every folder there as a locale, so a
`rejected/` folder inside that path can be uploaded as one. That is why rejected
sets live under `store/art/rejected/` and not beside the shipped ones. If you are
tidying and it feels natural to move these back under `fastlane/`, this line is why
you should not.

**A caption written twice is a caption that will disagree with itself.** The caption
on a panel is the alt text for that panel in `manifest.json`. It is the single source
of truth: a composer reads it, it does not restate it. If the copy changes, change the
manifest and redraw; never keep a second copy in the renderer.
