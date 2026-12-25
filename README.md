# My Life Journal

A private, encrypted personal journal managed with **GPG + Git + GitHub**.

This repository stores encrypted journal entries. Original readable files (`.md`) remain on my local machine and are never intentionally uploaded.

---

## 1. How the system works

Fist the commands

raw md file to encrypted gpg file.
```bash 
    gpg --output "Entries/2026/December/D25.md.gpg" \
    --encrypt \
    --recipient "lingkondashtrade@gmail.com" \
    "Entries/2026/December/D25.md"
```
decrypt all files at once, 
```bash
    find . -type f -name "*.gpg" -print0 | while IFS= read -r -d '' file; do gpg --output "${file%.gpg}" --decrypt "$file"; done
```

- **Obsidian / Markdown:** Writing and editing journal entries.
- **GPG:** Encrypting and decrypting journal files.
- **Git:** Tracking changes and managing versions.
- **GitHub:** Remote storage for encrypted files.

### Security model

| Component | Purpose |
|---|---|
| Public key | Encrypts journal files |
| Private key | Decrypts journal files |
| Passphrase | Protects the private key |
| Revocation certificate | Revokes a compromised key |

Only encrypted files (`.gpg`) should be committed and pushed to GitHub.

**Important:** GitHub is not end-to-end encrypted storage. GPG encryption protects the contents before they reach GitHub.

---

## 2. Folder structure

```text
My-Life-Journal/
│
├── README.md
├── .gitignore
│
├── Entries/
│   ├── 2026/
│   │   └── December/
│   │       └── D25.md.gpg
│   │
│   └── 2027/
│       ├── January/
│       ├── February/
│       └── ...
│
├── Reflections/
│   ├── Birthday-Reflections.md.gpg
│   ├── Goals.md.gpg
│   └── Letters-to-Future-Me.md.gpg
│
└── Attachments/
```

The `.md.gpg` files are encrypted versions of Markdown files.

The original `.md` files exist locally but are excluded from Git.

---

## 3. GPG information

GPG stores its keys locally in:

```bash
~/.gnupg/
```

Useful commands:

### List public keys

```bash
gpg --list-keys
```

### List private keys

```bash
gpg --list-secret-keys --keyid-format LONG
```

### Find your key fingerprint

```bash
gpg --fingerprint
```

### Export public key

```bash
gpg --armor --export YOUR_KEY_ID > public-key.asc
```

Public keys can be shared.

### Export private key

```bash
gpg --armor --export-secret-keys YOUR_KEY_ID > private-key.asc
```

**WARNING:** Never upload or share your private key.

### Revocation certificate

Stored in:

```bash
~/.gnupg/openpgp-revocs.d/
```

Keep a secure offline backup. Never upload it to GitHub.

---

## 4. Writing journal entries

Create a new Markdown file:

```bash
nano Entries/2027/January/2027-01-01.md
```

You can also write using Obsidian or VS Code.

Write normally. Do not manually encrypt while editing.

---

## 5. Encrypting journal entries

### Encrypt one file

```bash
gpg --output "Entries/2027/January/2027-01-01.md.gpg" \
    --encrypt \
    --recipient "YOUR_GPG_EMAIL" \
    "Entries/2027/January/2027-01-01.md"
```

Replace `YOUR_GPG_EMAIL` with the email associated with your GPG key.

This creates an encrypted copy without modifying the original Markdown file.

### Encrypt all Markdown files

Run this from the repository root:

```bash
find . -type f -name "*.md" ! -path "./README.md" -print0 |
while IFS= read -r -d '' file; do
    gpg --yes --output "${file}.gpg" \
        --encrypt \
        --recipient "YOUR_GPG_EMAIL" \
        "$file"
done
```

This encrypts all Markdown files except the root README.

It preserves the original files locally.

**Note:** Replace the recipient email before running the command. GPG may ask you to confirm trust the first time.

---

## 6. Decrypting journal entries

### Decrypt one file

```bash
gpg --output "2027-01-01.md" \
    --decrypt "2027-01-01.md.gpg"
```

This restores the original readable Markdown file.

### Decrypt all encrypted Markdown files

Run from the repository root:

```bash
find . -type f -name "*.md.gpg" -print0 |
while IFS= read -r -d '' file; do
    output="${file%.gpg}"

    gpg --output "$output" --decrypt "$file"
done
```

GPG will request your private-key passphrase when needed.

**Warning:** This restores plaintext files. Do not commit them.

---

## 7. GitHub upload workflow

Always encrypt your latest entries before committing.

### Step 1: Encrypt

Run the bulk encryption command from section 5.

### Step 2: Inspect Git status

```bash
git status --short
```

Check that no plaintext journal files appear.

### Step 3: Stage changes

```bash
git add -A
```

The `.gitignore` file should prevent plaintext Markdown files and sensitive key exports from being staged.

### Step 4: Verify staged changes

```bash
git status
```

Only encrypted files, README, and other intended repository files should appear.

### Step 5: Commit

```bash
git commit -m "Update encrypted journal entries"
```

### Step 6: Push

```bash
git push origin main
```

Your encrypted journal is now backed up remotely.

---

## 8. Accessing the journal from another device

To recover your journal on another machine:

1. Install GPG.
2. Install Git.
3. Clone the private repository.
4. Import your private key.
5. Enter your private-key passphrase when prompted.
6. Decrypt the `.gpg` files.

### Import private key

```bash
gpg --import private-key.asc
```

### Clone repository

```bash
git clone YOUR_PRIVATE_REPOSITORY_URL
```

### Decrypt entries

Use the decryption commands in section 6.

On Android, use a compatible OpenPGP application such as OpenKeychain, import your private key, download an encrypted entry, and decrypt it.

---

## 9. Backup and recovery

Keep these items separately from GitHub:

- Private key export.
- Revocation certificate.
- Private-key passphrase.
- Public key export.

Recommended backup locations:

1. Encrypted USB backup.
2. Another secure offline backup location.

Never store the private key and its passphrase together in an unprotected location.

If the private key is lost and no backup exists, encrypted journal entries may become permanently unrecoverable.

If the key is compromised, use the revocation certificate and generate a replacement key.

---

## 10. Security rules

- Never upload plaintext journal files.
- Never upload private keys.
- Never upload revocation certificates.
- Never share your private-key passphrase.
- Never commit `.gnupg/`.
- Always inspect Git status before committing.
- Keep independent backups of your private key.
- Remember that Git history retains previously committed data.

---

## 11. Daily routine

My normal journaling workflow:

1. Open Obsidian.
2. Write today's entry.
3. Save the Markdown file.
4. Encrypt the new and modified entries.
5. Inspect Git status.
6. Commit changes.
7. Push to GitHub.

**My goal:** Preserve my memories, thoughts, experiences, and personal growth securely for years to come.

*This repository is my personal archive. Keep it private.*
