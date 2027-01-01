# My Life Journal

A private journal written in Markdown and stored encrypted with **GPG**. Only `.gpg` entries are committed to **Git**.

## Setup

Requires `git`, `gpg`, `zip`, `nano` and GNU `date` (standard on Linux).

```bash
chmod +x write-journal.sh decrypt-full-journal.sh decrypt-single-journal.sh
```

Set `RECIPIENT` in `write-journal.sh` to the email of your GPG key.

## Write a New Entry

```bash
./write-journal.sh
```

1. Enter a filename, such as `J01`.
2. Write in `nano`, then save and exit.
3. Review the entry and press `y` to confirm, or `n` to edit again.

The entry is saved as `Entries/<YEAR>/<MONTH>/<NAME>.md.gpg`. After verification, the plaintext is deleted. The entry is dated **yesterday**, for writing after midnight.

## Decrypt the Full Journal

```bash
./decrypt-full-journal.sh
```

Creates `journal.zip` in the project root with every decrypted file, keeping the folder structure. An existing `journal.zip` is replaced.

## Decrypt a Single Entry

```bash
./decrypt-single-journal.sh 2026/December/D31
```

Creates `D31.md` in the project root. The output name always matches the encrypted file.

These paths all work:

```bash
./decrypt-single-journal.sh 2026/December/D31
./decrypt-single-journal.sh Entries/2026/December/D31
./decrypt-single-journal.sh Entries/2026/December/D31.md.gpg
```

Run it without a path and it will ask for one. It asks before overwriting an existing file.

## Save to GitHub

```bash
git add -A
git status
git commit -m "journal: 2027-01-01"
git push origin main
```

Check `git status` before committing. No `.zip` or plaintext `.md` files (other than `README.md`) should appear.

## Folder Structure

```text
Journal/
├── Attachments/
├── Entries/
│   └── 2027/
│       └── January/
│           └── J01.md.gpg
├── Reflections/
├── .gitignore
├── README.md
├── decrypt-full-journal.sh
├── decrypt-single-journal.sh
└── write-journal.sh
```

## Security

- `journal.zip` and decrypted `.md` files are **not encrypted**. Delete them after reading:

  ```bash
  rm -f journal.zip D31.md
  ```

- `.gitignore` must contain:

  ```gitignore
  *.md
  !/README.md
  *.zip
  ```

- Keep your private key backup, revocation certificate and passphrase offline, never in this repository.
- On a new machine, clone the repository and import your key with `gpg --import <key-file>`.
