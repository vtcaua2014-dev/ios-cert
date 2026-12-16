# ios-cert

Gera certificado iOS e assina apps pelo GitHub Actions, sem precisar de Mac para o certificado.

> Funciona em repositório público ou privado. A chave privada **nunca é commitada**: ela sai criptografada num artefato (1 dia) e fica guardada como secret.
> Em repo público, use senhas longas e aleatórias em `KEY_PASSPHRASE` e `P12_PASSWORD`, pois os artefatos podem ser baixados por qualquer conta do GitHub durante esse dia. Baixe e apague o artefato logo.

## Secrets (Settings → Secrets and variables → Actions)

| Secret | Para que serve |
|---|---|
| `KEY_PASSPHRASE` | Senha que criptografa a chave privada |
| `KEY_ENC_BASE64` | Conteúdo de `key.pem.enc.base64.txt` (saída do workflow 1) |
| `P12_PASSWORD` | Senha do `.p12` |
| `P12_BASE64` | Conteúdo de `ios.p12.base64.txt` (saída do workflow 2) |
| `PROVISION_BASE64` | `base64 -i perfil.mobileprovision` |
| `KEYCHAIN_PASSWORD` | Qualquer senha, só para o keychain temporário do runner |

## Passo a passo

1. Crie `KEY_PASSPHRASE`. Rode **1 - Gerar chave e CSR**. Baixe o artefato `csr-e-chave`: cadastre o conteúdo de `key.pem.enc.base64.txt` no secret `KEY_ENC_BASE64` e guarde o `ios.csr`.
2. No portal da Apple (Certificates → +), envie o `ios.csr` e baixe o `.cer`. Commite como `certs/ios.cer`.
3. Crie `P12_PASSWORD`. Rode **2 - Gerar .p12**. Baixe o artefato `p12` e cadastre o conteúdo de `ios.p12.base64.txt` em `P12_BASE64`. Apague o artefato depois.
4. Crie o provisioning profile no portal, converta para base64 e cadastre em `PROVISION_BASE64`. Crie também `KEYCHAIN_PASSWORD`.
5. Coloque o projeto Xcode neste repo e rode **3 - Build e assinar IPA**, preenchendo os campos.

Runners macOS custam 10x os minutos do Linux em repos privados; os workflows 1 e 2 rodam em Linux.

## a-Shell: baixar .ipa direto no iPhone

No a-Shell (ou a-Shell mini):

```sh
curl -fsSL https://raw.githubusercontent.com/vtcaua2014-dev/ios-cert/main/ashell/ipa.sh | sh -s -- "https://site.com/app.ipa"
```

- Salva em `Arquivos > a-Shell > ipa` e abre a folha de compartilhar (AltStore, Sideloadly, TrollStore, Salvar em Arquivos).
- Para enviar o link direto a um instalador: `... | sh -s -- "LINK" --app altstore` (ou `sidestore`, `trollstore`).
- Confere se o arquivo é mesmo um `.ipa` (recusa páginas HTML e links expirados) e retoma o download se o app for fechado.
