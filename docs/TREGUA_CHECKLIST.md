# Checklist do fork

## Feito
- [x] Bundle IDs, App Group e iCloud: `dev.ambitionsoftware.foqos*` → `social.tregua.app*`
- [x] Domínio: `foqos.app` → `tregua.social` (links de perfil, leitura de tag NFC,
      Associated Domains, página de ajuda)
- [x] `DEVELOPMENT_TEAM` do autor original removido do projeto
- [x] Nome exibido do app e textos da interface: "Foqos" → "Trégua"
- [x] Créditos ao Foqos na tela de permissões e na tela de suporte

## No Xcode (precisa de Mac)
- [ ] Abrir `foqos.xcodeproj`, escolher o seu Team em cada target (Signing & Capabilities)
- [ ] Remover os targets que ficam fora do MVP: `FoqosMac`, `FoqosMacTests`, `FoqosFilter`
      (e o que só eles usam). Fazer pelo Xcode, não editando o `project.pbxproj` à mão.
- [ ] Compilar e rodar num iPhone de verdade (o simulador não tem NFC nem Screen Time)
- [ ] Trocar ícones e logos: `Foqos/foqos-icon-*.icon`, asset `FoqosStickerLogo`
- [ ] Renomear o projeto e os targets de "Foqos" para "Tregua" (opcional, só aparece
      para você; fazer pelo Xcode)

## Apple
- [ ] Criar os App IDs `social.tregua.app` e das extensões no portal da Apple
- [ ] Pedir a permissão de distribuição do Family Controls para o app e para cada extensão
      que usa a API (`FoqosShieldAction`, `FoqosShieldConfig`, `FoqosDeviceMonitor`).
      É o passo mais demorado: pedir logo.

## Domínio tregua.social
- [ ] Publicar `https://tregua.social/.well-known/apple-app-site-association` para os
      Universal Links (`applinks:tregua.social`), incluindo os caminhos `/profile/*` e
      `/t/*`. Sem ele o app funciona, mas os links abrem no Safari em vez do app.
- [ ] Página em `https://tregua.social/t/` que mande para a App Store: é onde cai quem
      encosta o seixo sem ter o app
- [ ] Página de ajuda em `https://tregua.social/support.html` (o app já aponta para ela)

## Remover ou revisar do Foqos
- [ ] Gorjetas e doações (`TipThankYouView`, `TipManager`, textos da `SupportView`)
- [ ] Links de redes sociais e da comunidade do Foqos na `SupportView`
- [ ] Scripts de release do Mac (`scripts/release-mac.sh`, `Makefile`,
      `appcast-macos.xml`, `Config/MacReleaseExportOptions.plist`)
- [ ] Tela "Sobre / Licenças" com o aviso MIT do Foqos

## Verificação das tags
- [x] Só seixos Trégua iniciam ou encerram uma sessão (`Foqos/Utils/TreguaTag.swift`,
      chamado em `NFCScannerUtil.handleTagData`)
- [x] Assinatura Ed25519 de `tregua:v1:<UID>` na URI `https://tregua.social/t/v1/<assinatura>`,
      conferida offline com a chave pública
- [x] O app se recusa a regravar um seixo Trégua com o link de um perfil (`NFCWriter`)
- [x] Cada leitura válida é avisada à API sem bloquear nada (`TreguaActivationReporter`)
- [x] Testes com o mesmo vetor fixo da API (`foqosTests/TreguaTagTests.swift`)
- [x] Compila no Xcode 26.6 e os 169 testes unitários passam no simulador (iPhone 17, iOS 26.5)
- [ ] Colocar a chave pública de produção em `TreguaTag.publicKeyBase64`. Enquanto
      ela não estiver lá, builds de debug aceitam qualquer tag e builds de release
      recusam todas.
- [ ] Declarar no rótulo de privacidade da App Store o ID aleatório do aparelho
      enviado à API (usado só para estatísticas, sem vínculo com a pessoa)

## Próximas etapas do produto
- [x] Modo gravação escondido (só em builds de debug): segure o título "Trégua" na tela
      inicial por 3 segundos. Conecta na API, escolhe ou cria o lote, grava, confere e,
      se pedido, trava cada tag NTAG213
- [ ] Testar o modo gravação e o fluxo completo num iPhone com tags de verdade
- [ ] Tradução para PT-BR
- [x] API em Go + SQLite para registrar ativações (repositório `tregua-api`)
