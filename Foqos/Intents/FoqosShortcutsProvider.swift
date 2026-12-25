import AppIntents

struct FoqosShortcutsProvider: AppShortcutsProvider {
  static var appShortcuts: [AppShortcut] {
    AppShortcut(
      intent: StartProfileIntent(),
      phrases: [
        "Iniciar um perfil no \(.applicationName)",
        "Iniciar \(\.$profile) no \(.applicationName)",
        "Começar a bloquear com \(.applicationName)",
      ],
      shortTitle: "Iniciar perfil",
      systemImageName: "play.circle"
    )
    AppShortcut(
      intent: StopActiveSessionIntent(),
      phrases: [
        "Encerrar minha sessão no \(.applicationName)",
        "Parar de bloquear com \(.applicationName)",
      ],
      shortTitle: "Encerrar sessão",
      systemImageName: "stop.circle"
    )
    AppShortcut(
      intent: PauseActiveSessionIntent(),
      phrases: [
        "Pausar minha sessão no \(.applicationName)",
        "Pausar o bloqueio com \(.applicationName)",
      ],
      shortTitle: "Pausar sessão",
      systemImageName: "pause.circle"
    )
    AppShortcut(
      intent: StartBreakIntent(),
      phrases: [
        "Começar um intervalo no \(.applicationName)",
        "Fazer um intervalo com \(.applicationName)",
      ],
      shortTitle: "Iniciar intervalo",
      systemImageName: "cup.and.saucer"
    )
    AppShortcut(
      intent: EndBreakIntent(),
      phrases: [
        "Encerrar meu intervalo no \(.applicationName)",
        "Parar meu intervalo no \(.applicationName)",
      ],
      shortTitle: "Encerrar intervalo",
      systemImageName: "play.circle"
    )
    AppShortcut(
      intent: CheckSessionActiveIntent(),
      phrases: [
        "Estou bloqueando apps com \(.applicationName)",
        "Minha sessão está ativa no \(.applicationName)",
      ],
      shortTitle: "Verificar sessão",
      systemImageName: "checkmark.circle"
    )
    AppShortcut(
      intent: GetActiveSessionInfoIntent(),
      phrases: [
        "Qual perfil está ativo no \(.applicationName)",
        "Ver minha sessão no \(.applicationName)",
      ],
      shortTitle: "Informações da sessão",
      systemImageName: "info.circle"
    )
  }
}
