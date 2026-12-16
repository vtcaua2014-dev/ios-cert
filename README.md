# ios-cert

Gera certificado iOS e assina apps pelo GitHub Actions, sem precisar de Mac para o certificado.

> **O repositório precisa ser privado.** Os workflows 1 e 2 se recusam a rodar em repo público.

## Secrets (Settings → Secrets and variables → Actions)

| Secret | Para que serve |
|---|---|
| `KEY_PASSPHRASE` | Senha que criptografa a chave privada guardada em `certs/key.pem.enc` |
| `P12_PASSWORD` | Senha do `.p12` |
| `P12_BASE64` | Conteúdo de `ios.p12.base64.txt` (saída do workflow 2) |
| `PROVISION_BASE64` | `base64 -i perfil.mobileprovision` |
| `KEYCHAIN_PASSWORD` | Qualquer senha, só para o keychain temporário do runner |

## Passo a passo

1. Crie `KEY_PASSPHRASE`. Rode **1 - Gerar chave e CSR**. Ele commita `certs/ios.csr` e `certs/key.pem.enc`.
2. No portal da Apple (Certificates → +), envie `certs/ios.csr` e baixe o `.cer`. Commite como `certs/ios.cer`.
3. Crie `P12_PASSWORD`. Rode **2 - Gerar .p12**. Baixe o artefato `p12` e cadastre o conteúdo de `ios.p12.base64.txt` em `P12_BASE64`.
4. Crie o provisioning profile no portal, converta para base64 e cadastre em `PROVISION_BASE64`. Crie também `KEYCHAIN_PASSWORD`.
5. Coloque o projeto Xcode neste repo e rode **3 - Build e assinar IPA**, preenchendo os campos.

Runners macOS custam 10x os minutos do Linux em repos privados; os workflows 1 e 2 rodam em Linux.
