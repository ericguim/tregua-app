# Trégua

App para iPhone que bloqueia apps até você encostar o seixo Trégua (tag NFC) no celular.

Site: [tregua.social](https://tregua.social)

## Origem do código

O Trégua é um fork do [Foqos](https://github.com/foqos-community/foqos), app open source
de Ali Waseem e colaboradores, distribuído sob a licença MIT. O fork partiu do commit
`c31de2d614809a8abb1888497ef3612df3496c6b` (5 de dezembro de 2026). A licença original
está em [LICENSE](LICENSE) e os créditos em [NOTICE.md](NOTICE.md). O README original
está em [docs/FOQOS_README.md](docs/FOQOS_README.md).

## Estado atual

- Identificadores trocados para `social.tregua.app` (app, extensões, App Group e iCloud).
- Links e leitura de tags apontam para `tregua.social`.
- Nome exibido e textos da interface trocados de "Foqos" para "Trégua".
- Ainda **não compilado**: o projeto precisa do Xcode num Mac. Os próximos passos estão
  em [docs/TREGUA_CHECKLIST.md](docs/TREGUA_CHECKLIST.md).

## Requisitos

- Mac com Xcode (iOS 17.6 ou mais novo como alvo do app)
- Conta Apple Developer (US$ 99 por ano)
- iPhone com NFC para testar
