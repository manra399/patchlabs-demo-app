# PatchLabs demo app

A tiny booking app, the kind people build with Lovable, Bolt or Replit on Supabase. It contains a deliberate data leak (anyone can read every user's email and phone number) so you can see what a [PatchLabs](https://patchlabs.dev) leak check finds and how the tested fix looks.

## CI

`.github/workflows/patchlabs.yml` runs the free [PatchLabs GitHub Action](https://github.com/manra399/patchlabs-cli#github-action) on every push: the deliberate leak shows up as an annotation on the migration line and in the job summary.
