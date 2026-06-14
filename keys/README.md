# License signing keys

This directory holds the **public** RSA key used to verify license and trial
JWTs (RS256) issued by the Supabase Edge Functions (`issue-trial`,
`activate-license`, `refresh-license`).

## `license_public.pem` — safe to commit

This is the public verification key. The app embeds it at build time and uses it
to verify signed tokens **offline**. Publishing it leaks nothing: a public key
can verify signatures but cannot create them.

SHA-256 of the DER-encoded key (`openssl rsa -pubin -in keys/license_public.pem
-outform DER | openssl dgst -sha256`):

    703ba81777c9ba262cfbdff98fa6d3960305b95d001554e94ae426decde41511

## The PRIVATE key is NOT here

The matching private key lives **only** in the Supabase project secret
`LICENSE_PRIVATE_KEY_PEM`. It must never be committed. `.gitignore` blocks
`*private*.pem` / `license_private*.pem` as a safety net.

## Using it in a release build

The key is passed to `flutter build` base64-encoded via
`--dart-define=LICENSE_PUBLIC_KEY_BASE64`. Without it, trial activation, the
automatic first-launch trial, and license-code activation all silently fail.

All three runtime defines are wired into **`dart_defines.json`** at the repo
root, so the canonical build is just:

    flutter build apk --release --dart-define-from-file=dart_defines.json

If the keypair is ever rotated, regenerate the value in `dart_defines.json`:

    openssl base64 -A -in keys/license_public.pem

(The equivalent one-off form without the file:
`--dart-define=LICENSE_PUBLIC_KEY_BASE64="$(openssl base64 -A -in keys/license_public.pem)"`.)
