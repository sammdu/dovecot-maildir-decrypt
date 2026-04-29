# Dovecot Maildir Decrypt

Convert Dovecot Maildir exports encrypted and LZ4-compressed into plain `.eml` files for Thunderbird import.

Useful for Mailcow `vmail` backups and other Dovecot Maildir trees that use `mail_crypt` and LZ4 compression.

## Setup

Install `uv` first: https://docs.astral.sh/uv/

Place the input folders next to these scripts:

```text
vmail/  # exported Dovecot Maildir tree
crypt/  # Dovecot private key files
```

Edit `.env` if your paths differ:

```sh
SRC=vmail
DEST=vmail-decrypted
KEY=crypt/ecprivkey.pem
```

## Usage

```sh
./decrypt.sh
```

This will decrypt and decompress messages from `$SRC` into `.eml` files under `$DEST`.
Configuration is loaded from `.env`.

## Notice

Import one user directory at a time, for example `vmail-decrypted/example.com/user`; importing the whole destination may add extra domain/user nesting and exceed the folder-depth guidance in Proton's [Thunderbird ImportExportTools NG workflow](https://proton.me/support/import-export-mbox-eml-using-proton-mail-bridge).

## References

- Upstream Dovecot tools repository: https://github.com/dovecot/tools
    - `dcrypt-decrypt.py`: https://github.com/dovecot/tools/blob/main/dcrypt-decrypt.py
    - `decompress-dovecot-lz4.py`: https://github.com/dovecot/tools/blob/main/decompress-dovecot-lz4.py
