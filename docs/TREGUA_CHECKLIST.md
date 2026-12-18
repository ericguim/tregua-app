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
      Universal Links (`applinks:tregua.social`). Sem ele o app funciona, mas os links
      abrem no Safari em vez do app.
- [ ] Página de ajuda em `https://tregua.social/support.html` (o app já aponta para ela)

## Remover ou revisar do Foqos
- [ ] Gorjetas e doações (`TipThankYouView`, `TipManager`, textos da `SupportView`)
- [ ] Links de redes sociais e da comunidade do Foqos na `SupportView`
- [ ] Scripts de release do Mac (`scripts/release-mac.sh`, `Makefile`,
      `appcast-macos.xml`, `Config/MacReleaseExportOptions.plist`)
- [ ] Tela "Sobre / Licenças" com o aviso MIT do Foqos

## Próximas etapas do produto
- [ ] Aceitar só tags Trégua: verificar a assinatura `HMAC(chave, UID)` gravada na tag
- [ ] Modo gravação escondido para gravar e travar lotes de tags NTAG213
- [ ] Tradução para PT-BR
- [ ] API em Go + SQLite (repositório separado) para registrar ativações
